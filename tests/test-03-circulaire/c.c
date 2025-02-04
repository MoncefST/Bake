#include <stdio.h>
#include "a.h"

void functionC() {
    printf("Function C called\n");
    functionA();  // Appelle une fonction de a.c -> dépendance circulaire
}
