# RV Day 2 — Introduction to ABI and Basic Verification Flow



---

## Contents

1. [Day 2 Overview](#day-2-overview)
2. [Module 1 — Application Binary Interface](#module-1--application-binary-interface-rv-d2sk1)
3. [Module 2 — ABI Function-Call Lab](#module-2--abi-function-call-lab-rv-d2sk2)
4. [Module 3 — Basic RTL Verification](#module-3--basic-rtl-verification-rv-d2sk3)
5. [Complete Workflow and Command Reference](#complete-workflow-and-command-reference)
6. [Troubleshooting](#troubleshooting)
7. [Key Takeaways](#key-takeaways)
8. [Practice Questions](#practice-questions)

---

# Day 2 Overview

Day 2 explains how compiled software communicates with a RISC-V processor using the **Application Binary Interface (ABI)**. The practical work first links a C program with a hand-written RISC-V assembly function, then moves from instruction-set simulation with Spike to RTL simulation using a Verilog RISC-V CPU and Icarus Verilog.

| Module | Topic | Main work |
|---|---|---|
| `RV-D2SK1` | Application Binary Interface | Registers, memory layout, endianness, load/store instructions |
| `RV-D2SK2` | ABI function calls | C caller invokes an assembly function |
| `RV-D2SK3` | Basic verification flow | Build firmware and simulate a RISC-V RTL core |

## Learning Objectives

- Explain the difference between an ISA and an ABI.
- Identify RISC-V integer registers and their ABI names.
- Explain RV64 word/doubleword sizes and little-endian memory.
- Understand `ld`, `add`, `addi`, `sd`, and `ret`.
- Explain caller-saved and callee-saved registers.
- Link C code with a RISC-V assembly function.
- Inspect an ELF executable using `objdump`.
- Generate a firmware memory image and run an RTL simulation.

---

# Mod 1 — Application Binary Interface (RV-D2SK1)

## 1. What is an ABI?

**ABI** means **Application Binary Interface**. It is the low-level contract that allows compiled programs, libraries, and the operating-system/runtime environment to work together on a particular architecture.

An ABI specifies conventions such as:

- How function arguments are passed.
- Where function return values are placed.
- Which registers a function must preserve.
- How the stack is used and aligned.
- How data types are represented in registers and memory.
- Binary-level conventions used by separately compiled code.

The **ISA (Instruction Set Architecture)** defines the instructions and architectural resources visible to software. The **ABI** defines how software uses those resources when communicating across function and binary boundaries.

### ABI in the software-to-hardware stack

```mermaid
flowchart TB
    A["Application program<br/>C / C++"] --> B["Libraries and runtime"]
    B --> C["ABI<br/>Calling convention, data layout, stack rules"]
    C --> D["ISA<br/>Instructions and architectural registers"]
    D --> E["Processor implementation<br/>RTL / microarchitecture"]
    E --> F["Digital hardware"]
```
![ABI Software Stack]<img width="1920" height="1080" alt="01_ABI_Software_Stack" src="https://github.com/user-attachments/assets/0002e681-0e78-4b54-ba23-fc623a3bf7e0" />

### ISA vs ABI

| ISA | ABI |
|---|---|
| Defines machine instructions such as `add`, `ld`, and `sd` | Defines conventions for using registers, stack, and memory |
| Defines architectural registers | Assigns conventional roles and names to registers |
| Defines instruction behavior | Defines function-call and binary compatibility rules |
| Example: RV64I | Example: RISC-V LP64 calling convention |

### LP64 data model

In the LP64 data model:

| C data type | Typical width |
|---|---:|
| `int` | 32 bits |
| `long` | 64 bits |
| Pointer | 64 bits |

The exact widths are determined by the platform ABI and toolchain.

## 2. RV64 Memory and Data Widths

For the RV64 environment in this module:

| Term | Size | Bytes |
|---|---:|---:|
| Byte | 8 bits | 1 |
| Halfword | 16 bits | 2 |
| Word | 32 bits | 4 |
| Doubleword (dword) | 64 bits | 8 |

RISC-V memory is **byte-addressable**: each byte has its own address. Consecutive 64-bit doublewords therefore occupy addresses eight bytes apart when stored consecutively.

```text
Doubleword 0 -> 0x00
Doubleword 1 -> 0x08
Doubleword 2 -> 0x10
Doubleword 3 -> 0x18
```

## 3. Little-Endian Byte Order

RISC-V systems commonly use little-endian memory ordering. The **least significant byte (LSB)** is stored at the lowest memory address.

Consider the 64-bit value:

```text
0x1122334455667788
```

Stored starting at address `0x1000`:

| Address | Byte |
|---|---|
| `0x1000` | `0x88` |
| `0x1001` | `0x77` |
| `0x1002` | `0x66` |
| `0x1003` | `0x55` |
| `0x1004` | `0x44` |
| `0x1005` | `0x33` |
| `0x1006` | `0x22` |
| `0x1007` | `0x11` |

```text
Lowest address                                  Highest address
     |                                                   |
     v                                                   v
+------+------+------+------+------+------+------+------+
|  88  |  77  |  66  |  55  |  44  |  33  |  22  |  11  |
+------+------+------+------+------+------+------+------+
 0x1000 0x1001 0x1002 0x1003 0x1004 0x1005 0x1006 0x1007
```

The byte order in memory is little-endian; the bits within each byte are not reversed.
![ABI Register Memory Example]<img width="1920" height="1080" alt="07_ABI_Register_Memory_Example" src="https://github.com/user-attachments/assets/fe426ced-5007-4f49-80da-8453a4c7a877" />

## 4. Load, Add, and Store Instructions

RISC-V is a **load-store architecture**. Arithmetic instructions operate on register values. Data must be loaded from memory before arithmetic and stored back when required.

### Load doubleword — `ld`

```asm
ld rd, offset(rs1)
```

Loads 64 bits from the effective address `rs1 + offset` into `rd`.

### Add — `add`

```asm
add rd, rs1, rs2
```

Adds the values in `rs1` and `rs2`, then writes the result to `rd`.

### Add immediate — `addi`

```asm
addi rd, rs1, immediate
```

Adds a sign-extended immediate value to `rs1` and writes the result to `rd`.

### Store doubleword — `sd`

```asm
sd rs2, offset(rs1)
```

Stores 64 bits from `rs2` to the effective address `rs1 + offset`.

### Example load–operate–store sequence

```asm
ld   t0, 0(s0)       # Load first doubleword
ld   t1, 8(s0)       # Load next doubleword
add  t2, t0, t1      # Add the register values
sd   t2, 16(s0)      # Store the result
```

```mermaid
flowchart LR
    A["Memory"] -->|"ld"| B["Register"]
    B --> C["ALU operation<br/>add / addi"]
    C --> D["Result register"]
    D -->|"sd"| E["Memory"]
```
![RISC-V Load Store Formats]<img width="1920" height="1080" alt="09_RISC_V_Load_Store_Instruction_Formats" src="https://github.com/user-attachments/assets/af794fb8-f532-400b-b931-f410ec7f3f79" />

## 5. All 32 Integer Registers and ABI Names
![ABI Registers and Byte Addressing]<img width="1920" height="1080" alt="03_ABI_Registers_and_Byte_Addressing" src="https://github.com/user-attachments/assets/9d00cfe6-2981-48b9-ad25-e1932f769c65" />

| Register | ABI name | Conventional role | Preservation |
|---|---|---|---|
| `x0` | `zero` | Constant zero; writes are discarded | Constant |
| `x1` | `ra` | Return address | Caller-saved |
| `x2` | `sp` | Stack pointer | Callee-preserved |
| `x3` | `gp` | Global pointer | Unallocatable by convention |
| `x4` | `tp` | Thread pointer | Unallocatable by convention |
| `x5` | `t0` | Temporary | Caller-saved |
| `x6` | `t1` | Temporary | Caller-saved |
| `x7` | `t2` | Temporary | Caller-saved |
| `x8` | `s0` / `fp` | Saved register 0 / frame pointer | Callee-saved |
| `x9` | `s1` | Saved register 1 | Callee-saved |
| `x10` | `a0` | Argument 0 / return value | Caller-saved |
| `x11` | `a1` | Argument 1 / return value | Caller-saved |
| `x12` | `a2` | Argument 2 | Caller-saved |
| `x13` | `a3` | Argument 3 | Caller-saved |
| `x14` | `a4` | Argument 4 | Caller-saved |
| `x15` | `a5` | Argument 5 | Caller-saved |
| `x16` | `a6` | Argument 6 | Caller-saved |
| `x17` | `a7` | Argument 7 | Caller-saved |
| `x18` | `s2` | Saved register 2 | Callee-saved |
| `x19` | `s3` | Saved register 3 | Callee-saved |
| `x20` | `s4` | Saved register 4 | Callee-saved |
| `x21` | `s5` | Saved register 5 | Callee-saved |
| `x22` | `s6` | Saved register 6 | Callee-saved |
| `x23` | `s7` | Saved register 7 | Callee-saved |
| `x24` | `s8` | Saved register 8 | Callee-saved |
| `x25` | `s9` | Saved register 9 | Callee-saved |
| `x26` | `s10` | Saved register 10 | Callee-saved |
| `x27` | `s11` | Saved register 11 | Callee-saved |
| `x28` | `t3` | Temporary | Caller-saved |
| `x29` | `t4` | Temporary | Caller-saved |
| `x30` | `t5` | Temporary | Caller-saved |
| `x31` | `t6` | Temporary | Caller-saved |

Register groups:

```text
x0       zero       Constant zero
x1       ra         Return address
x2       sp         Stack pointer
x3-x4    gp, tp     Global / thread pointer
x5-x7    t0-t2      Temporaries
x8-x9    s0-s1      Saved registers
x10-x17  a0-a7      Function arguments / return values
x18-x27  s2-s11     Saved registers
x28-x31  t3-t6      Temporaries
```

## 6. Calling Convention Summary

| Purpose | Registers |
|---|---|
| Function arguments | `a0`–`a7` |
| Integer return values | `a0`, and when needed `a1` |
| Return address | `ra` |
| Stack pointer | `sp` |
| Callee-saved registers | `s0`–`s11` |
| Caller-saved temporary registers | `t0`–`t6` |
| Caller-saved argument registers | `a0`–`a7` |
![Terminal Register Dump]<img width="1920" height="1080" alt="04_Terminal_Register_Dump" src="https://github.com/user-attachments/assets/092d4f0e-acae-4207-9ef5-51da2274f5a5" />

- **Caller-saved:** If the caller needs a value after a function call, it must preserve that value before making the call.
- **Callee-saved:** If the called function modifies a callee-saved register, it must restore it before returning.
- The standard RISC-V ABI requires the stack pointer to be 16-byte aligned at procedure entry.
![Load Doubleword Example]<img width="1920" height="1080" alt="10_Load_Doubleword_Instruction_Example" src="https://github.com/user-attachments/assets/6cd66016-4f87-4d5d-8efe-0d5b82ce565e" />

---

# Mod 2 — ABI Function-Call Lab (RV-D2SK2)

## 1. Lab Objective

This lab splits the program across two source files:

- `1to9_custom.c` — C caller containing `main()`.
- `load.S` — hand-written RISC-V assembly callee containing `load()`.

The program calculates:

\[
1 + 2 + 3 + \cdots + 9 = 45
\]

The C program passes two integer arguments in `a0` and `a1`. The assembly function returns its result in `a0`.

```mermaid
flowchart TD
    A["1to9_custom.c<br/>main()"] -->|"load(0, 10)"| B["ABI argument registers<br/>a0 = 0, a1 = 10"]
    B --> C["load.S<br/>Assembly function"]
    C -->|"Return value in a0"| D["C caller receives 45"]
    D --> E["printf() displays result"]
```
![C to Assembly Function Flowchart]<img width="1920" height="1080" alt="05_C_to_Assembly_Function_Flowchart" src="https://github.com/user-attachments/assets/113f82b4-53cc-497c-b869-adb7856a2fb1" />

## 2. C Caller — `1to9_custom.c`

```c
#include <stdio.h>

extern int load(int x, int y);

int main() {
    int result = 0;
    int count = 9;

    result = load(0x0, count + 1);

    printf("Sum of numbers from 1 to %d is %d\n",
           count, result);

    return 0;
}
```

### Explanation

1. `extern int load(int x, int y);` declares a function implemented in another source file.
2. `count` is initialized to `9`.
3. `load(0x0, count + 1)` calls the assembly function with arguments `0` and `10`.
4. The first argument is passed in `a0`; the second is passed in `a1`.
5. The integer return value is received from `a0`.
6. `printf()` displays the result.

| C argument | Value | ABI register |
|---|---:|---|
| `x` | `0` | `a0` (`x10`) |
| `y` | `10` | `a1` (`x11`) |
| Return value | `45` | `a0` (`x10`) |

## 3. Assembly Callee — `load.S`

```asm
.section .text
.global load
.type load, @function

load:
    add   a4, a0, zero    # Initialize sum accumulator to 0
    add   a2, a0, a1      # Set upper limit to 10
    add   a3, a0, zero    # Initialize loop counter to 0

loop:
    add   a4, a3, a4      # sum = sum + i
    addi  a3, a3, 1       # i = i + 1
    blt   a3, a2, loop    # Repeat while i < 10

    add   a0, a4, zero    # Place result in return register a0
    ret                   # Return to caller using ra
```

The assembly uses GNU assembler comment syntax (`#`). The registers `a2`, `a3`, and `a4` are caller-saved. This function does not modify a callee-saved `s` register or the stack pointer.

## 4. How the Assembly Function Works

Initial register values:

```text
a0 = 0       Initial value
a1 = 10      Upper limit

a4 = 0       Sum accumulator
a2 = 10      Loop limit
a3 = 0       Loop counter
```

The loop adds the current counter to the accumulator and then increments the counter.

| Iteration | Value added | Accumulator |
|---:|---:|---:|
| 1 | 0 | 0 |
| 2 | 1 | 1 |
| 3 | 2 | 3 |
| 4 | 3 | 6 |
| 5 | 4 | 10 |
| 6 | 5 | 15 |
| 7 | 6 | 21 |
| 8 | 7 | 28 |
| 9 | 8 | 36 |
| 10 | 9 | 45 |

When the counter reaches `10`, `a3 < a2` is false. The function copies the sum into `a0` and executes `ret`.

```mermaid
flowchart TD
    A([Function entry]) --> B["sum = 0<br/>limit = 10<br/>i = 0"]
    B --> C["sum = sum + i"]
    C --> D["i = i + 1"]
    D --> E{"i < 10?"}
    E -->|"Yes"| C
    E -->|"No"| F["a0 = sum"]
    F --> G["ret"]
    G --> H([Return 45])
```

## 5. Compile, Inspect, and Run

### Prerequisites

The lab requires the RISC-V GNU toolchain and Spike. Confirm that the commands are available:

```bash
riscv64-unknown-elf-gcc --version
riscv64-unknown-elf-objdump --version
spike --help
```

### Step 1 — Arrange the source files

```text
abi-function-lab/
├── 1to9_custom.c
└── load.S
```

### Step 2 — Compile for RV64I / LP64

```bash
riscv64-unknown-elf-gcc \
    -Ofast \
    -march=rv64i \
    -mabi=lp64 \
    -o 1to9_custom.elf \
    1to9_custom.c load.S
```

`-march=rv64i` selects the RV64I base ISA and `-mabi=lp64` selects the LP64 ABI. This is a 64-bit build.

**Runtime note:** The C program uses `printf()`, so the compiler environment must provide a compatible C library and startup/runtime support. If the workshop toolchain is configured differently, follow its provided build setup.

### Step 3 — Inspect disassembly

```bash
riscv64-unknown-elf-objdump -d 1to9_custom.elf | less
```
![RISC-V Terminal Disassembly]<img width="1920" height="1080" alt="02_RISC_V_Terminal_Assembly_Disassembly" src="https://github.com/user-attachments/assets/ddff4a33-ad20-4628-84ae-5a17298e9838" />

Useful `less` keys:

| Key | Action |
|---|---|
| `/main` | Search for `main` |
| `/load` | Search for `load` |
| `n` | Find next match |
| `q` | Quit |

Other useful inspection commands:

```bash
riscv64-unknown-elf-nm 1to9_custom.elf
riscv64-unknown-elf-readelf -h 1to9_custom.elf
```
![Assembly Load Function]<img width="1821" height="911" alt="11_Assembly_Load_Function_Code" src="https://github.com/user-attachments/assets/480341cb-db0b-4b95-a947-0446660768c3" />

### Step 4 — Run with Spike

For an executable compatible with the installed Spike proxy-kernel environment:

```bash
spike pk 1to9_custom.elf
```

Expected application output:

```text
Sum of numbers from 1 to 9 is 45
```

**Important:** `spike pk` requires a compatible proxy-kernel setup and executable. A freestanding ELF or an ELF without the expected runtime support may not run with `pk`. Use the workshop's specified runtime if it differs.

### Step 5 — Verify

Confirm that:

- `main` calls `load`.
- The caller passes arguments in `a0` and `a1`.
- The assembly function returns the result in `a0`.
- The displayed sum is `45`.

---

# Mod 3 — Basic RTL Verification (RV-D2SK3)

## 1. Software Simulation vs RTL Simulation

The Spike exercise runs a software-visible RISC-V instruction-set model. The RTL exercise uses a Verilog description of a RISC-V CPU.

| Spike software simulation | RTL simulation |
|---|---|
| Models execution at the instruction-set level | Simulates the Verilog hardware description |
| Runs an executable program | Runs RTL plus a testbench |
| Useful for software and ISA-level behavior | Useful for RTL behavior and hardware interfaces |
| Example: `spike` | Examples: `iverilog`, `vvp`, `gtkwave` |

The RTL exercise uses a RISC-V core such as **PicoRV32** and a Verilog testbench. Memory layout, firmware loading, and output handling depend on the supplied testbench and core integration.

## 2. Simulation Architecture

```mermaid
flowchart TD
    A["C source + Assembly source"] --> B["RISC-V cross compiler"]
    B --> C["Firmware ELF"]
    C --> D["objcopy"]
    D --> E["firmware.hex"]
    E --> H["Testbench loads firmware"]
    F["picorv32.v"] --> G["Icarus Verilog"]
    I["testbench.v"] --> G
    G --> J["Simulation executable"]
    J --> H
    H --> K["Clock and reset"]
    K --> L["CPU fetch / decode / execute"]
    L --> M["Testbench observes output"]
    M --> N["Terminal result / VCD waveform"]
```
![CPU Memory Display Architecture]<img width="1920" height="1080" alt="06_RISC_V_CPU_Memory_Display_Architecture" src="https://github.com/user-attachments/assets/a3921eea-9598-4e41-8924-26981d733800" />

| Component | Purpose |
|---|---|
| C source | Application program |
| Assembly source | Function and/or startup code |
| Cross compiler | Generates target RISC-V machine code |
| `firmware.hex` | Firmware memory image in a format expected by the testbench |
| `picorv32.v` | RISC-V CPU RTL |
| `testbench.v` | Provides clock/reset, memory model, firmware loading, and output observation |
| Icarus Verilog | Compiles the Verilog design and testbench |
| `vvp` | Runs the compiled simulation |
| GTKWave | Displays waveform data when a VCD file is generated |

## 3. Build the RV32I Firmware

> **Architecture distinction:** Module 2 uses an RV64 example (`rv64i` / `lp64`). PicoRV32 is an RV32 core, so this RTL lab must use a compatible 32-bit target (`rv32i` / `ilp32`). Do not use the RV64 executable as firmware for an RV32 core.

### Step 1 — Navigate to the RTL lab directory

Use the path supplied by the workshop. Example:

```bash
cd ~/riscv_workshop/rv32i
ls
```

A typical directory may contain:

```text
rv32i/
├── testbench.v
├── picorv32.v
├── start.S
├── 1to9_custom.c
└── load.S
```

Actual names and directory layout may differ.

### Step 2 — Compile for RV32I / ILP32

```bash
riscv64-unknown-elf-gcc \
    -march=rv32i \
    -mabi=ilp32 \
    -ffreestanding \
    -nostdlib \
    -o firmware.elf \
    start.S 1to9_custom.c load.S
```

| Flag | Meaning |
|---|---|
| `-march=rv32i` | Generate code for the RV32I base integer ISA |
| `-mabi=ilp32` | Use the 32-bit integer/pointer ABI |
| `-ffreestanding` | Do not assume a hosted C runtime |
| `-nostdlib` | Do not automatically link standard startup files and libraries |
| `-o firmware.elf` | Name the output ELF file |

**Build integration note:** With `-nostdlib`, the project must provide suitable startup code, linker configuration, and any required low-level functions. A normal hosted `main()` that calls `printf()` will not work automatically without a compatible runtime or testbench-specific output implementation. The startup code, linker script, C program, and testbench must agree on the entry point and output mechanism.

### Step 3 — Convert ELF into a Verilog-format memory image

```bash
riscv64-unknown-elf-objcopy \
    -O verilog \
    firmware.elf \
    firmware.hex
```

Inspect the generated files:

```bash
ls -lh firmware.elf firmware.hex
head firmware.hex
```

The `verilog` output format is an objcopy-supported memory-image format. Confirm that the testbench's memory-loading code expects this format. Some testbenches instead expect a plain hexadecimal word file or a different initialization format.

## 4. Compile and Run the RTL Simulation

### Step 1 — Compile RTL and testbench

```bash
iverilog -o sim.out testbench.v picorv32.v
```

If the design uses additional Verilog source files, include all required files. The top-level module and include paths must match the supplied project.

### Step 2 — Run the simulation

```bash
vvp sim.out
```

Alternatively, where executable permissions and the environment allow:

```bash
./sim.out
```

The testbench should:

1. Initialize the simulation.
2. Load `firmware.hex` into simulated memory using its memory-loading logic.
3. Apply reset to the CPU.
4. Release reset and provide clock cycles.
5. Allow the CPU to fetch and execute firmware instructions.
6. Detect program output using the mechanism implemented by the testbench.
7. Print the result or report completion.

Expected logical result:

```text
Sum of numbers from 1 to 9 is 45
```

The exact terminal text depends on the supplied testbench. Some testbenches print a message after detecting a memory-mapped write; others use a dedicated simulation interface. The testbench must implement the output behavior for the expected text to appear.

## 5. Waveform Inspection with GTKWave

If the testbench includes `$dumpfile` and `$dumpvars`, it can generate a VCD waveform.

Example statements inside the testbench:

```verilog
initial begin
    $dumpfile("testbench.vcd");
    $dumpvars(0, testbench);
end
```

Run the simulation and open the waveform:

```bash
vvp sim.out
gtkwave testbench.vcd
```

Signals to inspect, when present in the supplied design:

| Signal | What to observe |
|---|---|
| `clk` | Repeating clock transitions |
| `resetn` | Active-low reset behavior, if used |
| `mem_addr` | Address requested by the CPU |
| `mem_rdata` | Data returned by the memory model |
| Memory write enable | Whether the CPU is writing to memory |
| Memory write address/data | Address and data for a write transaction |
| CPU state / PC | Instruction progress, if exposed by the RTL |

### Waveform verification checklist

- Reset is asserted and then released correctly.
- The CPU begins fetching instructions after reset.
- Instruction memory responds to fetch requests.
- The program progresses through execution and memory accesses.
- The testbench detects the expected output transaction.
- The simulation reaches its completion condition.

---

# Complete Workflow and Command Reference

```mermaid
flowchart TD
    A["RV-D2SK1<br/>Study ABI"] --> B["ISA vs ABI"]
    B --> C["Registers and calling convention"]
    C --> D["Memory, endianness, ld/add/sd"]
    D --> E["RV-D2SK2<br/>Write C caller"]
    E --> F["Write assembly callee"]
    F --> G["Compile RV64 ELF"]
    G --> H["Inspect with objdump"]
    H --> I["Run compatible executable with Spike"]
    I --> J["RV-D2SK3<br/>Build RV32I firmware"]
    J --> K["Generate firmware.hex"]
    K --> L["Compile RTL + testbench"]
    L --> M["Run with vvp"]
    M --> N["Inspect VCD with GTKWave"]
```

## RV64 ABI function-call lab

```bash
# Compile C and assembly for RV64I / LP64
riscv64-unknown-elf-gcc -Ofast -march=rv64i -mabi=lp64 \
    -o 1to9_custom.elf 1to9_custom.c load.S

# Disassemble
riscv64-unknown-elf-objdump -d 1to9_custom.elf | less

# Inspect symbols
riscv64-unknown-elf-nm 1to9_custom.elf

# Run only when built for a compatible Spike + proxy-kernel environment
spike pk 1to9_custom.elf
```

## RV32I RTL verification lab

```bash
# Compile firmware for RV32I / ILP32
riscv64-unknown-elf-gcc -march=rv32i -mabi=ilp32 \
    -ffreestanding -nostdlib \
    -o firmware.elf start.S 1to9_custom.c load.S

# Convert ELF to Verilog-format memory image
riscv64-unknown-elf-objcopy -O verilog firmware.elf firmware.hex

# Compile RTL and testbench
iverilog -o sim.out testbench.v picorv32.v

# Run simulation
vvp sim.out

# Open waveform if the testbench generated it
gtkwave testbench.vcd
```

---

# Troubleshooting

| Problem | Possible reason | What to check |
|---|---|---|
| `riscv64-unknown-elf-gcc: command not found` | Toolchain missing or not in `PATH` | Check installation and `PATH`; follow workshop setup |
| Unsupported `-march` or `-mabi` | Toolchain lacks requested target support | Check compiler configuration and multilib support |
| Undefined reference to `load` | Assembly source not linked or symbol name incorrect | Include `load.S`; check `.global load` |
| Undefined reference to `printf` | Freestanding build has no C library | Use workshop runtime or testbench-specific output |
| Spike cannot load ELF | ELF ABI/runtime does not match proxy-kernel environment | Check architecture, ABI, and executable type |
| RTL does not execute firmware | Firmware format, memory initialization, or reset mismatch | Check memory-loading code and memory model |
| `iverilog` reports unknown module | Required RTL source missing | Include dependent Verilog files |
| No output appears | Output transaction or testbench detection is not configured | Inspect memory-mapped output and write-monitor logic |
| VCD file is missing | Dump statements absent or simulation did not reach them | Check `$dumpfile`, `$dumpvars`, and simulation run |
| GTKWave cannot open VCD | Wrong filename or VCD not generated | Check current directory and file name |

### Useful diagnostic commands

```bash
which riscv64-unknown-elf-gcc
which riscv64-unknown-elf-objdump
which riscv64-unknown-elf-objcopy
which spike
which iverilog
which vvp
which gtkwave

riscv64-unknown-elf-readelf -h firmware.elf
riscv64-unknown-elf-readelf -S firmware.elf
riscv64-unknown-elf-objdump -d firmware.elf
```

---

# Key Takeaways

1. **ABI is the software contract:** it defines how separately compiled code communicates through registers, stack, and memory.
2. **ISA and ABI are different:** the ISA defines instructions; the ABI defines software conventions for using the architecture.
3. **RISC-V has 32 integer registers:** names such as `a0`, `a1`, `sp`, `ra`, and `s0` describe their conventional roles.
4. **An RV64 doubleword is 64 bits:** it contains eight bytes.
5. **Memory is byte-addressable:** consecutive doublewords are eight bytes apart when placed consecutively.
6. **Little-endian stores the LSB at the lowest address.**
7. **RISC-V is load-store:** arithmetic uses registers; `ld` loads and `sd` stores memory values.
8. **Function arguments use `a0`–`a7`:** integer return values use `a0` and, if required, `a1`.
9. **C and assembly can work together:** the ABI lets a C caller invoke an assembly function.
10. **RV64 and RV32 builds are not interchangeable:** the Spike example uses RV64 settings; the PicoRV32 RTL lab uses RV32I settings.
11. **RTL verification checks hardware behavior:** Icarus Verilog runs RTL and the testbench; GTKWave helps inspect signal activity.

---


### Expected logical lab result

```text
Sum of numbers from 1 to 9 is 45
```

---



<p align="center">
  <b>RV Day 2 — Understand the ABI, connect C with assembly, and verify RISC-V RTL.</b>
</p>
