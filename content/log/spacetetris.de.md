+++
title = "spacetetris: ein Power-of-10-Audit"
date = 2026-11-23T18:00:00Z
summary = "Mein Tetris in C, Regel für Regel gegen MISRA C:2012 und NASA JPLs Power of 10 geprüft und so neu gebaut, dass es ihnen folgt: ein deterministischer Zustandsautomat ohne dynamischen Speicher und mit entkoppelter I/O."
# War /missions/spacetetris/, bis das Logbuch Missionen und Telemetrie ersetzt hat.
aliases = ["/missions/spacetetris/"]
tags = ["Mission", "C", "MISRA"]
+++

Erinnerst du dich an das Tetris aus [Hello World]({{< relref "/log/hello-world" >}}), das ich nach meiner Kehrtwende zurück zu C gebaut habe, struct-gepackt, mit Header-Dateien und Zustandsautomaten? Das war v1, fertig im August. Es lief, es war ihm egal, auf welcher Hardware, und die alte Version dieser Seite hat stolz behauptet, dass es die Power-of-10-Regeln von NASA JPL und MISRA C:2012 einhält.

Tat es nicht. Im November bin ich v1 dann wirklich Regel für Regel gegen beide durchgegangen, habe die Prüfung in [REFACTOR-GOALS.md](https://github.com/spaceadler/spacetetris/blob/main/REFACTOR-GOALS.md) aufgeschrieben, und v2 wurde auf dieser Grundlage neu gebaut (fertig am 2026-11-15). Zwei Schleifen in v1 hatten zum Beispiel überhaupt keine Grenze. In diesem Eintrag geht es um v2, und wenn du die lange, langweilige und vollständige Version willst (jede Regel, jedes Werkzeugergebnis und die vier Stellen, an denen ich bewusst von einer Regel abweiche), dann ist das [COMPLIANCE.md](https://github.com/spaceadler/spacetetris/blob/main/COMPLIANCE.md).

## Die Zustandsmaschine

Das Spiel läuft als das, was Leute aus der Flugsoftware eine zyklische Ablaufsteuerung (Cyclic Executive) nennen, ein schicker Name für eine Schleife, die jeden Frame dieselben fünf Dinge tut: eine Taste lesen, die Zustandsmaschine einen Schritt weiterschalten, den Speicher der Engine prüfen, das Spielfeld zeichnen und dann den Rest des Frames abwarten, 60-mal pro Sekunde. Die Zustandsmaschine selbst ist ein einziges `switch` über sieben Zustände:

{{< diagram viewbox="0 0 760 330" caption="Die Zustandsmaschine der Engine, höchstens ein Übergang pro Tick." alt="Zustandsmaschine mit sieben Zuständen. menu geht mit der Taste 1 zu game_start. game_start mischt den Bag, setzt ein Teil und geht zu block_fall, das das Teil alle 30 Frames nach unten bewegt und zu block_stop geht, wenn es unten blockiert ist. block_stop fixiert das Teil im Raster und geht zu line_check, das 15 Frames Lock-Delay setzt und zu tetriswait geht, oder zu game_over, wenn die oberste Reihe noch voll ist. tetriswait setzt das nächste Teil und geht zurück zu block_fall, oder zu game_over, wenn kein Platz ist. game_over geht mit der Taste y zurück zu game_start." >}}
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

Nichts in der Engine schläft oder blockiert jemals. Die Schwerkraft zieht das Teil alle 30 Frames eine Reihe nach unten (etwa eine halbe Sekunde), ein gelandetes Teil wartet 15 Frames Lock-Delay, bevor das nächste erscheint, und das Spiel ist vorbei, wenn nach dem Löschen der Reihen die oberste Reihe immer noch voll ist oder ein neues Teil direkt in den Blöcken erscheint. Weil die Zeit nur ein Frame-Zähler ist, ergeben derselbe Seed und dieselben Tasten immer genau dasselbe Spiel, Tick für Tick, und `tools/check.sh` prüft das tatsächlich: 500.000 geskriptete Ticks durch v1 und v2 liefern identische Traces.

Sogar der Zufall musste sich ändern, weil MISRA `rand()` verbietet (Regel 21.24). Die Teile kommen jetzt aus einem 7-Bag, gemischt mit Fisher-Yates auf einem xorshift32-Generator, dessen Zustand die Engine selbst mit sich herumträgt.

## I/O ohne ein einziges malloc

Die Engine (`tetris.c` und `prng.c`) hat keine Ahnung, worauf sie gezeichnet wird. Sie entscheidet, *was* passiert, zum Beispiel `io_show(IO_SCREEN_GUIDE)`, und der Port entscheidet, wie das aussieht. Aufrufe gehen immer nur in eine Richtung, von der Engine zum Port, über die acht Funktionen in `io.h`, und genau eine `io_*.c`-Datei definiert sie. Welche du bekommst, hängt davon ab, welche Datei du dem Compiler gibst:

```bash
gcc @gcc-strict.flags tetris.c prng.c assert_handler.c io_unix.c main.c -o spacetetris
```

Lustigerweise war das gar nicht wirklich meine Entscheidung, Power of 10 hat sie für mich getroffen. Regel 8 beschränkt den Präprozessor auf Includes und einfache Makros, also fiel `#ifdef _WIN32` weg, und Regel 9 verbietet Funktionszeiger, also fiel auch eine Tabelle mit I/O-Callbacks weg. Den Port beim Linken auszuwählen ist im Grunde das, was übrig bleibt, und es war am Ende sowieso die einfachste der drei Varianten: In keiner `.c`-Datei steht ein einziges `#if`. Bisher läuft und ist getestet nur der Linux-Port; der Windows-Port ist nur syntaxgeprüft, und der RTOS-Port ist ein Headless-Stub.

Der ganze Spielzustand steckt in einem einzigen `tetris_engine_t`: das 20x10-Raster aus `int8_t`, das fallende Teil, der Bag, die Frame-Zähler, der PRNG-Zustand und zwei CRC-8-Prüfsummen. Das Ganze ist 260 Byte groß und liegt auf dem Stack von `main`. Keine Objektdatei importiert `malloc`, `calloc`, `realloc`, `free` oder `alloca` (`tools/callgraph.py` scannt die Symbole, um sicherzugehen), und ohne VLAs hat jeder Stack-Frame eine feste Größe. Und weil der Aufrufgraph keine Zyklen hat (Power-of-10-Regel 1), kannst du den tiefsten Stack wortwörtlich aufaddieren: 560 Byte bei `-O2`, entlang `main` → `state_machine` → `physics_get` → `assert_record`. Die Prüfsummen werden auch in jedem Tick neu berechnet, sodass das Spiel im Safe Mode anhält, wenn sich eine Rasterzelle oder der Punktestand hinter dem Rücken der Engine ändert, bevor es den kaputten Zustand überhaupt zeichnet.

## Die Regel, die das Programm am meisten verändert hat

Power-of-10-Regel 2 will für jede einzelne Schleife eine feste Obergrenze, die ein Werkzeug schon beim Lesen des Codes beweisen kann. v1 hatte zwei Schleifen ganz ohne Grenze und dazu eine, die an ihrem eigenen Zähler herumgespielt hat:

```c
while (1) { ... break; ... }                         // main.c: the game loop
while ((clock() - start_time) < target_ticks) { }    // main.c: delay_ms()

for (int8_t row = TETRIS_ROWS - 1; row >= 0; row--) {  // tetris.c: line_checker()
  ...
        row++; // Re-check this row
```

Die Verzögerung war einfach: Die Warteschleife gibt jetzt nach 10^8 Durchläufen auf. Für `line_checker` brauchte es ein kleines Argument. Jeder Durchlauf löscht entweder die aktuelle Reihe und bleibt auf ihr (weil die Reihe darüber gerade hineingefallen ist) oder geht eine nach oben, und von beidem gibt es höchstens 20, also erreichen 40 Durchläufe immer die oberste Reihe. Die Schleife zählt jetzt Durchläufe, und eine Prüfung danach stellt sicher, dass jede Reihe angeschaut wurde.

Die Spielschleife war der seltsame Fall. Ein Spiel, das man endlos spielen kann, ist per Definition eine unbegrenzte Schleife, also ging die Grenze nur über ein Zeitlimit:

```c
static const uint32_t MAX_GAME_TICKS = (uint32_t)TARGET_FPS * 3600U * 10U;

for (uint32_t tick = 0U; (tick < MAX_GAME_TICKS) && (running != 0); tick++) {
  running = run_tick(&engine);
}
```

Das sind 2.160.000 Ticks, das heißt, nach zehn Stunden beendet sich spacetetris einfach von selbst. Der Headless-RTOS-Build zeigt, dass das wirklich funktioniert: Ohne Eingabe spielt er ein Spiel, läuft alle 2.160.000 Ticks ab und beendet sich mit 0. Ein Zeitlimit in Tetris einzubauen ist schon eine seltsame Sache, aber genau das macht aus "dieses Programm terminiert" etwas, das ein Werkzeug prüfen kann.

## Build und Prüfungen

Es gibt überhaupt kein Build-System, nur einen einzigen Compiler-Aufruf, der seine Optionen aus einer Datei liest (`gcc @gcc-strict.flags`). Für clang ist das einfach, weil clang `-Weverything` hat, was wortwörtlich jede Warnung einschaltet, die es kennt. gcc hat so einen Schalter nicht, also macht `gcc-strict.flags` es auf die lange Tour: Es schaltet jede C-Warnung ein, die gcc 12 selbst unter `-Wall -Wextra` als aus meldet (64 Stück, laut `gcc -Q --help=warnings`), dreht jede abgestufte Warnung auf ihre höchste Stufe und packt `-std=c99 -pedantic-errors -Werror -O2` obendrauf. Wo ich schon dabei war, habe ich mir auch noch zwei Budgets aus der Flugsoftware geliehen: kein Stack-Frame größer als 512 Byte (`-Wstack-usage=512`) und kein Objekt größer als 1 KB. Mit all dem bauen beide Compiler die Linux- und die RTOS-Version ohne eine einzige Warnung, bei `-O2` und bei `-O0` (die Windows-Version ist bisher nur syntaxgeprüft).

Ein paar Warnungen sind absichtlich aus, und jede steht als explizites `-Wno-...` da, damit niemand (mich eingeschlossen) sie für vergessen hält. Mein Liebling ist clangs `-Wcovered-switch-default`: MISRA 16.4 will in jedem `switch` ein `default`, die gcc-Warnung `-Wswitch-default` will genau dasselbe, und clangs Warnung will exakt das Gegenteil, also erfüllt kein Code der Welt alle drei. `-Wswitch-enum` bleibt in beiden Compilern an und fängt einen vergessenen Enum-Fall trotzdem ab.

cppcheck 2.10 mit seinem MISRA-Addon findet nichts in der Engine, im Fehler-Handler oder in `main.c`. Gemeldet werden nur die Regeln 21.6 und 21.10 in den beiden Terminal-Ports (Standard-I/O und `<time.h>`), und das sind die Abweichungen D1 und D2, weil mit einem Terminal zu reden wortwörtlich die ganze Aufgabe dieser Dateien ist. gcc `-fanalyzer` und clang `--analyze` melden beide null Befunde, und Cobra prüft die Power-of-10-Regeln. Weder cppcheck noch Cobra ist allerdings ein zertifizierter MISRA-Checker, deshalb sagt das Repo, dass der Code MISRA C:2012 *folgt*, und nennt ihn nie konform. `tools/check.sh` führt alles aus, 44 Prüfungen in etwa fünf Minuten auf dem Pi.

## Wo es steht

Der Linux-Port ist fertig. Der Windows-Port hat noch kein echtes MinGW gesehen, und der RTOS-Port ist ein Stub ohne Timer, Tasten oder Display. Ein echter RTOS-Port kommt als Nächstes, und die TODOs in `io_rtos.c` nennen schon die Aufrufe, die er machen wird (`vTaskDelay`, GPIO, UART), also hat mir mein früheres Ich wenigstens eine Karte dagelassen.
