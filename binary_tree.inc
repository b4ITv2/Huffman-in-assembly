%ifndef __BINARY_TREE_INC__
%idefine __BINARY_TREE_INC__

section .data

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

    HUFFMAN_TABLE_SIZE equ HUFFMAN_ELEMENT_SIZE * 0x100

;out : edi - az uj csomopont cime 
extern allocate_node

;in : esi - csomopontra mutato pointer
extern free_node

;in - esi - gyoker cime
extern free_tree

;in : ebx - bal gyerek cime, 
;     ecx - jobb gyerek cime, 
;out : edi - uj szulo cime
;      cf = 1 ha hiba
extern insert_huffman

;in : edi - fa cime
;     esi - a sor cime
;out : edi - gyoker cime
;      cf = 1 ha hiba
extern build_huffman_tree

;in : esi - aktualis csomopont cime (gyoker idealisan)
;     edi - puffer kod tarolasra
;     ecx - aktualis index a pufferben
;     edx - huffman tablazat cime
;out : edx - modositott huffman tablazatnak a cime
extern huffman_traversal

;in : edx - huffmam tablanak foglalt hely cime
extern initialize_huffman_memory

%endif