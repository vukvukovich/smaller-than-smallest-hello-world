; no BIOS. the CPU jumps straight here.
; nobody to ask. I write to the serial port myself.
; 38 bytes. in a 64 KB file. mostly zeros... again.
; nasm -f bin -o build/ditching-damn-bios-so-we-can-directly-run-our-program.bin ditching-damn-bios-so-we-can-directly-run-our-program.asm

BITS 16
org 0

start:
    mov si, message
    mov dx, 0x3F8           ; COM1 data port
.next:
    cs lodsb                ; AL = [CS:SI], SI += 1; DS is not set up, so read through CS
    test al, al
    jz .done
    out dx, al
    jmp .next
.done:
    hlt
    jmp .done

message:
    db "Hello, World!", 0x0A, 0

used equ $ - $$

    times 0xFFF0 - used db 0
reset:
    jmp 0xF000:start        ; the CPU's first instruction
    times 0x10000 - ($ - $$) db 0   ; QEMU only accepts firmware in 64 KB blocks
