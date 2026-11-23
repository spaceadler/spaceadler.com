+++
title = "About"
date = 2026-11-23T18:00:00Z
draft = false
summary = "I am a computer engineering student focused on bare-metal hardware and software development."
# /hardware/ was its own page until 2026-11-23. It is the Desk box below now.
aliases = ["/hardware/", "/flight-hardware/"]
# The OPERATING ENVELOPE describes a person, not a document, and must match
# the home page. Drops the last-update, section and language rows.
hideDocRows = true
specTitle = "Operating Envelope"
spec = [
  ["Discipline",  "Computer Engineering"],
  ["Focus",       "FSW · FPGA"],
  ["Languages",   "C · VHDL · Python · Bash · RISC-V assembly (RV32I) · C++ (basics)"],
  ["Toolchain",   "Quartus · GHDL · gcc/clang · Cppcheck · ROS 2"],
  ["Languages, spoken", "Arabic (C2) · English (C2) · German (C1 listening and speaking, B2 reading and writing)"],
]

[[specExtra]]
title = "Desk"
rows = [
  ["Desktop",  "AMD Ryzen 3 3100 · NVIDIA GTX 1070 · Windows"],
  ["Laptop",   "Lenovo IdeaPad 320 · Intel Core i7 (8th gen) · AMD Radeon R5 M445 · Artix Linux"],
  ["FPGA",     "Altera Cyclone II (EP2C5T144C8) · 50 MHz · 3.3 V logic"],
  ["Flipper Zero", "RF and embedded work"],
  ["Server",   "Raspberry Pi 4B (ARM64): the homelab, and this site"],
  ["Editor",   "Neovim (kickstart.nvim)"],
  ["Shell",    "fish · PowerShell"],
  ["Infrastructure", "Debian · Docker Compose · Tailscale · Nginx Proxy Manager · UFW"],
]
+++


## Contact

{{< contact >}}

## Resume

### Education

<div class="tabular-list">
{{< cv-entry date="Since Oct 2025" title="B.Sc. Computer Engineering" >}}
- Expected graduation: 2030 | 4 full semesters completed by June 2027 | Grade: 85.5/100 (Excellent). <!-- TODO(rank): add the official cohort rank here, the same text as on the CVs. -->
- Relevant courses: Computer Architecture, Digital Systems, Discrete Structures, Database Management.
{{< /cv-entry >}}
</div>

### Work

<div class="tabular-list">
{{< cv-entry date="Since Aug 2026" title="University Research Assistant" >}}
- Tested and validated the TCP protocol of our lab's research drones with a lab researcher, dropping MATLAB to command their 1 kHz onboard PID directly. Co-authoring a paper on the method (in preparation).
- Integrating the drones (ROS 1 only) over TCP with ground robots in ROS 2 for autonomous operation.
{{< /cv-entry >}}

{{< cv-entry date="Since Sep 2026" title="Technical Sales Representative" >}}
- German cold-calling across DACH for a Swiss AI startup, booking B2B sales meetings.
{{< /cv-entry >}}
</div>

### Projects

<div class="tabular-list">
{{< cv-entry date="Nov 2026" title="NLZ3000: ISA in Action (course project)" note="C, gcc, Arm A64, x86-64" >}}
- Benchmarked a C leading-zero loop against hardware CLZ/LZCNT with a partner.
- Read the assembly gcc generated for both builds and traced the 48x vs 20x gap to gcc 16 auto-vectorising the loop with AVX2 on Ryzen while gcc 12 left it scalar on the Pi.
{{< /cv-entry >}}

{{< cv-entry date="Aug 2026" title="spacetetris" note="C, MISRA C:2012, cppcheck" >}}
- Tetris in C, written as a deterministic state machine following MISRA C:2012 and the JPL Power of 10 rules.
- Zero dynamic memory and decoupled I/O. Builds with zero warnings under gcc/clang's strictest flags.
{{< /cv-entry >}}

{{< cv-entry date="Jul 2026" title="VHDL FPGA Modules" note="Quartus, GHDL, Altera Cyclone II" >}}
- Synthesizing a 115200-baud UART TX and cascaded Moore-machine counters on an FPGA.
{{< /cv-entry >}}

{{< cv-entry date="Jun 2026" title="Systems Programming & Binary I/O" note="C" >}}
- Rebuilt UNIX core utilities (grep, cat, echo) from scratch in C without high-level abstractions.
- Synthesized standard .wav audio files byte-by-byte in C.
{{< /cv-entry >}}

{{< cv-entry date="Jan 2026" title="nand2tetris" note="HDL, Hack assembly" >}}
- Built a 16-bit computer in HDL from the NAND gate up. Wrote .asm tests and an assembler.
{{< /cv-entry >}}

{{< cv-entry date="Oct 2025" title="Self-Hosted Infrastructure & Private Cloud" note="Linux (Debian), Bash/fish, Docker Compose, nginx" >}}
- Built a Bash-automated ~30-app Debian homelab served over Tailscale behind nginx and Pi-hole.
{{< /cv-entry >}}
</div>

### Skills

| | |
|---|---|
| Languages | C, VHDL, Python, Bash, RISC-V assembly (RV32I), C++ (basics) |
| Standards | MISRA C:2012, NASA JPL Power of 10 |
| Tools & Frameworks | Quartus, GHDL, gcc/clang, Cppcheck, Git, Linux, ROS 2 |
| Spoken | Arabic (C2), English (C2), German (C1 listening and speaking, B2 reading and writing) |

### Honours and Awards

<div class="tabular-list">
{{< cv-entry date="Nov 2026" title="Student Expert, ASIIN Accreditation Panel" note="ASIIN e.V." >}}
- Audited a university's CS B.Sc./M.Sc. programmes alongside professors via on-site interviews.
{{< /cv-entry >}}

{{< cv-entry date="Sep 2026" title="Gold Medal, University Collegiate Programming Contest" >}}
- Won gold at the university level, and our team qualified for the national contest.
{{< /cv-entry >}}
</div>

### Volunteering

<div class="tabular-list">
{{< cv-entry date="Current" title="JGI Hochschulgruppe" note="Gesellschaft für Informatik e.V." >}}
- Setting up a student group at my university for students interested in informatics with the Junge GI.
{{< /cv-entry >}}

{{< cv-entry date="Since Sep 2026" title="Study Buddy" note="International Office" >}}
- Helping exchange students from German and Swiss universities with academic or campus hurdles.
{{< /cv-entry >}}
</div>

### Certifications

<div class="tabular-list">
{{< cv-entry date="Aug 2023" title="Rat Tickling" >}}
- Certified in heterospecific play techniques to reduce stress in laboratory animals from Purdue University.
- Yes, this is a real certification. My troubleshooting also extends to the psychological well-being of rodents.
{{< /cv-entry >}}
</div>
