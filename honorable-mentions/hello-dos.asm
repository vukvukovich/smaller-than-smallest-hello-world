; Hello, World!\n as a .COM program for DOS (Disk Operating System).
; DOS and the BIOS (Basic Input/Output System) underneath.
; nasm -f bin -o build/dos/HELLO.COM hello-dos.asm

org 0x100                   ; DOS loads .COM files at offset 0x100

    mov ah, 0x09            ; DOS: print the string at DS:DX, up to '$'
    mov dx, message
    int 0x21
    ret                     ; back to DOS

message:
    db "Hello, World!", 0x0A, "$"
