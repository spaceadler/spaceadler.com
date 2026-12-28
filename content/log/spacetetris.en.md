+++
title = "spacetetris"
date = 2026-08-14T07:00:00Z
updated = 2026-12-29
summary = "Tetris in C, written twice. The second version follows JPL's Power of 10 and MISRA C, and this is how it's built, what its checks do when something is wrong, and what they still didn't catch."
# Was /missions/spacetetris/ until the Log replaced Missions and Telemetry.
aliases = ["/missions/spacetetris/"]
tags = ["Mission", "C", "MISRA"]
+++

spacetetris is a Tetris for the terminal, written from scratch in C. The first version was about making a game that works. For the second one I took the same game and made it follow two sets of rules for software that isn't allowed to fail, the [Power of 10](https://www.eecs.umich.edu/~imarkov/10rules.pdf) from NASA's Jet Propulsion Laboratory and MISRA C, which comes from the car industry. You can't see the difference when you play it, so this is about what's underneath.

I picked Tetris because it's small enough to keep in your head and still has a lot of rules about what happens when. And I picked C because I'd just done the hardware half of [nand2tetris](/en/log/nand2tetris/), and C is the first comfortable layer above assembly.

## Seven states

I drew the game before I wrote it. At any moment it's in exactly one of seven states, and the drawing says what has to happen before it moves on to the next one.

{{< diagram viewbox="0 0 760 330" caption="The seven states, as they are in version 2." alt="State machine with seven states. menu goes to game_start on the key 1. game_start shuffles the bag, spawns a piece and goes to block_fall, which moves the piece down every 30 frames and goes to block_stop when the piece is blocked below. block_stop locks the piece into the grid and goes to line_check, which sets a 15-frame lock delay and goes to tetriswait, or goes to game_over if the top row is still filled. tetriswait spawns the next piece and goes back to block_fall, or goes to game_over if the spawn is blocked. game_over goes back to game_start on the key y." >}}
<defs><marker id="st-arrow" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="5" markerHeight="5" orient="auto-start-reverse"><path class="arrow" d="M0,0 L10,5 L0,10 z"/></marker></defs>
<circle class="arrow" cx="80" cy="28" r="6"/>
<line x1="80" y1="34" x2="80" y2="58" marker-end="url(#st-arrow)"/>
<line x1="140" y1="80" x2="178" y2="80" marker-end="url(#st-arrow)"/>
<line x1="300" y1="80" x2="398" y2="80" marker-end="url(#st-arrow)"/>
<path d="M440,60 C440,24 480,24 480,58" marker-end="url(#st-arrow)"/>
<line x1="520" y1="80" x2="618" y2="80" marker-end="url(#st-arrow)"/>
<line x1="680" y1="100" x2="680" y2="208" marker-end="url(#st-arrow)"/>
<line x1="620" y1="230" x2="522" y2="230" marker-end="url(#st-arrow)"/>
<line x1="460" y1="210" x2="460" y2="102" marker-end="url(#st-arrow)"/>
<line x1="400" y1="230" x2="302" y2="230" marker-end="url(#st-arrow)"/>
<path d="M680,250 L680,295 L240,295 L240,252" marker-end="url(#st-arrow)"/>
<line x1="240" y1="210" x2="240" y2="102" marker-end="url(#st-arrow)"/>
<rect class="fill" x="20" y="60" width="120" height="40"/><text x="80" y="85">menu</text>
<rect class="fill" x="180" y="60" width="120" height="40"/><text x="240" y="85">game_start</text>
<rect class="fill" x="400" y="60" width="120" height="40"/><text x="460" y="85">block_fall</text>
<rect class="fill" x="620" y="60" width="120" height="40"/><text x="680" y="85">block_stop</text>
<rect class="fill" x="180" y="210" width="120" height="40"/><text x="240" y="235">game_over</text>
<rect class="fill" x="400" y="210" width="120" height="40"/><text x="460" y="235">tetriswait</text>
<rect class="fill" x="620" y="210" width="120" height="40"/><text x="680" y="235">line_check</text>
<text class="label" x="160" y="72">'1'</text>
<text class="label" x="350" y="72">spawn</text>
<text class="label" x="460" y="18">gravity every 30 frames</text>
<text class="label" x="570" y="72">blocked below</text>
<text class="label" x="648" y="158">lock</text>
<text class="label" x="570" y="222">lock delay</text>
<text class="label" x="508" y="158">spawn next</text>
<text class="label" x="350" y="222">spawn blocked</text>
<text class="label" x="460" y="314">top row filled</text>
<text class="label" x="256" y="158">'y'</text>
{{< /diagram >}}

In the code that's an enum and a `switch`. The nice thing about it is that bugs have an address. If a piece doesn't lock, the problem is in `block_stop` or on the way there, and I don't have to read the rest.

Rotation isn't calculated anywhere. There's a table with every piece in all four positions, and turning a piece means reading the next entry. This is the T:

```c {file="tetris.c"}
{// TANGO
 {{0, 1, 0, 0}, {1, 1, 1, 0}, {0, 0, 0, 0}, {0, 0, 0, 0}},
 {{0, 1, 0, 0}, {0, 1, 1, 0}, {0, 1, 0, 0}, {0, 0, 0, 0}},
 {{0, 0, 0, 0}, {1, 1, 1, 0}, {0, 1, 0, 0}, {0, 0, 0, 0}},
 {{0, 1, 0, 0}, {1, 1, 0, 0}, {0, 1, 0, 0}, {0, 0, 0, 0}}}
```

(The pieces have names from the NATO alphabet, because `i`, `j` and `l` are terrible names for variables.)

## Where version 1 stood

The first version came out in August 2026 and was playable by the end of the evening. When I checked it against the rules later, it followed three of the ten from JPL, and a checker found 67 problems with MISRA. It had two loops without a limit, two functions that were too long, and not a single check that the game was still in a state that makes sense.

Version 2 was finished on 15 November. The rules themselves are short and you can read them in a few minutes, so I'd rather show what they did to the design.

## An engine that can't print

In version 1 the game logic also printed the menus, cleared the screen and waited for the clock, and an `#ifdef` decided if it was running on Windows or Linux. Now the engine knows nothing about a screen. It says what happened, and a separate file for each platform decides what that looks like:

```c
// tetris.c, the engine
io_show(IO_SCREEN_BAD_CHOICE);

// io_unix.c, the Linux terminal
case IO_SCREEN_BAD_CHOICE:
  put("\nUnknown option. Please try again.\n");
  io_delay_ms(1500U);
  break;
```

Which platform you get depends on which file you compile, and the engine is the same every time. That's what makes it testable, because I can run it without a terminal at all.

The random numbers changed for a similar reason. C's own `rand()` is different on every system, so the same seed gives you different pieces, and MISRA doesn't allow it anyway. Version 2 has its own generator, which is three shifts and three XORs, and with the same seed it deals the same game everywhere.

## Checks that do something

Most programs that use assertions stop on the spot when one fails, and many turn them off for the release. JPL wants a check to lead to a recovery, so mine is an expression that the code around it can react to:

```c {file="assert_handler.h"}
#define TETRIS_ASSERT(cond) ((cond) ? true : assert_fail(__FILE__, __LINE__))
```

There are 69 of them, and a failed one does two things. The code right there falls back to the careful answer, so a move that can't be checked counts as blocked, and a row that can't be checked is never removed. The failure is also remembered, and at the end of that frame the game stops, doesn't draw the broken state and prints the file and the line.

The board and the score also carry a checksum, a small number that's calculated from their contents. Every frame it's calculated again and compared:

```c {file="tetris.c"}
const uint8_t grid_now = compute_grid_checksum(engine);
const uint8_t score_now = compute_score_checksum(engine);

(void)TETRIS_ASSERT(grid_now == engine->grid_checksum);
(void)TETRIS_ASSERT(score_now == engine->score_checksum);
```

And before the menu appears, the game tests itself. It checks that every shape has exactly four blocks, and it runs the checksum and the random numbers against answers that are known to be right.

## A bug I'd never have seen

The strictest compiler settings found something that had been in the game from the start. To wait, version 1 multiplied the milliseconds by a million before dividing by a thousand. On the 64-bit machines I use that's fine. On a 32-bit Linux the number doesn't fit anymore as soon as you wait longer than about two seconds, and then C doesn't promise you anything about what happens next.

My game would have worked on every computer I own and been wrong on somebody else's. That's when the rules about number types stopped feeling like paperwork to me.

## Checking the checkers

One script, `tools/check.sh`, runs everything. It builds the game with two compilers where every warning is an error, runs the static analyzers and the rule checkers, and replays the same input through both versions to compare them frame by frame. It also breaks the code on purpose, with a `goto` or a function that's too long, to see if the tools complain. If a check can't fail, it doesn't tell you anything.

The result is that it follows all ten rules, with two MISRA findings left on purpose, because a terminal game has to print and has to read the clock. I say "follows" and not "compliant", since the tools I can run at home aren't certified. The evidence is in [COMPLIANCE.md](https://github.com/spaceadler/spacetetris/blob/main/COMPLIANCE.md), and it cost me about three times as much code.

## What they didn't catch

Then somebody on Reddit compiled it, actually played it, and found two bugs. If you mash the keys for a while, some rows get a second wall on the right. And the game uses more than half of a processor core just to wait for the next frame. All the tools were happy with both, because no rule says that the wall has to look right.

They're written down in [KNOWN-ISSUES.md](https://github.com/spaceadler/spacetetris/blob/main/KNOWN-ISSUES.md) and still open. The Windows version is also only checked by a compiler so far, and the one for embedded boards is an empty shell.

If you want to try this yourself, take a small game you've already written and go through the ten rules with it. [My code](https://github.com/spaceadler/spacetetris) is there to compare.

The video is about how I got here, what went wrong on release night, and what happens when you flip a single bit in both versions while they're running. [Watch it here](https://www.youtube.com/watch?v=-V6NZcBHIvY).
