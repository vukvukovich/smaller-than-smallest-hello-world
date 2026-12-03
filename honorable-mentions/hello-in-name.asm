; hello-in-name.asm - 45-byte x86 Linux ELF (Executable and Linkable Format)
; file that prints its own name. Name the file "Hello, World!\n" (with the
; newline) and run it by that name from PATH, so argv[0] is the text.
; nasm -f bin -o build/hello45 hello-in-name.asm
;
; Layout from Joshua Rayton's 60-byte hello (https://github.com/joshuarayton/smallest-hello-world),
; itself built on Brian Raiter's tiny ELF work (https://www.muppetlabs.com/~breadbox/software/tiny/).
; Changes: the string is gone, ecx loads argv[0] from the stack, the file ends at e_phnum.

BITS 32
org 0x35930000

; ELF header (offset 0) with the program header overlapping it (offset 4).
    db 0x7F, "ELF"          ; e_ident magic, the only checked identification bytes
    dd 1                    ; e_ident | p_type = PT_LOAD
    dd 0x14                 ; e_ident | p_offset
    dd 0x35930014           ; e_ident | p_vaddr (maps down to file offset 0)
    dw 2                    ; e_type = ET_EXEC | p_paddr
    dw 3                    ; e_machine = EM_386 | p_paddr

start:                      ; e_entry points here (offset 0x14)
    inc eax                 ; e_version | p_filesz: eax = 1
    pusha                   ; save eax = 1, ebx = 0 for exit
    mov dl, 14              ; length of "Hello, World!\n"
    adc al, 0               ; e_entry | p_memsz bytes 14 00 93 35, executed:
    xchg eax, ebx           ;   ebx = 1 (stdout), eax = 0
    db 0x35                 ;   xor eax, imm32 ...
    dd 4                    ; ... e_phoff = 4 | p_flags = PF_R: eax = 4 (write)
    mov ecx, [esp + 36]     ; e_shoff | p_align: argv[0], above pusha's 32 bytes and argc
    nop                     ; e_flags
    int 0x80                ; write(1, argv[0], 14)
    popa                    ; eax = 1 (exit), ebx = 0
    int 0x80                ; e_ehsize: exit(0)
    dw 0x20                 ; e_phentsize, must be 32
    db 1                    ; e_phnum = 1; its high byte reads as zero past the end of the file
