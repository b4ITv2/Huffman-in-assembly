%include "file_stream.inc"
%include "strings.inc"
%include "iostr.inc"
%include "zip_unzip.inc"

extern _FindFirstFileA@8, _FindNextFileA@8, _FindClose@4, _CreateDirectoryA@8

global handle_input

section .data

    z_u db 0
    first db 0
    msg_zip db "Sikeres tomorites!", 0
    fail_msg_zip db "Az allomany tomoritese nem javasolt, mivel nem varhato meretcsokkenes.", 0
    fail_msg_unzip db "Az allomany kitomoritese sikertelen, mivel nem megfelo fejleccel rendelkezo allomany.", 0
    fail_msg_dir db "Hiba tortent az allomanyok kezelesenel, ellenorizze az eleresi utvonal helyesseget.", 0
    msg_unzip db "Sikeres kitomorites!", 0

section .bss
    
    find_data resb 320                      ;win32 find data strukturanak foglalt hely
    buffer resb 0x100
    handle resd 1
    var_directory resb 0x100
    output_directory_name resb 0x100

section .text

handle_input:

    lea     edi, [var_directory]
    call    get_argument
    ;bl = 1 ha allomany
    ;ah = 1 ha tomoriteni kell
    ;edi = eleresi ut cime

    jc      .error

    mov     [z_u], ah
    
    test    bl, bl                      ;bl segitsegevel dontjuk el hogy konyvtarral dolgozunk vagy allomannyal
    jz      .folder

    mov     esi, edi                    ;athelyezzuk az eleresi ut cimet

    call    handle_zip_unzip
    jc      .input_error

    test    ch, ch                      ;ha ch = 1 akkor nem megfelelo az eleresi ut tehat kilepunk a programbol
    jnz     .done

    test    ah, ah                      ;ah - segitsegevel dontjuk el melyik uzenetet irjuk ki ha sikeres a vegrehajtas
    jz      .unzip_msg

    lea     esi, [msg_zip]
    call    WriteStr

    jmp     .done

.unzip_msg:

    lea     esi, [msg_unzip]
    call    WriteStr

    jmp     .done

.folder:

    test    ah, ah
    jz      .unzip

    call    create_output_directory_name_zip

    lea     eax, [var_directory]
    call    process_directory_zip

    jc      .done

    lea     esi, [msg_zip]
    call    WriteStr

    jmp     .done

.unzip:

    call    create_output_directory_name_unzip
    jc      .invalid_directory

    call    create_output_directory_unzip

    lea     eax, [var_directory]
    call    process_directory_unzip

    jc      .done

    lea     esi, [msg_unzip]
    call    WriteStr

.done:

    clc

ret

.invalid_directory:

    lea     esi, [fail_msg_dir]
    call    WriteStr

    jmp     .done

.error:

    stc

ret

.no_directory:

    lea     esi, [fail_msg_dir]             ;hibauzenet
    call    WriteStr

    jmp     .done

.input_error:

    test    ah, ah                          ;ha ah = 1 akkor kitomoritesi hibauzenet
    jz      .unzip_error_msg

    lea     esi, [fail_msg_zip]
    call    WriteStr

    jmp     .done                           ;befejezzuk a programot

.unzip_error_msg:

    lea     esi, [fail_msg_unzip]
    call    WriteStr

    jmp     .done                           ;befejezzuk a programot

reset_var_directory:

    push    esi
    push    edi
    push    eax

    call    remove_joker

    lea     esi, [var_directory]                ;megfelelo cime betoltese
    call    StrLen

    add     esi, eax            
    dec     esi                                 ;atugrom a nullt

.loop:

    cmp     byte [esi], '\'                     ;ha '\' akkor rateszek egy nullt 
    je      .end

    dec     esi

    jmp     .loop

.end:

    mov     byte [esi], 0

    pop     eax
    pop     edi
    pop     esi

ret

;in : eax - directory
process_directory_zip:

    push    esi
    push    edi
    push    ebx
    push    ecx
    push    edx
    push    eax

    call    insert_joker

    lea     edx, [find_data]

    ;findfirstfilea hivas
    push    edx                             ;find data
    push    eax                             ;directory
    call    _FindFirstFileA@8

    cmp     eax, -1
    je      .test_if_error

    cmp     byte [first], 0
    jnz     .dont_create_directory

    call    remove_joker
    call    create_output_directory_zip
    call    insert_joker

.dont_create_directory:

    inc     byte [first]                    ;noveljuk hogy mar nem az elso hivasnal vagyunk

    mov     [handle], eax                   ;elmentjuk a fajlkezelot

.list_files:

    lea     esi, [find_data + 44]           ;cfilename pointere
    lea     edi, [buffer]
    xor     ecx, ecx                        ;karakter szamlalo

.copy_name:

    lodsb                                   ;betoltjuk az aktualis karaktert a-be
    stosb                                   ;masoljuk al-t az edi cimre
    inc     ecx                             ;noveljuk a karakterek szamat
    test    al, al                          ;ha null akkor vegeztunk
    jnz     .copy_name

    ;konyvtar-e?
    mov     eax, dword [find_data]          ;dwfileattributes mezo betoltese
    test    eax, 0x10                       ;file_attribute_directory ellenorzese
    jz      .is_file                        ;ha nem konyvtar akkor megfeleloen kezeljuk

.is_directory:

    cmp     byte [find_data + 44], '.'      ;ellenorizzuk a "." specialis mappat
    je      .next_file
    cmp     byte [find_data + 45], '.'      ;ellenorizzuk a ".." specialis mappat
    je      .next_file

    ;uj konyvtar feldolgozasa

    ;edi - alkonyvtar
    ;ecx - karakterlanc hossza
    call    create_subdirectory_path

    push    dword [handle]                  ;elmentem rekurziv hivas elott a fajlkezelot

    ;megalkotom az kimeneti konyvtar nevet
    call    append_output_directory_name_zip

    call    create_output_directory_zip

    ;eax - alkonyvtar eleresi utja
    call    process_directory_zip

    ;visszaallitom az elozo allapotra
    call    reset_output_directory_name

    ;visszaallitom az elozo allapotra
    call    reset_var_directory

    pop     dword [handle]                  ;visszallitom hogy megfelelo fajlkezelovel dolgozzak

.next_file:

    jmp     .find_next

.is_file:

    push    eax

    push    edi

    call    create_output_file_destination_zip

    ;ekkor edi a teljes eleresi utja a zip konyvtarban a fajlnak

    pop     eax

    call    create_output_file_source_zip

    ;ekkor esi a teljes eleresi utja az eredeti konyvtarban a fajlnak

    mov     ah, [z_u]

    call    handle_zip_unzip

    ;visszaallitom az elozo allapotra
    call    reset_output_directory_name

    ;visszaallitom az elozo allapotra
    call    reset_var_directory

    pop     eax

.find_next:

    lea     edx, [find_data]
    push    edx                             ;find data
    mov     eax, [handle]
    push    eax                             ;handle
    call    _FindNextFileA@8

    test    eax, eax                        ;ha null akkor nincs tobb
    jnz     .list_files

.close_handle:

    mov     eax, [handle]
    push    eax                             ;handle
    call    _FindClose@4

.end:

    clc

    pop     eax
    pop     edx
    pop     ecx
    pop     ebx
    pop     edi
    pop     esi

ret

.test_if_error:

    cmp     byte [first], 0                 ;ha nem nulla tehat nem az elso hivasnal nem talal allomanyt akkor nincs hiba a bemeneti adatoknal
    jne     .end

    ;ha elso hivasnal nem talal semmit akkor hiba

    lea     esi, [fail_msg_dir]
    call    WriteStr

    stc
   
    pop     eax
    pop     edx
    pop     ecx
    pop     ebx
    pop     edi
    pop     esi

ret

;in : eax - directory
process_directory_unzip:

    push    esi
    push    edi
    push    ebx
    push    ecx
    push    edx
    push    eax

    call    insert_joker

    lea     edx, [find_data]

    ;findfirstfilea hivas
    push    edx                             ;find data
    push    eax                             ;directory
    call    _FindFirstFileA@8

    cmp     eax, -1

    mov     [handle], eax                   ;elmentjuk a fajlkezelot

.list_files:

    lea     esi, [find_data + 44]           ;cfilename pointere
    lea     edi, [buffer]
    xor     ecx, ecx                        ;karakter szamlalo

.copy_name:

    lodsb                                   ;betoltjuk az aktualis karaktert a-be
    stosb                                   ;masoljuk al-t az edi cimre
    inc     ecx                             ;noveljuk a karakterek szamat
    test    al, al                          ;ha null akkor vegeztunk
    jnz     .copy_name

    ;konyvtar-e?
    mov     eax, dword [find_data]          ;dwfileattributes mezo betoltese
    test    eax, 0x10                       ;file_attribute_directory ellenorzese
    jz      .is_file                        ;ha nem konyvtar akkor megfeleloen kezeljuk

.is_directory:

    cmp     byte [find_data + 44], '.'      ;ellenorizzuk a "." specialis mappat
    je      .next_file
    cmp     byte [find_data + 45], '.'      ;ellenorizzuk a ".." specialis mappat
    je      .next_file

    ;uj konyvtar feldolgozasa

    ;edi - alkonyvtar
    ;ecx - karakterlanc hossza
    call    create_subdirectory_path

    push    dword [handle]                  ;elmentem rekurziv hivas elott a fajlkezelot

    ;megalkotom az kimeneti konyvtar nevet
    call    append_output_directory_name_unzip

    call    create_output_directory_unzip

    ;eax - alkonyvtar eleresi utja
    call    process_directory_unzip

    ;visszaallitom az elozo allapotra
    call    reset_output_directory_name

    ;visszaallitom az elozo allapotra
    call    reset_var_directory

    pop     dword [handle]                  ;visszallitom hogy megfelelo fajlkezelovel dolgozzak

.next_file:

    jmp     .find_next

.is_file:

    push    eax

    push    edi

    call    create_output_file_destination_unzip

    ;ekkor edi a teljes eleresi utja a unzip konyvtarban a fajlnak

    pop     eax

    call    create_output_file_source_unzip

    ;ekkor esi a teljes eleresi utja az zip konyvtarban a fajlnak

    mov     ah, [z_u]

    call    handle_zip_unzip

    ;visszaallitom az elozo allapotra
    call    reset_output_directory_name

    ;visszaallitom az elozo allapotra
    call    reset_var_directory

    pop     eax

.find_next:

    lea     edx, [find_data]
    push    edx                             ;find data
    mov     eax, [handle]
    push    eax                             ;handle
    call    _FindNextFileA@8

    test    eax, eax                        ;ha null akkor nincs tobb
    jnz     .list_files

.close_handle:

    mov     eax, [handle]
    push    eax                             ;handle
    call    _FindClose@4

.end:

    clc

    pop     eax
    pop     edx
    pop     ecx
    pop     ebx
    pop     edi
    pop     esi

ret

;out : eax - konyvtar eleresi utaja + "\*"
insert_joker:

    push    esi
    push    ebx
    push    eax

    lea     esi, [var_directory]

    call    StrLen                          ;lekerem a hosszat

    mov     ebx, eax                        ;elmentem a hosszat

    add     esi, ebx

    mov     byte [esi], '\'
    inc     esi
    mov     byte [esi], '*'
    inc     esi
    mov     byte [esi], 0         

    pop     eax                             ;visszaallitom az eredeti cimet
    pop     ebx
    pop     esi

ret

;in : edi - alkonyvtar neve
;     ecx - edi hossza
;out : eax - alkonyvtar eleresi utja
create_subdirectory_path:

    push    esi
    push    edi
    push    ecx
    
    call    remove_joker

    ;kiszamolom a var_directory hosszat
    lea     esi, [var_directory]
    call    StrLen
    ;eax = hossz

    mov     esi, edi                        ;athelyezem az esi-be az alkonyvtar cimet
    sub     esi, ecx                        ;az elejere allitom

    lea     edi, [var_directory]            ;betoltom a valtozo eleresi utat

    mov     byte [edi + eax], '\'           ;'\' karakter hozzafuzese
    mov     byte [edi + eax + 1], 0         ;null karakter hozzafuzese

    call    StrCat

    mov     eax, edi

    pop     ecx
    pop     edi
    pop     esi

ret

remove_joker:

    push    esi

    lea     esi, [var_directory]

.loop:

    cmp     byte [esi], 0                   ;ha null akkor vege
    je      .end

    cmp     byte [esi], '*'                 ;ha joker akkor kitoroljuk
    je      .delete_joker

    inc     esi

    jmp     .loop

.delete_joker:

    dec     esi                             ;visszalepunk a joker ele
    mov     byte [esi], 0                   ;lezarjuk

.end:

    pop     esi

ret

create_output_directory_name_zip:

    push    edi
    push    esi
    push    ecx

    lea     edi, [output_directory_name]
    lea     esi, [var_directory]

.loop:

    cmp     byte [esi], 0                   ;ha null akkor vege
    je      .end

    mov     cl, [esi]                       ;betoltom cl-be

    mov     byte [edi], cl                  ;athelyezem a masik cimre

    inc     edi
    inc     esi

    jmp     .loop

.end:

    ;hard-coding kovetkezik
    mov     byte [edi], '('
    inc     edi
    mov     byte [edi], 'z'
    inc     edi
    mov     byte [edi], 'i'
    inc     edi
    mov     byte [edi], 'p'
    inc     edi
    mov     byte [edi], ')'
    inc     edi
    mov     byte [edi], 0

    pop     ecx
    pop     esi
    pop     edi

ret

create_output_directory_name_unzip:

    push    edi
    push    esi
    push    eax

    lea     esi, [var_directory]
    
    call    check_if_need                       ;ha rendelkezik a (zip) postfixel
    jc      .error

    lea     edi, [output_directory_name]
    call    StrCat

    call    StrLen

    sub     eax, 5

    mov     byte [edi + eax], 0

    clc

    pop     eax
    pop     esi
    pop     edi

ret

.error:

    stc

    pop     eax
    pop     esi
    pop     edi

ret

create_output_directory_zip:

    push    ebx
    push    ecx
    push    edx
    push    eax

    lea     eax, [output_directory_name]

    push    dword 0                         ;lpsecurityattributes null
    push    eax                             ;lppathname

    call    _CreateDirectoryA@8

    test    eax, eax
    jz      .error

    clc

    pop     eax
    pop     edx
    pop     ecx
    pop     ebx

ret

.error:

    stc

    pop     eax
    pop     edx
    pop     ecx
    pop     ebx

ret

create_output_directory_unzip:

    push    ebx
    push    ecx
    push    edx
    push    eax

    lea     eax, [output_directory_name]

    push    dword 0                         ;lpsecurityattributes null
    push    eax                             ;lppathname

    call    _CreateDirectoryA@8

    test    eax, eax
    jz      .error

    clc

    pop     eax
    pop     edx
    pop     ecx
    pop     ebx

ret

.error:

    stc

    pop     eax
    pop     edx
    pop     ecx
    pop     ebx

ret


append_output_directory_name_zip:

    push    esi
    push    edi
    push    eax

    lea     esi, [var_directory]            ;lehivom a hosszat
    call    StrLen

    ;eax = strlen(esi)

    add     esi, eax                        ;a vegere allitom

.loop:

    cmp     byte [esi], '\'                 ;addig iteral amig vege nincs az utolso konyvtar nevenek
    je      .end_loop

    dec     esi

    jmp     .loop

.end_loop:

    lea     edi, [output_directory_name]

    call    StrCat                          ;hozzaillesztem a megfelelo postfixet

    mov     esi, edi                        ;athelyezem a cimet

    call    StrLen                          ;lehivom a kimeneti utvonal hosszat

    add     edi, eax                        ;a vegere allok

    ;hard-coding kovetkezik
    mov     byte [edi], '('
    inc     edi
    mov     byte [edi], 'z'
    inc     edi
    mov     byte [edi], 'i'
    inc     edi
    mov     byte [edi], 'p'
    inc     edi
    mov     byte [edi], ')'
    inc     edi
    mov     byte [edi], 0

    pop     eax
    pop     edi
    pop     esi

ret

append_output_directory_name_unzip:

    push    esi
    push    edi
    push    eax

    lea     esi, [var_directory]            ;lehivom a hosszat
    call    StrLen

    ;eax = strlen(esi)

    add     esi, eax                        ;a vegere allitom

.loop:

    cmp     byte [esi], '\'                 ;addig iteral amig vege nincs az utolso konyvtar nevenek
    je      .end_loop

    dec     esi

    jmp     .loop

.end_loop:

    lea     edi, [output_directory_name]

    call    StrCat                          ;hozzaillesztem a megfelelo postfixet

    mov     esi, edi                        ;athelyezem a cimet

    call    StrLen                          ;lehivom a kimeneti utvonal hosszat

    add     edi, eax                        ;a vegere allok

    sub     edi, 5                          ;a (zip)-et eltuntetem
    mov     byte [edi], 0

    pop     eax
    pop     edi
    pop     esi

ret

reset_output_directory_name:

    push    esi
    push    eax

    lea     esi, [output_directory_name]
    call    StrLen

    ;eax = strlen(esi)

    add     esi, eax

.loop:

    cmp     byte [esi], '\'                 ;ha '\' akkor rateszek egy nullt
    je      .end

    dec     esi

    jmp     .loop

.end:

    mov     byte [esi], 0

    pop     eax
    pop     esi

ret

;in : edi - a fajl nevenek a cime
;     ecx - a fajl nevenek a hossza
;out : edi - a fajl cel utvonala
create_output_file_destination_zip:

    push    esi

    sub     edi, ecx

    push    edi                             ;elmentem a fajl nevenek cimet

    ;betoltom az esi-be mert hozza fogok fuzni egy fajl nevet
    lea     esi, [output_directory_name]
    call    StrLen

    ;hozzaadok egy '\' karaktert
    add     esi, eax

    mov     byte [esi], '\'
    inc     esi
    mov     byte [esi], 0

    lea     edi, [output_directory_name]    ;ehhez fuzok hozza
    
    pop     esi                             ;visszaallitom a file nevenek cimet

    call    StrCat

    pop     esi

ret

;in : eax - a fajl nevenek a cime
;     ecx - a fajl nevenek a hossza
;out : esi - bemeneti fajl eleresi utvonala
create_output_file_source_zip:

    push    edi
    push    eax

    call    remove_joker
    
    ;az elejere allitom
    sub     eax, ecx
    mov     esi, eax

    push    esi                             ;elmentem a fajl nevenek a cimet

    lea     esi, [var_directory]            ;betoltom a konyvtar eleresi utvonalat
    call    StrLen

    ;hozzaadok egy '\' karaktert
    add     esi, eax                        
    
    mov     byte [esi], '\'
    inc     esi
    mov     byte [esi], 0

    lea     edi, [var_directory]            ;ehhez fuzok hozza

    pop     esi                             ;visszaallitom a fajl nevenek a cimet

    call    StrCat

    mov     esi, edi

    pop     eax
    pop     edi

ret

;in : edi - a fajl nevenek a cime
;     ecx - a fajl nevenek a hossza
;out : edi - a fajl cel utvonala
create_output_file_destination_unzip:

    push    esi

    sub     edi, ecx

    push    edi                             ;elmentem a fajl nevenek cimet

    ;betoltom az esi-be mert hozza fogok fuzni egy fajl nevet
    lea     esi, [output_directory_name]
    call    StrLen

    ;hozzaadok egy '\' karaktert
    add     esi, eax

    mov     byte [esi], '\'
    inc     esi
    mov     byte [esi], 0

    lea     edi, [output_directory_name];ehhez fuzok hozza
    
    pop     esi                             ;visszaallitom a file nevenek cimet

    call    StrCat

    pop     esi

ret

;in : eax - a fajl nevenek a cime
;     ecx - a fajl nevenek a hossza
;out : esi - bemeneti fajl eleresi utvonala
create_output_file_source_unzip:

    push    edi
    push    eax

    call    remove_joker
    
    ;az elejere allitom
    sub     eax, ecx
    mov     esi, eax

    push    esi                             ;elmentem a fajl nevenek a cimet

    lea     esi, [var_directory]            ;betoltom a konyvtar eleresi utvonalat
    call    StrLen

    ;hozzaadok egy '\' karaktert
    add     esi, eax                        
    
    mov     byte [esi], '\'
    inc     esi
    mov     byte [esi], 0

    lea     edi, [var_directory]            ;ehhez fuzok hozza

    pop     esi                             ;visszaallitom a fajl nevenek a cimetp

    call    StrCat

    mov     esi, edi

    pop     eax
    pop     edi

ret