Scriptname PSFAdapter extends Quest

;==============================================================================
; Player State Framework (PSF)
;
; External Adapter Base
;
; Responsibilities:
;   - Define the common adapter contract
;   - Locate the PSF ServiceHub
;   - Provide generic self-registration
;   - Provide common adapter initialization
;   - Provide common adapter status
;
; IMPORTANT:
;
;   PSFAdapter contains NO knowledge of specific adapters.
;
;   It does not reference:
;       PSFWetnessAdapter
;       PSFMovementAdapter
;       PSFStaminaAdapter
;       or any other concrete adapter.
;
;==============================================================================


;==============================================================================
; PSF SERVICE HUB LOOKUP
;==============================================================================

String PSFPluginName = "PSF_Framework.esp"

Int PSFServiceHubLocalFormID = 0x48AE


;==============================================================================
; SERVICE HUB
;==============================================================================

PSFServiceHub Property ServiceHub Auto


;==============================================================================
; RUNTIME STATE
;==============================================================================

Bool _initialized = False

Bool _registered = False


;==============================================================================
; LIFECYCLE
;==============================================================================

Event OnInit()

    Debug.Trace("[PSF] External Adapter initialized.")

    RegisterForSingleUpdate(1.0)

EndEvent


Event OnUpdate()

    if _registered

        return

    endif

    RegisterSelf()

EndEvent


;==============================================================================
; SELF REGISTRATION
;
; Concrete adapters call:
;
;     RegisterSelf()
;
; The base class handles the generic registration process.
;==============================================================================

Function RegisterSelf()

    if _registered

        return

    endif


    Debug.Trace("[PSF] Adapter attempting self-registration.")


    ;--------------------------------------------------------------------------
    ; FIND SERVICE HUB
    ;--------------------------------------------------------------------------

    if ServiceHub == None

        Debug.Trace("[PSF] Adapter: Searching for PSF ServiceHub.")

        Debug.Trace("[PSF] Adapter: Plugin = " + PSFPluginName)

        PSFServiceHubLocalFormID = 0x48AE
        Debug.Trace("[PSF] Adapter: Local FormID = " + PSFServiceHubLocalFormID)


        Form hubForm = Game.GetFormFromFile( \
            PSFServiceHubLocalFormID, \
            PSFPluginName)


        if hubForm == None

            Debug.Trace("[PSF] Adapter: PSF ServiceHub not found yet.")

            RegisterForSingleUpdate(1.0)

            return

        endif


        ServiceHub = hubForm as PSFServiceHub


        if ServiceHub == None

            Debug.Trace("[PSF] Adapter ERROR: ServiceHub cast failed.")

            RegisterForSingleUpdate(1.0)

            return

        endif


        Debug.Trace("[PSF] Adapter: PSF ServiceHub found.")

    endif


    ;--------------------------------------------------------------------------
    ; WAIT FOR SERVICE HUB
    ;--------------------------------------------------------------------------

    if !ServiceHub.IsInitialized()

        Debug.Trace("[PSF] Adapter: PSF ServiceHub not initialized yet.")

        RegisterForSingleUpdate(1.0)

        return

    endif


    Debug.Trace("[PSF] Adapter: PSF ServiceHub is ready.")


    ;--------------------------------------------------------------------------
    ; GET ADAPTER MANAGER
    ;--------------------------------------------------------------------------

    PSFAdapterManager manager = ServiceHub.GetAdapterManager()


    if manager == None

        Debug.Trace("[PSF] Adapter: Adapter Manager unavailable.")

        RegisterForSingleUpdate(1.0)

        return

    endif


    ;--------------------------------------------------------------------------
    ; WAIT FOR ADAPTER MANAGER
    ;--------------------------------------------------------------------------

    if !manager.IsInitialized()

        Debug.Trace("[PSF] Adapter: Adapter Manager not initialized yet.")

        RegisterForSingleUpdate(1.0)

        return

    endif


    ;--------------------------------------------------------------------------
    ; REGISTER THIS ADAPTER
    ;--------------------------------------------------------------------------

    Debug.Trace("[PSF] Adapter: Self-registering with Adapter Manager.")

    Int slot = manager.RegisterAdapter(Self)


    if slot < 0

        Debug.Trace("[PSF] Adapter: Self-registration failed.")

        RegisterForSingleUpdate(1.0)

        return

    endif


    _registered = True


    Debug.Trace("[PSF] Adapter: Self-registration successful.")

    Debug.Trace("[PSF] Adapter Slot = " + slot)

EndFunction


;==============================================================================
; INITIALIZATION
;
; This function is part of the base adapter contract.
;
; Concrete adapters may override this function with their own initialization
; logic. The Adapter Manager can safely call Initialize() through the base
; PSFAdapter reference.
;==============================================================================

Function Initialize()

    if _initialized

        return

    endif


    Debug.Trace("[PSF] External Adapter base Initialize().")


    _initialized = True


    Debug.Trace("[PSF] External Adapter base initialization complete.")

EndFunction


;==============================================================================
; SERVICE HUB INJECTION
;==============================================================================

Function SetServiceHub(PSFServiceHub akServiceHub)

    if akServiceHub == None

        Debug.Trace("[PSF] Adapter ERROR: Attempted to assign empty ServiceHub.")

        return

    endif


    ServiceHub = akServiceHub


    Debug.Trace("[PSF] Adapter ServiceHub injected = " + ServiceHub)

EndFunction


PSFServiceHub Function GetServiceHub()

    return ServiceHub

EndFunction


;==============================================================================
; STATUS
;==============================================================================

Bool Function IsInitialized()

    return _initialized

EndFunction


Bool Function IsRegistered()

    return _registered

EndFunction


;==============================================================================
; ADAPTER INFORMATION CONTRACT
;==============================================================================

String Function GetAdapterID()

    return ""

EndFunction


String Function GetAdapterName()

    return ""

EndFunction


Int Function GetAdapterVersion()

    return 1

EndFunction


;==============================================================================
; BOOLEAN STATE CONTRACT
;==============================================================================

Int Function GetStateCount()

    return 0

EndFunction


String Function GetStateNamespace(Int aiIndex)

    return ""

EndFunction


String Function GetStateName(Int aiIndex)

    return ""

EndFunction


Bool Function GetStateValue(Int aiIndex)

    return False

EndFunction


;==============================================================================
; VALUE CONTRACT
;==============================================================================

Int Function GetValueCount()

    return 0

EndFunction


String Function GetValueNamespace(Int aiIndex)

    return ""

EndFunction


String Function GetValueName(Int aiIndex)

    return ""

EndFunction


String Function GetValueType(Int aiIndex)

    return ""

EndFunction


Float Function GetNumericValue(Int aiIndex)

    return 0.0

EndFunction


Bool Function GetBoolValue(Int aiIndex)

    return False

EndFunction


String Function GetStringValue(Int aiIndex)

    return ""

EndFunction


;==============================================================================
; MANAGER SUPPORT
;==============================================================================

Function MarkRegistered()

    _registered = True

    Debug.Trace("[PSF] Adapter marked as registered.")

EndFunction


;==============================================================================
; DIAGNOSTICS
;==============================================================================

Function DumpAdapter()

    Debug.Trace("[PSF] ========================================")

    Debug.Trace("[PSF] External Adapter")

    Debug.Trace("[PSF] ID = " + GetAdapterID())

    Debug.Trace("[PSF] Name = " + GetAdapterName())

    Debug.Trace("[PSF] Version = " + GetAdapterVersion())

    Debug.Trace("[PSF] Initialized = " + _initialized)

    Debug.Trace("[PSF] Registered = " + _registered)

    Debug.Trace("[PSF] ========================================")

EndFunction


;==============================================================================
; END
;==============================================================================