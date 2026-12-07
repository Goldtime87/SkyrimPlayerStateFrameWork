Scriptname PSFManagerBase extends Quest

;==============================================================================
; Player State Framework (PSF)
;------------------------------------------------------------------------------
; Script:
;     PSFManagerBase.psc
;
; Purpose:
;     Common lifecycle controller for PSF managers.
;
;==============================================================================


;==============================================================================
; STATE
;==============================================================================

Bool _initialized = False

Bool _ready = False

Bool _shutdown = False



;==============================================================================
; LIFECYCLE
;==============================================================================

Event OnInit()

    Debug.Trace("[PSF] Manager starting: " + GetManagerName())

    InitializeManager()

EndEvent



;==============================================================================
; INITIALIZATION
;==============================================================================

Function InitializeManager()

    if _initialized

        Debug.Trace("[PSF] Already initialized: " + GetManagerName())

        return

    endif


    Debug.Trace("[PSF] Initializing manager: " + GetManagerName())


    _initialized = True


    if ValidateManager()

        SetReady()

    else

        Debug.Trace("[PSF] Validation failed: " + GetManagerName())

    endif


EndFunction



;==============================================================================
; VALIDATION
;==============================================================================

Bool Function ValidateManager()

    return True

EndFunction



;==============================================================================
; READY
;==============================================================================

Function SetReady()

    _ready = True

    Debug.Trace("[PSF] Manager ready: " + GetManagerName())

EndFunction



Function SetNotReady()

    _ready = False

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



Bool Function IsShutdown()

    return _shutdown

EndFunction



;==============================================================================
; SHUTDOWN
;==============================================================================

Function Shutdown()

    if _shutdown

        return

    endif


    Debug.Trace("[PSF] Shutting down: " + GetManagerName())


    _ready = False

    _shutdown = True


EndFunction



;==============================================================================
; INFORMATION
;==============================================================================

String Function GetManagerName()

    return "Unknown Manager"

EndFunction



;==============================================================================
; DIAGNOSTICS
;==============================================================================

Function DumpStatus()

    Debug.Trace("[PSF] ----------------------")
    Debug.Trace("[PSF] Manager: " + GetManagerName())
    Debug.Trace("[PSF] Initialized: " + _initialized)
    Debug.Trace("[PSF] Ready: " + _ready)
    Debug.Trace("[PSF] Shutdown: " + _shutdown)
    Debug.Trace("[PSF] ----------------------")

EndFunction