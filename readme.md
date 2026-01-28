# Huffman Compression and Decopression

This is a project created in my first semester at the Babes-Bolyai University, written in 32 bit NASM assembly, the project's aim was to truly build the thing from scratch.

There is a library to assist mini-IO operations like reading a character from the standard input.
It is only an interesting toy, created merely to learn.

## Compiling and Running
In order to compile, nasm has to be installed, nlink as well.
Copy and paste the following commands:

nasm -f win32 main_projekt.asm
nasm -f win32 frequency_table.asm
nasm -f win32 priority_queue.asm
nasm -f win32 file_stream.asm
nasm -f win32 binary_tree.asm
nasm -f win32 huffman_functions.asm
nasm -f win32 zip_unzip.asm
nasm -f win32 folder_functions.asm
nasm -f win32 iostr.asm
nasm -f win32 strings.asm

nlink -m i386pe main_projekt.obj priority_queue.obj frequency_table.obj file_stream.obj binary_tree.obj iostr.obj strings.obj huffman_functions.obj zip_unzip.obj folder_functions.obj -lkernel32 -lmio -o main_projekt.exe

main_projekt.exe [the directory' or file's path] [zip / unzip]