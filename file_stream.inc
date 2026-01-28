%ifndef __FILE_STREAM_INC__
%define __FILE_STREAM_INC__

;in : edi - az allomany nevenek foglalt hely
;out : edi - a megfelelo argumentum cime, 
;      cf = 1 ha nem megfelelo argumentumok
;      ah = 1 ha zip
;      ah = 0 ha unzip
;      bl = 1 ha allomany
;      bl = 0 ha konyvtar
extern get_argument

;in : esi - bemeneti allomany nevenek cime
;out : edi - kimeneti allomany nevenek cime
extern get_output_name_zip

;in : esi - bemeneti allomany nevenek cime
;out : edi - kimeneti allomany nevenek cime
extern get_output_name_unzip

;in : esi - allomany neve, 
;out : edi - handle
;      cf = 1 hiba
extern open_file_read

;in : esi - allomany neve, 
;out : edi - handle
;      cf = 1 hiba
extern open_file_write

;in : edi - handle, 
;     esi - kiirando adat cime, 
;     ecx - kiirando adat hossza
;out : cf = 1 ha hiba
extern write_file

;in : edi - handle
extern close_file

;in : edi - handle, 
;     ecx - beolvasando adat hossza,
;     esi - a beolvasando adatoknak foglalt hely cime
;out : esi - beolvasott adatok cime, 
;      cf = 1 ha hiba
extern read_file

;in : edi - handle,
;out : eax - file merete
extern get_file_size

;in : ebx - a lefoglalando memoria merete,
;out : edi - a lefoglalt memoria cime
;      cf = 1 ha hiba
extern allocate_memory

;in : esi - felszabaditando memoria cime
extern free_memory

%endif