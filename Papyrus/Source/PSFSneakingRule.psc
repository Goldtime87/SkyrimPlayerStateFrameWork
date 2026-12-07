Scriptname PSFSneakingRule extends PSFRuleBase

;==============================================================================
; Player State Framework (PSF)
;------------------------------------------------------------------------------
; Script:
;     PSFSneakingRule.psc
;
; Purpose:
;     Detects player entering sneaking state.
;
; Version:
;     1.0.0
;
;==============================================================================


;==============================================================================
; PRIVATE MEMBERS
;==============================================================================

Int _sneakingStateID = -1

Int _notificationActionID = -1

Bool _lastSneakingState = False


;==============================================================================
; INITIALIZATION
;==============================================================================

Function Initialize(PSFServiceHub akServiceHub)

    Parent.Initialize(akServiceHub)

    if !IsInitialized()

        return

    endif


    PSFRegistry registry = GetServiceHub().GetRegistry()


    if registry != None

        _sneakingStateID = registry.GetStateID("psf.player.sneaking")

        Debug.Trace("[PSF] Sneaking State ID: " + _sneakingStateID)

    else

        Debug.Trace("[PSF] Sneaking Rule: Registry unavailable.")

    endif



    PSFActionManager actions = GetActionManager()


    if actions != None

        _notificationActionID = FindNotificationAction(actions)

        Debug.Trace("[PSF] Sneaking Notification Action ID: " + _notificationActionID)

    else

        Debug.Trace("[PSF] Sneaking Rule: Action Manager unavailable.")

    endif



    Debug.Trace("[PSF] Sneaking Rule initialized.")

EndFunction



;==============================================================================
; INFORMATION
;==============================================================================

String Function GetRuleName()

    return "Player Sneaking Rule"

EndFunction



;==============================================================================
; EVALUATION
;==============================================================================

Bool Function Evaluate()

    if _sneakingStateID < 0

        return False

    endif


    PSFStateStore store = GetStateStore()


    if store == None

        return False

    endif



    Bool currentState = store.GetCurrentState(_sneakingStateID)



    if currentState && !_lastSneakingState

        _lastSneakingState = currentState

        return True

    endif



    _lastSneakingState = currentState


    return False

EndFunction



;==============================================================================
; EXECUTION
;==============================================================================

Function Execute()

    Debug.Trace("[PSF] Sneaking Rule Execute()")


    if _notificationActionID < 0

        Debug.Trace("[PSF] Sneaking Rule: No action assigned.")

        return

    endif



    PSFActionManager actions = GetActionManager()


    if actions != None

        actions.ExecuteByID(_notificationActionID)

    endif


EndFunction



;==============================================================================
; INTERNAL
;==============================================================================

Int Function FindNotificationAction(PSFActionManager akManager)

    Int count = akManager.GetActionCount()

    Int i = 0


    While i < count


        if akManager.GetActionNameByIndex(i) == "Notification"

            return akManager.GetActionIDByIndex(i)

        endif


        i += 1


    EndWhile


    return -1

EndFunction



;==============================================================================
; END OF FILE
;==============================================================================