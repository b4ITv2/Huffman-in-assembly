%include "strings.inc"

global get_argument, open_file_read, open_file_write, write_file, close_file, read_file, get_file_size
global allocate_memory, free_memory, get_output_name_zip, get_output_name_unzip

extern _GetCommandLineA@0, _CreateFileA@28, _WriteFile@20, _CloseHandle@4, _ReadFile@20, _GetFileSize@8
extern _GetProcessHeap@0, _HeapAlloc@12, _HeapFree@12

section .text

;in : edi - az allomany nevenek foglalt hely
;out : edi - a megfelelo argumentum cime, 
;      cf = 1 ha nem megfelelo argumentumok
;      ah = 1 ha zip
;      ah = 0 ha unzip
;      bl = 1 ha allomany
;      bl = 0 ha konyvtar
get_argument:

    push    ecx
    push    esi
    push    edx

    call    _GetCommandLineA@0
    mov     esi, eax

    xor     ebx, ebx
    xor     eax, eax                                        ;al = 1 ha hiba
    xor     ecx, ecx                                        ;0 a ciklusregiszter
    xor     edx, edx                                        ;plusz ciklusregiszter

    ;elso argumentum az .exe string

.skip_first:

    mov     ah, byte [esi + ecx]

    cmp     ah, ' '                                         ;ha space akkor vege az elso argumentumnak
    je      .skip_ws1

    cmp     ah, 0x0                                         ;ha null karakter akkor hiba
    je      .end_error
    
    inc     ecx

    jmp     .skip_first

    ;nem kell feherkarakter

.skip_ws1:

    mov     ah, byte [esi + ecx]

    cmp     ah, 0x9                                         ;ha tab
    je      .ignore1

    cmp     ah, 0xA                                         ;ha soremeles
    je      .ignore1

    cmp     ah, 0x0                                         ;ha null akkor hiba
    je      .end_error

    cmp     ah, 0x20                                        ;ha space
    je      .ignore1

    jmp     .get_second                                     ;ha nem feher karakter akkor feldolgozzuk a masodik argumentumot

.ignore1:

    inc     ecx                                             ;novelem a ciklusregisztert
    jmp     .skip_ws1

    ;masodik argumentum a bemeneti fajl neve

.get_second:

    mov     ah, byte [esi + ecx]

    cmp     ah, 0x0                                         ;ha null karakter akkor vege
    je      .error

    cmp     ah, ' '                                         ;ha space akkor nezzuk a masodik argumentumot
    je      .skip_ws2

    cmp     ah, '.'                                         ;ha van kiterjesztese akkor allomany
    jne     .not_file

    mov     bl, 1

.not_file:

    inc     ecx
    inc     edx

    mov     byte [edi], ah                                  ;masolom a masodik argumentumot

    inc     edi

    jmp     .get_second

    ;nem kell feher karakter

.skip_ws2:

    mov     ah, byte [esi + ecx]

    cmp     ah, 0x9                                         ;ha tab
    je      .ignore2

    cmp     ah, 0xA                                         ;ha soremeles
    je      .ignore2

    cmp     ah, 0x0                                         ;ha null akkor hiba
    je      .end_error

    cmp     ah, 0x20                                        ;ha space
    je      .ignore2

    jmp     .get_third                                      ;ha nem feher karakter akkor feldolgozzuk a masodik argumentumot

.ignore2:

    inc     ecx                                             ;novelem a ciklusregisztert
    jmp     .skip_ws2

    ;harmadik argumentum, zip vagy unzip

.get_third:

    mov     byte [edi], 0x0                                 ;null karakter a vegere a masodik argumentumnak

    mov     ah, byte [esi + ecx]
    cmp     ah, 'z'
    jne     .check_unzip
    inc     ecx

    mov     ah, byte [esi + ecx]
    cmp     ah, 'i'
    jne     .error
    inc     ecx

    mov     ah, byte [esi + ecx]
    cmp     ah, 'p'
    jne     .error
    inc     ecx

    ;ha nem er veget error
    mov     ah, byte [esi + ecx]
    test    ah, ah
    jnz      .error
    inc     ecx

    xor     eax, eax
    mov     ah, 1                                           ;egy lesz ha zippelni kell

    jmp     .end_third

.check_unzip:

    mov     ah, byte [esi + ecx]
    cmp     ah, 'u'
    jne     .error
    inc     ecx

    mov     ah, byte [esi + ecx]
    cmp     ah, 'n'
    jne     .error
    inc     ecx

    mov     ah, byte [esi + ecx]
    cmp     ah, 'z'
    jne     .error
    inc     ecx

    mov     ah, byte [esi + ecx]
    cmp     ah, 'i'
    jne     .error
    inc     ecx

    mov     ah, byte [esi + ecx]
    cmp     ah, 'p'
    jne     .error
    inc     ecx

    ;ha nem er veget error
    mov     ah, byte [esi + ecx]
    test    ah, ah
    jnz     .error
    inc     ecx

    xor     eax, eax                                        ;nullazom ha unzippelni kell
    
    jmp     .end_third

.error:

    inc     al                                              ;ha hiba akkor al = 1

.end_third:

    sub     edi, edx

    test    al, al
    jnz     .end_error

    clc

    pop     edx
    pop     esi
    pop     ecx

ret

.end_error:

    stc                                                     ;cf = 1 mivel hiba

    pop     edx
    pop     esi
    pop     ecx

ret

;in : esi - bemeneti allomany nevenek cime
;out : edi - kimeneti allomany nevenek cime
get_output_name_zip:

    push    esi
    push    eax
    push    ecx
    push    ebx
    push    edx

    call    StrLen

    mov     ecx, eax

.loop:

    cmp     byte [esi + ecx], '.'                           ;ha pont akkor megvan a kiterjesztes
    je      .end_loop

    dec     ecx

    jmp     .loop

.end_loop:

    ;esi + ecx = pont cime
    ;strlen(esi) - ecx = kiterjesztes hossza

    call    StrLen                                          ;kiszamolom a hosszt
    mov     edx, eax
    sub     edx, ecx                                        ;elmentem az edx-be a kiterjesztes hosszat

    ;???
    ;mov     byte [esi + ecx], 0                             ;lezarom az input nevet  

    mov     byte [esi + ecx], '.'                           ;visszahelyezem a '.' - ot

    mov     ebx, ecx                                        ;elmentem az ideiglenes hossz-t

    xor     eax, eax
    inc     ecx                                             ;atlepem a '.' karaktert

.get_extension:

    mov     al, byte [esi + ecx]                            ;al-be toltom a karaktert

    push    eax                                             ;elmentem a verembe a kiterjesztest

    inc     ecx

    test    al, al                                          ;ha null akkor vege
    jz      .end_extension

    jmp     .get_extension

.end_extension:

    ;hard-coding kovetkezik
    mov     byte [edi + ebx],   '('
    inc     ebx 
    mov     byte [edi + ebx],   'z'
    inc     ebx 
    mov     byte [edi + ebx],   'i'
    inc     ebx 
    mov     byte [edi + ebx],   'p'
    inc     ebx
    mov     byte [edi + ebx],   ')'
    inc     ebx 
    mov     byte [edi + ebx],   '.'
    inc     ebx

    mov     ecx, edx

.copy_extentsion:

    pop     eax

    add     ebx, ecx

    mov     byte [edi + ebx - 1], al

    sub     ebx, ecx

    loop     .copy_extentsion

.end:

    pop     edx
    pop     ebx
    pop     ecx 
    pop     eax
    pop     esi

ret

;in : esi - bemeneti allomany nevenek cime
;out : edi - kimeneti allomany nevenek cime
get_output_name_unzip:

    push    esi
    push    eax
    push    ecx
    push    ebx
    push    edx

    xor     ecx, ecx

.loop:

    cmp     byte [esi + ecx], '.'                           ;ha pont akkor megvan a kiterjesztes
    je      .end_loop

    inc     ecx

    jmp     .loop

.end_loop:

    ;esi + ecx = pont cime
    ;strlen(esi) - ecx = kiterjesztes hossza

    call    StrLen                                          ;kiszamolom a hosszt
    mov     edx, eax
    sub     edx, ecx                                        ;elmentem az edx-be a kiterjesztes hosszat

    ;mov     byte [esi + ecx], 0                             ;lezarom az input nevet

    ;edi-hez hozzafuzom az esi-t
    ;call    StrCat  

    mov     byte [esi + ecx], '.'                           ;visszahelyezem a '.' - ot

    mov     ebx, ecx                                        ;elmentem az ideiglenes hossz-t

    xor     eax, eax
    inc     ecx                                             ;atlepem a '.' karaktert

.get_extension:

    mov     al, byte [esi + ecx]                            ;al-be toltom a karaktert

    push    eax                                             ;elmentem a verembe a kiterjesztest

    inc     ecx

    test    al, al                                          ;ha null akkor vege
    jz      .end_extension

    jmp     .get_extension

.end_extension:

    sub     ebx, 4

    mov     byte [edi + ebx - 1], '.'

    mov     ecx, edx

.copy_extentsion:

    pop     eax

    add     ebx, ecx

    mov     byte [edi + ebx - 1], al

    sub     ebx, ecx

    loop     .copy_extentsion

.end:

    clc

    pop     edx
    pop     ebx
    pop     ecx 
    pop     eax
    pop     esi

ret

;in : esi - allomany neve, 
;out : edi - handle,
;      cf = 1 hiba
open_file_read:

    push    eax
    push    ecx
    push    edx

    push    dword 0                 ;lptemplatefile null
    push    dword 0                 ;flags
    push    dword 3                 ;creationdisposition open_existing
    push    dword 0                 ;securityattributes
    push    dword 1                 ;sharemode = file_share_read
    push    dword 0x80000000        ;desiredaccess = generic_read 
    push    esi                     ;filename

    call    _CreateFileA@28

    cmp     eax, -1                 ;ha hiba akkor cf = 1
    je      .end_error

    lea     edi, [eax]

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

;in : esi - allomany neve, 
;out : edi - handle,
;      cf = 1 hiba
open_file_write:

    push    eax
    push    ecx
    push    edx

    push    dword 0                 ;lptemplatefile null
    push    dword 0                 ;flags
    push    dword 2                 ;creationdisposition create_always
    push    dword 0                 ;securityattributes
    push    dword 0                 ;sharemode = file_share_write
    push    dword 0x40000000        ;desiredaccess = generic_write
    push    esi                     ;filename

    call    _CreateFileA@28

    cmp     eax, -1                 ;ha hiba akkor cf = 1
    je      .end_error

    lea     edi, [eax]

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

;in : edi - handle, 
;     esi - kiirando adat cime, 
;     ecx - kiirando adat hossza
;out : ebx - kiirt adat hossza,
;      cf = 1 ha hiba
write_file:

    push    eax
    push    edx

    xor     ebx, ebx

    push    dword 0                 ;lpoverlapped
    push    ebx                     ;nbytes written
    push    ecx                     ;nbytes to write
    push    esi                     ;data to write
    push    edi                     ;file handle

    call    _WriteFile@20

    test    eax, eax
    jz      .end_error

    clc

    pop     edx
    pop     eax

ret

.end_error:

    stc

    pop     edx
    pop     eax

ret

;in : edi - handle
close_file:

    push    eax
    push    ecx
    push    ebx
    push    edx
    push    esi

    push    edi

    call    _CloseHandle@4

    pop     esi
    pop     edx
    pop     ebx
    pop     ecx
    pop     eax

ret

;in : edi - handle, 
;     ecx - beolvasando adat hossza,
;     esi - a beolvasando adatoknak foglalt hely cime
;out : esi - beolvasott adatok cime, 
;      cf = 1 ha hiba
read_file:

    push    eax
    push    edx
    push    ebx
    push    ecx


    push    dword 0                 ;lpoverlapped
    push    dword 0                 ;nbytes read
    push    ecx                     ;nbytes to read
    push    esi                     ;data to read
    push    edi                     ;file handle

    call    _ReadFile@20

    test    eax, eax
    jz      .end_error

    clc

    pop     ecx
    pop     ebx
    pop     edx
    pop     eax

ret

.end_error:

    stc

    pop     ebx
    pop     edx
    pop     eax
ret

;in : edi - handle,
;out : eax - file merete
get_file_size:

    push    edx
    push    ecx

    push    dword 0                 ;lpfilesizehigh
    push    edi                     ;file handle

    call    _GetFileSize@8

    pop     ecx
    pop     edx

ret

;in : ebx - a lefoglalando memoria merete,
;out : edi - a lefoglalt memoria cime
;      cf = 1 ha hiba
allocate_memory:

    push    eax
    push    ecx
    push    edx
    
    call    _GetProcessHeap@0

    ;eax = heap handle

    push    ebx                     ;adat meret
    push    dword 0                 ;flags
    push    eax                     ;heap handle

    call    _HeapAlloc@12           ;memoria foglalasa

    test    eax, eax
    jz      .end_error

    mov     edi, eax                ;edi a lefoglalt memoria cime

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

;in : esi - adress of the memory to be freed
free_memory:

    push    eax
    push    ecx
    push    edx


    test    esi, esi
    jz      .end

    call    _GetProcessHeap@0

    ;eax = heap handle

    push    esi                     ;memory size
    push    dword 0                 ;flags
    push    eax                     ;heap handle

    call    _HeapFree@12

.end:

    xor     esi, esi

    pop     edx
    pop     ecx
    pop     eax

ret