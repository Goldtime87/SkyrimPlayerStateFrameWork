Scriptname PSFActionBase extends Quest

;==============================================================================
; Player State Framework (PSF)
;------------------------------------------------------------------------------
; Script:
;     PSFActionBase.psc
;
; Purpose:
;     Base class for all PSF Actions.
;
; Version:
;     2.0.1
;
;==============================================================================

Int Property Priority = 0 Auto
Float Property Delay = 0.0 Auto
;==============================================================================
; PRIVATE MEMBERS
;==============================================================================

Bool _initialized = False

Int _actionID = -1

PSFServiceHub _serviceHub



;==============================================================================
; INITIALIZATION
;==============================================================================

Function Initialize(PSFServiceHub akServiceHub)

    if _initialized

        return

    endif


    _serviceHub = akServiceHub

    _initialized = True


EndFunction



;==============================================================================
; STATUS
;==============================================================================

Bool Function IsInitialized()

    return _initialized

EndFunction


Bool Function CanExecute()

    return Enabled

EndFunction


;==============================================================================
; IDENTIFICATION
;==============================================================================

Function SetActionID(Int aiID)

    _actionID = aiID

EndFunction


Int Function GetActionID()

    return _actionID

EndFunction



String Function GetInternalName()

    return "psf.action.base"

EndFunction


String Function GetDisplayName()

    return "Base Action"

EndFunction


String Function GetDescription()

    return "Base class for PSF actions."

EndFunction


String Function GetCategory()

    return "Core"

EndFunction


String Function GetProvider()

    return "PSF"

EndFunction


String Function GetVersion()

    return "2.0.1"

EndFunction


Int Function GetPriority()

    return Priority

EndFunction

Function WaitForDelay()

    if Delay > 0.0

        Utility.Wait(Delay)

    endif

EndFunction
;==============================================================================
; EXECUTION
;==============================================================================

Function Execute()

    WaitForDelay()

    Debug.Trace("[PSF] Execute() called on PSFActionBase. Override this function.")

EndFunction

;==============================================================================
; SERVICES
;==============================================================================

PSFServiceHub Function GetServiceHub()

    return _serviceHub

EndFunction
;==============================================================================
; SETTINGS
;==============================================================================

Bool Property Enabled = True Auto


;==============================================================================
; DIAGNOSTICS
;==============================================================================

Function DumpAction()

    Debug.Trace("[PSF] Action")
    Debug.Trace("[PSF] ID: " + _actionID)
    Debug.Trace("[PSF] Internal Name: " + GetInternalName())
    Debug.Trace("[PSF] Display Name: " + GetDisplayName())
    Debug.Trace("[PSF] Provider: " + GetProvider())
    Debug.Trace("[PSF] Category: " + GetCategory())
    Debug.Trace("[PSF] Version: " + GetVersion())
    Debug.Trace("[PSF] Initialized: " + IsInitialized())
    Debug.Trace("[PSF] Priority: " + Priority)
    Debug.Trace("[PSF] Delay: " + Delay)

EndFunction


;==============================================================================
; END OF FILE
;==============================================================================