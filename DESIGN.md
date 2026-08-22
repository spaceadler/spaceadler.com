# spaceadler.com — Design

Why the site looks the way it does, and what it is not allowed to do.

README.md says how to run it, how to write for it, and how to deploy it. This
file says what it is *for*, so a change made in six months can be judged against
something rather than argued about from taste.

---

## 1. The reference

```
NASA Spec Sheet
Visual reference: NASA Graphics Standards Manual (1975) crossed with an
IC datasheet. Absolute clarity, strict grid, hairline rules, no ornament.
```

Two sources, fused on purpose.

The **NASA Graphics Standards Manual (1975)** — the Danne & Blackburn identity,
the "worm" era — supplies the typography and the discipline. Helvetica.
Uppercase labels on wide tracking. Rules of several weights doing structural
work rather than decorating. One signal colour, used sparingly enough that it
still means something when it appears.

The **IC datasheet** supplies the shape of a page. A datasheet opens with a
specification table before it says anything in prose, and closes with a document
control block telling you which sheet you are holding and where it came from.
That is a genuinely different page structure from a blog, and it is the one this
site uses.

Neither reference is followed to the letter. See §7.

---

## 2. The four house rules

These are stated at the top of `static/css/style.css`, which is the right place
for them. They are repeated here with the reasoning attached.

### Helvetica is the historically correct face

And it is a **system font**, so there is no webfont request and no CDN. The
1975 manual is set in Helvetica; using it is accuracy, not preference.

This is why the wordmark is not the NASA worm. Nasalization was wired up, tested
and removed: the mark is a *name*, not a logotype, and a licensed webfont would
have cost the site its "no external request" property to gain a lettering
effect. `spaceadler` in lowercase Helvetica is the honest version.

### Red is a signal, not a decoration

`#FC3D21` marks links, active state, text selection, the specification box
header, and literals inside a code listing. **Nothing else.**

The rule has teeth. A tint of the accent was once applied as a background across
every spec box; it looked fine and it was reverted, because spending the signal
colour on a large surface leaves nothing to signal with. A ten-colour syntax
theme was rejected for the same reason: it would have put more colour in one
code block than the entire rest of the site uses.

### Everything aligns to the grid

Nothing floats or centres arbitrarily. A two-column grid — a 210px metadata rail
and the content beside it — governs every document page.

Pages with no rail keep the column anyway. `/hardware/` and `/status/` leave
column one empty rather than spanning both, so the left edge of the prose is in
the same place on every page of the site. A page without a spec box should read
as the same layout minus a box, not as a different layout.

### It mimics paper, but it is not paper

Type scales with the viewport. Tables scroll inside their own container. Columns
collapse below 860px. The graph-paper background is a background image at 5%
alpha, so the `--paper` token still supplies the ground underneath it.

**Vintage accuracy never wins over legibility.** This is the rule that stops the
whole thing becoming cosplay, and it is the one to invoke when a change is
faithful to 1975 and bad to read.

---

## 3. The conceit: every page is a sheet

Not a post. A **sheet in a document set**. Almost every naming decision on the
site falls out of that one idea:

| On the page | What it is |
|---|---|
| The specification box | a datasheet's absolute-maximum-ratings table, built from front matter |
| `SHEET · READING · BUILD DATE · ORIGIN` | the document-control block in the footer |
| `ISSUE DATE` | when this sheet was issued, from the file's last commit |
| `DOCUMENT SA-001` | the document identifier, printed once in the masthead |
| `MSN-01` | part numbering on the mission index |
| `DOCUMENT` / `INDEX` / `HOME` | the eyebrow: a standing sheet, a listing of sheets, or the front of the set |
| `SIGNAL LOST` | the 404. Real comms phraseology for loss of contact |
| `OPERATING ENVELOPE` | the spec box on `/` and `/about/`, which describe a person rather than a document |

The controls read as instrument switches rather than links:

```
[EN] [LIGHT] · [SEARCH] [TAGS] · [COMM: OFF]
```

Each prints its **current state**, not the action it performs — `[EN]` means
"this sheet is English", the way a panel lamp reports rather than instructs. The
two separators group them: what the sheet *is*, how to reach *another* sheet, and
the transmission, which is its own thing.

---

## 4. The form is the argument

This is the part that matters most, and the part most easily lost in a redesign.

The site's thesis is **earning abstractions**: build the layer yourself, do not
reach for a library where the point was to understand what is underneath.

The site is built that way.

- No theme. Every layout in `layouts/` is hand-written.
- No webfont, no CDN, no analytics, no framework. **Zero external requests.**
- Static files served by nginx.
- Search is a JSON index and a substring match, not a service.
- The COMM loop is arithmetic — `(now − epoch) mod length` — rather than a
  streaming daemon, because subtracting two timestamps did not need a server.
- Diagrams are inline SVG that inherits the site's own tokens, not an image
  export and not a 1MB rendering library.

A portfolio claiming first-principles engineering while running a downloaded
theme and three CDN scripts refutes itself in the page source. **The design is
the evidence for the claim the writing makes.**

Any change that adds a dependency is not just a technical cost here. It weakens
the argument.

---

## 5. The discipline extends to the words

The prose is written to **ASD-STE100 Issue 9**, the controlled English used for
aerospace maintenance documentation: simple tenses, active voice, no gerunds, one
term for one concept, twenty-five words to a sentence, no idiom.

So the layout follows a 1975 standards manual, the page structure follows a
datasheet, and the language follows an aerospace writing standard. It is not a
NASA skin over ordinary writing — it is the same practice applied at three
levels, which is why it reads as coherent rather than as pastiche.

It costs something, and the cost was accepted knowingly. "Earn abstractions
before relying on them" is a metaphor and a phrasal verb, so it became "know each
layer before you use it", and eventually just "Welcome!". Controlled language has
no room for aphorism. See README §12 for the rules and the two limits — STE100
is English-only, so the German pages follow the same discipline without being
able to conform to a specification that does not exist for German.

One page departs from it, and the departure is the point. `/telemetry/hello-world/`
is a personal account of how I arrived at this work, and it is written in ordinary
English. The reason is the one that put it in telemetry rather than on `/about/`:
controlled language has no room for aphorism, and it has still less room for a
story. STE removes idiom, metaphor and the first person, which is most of what a
personal history is made from — the page would keep every fact and lose the thing
that made the facts worth reading.

What keeps that from being a hole in §5 is that it is contained and it is
declared. The body departs; `title`, `summary` and `tags` still conform, because
they print in the index beside documents that do. The two typographic rules still
hold. And the entry is dated, so it claims one day rather than claiming forever —
which is why a standing page could never take the same exemption. README §12
records it in full. An undeclared exception would be the failure; a declared one
is just a second rule.

---

## 6. Honesty is a design constraint

The least obvious property, and the most demanding one: **once a design claims to
be an instrument, every field on it is a claim.**

- `REVISION B` was removed. Nothing incremented it, so it printed a constant on
  every page — a document-control field that controlled nothing, on a site whose
  entire conceit is document control.
- `BUILD DATE` is named literally, because it is the date of the build and moves
  on every rebuild, and calling it anything softer would have implied it meant
  something about the content.
- `ISSUE DATE` reads the file's last commit, so a sheet dates itself instead of
  being kept honest by hand.
- The specification box refuses to render when it would have no rows, rather than
  printing a titled empty rectangle.
- The 404 uses `LOSS OF SIGNAL`, which is routine phraseology. Apollo 1,
  Challenger and Columbia are deliberately not quoted. A missing page is not
  worth invoking anybody's death over.

A field that looks like an instrument reading and is not one is worse than no
field at all. That test is the one to apply to anything new.

---

## 7. Where it deliberately departs from the reference

Faithfulness is not the goal; the fourth house rule outranks it.

- **The wordmark is not the worm.** It is lowercase Helvetica. See §2.
- **Dark mode exists**, which a 1975 print manual has no opinion about. The
  inversion keeps the same grid and the same red and swaps only the ground.
- **Nothing is centred**, including on mobile, where a print artefact would have
  reflowed differently.
- **Colour is theme-aware, not fixed.** `--ink` and `--rule` invert; `--accent`
  does not. Anything hardcoding black or white is a bug — it will be white-on-
  white for half the readers.

---

## 8. The system, concretely

Tokens live in `:root` in `static/css/style.css`. Change them there, never
inline.

### Colour

| Token | Light | Dark | Use |
|---|---|---|---|
| `--paper` | `#ffffff` | `#0d0d0f` | the ground |
| `--paper-tint` | `#f4f4f9` | `#17171b` | spec boxes, table zebra, code |
| `--ink` | `#000000` | `#f2f2f4` | body text and every rule |
| `--ink-muted` | `#55555f` | `#9a9aa4` | metadata, captions, secondary |
| `--rule-hair` | 28% ink | 30% ink | separators inside a component |
| `--grid-line` | 5% ink | 7% ink | the graph paper under the sheet |
| `--accent` | `#fc3d21` | `#fc3d21` | **signal only** |
| `--accent-ink` | `#ffffff` | `#0d0d0f` | text on an accent fill |

`--accent` is the same in both themes. That is the point of it.

### Type

Two registers, and only two:

- **`--font-sans`** — Helvetica. Prose, headings, the wordmark.
- **`--font-mono`** — everything that is *data*: spec box values, document
  control, the controls, index metadata, code, diagram labels.

The split is the system. Sans is what a person wrote; mono is what the document
records. A label in the wrong register is the most common way to break the look.

### Rules

| Token | Weight | Where |
|---|---|---|
| `--rule-heavy` | 4px | under the masthead, under a document head, above an index |
| `--rule-mid` | 2px | under an `h2`, under an active nav item |
| — | 1px | component borders, the sub-strip |
| `--rule-hair` | 1px at 28% | between rows inside a component |

Weight carries hierarchy. Four weights is the whole vocabulary; a fifth would
mean the first four had stopped being distinguishable.

### Grid

| Token | Value |
|---|---|
| `--sheet-max` | `1100px` |
| `--meta-col` | `210px` |
| `--gutter` | `2.5rem` |

Breakpoints: **860px** collapses the document grid to one column; **620px**
stacks the sub-strip into three rows.

---

## 9. Applying this to something new

In order:

1. **Does it need a dependency?** If yes, it probably does not belong. See §4.
2. **Which register is it — prose or data?** That picks the typeface. See §8.
3. **Does it need colour?** Almost certainly not. Weight, rule and spacing carry
   nearly everything here; the accent is spent already. See §2.
4. **Does it align to the existing grid**, or does it introduce a third
   alignment? See §2.
5. **If it prints a value, is that value true and does it change?** A constant in
   an instrument field is decoration. See §6.
6. **Write it in STE.** See §5.

The shortest version of all of it: **this site is a document, not a page, and it
is expected to behave like an instrument that means what it says.**
