# Honorable mentions

The other `Hello, World!\n` programs from the video. None replaces the 59 in
the [root folder](../README.md): each breaks a rule or leans on something
else.

| Program | Runs on | Bytes | File |
|---|---|---|---|
| First version, two `int 0x80` | x86 Linux | 60 | `first60.asm` |
| Exits with 14 | x86 Linux | 59 | `exit14.asm` |
| Prints through its input | x86 Linux | 58 | `hello58.asm` |
| Prints its own name | x86 Linux | 45 | `hello-in-name.asm` |
| DOS (Disk Operating System) program | FreeDOS | 23 | `hello-dos.asm` |
| Boot sector, one character per call | BIOS (Basic Input/Output System), no operating system | 36, in a 512-byte file | `hello-bios.asm` |
| Boot sector, whole string in one call | BIOS, no operating system | 38, in a 512-byte file | `hello-bios-string.asm` |
| No BIOS | QEMU (Quick Emulator), as its firmware | 38, in a 65,536-byte file | `ditching-damn-bios-so-we-can-directly-run-our-program.asm` |

Joshua Rayton's 60-byte program is not copied here. It is in
https://github.com/joshuarayton/smallest-hello-world.

## Build

Needs `make` and `nasm`. Run everything from this folder.

```sh
make
wc -c build/first60 build/exit14 build/hello58 build/hello45 build/dos/HELLO.COM
```

```
      60 build/first60
      59 build/exit14
      58 build/hello58
      45 build/hello45
      23 build/dos/HELLO.COM
     245 total
```

## Linux programs

Each is an ELF (Executable and Linkable Format) file for x86 Linux. A 64-bit
kernel must allow 32-bit programs. Tested as a normal user on kernel 6.12
(Tiny Core Linux in QEMU).

The 60, 59 and 58 need about 1.2 GB of RAM (Random Access Memory) plus swap
to start, like the 59 in the root folder. Tested without swap: they crash
with 1024 MB and run with 1280 MB. The 45 runs with 1024 MB.

### 60 bytes, the first version

Two `int 0x80`: one to write, one to exit. Ties Rayton's 60.

```sh
make build/first60
build/first60; echo $?
```

```
Hello, World!
0
```

### 59 bytes, exits with 14

One byte shorter, but the exit code is 14 (the number of bytes written). The
rules say 0.

```sh
make build/exit14
build/exit14; echo $?
```

```
Hello, World!
14
```

### 58 bytes, prints through its input

Writes to file descriptor 0 (input), not 1 (output). On a terminal both are
the same device, so the text shows. Send the output to a file: the text still
shows and the file stays empty. With input that is not a terminal (for example
`< /dev/null`) it prints nothing and still exits with 0.

```sh
make build/hello58
build/hello58; echo $?
build/hello58 > build/out.txt; wc -c build/out.txt
```

```
Hello, World!
0
Hello, World!
0 build/out.txt
```

### 45 bytes, prints its own name

No text inside. It prints the first 14 bytes of the name it was run by. `make`
also copies it to `build/name/` as a file named `Hello, World!` plus a newline.
Run it by that name through `PATH`. `$'...'` needs bash, zsh or BusyBox ash.

```sh
make build/hello45
PATH=build/name $'Hello, World!\n'; echo $?
```

```
Hello, World!
0
```

## DOS, 23 bytes

Eight bytes of code, 15 of text. It asks DOS to print.

Needs `freedos.qcow2` in this folder: a disk image with FreeDOS 1.4 installed
(https://www.freedos.org/download/). It is not in this repo. `snapshot=on`
keeps the image unchanged. `build/dos` becomes drive D.

```sh
make build/dos/HELLO.COM
qemu-system-i386 -m 32 -drive file=freedos.qcow2,format=qcow2,snapshot=on -drive file=fat:rw:build/dos,format=raw -boot order=c -display curses
```

At the `C:\>` prompt type:

```
d:
hello
```

```
Hello, World!
```

`dir hello.com` shows 23 bytes. To quit QEMU: Esc, then 2, then type `quit`
and Enter.

## BIOS, 36 bytes

A boot sector: 21 bytes of code, 15 of text. One BIOS call per character. The
file is 512 bytes: the program, zeros, and at the end the bytes `55 AA` that
the BIOS checks (`xxd build/boot.bin`).

```sh
make build/boot.bin
qemu-system-i386 -drive format=raw,file=build/boot.bin -display curses
```

The BIOS prints its own lines, then:

```
Hello, World!
```

Quit as above.

## BIOS, 38 bytes

The same boot sector with the BIOS call that prints a whole string: 24 bytes
of code, 14 of text. Two bytes bigger than the loop.

```sh
make build/boot-string.bin
qemu-system-i386 -drive format=raw,file=build/boot-string.bin -display curses
```

The BIOS prints its own lines, then:

```
Hello, World!
```

Quit as above.

## No BIOS, 38 bytes

QEMU runs this file in place of the BIOS. It writes each character to the
first serial port itself. 33 bytes at the start of the file, 5 more at the
address where the CPU (Central Processing Unit) starts, zeros between. The
file is 65,536 bytes because QEMU takes firmware in blocks of that size. It
relies on QEMU's serial port being ready at power-on.

```sh
make build/ditching-damn-bios-so-we-can-directly-run-our-program.bin
qemu-system-i386 -bios build/ditching-damn-bios-so-we-can-directly-run-our-program.bin -nographic
```

```
Hello, World!
```

To quit QEMU: Ctrl+A, then X.
