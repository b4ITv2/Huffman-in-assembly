;2-es szamu projekt Huffman tomorito es kitomorito program

;Tomorito - Kitomorito program hasznalata:
;Elso argumentum a feldolgozando allomany eleresi utja '\' karakterrel elvalasztva
;Masodik argumentum a zip vagy unzip kulcsszo, zip = tomorites, unzip = kitomorites
;futtatas:
;nasm -f win32 main_projekt.asm
;nasm -f win32 frequency_table.asm
;nasm -f win32 priority_queue.asm
;nasm -f win32 file_stream.asm
;nasm -f win32 binary_tree.asm
;nasm -f win32 huffman_functions.asm
;nasm -f win32 zip_unzip.asm
;nasm -f win32 folder_functions.asm
;nasm -f win32 iostr.asm
;nasm -f win32 strings.asm
;nlink -m i386pe main_projekt.obj priority_queue.obj frequency_table.obj file_stream.obj binary_tree.obj iostr.obj strings.obj huffman_functions.obj zip_unzip.obj folder_functions.obj -lkernel32 -lmio -o main_projekt.exe
;main_projekt.exe (feldolgozando allomany vagy konyvtar eleresi utja '\' karakterrel elvalasztva) (zip/unzip)

%include "zip_unzip.inc"
%include "folder_functions.inc"
%include "file_stream.inc"
%include "iostr.inc" 

global main

section .data

    msg_input db "Nem megfelelo bemeneti adatok lettek megadva.", 0
    msg_user db "Tomorito - Kitomorito program hasznalata:", 0
    msg_path db "- Elso argumentum a feldolgozando allomany vagy konyvtar eleresi utja '\' karakterrel elvalasztva", 0
    msg_word db "- Masodik argumentum a zip vagy unzip kulcsszo, zip = tomorites, unzip = kitomorites", 0

;check hivasnal van valami

section .text

main:

    call    handle_input

    jc      .error

ret

.error:

    lea     esi, [msg_input]
    call    WriteLnStr

    lea     esi, [msg_user]
    call    WriteLnStr

    lea     esi, [msg_path]
    call    WriteLnStr

    lea     esi, [msg_word]
    call    WriteStr

ret
