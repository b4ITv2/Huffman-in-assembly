%ifndef __STRINGS_INC__
%define __STRINGS_INC__

;in : esi - karakterlanc kezdocim out : eax - karakterlanc hossza
extern StrLen

;in : edi - karakterlanc amihez hozzafuzok, esi - karakterlanc amit hozzafuzok
extern StrCat

;in : esi - karakterlanc kezdocim
extern StrUpper

;in : esi - karakterlanc kezdocim
extern StrLower

;in : esi - karakterlanc kezdocim out : edi - a kompakt karakterlanc kezdocime
extern StrCompact

%endif