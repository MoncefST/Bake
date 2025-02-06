public class Main {
    private ClasseA a;
    private ClasseB b;
    private ClasseC c;

    public Main() {
        this.a = new ClasseA(b);
        this.b = new ClasseB(a);
        this.c = new ClasseC(a,b);
    }

    public static void main(String[] args) {
        Main m = new Main();
        System.out.println("Ceci est un test de dépendences circulaires");
    }
}
