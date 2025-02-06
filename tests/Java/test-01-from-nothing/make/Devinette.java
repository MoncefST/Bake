import java.util.Scanner;
import java.util.Random;

public class Devinette {
    public static void main(String[] args) {
        Scanner scanner = new Scanner(System.in);
        Random random = new Random();
        int nombreMystere = random.nextInt(100) + 1; // Nombre entre 1 et 100
        int essais = 5;
        boolean gagne = false;

        System.out.println("Bienvenue dans le jeu de devinette !");
        System.out.println("Essayez de deviner le nombre mystère entre 1 et 100. Vous avez " + essais + " tentatives.");

        for (int i = 0; i < essais; i++) {
            System.out.print("Entrez votre tentative : ");
            int tentative = scanner.nextInt();
            
            if (tentative == nombreMystere) {
                System.out.println("Bravo ! Vous avez trouvé le nombre mystère.");
                gagne = true;
                break;
            } else if (tentative < nombreMystere) {
                System.out.println("Trop bas ! Essayez encore.");
            } else {
                System.out.println("Trop haut ! Essayez encore.");
            }
        }
        
        if (!gagne) {
            System.out.println("Dommage ! Le nombre mystère était : " + nombreMystere);
        }
        
        scanner.close();
    }
}
