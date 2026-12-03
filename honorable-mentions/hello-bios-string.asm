; Hello, World!\n from a boot sector with the write-string call of the BIOS
; (Basic Input/Output System): the "form" version.
; 38 bytes used (24 code, 14 text) against 36 for the character loop in hello-bios.asm.
; nasm -f bin -o build/boot-string.bin hello-bios-string.asm

BITS 16
org 0x7C00

    xor ax, ax
    mov es, ax              ; ES:BP = the string
    mov bx, 0x0007          ; page 0, light grey
    mov ah, 0x03            ; where is the cursor? DH = row, DL = column
    int 0x10
    mov ax, 0x1301          ; write string, move the cursor
    mov cx, 14              ; length
    mov bp, message
    int 0x10                ; print_string(mode, page, row, column, color, length, text)
    jmp $

message:
    db "Hello, World!", 0x0A

used equ $ - $$

    times 510 - used db 0
    dw 0xAA55
