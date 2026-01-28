%include "frequency_table.inc"
%include "binary_tree.inc"

global insert_queue, extract_queue, build_priority_queue

section .data

    struc priority_queue 
        .element :      resd 0x100
        .size :         resd 1
    endstruc

    PRIORITY_QUEUE_SIZE equ 0x101

section .text

;in : esi - a sor cime
initialize_priority_queue:

    push    esi
    push    ecx

    mov     dword [esi + priority_queue.size], 0

    xor     ecx, ecx

.loop:

    mov     dword [esi + priority_queue.element + ecx], 0

    inc     ecx

    cmp     ecx, 0x100
    jne     .loop

    pop ecx
    pop esi

ret

;in : edi - az uj csomopont cime
;     esi - a sor cime
insert_queue:

    push    eax
    push    ebx
    push    ecx
    push    edx
    push    ebp

    mov     eax, [esi + priority_queue.size]

    mov     [esi + priority_queue.element + eax * 4], edi           ;beszurjuk az uj csomopontot
    inc     dword [esi + priority_queue.size]                       ;noveljuk a meretet

    ;beszuro rendezes

    mov     ebx, eax                                                ;index az uj elemhez

.insert_sort:

    test    ebx, ebx                                                ;ha nincs mit rendezni akkor vege
    jz      .done_sort

    mov     ecx, ebx                                                

    dec     ecx                                                     ;elozo elem indexe 

    mov     edi, [esi + priority_queue.element + ebx * 4]           ;jelenlegi elem betoltese
    mov     edx, [esi + priority_queue.element + ecx * 4]           ;elozo elem betoltese

    mov     eax, [edi + node.freq]                                  ;jelenlegi elem gyakorisaga
    mov     ebp, [edx + node.freq]                                  ;elozo elem gyakorisaga

    cmp     eax, ebp
    jae     .done_sort

    mov     [esi + priority_queue.element + ebx * 4], edx           ;jelenlegit az elozo helyere tesszuk
    mov     [esi + priority_queue.element + ecx * 4], edi           ;elozo helyre a jelenlegit

    dec     ebx                                                     ;folytatjuk az elozo elemmel

    jmp     .insert_sort

.done_sort:

    pop     ebp
    pop     edx
    pop     ecx
    pop     ebx
    pop     eax

ret

;in : esi - a sor cime
;out : edi - a legkisebb csomopont cime
;      esi - a sor cime
extract_queue:

    push    eax
    push    ebx
    push    edx

    mov     eax, [esi + priority_queue.size]                        ;betoltjuk a hosszat
    test    eax, eax                                                ;ha ures akkor vegeztunk
    jz      .empty

    ;legkisebb elem kivetele
    mov     edi, [esi + priority_queue.element]                     ;legkisebb elem cime


    ;elore mozgatas
    xor     ebx, ebx
    dec     eax

.shift: 

    inc     ebx
    cmp     ebx, eax                                               ;ha vegig ertunk akkor vegeztunk
    jg     .done_shift

    ;elore mozgatjuk a kovetkezo elemet
    mov     edx, [esi + priority_queue.element + ebx * 4]
    mov     [esi + priority_queue.element + (ebx - 1) * 4], edx

    jmp     .shift

.done_shift:

    dec     dword [esi + priority_queue.size]                       ;csokkentjuk a meretet

    pop     edx
    pop     ebx
    pop     eax

ret

.empty:

    xor     edi, edi                                                ;ures sor eseten nullpointer

    pop     edx
    pop     ebx
    pop     eax
    
ret

;in : edi - a gyakorisag tabla cime
;     eax - seged tabla cime
;out : esi - a sor cime
build_priority_queue:

    push    ebx
    push    edx

    call    initialize_priority_queue

.loop:

    push    edi                                                     ;elmentem az edi-t a verembe mert megvaltozik az erteke

    push    esi                                                     ;elmentem a esi-t

    mov     esi, edi                                                ;megadom a gyakorisag tabla cimet

    ;eax a seged tabla cime
    call    extract_min_freq
    jc      .end                                                    ;ha ures a gyakorisag tabla

    pop     esi                                                     ;visszaallitom az eredeti erteket

    ;edi - elem gyakorisaga
    ;ebx - elem ascii erteke

    mov     edx, edi                                                ;elmentem az elem gyakorisagat

    call    allocate_node                                           ;megalkotom az elemet
    ;edi - az uj csomopont cime

    ;megfeleloen feltoltom a strukturat
    mov     dword [edi + node.freq], edx
    mov     byte [edi + node.char], bl

    ;esi - a sor cime
    ;edi - az uj csomopont cime

    call    insert_queue                                            ;behelyezzuk a sorba a legkisebb elemet

    pop     edi                                                     ;visszaalitom az eredeti ertekere

    jmp     .loop

.end:

    pop     esi                                                     ;visszaalitom az eredeti ertekere ha atugortuk
    pop     edi                                                     ;visszaalitom az eredeti ertekere ha atugortuk

    pop     edx
    pop     ebx

ret