+++
title = "My self-hosted homelab"
date = 2026-11-23T19:00:00Z
updated = 2026-12-29
summary = "About 30 apps on a Raspberry Pi 4, reachable only from my own devices. This is how the setup grew and the decisions behind it, from the folder layout to adlerOS, the screen on top."
tags = ["Mission", "Linux", "Docker", "IaC"]
+++

My photos, passwords, documents and code run on a Raspberry Pi 4 with 8 GB of memory and a one terabyte SSD. It's about 30 apps by now, and none of them can be reached from the internet. I started in September 2025, and this is the technical side of it, in the order it was built, with the decisions I'd make again and one thing I got wrong for a year.

## The layout came first

Before any app there was a folder structure, and everything after that depends on it. `containers/` has one folder per app, with its configuration and its data, and `storage/` has my files as plain folders. Whatever has to survive lives somewhere inside `homelab/`, so moving to another machine means copying one directory.

That only works if the apps stick to it. Docker likes to keep data in volumes of its own, somewhere under `/var/lib/docker`, where you don't see it and easily forget it. So I ended up with a simple rule. Data I'd miss goes into a folder next to the app's configuration, and only things that can be rebuilt, like caches and search indexes, are allowed to stay in a Docker volume.

## One file per app

Every app is described by a Compose file, which says what to run, where its data goes and how to reach it. This is most of the one for Vaultwarden, my password manager:

```yaml {file="docker-compose.yml"}
services:
  vaultwarden:
    image: vaultwarden/server:latest
    restart: unless-stopped
    environment:
      DOMAIN: https://${VAULT_HOST}
      SIGNUPS_ALLOWED: "false"
    ports:
      - "127.0.0.1:4345:80"
    volumes:
      - ./data:/data
```

The line I care about most is the one under `ports`. Vaultwarden only listens on the machine itself, so nothing on the network can talk to it directly, and Tailscale puts HTTPS in front of it. Because this is written down in a file, I can check it, change it and put it in Git, and I don't have to remember what I clicked a year ago.

## Reaching it from outside

The usual way to reach a server at home is to open a port on the router, and I didn't want that. Tailscale connects my devices to each other through an encrypted network, and since every connection starts from the inside, the router doesn't have to forward anything. Pi-hole gives each app a name on that network, and nginx reads the name and passes the request on to the right app.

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

This was also the part that took me the longest to understand, because Linux, SSH and Docker were all new to me. I had nginx and one dashboard running on the first evening and left it at that until I understood what each piece was for. The apps came over the following weeks, and by then adding one was mostly routine.

## The firewall that wasn't

This is the thing I got wrong. I had ufw, the usual firewall on Debian and Ubuntu, set to block incoming connections, and I assumed that covered everything. It doesn't cover Docker. When a container publishes a port, Docker routes the traffic through its own rules and ufw never gets to see it, so every one of those apps also answered on my home network. It wasn't open to the internet, but it wasn't what I thought I'd set up either, and I only noticed when I went through the whole system in October 2026.

The fix belongs in a chain called `DOCKER-USER`, which Docker checks before its own rules and leaves for you to fill. Mine drops every new connection that comes in through the physical network cards, so now an app answers over Tailscale and nowhere else. If you run Docker behind ufw, try one of your ports from another device in the same Wi-Fi. It takes a minute.

## Backups

I follow the 3-2-1 rule, so there are three copies on two kinds of storage, and one of them is somewhere else. Syncthing keeps my files identical on the Pi and on my PC, and an encrypted copy goes to a cloud provider that can't read it.

Two details matter more than the rule, I think. A running database can't just be copied, because its files change halfway through and the copy arrives broken. So `containers/` is never synced directly, and what gets synced is a snapshot of it. And syncing alone isn't a backup, because a file I delete on one side disappears on the other side too, which is why you want file versioning turned on.

I've also done a restore from the archive, and that's in the video.

## Putting a website on it

In August 2026 this site moved onto the same Pi, and it has to be public while everything next to it stays private. It goes out through a Cloudflare Tunnel, which also connects from the inside, so there's still no open port. The web server runs without root on a read-only file system, and its network has no way out, so it can't reach the internet, the Pi or any other app. If somebody found a hole in it, there wouldn't be much to do in there.

## Making it repeatable

My own setup grew by hand, and I wanted a version that other people can install. [The repo](https://github.com/spaceadler/homelab) has the same structure, and since October there's an `install.sh` that prepares a fresh Debian or Ubuntu machine, asks which apps you want and starts them. An AI wrote that script. It also sets the firewall rule from above and generates new passwords and keys for every install, because some projects ship a default like `CHANGE_ME`, and a secret that's printed in the documentation isn't one.

There's one compromise I know about. Three monitoring tools can use Docker's socket to show what's running, and whoever has that socket can control Docker. You can leave them out, and the [security page](https://github.com/spaceadler/homelab/blob/main/docs/security.md) explains this and the rest of the model.

## adlerOS

After a year I had 30 apps with 30 different interfaces. Systems like umbrelOS solve that by being the whole operating system, and I wanted to keep the one I had and only add a layer on top. That became [adlerOS](https://github.com/spaceadler/adleros), a desktop in a browser tab that shows the photos from Immich, the documents from Paperless and the music from Navidrome in one place. Version 1.0 came out on 20 November 2026.

Claude wrote all of its code. My part was the idea, the rules and the decisions, and the homelab under it is my own work.

The most important rule was that nothing may depend on it. It gets its data from the apps, so I can stop it at any time and they keep running. It also has no root and no access to Docker. When you press update, adlerOS only writes a request into a queue, and a small helper outside the container carries it out if it's on [a fixed list of actions](https://github.com/spaceadler/homelab/blob/main/scripts/agent/actions.json). So even if somebody took over the desktop, they couldn't run whatever they like on the server.

## If you want to build one

Start with two apps you'd really use and get the network and the backup right for those, because the other 28 work the same way. Everything you need is in [the repo](https://github.com/spaceadler/homelab), and you can use the script or go through the folders by hand.

I also made a video about it, with how I got into this in the first place and what happened when I tried to get my data back. It's coming out soon [on my YouTube channel](https://www.youtube.com/@spaceadler).
