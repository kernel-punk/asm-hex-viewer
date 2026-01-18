# asm-hex-viewer

Minimal hex viewer for Linux x86_64 written in pure NASM assembly without libc.

The program opens a file passed via command-line arguments, reads it in blocks,
and prints a hexadecimal representation of its contents to stdout.

This project is intended as a learning exercise for:
- Linux syscalls
- ELF entry point (`_start`)
- stack-based argument handling
- low-level file I/O
- byte and nibble manipulation

---

## Features

- No libc, no runtime, no `main`
- Uses Linux syscalls directly
- Reads files in 16-byte blocks
- Prints classic hex output (two hex digits per byte)
- Minimal memory usage
- Single source file

---

## Usage

```bash
./hex_viewer <filename>

```

## Example:

```bash
./hex_viewer test.bin
```

## Output:

```bash
48 65 6C 6C 6F 20 77 6F 72 6C 64 0A
```

## Build

### Requires NASM and ld.

```bash
nasm -f elf64 hex_viewer.asm
ld hex_viewer.o -o hex_viewer
```

### Implementation Notes

* Entry point is `_start`, not `main`
* Arguments are read directly from the initial stack layout:
    * `[rsp]` → `argc`
    * `[rsp+8]` → `argv[0]`
    * `[rsp+16]` → `argv[1]`
* File operations are performed via:
    * `sys_open`
    * `sys_read`
    * `sys_close`
* Hex conversion is done manually by splitting each byte into two nibbles


## Limitations

* Linux x86_64 only

* No offset column or ASCII preview

* No error codes, only basic messages

* No paging or seeking

## License

### MIT License

```
Copyright (c) 2026 iliamaxdn@gmail.com

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction.
```