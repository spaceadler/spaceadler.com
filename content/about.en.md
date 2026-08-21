+++
title = "About"
date = 2026-08-15T16:00:00Z
draft = false
summary = "I am a computer engineering student. I make bare-metal hardware and software from first principles."
# The OPERATING ENVELOPE describes a person, not a document, and must match
# the home page. Drops the last-update, section and language rows.
hideDocRows = true
specTitle = "Operating Envelope"
spec = [
  ["Discipline",  "Computer Engineering"],
  ["Focus",       "SoC · real-time embedded"],
  ["Languages",   "C · C++ · VHDL · RISC-V and x86 Asm · Python"],
  ["Toolchain",   "Quartus · ModelSim · EDA Playground · LLVM · Clang"],
  ["Languages, spoken", "Arabic (C2) · English (C2) · German (C1)"],
]
+++

I make bare-metal hardware and software from first principles.

I do not use an abstraction before I know how it operates, which is why I make
the core systems again from the lowest possible level. I start at NAND gates,
then a CPU, then state-machine logic in C and VHDL. This method gives strict types, no
unnecessary dependencies, deterministic control of the state, and a clear division
between the logic and the platform I/O.

My current work is on MISRA C:2012 and ESA BSSC(2000)1 compliance, and on
real-time architectures with an FPGA.

## Contact

{{< contact >}}

## Resume

Available in English and German. There is also an
[HTML version]({{< relref "/resume" >}}), which reads better on a phone.

{{< resume >}}
