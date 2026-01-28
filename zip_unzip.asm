%include "file_stream.inc"
%include "frequency_table.inc"
%include "priority_queue.inc"
%include "binary_tree.inc"
%include "huffman_functions.inc"
%include "iostr.inc"
%include "strings.inc"

global handle_zip_unzip, check_if_need

section .data

    no_need db 0
    input_handle dd 0
    input_size dd 0
    input_data dd 0
    base_node dd 0
    output_size dd 0
    output_data dd 0
    output_handle dd 0
    fail_msg_file db "Hiba tortent az allomanyok kezelesenel, ellenorizze az eleresi utvonal helyesseget.", 0
    mem_fail db "Hiba a kimeneti allomanynak a helyfoglalasanal.", 0

section .bss
    
    ;fajl nevenek foglalt hely
    input_filename resb 0x100
    
    ;kimeneti fajlnak foglalt hely
    output_filename resb 0x100
    
    ;gyakorisag tablanak foglalt hely
    frequency_table_adress resd 0x101

    ;latott vektor a gyakorisag tablanak
    frequency_table_found_adress resb 0x100
    
    ;prioritasi sornak foglalt hely
    queue_adress resd PRIORITY_QUEUE_SIZE

    ;huffman tablanak foglalt hely
    huffman_table resb HUFFMAN_TABLE_SIZE
    
    ;huffman kodnak foglalt puffer
    huffman_code_buffer resb 0x20

section .text

handle_zip_unzip:

    push    edi
    push    eax
    push    esi

    xor     ecx, ecx            ;hibauzenetnek fenntartott regiszter

    ;edi - ahova kerul majd a kodolt/dekodolt
    ;esi - ahonnan szedjuk az adatokat

    call    copy_paths

    ;ah = 1  akkor tomoritunk, ha ah = 0 akkor kitomoritunk

    test    ah, ah
    jz      .unzip_file

    call    zip
    jc      .end_msg            ;nem megfelelo adatot kapunk

    ;ch = 1 a nem megfelelo eleresi ut jelzese

    jmp     .done

.unzip_file:

    call    unzip
    jc      .end_msg            ;ha nem megfelelo adatot kapunk

    ;ch = 1 a nem megfelelo eleresi ut jelzese

.done:

    call    clear_paths

    clc

    pop     esi
    pop     eax
    pop     edi

ret

.end_msg:

    call    clear_paths

    stc

    pop     esi
    pop     eax
    pop     edi

ret

zip:

    pushad

    call    read_input_file_zip

    jc      .error

    mov     esi, [input_data]
    lea     eax, [frequency_table_found_adress]
    ;eax a segedtabla cime
    lea     edi, [frequency_table_adress]   ;edi a lefoglalt memoria cime a tablanak
    call    build_frequency_table           ;megalkotom a gyakorisag tablazatot

    lea     esi, [queue_adress]             ;esi a prioritasi sort cime
    lea     edi, [frequency_table_adress]   ;edi a gyakorisag tabla cime
    lea     eax, [frequency_table_found_adress]
    ;eax = segedtabla cime
    call    build_priority_queue

    ;ekkor esi = sor cime
    call    build_huffman_tree              ;megalkotom a huffman fat

    ;ekkor edi = a fa gyokere
    mov     [base_node], edi                ;elmentem a gyoker cimet

    mov     esi, edi                        ;esi a fa gyokere
    lea     edi, [huffman_code_buffer]      ;edi a huffman kodnak lefoglalt hely cime
    xor     ecx, ecx                        ;nullazom az indexet
    lea     edx, [huffman_table]            ;edx a huffman tablazatnak foglalt hely cime

    call    initialize_huffman_memory       ;nullazzuk a tabla helyet

    call    huffman_traversal               ;megalkotjuk a kodokat
    
    ;ideiglenes kimeneti puffer tarolasra
    mov     ebx, [input_size]
    call    allocate_memory

    jc      .error


    mov     [output_data], edi              ;elmentem a kimeneti adatnak foglalt memoria cimet
    mov     esi, [input_data]               ;esi a bemeneti adat cime
    lea     edx, [huffman_table]            ;edx a huffman tabla cime
    mov     ecx, [input_size]               ;ecx a bemeneti adat merete (byte)

    call    encode_huffman
    jc      .not_worth_encoding

    ;ekkor eax = output merete bajtokban

    mov     [output_size], eax

    call    create_zipped_file

    jc      .error2

    mov     esi, [output_data]
    call    free_memory

    mov     esi, [input_data]
    call    free_memory

    mov     esi, [base_node]
    call    free_tree

    clc

    popad

ret

.not_worth_encoding:

    call    create_copy_file

    mov     esi, [output_data]
    call    free_memory

    mov     esi, [input_data]
    call    free_memory

    mov     esi, [base_node]
    call    free_tree

    stc

    popad

ret

.error:

    mov     esi, [input_data]
    call    free_memory

    mov     esi, [base_node]
    call    free_tree

    ;uzenet a felhasznalonak
    lea     esi, [fail_msg_file]
    call    WriteStr

    popad

    ;ch = 1 a nem megfelelo eleresi ut jelzese
    inc     ch

ret

.error2:

    mov     esi, [output_data]
    call    free_memory

    mov     esi, [input_data]
    call    free_memory

    mov     esi, [base_node]
    call    free_tree

    ;uzenet a felhasznalonak
    lea     esi, [fail_msg_file]
    call    WriteStr

    popad

    ;ch = 1 a nem megfelelo eleresi ut jelzese
    inc     ch

ret

unzip:

    pushad

    xor     eax, eax

    call    read_input_file_unzip           ;beolvassuk a bemeneti adatokat

    jc      .error

    test    eax, eax
    jnz     .dont_bother

    ;ha minden jo akkor nezzuk a kitomoritest

    lea     esi, [queue_adress]             ;esi a prioritasi sort cime
    lea     edi, [frequency_table_adress]   ;edi a gyakorisag tabla cime
    lea     eax, [frequency_table_found_adress]
    ;eax = segedtabla cime
    call    build_priority_queue

    ;ekkor esi =  sor cime
    call    build_huffman_tree              ;megalkotom a huffman fat

    ;ekkor edi = a fa gyokere
    mov     [base_node], edi                ;elmentem a gyoker cimet

    mov     esi, edi                        ;esi a fa gyokere
    lea     edi, [huffman_code_buffer]      ;edi a huffman kodnak lefoglalt hely cime
    xor     ecx, ecx                        ;nullazom az indexet
    lea     edx, [huffman_table]            ;edx a huffman tablazatnak foglalt hely cime

    call    initialize_huffman_memory       ;nullazzuk a huffman tabla helyet

    call    huffman_traversal               ;megalkotjuk a kodokat

    mov     ebx, [output_size]              ;lefoglaljuk az eredeti fajl meretevel egyenlo helyet
    call    allocate_memory

    mov     [output_data], edi

    jc      .error2

    mov     esi, [input_data]               ;esi a bemeneti adat cime
    mov     edi, [output_data]              ;edi a kimeneti puffer cime
    lea     edx, [huffman_table]            ;edx a huffman tabla cime
    mov     ecx, [input_size]               ;ecx a bementi adat hossza

    call    decode_huffman

    call    create_unzipped_file
    jc      .error2

    ;fa felszabaditasa
    mov     esi, [base_node]
    call    free_tree

    ;bemeneti adatoknak foglalt memoria felszabaditasa
    mov     edi, [input_data]
    sub     edi, 0x404
    call    free_memory

    ;kimeneti adat felszabaditasa
    mov     edi, [output_data]
    call    free_memory

    popad

ret

.error:

    ;bemeneti adatoknak foglalt memoria felszabaditasa
    mov     edi, [input_data]
    sub     edi, 0x404
    call    free_memory

    ;uzenet a felhasznalonak
    lea     esi, [fail_msg_file]
    call    WriteStr

    popad

    ;ch = 1 a nem megfelelo eleresi ut jelzese
    inc     ch

ret

.error2:

    ;fa felszabaditasa
    mov     esi, [base_node]
    call    free_tree

    ;bemeneti adatoknak foglalt memoria felszabaditasa
    mov     edi, [input_data]
    sub     edi, 0x404
    call    free_memory

    lea     esi, [mem_fail]
    call    WriteStr

    popad

    ;ch = 1 a nem megfelelo eleresi ut jelzese
    inc     ch

ret

.dont_bother:

    ;fa felszabaditasa
    mov     esi, [base_node]
    call    free_tree

    ;kimeneti adat felszabaditasa
    mov     edi, [output_data]
    call    free_memory

    ;bemeneti adatoknak foglalt memoria felszabaditasa
    mov     edi, [input_data]
    sub     edi, 0x404
    call    free_memory

    stc

    popad

ret

create_zipped_file:

    push    esi
    push    edi
    push    ecx

    ;fajl letrehozasa
    lea     esi, [output_filename]
    call    open_file_write                 ;edi = file handle

    jc      .error

    mov     [output_handle], edi

    ;fejlec irasa
    lea    esi, [frequency_table_adress]    ;gyakorisagi tabla
    mov    ecx, 0x404                       ;1024 karakter
    call   write_file                       ;fejlec kiirasa

    jc      .error

    ;tomoritett adat irasa
    mov     esi, [output_data]              ;tomoritett adat
    mov     ecx, [output_size]              ;meret bajtokban
    call    write_file                      ;adat kiirasa

    jc      .error

    ;fajl bezarasa
    mov     edi, [output_handle]
    call    close_file
    
    jc      .error

    clc

    pop     ecx
    pop     edi
    pop     esi

ret

.error:

    ;uzenet a felhasznalonak
    lea     esi, [fail_msg_file]
    call    WriteStr

    stc

    pop     ecx
    pop     edi
    pop     esi

ret

create_unzipped_file:

    push    esi
    push    edi
    push    ecx

    ;fajl letrehozasa
    lea     esi, [output_filename]
    call    open_file_write                 
    
    jc      .in_the_same_place
    
    ;edi = file handle

    mov     [output_handle], edi

    ;kitomoritett adat irasa
    mov     esi, [output_data]              ;tomoritett adat
    mov     ecx, [output_size]              ;meret bajtokban
    call    write_file                      ;adat kiirasa

    jc      .error

    ;fajl bezarasa
    mov     edi, [output_handle]
    call    close_file

    jc      .error

.in_the_same_place:

    clc

    pop     ecx
    pop     edi
    pop     esi

ret

.error:

    ;uzenet a felhasznalonak
    lea     esi, [fail_msg_file]
    call    WriteStr

    stc

    pop     ecx
    pop     edi
    pop     esi

ret

create_copy_file:

    push    esi
    push    edi
    push    ecx

    ;fajl letrehozasa
    lea     esi, [output_filename]

    call    remove_zip

    call    open_file_write
    
    jc      .in_the_same_place
    
    ;edi = file handle

    mov     [output_handle], edi

    ;kitomoritett adat irasa
    mov     esi, [input_data]              ;tomoritett adat
    mov     ecx, [input_size]              ;meret bajtokban
    call    write_file                     ;adat kiirasa

    jc      .error

    ;fajl bezarasa
    mov     edi, [output_handle]
    call    close_file

    jc      .error

.in_the_same_place:

    clc

    pop     ecx
    pop     edi
    pop     esi

ret

.error:

    ;uzenet a felhasznalonak
    lea     esi, [fail_msg_file]
    call    WriteStr

    stc

    pop     ecx
    pop     edi
    pop     esi

ret

read_input_file_zip:

    push    esi
    push    edi
    push    eax 
    push    ecx

    lea     esi, [output_filename]          ;athelyezem a bemeneti allomany nevet a megfelelo regiszterbe
    lea     edi, [output_filename]          ;a kimeneti allomany nevet megalkotom
    call    get_output_name_zip

    jc      .error

    lea     esi, [input_filename]           ;bemeneti allomany neve

    call    open_file_read                  ;megnyitom az allomanyt

    jc      .error

    ;ekkor edi = handle

    mov     [input_handle], edi             ;eltarolom a bemeneti fajlkezelot

    ;edi = fajlkezelo szoval hivhatom a meret lekereset
    call    get_file_size               

    ;ekkor eax = file merete

    mov     [input_size], eax               ;elmentem az allomany meretet

    mov     ebx, [input_size]               ;megfelelo regiszterbe helyezem a meretet
    call    allocate_memory                 ;foglalok dinamikus helyet a heapben

    jc      .error

    ;ekkor edi = lefoglalt memoria cime

    mov     [input_data], edi               ;a bemeneti adatoknak lefoglalt hely cimet elmentem

    mov     edi, [input_handle]             ;edi lesz a bemeneti fajlkezelo
    mov     ecx, [input_size]               ;ecx a merete a bemeneti allomanynak
    mov     esi, [input_data]               ;esi a bemeneti allomanynak lefoglalt memoria cime

    call    read_file                       ;beolvasom a bemeneti adatokat

    jc      .error
    
    clc

    pop     ecx
    pop     eax
    pop     edi
    pop     esi

ret

.error:

    stc

    pop     ecx
    pop     eax
    pop     edi
    pop     esi

ret

read_input_file_unzip:

    push    esi
    push    edi
    push    eax 
    push    ecx

    lea     esi, [output_filename]           ;athelyezem a bemeneti allomany nevet a megfelelo regiszterbe
    lea     edi, [output_filename]           ;a kimeneti allomany nevet megalkotom

    call    check_if_need

    jc      .no_need
    
    call    get_output_name_unzip

    lea     esi, [input_filename]

    call    open_file_read                  ;megnyitom az allomanyt

    jc      .error

    ;ekkor edi = handle

    mov     [input_handle], edi             ;eltarolom a bemeneti fajlkezelot

    ;edi = fajlkezelo szoval hivhatom a meret lekereset
    call    get_file_size               

    ;ekkor eax = file merete

    mov     [input_size], eax               ;elmentem az allomany meretet

    mov     ebx, [input_size]               ;megfelelo regiszterbe helyezem a meretet
    call    allocate_memory                 ;foglalok dinamikusan helyet a heapben

    jc      .error

    ;ekkor edi = lefoglalt memoria cime

    mov     [input_data], edi               ;a bemeneti adatoknak lefoglalt hely cimet elmentem

    mov     edi, [input_handle]             ;edi lesz a bemeneti fajlkezelo
    mov     ecx, [input_size]               ;ecx a merete a bemeneti allomanynak
    mov     esi, [input_data]               ;esi a bemeneti allomanynak lefoglalt memoria cime

    call    read_file                       ;beolvasom a bemeneti adatokat

    jc      .error

    lea     edi, [frequency_table_adress]
    mov     esi, [input_data]
    lea     eax, [frequency_table_found_adress]

    call    read_frequency_table

    jc      .error

    mov     [output_size], ebx              ;elmentem az a kimeneti fajl meretet
    add     dword [input_data], 0x404       ;innen kezdodik a huffman kodolt resz
    sub     dword [input_size], 0x404

    clc

    pop     ecx
    pop     eax
    pop     edi
    pop     esi

ret

.no_need:

    lea     esi, [input_filename]

    call    open_file_read                  ;megnyitom az allomanyt

    jc      .error

    ;ekkor edi = handle

    mov     [input_handle], edi             ;eltarolom a bemeneti fajlkezelot

    ;edi = fajlkezelo szoval hivhatom a meret lekereset
    call    get_file_size               

    ;ekkor eax = file merete

    mov     [input_size], eax               ;elmentem az allomany meretet

    mov     ebx, [input_size]               ;megfelelo regiszterbe helyezem a meretet
    call    allocate_memory                 ;foglalok dinamikusan helyet a heapben

    jc      .error

    ;ekkor edi = lefoglalt memoria cime

    mov     [input_data], edi               ;a bemeneti adatoknak lefoglalt hely cimet elmentem

    mov     edi, [input_handle]             ;edi lesz a bemeneti fajlkezelo
    mov     ecx, [input_size]               ;ecx a merete a bemeneti allomanynak
    mov     esi, [input_data]               ;esi a bemeneti allomanynak lefoglalt memoria cime

    call    read_file                       ;beolvasom a bemeneti adatokat

    jc      .error

    call    create_copy_file

    clc

    pop     ecx
    pop     eax
    pop     edi
    pop     esi

    mov     eax, 1

ret

.error:

    stc
        
    pop     ecx
    pop     eax
    pop     edi
    pop     esi

ret

;ellenorizzuk hogy megfelelo allomannyal dolgozunk e
;in : esi - eleresi ut cime
check_if_need:

    push    eax
    push    ecx

    xor     ecx, ecx

.loop:

    mov     al, [esi + ecx]

    test    al, al
    jz      .end

    cmp     byte [esi + ecx], '('
    jne     .next
    cmp     byte [esi + ecx + 1], 'z'
    jne     .next
    cmp     byte [esi + ecx + 2], 'i'
    jne     .next
    cmp     byte [esi + ecx + 3], 'p'
    jne     .next
    cmp     byte [esi + ecx + 4], ')'
    jne     .next

    jmp     .end_clc

.next:

    inc     ecx

    jmp     .loop

.end:

    stc

    pop     ecx
    pop     eax

ret

.end_clc:

    clc

    pop     ecx
    pop     eax

ret

;masoljuk az adatokat
copy_paths:

    push    edi

    lea     edi, [input_filename]           ;edi-hez fuzzuk hozza az esi-t

    call    StrCat

    pop     edi

    mov     esi, edi

    lea     edi, [output_filename]

    call    StrCat

    lea     esi, [input_filename]

ret

;nullazzuk az adatokat
clear_paths:

    push    edi
    push    esi
    push    ecx

    mov     byte [no_need], 0
    mov     dword [input_handle], 0
    mov     dword [input_size], 0
    mov     dword [input_data], 0
    mov     dword [base_node], 0
    mov     dword [output_size], 0
    mov     dword [output_data], 0
    mov     dword [output_handle], 0   

    lea     edi, [input_filename]
    lea     esi, [output_filename]

    xor     ecx, ecx

.loop:

    mov     byte [edi + ecx], 0
    mov     byte [esi + ecx], 0

    inc     ecx

    cmp     ecx, 0x100
    jnz     .loop

    pop     ecx
    pop     esi
    pop     edi

ret

;in : esi - fajl neve
;out : esi - modositott fajl neve
remove_zip:

    push    edi
    push    eax

    call    StrLen 

    add     esi, eax

.find:

    cmp     byte [esi], '\'
    je      .end_find

    dec     esi

    jmp     .find

.end_find:

    inc     esi

    mov     edi, esi

.loop:

    lodsb

    cmp     al, '('
    jne     .copy_char
    cmp     byte [esi], 'z'
    jne     .copy_char
    cmp     byte [esi + 1], 'i'
    jne     .copy_char
    cmp     byte [esi + 2], 'p'
    jne     .copy_char
    cmp     byte [esi + 3], ')'
    jne     .copy_char

    add     esi, 4
    jmp     .loop

.copy_char:

    stosb
    
    test    al,al
    jnz     .loop

    lea     esi, [output_filename]

    pop     eax
    pop     edi

ret

;in : esi - fajl neve
;out : esi - modositott fajl neve
insert_zip:

    push    edi
    push    ecx
    push    eax

    mov     edi, esi
    push    edi
    xor     ecx, ecx
    xor     eax, eax

.find_dot:

    lodsb
    cmp     al, '.'
    jne     .copy_char

    jmp     .copy_extension

.copy_char:

    test    al, al
    jnz     .find_dot
    jmp     .done

.copy_extension:

.push_extension:

    mov     al, [esi + ecx]
    inc     ecx

    push    eax

    test    al, al
    jnz     .push_extension

    dec     esi
    mov     byte [esi], '('
    inc     esi
    mov     byte [esi], 'z'
    inc     esi
    mov     byte [esi], 'i'
    inc     esi
    mov     byte [esi], 'p'
    inc     esi
    mov     byte [esi], ')'
    inc     esi
    mov     byte [esi], '.'

    mov     byte [esi + ecx], 0             ;leazarom a karakterlancot


.pop_extension:

    pop     eax

    mov     byte [esi + ecx], al

    loop    .pop_extension

    pop     esi

.done:

    pop     eax
    pop     ecx
    pop     edi

ret