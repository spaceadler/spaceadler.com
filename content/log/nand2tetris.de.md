+++
title = "nand2tetris: ein Computer aus einem Gatter"
date = 2026-12-01T19:30:00Z
updated = 2026-12-29
summary = "Ich habe angefangen, Computer zu studieren, ohne zu wissen, woraus sie bestehen, also habe ich einen aus einem einzigen Logikgatter gebaut. Mit dabei sind ein Notizbuch, ein Programmzähler, wegen dem ich fast aufgehört hätte, und ein Befehl, von dem ich geträumt habe."
tags = ["Mission", "HDL", "Assembly"]
+++

Meine allererste Erinnerung ist, wie ich im Gitterbett auf einem Laptop GTA 4 spiele, also war es irgendwie klar, dass ich mal was mit Computern studiere. Dann kam ich an die Uni und habe gemerkt, dass ich keine Ahnung habe, woraus die eigentlich bestehen. Also, Silizium, klar. Aber wie ordnet man Silizium so an, dass ich damit YouTube schauen oder mit meinen Freunden Siege spielen kann?

Versucht hatte ich es ja. Als Kind war ich ungefähr jeden zweiten Sommer in Programmierkursen (Scratch, HTML, Construct 2, App Inventor), und die haben Spaß gemacht, aber richtig Klick gemacht hat es nie. Dann hat mir jemand auf einem Hackathon von einer Art Hardware erzählt, die man programmiert, indem man die Schaltung selbst beschreibt, und dass das richtig schwer ist und ich es mir mal anschauen soll. Das habe ich gemacht, und nach einer Menge Googeln bin ich bei einem kostenlosen Kurs namens [From Nand to Tetris](https://www.nand2tetris.org/) gelandet. Er gibt einem ein einziges Bauteil, und den Rest des Computers muss man selbst bauen.

Es gibt dazu auch [ein Video von mir](https://www.youtube.com/watch?v=43_gaSCSE5A) (auf Englisch), falls du lieber schaust als liest.

## Eine ziemlich sture Lampe

Das Bauteil heißt NAND-Gatter, und am einfachsten stellt man es sich als sture Lampe mit zwei Schaltern vor. Die Lampe ist an. Man legt einen Schalter um und sie ist immer noch an, man legt stattdessen den anderen um und sie ist immer noch an, und aus geht sie erst, wenn beide an sind. Mehr macht sie nicht, und der Kurs behauptet, dass man daraus alles bauen kann, was für eine Lampe ganz schön viel verlangt ist.

Also habe ich ein Notizbuch aufgeschlagen, weil ich sichergehen wollte. Als Erstes brauchte ich etwas, das das Gegenteil sagt, wo man eine Eins reingibt und eine Null rauskommt. Wenn man die beiden Schalter zusammenbindet, sind sie immer beide an oder beide aus, und dann macht die Lampe genau das Gegenteil vom Schalter, und das ist ein Not. Ein NAND mit einem Not dahinter ist ein And, und Or ist derselbe Trick von der anderen Seite, nur dass man beide Eingänge umdreht, bevor sie reingehen:

```text {file="Or.hdl"}
    Not(in=a , out=nota );
    Not(in=b , out=notb );
    Nand(a=nota , b=notb , out=out );
```

Damit habe ich Seite um Seite gefüllt. Auf einer steht einfach nur, dass das Elektrotechnik ist und wie cool das ist, und um das Xor, also das eine oder das andere, aber nicht beide, habe ich Herzchen gemalt. (Das erkläre ich jetzt nicht.) Es hat sich angefühlt, als hätte ich einen Muskel angeschaltet, von dem ich nichts wusste.

Dann gibt es noch den Mux, der im Grunde eine Weiche ist, zwei Gleise kommen rein, und man sucht aus, welches durchgeht. Und dann macht man das alles nochmal, sechzehnmal nebeneinander, weil man mit einem Bit nicht weit kommt. Das ist größtenteils sechzehnmal dieselbe Zeile, also erspare ich dir das.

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

## Das Ding, vor dem ich Angst hatte

Der Teil des Computers, der rechnet, heißt ALU, und vor der hatte ich wirklich Angst. Ich hatte ein paar Ands und ein paar Weichen, und daraus sollte etwas werden, das rechnen kann und mir auch noch richtig meldet, wenn das Ergebnis null oder negativ ist.

Man fängt mit eins plus eins an. Man addiert wie in der Schule, schreibt eine Ziffer hin und merkt sich den Übertrag, und bei Nullen und Einsen ist die Ziffer ein Xor und der Übertrag ein And. Beides lag bei mir schon rum. Sechzehn davon in einer Reihe, bei denen jeder Übertrag in den nächsten geht (dafür braucht man eine etwas größere Version, aber die Idee ist dieselbe), und schon kann man addieren.

Und dann habe ich das Teil gesucht, das subtrahiert, und es gibt keins. Das ist mein Lieblingstrick an der ganzen Sache. Nehmen wir sieben minus fünf mit vier Bits. Man dreht jedes Bit der Sieben um, addiert die Fünf und dreht jedes Bit vom Ergebnis wieder um:

```text
7           0111
umdrehen    1000
plus 5      1101
umdrehen    0010   also 2
```

Es ist immer noch nur Addieren, bloß verkleidet. Die große, gruselige ALU war am Ende ein Addierer, ein And und sechs Schalter, die Dinge umdrehen oder auf null setzen.

Ich habe sie Zeile für Zeile geschrieben, den Test laufen lassen, und es war falsch, weil ich an zwei Stellen meine Eingänge vertauscht hatte. Ich habe das korrigiert, nochmal getestet, es ging durch, und ich saß einfach nur da und dachte, Moment, das war's?

## 40219

Während ich noch an der ALU gebaut habe, habe ich in Assembler geträumt. Im Ernst, ich habe es nach dem Aufwachen aufgeschrieben. Es gab sechs Funktionen, die ersten beiden hatten so einen neonfarbenen Wackelpudding-Schein, irgendwo zwischen Rot und Pink, und die, die gerechnet hat, hieß 40219. Keine Ahnung, warum.

Das war am 1. Januar, und da hatte ich noch keinen Computer, ich hatte eine ALU und ein Notizbuch. Die Zahl habe ich an dem Abend trotzdem in die README geschrieben und dann mit dem Kurs weitergemacht. Merk sie dir aber.

## Wie er sich etwas merkt

Der Kurs gibt einem noch ein Bauteil, das man nicht selbst baut, ein Flipflop, und das hat ein richtig schlechtes Gedächtnis. Was man ihm gibt, gibt es einen Takt später zurück, und dann ist es weg. Also nimmt man das, was rauskommt, und führt es wieder hinein, und jetzt erzählt es sich so lange dasselbe, bis man ihm etwas anderes sagt:

```text {file="Bit.hdl"}
    DFF(in=muxOut , out=dffOut , out=out);
    Mux(a=dffOut , b=in , sel=load , out=muxOut );
```

Das ist ein Bit, das sich etwas merkt. Sechzehn davon sind eine Zahl, acht solche Zahlen sind ein kleiner Block, acht solche Blöcke ein größerer, und so geht es weiter, bis man sechzehntausend Zahlen hat. Wenn man bis ganz nach unten zählt, sind das allein für den Speicher ungefähr 4,3 Millionen NAND-Gatter, und ich musste nie an mehr als acht Dinge gleichzeitig denken.

## Zwei Hände

Dann wechselt der Kurs zu Assembler, der eigenen Sprache des Computers, und das war am Anfang so komisch. Man hat zwei Stellen, an denen man etwas ablegen kann. Die eine heißt D, und die andere heißt A und ist gleichzeitig ein Wert und eine Adresse. Also hebt man etwas auf, legt es ab und hebt das Nächste auf. Auf einem RISC-V-Chip ist die Addition von zwei Registern eine Zeile, `add x5, x6, x7`. Wenn die drei hier im Speicher liegen, sind es sechs:

```text
@6
D=M
@7
D=D+M
@5
M=D
```

Und dann hat es Klick gemacht, und ich wollte nicht mehr aufhören. Man muss beim Schreiben das Ganze im Kopf behalten, und so konzentriert zu sein hat sich genauso angefühlt wie das Xor im Notizbuch. Am besten fand ich, dass es if und else gar nicht wirklich gibt. Das sind Sprünge in eine andere Zeile, also im Grunde goto, von dem einem alle sagen, dass man es nie benutzen soll. So fängt eine Schleife an, die alle Zahlen von 1 bis n zusammenzählt:

```text {file="sum_1_to_n.asm"}
(LOOP)
        @I
        D=M

        @N
        D=D-M           // I - N

        @STOP
        D;JGT           // If I-N > 0 (basically i > n), stop
```

Wenn ich den Kurs nochmal machen würde, käme Assembler bei mir allerdings ganz zum Schluss. Man steckt mitten in der Hardware, muss im Kopf auf Programmieren umschalten und dann für den schwersten Teil von allem wieder zurück.

## Komplett Theater

Bis hierhin hatte jedes Teil eine klare Aufgabe, das geht rein und das kommt raus. Für die CPU habe ich einen Schaltplan bekommen, und das war es im Grunde. Ich dachte, die wird wie die ALU, nur ein bisschen mehr, und sie war so viel schwerer. Die Tests waren lange Programme in Assembler, und ich habe nicht mal verstanden, was die überhaupt testen.

Also habe ich gemacht, was ich immer mache, und habe es gezeichnet, und dann nochmal. Das Ergebnis der Rechnung war nicht mit dem Ausgang verbunden, oder ein Mux hat die falsche Frage gestellt, oder einer hat komplett gefehlt, weil ich nicht verstanden hatte, dass ich ihn brauche. Ich habe Leitungen gezogen, wieder gelöscht und alles verschoben, und irgendwann habe ich die ganze Fläche blau gemacht und weiß darauf gezeichnet, wie auf einer echten Blaupause, weil ich jetzt anscheinend so jemand war. Es war komplett Theater.

Am schlimmsten war der Programmzähler. Er merkt sich nur, in welcher Zeile man gerade ist, das ist seine ganze Aufgabe, und er hat mich wahnsinnig gemacht:

```text {file="PC.hdl"}
    Inc16(in=loop, out=incout);
    Mux16(a=loop, b=incout, sel=inc, out=m1);
    Mux16(a=m1, b=in, sel=load, out=m2);
    Mux16(a=m2, b=false, sel=reset, out=m3);
    Register(in=m3, load=true, out=out, out=loop);
```

Das sind fünf Zeilen. Er zählt eins weiter, außer man sagt ihm, er soll springen, außer man sagt ihm, er soll von vorne anfangen, und die Reihenfolge von diesen dreien ist das ganze Problem. Deswegen hätte ich fast aufgehört.

Ich bin bei dieser CPU so lange hin und her, bis ich den ganzen Computer im Kopf hatte und einer Zahl von einem Ende zum anderen folgen konnte, ohne hinzuschauen. Dann habe ich die Spitze geschrieben, den letzten Chip, den es gibt:

```text {file="Computer.hdl"}
    CPU(inM=memOut , instruction=application , reset=reset , outM=memin , writeM=memload , addressM=memaddress , pc=counter );
    Memory(in=memin , load=memload , address=memaddress , out=memOut );
    ROM32K(address=counter , out=application );
```

## Einschalten

Es ist kein Kasten auf meinem Schreibtisch, das Ganze läuft in einem Simulator. Aber ich habe das kleine Programm von vorhin genommen, das ich beim Assembler-Lernen geschrieben hatte, und es in einen Computer geladen, bei dem ich von jeder einzelnen Leitung wusste, was sie macht. Der Takt geht einmal pro Sekunde, man kann ihm also beim Denken zuschauen. Er addiert eine Zahl, schaut, ob er fertig ist, und springt wieder nach oben. Dann habe ich die Geschwindigkeit ganz hochgedreht, und es kam die richtige Zahl raus, und darauf bin ich bei der ganzen Sache bis heute am meisten stolz.

Soweit ich mich erinnere, war ich ungefähr Ende Januar fertig, habe das als Sieg verbucht und bin schlafen gegangen.

Und dann ist da noch 40219. Eine Weile später habe ich mir die Zahl nochmal angeschaut. In Nullen und Einsen ist sie `1001110100011011`, also genau sechzehn Stellen lang, und genau so lang ist auf diesem Computer ein Befehl. Und wenn er mit einer Eins anfängt, soll der Computer etwas ausrechnen.

Also habe ich sie auf meiner CPU laufen lassen, in einem kleinen Simulator, der Gatter für Gatter durch meine eigenen Chips geht. Sie holt eine Zahl aus dem Speicher, dreht jedes einzelne Bit um, legt sie zurück und springt, wenn das Ergebnis nicht negativ ist. Im Handbuch zum Kurs steht eine Liste mit den Operationen, die man benutzen soll, und die hier ist nicht dabei. Sie läuft trotzdem. Ich hatte einen Befehl geträumt und ungefähr einen Monat später die Maschine gebaut, die ihn ausführen kann.

## Keine Magie

Man kann sich natürlich fragen, ob das schon mal jemand im Ernst gemacht hat, und ja, hat jemand. Die Logik des Computers, der zum Mond geflogen ist, bestand aus [einer einzigen Sorte Chip](https://airandspace.si.edu/stories/editorial/apollo-guidance-computer-and-first-silicon-chips), fast fünftausend Stück davon. Bei denen war es ein NOR, also der Bruder vom NAND und das einzige andere Gatter, das so etwas allein kann. Die Idee dahinter war, dass man nur einem Teil vertrauen lernen muss, wenn der ganze Computer aus einem Teil besteht.

Meine CPU besteht aus 2.718 NANDs, und das, worauf du das hier gerade liest, ist dieselbe Idee, nur absurd oft. Früher dachte ich, da wäre irgendeine Magie drin, und seit ich weiß, dass da keine ist, gefällt es mir viel besser. Außerdem bin ich seitdem ein bisschen anstrengend, wenn ein Browser-Tab 400 MB braucht.

Entworfen hat diesen Computer übrigens der Kurs, und ich habe die Chips dafür gebaut. Das Flipflop, der Programmspeicher, der Bildschirm und die Tastatur sind vorgegeben. Es gibt auch noch eine zweite Hälfte, in der man seine eigene Hochsprache schreibt und darin Tetris macht, und davor habe ich aufgehört, weil ich [für diesen Teil eine andere Idee hatte](/de/log/spacetetris/).

Wenn du es ausprobieren willst, brauchst du nur einen Browser und etwas zum Zeichnen. Fang mit dem NAND an und versuch, ein Not daraus zu machen, bevor du weiterliest. Meine Chips liegen [im Repo](https://github.com/spaceadler/nand2tetris), falls du hängen bleibst, zusammen mit den Assembler-Programmen. (Den Assembler darin hat eine KI geschrieben, weil der, den ich hatte, verloren gegangen ist, und das steht auch in der Datei.)
