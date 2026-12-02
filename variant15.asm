format binary
use16
org 7C00h
; Variant 15. BIOS loads this sector at physical address 7C00h.
start:
    cli
    xor ax, ax
    mov ss, ax
    mov sp, 7C00h
    cld
    sti
    mov ax, 0013h
    int 10h
    xor ax, ax
    mov ds, ax
    mov ax, 0A000h
    mov es, ax
    cld

    ; Blue panel at the left, centered vertically.
    mov di, 27204
    mov dx, 30
panel_row:
    mov al, 1
    mov cx, 144
    rep stosb
    add di, 176
    dec dx
    jnz panel_row

    mov si, author
    mov di, 28489
    call draw_string
    mov si, student_group
    mov di, 32969
    call draw_string

    ; Each pair is a point in one quadrant, relative to (252,100).
    ; Mirror the point about both axes to draw the complete oval.
    mov si, quadrant
next_point:
    lodsb
    cmp al, 255
    je finished
    xor ah, ah
    mov bx, ax
    lodsb
    xor ah, ah
    imul di, ax, 320
    mov bp, 32252
    mov dx, bp
    sub dx, di
    add di, bp
    mov al, 10
    call draw_pair
    mov di, dx
    call draw_pair
    jmp next_point
finished:
    cli
idle:
    hlt
    jmp idle

draw_pair:
    add di, bx
    mov [es:di], al
    sub di, bx
    sub di, bx
    mov [es:di], al
    ret

; DS:SI points to glyph indices, ES:DI to the text origin.
draw_string:
    lodsb
    cmp al, 255
    je string_done
    push di
    push si
    xor ah, ah
    imul si, ax, 7
    add si, font
    mov dx, 7
glyph_row:
    lodsb
    mov cx, 5
glyph_pixel:
    shl al, 1
    jnc skip_pixel
    mov byte [es:di], 14
skip_pixel:
    inc di
    loop glyph_pixel
    add di, 315
    dec dx
    jnz glyph_row
    pop si
    pop di
    add di, 7
    jmp draw_string
string_done:
    ret
author: ; Орозбеков Эльсултан
    db 1, 2, 3, 4, 5, 6, 7, 3, 8, 0, 9, 10, 11, 12, 13, 10, 14, 15, 16, 255
student_group: ; НМТ-343901
    db 17, 18, 19, 20, 21, 22, 21, 23, 24, 25, 255
font:
    db 0, 0, 0, 0, 0, 0, 0 ;  
    db 112, 136, 136, 136, 136, 136, 112 ; О
    db 0, 0, 240, 136, 240, 128, 128 ; р
    db 0, 0, 112, 136, 136, 136, 112 ; о
    db 0, 0, 240, 8, 112, 8, 240 ; з
    db 24, 96, 128, 240, 136, 136, 112 ; б
    db 0, 0, 112, 136, 248, 128, 112 ; е
    db 0, 0, 136, 144, 224, 144, 136 ; к
    db 0, 0, 240, 136, 240, 136, 240 ; в
    db 112, 136, 8, 120, 8, 136, 112 ; Э
    db 0, 0, 120, 72, 72, 72, 136 ; л
    db 0, 0, 128, 128, 240, 136, 240 ; ь
    db 0, 0, 112, 136, 128, 136, 112 ; с
    db 0, 0, 136, 136, 120, 8, 112 ; у
    db 0, 0, 248, 32, 32, 32, 32 ; т
    db 0, 0, 112, 8, 120, 136, 120 ; а
    db 0, 0, 136, 136, 248, 136, 136 ; н
    db 136, 136, 136, 248, 136, 136, 136 ; Н
    db 136, 216, 168, 168, 136, 136, 136 ; М
    db 248, 32, 32, 32, 32, 32, 32 ; Т
    db 0, 0, 0, 112, 0, 0, 0 ; -
    db 112, 136, 8, 48, 8, 136, 112 ; 3
    db 16, 48, 80, 144, 248, 16, 16 ; 4
    db 112, 136, 136, 120, 8, 16, 96 ; 9
    db 112, 136, 152, 168, 200, 136, 112 ; 0
    db 32, 96, 32, 32, 32, 32, 112 ; 1
quadrant:
    db 0, 30, 1, 30, 2, 30, 3, 30, 4, 30, 5, 30, 6, 30, 7, 30
    db 8, 30, 9, 30, 10, 29, 11, 29, 12, 29, 13, 29, 14, 29, 15, 29
    db 16, 28, 17, 28, 18, 28, 19, 28, 20, 28, 21, 27, 22, 27, 23, 27
    db 24, 26, 25, 26, 26, 26, 27, 25, 28, 25, 29, 25, 30, 24, 31, 24
    db 32, 23, 33, 23, 34, 22, 35, 22, 36, 21, 37, 21, 38, 20, 39, 19
    db 40, 19, 41, 18, 42, 17, 43, 16, 44, 15, 45, 14, 46, 13, 47, 11
    db 47, 12, 48, 10, 49, 8, 49, 9, 50, 5, 50, 6, 50, 7, 51, 0
    db 51, 1, 51, 2, 51, 3, 51, 4, 255
db 510-($-$$) dup 0
dw 0AA55h
