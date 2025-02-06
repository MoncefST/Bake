main: ClasseA ClasseB ClasseC Main.java
	javac Main.java

ClasseA: ClasseB
	javac ClasseA.java

ClasseB: ClasseA
	javac ClasseB.java

ClasseC: ClasseB ClasseA
	javac ClasseC.java