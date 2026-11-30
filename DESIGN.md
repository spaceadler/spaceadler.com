# spaceadler.com — Design

What the site is for, and what it is not allowed to do. README.md says how to
run it; this file says why it looks the way it does, so a change can be judged
against something rather than argued about from taste.

---

## 1. What the site is

A log of long technical write-ups under the name I use everywhere online:
finished projects (Mission), designs still being decided (RFC), and everything
else (Note). It is not a CV and not a portfolio page. Everything about the
person behind it lives somewhere else; this site is the work.

Until 2026-12-01 it was laid out as a NASA spec sheet (the 1975 Graphics
Standards Manual crossed with an IC datasheet): a specification box on every
page, a document-control footer, a masthead strip of five controls, an Apollo
11 intro sequence and an air-to-ground audio loop. It held together, but it
was a lot of furniture around a few long posts, and the furniture was what a
reader noticed first. The redesign keeps one NASA nod, the Apollo 11 patch and
NASA red, and gives everything else to the reading.

---

## 2. The house rules

### The post is the page

A post is a single column about 46rem wide, the width a long paragraph reads
best at. Nothing sits beside it. The header, the footer and the lists of
entries are wider (60rem), so a list can show the date, the title, the summary
and the tags on one row.

### Three registers, each with one job

- **Serif** (Charter, or the closest system serif) for prose: posts, summaries, the lede.
- **The system sans** for the interface: the header, headings, tables, captions.
- **Mono** for anything that is data: dates, tags, code, figure labels, diagram text.

A word in the wrong register is the easiest way to break the look.

### Red is a signal

NASA red (`#FC3D21`) marks the top rule of the header, the active tab, the `#`
in front of a tag, quotes, and the literals in a code listing. Links use a
darker shade of the same red (`--link`) so body text stays readable. Nothing
else gets colour.

### No external requests

No webfont, no CDN, no analytics, no framework. The fonts are system fonts,
the diagrams are inline SVG drawn in the site's own tokens, and the only
script on a page is the theme button and the copy buttons. A site whose posts
are about building each layer yourself should be built that way too.

---

## 3. Honesty is a design constraint

Every value the page prints is true and means something:

- A post's date is its front-matter date, in UTC.
- Reading time is Hugo's word count, not a guess.
- The footer's source link goes to the exact file behind the page.
- An untranslated entry is listed in both languages with a badge saying so,
  rather than hidden or shown under the wrong heading.
- The 404 says "Signal lost", which is routine comms phraseology. Apollo 1,
  Challenger and Columbia are deliberately not quoted.

---

## 4. The words

Every page is in my own voice: first person, conversational, asides in
parentheses. Whatever the voice, every claim matches the code it describes,
numbers are measured or absent, a `space*` name is never capitalized, and there
are no em dashes in anything a visitor reads.

---

## 5. The tokens

All colours live in `:root` in `assets/css/style.css`, written twice for dark
mode (media query and `[data-theme="dark"]`). Change them there, never inline.

| Token | Light | Dark | Use |
|---|---|---|---|
| `--bg` | `#ffffff` | `#0f0f12` | the page |
| `--bg-soft` | `#f6f6f4` | `#18181c` | code, diagrams, table heads |
| `--ink` | `#17171b` | `#ececf0` | text |
| `--ink-2` | `#3d3d45` | `#c6c6cc` | ledes, summaries |
| `--muted` | `#707079` | `#8d8d96` | dates, tags, captions |
| `--rule` | `#e3e3e6` | `#26262c` | separators |
| `--accent` | `#fc3d21` | `#fc3d21` | **signal only** |
| `--link` | `#c42b12` | `#ff7457` | links and code literals |

---

## 6. Applying this to something new

1. **Does it need a dependency?** If yes, it probably doesn't belong.
2. **Which register is it?** Prose, interface or data picks the typeface.
3. **Does it need colour?** Almost certainly not.
4. **If it prints a value, is the value true?**
5. **Does it help someone read a long post?** If it's furniture, leave it out.
