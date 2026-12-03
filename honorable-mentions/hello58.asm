; hello58.asm - 58-byte Hello World for x86 Linux: prints "Hello, World!\n"
; and exits 0, without root. ELF is Executable and Linkable Format.
; nasm -f bin -o build/hello58 hello58.asm
;
; It bends one of Joshua Rayton's rules: it writes to file descriptor 0
; (standard input), not 1 (standard output).
; The kernel zeroes every register at process entry, so ebx (the file
; descriptor argument) is already 0. On an interactive terminal file
; descriptors 0, 1 and 2 are the same read-write terminal, so write(0, ...)
; reaches the screen. That saves the two bytes first60.asm spends setting
; ebx to 1 before the write and back to 0 before the exit (inc ebx / dec ebx),
; taking it from 60 bytes down to 58.
;
; The text still appears with standard output and standard error sent to
; /dev/null, because it travels through file descriptor 0. If standard input
; is not a writable terminal (for example run with `< file`), write(0) fails
; and nothing prints. That is the cost of the bend.
;
; Same layout as first60.asm: the text is built on the stack by push
; immediates that overlap the ELF and program headers. Built on Brian Raiter's
; tiny ELF work (https://www.muppetlabs.com/~breadbox/software/tiny/).

BITS 32
org 0

    db 0x7F, "ELF"          ; e_ident[0..3]; bytes 1-3 run as inc ebp; dec esp; inc esi (esi=1)
start:                      ; e_entry (the dd 1 below, at offset 24) points here
    push word 0x0a21        ; push "!\n"
    push dword 0x646c726f   ; push "orld"
    mov al, 4               ; write syscall number
    mov ebp, 0x00030003     ; bd + imm; the immediate lands at offsets 16-19:
                            ;   e_type = 3 (ET_DYN) at 16, e_machine = 3 (EM_386) at 18
    mov dl, 14              ; length of "Hello, World!\n"
    jmp short past_phdr     ; skip the program header, which is not valid code

    dd 1                    ; offset 24: e_entry = 1 (points at start) == p_type = PT_LOAD
    dd 0x18                 ; offset 28: e_phoff = 24 == p_offset
    dd 0x18                 ; offset 32: p_vaddr = 24 (load base 0, so vaddr == file offset)

past_phdr:
    push dword 0x57202c6f   ; push "o, W"
    test eax, 0x00010020    ; a9 + imm: offset 42 = e_phentsize = 0x20, offset 44 = e_phnum = 1
    push dword 0x6c6c6548   ; push "Hell"  (stack now reads "Hello, World!\n")
    mov ecx, esp            ; point ecx at the 14 text bytes
    int 0x80                ; write(ebx=0, ecx, edx=14): file descriptor 0 is the terminal
    xchg eax, esi           ; eax = esi = 1  (exit syscall; esi was set to 1 by the magic bytes)
    int 0x80                ; exit(ebx=0) == exit(0)
