Scriptname PSFRuleBase extends Quest

;==============================================================================
; Player State Framework (PSF)
;------------------------------------------------------------------------------
; Base class for all PSF Rules
;==============================================================================

;==============================================================================
; PRIVATE MEMBERS
;==============================================================================

Bool _initialized = False

PSFServiceHub _serviceHub

PSFRegistry _registry
PSFStateStore _stateStore
PSFActionManager _actionManager
PSFActionAssignmentManager _assignmentManager


;==============================================================================
; INITIALIZATION
;==============================================================================

Function Initialize(PSFServiceHub akServiceHub)

    _serviceHub = akServiceHub

    if _serviceHub == None

        Debug.Trace("[PSF] Rule received no Service Hub.")

        return

    endif

    RefreshServices()

    _initialized = True

    Debug.Trace("[PSF] Rule Base initialized.")

EndFunction


;==============================================================================
; SERVICE REFRESH
;==============================================================================

Function RefreshServices()

    if _serviceHub == None

        Debug.Trace("[PSF] Cannot refresh services. ServiceHub missing.")

        return

    endif

    _registry = _serviceHub.GetRegistry()

    _stateStore = _serviceHub.GetStateStore()

    _actionManager = _serviceHub.GetActionManager()

    _assignmentManager = _serviceHub.GetActionAssignmentManager()

    if _registry == None
        Debug.Trace("[PSF] Warning: Registry unavailable.")
    endif

    if _stateStore == None
        Debug.Trace("[PSF] Warning: State Store unavailable.")
    endif

    if _actionManager == None
        Debug.Trace("[PSF] Warning: Action Manager unavailable.")
    endif

    if _assignmentManager == None
        Debug.Trace("[PSF] Warning: Assignment Manager unavailable.")
    endif

EndFunction


;==============================================================================
; INFORMATION
;==============================================================================

String Function GetRuleName()

    return "Unnamed Rule"

EndFunction


;==============================================================================
; EVALUATION
;==============================================================================

Bool Function Evaluate()

    return False

EndFunction


;==============================================================================
; EXECUTION
;==============================================================================

Function Execute()

EndFunction


;==============================================================================
; CLEAR STATE
;==============================================================================

Function ClearState()

EndFunction


;==============================================================================
; STATUS
;==============================================================================

Bool Function IsInitialized()

    return _initialized

EndFunction


;==============================================================================
; ACCESSORS
;==============================================================================

PSFRegistry Function GetRegistry()

    if _registry == None

        RefreshServices()

    endif

    return _registry

EndFunction


PSFStateStore Function GetStateStore()

    if _stateStore == None

        RefreshServices()

    endif

    return _stateStore

EndFunction


PSFActionManager Function GetActionManager()

    if _actionManager == None

        RefreshServices()

    endif

    return _actionManager

EndFunction


PSFActionAssignmentManager Function GetActionAssignmentManager()

    if _assignmentManager == None

        RefreshServices()

    endif

    return _assignmentManager

EndFunction


PSFServiceHub Function GetServiceHub()

    return _serviceHub

EndFunction


;==============================================================================
; END OF FILE
;==============================================================================