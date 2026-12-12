# RV Day 1 – Introduction to RISC-V ISA and GNU Compiler Toolchain

**Program:** VSDIAT – RISC-V  
**Day:** RV Day 1  
**Topics:** RISC-V fundamentals, GNU toolchain, Spike simulation, and 64-bit integer representation.

---

## 1. Day 1 learning objectives

By completing this day, you should be able to:

- Explain what an Instruction Set Architecture (ISA) is.
- Describe why RISC-V is an open and modular ISA.
- Identify the purpose of base instructions and standard extensions.
- Understand the roles of the compiler, linker, disassembler, and Spike simulator.
- Compile and execute a C program using native GCC and the RISC-V GNU toolchain.
- Inspect RISC-V assembly and machine instructions using `objdump`.
- Explain 64-bit signed and unsigned integer representation.
- Test integer limits using C programs.


---

# Module 1 – RISC-V Basic Keywords (`RV-D1SK1`)

## 2. What is an ISA?

**Instruction Set Architecture (ISA)** is the abstract interface between software and hardware. It defines the instructions that a processor understands and the programmer-visible resources available to software.

An ISA specifies items such as:

- Supported data types and operand sizes.
- General-purpose and special-purpose registers.
- Instruction formats and operations.
- Memory addressing and load/store behavior.
- Control-flow instructions such as branches and jumps.
- Exception and privilege behavior.

An ISA describes *what* the processor must do. The microarchitecture describes *how* a particular processor implementation does it.

## 3. What is RISC-V?

RISC-V is an open, modular Instruction Set Architecture based on Reduced Instruction Set Computer (RISC) principles.

- **Open specification:** The ISA specification can be implemented without paying an ISA license fee.
- **Modular design:** A small base ISA can be combined with standard extensions.
- **Scalable:** Implementations can be designed for small embedded systems or more capable processors.
- **Multiple implementations:** Different processor designs can implement the same ISA.

RISC-V is an ISA specification; it is not one particular processor chip.

## 4. Base ISA and extensions

The name `RV64IMAFD` describes a 64-bit RISC-V architecture with the listed base and extensions.

| Letter | Meaning | Purpose |
|---|---|---|
| `RV64I` | 64-bit base integer ISA | Integer operations, control flow, loads and stores |
| `M` | Multiply / Divide | Integer multiplication and division instructions |
| `A` | Atomic | Atomic memory operations used in synchronization |
| `F` | Single-precision floating point | 32-bit floating-point operations |
| `D` | Double-precision floating point | 64-bit floating-point operations |
| `C` | Compressed instructions | 16-bit instruction encodings to reduce code size |

**RV64I basics**

- `RV` identifies the RISC-V ISA.
- `64` indicates the XLEN (integer register width) is 64 bits.
- `I` identifies the base integer instruction set.
- RV64I has 32 integer registers, `x0` through `x31`, each 64 bits wide.
- `x0` is hardwired to zero.

**Common profile:** `RV64GC` is a common shorthand for RV64G plus the compressed (`C`) extension. `G` is shorthand for a standard general-purpose extension combination, including integer multiply/divide, atomics, and floating-point support.

## 5. ISA versus microarchitecture

| ISA | Microarchitecture |
|---|---|
| Software-visible contract | Internal hardware organization |
| Defines instructions and registers | Defines pipelines, execution units, caches, and control |
| Describes what instructions do | Describes how instructions are implemented |
| Different CPUs can implement the same ISA | Implementations can differ while remaining ISA-compatible |

## 6. Software layers: application, system software, and hardware

- **Application software:** Programs such as editors, browsers, and user applications.
- **System software:** Operating system and low-level runtime services. It handles I/O, memory management, and system functions.
- **Compiler and assembler:** Translate source code into instructions understood by the target ISA.
- **Hardware:** Executes the encoded instructions.

A C program does not directly become a physical circuit. It is translated into machine instructions for a processor that implements the target ISA.

## 7. From C code to hardware

A simplified software-to-hardware path is:

```text
C source code
     |
     v
Compiler (GNU GCC)
     |
     v
Assembly / object code
     |
     v
Assembler and linker
     |
     v
Executable RISC-V binary
     |
     v
RISC-V processor or ISA simulator
```

For an ASIC implementation, a separate hardware-design flow starts from RTL:

```text
RTL description
     |
     v
Logic synthesis
     |
     v
Gate-level netlist
     |
     v
Physical design
     |
     v
Fabricated hardware
```

The compiler toolchain path and the RTL-to-GDSII implementation path are related to computing systems, but they are not the same flow.

---

# Module 2 – GNU Compiler Toolchain Lab (`RV-D1SK2`)

## 9. Toolchain components

| Tool | Purpose |
|---|---|
| `gcc` | Native compiler for the host machine |
| `riscv64-unknown-elf-gcc` | Cross-compiler that generates RISC-V ELF programs |
| Assembler | Converts assembly instructions into machine-code object files |
| Linker | Combines object files and libraries and resolves symbols and addresses |
| `riscv64-unknown-elf-objdump` | Displays disassembly and machine-code information |
| `spike` | RISC-V ISA simulator |
| `pk` | Proxy kernel commonly used to run compatible RISC-V ELF programs in Spike |

The cross-compiler runs on the host computer but generates code for the RISC-V target.

## 10. Lab A – Sum of integers from 1 to N

### C source: `sum1ton.c`

```c
#include <stdio.h>

int main(void) {
    int i;
    int sum = 0;
    int n = 100;

    for (i = 1; i <= n; i++) {
        sum += i;
    }

    printf("Sum of numbers from 1 to %d is %d\n", n, sum);
    return 0;
}
```

Expected output:

```text
Sum of numbers from 1 to 100 is 5050
```

### Step 1 – Compile and run using native GCC

```bash
gcc sum1ton.c -o sum1ton_native
./sum1ton_native
```

This checks the C program on the host system before cross-compilation.

### Step 2 – Cross-compile for RV64

```bash
riscv64-unknown-elf-gcc -O1 -mabi=lp64 -march=rv64i -o sum1ton.o sum1ton.c
```

Explanation:

- `riscv64-unknown-elf-gcc`: RISC-V cross-compiler.
- `-O1`: Enables a basic level of compiler optimization.
- `-mabi=lp64`: Uses the 64-bit integer / pointer / long ABI convention.
- `-march=rv64i`: Selects the RV64I base ISA.
- `-o sum1ton.o`: Sets the output filename. Despite the `.o` suffix, this command links an executable unless `-c` is used.

> **Note:** The filename extension does not determine whether a file is an object file or executable. Use `-c` when you specifically want an unlinked object file.

### Step 3 – Inspect the RISC-V executable

```bash
riscv64-unknown-elf-objdump -d sum1ton.o | less
```

Inside `less`:

1. Type `/main`.
2. Press `Enter`.
3. View the instructions around the `main` symbol.
4. Press `q` to exit.

Common instructions you may encounter:

| Instruction | Meaning |
|---|---|
| `addi` | Add immediate |
| `add` | Integer addition |
| `li` | Load immediate (assembler pseudo-instruction) |
| `mv` | Move (assembler pseudo-instruction) |
| `bne` / `beq` | Conditional branch |
| `jal` | Jump and link |
| `ret` | Return (assembler pseudo-instruction) |
| `ld` / `sd` | Load / store a 64-bit doubleword |

The exact instruction sequence depends on compiler version, optimization level, ABI, and target options.

### Step 4 – Execute using Spike

```bash
spike pk sum1ton.o
```

The output should match the native GCC run:

```text
Sum of numbers from 1 to 100 is 5050
```

Spike simulates a RISC-V processor on the host. `pk` provides the proxy-kernel environment expected by many `riscv64-unknown-elf` examples.

### Step 5 – Optional: Spike debug mode

```bash
spike -d pk sum1ton.o
```

At the Spike debug prompt (`:`), use the debugger commands supported by your Spike build. Typical commands include:

```text
until pc 0 <main_address>
reg 0 a0
```

- `until pc 0 <main_address>`: Run until the selected hart reaches the specified program counter.
- `reg 0 a0`: Inspect register `a0` (also known as `x10`) on hart 0.
- Press `Enter` to single-step in the interactive debugger.

Replace `<main_address>` with the actual address shown by `objdump`; do not type the angle-bracket placeholder literally.

## 11. Lab B – Divide a three-digit number by 2

### C source: `divide.c`

```c
#include <stdio.h>

int main(void) {
    int num;
    float result;

    printf("Enter a three-digit number: ");
    scanf("%d", &num);

    if (num >= 100 && num <= 999) {
        result = num / 2.0f;
        printf("Result = %.2f\n", result);
    } else {
        printf("Please enter a valid three-digit number.\n");
    }

    return 0;
}
```

Native GCC:

```bash
gcc divide.c -o divide_native
./divide_native
```

Example:

```text
Enter a three-digit number: 456
Result = 228.00
```

RISC-V cross-compilation and Spike:

```bash
riscv64-unknown-elf-gcc -O1 -mabi=lp64 -march=rv64i -o divide_riscv divide.c
spike pk divide_riscv
```

Example input and output:

```text
Enter a three-digit number: 456
Result = 228.00
```

---

# Module 3 – 64-Bit Integer Number Representation (`RV-D1SK3`)

## 12. Bits, bytes, words, and doublewords

For the 64-bit RISC-V context used in this lab:

| Unit | Size |
|---|---:|
| Bit | 1 binary digit |
| Byte | 8 bits |
| Word (RV64 terminology) | 32 bits |
| Doubleword | 64 bits |

A 64-bit value contains bits numbered from 0 through 63:

- **LSB:** Least Significant Bit, bit 0.
- **MSB:** Most Significant Bit, bit 63.

Each bit position has a weight based on a power of two.

## 13. Unsigned 64-bit integers (`RV_D1SK3_L1`)

An unsigned integer represents only zero and positive values.

The value is calculated as:

\[
\text{Value}=\sum_{i=0}^{63}b_i \times 2^i
\]

where each bit \(b_i\) is either 0 or 1.

**Range:**

- Minimum: \(0\)
- Maximum: \(2^{64}-1\)
- Maximum decimal value: `18446744073709551615`
- Maximum hexadecimal value: `0xFFFFFFFFFFFFFFFF`

C type commonly used:

```c
unsigned long long int
```

Print format:

```c
%llu
```

## 14. Signed 64-bit integers (`RV_D1SK3_L2`)

RISC-V uses two's-complement representation for signed integer values.

In a 64-bit signed number, bit 63 has a negative weight. The value is:

\[
\text{Value}=-b_{63}\times2^{63}+\sum_{i=0}^{62}b_i\times2^i
\]

**Range:**

- Minimum: \(-2^{63}\)
- Minimum decimal value: `-9223372036854775808`
- Minimum hexadecimal bit pattern: `0x8000000000000000`
- Maximum: \(2^{63}-1\)
- Maximum decimal value: `9223372036854775807`
- Maximum hexadecimal bit pattern: `0x7FFFFFFFFFFFFFFF`

C type commonly used:

```c
long long int
```

Print format:

```c
%lld
```

## 15. Two's-complement negation

To obtain the two's-complement negative representation of a positive binary value:

1. Invert every bit (one's complement).
2. Add `1`.

This representation allows the processor to use the same basic binary adder circuitry for signed addition and subtraction.

---

# Module 4 – Signed and Unsigned Number Lab (`RV_D1SK3_L3`)

## 16. Lab A – Find the unsigned 64-bit maximum

### C source: `unsigned64.c`

```c
#include <stdio.h>
#include <limits.h>

int main(void) {
    unsigned long long int max = ULLONG_MAX;

    printf("Highest number represented by unsigned long long int is %llu\n", max);

    return 0;
}
```

Expected output on a system where `unsigned long long` is 64 bits:

```text
Highest number represented by unsigned long long int is 18446744073709551615
```

`ULLONG_MAX` from `<limits.h>` is preferred to calculating the limit with floating-point `pow()`.

## 17. Lab B – Find the signed 64-bit limits

### C source: `signed64.c`

```c
#include <stdio.h>
#include <limits.h>

int main(void) {
    long long int max = LLONG_MAX;
    long long int min = LLONG_MIN;

    printf("Highest number represented by long long int is %lld\n", max);
    printf("Lowest number represented by long long int is %lld\n", min);

    return 0;
}
```

Expected output on a system where `long long` is 64 bits:

```text
Highest number represented by long long int is 9223372036854775807
Lowest number represented by long long int is -9223372036854775808
```

## 18. Compile and run the integer-limit programs

Native GCC:

```bash
gcc unsigned64.c -o unsigned64_native
./unsigned64_native

gcc signed64.c -o signed64_native
./signed64_native
```

RISC-V GNU toolchain:

```bash
riscv64-unknown-elf-gcc -O1 -mabi=lp64 -march=rv64i -o unsigned64_riscv unsigned64.c
riscv64-unknown-elf-gcc -O1 -mabi=lp64 -march=rv64i -o signed64_riscv signed64.c
```

Run with Spike:

```bash
spike pk unsigned64_riscv
spike pk signed64_riscv
```

The expected decimal values should match the native runs, provided the target environment supports the required C library functions.

## 19. Understanding the signed boundary

The bit pattern:

```text
0x7FFFFFFFFFFFFFFF
```

is the largest positive signed 64-bit value.

The next bit pattern:

```text
0x8000000000000000
```

is the smallest negative signed 64-bit value in two's-complement representation.

**Important C programming note:** Do not use `pow(2, 63)` or `pow(2, 64)` to calculate integer limits. `pow()` returns a floating-point value (`double`), which cannot represent every large integer exactly. Converting an out-of-range floating-point value to a signed integer can also be undefined behavior. Use `<limits.h>` constants such as `LLONG_MAX`, `LLONG_MIN`, and `ULLONG_MAX`.

Also, signed integer overflow in C is undefined behavior; do not assume it always wraps around. Unsigned arithmetic, by contrast, is defined modulo \(2^N\) for an N-bit unsigned type.

---

# 20. Quick command reference

| Task | Command |
|---|---|
| Native compile | `gcc sum1ton.c -o sum1ton_native` |
| Native run | `./sum1ton_native` |
| RISC-V compile | `riscv64-unknown-elf-gcc -O1 -mabi=lp64 -march=rv64i -o sum1ton.o sum1ton.c` |
| Disassemble | `riscv64-unknown-elf-objdump -d sum1ton.o \| less` |
| Search for main | `/main` inside `less` |
| Run on Spike | `spike pk sum1ton.o` |
| Spike debug | `spike -d pk sum1ton.o` |

## 21. Screenshots and lab evidence

The `images/` folder contains the screenshots captured during the Day 1 learning and lab sessions. They are referenced below in the order of the workflow.

### Development environment and divide lab

<img width="1920" height="1080" alt="Screenshot 2026-12-05 215432" src="https://github.com/user-attachments/assets/34dbfc4a-c1a0-4a84-988a-6c809839a703" />


### Application software, system software, and hardware

<img width="1920" height="1080" alt="Screenshot 2026-12-08 173734" src="https://github.com/user-attachments/assets/61ce4951-1387-4fa5-8080-2244172885d2" />


### ISA, RTL, synthesized netlist, and hardware

<img width="1920" height="1080" alt="Screenshot 2026-12-08 174721" src="https://github.com/user-attachments/assets/f7af2bd0-6299-4194-88b0-ae9081ec5657" />


### Compiler and assembler flow

<img width="1920" height="1080" alt="Screenshot 2026-12-08 174819" src="https://github.com/user-attachments/assets/2b48d801-64da-4146-9c75-2ace745f6d86" />


### C program and RISC-V assembly listing

<img width="1920" height="1080" alt="Screenshot 2026-12-08 174831" src="https://github.com/user-attachments/assets/86b43706-070f-4146-8f19-145cd7d42d01" />


### Disassembly around main

<img width="1917" height="997" alt="Screenshot 2026-12-08 182519" src="https://github.com/user-attachments/assets/d3fcecd1-3eb1-4c70-9954-f0f74c7273ec" />


### Additional disassembly output

<img width="1581" height="756" alt="Screenshot 2026-12-08 182604" src="https://github.com/user-attachments/assets/feec9a56-f8bb-4787-b348-15b6381d43e2" />

### Sum program cross-compilation terminal

<img width="1920" height="1080" alt="Screenshot 2026-12-08 182620" src="https://github.com/user-attachments/assets/c5a96b49-bbd7-402f-8df0-62942e66a289" />

### 64-bit data layout

<img width="1920" height="1080" alt="Screenshot 2026-12-09 192937" src="https://github.com/user-attachments/assets/6aa0bcd2-c984-48bf-9daf-41c67e729259" />


### Signed and unsigned number ranges

<img width="1920" height="1080" alt="Screenshot 2026-12-09 195134" src="https://github.com/user-attachments/assets/1b9c6ab9-a995-48f7-9269-7a84dba13abf" />


---

## 22. Day 1 summary

After this day, the main concepts to remember are:

1. ISA is the contract between software and processor hardware.
2. RISC-V is an open and modular ISA.
3. The GNU cross-compiler generates code for the RISC-V target.
4. `objdump` helps inspect machine instructions and disassembly.
5. Spike executes RISC-V programs in an ISA simulator.
6. A 64-bit unsigned integer ranges from \(0\) to \(2^{64}-1\).
7. A 64-bit signed two's-complement integer ranges from \(-2^{63}\) to \(2^{63}-1\).

**Next:** Continue to RV Day 2 and build on the understanding of RISC-V instructions, registers, and program execution.
