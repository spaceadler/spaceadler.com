# spaceadler.com

> My engineering log: a hand-written Hugo site with no theme, in English and German, served from a Raspberry Pi 4B through a Cloudflare Tunnel.

![Hugo](https://img.shields.io/badge/Hugo-no_theme-FF4088)
![Served by](https://img.shields.io/badge/Served_by-nginx_%2B_Cloudflare_Tunnel-F38020)
![Status](https://img.shields.io/badge/Status-Live-brightgreen)

## Overview

The site is a log of long technical write-ups: finished projects (Mission), designs still being decided (RFC) and everything else (Note). Every template in `layouts/` is hand-written (`theme = ''` in `hugo.toml`), and a page makes no request to anyone else's server: no webfont, no CDN, no analytics, no JavaScript framework. It has three tabs: Log, Projects (every project as a card with a small drawing) and About. [DESIGN.md](DESIGN.md) has the reasoning behind the look; this file is the mechanics.

## Architecture

```mermaid
flowchart TB
    src["content/ · layouts/ · assets/<br/>the source"] -->|"docker compose run --rm build"| build["build<br/>Hugo, no network"]
    env[".env<br/>contact address"] -.->|"container env"| build
    build -->|"writes"| pub["public/"]
    pub -->|"read-only mount"| web["web<br/>nginx, unprivileged"]
    web -->|"internal network, web:80"| cf["cloudflared<br/>dials out only"]
    cf -->|"tunnel"| edge["Cloudflare edge"]
```

The image is the toolchain, not the site: the source is bind-mounted, so a content edit is one `run --rm build` and nginx serves the new files on the next request, with no image rebuild and no restart. nginx sits on a Docker network with no gateway and no published port, so the only thing that can reach it is cloudflared, and the router forwards nothing.

## Layout

```text
content/                 the words, one file per language side by side
  projects.{en,de}.md    intro for the Projects page; the cards come from data/
  _index.{en,de}.md      the home page: the hello, the contact block and the Operating Envelope
  log/                   the write-ups (Mission, RFC, Note)
data/projects.json       every project card: en/de title and text, drawing, links
i18n/{en,de}.toml        every UI string that isn't page content
layouts/                 all templates, hand-written
  _default/baseof.html   header, footer, and the site's only script
  _default/projects.html renders data/projects.json as the Projects page
  _markup/               render hooks for code blocks and tables
  partials/              entry list, cross-language page list
  shortcodes/            contact · diagram · figure-spec
  alias.html             redirect template (see Traps)
assets/css/style.css     the whole stylesheet (fingerprinted at build)
assets/css/intro.css     the Apollo 11 transmission overlay
assets/img/pfp.png       the Apollo 11 patch: header logo and every favicon size
static/media/intro-clip.mp4  the 15-second Apollo 11 clip the transmission plays (592 KB)
nginx/static.conf        the web container's whole nginx config
host/                    systemd unit for the tunnel's route
```

## Writing

A new entry is two files, one per language:

```bash
hugo new content log/my-entry.en.md
hugo new content log/my-entry.de.md
```

Both start as `draft = true` with `tags = ["Note"]` (from `archetypes/log.md`), dated in UTC. **The first tag is the entry type**: `Mission` for a finished project written up, `RFC` for a design still being decided, `Note` for anything else. Topic tags come after it, and every tag links to its own page under `/tags/`. Set `summary` too: it's the lede under the title and the line in every list.

| Rule | How it works |
|---|---|
| Translations pair by filename | `spacetetris.en.md` and `spacetetris.de.md` are one document. `ls content/log/` shows what isn't translated yet. |
| An untranslated entry still shows up | It is listed in both languages with an `EN only` badge, linking to the version that exists (`partials/crosslang-pages.html`). |
| URLs are the same in both languages | `/en/log/` and `/de/log/`, so the language switch always has somewhere to land. `/` redirects to `/en/`. |
| Old URLs keep working | `/missions/`, `/telemetry/`, `/status/` and `/hardware/` redirect through `aliases` in the front matter. |
| `i18n/en.toml` and `de.toml` stay key-for-key | A missing key falls back to English with no warning. |

The prose is written in my own voice, the one in `content/log/homelab.en.md`. Whatever the voice: claims match the code they describe, numbers are measured or absent, `space*` names are never capitalized, and there are no em dashes in anything a visitor reads.

## Shortcodes and render hooks

| Name | Use |
|---|---|
| `{{< contact >}}` | Contact table from `[params.social]`. An empty value prints a visible "not set" row instead of vanishing. |
| `{{< diagram viewbox="" caption="" alt="" >}}` | Inline SVG figure. Shapes take their colours from the site's tokens, so it works in dark mode; don't set `fill` or `stroke`. |
| `{{< figure-spec src="" alt="" caption="" >}}` | Image with a numbered caption. |
| Code fences | Get a header strip and a copy button. `` ```c {file="tetris.h"} `` names the file in the strip. |
| Tables | Get a scroll wrapper, and a header row that is entirely empty is dropped. |

A new project is one entry in `data/projects.json`: a `title` and a `desc` in `en` and `de`, an `art` string of SVG drawn with the same token classes as the diagrams (`ink`, `acc`, `stroke`, `dash`…), and `links`, where `{"writeup": "<slug>"}` points at that log entry in the reader's language.

The home page has no introduction: it opens on the five newest log entries with the **Operating Envelope** beside them (its rows are the `spec` pairs in `content/_index.<lang>.md`), then six projects.

Clicking the patch in the header plays the Apollo 11 transmission over the current page: the wordmark types itself out, a button asks for the click a browser needs before it plays sound, then the clip runs with Armstrong's line as a caption. <kbd>Esc</kbd> or Skip closes it, and nothing navigates.

The header has the three tabs, an `EN`/`DE` switch (plain links to this page's translation, so it works without JavaScript) and a theme button that cycles System, Light and Dark and remembers the choice. The footer links each page to its own source file on GitHub (`origin` in `hugo.toml`; `origin = ""` removes the link) and to the RSS feed, and names the studio (`studioURL` turns that line into a link).

## What a clone doesn't contain

This repository is public, so anything that would identify me is kept out of git from the start. Git history is permanent, and deleting a file later doesn't take it out of the history.

| Missing | Effect | Restore with |
|---|---|---|
| `.env` | Contact email prints "not set"; no tunnel token | `cp .env.example .env` and fill it in |
| `public/` | None; it's build output | any build |

The contact address reaches Hugo as `HUGO_PARAMS_SOCIAL_EMAIL`, an environment variable on the build container, so it never lands in an image layer or in `hugo.toml`. The build container also gets `/dev/null` mounted over `.env`, so it never sees the tunnel token. `static/**/*.pdf` is gitignored so a document can't be dropped into `static/` and served by accident.

## Build

There is no Hugo install needed on the host. Everything runs in the build container (Alpine's `hugo` package, which is 0.160.1 extended at the time of writing):

```bash
cp .env.example .env                    # then fill in SPACEADLER_EMAIL
docker compose run --rm build           # writes ./public
```

To preview without the tunnel, serve `public/` with anything:

```bash
cd public && python3 -m http.server 8080    # http://localhost:8080/en/
```

With Hugo installed locally, `hugo server -D` also works (`-D` shows drafts) at <http://localhost:1313/en/>.

## Deploy

```bash
docker compose up -d                    # web: nginx on the internal network
docker compose --profile publish up -d  # cloudflared, once CLOUDFLARE_TUNNEL_TOKEN is in .env
docker compose run --rm build           # after every content edit
```

| Service | What it runs | Hardening |
|---|---|---|
| `build` | Hugo, one-shot, `tools` profile | `network_mode: none`, all capabilities dropped, uid 1000, `.git` mounted read-only |
| `web` | `nginxinc/nginx-unprivileged:alpine` | read-only root, all capabilities dropped, no published port, internal network with no host address on the bridge |
| `cloudflared` | `cloudflare/cloudflared`, `publish` profile | read-only root, all capabilities dropped, metrics on loopback only |

The tunnel hostname points at `http://web:80` in Cloudflare's dashboard. `nginx/static.conf` serves Hugo's 404 page, sends `Cache-Control: no-cache` on HTML, and caches the fingerprinted CSS and resized images for a year.

If the host routes its traffic through a Tailscale exit node, cloudflared can't connect (the exit node drops port 7844, which the tunnel dials). `host/spaceadler-tunnel-route.service` adds one `ip rule` that sends the `br-sa-egress` bridge out the normal uplink instead; install steps are in the file's header. The bridge name is pinned in `docker-compose.yml`, so renaming it there means renaming it in the unit too.

## Checks

There's no test suite. After a build, this one confirms the root redirect stays on whatever host served it:

```bash
grep -o 'http-equiv=refresh content="[^"]*"' public/index.html
# want: 0; url=/en/      not: 0; url=https://spaceadler.com/en/
```

## Traps

Each of these has broken the site once, and each one failed with no error.

| Trap | What happens |
|---|---|
| A bare key under `[params]` placed below `[params.social]` | TOML assigns it to that sub-table. That is how the footer's source link once vanished. Keep plain keys above the sub-tables. |
| Deleting `layouts/alias.html` | Hugo's built-in alias template redirects `/` to the absolute `baseURL`, so opening the site by IP sends you to the live domain. The override keeps every redirect relative. |
| `transform.Highlight` without `noClasses = false` | The code-block hook doesn't inherit `[markup.highlight]` and falls back to inline Monokai, which no stylesheet can override. |
| Changing only one copy of the dark theme tokens | They are written twice in `style.css` on purpose (media query and `[data-theme="dark"]`); plain CSS can't share one block between them. |
| Moving the theme script out of `<head>` | Every page load flashes the wrong theme first. |

## Docs

| Doc | What's in it |
|---|---|
| [DESIGN.md](DESIGN.md) | What the site is for, the house rules, the tokens, and the test for anything new |
| [LICENSE](LICENSE) | BSD-3-Clause, for the code and the writing |

The Apollo 11 mission patch and footage are NASA material and aren't covered by the licence.

---
*powered by logic, coffee, and many sleepless nights*
