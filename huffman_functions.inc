%ifndef __HUFFMAN_FUNCTIONS_INC__
%define __HUFFMAN_FUNCTIONS_INC__

;in: esi - bemeneti adat cime
;    edi - kimeneti puffer cime
;    edx - huffman tabla cime
;    ecx - bemeneti adat hossza
;out: eax - kodolt adat hossza
extern encode_huffman

;in : esi - bemeneti adat cime
;     edi - kimeneti puffer cime
;     edx - huffman tabla cime
;     ecx - bemeneti adat hossza
;out : edi - kimeneti puffer cime
extern decode_huffman

%endif