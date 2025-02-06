#include <stdio.h>
#include "b.h"

void functionA(void) {
    printf("Fonction A appelée\n");
    functionB();
}

int main(void) {
    functionA();
    return 0;
}
