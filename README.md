# Assignment 1: Numeric Data Inspector

**Course topic:** Assembly Basics, Data Representation, and NASM Syntax  
**Architecture:** x86-64 | **Assembler:** NASM | **IDE:** SASM

## A. Project Overview

This assignment is about learning how an x86-64 processor handles numbers, registers and memory. The program Numeric Data Inspector defines integer values of different sizes, loads them into registers, copies them to memory and does simple arithmetic. It also shows signed integers and little endian byte order.

The program does not have to read from the keyboard or write to the console. View the results in the SASM debugger.

## B. Environment and Program Structure

### Development environment

| Component | Configuration |
|---|---|
| Host system | macOS |
| Virtual machine | UTM, x86-64 |
| Guest operating system | Ubuntu 26.04.1 LTS |
| IDE | SASM |
| Assembler | NASM 3.01 |
| Debugger | GDB 17.1 |
| Syntax and mode | NASM (Intel syntax), x64 |

The first test program is `setup.asm` and contains the `.data`, `.bss` and `.text` sections. It loads the number 42 in RAX, stores it in result and returns zero. The SASM log indicates that the test program was successfully built and run.

![Initial program and successful execution](docs/screenshots/01-setup.png)

*Figure 1. Initial NASM program built and executed in SASM.*

### Program sections and entry point

- `section .data` contains initialized variables and their starting values.
- `section .bss` reserves memory for copies and arithmetic results. `resq 1` reserves one 8-byte location.
- `section .text` contains executable CPU instructions.
- `global main` makes the `main` symbol available to the linker. `main:` marks the function where the program logic begins when called by the runtime. `xor eax, eax` sets a zero return value, and `ret` returns control to the caller.

Registers are small storage locations inside the CPU. Memory holds variables and results at addresses. In NASM, square brackets such as `[first_number]` refer to the contents of a memory location.

## C. Data Representation

### Declared variables and constants

| Variable | Directive | Size (bytes) | Initial value |
|---|---|---:|---|
| `byte_value` | `db` | 1 | `0x2A` |
| `word_value` | `dw` | 2 | `0x1234` |
| `dword_value` | `dd` | 4 | `0x12345678` |
| `qword_value` | `dq` | 8 | `0x1122334455667788` |
| `first_number` | `dq` | 8 | 125 |
| `second_number` | `dq` | 8 | 8 |
| `signed_number` | `dq` | 8 | -37 |
| `MULTIPLIER` | `equ` | No storage allocated | 3 |

The directives db , dw , dd and dq define 8-bit , 16-bit , 32-bit and 64-bit data respectively . Variables take up memory and may be modified while they are being executed. An `equ` constant is a constant value that is known at assembly time. It does not take up any memory. `MULTIPLIER` is declared as mandatory; the arithmetic operations specified use `first_number` and `second_number`.
### Number representation examples

| Decimal | Binary | Hexadecimal |
|---:|---|---|
| 42 | `00101010` | `0x2A` |
| 125 | `01111101` | `0x7D` |
| 8 | `00001000` | `0x08` |
| 4660 | `00010010 00110100` | `0x1234` |

In the binary examples, the values are shown with leading zeros for clarity; the declared directives define the actual storage widths.

### Answers to the 10 theory questions

**1. What is the difference between binary, decimal and hexadecimal number systems?**  
Binary is base 2 and uses digits 0 and 1. Decimal is base 10 and uses the digits 0-9. Base 16 is hex . The digits are 0-9 and A-F . One hex digit represents four binary bits . This is useful for displaying memory and registers .

**2. Convert 42 from decimal to binary and hexadecimal.**  
42 = 32 + 8 + 2, so its binary representation is `101010`, or `00101010` in one byte. In hexadecimal, 42 = 2 × 16 + 10, so the result is `0x2A`.

**3. How many bits are contained in a byte, word, doubleword and quadword?**  
A byte has 8 bits, a word has 16 bits, a doubleword has 32 bits and a quadword has 64 bits.

**4. What is the difference between signed and unsigned integers?**  
Unsigned integers represent zero and positive values only. Signed integers can represent negative values as well. For an n-bit integer, the unsigned range is 0 to 2^n - 1, and the two's-complement signed range is -2^(n-1) to 2^(n-1) - 1. The same bits can have different meanings depending on how they are interpreted.

**5. How is a negative integer represented using two's complement?**  
First write the positive value using the required number of bits, invert all bits and add one. For example, +37 in 8 bits is `00100101`; after inversion and adding one, -37 becomes `11011011`. In the program, `signed_number` uses 64 bits, so -37 is `0xFFFFFFFFFFFFFFDB`. The result -29 is represented as `0xFFFFFFFFFFFFFFE3` in 64 bits.

**6. Why does x86-64 use little-endian byte ordering?**  
Little-endian ordering is an architectural convention inherited from earlier x86 processors for compatibility. It stores the least significant byte at the lowest memory address. For `qword_value = 0x1122334455667788`, the bytes appear in this order:

| Offset from address | +0 | +1 | +2 | +3 | +4 | +5 | +6 | +7 |
|---|---|---|---|---|---|---|---|---|
| Byte (hex) | 88 | 77 | 66 | 55 | 44 | 33 | 22 | 11 |

The order was confirmed in SASM using the GDB command:

```gdb
x/8xb &qword_value
```

![Little-endian byte order in GDB](docs/screenshots/04-little-endian.png)

*Figure 2. The GDB output confirms the eight bytes in little-endian order.*

**7. Explain the difference between a CPU register and a memory location.**  
A register is inside the CPU and can be used directly in instructions. A memory location is identified by an address and stores data outside the register set. For example, `RAX` is a register, while `[first_number]` accesses a value stored in memory.

**8. What happens when a value is loaded into a 64-bit register using MOVZX?**  
`MOVZX` copies a smaller unsigned value into a larger register and fills the remaining upper bits with zeros. For example, loading `byte_value` into `R8` gives `0x000000000000002A`.

**9. What is the difference between MOV and MOVZX?**  
`MOV` transfers data between compatible operands without explicit zero extension. `MOVZX` transfers a smaller source operand to a larger destination and zero-extends it. In x86-64, writing to a 32-bit register using `MOV`, such as `R10D`, also automatically clears the upper 32 bits of the corresponding 64-bit register.

**10. What is the role of the instruction pointer and general-purpose registers in program execution?**  
The instruction pointer `RIP` holds the address of the next instruction to execute. General-purpose registers such as `RAX`, `RCX`, `RDX` and `R8` hold temporary values, addresses and arithmetic operands. They help the processor execute instructions and transfer data efficiently.

## D. Implementation and Results

### Data transfer: MOV and MOVZX

The program loads the initialized data into registers and stores the values in separate 64-bit memory locations in `.bss`. `MOVZX` is used for the byte and word values. `MOV` into `R10D` loads the doubleword and clears the upper half of `R10`; a 64-bit `MOV` loads the quadword into `R11`. The numbers 125 and 8 are loaded into registers before being copied to memory.

| Source | Register used | Destination | Expected | Observed in SASM |
|---|---|---|---:|---:|
| `byte_value` | `R8` | `byte_copy` | 42 | 42 |
| `word_value` | `R9` | `word_copy` | 4660 | 4660 |
| `dword_value` | `R10D` / `R10` | `dword_copy` | 305419896 | 305419896 |
| `qword_value` | `R11` | `qword_copy` | 1234605616436508552 | 1234605616436508552 |
| `first_number` | `RCX` | `first_copy` | 125 | 125 |
| `second_number` | `RSI` | `second_copy` | 8 | 8 |

All six memory copies matched the expected values. The debugger also displayed `R8 = 0x2A`, `R9 = 0x1234`, `R10 = 0x12345678`, `R11 = 0x1122334455667788` and `RSI = 0x8`. The value of `first_copy` confirms the stored first number; `RCX` itself is not visible in this screenshot.

![Registers and copied memory values](docs/screenshots/03-registers-memory.png)

*Figure 3. Register inspection and all six copies in the memory panel, using quadword size (`q`).*

### Arithmetic instructions

- `ADD` adds the second number to the first number.
- `SUB` subtracts the second number from the first number.
- `IMUL` multiplies the two operands and stores the product in a register.
- `DIV` performs unsigned division. Before division, `RAX` contains 125, `RDX` is cleared using `xor rdx, rdx`, and `RSI` contains 8. The dividend is `RDX:RAX`; the quotient is returned in `RAX` and the remainder in `RDX`.
- The signed calculation uses `ADD` to add 8 to -37. The resulting two's-complement value is stored in `signed_result`.

Every arithmetic result is stored in its own memory variable in `.bss`.

| Operation | Instruction | Result variable | Expected | Observed in SASM |
|---|---|---|---:|---:|
| 125 + 8 | `ADD` | `sum_result` | 133 | 133 |
| 125 - 8 | `SUB` | `sub_result` | 117 | 117 |
| 125 × 8 | `IMUL` | `mul_result` | 1000 | 1000 |
| 125 / 8 (quotient) | `DIV` | `quotient` | 15 | 15 |
| 125 / 8 (remainder) | `DIV` | `remainder` | 5 | 5 |
| -37 + 8 | `ADD` | `signed_result` | -29 | -29 |

![Arithmetic results and registers](docs/screenshots/02-arithmetic.png)

*Figure 4. All six expected arithmetic results are visible in the SASM memory panel; the debugger is stopped at `ret`.*

All observed arithmetic values match the expected results. The register window also displays `RDX = 0x5`, which matches the remainder. The arithmetic screenshot displays the results using the doubleword (`d`) view; all of these particular values fit in 32 bits. The program reserves quadword locations for the results, so the `q` view can be selected to inspect the full 64-bit storage.

The build log shows an `implicit DEFAULT ABS is deprecated` warning. This is an addressing-mode warning, not an assembly error; the debugger reached the end of the program logic. An explicit `default rel` directive can be used for RIP-relative addressing in this program.

## E. Instructions to Assemble and Run

1. Start the Ubuntu x86-64 virtual machine in UTM.
2. Open SASM and select NASM and x64 mode in the build settings.
3. Open `src/numeric_inspector.asm`.
4. Use the Build and Run controls to assemble and execute the program.
5. Start debugging and set a breakpoint at `nop` near the end of `main`, before the return instructions. Step through the code or continue to the breakpoint.
6. Open the Registers and Memory panels. Add the copy variables and arithmetic result variables to the Memory panel. Select the quadword (`q`) size and a signed decimal display when inspecting `signed_result`.
7. To inspect the little-endian layout, type `x/8xb &qword_value` into the GDB command field, leave the Print checkbox unchecked and execute the command.
8. Stop debugging and save the source file. An empty console output is expected because the program does not print values.

## F. Reflection

This assignment helped me understand the relationship between CPU instructions, registers and memory. I learned how to define data of different sizes, use `MOV` and `MOVZX`, and store the results of arithmetic operations. Division was particularly useful because it showed why the dividend must be prepared in `RDX:RAX` and how the processor returns both a quotient and a remainder.

One of the main challenges was setting up an x86-64 environment on a Mac using UTM and getting Ubuntu and SASM to work correctly. I also had to learn how to inspect memory and run GDB commands. In a high-level language, many details such as register selection and operand size are handled automatically. In assembly, I have to manage them explicitly. Using the debugger made it easier to see what happens inside the program and verify the calculations.
