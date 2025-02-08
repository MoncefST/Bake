package fr.monlouyan.bakefile;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Paths;
import java.util.*;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import java.util.stream.Collectors;

public class BakefileParser {
    /**
     * Nom du fichier Bakefile à parser (donc Bakefile...).
     */
    private String filename;
    
    /**
     * Regex pour détecter les targets et leurs dépendances.
     * Format : "nom : dépendance1 dépendance2"
     */
    private static final Pattern TARGET_PATTERN = Pattern.compile("^(\\S+)\\s*:\\s*([^#]*?)\\s*(?:#.*)?$");

    /**
     * Regex pour détecter les lignes de commande associées à une target.
     * Format : "    gcc -o program program.c" (ligne indentée)
     */
    private static final Pattern COMMAND_PATTERN = Pattern.compile("^\\t(.+)$");

    /**
     * Regex pour détecter les définitions de variables.
     * Format : "FLAGS = -ansi -pedantic"
     */
    private static final Pattern VARIABLE_PATTERN = Pattern.compile("^(\\w+)\\s*=\\s*([^#]*?)\\s*(?:#.*)?$");

    /**
     * Regex pour détecter les déclarations .PHONY
     * Format : ".PHONY: clean all"
     */
    private static final Pattern PHONY_PATTERN = Pattern.compile("^\\.PHONY:\\s*([^#]*?)\\s*(?:#.*)?$");

    /**
     * Première cible trouvée dans le fichier Bakefile.
     */
    private static String firstTarget;

    /**
     * Stocke les variables définies dans le Bakefile.
     */
    private Map<String, String> variables = new HashMap<>();
    
    public BakefileParser(String filename) {
        this.filename = filename;
        firstTarget = null;
    }

    private List<String> splitDependencies(String depStr) {
        if (depStr == null || depStr.trim().isEmpty()) {
            return new ArrayList<>();
        }
        
        // Remplacer les variables avant de split
        String resolvedStr = replaceVariables(depStr.trim());
        
        // Split sur un ou plusieurs espaces et filtrer les chaînes vides
        return Arrays.stream(resolvedStr.split("\\s+"))
                    .map(String::trim)
                    .filter(s -> !s.isEmpty())
                    .collect(Collectors.toList());
    }

    public List<Rule> parse() {
        List<Rule> rules = new ArrayList<>();
        Set<String> phonyTargets = new HashSet<>();
    
        if (!Files.exists(Paths.get(filename))) {
            System.out.println("*** No targets specified and no makefile found.  Stop.");
            System.exit(1);
        }       
    
        try {
            List<String> lines = Files.readAllLines(Paths.get(filename));
            String currentTarget = null;
            List<String> dependencies = new ArrayList<>();
            List<String> commands = new ArrayList<>();
            int lineNumber = 0;
    
            for (String line : lines) {
                lineNumber++;

                Matcher varMatcher = VARIABLE_PATTERN.matcher(line);
                Matcher targetMatcher = TARGET_PATTERN.matcher(line);
                Matcher commandMatcher = COMMAND_PATTERN.matcher(line);
                Matcher phonyMatcher = PHONY_PATTERN.matcher(line);

                if (line.trim().isEmpty()) {
                    continue;
                }

                if (line.matches("^ +.*$")) {
                    System.err.println(filename + ":" + lineNumber + ": *** missing separator.  Stop.");
                    System.exit(1);
                }
                
                if (phonyMatcher.matches()) {
                    // Ajouter les cibles .PHONY à l'ensemble des cibles phony
                    String[] phonies = phonyMatcher.group(1).trim().split("\\s+");
                    Collections.addAll(phonyTargets, phonies);
                    continue;
                }
                
                if (varMatcher.matches()) {
                    variables.put(varMatcher.group(1), varMatcher.group(2).trim());
                } else if (targetMatcher.matches()) {
                    if (currentTarget != null) {
                        String resolvedTarget = replaceVariables(currentTarget.trim());
                        rules.add(new Rule(
                            resolvedTarget,
                            splitDependencies(dependencies.stream()
                                .collect(Collectors.joining(" "))),
                            replaceVariablesInList(commands),
                            phonyTargets.contains(resolvedTarget)
                        ));
                        
                        // Ne définir firstTarget que si ce n'est pas une cible .PHONY
                        if (firstTarget == null && !phonyTargets.contains(resolvedTarget)) {
                            firstTarget = resolvedTarget;
                        }
                    }
    
                    currentTarget = targetMatcher.group(1);
                    String depStr = targetMatcher.group(2);
                    dependencies = splitDependencies(depStr);
                    commands = new ArrayList<>();
                } else if (commandMatcher.matches()) {
                    commands.add(commandMatcher.group(1));
                }
            }
    
            if (currentTarget != null) {
                String resolvedTarget = replaceVariables(currentTarget.trim());
                rules.add(new Rule(
                    resolvedTarget,
                    replaceVariablesInList(dependencies),
                    replaceVariablesInList(commands),
                    phonyTargets.contains(resolvedTarget)
                ));
                
                // Vérifier une dernière fois pour firstTarget
                if (firstTarget == null && !phonyTargets.contains(resolvedTarget)) {
                    firstTarget = resolvedTarget;
                }
            }
    
        } catch (IOException e) {
            e.printStackTrace();
        }
        return rules;
    }

    private String replaceVariables(String input) {
        if (input == null) return null;
        String result = input;
        boolean replaced;
        do {
            replaced = false;
            for (Map.Entry<String, String> entry : variables.entrySet()) {
                String key = "$(" + entry.getKey() + ")";
                if (result.contains(key)) {
                    // Préserver les espaces dans les valeurs des variables
                    result = result.replace(key, entry.getValue());
                    replaced = true;
                }
            }
        } while (replaced);
        return result.trim();
    }

    private List<String> replaceVariablesInList(List<String> items) {
        List<String> resolved = new ArrayList<>();
        for (String item : items) {
            resolved.add(replaceVariables(item));
        }
        return resolved;
    }

    /**
     * Permet de récupérer la première cible trouvée dans le fichier Bakefile.
     * @return La première cible trouvée
     */
    public static String getFirstTarget() { 
        return firstTarget; 
    }
}