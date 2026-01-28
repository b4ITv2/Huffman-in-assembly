%ifndef __IOSTR_INC__
%define __IOSTR_INC__

;in : esi - karakterlanc kezdocim, ecx - karakterlanc max hossz
extern ReadStr

;in : esi - karakterlanc kezdocim
extern ReadLnStr

;in : esi - karakterlanc kezdocim
extern WriteStr

;in : esi - karakterlanc kezdocim
extern WriteLnStr

extern NewLine

extern WriteSpace

%endif