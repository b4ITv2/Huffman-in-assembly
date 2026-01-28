%include "binary_tree.inc"
%include "file_stream.inc"

global encode_huffman, decode_huffman

section .data

    hf_a dd 0
    eof  dd 0

section .text

;in : esi - bemeneti adat cime
;     edi - kimeneti puffer cime
;     edx - huffman tabla cime
;     ecx - bemeneti adat hossza
;out : eax - kodolt adat hossza
encode_huffman:
    
    push    esi
    push    edi
    push    ecx
    push    edx
    push    ebp
    push    ebx

    xor     eax, eax                                        ;kimeneti hossz (bitekben)
    xor     ebp, ebp                                        ;bit szamlalo
    mov     byte [edi], 0                                   ;elso bajt nullazasa

    ;eloszor kiszamoljuk a varhato meretet
    call    calculate_size
    jc      .not_worth

.process_char:

    push    ecx
    push    esi
    push    edx

    movzx   ecx, byte [esi]                                 ;betoltom az inputbol az elso karaktert

    ;megfelelo index megalkotasa a huffman tablazatba
    imul    ecx, HUFFMAN_ELEMENT_SIZE                   
    add     ecx, edx

    movzx   ebx, byte [ecx + huffman_element.length]        ;kod hossza
    add     eax, ebx                                        ;noveljuk a hosszt bitenkent
    mov     esi, [ecx + huffman_element.code]               ;kod betoltese

    ;elorehozzuk az ertekes biteket
    mov     ecx, 32
    sub     ecx, ebx

    shl     esi, cl
    mov     ecx, ebx
    mov     edx, 0x80000000                                 ;maszk elokeszitese


.copy_bits:

    test    ebx, ebx                                        ;ha 0 a kod hossza akkor jon a kovetkezo karakter
    jz      .next_char

    shl     byte [edi], 1                                   ;hely a kovetkezo bitnek
    test    esi, edx                                        ;aktualis bit tesztelese
    jz      .skip_bit
    or      byte [edi], 1                                   ;1 es bit beszurasa

.skip_bit:

    shr     edx, 1                                          ;kovetkezo maszk
    inc     ebp                                             ;bit szamlalo novelese
    cmp     ebp, 8                                          ;ha 8 bit akkor kesz
    jne     .continue

    inc     edi                                             ;kovetkezo bajt
    mov     byte [edi], 0                                   ;uj bajt nullazasa
    xor     ebp, ebp                                        ;bit szamlalo nullazasa

.continue:

    dec     ebx
    jmp     .copy_bits

.next_char:

    pop     edx
    pop     esi
    pop     ecx

    inc     esi

    loop    .process_char

    ;utolso bajt kitoltese ha szukseges
    test    ebp, ebp
    jz      .done

    add     eax, ebp                                        ;utolso bajt bitjei

    ;fennmarado bitek balra igazitasa
    mov     ecx, 8
    sub     ecx, ebp                                        ;helyes bit szamlalo hasznalata
    shl     byte [edi], cl

.done:

    shr     eax, 3 

    clc

    pop     ebx
    pop     ebp
    pop     edx
    pop     ecx
    pop     edi
    pop     esi

ret

.not_worth:

    stc

    pop     ebx
    pop     ebp
    pop     edx
    pop     ecx
    pop     edi
    pop     esi

ret

;in : esi - bemeneti adat cime 
;     ecx - bemeneti adat hossza
;     edx - a huffman tabla cime
;out : cf = 1 hiba
calculate_size:

    push    ebx
    push    ecx
    push    esi
    push    edx
    push    eax
    
    mov     ebx, ecx                                        ;eredeti meret mentese
    xor     eax, eax                                        ;kimeneti hossz nullazasa
    
.calc_size:

    push    ecx                                             ;mentjuk a szamlalot
    
    movzx   ecx, byte [esi]                                 ;karakter betoltese
    imul    ecx, HUFFMAN_ELEMENT_SIZE
    add     ecx, edx

    movzx   ecx, byte [ecx + huffman_element.length]
    add     eax, ecx                                        ;noveljuk a hosszt

    pop     ecx                                             ;visszaallitjuk a szamlalot

    inc     esi

    loop    .calc_size

    shr     eax, 3                                          ;biteket bajtokka alakit
    add     eax, 0x400                                      ;fejlec
    
    cmp     eax, ebx                                        ;osszehasonlitas az eredeti merettel
    ja      .end_error                                      ;ha nagyobb, nem eri meg

    clc
   
    pop     eax
    pop     edx
    pop     esi
    pop     ecx
    pop     ebx
    
ret

.end_error:

    stc

    pop     eax
    pop     edx
    pop     esi
    pop     ecx
    pop     ebx

ret

;in : esi - bemeneti adat cime
;     edi - kimeneti puffer cime
;     edx - huffman tabla cime
;     ecx - bemeneti adat hossza
;     hf_a - segedvaltozo
;     eof - segedvaltozo
;out : edi - kimeneti puffer cime
decode_huffman:

    push    eax
    push    ebx
    push    edx
    push    ebp
    push    edi
    push    esi
    push    ecx

    mov     [hf_a], edx

    add     ecx, esi

    mov     [eof], ecx                                      ;az allomany veget megjegyzem

    xor     eax, eax                                        ;ideigles kod tarolo
    xor     ecx, ecx                                        ;bit pozicioja a bajtban
    xor     ebp, ebp                                        ;bit szamlalo

.process_byte:

    xor     edx, edx

    mov     dl, byte [esi]                                  ;elso bajtot betoltjuk
    mov     ebx, 0x80

.process_bit_loop:

    test    dl, bl                                          ;maszkoljuk az elso bitet
    jz      .bit_is_zero                                    ;ha nulla az elso bit

    or      eax, 1                                          ;beallitjuk a legalso bitet

.bit_is_zero:

    inc     ebp                                             ;bit szamlalo novelese

    shr     ebx, 1
    jnz     .check_code

    inc     esi                                             ;kovetkezo bemeneti byte
    cmp     esi, [eof]                                      ;ellenorizzuk hogy tulleptuk e az adattartomany veget
    jae      .end

    call    check                                           ;jelenlegi megmaradt kod ellenorzese

    shl     eax, 1                                          ;helyet a kovetkezo bitnek

    jmp     .process_byte

.check_code:

    ;megnezzuk hogy van e ugyanolyan kod a huffman tablaztban

    call    check

    shl     eax, 1                                          ;helyet a kovetkezo bitnek

    jmp     .process_bit_loop

.end:

    call    check                                           ;utolso bitekbol osszerakott kod ellenorzese
    
    pop     ecx
    pop     esi
    pop     edi
    pop     ebp
    pop     edx
    pop     ebx
    pop     eax

ret

;in : ecx - osztando
;out : ecx - hanyados
div_by_5:

    push    eax
    push    edx
    push    ebx

    mov     ebx, 5                                          ;5-el fogok osztani

    mov     eax, ecx
    xor     edx, edx
    div     ebx

    mov     ecx, eax                                        ;hanyados athelyezem

    pop     ebx
    pop     edx
    pop     eax

ret

check:

    push    ebx
    push    edx
    push    ecx

    xor     ecx, ecx

    mov     edx, [hf_a]                                     ;edx-be betoltom a huffman tabla cimet

.check_table:

    movzx   ebx, byte [edx + huffman_element.length + ecx]  ;betoltjuk a kod hosszt
    
    cmp     ebp, ebx                                        ;megnezzuk a kod hossz megegyezik e
    jne     .next_table_entry

    mov     ebx, [edx + huffman_element.code + ecx]         ;betoltjuk a kodot
    
    cmp     eax, ebx                                        ;megnezzuk a kodot megegyezik e
    jne     .next_table_entry

    ;ha megegyezik akkor elvegezem a megfelelo muveleteket
    call    div_by_5
    ;ekkor ecx a karakter ascii kodja
    mov     byte [edi], cl                                  ;eltarolom a kimeneti pufferbe
    
    inc     edi                                             ;novelem a kimeneti allomany indexet

    xor     eax, eax                                        ;a kod mar nem kell
    xor     ebp, ebp                                        ;uj hossz kovetkezik

    pop     ecx
    pop     edx
    pop     ebx

    ret

.next_table_entry:

    add     ecx, 5                                          ;novelem a huffman tabla indexet
    cmp     ecx, 0x500                                      ;ha nincs vege a tablanak akkor meg ellenorizzuk
    jb      .check_table

    pop     ecx
    pop     edx
    pop     ebx

ret