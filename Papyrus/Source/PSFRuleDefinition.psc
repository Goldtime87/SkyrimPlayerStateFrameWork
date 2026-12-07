Scriptname PSFRuleDefinition extends Form


;==============================================================================
; Player State Framework (PSF)
;
; Purpose:
;     Configurable rule definition.
;     Used by PSF Dynamic Rule system.
;
;==============================================================================


;==============================================================================
; RULE INFORMATION
;==============================================================================

String Property RuleName Auto


;==============================================================================
; STATE CONDITION
;==============================================================================

String Property StateNamespace Auto


Bool Property RequiredValue Auto


;==============================================================================
; ACTION
;==============================================================================

Int Property ActionID Auto



;==============================================================================
; DEBUG
;==============================================================================

Function DumpDefinition()

    Debug.Trace("[PSF] Rule Definition")
    Debug.Trace("[PSF] Name: " + RuleName)
    Debug.Trace("[PSF] State: " + StateNamespace)
    Debug.Trace("[PSF] Required: " + RequiredValue)
    Debug.Trace("[PSF] Action ID: " + ActionID)

EndFunction