# spaceadler.com — Maintenance Guide

> ## ⚠ READ BEFORE YOU PUBLISH ANYTHING
>
> **`static/files/resume-de.pdf` still leaks your real name, and you cannot see
> it by opening the file.** The visible page is clean — it says `spaceadler`,
> the email is `contact@spaceadler.com`, there is no phone or address, and the
> university is redacted. The leak is in the PDF's *properties block*:
>
> ```
> resume-de.pdf   Author: <full name> | Student     <- your full name
> resume-en.pdf   Author: Colin McIntosh                 <- the template's author
> ```
>
> It is one right-click away in any reader (Document Properties), and it is in
> the raw bytes: `strings resume-de.pdf | grep -i <surname>` finds it. Both PDFs
> are gitignored, so this never reaches the repository — but **the live site
> serves them**, and a public site is crawled and archived. That single field
> undoes the LinkedIn removal, the blanked config and the university edit all at
> once, because it re-links `spaceadler` to a name.
>
> ### Fix it in Word. Do not use a PDF tool.
>
> **Word → File → Info → Check for Issues → Inspect Document**, remove
> *Document Properties and Personal Information*, then export again.
>
> That fixes it at the source. The name lives in the `.docx`, so stripping it
> from the PDF only works until the next export puts it back.
>
> **Ghostscript was tried and rejected.** It removes the name cleanly, but it
> corrupts the text layer while re-encoding: `Anschrift` became `Anschri昀琀`
> and `Informatik` became `Informa琀椀k`, because the ligatures lose their
> Unicode mapping. It still *looks* right on screen, so the damage is invisible
> until an applicant tracking system parses your CV into gibberish. That is
> worse than the leak. The files in this repo are untouched.
>
> ### Everything still open, in order
>
> 1. **Clean the two CVs.** The metadata above, and the German level: the site and
>    `/resume/` say `C1`, both PDFs say `B2`. The German PDF also leaves
>    `Anschrift:`, `Mobil:`, `LinkedIn:`, `Geburtsdatum/-ort:` and
>    `Staatsangehörigkeit:` as empty labels — not a leak, but blank fields on a
>    *Lebenslauf* read as an unfinished form rather than deliberate redaction.
>    Delete the rows.
> 2. **`git init`.** See INSTRUCTIONS.md. `user.email` and `user.name` are already
>    set to an alias and the handle, so nothing personal enters the history.
> 3. **Then set `enableGitInfo = true`** in `hugo.toml`. It is `false` today
>    because Hugo fails the build outright when it cannot read git data. Flipping
>    it turns the ISSUE DATE row into each file's last commit date, so a sheet
>    dates itself.
> 4. **Confirm `contact@spaceadler.com` exists.** It is live in the contact block.
>    iCloud allows three aliases (Settings → your name → iCloud → iCloud Mail). If
>    it was never created that `mailto:` bounces silently and you never find out.
>    Send one test from an outside account.
>
> That is the whole list. Everything else is built, verified and documented.
>
> ### Already done, do not redo
>
> - `git config user.email` is `git@spaceadler.com` and `user.name` is
>   `spaceadler`. Aliased address, no real name. Nothing to change.
> - The university name is off the GitHub bio, and no university reference survives
>   anywhere in the built site.

**DESIGN.md** says what this site is for and what it is not allowed to do —
the reference it imitates, the four house rules, and the test to apply to
anything new. Read it before changing how something looks. This file is the
mechanics.

A raw Hugo site with **no theme** (`theme = ''` in `hugo.toml`). Every layout in
`layouts/` is hand-written, so there is nothing vendored to fight with and nothing
to upgrade. The look is a **NASA spec sheet**: the 1975 NASA Graphics Standards
Manual crossed with an IC datasheet — white ground, black rules, Helvetica,
NASA Red (`#FC3D21`) used only as a signal.

The site is **bilingual**: English at `/en/`, German at `/de/`. Neither language
holds the bare root — `/` redirects to the default language.

```
spaceadler.com/
├── content/                 the words — one file per language, side by side
│   ├── _index.{en,de}.md    home: headline, lede, OPERATING ENVELOPE box
│   ├── about.{en,de}.md     standing page — carries contact + the resumes
│   ├── status.{en,de}.md    standing page — what I'm working on now
│   ├── hardware.{en,de}.md  standing page — the stack
│   ├── missions/            case studies  → /en/missions/ · /de/missions/
│   └── telemetry/           running log   → /en/telemetry/ · /de/telemetry/
├── i18n/
│   ├── en.toml              every UI string that is not page content
│   └── de.toml              same keys, German
├── layouts/
│   ├── index.html               home
│   ├── _default/                baseof · single · list
│   ├── missions/list.html       payload manifest
│   ├── partials/
│   │   ├── specbox.html         front matter → specification table
│   │   ├── tabular-list.html    the index rows, shared by all three listings
│   │   └── crosslang-pages.html section listing across languages
│   └── shortcodes/              resume · contact · figure-spec
├── static/
│   ├── css/                  style.css (site) · intro.css (intro sequence)
│   ├── files/                resume PDFs go here
│   ├── img/                  pfp.png · alt-pfp.png
│   └── media/                apollo11.mp4 · intro-clip.mp4 · apollo-comms.mp3
├── scripts/cut-intro-clip.sh re-cuts the intro clip
├── hugo.toml                 site config — languages, doc ID, intro, resume, social
└── Dockerfile                build (Hugo) + serve (nginx), port 1234
```

## 1. Writing

**A new log entry** — write it twice, once per language:

```bash
hugo new content telemetry/my-new-post.en.md
hugo new content telemetry/my-new-post.de.md
```

**A new case study:**

```bash
hugo new content missions/project-name.en.md
```

Both land as `draft = true`. Flip it to `draft = false` when you want it live.

The standing pages — `about`, `status`, `hardware` and `_index` (home) —
are edited in place, never recreated.

**Translations are matched by filename.** `spacetetris.en.md` and
`spacetetris.de.md` are one document in two languages; Hugo pairs them by the
part before the language code. Files sit next to each other rather than in
`content/en/` + `content/de/` trees, so `ls content/missions/` tells you at a
glance what has not been translated yet.

**`/about/` is not in the navigation.** The wordmark in the masthead is the only
route to it, which is the convention the layout imitates: a datasheet names its
issuer at the top, and you click the name to learn who that is. Adding it back is
one line in the `$nav` slice in `layouts/_default/baseof.html`.

**URLs are the same in both languages** — `/en/missions/` and `/de/missions/`. The
paths are aerospace nomenclature, not English prose, and keeping them identical
means the language switch always has somewhere to land.

### When a post exists in only one language

That will happen. The rule here: **it is listed in both languages, marked, and
linked to the version that exists** — a `nur EN` badge on the German index,
pointing at the English page.

Nothing to configure; it is automatic. The other two options were both worse.
Hiding it leaves a visitor looking at an empty index while the work plainly
exists. Falling back to English text under a German heading just looks broken.

## 2. The spec box

Document pages open with a specification table in the left rail, built from
front matter. Standard rows — **status, date, section, language, tags, reading
time** — are derived automatically, and their **labels** are translated; the
**values** come from the content file, so each language writes its own.

**Missions and telemetry use those automatic rows and nothing else.** That is
deliberate: the box is the same shape on every case study, so a new one is
plug-and-play rather than a fresh vocabulary each time. Section and language
rows only appear on pages that sit in a section, which is why `/about/` does not
show a Language row next to "Languages, spoken".

Standing pages may add their own rows with a `spec` array, which is how the home
page and `/about/` build their OPERATING ENVELOPE:

```toml
+++
title = "About"
specTitle = "Operating Envelope"
spec = [
  ["Discipline", "Computer Engineering"],
  ["Languages",  "C · C++ · VHDL · RISC-V and x86 Asm · Python"],
  ["Standards",  "MISRA C:2012 · BSSC(2000)1"],
]
+++
```

It is an **array of pairs, not a table**, because a TOML table would be
re-sorted alphabetically and a spec sheet reads in the order you wrote it.

**Three front-matter switches control the box:**

- **`hideSpec = true`** suppresses it entirely. Nothing uses it now, but the rail
  disappears while its column does not: the prose still starts on column 2, so
  such a page lines up with every other page rather than starting 250px further
  left and reading as a different layout.
- **`hideDocRows = true`** drops the three document-identity rows: ISSUE DATE,
  SECTION and LANGUAGE. `/` and `/about/` both set it, because their box is the
  OPERATING ENVELOPE — it describes a person, not a document, so a file date and
  a sheet language are the wrong facts to print there, and a LANGUAGE row would
  sit directly beside "Languages, spoken" and read as part of that answer. The
  two boxes must also stay identical to each other.

  A page with no section prints its own title in the SECTION row: `/status/`
  reads `Status`, because a standing page is its own section rather than a
  member of one.
- **`eyebrowLink`** turns the eyebrow into a link. Not a spec-box switch, but it
  lives in the same front matter: `/resume/` sets it to `about/` so the label
  leads back rather than printing `DOCUMENT`.
- **`statusLabel`** renames the first row. `/status/` sets
  `statusLabel = "currentFocus"`, so the same row that prints STATUS on a
  mission prints CURRENT FOCUS there. The value still comes from `status`.

**Reading time is not in the box.** It sits in the document-control footer,
because it describes the sheet rather than the subject — the box is ratings, the
footer is provenance.

Values may contain HTML, which is how a spec row can carry a link. Use TOML
single-quoted strings so the inner quotes survive:

```toml
['Origin', '<a href="https://github.com/spaceadler">github.com/spaceadler</a>'],
```

No row uses this at the moment. The home page's old Origin row pointed at the
Gitea mirror and went out with it.

`specTitle` renames the box (the home page calls its own OPERATING ENVELOPE).

`summary` is worth setting on anything you want listed well — index rows fall
back to an auto-generated summary, truncated, when it is missing.

**Dates stay ISO (`2026-08-15`) in both languages.** It is language-neutral, it
needs no locale logic, and it is what engineering documents actually print — so
it is more on-brand here, not a compromise.

## 3. Shortcodes

**Figures with technical captions.** Numbering is automatic unless you set it:

```
{{< figure-spec src="/img/uart-fsm.png"
                alt="Four-state UART transmitter FSM"
                number="1.2"
                caption="Transmitter state machine. Reset arm omitted." >}}
```

**Contact block.** Reads `[params.social]`; no arguments:

```
{{< contact >}}
```

**Resumes.** Reads `[[params.resume]]`; the tab matching the page language opens
first, and `lang=` overrides that:

```
{{< resume >}}
{{< resume lang="en" >}}
```

Markdown tables need no shortcode — they are already styled as electrical
characteristics tables, and scroll horizontally rather than breaking the grid.

## 4. Resumes

Drop the PDFs in `static/files/`:

```
static/files/resume-en.pdf      English
static/files/resume-de.pdf      Deutsch
```

The filenames come from `[[params.resume]]` in `hugo.toml` — an **array of
tables, in tab order**. Adding a third (a Swiss CV, say) is four lines there and
no template change:

```toml
[[params.resume]]
  code  = "DE-CH"
  lang  = "de"
  label = "Deutsch (CH)"
  file  = "/files/resume-de-ch.pdf"
```

Three behaviours worth knowing, all deliberate:

- **Both languages are offered on both language editions of the page.** A
  German-speaking recruiter may specifically want the English CV. The page
  language only decides which tab opens first, and that is resolved at build
  time, so there is no flash of the wrong panel.
- **A missing file is not a build error.** The panel prints the path it is
  waiting for, so a half-finished page tells you what it wants.
- **Every panel carries a download link.** Most mobile browsers refuse to
  render PDFs inline; without the link they would show an empty rectangle.

### Check the metadata every time you export

The visible page is not the whole file. A PDF carries a properties block, and
Word writes your account name into it:

```bash
pdfinfo static/files/resume-de.pdf | grep -i author
strings static/files/resume-de.pdf | grep -ic <surname>
```

Both must come back empty. **Run this after every export**, because the name
lives in the `.docx` and each export writes it again. The fix is Word's Document
Inspector, not a PDF tool — see the warning at the top of this file for why
Ghostscript is the wrong answer.

The PDFs are gitignored, so this never reaches the repository. It reaches
visitors, which is worse: a public site is crawled and archived.

Keep the web copies truncated. Name, email, education, skills, projects. No
phone, no postal address, no date of birth, no photograph, and no link to a
profile under a real name.

## 5. Contact details

`[params.social]` in `hugo.toml` feeds the `{{< contact >}}` block. It renders
two rows: **Git** and **Email**. The Git row carries the GitHub
mirror and the self-hosted Gitea origin together — they are one answer to one
question, "where is the code", not two. Addresses print bare; the scheme and any
`www.` are stripped for display and kept in the link.

A row is never silently dropped — an empty value renders as one of two things:

- **pending**, if `<key>Pending = true` is set beside it. A deliberate gap. That
  is what `email` is on right now, held for a `spaceadler.com` address.
- **`not set — add params.social.<key>`**, otherwise. Missing config, named so
  the fix is obvious.

## 5b. The COMM loop

The `[ COMM ]` toggle in the masthead plays the Apollo 11 air-to-ground loop, and
it is meant to feel like a **live downlink rather than a file**: arm it in Tokyo
and in Berlin at the same moment and you hear the same second of audio.

That is arithmetic, not a stream. Before playing, the script seeks to
`(now − epoch) mod length`, so wall-clock time alone decides the playhead and the
loop has notionally been running since lift-off whether or not anyone is
listening. Config lives in `[params.comm]`:

```toml
[params.comm]
  src    = "/media/apollo-comms.mp3"
  length = 4448.836          # must match the file
  epoch  = "1969-07-16T13:32:00Z"
```

**`length` must match the audio.** It is `ffprobe`'s duration for the current
file; the mp3 is CBR 128 kbps, so the seek lands frame-accurate. Replace the
audio and this number has to change with it.

A genuine server-side stream — icecast, or ffmpeg piping into a second container
— would also work and would not depend on the visitor's clock. It was not done
because it means another daemon in the compose file for an effect that
subtracting two timestamps already achieves. Revisit only if clock skew ever
turns out to matter.

Playback still needs nginx to answer byte-range requests so the player can seek
into a 71 MB file; it does by default.

## 6. Languages

Two things define a language: a block in `[languages]` in `hugo.toml`, and an
`i18n/<code>.toml` holding the UI strings. Page content comes from the
`.<code>.md` files.

**Keep `i18n/en.toml` and `i18n/de.toml` key-for-key identical.** A key missing
from one falls back to the default language silently, which is exactly the kind
of gap that survives for months.

One string deliberately does **not** translate: **Armstrong's line** in the
intro. It is a historical utterance; translating it would be strange. Only the
attribution changes (`20 July` → `20. Juli`).

### On adding Swiss German

The config supports it — a `[languages.de_CH]` block and an `i18n/de_CH.toml`.
**Think before you do.** What Swiss employers read professionally is Swiss
Standard German, not Schweizerdeutsch, and on a page about FPGA timing closure
the delta from de-DE is close to zero: no ß, a little vocabulary. You would be
maintaining a third copy of every post forever for a ~3% difference.

Where Swiss convention genuinely differs is **the CV itself** — structure,
photo, references. That is a PDF, so add a third resume tab (§4), not a third
site. Revisit the locale only if real Swiss traffic shows up.

## 7. The intro sequence

**It plays when the reader clicks the portrait in the masthead**, and at no
other time: ASCII wordmark → an arming prompt → the Apollo 11 clip → fade back to
the site. Skippable with the button or <kbd>Esc</kbd>.

**The navigation happens first, the sequence second.** Clicking the portrait
loads `/about/` and the overlay opens on top of it, so skipping the transmission
leaves the reader on the page they were already going to. The earlier order
played the sequence in place and redirected when it finished, which answered a
skip with a page load — the site overruling the reader at the exact moment they
asked it to stop.

`data-after` on the trigger is therefore where the click *goes*, not where it
ends up. The intent crosses the navigation in `sessionStorage` under
`sa-intro-pending`, read and removed on arrival: a query string would have put a
variant of the `/about/` URL into history and into anything the reader copies out
of the address bar. Storage access is guarded, because it throws rather than
returning `null` when cookies are blocked; if the write fails the sequence falls
back to the old play-then-navigate order rather than being lost. Clicking the
portrait while already on `/about/` replays it in place with no navigation at all.

It used to autoplay on the first visit of a session, gated on `sessionStorage`.
That was wrong in both directions: a returning visitor could not replay it, and a
first-time visitor could not decline it. The portrait is now the only trigger, so
the session gate is gone, and `prefers-reduced-motion` no longer suppresses the
sequence either — somebody who clicks a play control has asked for motion. The
setting still governs the transitions, which is `intro.css`'s business.

The portrait is a real `<button>` with no chrome of its own, so it is reachable
by keyboard and announced as a control rather than being a click handler bolted
to an `<img>`. Closing the sequence resets every element, so a second click
replays it instead of showing the last frame.

**The arming prompt exists for a technical reason, not a dramatic one.**
Chrome, Safari and Firefox all block audible autoplay on page load. Without a
click or keypress the clip would be forcibly muted or refuse to start, so the
gesture the browser demands is built into the sequence. The quote is also
printed as a caption, so the moment survives a muted playback.

**To move or resize the clip window**, re-cut it — no template change:

```bash
./scripts/cut-intro-clip.sh 62.0         # start at 62.0s, default length
./scripts/cut-intro-clip.sh 62.0 15.0    # start at 62.0s, run 15.0s
```

It carves `static/media/intro-clip.mp4` out of the full `apollo11.mp4` montage
(137 s). Cutting it keeps the intro to a few hundred KB instead of loading
7.7 MB before first paint. Requires `ffmpeg`. **Currently cut at 62.0 s for
15.0 s** (≈592 KB).

The failsafe that closes the overlay if the video never fires `ended` reads the
clip's own duration, so a longer re-cut does not get truncated by it.

Caption text lives in `i18n/*.toml` (`introQuote`, `introAttribution`), not in
the config. To drop the intro completely, set `enable = false` under
`[params.intro]` in `hugo.toml`.

## 8. Local preview

```bash
hugo server -D          # -D renders drafts too
```

Then open <http://localhost:1313/en/>. `/de/` for the German site; `/` redirects.

Hugo is not installed on the server, so build with the container instead and
serve the result with anything:

```bash
docker compose run --rm build            # writes ./public
cd public && python3 -m http.server 8080 # http://localhost:8080/en/
```

## 9. Deploying

Two containers, and the split is the point:

```
build   the Hugo toolchain. One-shot: writes ./public and exits.
web     nginx:alpine, serving ./public read-only on 1234. Long-running.
```

```bash
docker compose up -d              # start nginx (once, then it stays)
docker compose run --rm build     # rebuild after editing content
```

Operational detail — NPM fields, SSL, DNS, the first commit — lives in
**INSTRUCTIONS.md**, not here. This file is about the site; that one is about the
machine.

There was an experiment in between where the image did not serve at all and NPM
was to serve `./public` directly. That was a mistake and it is recorded here so
nobody repeats it: **a static site is files, and files do not listen on a port.**
Every other service in the homelab ships its own web server — Bookstack, Immich
and Paperless all do, they just do not make you think about it. Removing nginx
did not simplify anything, it moved the job into the proxy and made a mount and a
`root` directive necessary where a port had been enough.

What survived from that rework is worth keeping:

- **The image is the toolchain, not the site.** Source is bind-mounted rather than
  copied, so a content edit needs no image rebuild. `docker compose build` only
  to move Hugo versions.
- **The contact email is container environment, not a build arg.** Strictly
  better: build args are recorded in image metadata and readable via
  `docker history`, so the old arrangement leaked the address to anyone who could
  inspect the image. Now it exists for the length of one `hugo` run.
- **A rebuild is a file write.** nginx serves the new files on the next request:
  no image build, no restart.
- **`build` sits behind a `tools` profile**, so `up -d` does not start it as a
  service and then report that it exited. `run --rm build` is how to invoke it.
- **Hugo writes to `/site/public`.** Pointing `--destination` at its own bind
  mount fails: Docker creates a missing mount source as root, and Hugo then
  cannot set timestamps on it as uid 1000.

`nginx/static.conf` is the only nginx config in this repo and it does exactly two
things, both of which are a file server's own business rather than a proxy's: use
the 404 page Hugo built, and send `Cache-Control: no-cache` on HTML so a content
edit is never hidden behind a stale copy. No TLS, no virtual host, no rewrite.
Delete it and the mount for it and nginx falls back to its own default — the site
still serves, you just lose those two.

### The image is host-agnostic — keep it that way

One build must serve correctly from a bare IP, from behind the proxy, and from
the live domain, with no rebuild in between. That holds because
every in-page URL is generated relative — `relURL`, `relLangURL`,
`RelPermalink` — and never from `baseURL`.

`baseURL` is still set to the real domain, because three things genuinely
require an absolute URL and are all machine-facing: `sitemap.xml`, the RSS
feeds, and the `hreflang` alternates in `<head>`. None of them can send a
browser anywhere.

The one trap here has already been sprung once. `defaultContentLanguageInSubdir`
makes Hugo generate an **alias page at `/`** pointing to the default language,
and Hugo's built-in alias template writes that redirect using `.Permalink` —
absolute, `baseURL`-derived. The result was that opening the site by IP or
hostname bounced you to `https://spaceadler.com/en/`, i.e. off the box entirely,
whether or not the domain resolved. `layouts/alias.html` overrides that template to use
`.Page.RelPermalink` instead. **Do not delete that file**, and if you add
`aliases` to any page's front matter, they route through it too.

To check the root redirect after a change:

```bash
grep -o 'http-equiv=refresh content="[^"]*"' public/index.html
# want: 0; url=/en/        NOT: 0; url=https://spaceadler.com/en/
```

## 10. Housekeeping

- **`public/` is build output.** It is regenerated on every build and should
  never be hand-edited. If you ever see stale section names in there, it is a
  leftover from an older build, not a live route. `.dockerignore` keeps it out
  of the build context so a stale copy can never reach the image.
- **`apollo-comms.mp3` is 71 MB.** The COMM toggle loads it with
  `preload="none"` and no autoplay, so it is fetched only when someone actually
  turns it on. Do not add `autoplay` back — it would put 71 MB on every page
  load.

## 11. Adding a profile picture

Images live in `static/img/`. `pfp.png` is the one in the masthead; swap the
file or change the path in `layouts/_default/baseof.html`.

## 12. House style — ASD-STE100

**The prose on this site is written to ASD-STE100 Issue 9** (Simplified
Technical English, the ASD controlled language for aerospace documentation). That
covers page bodies, the front-matter `title` / `summary` / `lede`, and the
full-sentence strings in `i18n/*.toml`. A new log entry written in ordinary prose
will read as a different site, so write it in STE from the start.

There are two exceptions, both at the end of this section. They are the only two.
A third one needs the same kind of argument, made in writing, before it ships.

The rules that do the most work:

- **No `-ing` forms.** No gerunds, no present participles. "a blocking sleep"
  becomes "a sleep function" and "Currently focusing on X" becomes "My current
  work is X". A past participle used as an adjective is allowed.
- **Simple tenses only** — simple present, simple past, simple future.
- **Active voice.** The thing that acts is the subject.
- **One sentence, one idea.** 25 words maximum for descriptive text, 20 for a
  procedure.
- **Keep the articles.** "the state logic", not "state logic".
- **One term per concept, always.** Do not reach for a synonym for variety; if it
  is a "layer" on one page it is a "layer" on every page.
- **No idioms, no metaphors, no jargon.** This is what removed "earn your
  abstractions", "on the bench", and "a dump of my repositories".
- Technical names and technical verbs (FPGA, VHDL, state machine, compile) are
  permitted by the spec and need no simplification.

Two limits, both deliberate:

- **The German pages cannot conform.** STE100 is an English-only specification.
  `*.de.md` follows the same discipline so the two languages stay parallel, but
  that is house style, not conformance — do not claim otherwise.
- **Word-level conformance is unverified.** The approved-word list is a licensed
  ASD document. The writing rules above are applied and checked; individual words
  are not certified against the dictionary. A checker such as HyperSTE would
  close that gap.

Two further rules, both absolute:

- **Never capitalize a `space*` name.** It is `spacetetris`, `spaceadler`,
  `spacebudget`. Not `SpaceTetris`. This holds in page titles, in prose, and in
  the worked examples inside template comments.
- **No em dashes in user-visible text.** Reword the sentence rather than swap in
  a comma or a colon and call it done. Code comments in `layouts/` and
  `hugo.toml` are not published and are exempt.

**Two exceptions, on purpose.**

**1. `introQuote` in `i18n/*.toml`** is Neil Armstrong's Apollo 11 line. It is a
quotation, and quotations are never rewritten. It does carry one editorial mark:
"one small step for **[a]** man". The audio evidence for that article is
genuinely contested, and the bracket is the standard way to show a disputed
reading instead of quietly picking a side.

**2. `content/telemetry/hello-world.*`** is a personal account, and it is written
in ordinary English. STE100 is a specification for maintenance documentation: it
removes idiom, metaphor and the first-person register, which is most of what a
personal history is made from. The same page in STE states the same facts and
reads as a list of credentials instead of as a story, which is the one thing the
site has nowhere else.

Three limits keep that exception contained:

- **The body only.** `title`, `summary` and `tags` stay in STE, because they
  print in the telemetry index beside fields from documents that do conform.
- **The two absolute rules below still hold** — no capitalized `space*` names, no
  em dashes. Those are typography, not controlled language, and the page follows
  them.
- **The entry carries a date.** A log entry says what was true on one day, so it
  never becomes a standing claim that somebody has to maintain. The standing
  pages — `about`, `hardware`, `status`, home — get no such exception.

`hello-world.de.md` follows the same register, for the reason in §6: the two
languages stay parallel or neither one is trustworthy.

A rough check that catches most violations before a commit:

```bash
grep -nE '\b[A-Za-z]+ing\b' content/*.en.md content/**/*.en.md   # gerunds
grep -nE '\b(is|are|was|were) [a-z]+ed\b' content/**/*.en.md     # passive
```

Both over-report — "engineering" is a technical name, "is not complete" is not
passive — so read the hits, do not trust the count. `telemetry/hello-world.en.md`
will light up on every line and is meant to; exclude it, or you will train
yourself to ignore the output.

## 13. The document-control footer

Four cells, all of which vary per page — that is the rule for earning a slot
there. `Document` and `Revision` used to sit here too and were removed: they
printed the same constant on every sheet, which is decoration, not document
control. They still appear once in the masthead sub-strip, where a site-wide
identifier belongs.

| Cell | Value |
|---|---|
| Sheet | the page title, or `Index` on the home page |
| Reading | word count and reading time, moved down from the spec box |
| Build date | when the image was built, in the container's timezone (UTC) |
| Origin | a link to the content file behind this exact page |

**Origin resolves per page, not per site.** `/en/telemetry/` links to
`content/telemetry/_index.en.md`; the German edition of the same page links to
its own `.de.md`. It is built from `.File.Path`, so it follows a renamed or
moved file with no template change. Pages Hugo generates rather than reads from
disk — the taxonomy lists under `/tags/` and `/categories/` — have no `.File`
and fall back to the repository root.

Two params drive it, both in `hugo.toml`:

```toml
origin       = "https://github.com/spaceadler/spaceadler.com"
originBranch = "main"
```

**Set `origin = ""` and the whole cell disappears** rather than printing a link
that 404s. That is the correct state while the repository is private — a
published spec sheet citing a drawing nobody can pull is worse than one that
cites nothing.

`Build date` reads from `now` at build time, inside the container, which runs on
UTC. Between 21:00 and midnight local it therefore stamps yesterday's date. The
label is deliberately literal: it is the date of the build, identical on every
page, and it moves every time the image is rebuilt.

## 14. What a fresh clone does not contain

This repository is written to be publishable. Nothing tracked in it identifies
the author, and nothing tracked in it is large. That is not tidiness — **git
history is permanent.** A file that is committed once stays reachable forever,
even after a later commit deletes it, and even in forks and archives made in
between. Everything below is therefore kept out from the first commit rather
than cleaned up afterwards.

Four things are missing from a clone, and the site builds and serves correctly
without all four:

| Missing | Effect | Restore with |
|---|---|---|
| `.env` | contact rows print "not set" | `cp .env.example .env` and fill in |
| `static/files/*.pdf` | resume panels print the path they want | put the PDFs there |
| `static/media/apollo-comms.mp3` | COMM arms, then plays silence | `./scripts/fetch-media.sh` |
| `public/` | nothing; it is build output | any build |

### Contact details are injected, not committed

`params.social.email` is an empty string in `hugo.toml` and stays that way.
The real value lives in `.env`, which is gitignored, and reaches the build as a
build arg:

```
.env  ->  docker-compose build args  ->  ENV in the builder stage  ->  Hugo
```

Hugo maps `HUGO_PARAMS_SOCIAL_<KEY>` onto `params.social.<key>`, so no template
knows this is happening and the built site is identical either way.

`github` is *not* treated this way and stays in the config. It is a handle, not
a person.

**There is no LinkedIn row at all**, and that is the point. Nothing public —
not the site, not the repository — names the author or links to a profile that
does. The join between the person and the handle happens in a job application,
privately, one company at a time. A company that receives one knows; a stranger
who finds the repository does not.

One caveat on the mechanism: build args are recorded in the image's own
metadata, so `docker history` on the built image shows them. That is fine while
the image is built and kept on one machine. **Push that image to a public
registry and this is the wrong mechanism** — use BuildKit secrets instead.

### Resumes are never committed

A CV is the highest-PII artifact in the project: phone number, postal address,
often a date of birth, and on a German *Lebenslauf* traditionally a photograph.
The live site serves them; git never sees them.

Keep the web copy truncated on purpose: education, skills, projects, languages
— and the spaceadler address as the only contact. No phone, no postal address,
no date of birth, no photograph, and no link to a profile under a real name,
which would undo everything above in one line. Send the full version directly
to anyone who asks. A PDF on a public site gets crawled, cached and archived,
and repository privacy has no bearing on that whatsoever.

### Before the first commit

```bash
git config user.email "<id>+<username>@users.noreply.github.com"
```

Then turn on **Block command line pushes that expose my email** in GitHub's
settings, so a differently-configured machine cannot undo it later. The author
email on a commit is the part of this that no `.gitignore` can protect.

## 15. The masthead controls

Three reader controls sit at the right-hand end of the sub-strip, and they are
one component: `.substrip-btn` gives all three the same face, size, tracking and
uppercasing, inherited from `.masthead-substrip`. Only colour and the underline
are set per control.

```
HARDWARE-SOFTWARE CODESIGN · SYSTEMS ARCHITECTURE   DOCUMENT SA-001   [EN] [LIGHT] · [SEARCH] [TAGS] · [COMM: OFF]
```

The two `·` separators group them three ways: what this sheet **is** (language,
theme), how to reach **another** sheet (search, tags), and the transmission,
which is its own thing. They are `aria-hidden`, so assistive technology gets five
controls rather than five controls and two dots.

Each prints its **current state** and moves to the next one, which is why they
read consistently: `[EN]` means "this page is English", not "click for English".

### Language

**One control, not a list.** It prints the current language and links to the
next one, taken cyclically from `hugo.Sites` — so adding a third language needs
no change here. It stays an `<a>` rather than a `<button>`, which keeps
middle-click, open-in-new-tab and no-JavaScript working. The `aria-label` says
"Switch to Deutsch", because a link reading `[EN]` that navigates to German is
otherwise incoherent to a screen reader.

### Theme

**Three states, not two.** With no stored choice the operating system decides
and the button follows it live; once the reader chooses, their choice wins in
*both* directions. That is what the guard in the stylesheet buys:

```css
@media (prefers-color-scheme: dark) {
    :root:not([data-theme="light"]) { ... }
}
:root[data-theme="dark"] { ... }
```

Without `:not([data-theme="light"])`, choosing light on a machine set to dark
would silently do nothing. The dark token list is written twice on purpose —
plain CSS cannot share one declaration block between a media query and an
attribute selector. **Change one, change both.**

Two things about the implementation that look odd and are not:

- **The script is inline in `<head>`**, before the stylesheet. It has to be.
  Deferred, or moved to the end of the body, and every page load flashes the
  wrong theme before correcting itself.
- **The button ships `hidden`** and JavaScript reveals it. The label depends on
  the active theme, which only the browser knows, so a server-rendered label
  would be wrong half the time — and a corrected label is its own flash. It also
  means a reader without JavaScript never sees a control that cannot work.

### Search

`[SEARCH]` opens an inline panel below the sub-strip that pushes the page down,
rather than a modal over it. A datasheet has no pop-ups, and an inline panel needs
no focus trap, no scroll lock and no backdrop to get right. <kbd>/</kbd> opens it,
<kbd>Esc</kbd> closes it.

The index is `layouts/index.json`, emitted per language via `[outputs]` in
`hugo.toml` — so `/en/index.json` carries the English documents and `/de/` the
German. It is fetched on the first keystroke and kept for the session. Built from
`RegularPages`, so it holds documents and standing pages and not the listings,
which have nothing of their own to find. Field names are one letter because the
file is downloaded, not read.

Ranking is title > tag or summary > body, and matching is plain substring.
Deliberately not fuzzy: on a set this size a typo-tolerant ranker surfaces noise
faster than it rescues a typo.

### COMM

Moved out of the navigation into this group. Its live state is the same accent
plus underline the other two use, rather than the filled box it had in the nav —
a boxed control in a row of plain ones read as a different species, and the box
made the strip taller. See §5b for how the loop itself works.

### Layout

The sub-strip order is **tagline, document identifier, controls**, and source
order drives both layouts. Below 620px all three take `flex-basis: 100%` and
stack into three rows, so reordering the desktop strip reorders the stacked
version automatically. The tagline alone gets `white-space: normal` so it can
use a second line; the other two stay `nowrap`, which is what stops
`DOCUMENT SA-001` breaking mid-field.

### Text selection

`::selection` paints the accent with `--accent-ink` on top, so selected text
comes up in NASA Red in both themes. Selecting text is the reader marking
something, which is what the accent is for.

## 16. Housekeeping traps

Three things in this repo have bitten once each. All three failed *silently*.

**`hugo.toml` sub-table ordering.** Every plain `key = value` under `[params]`
must appear **above** `[params.progress]`, `[params.intro]` and `[params.comm]`.
TOML assigns bare keys to the most recent table header, so a key added below one
of those becomes `params.progress.origin` instead of `params.origin`. That is
exactly how the footer's Origin cell vanished: `site.Params.origin` evaluated
empty and the `{{ if $origin }}` guard hid the cell, with no error.

**`grid-column` and the mobile collapse.** `.doc-body-norail` sits in column 2
so a page with no rail still lines up with every other page. The `.doc` grid
collapses to a single column below 860px, where `grid-column: 2` would create an
implicit second column and push the text off the layout — hence the reset in that
media query.

**Monospace metrics are not portable.** `MISRA C:2012 · BSSC(2000)1` is 26
characters at 7.32px per character, which overran a 210px rail by 1.5px and
wrapped. The fix was a font-size step on `.specbox dd`, not a wider rail: SF Mono
on a Mac is not DejaVu on this Pi, and a fix with 2px of margin wraps again on
someone else's machine. There is about 9px of headroom now.

## 17. Nginx Proxy Manager

Moved to **INSTRUCTIONS.md**, so there is one copy of it rather than two that
drift. Short version: the container serves plain HTTP on 1234 like every other
service in the homelab, so NPM just proxies to it. No volume mounts into NPM, no
custom `root`, and nothing needed in the Advanced tab — `nginx/static.conf`
already handles the index, the 404 and the cache header.

## 18. Render hooks

Three of them, in `layouts/_markup/`. They are how markdown gets house styling
without a shortcode at every call site.

### Code listings — `render-codeblock.html`

Wraps every fenced block in a figure with a header strip naming the file or the
language, and a copy button. A fence can name its file, which is what makes a
listing citable:

````
```c {file="tetris.h"}
static uint8_t grid[20][10];
```
````

**The hook must repeat `noClasses = false` in its `transform.Highlight` call.**
That function does not inherit `[markup.highlight]` from `hugo.toml`, and without
the override it silently reverts to Monokai written **inline** — a dark slab, and
inline styles outrank the stylesheet, so no amount of CSS fixes it. This was
caught in a screenshot, not in the markup.

The palette lives in `style.css` as Chroma classes and is near-monochrome on
purpose: weight and italics carry the syntax, and the accent marks only literals,
which are what a reader scans a listing for. A ten-colour theme would put more
colour in one code block than the rest of the site uses in total.

The copy button ships `hidden` and the script reveals it only when
`navigator.clipboard` exists. No clipboard API, no button — rather than a control
that cannot work.

### Tables — `render-table.html`

Wraps every markdown table in `.table-scroll`, and drops a header row that is
entirely empty.

**Scrolling belongs to the wrapper, not the table.** `.content > table` used to
carry `display: block; overflow-x: auto` so a wide table could scroll. It could,
but `display: block` stops it laying out as a table: rows size to their content
while the box stretches to 100%, so every rule and every zebra band stopped short
of the border. The wrapper scrolls; the table stays a table.

A header row is dropped when every cell in it is blank. Markdown needs the
`| | |` line to make a table at all, and rendering it produces a black strip with
no labels in it.

### Aliases — `layouts/alias.html`

Not in `_markup/`, but the same idea. See §9 for why it exists and why it must
not be deleted.

## 19. Tags

Every tag chip is a link, on the sheet and in the index rows. The chain is:

```
a sheet  →  [PHILOSOPHY]  →  /tags/philosophy/  →  [TAGS]  →  /tags/
```

`layouts/_default/term.html` lists the documents carrying one tag, in the same
tabular form the telemetry and mission indexes use — so a tag reads as a section
you assembled yourself. It uses `.Pages` rather than the crosslang partial,
because a taxonomy is already built per language.

`layouts/_default/terms.html` lists every tag ever used, sorted **by count**
rather than alphabetically: a tag index is more useful as a map of where the work
actually is. Terms are not content pages, so its rows are written out in the
template, but they reuse the `tabular-*` classes so the two listings are the same
object visually.

Before this, the taxonomy pages existed and rendered and **nothing on the site
linked to them.** Hugo builds them whether or not you use them; a chip that is a
`<span>` is a dead end.

## 20. The HTML resume

`/en/resume/` and `/de/resume/`, linked from `/about/` beside the PDF tabs.

Built from the common denominator of the two PDFs plus `/about/`. It exists for
two reasons: a PDF reads badly on a phone, and a web page carries no document
properties to leak — which is the failure mode described in the warning at the
top of this file. Neither reason is stated on the page itself; a document that
explains why it exists is a document with nothing to say.

Rows come from the `cv-entry` shortcode, which emits a `tabular-row`, so a CV
entry and a log entry are the same object on the page.

**The eyebrow links back to `/about/`** instead of printing `DOCUMENT`. That is
`eyebrowLink` in the front matter, supported by `single.html` — any page can point
its eyebrow somewhere, the way a term page points back at the tag index. On a
sheet that expands another sheet, saying where it came from beats naming its kind.

**The PDFs remain the version to send with an application.** This page is for
somebody who arrived at the site and wants to read rather than download. Keep the
two in step: they currently disagree about German, which says `C1` here and `B2`
in both PDFs.
