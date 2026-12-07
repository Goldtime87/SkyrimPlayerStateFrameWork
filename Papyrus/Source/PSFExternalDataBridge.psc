Scriptname PSFExternalDataBridge extends Quest

;==============================================================================
; Player State Framework (PSF)
;------------------------------------------------------------------------------
; PSFExternalDataBridge.psc
;
; Purpose:
;     Generic PSF bridge/service for external data integrations.
;
;     This script contains NO knowledge of:
;         - WetFunction
;         - Wetness
;         - StorageUtil
;         - Any specific external mod
;
;     External integrations should use their own PSFAdapter-derived script.
;
;     Example:
;
;         External Mod
;              |
;              v
;         PSF-specific Adapter
;              |
;              v
;         PSFAdapterManager
;              |
;              v
;         PSF Registry / State Store / Rule Manager
;
;==============================================================================


;==============================================================================
; PROPERTIES
;==============================================================================

PSFServiceHub Property ServiceHub Auto


;==============================================================================
; PRIVATE MEMBERS
;==============================================================================

Bool _initialized = False


;==============================================================================
; LIFECYCLE
;==============================================================================

Event OnInit()

    Debug.Trace("[PSF] External Data Bridge starting.")

    Initialize()

EndEvent


Event OnUpdate()

    if _initialized

        return

    endif


    Debug.Trace("[PSF] External Data Bridge retrying initialization.")

    Initialize()

EndEvent


;==============================================================================
; INITIALIZATION
;==============================================================================

Function Initialize()

    if _initialized

        return

    endif


    ;----------------------------------------------------------------------
    ; Resolve Service Hub
    ;----------------------------------------------------------------------

    if ServiceHub == None

        Debug.Trace("[PSF] External Data Bridge waiting for Service Hub.")

        RegisterForSingleUpdate(1.0)

        return

    endif


    ;----------------------------------------------------------------------
    ; Wait for Service Hub
    ;----------------------------------------------------------------------

    if !ServiceHub.IsInitialized()

        Debug.Trace("[PSF] External Data Bridge waiting for Service Hub initialization.")

        RegisterForSingleUpdate(1.0)

        return

    endif


    ;----------------------------------------------------------------------
    ; Resolve Adapter Manager
    ;----------------------------------------------------------------------

    PSFAdapterManager adapterManager = ServiceHub.GetAdapterManager()


    if adapterManager == None

        Debug.Trace("[PSF] External Data Bridge waiting for Adapter Manager.")

        RegisterForSingleUpdate(1.0)

        return

    endif


    ;----------------------------------------------------------------------
    ; Wait for Adapter Manager
    ;----------------------------------------------------------------------

    if !adapterManager.IsInitialized()

        Debug.Trace("[PSF] External Data Bridge waiting for Adapter Manager initialization.")

        RegisterForSingleUpdate(1.0)

        return

    endif


    ;----------------------------------------------------------------------
    ; Bridge ready
    ;----------------------------------------------------------------------

    _initialized = True

    Debug.Trace("[PSF] External Data Bridge initialized.")


EndFunction


;==============================================================================
; STATUS
;==============================================================================

Bool Function IsInitialized()

    return _initialized

EndFunction


;==============================================================================
; END OF FILE
;==============================================================================