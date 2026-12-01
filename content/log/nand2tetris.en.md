+++
title = "nand2tetris: a computer from one gate"
date = 2026-12-01T19:30:00Z
summary = "Building the Hack computer from a single NAND gate: a notebook full of truth tables, an ALU that was easier than I expected, and an assembly language with two registers."
tags = ["Mission", "HDL", "Assembly"]
+++

nand2tetris hands you one logic gate, NAND, and has you build a whole computer out of it, one chip at a time, in a small hardware description language. I did the hardware half (projects 1 to 5) in my first semester, and it's still the project that made everything else on this site make sense, because after it there's no black box left between a gate and a running program.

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

## Deriving everything from one gate

The first project is the basic gates: Not, And, Or, Xor, Mux and DMux, then their 16-bit versions, then the multi-way ones like Or8Way and Mux8Way16. None of it was hard to move through, but I didn't want to look anything up, so I derived every gate from scratch. That meant opening a notebook and filling it completely with truth tables and logic statements, and honestly, it felt amazing at the time.

Each gate only uses the ones before it. Or, for example, is De Morgan's law turned into wires (a or b is the same as not (not a and not b)):

```text {file="Or.hdl"}
    Not(in=a , out=nota );
    Not(in=b , out=notb );
    Nand(a=nota , b=notb , out=out );
```

Mux is the same idea written out longhand, (a and not sel) or (b and sel), and DMux is two Ands, one with `sel` and one with its inverse. Once those exist, the 16-bit versions are mostly the same line sixteen times with different indices.

## Adding numbers

Project 2 turns the gates into arithmetic. A half adder is an Xor for the sum and an And for the carry. A full adder chains two Xors for the sum and uses two Ands and an Or for the carry. And Add16 is one half adder at the bottom with fifteen full adders stacked on top of it, each carry feeding the next, and the last carry simply dropped.

My favourite chip in the whole course is the incrementer, because once Add16 exists, it's one line:

```text {file="Inc16.hdl"}
    Add16(a=in , b[0]=true , out=out );
```

Then the ALU. I expected it to be the hard one, and it was honestly fun and much easier than I thought. Six control bits do everything: `zx` and `nx` zero or invert x, `zy` and `ny` do the same to y, `f` picks between x + y and x & y, and `no` inverts the result. Those six bits give 18 functions, and things like x - y fall out of two's complement for free. The part that made me think was the zero flag. `ng` is just the top bit of the output, but `zr` has to look at all 16 bits, and Or8Way only takes 8, so I split the output in half, ran each half through an Or8Way, and inverted the Or of the two.

## Memory

Project 3 brings in the one chip the course gives you instead of letting you build it, the DFF, a flip-flop that outputs on this clock cycle whatever it was given on the last one. Everything with state comes from it. A Bit is a DFF with a Mux in front that either feeds the old value back in or loads a new one, a Register is 16 Bits, and RAM8 is eight Registers with a DMux8Way steering the load signal and a Mux8Way16 picking the output. RAM64 is eight RAM8s, and so on up to RAM16K, each one the same pattern one level up. The program counter was the fiddly one: an Inc16 and three Mux16s, ordered so that reset beats load and load beats inc, feeding a Register that loads on every cycle.

## A detour into assembly

Chapter 4 switches context completely, to writing programs in the Hack machine language, and that felt weird at first. Hack has two registers: D for data, and A, which is both a value and an address, because M is whatever RAM word A points at. That's it. Compared to something like RV32I, where you get 32 registers with names and conventions, you're constantly shuffling values between A, D and memory, so I'd end up deep in thought in my editor, writing a comment next to almost every line just to know where I was when I came back to it. The more I wrote it, the more I loved it.

`sum_1_to_n.asm` was where branching clicked. I wrote the loop as pseudocode in the comments first, then translated it line by line. There's no compare instruction, so you compute I - N into D and jump on its sign:

```text {file="sum_1_to_n.asm"}
(LOOP)
        @I
        D=M

        @N
        D=D-M           // I - N

        @STOP
        D;JGT           // If I-N > 0 (basically i > n), stop
```

`pointer_manipulation.asm` was the coolest of the three, because it's a pointer in its rawest form. To set `arr[i] = -1`, you add the base address and the index straight into A, and then whatever you write to M lands there:

```text {file="pointer_manipulation.asm"}
        @ARR
        D=M

        @I
        A=D+M   // arr + i
        M=-1    // take memory of arr + i (basically ram[arr + i]) and set it to -1
```

## The computer

Project 5 puts it all together, and because everything under it was already built and tested by then, it was much easier than I expected. The CPU is the whole datapath. The top bit of an instruction says whether it's an A-instruction (load a value into A) or a C-instruction (compute something), and in a C-instruction the rest of the bits wire up almost directly: one bit picks A or M as the ALU's second input, six go straight into the ALU's control pins, three say where the result goes (A, D, M), and three are the jump condition, checked against the ALU's `zr` and `ng` flags. Logic bugs were very common here and infuriating to fix, because a wrong bit doesn't crash anything, it just quietly does the wrong thing. But of course, that was part of the fun.

Writing the memory was the coolest part, because by that point memory is completely unmasked: it's nothing more than an address and a value, with endless ways to play with that. The Memory chip splits the 15-bit address with two DMuxes: bit 14 picks the RAM16K or the I/O, and bit 13 picks the screen or the keyboard.

And then the top of the whole thing, the most abstract chip there is:

```text {file="Computer.hdl"}
    CPU(inM=memOut , instruction=application , reset=reset , outM=memin , writeM=memload , addressM=memaddress , pc=counter );
    Memory(in=memin , load=memload , address=memaddress , out=memOut );
    ROM32K(address=counter , out=application );
```

Three parts. You fill in the inputs and outputs, and it just works, and apart from the flip-flop and the I/O chips, every chip under those three lines is one I made by hand, starting from a single NAND gate.

## About the repo

[The repo](https://github.com/spaceadler/nand2tetris) has my chips for projects 1 to 5 and the three assembly programs. A cleanup in November 2026 fixed two small bugs (the constants and exit test in `pointer_manipulation.asm`, and Memory now reads 0 above the keyboard's address). The assembler in there is a stand-in written by an AI assistant, since my original got lost, and the file says so.
