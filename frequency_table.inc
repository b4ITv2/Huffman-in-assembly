%ifndef __FREQUENCY_TABLE_INC__
%define __FREQUENCY_TABLE_INC__

;in : esi - bemeneti adatok cime
;     eax - seged tabla cime
;     ebx - bemeneti adatok hossza
;     edi - gyakorisag tablanak foglalt hely cime
;out : edi - gyakorisag tabla cime
extern build_frequency_table

;in : esi - gyakorisag tabla cime
;     eax - seged tabla cime
;out : edi - elem gyakorisaga
;      ebx - elem ascii erteke
;      cf = 1 ha ures a gyakorisag tabla
extern extract_min_freq

;in : esi - beolvasott adatoknak a cime
;     edi - gyakorisag tablazatnak foglalt hely
;     ecx - bemeneti allomany merete
;     eax - seged tabla cime
;out : edi - a gyakorisag tablazat
;      ebx - a kitomoritett allomany merete
;      cf = 1 ha hiba
extern read_frequency_table

%endif