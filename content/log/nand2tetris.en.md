+++
title = "nand2tetris: a computer from one gate"
date = 2026-12-01T19:30:00Z
updated = 2026-12-29
summary = "A 16-bit computer built up from a single logic gate, from Not and And to a CPU that runs its own programs. This is how the parts fit together, and how many gates each of them costs."
tags = ["Mission", "HDL", "Assembly"]
+++

I study computers, and at some point I noticed that I couldn't have told you what one is made of. [From Nand to Tetris](https://www.nand2tetris.org/) is a free course that answers this by having you build one. You get a single logic gate and a description of every chip on the way up, and you write the chips yourself in HDL, a language that describes circuits. I did the hardware half around the turn of the year, and this is what's in it.

## Everything comes from Nand

A NAND gate has two inputs and gives you a 0 only when both of them are 1. If you connect both inputs to the same wire you get Not, and from there every other gate is a combination of the ones you already have. This is Or:

```text {file="Or.hdl"}
    Not(in=a , out=nota );
    Not(in=b , out=notb );
    Nand(a=nota , b=notb , out=out );
```

HDL looks like code, but there's no order in it. Every line is a part that exists all the time, and the names are wires. It took me a while to stop reading it from top to bottom.

{{< diagram viewbox="0 0 760 290" caption="Every chip is built from the ones above it. The flip-flop and the I/O chips are the only parts the course gives you." alt="Two columns of chips. On the left, Nand leads to the logic gates, then the adders, then the ALU. On the right, the DFF leads to the registers and RAM, then the CPU, then the Computer. The gates feed the registers through Mux and DMux, and the ALU feeds the CPU." >}}
<defs><marker id="n2t-arrow" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="5" markerHeight="5" orient="auto-start-reverse"><path class="arrow" d="M0,0 L10,5 L0,10 z"/></marker></defs>
<line x1="160" y1="60" x2="160" y2="88" marker-end="url(#n2t-arrow)"/>
<line x1="160" y1="130" x2="160" y2="158" marker-end="url(#n2t-arrow)"/>
<line x1="160" y1="200" x2="160" y2="228" marker-end="url(#n2t-arrow)"/>
<line x1="600" y1="60" x2="600" y2="88" marker-end="url(#n2t-arrow)"/>
<line x1="600" y1="130" x2="600" y2="158" marker-end="url(#n2t-arrow)"/>
<line x1="600" y1="200" x2="600" y2="228" marker-end="url(#n2t-arrow)"/>
<line x1="260" y1="110" x2="498" y2="110" marker-end="url(#n2t-arrow)"/>
<path d="M260,250 L380,250 L380,180 L498,180" marker-end="url(#n2t-arrow)"/>
<rect class="fill" x="60" y="20" width="200" height="40"/><text x="160" y="45">Nand</text>
<rect class="fill" x="60" y="90" width="200" height="40"/><text x="160" y="115">Not ... DMux8Way</text>
<rect class="fill" x="60" y="160" width="200" height="40"/><text x="160" y="185">HalfAdder ... Inc16</text>
<rect class="fill" x="60" y="230" width="200" height="40"/><text x="160" y="255">ALU</text>
<rect class="fill" x="500" y="20" width="200" height="40"/><text x="600" y="45">DFF (given)</text>
<rect class="fill" x="500" y="90" width="200" height="40"/><text x="600" y="115">Bit ... RAM16K, PC</text>
<rect class="fill" x="500" y="160" width="200" height="40"/><text x="600" y="185">CPU</text>
<rect class="fill" x="500" y="230" width="200" height="40"/><text x="600" y="255">Computer</text>
<text class="label" x="380" y="100">Mux, DMux</text>
{{< /diagram >}}

The gate I used the most is the Mux, which has two inputs and one more that selects which of them gets through. A program would use an `if` there and only do one of the two things. Hardware always does both, and a Mux throws one result away.

## An ALU with six switches

The ALU does all of the arithmetic, and it's smaller than I expected. It has one adder and one And. Everything else comes from six control bits, which can set an input to zero, flip its bits, choose between adding and And, and flip the result:

| Result | zx | nx | zy | ny | f | no |
|---|---|---|---|---|---|---|
| `x+y` | 0 | 0 | 0 | 0 | 1 | 0 |
| `x-y` | 0 | 1 | 0 | 0 | 1 | 1 |
| `x+1` | 0 | 1 | 1 | 1 | 1 | 1 |
| `x&y` | 0 | 0 | 0 | 0 | 0 | 0 |
| `x\|y` | 0 | 1 | 0 | 1 | 0 | 1 |

There's no circuit for subtraction in there. Flipping all the bits of a number gives you minus that number, minus one. So if you flip `x`, add `y` and flip the sum again, the extra ones cancel out and `x-y` is what's left. Or works in a similar way, out of And and three flips.

The ALU also reports if its result is zero or negative. Negative is free, because it's just the first bit. For zero you have to look at all sixteen bits, and those two little wires are what makes every `if` on this computer possible later.

## Memory is a loop

None of these gates remember anything. The course gives you one more part for that, a flip-flop, which gives you back whatever it got one clock tick earlier. To keep a value for longer you lead the output back to the input, with a Mux in between that decides if it keeps the old value or takes a new one:

```text {file="Bit.hdl"}
    DFF(in=muxOut , out=dffOut , out=out);
    Mux(a=dffOut , b=in , sel=load , out=muxOut );
```

Sixteen of these are a register, and eight registers are a small RAM. After that every size is made of the size before it, and part of the address picks the block while the rest is passed on inside. At the end there's a RAM with 16,384 registers, and its file is only a few lines long.

## How the CPU decides

An instruction on this computer is sixteen bits. If the first one is 0, the rest is a number that goes into a register called A. If it's 1, the other bits are wires that go straight to the parts of the CPU. Six of them are the control bits of the ALU, three say where the result is stored, and three say when to jump. Nothing translates the instruction in between, which surprised me the most.

The jump is my favourite part of it, because this is all there is to it:

```text {file="CPU.hdl"}
    And(a=instruction[2], b=ng, out=jlt);
    And(a=instruction[1], b=zr, out=jeq);
    And(a=instruction[0], b=pos, out=jgt);
```

There's one bit each for smaller than, equal to and greater than zero, and each of them is compared with what the ALU just reported. If you set all three, one of them is always true and you have a jump without a condition. Every loop and every `if` ends up here.

The part that gave me the most trouble was the program counter, which holds the number of the next instruction:

```text {file="PC.hdl"}
    Inc16(in=loop, out=incout);
    Mux16(a=loop, b=incout, sel=inc, out=m1);
    Mux16(a=m1, b=in, sel=load, out=m2);
    Mux16(a=m2, b=false, sel=reset, out=m3);
    Register(in=m3, load=true, out=out, out=loop);
```

It counts up, jumps or goes back to zero, and sometimes it's told to do more than one of those at once. The last Mux wins, so the order of the lines is the order of priority, and reset has to come last. If you're building this, draw the CPU before you write any of it. I only got through it by drawing it over and over again.

## What it costs in gates

Afterwards I had every chip taken apart down to the NANDs and counted:

| Chip | NAND gates |
|---|---|
| Not | 1 |
| And | 2 |
| Mux | 8 |
| Xor | 9 |
| Add16 | 386 |
| ALU | 1,280 |
| CPU | 2,718 |
| RAM16K | 4,276,091 |

That's without the flip-flops, and without the program memory, the screen and the keyboard, which the course provides. The CPU is less than a tenth of a percent of the whole thing, and almost everything else is memory.

It's not an efficient computer either. An Xor can be done with four NANDs and mine takes nine, because I built it out of Nots, Ands and an Or, the way I'd write it down. In a simulator that costs nothing, and on a real chip somebody would have to pay for it.

## Where it stops

The course designed this computer and I built its chips. It runs in a simulator, so there's no box on my desk. The second half goes on with a compiler and an object-oriented language of its own, and I left before that because I wanted to get to Tetris in C. That turned into [spacetetris](/en/log/spacetetris/).

If you want to do the course, the first chapter only needs a browser and some paper. I'd do the assembly chapter last, though. It comes right in the middle of the hardware, and you have to get your head back into circuits just before the CPU. My chips and programs are [in the repo](https://github.com/spaceadler/nand2tetris). (The assembler in there was written by an AI, because the one I had got lost, and the file says so.)

How it felt to build this is in the video, together with the moment I nearly gave up and an instruction I dreamed about before I had a computer that could run it. [Watch it here](https://www.youtube.com/watch?v=43_gaSCSE5A).
