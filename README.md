# Assignment-2 Register_Analyzer
## Project overview
This project is a NASM x86-64 program that shows how the processor stores and changes data. It has no console output. The result are inspected in the SASM debugger.
The program demonstrates:

- registers of different sizes and how they overlap;
- register, immediate and memory addressing;
- the Zero, Carry, Sign and Overflow flags;
- the bitwise operations AND, OR, XOR and NOT.

Values read from the array and all bitwise results are saved in memory variables.

## Register organization
General-purpose registers are small, fast storage places inside the CPU. This program uses RAX, RBX, RCX and RDX for calculations and data. The others are RSI, RDI and R8–R15. RSP and RBP belong to the same group, but they normally have special jobs with the stack.

### Register sizes

| 64-bit | 32-bit | 16-bit | Bits 8–15 | Bits 0–7 |
|---|---|---|---|---|
| RAX | EAX | AX | AH | AL |
| RBX | EBX | BX | BH | BL |
| RCX | ECX | CX | CH | CL |
| RDX | EDX | DX | DH | DL |

These are not separate registers. Each row gives names to different parts of one 64-bit register.

### Task 1: loading variables

| Instruction | Result |
|---|---|
| `mov rax, [value_a]` | RAX = `0x64` (100) |
| `mov rbx, [value_b]` | RBX = `0xFA` (250) |
| `mov rcx, [value_c]` | RCX = `0x1F4` (500) |
| `mov al, [byte_data]` | AL = `0x3A`, so RAX changes from `0x64` to `0x3A` |
| `mov dx, [word_data]` | DX = `0x1234` |

before:<img width="1600" height="777" alt="task 1 before" src="https://github.com/user-attachments/assets/92216298-e49b-4431-9a5e-f79190c8b9b6" />
after:<img width="1565" height="815" alt="task 1 after" src="https://github.com/user-attachments/assets/8ddb8a5a-c0fe-4c16-87e8-c180c14168a5" />

### Task 2: changing part of a register

| Step | Instruction | RAX afterwards | What changed |
|---|---|---|---|
| 1 | `mov rax, 0x123456789ABCDEF0` | `0x123456789ABCDEF0` | the whole register |
| 3 | `mov al, 0x55` | `0x123456789ABCDE55` | the lowest 8 bits |
| 5 | `mov ax, 0x1122` | `0x123456789ABC1122` | the lowest 16 bits |
| 7 | `mov eax, 0xAABBCCDD` | `0x00000000AABBCCDD` | the lowest 32 bits, and the upper 32 bits became zero |

After step 1: EAX = `0x9ABCDEF0`, AX = `0xDEF0`, AH = `0xDE`, AL = `0xF0`.

The program repeats the test for RBX, RCX and RDX, and they behave the same way.


### Why writing to EAX clears the upper half of RAX?
 x86-64 zero-extends the result of every 32-bit register write to 64 bits. Because of this, the CPU does not have to wait for the old RAX value and combine it with the new one. 8-bit and 16-bit writes keep the other bits, as they did on older x86 processors.
<img width="1486" height="812" alt="task-2-step8" src="https://github.com/user-attachments/assets/56ac09d1-a1cc-4007-9206-84c84581d03f" />
<img width="1531" height="814" alt="task-2-step6" src="https://github.com/user-attachments/assets/d7b8c756-e537-415d-b11f-4e3e4ad830f1" />
<img width="1537" height="821" alt="task-2-step4" src="https://github.com/user-attachments/assets/bf528136-1a9d-4b5e-9041-72409b094d1b" />
<img width="1600" height="757" alt="task-2-step2" src="https://github.com/user-attachments/assets/19bcc64c-a106-4785-83f1-410a7eb88e7a" />

### Special-purpose registers

| Register | Role |
|---|---|
| RIP | Holds the address of the next instruction to execute |
| RFLAGS | Holds status bits such as ZF, CF, SF and OF |
| RSP | Points to the top of the stack |
| RBP | Often marks a fixed position in the current stack frame |
| CS | Selects the code segment and helps set the CPU's operating mode |
| DS | Data segment; its base is treated as zero in 64-bit mode |
| SS | Stack segment; its base is treated as zero in 64-bit mode |
| ES | Extra data segment; its base is treated as zero in 64-bit mode |

RAX, RBX, RCX and RDX are used for general calculations. RIP, RFLAGS and the segment registers have special purposes. RSP and RBP can technically be used in calculations, but they are normally kept for the stack. The program does not modify any segment registers.


### How RIP changes
after each normal instruction, RIP increases by the length of that instruction in bytes. Instructions have different lengths, so the step is not constant. For example, `push rbx` is 1 byte long and `mov al, 0x55` is 2 bytes long. Jumps, calls and returns load a completely new address into RIP.

### How RSP Changes
`push rbx` decreases RSP by 8 because it stores 8 bytes on the stack. `pop rbx` increases it by 8 again.

<img width="1600" height="758" alt="rip-before-push" src="https://github.com/user-attachments/assets/cbf3d111-e540-4346-8e3e-ad848fea1e19" />
<img width="1600" height="732" alt="rip-aafter-push" src="https://github.com/user-attachments/assets/2f96eb9c-094e-4a32-b13a-274f3edac935" />


## C. Addressing Modes

### Register and immediate addressing

| Instruction | Destination | Source | Mode |
|---|---|---|---|
| `mov rax, rbx` | RAX | RBX | register |
| `mov rcx, 100` | RCX | constant 100 | immediate |
| `mov rdx, 0x1234` | RDX | constant `0x1234` | immediate |

A register operand is a value that is already in a register. An immediate operand is a constant written inside the instruction itself.

### Memory addressing

The array is `numbers dq 10, 20, 30, 40, 50`. The general formula is:

```text
effective address = base + index * scale + displacement
```

**Base:** a register with the starting address (RBX here).
- **Index:** a register with the element number (RCX here).
- **Scale:** the size of one element. It can be 1, 2, 4 or 8. A `dq` element takes 8 bytes, so the scale is 8.
- **Displacement:** a constant number of bytes added to the address.


| Mode | Operand | Byte offset | Element | Value | Saved in |
|---|---|---|---|---|---|
| Direct | `[numbers]` | 0 | `numbers[0]` | 10 | `direct_value` |
| Register indirect | `[rbx]` | 0 | `numbers[0]` | 10 | `indirect_value` |
| Based-indexed | `[rbx + rcx*8]`, RCX = 2 | 2 × 8 = 16 | `numbers[2]` | 30 | `indexed_third` |
| Based-indexed | `[rbx + rcx*8]`, RCX = 3 | 3 × 8 = 24 | `numbers[3]` | 40 | `indexed_fourth` |
| Displacement | `[rbx + 8]` | 8 | `numbers[1]` | 20 | `disp_second` |
| Indexed with displacement | `[rbx + rcx*8 + 8]`, RCX = 1 | 1 × 8 + 8 = 16 | `numbers[2]` | 30 | `disp_third` |
| Indexed with displacement | `[rbx + rcx*8 + 8]`, RCX = 3 | 3 × 8 + 8 = 32 | `numbers[4]` | 50 | `disp_fifth` |

`lea rbx, [numbers]` loads the address of the array. `mov rax, [numbers]` loads the value stored at that address.

The program uses `default rel`, so NASM addresses variables relative to RIP. This is the usual way to access variables in 64-bit code.
<img width="1600" height="883" alt="addressing memory" src="https://github.com/user-attachments/assets/9c40a953-3c85-4b7e-b1fc-288302ddc1b7" />


## D. Processor Flags

After a calculation, the CPU sets flags that describe the result. I checked four of them:

- **ZF (Zero Flag):** turns on when the answer is 0.
- **CF (Carry Flag):** turns on when an unsigned calculation needs a carry or a borrow.
- **SF (Sign Flag):** has the same value as the first (leftmost) bit of the answer.
- **OF (Overflow Flag):** turns on when the answer is outside the signed range.

| Operation | Result | ZF | CF | SF | OF |
|---|---|---|---|---|---|
| 25 - 25 (64-bit) | `0` | 1 | 0 | 0 | 0 |
| 3 - 5 (16-bit) | `0xFFFE` | 0 | 1 | 1 | 0 |
| 127 + 1 (8-bit) | `0x80` | 0 | 0 | 1 | 1 |

**25 - 25:** The answer is 0, so only ZF is on.

**3 - 5:** Without negative numbers, 5 cannot be taken from 3, so the CPU borrows and CF turns on. AX becomes `0xFFFE`, which starts with a 1 bit, so SF is on too. If we read it as a signed number, it is -2. That is the right answer, so OF stays off.

**127 + 1:** The largest signed 8-bit number is 127, so 128 does not fit. AL becomes `0x80`, which means -128 as a signed number, so OF turns on. Its first bit is 1, so SF is also on.

**Overflow and carry:** These flags look at the same calculation in two ways. OF checks the signed range (-128 to 127), and CF checks the unsigned range (0 to 255). The number 128 is outside the first range but inside the second, so OF = 1 and CF = 0.

Each operation gives different flags because every flag checks something different about the answer.

<img width="1600" height="859" alt="flag-zf" src="https://github.com/user-attachments/assets/76546722-4f4e-4b3d-8c3c-bb10937bcda9" />
<img width="1600" height="744" alt="flag-of" src="https://github.com/user-attachments/assets/5c5191c9-c4e6-48d1-93a5-04e15ed84cc1" />
<img width="1600" height="928" alt="flag-cf-sf" src="https://github.com/user-attachments/assets/7ecccaac-3ad7-4add-b611-989ada8595a2" />

## E. Bitwise Operations

| Operation | Operand A | Operand B | Result | Saved in |
|---|---|---|---|---|
| AND | `0x3C` = `0011 1100` | `0x0F` = `0000 1111` | `0x0C` = `0000 1100` | `and_result` |
| OR | `0x3C` = `0011 1100` | `0x0F` = `0000 1111` | `0x3F` = `0011 1111` | `or_result` |
| XOR | `0x3C` = `0011 1100` | `0x0F` = `0000 1111` | `0x33` = `0011 0011` | `xor_result` |
| NOT | `0x3C` = `0011 1100` | — | `0xC3` = `1100 0011` | `not_result` |

Bitwise operations work on each bit separately. Bit 0 is the rightmost one.

- **AND:** the result bit is 1 if both input bits are 1. Here, only bits 2 and 3 are 1 in both numbers.
- **OR:** the result bit is 1 if either input bit is 1, or both are. This sets bits 0 to 5.
- **XOR:** the result bit is 1 if one input bit is 1 and the other is 0. The two numbers are different in bits 0, 1, 4 and 5.
- **NOT:** takes one number and swaps every 0 and 1. In the result, bits 0, 1, 6 and 7 are 1.

**Flags:** AND, OR and XOR set ZF and SF based on the result and turn CF and OF off. NOT changes no flags, because x86 defines it that way. This can be seen in the program: `0xC3` starts with a 1 bit, but SF is still 0, as it was after XOR.

**Extra digits in RAX:** these operations use only AL, the last byte of RAX. The debugger shows the whole register, so the AND result appears as `0xFF0C`. The `FF` was left there by the flag tests.
#### XOR: <img width="1514" height="819" alt="xor" src="https://github.com/user-attachments/assets/1b2b0edb-824b-4c5b-ac45-bedaa7817155" />
#### OR: <img width="1600" height="813" alt="or" src="https://github.com/user-attachments/assets/905785e2-9d3f-464b-82a2-980987f4e60f" />
#### NOT: <img width="1528" height="814" alt="not" src="https://github.com/user-attachments/assets/7a913267-8092-4824-86f3-7edb32122026" />
#### BITWISE: <img width="1522" height="803" alt="bitwise-memory" src="https://github.com/user-attachments/assets/5a500d4f-9b29-48c4-8caf-82dfce71ff9e" />
#### AND: <img width="1546" height="816" alt="and" src="https://github.com/user-attachments/assets/ad9897a3-6266-4c63-af3b-f77fe134eb01" />

## F. Instructions to Compile and Run

- **Environment:** Windows with SASM (NASM, GCC and GDB are included).
- **Source file:** `src/register_analyzer.asm`

1. Open SASM. In the build settings, choose **NASM** and **x64** mode.
2. Open `src/register_analyzer.asm`.
3. Build and run the program. It should finish without errors and print nothing.
4. To see the results, set a breakpoint on the line **after** the instruction you want to check.
5. Start debugging, then open the registers and memory windows from the Debug menu.
6. Step through the program one line at a time.

## G. Reflection

Before this assignment, I thought it was not possible to change only part of a register. Now I know that it is possible by using its smaller parts, such as AL, AH, AX and EAX. I was surprised by how operations like XOR act on registers, because they work on each bit separately. The difference between mov with brackets and lea is that mov reads the value stored in memory, but lea only gets its address. For example, mov rax, [numbers] put 10 in RAX, but lea rbx, [numbers] put the address of the array in RBX.
Flags are important because a program can use them to make decisions.For instance, if two numbers are subtracted and ZF is 1, the program knows that they are equal. Additionaly, Bitwise operations can be useful for storing and changing several on/off settings in one byte.
Finally, the hardest part for me was understanding the concept of RIP. After researching some information, I understood that RIP holds the address of the next instruction. When and instruction runs, RIP moves forward by the size of that instruction, so the CPU always knows what to run next.

