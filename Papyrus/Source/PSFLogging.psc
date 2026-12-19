Scriptname PSFLogging Hidden

; Argus native logging interface
;
; 0 = API polling requests
; 1 = API polling callbacks
; 2 = API non-polling requests
; 3 = API non-polling callbacks
; 4 = State changes
; 5 = Rule triggers
; 6 = Action queue
; 7 = Performance
; 8 = General diagnostics

Function SetCategoryEnabled(Int aiCategory, Bool abEnabled) Global Native

Bool Function IsCategoryEnabled(Int aiCategory) Global Native

Function WriteLog(Int aiCategory, String asMessage) Global Native

Function WriteNotification(String asMessage) Global Native