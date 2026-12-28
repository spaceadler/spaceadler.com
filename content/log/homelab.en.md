+++
title = "My self-hosted homelab"
date = 2026-11-23T19:00:00Z
updated = 2026-12-29
summary = "I bought a Raspberry Pi to learn how hardware works, and it turned into my own private cloud. This is how it grew, from an empty folder to about 30 apps with one screen on top of them."
tags = ["Mission", "Linux", "Docker", "IaC"]
+++

I didn't actually know that I wanted a cloud. In September 2025 I'd just left my summer job, I had about a month until university, and I'd put my last paycheck aside to learn how hardware works. So I thought, what's the most mainstream piece of hardware you can buy? I got a Raspberry Pi 4 and a one terabyte SSD for about €190 ($220), and only then I asked what you can do with it. (That's the wrong way round, I know. But if I have the thing I'll figure it out, and if I have to plan it first I never start.)

One of the answers was a homelab, which is basically a server at home that runs your own apps. I remembered those videos where somebody hosts their own Wikipedia in case the internet goes down, and I thought, damn, okay, that would at least justify the terabyte.

## It starts with a folder

You'd think a server starts with a server, but mine started with an empty folder called `homelab`, which I made the day I bought the Pi. There are two important folders in it. `containers/` has the apps, and `storage/` has my files, as normal folders that you can just open.

There's one rule, which is that everything I'd be sad to lose is somewhere inside that one folder. So my photos are just photos in a folder, and if I want to move my whole cloud to another computer, I move a folder. It sounds too simple to spend time on, and I spent a lot of time on it.

## An app is a text file

Every app gets its own folder in `containers/`, and in that folder there's one text file that says how to run it. This is a whole one, for a notes app called Memos:

```yaml {file="docker-compose.yml"}
services:
  memos:
    image: neosmemo/memos:stable
    container_name: memos
    restart: unless-stopped
    ports:
      - "5230:5230"
    volumes:
      - ./memos:/var/opt/memos
    environment:
      MEMOS_MODE: prod
      MEMOS_PORT: 5230
```

`image` is what to run, `ports` is which door it listens on, `volumes` is where it keeps its things (right here, in the same folder), and `restart` means that if it falls over it should get up again, unless I told it to stop. One command reads the file, downloads what's in it and starts it.

People call this Infrastructure as Code, which sounds like something you need a certificate for, and it's a text file. What I like about it is that nothing about my server is only in my head. If you set up a server by hand, the only documentation is your own memory, and that's a bad place to keep a server.

## The plumbing

This was the hardest part, because everything was new to me. Linux, SSH, Docker, a computer without a screen. So I didn't start collecting apps, I first tried to understand what happens when I tap on one.

Say I'm outside and I open my photos. The first thing that goes through is Tailscale, which is a private tunnel that only the devices I've let in can use. Then somebody has to know where "photos" is, and that's Pi-hole, which is a phone book for my network that also happens to lose the numbers of advertisers. And then I'm at the Pi, but the Pi has a lot of doors, one per app, and nginx is the one standing in the hallway saying, photos, third door on the left.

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

My router doesn't forward a single port for this, because Tailscale only ever dials out. The one app that gets special treatment is Vaultwarden, since it has my passwords. It only listens to the machine itself, and Tailscale puts real HTTPS in front of it.

On the first evening I had exactly two things running, nginx and a dashboard with nothing to show. It took me a few hours and I stopped there, because I wanted to be sure I had Docker right before I bit off more than I could chew. There was no big disaster in this part, by the way. I read a lot before I started, and then it was mostly about getting used to it.

## One more folder, and one more

With the plumbing done, an app is just a new folder with a text file in it, so for the next weeks I collected them. Vikunja has my tasks, Immich has my photos (my phone sends new ones there by itself), Vaultwarden has the passwords, Navidrome is my music, Paperless reads my documents so that I can search inside them, and Gitea has all my code. It's about 30 now, and with every one of them I thought, how did I live without this?

The best one is Dawarich, which writes down where I've been. I set it up once and forgot about it, and months later I could look up where I was on some random Tuesday. And then there's Kiwix with the offline Wikipedia, one of the reasons I started this whole thing, and I barely open it. I mean, who wants to read Wikipedia every day?

Everybody also told me that I'd be maintaining this forever. Honestly, most of the time I set it and forget it. What took long was setting it up, that was weeks, and way more than I thought.

## If it burns

In that same September, people in a government data center in South Korea were [moving batteries out of a server room](https://www.korea.kr/briefing/policyBriefingView.do?newsId=156722004), and one of them caught fire. One of the things that burned was a cloud drive where civil servants kept their work files. It held [858 terabytes](https://www.koreajoongangdaily.com/korea/nirs-fire-destroys-governments-cloud-storage-system-no-backups-available/12294122), and there was no backup, because it was too large for one.

Mine is one terabyte, on one SSD, next to one small computer, so it has exactly the same problem. There's a rule for this called 3-2-1, which means three copies, on two kinds of storage, and one of them somewhere else. My first copy is the SSD on the Pi. The second one is the hard drive in my PC, and Syncthing has kept those two up to date with each other pretty much since the beginning. The third one is encrypted, on a server in some building I've never seen, and if my room burns down, that's the one that counts.

You can't just copy a database while an app is writing into it, though. It's like photographing a page while somebody is still writing on it. So `containers/` never gets synced directly. The apps get stopped for a moment, packed up and started again, and the copy of that is what travels.

And a backup you've never tried is only a hope. So I took my task app and started it with nothing but its text file, and it had zero tasks. Then I gave it the data from the backup, and all 491 were back.

## Writing it down

In January 2026 I put the whole idea on GitHub and rewrote the README about 50 times in five days. The funny thing is that the words kept changing and the folders pretty much stayed the same.

In August this website moved in, and unlike everything else in this post you can reach it from the internet. It goes out through a Cloudflare Tunnel, which also only dials out, so there's still no open port and no address that points at my home. Its nginx sits in a network of its own that leads nowhere except to that tunnel.

Then in October [the repo](https://github.com/spaceadler/homelab) got a script, `install.sh`, that sets all of this up on a fresh Debian or Ubuntu machine. I built my own homelab by hand and an AI wrote the script. It installs Docker and Tailscale, lets you pick your apps, makes up a new password for everything that needs one, and starts them. You can run it again whenever you want to add something, and it doesn't delete anything.

If you do this by hand instead, there's one thing I'd warn you about. The usual firewall on these systems is ufw, and Docker walks right past it. You tell ufw to block everything, it says it does, and every port Docker opened still answers to your whole Wi-Fi. The rules have to go into a chain called `DOCKER-USER`, which is the one place Docker leaves for you, and the script does that too.

It isn't perfect. Three of the monitoring tools get to read Docker's socket so they can show you what's running, and anything that can talk to that socket can control Docker. The repo has [a page about it](https://github.com/spaceadler/homelab/blob/main/docs/security.md).

## I was so jealous

So a year in I had 30 apps, and 30 apps look like 30 different websites. And then YouTube recommended me umbrelOS, which is a home cloud with one beautiful screen for everything. It's finished, and anyone can install it, and I'd spent all that time on something that already exists. I was so jealous.

But it's a whole operating system. I'd have to move into it, and I already had a house. So I wanted that screen, on top of what I'd built.

That's [adlerOS](https://github.com/spaceadler/adleros). It started inside the homelab repo in October, soon got a repo of its own and reached version 1.0 on 20 November. I want to be clear about who made what here. The folders, the files and the plumbing are mine, and I learned those the slow way. adlerOS was written by Claude, all of it. I said what it has to be and what it isn't allowed to do.

It runs in a browser tab, and it looks like one computer. The photos in it come from Immich, the documents from Paperless and the music from Navidrome, and a note is a file in a folder in `storage/`, so we're back at the first thing I made. I write something down on my PC and it's on my phone when I'm at the store, which is why that tab is pretty much always open on my second screen.

My one rule was that it only ever sits on top. If I stop adlerOS, it's gone, and everything under it keeps running. It also can't touch Docker and doesn't have root. When you press update, it writes a request into a queue, and a small helper outside of it only does the things that are on [a short list](https://github.com/spaceadler/homelab/blob/main/scripts/agent/actions.json).

## It's just folders

I showed all of this to a friend in a café, who has a spare PC at home and wanted to know how to start. So I opened the code, because I think everybody expects something complicated there, and it's folders and text files.

If you want that too, learn what four words mean first, Docker, Tailscale, Pi-hole and nginx, and then start with two apps. Not thirty.

And I did buy this thing to learn how hardware works. It runs my photos, my music, my passwords and the page you're reading, and it taught me nothing about hardware. So I bought [a chip that can't even run a program](https://github.com/spaceadler/UART_TX).
