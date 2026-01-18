;Copyright (c) 2026 iliamaxdn@gmail.com

;Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

;The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

;THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

global _start

; constant
sys_read    equ 0       ; the linux READ syscall
sys_write	equ	1		; the linux WRITE syscall
sys_open    equ 2       ; the linux OPEN  syscall
sys_close   equ 3       ; the linux CLOSE syscall
sys_exit	equ	60		; the linux EXIT  syscall
sys_stdout	equ	1		; the file descriptor for standard output (to print/write to)
O_RDONLY    equ 0       ; read only open flag


section .text

_start:  ; enter point

    ;read command lite arg

    mov r8, [rsp]        ; argc
    lea rsi, [rsp+8]     ; argv
    mov rdi, [rsi+8]     ; argv[1]

    cmp r8, 2        ; check argc >= 2
    jl no_args_err_exit

    ; welcome string
    push rdi
    mov rdi, msg
    mov rsi, msglen
    call print_string

    ;save pointer to file name
    pop rdi          ; rdi = argv[1] (file name from stack)
    call file_open_attempt

    jmp exit


print_string:
    push rdi
    push rsi

    mov rax, sys_write
    mov rdx, rsi
    mov rsi, rdi
    mov rdi, sys_stdout
    syscall

    pop rsi
    pop rdi
    ret

file_open_attempt:

    push rdi    ; save file name

    ; file open attempt
    mov rax, sys_open

    mov rsi, O_RDONLY
    xor rdx, rdx
    syscall

    cmp rax, 0
    jl file_not_found

    mov r9, rax
    pop rdi

    call open_hex
    ret

open_hex:
    ; r9 = file descriptor

.read_loop:
    ; syscall read(fd,buf,count)
    mov rax, sys_read
    mov rdi, r9
    mov rsi, buffer
    mov rdx, 16
    syscall

    cmp rax, 0
    jle .end_read

    mov r10, rax
    xor r11, r11
    xor r12, r12


.convert_loop:
    cmp r11, r10    ; all bytes processed
    jge .print_line ; next part

    movzx rax, byte [buffer + r11]

    mov rbx,rax
    shr rbx, 4
    call nibble_to_hex
    mov [hex_output + r12], al
    inc r12

    movzx rbx, byte [buffer + r11]
    and rbx, 0x0f
    call nibble_to_hex
    mov [hex_output + r12], al
    inc r12

    mov byte [hex_output + r12], ' ' ; spase between hex block
    inc r12

    inc r11
    jmp .convert_loop

.print_line:

    mov byte [hex_output + r12], 10
    inc r12

    mov rdi, hex_output
    mov rsi, r12
    call print_string

    jmp .read_loop

.end_read:
    mov rax, sys_close
    mov rdi, r9
    syscall
    ret



no_args_err_exit:
    mov rdi, no_arg_msg
    mov rsi, no_arg_msglen
    call print_string
    jmp exit

file_not_found:
    pop rdi
    mov rdi, file_no_exist
    mov rsi, file_no_exist_msglen
    call print_string
    ret

nibble_to_hex:
    ; input: rbx = values 0-15
    ; output rax = ASCII symbols
    cmp rbx, 9
    jle .is_digit
    add rbx, 'A' - 10
    jmp .done
.is_digit:
    add rbx, '0'
.done:
    mov rax, rbx
    ret


exit:
    mov rax, sys_exit
    mov rdi, rdi
    syscall

section .rodata
    msg: db "Wellcome to Asmembler hex viewer!",10
    msglen: equ $ - msg
    no_arg_msg: db "No filename in args exist",10
    no_arg_msglen: equ $ - no_arg_msg
    file_no_exist: db "No file exist",10
    file_no_exist_msglen: equ $ - file_no_exist

section .bss
    buffer: resb 16     ; read buffer
    hex_output: resb 64 ; hex output buffer (16 bytes * 2 symbol + spase + \n)
