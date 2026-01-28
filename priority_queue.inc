%ifndef __PRIORITY_QUEUE_INC__
%define __PRIORITY_QUEUE_INC__

section .data

    struc priority_queue 
        .element :      resd 0x100
        .size :         resd 1
    endstruc

    PRIORITY_QUEUE_SIZE equ 0x101

;in : esi - a sor cime
extern initialize_priority_queue

;in : edi - az uj csomopont cime
;     esi - a sor cime
;out : esi - a sor cime
extern insert_queue

;in : esi - a sor cime
;out : edi - a legkisebb csomopont cime
;      esi - a sor cime
extern extract_queue

;in : edi - a gyakorisag tabla cime
;     eax - seged tabla cime
;out : esi - a sor cime
extern build_priority_queue

%endif