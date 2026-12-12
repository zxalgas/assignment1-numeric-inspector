section .data
    number dq 42

section .bss
    result resq 1

section .text
    global main

main:
    mov rax, [number]
    mov [result], rax

    xor eax, eax
    ret
