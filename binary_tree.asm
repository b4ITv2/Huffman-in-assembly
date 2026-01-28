%include "priority_queue.inc"
%include "file_stream.inc"

global heap_handle_adress, allocate_node, free_node, free_tree
global insert_huffman, huffman_traversal, build_huffman_tree, initialize_huffman_memory

extern _GetProcessHeap@0, _HeapAlloc@12, _HeapFree@12

section .text

    struc node
        .l :        resd    1
        .r :        resd    1
        .freq :     resd    1
        .char :     resb    1
        .is_leaf :  resb    1
    endstruc

    NODE_SIZE   equ 14

    struc huffman_element
        .length :   resb    1
        .code :     resd    1
    endstruc

    HUFFMAN_ELEMENT_SIZE   equ 5

section .text

;out : edi - az uj csomopont cime 
;      cf = 1 ha hiba
allocate_node:

    push    eax
    push    ecx
    push    edx

    call    _GetProcessHeap@0

    push    NODE_SIZE                       ;meret
    push    0                               ;flags: 0
    push    eax                             ;heap handle 
    call    _HeapAlloc@12                   ;memoria foglalasa

    test    eax, eax
    jz      .end_error

    mov     edi, eax                ;edi a lefoglalt memoria cime

    ;inicializalom a leofglalt memoriat
    mov     dword [edi + node.l], 0     
    mov     dword [edi + node.r], 0
    mov     dword [edi + node.freq], 0
    mov     byte [edi + node.char], 0
    mov     byte [edi + node.is_leaf], 1

    clc

    pop     edx
    pop     ecx
    pop     eax

ret

.end_error:

    stc

    pop     edx
    pop     ecx
    pop     eax

ret


;in : esi - csomopontra mutato pointer
free_node:

    push    eax
    push    ecx
    push    edx

    test    esi, esi
    jz      .end

    call    _GetProcessHeap@0

    push    esi                             ;csomopontra mutato pointer
    push    0                               ;flags: 0
    push    eax                             ;heap handle
    
    call    _HeapFree@12

.end:

    xor     esi, esi                        ;nullpointer beallitasa

    pop     edx
    pop     ecx
    pop     eax

ret

;in - esi - gyoker cime
free_tree:

    push    eax
    push    esi

    ;ha esi = 0 akkor nincs mit felszabaditani
    test    esi, esi
    jz      .end

    ;bal felszabaditasa
    mov     eax, [esi + node.l]                 ;bal cime
    
    test    eax, eax                            ;ha null nincs mit felszabaditani
    jz      .skip_left

    push    esi                                 ;mentjuk az aktualis cimet

    mov     esi, eax                            ;esi-t fogom torolni
    call    free_tree                           ;rekurziv hivas a bal cimre

    pop     esi                                 ;visszaallitjuk

.skip_left:

    mov     eax, [esi + node.r]                 ;jobb cime

    test    eax, eax                            ;ha null nincs mit felszabaditani
    jz      .skip_right

    push    esi                                 ;mentjuk az aktualis cimet

    mov     esi, eax                            ;esi-t fogom torolni
    call    free_tree                           ;rekurziv hivas a jobb cimre

    pop     esi                                 ;visszaallitjuk

.skip_right:

    ;aktualis csomopont torlese
    call    free_node                           ;toroljuk az aktualis csomopontot

.end:

    pop     esi
    pop     eax

ret
 
;in : ebx - bal gyerek cime, 
;     ecx - jobb gyerek cime, 
;out : edi - uj szulo cime
;      cf = 1 ha hiba
insert_huffman:

    push    eax

    call    allocate_node                       ;letrehozunk egy uj csomopontot

    jc      .error

    ;edi a szulo cime
    mov     [edi + node.l], ebx                 ;szulonek a bal agahoz a bal gyerek cime                 
    mov     [edi + node.r], ecx                 ;szulonek a jobb agahoz a jobb gyerek cime

    ;osszeadjuk a jobb es a bal gyerek ertekeit hogy megkapjuk a szulo erteket
    mov     eax, [ebx + node.freq]              
    add     eax, [ecx + node.freq]
    mov     [edi + node.freq], eax

    ;inicializaljuk a tobbi mezot
    mov     byte [edi + node.char], 0           ;szulo karaktere
    mov     byte [edi + node.is_leaf], 0        ;szulo nem level

    clc

    pop     eax

ret

.error:

    stc

    pop     eax

ret

;in : edi - fa cime
;     esi - a sor cime
;out : edi - gyoker cime
;      cf = 1 ha hiba
build_huffman_tree:

    push    eax
    push    ebx
    push    ecx
    push    edx

.loop:

    ;ellenorizzuk hogy van e 2 elem
    mov     eax, [esi + priority_queue.size]
    cmp     eax, 2                              ;ha kevesebb mint ketto akkor kesz
    jb      .done

    call    extract_queue
    mov     ebx, edi                            ;ebx az elso kiszedett elem

    call    extract_queue
    mov     ecx, edi                            ;ecx a masodik kiszedett elem

    ;elmentem a cimeket
    push    eax
    push    edx

    ;optimalis kod erdekeben megnezem hogy biztos a legtobbszor elofordulo keruljon balra
    mov     eax, [ecx + node.freq]
    mov     edx, [ebx + node.freq]

    cmp     eax, edx
    jbe     .no_exchange

    xchg    ebx, ecx                            ;kicserelem a cimeket ha szukseges

.no_exchange:

    ;visszaallitom a cimeket
    pop     edx
    pop     eax

    call    insert_huffman
    jc      .error
    ;ekkor edi az uj csomopont (szulo)

    call    insert_queue                        ;visszahelyezzuk a sorba

    jmp     .loop

.done:

    call    extract_queue                       ;az utolso elem lesz a fa gyokere

    clc

    pop     edx
    pop     ecx
    pop     ebx
    pop     eax

ret

.error:

    xor     edi, edi                            ;null lesz az edi
    
    stc

    pop     edx
    pop     ecx
    pop     ebx
    pop     eax

ret

;in : esi - aktualis csomopont cime (gyoker idealisan)
;     edi - puffer kod tarolasra
;     ecx - aktualis index a pufferben
;     edx - huffman tablazat cime
;out : edx - modositott huffman tablazatnak a cime
huffman_traversal:

    push    esi                                     ;mentjuk az aktualis allapotot
    push    eax
    push    ebx

    test    esi, esi                                ;ha nincs tobb feldolgozando akkro vege
    jz      .end

    mov     al, [esi + node.is_leaf]                ;level-e ?
    test    al, al                                  ;ha igen akkor feldolgozzuk
    jnz     .process_leaf

    ;bal gyermek feldolgozasa, a pufferben hozzaadunk egy 0-t
    ;megnezzuk hogy nullptr-e 
    mov     ebx, [esi + node.l]                    
    test    ebx, ebx
    jz      .skip_left

    push    esi
    mov     esi, ebx                                ;ha nem null akkor folytathatjuk
    mov     byte [edi + ecx], 0x30
    inc     ecx
    
    call    huffman_traversal

    dec     ecx
    pop     esi

.skip_left:

    ;jobb gyermek feldolgozasa, a pufferben hozzaadunk egy 1-t
    ;megnezzuk hogy nullptr-e 
    mov     ebx, [esi + node.r]                    
    test    ebx, ebx
    jz      .skip_right 

    push    esi
    mov     esi, ebx                                ;ha nem null akkor folytathatjuk
    mov     byte [edi + ecx], 0x31
    inc     ecx
    
    call    huffman_traversal

    dec     ecx
    pop     esi

.skip_right:

.end:

    pop     ebx
    pop     eax
    pop     esi

ret

.process_leaf:

    ;feldolgozni a kodot

    mov     byte [edi + ecx], 0

    call    process_code

    pop     ebx
    pop     eax
    pop     esi

ret

;in : edi - a puffer cime amibol olvasunk
;out : eax - a beolvasott max 32 bites kod
read_huffman_code:

    push    ebx

    xor     eax, eax
    xor     ebx, ebx                        ;ebx = szam
    xor     ecx, ecx                        ;ciklusregiszter = 0

.loop:

    mov     al, [edi + ecx]

    test    al, al                                  ;ha null akkor vege
    jz      .end
                 
    sub     al, 0x30                                ;al = szamjegy

    shl     ebx, 0x1                                ;eltoljuk az ebx-ben levo szamokat
    
    or      ebx, eax                                ;aklotjuk a szamot

    inc     cl

    jmp     .loop

.end:

    mov     eax, ebx

    pop     ebx

ret

;in : esi - aktualis csomopont cime (gyoker idealisan)
;     edi - puffer kod tarolasra
;     ecx - aktualis index a pufferben
;     edx - huffman tablazat cime
;out : edx - modositott huffman tablazatnak a cime
process_code:

    push    edx     
    push    ecx                                     
    push    eax
    push    ebx

    movzx   ebx, byte [esi + node.char]             ;karakter betoltese ebx-be

    imul    ebx, HUFFMAN_ELEMENT_SIZE               ;a tablazatban a huffman kodok egy dword memorian helyezkenek el

    add     edx, ebx                                ;megfelelo index beallitasa

    call    read_huffman_code                       ;a stringet bitekke alakitom

    mov     dword [edx + huffman_element.code], eax ;behelyezzuk a kodot

    mov     byte [edx + huffman_element.length], cl ;behelyezzuk a hosszat a kodnak

    pop     ebx
    pop     eax
    pop     ecx                                     ;visszaallitom az indexet
    pop     edx

ret

;in : edx - huffmam tablanak foglalt hely cime
;     edi - huffman kodnak foglalt hely
initialize_huffman_memory:

    push    edx
    push    edi
    push    ecx

    xor     ecx, ecx

.loop:

    mov     dword [edx + ecx], 0
    add     ecx, 4
    mov     byte [edx + ecx], 0
    inc     ecx

    cmp     ecx, 0x500
    jne     .loop 

    xor     ecx, ecx

.buffer_loop:

    mov     byte [edi + ecx], 0
    
    inc     ecx

    cmp     ecx, 0x20
    jne     .buffer_loop

    pop     ecx
    pop     edi
    pop     edx

ret