#!/bin/bash

# Script de test pour comparer bake et make
# Test 04 - Compilation quand le code source a été modifié

# Création du répertoire de logs s'il n'existe pas
mkdir -p logs

# Fichier de log avec timestamp pour éviter les écrasements
LOG_FILE="logs/test04_$(date +%Y%m%d_%H%M%S).log"

echo "=================================" | tee -a "$LOG_FILE"
echo "Test 04 - Compilation quand le code source a été modifié" | tee -a "$LOG_FILE"
echo "=================================" | tee -a "$LOG_FILE"
echo "" | tee -a "$LOG_FILE"

# Préparation du test - S'assurer que les exécutables existent dans les deux répertoires
echo "Préparation du test..." | tee -a "$LOG_FILE"

# Pour make
cd make
if [ ! -f "main" ]; then
    echo "Création de l'exécutable initial dans le répertoire make..." | tee -a "../$LOG_FILE"
    make 2>&1 | tee -a "../$LOG_FILE"
fi

# Enregistrer la date de modification de l'exécutable make
MAKE_EXEC_TIME_BEFORE=$(stat -c %Y "main" 2>/dev/null || stat -f %m "main")
echo "Date de modification initiale (make): $(date -r $MAKE_EXEC_TIME_BEFORE)" | tee -a "../$LOG_FILE"

# Modifier le fichier source make
echo "Modification du fichier source make.c..." | tee -a "../$LOG_FILE"
echo "// Modification pour test" >> main.c
touch -m main.c
cd ..

# Pour bake
cd bake
if [ ! -f "main" ]; then
    echo "Création de l'exécutable initial dans le répertoire bake..." | tee -a "../$LOG_FILE"
    java -cp bakefile.jar fr.monlouyan.bakefile.Main 2>&1 | tee -a "../$LOG_FILE"
fi

# Enregistrer la date de modification de l'exécutable bake
BAKE_EXEC_TIME_BEFORE=$(stat -c %Y "main" 2>/dev/null || stat -f %m "main")
echo "Date de modification initiale (bake): $(date -r $BAKE_EXEC_TIME_BEFORE)" | tee -a "../$LOG_FILE"

# Modifier le fichier source bake
echo "Modification du fichier source bake.c..." | tee -a "../$LOG_FILE"
echo "// Modification pour test" >> main.c
touch -m main.c
cd ..

echo "" | tee -a "$LOG_FILE"

# Test avec make
echo "=================================" | tee -a "$LOG_FILE"
echo "Exécution de MAKE après modification du code source:" | tee -a "$LOG_FILE"
echo "=================================" | tee -a "$LOG_FILE"
cd make
echo "$ make" | tee -a "../$LOG_FILE"
make 2>&1 | tee -a "../$LOG_FILE"
MAKE_EXIT_CODE=$?
echo "" | tee -a "../$LOG_FILE"
echo "Code de sortie: $MAKE_EXIT_CODE" | tee -a "../$LOG_FILE"

# Vérifier si l'exécutable a été reconstruit
MAKE_EXEC_TIME_AFTER=$(stat -c %Y "main" 2>/dev/null || stat -f %m "main")
if [ "$MAKE_EXEC_TIME_AFTER" -ne "$MAKE_EXEC_TIME_BEFORE" ]; then
    echo "✅ make: L'exécutable a été reconstruit (comportement correct)" | tee -a "../$LOG_FILE"
    echo "Nouvelle date de modification: $(date -r $MAKE_EXEC_TIME_AFTER)" | tee -a "../$LOG_FILE"
else
    echo "❌ make: L'exécutable n'a PAS été reconstruit alors que le code source a changé" | tee -a "../$LOG_FILE"
fi
cd ..

echo "" | tee -a "$LOG_FILE"

# Test avec bake
echo "=================================" | tee -a "$LOG_FILE"
echo "Exécution de BAKE après modification du code source:" | tee -a "$LOG_FILE"
echo "=================================" | tee -a "$LOG_FILE"
cd bake
echo "$ java -cp bakefile.jar fr.monlouyan.bakefile.Main" | tee -a "../$LOG_FILE"
java -cp bakefile.jar fr.monlouyan.bakefile.Main 2>&1 | tee -a "../$LOG_FILE"
BAKE_EXIT_CODE=$?
echo "" | tee -a "../$LOG_FILE"
echo "Code de sortie: $BAKE_EXIT_CODE" | tee -a "../$LOG_FILE"

# Vérifier si l'exécutable a été reconstruit
BAKE_EXEC_TIME_AFTER=$(stat -c %Y "main" 2>/dev/null || stat -f %m "main")
if [ "$BAKE_EXEC_TIME_AFTER" -ne "$BAKE_EXEC_TIME_BEFORE" ]; then
    echo "✅ bake: L'exécutable a été reconstruit (comportement correct)" | tee -a "../$LOG_FILE"
    echo "Nouvelle date de modification: $(date -r $BAKE_EXEC_TIME_AFTER)" | tee -a "../$LOG_FILE"
else
    echo "❌ bake: L'exécutable n'a PAS été reconstruit alors que le code source a changé" | tee -a "../$LOG_FILE"
fi
cd ..

# Résumé des résultats
echo "" | tee -a "$LOG_FILE"
echo "=================================" | tee -a "$LOG_FILE"
echo "RÉSUMÉ:" | tee -a "$LOG_FILE"
echo "=================================" | tee -a "$LOG_FILE"

if [ "$MAKE_EXEC_TIME_AFTER" -ne "$MAKE_EXEC_TIME_BEFORE" ] && [ "$BAKE_EXEC_TIME_AFTER" -ne "$BAKE_EXEC_TIME_BEFORE" ]; then
    echo "✅ Les deux outils ont correctement reconstruit l'exécutable après modification du code source" | tee -a "$LOG_FILE"
elif [ "$MAKE_EXEC_TIME_AFTER" -eq "$MAKE_EXEC_TIME_BEFORE" ] && [ "$BAKE_EXEC_TIME_AFTER" -eq "$BAKE_EXEC_TIME_BEFORE" ]; then
    echo "❌ Les deux outils n'ont pas reconstruit l'exécutable alors que le code source a été modifié" | tee -a "$LOG_FILE"
else
    echo "⚠️ Comportement différent entre make et bake:" | tee -a "$LOG_FILE"
    echo "  - make: $([ "$MAKE_EXEC_TIME_AFTER" -ne "$MAKE_EXEC_TIME_BEFORE" ] && echo '✅ Correct (a reconstruit)' || echo '❌ Incorrect (n'"'"'a pas reconstruit)')" | tee -a "$LOG_FILE"
    echo "  - bake: $([ "$BAKE_EXEC_TIME_AFTER" -ne "$BAKE_EXEC_TIME_BEFORE" ] && echo '✅ Correct (a reconstruit)' || echo '❌ Incorrect (n'"'"'a pas reconstruit)')" | tee -a "$LOG_FILE"
fi

echo "" | tee -a "$LOG_FILE"
echo "Test terminé. Résultats enregistrés dans: $LOG_FILE" | tee -a "$LOG_FILE"