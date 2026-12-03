; first60.asm - 60-byte Hello World for x86 Linux, the first version.
; nasm -f bin -o build/first60 first60.asm
; Two int 0x80: one to write, one to exit. Ties Joshua Rayton's 60 bytes
; (https://github.com/joshuarayton/smallest-hello-world). The 59 in the
; root folder replaces the tail with one int 0x80 in a loop.
; Most bytes do two jobs: Linux reads them as the ELF (Executable and
; Linkable Format) header, the CPU (Central Processing Unit) runs them as
; code. The text is built on the stack by the push instructions.
; At exec the Linux kernel sets eax, ebx, ecx, edx and esi to 0.
BITS 32
ORG 0

db 0x7f, 'ELF'          ; magic; entry is byte 1: E L F run as
                        ; inc ebp, dec esp, inc esi (esi = 1)
push word 0x0a21        ; stack: "!\n"
push dword 0x646c726f   ; stack: "orld!\n"
mov al, 4               ; eax = 4 (write)
db 0xbd                 ; mov ebp, ... swallows the next 4 bytes
dw 3, 3                 ; header: type DYN, machine 386
mov dl, 14              ; edx = 14, text length
jmp short middle        ; hop over 12 bytes that are header only
dd 1                    ; entry 1 / program header type LOAD
dd 24                   ; program header offset 24 / file offset 24
dd 24                   ; load address 24

middle:
push dword 0x57202c6f   ; stack: "o, World!\n"
db 0xa9                 ; test eax, ... swallows the next 4 bytes
dw 32, 1                ; header: program header size 32, count 1
push dword 0x6c6c6548   ; stack: "Hello, World!\n"
mov ecx, esp            ; ecx = the text on the stack
inc ebx                 ; ebx = 1 (stdout)
int 0x80                ; write(1, text, 14)
xchg eax, esi           ; eax = 1 (exit)
dec ebx                 ; ebx = 0
int 0x80                ; exit(0)
