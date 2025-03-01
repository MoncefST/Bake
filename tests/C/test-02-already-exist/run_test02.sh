#!/bin/bash

# Script de test pour comparer bake et make dans le test n°2 - Compilation quand l'exécutable existe déjà

# Création du répertoire de logs s'il n'existe pas
mkdir -p logs

# Fichier de log avec timestamp pour éviter les écrasements
LOG_FILE="logs/test02_$(date +%Y%m%d_%H%M%S).log"

echo "=================================" | tee -a "$LOG_FILE"
echo "Test 02 - Compilation quand l'exécutable existe déjà" | tee -a "$LOG_FILE"
echo "=================================" | tee -a "$LOG_FILE"
echo "" | tee -a "$LOG_FILE"

# Préparation du test - S'assurer que les exécutables existent dans les deux répertoires
echo "Préparation du test..." | tee -a "$LOG_FILE"

# Pour make
cd make
if [ ! -f "main" ]; then
    echo "Création de l'exécutable dans le répertoire make..." | tee -a "../$LOG_FILE"
    make 2>&1 | tee -a "../$LOG_FILE"
else
    echo "L'exécutable existe déjà dans le répertoire make" | tee -a "../$LOG_FILE"
fi

# Enregistrer la date de modification de l'exécutable make
MAKE_EXEC_TIME=$(stat -c %Y "main" 2>/dev/null || stat -f %m "main")
echo "Date de modification initiale (make): $(date -r $MAKE_EXEC_TIME)" | tee -a "../$LOG_FILE"
cd ..

# Pour bake
cd bake
if [ ! -f "main" ]; then
    echo "Création de l'exécutable dans le répertoire bake..." | tee -a "../$LOG_FILE"
    java -cp bakefile.jar fr.monlouyan.bakefile.Main 2>&1 | tee -a "../$LOG_FILE"
else
    echo "L'exécutable existe déjà dans le répertoire bake" | tee -a "../$LOG_FILE"
fi

# Enregistrer la date de modification de l'exécutable bake
BAKE_EXEC_TIME=$(stat -c %Y "main" 2>/dev/null || stat -f %m "main")
echo "Date de modification initiale (bake): $(date -r $BAKE_EXEC_TIME)" | tee -a "../$LOG_FILE"
cd ..

echo "" | tee -a "$LOG_FILE"

# Test avec make
echo "=================================" | tee -a "$LOG_FILE"
echo "Exécution de MAKE quand l'exécutable existe déjà:" | tee -a "$LOG_FILE"
echo "=================================" | tee -a "$LOG_FILE"
cd make
echo "$ make" | tee -a "../$LOG_FILE"
make 2>&1 | tee -a "../$LOG_FILE"
MAKE_EXIT_CODE=$?
echo "" | tee -a "../$LOG_FILE"
echo "Code de sortie: $MAKE_EXIT_CODE" | tee -a "../$LOG_FILE"

# Vérifier si l'exécutable a été reconstruit ou non
NEW_MAKE_EXEC_TIME=$(stat -c %Y "main" 2>/dev/null || stat -f %m "main")
if [ "$NEW_MAKE_EXEC_TIME" -eq "$MAKE_EXEC_TIME" ]; then
    echo "✅ make: L'exécutable n'a PAS été reconstruit (comportement correct)" | tee -a "../$LOG_FILE"
else
    echo "❌ make: L'exécutable a été reconstruit alors qu'il n'a pas changé" | tee -a "../$LOG_FILE"
    echo "Nouvelle date de modification: $(date -r $NEW_MAKE_EXEC_TIME)" | tee -a "../$LOG_FILE"
fi
cd ..

echo "" | tee -a "$LOG_FILE"

# Test avec bake
echo "=================================" | tee -a "$LOG_FILE"
echo "Exécution de BAKE quand l'exécutable existe déjà:" | tee -a "$LOG_FILE"
echo "=================================" | tee -a "$LOG_FILE"
cd bake
echo "$ java -cp bakefile.jar fr.monlouyan.bakefile.Main" | tee -a "../$LOG_FILE"
java -cp bakefile.jar fr.monlouyan.bakefile.Main 2>&1 | tee -a "../$LOG_FILE"
BAKE_EXIT_CODE=$?
echo "" | tee -a "../$LOG_FILE"
echo "Code de sortie: $BAKE_EXIT_CODE" | tee -a "../$LOG_FILE"

# Vérifier si l'exécutable a été reconstruit ou non
NEW_BAKE_EXEC_TIME=$(stat -c %Y "main" 2>/dev/null || stat -f %m "main")
if [ "$NEW_BAKE_EXEC_TIME" -eq "$BAKE_EXEC_TIME" ]; then
    echo "✅ bake: L'exécutable n'a PAS été reconstruit (comportement correct)" | tee -a "../$LOG_FILE"
else
    echo "❌ bake: L'exécutable a été reconstruit alors qu'il n'a pas changé" | tee -a "../$LOG_FILE"
    echo "Nouvelle date de modification: $(date -r $NEW_BAKE_EXEC_TIME)" | tee -a "../$LOG_FILE"
fi
cd ..

# Résumé des résultats
echo "" | tee -a "$LOG_FILE"
echo "=================================" | tee -a "$LOG_FILE"
echo "RÉSUMÉ:" | tee -a "$LOG_FILE"
echo "=================================" | tee -a "$LOG_FILE"

if [ "$NEW_MAKE_EXEC_TIME" -eq "$MAKE_EXEC_TIME" ] && [ "$NEW_BAKE_EXEC_TIME" -eq "$BAKE_EXEC_TIME" ]; then
    echo "✅ Les deux outils ont correctement évité de reconstruire l'exécutable inchangé" | tee -a "$LOG_FILE"
elif [ "$NEW_MAKE_EXEC_TIME" -ne "$MAKE_EXEC_TIME" ] && [ "$NEW_BAKE_EXEC_TIME" -ne "$BAKE_EXEC_TIME" ]; then
    echo "❌ Les deux outils ont reconstruit l'exécutable alors que rien n'a changé" | tee -a "$LOG_FILE"
else
    echo "⚠️ Comportement différent entre make et bake:" | tee -a "$LOG_FILE"
    echo "  - make: $([ "$NEW_MAKE_EXEC_TIME" -eq "$MAKE_EXEC_TIME" ] && echo '✅ Correct (pas de reconstruction)' || echo '❌ Incorrect (a reconstruit)')" | tee -a "$LOG_FILE"
    echo "  - bake: $([ "$NEW_BAKE_EXEC_TIME" -eq "$BAKE_EXEC_TIME" ] && echo '✅ Correct (pas de reconstruction)' || echo '❌ Incorrect (a reconstruit)')" | tee -a "$LOG_FILE"
fi

echo "" | tee -a "$LOG_FILE"
echo "Test terminé. Résultats enregistrés dans: $LOG_FILE" | tee -a "$LOG_FILE"