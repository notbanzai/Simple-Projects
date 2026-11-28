.intel_syntax noprefix
.global _start

.text
_start:
    mov rax, [rsp]
    cmp rax, 4
    je binary_mode
    cmp rax, 3
    je unary_mode
    jmp exit_err

binary_mode:
    mov rsi, [rsp + 24]
    movzx eax, byte ptr [rsi]
    cmp al, '+'
    je do_add
    cmp al, '-'
    je do_sub
    cmp al, '*'
    je do_mul
    cmp al, '^'
    je do_xor
    cmp al, '|'
    je do_or
    cmp al, '&'
    je do_and
    jmp exit_err

unary_mode:
    mov rsi, [rsp + 16]
    movzx eax, byte ptr [rsi]
    cmp al, '-'
    je do_neg
    cmp al, '~'
    je do_not
    jmp exit_err

do_add:
    mov rsi, [rsp + 16]
    call atoi
    mov r12, rax

    mov rsi, [rsp + 32]
    call atoi
    add r12, rax
    jmp print_result

do_sub:
    mov rsi, [rsp + 16]
    call atoi
    mov r12, rax

    mov rsi, [rsp + 32]
    call atoi
    sub r12, rax
    jmp print_result

do_mul:
    mov rsi, [rsp + 16]
    call atoi
    mov r12, rax

    mov rsi, [rsp + 32]
    call atoi
    imul r12, rax
    jmp print_result

do_xor:
    mov rsi, [rsp + 16]
    call atoi
    mov r12, rax

    mov rsi, [rsp + 32]
    call atoi
    xor r12, rax
    jmp print_result

do_or:
    mov rsi, [rsp + 16]
    call atoi
    mov r12, rax

    mov rsi, [rsp + 32]
    call atoi
    or r12, rax
    jmp print_result

do_and:
    mov rsi, [rsp + 16]
    call atoi
    mov r12, rax

    mov rsi, [rsp + 32]
    call atoi
    and r12, rax
    jmp print_result

do_neg:
    mov rsi, [rsp + 24]
    call atoi
    neg rax
    mov r12, rax
    jmp print_result

do_not:
    mov rsi, [rsp + 24]
    call atoi
    not rax
    mov r12, rax
    jmp print_result

print_result:
    sub rsp, 0x80
    mov rdi, rsp
    mov rax, r12
    call itoa

    mov rax, 1
    mov rdi, 1
    syscall

    add rsp, 0x80

    mov rax, 60
    xor rdi, rdi
    syscall

exit_err:
    mov rax, 60
    mov rdi, 1
    syscall

atoi:
    xor rax, rax
    xor rcx, rcx
.atoi_loop:
    movzx rcx, byte ptr [rsi]
    test rcx, rcx
    jz .atoi_done
    cmp rcx, '0'
    jb .atoi_done
    cmp rcx, '9'
    ja .atoi_done
    sub rcx, '0'
    imul rax, rax, 10
    add rax, rcx
    inc rsi
    jmp .atoi_loop
.atoi_done:
    ret

itoa:
    lea rcx, [rdi + 0x70]
    mov r8, rcx
    mov rbx, 10
    xor r9, r9

    test rax, rax
    jns .itoa_check_zero
    mov r9, 1
    neg rax

.itoa_check_zero:
    test rax, rax
    jnz .itoa_loop
    dec rcx
    mov byte ptr [rcx], '0'
    jmp .itoa_sign

.itoa_loop:
    test rax, rax
    jz .itoa_sign
    xor rdx, rdx
    div rbx
    add dl, '0'
    dec rcx
    mov [rcx], dl
    jmp .itoa_loop

.itoa_sign:
    test r9, r9
    jz .itoa_done
    dec rcx
    mov byte ptr [rcx], '-'

.itoa_done:
    mov rsi, rcx
    mov rdx, r8
    sub rdx, rcx
    ret
