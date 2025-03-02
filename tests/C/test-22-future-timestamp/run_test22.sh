#!/bin/bash

# Script de test pour comparer bake et make
# Test 22 - Gestion des timestamps dans le futur

# Création du répertoire de logs s'il n'existe pas
mkdir -p logs

# Fichier de log avec timestamp pour éviter les écrasements
LOG_FILE="logs/test22_$(date +%Y%m%d_%H%M%S).log"

echo "=================================" | tee -a "$LOG_FILE"
echo "Test 22 - Gestion des timestamps dans le futur" | tee -a "$LOG_FILE"
echo "=================================" | tee -a "$LOG_FILE"
echo "" | tee -a "$LOG_FILE"

# Nettoyage préalable pour s'assurer qu'on part de zéro
echo "Nettoyage préalable..." | tee -a "$LOG_FILE"
# Pour make, supprimer l'exécutable
cd make
rm -f main 2>/dev/null
cd ..

# Pour bake, supprimer l'exécutable
cd bake
rm -f main 2>/dev/null
cd ..
echo "Nettoyage terminé." | tee -a "$LOG_FILE"
echo "" | tee -a "$LOG_FILE"

# Préparation des fichiers pour le test
echo "Préparation du test avec des timestamps dans le futur..." | tee -a "$LOG_FILE"

# Pour make
cd make
echo "Compilation initiale avec make..." | tee -a "../$LOG_FILE"
make 2>&1 | tee -a "../$LOG_FILE"

# Modification du timestamp du fichier main.c pour le mettre dans le futur (+ 1 jour)
FUTURE_TIMESTAMP=$(date -d "+1 day" "+%Y%m%d%H%M.%S" 2>/dev/null || date -v+1d "+%Y%m%d%H%M.%S")
touch -t $FUTURE_TIMESTAMP main.c
echo "Timestamp du fichier source main.c dans make modifié vers le futur: $(date -r main.c)" | tee -a "../$LOG_FILE"
cd ..

# Pour bake
cd bake
echo "Compilation initiale avec bake..." | tee -a "../$LOG_FILE"
java -cp bakefile.jar fr.monlouyan.bakefile.Main 2>&1 | tee -a "../$LOG_FILE"

# Modification du timestamp du fichier main.c pour le mettre dans le futur (+ 1 jour)
touch -t $FUTURE_TIMESTAMP main.c
echo "Timestamp du fichier source main.c dans bake modifié vers le futur: $(date -r main.c)" | tee -a "../$LOG_FILE"
cd ..

echo "" | tee -a "$LOG_FILE"

# Test avec make
echo "=================================" | tee -a "$LOG_FILE"
echo "Exécution de MAKE avec un fichier source ayant un timestamp dans le futur:" | tee -a "$LOG_FILE"
echo "=================================" | tee -a "$LOG_FILE"
cd make
# Enregistrer le timestamp actuel de l'exécutable
MAKE_EXEC_TIME_BEFORE=$(stat -c %Y "main" 2>/dev/null || stat -f %m "main")

echo "$ make" | tee -a "../$LOG_FILE"
make 2>&1 | tee -a "../$LOG_FILE"
MAKE_EXIT_CODE=$?
echo "" | tee -a "../$LOG_FILE"
echo "Code de sortie: $MAKE_EXIT_CODE" | tee -a "../$LOG_FILE"

# Vérifier si l'exécutable a été reconstruit
MAKE_EXEC_TIME_AFTER=$(stat -c %Y "main" 2>/dev/null || stat -f %m "main")
if [ "$MAKE_EXEC_TIME_AFTER" -ne "$MAKE_EXEC_TIME_BEFORE" ]; then
    echo "✅ make: L'exécutable a été reconstruit (avec un timestamp source dans le futur)" | tee -a "../$LOG_FILE"
    echo "Nouveau timestamp de l'exécutable: $(date -r main)" | tee -a "../$LOG_FILE"
else
    echo "❌ make: L'exécutable n'a PAS été reconstruit malgré un timestamp source dans le futur" | tee -a "../$LOG_FILE"
fi
cd ..

echo "" | tee -a "$LOG_FILE"

# Test avec bake
echo "=================================" | tee -a "$LOG_FILE"
echo "Exécution de BAKE avec un fichier source ayant un timestamp dans le futur:" | tee -a "$LOG_FILE"
echo "=================================" | tee -a "$LOG_FILE"
cd bake
# Enregistrer le timestamp actuel de l'exécutable
BAKE_EXEC_TIME_BEFORE=$(stat -c %Y "main" 2>/dev/null || stat -f %m "main")

echo "$ java -cp bakefile.jar fr.monlouyan.bakefile.Main" | tee -a "../$LOG_FILE"
java -cp bakefile.jar fr.monlouyan.bakefile.Main 2>&1 | tee -a "../$LOG_FILE"
BAKE_EXIT_CODE=$?
echo "" | tee -a "../$LOG_FILE"
echo "Code de sortie: $BAKE_EXIT_CODE" | tee -a "../$LOG_FILE"

# Vérifier si l'exécutable a été reconstruit
BAKE_EXEC_TIME_AFTER=$(stat -c %Y "main" 2>/dev/null || stat -f %m "main")
if [ "$BAKE_EXEC_TIME_AFTER" -ne "$BAKE_EXEC_TIME_BEFORE" ]; then
    echo "✅ bake: L'exécutable a été reconstruit (avec un timestamp source dans le futur)" | tee -a "../$LOG_FILE"
    echo "Nouveau timestamp de l'exécutable: $(date -r main)" | tee -a "../$LOG_FILE"
else
    echo "❌ bake: L'exécutable n'a PAS été reconstruit malgré un timestamp source dans le futur" | tee -a "../$LOG_FILE"
fi
cd ..

# Résumé des résultats
echo "" | tee -a "$LOG_FILE"
echo "=================================" | tee -a "$LOG_FILE"
echo "RÉSUMÉ:" | tee -a "$LOG_FILE"
echo "=================================" | tee -a "$LOG_FILE"

if [ "$MAKE_EXEC_TIME_AFTER" -ne "$MAKE_EXEC_TIME_BEFORE" ] && [ "$BAKE_EXEC_TIME_AFTER" -ne "$BAKE_EXEC_TIME_BEFORE" ]; then
    echo "✅ Les deux outils ont reconstruit l'exécutable face à un timestamp source dans le futur" | tee -a "$LOG_FILE"
elif [ "$MAKE_EXEC_TIME_AFTER" -eq "$MAKE_EXEC_TIME_BEFORE" ] && [ "$BAKE_EXEC_TIME_AFTER" -eq "$BAKE_EXEC_TIME_BEFORE" ]; then
    echo "❌ Les deux outils n'ont pas reconstruit l'exécutable malgré un timestamp source dans le futur" | tee -a "$LOG_FILE"
else
    echo "⚠️ Comportement différent entre make et bake:" | tee -a "$LOG_FILE"
    echo "  - make: $([ "$MAKE_EXEC_TIME_AFTER" -ne "$MAKE_EXEC_TIME_BEFORE" ] && echo '✅ A reconstruit' || echo '❌ N'"'"'a pas reconstruit')" | tee -a "$LOG_FILE"
    echo "  - bake: $([ "$BAKE_EXEC_TIME_AFTER" -ne "$BAKE_EXEC_TIME_BEFORE" ] && echo '✅ A reconstruit' || echo '❌ N'"'"'a pas reconstruit')" | tee -a "$LOG_FILE"
fi

echo "" | tee -a "$LOG_FILE"
echo "Test terminé. Résultats enregistrés dans: $LOG_FILE" | tee -a "$LOG_FILE"