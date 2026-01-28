%ifndef __ZIP_UNZIP_INC__
%define __ZIP_UNZIP_INC__

;in : ah = 1 akkor tomorit
;     ah = 0 akkor kitomorit
;     edi - a fajl cel utvonala
;     esi - a fajl eleresi utvonala
extern handle_zip_unzip

;in : esi - eleresi ut cime
;out : cf = 1 ha nem megfelelo
extern check_if_need

%endif