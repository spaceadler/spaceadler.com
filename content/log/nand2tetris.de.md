+++
title = "nand2tetris: ein Computer aus einem Gatter"
date = 2026-12-01T19:30:00Z
summary = "Der Hack-Computer, gebaut aus einem einzigen NAND-Gatter: ein Notizbuch voller Wahrheitstabellen, eine ALU, die leichter war als gedacht, und eine Assemblersprache mit zwei Registern."
tags = ["Mission", "HDL", "Assembly"]
+++

nand2tetris gibt dir ein einziges Logikgatter, NAND, und lässt dich daraus einen ganzen Computer bauen, Chip für Chip, in einer kleinen Hardwarebeschreibungssprache. Den Hardware-Teil (Projekte 1 bis 5) habe ich in meinem ersten Semester gemacht, und es ist bis heute das Projekt, durch das alles andere auf dieser Seite für mich Sinn ergeben hat, weil danach keine Black Box mehr zwischen einem Gatter und einem laufenden Programm übrig ist.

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

## Alles aus einem Gatter herleiten

Das erste Projekt sind die Grundgatter: Not, And, Or, Xor, Mux und DMux, dann ihre 16-Bit-Versionen, dann die Mehrweg-Varianten wie Or8Way und Mux8Way16. Schwer war davon nichts, aber ich wollte nichts nachschlagen, also habe ich jedes Gatter selbst hergeleitet. Das hieß: ein Notizbuch aufschlagen und es komplett mit Wahrheitstabellen und logischen Ausdrücken füllen, und ehrlich gesagt hat sich das damals großartig angefühlt.

Jedes Gatter benutzt nur die davor. Or zum Beispiel ist das De-Morgan-Gesetz als Verdrahtung (a oder b ist dasselbe wie nicht (nicht a und nicht b)):

```text {file="Or.hdl"}
    Not(in=a , out=nota );
    Not(in=b , out=notb );
    Nand(a=nota , b=notb , out=out );
```

Mux ist dieselbe Idee, nur ausgeschrieben, (a und nicht sel) oder (b und sel), und DMux sind zwei Ands, eins mit `sel` und eins mit dessen Gegenteil. Sobald die stehen, sind die 16-Bit-Versionen größtenteils dieselbe Zeile sechzehnmal mit anderen Indizes.

## Zahlen addieren

Projekt 2 macht aus den Gattern Arithmetik. Ein Halbaddierer ist ein Xor für die Summe und ein And für den Übertrag. Ein Volladdierer hängt zwei Xors für die Summe hintereinander und nimmt zwei Ands und ein Or für den Übertrag. Und Add16 ist ein Halbaddierer ganz unten mit fünfzehn Volladdierern darüber, jeder Übertrag geht in den nächsten, und der letzte wird einfach verworfen.

Mein Lieblingschip im ganzen Kurs ist der Inkrementierer, weil er, sobald es Add16 gibt, genau eine Zeile ist:

```text {file="Inc16.hdl"}
    Add16(a=in , b[0]=true , out=out );
```

Dann die ALU. Ich hatte erwartet, dass sie der schwere Teil wird, und sie hat ehrlich gesagt Spaß gemacht und war viel leichter als gedacht. Sechs Steuerbits machen alles: `zx` und `nx` setzen x auf null oder invertieren es, `zy` und `ny` machen dasselbe mit y, `f` wählt zwischen x + y und x & y, und `no` invertiert das Ergebnis. Diese sechs Bits ergeben 18 Funktionen, und Dinge wie x - y fallen durch das Zweierkomplement einfach mit ab. Nachdenken musste ich beim Null-Flag. `ng` ist einfach das oberste Bit des Ergebnisses, aber `zr` muss alle 16 Bits anschauen, und Or8Way nimmt nur 8, also habe ich das Ergebnis halbiert, jede Hälfte durch ein Or8Way geschickt und das Or der beiden invertiert.

## Speicher

Projekt 3 bringt den einen Chip, den der Kurs vorgibt, statt ihn dich bauen zu lassen: das DFF, ein Flipflop, das in diesem Takt ausgibt, was es im letzten bekommen hat. Alles mit Zustand kommt daraus. Ein Bit ist ein DFF mit einem Mux davor, der entweder den alten Wert zurückführt oder einen neuen lädt, ein Register sind 16 Bits, und RAM8 sind acht Register mit einem DMux8Way, der das Load-Signal verteilt, und einem Mux8Way16, der den Ausgang auswählt. RAM64 sind acht RAM8, und so weiter bis RAM16K, jedes Mal dasselbe Muster eine Ebene höher. Der Programmzähler war der fummelige Teil: ein Inc16 und drei Mux16, so angeordnet, dass reset vor load und load vor inc gewinnt, und dahinter ein Register, das in jedem Takt lädt.

## Ein Abstecher zu Assembly

Kapitel 4 wechselt komplett den Kontext, zum Programmieren in der Hack-Maschinensprache, und das fühlte sich am Anfang komisch an. Hack hat zwei Register: D für Daten und A, das gleichzeitig ein Wert und eine Adresse ist, denn M ist das RAM-Wort, auf das A gerade zeigt. Das war's. Im Vergleich zu etwas wie RV32I, wo du 32 Register mit Namen und Konventionen hast, schiebst du hier ständig Werte zwischen A, D und dem Speicher hin und her, also saß ich tief in Gedanken in meinem Editor und schrieb neben fast jede Zeile einen Kommentar, nur um zu wissen, wo ich war, wenn ich zurückkam. Je mehr ich davon geschrieben habe, desto mehr habe ich es geliebt.

Bei `sum_1_to_n.asm` hat Verzweigen für mich Klick gemacht. Ich habe die Schleife zuerst als Pseudocode in die Kommentare geschrieben und sie dann Zeile für Zeile übersetzt. Einen Vergleichsbefehl gibt es nicht, also rechnest du I - N nach D und springst nach dem Vorzeichen:

```text {file="sum_1_to_n.asm"}
(LOOP)
        @I
        D=M

        @N
        D=D-M           // I - N

        @STOP
        D;JGT           // If I-N > 0 (basically i > n), stop
```

`pointer_manipulation.asm` war das coolste der drei, weil es ein Zeiger in seiner rohesten Form ist. Um `arr[i] = -1` zu setzen, addierst du die Basisadresse und den Index direkt in A, und was du dann nach M schreibst, landet genau dort:

```text {file="pointer_manipulation.asm"}
        @ARR
        D=M

        @I
        A=D+M   // arr + i
        M=-1    // take memory of arr + i (basically ram[arr + i]) and set it to -1
```

## Der Computer

Projekt 5 setzt alles zusammen, und weil bis dahin alles darunter schon gebaut und getestet war, war es viel leichter als erwartet. Die CPU ist der ganze Datenpfad. Das oberste Bit eines Befehls sagt, ob es ein A-Befehl ist (einen Wert nach A laden) oder ein C-Befehl (etwas berechnen), und bei einem C-Befehl werden die restlichen Bits fast direkt verdrahtet: ein Bit wählt A oder M als zweiten Eingang der ALU, sechs gehen direkt an die Steuerpins der ALU, drei sagen, wohin das Ergebnis geht (A, D, M), und drei sind die Sprungbedingung, geprüft gegen die Flags `zr` und `ng` der ALU. Logikfehler waren hier sehr häufig und nervig zu beheben, weil ein falsches Bit nichts abstürzen lässt, es macht einfach still das Falsche. Aber das war natürlich auch Teil des Spaßes.

Den Speicher zu schreiben war der coolste Teil, weil Speicher an diesem Punkt komplett entzaubert ist: nichts weiter als eine Adresse und ein Wert, mit unendlich vielen Möglichkeiten, damit zu spielen. Der Memory-Chip teilt die 15-Bit-Adresse mit zwei DMux auf: Bit 14 wählt zwischen RAM16K und I/O, und Bit 13 zwischen Bildschirm und Tastatur.

Und dann die Spitze des Ganzen, der abstrakteste Chip überhaupt:

```text {file="Computer.hdl"}
    CPU(inM=memOut , instruction=application , reset=reset , outM=memin , writeM=memload , addressM=memaddress , pc=counter );
    Memory(in=memin , load=memload , address=memaddress , out=memOut );
    ROM32K(address=counter , out=application );
```

Drei Teile. Du trägst die Ein- und Ausgänge ein, und es funktioniert einfach, und bis auf das Flipflop und die I/O-Chips ist jeder Chip unter diesen drei Zeilen einer, den ich von Hand gebaut habe, angefangen bei einem einzigen NAND-Gatter.

## Zum Repo

[Das Repo](https://github.com/spaceadler/nand2tetris) enthält meine Chips für die Projekte 1 bis 5 und die drei Assembly-Programme. Ein Aufräumen im November 2026 hat zwei kleine Fehler behoben (die Konstanten und die Abbruchbedingung in `pointer_manipulation.asm`, und Memory liest oberhalb der Tastaturadresse jetzt 0). Der Assembler darin ist ein Ersatz, den ein KI-Assistent geschrieben hat, weil mein Original verloren gegangen ist, und die Datei sagt das auch.
