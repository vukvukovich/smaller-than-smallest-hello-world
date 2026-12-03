hello: hello_src
	grep -v '#' hello_src | xxd -r -p > hello
	chmod +x hello

asm: hello.asm
	nasm -f bin hello.asm -o hello
	chmod +x hello

.PHONY: asm
