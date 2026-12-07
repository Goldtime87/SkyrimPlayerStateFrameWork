;=========================================================
; Player State Framework
; Foundation v1.0
;
; Script: PSFStateProvider
;
; Purpose:
; Provides and updates a group of related Player States.
;
; Responsibilities:
; - Own a group of related states.
; - Update state values.
; - Remain lightweight and reusable.
; - Never store global framework data.
; - Never control the framework.
;
; Author:
; Player State Framework
;=========================================================

Scriptname PSFStateProvider extends Quest

;---------------------------------------------------------
; Provider Information
;---------------------------------------------------------

String Property ProviderName Auto

Bool Property Enabled = True Auto

;---------------------------------------------------------
; Version Information
;---------------------------------------------------------

Int Property Version = 1 Auto

;=========================================================
; End of Script
;=========================================================