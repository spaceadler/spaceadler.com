+++
title = "spacetetris"
date = 2026-08-14T07:00:00Z
updated = 2026-12-21
summary = "How I built Tetris in C from a drawing, released a version nobody could play, and then found out what it takes to follow the rules NASA's JPL has for code that can't fail."
# Was /missions/spacetetris/ until the Log replaced Missions and Telemetry.
aliases = ["/missions/spacetetris/"]
tags = ["Mission", "C", "MISRA"]
+++

I want my Tetris to run in an arcade cabinet on the International Space Station. That's where this whole project started, and it explains most of the strange decisions in it, like why a game about falling blocks has 69 safety checks and switches itself off after ten hours.

## Why Tetris

I thought about making Pac-Man or Pong first, but Tetris looked like the one that would teach me the most. It isn't very hard, it just takes a ton of thinking about what happens when. The name was probably stuck in my head too, because I'd done the hardware half of [nand2tetris](/en/log/nand2tetris/) in January, where you build a computer out of a single logic gate, and I'd stopped before the part that gets you to Tetris. The second half has you write your own Java-like language, and I don't like object-oriented languages, so I decided to get to Tetris my own way.

My own way was C. Once you've built a computer yourself, you see that it really is zeros and ones organized in neat ways, so that we can put abstractions on top of them. The first one is assembly, and the next layer up is C. It's also a good place to be if you don't want to learn a new web framework every year. And a lot of flight software is written in C or C++, and how are you supposed to know C++ if you don't really understand C first?

Before I got to it, though, I spent the early summer on an old Cyclone II, which is an FPGA, a chip you can rewire into your own circuit. I made a full adder, two counters that hand over to each other on three LEDs, and a UART transmitter, which sends bytes down a wire one bit at a time. I'll write about those properly at some point. What matters here is that hardware gets you used to thinking in states, where the circuit is always in exactly one of them and something specific has to happen before it moves to the next.

## I smelled a state machine

If you google "tetris in c", you mostly find Windows programs built around `conio.h`. I wanted the most powered-up, buffed version of Tetris there is, and nand2tetris had taught me that you want the template first and the implementation after. So before writing any code I put on a YouTube video of someone playing Tetris, opened the drawing app on [my own server](/en/log/homelab/), and tried to work out what I was looking at.

I could smell a state machine in there (you can turn anything into one, of course, but this one was barely hiding). There's a menu. A piece falls, and at some point it can't fall any further. You lock it in place, you check for full lines, you wait a moment, and the next one falls. In VHDL I'd have made each of those a state, and in C it's a `switch` with a few cases, or in this case (ha, case) seven.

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

It didn't come out like that the first time. I redrew it a lot, because it would be slightly off, or go around in circles forever, or just be plain wrong. But once the drawing was right, the code turned out to be a lot easier than I thought. Even the boring questions, like what goes in a header file, mostly answered themselves, because I could look at the drawing, see what I needed and go and write that part.

## Turning a block

You'd think rotating a piece is the easy bit. In my first attempt, by the time a piece had gone through all four turns, it had moved one block to the right. (That version never made it into git, so you'll have to trust me on this.) It looks insignificant, but turning a piece without it wandering off is pretty fundamental to Tetris.

I wanted to understand it properly before copying anybody's method, so I drew blocks and tried to come up with an algorithm in my head. What I ended up with is a table that has every piece in all four positions, drawn out in ones and zeros. This is the T:

```c {file="tetris.c"}
{// TANGO
 {{0, 1, 0, 0}, {1, 1, 1, 0}, {0, 0, 0, 0}, {0, 0, 0, 0}},
 {{0, 1, 0, 0}, {0, 1, 1, 0}, {0, 1, 0, 0}, {0, 0, 0, 0}},
 {{0, 0, 0, 0}, {1, 1, 1, 0}, {0, 1, 0, 0}, {0, 0, 0, 0}},
 {{0, 1, 0, 0}, {1, 1, 0, 0}, {0, 1, 0, 0}, {0, 0, 0, 0}}}
```

Rotating is now just looking at the next row of the table, and since nothing gets calculated, nothing can drift.

And yes, it's called TANGO. Naming the pieces `i`, `j` and `l` looked weird and disorganized, so I looked up the NATO alphabet, and now they're India, Juliett, Lima, Oscar, Sierra, Zulu and Tango. It also happens to sound like something you'd hear over a radio at NASA.

## Version 1.0, which nobody could play

I released version 1.0 on 8 August. It doesn't build. If you check out that commit and run the command from its own README, the linker complains that the shape table is defined twice and gives up.

Version 1.1 came about 40 minutes later, and that one builds. It shows you a nice menu, you press 1 for a new game, and it quits. You press 4 to exit and it quits as well, so I guess one of the options worked. Here's why:

```c
switch (selection) {
case 1:      // what I wrote
case '1':    // what I needed
```

Your keyboard doesn't send the number one, it sends the character `'1'`, which is stored as the number 49. So the menu was waiting for a 1, got a 49, decided it had no idea what that was, and left. The fix was two quote marks, on a key right next to Enter. gcc with `-Wall -Wextra` doesn't say a word about it, because comparing a number with a number is perfectly fine C.

And if you fix only the menu, exactly one piece falls. My comment above that part says to call `spawn_piece()` when you're done checking the lines, and then the code never calls it.

I don't really remember that evening anymore, but the commits do. Version 1.2 went up 91 minutes after 1.0, and that one you could actually play. Its message says "logic was correct, issue was display". The logic was not correct.

## The machine obeys

So now I had a Tetris that worked, and I had this website, where the first version of this very page said: "The machine obeys the NASA Power of 10 rules and MISRA C:2012."

It did not. The repo even had a file in it, [REFACTOR-GOALS.md](https://github.com/spaceadler/spacetetris/blob/main/REFACTOR-GOALS.md), that went through both sets of rules and listed what the game was breaking.

The Power of 10 is ten rules that Gerard Holzmann at NASA's Jet Propulsion Laboratory published in 2006, for code where a crash is a much bigger deal than losing your high score. No recursion, no loop without a limit, no function longer than a sheet of paper. My game passed three of them. They were the ones about recursion, memory allocation and pointers, where you pass by not using something, and I hadn't used it.

MISRA is a separate set of rules that comes from the car industry, because you don't want your brakes to crash either. A checker found 67 problems with that one. In Tetris.

Some of them I could have seen coming. JPL wants a function to fit in about 60 lines, and my `state_machine` had 75. When I started, every state in there was a skeleton that I thought would stay short. Then the physics grew so much that I had to move it into its own function, and after that I pretty much cut my losses and left the rest where it was.

## What happens on a bad day

The rewrite, version 2, was finished on 15 November, and the rule that changed the most is the one about loops. Every loop needs a limit that you can prove just by reading the code. This is how version 1 waited for the next frame:

```c {file="main.c"}
while ((clock() - start_time) < target_ticks) {
  // Do nothing
}
```

It keeps looking at the clock until enough time has passed, which is fine for as long as the clock works. If the clock ever stops, the game sits there forever without crashing or telling you anything. In version 2 it gives up after a hundred million looks and says so.

Then there's the game itself. A game you can play for as long as you want is an endless loop by definition, so it needed a limit too, and that's why spacetetris quits after ten hours. (If you ever get that far, please go outside.)

The menu had a problem like that as well. C tells you whether it managed to read a key, and version 1 never looked. Take the keyboard away and it asks for a key, gets nothing, and asks again until you kill it. Version 2 notices that nobody is there and quits.

None of this shows up when you're playing.

## That would never happen

There's a story about Margaret Hamilton, who led the team that wrote the Apollo flight software. She sometimes brought her little daughter Lauren to work, and one day Lauren was playing with the simulator and crashed it by starting the prelaunch program in the middle of a flight. Hamilton wanted a check against that and was told it would never happen, because astronauts are trained too well. Then on Apollo 8, Jim Lovell did exactly that, and it wiped out his navigation data.

Version 1 has one check that's there because of her kid. When a piece lands, the game makes sure it isn't about to write a block outside the board. As far as I could tell that was impossible, but I remembered the story and put it in anyway.

That's a nice story until you count the assertions, which are the checks that JPL's rules actually ask for. Version 1 had 15 functions and zero of them. Version 2 has 69. If one of them fails, the game stops and tells you which line it was, and it also checks the board and the score every single frame in case something changed them behind its back.

## A compliance engine that happens to run Tetris

On paper it now follows all ten of JPL's rules, and of the 67 MISRA findings there are two left, both on purpose. They're about printing to a terminal and reading the clock, and a terminal game has to do both. I say "follows" and not "compliant", because the tools I can run at home aren't certified checkers. Every rule, result and exception is in [COMPLIANCE.md](https://github.com/spaceadler/spacetetris/blob/main/COMPLIANCE.md), if you're into that.

The funny part is that you can't tell. Both versions got the same pieces and the same key presses for 500,000 frames and did exactly the same thing on every one of them, except that version 1 is 617 lines long and version 2 is 1,807. At this point it's a compliance engine that happens to run Tetris.

Making sure it complies takes more time and effort than the game ever did, and catching each problem is kinda the fun part.

So can it go to the ISS? I mean, technically it could run in a makeshift arcade up there. I doubt anyone at NASA would let me plug it in, because following ten rules is a long way from being flight software, and so far it only really runs on Linux. The Windows version has never met a real Windows machine, and the version for a small embedded board is an empty shell that plays one silent game and exits.

If any of this sounds fun, pick a game and do the same to it. Snake would work, or the Pong I didn't make. The rules fit on [a few pages](https://www.eecs.umich.edu/~imarkov/10rules.pdf), and [my code](https://github.com/spaceadler/spacetetris) is there if you want to see what you're getting into.
