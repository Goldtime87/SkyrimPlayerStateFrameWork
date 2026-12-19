Scriptname PSFNotificationAction extends PSFActionBase

;==============================================================================
; Player State Framework (PSF)
;
; Script:
;     PSFNotificationAction.psc
;
; Purpose:
;     Displays a configurable notification on the PSF HUD.
;
; Notification text is taken from the executing rule context first.
; Namespace-based instruction lookup is retained only as a legacy fallback.
;
; The Action Manager supplies the execution namespace through:
;
;     GetExecutionNamespace()
;
; For legacy callers without an execution message, the namespace locates:
;
;     - Boolean instruction message
;     - Numeric instruction message
;
; This allows the same Notification Action to work with both Boolean and
; Numeric rules.
;
; Version:
;     2.3.0
;==============================================================================


;==============================================================================
; PROPERTIES
;==============================================================================

PSFHUD Property HUD Auto


;==============================================================================
; PRIVATE MEMBERS
;==============================================================================

String _notificationText = ""


;==============================================================================
; INITIALIZATION
;==============================================================================

Function Initialize(PSFServiceHub akServiceHub)

    Parent.Initialize(akServiceHub)

    Debug.Trace("[PSF] Notification Action initialized.")

EndFunction


;==============================================================================
; INFORMATION
;==============================================================================

String Function GetInternalName()

    return "psf.action.notification"

EndFunction


String Function GetDisplayName()

    return "Notification"

EndFunction


String Function GetDescription()

    return "Displays a configurable notification on the PSF HUD."

EndFunction


String Function GetCategory()

    return "Core"

EndFunction


String Function GetVersion()

    return "2.3.0"

EndFunction


;==============================================================================
; EXECUTION
;==============================================================================

Bool Function CanExecute()

    return True

EndFunction


Function Execute()
    ; CP137 Notification checkbox routing
    ; Keep legacy behaviour for callers without a rule context.
    Bool notifyDebug = True
    Bool notifyHUD = True

    Debug.Trace("[PSF] Notification Action Execute()")


    ;--------------------------------------------------------------------------
    ; Clear previous notification text.
    ;
    ; This is important.
    ;
    ; Without clearing this first, a previous rule's notification could remain
    ; in memory and accidentally be displayed by the next rule.
    ;--------------------------------------------------------------------------

    _notificationText = ""


    ;--------------------------------------------------------------------------
    ; Get Service Hub.
    ;--------------------------------------------------------------------------

    PSFServiceHub serviceHub = GetServiceHub()


    if serviceHub == None

        Debug.Trace("[PSF] ERROR: Notification Action ServiceHub unavailable.")

    else

        ;----------------------------------------------------------------------
        ; Get MCM Data.
        ;----------------------------------------------------------------------

        PSFMCMData data = serviceHub.GetMCMData()


        if data == None

            Debug.Trace("[PSF] ERROR: MCM Data unavailable.")

        else

            ;------------------------------------------------------------------
            ; Get execution context from Action Manager.
            ;
            ; The Rule Manager supplied the namespace through:
            ;
            ;     ExecuteByIDWithContext()
            ;
            ; Example:
            ;
            ;     psf.player.running
            ;     wetfunction.player.wetness
            ;----------------------------------------------------------------------

            String namespace = ""


            PSFActionManager actionManager = serviceHub.GetActionManager()


            if actionManager != None

                namespace = actionManager.GetExecutionNamespace()

            endif


            Debug.Trace("[PSF] Notification execution namespace = " + namespace)


            ;------------------------------------------------------------------
            ; Use the message belonging to the executing rule.
            ; Multiple rules may share the same state namespace, so a lookup
            ; by namespace alone can select the wrong rule's message.
            ;------------------------------------------------------------------

            if actionManager != None
                _notificationText = actionManager.GetExecutionMessage()
                Int executingRuleID = actionManager.GetExecutionRuleID()
                if executingRuleID >= 0
                    notifyDebug = False
                    notifyHUD = False
                    Int ruleIndex = data.FindBooleanRuleIndexByID(executingRuleID)
                    if ruleIndex >= 0
                        notifyDebug = data.GetBooleanInstructionDebugNotification(ruleIndex)
                        notifyHUD = data.GetBooleanInstructionHUDNotification(ruleIndex)
                    else
                        ruleIndex = data.FindNumericRuleIndexByID(executingRuleID)
                        if ruleIndex >= 0
                            notifyDebug = data.GetNumericInstructionDebugNotification(ruleIndex)
                            notifyHUD = data.GetNumericInstructionHUDNotification(ruleIndex)
                        endif
                    endif
                endif
                if notifyDebug
                    Debug.Trace("[PSF] Notification execution message = " + _notificationText)
                endif
            endif

            ;------------------------------------------------------------------
            ; Legacy fallback for callers that provide only a namespace.
            ;------------------------------------------------------------------

            if _notificationText == "" && namespace != ""
                ResolveNotificationText(data, namespace)
            endif

        endif

    endif


    ;--------------------------------------------------------------------------
    ; Fallback text.
    ;--------------------------------------------------------------------------

    if _notificationText == ""

        _notificationText = "PSF Notification"


        Debug.Trace( \
            "[PSF] Using fallback notification text.")

    endif


    ;--------------------------------------------------------------------------
    ; HUD validation.
    ;--------------------------------------------------------------------------

    ; Do not force general diagnostics on for notifications.
    if notifyDebug
        PSFLogging.WriteNotification(_notificationText)
    endif

    if !notifyHUD
        return
    endif

    if HUD == None

        PSFLogging.WriteLog(8, "ERROR: HUD property is None.")
        Debug.Notification(_notificationText)

        return

    endif


    if !HUD.IsReady()

        PSFLogging.WriteLog(8, "HUD not ready.")
        Debug.Notification(_notificationText)

        return

    endif


    ;--------------------------------------------------------------------------
    ; Display notification.
    ;--------------------------------------------------------------------------

    Debug.Trace( \
        "[PSF] Showing notification: " + \
        _notificationText)


    HUD.ShowState(_notificationText)
    PSFLogging.WriteLog(8, "HUD.ShowState returned: " + _notificationText)


    Debug.Trace( \
        "[PSF] HUD Updated: " + \
        _notificationText)


    Debug.Trace( \
        "[PSF] Notification Action executed: " + \
        _notificationText)

EndFunction


;==============================================================================
; RESOLVE NOTIFICATION TEXT
;
; The namespace identifies a state, not an individual rule.
; This function is only a fallback when no execution message was supplied.
;
; First check Boolean instructions.
; If no Boolean instruction exists, check Numeric instructions.
;==============================================================================

Function ResolveNotificationText(PSFMCMData data, String asNamespace)

    if data == None

        return

    endif


    if asNamespace == ""

        return

    endif


    ;--------------------------------------------------------------------------
    ; BOOLEAN INSTRUCTION
    ;--------------------------------------------------------------------------

    Int booleanIndex = data.FindBooleanInstruction(asNamespace)


    if booleanIndex != -1

        String booleanText = \
            data.GetBooleanInstructionMessage(booleanIndex)


        if booleanText != ""

            _notificationText = booleanText


            Debug.Trace( \
                "[PSF] Boolean notification text loaded from MCM: " + \
                _notificationText)

            return

        endif


        Debug.Trace( \
            "[PSF] Boolean instruction found but notification text is empty.")

    endif


    ;--------------------------------------------------------------------------
    ; NUMERIC INSTRUCTION
    ;--------------------------------------------------------------------------

    Int numericIndex = data.FindNumericInstruction(asNamespace)


    if numericIndex != -1

        String numericText = \
            data.GetNumericInstructionMessage(numericIndex)


        if numericText != ""

            _notificationText = numericText


            Debug.Trace( \
                "[PSF] Numeric notification text loaded from MCM: " + \
                _notificationText)

            return

        endif


        Debug.Trace( \
            "[PSF] Numeric instruction found but notification text is empty.")

    endif


    ;--------------------------------------------------------------------------
    ; NOTHING FOUND
    ;--------------------------------------------------------------------------

    Debug.Trace( \
        "[PSF] No notification instruction found for namespace: " + \
        asNamespace)

EndFunction


;==============================================================================
; NOTIFICATION TEXT
;==============================================================================

Function SetNotificationText(String asText)

    _notificationText = asText


    Debug.Trace( \
        "[PSF] Notification text manually set: " + \
        _notificationText)

EndFunction


String Function GetNotificationText()

    return _notificationText

EndFunction


;==============================================================================
; DIAGNOSTICS
;==============================================================================

Function DumpAction()

    Parent.DumpAction()

    Debug.Trace( \
        "[PSF] Notification Text: " + \
        _notificationText)

EndFunction


;==============================================================================
; END OF FILE
;==============================================================================