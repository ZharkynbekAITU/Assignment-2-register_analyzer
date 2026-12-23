%include "io64.inc"

section .data
    ; Section 1: registers
    value_a   dq 100
    value_b   dq 250
    value_c   dq 500
    byte_data db 0x3A
    word_data dw 0x1234

    ; Section 2: array of five 64-bit integers (8 bytes each)
    numbers   dq 10, 20, 30, 40, 50

    ; Section 4: bitwise operands
    bit_a     db 0x3C             ; 
    bit_b     db 0x0F             ; 

section .bss
    ; Section 2: values read from the array
    direct_value   resq 1         ; numbers[0], direct addressing
    indirect_value resq 1         ; numbers[0], register indirect
    indexed_third  resq 1         ; numbers[2], based-indexed
    indexed_fourth resq 1         ; numbers[3], based-indexed
    disp_second    resq 1         ; numbers[1], base + displacement
    disp_third     resq 1         ; numbers[2], base + index*scale + displacement
    disp_fifth     resq 1         ; numbers[4], base + index*scale + displacement

    ; Section 4: bitwise results
    and_result     resb 1
    or_result      resb 1
    xor_result     resb 1
    not_result     resb 1

section .text
global main
main:
    mov rbp, rsp                  ; for correct debugging in SASM
    push rbx                      ; save the caller's RBX (RSP decreases by 8)

    ;======== 1A, TASK 1: REGISTER ASSIGNMENT ========
    mov rax, [value_a]            ; RAX = 0x64 (100)
    mov rbx, [value_b]            ; RBX = 0xFA (250)
    mov rcx, [value_c]            ; RCX = 0x1F4 (500)
    mov al, [byte_data]           ; AL = 0x3A, so RAX changes from 0x64 to 0x3A
    mov dx, [word_data]           ; DX = 0x1234, the rest of RDX is unchanged

    ;======== 1A, TASK 2: REGISTER RELATIONSHIPS ========
    ; ---- RAX, EAX, AX, AH, AL (the experiment) ----
    mov rax, 0x123456789ABCDEF0   ; step 1
    ; step 2: EAX=9ABCDEF0 AX=DEF0 AH=DE AL=F0
    mov al, 0x55                  ; step 3
    ; step 4: RAX=123456789ABCDE55 (only the lowest 8 bits changed)
    mov ax, 0x1122                ; step 5
    ; step 6: RAX=123456789ABC1122 (only the lowest 16 bits changed)
    mov eax, 0xAABBCCDD           ; step 7
    ; step 8: RAX=00000000AABBCCDD (a 32-bit write clears the upper 32 bits)

    ; ---- RBX, EBX, BX, BH, BL ----
    mov rbx, 0x123456789ABCDEF0   ; EBX=9ABCDEF0 BX=DEF0 BH=DE BL=F0
    mov bl, 0x55                  ; RBX=123456789ABCDE55
    mov bh, 0x33                 ; RBX=123456789ABC7755
    mov bx, 0x1122                ; RBX=123456789ABC1122
    mov ebx, 0xAABBCCDD           ; RBX=00000000AABBCCDD

    ; ---- RCX, ECX, CX, CH, CL ----
    mov rcx, 0x123456789ABCDEF0   ; ECX=9ABCDEF0 CX=DEF0 CH=DE CL=F0
    mov cl, 0x55                  ; RCX=123456789ABCDE55
    mov ch, 0x33                  ; RCX=123456789ABC7755
    mov cx, 0x1122                ; RCX=123456789ABC1122
    mov ecx, 0xAABBCCDD           ; RCX=00000000AABBCCDD

    ; ---- RDX, EDX, DX, DH, DL ----
    mov rdx, 0x123456789ABCDEF0   ; EDX=9ABCDEF0 DX=DEF0 DH=DE DL=F0
    mov dl, 0x55                  ; RDX=123456789ABCDE55
    mov dh, 0x33                  ; RDX=123456789ABC7755
    mov dx, 0x1122                ; RDX=123456789ABC1122
    mov edx, 0xAABBCCDD           ; RDX=00000000AABBCCDD

    ;======== 2A: REGISTER AND IMMEDIATE ADDRESSING ========
    mov rax, rbx                  ; register: RAX = RBX = 0xAABBCCDD
    mov rcx, 100                  ; immediate: RCX = 0x64
    mov rdx, 0x1234               ; immediate: RDX = 0x1234

    ;======== 2B, TASK 1: DIRECT MEMORY ADDRESSING ========
    mov rax, [numbers]            ; RAX = numbers[0] = 10
    mov [direct_value], rax

    ;======== 2B, TASK 2: REGISTER INDIRECT ADDRESSING ========
    lea rbx, [numbers]            ; RBX = the ADDRESS of the array, not its value
    mov rax, [rbx]                ; RAX = numbers[0] = 10
    mov [indirect_value], rax

    ;======== 2B, TASK 3: BASED-INDEXED ADDRESSING ========
    ; address = base + index*8, because each element is 8 bytes
    mov rcx, 2
    mov rax, [rbx + rcx*8]        ; RAX = numbers[2] = 30
    mov [indexed_third], rax
    mov rcx, 3
    mov rax, [rbx + rcx*8]        ; RAX = numbers[3] = 40
    mov [indexed_fourth], rax

    ;======== 2B, TASK 4: DISPLACEMENT AND INDEXED ADDRESSING ========
    ; address = base + index*scale + displacement
    mov rax, [rbx + 8]            ; offset 8: numbers[1] = 20
    mov [disp_second], rax
    mov rcx, 1
    mov rax, [rbx + rcx*8 + 8]    ; offset 1*8 + 8 = 16: numbers[2] = 30
    mov [disp_third], rax
    mov rcx, 3
    mov rax, [rbx + rcx*8 + 8]    ; offset 3*8 + 8 = 32: numbers[4] = 50
    mov [disp_fifth], rax

    ;======== 3: PROCESSOR FLAGS ========
    ; Put a breakpoint on the line AFTER each SUB/ADD to read the flags.
    ; ---- 3A: Zero Flag ----
    mov rax, 25
    sub rax, 25                   ; RAX = 0       ZF=1 CF=0 SF=0 OF=0

    ; ---- 3B and 3C: Carry Flag and Sign Flag ----
    mov ax, 3
    sub ax, 5                     ; AX = 0xFFFE   ZF=0 CF=1 SF=1 OF=0

    ; ---- 3D: Overflow Flag ----
    mov al, 127
    add al, 1                     ; AL = 0x80     ZF=0 CF=0 SF=1 OF=1

    ;======== 4: BITWISE OPERATIONS ========
    ; ---- 4A: AND keeps a bit only if it is 1 in both operands ----
    mov al, [bit_a]
    and al, [bit_b]               ; AL = 0x0C 
    mov [and_result], al

    ; ---- 4B: OR sets a bit if it is 1 in at least one operand ----
    mov al, [bit_a]
    or al, [bit_b]                ; AL = 0x3F 
    mov [or_result], al

    ; ---- 4C: XOR sets a bit only if the operands differ ----
    mov al, [bit_a]
    xor al, [bit_b]               ; AL = 0x33 
    mov [xor_result], al

    ; ---- 4D: NOT flips every bit and leaves the flags unchanged ----
    mov al, [bit_a]
    not al                        ; AL = 0xC3 
    mov [not_result], al

    pop rbx                       ; restore the caller's RBX 
    xor eax, eax                  ; return 0 (clears all of RAX)
    ret
