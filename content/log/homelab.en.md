+++
title = "homelab: The Whole Server as Text Files"
date = 2026-11-23T19:00:00Z
summary = "How one script turns a Raspberry Pi into my own private cloud of about 30 apps, reachable from my devices and nobody else's."
tags = ["Mission", "Linux", "Docker", "IaC"]
+++

If you've read [Hello World]({{< relref "/log/hello-world" >}}), you know how this one starts. Right before uni, I bought the Raspberry Pi I'd heard so much about on the internet, as a way to break the abstraction barrier and finally touch some hardware. What actually happened is that I learned how to use Linux and SSH on the daily and ended up with DevOps and sysadmin skills instead of embedded ones. This post is about where those skills went.

The Pi arrived in September 2025, in October I put Debian, Docker Compose and Tailscale on it and started self-hosting, and by now it runs a few dozen apps. With that many, the only real documentation of a server you set up by hand is your own memory, and that's a bad place to keep a server: if the disk dies, the whole thing goes with it, and so does every password you generated for it.

So the [homelab repo](https://github.com/spaceadler/homelab) writes the whole server down as Infrastructure as Code: a folder of text files, plus one script, `install.sh`, that turns a fresh 64-bit Debian or Ubuntu machine (a Pi 4 is the reference build) into a private cloud of about 30 apps. The test I keep in my head is a fire. If the Pi burns, I buy a new one, clone the repo, put the backup back, run the script, and everything comes back the way it was. My own `~/homelab` has the same layout as the repo: `containers/` with one folder per app, `storage/` with my files as plain folders, `backup/`, `dev/` for my repos, and `mailbox/` as an inbox for unsorted files.

## Why bother

For me it comes down to owning my files instead of renting them. Photos, music, notes, documents, calendars and passwords all sit on a drive at home, in plain folders, and the only way in is through my own devices. The repo's [TL;DR](https://github.com/spaceadler/homelab/blob/main/abstract.md) has the long version of that argument; this post is about how it works.

## What the script does

`install.sh` goes through the same steps every time. First the host: Docker, Tailscale and the firewall (more on that below). Then the apps, which you pick from `containers/catalog.tsv`, a tab-separated file with one row per app (folder, subdomain, port, icon, name and a one-line description); the core ones always get installed, and that's nginx, Pi-hole, Vaultwarden and the home screen. Then the secrets, where every password and key gets generated right there on the machine with `openssl`. Then the config, so each app gets its `.env` and its nginx route, and Pi-hole gets one wildcard DNS record that covers all of them. And finally the apps come up, nginx reloads, and the home screen connects.

The best part is that you can run it again whenever you want. It's how you add an app, change a setting or update, and it never stops or deletes anything.

Secrets were the fiddly bit. Every app folder has an `.env.example` with placeholders like `__PASS__` (32 letters and digits) or `__HEX64__`, and the script fills each one exactly once. After that, the app's half of its `.env` is left alone, because regenerating the database password of an app that already has a database is a great way to lock yourself out of it. If an app grows a new setting later, only that new key gets appended. The `.env` files are `chmod 600` and never committed, and where an upstream compose file ships a public default (Dawarich's `SECRET_KEY_BASE=CHANGE_ME`, for example), the repo makes the value required and generates it.

Every app folder follows the same contract: `docker-compose.yml` (the recipe), `.env.example` (its settings) and `nginx.conf.template` (its route, like `gallery.*` to Immich's port). Anything required is written as `${VAR:?run ./install.sh}`, so a missing value fails loudly instead of silently turning into an empty string. Apps that need more get hooks: `configure.sh` runs on every install, `post-start.sh` runs once the app is up (Vaultwarden uses it to set up `tailscale serve`), and `pre-start.sh` can hold an app back. My favourite is Kiwix, whose `pre-start.sh` exits with 10, which means "don't start me yet", until you've actually given it a `.zim` file to serve.

There's one rule for storage, and it's what keeps the backups sane. Anything you'd lose goes in a plain `./folder` that the backups copy and that you can carry to a new machine. Anything the app can rebuild by itself (caches, job queues, search indexes, downloaded models) goes in a Docker volume, so it doesn't bloat the backups. So your photos are just photos in a folder, and if everything breaks you can plug the drive into any computer and drag them out.

## How it's wired

The goal is easy to say: nothing on the homelab answers the internet or my home Wi-Fi, only devices on my tailnet. The router forwards no ports at all, because Tailscale only makes outbound connections and punches through NAT by itself.

{{< diagram viewbox="0 0 760 300" caption="From a device on the tailnet to an app. The home LAN gets nothing." alt="Devices on the tailnet reach the homelab host through Tailscale. Pi-hole resolves every homelab.local name to the host's Tailscale IP, nginx on port 80 forwards each name to its app, and Vaultwarden is reachable only over HTTPS through tailscale serve. Connections from the home LAN are dropped by the firewall." >}}
<defs><marker id="hl-arrow" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="5" markerHeight="5" orient="auto-start-reverse"><path class="arrow" d="M0,0 L10,5 L0,10 z"/></marker></defs>
<rect class="dashed" x="350" y="20" width="390" height="265"/>
<text class="label" x="545" y="40">homelab host, Tailscale IP only</text>
<line x1="150" y1="130" x2="188" y2="130" marker-end="url(#hl-arrow)"/>
<path d="M320,130 L345,130"/>
<path d="M345,75 L345,215"/>
<line x1="345" y1="75" x2="368" y2="75" marker-end="url(#hl-arrow)"/>
<line x1="345" y1="145" x2="368" y2="145" marker-end="url(#hl-arrow)"/>
<line x1="345" y1="215" x2="368" y2="215" marker-end="url(#hl-arrow)"/>
<line x1="530" y1="145" x2="578" y2="145" marker-end="url(#hl-arrow)"/>
<line x1="530" y1="215" x2="578" y2="215" marker-end="url(#hl-arrow)"/>
<line class="dashed" x1="150" y1="250" x2="348" y2="250" marker-end="url(#hl-arrow)"/>
<rect class="fill" x="20" y="110" width="130" height="40"/><text x="85" y="135">devices</text>
<rect class="fill" x="190" y="110" width="130" height="40"/><text x="255" y="135">Tailscale</text>
<rect class="fill" x="370" y="55" width="160" height="40"/><text x="450" y="80">Pi-hole :53</text>
<rect class="fill" x="370" y="125" width="160" height="40"/><text x="450" y="150">nginx :80</text>
<rect class="fill" x="370" y="195" width="160" height="40"/><text x="450" y="220">tailscale serve</text>
<rect class="fill" x="580" y="125" width="140" height="40"/><text x="650" y="150">apps</text>
<rect class="fill" x="580" y="195" width="140" height="40"/><text x="650" y="220">Vaultwarden</text>
<rect class="fill" x="20" y="230" width="130" height="40"/><text x="85" y="255">home LAN</text>
<text class="label" x="450" y="113">*.homelab.local</text>
<text class="label" x="450" y="183">by name, to the app's port</text>
<text class="label" x="450" y="253">HTTPS</text>
<text class="label" x="250" y="242">dropped by the firewall</text>
{{< /diagram >}}

Getting from my phone to an app takes three hops. Pi-hole has one wildcard record that sends every `*.homelab.local` name to the machine's Tailscale IP. nginx on port 80 picks the app by name (that's plain HTTP, but it only ever travels inside the WireGuard tunnel) and forwards to the app's port. Vaultwarden is the exception: it's bound to 127.0.0.1 and reachable only with real HTTPS through `tailscale serve`, since a password manager has no business on plain HTTP.

The firewall has the gotcha I'd warn anyone about. ufw denies everything that comes in on the physical network cards, which covers anything running on the host itself. But ports published by Docker never pass through ufw's rules at all: Docker DNATs them and sends them through its own FORWARD chain. So `install.sh` also writes a rule into `DOCKER-USER`, the one chain Docker leaves for you, that drops new connections from those same cards. Replies to connections the containers opened themselves still get through, and `tailscale0` isn't touched. From the LAN nothing answers, and over Tailscale everything does. (Pi-hole had its own little fight to win too: on systems with systemd-resolved, like Ubuntu, port 53 is already taken, so the script moves systemd-resolved off it first.)

## The home screen

`http://homelab.local` opens [adlerOS](https://github.com/spaceadler/adleros), a home screen and app store styled after umbrelOS. It started inside this repo, moved into its own on 2026-10-17, and hit v1.0 on 2026-11-20. The interesting part is what it isn't allowed to do. adlerOS gets no Docker access and no root. When you press "update" or "back up", it writes a request into a queue, and a small helper (a systemd service that runs as my user) carries out only the actions listed in `scripts/agent/actions.json`. So the worst a compromised home screen could do is ask for one of those: stop or delete an app (the data stays), install one from the catalog, or start a compose file that's already there. Restart, shut down and deleting also need admin mode, which takes my password.

## Backups

The backups are 3-2-1: three copies, on two different machines, one of them off-site, built from Syncthing and one encrypted cloud, so no provider ever holds a readable copy. `backup.sh` stops every running stack, copies `containers/` (configs, secrets and app databases) to a dated folder with exact permissions, and starts everything again. Stopping first is the whole point, since a running database's files change mid-copy and arrive corrupt, while a stopped one is a consistent snapshot. That's also why `containers/` itself is never synced anywhere.

## What I'd warn a friend about

It isn't perfect, and the docs say so. Glance, Cup and the Beszel agent mount `/var/run/docker.sock` to show your containers, and Docker's API has no read-only mode, so any of them could control Docker if it were compromised. Syncthing and File Browser can see the whole homelab folder, `.env` files included, so sharing the repo's root through Syncthing would send your secrets along with it. And `backup.sh` copies secrets too, so wherever the backups end up holds the keys to the whole lab.

## The one public part

There's exactly one thing on the Pi that the internet can reach, and you're reading it. spaceadler.com goes out through a Cloudflare Tunnel, which also only dials out, so there's still no port forwarded and no address pointing at my house. The site's own nginx sits on a Docker network with no route anywhere except to the tunnel.

What's funny is that this is the same Pi from Hello World, the one I bought to get closer to hardware. It never really did that, but it runs my photos, my music, my passwords and this website, and every piece of it is written down.
