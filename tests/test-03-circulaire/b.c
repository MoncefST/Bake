#include <stdio.h>
#include "c.h"

void functionB() {
    printf("Function B called\n");
    functionC();  // Appelle une fonction de c.c
}
