Scriptname PSFDebugTraceAction extends PSFActionBase

;==============================================================================
; Player State Framework (PSF)
;------------------------------------------------------------------------------
; Script:
;     PSFDebugTraceAction.psc
;
; Purpose:
;     Writes a configurable message to the Papyrus log.
;
; Version:
;     1.0.0
;
;==============================================================================

;==============================================================================
; PROPERTIES
;==============================================================================

String Property TraceText = "PSF Debug Trace" Auto


;==============================================================================
; INITIALIZATION
;==============================================================================

Function Initialize(PSFServiceHub akServiceHub)

    Parent.Initialize(akServiceHub)

EndFunction


;==============================================================================
; INFORMATION
;==============================================================================

String Function GetInternalName()

    return "psf.action.debugtrace"

EndFunction


String Function GetDisplayName()

    return "Debug Trace"

EndFunction


String Function GetDescription()

    return "Writes a message to the Papyrus log."

EndFunction


String Function GetCategory()

    return "Diagnostics"

EndFunction


String Function GetProvider()

    return "PSF"

EndFunction


String Function GetVersion()

    return "1.0.0"

EndFunction


;==============================================================================
; EXECUTION
;==============================================================================

Bool Function CanExecute()

    return Parent.CanExecute()

EndFunction


Function Execute()

    WaitForDelay()

    Debug.Trace("[PSF] " + TraceText)

EndFunction


;==============================================================================
; SETTINGS
;==============================================================================

Function SetTraceText(String asText)

    TraceText = asText

EndFunction


String Function GetTraceText()

    return TraceText

EndFunction


;==============================================================================
; DIAGNOSTICS
;==============================================================================

Function DumpAction()

    Parent.DumpAction()

    Debug.Trace("[PSF] Trace Text: " + TraceText)

EndFunction


;==============================================================================
; END OF FILE
;==============================================================================