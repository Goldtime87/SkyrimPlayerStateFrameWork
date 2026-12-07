Scriptname PSFServiceHub extends Quest

;==============================================================================
; Player State Framework (PSF)
;
; Service Hub
;
; Responsibilities:
;     - Hold references to PSF core services
;     - Validate required services
;     - Initialize services in dependency order
;     - Provide centralized access to core services
;
; IMPORTANT:
;
;     PSFServiceHub has NO dependency on PSFRuleEditor.
;
;     The Rule Editor belongs to the MCM layer.
;
;==============================================================================


;==============================================================================
; PRIVATE STATE
;==============================================================================

Bool _initialized = False
Bool _initializationInProgress = False


;==============================================================================
; CORE SERVICES
;==============================================================================

PSFRegistry Property Registry Auto

PSFProviderManager Property ProviderManager Auto

PSFStateStore Property StateStore Auto

PSFEventBus Property EventBus Auto

PSFSettings Property Settings Auto

PSFMCMData Property MCMData Auto

PSFAPIExecutionManager Property APIExecutionManager Auto

PSFAPIDefinitionManager Property APIDefinitionManager Auto
;==============================================================================
; ACTION SERVICES
;==============================================================================

PSFActionManager Property ActionManager Auto

PSFActionAssignmentManager Property ActionAssignmentManager Auto


;==============================================================================
; RULE SERVICES
;==============================================================================

PSFRuleManager Property RuleManager Auto


;==============================================================================
; OTHER SERVICES
;==============================================================================

PSFHUD Property HUD Auto

PSFAdapterManager Property AdapterManager Auto

PSFAPIManager Property APIManager Auto

PSFAPIConfigurationManager Property APIConfigurationManager Auto

PSFAPIActionConfigurationManager Property APIActionConfigurationManager Auto

;==============================================================================
; LIFECYCLE
;==============================================================================

Event OnInit()

    Debug.Trace("[PSF] Service Hub starting...")

    ; Bootstrap coordinates initialization after all quests have started.

EndEvent


;==============================================================================
; INITIALIZATION
;==============================================================================

Function Initialize()

    Debug.Trace("[PSF] Service Hub Initialize()")

    if _initializationInProgress
        Debug.Trace("[PSF] Service Hub initialization already in progress.")
        return
    endif


    if _initialized

        Debug.Trace("[PSF] Service Hub already initialized.")

        return

    endif


    _initializationInProgress = True

    ;--------------------------------------------------------------------------
    ; API EXECUTION MANAGER
    ;
    ; Validate before calling any function on the property.
    ;--------------------------------------------------------------------------

    if APIExecutionManager == None

        Debug.Trace("[PSF] ERROR: API Execution Manager service missing.")

        _initializationInProgress = False
        return

    endif


    Debug.Trace("[PSF] Initializing API Execution Manager.")

    APIExecutionManager.Initialize()


    if !APIExecutionManager.IsInitialized()

        Debug.Trace("[PSF] ERROR: API Execution Manager failed initialization.")

        _initialized = False

        _initializationInProgress = False
        return

    endif


    Debug.Trace("[PSF] API Execution Manager initialized.")

    Debug.Trace("[PSF] Running API Execution Manager player test.")

    Int testSpellCount = APIExecutionManager.TestPlayerGetSpellCount()

    Debug.Trace("[PSF] API player test result = " + testSpellCount)

if APIDefinitionManager != None
    APIDefinitionManager.DumpDefinitions()
endif
    ;--------------------------------------------------------------------------
    ; CORE SERVICE VALIDATION
    ;--------------------------------------------------------------------------

    if Registry == None

        Debug.Trace("[PSF] ERROR: Registry service missing.")

        _initializationInProgress = False
        return

    endif


    if ProviderManager == None

        Debug.Trace("[PSF] ERROR: Provider Manager service missing.")

        _initializationInProgress = False
        return

    endif


    if StateStore == None

        Debug.Trace("[PSF] ERROR: State Store service missing.")

        _initializationInProgress = False
        return

    endif


    if EventBus == None

        Debug.Trace("[PSF] ERROR: Event Bus service missing.")

        _initializationInProgress = False
        return

    endif


    if Settings == None

        Debug.Trace("[PSF] ERROR: Settings service missing.")

        _initializationInProgress = False
        return

    endif


    if MCMData == None

        Debug.Trace("[PSF] ERROR: MCM Data service missing.")

        _initializationInProgress = False
        return

    endif


    if ActionManager == None

        Debug.Trace("[PSF] ERROR: Action Manager service missing.")

        _initializationInProgress = False
        return

    endif


    if ActionAssignmentManager == None

        Debug.Trace("[PSF] ERROR: Action Assignment Manager service missing.")

        _initializationInProgress = False
        return

    endif


    if RuleManager == None

        Debug.Trace("[PSF] ERROR: Rule Manager service missing.")

        _initializationInProgress = False
        return

    endif


    if AdapterManager == None

        Debug.Trace("[PSF] ERROR: Adapter Manager service missing.")

        _initializationInProgress = False
        return

    endif


    if APIManager == None

        Debug.Trace("[PSF] ERROR: API Manager service missing.")

        _initializationInProgress = False
        return

    endif


    Debug.Trace("[PSF] Service Hub core validation successful.")


    ;--------------------------------------------------------------------------
    ; API MANAGER
    ;
    ; Service Hub owns API Manager lifecycle.
    ;
    ; APIManager is the read-only interface to the generated API catalogue.
    ;--------------------------------------------------------------------------

    Debug.Trace("[PSF] Initializing API Manager.")


    if !APIManager.Initialize()

        Debug.Trace("[PSF] ERROR: API Manager failed initialization.")

        _initialized = False

        _initializationInProgress = False
        return

    endif


    if !APIManager.IsReady()

        Debug.Trace("[PSF] ERROR: API Manager is not ready after initialization.")

        _initialized = False

        _initializationInProgress = False
        return

    endif


    Debug.Trace("[PSF] API Manager initialized and ready.")

    ;--------------------------------------------------------------------------
    ; API CONFIGURATION MANAGER
    ;--------------------------------------------------------------------------

    if APIConfigurationManager == None

        Debug.Trace("[PSF] ERROR: API Configuration Manager service missing.")

        _initialized = False

        _initializationInProgress = False
        return

    endif


    Debug.Trace("[PSF] Initializing API Configuration Manager.")


    if !APIConfigurationManager.Initialize()

        Debug.Trace("[PSF] ERROR: API Configuration Manager failed initialization.")

        _initialized = False

        _initializationInProgress = False
        return

    endif


    if !APIConfigurationManager.LoadConfiguration()

        Debug.Trace("[PSF] ERROR: API Configuration Manager failed to load configuration.")

        _initialized = False

        _initializationInProgress = False
        return

    endif


    Debug.Trace("[PSF] API Configuration Manager initialized and configuration loaded.")

    ;--------------------------------------------------------------------------
    ; API ACTION CONFIGURATION MANAGER
    ;--------------------------------------------------------------------------

    if !InitializeAPIActionConfigurationManager()
        Debug.Trace("[PSF] WARNING: API Action configuration unavailable.")
    endif
    ;--------------------------------------------------------------------------
    ; ACTION MANAGER
    ;--------------------------------------------------------------------------

    Debug.Trace("[PSF] Initializing Action Manager.")

    ActionManager.Initialize()


    if !ActionManager.IsInitialized()

        Debug.Trace("[PSF] ERROR: Action Manager failed initialization.")

        _initialized = False

        _initializationInProgress = False
        return

    endif


    Debug.Trace("[PSF] Action Manager initialized.")


    ;--------------------------------------------------------------------------
    ; ACTION ASSIGNMENT MANAGER
    ;--------------------------------------------------------------------------

    Debug.Trace("[PSF] Initializing Action Assignment Manager.")

    ActionAssignmentManager.Initialize(Self)


    if !ActionAssignmentManager.IsInitialized()

        Debug.Trace("[PSF] ERROR: Action Assignment Manager failed initialization.")

        _initialized = False

        _initializationInProgress = False
        return

    endif


    Debug.Trace("[PSF] Action Assignment Manager initialized.")


    ;--------------------------------------------------------------------------
    ; RULE MANAGER
    ;
    ; RuleManager performs dependency-aware initialization.
    ;--------------------------------------------------------------------------

    Debug.Trace("[PSF] Rule Manager initialization delegated to Bootstrap.")

    ;--------------------------------------------------------------------------
    ; ADAPTER MANAGER
    ;
    ; AdapterManager retains its existing lifecycle.
    ;--------------------------------------------------------------------------

    Debug.Trace("[PSF] Adapter Manager reference validated.")


    ;--------------------------------------------------------------------------
    ; FINAL STATUS
    ;
    ; Service Hub only becomes initialized after its own startup sequence
    ; has completed.
    ;--------------------------------------------------------------------------

    _initialized = True
    _initializationInProgress = False

    Debug.Trace("[PSF] Service Hub initialized successfully.")

    Debug.Trace("[PSF] Service Hub is now READY.")


EndFunction


;==============================================================================
; SERVICE ACCESS
;==============================================================================

PSFRegistry Function GetRegistry()

    return Registry

EndFunction


PSFProviderManager Function GetProviderManager()

    return ProviderManager

EndFunction


PSFStateStore Function GetStateStore()

    return StateStore

EndFunction


PSFEventBus Function GetEventBus()

    return EventBus

EndFunction


PSFSettings Function GetSettings()

    return Settings

EndFunction


PSFMCMData Function GetMCMData()

    return MCMData

EndFunction


PSFActionManager Function GetActionManager()

    return ActionManager

EndFunction


PSFActionAssignmentManager Function GetActionAssignmentManager()

    return ActionAssignmentManager

EndFunction


PSFRuleManager Function GetRuleManager()

    return RuleManager

EndFunction


PSFHUD Function GetHUD()

    return HUD

EndFunction


PSFAdapterManager Function GetAdapterManager()

    return AdapterManager

EndFunction


PSFAPIManager Function GetAPIManager()

    return APIManager

EndFunction

PSFAPIConfigurationManager Function GetAPIConfigurationManager()

    return APIConfigurationManager

EndFunction

PSFAPIExecutionManager Function GetAPIExecutionManager()

    return APIExecutionManager

EndFunction

PSFAPIDefinitionManager Function GetAPIDefinitionManager()

    return APIDefinitionManager

EndFunction
;==============================================================================
; NUMERIC STATE ACCESS
;==============================================================================

Float Function GetNumericState(String asNamespace)

    if StateStore == None

        return 0.0

    endif

    return StateStore.GetNumericState(asNamespace)

EndFunction


Float Function GetPreviousNumericState(String asNamespace)

    if StateStore == None

        return 0.0

    endif

    return StateStore.GetPreviousNumericState(asNamespace)

EndFunction


Bool Function HasNumericState(String asNamespace)

    if StateStore == None

        return False

    endif

    return StateStore.HasNumericState(asNamespace)

EndFunction


Int Function GetNumericStateCount()

    if StateStore == None

        return 0

    endif

    return StateStore.GetNumericStateCount()

EndFunction


;==============================================================================
; STATUS
;==============================================================================

Bool Function IsInitialized()

    return _initialized

EndFunction


;==============================================================================
; END
;==============================================================================

;==============================================================================
; API ACTION CONFIGURATION SERVICE
;==============================================================================

Bool Function InitializeAPIActionConfigurationManager()

    if APIActionConfigurationManager == None

        Debug.Trace("[PSF] WARNING: API Action Configuration Manager missing.")

        return False

    endif

    if APIActionConfigurationManager.IsConfigurationReady()
        return True
    endif

    if !APIActionConfigurationManager.Initialize()

        Debug.Trace("[PSF] ERROR: API Action Configuration Manager initialization failed.")

        return False

    endif

    String configPath = APIActionConfigurationManager.GetConfigurationPath()

    if JContainers.fileExistsAtPath(configPath)

        if !APIActionConfigurationManager.LoadConfiguration()

            Debug.Trace("[PSF] ERROR: API Action configuration load failed.")

            return False

        endif

    else

        if !APIActionConfigurationManager.CreateInitialConfiguration()

            Debug.Trace("[PSF] ERROR: API Action configuration creation failed.")

            return False

        endif

    endif

    Debug.Trace("[PSF] API Action Configuration Manager ready.")

    return APIActionConfigurationManager.IsConfigurationReady()

EndFunction


PSFAPIActionConfigurationManager Function GetAPIActionConfigurationManager()

    return APIActionConfigurationManager

EndFunction
