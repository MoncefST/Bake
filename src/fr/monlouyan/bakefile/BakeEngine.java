package fr.monlouyan.bakefile;

import java.util.List;

public class BakeEngine {
    private BakefileParser parser;
    private DependencyResolver resolver;
    private CommandExecutor executor;
    
    public BakeEngine() {
        this.parser = new BakefileParser("Bakefile");
        this.resolver = new DependencyResolver(BakeCLI.isDebug());
    }
    
    public void run() {
        List<Rule> rules = parser.parse();
        List<Rule> rulesToBuild = resolver.resolve(rules, BakeCLI.getTargets());
        this.executor = new CommandExecutor(BakeCLI.isDebug(), resolver.isCircular());
        
        for (Rule rule : rulesToBuild) {
            executor.execute(rule);
        }
    }
}
