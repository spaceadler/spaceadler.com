+++
title = "About"
date = 2026-08-15T16:00:00Z
draft = false
summary = "I am a computer engineering student focused on bare-metal hardware and software development."
# The OPERATING ENVELOPE describes a person, not a document, and must match
# the home page. Drops the last-update, section and language rows.
hideDocRows = true
specTitle = "Operating Envelope"
spec = [
  ["Discipline",  "Computer Engineering"],
  ["Focus",       "FSW · FPGA"],
  ["Languages",   "C · C++ · VHDL · RISC-V and x86 Asm · Python"],
  ["Toolchain",   "Quartus · ModelSim · EDA Playground · LLVM · Clang"],
  ["Languages, spoken", "Arabic (C2) · English (C2) · German (C1)"],
]
+++


## Contact

{{< contact >}}

## Resume

### Education

<div class="tabular-list">
{{< cv-entry date="Since Oct 2025" title="B.Sc. Computer Engineering" >}}
- **Hardware and computer architecture:** digital logic design, instruction set architectures, microprocessor architecture, bare-metal interfacing
- **Low-level programming and firmware:** systems programming in C/C++, real-time operating systems, hardware-software codesign.
- **Safety-critical systems and industry standards:** deterministic state machines, MISRA C:2012 compliance, fault-tolerant aerospace design, JPL Power of 10
- **Autonomous systems and robotics:** edge-computing, ROS 2, real-time protocols, visual SLAM
- **Applied computer science and infrastructure:** Linux system administration, network protocols, software architecture
- **Applied engineering mathematics and physics:** standard B.Sc. engineering foundations
- Grade average 1,7 (87%). Member of GDG, IEEE and the German Computer Society (GI).
{{< /cv-entry >}}
</div>

### Work

<div class="tabular-list">
{{< cv-entry date="Since Sep 2026" title="Technical Sales Representative" >}}
- B2B cold-calling and client outreach for a Swiss AI startup, conducting high-level technical sales conversations entirely in German.
- Qualifying leads and securing meetings with enterprise decision-makers.
{{< /cv-entry >}}

{{< cv-entry date="Since Aug 2026" title="University Research Assistant" >}}
- Spearheading the migration of a multi-robot fleet to fully onboard autonomy using ROS 2 on NVIDIA Jetson edge platforms.
- Architecting a heterogeneous swarm framework to fuse ground-based 2D LiDAR maps with aerial 3D visual-inertial odometry via RTAB-Map for GPS-denied navigation.
{{< /cv-entry >}}
</div>

### Projects

<div class="tabular-list">
{{< cv-entry date="Current" title="FALCON Flight Controller" note="VHDL, C++, NASA FPrime, SPI/I2C" >}}
- Architecting a distributed, fault-tolerant flight computer bridging custom bare-metal FPGA logic with a Raspberry Pi telemetry node running the JPL/NASA F´ framework.
- Designing a 6-stage hardware-software pipeline starting with custom VHDL I2C/SPI drivers.
{{< /cv-entry >}}

{{< cv-entry date="Aug 2026" title="spacetetris" note="C, FSW" >}}
- Engineered a deterministic, hardware-independent state machine enforcing NASA JPL Power of 10 rules and MISRA C:2012 compliance.
- Architected a strict memory model utilizing zero dynamic allocation.
{{< /cv-entry >}}

{{< cv-entry date="Aug 2026" title="Systems Programming & Binary I/O" note="Embedded C" >}}
- Rebuilt UNIX core utilities (grep, cat, echo) from scratch in C without high-level abstractions.
- Synthesized standard .wav audio files byte-by-byte in C.
{{< /cv-entry >}}

{{< cv-entry date="Jul 2026" title="VHDL Digital Logic & Hardware Design" note="Quartus, ModelSim" >}}
- Designed and verified standalone VHDL modules, including a UART TX/RX interface utilizing a custom baud-divider for 115200 baud transmission at 50 MHz.
- Synthesized hierarchical Moore-machine up/down counters and hardware debouncers.
{{< /cv-entry >}}

{{< cv-entry date="Oct 2025" title="Self-Hosted Infrastructure & Private Cloud" note="Debian, Docker Compose" >}}
- Architected and deployed a private cloud infrastructure on a Raspberry Pi.
- Managed network and application routing utilizing Docker Compose, Nginx Proxy Manager, and a Tailscale zero-trust mesh network.
{{< /cv-entry >}}
</div>

### Skills

| | |
|---|---|
| Languages | VHDL, Assembly, C, C++, Python, MATLAB |
| Standards | MISRA C:2012, NASA JPL Power of 10 |
| Tools & Frameworks | Quartus, ModelSim, EDA Playground, LLVM, FPrime, ROS 2, Docker Compose, Tailscale |
| Domain Expertise | Hardware-Software Codesign, RTOS, Digital Logic, Reverse-Engineering |
| Spoken | Arabic (C2), English (C2), German (C1) |

### Honours and Awards

<div class="tabular-list">
{{< cv-entry date="Sep 2026" title="Collegiate Programming Contest (CPC)" note="National Competitor" >}}
- Selected to represent the university's engineering faculty in national-level algorithmic programming and data structure competitions nationwide.
{{< /cv-entry >}}

{{< cv-entry date="Nov 2025" title="Hackathon for Biomedical Engineering" note="Hack-a-med" >}}
- Participated in hackathons focusing on problem-solving and electronics-software integration under very strict time constraints.
{{< /cv-entry >}}
</div>

### Certifications

<div class="tabular-list">
{{< cv-entry date="Aug 2023" title="Rat Tickling" >}}
- Certified in heterospecific play techniques to reduce stress in laboratory animals from Purdue University.
- Yes, this is a real certification. My troubleshooting also extends to the psychological well-being of rodents.
{{< /cv-entry >}}
</div>
