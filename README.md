<div align="center">

<img src="https://capsule-render.vercel.app/api?type=waving&color=0:0f2027,50:203a43,100:2c5364&height=210&section=header&text=Parameterized%20ALU%20V2&fontSize=50&fontColor=ffffff&animation=fadeIn&fontAlignY=38&desc=20%20Operations%20%E2%80%A2%20Configurable%20Width%20%E2%80%A2%20Self-Checking%20Testbench&descAlignY=60&descSize=17" width="100%"/>

<sub><b>Version: v2.0</b> &nbsp;·&nbsp; successor to <a href="https://github.com/Samprit07/verilog-4bit-alu">4-bit ALU (v1.0)</a></sub>

<br/><br/>

[![Verilog](https://img.shields.io/badge/HDL-Verilog-1e6091?style=for-the-badge&logo=v&logoColor=white)](https://github.com/topics/verilog)
[![Simulator](https://img.shields.io/badge/Simulator-Icarus%20Verilog-2c5364?style=for-the-badge)](http://iverilog.icarus.com/)
[![Waveform](https://img.shields.io/badge/Waveform-GTKWave-203a43?style=for-the-badge)](http://gtkwave.sourceforge.net/)
[![License](https://img.shields.io/badge/License-MIT-yellow?style=for-the-badge)](LICENSE)

[![Operations](https://img.shields.io/badge/Operations-20-blue?style=flat-square)](#-supported-operations)
[![Widths tested](https://img.shields.io/badge/Widths_Tested-4%20%7C%205%20%7C%208%20%7C%2016-purple?style=flat-square)](#-parameterization)
[![Test executions](https://img.shields.io/badge/Test_Executions-8%2C124-blue?style=flat-square)](#-simulation-results)
[![Failures](https://img.shields.io/badge/Failures-0-success?style=flat-square)](#-simulation-results)
![Last commit](https://img.shields.io/github/last-commit/Samprit07/parameterized-alu-v2?style=flat-square)

<h3>⚙️ Arithmetic &nbsp;•&nbsp; 🔗 Logical &nbsp;•&nbsp; ↔️ Shift &amp; Rotate &nbsp;•&nbsp; ✖️ Multiply &nbsp;•&nbsp; ➗ Divide</h3>

<sub>Part of an ongoing RTL Design learning journey toward VLSI Digital Design.</sub>

</div>

<br/>

> [!TIP]
> **Want to see it work in 10 seconds?** Jump to [Quick Start](#-quick-start) — two commands compile the design and run the full self-checking suite.

<br/>

## 📑 Table of Contents

<details open>
<summary><b>Click to expand / collapse</b></summary>

- [📖 Overview](#-overview)
- [🆕 What's New in v2](#-whats-new-in-v2)
- [🎯 Repository Goals](#-repository-goals)
- [🧮 Supported Operations](#-supported-operations)
- [🚩 Status Flags](#-status-flags)
- [🏗️ Architecture](#️-architecture)
- [🧠 Special-Case Handling](#-special-case-handling)
- [🧭 Design Decisions](#-design-decisions)
- [🌐 Parameterization](#-parameterization)
- [🧪 Verification Methodology](#-verification-methodology)
- [📊 Simulation Results](#-simulation-results)
- [📈 Waveform Gallery](#-waveform-gallery)
- [🚀 Quick Start](#-quick-start)
- [📂 Project Structure](#-project-structure)
- [⚠️ Known Limitations](#️-known-limitations)
- [🗺️ Roadmap](#️-roadmap)
- [❓ FAQ](#-faq)
- [🛠️ Tools Used](#️-tools-used)
- [👨‍💻 About Me](#-about-me)
- [📄 License](#-license)

</details>

<br/>

## 📖 Overview

A **parameterized, purely combinational Arithmetic Logic Unit** written in Verilog HDL. One `WIDTH` parameter sets the operand size, and a 5-bit opcode selects one of **20 operations** spanning arithmetic, logic, comparison, shifts, rotations, multiplication, and division.

Alongside the RTL is a **self-checking testbench** that combines directed tests with randomized tests checked against an independent reference model, then repeats the randomized run across multiple data widths. No manual waveform inspection is needed to know whether it passed.

> This is the second project in my RTL learning journey. It extends my [4-bit ALU](https://github.com/Samprit07/verilog-4bit-alu) with wider operation coverage, explicit corner-case handling, and a configurable datapath.

<br/>

## 🆕 What's New in v2

| | v1.0 &nbsp;(4-bit ALU) | v2.0 &nbsp;(this repo) |
|:--|:--|:--|
| **Operations** | 8 | **20** |
| **Opcode width** | 3 bits | **5 bits** |
| **Data width** | Fixed at 4 | **Configurable via `WIDTH`** |
| **Shift amount** | Fixed (1 bit) | **Variable, taken from operand `B`** |
| **Rotate** | — | **ROL / ROR** |
| **Arithmetic shift** | — | **ASR** |
| **Multiply / Divide** | — | **Signed and unsigned**, with high-half and remainder outputs |
| **Comparison** | — | **SLT / SLTU / CMP** |
| **Increment / Decrement** | — | **INC / DEC** |
| **Exception signalling** | — | **`div_by_zero`**, signed-division overflow |
| **Verification** | 29 directed tests | **124 directed + randomized, across 4 widths** |

<br/>

## 🎯 Repository Goals

- Design a more complete ALU from first principles
- Understand signed vs. unsigned arithmetic in hardware
- Implement multiplication and division, including their awkward corner cases
- Get carry, borrow, and overflow semantics right and keep them distinct
- Write width-independent RTL with parameters
- Build self-checking testbenches that check behaviour against an independent model
- Verify the same RTL across multiple configurations

<br/>

## 🧮 Supported Operations

Operations are selected by the 5-bit `op` input. Expand a group to see the exact behaviour and flag semantics.

<details open>
<summary><b>➕ Arithmetic &amp; Comparison</b> — <code>00000</code> to <code>01010</code></summary>

<br/>

| Opcode | Op | Behaviour | Carry | Overflow |
|:---:|:---:|:---|:---|:---|
| `00000` | **ADD** | `A + B` | Carry-out | Signed overflow |
| `00001` | **SUB** | `A − B` (two's complement) | **Borrow** | Signed overflow |
| `00110` | **INC** | `A + 1` (ignores `B`) | Carry-out | Set when `A` is the max positive value |
| `00111` | **DEC** | `A − 1` (ignores `B`) | **Borrow** | Set when `A` is the min negative value |
| `01000` | **SLT** | `result = 1` if `A < B` (signed), else `0` | Borrow of `A − B` | Signed overflow of `A − B` |
| `01001` | **SLTU** | `result = 1` if `A < B` (unsigned), else `0` | Borrow of `A − B` | — |
| `01010` | **CMP** | Computes `A − B`, same arithmetic as SUB, intended for flag inspection | **Borrow** | Signed overflow |

</details>

<details>
<summary><b>🔗 Logical</b> — <code>00010</code> to <code>00101</code></summary>

<br/>

| Opcode | Op | Behaviour | Carry | Overflow |
|:---:|:---:|:---|:---:|:---:|
| `00010` | **AND** | `A & B` | 0 | 0 |
| `00011` | **OR** | `A \| B` | 0 | 0 |
| `00100` | **XOR** | `A ^ B` | 0 | 0 |
| `00101` | **NOT** | `~A` (ignores `B`) | 0 | 0 |

</details>

<details>
<summary><b>↔️ Shift &amp; Rotate</b> — <code>01011</code> to <code>01111</code></summary>

<br/>

| Opcode | Op | Behaviour | Carry |
|:---:|:---:|:---|:---|
| `01011` | **LSL** | Logical shift left by `B` | Last bit shifted out |
| `01100` | **RSL** | Logical shift right by `B` | Last bit shifted out |
| `01101` | **ASR** | Arithmetic shift right by `B` (sign preserved) | Last bit shifted out |
| `01110` | **ROL** | Rotate left by `B mod WIDTH` | Last bit rotated out |
| `01111` | **ROR** | Rotate right by `B mod WIDTH` | Last bit rotated out |

Carry is `0` when the shift or rotate amount is zero, and `0` for oversized shifts.

</details>

<details>
<summary><b>✖️ Multiply &amp; ➗ Divide</b> — <code>10000</code> to <code>10011</code></summary>

<br/>

| Opcode | Op | Behaviour | Extra outputs | Flags |
|:---:|:---:|:---|:---|:---|
| `10000` | **MUL** | Unsigned `A × B` | Low half → `result`, high half → `mul_high` | `C = V = \|mul_high` |
| `10001` | **MULS** | Signed `A × B` | Low half → `result`, high half → `mul_high` | `C = V =` high half is not the sign-extension of the low half |
| `10010` | **DIVU** | Unsigned `A ÷ B` | Quotient → `result`, remainder → `div_remainder` | `div_by_zero` when `B = 0` |
| `10011` | **DIV** | Signed `A ÷ B` | Quotient → `result`, remainder → `div_remainder` | `div_by_zero` when `B = 0`; `V` on `MIN ÷ −1` |

</details>

<br/>

## 🚩 Status Flags

| Flag | Port | Meaning |
|:---:|:---:|:---|
| 🔵 **Carry** | `carry` | Operation-specific: carry-out (add), **borrow** (subtract / compare), bit shifted out (shift / rotate), high-half indicator (multiply) |
| 🟠 **Overflow** | `overflow` | Signed overflow for add / subtract / inc / dec / signed multiply / signed divide; high-half indicator for unsigned multiply |
| ⚪ **Zero** | `zero` | `result == 0` |
| 🔴 **Negative** | `negative` | MSB of `result` is `1` |

> [!NOTE]
> `zero` and `negative` are derived **only from `result`**. They do not look at `mul_high` or `div_remainder`. For example, a divide-by-zero returns `result = 0`, so `zero = 1` alongside `div_by_zero = 1`.

> [!IMPORTANT]
> On subtraction-style operations the carry flag means **borrow** (`carry = !temp[WIDTH]`). This is the inverse of the "carry = no borrow" convention used by some CPUs, so check which one you expect before reusing this block.

<br/>

## 🏗️ Architecture

```mermaid
flowchart LR
    A["A [WIDTH-1:0]"] --> ALU{{"alu_v2\nalways @(*) + case(op)"}}
    B["B [WIDTH-1:0]"] --> ALU
    OP["OP [4:0]"] --> ALU

    ALU --> R["result [WIDTH-1:0]"]
    ALU --> C["carry"]
    ALU --> V["overflow"]
    ALU --> Z["zero"]
    ALU --> N["negative"]
    ALU --> MH["mul_high [WIDTH-1:0]"]
    ALU --> DR["div_remainder [WIDTH-1:0]"]
    ALU --> DBZ["div_by_zero"]

    style ALU fill:#203a43,stroke:#0f2027,color:#fff
    style A fill:#2c5364,color:#fff
    style B fill:#2c5364,color:#fff
    style OP fill:#2c5364,color:#fff
```

<details>
<summary><b>🔌 Module interface</b> — click to expand</summary>

<br/>

| Signal | Dir | Width | Description |
|:---|:---:|:---:|:---|
| `a` | in | `WIDTH` | First operand |
| `b` | in | `WIDTH` | Second operand (also the shift / rotate amount) |
| `op` | in | 5 | Operation select |
| `result` | out | `WIDTH` | Main result |
| `carry` | out | 1 | Carry / borrow / shifted-out bit |
| `overflow` | out | 1 | Overflow indicator |
| `negative` | out | 1 | MSB of `result` |
| `zero` | out | 1 | `result == 0` |
| `mul_high` | out | `WIDTH` | Upper half of the `2*WIDTH`-bit product |
| `div_remainder` | out | `WIDTH` | Division remainder |
| `div_by_zero` | out | 1 | Asserted when dividing by zero |

</details>

<details>
<summary><b>🧱 Internal building blocks</b> — click to expand</summary>

<br/>

- `always @(*)` with a `case(op)` select, so the whole design is combinational
- A `WIDTH+1`-bit `temp` register to capture the carry-out of add / subtract
- A `2*WIDTH`-bit `product` register for the full multiplication result
- Sign-extended operands (`signed_a`, `signed_b`) for signed multiplication
- `SHIFT_BITS = $clog2(WIDTH)` (minimum 1) sizes the shift and rotate amount
- Every output is given a default value at the top of the block, so no latches are inferred

</details>

<br/>

## 🧠 Special-Case Handling

Corner cases are handled explicitly instead of being left to simulator or synthesis defaults.

| Condition | Behaviour |
|:---|:---|
| Divide by zero (`DIVU`, `DIV`) | `result = 0`, `div_remainder = 0`, `div_by_zero = 1` |
| Signed `MIN ÷ −1` (`DIV`) | `result = A` (the minimum value), `div_remainder = 0`, `overflow = 1` |
| Shift amount `B ≥ WIDTH` (`LSL`, `RSL`) | `result = 0`, `carry = 0` |
| Shift amount `B ≥ WIDTH` (`ASR`) | `result` filled with the sign bit, `carry = 0` |
| Shift or rotate amount `0` | `result = A`, `carry = 0` |
| Rotate amount `≥ WIDTH` | Reduced modulo `WIDTH` |
| Undefined opcode (`10100`–`11111`) | All outputs forced to `0` |

<details>
<summary><b>📐 Worked example: signed overflow on SUB (8-bit)</b> — click to expand</summary>

<br/>

`A = 0x86` (−122), `B = 0x50` (+80), `op = SUB`

```text
 −122 − 80 = −202   →  does not fit in 8-bit signed (range −128 … +127)
 Hardware result    =  0x36 (+54)   →  wrapped around
 overflow = 1       (A and B have opposite signs, result sign differs from A)
 carry    = 0       (0x86 ≥ 0x50 unsigned, so no borrow)
```

This exact case is captured in the [waveform gallery](#-waveform-gallery).

</details>

<br/>

## 🧭 Design Decisions

- **Combinational by design.** Outputs depend only on the current inputs. There is no clock, no state, and nothing to reset.
- **One RTL file for many widths.** `WIDTH` parameterizes every datapath, including the shift-amount logic.
- **Carry and overflow are separate concepts.** Carry is about unsigned results, overflow about signed ones, and each operation defines both deliberately.
- **Signed and unsigned are separate opcodes.** `MUL` vs `MULS`, `DIVU` vs `DIV`, `SLT` vs `SLTU`, rather than a mode bit.
- **Extended-width intermediates.** `WIDTH+1` and `2*WIDTH` registers preserve information that the `WIDTH`-bit result would lose.
- **Defined behaviour for exceptional inputs.** Divide-by-zero, `MIN ÷ −1`, oversized shifts, and undefined opcodes all have documented outputs.
- **Reference-model verification.** The testbench computes expected values independently from the RTL expressions and compares every output on every test.

<br/>

## 🌐 Parameterization

The default width is 8:

```verilog
module alu_v2 #(
    parameter WIDTH = 8
)(
    input  [WIDTH-1:0] a,
    input  [WIDTH-1:0] b,
    input  [4:0]       op,
    output reg [WIDTH-1:0] result,
    output reg             carry,
    output reg             overflow,
    output reg             negative,
    output reg             zero,
    output reg [WIDTH-1:0] mul_high,
    output reg [WIDTH-1:0] div_remainder,
    output reg             div_by_zero
);
```

Instantiate it at any width:

```verilog
alu_v2 #(.WIDTH(16)) DUT (
    .a(a), .b(b), .op(op),
    .result(result), .carry(carry), .overflow(overflow),
    .negative(negative), .zero(zero),
    .mul_high(mul_high), .div_remainder(div_remainder),
    .div_by_zero(div_by_zero)
);
```

**Tested widths:** `4`, `5`, `8`, `16`. Width `5` is deliberate: it is not a power of two, so it exercises the `% WIDTH` rotation and the `B ≥ WIDTH` shift checks that power-of-two widths can hide.

<br/>

## 🧪 Verification Methodology

```mermaid
flowchart TD
    A["Apply operands + opcode"] --> B["DUT computes outputs"]
    A --> C["Reference model computes expected outputs"]
    B --> D{"All 8 outputs match?"}
    C --> D
    D -->|Yes| E["pass_count++"]
    D -->|No| F["Print expected vs received, fail_count++"]
    E --> G["Next test"]
    F --> G
    G --> H["Final summary: total / passed / failed"]
```

Every check compares **all eight outputs** (`result`, `carry`, `zero`, `overflow`, `negative`, `mul_high`, `div_remainder`, `div_by_zero`), not just the main result.

| Stage | What it does |
|:---|:---|
| **1. Directed tests** | 124 hand-picked cases at `WIDTH = 8`: normal behaviour, carry / borrow, signed overflow, zero and negative results, shifts and rotates, multiplication, division, and divide-by-zero |
| **2. Randomized tests** | 100 random operand pairs per operation × 20 operations = **2,000 per configuration**, checked against an integer-based reference model |
| **3. Parameter sweep** | The randomized stage is repeated at `WIDTH = 4, 5, 8, 16` using command-line parameter overrides |

Randomized stimulus is biased towards the interesting corners: shift and rotate amounts are drawn from `0 … 2×WIDTH` so oversized shifts get hit, and one in ten divide operations forces `B = 0`.

<br/>

## 📊 Simulation Results

<div align="center">

### `8,124` test executions &nbsp;·&nbsp; `0` failures

| Data width | Directed | Randomized | Total | Result |
|:---:|---:|---:|---:|:---:|
| 4-bit | — | 2,000 | 2,000 | ✅ PASS |
| 5-bit | — | 2,000 | 2,000 | ✅ PASS |
| 8-bit | 124 | 2,000 | 2,124 | ✅ PASS |
| 16-bit | — | 2,000 | 2,000 | ✅ PASS |
| **Total** | **124** | **8,000** | **8,124** | ✅ **PASS** |

</div>

> [!NOTE]
> The total is the sum of four separate simulation runs (one per width), not a single run. Randomized tests sample the input space; they are not exhaustive.

<details>
<summary><b>📋 Sample simulator output</b> — click to expand</summary>

```text
================================

       ALU V2 TEST SUMMARY

================================

Total Tests :        2124

Passed      :        2124

Failed      :           0

================================
ALL TESTS PASSED
```

This is the summary from the default `WIDTH = 8` run (124 directed + 2,000 randomized).

</details>

<br/>

## 📈 Waveform Gallery

Captured in GTKWave from the testbench's VCD output. In every screenshot each DUT output is shown directly above its `expected_` counterpart, so a match is visible at a glance.

<details open>
<summary><b>➖ Signed overflow on subtraction</b></summary>

<br/>

<div align="center">
<img src="waveforms/sub_overflow.png" alt="GTKWave: SUB with signed overflow" width="720"/>
</div>

`0x86 − 0x50 = 0x36` with `overflow = 1` and `carry = 0`, as worked through [above](#-special-case-handling).

</details>

<details>
<summary><b>🔄 Rotate left / right with carry</b></summary>

<br/>

<div align="center">
<img src="waveforms/rol_ror_carry.png" alt="GTKWave: ROL and ROR with carry" width="720"/>
</div>

- **ROL:** `A = 0x09`, `B = 0xD5` → rotate amount `0xD5 mod 8 = 5` → `0x21`, `carry = 1`
- **ROR:** `A = 0xA9`, `B = 0x03` → `0x35`, `carry = 0`

</details>

<details>
<summary><b>🔗 Bitwise AND / OR</b></summary>

<br/>

<div align="center">
<img src="waveforms/logic_and_or.png" alt="GTKWave: logical AND and OR" width="720"/>
</div>

AND results such as `0xB8 & 0x9E = 0x98` assert `negative` because the MSB is set; carry and overflow stay at zero.

</details>

<details>
<summary><b>✖️➗ Signed multiply and divide-by-zero</b></summary>

<br/>

<div align="center">
<img src="waveforms/muls_divu_by_zero.png" alt="GTKWave: MULS and DIVU with divide-by-zero" width="720"/>
</div>

Signed multiplication (`op = 0x11`) producing a non-trivial `mul_high`, followed by unsigned division (`op = 0x12`) where `B = 0` raises `div_by_zero` and forces `result` and `div_remainder` to zero.

</details>

<br/>

## 🚀 Quick Start

**Prerequisites:** [Icarus Verilog](http://iverilog.icarus.com/) (with `-g2012` support). [GTKWave](http://gtkwave.sourceforge.net/) is optional.

```bash
# Clone
git clone https://github.com/Samprit07/parameterized-alu-v2.git
cd parameterized-alu-v2

# Compile and run the full suite (WIDTH = 8: directed + randomized)
iverilog -g2012 -o alu_sim rtl_code.v tb_code.v
vvp alu_sim
```

<details>
<summary><b>🌐 Test other widths</b> — click to expand</summary>

<br/>

The testbench exposes `WIDTH` and `RANDOM_ONLY` as parameters. Override them from the command line:

```bash
# Randomized-only run at WIDTH = 16
iverilog -g2012 -Palu_v2_tb.WIDTH=16 -Palu_v2_tb.RANDOM_ONLY=1 -o alu_sim rtl_code.v tb_code.v
vvp alu_sim
```

Swap `16` for `4` or `5` to reproduce the other rows in the results table. Leave `RANDOM_ONLY` out to also run the directed tests (written for `WIDTH = 8`).

</details>

<details>
<summary><b>📈 View waveforms</b> — click to expand</summary>

<br/>

Every run writes `alu_v2.vcd`:

```bash
gtkwave alu_v2.vcd
```

</details>

> [!NOTE]
> Prefer not to install anything? Paste `rtl_code.v` and `tb_code.v` into [EDA Playground](https://www.edaplayground.com/) and select Icarus Verilog as the simulator.

<br/>

## 📂 Project Structure

```text
parameterized-alu-v2/
├── rtl_code.v        # alu_v2 module: parameterized combinational ALU
├── tb_code.v         # Self-checking testbench (directed + randomized + parameter sweep)
├── waveforms/
│   ├── sub_overflow.png
│   ├── rol_ror_carry.png
│   ├── logic_and_or.png
│   └── muls_divu_by_zero.png
├── LICENSE
└── README.md
```

<br/>

## ⚠️ Known Limitations

Current version (**v2.0**):

- **Simulation-based verification only.** The repo contains no formal verification, code-coverage report, or synthesis / timing results.
- **Randomized, not exhaustive.** 2,000 random vectors per width sample the input space. Even at `WIDTH = 4` (20 ops × 256 operand pairs = 5,120 combinations) the run is not an exhaustive sweep.
- **Directed tests cover `WIDTH = 8` only.** Other widths rely on the randomized stage.
- **Behavioural `*`, `/`, `%`.** Multiply and divide use Verilog operators rather than a hand-built multiplier or divider, so the design says nothing about area or timing of those units.
- **Fully combinational.** There is no registered or pipelined variant yet, so large widths imply long combinational paths.
- **Flag semantics are project-specific.** In particular, subtract carry means *borrow* (see [Status Flags](#-status-flags)).

<br/>

## 🗺️ Roadmap

- [x] 4-bit ALU (v1.0)
- [x] Parameterized ALU with 20 operations (v2.0)
- [ ] Exhaustive operand sweep at `WIDTH = 4`
- [ ] UART Transmitter
- [ ] UART Receiver
- [ ] UART Loopback
- [ ] FIFO
- [ ] RAM / ROM
- [ ] SPI
- [ ] Register File
- [ ] Registered (pipelined) ALU
- [ ] CPU datapath

<br/>

## ❓ FAQ

<details>
<summary><b>Why is carry the <i>borrow</i> on subtraction?</b></summary>

<br/>

The implementation computes `A + ~B + 1` in `WIDTH+1` bits and sets `carry = !temp[WIDTH]`, so `carry = 1` means a borrow occurred (`A < B` unsigned). That makes `SLTU` trivial (`result = carry`) and keeps the flag's meaning consistent across SUB, DEC, SLT, SLTU, and CMP.

</details>

<details>
<summary><b>Why do <code>zero</code> and <code>negative</code> ignore <code>mul_high</code> and <code>div_remainder</code>?</b></summary>

<br/>

They describe the main `result` only, which keeps them identical across all 20 operations. If you need to know whether the full `2*WIDTH`-bit product is zero, check `zero && (mul_high == 0)`.

</details>

<details>
<summary><b>What happens on an undefined opcode?</b></summary>

<br/>

Opcodes `10100` to `11111` fall into the `default` branch and drive every output to `0`.

</details>

<details>
<summary><b>Is this synthesizable?</b></summary>

<br/>

The RTL is written in synthesizable style (combinational `always @(*)`, defaults on every output, no latches). It has not been run through a synthesis tool in this repo, and wide multiply / divide will be large and slow as purely combinational logic.

</details>

<br/>

## 🛠️ Tools Used

<div align="center">

![Verilog](https://img.shields.io/badge/-Verilog%20HDL-1e6091?style=flat-square)
![Icarus](https://img.shields.io/badge/-Icarus%20Verilog-2c5364?style=flat-square)
![GTKWave](https://img.shields.io/badge/-GTKWave-203a43?style=flat-square)
![VSCode](https://img.shields.io/badge/-VS%20Code-007ACC?style=flat-square&logo=visualstudiocode&logoColor=white)
![GitHub](https://img.shields.io/badge/-GitHub-181717?style=flat-square&logo=github&logoColor=white)

</div>

<br/>

## 👨‍💻 About Me

I'm an **Electronics and Communication Engineering (ECE)** student focused on **Digital Design, Computer Architecture, and VLSI RTL Design**.

This repository is part of my effort to build strong RTL fundamentals by designing hardware from scratch, verifying it with self-checking testbenches, and documenting the reasoning behind each decision.

**Other projects:** [4-bit ALU (v1.0)](https://github.com/Samprit07/verilog-4bit-alu)

<br/>

## 📄 License

Licensed under the **MIT License**. See [`LICENSE`](LICENSE) for details.

<br/>

<div align="center">

### ⭐ If this helped you understand ALU design, consider starring the repo!

<img src="https://capsule-render.vercel.app/api?type=waving&color=0:2c5364,50:203a43,100:0f2027&height=100&section=footer" width="100%"/>

</div>
