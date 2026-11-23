+++
title = "spacetetris: ein Power-of-10-Audit"
date = 2026-11-23T18:00:00Z
summary = "Tetris in C als deterministischer Zustandsautomat, ohne dynamischen Speicher und mit entkoppelter I/O. Er folgt MISRA C:2012 und den JPL-Power-of-10-Regeln."
# War /missions/spacetetris/, bis das Logbuch Missionen und Telemetrie ersetzt hat.
aliases = ["/missions/spacetetris/"]
tags = ["Mission", "C", "MISRA"]
+++

Die erste Version von spacetetris habe ich im August geschrieben: eine Tetris-Zustandsmaschine in C, die nicht von der Hardware abhängt, auf der sie läuft. Im November habe ich v1 Regel für Regel gegen MISRA C:2012 und die Power-of-10-Regeln von NASA JPL geprüft ([REFACTOR-GOALS.md](https://github.com/spaceadler/spacetetris/blob/main/REFACTOR-GOALS.md)), und v2 wurde auf Grundlage dieser Prüfung neu gebaut. Um v2, fertig am 2026-11-15, geht es in diesem Eintrag. Er behandelt die Zustandsmaschine, wie die I/O ohne ein einziges `malloc` aus der Engine herausbleibt, und die eine Regel, die die Form des Programms am stärksten verändert hat. Die Nachweise Regel für Regel, einschließlich der vier Stellen, an denen ich bewusst von einer Regel abweiche, stehen in [COMPLIANCE.md](https://github.com/spaceadler/spacetetris/blob/main/COMPLIANCE.md).

## Die Zustandsmaschine

`main.c` ist eine zyklische Ablaufsteuerung (Cyclic Executive). In jedem Tick liest sie eine Taste, schaltet die Zustandsmaschine einen Schritt weiter, prüft den Speicher der Engine, zeichnet das Spielfeld und wartet den Rest des Frames ab, 60-mal pro Sekunde. Die Zustandsmaschine selbst ist ein einziges `switch` über die sieben Werte von `current_state_t`:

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

Nichts in der Engine schläft oder blockiert. Die Schwerkraft bewegt das Teil alle 30 Frames eine Reihe nach unten (etwa eine halbe Sekunde), ein gelandetes Teil wartet 15 Frames Lock-Delay, bevor das nächste erscheint, und das Spiel ist vorbei, wenn nach dem Löschen der Reihen die oberste Reihe noch belegt ist oder ein neues Teil in bestehenden Blöcken erscheint. Die Zeit wird in Frames gezählt, deshalb ergeben derselbe Seed und dieselben Tasten dasselbe Spiel, Tick für Tick: Ein Replay von 500.000 geskripteten Ticks durch v1 und v2 liefert identische Traces.

Auch der Zufallsgenerator musste sich ändern, denn MISRA verbietet `rand()` (Regel 21.24). Die Teile kommen jetzt aus einem 7-Bag, gemischt mit Fisher-Yates auf einem xorshift32-Generator, dessen Zustand die Engine selbst mitführt.

## I/O ohne malloc

Die Engine (`tetris.c` und `prng.c`) bindet keine Plattform-Header ein. Sie entscheidet, was passiert, zum Beispiel `io_show(IO_SCREEN_GUIDE)`, und der Port entscheidet, wie das auf seinem Bildschirm aussieht. Aufrufe gehen nur in eine Richtung, von der Engine zum Port, über die acht Funktionen in `io.h`. Genau eine `io_*.c`-Datei definiert sie, und der Build wählt sie aus, indem er sie auf der Kommandozeile nennt:

```bash
gcc @gcc-strict.flags tetris.c prng.c assert_handler.c io_unix.c main.c -o spacetetris
```

Diesen Teil hat Power of 10 für mich entschieden. Regel 8 beschränkt den Präprozessor auf Includes und einfache Makros, also fiel `#ifdef _WIN32` weg, und Regel 9 verbietet Funktionszeiger, also fiel auch eine Tabelle mit I/O-Callbacks weg. Übrig blieb die Auswahl des Ports beim Linken, und die war am Ende die einfachste der drei Varianten: In keiner `.c`-Datei steht ein einziges `#if`. Bisher läuft und ist getestet nur der Linux-Port; der Windows-Port ist nur syntaxgeprüft, und der RTOS-Port ist ein Headless-Stub.

Der gesamte Spielzustand ist ein einziges `tetris_engine_t`: das 20x10-Raster aus `int8_t`, das fallende Teil, der Bag, die Frame-Zähler, der PRNG-Zustand und zwei CRC-8-Prüfsummen. Es ist 260 Byte groß und liegt auf dem Stack von `main`. Keine Objektdatei importiert `malloc`, `calloc`, `realloc`, `free` oder `alloca` (ein Symbol-Scan in `tools/callgraph.py` prüft das), und ohne VLAs hat jeder Stack-Frame eine feste Größe. Der Aufrufgraph hat keine Zyklen (Power-of-10-Regel 1), deshalb lässt sich der tiefste Stack aufaddieren: 560 Byte bei `-O2`, entlang `main` → `state_machine` → `physics_get` → `assert_record`. Die Prüfsummen werden in jedem Tick neu berechnet, sodass eine Rasterzelle oder ein Punktestand, der hinter dem Rücken der Engine verändert wurde, das Spiel im Safe Mode anhält, bevor er gezeichnet wird.

## Die Regel, die das Programm verändert hat: jede Schleife braucht eine Grenze

Power-of-10-Regel 2 verlangt für jede Schleife eine feste Obergrenze, die ein Werkzeug beim Lesen des Codes beweisen kann. v1 hatte zwei Schleifen ohne eine solche Grenze und dazu eine Schleife, die ihren eigenen Zähler verändert hat:

```c
while (1) { ... break; ... }                         // main.c: the game loop
while ((clock() - start_time) < target_ticks) { }    // main.c: delay_ms()

for (int8_t row = TETRIS_ROWS - 1; row >= 0; row--) {  // tetris.c: line_checker()
  ...
        row++; // Re-check this row
```

Die Verzögerung war einfach: Die Warteschleife gibt jetzt nach 10^8 Durchläufen auf. Für `line_checker` brauchte es ein kleines Argument. Jeder Durchlauf löscht entweder die aktuelle Reihe und bleibt auf ihr (die Reihe darüber ist gerade hineingefallen) oder geht eine Reihe nach oben, und von beidem gibt es höchstens 20, also erreichen 40 Durchläufe immer die oberste Reihe. Die Schleife zählt jetzt Durchläufe, und eine Prüfung danach bestätigt, dass jede Reihe angesehen wurde.

Die Spielschleife war der seltsame Fall. Ein Spiel, das man endlos spielen kann, ist per Definition eine unbegrenzte Schleife, also wurde die Grenze zu einem Zeitlimit:

```c
static const uint32_t MAX_GAME_TICKS = (uint32_t)TARGET_FPS * 3600U * 10U;

for (uint32_t tick = 0U; (tick < MAX_GAME_TICKS) && (running != 0); tick++) {
  running = run_tick(&engine);
}
```

Das sind 2.160.000 Ticks: Nach zehn Stunden beendet sich spacetetris von selbst. Der Headless-RTOS-Build zeigt, dass die Grenze wirklich greift, denn ohne Eingabe spielt er ein Spiel, läuft alle 2.160.000 Ticks ab und beendet sich mit 0. Es ist eine seltsame Sache, so etwas in Tetris einzubauen, aber erst dadurch wird "dieses Programm terminiert" zu etwas, das ein Werkzeug prüfen kann.

## Build und Prüfungen

Es gibt kein Build-System, nur einen direkten Compiler-Aufruf, der seine Optionen aus einer Response-Datei liest (`gcc @gcc-strict.flags`). Für clang steht in dieser Datei `-Weverything`. gcc hat keinen solchen Schalter, deshalb schaltet `gcc-strict.flags` jede C-Warnung ein, die gcc 12 unter `-Wall -Wextra` als deaktiviert meldet (64 Stück), jede abgestufte Warnung auf ihrer höchsten Stufe, zusätzlich zu `-std=c99 -pedantic-errors -Werror -O2`. Dazu kommen zwei Budgets wie in der Flugsoftware: kein Stack-Frame über 512 Byte (`-Wstack-usage=512`) und kein Objekt über 1 KB. Beide Compiler bauen die Linux- und die RTOS-Konfiguration ohne eine einzige Warnung, bei `-O2` und bei `-O0` (die Windows-Konfiguration ist nur syntaxgeprüft).

Ein paar Warnungen sind absichtlich ausgeschaltet, jede als explizites `-Wno-...`, damit niemand sie für vergessen hält. Das beste Beispiel ist clangs `-Wcovered-switch-default`. MISRA 16.4 verlangt in jedem `switch` ein `default`, die gcc-Warnung `-Wswitch-default` verlangt dasselbe, und clangs Warnung verlangt das Gegenteil, also kann kein Code alle drei erfüllen. `-Wswitch-enum` bleibt in beiden Compilern an und fängt einen vergessenen Enum-Fall weiterhin ab.

cppcheck 2.10 mit seinem MISRA-Addon findet nichts in der Engine, im Fehler-Handler oder in `main.c`. Gemeldet werden nur die Regeln 21.6 und 21.10 in den beiden Terminal-Ports (Standard-I/O und `<time.h>`), und das sind die Abweichungen D1 und D2: Mit einem Terminal zu reden ist die ganze Aufgabe dieser Dateien. gcc `-fanalyzer` und clang `--analyze` melden null Befunde, und Cobra prüft die Power-of-10-Regeln. Weder cppcheck noch Cobra ist ein zertifizierter MISRA-Checker, deshalb sagt das Repo, dass der Code MISRA C:2012 *folgt*, und nennt ihn nicht konform. `tools/check.sh` führt alles aus, 44 Prüfungen in etwa fünf Minuten auf dem Raspberry Pi.

## Stand

Der Linux-Port ist fertig. Der Windows-Port wurde noch nicht mit einem echten MinGW gebaut, und der RTOS-Port ist noch ein Stub ohne Timer, Tasten oder Display. Ein echter RTOS-Port ist der nächste Schritt, und die TODOs in `io_rtos.c` nennen schon die Aufrufe, die er machen wird (`vTaskDelay`, GPIO, UART).
