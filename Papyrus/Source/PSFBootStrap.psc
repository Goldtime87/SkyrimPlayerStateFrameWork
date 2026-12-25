Scriptname PSFBootStrap extends Quest

;==============================================================================
; Player State Framework (PSF)
;------------------------------------------------------------------------------
; Script:
;     PSFBootStrap.psc
;
; Purpose:
;     Master startup controller for PSF.
;
; Responsibilities:
;     ??? Wait for Service Hub
;     ??? Register core states
;     ??? Initialize framework managers
;     ??? Provide deterministic startup order
;
; Version:
;     2.0.0
;
;==============================================================================

;==============================================================================
; SERVICES
;==============================================================================

PSFServiceHub Property ServiceHub Auto

;==============================================================================
; STATE
;==============================================================================

Bool _initialized = False
Bool _initializationInProgress = False
Bool _coreStatesRegistered = False

;==============================================================================
; LIFECYCLE
;==============================================================================

Event OnInit()
    Debug.Trace("[PSF] Bootstrap starting...")
    RegisterForSingleUpdate(1.0)
EndEvent

Event OnUpdate()
    Initialize()
EndEvent

; Called by OnUpdate; never waits synchronously for another quest.
Function Initialize()
    if _initialized
        EnsureAPIAdapterQuestRunning()
        return
    endif

    if _initializationInProgress
        return
    endif

    _initializationInProgress = True

    if ServiceHub == None
        Debug.Trace("[PSF] Bootstrap waiting for ServiceHub reference.")
        _initializationInProgress = False
        RegisterForSingleUpdate(1.0)
        return
    endif

    ; Ensure ServiceHub quest is running before initialization.

    if !ServiceHub.IsRunning()

        if !ServiceHub.IsStarting()

            Debug.Trace("[PSF STARTUP] Bootstrap starting ServiceHub.")

            Bool hubStarted = ServiceHub.Start()

            Debug.Trace("[PSF STARTUP] ServiceHub Start result = " + hubStarted)

        endif

        if !ServiceHub.IsRunning()

            Debug.Trace("[PSF STARTUP] Waiting for ServiceHub quest.")

            _initializationInProgress = False
            RegisterForSingleUpdate(1.0)
            return

        endif

    endif

    Debug.Trace("[PSF STARTUP] ServiceHub quest running.")

    if !ServiceHub.IsInitialized()
        ServiceHub.Initialize()
    endif

    if !ServiceHub.IsInitialized()
        Debug.Trace("[PSF] Bootstrap waiting for ServiceHub readiness.")
        _initializationInProgress = False
        RegisterForSingleUpdate(1.0)
        return
    endif

    PSFRegistry registry = ServiceHub.GetRegistry()
    if registry == None || !registry.IsReady()
        Debug.Trace("[PSF] Bootstrap waiting for Registry.")
        _initializationInProgress = False
        RegisterForSingleUpdate(1.0)
        return
    endif

    if !_coreStatesRegistered
        RegisterCoreStates(registry)
        _coreStatesRegistered = True
    endif

    PSFProviderManager providers = ServiceHub.GetProviderManager()
    if providers != None
        if !providers.IsInitialized()
            providers.Initialize()
        endif
    endif

    PSFAdapterManager adapters = ServiceHub.GetAdapterManager()
    if adapters != None
        if !adapters.IsInitialized()
            adapters.Initialize()
        endif
    endif

    PSFMCMData mcmData = ServiceHub.GetMCMData()
    if mcmData != None
        if !mcmData.IsInitialized()
            mcmData.Initialize()
        endif
    endif

    if ServiceHub.GetActionManager() != None
        ServiceHub.GetActionManager().Initialize()
    endif

    if ServiceHub.GetActionAssignmentManager() != None
        ServiceHub.GetActionAssignmentManager().Initialize(ServiceHub)
    endif

    PSFRuleManager rules = ServiceHub.GetRuleManager()
    if rules != None
        if !rules.IsInitialized()
            rules.Initialize()
        endif
    endif

    if providers == None || adapters == None || mcmData == None || rules == None
        Debug.Trace("[PSF] Bootstrap waiting for manager references.")
        _initializationInProgress = False
        RegisterForSingleUpdate(1.0)
        return
    endif

    if !providers.IsInitialized() || !adapters.IsInitialized() || !mcmData.IsInitialized() || !rules.IsInitialized()
        Debug.Trace("[PSF] Bootstrap waiting for manager readiness.")
        _initializationInProgress = False
        RegisterForSingleUpdate(1.0)
        return
    endif

    _initialized = True
    _initializationInProgress = False
    Debug.Trace("[PSF] Bootstrap completed. All managers ready.")
    EnsureAPIAdapterQuestRunning()
EndFunction

;==============================================================================
; CORE STATE REGISTRATION
;==============================================================================

Function RegisterCoreStates(PSFRegistry registry)

    if registry == None

        Debug.Trace("[PSF] Bootstrap ERROR: Registry unavailable.")

        return

    endif

    Debug.Trace("[PSF] Registering core states...")

    registry.RegisterState("psf.player.incombat", "In Combat", "PSFCore")
    registry.RegisterState("psf.player.weapondrawn", "Weapon Drawn", "PSFCore")
    registry.RegisterState("psf.player.sleeping", "Sleeping", "PSFCore")
    registry.RegisterState("psf.player.sitting", "Sitting", "PSFCore")

    Debug.Trace("[PSF] Core states registered.")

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
Function ResetKeyInputAdapter()

    if ServiceHub == None
        return
    endif

    PSFAdapterManager manager = ServiceHub.GetAdapterManager()

    if manager == None
        return
    endif

    Int i = 0

    while i < manager.GetAdapterCount()

        PSFAdapter adapter = manager.GetAdapterByIndex(i)

        if adapter != None

            if adapter.GetAdapterID() == "psf.keys"

                PSFKeyInputAdapter keyAdapter = adapter as PSFKeyInputAdapter

                if keyAdapter != None
                    keyAdapter.ResetKeyRuntime()
                endif

                return

            endif

        endif

        i += 1

    endwhile

EndFunction


Function ResetMovementProvider()

    if ServiceHub == None
        return
    endif

    if !ServiceHub.IsInitialized()
        return
    endif

    PSFProviderManager manager = ServiceHub.GetProviderManager()

    if manager == None
        return
    endif

    PSFMovementProvider movement = manager.MovementProvider

    if movement == None
        return
    endif

    if !movement.IsInitialized()
        return
    endif

    movement.StartMonitoring()

    PSFLogging.WriteLog(8, "[PSF MOVEMENT] Runtime monitoring restarted.")

EndFunction



;==============================================================================
; CORE API ADAPTER STARTUP RECOVERY
;==============================================================================

Function EnsureAPIAdapterQuestRunning()

    PSFAPIAdapter apiAdapter = Game.GetFormFromFile(0x940C, "PSF_Framework.esp") as PSFAPIAdapter

    if apiAdapter == None
        Debug.Trace("[API STARTUP] ERROR: API Adapter quest unavailable.")
        return
    endif

    if apiAdapter.IsRunning()
        Debug.Trace("[API STARTUP] API Adapter quest already running.")
        apiAdapter.EnsurePollingStartup()
        return
    endif

    if !apiAdapter.IsStarting()

        Debug.Trace("[API STARTUP] Starting stopped API Adapter quest.")

        Bool started = apiAdapter.Start()

        Debug.Trace("[API STARTUP] Start result = " + started)

    endif

    if !apiAdapter.IsRunning()
        RegisterForSingleUpdate(5.0)
        Debug.Trace("[API STARTUP] Waiting for API Adapter quest.")
    else
        Debug.Trace("[API STARTUP] API Adapter quest running.")
        apiAdapter.EnsurePollingStartup()
    endif

EndFunction
