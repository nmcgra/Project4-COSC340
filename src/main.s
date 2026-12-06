# Fixed-block memory allocator simulator (Linux x86-64, AT&T syntax)
.section .rodata
count_prompt: .asciz "Enter number of operations (1-20):"
operation_prompt: .asciz "Enter operation and block index:"
read_count: .asciz "%ld"
read_operation: .asciz "%ld %ld"
invalid: .asciz "INVALID INPUT"
allocated: .asciz "ALREADY ALLOCATED"
free_message: .asciz "ALREADY FREE"
success: .asciz "SUCCESS"
mismatch: .asciz "COUNT MISMATCH"
count_format: .asciz "Occupied count: %d\n"
state_label: .asciz "Block states:"
state_format: .asciz " %d"
empty: .asciz ""

.section .bss
.balign 8
blocks: .zero 32                 # Eight 4-byte integers, initially zero
operations: .zero 8
code: .zero 8
index: .zero 8

.section .text
.globl main
.type main, @function
main:
    # Preserve callee-saved registers. Three pushes align stack to 16 bytes.
    pushq %r12
    pushq %r13
    pushq %r14
    # r12 = remaining operations (later reused as output index)
    # r13 = occupied count; r14 = base address of blocks
    xorl %r13d, %r13d
    leaq blocks(%rip), %r14

    leaq count_prompt(%rip), %rdi
    call puts@PLT
    leaq read_count(%rip), %rdi
    leaq operations(%rip), %rsi
    xorl %eax, %eax              # No vector arguments to scanf
    call scanf@PLT
    cmpl $1, %eax
    jne invalid_input
    movq operations(%rip), %r12
    cmpq $1, %r12
    jl invalid_input
    cmpq $20, %r12
    jg invalid_input

operation_loop:
    testq %r12, %r12
    je verify_count
    leaq operation_prompt(%rip), %rdi
    call puts@PLT
    leaq read_operation(%rip), %rdi
    leaq code(%rip), %rsi
    leaq index(%rip), %rdx
    xorl %eax, %eax
    call scanf@PLT
    cmpl $2, %eax
    jne invalid_input

    # Validate index before accessing the array.
    movq index(%rip), %rcx
    cmpq $0, %rcx
    jl invalid_input
    cmpq $7, %rcx
    jg invalid_input
    movq code(%rip), %rax
    cmpq $1, %rax
    je allocate_block
    cmpq $2, %rax
    je release_block
    jmp invalid_input

allocate_block:
    # Address = base + index * 4 (each integer is four bytes).
    cmpl $1, (%r14,%rcx,4)
    je already_allocated
    movl $1, (%r14,%rcx,4)
    incl %r13d
    jmp operation_success

release_block:
    cmpl $0, (%r14,%rcx,4)
    je already_free
    movl $0, (%r14,%rcx,4)
    decl %r13d
    jmp operation_success

already_allocated:
    leaq allocated(%rip), %rdi
    jmp print_result
already_free:
    leaq free_message(%rip), %rdi
    jmp print_result
operation_success:
    leaq success(%rip), %rdi
print_result:
    call puts@PLT
    decq %r12
    jmp operation_loop

verify_count:
    # Sum all eight states independently, using eax as the sum.
    xorl %eax, %eax
    xorl %ecx, %ecx
verify_loop:
    cmpq $8, %rcx
    je compare_count
    addl (%r14,%rcx,4), %eax
    incq %rcx
    jmp verify_loop
compare_count:
    cmpl %r13d, %eax
    jne count_error

    leaq count_format(%rip), %rdi
    movl %r13d, %esi
    xorl %eax, %eax
    call printf@PLT
    leaq state_label(%rip), %rdi
    xorl %eax, %eax
    call printf@PLT
    xorq %r12, %r12             # Output index survives printf calls
print_loop:
    cmpq $8, %r12
    je finish_output
    leaq state_format(%rip), %rdi
    movl (%r14,%r12,4), %esi
    xorl %eax, %eax
    call printf@PLT
    incq %r12
    jmp print_loop
finish_output:
    leaq empty(%rip), %rdi
    call puts@PLT
    xorl %eax, %eax              # Return 0 on success
    jmp cleanup
invalid_input:
    leaq invalid(%rip), %rdi
    jmp print_error
count_error:
    leaq mismatch(%rip), %rdi
print_error:
    call puts@PLT
    movl $1, %eax               # Return 1 on failure
cleanup:
    popq %r14
    popq %r13
    popq %r12
    ret
.size main, .-main
.section .note.GNU-stack,"",@progbits
