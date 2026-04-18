; удалить все согласные из строки 


section .data

    SYS_READ equ 0
    SYS_WRITE equ 1
    SYS_OPEN equ 2
    SYS_CLOSE equ 3
    SYS_EXIT equ 60

    STDOUT equ 1

    O_RDONLY equ 0

    env_var_name db "MYFILE=", 0
    env_var_len equ 7

    error1 db "ERROR file not found", 10
    error1_len equ $ - error1

    consonants db "qwrtpsdfghjklzxcvbnmQWRTPSDFGHJKLZXCVBNM"
    consonants_len equ 40

section .bss
    fd: resq 1
    char_buffer: resb 1
    is_space: resb 1
    is_start: resb 1    

section .text
    global _start

_start:
    mov r8, [rsp]
    lea r9, [rsp + 16 + r8*8]

search_env:
    mov rdi, [r9]
    test rdi, rdi
    jz error_exit
    mov rsi, env_var_name
    mov rcx, env_var_len
    push rdi
    repe cmpsb
    pop rdi
    je open_file 
    add r9, 8
    jmp search_env

open_file:
    add rdi, env_var_len  
    mov rax, SYS_OPEN
    mov rsi, O_RDONLY
    xor rdx, rdx
    syscall
    cmp rax, 0
    js error_exit
    mov [fd], rax

    mov byte [is_start], 1
    mov byte [is_space], 0

read_loop:

    mov rax, SYS_READ
    mov rdi, [fd]
    lea rsi, char_buffer
    mov rdx, 1
    syscall

    test rax, rax
    jz close_and_exit  ; EOF

    mov al, [char_buffer]

    cmp al, 10
    je handel_new_line
    cmp al, ' '
    je set_space_flag
    cmp al, 9 
    je set_space_flag

    push rax
    mov rcx, consonants_len
    lea rdi, [consonants]
    repne scasb
    pop rax
    je read_loop

    cmp byte [is_start], 0
    je .check_space
    mov byte [is_start], 0
    mov byte [is_space], 0
    jmp .print_char

.check_space:
    cmp byte [is_space], 0
    je .print_char
    push rax
    mov al, ' '
    call print_al
    pop rax
    mov byte [is_space], 0

.print_char:
    call print_al
    jmp read_loop

set_space_flag:
    mov byte [is_space], 1
    jmp read_loop

handel_new_line:
    call print_al
    mov byte [is_start], 1
    mov byte [is_space], 0
    jmp read_loop

print_al:
    mov [char_buffer], al
    mov rax, SYS_WRITE
    mov rdi, STDOUT
    mov rsi, char_buffer
    mov rdx, 1
    syscall
    ret

error_exit:
    mov rax, SYS_WRITE
    mov rdi, STDOUT 
    mov rsi, error1
    mov rdx, error1_len
    syscall

    mov rax, SYS_EXIT
    mov rdi, 1
    syscall


close_and_exit:

    mov al, 10
    call print_al

    mov rax, SYS_CLOSE
    mov rdi, [fd]
    syscall

    mov rax, SYS_EXIT
    xor rdi, rdi 
    syscall



