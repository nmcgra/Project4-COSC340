# Project 4: Fixed-Block Memory Allocator Simulator

## Requirements and build
64-bit Linux, GCC, GNU assembler, standard C library. No external packages.

```bash
gcc -std=c11 -Wall -Wextra -O0 -g src/main.c -o project_c
gcc -Wall -Wextra -no-pie -g src/main.s -o project_asm
./project_c
./project_asm
```

Enter 1–20 operations, each consisting of a code (1 allocate, 2 release) and index (0–7). Invalid input terminates with exit status 1. Duplicate requests leave the state unchanged. Inputs are assumed to be decimal integers representable by a signed 64-bit long; nonnumeric input is rejected when a conversion fails.

## Sample session
Input: `3`, followed by `1 2`, `1 5`, `2 2` on separate lines. Each returns SUCCESS. Final occupied count is 1; states are `0 0 0 0 0 1 0 0`.

## Design
Eight four-byte integers represent simulated memory blocks, not actual heap allocations. Block i is at base + 4*i. Both programs validate before accessing the array, update a running occupied count only on successful changes, and verify the count by summing the final array. The assembly uses r12 for remaining operations/output index, r13 for occupied count and r14 for array base. These callee-saved registers are preserved across library calls. Three pushes align the stack before calls.

## Tests
See test_results.txt for captured outputs and exit statuses from both implementations.

## Group Members and Division of Work
- **Marquise Grant – Technical Documentation:** Created the project report, documented the program design, memory representation, implementation, and testing results.
- **Nick McGranahan – Software Development:** Developed the C and x86-64 Assembly implementations of the Fixed-Block Memory Allocator Simulator.
- **Ayden Gernatt – Testing and Debugging:** Identified and debugged program errors and helped verify program functionality.
