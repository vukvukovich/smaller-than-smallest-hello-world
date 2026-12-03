; exit14.asm - 59-byte Hello World for x86 Linux that exits with 14, not 0.
; nasm -f bin -o build/exit14 exit14.asm
; first60.asm with one xchg as its exit, one byte shorter.
; After the write, eax holds 14 (bytes written) and ebx 1; swapping them
; asks Linux for exit(14).
; ELF is Executable and Linkable Format. The header comments are in
; first60.asm.
BITS 32
ORG 0

db 0x7f, 'ELF'
push word 0x0a21
push dword 0x646c726f
mov al, 4
db 0xbd
dw 3, 3
mov dl, 14
jmp short middle
dd 1
dd 24
dd 24

middle:
push dword 0x57202c6f
db 0xa9
dw 32, 1
push dword 0x6c6c6548
mov ecx, esp
inc ebx                 ; ebx = 1 (stdout)
int 0x80                ; write(1, text, 14), eax = 14
xchg eax, ebx           ; eax = 1 (exit), ebx = 14
int 0x80                ; exit(14)
