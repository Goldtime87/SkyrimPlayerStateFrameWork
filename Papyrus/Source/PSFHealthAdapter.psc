
Scriptname PSFHealthAdapter extends PSFAdapter

;==============================================================================
; PLAYER HEALTH ADAPTER
;
; Publishes the player's current Health Actor Value to PSF StateStore.
;
; Canonical PSF namespace:
;     skyrim.player.health
;
; IMPORTANT:
;     GetValueNamespace() returns the COMPLETE canonical PSF namespace.
;     PSFAdapterManager must not append GetValueName().
;==============================================================================


String Property AdapterID = "psf.health" AutoReadOnly
String Property AdapterName = "Player Health Adapter" AutoReadOnly
Int Property AdapterVersion = 1 AutoReadOnly

Float Property UpdateInterval = 1.0 Auto

Float _value0


;==============================================================================
; LIFECYCLE
;==============================================================================

Event OnInit()

    Debug.Trace("[PSF] Player Health Adapter initialized.")

    RegisterForSingleUpdate(1.0)

EndEvent


Event OnUpdate()

    ;----------------------------------------------------------------------
    ; Registration
    ;----------------------------------------------------------------------

    if !IsRegistered()

        RegisterSelf()

        if !IsRegistered()

            RegisterForSingleUpdate(UpdateInterval)

            return

        endif

    endif


    ;----------------------------------------------------------------------
    ; Update live Health value
    ;----------------------------------------------------------------------

    UpdateValues()


    ;----------------------------------------------------------------------
    ; Schedule next update
    ;----------------------------------------------------------------------

    RegisterForSingleUpdate(UpdateInterval)

EndEvent


;==============================================================================
; VALUE UPDATE
;==============================================================================

Function UpdateValues()

    Actor PlayerRef = Game.GetPlayer()

    if PlayerRef == None

        _value0 = 0.0

        return

    endif

    _value0 = PlayerRef.GetActorValue("Health")

    ;----------------------------------------------------------------------
    ; Publish current Health value to PSF StateStore
    ;
    ; Canonical namespace:
    ;     skyrim.player.health
    ;----------------------------------------------------------------------

    PSFServiceHub hub = GetServiceHub()

    if hub == None

        Debug.Trace("[PSF][HealthAdapter] ERROR: ServiceHub is NONE.")

        return

    endif

    PSFStateStore stateStore = hub.GetStateStore()

    if stateStore == None

        Debug.Trace("[PSF][HealthAdapter] ERROR: StateStore is NONE.")

        return

    endif

    stateStore.SetNumericState("skyrim.player.health", _value0)

EndFunction


;==============================================================================
; ADAPTER INFORMATION
;==============================================================================

String Function GetAdapterID()

    return AdapterID

EndFunction


String Function GetAdapterName()

    return AdapterName

EndFunction


Int Function GetAdapterVersion()

    return AdapterVersion

EndFunction


;==============================================================================
; BOOLEAN STATES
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
; NUMERIC VALUES
;==============================================================================

Int Function GetValueCount()

    return 1

EndFunction


String Function GetValueNamespace(Int aiIndex)

    if aiIndex == 0

        ;------------------------------------------------------------------
        ; COMPLETE canonical PSF namespace.
        ; Do not return only "skyrim.player".
        ;------------------------------------------------------------------

        return "skyrim.player.health"

    endif

    return ""

EndFunction


String Function GetValueName(Int aiIndex)

    if aiIndex == 0

        return "Health"

    endif

    return ""

EndFunction


String Function GetValueType(Int aiIndex)

    if aiIndex == 0

        return "Float"

    endif

    return ""

EndFunction


Float Function GetNumericValue(Int aiIndex)

    if aiIndex == 0

        return _value0

    endif

    return 0.0

EndFunction


Bool Function GetBoolValue(Int aiIndex)

    return False

EndFunction


String Function GetStringValue(Int aiIndex)

    return ""

EndFunction

