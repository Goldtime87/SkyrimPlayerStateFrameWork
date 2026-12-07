Scriptname PSFProviderBase extends Quest

;==============================================================================
; Player State Framework (PSF)
;------------------------------------------------------------------------------
; Script:
;     PSFProviderBase.psc
;
; Purpose:
;     Base class for all PSF providers.
;
; Responsibilities:
;     • Receive PSF services
;     • Validate required services
;     • Provide shared references
;     • Manage provider lifecycle
;
;==============================================================================


;==============================================================================
; PRIVATE MEMBERS
;==============================================================================

Bool _initialized = False
Bool _ready = False

PSFServiceHub _serviceHub

PSFRegistry _registry
PSFStateStore _stateStore
PSFEventBus _eventBus

Actor _player


;==============================================================================
; INITIALIZATION
;==============================================================================

Function Initialize(PSFServiceHub akServiceHub)

    if _initialized

        return

    endif


    _serviceHub = akServiceHub


    if _serviceHub == None

        Debug.Trace("[PSF] ERROR: Provider received no Service Hub.")

        return

    endif


    ;----------------------------------------------------------------------
    ; Resolve PSF services
    ;----------------------------------------------------------------------

    _registry = _serviceHub.GetRegistry()
    _stateStore = _serviceHub.GetStateStore()
    _eventBus = _serviceHub.GetEventBus()


    ;----------------------------------------------------------------------
    ; Validate required services
    ;----------------------------------------------------------------------

    if _registry == None

        Debug.Trace("[PSF] Provider waiting: Registry unavailable.")

        return

    endif


    if _stateStore == None

        Debug.Trace("[PSF] Provider waiting: StateStore unavailable.")

        return

    endif


    if _eventBus == None

        Debug.Trace("[PSF] Provider waiting: EventBus unavailable.")

        return

    endif


    ;----------------------------------------------------------------------
    ; Resolve player
    ;----------------------------------------------------------------------

    _player = Game.GetPlayer()


    if _player == None

        Debug.Trace("[PSF] Provider waiting: Player unavailable.")

        return

    endif


    ;----------------------------------------------------------------------
    ; Provider is now genuinely initialized
    ;----------------------------------------------------------------------

    _initialized = True


    Debug.Trace("[PSF] Provider base initialized.")

EndFunction


;==============================================================================
; STATUS
;==============================================================================

Bool Function IsInitialized()

    return _initialized

EndFunction


Bool Function IsReady()

    return _ready

EndFunction


Function SetReady()

    _ready = True

EndFunction


;==============================================================================
; SERVICES
;==============================================================================

PSFRegistry Function GetRegistry()

    return _registry

EndFunction


PSFStateStore Function GetStateStore()

    return _stateStore

EndFunction


PSFEventBus Function GetEventBus()

    return _eventBus

EndFunction


Actor Function GetPlayer()

    return _player

EndFunction


;==============================================================================
; PROVIDER INFORMATION
;==============================================================================

String Function GetProviderName()

    return "Provider"

EndFunction


;==============================================================================
; DEBUG
;==============================================================================

Function DumpProvider()

    Debug.Trace("[PSF] Provider Base")
    Debug.Trace("[PSF] Initialized: " + _initialized)
    Debug.Trace("[PSF] Ready: " + _ready)

EndFunction


;==============================================================================
; END OF FILE
;==============================================================================