#!/bin/bash

# Script de test pour comparer bake et make
# Test 22 - Gestion des timestamps dans le futur
# À placer dans le répertoire test-22-future-timestamp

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

# Enregistrons le timestamp de l'exécutable make après compilation initiale
MAKE_INITIAL_TIMESTAMP=$(stat -c %Y "main" 2>/dev/null || stat -f %m "main")
echo "Timestamp initial de l'exécutable make: $(date -r main)" | tee -a "../$LOG_FILE"

# Modification du timestamp du fichier main.c pour le mettre dans le futur (+ 1 jour)
# Utilisation de la syntaxe compatible avec macOS
if [[ "$OSTYPE" == "darwin"* ]]; then
    # macOS
    FUTURE_TIMESTAMP=$(date -v+1d "+%Y%m%d%H%M.%S")
else
    # Linux et autres
    FUTURE_TIMESTAMP=$(date -d "+1 day" "+%Y%m%d%H%M.%S")
fi
touch -t $FUTURE_TIMESTAMP main.c
echo "Timestamp du fichier source main.c dans make modifié vers le futur: $(date -r main.c)" | tee -a "../$LOG_FILE"
cd ..

# Pour bake
cd bake
echo "Compilation initiale avec bake..." | tee -a "../$LOG_FILE"
java -cp bakefile.jar fr.monlouyan.bakefile.Main 2>&1 | tee -a "../$LOG_FILE"

# Enregistrons le timestamp de l'exécutable bake après compilation initiale
BAKE_INITIAL_TIMESTAMP=$(stat -c %Y "main" 2>/dev/null || stat -f %m "main")
echo "Timestamp initial de l'exécutable bake: $(date -r main)" | tee -a "../$LOG_FILE"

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

# On va aussi enregistrer la sortie de make dans un fichier temporaire
# pour détecter si gcc a été exécuté
MAKE_OUTPUT_FILE=$(mktemp)
echo "$ make" | tee -a "../$LOG_FILE"
make 2>&1 | tee "$MAKE_OUTPUT_FILE" | tee -a "../$LOG_FILE"
MAKE_EXIT_CODE=$?
echo "" | tee -a "../$LOG_FILE"
echo "Code de sortie: $MAKE_EXIT_CODE" | tee -a "../$LOG_FILE"

# Vérifier si l'exécutable a été reconstruit
# On peut aussi vérifier si "gcc" apparaît dans la sortie de make
MAKE_EXEC_TIME_AFTER=$(stat -c %Y "main" 2>/dev/null || stat -f %m "main")
if grep -q "gcc -o main" "$MAKE_OUTPUT_FILE" || [ "$MAKE_EXEC_TIME_AFTER" -ne "$MAKE_INITIAL_TIMESTAMP" ]; then
    echo "✅ make: L'exécutable a été reconstruit (avec un timestamp source dans le futur)" | tee -a "../$LOG_FILE"
    echo "Nouveau timestamp de l'exécutable: $(date -r main)" | tee -a "../$LOG_FILE"
else
    echo "❌ make: L'exécutable n'a PAS été reconstruit malgré un timestamp source dans le futur" | tee -a "../$LOG_FILE"
fi
rm -f "$MAKE_OUTPUT_FILE"
cd ..

echo "" | tee -a "$LOG_FILE"

# Test avec bake
echo "=================================" | tee -a "$LOG_FILE"
echo "Exécution de BAKE avec un fichier source ayant un timestamp dans le futur:" | tee -a "$LOG_FILE"
echo "=================================" | tee -a "$LOG_FILE"
cd bake

# On va aussi enregistrer la sortie de bake dans un fichier temporaire
# pour détecter si gcc a été exécuté
BAKE_OUTPUT_FILE=$(mktemp)
echo "$ java -cp bakefile.jar fr.monlouyan.bakefile.Main" | tee -a "../$LOG_FILE"
java -cp bakefile.jar fr.monlouyan.bakefile.Main 2>&1 | tee "$BAKE_OUTPUT_FILE" | tee -a "../$LOG_FILE"
BAKE_EXIT_CODE=$?
echo "" | tee -a "../$LOG_FILE"
echo "Code de sortie: $BAKE_EXIT_CODE" | tee -a "../$LOG_FILE"

# Vérifier si l'exécutable a été reconstruit
# On peut aussi vérifier si "gcc" apparaît dans la sortie de bake
BAKE_EXEC_TIME_AFTER=$(stat -c %Y "main" 2>/dev/null || stat -f %m "main")
if grep -q "gcc -o main" "$BAKE_OUTPUT_FILE" || [ "$BAKE_EXEC_TIME_AFTER" -ne "$BAKE_INITIAL_TIMESTAMP" ]; then
    echo "✅ bake: L'exécutable a été reconstruit (avec un timestamp source dans le futur)" | tee -a "../$LOG_FILE"
    echo "Nouveau timestamp de l'exécutable: $(date -r main)" | tee -a "../$LOG_FILE"
else
    echo "❌ bake: L'exécutable n'a PAS été reconstruit malgré un timestamp source dans le futur" | tee -a "../$LOG_FILE"
fi
rm -f "$BAKE_OUTPUT_FILE"
cd ..

# Vérification plus fiable du comportement de make et bake
MAKE_REBUILT=$(grep -q "gcc -o main" "$MAKE_OUTPUT_FILE" 2>/dev/null || [ "$MAKE_EXEC_TIME_AFTER" -ne "$MAKE_INITIAL_TIMESTAMP" ] && echo "true" || echo "false")
BAKE_REBUILT=$(grep -q "gcc -o main" "$BAKE_OUTPUT_FILE" 2>/dev/null || [ "$BAKE_EXEC_TIME_AFTER" -ne "$BAKE_INITIAL_TIMESTAMP" ] && echo "true" || echo "false")

echo "" | tee -a "$LOG_FILE"
echo "Test terminé. Résultats enregistrés dans: $LOG_FILE" | tee -a "$LOG_FILE"