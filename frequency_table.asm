%include "iostr.inc"

global build_frequency_table, extract_min_freq, read_frequency_table

section .text

;in : esi - bemeneti adatok cime
;     eax - seged tabla cime
;     ebx - bemeneti adatok hossza
;     edi - gyakorisag tablanak foglalt hely cime
;out : edi - gyakorisag tabla cime
build_frequency_table:

    push    ecx
    push    edx
    push    ebp

    ;nullazom a gyakorisag tablat
    call    initialize_frequency_table

    ;feldolgozom a bemeneti adatokat

    mov     dword [edi + 0x400], ebx                   ;tabla vegere helyezzuk helyezzuk az adat meretet
    mov     ecx, ebx                                   ;eddig csinaljuk

.process:

    movzx   ebp, byte [esi]                             ;karakter ascii kodja

    mov     byte [eax + ebp], 1                         ;igazra allitom a gyakorisagat az elemnek

    lea     edx, [edi + ebp * 4]                        ;aktualis index

    inc     dword [edx]                                 ;novelem a karakter elofordlasi szamat

    inc     esi                                         ;tovabblepunk a bemeneti adatokon, itt byteonkent

    loop    .process                                    ;csokkenti az ecx-et ha nagyobb mint nulla akkor ujraindul a ciklus

    pop     ebp
    pop     edx
    pop     ecx

ret

;in : esi - gyakorisag tabla cime
;     eax - seged tabla cime
;out : edi - elem gyakorisaga
;      ebx - elem ascii erteke
;      cf = 1 ha ures a gyakorisag tabla
extract_min_freq:

    push    edx
    push    ecx
    push    ebp

    xor     ebx, ebx                                    ;ha nincs min ne legyen access violation
    xor     ecx, ecx                                    ;nullazom a ciklusregisztert
    mov     edi, 0x7FFFFFFF                             ;ez lesz a minimum
    xor     edx, edx

.loop:

    mov     ebp, dword [esi + ecx]

    push    ecx                                         ;elementem a gyakorisag tabla indexet

    shr     ecx, 2                                      ;osztok 4 - el

    mov     dl, [eax + ecx]                             ;seged tabla indexet betoltom

    pop     ecx                                         ;visszaallitom a gyakorisag tabla indexet

    test    edx, edx                                    ;ha nulla akkor nem jo
    jz      .no_update

    cmp     ebp, edi                                    ;hasonlitjuk a ket elemet
    jge     .no_update

    ;ha kisebb akkor frissitjuk a minimumot

    mov     edi, ebp                                    ;min = aktualis legkisebb
    mov     ebx, ecx

.no_update:

    add     ecx, 0x4

    cmp     ecx, 0x400                                  ;ha 1024 akkor kesz vagyunk
    jne     .loop

    cmp     edi, 0x7FFFFFFF                             ;ha valtozatlan akkor hiba
    je      .end_error

    ;ekkor megvan a minimum
    ;most felulirjuk a segedtablaban

    ;helyes index megalkotasa
    shr     ebx, 2

    mov     byte [eax + ebx], 0

    clc

    pop     ebp
    pop     ecx
    pop     edx

ret

.end_error:

    stc
    
    pop     ebp
    pop     ecx
    pop     edx

ret

;in : esi - beolvasott adatoknak a cime
;     edi - gyakorisag tablazatnak foglalt hely
;     ecx - bemeneti allomany merete
;     eax - seged tabla cime
;out : edi - a gyakorisag tablazat
;      ebx - a kitomoritett allomany merete
;      cf = 1 ha hiba
read_frequency_table:

    push    eax
    push    ecx

    cmp     ecx, 0x400
    jb      .end_error

    call    initialize_frequency_table

    xor     ecx, ecx

.read_table:

    mov     ebx, dword [esi + ecx]                      ;betoltom a gyakorisagot
    
    test    ebx, ebx                                    ;ha nem null akkor novelem
    jnz     .set

.continue:

    add     ecx, 4 

    cmp     ecx, 0x400
    jne     .read_table

    mov     ebx, dword [esi + ecx]                      ;fajl merete lesz az ebx

    clc

    pop     ecx
    pop     eax

ret

.set:

    mov     dword [edi + ecx], ebx                      ;a tablaba helyezem

    push    ecx                                         ;elmentem a gyakorisag tabla indexet

    shr     ecx, 2                                      ;megalkotom az indexet
    mov     byte [eax + ecx], 1                         ;megfeleloen kitoltom a segedtablat

    pop     ecx                                         ;visszaallitom az indexet

    jmp     .continue

.end_error:

    stc

    pop     ecx
    pop     eax

ret

;in : edi - gyakorisag tabla cime
;     eax - seged tabla cime
initialize_frequency_table:

    push    eax
    push    edi
    push    ecx

    xor     ecx, ecx

.loop:

    mov     dword [edi + ecx], 0                        ;nullazzuk az elemeket

    add     ecx, 0x4                                    ;dword-okat lepek

    push    ecx

    shr     ecx, 2
    mov     byte [eax + ecx], 0                         ;nullazom a segedtablat

    pop     ecx

    cmp     ecx, 0x400                                  ;ha 1024 akkor kesz vagyunk
    jne     .loop

    pop     ecx
    pop     edi
    pop     eax

ret