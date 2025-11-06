.386
.model flat, stdcall
option casemap:none
includelib kernel32.lib
GetStdHandle PROTO STDCALL :DWORD
ReadConsoleA PROTO STDCALL :DWORD, :DWORD, :DWORD, :DWORD, :DWORD
WriteConsoleA PROTO STDCALL :DWORD, :DWORD, :DWORD, :DWORD, :DWORD
ExitProcess PROTO STDCALL :DWORD
.data
    inputBuffer db 1024 dup(0)        ; buffer for user input
    bytesRead   dd 0                  ; bytes read count
    promptMsg   db "Enter a number: ",0
    resultMsg   db "The result (n + 23) is: ",0
    outputBuffer db 32 dup(0)         ; buffer to hold converted number
    answer      dd 0                  ; final computed integer

atoi PROTO :DWORD
itoa PROTO :DWORD, :DWORD
.code
main PROC
    ; get console output handle
    invoke GetStdHandle, -11          ; STD_OUTPUT_HANDLE = -11
    mov ebx, eax                      ; save handle for output

    ; display input prompt
    invoke WriteConsoleA, ebx, ADDR promptMsg, SIZEOF promptMsg-1, ADDR bytesRead, 0

    ; get console input handle
    invoke GetStdHandle, -10          ; STD_INPUT_HANDLE = -10
    mov esi, eax                      ; save handle for input

    ; read string from console 
    invoke ReadConsoleA, esi, ADDR inputBuffer, 1023, ADDR bytesRead, 0

    ; convert ASCII to integer
    invoke atoi, ADDR inputBuffer
    add eax, 23
    mov answer, eax                   ; store computed value

    ; convert integer to string
    invoke itoa, answer, ADDR outputBuffer

    ; print result header
    invoke WriteConsoleA, ebx, ADDR resultMsg, SIZEOF resultMsg-1, ADDR bytesRead, 0

    ; print the number
    invoke WriteConsoleA, ebx, ADDR outputBuffer, 32, ADDR bytesRead, 0

    ; exit 
    invoke ExitProcess, 0
main ENDP


; --------------------------------------------------
; atoi: convert ASCII string to integer
; Argument: pointer to string
; Returns: EAX = integer value
; --------------------------------------------------
atoi PROC uses ebx ecx edx edi strPtr:DWORD
    mov edi, strPtr
    xor eax, eax        ; clear result
    xor ecx, ecx

next_char:
    mov bl, [edi]
    cmp bl, 0Dh         ; stop at carriage return
    je done
    cmp bl, 0Ah         ; stop at newline
    je done
    cmp bl, 0
    je done

    cmp bl, '0'
    jb skip
    cmp bl, '9'
    ja skip

    sub bl, '0'
    movzx ecx, bl
    imul eax, eax, 10
    add eax, ecx

skip:
    inc edi
    jmp next_char

done:
    ret
atoi ENDP


; --------------------------------------------------
; itoa: convert integer to ASCII string
; Arguments:
;   value = integer to convert
;   outStr = pointer to output buffer
; Returns: none
; --------------------------------------------------
itoa PROC uses eax ebx ecx edx esi edi value:DWORD, outStr:DWORD
    mov eax, value       ; EAX = value
    mov edi, outStr      ; EDI = pointer to output buffer

    mov ecx, 0           ; digit count = 0

    ; handle zero specially
    cmp eax, 0
    jne convert_loop
    mov byte ptr [edi], '0'
    inc edi
    mov byte ptr [edi], 0
    ret

convert_loop:
    ; repeatedly divide by 10 to extract digits (in reverse)
    mov ebx, 10
reverse_loop:
    xor edx, edx
    div ebx              ; EAX / 10 -> quotient in EAX, remainder in EDX
    push dx              ; store remainder (digit)
    inc ecx              ; increment digit count
    test eax, eax
    jnz reverse_loop

    ; pop digits back in correct order
write_digits:
    pop dx
    add dl, '0'
    mov [edi], dl
    inc edi
    loop write_digits

    ; null terminate string
    mov byte ptr [edi], 0
    ret
itoa ENDP


END main
