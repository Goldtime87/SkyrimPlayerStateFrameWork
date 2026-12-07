Scriptname PSFActionAssignment extends Quest

;==============================================================================
; Player State Framework (PSF)
;------------------------------------------------------------------------------
; Script:
;     PSFActionAssignment.psc
;
; Purpose:
;     Represents the relationship between a State and an Action.
;
; Version:
;     1.0.0
;
;==============================================================================


;==============================================================================
; DATA
;==============================================================================

Int _stateID = -1

Int _actionID = -1

Bool _enabled = True

Float _delay = 0.0

Float _cooldown = 0.0

Int _priority = 0


;==============================================================================
; INITIALIZATION
;==============================================================================

Function Initialize(Int aiStateID, Int aiActionID)

    _stateID = aiStateID
    _actionID = aiActionID

EndFunction


;==============================================================================
; STATE
;==============================================================================

Int Function GetStateID()

    return _stateID

EndFunction


Function SetStateID(Int aiStateID)

    _stateID = aiStateID

EndFunction


;==============================================================================
; ACTION
;==============================================================================

Int Function GetActionID()

    return _actionID

EndFunction


Function SetActionID(Int aiActionID)

    _actionID = aiActionID

EndFunction


;==============================================================================
; ENABLED
;==============================================================================

Bool Function IsEnabled()

    return _enabled

EndFunction


Function SetEnabled(Bool abEnabled)

    _enabled = abEnabled

EndFunction


;==============================================================================
; DELAY
;==============================================================================

Float Function GetDelay()

    return _delay

EndFunction


Function SetDelay(Float afDelay)

    _delay = afDelay

EndFunction


;==============================================================================
; COOLDOWN
;==============================================================================

Float Function GetCooldown()

    return _cooldown

EndFunction


Function SetCooldown(Float afCooldown)

    _cooldown = afCooldown

EndFunction


;==============================================================================
; PRIORITY
;==============================================================================

Int Function GetPriority()

    return _priority

EndFunction


Function SetPriority(Int aiPriority)

    _priority = aiPriority

EndFunction


;==============================================================================
; DIAGNOSTICS
;==============================================================================

Function Dump()

    Debug.Trace("[PSF] Assignment")
    Debug.Trace("[PSF] State ID : " + _stateID)
    Debug.Trace("[PSF] Action ID: " + _actionID)
    Debug.Trace("[PSF] Enabled : " + _enabled)
    Debug.Trace("[PSF] Delay   : " + _delay)
    Debug.Trace("[PSF] Cooldown: " + _cooldown)
    Debug.Trace("[PSF] Priority: " + _priority)

EndFunction