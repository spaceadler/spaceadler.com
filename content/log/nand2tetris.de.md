+++
title = "nand2tetris: ein Computer aus einem Gatter"
date = 2026-12-01T19:30:00Z
updated = 2026-12-29
summary = "Ein 16-Bit-Computer, aufgebaut aus einem einzigen Logikgatter, von Not und And bis zu einer CPU, die ihre eigenen Programme ausführt. Hier steht, wie die Teile zusammenpassen und wie viele Gatter jedes davon kostet."
tags = ["Mission", "HDL", "Assembly"]
+++

Ich studiere Computer, und irgendwann ist mir aufgefallen, dass ich nicht hätte sagen können, woraus einer besteht. [From Nand to Tetris](https://www.nand2tetris.org/) ist ein kostenloser Kurs, der das beantwortet, indem man einen baut. Man bekommt ein einziges Logikgatter und eine Beschreibung von jedem Chip auf dem Weg nach oben, und die Chips schreibt man selbst in HDL, einer Sprache, die Schaltungen beschreibt. Die Hardware-Hälfte habe ich um den Jahreswechsel herum gemacht, und das hier steckt darin.

## Alles kommt aus Nand

Ein NAND-Gatter hat zwei Eingänge und gibt nur dann eine 0 aus, wenn beide 1 sind. Wenn man beide Eingänge an dieselbe Leitung hängt, bekommt man ein Not, und ab da ist jedes weitere Gatter eine Kombination aus denen, die man schon hat. Das hier ist Or:

```text {file="Or.hdl"}
    Not(in=a , out=nota );
    Not(in=b , out=notb );
    Nand(a=nota , b=notb , out=out );
```

HDL sieht aus wie Code, aber es gibt darin keine Reihenfolge. Jede Zeile ist ein Bauteil, das die ganze Zeit da ist, und die Namen sind Leitungen. Es hat eine Weile gedauert, bis ich es nicht mehr von oben nach unten gelesen habe.

{{< diagram viewbox="0 0 760 290" caption="Jeder Chip ist aus den Chips darüber gebaut. Nur das Flipflop und die I/O-Chips gibt der Kurs vor." alt="Zwei Spalten von Chips. Links führt Nand zu den Logikgattern, dann zu den Addierern, dann zur ALU. Rechts führt das DFF zu den Registern und zum RAM, dann zur CPU, dann zum Computer. Die Gatter liefern über Mux und DMux an die Register, und die ALU liefert an die CPU." >}}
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
<rect class="fill" x="500" y="20" width="200" height="40"/><text x="600" y="45">DFF (vorgegeben)</text>
<rect class="fill" x="500" y="90" width="200" height="40"/><text x="600" y="115">Bit ... RAM16K, PC</text>
<rect class="fill" x="500" y="160" width="200" height="40"/><text x="600" y="185">CPU</text>
<rect class="fill" x="500" y="230" width="200" height="40"/><text x="600" y="255">Computer</text>
<text class="label" x="380" y="100">Mux, DMux</text>
{{< /diagram >}}

Am häufigsten habe ich den Mux gebraucht, der zwei Eingänge hat und einen dritten, der auswählt, welcher von beiden durchkommt. In einem Programm stünde da ein `if`, und nur eins von beiden würde passieren. Hardware macht immer beides, und ein Mux wirft ein Ergebnis weg.

## Eine ALU mit sechs Schaltern

Die ALU macht alles, was mit Rechnen zu tun hat, und sie ist kleiner, als ich erwartet hatte. Sie hat einen Addierer und ein And. Der Rest kommt von sechs Steuerbits, die einen Eingang auf null setzen, seine Bits umdrehen, zwischen Addieren und And wählen und das Ergebnis umdrehen können:

| Ergebnis | zx | nx | zy | ny | f | no |
|---|---|---|---|---|---|---|
| `x+y` | 0 | 0 | 0 | 0 | 1 | 0 |
| `x-y` | 0 | 1 | 0 | 0 | 1 | 1 |
| `x+1` | 0 | 1 | 1 | 1 | 1 | 1 |
| `x&y` | 0 | 0 | 0 | 0 | 0 | 0 |
| `x\|y` | 0 | 1 | 0 | 1 | 0 | 1 |

Eine Schaltung fürs Subtrahieren gibt es darin nicht. Wenn man alle Bits einer Zahl umdreht, bekommt man minus diese Zahl, minus eins. Dreht man also `x` um, addiert `y` und dreht die Summe wieder um, heben sich die zusätzlichen Einsen auf, und übrig bleibt `x-y`. Or funktioniert ähnlich, aus einem And und dreimal Umdrehen.

Die ALU meldet auch, ob ihr Ergebnis null oder negativ ist. Negativ bekommt man geschenkt, das ist einfach das erste Bit. Für null muss man sich alle sechzehn Bits anschauen, und wegen dieser zwei kleinen Leitungen gibt es auf diesem Computer später überhaupt ein `if`.

## Speicher ist eine Schleife

Keins dieser Gatter merkt sich etwas. Dafür gibt einem der Kurs noch ein Bauteil, ein Flipflop, das immer das ausgibt, was es einen Takt vorher bekommen hat. Um einen Wert länger zu behalten, führt man den Ausgang zurück zum Eingang, und dazwischen sitzt ein Mux, der entscheidet, ob der alte Wert bleibt oder ein neuer kommt:

```text {file="Bit.hdl"}
    DFF(in=muxOut , out=dffOut , out=out);
    Mux(a=dffOut , b=in , sel=load , out=muxOut );
```

Sechzehn davon sind ein Register, und acht Register sind ein kleiner RAM. Danach besteht jede Größe aus der Größe davor, wobei ein Teil der Adresse den Block auswählt und der Rest nach innen weitergegeben wird. Am Ende steht ein RAM mit 16.384 Registern, und seine Datei ist nur ein paar Zeilen lang.

## Wie die CPU entscheidet

Ein Befehl hat auf diesem Computer sechzehn Bits. Ist das erste eine 0, ist der Rest eine Zahl, die in ein Register namens A kommt. Ist es eine 1, sind die übrigen Bits Leitungen, die direkt zu den Teilen der CPU führen. Sechs davon sind die Steuerbits der ALU, drei sagen, wo das Ergebnis gespeichert wird, und drei, wann gesprungen wird. Dazwischen übersetzt niemand den Befehl, und das hat mich am meisten überrascht.

Der Sprung ist daran mein Lieblingsteil, denn mehr steckt nicht dahinter:

```text {file="CPU.hdl"}
    And(a=instruction[2], b=ng, out=jlt);
    And(a=instruction[1], b=zr, out=jeq);
    And(a=instruction[0], b=pos, out=jgt);
```

Es gibt je ein Bit für kleiner als, gleich und größer als null, und jedes wird mit dem verglichen, was die ALU gerade gemeldet hat. Setzt man alle drei, stimmt immer eins davon, und man hat einen Sprung ohne Bedingung. Jede Schleife und jedes `if` landet am Ende hier.

Die meiste Mühe hat mir der Programmzähler gemacht, in dem die Nummer des nächsten Befehls steht:

```text {file="PC.hdl"}
    Inc16(in=loop, out=incout);
    Mux16(a=loop, b=incout, sel=inc, out=m1);
    Mux16(a=m1, b=in, sel=load, out=m2);
    Mux16(a=m2, b=false, sel=reset, out=m3);
    Register(in=m3, load=true, out=out, out=loop);
```

Er zählt hoch, springt oder geht zurück auf null, und manchmal soll er mehreres davon gleichzeitig tun. Der letzte Mux gewinnt, die Reihenfolge der Zeilen ist also die Rangfolge, und reset muss als Letztes kommen. Falls du das nachbaust, zeichne die CPU, bevor du etwas davon schreibst. Ich bin nur durchgekommen, weil ich sie immer wieder neu gezeichnet habe.

## Was das an Gattern kostet

Hinterher habe ich jeden Chip bis auf die NANDs zerlegen und zählen lassen:

| Chip | NAND-Gatter |
|---|---|
| Not | 1 |
| And | 2 |
| Mux | 8 |
| Xor | 9 |
| Add16 | 386 |
| ALU | 1.280 |
| CPU | 2.718 |
| RAM16K | 4.276.091 |

Die Flipflops sind da nicht dabei, und auch nicht der Programmspeicher, der Bildschirm und die Tastatur, die der Kurs mitbringt. Die CPU macht weniger als ein Zehntelprozent des Ganzen aus, und fast alles andere ist Speicher.

Sparsam ist dieser Computer auch nicht. Ein Xor geht mit vier NANDs, und meins braucht neun, weil ich es aus Nots, Ands und einem Or gebaut habe, so wie ich es aufschreiben würde. Im Simulator kostet das nichts, und auf einem echten Chip müsste es jemand bezahlen.

## Wo es aufhört

Entworfen hat diesen Computer der Kurs, und ich habe seine Chips gebaut. Er läuft in einem Simulator, es steht also kein Kasten auf meinem Schreibtisch. In der zweiten Hälfte geht es mit einem Compiler und einer eigenen objektorientierten Sprache weiter, und davor bin ich ausgestiegen, weil ich in C zu Tetris kommen wollte. Daraus ist [spacetetris](/de/log/spacetetris/) geworden.

Wenn du den Kurs machen willst, brauchst du für das erste Kapitel nur einen Browser und etwas Papier. Das Assembler-Kapitel würde ich allerdings ans Ende schieben. Es kommt mitten in der Hardware, und direkt vor der CPU muss man sich dann wieder in Schaltungen hineindenken. Meine Chips und Programme liegen [im Repo](https://github.com/spaceadler/nand2tetris). (Den Assembler darin hat eine KI geschrieben, weil der, den ich hatte, verloren gegangen ist, und das steht auch in der Datei.)

Wie es war, das zu bauen, erzähle ich im Video (auf Englisch), zusammen mit dem Moment, in dem ich fast aufgehört hätte, und einem Befehl, von dem ich geträumt habe, bevor ich einen Computer dafür hatte. [Hier kannst du es anschauen](https://www.youtube.com/watch?v=43_gaSCSE5A).
