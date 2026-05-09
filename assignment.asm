%macro print 2
    mov eax, 4
    mov ebx, 1
    mov ecx, %1
    mov edx, %2
    int 0x80
%endmacro

%macro read 2
    mov eax, 3
    mov ebx, 0
    mov ecx, %1
    mov edx, %2
    int 0x80
%endmacro

section .data
    msg_menu        db "--- Automatic Vending Machine ---", 0xA
                    db "Happy shopping!", 0xA
                    db "1. Coca-Cola Classic       RM 3", 0xA
                    db "2. Pepsi Black             RM 3", 0xA
                    db "3. 100PLUS Original        RM 3", 0xA
                    db "4. Spritzer Mineral Water  RM 2", 0xA
                    db "5. Yeo's Chrysanthemum Tea RM 2", 0xA
                    db "6. Milo Active-Go          RM 3", 0xA
                    db "7. Nescafe Original        RM 3", 0xA
                    db "8. Red Bull Energy Drink   RM 5", 0xA
                    db "9. Pokka Ice Lemon Tea     RM 4", 0xA
                    db "10. Maringold HL Milk      RM 3", 0xA
                    db "11. Ribena Blackcurrant    RM 4", 0xA
                    db "12. Vida Vitamin C         RM 4", 0xA
                    db "13. F&N Seasons Soya Bean  RM 2", 0xA
                    db "14. Evian Natural Mineral  RM 6", 0xA
                    db "15. Monster Energy drink   RM 8", 0xA
                    db "16. Exit", 0xA
                    db "Please enter an option [1-16 only]: ", 0
    len_menu        equ $ - msg_menu

    msg_invalid     db "Invalid input! Try again.", 0xA, 0
    len_invalid     equ $ - msg_invalid

    ; Prices
    price1 dd 3
    price2 dd 3
    price3 dd 3
    price4 dd 2
    price5 dd 2
    price6 dd 3
    price7 dd 3
    price8 dd 5
    price9 dd 4
    price10 dd 3
    price11 dd 4
    price12 dd 4
    price13 dd 2
    price14 dd 6
    price15 dd 8
    
    ; Stock
    stock1 dd 50
    stock2 dd 50
    stock3 dd 50
    stock4 dd 50
    stock5 dd 50
    stock6 dd 50
    stock7 dd 50
    stock8 dd 50
    stock9 dd 50
    stock10 dd 50
    stock11 dd 50
    stock12 dd 50
    stock13 dd 50
    stock14 dd 50
    stock15 dd 50

    ; Cart
    cart1 dd 0
    cart2 dd 0
    cart3 dd 0
    cart4 dd 0
    cart5 dd 0
    cart6 dd 0
    cart7 dd 0
    cart8 dd 0
    cart9 dd 0
    cart10 dd 0
    cart11 dd 0
    cart12 dd 0
    cart13 dd 0
    cart14 dd 0
    cart15 dd 0

    msg_receipt_hdr db 0xA, "--- YOUR SHOPPING CART ---", 0xA, 0
    len_receipt_hdr equ $ - msg_receipt_hdr
    
    n1 db "Coca-Cola x", 0
    n2 db "Pepsi Black x", 0
    n3 db "100PLUS x", 0
    n4 db "Spritzer x", 0
    n5 db "Yeo's Tea x", 0
    n6 db "Milo x", 0
    n7 db "Nescafe x", 0
    n8 db "Red Bull x", 0
    n9 db "Pokka Tea x", 0
    n10 db "HL Milk x", 0
    n11 db "Ribena x", 0
    n12 db "Vida VitC x", 0
    n13 db "Soya Bean x", 0
    n14 db "Evian x", 0
    n15 db "Monster x", 0

    buy_more_msg db 0xA, "Buy more? (1:YES, 0:NO): ", 0
    len_buy_more equ $ - buy_more_msg
    
    payment_prompt db 0xA, "FINAL TOTAL: RM ", 0
    len_payment_prompt equ $ - payment_prompt

    msg_pay_insert db "Insert money (Max RM 50): ", 0
    len_pay_insert equ $ - msg_pay_insert

    msg_return_money db "Machine returns money! Only RM 1-50 accepted.", 0xA, 0
    len_return_money equ $ - msg_return_money

    msg_balance_due db "Balance due: RM ", 0
    len_balance_due equ $ - msg_balance_due

    msg_change db 0xA, "Success! Your change: RM ", 0
    len_change equ $ - msg_change

    msg_out_of_stock db 0xA, "OUT OF STOCK!", 0xA, 0
    len_out_of_stock equ $ - msg_out_of_stock
    
    msg_stock_info db "   Stock: ", 0
    len_stock_info equ $ - msg_stock_info
    
    msg_quantity db "Enter Quantity (Maximum 9 per batch): ", 0
    len_quantity equ $ - msg_quantity

    total dd 0

section .bss
    choice resb 4
    quantity resb 8
    buy_more_input resb 4
    pay_input resb 8
    result_buf resb 12
    current_stock_ptr resd 1
    current_cart_ptr resd 1
    current_price_ptr resd 1

section .text
    global _start

_start:
    print msg_menu, len_menu
    read choice, 4
    
    mov al, [choice]
    mov bl, [choice+1]
    
    cmp al, '1'
    jne .check_single
    
    cmp bl, '0'
    je .s10
    cmp bl, '1'
    je .s11
    cmp bl, '2'
    je .s12
    cmp bl, '3'
    je .s13
    cmp bl, '4'
    je .s14
    cmp bl, '5'
    je .s15
    cmp bl, '6'
    je exit

.check_single:
    cmp bl, 0xA
    jne .invalid
    cmp al, '1'
    je .s1
    cmp al, '2'
    je .s2
    cmp al, '3'
    je .s3
    cmp al, '4'
    je .s4
    cmp al, '5'
    je .s5
    cmp al, '6'
    je .s6
    cmp al, '7'
    je .s7
    cmp al, '8'
    je .s8
    cmp al, '9'
    je .s9

.invalid:
    print msg_invalid, len_invalid
    jmp _start

; --- Pointer Assignment ---
.s1:
    mov dword [current_stock_ptr], stock1
    mov dword [current_cart_ptr], cart1
    mov dword [current_price_ptr], price1
    jmp process_request
.s2:
    mov dword [current_stock_ptr], stock2
    mov dword [current_cart_ptr], cart2
    mov dword [current_price_ptr], price2
    jmp process_request
.s3:
    mov dword [current_stock_ptr], stock3
    mov dword [current_cart_ptr], cart3
    mov dword [current_price_ptr], price3
    jmp process_request
.s4:
    mov dword [current_stock_ptr], stock4
    mov dword [current_cart_ptr], cart4
    mov dword [current_price_ptr], price4
    jmp process_request
.s5:
    mov dword [current_stock_ptr], stock5
    mov dword [current_cart_ptr], cart5
    mov dword [current_price_ptr], price5
    jmp process_request
.s6:
    mov dword [current_stock_ptr], stock6
    mov dword [current_cart_ptr], cart6
    mov dword [current_price_ptr], price6
    jmp process_request
.s7:
    mov dword [current_stock_ptr], stock7
    mov dword [current_cart_ptr], cart7
    mov dword [current_price_ptr], price7
    jmp process_request
.s8:
    mov dword [current_stock_ptr], stock8
    mov dword [current_cart_ptr], cart8
    mov dword [current_price_ptr], price8
    jmp process_request
.s9:
    mov dword [current_stock_ptr], stock9
    mov dword [current_cart_ptr], cart9
    mov dword [current_price_ptr], price9
    jmp process_request
.s10:
    mov dword [current_stock_ptr], stock10
    mov dword [current_cart_ptr], cart10
    mov dword [current_price_ptr], price10
    jmp process_request
.s11:
    mov dword [current_stock_ptr], stock11
    mov dword [current_cart_ptr], cart11
    mov dword [current_price_ptr], price11
    jmp process_request
.s12:
    mov dword [current_stock_ptr], stock12
    mov dword [current_cart_ptr], cart12
    mov dword [current_price_ptr], price12
    jmp process_request
.s13:
    mov dword [current_stock_ptr], stock13
    mov dword [current_cart_ptr], cart13
    mov dword [current_price_ptr], price13
    jmp process_request
.s14:
    mov dword [current_stock_ptr], stock14
    mov dword [current_cart_ptr], cart14
    mov dword [current_price_ptr], price14
    jmp process_request
.s15:
    mov dword [current_stock_ptr], stock15
    mov dword [current_cart_ptr], cart15
    mov dword [current_price_ptr], price15
    jmp process_request

process_request:
    print msg_quantity, len_quantity
    print msg_stock_info, len_stock_info
    mov esi, [current_stock_ptr]
    mov eax, [esi]
    call display_numeric
    
    read quantity, 8
    
    ; --- Limit Logic: 1-9 only ---
    mov al, [quantity]      ; Get first character
    mov bl, [quantity+1]    ; Get second character (should be 0xA)
    
    ; 1. Check if second char is newline (prevents 2-digit inputs)
    cmp bl, 0xA
    jne .invalid_qty
    
    ; 2. Check if first char is between '1' and '9'
    cmp al, '1'
    jl .invalid_qty
    cmp al, '9'
    jg .invalid_qty
    
    ; Convert ASCII to Integer
    sub al, '0'
    movzx ebx, al           ; ebx = requested quantity (1-9)

    ; --- Stock Check ---
    mov esi, [current_stock_ptr]
    mov eax, [esi]          
    cmp eax, ebx
    jl .out_of_stock
    
    sub eax, ebx
    mov [esi], eax          
    
    mov edi, [current_cart_ptr]
    add [edi], ebx
    
    mov eax, [current_price_ptr]
    mov eax, [eax]          
    mul ebx                 
    add [total], eax        
    
    jmp buy_more_logic

.invalid_qty:
    print msg_invalid, len_invalid
    jmp process_request      ; Ask for quantity again

.out_of_stock:
    print msg_out_of_stock, len_out_of_stock
    jmp _start

buy_more_logic:
    print buy_more_msg, len_buy_more
    read buy_more_input, 4
    mov al, [buy_more_input]
    cmp al, '1'
    je _start
    cmp al, '0'
    je show_cart
    jmp buy_more_logic

show_cart:
    print msg_receipt_hdr, len_receipt_hdr
    ; Printing cart 1 to 15 logic
    mov eax, [cart1]
    test eax, eax
    jz .c2
    print n1, 11
    mov eax, [cart1]    ; <-- FIX: Reload cart quantity
    call display_numeric
.c2:
    mov eax, [cart2]
    test eax, eax
    jz .c3
    print n2, 13
    mov eax, [cart2]    ; <-- FIX: Reload cart quantity
    call display_numeric
.c3:
    mov eax, [cart3]
    test eax, eax
    jz .c4
    print n3, 9
    mov eax, [cart3]
    call display_numeric
.c4:
    mov eax, [cart4]
    test eax, eax
    jz .c5
    print n4, 10
    mov eax, [cart4]
    call display_numeric
.c5:
    mov eax, [cart5]
    test eax, eax
    jz .c6
    print n5, 11
    mov eax, [cart5]
    call display_numeric
.c6:
    mov eax, [cart6]
    test eax, eax
    jz .c7
    print n6, 6
    mov eax, [cart6]
    call display_numeric
.c7:
    mov eax, [cart7]
    test eax, eax
    jz .c8
    print n7, 9
    mov eax, [cart7]
    call display_numeric
.c8:
    mov eax, [cart8]
    test eax, eax
    jz .c9
    print n8, 10
    mov eax, [cart8]
    call display_numeric
.c9:
    mov eax, [cart9]
    test eax, eax
    jz .c10
    print n9, 11
    mov eax, [cart9]
    call display_numeric
.c10:
    mov eax, [cart10]
    test eax, eax
    jz .c11
    print n10, 9
    mov eax, [cart10]
    call display_numeric
.c11:
    mov eax, [cart11]
    test eax, eax
    jz .c12
    print n11, 8
    mov eax, [cart11]
    call display_numeric
.c12:
    mov eax, [cart12]
    test eax, eax
    jz .c13
    print n12, 11
    mov eax, [cart12]
    call display_numeric
.c13:
    mov eax, [cart13]
    test eax, eax
    jz .c14
    print n13, 11
    mov eax, [cart13]
    call display_numeric
.c14:
    mov eax, [cart14]
    test eax, eax
    jz .c15
    print n14, 6
    mov eax, [cart14]
    call display_numeric
.c15:
    mov eax, [cart15]
    test eax, eax
    jz payment
    print n15, 9
    mov eax, [cart15]
    call display_numeric

payment:
    print payment_prompt, len_payment_prompt
    mov eax, [total]
    call display_numeric

payment_loop:
    print msg_pay_insert, len_pay_insert
    read pay_input, 8
    
    mov esi, pay_input
    call string_to_int
    
    cmp eax, 50
    jg .return_money        
    cmp eax, 0
    jle .invalid_pay

    mov ebx, [total]
    sub ebx, eax
    mov [total], ebx
    cmp dword [total], 0
    jg .still_owe
    jl .give_change
    je .exact

.return_money:
    print msg_return_money, len_return_money
    jmp payment_loop

.invalid_pay:
    print msg_invalid, len_invalid
    jmp payment_loop

.still_owe:
    print msg_balance_due, len_balance_due
    mov eax, [total]
    call display_numeric
    jmp payment_loop

.give_change:
    print msg_change, len_change
    mov eax, [total]
    neg eax
    call display_numeric
    jmp exit

.exact:
    print msg_change, len_change
    mov eax, 0
    call display_numeric
    jmp exit

; --- Subroutines ---

string_to_int:
    xor eax, eax            
.loop:
    movzx ecx, byte [esi]
    cmp cl, 0xA             
    je .done
    cmp cl, '0'
    jl .done
    cmp cl, '9'
    jg .done
    sub cl, '0'
    imul eax, 10
    add eax, ecx
    inc esi
    jmp .loop
.done:
    ret

display_numeric:
    mov edi, result_buf + 10
    mov byte [edi], 0xA
    dec edi
    mov ebx, 10
.num_loop:
    xor edx, edx
    div ebx
    add dl, '0'
    mov [edi], dl
    test eax, eax
    jz .num_done
    dec edi
    jmp .num_loop
.num_done:
    mov edx, result_buf + 11
    sub edx, edi
    mov ecx, edi
    mov ebx, 1
    mov eax, 4
    int 0x80
    ret

exit:
    mov eax, 1
    xor ebx, ebx
    int 0x80