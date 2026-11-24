+++
title = "spacetetris: A Power of 10 Audit"
date = 2026-11-23T18:00:00Z
summary = "My Tetris in C, audited rule by rule against MISRA C:2012 and NASA JPL's Power of 10 and rebuilt to follow them: a deterministic state machine with zero dynamic memory and decoupled I/O."
# Was /missions/spacetetris/ until the Log replaced Missions and Telemetry.
aliases = ["/missions/spacetetris/"]
tags = ["Mission", "C", "MISRA"]
+++

Remember the Tetris from [Hello World]({{< relref "/log/hello-world" >}}), the one I made after my U-turn back to C, struct-packed, with header files and state machines? That was v1, and I finished it in August. It worked, it didn't care what it ran on, and the old version of this page proudly said it obeyed NASA JPL's Power of 10 rules and MISRA C:2012.

It didn't. In November I actually went through v1 rule by rule against both, wrote the audit down in [REFACTOR-GOALS.md](https://github.com/spaceadler/spacetetris/blob/main/REFACTOR-GOALS.md), and v2 was rebuilt against it (finished on 2026-11-15). Two of v1's loops had no bound at all, for a start. This entry is about v2, and if you want the long, boring, complete version (every rule, every tool result, and the four places where I deliberately don't follow a rule), that's [COMPLIANCE.md](https://github.com/spaceadler/spacetetris/blob/main/COMPLIANCE.md).

## The state machine

The game runs as what flight software people call a cyclic executive, which is a fancy name for a loop that does the same five things every frame: read a key, move the state machine one step, check the engine's memory, draw the board, then wait out whatever's left of the frame, 60 times a second. The state machine itself is one `switch` over seven states:

{{< diagram viewbox="0 0 760 330" caption="The engine's state machine, one transition per tick at most." alt="State machine with seven states. menu goes to game_start on the key 1. game_start shuffles the bag, spawns a piece and goes to block_fall, which moves the piece down every 30 frames and goes to block_stop when the piece is blocked below. block_stop locks the piece into the grid and goes to line_check, which sets a 15-frame lock delay and goes to tetriswait, or goes to game_over if the top row is still filled. tetriswait spawns the next piece and goes back to block_fall, or goes to game_over if the spawn is blocked. game_over goes back to game_start on the key y." >}}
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

Nothing in the engine ever sleeps or blocks. Gravity pulls the piece down once every 30 frames (about half a second), a piece that lands waits a 15-frame lock delay before the next one spawns, and the game ends when the top row is still full after the line clears, or when a new piece spawns straight into the blocks. Since time is just a frame counter, the same seed and the same keys always give you the exact same game, tick for tick, and `tools/check.sh` actually checks that: 500,000 scripted ticks through v1 and v2 come out with identical traces.

Even the randomness had to change, because MISRA bans `rand()` (rule 21.24). So now the pieces come out of a 7-bag shuffled with Fisher-Yates on a xorshift32 generator, and the engine carries the generator's state around itself.

## I/O without a single malloc

The engine (`tetris.c` and `prng.c`) has no idea what it's being drawn on. It decides *what* happens, like `io_show(IO_SCREEN_GUIDE)`, and the port decides what that looks like. Calls only ever go one way, engine to port, through the eight functions in `io.h`, and exactly one `io_*.c` file defines them. Which one you get depends on whichever file you hand the compiler:

```bash
gcc @gcc-strict.flags tetris.c prng.c assert_handler.c io_unix.c main.c -o spacetetris
```

Funnily enough, this part wasn't really my call, Power of 10 made it for me. Rule 8 keeps the preprocessor down to includes and simple macros, so `#ifdef _WIN32` was out, and rule 9 bans function pointers, so a table of I/O callbacks was out too. Picking the port at link time is basically what's left, and it turned out to be the simplest of the three anyway: there isn't a single `#if` in any `.c` file. So far only the Linux port runs and is tested; the Windows one is only syntax-checked, and the RTOS one is a headless stub.

All of the game's state lives in one `tetris_engine_t`: the 20x10 grid of `int8_t`, the falling piece, the bag, the frame counters, the PRNG state and two CRC-8 checksums. The whole thing is 260 bytes and sits on `main`'s stack. No object file imports `malloc`, `calloc`, `realloc`, `free` or `alloca` (`tools/callgraph.py` scans the symbols to make sure), and with no VLAs every stack frame has a fixed size. And since the call graph has no cycles (Power of 10 rule 1), you can literally add up the deepest stack: 560 bytes at `-O2`, along `main` → `state_machine` → `physics_get` → `assert_record`. The checksums get recomputed every tick too, so if a grid cell or the score changes behind the engine's back, the game stops in safe mode before it ever draws the broken state.

## The rule that changed the program the most

Power of 10 rule 2 wants a fixed upper bound on every single loop, one a tool can prove just by reading the code. v1 had two loops with no bound at all, plus one that messed with its own counter:

```c
while (1) { ... break; ... }                         // main.c: the game loop
while ((clock() - start_time) < target_ticks) { }    // main.c: delay_ms()

for (int8_t row = TETRIS_ROWS - 1; row >= 0; row--) {  // tetris.c: line_checker()
  ...
        row++; // Re-check this row
```

The delay was easy: the spin now gives up after 10^8 iterations. `line_checker` needed a small argument. Each pass either clears the current row and stays on it (because the row above just fell into it) or moves up one, and there are at most 20 of each, so 40 passes always reach the top. The loop counts passes now, and a check after it makes sure every row got looked at.

The game loop was the weird one. A game you can play forever is an unbounded loop by definition, so the only way to bound it was to give it a time limit:

```c
static const uint32_t MAX_GAME_TICKS = (uint32_t)TARGET_FPS * 3600U * 10U;

for (uint32_t tick = 0U; (tick < MAX_GAME_TICKS) && (running != 0); tick++) {
  running = run_tick(&engine);
}
```

That's 2,160,000 ticks, which means that after ten hours spacetetris just quits on its own. The headless RTOS build shows that it actually works: with no input, it plays one game, runs out all 2,160,000 ticks and exits with 0. Building a time limit into Tetris is a strange thing to do, but it's exactly what turns "this program terminates" into something a tool can check.

## Build and checks

There's no build system at all, just one compiler call that reads its options from a file (`gcc @gcc-strict.flags`). For clang that's easy, because clang has `-Weverything`, which turns on literally every warning it has. gcc doesn't have a switch like that, so `gcc-strict.flags` does it the long way: it turns on every C warning that gcc 12 itself reports as off under `-Wall -Wextra` (64 of them, according to `gcc -Q --help=warnings`), cranks every leveled warning up to its maximum, and puts `-std=c99 -pedantic-errors -Werror -O2` on top. I also borrowed two budgets from flight software while I was at it: no stack frame bigger than 512 bytes (`-Wstack-usage=512`), and no object bigger than 1 KB. With all of that on, both compilers build the Linux and RTOS versions with zero warnings, at `-O2` and at `-O0` (the Windows one is only syntax-checked so far).

A few warnings are switched off on purpose, and each one is written out as an explicit `-Wno-...` so nobody (me included) mistakes it for one I forgot. My favourite is clang's `-Wcovered-switch-default`: MISRA 16.4 wants a `default` in every `switch`, gcc's `-Wswitch-default` wants the same thing, and clang's warning wants the exact opposite, so no code on earth satisfies all three. `-Wswitch-enum` stays on in both compilers and still catches a forgotten enum case.

cppcheck 2.10 with its MISRA addon finds nothing in the engine, the fault handler or `main.c`. All it reports is rules 21.6 and 21.10 in the two terminal ports (standard I/O and `<time.h>`), and those are deviations D1 and D2, because talking to a terminal is literally those files' whole job. gcc `-fanalyzer` and clang `--analyze` both come back with zero findings, and Cobra checks the Power of 10 rules. Neither cppcheck nor Cobra is a certified MISRA checker, though, which is why the repo says the code *follows* MISRA C:2012 and never calls it compliant. `tools/check.sh` runs all of it, 44 checks in about five minutes on the Pi.

## Where it stands

The Linux port is done. The Windows port still hasn't met a real MinGW, and the RTOS port is a stub with no timer, buttons or display. A real RTOS port is next, and the TODOs in `io_rtos.c` already name the calls it'll make (`vTaskDelay`, GPIO, UART), so at least past me left future me a map.
