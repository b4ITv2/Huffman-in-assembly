;nev : Pintye Abel  csoport : 513/2
;azonosito : paim2498 

global StrLen, StrCat, StrUpper, StrLower, StrCompact

section .text

;in : esi - karakterlanc kezdocim out : eax - karakterlanc hossza
StrLen:

    push    ecx

    xor     ecx, ecx

.loop:

    cmp     byte [esi + ecx], 0             ;ha null akkor vege
    je      .end

    inc     ecx

    jmp     .loop

.end:

    mov     eax, ecx

    pop     ecx

ret

;in : edi - karakterlanc amihez hozzafuzok, esi - karakterlanc amit hozzafuzok
StrCat:

    push    ecx
    push    eax
    push    edi                     ;az eredeti cimet elmentem mert modositom kozbe az edi-t

    push    esi                     ;elmentem az esi-t ideiglenesen
    
    lea     esi, [edi]              ;betoltom az esi-be az edi cimet
    xor     eax, eax                
    call    StrLen                  ;megkapom eax-be az edi hosszat null karakter nelkul
    
    mov     ecx, eax                ;elmentem az ecx-be 
    
    pop     esi                     ;visszaallitom az esi-t eredeti ertekere

    add     edi, ecx

    xor     ecx, ecx                ;ecx index-el megyek vegi a masodik stringen

.loop:

    cmp     byte [esi + ecx], 0
    je      .end

    mov     al, [esi + ecx]         ;elmentem az al-be a masolando karaktert

    mov     [edi], al               ;masolom az elso stringbe
    inc     edi
    inc     ecx

    jmp     .loop

.end:

    mov     byte [edi], 0

    pop     edi
    pop     eax
    pop     ecx

ret

;in : esi - karakterlanc kezdocim
StrUpper:

    push    ecx
    push    eax

    xor     ecx, ecx

.loop:

    cmp     byte [esi + ecx], 0                 ;ha null akkor vege
    je      .end

    mov     al, [esi + ecx]                     ;al-ben van az aktualis karakter

    cmp     al, 0x61                            ;'a'-nak az ascii kodja
    jl      .ignore                             ;ha nem kisbetu akkor ignoraljuk
    
    cmp     al, 0x7A                            ;'z'-nek az ascii kodja
    jg      .ignore                             ;ha nem kisbetu akkor ignoraljuk

    ;ha kisbetu
    sub     al, 0x20                            ;nagybetuve alakitjuk

    mov     [esi + ecx], al                     ;folulirjuk az eredeti karaktert
    inc     ecx

    jmp     .loop

.ignore:

    inc     ecx
    jmp     .loop

.end:

    pop     eax
    pop     ecx

ret

;in : esi - karakterlanc kezdocim
StrLower:

    push    ecx
    push    eax

    xor     ecx, ecx

.loop:

    cmp     byte [esi + ecx], 0                 ;ha null akkor vege
    je      .end

    mov     al, [esi + ecx]                     ;al-ben van az aktualis karakter

    cmp     al, 0x41                            ;'A'-nak az ascii kodja
    jl      .ignore                             ;ha nem nagybetu akkor ignoraljuk

    cmp     al, 0x5A                            ;'Z'-nek az ascii kodja
    jg      .ignore                             ;ha nem nagybetu akkor ignoraljuk

    ;ha nagybetu
    add     al, 0x20                            ;kisbetuve alakitjuk

    mov     [esi + ecx], al                     ;folulirjuk az eredeti karaktert
    inc     ecx

    jmp     .loop

.ignore:

    inc     ecx
    jmp     .loop

.end:

    pop     eax
    pop     ecx

ret

;in : esi - karakterlanc kezdocim out : edi - a kompakt karakterlanc kezdocime
StrCompact:

    push    ecx
    push    eax
    push    edi                                 ;eltarolom az eredeti cimet

    xor     ecx, ecx

.loop:

    cmp     byte [esi + ecx], 0                 ;ha null akkor vege
    je      .end

    mov     al, [esi + ecx]                     ;al-ben van az aktualis karakter

    cmp     al, 0x9                             ;ha tab
    je      .ignore

    cmp     al, 0xD                             ;ha kocsivissza
    je      .ignore

    cmp     al, 0xA                             ;ha soremeles
    je      .ignore

    cmp     al, 0x20                            ;ha space
    je      .ignore

    mov     byte [edi], al
    inc     edi
    inc     ecx

    jmp     .loop

.ignore:

    inc     ecx
    jmp     .loop

.end:

    mov     byte [edi], 0                       ;lezarom a stringet

    pop     edi                                 ;visszateritem az eredeti cimet
    pop     eax
    pop     ecx

ret