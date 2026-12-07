Scriptname PSFRegistryEntry

;==============================================================================
; Player State Framework (PSF)
;------------------------------------------------------------------------------
; Script:
;     PSFRegistryEntry.psc
;
; Purpose:
;     Represents a single registered Player State.
;
; Responsibilities:
;     • Store StateID
;     • Store Namespace
;
; Notes:
;     RegistryEntry is a definition object.
;     Runtime values do not belong here.
;
; Version:
;     1.0.0
;
; Status:
;     Development
;==============================================================================
;==============================================================================


;==============================================================================
; PRIVATE MEMBERS
;==============================================================================

Int _stateID = -1

String _namespace = ""


;==============================================================================
; INITIALIZATION
;==============================================================================

Function Initialize(Int aiStateID, String asNamespace)

    _stateID = aiStateID
    _namespace = asNamespace

EndFunction


;==============================================================================
; ACCESSORS
;==============================================================================

Int Function GetStateID()

    return _stateID

EndFunction


String Function GetNamespace()

    return _namespace

EndFunction


;==============================================================================
; END OF FILE
;==============================================================================