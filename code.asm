S

section .data
    ; --- Menu Messages ---
    menu_prompt        db "----------------------------------------", 0xA
                       db "       NASM Shape Drawing System      ", 0xA
                       db "----------------------------------------", 0xA
                       db "Select a shape to draw:", 0xA
    option1_msg        db "1. Draw Line            ", 0xA
    option2_msg        db "2. Draw Rectangle       ", 0xA
    option3_msg        db "3. Draw Square          ", 0xA
    option4_msg        db "4. Draw Triangle        ", 0xA
    option5_msg        db "5. Draw Diamond         ", 0xA
    option6_msg        db "6. Exit                 ", 0xA                        ; Exit option shifted
    menu_input_prompt  db "Enter your choice (1-6): ", 0       ; Updated prompt
    menu_invalid_msg   db "Invalid choice! Please enter a number from 1 to 6.", 0xA, 0 ; Updated message

    ; --- Shared Messages and Characters ---
    newline            db 10, 0        ;
    star               db '*', 0       ; Character to draw shapes with
    space_char         db ' ', 0       ; Character for printing spaces

    ; --- Shape-Specific Prompts ---
    prompt_height      db 'Enter height (1-9): ', 0
    prompt_width       db 'Enter width (1-9): ', 0
    prompt_side        db 'Enter side length (1-9): ', 0
    prompt_line        db 'Enter line length (1-9): ', 0
    prompt_circle      db 'Enter radius (5-9): ', 0

    ; --- Shape-Specific Invalid Input Message ---
    shape_invalid_msg  db 'Invalid input for shape dimension! Must be 1-9.', 10, 0
    ; Specific error message for circle radius
    circle_radius_error_msg db 'Invalid input. Radius must be 5 to 9.', 10, 0

section .bss
    ; --- Menu Input Buffer ---
    menu_choice            resb 2          ; To read single digit + newline for menu selection

    ; --- Generic Input Buffer (re-used for all shapes' dimensions) ---
    input_dimension_raw    resb 2          ; For reading 1 digit + newline for shape dimensions

    ; --- Shape Drawing Variables ---
    height                 resb 1          ; Stores height for rectangle/triangle (numeric)
    width                  resb 1          ; Stores width for rectangle (numeric)
    side                   resb 1          ; Stores side length for square (numeric)
    length                 resb 1          ; Stores length for line (numeric)

    ; Common loop counters for rectangle/square/triangle
    row                    resb 1          ; Current row counter for drawing loops
    col                    resb 1          ; Current column counter for drawing loops
    count                  resb 1          ; Loop counter for line drawing

    ; --- Circle Specific Variables ---
    circle_radius_raw_input resb 1         ; Stores the raw ASCII radius input (1 digit)
    circle_radius_num      resb 1         ; Stores the numeric radius
    radius_squared         resw 1         ; Stores the calculated radius^2 (16-bit word)
    diamond_radius_raw_input resb 2
    diamond_radius_num resb 1

section .text
    global _start

_start:
menu_start:
    ; Clear registers for safety before menu display
    xor eax, eax
    xor ebx, ebx
    xor ecx, ecx
    xor edx, edx

    ; --- Display Menu Options ---
    mov eax, 4                 ; syscall number for sys_write
    mov ebx, 1                 ; file descriptor 1 (stdout)
    mov ecx, menu_prompt       ; memory address of menu prompt
    mov edx, 145                ; length of menu prompt (adjust if content changes)
    int 0x80

    mov eax, 4
    mov ebx, 1
    mov ecx, option1_msg
    mov edx, 25
    int 0x80

    mov eax, 4
    mov ebx, 1
    mov ecx, option2_msg
    mov edx, 25
    int 0x80

    mov eax, 4
    mov ebx, 1
    mov ecx, option3_msg
    mov edx, 25
    int 0x80

    mov eax, 4
    mov ebx, 1
    mov ecx, option4_msg
    mov edx, 25
    int 0x80

    mov eax, 4
    mov ebx, 1
    mov ecx, option5_msg
    mov edx, 25
    int 0x80

    mov eax, 4
    mov ebx, 1
    mov ecx, option6_msg
    mov edx, 25
    int 0x80

    ; Print newline for separation
    mov eax, 4
    mov ebx, 1
    mov ecx, newline
    mov edx, 1
    int 0x80

    ; Print "Enter your choice (1-6): " prompt
    mov eax, 4
    mov ebx, 1
    mov ecx, menu_input_prompt
    mov edx, 24
    int 0x80

    ; --- Read User's Menu Choice ---
    mov eax, 3                 ; syscall number for sys_read
    mov ebx, 0                 ; file descriptor 0 (stdin)
    mov ecx, menu_choice       ; memory address to store input
    mov edx, 2                 ; read 2 bytes (digit + newline)
    int 0x80

    ; Validate menu choice
    ; Load the first character of input (the digit) into AL
    mov al, [menu_choice]

    ; Check if the second character is a newline (CRITICAL for single digit input validation)
    cmp byte [menu_choice+1], 10
    jne menu_invalid_handler ; If not newline, it's invalid

    ; Convert ASCII digit to numeric value for comparison
    sub al, '0'

    ; --- Branch based on User's Choice ---
    cmp al, 1
    je draw_line

    cmp al, 2
    je draw_rectangle

    cmp al, 3
    je draw_square

    cmp al, 4
    je draw_triangle

    cmp al, 5
    je draw_diamond_yeee

    cmp al, 6
    je exit_program

    ; If control reaches here, the input digit was not 1-6 (e.g., '0', or '7'-'9')
    jmp menu_invalid_handler

menu_invalid_handler:
    ; Print error message for invalid menu choice
    mov eax, 4
    mov ebx, 1
    mov ecx, menu_invalid_msg
    mov edx, 54                ; Length of "Invalid choice! Please enter a number from 1 to 7."
    int 0x80
    ; Print a newline after error for readability
    mov eax, 4
    mov ebx, 1
    mov ecx, newline
    mov edx, 1
    int 0x80
    jmp menu_start ; Return to menu

; ##########################################################################
; --- Shape Drawing Routines ---
; Each routine draws its respective shape and then jumps back to menu_start
; ##########################################################################

; --- LINE Drawing Routine ---
draw_line:
    ; Clear registers used by syscalls
    xor eax, eax
    xor ebx, ebx
    xor ecx, ecx
    xor edx, edx

    ; Prompt for line length
    mov eax, 4
    mov ebx, 1
    mov ecx, prompt_line
    mov edx, 26
    int 0x80

    ; Read line length input
    mov eax, 3
    mov ebx, 0
    mov ecx, input_dimension_raw ; Use generic input buffer
    mov edx, 2
    int 0x80

    ; Validate line length input
    mov al, [input_dimension_raw]
    cmp al, '1'
    jl shape_invalid_handler_return
    cmp al, '9'
    jg shape_invalid_handler_return
    cmp byte [input_dimension_raw+1], 10 ; Check for newline
    jne shape_invalid_handler_return

    sub al, '0'             ; Convert ASCII to numeric
    mov [length], al        ; Store numeric length

    ; Initialize count with length
    mov al, [length]
    mov [count], al

print_star_line:
    ; Print '*'
    mov eax, 4
    mov ebx, 1
    mov ecx, star
    mov edx, 1
    int 0x80

    ; Decrease counter
    dec byte [count]
    cmp byte [count], 0
    jne print_star_line

    ; Print newline after line
    mov eax, 4
    mov ebx, 1
    mov ecx, newline
    mov edx, 1
    int 0x80

    ; Return to main menu
    jmp menu_start

; --- RECTANGLE Drawing Routine ---
draw_rectangle:
    ; Clear registers used by syscalls
    xor eax, eax
    xor ebx, ebx
    xor ecx, ecx
    xor edx, edx

    ; Prompt for height
    mov eax, 4
    mov ebx, 1
    mov ecx, prompt_height
    mov edx, 21
    int 0x80

    ; Read height input
    mov eax, 3
    mov ebx, 0
    mov ecx, input_dimension_raw
    mov edx, 2
    int 0x80

    ; Validate height input
    mov al, [input_dimension_raw]
    cmp al, '1'
    jl shape_invalid_handler_return
    cmp al, '9'
    jg shape_invalid_handler_return
    cmp byte [input_dimension_raw+1], 10 ; Check for newline
    jne shape_invalid_handler_return

    sub al, '0'
    mov [height], al

    ; Prompt for width
    mov eax, 4
    mov ebx, 1
    mov ecx, prompt_width
    mov edx, 20
    int 0x80

    ; Read width input
    mov eax, 3
    mov ebx, 0
    mov ecx, input_dimension_raw
    mov edx, 2
    int 0x80

    ; Validate width input
    mov al, [input_dimension_raw]
    cmp al, '1'
    jl shape_invalid_handler_return
    cmp al, '9'
    jg shape_invalid_handler_return
    cmp byte [input_dimension_raw+1], 10 ; Check for newline
    jne shape_invalid_handler_return

    sub al, '0'
    mov [width], al

    ; Initialize row = 1
    mov byte [row], 1

print_row_rect:
    ; Set col = width for each row
    mov al, [width]
    mov [col], al

print_star_rect:
    ; Print '*'
    mov eax, 4
    mov ebx, 1
    mov ecx, star
    mov edx, 1
    int 0x80

    dec byte [col]
    cmp byte [col], 0
    jne print_star_rect

    ; Print newline after each row
    mov eax, 4
    mov ebx, 1
    mov ecx, newline
    mov edx, 1
    int 0x80

    ; Increment row and check against height
    inc byte [row]
    mov al, [row]
    cmp al, [height]
    jle print_row_rect

    ; Return to main menu
    jmp menu_start

; --- SQUARE Drawing Routine ---
draw_square:
    ; Clear registers used by syscalls
    xor eax, eax
    xor ebx, ebx
    xor ecx, ecx
    xor edx, edx

    ; Prompt for side length
    mov eax, 4
    mov ebx, 1
    mov ecx, prompt_side
    mov edx, 26
    int 0x80

    ; Read side input
    mov eax, 3
    mov ebx, 0
    mov ecx, input_dimension_raw
    mov edx, 2
    int 0x80

    ; Validate side length input
    mov al, [input_dimension_raw]
    cmp al, '1'
    jl shape_invalid_handler_return
    cmp al, '9'
    jg shape_invalid_handler_return
    cmp byte [input_dimension_raw+1], 10 ; Check for newline
    jne shape_invalid_handler_return

    sub al, '0'
    mov [side], al

    ; Initialize row = 1
    mov byte [row], 1

print_row_square:
    ; Set col = side for each row
    mov al, [side]
    mov [col], al

print_star_square:
    ; Print '*'
    mov eax, 4
    mov ebx, 1
    mov ecx, star
    mov edx, 1
    int 0x80

    ; Decrement col
    dec byte [col]
    cmp byte [col], 0
    jne print_star_square

    ; Print newline after each row
    mov eax, 4
    mov ebx, 1
    mov ecx, newline
    mov edx, 1
    int 0x80

    ; Increment row and check against side
    inc byte [row]
    mov al, [row]
    cmp al, [side]
    jle print_row_square

    ; Return to main menu
    jmp menu_start

; --- TRIANGLE Drawing Routine ---
draw_triangle:
    ; Clear registers used by syscalls
    xor eax, eax
    xor ebx, ebx
    xor ecx, ecx
    xor edx, edx

    ; Print prompt to the user for height
    mov eax, 4
    mov ebx, 1
    mov ecx, prompt_height
    mov edx, 21
    int 0x80

    ; Read two characters from user (digit + newline)
    mov eax, 3
    mov ebx, 0
    mov ecx, input_dimension_raw
    mov edx, 2
    int 0x80

    ; Error Handling: Check if input is a single digit ('1'-'9') followed by newline
    mov al, [input_dimension_raw]
    cmp al, '1'
    jl shape_invalid_handler_return
    cmp al, '9'
    jg shape_invalid_handler_return

    mov bl, [input_dimension_raw+1]
    cmp bl, 10
    jne shape_invalid_handler_return

    ; Convert from ASCII to number ('5' - '0' = 5)
    sub al, '0'
    mov [height], al

    ; Initialize row = 1
    mov byte [row], 1

print_row_triangle:
    ; Set col = row (i.e., print 'row' number of stars)
    mov al, [row]
    mov [col], al

print_star_triangle:
    ; Print one '*'
    mov eax, 4
    mov ebx, 1
    mov ecx, star
    mov edx, 1
    int 0x80

    ; Decrease column count
    dec byte [col]
    cmp byte [col], 0
    jne print_star_triangle

    ; Print newline after row
    mov eax, 4
    mov ebx, 1
    mov ecx, newline
    mov edx, 1
    int 0x80

    ; Increment row and compare to height
    inc byte [row]
    mov al, [row]
    cmp al, [height]
    jle print_row_triangle

    ; Return to main menu
    jmp menu_start

; ##########################################################################
; --- Common Shape Input Validation Handler ---
; This routine is jumped to if a shape's dimension input is invalid (1-9).
; It prints a generic error and then returns to the main menu.
; ##########################################################################
shape_invalid_handler_return:
    ; Print error message for invalid shape dimension input
    mov eax, 4
    mov ebx, 1
    mov ecx, shape_invalid_msg
    mov edx, 50
    int 0x80
    ; Print a newline after error for readability
    mov eax, 4
    mov ebx, 1
    mov ecx, newline
    mov edx, 1
    int 0x80
    jmp menu_start ; Return to main menu


draw_diamond_yeee:
    mov eax, 4
    mov ebx, 1
    mov ecx, prompt_circle
    mov edx, 20
    int 0x80

    mov eax, 3
    mov ebx, 0
    mov ecx, diamond_radius_raw_input
    mov edx, 2
    int 0x80

    mov al, [diamond_radius_raw_input]
    cmp al, '5'
    jl diamond_invalid_input
    cmp al, '9'
    jg diamond_invalid_input
    cmp byte [diamond_radius_raw_input+1], 10
    jne diamond_invalid_input

    sub al, '0'
    mov [diamond_radius_num], al

    xor ecx, ecx
.diamond_top:
    mov al, [diamond_radius_num]
    cmp cl, al
    jg .diamond_bottom

    movzx eax, byte [diamond_radius_num]
    sub eax, ecx
    mov edx, eax
    call print_spaces

    mov edx, ecx
    shl edx, 1
    add edx, 1
    call print_stars

    call print_newline
    inc cl
    jmp .diamond_top

.diamond_bottom:
    dec cl
    dec cl
.diamond_bottom_loop:
    cmp cl, 0xFF
    je diamond_done

    movzx eax, byte [diamond_radius_num]
    sub eax, ecx
    mov edx, eax
    call print_spaces

    mov edx, ecx
    shl edx, 1
    add edx, 1
    call print_stars

    call print_newline
    dec cl
    jmp .diamond_bottom_loop

diamond_invalid_input:
    mov eax, 4
    mov ebx, 1
    mov ecx, circle_radius_error_msg
    mov edx, 32
    int 0x80
    call print_newline
    jmp menu_start

diamond_done:
    jmp menu_start
print_spaces:
    push ecx
    mov ecx, edx

.sp_loop:
    cmp ecx, 0
    je .sp_done

    push ecx
    mov eax, 4
    mov ebx, 1
    mov ecx, space_char
    mov edx, 1
    int 0x80
    pop ecx

    dec ecx
    jmp .sp_loop

.sp_done:
    pop ecx
    ret
; ===== Print Stars =====
print_stars:
    push ecx
    mov ecx, edx

.st_loop:
    cmp ecx, 0
    je .st_done

    push ecx
    mov eax, 4
    mov ebx, 1
    mov ecx, star
    mov edx, 1
    int 0x80
    pop ecx

    dec ecx
    jmp .st_loop

.st_done:
    pop ecx
    ret

; ===== Print Newline =====
print_newline:
    push ecx
    push edx

    mov eax, 4
    mov ebx, 1
    mov ecx, newline
    mov edx, 1
    int 0x80

    pop edx
    pop ecx
    ret

; ##########################################################################
; --- Program Exit ---
; ##########################################################################
exit_program:
    mov eax, 1                 ; syscall number for sys_exit
    xor ebx, ebx               ; exit code 0
    int 0x80                   ; call the kernel

