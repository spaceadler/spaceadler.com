# spaceadler.com

> My personal site and engineering log: a Hugo site with no theme, laid out like a NASA datasheet, in English and German, served from a Raspberry Pi 4B through a Cloudflare Tunnel.

![Hugo](https://img.shields.io/badge/Hugo-no_theme-FF4088)
![Served by](https://img.shields.io/badge/Served_by-nginx_%2B_Cloudflare_Tunnel-F38020)
![Status](https://img.shields.io/badge/Status-Live-brightgreen)

## Overview

Every template in `layouts/` is hand-written (`theme = ''` in `hugo.toml`), and a page makes no request to anyone else's server: no webfont, no CDN, no analytics, no JavaScript framework. The look is the 1975 NASA Graphics Standards Manual crossed with an IC datasheet (Helvetica, black rules, NASA Red `#FC3D21` only as a signal), and every page opens with a specification box built from its front matter. The site has four tabs (Home, Log, Status, About), and the Log is where the write-ups go. [DESIGN.md](DESIGN.md) has the reasoning behind the look; this file is the mechanics.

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
  _index.{en,de}.md      home: headline, lede, Operating Envelope box
  about.{en,de}.md       contact, CV, Desk box
  status.{en,de}.md      current focus and a dated list of finished work
  log/                   the write-ups (Mission, RFC, Note)
i18n/{en,de}.toml        every UI string that isn't page content
layouts/                 all templates, hand-written
  _default/baseof.html   masthead, controls, footer, and the site's only script
  _markup/               render hooks for code blocks and tables
  partials/              spec box, index rows, cross-language page list
  shortcodes/            contact · cv-entry · diagram · figure-spec
  alias.html             redirect template (see Traps)
  index.json             per-language search index
assets/css/              style.css · intro.css (fingerprinted at build)
assets/img/pfp.png       masthead portrait and every favicon size
static/media/            Apollo 11 footage, intro clip, COMM audio (gitignored)
nginx/static.conf        the web container's whole nginx config
host/                    systemd unit for the tunnel's route
scripts/                 cut-intro-clip.sh · fetch-media.sh
```

## Writing

A new entry is two files, one per language:

```bash
hugo new content log/my-entry.en.md
hugo new content log/my-entry.de.md
```

Both start as `draft = true` with `tags = ["Note"]` (from `archetypes/log.md`). **The first tag is the entry type**: `Mission` for a finished project written up, `RFC` for a design still being decided, `Note` for anything else. Topic tags come after it, and every tag links to its own page under `/tags/`.

| Rule | How it works |
|---|---|
| Translations pair by filename | `spacetetris.en.md` and `spacetetris.de.md` are one document. `ls content/log/` shows what isn't translated yet. |
| An untranslated entry still shows up | It is listed in both languages with an `EN only` badge, linking to the version that exists (`partials/crosslang-pages.html`). |
| Entry numbers are by age | The oldest entry is `01` everywhere; the number is the entry's place in its section, oldest first, counted across languages. |
| URLs are the same in both languages | `/en/log/` and `/de/log/`, so the language switch always has somewhere to land. `/` redirects to `/en/`. |
| Standing pages are edited in place | `_index`, `about` and `status`. Old URLs (`/missions/`, `/telemetry/`, `/hardware/`) redirect through `aliases`. |
| `i18n/en.toml` and `de.toml` stay key-for-key | A missing key falls back to English with no warning. |

The prose on every page is written in my own voice, the one in `content/log/homelab.en.md`. The CV on `/about/` is the exception and copies the CV's own wording. Whatever the voice: claims match the code they describe, numbers are measured or absent, `space*` names are never capitalized, and there are no em dashes in anything a visitor reads.

## Front matter

| Key | Effect |
|---|---|
| `summary` | The lede under the title and the line in every index row. Set it, or the row falls back to a truncated excerpt. |
| `tags` | First one is the entry type; all of them render as links in the spec box and the index rows. |
| `status`, `statusLabel` | First row of the spec box. `/status/` sets `statusLabel = "currentFocus"` so the row reads CURRENT FOCUS. |
| `spec` | Extra rows, as an array of `[label, value]` pairs so they keep the order you wrote. Values may hold HTML. |
| `specTitle` | Renames the box. Home and About call it Operating Envelope. |
| `specExtra` | Further boxes under the first, each with a `title` and `rows`. About uses one for the Desk. |
| `hideDocRows` | Drops the Issue date, Section and Language rows. Set on Home and About, whose box describes a person. |
| `hideSpec` | Drops the box; the prose keeps its column. Nothing uses it today. |
| `eyebrow`, `eyebrowLink` | Replace or link the small label above the title. Nothing uses them today. |

The rest of the page furniture needs no front matter. The footer prints the sheet name, word count and reading time, the build date, and an **Origin** link to the exact content file behind the page on GitHub (`origin` and `originBranch` in `hugo.toml`; `origin = ""` removes the cell). Dates stay ISO in both languages.

## Shortcodes and render hooks

| Name | Use |
|---|---|
| `{{< contact >}}` | Contact table from `[params.social]`. An empty value prints a visible "not set" row instead of vanishing. |
| `{{< cv-entry date="" title="" note="" >}}` | One CV row; same markup as a log index row. Wrap a group in `<div class="tabular-list">`. |
| `{{< diagram viewbox="" caption="" alt="" >}}` | Inline SVG figure. Shapes take their colours from the site's tokens, so it works in dark mode; don't set `fill` or `stroke`. |
| `{{< figure-spec src="" alt="" caption="" >}}` | Image with a numbered technical caption. |
| Code fences | Get a header strip and a copy button. `` ```c {file="tetris.h"} `` names the file in the strip. |
| Tables | Get a scroll wrapper, and a header row that is entirely empty is dropped. |

## The masthead

| Control | Behaviour |
|---|---|
| `[EN]` | Prints the current language and links to the same page in the next one. A plain link, so it works without JavaScript. |
| `[LIGHT]` | Theme. Follows the OS until the reader picks one; the choice is kept in `localStorage`. |
| `[SEARCH]` | Inline panel, <kbd>/</kbd> opens it, <kbd>Esc</kbd> closes it. Plain substring match over `/<lang>/index.json`, fetched on the first keystroke. |
| `[TAGS]` | Every tag, sorted by how many entries carry it. |
| `[COMM: OFF]` | The Apollo 11 air-to-ground loop (below). |
| The portrait | Opens `/about/` and plays the intro over it: ASCII wordmark, an arm button, a 15-second Apollo 11 clip. <kbd>Esc</kbd> skips. `enable = false` under `[params.intro]` turns it off. |

### The COMM loop

The loop sounds like a live downlink: two people who switch it on at the same moment hear the same second of audio. There is no stream behind it. Before playing, the script seeks to `(now - epoch) mod length`:

```toml
[params.comm]
  src    = "/media/apollo-comms.mp3"
  length = 4448.836                  # ffprobe's duration; must match the file
  epoch  = "1969-07-16T13:32:00Z"    # Apollo 11 lift-off
```

Replace the audio and `length` has to change with it; `scripts/fetch-media.sh` checks the two against each other.

## What a clone doesn't contain

This repository is public, so anything that would identify me or weigh down every clone is kept out of git from the start. Git history is permanent, and deleting a file later doesn't take it out of the history.

| Missing | Effect | Restore with |
|---|---|---|
| `.env` | Contact email prints "not set"; no tunnel token | `cp .env.example .env` and fill it in |
| `static/media/apollo-comms.mp3` (71 MB) | COMM arms and plays silence | `./scripts/fetch-media.sh` (set `SPACEADLER_MEDIA_URL`, or copy the file in) |
| `public/` | None; it's build output | any build |

The contact address reaches Hugo as `HUGO_PARAMS_SOCIAL_EMAIL`, an environment variable on the build container, so it never lands in an image layer or in `hugo.toml`. The build container also gets `/dev/null` mounted over `.env`, so it never sees the tunnel token. `static/**/*.pdf` is gitignored so a CV can't be dropped into `static/` and served by accident; the CV on `/about/` is markdown, cut down to education, work, projects and skills.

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
| A bare key under `[params]` placed below `[params.intro]` or `[params.comm]` | TOML assigns it to that sub-table. That is how the footer's Origin cell once vanished. Keep plain keys above the sub-tables. |
| Deleting `layouts/alias.html` | Hugo's built-in alias template redirects `/` to the absolute `baseURL`, so opening the site by IP sends you to the live domain. The override keeps every redirect relative. |
| `transform.Highlight` without `noClasses = false` | The code-block hook doesn't inherit `[markup.highlight]` and falls back to inline Monokai, which no stylesheet can override. |
| Changing only one copy of the dark theme tokens | They are written twice in `style.css` on purpose (media query and `[data-theme="dark"]`); plain CSS can't share one block between them. |
| Moving the theme script out of `<head>` | Every page load flashes the wrong theme first. |
| `grid-column: 2` below 860px | Creates an implicit second column and pushes text off the page; the media query resets it. |
| A new intro clip without arguments | `cut-intro-clip.sh` defaults to 63.0 s for 5.0 s; the current clip is 15 s. Pass both: `./scripts/cut-intro-clip.sh <start> <length>`. |

## Docs

| Doc | What's in it |
|---|---|
| [DESIGN.md](DESIGN.md) | The reference the site imitates, the four house rules, the colour, type and grid tokens, and the test for anything new |
| [LICENSE](LICENSE) | BSD-3-Clause, for the code and the writing |

The Apollo 11 mission patch, footage and air-to-ground audio are NASA material and aren't covered by the licence.

---
*powered by logic, coffee, and many sleepless nights*
