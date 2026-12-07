Scriptname PSFExternalAction extends PSFActionBase

;==============================================================================
; Player State Framework (PSF)
;------------------------------------------------------------------------------
; Script:
;     PSFExternalAction.psc
;
; Purpose:
;     Represents a PSF action that is executed by an external Action Provider.
;
; Architecture:
;
;     PSFActionManager
;            |
;            v
;     PSFExternalAction
;            |
;            v
;     PSFActionProvider
;            |
;            v
;     ExecuteAction(ActionType)
;
;==============================================================================


;==============================================================================
; PROVIDER
;==============================================================================

PSFActionProvider Property ActionProvider Auto


;==============================================================================
; ACTION TYPE
;==============================================================================

Int Property ActionType = -1 Auto


;==============================================================================
; METADATA
;==============================================================================

String Property ActionName = "" Auto

String Property ActionDescription = "" Auto

String Property ActionCategory = "External" Auto


;==============================================================================
; INITIALIZATION
;==============================================================================

Function Initialize(PSFServiceHub akServiceHub)

    Parent.Initialize(akServiceHub)


    if !IsInitialized()

        return

    endif


    if ActionProvider == None

        Debug.Trace( \
            "[PSF][ExternalAction] WARNING: ActionProvider is NONE.")

        return

    endif


    Debug.Trace( \
        "[PSF][ExternalAction] Initialized: " + \
        GetInternalName())

EndFunction


;==============================================================================
; EXECUTION
;==============================================================================

Function Execute()

    if !CanExecute()

        Debug.Trace( \
            "[PSF][ExternalAction] Action cannot execute: " + \
            GetInternalName())

        return

    endif


    if ActionProvider == None

        Debug.Trace( \
            "[PSF][ExternalAction] ERROR: ActionProvider is NONE.")

        return

    endif


    if ActionType < 0

        Debug.Trace( \
            "[PSF][ExternalAction] ERROR: Invalid ActionType.")

        return

    endif


    WaitForDelay()


    Debug.Trace( \
        "[PSF][ExternalAction] Executing: " + \
        GetInternalName())


    ActionProvider.ExecuteAction(ActionType)

EndFunction


;==============================================================================
; IDENTIFICATION
;==============================================================================

String Function GetInternalName()

    if ActionName != ""

        return "psf.external." + ActionName

    endif


    return "psf.external.action." + ActionType

EndFunction


String Function GetDisplayName()

    if ActionName != ""

        return ActionName

    endif


    return "External Action"

EndFunction


String Function GetDescription()

    if ActionDescription != ""

        return ActionDescription

    endif


    return "Action executed through an external PSF Action Provider."

EndFunction


String Function GetCategory()

    return ActionCategory

EndFunction


String Function GetProvider()

    return "PSFActionProvider"

EndFunction


String Function GetVersion()

    return "1.0.0"

EndFunction


;==============================================================================
; DIAGNOSTICS
;==============================================================================

Function DumpAction()

    Parent.DumpAction()


    Debug.Trace( \
        "[PSF][ExternalAction] Action Type: " + \
        ActionType)


    Debug.Trace( \
        "[PSF][ExternalAction] Action Name: " + \
        ActionName)


    Debug.Trace( \
        "[PSF][ExternalAction] Provider Assigned: " + \
        (ActionProvider != None))

EndFunction


;==============================================================================
; END OF FILE
;==============================================================================