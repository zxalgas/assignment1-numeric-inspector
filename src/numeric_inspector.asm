section .data
    byte_value      db 0x2A
    word_value      dw 0x1234
    dword_value     dd 0x12345678
    qword_value     dq 0x1122334455667788
    first_number    dq 125
    second_number   dq 8
    signed_number   dq -37

    MULTIPLIER equ 3

section .bss
    byte_copy       resq 1
    word_copy       resq 1
    dword_copy      resq 1
    qword_copy      resq 1
    first_copy      resq 1
    second_copy     resq 1

    sum_result      resq 1
    sub_result      resq 1
    mul_result      resq 1
    quotient        resq 1
    remainder       resq 1
    signed_result   resq 1

section .text
    global main

main:
    push rbp
    mov rbp, rsp

    ; Part B: Load values into registers
    movzx r8, byte [byte_value]
    movzx r9, word [word_value]
    mov r10d, [dword_value]
    mov r11, [qword_value]
    mov rcx, [first_number]
    mov rsi, [second_number]

    ; Store register values in memory
    mov [byte_copy], r8
    mov [word_copy], r9
    mov [dword_copy], r10
    mov [qword_copy], r11
    mov [first_copy], rcx
    mov [second_copy], rsi

    ; Part C: Addition
    mov rax, [first_number]
    add rax, [second_number]
    mov [sum_result], rax

    ; Subtraction
    mov rax, [first_number]
    sub rax, [second_number]
    mov [sub_result], rax

    ; Multiplication
    mov rax, [first_number]
    imul rax, [second_number]
    mov [mul_result], rax

    ; Unsigned division
    mov rax, [first_number]
    xor rdx, rdx
    div rsi
    mov [quotient], rax
    mov [remainder], rdx

    ; Signed arithmetic
    mov rax, [signed_number]
    add rax, [second_number]
    mov [signed_result], rax

    ; Inspect results before exit
    nop

    xor eax, eax
    pop rbp
    ret
