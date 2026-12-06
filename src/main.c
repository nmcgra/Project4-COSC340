#include <stdio.h>

#define BLOCK_COUNT 8
#define MAX_OPERATIONS 20

int main(void)
{
    int blocks[BLOCK_COUNT] = {0};
    int occupied = 0;
    long operations, code, index;

    puts("Enter number of operations (1-20):");
    if (scanf("%ld", &operations) != 1 || operations < 1 || operations > MAX_OPERATIONS) {
        puts("INVALID INPUT");
        return 1;
    }

    for (int i = 0; i < operations; i++) {
        puts("Enter operation and block index:");
        if (scanf("%ld %ld", &code, &index) != 2 ||
            (code != 1 && code != 2) || index < 0 || index >= BLOCK_COUNT) {
            puts("INVALID INPUT");
            return 1;
        }

        if (code == 1) {
            if (blocks[index] == 1) {
                puts("ALREADY ALLOCATED");
            } else {
                blocks[index] = 1;
                occupied++;
                puts("SUCCESS");
            }
        } else {
            if (blocks[index] == 0) {
                puts("ALREADY FREE");
            } else {
                blocks[index] = 0;
                occupied--;
                puts("SUCCESS");
            }
        }
    }

    // Independently verify the running count.
    int verified_count = 0;
    for (int i = 0; i < BLOCK_COUNT; i++)
        verified_count += blocks[i];

    if (verified_count != occupied) {
        puts("COUNT MISMATCH");
        return 1;
    }

    printf("Occupied count: %d\n", occupied);
    printf("Block states:");
    for (int i = 0; i < BLOCK_COUNT; i++)
        printf(" %d", blocks[i]);
    puts("");
    return 0;
}
