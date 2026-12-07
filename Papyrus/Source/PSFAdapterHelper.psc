Scriptname PSFAdapterHelper extends Quest

;TO BE DELETED==============================================================================
; Player State Framework
;------------------------------------------------------------------------------
; PSFAdapterHelper.psc
;
; Purpose:
;     Generic helper used by external adapter quests.
;
;     The helper waits for PSF to become available, then registers the
;     assigned PSFAdapter with the Adapter Manager.
;
;     The Adapter Manager automatically assigns the adapter slot.
;
;==============================================================================


;==============================================================================
; PROPERTIES
;==============================================================================

PSFServiceHub Property ServiceHub Auto

PSFAdapter Property Adapter Auto


;==============================================================================
; STATE
;==============================================================================

Bool _registered = False

Int _adapterSlot = -1


;==============================================================================
; LIFECYCLE
;==============================================================================

Event OnInit()

    Debug.Trace("[PSF] Adapter Helper starting.")

    Initialize()

EndEvent


Event OnUpdate()

    if _registered

        return

    endif


    Debug.Trace("[PSF] Adapter Helper retrying registration.")

    Initialize()

EndEvent


;==============================================================================
; INITIALIZATION
;==============================================================================

Function Initialize()

    if _registered

        return

    endif


    ;----------------------------------------------------------------------
    ; Check Service Hub
    ;----------------------------------------------------------------------

    if ServiceHub == None

        Debug.Trace("[PSF] Adapter Helper waiting for Service Hub.")

        RegisterForSingleUpdate(1.0)

        return

    endif


    if !ServiceHub.IsInitialized()

        Debug.Trace("[PSF] Adapter Helper waiting for Service Hub initialization.")

        RegisterForSingleUpdate(1.0)

        return

    endif


    ;----------------------------------------------------------------------
    ; Check Adapter
    ;----------------------------------------------------------------------

    if Adapter == None

        Debug.Trace("[PSF] Adapter Helper waiting for Adapter.")

        RegisterForSingleUpdate(1.0)

        return

    endif


    ;----------------------------------------------------------------------
    ; Get Adapter Manager
    ;----------------------------------------------------------------------

    PSFAdapterManager manager = ServiceHub.GetAdapterManager()


    if manager == None

        Debug.Trace("[PSF] Adapter Helper waiting for Adapter Manager.")

        RegisterForSingleUpdate(1.0)

        return

    endif


    if !manager.IsInitialized()

        Debug.Trace("[PSF] Adapter Helper waiting for Adapter Manager initialization.")

        RegisterForSingleUpdate(1.0)

        return

    endif


    ;----------------------------------------------------------------------
    ; Register adapter
    ;----------------------------------------------------------------------

    Debug.Trace("[PSF] Adapter Helper registering adapter.")


    _adapterSlot = manager.RegisterAdapter(Adapter)


    if _adapterSlot >= 0

        _registered = True


        Debug.Trace("[PSF] Adapter Helper registration successful.")

        Debug.Trace("[PSF] Adapter assigned slot = " + _adapterSlot)


    else

        Debug.Trace("[PSF] Adapter Helper registration failed.")

        RegisterForSingleUpdate(1.0)

    endif

EndFunction


;==============================================================================
; STATUS
;==============================================================================

Bool Function IsRegistered()

    return _registered

EndFunction


Int Function GetAdapterSlot()

    return _adapterSlot

EndFunction


;==============================================================================
; END OF FILE
;==============================================================================