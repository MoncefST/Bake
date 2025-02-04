package fr.monlouyan.bakefile;

/**
 * Classe principale du programme
 * 
 * @version 1.0
 * @author Moncef STITI
 * @date 03/02/2025
 */
public class Main{

    /**
     * Méthode principale du programme
     * 
     * @param args Les arguments passés en ligne de commande
     * @return void
     */
    public static void main(String[] args){
        System.out.println("Bakefile v1.0");
        BakeCLI cli = new BakeCLI(args);
        BakeEngine engine = new BakeEngine(cli);
        engine.run();
    }
}