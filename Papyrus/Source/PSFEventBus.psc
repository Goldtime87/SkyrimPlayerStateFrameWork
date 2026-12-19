Scriptname PSFEventBus extends Quest

;==============================================================================
; Player State Framework (PSF)
;------------------------------------------------------------------------------
; Script:
;     PSFEventBus.psc
;
; Purpose:
;     Central event dispatcher for PSF state changes.
;
; Responsibilities:
;     - Receive boolean state changes from StateStore
;     - Receive numeric state changes from StateStore
;     - Forward events to RuleManager
;
; The EventBus does NOT:
;     - detect states
;     - evaluate rules
;     - execute actions
;     - store state
;
;==============================================================================


;==============================================================================
; REFERENCES
;==============================================================================

PSFServiceHub Property ServiceHub Auto


;==============================================================================
; REGISTERED LISTENERS
;==============================================================================

PSFRuleManager _ruleManager


;==============================================================================
; STATE
;==============================================================================

Bool _initialized = False


;==============================================================================
; LIFECYCLE
;==============================================================================

Event OnInit()

    Debug.Trace("[PSF] Event Bus starting.")

    Initialize()

EndEvent


;==============================================================================
; INITIALIZATION
;==============================================================================

Function Initialize()

    if _initialized

        return

    endif


    _initialized = True

    Debug.Trace("[PSF] Event Bus initialized.")

EndFunction


;==============================================================================
; RULE MANAGER REGISTRATION
;==============================================================================

Function RegisterRuleManager(PSFRuleManager akRuleManager)

    if akRuleManager == None

        Debug.Trace("[PSF] Event Bus: Cannot register empty Rule Manager.")

        return

    endif


    _ruleManager = akRuleManager


    Debug.Trace("[PSF] Event Bus: Rule Manager registered.")

EndFunction


;==============================================================================
; BOOLEAN STATE EVENT
;==============================================================================

Function NotifyStateChanged(Int aiStateID, Bool abOldValue, Bool abNewValue)

    Debug.Trace("[PSF] Event Bus: Boolean state change received.")

    Debug.Trace("[PSF] State ID = " + aiStateID)

    Debug.Trace("[PSF] Old Value = " + abOldValue)

    Debug.Trace("[PSF] New Value = " + abNewValue)


    ;----------------------------------------------------------------------
    ; Resolve Rule Manager if necessary.
    ;----------------------------------------------------------------------

    if _ruleManager == None

        if ServiceHub != None

            _ruleManager = ServiceHub.GetRuleManager()

        endif

    endif


    ;----------------------------------------------------------------------
    ; Validate Rule Manager.
    ;----------------------------------------------------------------------

    if _ruleManager == None

        Debug.Trace("[PSF] Event Bus: Rule Manager unavailable.")

        return

    endif


    ;----------------------------------------------------------------------
    ; Forward event.
    ;----------------------------------------------------------------------

    _ruleManager.OnStateChanged( \
        aiStateID, \
        abOldValue, \
        abNewValue)


EndFunction


;==============================================================================
; NUMERIC STATE EVENT
;==============================================================================

Function NotifyNumericStateChanged(String asNamespace, Float afOldValue, Float afNewValue)
    NotifyNumericStateTransition(asNamespace, afOldValue, afNewValue, False)
EndFunction

Function NotifyNumericStateTransition(String asNamespace, Float afOldValue, Float afNewValue, Bool abBaseline)

    Debug.Trace("[PSF] Event Bus: Numeric state change received. Namespace=" + asNamespace + " Old=" + afOldValue + " New=" + afNewValue)

    if _ruleManager == None
        if ServiceHub != None
            _ruleManager = ServiceHub.GetRuleManager()
        endif
    endif

    if _ruleManager == None
        Debug.Trace("[PSF] Event Bus: Rule Manager unavailable.")
        return
    endif

    Debug.Trace("[PSF] Event Bus: Calling Rule Manager. Initialized = " + _ruleManager.IsInitialized())

    _ruleManager.OnNumericStateTransition( \
        asNamespace, \
        afOldValue, \
        afNewValue, \
        abBaseline)

EndFunction
;==============================================================================
; STATUS
;==============================================================================

Bool Function IsInitialized()

    return _initialized

EndFunction


Bool Function IsRuleManagerRegistered()

    if _ruleManager == None

        return False

    endif


    return True

EndFunction


;==============================================================================
; DEBUG
;==============================================================================

Function DumpStatus()

    Debug.Trace("[PSF] Event Bus Status")

    Debug.Trace("[PSF] Initialized = " + _initialized)

    Debug.Trace("[PSF] Rule Manager Registered = " + IsRuleManagerRegistered())

EndFunction


;==============================================================================
; END OF FILE
;==============================================================================