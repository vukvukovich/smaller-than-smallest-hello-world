FIRMWARE = ditching-damn-bios-so-we-can-directly-run-our-program

all: build/first60 build/exit14 build/hello58 build/hello45 \
	build/dos/HELLO.COM build/boot.bin build/boot-string.bin \
	build/$(FIRMWARE).bin

build/first60: first60.asm
	mkdir -p build
	nasm -f bin -o build/first60 first60.asm
	chmod +x build/first60

build/exit14: exit14.asm
	mkdir -p build
	nasm -f bin -o build/exit14 exit14.asm
	chmod +x build/exit14

build/hello58: hello58.asm
	mkdir -p build
	nasm -f bin -o build/hello58 hello58.asm
	chmod +x build/hello58

# The copy in build/name is named "Hello, World!" plus a newline.
build/hello45: hello-in-name.asm
	mkdir -p build/name
	nasm -f bin -o build/hello45 hello-in-name.asm
	chmod +x build/hello45
	name=$$(printf 'Hello, World!\n_'); cp build/hello45 "build/name/$${name%_}"

build/dos/HELLO.COM: hello-dos.asm
	mkdir -p build/dos
	nasm -f bin -o build/dos/HELLO.COM hello-dos.asm

build/boot.bin: hello-bios.asm
	mkdir -p build
	nasm -f bin -o build/boot.bin hello-bios.asm

build/boot-string.bin: hello-bios-string.asm
	mkdir -p build
	nasm -f bin -o build/boot-string.bin hello-bios-string.asm

build/$(FIRMWARE).bin: $(FIRMWARE).asm
	mkdir -p build
	nasm -f bin -o build/$(FIRMWARE).bin $(FIRMWARE).asm

clean:
	rm -rf build

.PHONY: all clean
