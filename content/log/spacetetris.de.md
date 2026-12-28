+++
title = "spacetetris"
date = 2026-08-14T07:00:00Z
updated = 2026-12-29
summary = "Tetris in C, zweimal geschrieben. Die zweite Version hält sich an die Power of 10 vom JPL und an MISRA C. Hier steht, wie sie gebaut ist, was ihre Prüfungen machen, wenn etwas nicht stimmt, und was sie trotzdem nicht gefunden haben."
# Was /missions/spacetetris/ until the Log replaced Missions and Telemetry.
aliases = ["/missions/spacetetris/"]
tags = ["Mission", "C", "MISRA"]
+++

spacetetris ist ein Tetris fürs Terminal, von Grund auf in C geschrieben. Bei der ersten Version ging es darum, dass das Spiel funktioniert. Für die zweite habe ich dasselbe Spiel genommen und es an zwei Regelwerke für Software angepasst, die nicht ausfallen darf, nämlich an die [Power of 10](https://www.eecs.umich.edu/~imarkov/10rules.pdf) vom Jet Propulsion Laboratory der NASA und an MISRA C aus der Autoindustrie. Beim Spielen merkt man davon nichts, deshalb geht es hier um das, was darunter liegt.

Tetris habe ich genommen, weil es klein genug ist, um es im Kopf zu behalten, und trotzdem viele Regeln dafür hat, was wann passiert. Und C, weil ich gerade die Hardware-Hälfte von [nand2tetris](/de/log/nand2tetris/) hinter mir hatte und C die erste bequeme Schicht über Assembler ist.

## Sieben Zustände

Das Spiel habe ich gezeichnet, bevor ich es geschrieben habe. Es ist immer in genau einem von sieben Zuständen, und in der Zeichnung steht, was passieren muss, bevor es in den nächsten wechselt.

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

Im Code ist das ein Enum und ein `switch`. Das Schöne daran ist, dass Fehler eine Adresse haben. Wenn ein Stein nicht einrastet, liegt das Problem in `block_stop` oder auf dem Weg dorthin, und den Rest muss ich nicht lesen.

Gedreht wird ohne jede Rechnung. Es gibt eine Tabelle mit jedem Stein in allen vier Stellungen, und beim Drehen liest das Spiel einfach den nächsten Eintrag. Das hier ist das T:

```c {file="tetris.c"}
{// TANGO
 {{0, 1, 0, 0}, {1, 1, 1, 0}, {0, 0, 0, 0}, {0, 0, 0, 0}},
 {{0, 1, 0, 0}, {0, 1, 1, 0}, {0, 1, 0, 0}, {0, 0, 0, 0}},
 {{0, 0, 0, 0}, {1, 1, 1, 0}, {0, 1, 0, 0}, {0, 0, 0, 0}},
 {{0, 1, 0, 0}, {1, 1, 0, 0}, {0, 1, 0, 0}, {0, 0, 0, 0}}}
```

(Die Steine heißen nach dem NATO-Alphabet, weil `i`, `j` und `l` furchtbare Namen für Variablen sind.)

## Wo Version 1 stand

Die erste Version kam im August 2026 heraus und war am Ende des Abends spielbar. Als ich sie später mit den Regeln verglichen habe, hielt sie drei der zehn vom JPL ein, und ein Prüfprogramm fand 67 Verstöße gegen MISRA. Es gab zwei Schleifen ohne Obergrenze, zwei zu lange Funktionen und keine einzige Prüfung, ob das Spiel überhaupt noch in einem sinnvollen Zustand ist.

Version 2 war am 15. November fertig. Die Regeln selbst sind kurz, man liest sie in ein paar Minuten, und deshalb zeige ich lieber, was sie mit dem Aufbau gemacht haben.

## Eine Engine, die nichts ausgeben kann

In Version 1 hat die Spiellogik auch die Menüs ausgegeben, den Bildschirm gelöscht und auf die Uhr gewartet, und ein `#ifdef` hat entschieden, ob das Ganze auf Windows oder Linux läuft. Jetzt weiß die Engine nichts mehr von einem Bildschirm. Sie sagt, was passiert ist, und für jede Plattform gibt es eine eigene Datei, die entscheidet, wie das aussieht:

```c
// tetris.c, die Engine
io_show(IO_SCREEN_BAD_CHOICE);

// io_unix.c, das Linux-Terminal
case IO_SCREEN_BAD_CHOICE:
  put("\nUnknown option. Please try again.\n");
  io_delay_ms(1500U);
  break;
```

Welche Plattform man bekommt, hängt davon ab, welche Datei man kompiliert, und die Engine bleibt immer gleich. Dadurch lässt sie sich testen, denn ich kann sie ganz ohne Terminal laufen lassen.

Bei den Zufallszahlen war es ähnlich. Das `rand()` von C ist auf jedem System anders, derselbe Startwert ergibt also andere Steine, und MISRA erlaubt es sowieso nicht. Version 2 hat einen eigenen Generator aus drei Verschiebungen und drei XORs, und mit demselben Startwert kommt überall dasselbe Spiel heraus.

## Prüfungen, die etwas tun

Die meisten Programme mit Assertions brechen sofort ab, wenn eine fehlschlägt, und viele schalten sie für die Veröffentlichung aus. Das JPL will, dass eine Prüfung zu einer Reaktion führt, und deshalb ist meine ein Ausdruck, auf den der Code drumherum reagieren kann:

```c {file="assert_handler.h"}
#define TETRIS_ASSERT(cond) ((cond) ? true : assert_fail(__FILE__, __LINE__))
```

Davon gibt es 69, und wenn eine fehlschlägt, passieren zwei Dinge. Der Code an der Stelle nimmt die vorsichtige Antwort, ein Zug, den er nicht prüfen kann, gilt also als blockiert, und eine Reihe, die er nicht prüfen kann, wird nie gelöscht. Außerdem merkt sich das Spiel den Fehler, hält am Ende dieses Frames an, zeichnet den kaputten Zustand nicht mehr und gibt Datei und Zeile aus.

Das Spielfeld und der Punktestand haben zusätzlich eine Prüfsumme, also eine kleine Zahl, die aus ihrem Inhalt berechnet wird. In jedem Frame wird sie neu berechnet und verglichen:

```c {file="tetris.c"}
const uint8_t grid_now = compute_grid_checksum(engine);
const uint8_t score_now = compute_score_checksum(engine);

(void)TETRIS_ASSERT(grid_now == engine->grid_checksum);
(void)TETRIS_ASSERT(score_now == engine->score_checksum);
```

Und bevor das Menü erscheint, testet sich das Spiel selbst. Es prüft, ob jede Form genau vier Blöcke hat, und vergleicht die Prüfsumme und die Zufallszahlen mit Ergebnissen, von denen man weiß, dass sie stimmen.

## Ein Fehler, den ich nie gesehen hätte

Die strengsten Compiler-Einstellungen haben etwas gefunden, das von Anfang an im Spiel war. Zum Warten hat Version 1 die Millisekunden erst mit einer Million multipliziert und dann durch tausend geteilt. Auf den 64-Bit-Rechnern, die ich benutze, geht das gut. Auf einem 32-Bit-Linux passt die Zahl nicht mehr, sobald man länger als ungefähr zwei Sekunden wartet, und dann verspricht C einem nicht mehr, was als Nächstes passiert.

Mein Spiel hätte auf jedem Computer funktioniert, den ich habe, und wäre auf dem von jemand anderem falsch gewesen. Ab da haben sich die Regeln zu Zahlentypen für mich nicht mehr wie Papierkram angefühlt.

## Wer prüft die Prüfer

Ein Skript, `tools/check.sh`, führt alles aus. Es baut das Spiel mit zwei Compilern, bei denen jede Warnung ein Fehler ist, startet die statischen Analysen und die Regelprüfer und spielt dieselben Eingaben in beiden Versionen ab, um sie Frame für Frame zu vergleichen. Außerdem macht es den Code absichtlich kaputt, mit einem `goto` oder einer zu langen Funktion, um zu sehen, ob sich die Werkzeuge beschweren. Eine Prüfung, die nicht fehlschlagen kann, sagt einem nichts.

Am Ende hält sich das Spiel an alle zehn Regeln, und zwei MISRA-Verstöße sind mit Absicht geblieben, weil ein Terminal-Spiel etwas ausgeben und die Uhr lesen muss. Ich sage "hält sich an" und nicht "konform", weil die Werkzeuge, die ich zu Hause benutzen kann, nicht zertifiziert sind. Die Nachweise stehen in [COMPLIANCE.md](https://github.com/spaceadler/spacetetris/blob/main/COMPLIANCE.md) (auf Englisch), und gekostet hat mich das ungefähr dreimal so viel Code.

## Was sie nicht gefunden haben

Dann hat jemand auf Reddit das Spiel kompiliert, wirklich gespielt und zwei Fehler gefunden. Wenn man eine Weile auf die Tasten hämmert, bekommen manche Reihen rechts eine zweite Wand. Und das Spiel braucht mehr als die Hälfte eines Prozessorkerns, nur um auf den nächsten Frame zu warten. Alle Werkzeuge waren mit beidem zufrieden, weil in keiner Regel steht, dass die Wand richtig aussehen muss.

Beide stehen in [KNOWN-ISSUES.md](https://github.com/spaceadler/spacetetris/blob/main/KNOWN-ISSUES.md) (auf Englisch) und sind noch offen. Die Windows-Version hat bisher auch nur ein Compiler geprüft, und die für eingebettete Boards ist eine leere Hülle.

Wenn du das selbst ausprobieren willst, nimm ein kleines Spiel, das du schon geschrieben hast, und geh damit die zehn Regeln durch. [Mein Code](https://github.com/spaceadler/spacetetris) liegt zum Vergleichen da.

Im Video (auf Englisch) geht es darum, wie ich dazu gekommen bin, was am Abend der Veröffentlichung schiefging und was passiert, wenn man in beiden Versionen im laufenden Spiel ein einziges Bit umdreht. [Hier kannst du es anschauen](https://www.youtube.com/watch?v=-V6NZcBHIvY).
