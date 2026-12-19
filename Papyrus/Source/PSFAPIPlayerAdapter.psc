Scriptname PSFAPIPlayerAdapter extends PSFAdapter

;==============================================================================
; Player State Framework (PSF)
;
; Player API Adapter
;
; PURPOSE:
;
;   Expose selected native Papyrus API values to PSF through the normal
;   PSFAdapter interface.
;
; CURRENT API:
;
;   Target:
;       Player
;
;   Object:
;       Actor
;
;   Function:
;       GetActorValue("Health")
;
; PSF NAMESPACE:
;
;   api.player.actor.health
;
; IMPORTANT:
;
;   This adapter deliberately uses a fixed API call for the first test.
;
;   We are NOT attempting arbitrary dynamic Papyrus function invocation yet.
;
;   Once this bridge is proven, additional fixed API entries can be added
;   behind the MCM/API Catalogue.
;
;==============================================================================


;==============================================================================
; SETTINGS
;==============================================================================

Float Property UpdateInterval = 1.0 Auto


;==============================================================================
; API CONFIGURATION
;==============================================================================

String Property _stateNamespace = "api.player.actor.health" AutoReadOnly

String Property _valueName = "Health" AutoReadOnly

String Property _valueType = "Float" AutoReadOnly

String Property _actorValueName = "Health" AutoReadOnly


;==============================================================================
; RUNTIME STATE
;==============================================================================

Float _health = 0.0


;==============================================================================
; LIFECYCLE
;==============================================================================

Event OnInit()

    Debug.Trace("[PSF] Player API Adapter starting.")

    ;--------------------------------------------------------------------------
    ; Use the inherited generic PSFAdapter registration system.
    ;--------------------------------------------------------------------------

    RegisterSelf()

EndEvent


;==============================================================================
; UPDATE LOOP
;==============================================================================

Event OnUpdate()

    ;--------------------------------------------------------------------------
    ; Registration may not be available immediately.
    ;--------------------------------------------------------------------------

    if !IsRegistered()

        Debug.Trace("[PSF] Player API Adapter: Not registered yet. Retrying.")

        RegisterSelf()

        RegisterForSingleUpdate(1.0)

        return

    endif


    ;--------------------------------------------------------------------------
    ; Adapter is registered.
    ; Read the API value.
    ;--------------------------------------------------------------------------

    UpdateValue()


    ;--------------------------------------------------------------------------
    ; Schedule next update.
    ;--------------------------------------------------------------------------

    RegisterForSingleUpdate(UpdateInterval)

EndEvent


;==============================================================================
; INITIALIZATION
;==============================================================================

Function Initialize()

    ;--------------------------------------------------------------------------
    ; Prevent duplicate initialization.
    ;--------------------------------------------------------------------------

    if IsInitialized()

        return

    endif


    Debug.Trace("[PSF] Player API Adapter Initialize().")


    ;--------------------------------------------------------------------------
    ; Confirm ServiceHub.
    ;--------------------------------------------------------------------------

    if ServiceHub == None

        Debug.Trace("[PSF] Player API Adapter: ServiceHub unavailable.")

        return

    endif


    ;--------------------------------------------------------------------------
    ; Confirm ServiceHub is ready.
    ;--------------------------------------------------------------------------

    if !ServiceHub.IsInitialized()

        Debug.Trace("[PSF] Player API Adapter: ServiceHub not initialized.")

        return

    endif


    Debug.Trace("[PSF] Player API Adapter: ServiceHub found.")

    Debug.Trace("[PSF] Player API Adapter ServiceHub = " + ServiceHub)


    ;--------------------------------------------------------------------------
    ; Initialise the inherited PSFAdapter state.
    ;--------------------------------------------------------------------------

    parent.Initialize()


    ;--------------------------------------------------------------------------
    ; Read initial value.
    ;--------------------------------------------------------------------------

    UpdateValue()


    ;--------------------------------------------------------------------------
    ; Start update loop.
    ;--------------------------------------------------------------------------

    RegisterForSingleUpdate(UpdateInterval)


    Debug.Trace("[PSF] Player API Adapter initialized.")

EndFunction


;==============================================================================
; API VALUE UPDATE
;==============================================================================

Function UpdateValue()

    ;--------------------------------------------------------------------------
    ; Adapter must be registered before publishing values.
    ;--------------------------------------------------------------------------

    if !IsRegistered()

        return

    endif


    ;--------------------------------------------------------------------------
    ; Get player.
    ;--------------------------------------------------------------------------

    Actor player = Game.GetPlayer()


    if player == None

        Debug.Trace("[PSF] Player API Adapter: Player unavailable.")

        return

    endif


    ;--------------------------------------------------------------------------
    ; READ PLAYER HEALTH
    ;
    ; Native Papyrus API:
    ;
    ;     Actor.GetActorValue("Health")
    ;
    ; This is the actual bridge between the Skyrim API and PSF.
    ;--------------------------------------------------------------------------

    _health = player.GetActorValue(_actorValueName)


    Debug.Trace("[PSF] Player API Adapter Health = " + _health)
    Debug.Trace("[PSF] Player API Adapter Health Percentage = " + player.GetActorValuePercentage("Health"))


    ;--------------------------------------------------------------------------
    ; Get PSF StateStore.
    ;--------------------------------------------------------------------------

    PSFStateStore store = ServiceHub.GetStateStore()


    if store == None

        Debug.Trace("[PSF] Player API Adapter: StateStore unavailable.")

        return

    endif


    ;--------------------------------------------------------------------------
    ; Publish numeric state.
    ;--------------------------------------------------------------------------

    store.SetNumericState(_stateNamespace, _health)

EndFunction


;==============================================================================
; ADAPTER INFORMATION
;==============================================================================

String Function GetAdapterID()

    return "psf.api.player"

EndFunction


String Function GetAdapterName()

    return "Player API Adapter"

EndFunction


Int Function GetAdapterVersion()

    return 1

EndFunction


;==============================================================================
; BOOLEAN STATE CONTRACT
;
; This adapter currently exposes no boolean states.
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
; NUMERIC VALUE CONTRACT
;==============================================================================

Int Function GetValueCount()

    return 1

EndFunction


String Function GetValueNamespace(Int aiIndex)

    if aiIndex == 0

        return _stateNamespace

    endif


    return ""

EndFunction


String Function GetValueName(Int aiIndex)

    if aiIndex == 0

        return _valueName

    endif


    return ""

EndFunction


String Function GetValueType(Int aiIndex)

    if aiIndex == 0

        return _valueType

    endif


    return ""

EndFunction


Float Function GetNumericValue(Int aiIndex)

    if aiIndex == 0

        return _health

    endif


    return 0.0

EndFunction


Bool Function GetBoolValue(Int aiIndex)

    return False

EndFunction


String Function GetStringValue(Int aiIndex)

    if aiIndex == 0

        return _health as String

    endif


    return ""

EndFunction


;==============================================================================
; DIAGNOSTICS
;==============================================================================

Function DumpPlayerAPIAdapter()

    Debug.Trace("[PSF] ========================================")

    Debug.Trace("[PSF] Player API Adapter")

    Debug.Trace("[PSF] Adapter ID = " + GetAdapterID())

    Debug.Trace("[PSF] Adapter Name = " + GetAdapterName())

    Debug.Trace("[PSF] Adapter Version = " + GetAdapterVersion())

    Debug.Trace("[PSF] Initialized = " + IsInitialized())

    Debug.Trace("[PSF] Registered = " + IsRegistered())

    Debug.Trace("[PSF] API Target = Player")

    Debug.Trace("[PSF] API Object = Actor")

    Debug.Trace("[PSF] API Function = GetActorValue")

    Debug.Trace("[PSF] API Value = " + _actorValueName)

    Debug.Trace("[PSF] State Namespace = " + _stateNamespace)

    Debug.Trace("[PSF] Current Health = " + _health)

    Debug.Trace("[PSF] ========================================")

EndFunction


;==============================================================================
; END
;==============================================================================

