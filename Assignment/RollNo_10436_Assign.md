
# Assignment 2: Student-ID-Based Pipelined Arithmetic Using TL-Verilog

**Student ID:** 24EG104C36  
**Tool Used:** Makerchip  
**Language:** TL-Verilog

## Objective

The aim of this assignment is to design a pipelined arithmetic circuit using TL-Verilog. The arithmetic operation, number of pipeline stages and valid condition are selected based on my Student ID.

---

## 1. Student ID and Operand Calculation

My Student ID is **10436**.

The digits are:

- d1 = 1, d2 = 0, d3 = 4, d4 = 3, d5 = 6


According to the assignment, the operands are calculated as follows.

**Calculation of A:**

A = 10 × d1 + d2

A = (10 × 1) + 0

A = 10

**Calculation of B:**

B = d3

B = 4

**Calculation of C:**

C = 10 × d4 + d5

C = (10 × 3) + 6

C = 36

**Calculation of D:**

D = d1 + d2 + d3 + d4 + d5

D = 1 + 0 + 4 + 3 + 6

D = 14

### Operand values

| Parameter | Value |
|---|---:|
| Student ID | 10436 |
| A | 10 |
| B | 4 |
| C | 36 |
| D | 14 |

---

## 2. Selection of Arithmetic Operation

The last digit of my Student ID is 6.

As per the given assignment table, if the last digit is 6 or 7, the operation is:

**Y = (A × B) + C**

So, my circuit performs multiplication first and then adds C to the result.

---

## 3. Determination of Pipeline Depth

The second-last digit of my Student ID is 3.

According to the assignment, digits 3, 4 and 5 require three pipeline stages.

Therefore, the required pipeline depth is:

**3 stages**

The operation is divided into multiplication, intermediate data transfer and addition.

---

## 4. Valid-Control Condition

The first digit of my Student ID is 1.

According to the assignment, digits 0, 1 and 2 mean that input data must be accepted every clock cycle.

Therefore:

**valid_in = 1**

The valid signal is passed through all three pipeline stages. The output is considered correct only when valid_out = 1.

---

## 5. Manual Calculation of Expected Output

The selected operation is:

Y = (A × B) + C

Substituting the calculated values:

Y = (10 × 4) + 36

Y = 40 + 36

**Y = 76**

The expected decimal output is 76.

Binary representation:

76 = 01001100

---

## 6. Three-Stage Pipeline Architecture

The operation is divided into three stages.

```text
             INPUT
       A = 10, B = 4, C = 36
                |
                v
       +------------------+
       |     STAGE 1      |
       |  MULTIPLICATION  |
       |                  |
       |   P = A × B      |
       |   P = 10 × 4     |
       |   P = 40         |
       +------------------+
                |
                v
       +------------------+
       |     STAGE 2      |
       |  DATA TRANSFER   |
       |                  |
       |   P = 40         |
       |   C = 36         |
       +------------------+
                |
                v
       +------------------+
       |     STAGE 3      |
       |     ADDITION     |
       |                  |
       |   Y = P + C      |
       |   Y = 40 + 36    |
       |   Y = 76         |
       +------------------+
                |
                v
          OUTPUT = 76
```

**Stage 1:** In this stage, A and B are multiplied. The result is 40.

**Stage 2:** The multiplication result and C are transferred to the next pipeline stage.

**Stage 3:** The product and C are added to get the final result 76.

---

## 7. TL-Verilog Source Code

The following code is used to implement the three-stage pipeline in Makerchip.

```tlv
\TLV
   |calc
      // INPUT
      @0
         //Student ID : 24EG104C36
         // I Picked : 10436
         // A = 10, B = 4, C = 36

         $A[7:0] = 8'd10;
         $B[7:0] = 8'd4;
         $C[7:0] = 8'd36;

         // Input is accepted every cycle
         $valid_in = 1'b1;

      // STAGE 1: MULTIPLICATION
      @1
         $product[15:0] = $A * $B;
         $valid_s1 = $valid_in;

      // STAGE 2: DATA TRANSFER
      @2
         $product_s2[15:0] = $product;
         $C_s2[7:0] = $C;

         $valid_s2 = $valid_s1;

      // STAGE 3: ADDITION
      @3
         $Y[15:0] = $product_s2 + $C_s2;
         $valid_out = $valid_s2;
```

### Signal Widths

| Signal | Width |
|---|---:|
| A | 8 bits |
| B | 8 bits |
| C | 8 bits |
| product | 16 bits |
| product_s2 | 16 bits |
| Y | 16 bits |

I have used 16 bits for the multiplication result and final output to provide enough space for the arithmetic values.

---

## 8. Makerchip Simulation and Waveform
<img width="1920" height="1080" alt="Screenshot 2026-12-25 181613" src="https://github.com/user-attachments/assets/717d5dd9-180e-4e3e-8737-662639c99c1d" />

The above TL-Verilog code was entered in Makerchip and the design was simulated.

### 8.1 Waveform Screenshot

The waveform shows the values of the input operands, multiplication result, final output and valid signals.
<img width="1920" height="1080" alt="Screenshot 2026-12-25 181554" src="https://github.com/user-attachments/assets/00ca43e9-7cc5-4543-9ca4-d19d7782ee4b" />

The important signal values are:

| Signal | Value |
|---|---:|
| A | 10 |
| B | 4 |
| C | 36 |
| product | 40 |
| product_s2 | 40 |
| Y | 76 |
| valid_in | 1 |
| valid_s1 | 1 |
| valid_s2 | 1 |
| valid_out | 1 after pipeline filling |

### 8.2 Pipeline Diagram Screenshot

The Makerchip diagram shows the flow of data through the pipeline.

- @0: Input operands.
- @1: Multiplication.
- @2: Intermediate pipeline registers.
- @3: Final addition.

### 8.3 TL-Verilog Editor Screenshot

The editor screenshot shows the complete code used for the assignment.
<img width="1920" height="1080" alt="Screenshot 2026-12-25 181656" src="https://github.com/user-attachments/assets/5bed92b0-9d70-40ae-984a-c44f41ec7b8b" />


---

## 9. Waveform Explanation and Simulation Result

After running the design in Makerchip, the waveform can be used to check whether the arithmetic operations are performed correctly.

**Input values:**

A = 10, B = 4 and C = 36.

**Stage 1:**

The multiplication is performed.

product = 10 × 4 = 40

In the waveform, the product is displayed as 0x28, which is equal to decimal 40.

**Stage 2:**

The product and C are transferred to the next stage.

product_s2 = 40

C_s2 = 36

**Stage 3:**

The addition is performed.

Y = 40 + 36 = 76

The waveform displays the output as 0x4C, which is equal to decimal 76.

The valid signals also propagate through the pipeline. When valid_out becomes 1, the output value can be considered meaningful.

The waveform output matches the manually calculated result.

---

## 10. Cycle-by-Cycle Data and Valid Propagation

The following table explains how the data moves through the pipeline.

| Clock Cycle | Stage 1 | Stage 2 | Stage 3 | Output |
|---|---|---|---|---|
| 1 | 10 × 4 = 40 | Empty | Empty | Not valid |
| 2 | 10 × 4 = 40 | Product = 40 | Empty | Not valid |
| 3 | 10 × 4 = 40 | Product = 40 | 40 + 36 = 76 | 76 |
| 4 | 10 × 4 = 40 | Product = 40 | 40 + 36 = 76 | 76 |
| 5 | 10 × 4 = 40 | Product = 40 | 40 + 36 = 76 | 76 |

In the first cycle, the input data enters the pipeline and multiplication is performed.

In the second cycle, the multiplication result moves to Stage 2.

In the third cycle, the addition is performed in Stage 3 and the output becomes available.

Since the input is accepted every cycle, the pipeline can generate one result per cycle after it is filled.

- Pipeline latency: 3 stages.
- Throughput: 1 result per clock cycle.

---

## 11. Justification of Pipeline Partitioning

I divided the arithmetic operation into three stages as required by my Student ID.

In Stage 1, multiplication of A and B is performed.

In Stage 2, the multiplication result and C are transferred together to the next stage.

In Stage 3, both values are added to obtain the final output.

This arrangement keeps the multiplication and addition in separate stages. The intermediate stage also makes sure that the product and C belonging to the same input transaction are used together.

The valid signal is passed through all stages so that the output is used only when valid_out is 1.

---

## 12. Conclusion

In this assignment, I designed a three-stage pipelined arithmetic circuit using TL-Verilog based on my Student ID 10436.

The calculated operands are A = 10, B = 4, C = 36 and D = 14.

The assigned arithmetic operation is Y = (A × B) + C.

The input is accepted every clock cycle, and the valid signal is propagated through all three stages.

The final expected output is:

**Y = 76**

The waveform output is also 76, which matches the manual calculation.

This assignment helped me understand how arithmetic operations can be divided into pipeline stages and how data and valid signals move through a pipelined circuit.

---
