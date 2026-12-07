Scriptname PSFRunningNotificationRule extends PSFRuleBase

;==============================================================================
; Player State Framework (PSF)
;------------------------------------------------------------------------------
; Script:
;     PSFRunningNotificationRule.psc
;
; Purpose:
;     Displays running state through PSF actions.
;
;==============================================================================


;==============================================================================
; PRIVATE MEMBERS
;==============================================================================

Int _runningStateID = -1

Bool _reportedMissingState = False

String Property StateNamespace = "psf.player.running" Auto

;==============================================================================
; INITIALIZATION
;==============================================================================

Function Initialize(PSFServiceHub akServiceHub)

    Parent.Initialize(akServiceHub)

    if !IsInitialized()

        Debug.Trace("[PSF] Running Rule failed base initialization.")

        return

    endif


    RefreshRunningState()


    Debug.Trace("[PSF] Running Notification Rule initialized.")

EndFunction



;==============================================================================
; STATE LOOKUP
;==============================================================================

Function RefreshRunningState()

    PSFServiceHub hub = GetServiceHub()


    if hub == None

        return

    endif


    PSFRegistry registry = hub.GetRegistry()


    if registry == None

        return

    endif



    Int stateID = registry.GetStateID("psf.player.running")


    if stateID > 0

        if _runningStateID != stateID

            _runningStateID = stateID

            Debug.Trace("[PSF] Running State ID updated: " + _runningStateID)

        endif

        _reportedMissingState = False

    else

        if !_reportedMissingState

            Debug.Trace("[PSF] Running state not registered yet.")

            _reportedMissingState = True

        endif

    endif


EndFunction



;==============================================================================
; INFORMATION
;==============================================================================

String Function GetRuleName()

    return "Player Running Notification"

EndFunction



;==============================================================================
; EVALUATION
;==============================================================================

Bool Function Evaluate()


    if _runningStateID < 0

        RefreshRunningState()

    endif



    if _runningStateID < 0

        return False

    endif



    PSFStateStore store = GetStateStore()


    if store == None

        Debug.Trace("[PSF] Running Rule: State Store unavailable.")

        return False

    endif



    if !store.HasStateChanged(_runningStateID)

        return False

    endif



    Bool oldValue = store.GetPreviousState(_runningStateID)

    Bool newValue = store.GetCurrentState(_runningStateID)



    Debug.Trace("[PSF] Running Transition Old=" + oldValue + " New=" + newValue)



    if !oldValue && newValue

        Debug.Trace("[PSF] Running Rule Triggered.")

        return True

    endif


    return False


EndFunction



;==============================================================================
; EXECUTION
;==============================================================================

Function Execute()

    Debug.Trace("[PSF] Running Rule Execute()")

    PSFActionAssignmentManager assignments = GetActionAssignmentManager()

    if assignments == None
        Debug.Trace("[PSF] Assignment Manager unavailable.")
        return
    endif

    Int actionID = assignments.GetAssignedAction(_runningStateID)

    if actionID < 0
        Debug.Trace("[PSF] No action assigned to Running State.")
        return
    endif

    Debug.Trace("[PSF] Running Assigned Action ID: " + actionID)

    PSFActionManager actions = GetActionManager()

    if actions == None
        Debug.Trace("[PSF] Action Manager unavailable.")
        return
    endif

    PSFNotificationAction notify = actions.GetActionByID(actionID) as PSFNotificationAction

    if notify != None

        notify.SetNotificationText("Running")

        Debug.Trace("[PSF] Notification text set: Running")

    endif

    actions.ExecuteByID(actionID)

EndFunction



;==============================================================================
; CLEAR
;==============================================================================

Function ClearState()

    Debug.Trace("[PSF] Running Rule Cleared.")

EndFunction



;==============================================================================
; END
;==============================================================================