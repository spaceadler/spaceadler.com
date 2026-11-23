+++
title = "Über mich"
date = 2026-11-23T18:00:00Z
draft = false
summary = "Ich bin Student der technischen Informatik mit Schwerpunkt auf Bare-Metal-Hardware- und Softwareentwicklung."
# /hardware/ war bis 2026-11-23 eine eigene Seite. Jetzt ist es die Box
# "Arbeitsplatz" unten.
aliases = ["/hardware/", "/flight-hardware/"]
# The OPERATING ENVELOPE describes a person, not a document, and must match
# the home page. Drops the last-update, section and language rows.
hideDocRows = true
specTitle = "Betriebsbereich"
spec = [
  ["Fachgebiet",  "Technische Informatik"],
  ["Schwerpunkt", "FSW · FPGA"],
  ["Sprachen",    "C · VHDL · Python · Bash · RISC-V-Assembler (RV32I) · C++ (Grundlagen)"],
  ["Werkzeugkette", "Quartus · GHDL · gcc/clang · Cppcheck · ROS 2"],
  ["Sprachen, gesprochen", "Arabisch (C2) · Englisch (C2) · Deutsch (C1 Hören und Sprechen, B2 Lesen und Schreiben)"],
]

[[specExtra]]
title = "Arbeitsplatz"
rows = [
  ["Desktop",  "AMD Ryzen 3 3100 · NVIDIA GTX 1070 · Windows"],
  ["Laptop",   "Lenovo IdeaPad 320 · Intel Core i7 (8. Generation) · AMD Radeon R5 M445 · Artix Linux"],
  ["FPGA",     "Altera Cyclone II (EP2C5T144C8) · 50 MHz · 3,3-V-Logik"],
  ["Flipper Zero", "Funk- und Embedded-Arbeit"],
  ["Server",   "Raspberry Pi 4B (ARM64): das Homelab und diese Seite"],
  ["Editor",   "Neovim (kickstart.nvim)"],
  ["Shell",    "fish · PowerShell"],
  ["Infrastruktur", "Debian · Docker Compose · Tailscale · Nginx Proxy Manager · UFW"],
]
+++

## Kontakt

{{< contact >}}

## Lebenslauf

### Studium

<div class="tabular-list">
{{< cv-entry date="Seit Okt. 2025" title="B.Sc. Technische Informatik" >}}
- Voraussichtlicher Abschluss: 2030 | 4 volle Semester abgeschlossen bis Juni 2027 | Note: 85,5/100 (Excellent). <!-- TODO(rank): den offiziellen Rang im Jahrgang hier eintragen, derselbe Text wie in den Lebensläufen. -->
- Relevante Kurse: Rechnerarchitektur, Digitale Systeme, Diskrete Strukturen, Datenbankmanagement.
{{< /cv-entry >}}
</div>

### Berufserfahrung

<div class="tabular-list">
{{< cv-entry date="Seit Aug. 2026" title="Studentische Hilfskraft (Research Assistant)" >}}
- Das TCP-Protokoll der Forschungsdrohnen unseres Labors zusammen mit einem Forscher aus dem Labor getestet und validiert. Damit fällt MATLAB weg, und wir steuern den 1-kHz-PID-Regler an Bord direkt an. Ko-Autor eines Papers über die Methode (in Vorbereitung).
- Integration der Drohnen (sie unterstützen nur ROS 1) über TCP mit Bodenrobotern in ROS 2 für den autonomen Betrieb.
{{< /cv-entry >}}

{{< cv-entry date="Seit Sep. 2026" title="Technical Sales Representative (Technischer Vertrieb)" >}}
- Kaltakquise auf Deutsch in Deutschland, Österreich und der Schweiz für ein Schweizer KI-Startup, mit dem Ziel, B2B-Verkaufstermine zu vereinbaren.
{{< /cv-entry >}}
</div>

### Projekte

<div class="tabular-list">
{{< cv-entry date="Nov. 2026" title="NLZ3000: ISA in Action (Kursprojekt)" note="C, gcc, Arm A64, x86-64" >}}
- Zusammen mit einem Partner eine C-Schleife, die führende Nullen zählt, gegen die Hardware-Befehle CLZ/LZCNT gemessen.
- Den von gcc erzeugten Assembler-Code beider Builds gelesen und den Unterschied von 48x zu 20x darauf zurückgeführt, dass gcc 16 die Schleife auf dem Ryzen mit AVX2 automatisch vektorisiert hat, während gcc 12 sie auf dem Pi skalar gelassen hat.
{{< /cv-entry >}}

{{< cv-entry date="Aug. 2026" title="spacetetris" note="C, MISRA C:2012, cppcheck" >}}
- Tetris in C, geschrieben als deterministischer Zustandsautomat nach MISRA C:2012 und den JPL-Power-of-10-Regeln.
- Kein dynamischer Speicher und entkoppelte I/O. Baut ohne eine einzige Warnung mit den strengsten Flags von gcc und clang.
{{< /cv-entry >}}

{{< cv-entry date="Juli 2026" title="VHDL-FPGA-Module" note="Quartus, GHDL, Altera Cyclone II" >}}
- Synthese eines UART-TX mit 115200 Baud und kaskadierter Moore-Zähler auf einem FPGA.
{{< /cv-entry >}}

{{< cv-entry date="Juni 2026" title="Systems Programming & Binary I/O" note="C" >}}
- Grundlegende UNIX-Werkzeuge (grep, cat, echo) in C von Grund auf neu geschrieben, ohne High-Level-Abstraktionen.
- Standard-.wav-Audiodateien Byte für Byte in C erzeugt.
{{< /cv-entry >}}

{{< cv-entry date="Jan. 2026" title="nand2tetris" note="HDL, Hack-Assembler" >}}
- Einen 16-Bit-Computer in HDL vom NAND-Gatter an aufgebaut. .asm-Tests und einen Assembler geschrieben.
{{< /cv-entry >}}

{{< cv-entry date="Okt. 2025" title="Self-Hosted Infrastructure & Private Cloud" note="Linux (Debian), Bash/fish, Docker Compose, nginx" >}}
- Ein mit Bash automatisiertes Debian-Homelab mit etwa 30 Apps gebaut, erreichbar über Tailscale hinter nginx und Pi-hole.
{{< /cv-entry >}}
</div>

### Kenntnisse

| | |
|---|---|
| Sprachen | C, VHDL, Python, Bash, RISC-V-Assembler (RV32I), C++ (Grundlagen) |
| Standards | MISRA C:2012, NASA JPL Power of 10 |
| Tools & Frameworks | Quartus, GHDL, gcc/clang, Cppcheck, Git, Linux, ROS 2 |
| Sprachkenntnisse | Arabisch (C2), Englisch (C2), Deutsch (C1 Hören und Sprechen, B2 Lesen und Schreiben) |

### Auszeichnungen und Ehrungen

<div class="tabular-list">
{{< cv-entry date="Nov. 2026" title="Studentischer Gutachter, ASIIN-Akkreditierungsverfahren" note="ASIIN e.V." >}}
- Zusammen mit Professoren die Informatik-Bachelor- und Masterstudiengänge einer Universität in Gesprächen vor Ort begutachtet.
{{< /cv-entry >}}

{{< cv-entry date="Sep. 2026" title="Goldmedaille, Collegiate Programming Contest der Universität" >}}
- Gold auf Universitätsebene gewonnen; unser Team hat sich für den nationalen Wettbewerb qualifiziert.
{{< /cv-entry >}}
</div>

### Ehrenamt

<div class="tabular-list">
{{< cv-entry date="Aktuell" title="JGI-Hochschulgruppe" note="Gesellschaft für Informatik e.V." >}}
- Aufbau einer Hochschulgruppe an meiner Universität zusammen mit der Jungen GI, für Studierende mit Interesse an Informatik.
{{< /cv-entry >}}

{{< cv-entry date="Seit Sep. 2026" title="Study Buddy" note="International Office" >}}
- Ich helfe Austauschstudierenden von deutschen und Schweizer Hochschulen bei Hürden im Studium und auf dem Campus.
{{< /cv-entry >}}
</div>

### Zertifizierungen

<div class="tabular-list">
{{< cv-entry date="Aug. 2023" title="Rat Tickling (Rattenkitzeln)" >}}
- Zertifiziert in heterospezifischen Spieltechniken zur Stressreduktion bei Labortieren (Purdue University).
- Ja, dies ist eine echte Zertifizierung. Meine Problemlösungsfähigkeiten erstrecken sich auch auf das psychische Wohlbefinden von Nagetieren.
{{< /cv-entry >}}
</div>
