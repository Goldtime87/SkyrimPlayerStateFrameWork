Scriptname PSFCore extends Quest

;==============================================================================
; Player State Framework (PSF)
;------------------------------------------------------------------------------
; Core Bootstrap
;
; Responsibilities:
;     - Start the PSF framework
;     - Wait for the Service Hub
;     - Wait for Registry and Providers
;     - Verify registered states
;     - Initialize framework
;     - Register default state/action assignments
;
; Core remains generic.
; State-specific information is resolved through the Registry.
;
;==============================================================================


;==============================================================================
; STATE
;==============================================================================

Bool _initialized = False

Bool _startupAttempted = False


;==============================================================================
; SERVICES
;==============================================================================

PSFRegistry _registry

PSFProviderManager _providerManager


;==============================================================================
; SERVICE HUB
;==============================================================================

PSFServiceHub Property ServiceHub Auto


;==============================================================================
; STARTUP
;==============================================================================

Event OnInit()

    Debug.Trace("[PSF] Core starting...")


    ;----------------------------------------------------------------------
    ; Give the other framework quests time to initialize first.
    ;----------------------------------------------------------------------

    RegisterForSingleUpdate(1.0)

EndEvent


Event OnUpdate()

    if _initialized

        return

    endif


    Debug.Trace("[PSF] Retrying Core startup.")


    _startupAttempted = False


    InitializeCore()

EndEvent


;==============================================================================
; CORE INITIALIZATION
;==============================================================================

Function InitializeCore()

    if _startupAttempted

        return

    endif


    _startupAttempted = True


    ;----------------------------------------------------------------------
    ; SERVICE HUB
    ;----------------------------------------------------------------------

    if ServiceHub == None

        Debug.Trace("[PSF] ERROR: Service Hub missing.")

        _startupAttempted = False

        RegisterForSingleUpdate(1.0)

        return

    endif


    Debug.Trace("[PSF] Core ServiceHub = " + ServiceHub)

    Debug.Trace( \
        "[PSF] Core ServiceHub initialized = " + \
        ServiceHub.IsInitialized())

    Debug.Trace( \
        "[PSF] Core StateStore = " + \
        ServiceHub.GetStateStore())

    Debug.Trace( \
        "[PSF] Core Registry = " + \
        ServiceHub.GetRegistry())

    Debug.Trace( \
        "[PSF] Core EventBus = " + \
        ServiceHub.GetEventBus())


    ;----------------------------------------------------------------------
    ; ENSURE SERVICE HUB IS INITIALIZED
    ;----------------------------------------------------------------------

    if !ServiceHub.IsInitialized()

        Debug.Trace("[PSF] Core waiting for Bootstrap/ServiceHub initialization.")

    endif


    if !ServiceHub.IsInitialized()

        Debug.Trace( \
            "[PSF] Service Hub initialization not yet complete.")

        _startupAttempted = False

        RegisterForSingleUpdate(1.0)

        return

    endif


    Debug.Trace("[PSF] Service Hub is initialized.")


    ;----------------------------------------------------------------------
    ; REGISTRY
    ;----------------------------------------------------------------------

    _registry = ServiceHub.GetRegistry()


    if _registry == None

        Debug.Trace("[PSF] Waiting for Registry...")

        _startupAttempted = False

        RegisterForSingleUpdate(1.0)

        return

    endif


    if !_registry.IsReady()

        Debug.Trace("[PSF] Waiting for Registry to become ready...")

        _startupAttempted = False

        RegisterForSingleUpdate(1.0)

        return

    endif


    Debug.Trace("[PSF] Registry is ready.")


    ;----------------------------------------------------------------------
    ; PROVIDER MANAGER
    ;----------------------------------------------------------------------

    _providerManager = ServiceHub.GetProviderManager()


    if _providerManager == None

        Debug.Trace("[PSF] Waiting for Provider Manager...")

        _startupAttempted = False

        RegisterForSingleUpdate(1.0)

        return

    endif


    if !_providerManager.AreProvidersReady()

        Debug.Trace("[PSF] Waiting for Providers...")

        _startupAttempted = False

        RegisterForSingleUpdate(1.0)

        return

    endif


    Debug.Trace("[PSF] Providers are ready.")


    ;----------------------------------------------------------------------
    ; VERIFY STATES ACTUALLY EXIST
    ;----------------------------------------------------------------------

    Int stateCount = _registry.GetStateCount()


    Debug.Trace( \
        "[PSF] Registry State Count = " + \
        stateCount)


    if stateCount == 0

        Debug.Trace( \
            "[PSF] Providers ready but no states registered yet.")

        _startupAttempted = False

        RegisterForSingleUpdate(0.5)

        return

    endif


    ;----------------------------------------------------------------------
    ; FRAMEWORK
    ;----------------------------------------------------------------------

    InitializeFramework()

EndFunction


;==============================================================================
; FRAMEWORK INITIALIZATION
;==============================================================================

Function InitializeFramework()

    Debug.Trace("[PSF] Initializing framework.")


    ;----------------------------------------------------------------------
    ; Validate framework
    ;----------------------------------------------------------------------

    ValidateFramework()


    ;----------------------------------------------------------------------
    ; Register default assignments
    ;----------------------------------------------------------------------

    RegisterDefaultAssignments()


    ;----------------------------------------------------------------------
    ; Framework is now initialized
    ;----------------------------------------------------------------------

    _initialized = True


    Debug.Trace("[PSF] Framework initialized.")

EndFunction


;==============================================================================
; VALIDATION
;==============================================================================

Function ValidateFramework()

    Debug.Trace("[PSF] Validating framework...")


    if _registry == None

        Debug.Trace( \
            "[PSF] ERROR: Registry unavailable during validation.")

        return

    endif


    Int stateCount = _registry.GetStateCount()


    Debug.Trace( \
        "[PSF] Registered States: " + \
        stateCount)


    Debug.Trace("[PSF] Validation complete.")

EndFunction


;==============================================================================
; DEFAULT ASSIGNMENTS
;
; Default PSF assignment:
;
;     Movement
;         |
;         +--> psf.player.running
;                    |
;                    +--> TRUE
;                           |
;                           +--> psf.action.notification
;
;==============================================================================

Function RegisterDefaultAssignments()

    Debug.Trace("[PSF] RegisterDefaultAssignments()")


    ;----------------------------------------------------------------------
    ; Get Assignment Manager
    ;----------------------------------------------------------------------

    PSFActionAssignmentManager assignments = \
        ServiceHub.GetActionAssignmentManager()


    ;----------------------------------------------------------------------
    ; Get Action Manager
    ;----------------------------------------------------------------------

    PSFActionManager actions = \
        ServiceHub.GetActionManager()


    ;----------------------------------------------------------------------
    ; Validate Assignment Manager
    ;----------------------------------------------------------------------

    if assignments == None

        Debug.Trace( \
            "[PSF] ERROR: Assignment Manager unavailable.")

        return

    endif


    ;----------------------------------------------------------------------
    ; Validate Action Manager
    ;----------------------------------------------------------------------

    if actions == None

        Debug.Trace( \
            "[PSF] ERROR: Action Manager unavailable.")

        return

    endif


    ;----------------------------------------------------------------------
    ; Resolve Running State
    ;----------------------------------------------------------------------

    Debug.Trace( \
        "[PSF] Resolving state: psf.player.running")


    Int runningStateID = \
        _registry.GetStateID( \
            "psf.player.running")


    Debug.Trace( \
        "[PSF] Resolved Running State ID = " + \
        runningStateID)


    ;----------------------------------------------------------------------
    ; IMPORTANT
    ;
    ; Registry IDs begin at 1.
    ;
    ; ID 0 is therefore invalid.
    ;----------------------------------------------------------------------

    if runningStateID <= 0

        Debug.Trace( \
            "[PSF] ERROR: Running state was not registered.")

        Debug.Trace( \
            "[PSF] Default assignment cannot be registered.")

        return

    endif


    ;----------------------------------------------------------------------
    ; Resolve Notification Action
    ;----------------------------------------------------------------------

    Debug.Trace( \
        "[PSF] Resolving action: psf.action.notification")


    Int notificationActionID = \
        actions.GetActionIDByName( \
            "psf.action.notification")


    Debug.Trace( \
        "[PSF] Resolved Notification Action ID = " + \
        notificationActionID)


    ;----------------------------------------------------------------------
    ; Validate Action ID
    ;----------------------------------------------------------------------

    if notificationActionID <= 0

        Debug.Trace( \
            "[PSF] ERROR: Notification Action not found.")

        Debug.Trace( \
            "[PSF] Default assignment cannot be registered.")

        return

    endif


    ;----------------------------------------------------------------------
    ; Register Assignment
    ;----------------------------------------------------------------------

    Debug.Trace("[PSF] Registering default assignment...")


    Bool registered = \
        assignments.RegisterAssignment( \
            "Movement", \
            runningStateID, \
            True, \
            notificationActionID)


    ;----------------------------------------------------------------------
    ; Assignment Result
    ;----------------------------------------------------------------------

    if registered

        Debug.Trace( \
            "[PSF] Default Assignment Registered.")

        Debug.Trace( \
            "[PSF] Assignment Provider: Movement")

        Debug.Trace( \
            "[PSF] Assignment State Namespace: psf.player.running")

        Debug.Trace( \
            "[PSF] Assignment State ID: " + \
            runningStateID)

        Debug.Trace( \
            "[PSF] Assignment Required Value: TRUE")

        Debug.Trace( \
            "[PSF] Assignment Action ID: " + \
            notificationActionID)

        Debug.Trace( \
            "[PSF] Default Movement -> Running -> Notification assignment ready.")

    else

        Debug.Trace( \
            "[PSF] ERROR: Default Assignment Registration Failed.")

    endif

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