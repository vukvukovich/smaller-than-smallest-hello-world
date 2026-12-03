; hello.asm - 59-byte Hello World for x86 Linux
; nasm -f bin hello.asm -o hello
; Most bytes do two jobs: Linux reads them as the ELF (Executable and
; Linkable Format) header, the CPU runs them as code. Byte 0x00 never
; runs, 0x18-0x23 are header only (jumped over), 0x38-0x3a are code only.
; The program header starts at 0x18, inside the ELF header, so from there
; on a field has two names: ELF header / program header. The ELF header
; is 0x00-0x33, the program header 0x18-0x37.
; Offsets are file offsets. The kernel maps the file so byte 0x01 runs
; at its load address, and so on.
; At exec the Linux kernel sets eax, ebx, ecx, edx, esi, edi and ebp to 0.
; That is kernel behaviour, not an ABI (Application Binary Interface)
; guarantee.
; Comments: offset | as header | as code
BITS 32
ORG 0
db 0x7f, 'ELF'        ; 0x00 | magic                 | entry is 0x01: E L F run as
                      ;      |                       | inc ebp, dec esp, inc esi (esi = 1)
push word 0x0a21      ; 0x04 | class..osabi          | stack: "!\n"
push dword 0x646c726f ; 0x08 | abiversion, padding   | stack: "orld!\n"
mov bl, 4             ; 0x0d | padding               | ebx = 4 (write, once swapped into eax)
db 0xbd               ; 0x0f | padding               | mov ebp, ... swallows the next 4 bytes
dw 3, 3               ; 0x10 | type DYN, machine 386 | (swallowed: ebp = 0x30003, unused)
mov dl, 14            ; 0x14 | version               | edx = 14, text length
jmp short middle      ; 0x16 | version               | hop to 0x24
dd 1                  ; 0x18 | entry 1 / type LOAD   | (skipped)
dd 24                 ; 0x1c | phoff / offset 24     | (skipped)
dd 24                 ; 0x20 | shoff / vaddr 24      | (skipped)
middle:
push dword 0x57202c6f ; 0x24 | flags / paddr         | stack: "o, World!\n"
                      ; 0x28 | ehsize / filesz start | (last byte of the push)
db 0xa9               ; 0x29 | ehsize / filesz       | test eax, ... swallows the next 4 bytes
dw 32, 1              ; 0x2a | phentsize 32, phnum 1 | (swallowed)
                      ;      | / filesz, memsz       |
push dword 0x6c6c6548 ; 0x2e | shentsize..shstrndx   | stack: "Hello, World!\n"
                      ;      | / memsz, flags R+X    |
mov ecx, esp          ; 0x33 | last byte of shstrndx | ecx = the text on the stack
                      ;      | (ELF header ends) and |
                      ;      | of flags (program     |
                      ;      | header)               |
                      ; 0x34 | align (program header |
                      ;      | only)                 |
; One call, used twice: Brian Raiter's loop, https://codegolf.stackexchange.com/a/5741
again:
xchg eax, esi         ; 0x35 | align                 | pass 1: eax = 1, pass 2: eax = 0
xchg eax, ebx         ; 0x36 | align                 | pass 1: eax = 4, ebx = 1 (write to stdout)
                      ;      |                       | pass 2: eax = 1, ebx = 0 (exit 0)
int 0x80              ; 0x37 | align ends; 0x38 is   | pass 1: write, eax = 14 bytes written
                      ;      | past the program      | pass 2: exit
                      ;      | header, code only     |
jmp short again       ; 0x39 |                       | back for pass 2
                      ; 0x3b = 59 bytes
