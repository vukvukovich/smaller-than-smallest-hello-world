; Hello, World!\n from a boot sector. Only the BIOS (Basic Input/Output
; System) underneath. 36 bytes used (21 code, 15 text).
; nasm -f bin -o build/boot.bin hello-bios.asm

BITS 16
org 0x7C00

    cld                     ; lodsb walks forward
    xor ax, ax
    mov ds, ax              ; org 0x7C00 assumes DS = 0; the BIOS does not promise it
    mov si, message

print:
    lodsb                   ; AL = [DS:SI], SI += 1
    test al, al
    jz done
    mov ah, 0x0E            ; BIOS teletype: print AL, move the cursor
    int 0x10                ; print_char(c)
    jmp print

done:
    jmp $

message:
    db "Hello, World!", 0x0A, 0

used equ $ - $$

    times 510 - used db 0
    dw 0xAA55
