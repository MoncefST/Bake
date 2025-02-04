package fr.monlouyan.bakefile;

import java.io.File;
import java.util.List;

public class Target {
    private String name;
    private List<String> dependencies;
    private String command;
    
    public Target(String name, List<String> dependencies, String command) {
        this.name = name;
        this.dependencies = dependencies;
        this.command = command;
    }
    
    public boolean needsUpdate() {
        File targetFile = new File(name);
        if (!targetFile.exists()) return true;
        long lastModified = targetFile.lastModified();
        for (String dep : dependencies) {
            File depFile = new File(dep);
            if (depFile.exists() && depFile.lastModified() > lastModified) return true;
        }
        return false;
    }
    
    public String getCommand() { return command; }
    public String getName() { return name; }
}