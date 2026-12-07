Scriptname PSFStateDefinition


;==============================================================================
; Player State Framework (PSF)
;------------------------------------------------------------------------------
; Script:
;     PSFStateDefinition.psc
;
; Purpose:
;     Runtime definition of a PSF state.
;
; Responsibilities:
;     • Store state identity
;     • Store ownership information
;     • Provide state metadata
;
; Version:
;     1.0.1
;
; Status:
;     Development
;==============================================================================


;==============================================================================
; PRIVATE MEMBERS
;==============================================================================

Int _stateID = -1

String _namespace = ""

String _displayName = ""

String _provider = ""

String _description = ""


;==============================================================================
; INITIALIZATION
;==============================================================================

Function Initialize(Int aiStateID, String asNamespace, String asDisplayName, String asProvider, String asDescription)

    _stateID = aiStateID

    _namespace = asNamespace

    _displayName = asDisplayName

    _provider = asProvider

    _description = asDescription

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


String Function GetDisplayName()

    return _displayName

EndFunction


String Function GetProvider()

    return _provider

EndFunction


String Function GetDescription()

    return _description

EndFunction


;==============================================================================
; DEBUG
;==============================================================================

Function Dump()

    Debug.Trace("[PSF] State Definition")
    Debug.Trace("[PSF] ID: " + _stateID)
    Debug.Trace("[PSF] Namespace: " + _namespace)
    Debug.Trace("[PSF] Name: " + _displayName)
    Debug.Trace("[PSF] Provider: " + _provider)

EndFunction


;==============================================================================
; END OF FILE
;==============================================================================