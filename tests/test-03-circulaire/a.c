#include <stdio.h>
#include "b.h"

void functionA() {
    printf("Function A called\n");
    functionB();  // Appelle une fonction de b.c
}

int main() {
    functionA();
    return 0;
}
