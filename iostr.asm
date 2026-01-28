;nev : Pintye Abel  csoport : 513/2
;azonosito : paim2498 

%include 'mio.inc'

global NewLine, WriteSpace, ReadStr, ReadLnStr, WriteStr, WriteLnStr

section .text

NewLine:

    push    eax

    mov     eax, 0xA                ;ujsorkaraktert iratunk ki
    call    mio_writechar

    pop     eax

ret 

WriteSpace:

    push    eax

    mov     eax, 0x20               ;space-t iratunk ki
    call    mio_writechar

    pop     eax

ret

;in : esi - karakterlanc kezdocim, ecx - karakterlanc max hossz
ReadStr:

    push    eax
    push    ebx
    mov     ebx, ecx                ;kimentem az ecx-et mert az lesz a ciklusregiszterem
    push    ecx

    xor     ecx, ecx
    xor     eax, eax

.loop:

    call    mio_readchar

    cmp     al, 0x8                 ;ha backspace
    je      .bs

    cmp     al, 0xD                 ;ha enter
    je      .end

    call    mio_writechar

    ;ha belefer meg a stringbe akkor elmentjuk
    mov     [esi + ecx], al
    inc     ecx

    jmp     .loop

.bs:    
    ;ha az elso karakter a backspace akkor ignoraljuk
    test    ecx, ecx
    jz      .loop

    ;ha nem az elso karakter es belefer a stringbe
    dec     ecx

    call    mio_writechar           ;visszalepunk a kurzorral egyet a backspace karakter kiirasaval
    
    mov     al, 0x20                ;kiirunk egy space-t
    call    mio_writechar

    mov     al, 0x8                 ;visszalepunk a kurzorral
    call    mio_writechar

    jmp     .loop

.end:

    mov     byte [esi + ecx], 0

    pop     ecx
    pop     ebx
    pop     eax

ret

;in : esi - karakterlanc kezdocim
WriteStr:

    push    eax
    push    ecx

    xor     ecx, ecx

.loop:

    cmp     byte [esi + ecx], 0                 ;ha string vege akkor megallunk
    je      .end

    mov     al, [esi + ecx]                     ;kiirjuk a karaktereket
    
    call    mio_writechar   
    inc     ecx

    jmp     .loop

.end:
    
    pop     ecx
    pop     eax

ret

;in : esi - karakterlanc kezdocim, ecx - karakterlanc max hossz
ReadLnStr:

    push    eax
    push    ebx
    mov     ebx, ecx                ;kimentem az ecx-et mert az lesz a ciklusregiszterem
    push    ecx

    xor     ecx, ecx
    xor     eax, eax

.loop:

    call    mio_readchar

    cmp     al, 0x8                 ;ha backspace
    je      .bs

    cmp     al, 0xD                 ;ha enter
    je      .end

    call    mio_writechar

    ;ha belefer meg a stringbe akkor elmentjuk
    mov     [esi + ecx], al
    inc     ecx
    
    jmp     .loop
    
.bs:    
    ;ha az elso karakter a backspace akkor ignoraljuk
    test    ecx, ecx
    jz      .loop

    ;ha nem az elso karakter es belefer a stringbe
    dec     ecx

    call    mio_writechar               ;visszalepunk a kurzorral egyet a backspace karakter kiirasaval
    
    mov     al, 0x20                    ;kiirunk egy space-t
    call    mio_writechar

    mov     al, 0x8                     ;visszalepunk a kurzorral
    call    mio_writechar

    jmp     .loop

.end:

    call    NewLine                     ;kiir ujsor, meg a stc elott mert a call elrontja a cf-et
    mov     byte [esi + ecx], 0
    
    pop     ecx
    pop     ebx
    pop     eax

ret

;in : esi - karakterlanc kezdocim
WriteLnStr:

    push    eax
    push    ecx

    xor     ecx, ecx

.loop:

    cmp     byte [esi + ecx], 0         ;ha string vege akkor megallunk
    je      .end

    mov     al, [esi + ecx]             ;kiirjuk a karaktereket
    
    call    mio_writechar   
    inc     ecx

    jmp     .loop

.end:
    
    pop     ecx
    pop     eax
    call    NewLine                     ;kiir ujsor

ret