# RISC-V MYTH Workshop — Day 3
## Digital Logic Design with TL-Verilog and Makerchip IDE

Day 3 introduces digital logic design using **TL-Verilog in the Makerchip IDE**. The workshop moves from basic logic gates and combinational circuits to sequential logic, pipelining, validity, clock gating, state, hierarchy, and arrays.


---

## Contents

1. [Day 3 Overview](#1-day-3-overview)
2. [Combinational Logic and Makerchip Basics ](#2-combinational-logic-and-makerchip-basics--rv-d3sk1)
3. [Makerchip IDE and TL-Verilog Rules](#3-makerchip-ide-and-tl-verilog-rules)
4. [Day 3 Combinational Labs](#4-day-3-combinational-labs)
5. [Sequential Logic ](#5-sequential-logic--rv-d3sk2)
6. [Day 3 Sequential Labs](#6-day-3-sequential-labs)
7. [Pipelined Logic ](#7-pipelined-logic--rv-d3sk3)
8. [Day 3 Pipeline Labs](#8-day-3-pipeline-labs)
9. [Validity, Clock Gating and State ](#9-validity-clock-gating-and-state--rv-d3sk4)
10. [Validity and Memory Labs](#10-validity-and-memory-labs)
11. [Bonus: Behavioral Hierarchy and Arrays](#11-bonus-behavioral-hierarchy-and-arrays)
12. [Complete Day 3 Workflow](#12-complete-day-3-workflow)
13. [Troubleshooting and Important Checks](#13-troubleshooting-and-important-checks)
14. [Key Takeaways](#14-key-takeaways)

---

# 1. Day 3 Overview

### Learning objectives

By the end of Day 3, you should be able to:

- Explain combinational and sequential logic.
- Identify basic logic gates and their truth tables.
- Write Boolean expressions using Verilog/TL-Verilog operators.
- Implement a 1-bit full adder and understand ripple-carry addition.
- Build multiplexers using ternary operators.
- Navigate the Makerchip editor, diagram, log, and waveform panes.
- Understand vectors, arithmetic expressions, and width declarations.
- Describe flip-flops, clock cycles, reset, and previous-cycle values.
- Build counters and sequential calculators.
- Explain pipeline stages, latency, throughput, and retiming.
- Use validity scopes and understand their relationship to clock gating.
- Understand TL-Verilog identifier naming, behavioral hierarchy, and arrays.

### Day 3 learning path

```mermaid
flowchart TD
    A["Logic gates and Boolean algebra"] --> B["Combinational circuits"]
    B --> C["Makerchip IDE and TL-Verilog"]
    C --> D["Vectors, MUX and calculator"]
    D --> E["Sequential logic and flip-flops"]
    E --> F["Counter and sequential calculator"]
    F --> G["Pipeline stages and retiming"]
    G --> H["Validity and clock gating"]
    H --> I["State, hierarchy and arrays"]
```

---

# 2. Combinational Logic and Makerchip Basics — RV-D3SK1

## 2.1 What is combinational logic?

A combinational circuit produces its output using only the **present input values**. It does not store previous values and does not require a clock to determine its logical output.

\[
Y = f(A,B,\ldots)
\]

Examples include:

- Adders and subtractors
- Multiplexers and demultiplexers
- Encoders and decoders
- Comparators
- Logic-gate networks

### Combinational versus sequential logic

| Combinational logic | Sequential logic |
|---|---|
| Output depends on current inputs | Output depends on current inputs and stored state |
| No memory element is required | Uses storage elements such as flip-flops |
| No clock is required for the logic function | Usually synchronized by a clock |
| Example: adder, MUX | Example: counter, register, FSM |

## 2.2 Basic logic gates

Logic gates perform Boolean operations on one or more binary inputs.

| Gate | Boolean expression | Verilog bitwise operator |
|---|---|---|
| NOT | \(\overline{A}\) | `~A` |
| AND | \(A \cdot B\) | `A & B` |
| OR | \(A + B\) | `A \| B` |
| XOR | \(A \oplus B\) | `A ^ B` |
| NAND | \(\overline{A \cdot B}\) | `~(A & B)` |
| NOR | \(\overline{A+B}\) | `~(A \| B)` |
| XNOR | \(\overline{A \oplus B}\) | `~(A ^ B)` |

Logical operators also exist: `!`, `&&`, and `||`. Bitwise operators operate bit by bit on vectors; logical operators evaluate an expression as a Boolean condition.

### Truth table

| A | B | AND | OR | XOR | NAND | NOR | XNOR |
|---:|---:|---:|---:|---:|---:|---:|---:|
| 0 | 0 | 0 | 0 | 0 | 1 | 1 | 1 |
| 0 | 1 | 0 | 1 | 1 | 1 | 0 | 0 |
| 1 | 0 | 0 | 1 | 1 | 1 | 0 | 0 |
| 1 | 1 | 1 | 1 | 0 | 0 | 0 | 1 |

NOT gate:

| A | NOT A |
|---:|---:|
| 0 | 1 |
| 1 | 0 |

## 2.3 Full adder

A 1-bit full adder adds three one-bit inputs:

- `A` — first operand
- `B` — second operand
- `Cin` — carry input

It produces:

- `S` — sum
- `Cout` — carry output

The Boolean equations are:

\[
S = A \oplus B \oplus C_{in}
\]

\[
C_{out} = AB + AC_{in} + BC_{in}
\]

An equivalent carry equation is:

\[
C_{out} = AB + C_{in}(A \oplus B)
\]

### Full-adder truth table

| A | B | Cin | Sum | Cout |
|---:|---:|---:|---:|---:|
| 0 | 0 | 0 | 0 | 0 |
| 0 | 0 | 1 | 1 | 0 |
| 0 | 1 | 0 | 1 | 0 |
| 0 | 1 | 1 | 0 | 1 |
| 1 | 0 | 0 | 1 | 0 |
| 1 | 0 | 1 | 0 | 1 |
| 1 | 1 | 0 | 0 | 1 |
| 1 | 1 | 1 | 1 | 1 |

### Ripple-carry adder

Multiple full adders can be connected so that the carry output of one stage becomes the carry input of the next stage.

```mermaid
flowchart LR
    A["A0, B0, Cin"] --> FA0["Full Adder 0"]
    FA0 --> S0["S0"]
    FA0 -->|C1| FA1["Full Adder 1"]
    B["A1, B1"] --> FA1
    FA1 --> S1["S1"]
    FA1 -->|C2| FA2["Full Adder 2"]
    C["A2, B2"] --> FA2
    FA2 --> S2["S2"]
    FA2 --> COUT["Final carry"]
```

The carry propagates from the least significant stage towards the most significant stage. This is simple hardware, although the carry propagation delay increases with the number of bits.

## 2.4 Verilog Boolean operators

| Operation | Bitwise form | Logical form |
|---|---|---|
| NOT | `~A` | `!A` |
| AND | `A & B` | `A && B` |
| OR | `A \| B` | `A \|\| B` |
| XOR | `A ^ B` | No direct logical XOR operator |
| NAND | `~(A & B)` | `!(A && B)` |
| NOR | `~(A \| B)` | `!(A \|\| B)` |
| XNOR | `~(A ^ B)` | Compare equality with `A == B` for single-bit values |

**Important:** Use bitwise operators for bit-vector logic. Logical operators reduce their operands to a Boolean true/false result.

## 2.5 Multiplexer (MUX)

A multiplexer selects one of its data inputs and forwards it to the output according to a select signal.

For a 2:1 MUX:

\[
Y = S ? X_1 : X_0
\]

| Select S | Output |
|---:|---|
| 0 | `X0` |
| 1 | `X1` |

TL-Verilog expression:

```tlv
\TLV
   $out = $sel ? $in1 : $in2;
```

### Priority MUX

Chained ternary operators can implement priority selection. The first true condition has the highest priority.

```tlv
\TLV
   $out = $sel[0] ? $a :
          $sel[1] ? $b :
          $sel[2] ? $c :
                    $d;
```

This is a priority chain, not a parallel one-hot selection. If multiple select conditions are true, the first matching condition wins.

---

# 3. Makerchip IDE and TL-Verilog Rules

## 3.1 Makerchip IDE

Makerchip is a browser-based environment used in the workshop to write and simulate TL-Verilog designs.

Open: [https://makerchip.com](https://makerchip.com)

Main panes:

| Pane | Purpose |
|---|---|
| EDITOR | Write TL-Verilog code |
| NAV-TLV | Hyperlinked and navigable TL-Verilog view |
| LOG | Displays SandPiper/Verilator messages and diagnostics |
| DIAGRAM | Displays the generated design structure |
| WAVEFORM | Displays signal values over simulation cycles |

### Makerchip platform lab

1. Open Makerchip in a modern desktop browser.
2. Select **IDE**.
3. Open **Tutorials → Validity Tutorial**.
4. Select **Load Pythagorean Example**.
5. Split panes and move tabs to explore the interface.
6. Zoom and pan in the Diagram pane.
7. Zoom into the Waveform pane.
8. Click a signal such as `$bb_sq` and observe its highlighting across code, diagram, and waveform.


<img width="1920" height="1080" alt="01_Makerchip_Initial_Design" src="https://github.com/user-attachments/assets/708bed19-2392-4502-bea5-e02dfb360097" />


## 3.2 Core TL-Verilog rules

- Signals use the `$` prefix, for example `$out`, `$in1`, and `$cnt`.
- Signals generally do not need explicit `wire` or `reg` declarations.
- Use three spaces per indentation level in the workshop examples. Do not use tabs.
- Assigned signal widths can often be inferred from the assignment.
- Explicitly specify the width of unassigned inputs when a vector width is required.
- In Makerchip, unassigned inputs can receive random stimulus; the log may show a warning.
- Check the LOG, DIAGRAM, and WAVEFORM panes after compiling.

### Identifiers and naming

The workshop describes naming styles based on the signal prefix and case:

| Form | Workshop meaning |
|---|---|
| `$lower_case` | Pipe signal |
| `$CamelCase` | State signal (Pascal-case style) |
| `$UPPER_CASE` | Keyword signal |

The first token should begin with at least two alphabetic characters. Digits terminate a token.

Examples from the workshop:

- `$base64_value` — valid example
- `$bad_name_5` — invalid example

Special TL-Verilog symbols:

| Symbol | Meaning |
|---|---|
| `\|` | Pipeline |
| `@` | Pipeline stage |
| `/` | Behavioral hierarchy |
| `$` | Signal |
| `*` | SystemVerilog/port signal |
| `#` | Hierarchy index |
| `>>N` | Reference a signal value from N cycles earlier |
| `?$condition` | When/validity scope |

<img width="1917" height="1078" alt="11_TLVerilog_Identifiers_and_Types" src="https://github.com/user-attachments/assets/899516e0-672a-401f-886c-c36b94d40d79" />


## 3.3 Values in Verilog and simulator behavior

| Literal | Meaning |
|---|---|
| `'0` | All zeros, sized by context |
| `'X` | All don't-care bits, sized by context |
| `16'hF0` | 16-bit hexadecimal value |
| `16'd5` | 16-bit decimal value 5 |
| `5'b00XX1` | 5-bit binary value with don't-care positions |
| `1` | Unsized integer literal; the workshop describes it as a 32-bit signed integer |

The workshop simulator configuration described in the slides:

- Zero-extends or truncates mismatched widths without a warning.
- Uses 2-state simulation, so it does not propagate `X` values as a conventional 4-state Verilog simulator does.

<img width="1920" height="1080" alt="02_TLVerilog_Values_and_Simulator" src="https://github.com/user-attachments/assets/4e9a5f5b-b026-4278-ab31-185a66929f42" />


**Design practice:** Even if the simulator silently adjusts widths, declare and check widths intentionally. Silent truncation can remove significant bits.

---

# 4. Day 3 Combinational Labs

## Lab 1 — Makerchip platform exploration

Follow the Makerchip platform lab in Section 3.1. Explore the panes and signal cross-highlighting.

## Lab 2 — Inverter and 2-input logic gates

1. Open **Tutorials → Examples → Default Template**.
2. Find the `\TLV` section.
3. Replace the placeholder code with an inverter.
4. Compile and inspect the waveform.

```tlv
\TLV
   // Inverter
   $out = ! $in1;

   // 2-input gate examples
   $and_out = $in1 && $in2;
   $or_out  = $in1 || $in2;
   $xor_out = $in1 ^ $in2;
```

In this exercise, `$in1` and `$in2` can be left unassigned so Makerchip supplies stimulus. The log may show a warning about the unassigned inputs.

## Lab 3 — Vectors

Create a 5-bit output vector to hold the sum of two 4-bit inputs. The fifth bit provides room for the carry-out.

```tlv
\TLV
   $out[4:0] = $in1[3:0] + $in2[3:0];
```

Example: `1111 + 0001 = 10000`. A 5-bit output can represent the result.

## Lab 4 — Vector multiplexer

Create an 8-bit 2:1 MUX.

```tlv
\TLV
   $out[7:0] = $sel ? $in1[7:0] : $in2[7:0];
```

Because the inputs are unassigned, their bit ranges are made explicit.

## Lab 5 — Combinational calculator

The calculator supports addition, subtraction, multiplication, and division. The 2-bit operation input selects one result.

| `op[1:0]` | Operation |
|---|---|
| `00` | Addition |
| `01` | Subtraction |
| `10` | Multiplication |
| `11` | Division |

```tlv
\TLV
   $val1[31:0] = $rand1[3:0];
   $val2[31:0] = $rand2[3:0];

   $sum[31:0]  = $val1 + $val2;
   $diff[31:0] = $val1 - $val2;
   $prod[31:0] = $val1 * $val2;
   $quot[31:0] = $val1 / $val2;

   $out[31:0] = ($op[1:0] == 2'b00) ? $sum  :
                ($op[1:0] == 2'b01) ? $diff :
                ($op[1:0] == 2'b10) ? $prod :
                                      $quot;
```

The small random operands keep the example values manageable.

**Division check:** Ensure the divisor is nonzero when testing division. The workshop example does not add a divide-by-zero handling path.

---

# 5. Sequential Logic — RV-D3SK2

## 5.1 What is sequential logic?

Sequential logic stores information. Its output depends on present inputs and the circuit's stored state.

A clock coordinates state updates. A D flip-flop captures its next-state input on the active clock edge (the workshop describes the rising edge) and makes it the current state.

A reset initializes the circuit to a known state.

```mermaid
flowchart LR
    A["Current state"] --> B["Combinational logic"]
    C["Current inputs"] --> B
    B --> D["Next state"]
    D --> E["D flip-flop"]
    F["Clock"] --> E
    G["Reset"] --> E
    E --> A
```

## 5.2 Ahead-of-time operator `>>N`

In TL-Verilog, `>>N` references a signal's value from N cycles earlier.

- `>>1$signal` — value one cycle earlier.
- `>>2$signal` — value two cycles earlier.

TL-Verilog automatically infers the required staging/storage for these references.

## 5.3 Fibonacci sequence example

The Fibonacci sequence adds the previous two values:

[
1, 1, 2, 3, 5, 8, 13,......
]

```tlv
\TLV
   $num[31:0] = $reset ? 1 : (>>1$num + >>2$num);
```

The reset condition initializes the sequence. The two delayed references provide the previous two values.

## 5.4 Reset and state

Reset is used to put sequential logic into a known starting condition. In the examples, `$reset` is used in a conditional expression to select an initial value rather than the normal next-state calculation.

---

# 6. Day 3 Sequential Labs

## Lab 6 — Free-running counter

Reset the counter to zero; otherwise increment its previous-cycle value by one.

```tlv
\TLV
   $reset = *reset;
   $cnt[31:0] = $reset ? 32'b0 : (>>1$cnt + 32'd1);
```

Expected behavior:

| Cycle | Reset | Counter |
|---:|---:|---:|
| 0 | 1 | 0 |
| 1 | 0 | 1 |
| 2 | 0 | 2 |
| 3 | 0 | 3 |
| 4 | 0 | 4 |

The exact displayed cycle alignment depends on the simulation's reset and pipeline timing.

## Lab 7 — Sequential calculator

A sequential calculator uses the previous result as the next calculation's first operand.

```tlv
\TLV
   $reset = *reset;
   $val1[31:0] = >>1$out;
   $val2[31:0] = $rand2[3:0];

   $sum[31:0]  = $val1 + $val2;
   $diff[31:0] = $val1 - $val2;
   $prod[31:0] = $val1 * $val2;
   $quot[31:0] = $val1 / $val2;

   $out[31:0] = $reset              ? 32'b0 :
                ($op[1:0] == 2'b00) ? $sum  :
                ($op[1:0] == 2'b01) ? $diff :
                ($op[1:0] == 2'b10) ? $prod :
                                      $quot;
```

The key feedback assignment is:

```tlv
$val1[31:0] = >>1$out;
```

It uses the output from the previous cycle. Reset forces the output to zero.

<img width="1920" height="1080" alt="03_Sequential_Calculator_Lab" src="https://github.com/user-attachments/assets/939146b4-6ab9-444c-8414-7e44c9828ed2" />


---

# 7. Pipelined Logic — RV-D3SK3

## 7.1 What is pipelining?

Pipelining divides a long computation into multiple stages. Each stage performs part of the work, and intermediate results are passed to later stages.

Benefits include:

- Shorter combinational delay per stage.
- Potentially higher clock frequency.
- Improved throughput after the pipeline is filled.

A pipeline introduces latency: a result takes multiple stages/cycles to reach the output. A pipeline can still accept a new input each cycle when its stages are designed for that throughput.

## 7.2 Pythagorean theorem pipeline

The example computes:

\[
c = \sqrt{a^2+b^2}
\]

The calculation is distributed across three stages:

1. Stage `@1`: calculate \(a^2\) and \(b^2\).
2. Stage `@2`: add the squares.
3. Stage `@3`: calculate the square root.

```tlv
|calc
   @1
      $aa_sq[31:0] = $aa * $aa;
      $bb_sq[31:0] = $bb * $bb;
   @2
      $cc_sq[31:0] = $aa_sq + $bb_sq;
   @3
      $cc[31:0] = sqrt($cc_sq);
```

<img width="1920" height="1080" alt="04_Pythagorean_Pipeline_Concept" src="https://github.com/user-attachments/assets/6f875021-bec1-4af1-84ab-6f7d1ad79e23" />


<img width="1920" height="1080" alt="05_Pipeline_Timing_Abstract" src="https://github.com/user-attachments/assets/e3e44f25-e84b-4305-bb85-b03d7364cd2e" />


<img width="1920" height="1080" alt="06_TLVerilog_Pipeline_Implementation" src="https://github.com/user-attachments/assets/267ea293-4bd9-484a-a9a5-9a9102618f41" />


## 7.3 Timing-abstract modeling

In conventional RTL, designers manually declare intermediate registers and write sequential blocks to move values between stages. In TL-Verilog, the pipeline `|calc` and stage markers `@1`, `@2`, and `@3` express the intended timing.

The workshop compares the amount of manual staging code in SystemVerilog with the more concise TL-Verilog description. SandPiper generates the required staging.

## 7.4 Retiming

Retiming moves logic across pipeline stages to change where registers are placed and to balance stage delays.

The workshop's key point is that **staging is a physical/timing attribute**: moving a calculation to another stage can change timing without changing the intended mathematical behavior, provided all related signals are retimed consistently.

<img width="1917" height="1078" alt="07_Pipeline_Retiming_Comparison" src="https://github.com/user-attachments/assets/3f663c52-fcf9-4211-8c73-52afe75a21d3" />


## 7.5 Identifiers and pipeline naming

Refer to Section 3.2 for the identifier rules. In particular, the pipeline signal and state signal naming styles are distinguished by capitalization.

---

# 8. Day 3 Pipeline Labs

## Lab 8 — Error-condition pipeline (`|comp`)

Combine error conditions that occur at different stages. The error inputs are left unassigned for stimulus in the Makerchip exercise.

```tlv
\TLV
   |comp
      @1
         $err1 = $bad_input || $illegal_op;
      @3
         $err2 = $over_flow || $err1;
      @6
         $err3 = $div_by_zero || $err2;
```

The later-stage error expression includes the earlier-stage error signal, allowing error conditions to be carried forward and combined.

## Lab 9 — Counter and calculator in a pipeline

Place the counter and sequential calculator inside the `|calc` pipeline at stage `@1`.

```tlv
\TLV
   |calc
      @1
         $reset = *reset;
         $cnt[31:0] = $reset ? 32'b0 : (>>1$cnt + 32'd1);

         $val1[31:0] = >>1$out;
         $val2[31:0] = $rand2[3:0];

         $sum[31:0]  = $val1 + $val2;
         $diff[31:0] = $val1 - $val2;
         $prod[31:0] = $val1 * $val2;
         $quot[31:0] = $val1 / $val2;

         $out[31:0] = $reset              ? 32'b0 :
                      ($op[1:0] == 2'b00) ? $sum  :
                      ($op[1:0] == 2'b01) ? $diff :
                      ($op[1:0] == 2'b10) ? $prod :
                                            $quot;
```

Check the LOG, DIAGRAM, and WAVEFORM panes after compiling.

## Lab 10 — 2-cycle calculator

The workshop changes the calculator to produce a result every other cycle:

- Change the feedback reference to `>>2$out`.
- Use a one-bit `$valid` signal to indicate the active calculation cycle.
- Clear the output on reset or invalid cycles.
- Move the output MUX to stage `@2` to ease timing.

```tlv
\TLV
   |calc
      @1
         $reset = *reset;
         $valid = $reset ? 1'b0 : (>>1$valid + 1'b1);

         $val1[31:0] = >>2$out;
         $val2[31:0] = $rand2[3:0];

         $sum[31:0]  = $val1 + $val2;
         $diff[31:0] = $val1 - $val2;
         $prod[31:0] = $val1 * $val2;
         $quot[31:0] = $val1 / $val2;
      @2
         $out[31:0] = ($reset || !$valid) ? 32'b0 :
                      ($op[1:0] == 2'b00) ? $sum  :
                      ($op[1:0] == 2'b01) ? $diff :
                      ($op[1:0] == 2'b10) ? $prod :
                                            $quot;
```

Verify the alternating valid/invalid behavior in the waveform. The exact implementation should be checked against the workshop's saved Makerchip example and simulation.

<img width="1918" height="908" alt="08_Makerchip_Pipeline_Diagram" src="https://github.com/user-attachments/assets/5d90aacd-280a-4a0f-a098-e777f75f76ac" />

<img width="1918" height="913" alt="09_Makerchip_Waveform_Results" src="https://github.com/user-attachments/assets/c8717d61-3b43-4fb5-bcb0-99b4696d7336" />


<img width="1918" height="1078" alt="10_Makerchip_Diagram_and_Waveform" src="https://github.com/user-attachments/assets/ff57af10-a44c-4a01-accf-8f81d0f85732" />


---

# 9. Validity, Clock Gating and State — RV-D3SK4

## 9.1 Validity

A validity condition identifies when a pipeline transaction contains meaningful data. The `?$valid` scope limits the enclosed logic to valid cycles.

Example structure:

```tlv
|calc
   @1
      $valid = ...;
   ?$valid
      @1
         $aa_sq[31:0] = $aa * $aa;
         $bb_sq[31:0] = $bb * $bb;
      @2
         $cc_sq[31:0] = $aa_sq + $bb_sq;
      @3
         $cc[31:0] = sqrt($cc_sq);
```

The workshop lists these benefits of validity:

- Easier debugging.
- Cleaner design.
- Better error checking.
- Automated clock gating.

<img width="1905" height="1071" alt="12_Validity_Scope_and_Waveform" src="https://github.com/user-attachments/assets/369c93be-991e-4f3f-8f12-426ce5fab9a4" />


## 9.2 Clock gating

Clock signals are distributed to flip-flops. Clock transitions consume dynamic power. Clock gating prevents unnecessary clock activity in portions of a design when their state does not need to update.

The workshop explains that TL-Verilog validity scopes can support fine-grained clock gating or enables.

<img width="1917" height="1078" alt="13_Clock_Gating_Concept" src="https://github.com/user-attachments/assets/31f0b027-667a-4a38-abdf-1439a01291fa" />


**Important design distinction:** Clock gating must be implemented safely in real hardware. The Makerchip educational abstraction should not be treated as a substitute for checking the generated implementation and clock-gating methodology.

---

# 10. Validity and Memory Labs

## Lab 11 — 2-cycle calculator with validity

Instead of explicitly writing zero to the output on every invalid cycle, create a validity-or-reset condition:

```tlv
\TLV
   |calc
      @1
         $reset = *reset;
         $valid = $reset ? 1'b0 : (>>1$valid + 1'b1);
         $valid_or_reset = $valid || $reset;

      ?$valid_or_reset
         @1
            $val1[31:0] = >>2$out;
            $val2[31:0] = $rand2[3:0];

            $sum[31:0]  = $val1 + $val2;
            $diff[31:0] = $val1 - $val2;
            $prod[31:0] = $val1 * $val2;
            $quot[31:0] = $val1 / $val2;
         @2
            $out[31:0] = $reset              ? 32'b0 :
                         ($op[1:0] == 2'b00) ? $sum  :
                         ($op[1:0] == 2'b01) ? $diff :
                         ($op[1:0] == 2'b10) ? $prod :
                                               $quot;
```

Check the waveform to verify that calculation activity is scoped to the valid-or-reset condition.

<img width="1920" height="1080" alt="14_Two_Cycle_Calculator_Validity_Lab" src="https://github.com/user-attachments/assets/118b8d5e-1777-40b8-8fd4-ed09e2e98b67" />


## Lab 12 — Calculator with single-value memory (`mem` and `recall`)

Extend the operation input to three bits.

| `op[2:0]` | Operation |
|---|---|
| `000` | Add |
| `001` | Subtract |
| `010` | Multiply |
| `011` | Divide |
| `100` | Recall stored value |
| `101` | Store value (`mem`) |

```tlv
\TLV
   |calc
      @1
         $reset = *reset;
         $valid = $reset ? 1'b0 : (>>1$valid + 1'b1);
         $valid_or_reset = $valid || $reset;
      ?$valid_or_reset
         @1
            $val1[31:0] = >>2$out;
            $val2[31:0] = $rand2[3:0];

            $sum[31:0]  = $val1 + $val2;
            $diff[31:0] = $val1 - $val2;
            $prod[31:0] = $val1 * $val2;
            $quot[31:0] = $val1 / $val2;
         @2
            $mem[31:0] = $reset              ? 32'b0 :
                         ($op[2:0] == 3'b101) ? $val1 :
                                                >>2$mem;

            $out[31:0] = $reset              ? 32'b0 :
                         ($op[2:0] == 3'b000) ? $sum :
                         ($op[2:0] == 3'b001) ? $diff :
                         ($op[2:0] == 3'b010) ? $prod :
                         ($op[2:0] == 3'b011) ? $quot :
                         ($op[2:0] == 3'b100) ? >>2$mem :
                                                >>2$out;
```

The memory holds its previous value unless the `mem` operation writes a new value. The `recall` operation selects the stored value for the output.

---

# 11. Bonus: Behavioral Hierarchy and Arrays

## 11.1 Behavioral hierarchy

Behavioral hierarchy allows a design to be described using repeated indexed scopes. This is useful for structures such as grids and arrays of similar logic.

The workshop introduces:

- `/` for hierarchical scopes.
- Indexed scopes such as `/coord[1:0]`.
- `#` to refer to the current hierarchy index.
- Lexical re-entrance to reference signals across scopes.

### Pythagorean hierarchy example

```tlv
|calc
   /coord[1:0]
      @1
         $sq[9:0] = $value[3:0] ** 2;
   @2
      $cc_sq[10:0] = /coord[0]$sq + /coord[1]$sq;
   @3
      $cc[4:0] = sqrt($cc_sq);
```

The two coordinate instances compute their squares, which are then added and passed to the square-root operation.

The workshop also demonstrates the hierarchy tutorial and lexical re-entrance patterns for grid-like structures.

## 11.2 Arrays — 1-read, 1-write pattern

The workshop builds a memory-like structure using indexed `/entry` scopes. Each entry contains a value and write condition.

```tlv
|pipe
   @1
      // Write
      /entry[63:0]
         $wr = |pipe$wr_en && (#entry == |pipe$wr_index);
         $value[31:0] =
              |pipe$reset ? 32'b0 :
              $wr         ? |pipe$wr_data :
                            $RETAIN;
   @2
      // Read
      ?$rd_en
         $rd_data[31:0] = /entry[$rd_index]$value;
```

- `wr_en` enables writing.
- `wr_index` selects the entry.
- `wr_data` is the data to write.
- `rd_en` enables reading.
- `rd_index` selects the entry to read.
- `$RETAIN` holds the previous value (the workshop equates this with `>>1$value`).

## Lab 13 — Hierarchy tutorial

1. Open Makerchip in a new window.
2. Open **Tutorials → Hierarchy Tutorial**.
3. Study how coordinate scopes are indexed.
4. Follow how values are combined across hierarchy instances.
5. Inspect the generated diagram and waveform.

## Lab 14 — Calculator with 8-entry memory

Replace the single stored value with an eight-entry memory. The three low bits of `$val1` provide the read/write address.

Concept:

- `mem` (`op == 3'b101`) enables writing.
- `recall` (`op == 3'b100`) enables reading.
- `$val1[2:0]` selects the entry.
- The selected memory value is routed to `$mem` and then to the output.

```tlv
\TLV
   |calc
      @1
         $reset = *reset;
         $valid = $reset ? 1'b0 : (>>1$valid + 1'b1);
         $valid_or_reset = $valid || $reset;
      ?$valid_or_reset
         @1
            $val1[31:0] = >>2$out;
            $val2[31:0] = $rand2[3:0];

            $sum[31:0]  = $val1 + $val2;
            $diff[31:0] = $val1 - $val2;
            $prod[31:0] = $val1 * $val2;
            $quot[31:0] = $val1 / $val2;
         @2
            $wr_en = ($op[2:0] == 3'b101) && !$reset;
            $rd_en = ($op[2:0] == 3'b100) && !$reset;
            $addr[2:0] = $val1[2:0];

            /entry[7:0]
               $wr = |calc$wr_en && (#entry == |calc$addr);
               $value[31:0] = |calc$reset ? 32'b0 :
                              $wr         ? |calc$val2 :
                                            $RETAIN;
            ?$rd_en
               $mem[31:0] = /entry[$addr]>>1$value;

            $out[31:0] = $reset               ? 32'b0 :
                         ($op[2:0] == 3'b000) ? $sum :
                         ($op[2:0] == 3'b001) ? $diff :
                         ($op[2:0] == 3'b010) ? $prod :
                         ($op[2:0] == 3'b011) ? $quot :
                         ($op[2:0] == 3'b100) ? $mem :
                                                >>2$out;
```

**Note:** This is the workshop-style structure. Check the exact hierarchy and signal references in Makerchip's LOG and WAVEFORM panes when reproducing it. The write data in this example is `$val2`, as shown in the supplied workshop notes.

<img width="1917" height="916" alt="15_Makerchip_Integrated_Validity_Example" src="https://github.com/user-attachments/assets/ba57c64a-35ec-4f37-a8d3-8d73bfdddfcb" />


---

# 12. Complete Day 3 Workflow

```mermaid
flowchart TD
    A["Open Makerchip IDE"] --> B["Explore panes and tutorial"]
    B --> C["Build gates and combinational logic"]
    C --> D["Build vectors, MUX and calculator"]
    D --> E["Add clock, reset and sequential state"]
    E --> F["Build counter and sequential calculator"]
    F --> G["Create pipeline stages"]
    G --> H["Experiment with retiming"]
    H --> I["Add validity and clock gating concepts"]
    I --> J["Build memory and hierarchy examples"]
    J --> K["Check LOG, DIAGRAM and WAVEFORM"]
    K --> L["Save project and export/copy code"]
```


# 13. Troubleshooting and Important Checks

| Problem | What to check |
|---|---|
| Syntax error | Check indentation, punctuation, parentheses, and TL-Verilog scope structure |
| Unexpected width | Explicitly declare vector ranges, especially for unassigned inputs |
| Random input values | Makerchip may be applying random stimulus to unassigned inputs |
| Warning for unassigned input | Expected in some workshop exercises; confirm that the input is intentionally unassigned |
| Wrong MUX output | Check select encoding and priority order |
| Counter does not reset | Check reset polarity and the reset expression |
| Sequential value appears delayed | Check the `>>1` or `>>2` reference and pipeline alignment |
| Pipeline output is not aligned | Check stage markers and retiming of related signals |
| Invalid data appears | Check the validity condition and scope placement |
| Division behaves unexpectedly | Check that the divisor is not zero |
| Memory value is not retained | Check `$RETAIN`, write enable, address comparison, and read enable |
| Diagram or waveform is empty | Compile the design and check LOG for errors |

### Important technical reminders

1. `~` is bitwise NOT; `!` is logical NOT.
2. `&` and `|` are bitwise operations; `&&` and `||` are logical operations.
3. A 5-bit result is used for adding two 4-bit values when the carry-out must be retained.
4. `>>1$signal` refers to the value one cycle earlier; it is not a shift-right arithmetic operation.
5. `@1`, `@2`, and `@3` identify pipeline stages.
6. A pipeline's latency and throughput are different concepts.
7. A validity condition identifies meaningful transactions; it is not simply a replacement name for reset.
8. Check generated behavior in the waveform rather than assuming the code is correct.

---

# 14. Key Takeaways

1. Combinational logic depends on present inputs and does not store state.
2. Sequential logic stores state and is commonly controlled by a clock.
3. A full adder generates both sum and carry.
4. A ripple-carry adder connects full-adder stages.
5. A MUX selects one input according to its select condition.
6. TL-Verilog uses `$`-prefixed signals and timing-abstract pipeline constructs.
7. `>>N` references a signal from N cycles earlier.
8. Pipeline stages divide a long computation into smaller timing stages.
9. Retiming moves logic between stages while preserving intended behavior when signals are aligned correctly.
10. Validity scopes identify cycles containing meaningful data.
11. Clock gating can reduce unnecessary clock activity.
12. Behavioral hierarchy and arrays help describe repeated structures.
---

## Workshop references

- [RISC-V MYTH Workshop — official workshop repository](https://github.com/stevehoover/RISC-V_MYTH_Workshop)
- [Makerchip IDE](https://makerchip.com)

The supplied workshop PDF is the primary reference for the Day 3 topics and labs. The screenshots in the `images/` folder are the user's Makerchip/workshop screenshots included as supporting evidence.

---

<p align="center">
  <b>RV Day 3 — From logic gates to sequential, pipelined and validity-aware hardware using TL-Verilog.</b>
</p>
