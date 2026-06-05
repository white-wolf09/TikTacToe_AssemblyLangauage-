; --------------------------
; TIC TAC TOE GAME IN EMU8086
; --------------------------
; Developed in 8086 Assembly Language
; Includes full game logic with win/draw detection
; Handles player switching and input validation
; --------------------------

; --------------------------
; DATA SEGMENT
; --------------------------
data segment
    new_line db 13, 10, "$"                        ; newline for formatting
    game_draw db "_|_|_", 13, 10,
               db "_|_|_", 13, 10,
               db "_|_|_", 13, 10, "$"             ; visual grid

    game_pointer db 9 DUP(?)                        ; pointer to each grid cell
    win_flag db 0                                   ; flag to check win state
    move_count db 0                                 ; move counter (max 9)
    player db "0$"                                   ; current player ('0' or '1')

    game_over_message db "Thanks For Playing", 13, 10, "$"
    game_start_message db "Welcome To Tic Tac Toe :)", 13, 10, "$"
    player_message db "PLAYER $"                    ; message to show current player
    win_message db " WIN!$"                         ; win message
    type_message db "TYPE A POSITION: $"           ; prompt for input
    game_draw_message db "It's a DRAW! No more moves left.", 13, 10, "$"
    already_taken_msg db "This position is already taken. Try again.", 13, 10, "$"
data ends

; --------------------------
; STACK SEGMENT
; --------------------------
stack segment
    dw 128 dup(?)
stack ends

extra segment
extra ends

; --------------------------
; CODE SEGMENT
; --------------------------
code segment
start:
    mov ax, data
    mov ds, ax
    mov ax, extra
    mov es, ax

    call set_game_pointer

main_loop:
    call clear_screen
    lea dx, game_start_message
    call print

    lea dx, new_line
    call print
    lea dx, player_message
    call print
    lea dx, player
    call print
    lea dx, new_line
    call print
    lea dx, game_draw
    call print
    lea dx, new_line
    call print
    lea dx, type_message
    call print

    call read_keyboard
    sub al, 49                    ; Convert ASCII '1'-'9' to index 0-8
    call check_position_taken

    mov bh, 0
    mov bl, al
    call update_draw

    mov al, move_count
    inc al
    mov move_count, al

    call check                    ; Check win/draw

    cmp win_flag, 1
    je game_over                  ; If win_flag == 1, jump to game_over

    mov al, move_count
    cmp al, 9
    jne continue_game
    jmp draw_game

continue_game:
    call change_player
    jmp main_loop

; --------------------------
; CHECK POSITION
; --------------------------
check_position_taken:
    mov bh, 0
    mov bl, al
    mov bl, game_pointer[bx]
    mov cl, ds:[bx]
    cmp cl, "_"
    je not_taken
    lea dx, already_taken_msg
    call print
    jmp main_loop

not_taken:
    ret

; --------------------------
; SWITCH PLAYER
; --------------------------
change_player:
    lea si, player
    xor ds:[si], 1                ; Toggle player value using XOR
    ret

; --------------------------
; UPDATE BOARD
; --------------------------
update_draw:
    mov bl, game_pointer[bx]
    lea si, player
    cmp ds:[si], "0"
    je draw_x
    cmp ds:[si], "1"
    je draw_o

draw_x:
    mov cl, "x"
    jmp update

draw_o:
    mov cl, "o"
    jmp update

update:
    mov ds:[bx], cl
    ret

; --------------------------
; CHECK WIN CONDITIONS
; --------------------------
check:
    call check_line
    ret

check_line:
    mov cx, 0
check_line_loop:
    cmp cx, 0
    je first_line
    cmp cx, 1
    je second_line
    cmp cx, 2
    je third_line
    call check_column
    ret

first_line:
    mov si, 0
    jmp do_check_line
second_line:
    mov si, 3
    jmp do_check_line
third_line:
    mov si, 6
    jmp do_check_line

do_check_line:
    inc cx
    mov bl, game_pointer[si]
    mov al, ds:[bx]
    cmp al, "_"
    je check_line_loop
    inc si
    mov bl, game_pointer[si]
    cmp al, ds:[bx]
    jne check_line_loop
    inc si
    mov bl, game_pointer[si]
    cmp al, ds:[bx]
    jne check_line_loop
    mov win_flag, 1
    ret

check_column:
    mov cx, 0
check_column_loop:
    cmp cx, 0
    je first_column
    cmp cx, 1
    je second_column
    cmp cx, 2
    je third_column
    call check_diagonal
    ret

first_column:
    mov si, 0
    jmp do_check_column
second_column:
    mov si, 1
    jmp do_check_column
third_column:
    mov si, 2
    jmp do_check_column

do_check_column:
    inc cx
    mov bl, game_pointer[si]
    mov al, ds:[bx]
    cmp al, "_"
    je check_column_loop
    add si, 3
    mov bl, game_pointer[si]
    cmp al, ds:[bx]
    jne check_column_loop
    add si, 3
    mov bl, game_pointer[si]
    cmp al, ds:[bx]
    jne check_column_loop
    mov win_flag, 1
    ret

check_diagonal:
    mov cx, 0
check_diagonal_loop:
    cmp cx, 0
    je first_diagonal
    cmp cx, 1
    je second_diagonal
    ret

first_diagonal:
    mov si, 0
    mov dx, 4
    jmp do_check_diagonal
second_diagonal:
    mov si, 2
    mov dx, 2
    jmp do_check_diagonal

do_check_diagonal:
    inc cx
    mov bl, game_pointer[si]
    mov al, ds:[bx]
    cmp al, "_"
    je check_diagonal_loop
    add si, dx
    mov bl, game_pointer[si]
    cmp al, ds:[bx]
    jne check_diagonal_loop
    add si, dx
    mov bl, game_pointer[si]
    cmp al, ds:[bx]
    jne check_diagonal_loop
    mov win_flag, 1
    ret

; --------------------------
; WIN AND DRAW HANDLING
; --------------------------
game_over:
    call clear_screen
    lea dx, game_start_message
    call print
    lea dx, new_line
    call print
    lea dx, game_draw
    call print
    lea dx, new_line
    call print
    lea dx, game_over_message
    call print
    lea dx, player_message
    call print
    lea dx, player
    call print
    lea dx, win_message
    call print
    jmp fim

draw_game:
    call clear_screen
    lea dx, game_start_message
    call print
    lea dx, new_line
    call print
    lea dx, game_draw
    call print
    lea dx, new_line
    call print
    lea dx, game_draw_message
    call print
    jmp fim

; --------------------------
; GAME POINTER INIT
; --------------------------
set_game_pointer:
    lea si, game_draw
    lea bx, game_pointer
    mov cx, 9
loop_1:
    cmp cx, 6
    je add_1
    cmp cx, 3
    je add_1
    jmp add_2
add_1:
    add si, 1
    jmp add_2
add_2:
    mov ds:[bx], si
    add si, 2
    inc bx
    loop loop_1
    ret

; --------------------------
; UTILITIES
; --------------------------
print:
    mov ah, 9
    int 21h
    ret

clear_screen:
    mov ah, 0fh
    int 10h
    mov ah, 0
    int 10h
    ret

read_keyboard:
    mov ah, 1
    int 21h
    ret

fim:
    jmp fim
code ends
end start