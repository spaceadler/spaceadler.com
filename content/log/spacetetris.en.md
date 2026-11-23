+++
title = "spacetetris: A Power of 10 Audit"
date = 2026-11-23T18:00:00Z
summary = "Tetris in C as a deterministic state machine, with zero dynamic memory and decoupled I/O. It follows MISRA C:2012 and the JPL Power of 10 rules."
# Was /missions/spacetetris/ until the Log replaced Missions and Telemetry.
aliases = ["/missions/spacetetris/"]
tags = ["Mission", "C", "MISRA"]
+++

I wrote the first version of spacetetris in August: a Tetris state machine in C that didn't depend on the hardware it ran on. In November I audited v1 rule by rule against MISRA C:2012 and NASA JPL's Power of 10 ([REFACTOR-GOALS.md](https://github.com/spaceadler/spacetetris/blob/main/REFACTOR-GOALS.md)), and v2 was rebuilt against that audit. v2, finished on 2026-11-15, is what this entry is about. It covers the state machine, how the I/O stays out of the engine without a single `malloc`, and the one rule that changed the shape of the program the most. The rule-by-rule evidence, including the four places where I deliberately don't follow a rule, is in [COMPLIANCE.md](https://github.com/spaceadler/spacetetris/blob/main/COMPLIANCE.md).

## The state machine

`main.c` is a cyclic executive. Every tick it reads a key, advances the state machine once, checks the engine's memory, draws the board and waits out the rest of the frame, 60 times a second. The state machine itself is one `switch` over the seven values of `current_state_t`:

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

Nothing in the engine sleeps or blocks. Gravity moves the piece down once every 30 frames (about half a second), a piece that lands waits a 15-frame lock delay before the next one spawns, and the game is over when the top row is still filled after the line clears or when a new piece spawns inside existing blocks. Time is counted in frames, so the same seed and the same keys give the same game, tick for tick: a replay of 500,000 scripted ticks through v1 and v2 gives identical traces.

The randomizer had to change too, since MISRA bans `rand()` (rule 21.24). Pieces now come from a 7-bag shuffled with Fisher-Yates on a xorshift32 generator, whose state the engine carries itself.

## I/O without malloc

The engine (`tetris.c` and `prng.c`) includes no platform headers. It decides what happens, for example `io_show(IO_SCREEN_GUIDE)`, and the port decides what that looks like on its screen. Calls only go one way, from the engine to the port, through the eight functions declared in `io.h`. Exactly one `io_*.c` file defines them, and the build picks which one by naming it on the command line:

```bash
gcc @gcc-strict.flags tetris.c prng.c assert_handler.c io_unix.c main.c -o spacetetris
```

Power of 10 decided this part for me. Rule 8 keeps the preprocessor to includes and simple macros, so `#ifdef _WIN32` was out, and rule 9 bans function pointers, so a table of I/O callbacks was out too. Picking the port at link time is what was left, and it ended up the simplest of the three: there isn't a single `#if` in any `.c` file. So far the Linux port is the one that runs and is tested; the Windows port is only syntax-checked, and the RTOS port is a headless stub.

All of the game's state is one `tetris_engine_t`: the 20x10 grid of `int8_t`, the falling piece, the bag, the frame counters, the PRNG state and two CRC-8 checksums. It's 260 bytes and lives on `main`'s stack. No object file imports `malloc`, `calloc`, `realloc`, `free` or `alloca` (a symbol scan in `tools/callgraph.py` checks this), and with no VLAs every stack frame has a fixed size. The call graph has no cycles (Power of 10 rule 1), so the deepest stack can be added up: 560 bytes at `-O2`, along `main` → `state_machine` → `physics_get` → `assert_record`. The checksums are recomputed every tick, so a grid cell or a score changed behind the engine's back stops the game in safe mode before it's drawn.

## The rule that changed the program: every loop needs a bound

Power of 10 rule 2 asks for a fixed upper bound on every loop, one a tool can prove by reading the code. v1 had two loops without one, plus a loop that changed its own counter:

```c
while (1) { ... break; ... }                         // main.c: the game loop
while ((clock() - start_time) < target_ticks) { }    // main.c: delay_ms()

for (int8_t row = TETRIS_ROWS - 1; row >= 0; row--) {  // tetris.c: line_checker()
  ...
        row++; // Re-check this row
```

The delay was easy: the spin now gives up after 10^8 iterations. `line_checker` needed a small argument. Each pass either clears the current row and stays on it (the row above has just fallen into it) or moves up one, and there are at most 20 of each, so 40 passes always reach the top. The loop now counts passes, and a check after it confirms that every row was seen.

The game loop was the odd one. A game you can play forever is an unbounded loop by definition, so the bound became a time limit:

```c
static const uint32_t MAX_GAME_TICKS = (uint32_t)TARGET_FPS * 3600U * 10U;

for (uint32_t tick = 0U; (tick < MAX_GAME_TICKS) && (running != 0); tick++) {
  running = run_tick(&engine);
}
```

That's 2,160,000 ticks: after ten hours, spacetetris exits on its own. The headless RTOS build shows that the bound really works, since with no input it plays one game, runs out all 2,160,000 ticks and exits 0. It's a strange thing to build into Tetris, but it's what turns "this program terminates" into something a tool can check.

## Build and checks

There's no build system, just a direct compiler call that reads its options from a response file (`gcc @gcc-strict.flags`). For clang that file is `-Weverything`. gcc has no such switch, so `gcc-strict.flags` turns on every C warning that gcc 12 reports as disabled under `-Wall -Wextra` (64 of them), each leveled warning at its maximum, on top of `-std=c99 -pedantic-errors -Werror -O2`. It also sets two flight-software budgets: no stack frame over 512 bytes (`-Wstack-usage=512`) and no object over 1 KB. Both compilers build the Linux and RTOS configurations with zero warnings, at `-O2` and at `-O0` (the Windows one is syntax-checked).

A few warnings are switched off on purpose, each as an explicit `-Wno-...` so it can't be mistaken for one I forgot. The best example is clang's `-Wcovered-switch-default`. MISRA 16.4 wants a `default` in every `switch`, gcc's `-Wswitch-default` wants the same, and clang's warning wants the opposite, so no code can satisfy all three. `-Wswitch-enum` stays on in both compilers and still catches a forgotten enum case.

cppcheck 2.10 with its MISRA addon finds nothing in the engine, the fault handler or `main.c`. What it does report is rules 21.6 and 21.10 in the two terminal ports (standard I/O and `<time.h>`), which are deviations D1 and D2: talking to a terminal is those files' whole job. gcc `-fanalyzer` and clang `--analyze` report zero findings, and Cobra checks the Power of 10 rules. Neither cppcheck nor Cobra is a certified MISRA checker, which is why the repo says the code *follows* MISRA C:2012 and doesn't call it compliant. `tools/check.sh` runs all of it, 44 checks in about five minutes on the Raspberry Pi.

## Where it stands

The Linux port is done. The Windows port hasn't been built with a real MinGW yet, and the RTOS port is still a stub without a timer, buttons or a display. A real RTOS port is the next step, and the TODOs in `io_rtos.c` already name the calls it will make (`vTaskDelay`, GPIO, UART).
