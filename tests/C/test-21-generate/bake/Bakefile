all: output.txt

output.txt: generate.sh
	bash generate.sh > output.txt

generate.sh:
	echo "echo 'Hello, World!'" > generate.sh
	chmod +x generate.sh
