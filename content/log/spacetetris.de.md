+++
title = "spacetetris"
date = 2026-08-14T07:00:00Z
updated = 2026-12-21
summary = "Wie ich aus einer Zeichnung ein Tetris in C gemacht habe, eine Version veröffentlicht habe, die niemand spielen konnte, und dann herausgefunden habe, was es braucht, um die Regeln einzuhalten, die das JPL der NASA für Code hat, der nicht ausfallen darf."
# War /missions/spacetetris/, bis das Logbuch Missionen und Telemetrie ersetzt hat.
aliases = ["/missions/spacetetris/"]
tags = ["Mission", "C", "MISRA"]
+++

Ich will, dass mein Tetris in einem Spielautomaten auf der Internationalen Raumstation läuft. Damit hat das ganze Projekt angefangen, und es erklärt die meisten seltsamen Entscheidungen darin, zum Beispiel warum ein Spiel über fallende Blöcke 69 Sicherheitsprüfungen hat und sich nach zehn Stunden selbst abschaltet.

## Warum Tetris

Zuerst habe ich an Pac-Man oder Pong gedacht, aber Tetris sah nach dem Spiel aus, bei dem ich am meisten lerne. Es ist nicht besonders schwer, man muss nur unheimlich viel darüber nachdenken, was wann passiert. Der Name steckte mir wahrscheinlich auch noch im Kopf, weil ich im Januar die Hardware-Hälfte von [nand2tetris](/de/log/nand2tetris/) gemacht hatte, wo man aus einem einzigen Logikgatter einen Computer baut, und vor dem Teil aufgehört hatte, der einen zu Tetris bringt. In der zweiten Hälfte schreibt man seine eigene Java-ähnliche Sprache, und ich mag keine objektorientierten Sprachen, also wollte ich auf meinem eigenen Weg zu Tetris kommen.

Mein eigener Weg war C. Wenn man einmal selbst einen Computer gebaut hat, sieht man, dass das wirklich nur Nullen und Einsen sind, so ordentlich sortiert, dass man Abstraktionen darauf stapeln kann. Die erste davon ist Assembler, und die nächste Schicht darüber ist C. Es ist auch ein guter Ort, wenn man nicht jedes Jahr ein neues Web-Framework lernen will. Und viel Flugsoftware ist in C oder C++ geschrieben, und wie soll man C++ können, wenn man C nicht richtig verstanden hat?

Davor habe ich aber den Frühsommer mit einem alten Cyclone II verbracht. Das ist ein FPGA, also ein Chip, den man zu seiner eigenen Schaltung umverdrahten kann. Ich habe einen Volladdierer gebaut, zwei Zähler, die sich auf drei LEDs abwechseln, und einen UART-Sender, der Bytes Bit für Bit über eine Leitung schickt. Darüber schreibe ich irgendwann noch richtig. Wichtig ist hier nur, dass man sich bei Hardware daran gewöhnt, in Zuständen zu denken. Die Schaltung ist immer in genau einem davon, und es muss etwas Bestimmtes passieren, bevor sie in den nächsten geht.

## Ich habe einen Zustandsautomaten gerochen

Wenn man "tetris in c" googelt, findet man vor allem Windows-Programme rund um `conio.h`. Ich wollte die am meisten aufgepumpte Version von Tetris, die es gibt, und von nand2tetris wusste ich, dass man erst den Bauplan braucht und dann die Umsetzung. Also habe ich, bevor ich irgendeinen Code geschrieben habe, ein YouTube-Video angemacht, in dem jemand Tetris spielt, die Zeichen-App auf [meinem eigenen Server](/de/log/homelab/) geöffnet und versucht zu verstehen, was ich da eigentlich sehe.

Und ich habe da drin einen Zustandsautomaten gerochen (man kann natürlich aus allem einen machen, aber der hier hat sich kaum versteckt). Es gibt ein Menü. Ein Teil fällt, und irgendwann kann es nicht weiterfallen. Man setzt es fest, schaut nach vollen Reihen, wartet einen Moment, und das nächste fällt. In VHDL wäre jedes davon ein Zustand geworden, und in C ist es ein `switch` mit ein paar Cases, oder in diesem Fall (haha, Fall) sieben.

{{< diagram viewbox="0 0 760 330" caption="Die sieben Zustände, so wie sie in Version 2 sind." alt="Zustandsmaschine mit sieben Zuständen. menu geht mit der Taste 1 zu game_start. game_start mischt den Bag, setzt ein Teil und geht zu block_fall, das das Teil alle 30 Frames nach unten bewegt und zu block_stop geht, wenn es unten blockiert ist. block_stop fixiert das Teil im Raster und geht zu line_check, das 15 Frames Lock-Delay setzt und zu tetriswait geht, oder zu game_over, wenn die oberste Reihe noch voll ist. tetriswait setzt das nächste Teil und geht zurück zu block_fall, oder zu game_over, wenn kein Platz ist. game_over geht mit der Taste y zurück zu game_start." >}}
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
<text class="label" x="350" y="72">neues Teil</text>
<text class="label" x="460" y="18">Schwerkraft alle 30 Frames</text>
<text class="label" x="570" y="72">blockiert</text>
<text class="label" x="644" y="158">fixieren</text>
<text class="label" x="570" y="222">Lock-Delay</text>
<text class="label" x="512" y="158">nächstes Teil</text>
<text class="label" x="350" y="222">kein Platz</text>
<text class="label" x="460" y="314">oberste Reihe voll</text>
<text class="label" x="256" y="158">'y'</text>
{{< /diagram >}}

So sah das nicht von Anfang an aus. Ich habe es oft neu gezeichnet, weil es ein bisschen danebenlag, sich ewig im Kreis gedreht hat oder einfach falsch war. Aber als die Zeichnung einmal gestimmt hat, war der Code viel leichter, als ich dachte. Sogar die langweiligen Fragen, zum Beispiel was in eine Header-Datei gehört, haben sich größtenteils von selbst beantwortet, weil ich auf die Zeichnung schauen, sehen konnte, was ich brauche, und dann genau diesen Teil geschrieben habe.

## Einen Block drehen

Man würde denken, dass das Drehen der einfache Teil ist. Bei meinem ersten Versuch war ein Teil nach allen vier Drehungen einen Block weiter rechts. (Diese Version hat es nie in git geschafft, das musst du mir also glauben.) Es sieht unwichtig aus, aber dass ein Teil beim Drehen nicht davonwandert, ist für Tetris schon ziemlich grundlegend.

Ich wollte es richtig verstehen, bevor ich die Methode von jemand anderem übernehme, also habe ich Blöcke gezeichnet und versucht, mir im Kopf einen Algorithmus auszudenken. Herausgekommen ist eine Tabelle, in der jedes Teil in allen vier Positionen steht, ausgeschrieben in Einsen und Nullen. Das hier ist das T:

```c {file="tetris.c"}
{// TANGO
 {{0, 1, 0, 0}, {1, 1, 1, 0}, {0, 0, 0, 0}, {0, 0, 0, 0}},
 {{0, 1, 0, 0}, {0, 1, 1, 0}, {0, 1, 0, 0}, {0, 0, 0, 0}},
 {{0, 0, 0, 0}, {1, 1, 1, 0}, {0, 1, 0, 0}, {0, 0, 0, 0}},
 {{0, 1, 0, 0}, {1, 1, 0, 0}, {0, 1, 0, 0}, {0, 0, 0, 0}}}
```

Drehen heißt jetzt nur noch, in die nächste Zeile der Tabelle zu schauen, und weil nichts berechnet wird, kann auch nichts verrutschen.

Und ja, es heißt TANGO. Die Teile `i`, `j` und `l` zu nennen sah komisch und unordentlich aus, also habe ich das NATO-Alphabet nachgeschlagen, und jetzt heißen sie India, Juliett, Lima, Oscar, Sierra, Zulu und Tango. Es klingt nebenbei auch nach etwas, das man bei der NASA über Funk hören würde.

## Version 1.0, die niemand spielen konnte

Am 8. August habe ich Version 1.0 veröffentlicht. Sie lässt sich nicht bauen. Wenn man diesen Commit auscheckt und den Befehl aus seiner eigenen README ausführt, beschwert sich der Linker, dass die Tabelle mit den Teilen doppelt definiert ist, und gibt auf.

Version 1.1 kam ungefähr 40 Minuten später, und die lässt sich bauen. Sie zeigt dir ein schönes Menü, du drückst 1 für ein neues Spiel, und sie beendet sich. Du drückst 4 zum Beenden, und sie beendet sich auch, eine der Optionen hat also wohl funktioniert. Der Grund ist das hier:

```c
switch (selection) {
case 1:      // was ich geschrieben habe
case '1':    // was ich gebraucht hätte
```

Deine Tastatur schickt nicht die Zahl Eins, sondern das Zeichen `'1'`, und das ist als die Zahl 49 gespeichert. Das Menü hat also auf eine 1 gewartet, eine 49 bekommen, beschlossen, dass es keine Ahnung hat, was das sein soll, und ist gegangen. Die Lösung waren zwei Anführungszeichen. gcc sagt mit `-Wall -Wextra` kein Wort dazu, weil es völlig gültiges C ist, eine Zahl mit einer Zahl zu vergleichen.

Und wenn man nur das Menü repariert, fällt genau ein Teil. In meinem Kommentar über dieser Stelle steht, dass man nach dem Prüfen der Reihen `spawn_piece()` aufrufen soll, und dann ruft der Code es nie auf.

Ich erinnere mich nicht mehr richtig an diesen Abend, aber die Commits schon. Version 1.2 kam 91 Minuten nach 1.0, und die konnte man tatsächlich spielen. In ihrer Nachricht steht "logic was correct, issue was display", also dass die Logik gestimmt hat und nur die Anzeige das Problem war. Die Logik hat nicht gestimmt.

## Die Maschine gehorcht

Jetzt hatte ich also ein Tetris, das funktioniert, und ich hatte diese Website, auf der die erste Version genau dieser Seite behauptet hat, dass die Maschine den Power-of-10-Regeln der NASA und MISRA C:2012 gehorcht.

Hat sie nicht. Im Repo lag sogar schon eine Datei, [REFACTOR-GOALS.md](https://github.com/spaceadler/spacetetris/blob/main/REFACTOR-GOALS.md), die beide Regelwerke durchgeht und auflistet, wogegen das Spiel verstößt.

Die Power of 10 sind zehn Regeln, die Gerard Holzmann vom Jet Propulsion Laboratory der NASA 2006 veröffentlicht hat, für Code, bei dem ein Absturz deutlich schlimmer ist als ein verlorener Highscore. Keine Rekursion, keine Schleife ohne Grenze, keine Funktion, die länger ist als ein Blatt Papier. Mein Spiel hat drei davon bestanden. Es waren die über Rekursion, Speicherverwaltung und Zeiger, die man besteht, indem man etwas nicht benutzt, und ich hatte es nicht benutzt.

MISRA ist ein eigenes Regelwerk aus der Autoindustrie, weil man auch nicht will, dass die Bremsen abstürzen. Dort hat ein Prüfprogramm 67 Probleme gefunden. In Tetris.

Ein paar davon hätte ich kommen sehen können. Das JPL will, dass eine Funktion in ungefähr 60 Zeilen passt, und meine `state_machine` hatte 75. Am Anfang war jeder Zustand darin nur ein Gerüst, von dem ich dachte, dass es kurz bleibt. Dann ist die Physik so groß geworden, dass ich sie in eine eigene Funktion auslagern musste, und danach habe ich mehr oder weniger aufgegeben und den Rest gelassen, wo er war.

## Was an einem schlechten Tag passiert

Der Umbau, Version 2, war am 15. November fertig, und am meisten hat die Regel über Schleifen verändert. Jede Schleife braucht eine Grenze, die man allein durch Lesen des Codes beweisen kann. So hat Version 1 auf den nächsten Frame gewartet:

```c {file="main.c"}
while ((clock() - start_time) < target_ticks) {
  // Do nothing
}
```

Sie schaut immer wieder auf die Uhr, bis genug Zeit vergangen ist, und das ist in Ordnung, solange die Uhr läuft. Bleibt die Uhr jemals stehen, sitzt das Spiel für immer da, ohne abzustürzen oder dir etwas zu sagen. In Version 2 gibt es nach hundert Millionen Blicken auf und sagt Bescheid.

Dann ist da noch das Spiel selbst. Ein Spiel, das man so lange spielen kann, wie man will, ist per Definition eine Endlosschleife, also brauchte auch das eine Grenze, und deshalb beendet sich spacetetris nach zehn Stunden. (Falls du jemals so weit kommst, geh bitte raus.)

Das Menü hatte auch so ein Problem. C sagt einem, ob es eine Taste lesen konnte, und Version 1 hat nie nachgeschaut. Nimmt man die Tastatur weg, fragt es nach einer Taste, bekommt nichts und fragt wieder, bis man es abschießt. Version 2 merkt, dass niemand da ist, und beendet sich.

Beim Spielen sieht man davon nichts.

## Das würde nie passieren

Es gibt eine Geschichte über Margaret Hamilton, die das Team geleitet hat, das die Flugsoftware für Apollo geschrieben hat. Sie hat manchmal ihre kleine Tochter Lauren mit zur Arbeit genommen, und eines Tages hat Lauren am Simulator gespielt und ihn zum Absturz gebracht, indem sie mitten im Flug das Programm für die Startvorbereitung gestartet hat. Hamilton wollte eine Prüfung dagegen einbauen und bekam zu hören, dass das nie passieren würde, weil Astronauten dafür zu gut ausgebildet sind. Auf Apollo 8 hat Jim Lovell dann genau das getan, und seine Navigationsdaten waren weg.

In Version 1 gibt es eine Prüfung, die wegen ihrer Tochter da ist. Wenn ein Teil landet, stellt das Spiel sicher, dass es keinen Block außerhalb des Spielfelds schreibt. Soweit ich sehen konnte, war das unmöglich, aber ich habe mich an die Geschichte erinnert und sie trotzdem eingebaut.

Das ist eine schöne Geschichte, bis man die Assertions zählt, also die Prüfungen, die die Regeln des JPL eigentlich verlangen. Version 1 hatte 15 Funktionen und null davon. Version 2 hat 69. Wenn eine davon fehlschlägt, hält das Spiel an und sagt dir, welche Zeile es war, und es prüft auch in jedem einzelnen Frame das Spielfeld und den Punktestand, falls die jemand hinter seinem Rücken verändert hat.

## Eine Compliance-Maschine, auf der zufällig Tetris läuft

Auf dem Papier hält es jetzt alle zehn Regeln des JPL ein, und von den 67 MISRA-Funden sind noch zwei übrig, beide mit Absicht. Es geht dabei um die Ausgabe im Terminal und das Lesen der Uhr, und ein Terminal-Spiel muss beides können. Ich sage "hält ein" und nicht "konform", weil die Werkzeuge, die ich zu Hause laufen lassen kann, keine zertifizierten Prüfprogramme sind. Jede Regel, jedes Ergebnis und jede Ausnahme steht in [COMPLIANCE.md](https://github.com/spaceadler/spacetetris/blob/main/COMPLIANCE.md), falls du so etwas magst.

Das Lustige ist, dass man es nicht merkt. Beide Versionen haben 500.000 Frames lang dieselben Teile und dieselben Tasten bekommen und in jedem einzelnen genau dasselbe gemacht, nur dass Version 1 617 Zeilen lang ist und Version 2 1.807. Inzwischen ist es eine Compliance-Maschine, auf der zufällig Tetris läuft.

Sicherzustellen, dass es die Regeln einhält, kostet mehr Zeit und Mühe als das Spiel selbst je gekostet hat, und jedes Problem einzeln zu erwischen ist irgendwie der Teil, der Spaß macht.

Kann es also auf die ISS? Na ja, technisch könnte es dort oben in einem zusammengebastelten Automaten laufen. Ich bezweifle, dass mich bei der NASA jemand den Stecker reinstecken lässt, denn zehn Regeln einzuhalten ist noch lange keine Flugsoftware, und bisher läuft es nur unter Linux richtig. Die Windows-Version hat noch nie einen echten Windows-Rechner gesehen, und die Version für ein kleines Embedded-Board ist eine leere Hülle, die ein stilles Spiel spielt und sich beendet.

Wenn irgendetwas davon nach Spaß klingt, such dir ein Spiel aus und mach dasselbe damit. Snake würde gehen, oder das Pong, das ich nicht gemacht habe. Die Regeln passen auf [ein paar Seiten](https://www.eecs.umich.edu/~imarkov/10rules.pdf), und [mein Code](https://github.com/spaceadler/spacetetris) ist da, falls du sehen willst, worauf du dich einlässt.
