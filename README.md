# Smaller Than the Smallest "Hello, World!\n" Program, Without Root

This program is 59 bytes. It is an x86 Linux ELF (Executable and Linkable
Format) file, one byte smaller than Joshua Rayton's [60-byte
version](https://github.com/joshuarayton/smallest-hello-world)
([his video](https://www.youtube.com/watch?v=BdMkqouFbBw)).

The rules: on the latest Linux, it prints exactly `Hello, World!\n`, exits
with code 0 and runs without root. Kikuyan's 58-byte version is smaller but
needs root, or `vm.mmap_min_addr` lowered.

## Readable source

`hello.asm` is the same 59 bytes as nasm source, one line per instruction,
most bytes commented as both ELF header and code. `hello_src` is the same
program in Rayton's annotated hex format. Both build the identical file.

```sh
make asm    # needs nasm; builds hello from hello.asm
```

## Build and run

Needs `make` and `xxd`.

```sh
make
./hello
echo $?    # 0
wc -c hello    # 59
```

Needs about 1.2 GB of RAM (Random Access Memory) plus swap to start (it
reserves that much, it doesn't use it); Rayton's reserves about 0.9 GB.

## Honorable mentions

The other programs from the video are in
[`honorable-mentions/`](honorable-mentions/README.md), each with its size and
build and run steps: my first 60, a 59 that exits with 14, a 58, a 45, and
versions for DOS (Disk Operating System), for the BIOS (Basic Input/Output
System) and for no BIOS at all.

## Credits

- Joshua Rayton for the 60-byte original, its annotated format and its
  Makefile.
- Kikuyan's 58-byte version, shown in Rayton's video, for starting execution
  at byte one and running the ELF header as code.
- Brian Raiter for the
  [tiny ELF work](https://www.muppetlabs.com/~breadbox/software/tiny/) all of
  this builds on, and for the loop that makes one `int 0x80` both write and
  exit ([his 2012 answer](https://codegolf.stackexchange.com/a/5741)).

## License

GPL-3.0 (GNU General Public License, version 3). See `LICENSE`.
