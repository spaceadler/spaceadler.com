+++
title = "nand2tetris: a computer from one gate"
date = 2026-12-01T19:30:00Z
updated = 2026-12-29
summary = "I started studying computers without knowing what they're made of, so I built one out of a single logic gate. It involved a notebook, a program counter that nearly made me quit, and an instruction I'd dreamed about."
tags = ["Mission", "HDL", "Assembly"]
+++

My first ever memory is playing GTA 4 on a laptop in my crib, so it made sense that I'd end up studying computers. Then I got to university and realised I had no idea what they're made of. I mean, silicon, obviously. But how do you organize silicon so that it lets me watch YouTube, or play Siege with my friends?

It's not like I never tried. As a kid I went to programming courses pretty much every second summer (Scratch, HTML, Construct 2, App Inventor), and they were fun, but it never really clicked. Then at a hackathon somebody told me about a kind of hardware you program by describing the circuit itself, and that it was really hard and that I should look into it. So I looked into it, and after a bunch of googling I ended up at a free course called [From Nand to Tetris](https://www.nand2tetris.org/). It gives you one part, and you have to build the rest of the computer.

I also made [a video about this](https://www.youtube.com/watch?v=43_gaSCSE5A), if you'd rather watch it.

## A really stubborn lamp

The part is called a NAND gate, and the easiest way to think of it is a stubborn lamp with two switches. The lamp is on. You flip one switch and it's still on, you flip the other one instead and it's still on, and it only goes off when both of them are on. That's everything it does, and the course tells you that you can build anything out of it, which is a big thing to say about a lamp.

So I opened a notebook, because I wanted to be sure. The first thing I needed was something that says the opposite, where you give it a one and get a zero. If you tie the two switches together they're always both on or both off, and now the lamp does the exact opposite of the switch, and that's a Not. A NAND with a Not behind it is an And, and Or is the same trick from the other side, where you flip both inputs before they go in:

```text {file="Or.hdl"}
    Not(in=a , out=nota );
    Not(in=b , out=notb );
    Nand(a=nota , b=notb , out=out );
```

I filled page after page with these. One of the pages just says that this is electrical engineering and it's so cool, and around Xor, which means one or the other but not both, I drew hearts. (I'm not going to explain that.) It felt like I'd turned on a muscle I didn't know I had.

Then there's the Mux, which is basically a railway switch, two tracks come in and you pick which one goes through. And then you do all of it again sixteen times next to each other, because one bit doesn't get you very far. That part is mostly the same line sixteen times, so I'll spare you.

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

## The thing I was afraid of

The piece of the computer that does the maths is called the ALU, and I was genuinely scared of it. I had a few Ands and some railway switches, and from that I was supposed to make something that calculates, and that also raises the right flags when the result is zero or negative.

You start with one plus one. You add the way you did in school, where you write down a digit and carry the one, and in zeros and ones the digit is an Xor and the carry is an And. I already had both of those lying around. Put sixteen of them in a row, each carry going into the next (you need a slightly bigger version for that, but it's the same idea), and you can add.

And then I went looking for the part that subtracts, and there isn't one. This is my favourite trick in the whole thing. Take seven minus five in four bits. You flip every bit of the seven, you add the five, and you flip every bit of what comes out:

```text
7        0111
flip     1000
add 5    1101
flip     0010   which is 2
```

It's still just adding, wearing a disguise. The big scary ALU turned out to be an adder, an And, and six switches that flip things or set them to zero.

I wrote it line by line, ran the test, and it was wrong, because I'd mixed up my inputs in two places. I fixed those, ran it again, it passed, and I just sat there like, wait, that's it?

## 40219

While I was still building the ALU, I dreamed in assembly. I'm serious, I wrote it down when I woke up. There were six functions, and the first two had a neon jello halo around them, somewhere between red and pink, and the one that did the computing was called 40219. I have no idea why.

That was on 1 January, and at that point I didn't have a computer, I had an ALU and a notebook. I put the number in the README that evening anyway and went on with the course. Keep it in mind, though.

## Teaching it to remember

The course gives you one more part that you don't build yourself, a flip-flop, and it's a really bad memory. Whatever you give it, it gives you back one tick later, and then it's gone. So you take what comes out and feed it back in, and now it keeps telling itself the same thing until you tell it something else:

```text {file="Bit.hdl"}
    DFF(in=muxOut , out=dffOut , out=out);
    Mux(a=dffOut , b=in , sel=load , out=muxOut );
```

That's one bit that remembers. Sixteen of those are a number, eight of those numbers are a small block, eight of those blocks are a bigger one, and you keep going until you have sixteen thousand numbers. If you count all the way down, that memory alone is about 4.3 million NAND gates, and I never had to think about more than eight things at once.

## Two hands

Then the course switches to assembly, the computer's own language, and it was so weird at first. You get two places to put things. One is called D, and the other one is called A and is a value and an address at the same time. So you pick something up, you put it down, you pick up the next thing. On a RISC-V chip, adding two numbers from two registers is one line, `add x5, x6, x7`. If those three live in memory here, it's six:

```text
@6
D=M
@7
D=D+M
@5
M=D
```

And then it clicked and I didn't want to stop. You have to hold the whole thing in your head while you write it, and being that focused felt exactly like working out Xor in the notebook. What I liked most is that if and else aren't even real. They're a jump to a different line, so basically goto, which everybody tells you never to use. This is the start of a loop that adds up all the numbers from 1 to n:

```text {file="sum_1_to_n.asm"}
(LOOP)
        @I
        D=M

        @N
        D=D-M           // I - N

        @STOP
        D;JGT           // If I-N > 0 (basically i > n), stop
```

If I did the course again, I'd leave the assembly for the very end, though. You're in the middle of building hardware, you switch your brain over to programming, and then you have to switch it back for the hardest part of the whole thing.

## Komplett Theater

Up to here every part came with a clear job, this goes in and that comes out. For the CPU I got a schematic, and that was basically it. I thought it would be like the ALU, just a bit more, and it was so much harder than that. The tests were long programs in assembly, and I couldn't even work out what they were testing.

So I did what I always do and drew it, and then I drew it again. The result of the maths wasn't connected to the output, or a Mux was asking the wrong question, or one was missing completely because I hadn't understood that I needed it. I put wires in, I took them out, I moved everything around, and at some point I coloured the whole canvas blue and drew on it in white, like an actual blueprint, because apparently that's who I was now. In German you'd say *es war komplett Theater*.

The worst one was the program counter. All it does is remember which line you're on, that's its whole job, and it made me lose my mind:

```text {file="PC.hdl"}
    Inc16(in=loop, out=incout);
    Mux16(a=loop, b=incout, sel=inc, out=m1);
    Mux16(a=m1, b=in, sel=load, out=m2);
    Mux16(a=m2, b=false, sel=reset, out=m3);
    Register(in=m3, load=true, out=out, out=loop);
```

It's five lines. It adds one, unless you tell it to jump, unless you tell it to start over, and the order of those three is the entire problem. I almost quit over this.

I went back and forth on that CPU until I had the whole computer in my head and could follow a number from one end to the other without looking. Then I wrote the top of it, the last chip there is:

```text {file="Computer.hdl"}
    CPU(inM=memOut , instruction=application , reset=reset , outM=memin , writeM=memload , addressM=memaddress , pc=counter );
    Memory(in=memin , load=memload , address=memaddress , out=memOut );
    ROM32K(address=counter , out=application );
```

## Turning it on

It isn't a box on my desk, it runs in a simulator. But I took that little program I'd written back when I was learning assembly, and I loaded it into a computer where I knew what every single wire was doing. The clock ticks once a second, so you can watch it think. It adds one number, checks if it's done, and jumps back up. Then I turned the speed all the way up, and the right number came out, and that's still my proudest moment of the whole thing.

As far as I remember I finished around the end of January, called it a victory and went to sleep.

And then there's 40219. A while after all of this I looked at that number again. In zeros and ones it's `1001110100011011`, which is exactly sixteen digits, and that's the size of an instruction on this computer. If it starts with a one, that means compute.

So I ran it on my CPU, in a small simulator that goes through my own chips gate by gate. It takes a number out of memory, flips every single bit and puts it back, and then it jumps if the result isn't negative. The course's manual has a list of the operations you're supposed to use, and this one isn't on it. It runs anyway. I'd dreamed up an instruction, and about a month later I'd built the machine that could run it.

## No magic

It would be fair to ask if anybody has ever done this for real, and somebody has. The logic of the computer that flew to the Moon was built out of [one single kind of chip](https://airandspace.si.edu/stories/editorial/apollo-guidance-computer-and-first-silicon-chips), nearly five thousand of them. Theirs was a NOR, which is NAND's sibling and the only other gate that can do this on its own. The idea was that if your whole computer is one part, you only have to learn to trust one part.

My CPU is 2,718 NANDs, and whatever you're reading this on is the same idea, just a ridiculous number of times. I used to think there was some magic in there, and I like it a lot better now that I know there isn't. It's also made me a bit annoying about browser tabs that need 400 MB.

The course designed this computer, by the way, and I built its chips. The flip-flop, the program memory, the screen and the keyboard are given. There's also a second half, where you write a high-level language of your own and make Tetris in it, and I stopped before that, because I had [a different idea about that part](/en/log/spacetetris/).

If you want to try it, all you need is a browser and something to draw on. Start with the NAND and try to get a Not out of it before you read on. My chips are [in the repo](https://github.com/spaceadler/nand2tetris) if you get stuck, together with the assembly programs. (The assembler in there was written by an AI, because the one I had got lost, and the file says so.)
