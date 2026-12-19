
Scriptname PSFRuleManager extends Quest

;==============================================================================
; Player State Framework (PSF)
;
; RULE MANAGER
;
; Responsibilities:
;     - Evaluate player rules
;     - Process adapter state changes
;     - Process API rules through PSFAPIExecutionManager
;     - Own recurring execution timing
;     - Execute actions when rule conditions are satisfied
;
; Rule sources:
;
;     SOURCE_ADAPTER = 0
;         StateStore / Registry / EventBus driven rules
;
;     SOURCE_API = 1
;         PSFAPIExecutionManager driven rules
;
; API rules:
;     - Do NOT require an adapter namespace
;     - Do NOT require StateStore state
;     - Do NOT require EventBus state-change events
;     - Are polled by the execution scheduler
;
;==============================================================================


;==============================================================================
; SERVICE REFERENCES
;==============================================================================

PSFServiceHub Property ServiceHub Auto


;==============================================================================
; SERVICES
;==============================================================================

PSFRegistry _registry
PSFActionManager _actionManager
PSFStateStore _stateStore
PSFMCMData _mcmData
PSFAPIExecutionManager _apiExecutionManager


;==============================================================================
; INITIALIZATION
;==============================================================================

Bool _initialized = False
Bool _initializationInProgress = False


;==============================================================================
; RULE SOURCE TYPES
;==============================================================================

Int Property SOURCE_ADAPTER = 0 AutoReadOnly
Int Property SOURCE_API = 1 AutoReadOnly


;==============================================================================
; EXECUTION MODES
;==============================================================================

Int Property EXECUTION_ONCE = 0 AutoReadOnly
Int Property EXECUTION_RECURRING = 1 AutoReadOnly


;==============================================================================
; LEGACY TRIGGER COMPATIBILITY
;==============================================================================

Int Property TRIGGER_STATE_CHANGE = 0 AutoReadOnly
Int Property TRIGGER_TIMER = 1 AutoReadOnly


;==============================================================================
; RUNTIME EXECUTION STATE
;==============================================================================

Bool[] _booleanRecurringActive
Float[] _booleanNextExecutionTime

Bool[] _numericRecurringActive
Float[] _numericNextExecutionTime


;==============================================================================
; API CONDITION STATE
;==============================================================================

Bool[] _booleanAPIConditionActive
Bool[] _numericAPIConditionActive
Bool[] _numericAdapterConditionActive


;==============================================================================
; EXECUTION SCHEDULER
;==============================================================================

Bool _executionTimerRunning = False
; 146.2D3: current-session runtime state must match the validated seed.
String _globalRuleRuntimeSession = ""
Int _globalRuleRuntimeSerial = -1
Float Property SchedulerMinimumInterval = 0.25 Auto


;==============================================================================
; INITIALIZATION
;==============================================================================

Event OnInit()

    _initialized = False
    _initializationInProgress = False
    _executionTimerRunning = False

    _booleanRecurringActive = new Bool[64]
    _booleanNextExecutionTime = new Float[64]

    _numericRecurringActive = new Bool[64]
    _numericNextExecutionTime = new Float[64]

    _booleanAPIConditionActive = new Bool[64]
    _numericAPIConditionActive = new Bool[64]
    _numericAdapterConditionActive = new Bool[64]

    RegisterForSingleUpdate(1.0)

EndEvent


;==============================================================================
; UPDATE
;==============================================================================

Event OnUpdate()

    Float currentTime

    if !_initialized

        Initialize()

        if !_initialized
            RegisterForSingleUpdate(1.0)
        endif

        return

    endif

    if !PrepareGlobalRuleSession()
        _executionTimerRunning = False
        return
    endif

    currentTime = Utility.GetCurrentRealTime()

    ProcessBooleanAPIRules(currentTime)
    ProcessNumericAPIRules(currentTime)
    ProcessNumericAdapterRules(currentTime)

    ProcessBooleanRecurringRules(currentTime)
    ProcessNumericRecurringRules(currentTime)

    UpdateExecutionScheduler()

EndEvent


;==============================================================================
; INITIALIZE
;==============================================================================

Function Initialize()

    if _initialized

        return

    endif

    if _initializationInProgress

        return

    endif

    _initializationInProgress = True


    ; Recover runtime arrays if OnInit was missed.
    if _booleanRecurringActive == None
        _booleanRecurringActive = new Bool[64]
    endif

    if _booleanNextExecutionTime == None
        _booleanNextExecutionTime = new Float[64]
    endif

    if _numericRecurringActive == None
        _numericRecurringActive = new Bool[64]
    endif

    if _numericNextExecutionTime == None
        _numericNextExecutionTime = new Float[64]
    endif

    if _booleanAPIConditionActive == None
        _booleanAPIConditionActive = new Bool[64]
    endif

    if _numericAPIConditionActive == None
        _numericAPIConditionActive = new Bool[64]
    endif

    if _numericAdapterConditionActive == None
        _numericAdapterConditionActive = new Bool[64]
    endif



    ;--------------------------------------------------------------------------
    ; SERVICE HUB
    ;--------------------------------------------------------------------------

    if ServiceHub == None

        Debug.Trace("[PSF][RuleManager] ERROR: ServiceHub is not assigned.")

        _initializationInProgress = False

        ; ServiceHub controls initialization retries.

        return

    endif


    ;--------------------------------------------------------------------------
    ; REGISTRY
    ;--------------------------------------------------------------------------

    _registry = ServiceHub.Registry

    if _registry == None

        Debug.Trace("[PSF][RuleManager] ERROR: Registry unavailable.")

        _initializationInProgress = False

        ; ServiceHub controls initialization retries.

        return

    endif

    if !_registry.IsInitialized()

        Debug.Trace("[PSF][RuleManager] Registry not initialized yet.")

        _initializationInProgress = False

        ; ServiceHub controls initialization retries.

        return

    endif

    if !_registry.IsReady()

        Debug.Trace("[PSF][RuleManager] Registry not ready yet.")

        _initializationInProgress = False

        ; ServiceHub controls initialization retries.

        return

    endif


    ;--------------------------------------------------------------------------
    ; ACTION MANAGER
    ;--------------------------------------------------------------------------

    _actionManager = ServiceHub.ActionManager

    if _actionManager == None

        Debug.Trace("[PSF][RuleManager] ERROR: ActionManager unavailable.")

        _initializationInProgress = False

        ; ServiceHub controls initialization retries.

        return

    endif

    if !_actionManager.IsInitialized()

        Debug.Trace("[PSF][RuleManager] ActionManager not initialized yet.")

        _initializationInProgress = False

        ; ServiceHub controls initialization retries.

        return

    endif

    if !_actionManager.IsReady()

        Debug.Trace("[PSF][RuleManager] ActionManager not ready yet.")

        _initializationInProgress = False

        ; ServiceHub controls initialization retries.

        return

    endif


    ;--------------------------------------------------------------------------
    ; STATE STORE
    ;--------------------------------------------------------------------------

    _stateStore = ServiceHub.StateStore

    if _stateStore == None

        Debug.Trace("[PSF][RuleManager] WARNING: StateStore unavailable.")

    endif


    ;--------------------------------------------------------------------------
    ; MCM DATA
    ;--------------------------------------------------------------------------

    _mcmData = ServiceHub.MCMData

    if _mcmData == None

        Debug.Trace("[PSF][RuleManager] ERROR: MCMData unavailable.")

        _initializationInProgress = False

        ; ServiceHub controls initialization retries.

        return

    endif

    if !_mcmData.IsInitialized()

        Debug.Trace("[PSF][RuleManager] MCMData not initialized yet.")

        _initializationInProgress = False

        ; ServiceHub controls initialization retries.

        return

    endif


    ;--------------------------------------------------------------------------
    ; API EXECUTION MANAGER
    ;--------------------------------------------------------------------------

    _apiExecutionManager = ServiceHub.APIExecutionManager

    if _apiExecutionManager == None

        Debug.Trace("[PSF][RuleManager] ERROR: APIExecutionManager unavailable.")

        _initializationInProgress = False

        ; ServiceHub controls initialization retries.

        return

    endif

    if !_apiExecutionManager.IsInitialized()

        Debug.Trace("[PSF][RuleManager] APIExecutionManager not initialized yet.")

        _initializationInProgress = False

        ; ServiceHub controls initialization retries.

        return

    endif


    ;--------------------------------------------------------------------------
    ; RUNTIME STATE
    ;--------------------------------------------------------------------------

    InitializeRuntimeState()

    _initialized = True
    _initializationInProgress = False

    Debug.Trace("[PSF][RuleManager] Rule Manager initialized.")

    Debug.Trace( \
        "[PSF][RuleManager] Boolean Rules = " + \
        _mcmData.GetBooleanInstructionCount() \
    )

    Debug.Trace( \
        "[PSF][RuleManager] Numeric Rules = " + \
        _mcmData.GetNumericInstructionCount() \
    )

    Debug.Trace("[PSF][RuleManager] API execution enabled.")

    UpdateExecutionScheduler()

EndFunction


;==============================================================================
; INITIALIZE RUNTIME STATE
;==============================================================================

Function InitializeRuntimeState()

    Int i
    Int booleanCount
    Int numericCount

    booleanCount = _mcmData.GetBooleanInstructionCount()
    numericCount = _mcmData.GetNumericInstructionCount()

    i = 0

    while i < 64

        _booleanRecurringActive[i] = False
        _booleanNextExecutionTime[i] = 0.0

        _numericRecurringActive[i] = False
        _numericNextExecutionTime[i] = 0.0

        _booleanAPIConditionActive[i] = False
        _numericAPIConditionActive[i] = False
        _numericAdapterConditionActive[i] = False

        i += 1

    endwhile

    Debug.Trace( \
        "[PSF][RuleManager] Runtime state initialized. " + \
        "Boolean=" + booleanCount + \
        " Numeric=" + numericCount \
    )

EndFunction


;==============================================================================
; NUMERIC TRIGGER COMPATIBILITY
;==============================================================================

Function SetNumericRuleTriggerByIndex(Int aiIndex, Int aiTrigger)

    if !_initialized

        return

    endif

    if aiIndex < 0 || aiIndex >= _mcmData.GetNumericInstructionCount()

        return

    endif

    if aiTrigger == TRIGGER_STATE_CHANGE

        _mcmData.SetNumericInstructionExecutionMode( \
            aiIndex, \
            EXECUTION_ONCE \
        )

    elseif aiTrigger == TRIGGER_TIMER

        _mcmData.SetNumericInstructionExecutionMode( \
            aiIndex, \
            EXECUTION_RECURRING \
        )

    endif

    ResetNumericRuleExecutionState(aiIndex)

EndFunction


Int Function GetNumericRuleTriggerByIndex(Int aiIndex)

    if !_initialized

        return TRIGGER_STATE_CHANGE

    endif

    if aiIndex < 0 || aiIndex >= _mcmData.GetNumericInstructionCount()

        return TRIGGER_STATE_CHANGE

    endif

    if _mcmData.GetNumericInstructionExecutionMode(aiIndex) == EXECUTION_RECURRING

        return TRIGGER_TIMER

    endif

    return TRIGGER_STATE_CHANGE

EndFunction


Function SetNumericRuleTrigger(String asNamespace, Int aiTrigger)

    if !_initialized

        return

    endif

    Int index = _mcmData.FindNumericInstruction(asNamespace)

    if index < 0

        return

    endif

    SetNumericRuleTriggerByIndex(index, aiTrigger)

EndFunction


Int Function GetNumericRuleTrigger(String asNamespace)

    if !_initialized

        return TRIGGER_STATE_CHANGE

    endif

    Int index = _mcmData.FindNumericInstruction(asNamespace)

    if index < 0

        return TRIGGER_STATE_CHANGE

    endif

    return GetNumericRuleTriggerByIndex(index)

EndFunction


;==============================================================================
; BOOLEAN STATE CHANGE
;==============================================================================

Event OnStateChanged(Int aiStateID, Bool abOldValue, Bool abNewValue)

    if !_initialized

        return

    endif

    if !PrepareGlobalRuleSession()
        return
    endif

    String ruleNamespace = _registry.GetNamespace(aiStateID)

    if ruleNamespace == ""

        return

    endif

    ProcessBooleanState( \
        ruleNamespace, \
        aiStateID, \
        abOldValue, \
        abNewValue \
    )

    UpdateExecutionScheduler()

EndEvent


;==============================================================================
; PROCESS BOOLEAN ADAPTER STATE
;==============================================================================

Function ProcessBooleanState( \
    String asNamespace, \
    Int aiStateID, \
    Bool abOldValue, \
    Bool abNewValue \
)
    String queueToken = PSFAPIExecutionManager.GetRuleActionQueueToken()


    Int count = _mcmData.GetBooleanInstructionCount()
    Int[] matchingRules
    Bool indexed = False

    if EnsureNativeRuleIndex(queueToken)
        matchingRules = PSFAPIExecutionManager.GetMatchingRuleIndices(queueToken, asNamespace, False)

        if matchingRules != None
            if matchingRules.Length == 0
                return
            elseif matchingRules[0] >= 0
                indexed = True
                count = matchingRules.Length
            endif
        endif
    endif

    Int cursor = 0
    Int i = 0

    while cursor < count

        if indexed
            i = matchingRules[cursor]
        else
            i = cursor
        endif

        if PSFAPIExecutionManager.GetRuleActionQueueToken() != queueToken || queueToken == ""
            return
        endif

        if _mcmData.GetBooleanInstructionNamespace(i) == asNamespace

            Int sourceType = _mcmData.GetBooleanInstructionSourceType(i)

            if sourceType == SOURCE_ADAPTER

                if _mcmData.IsBooleanInstructionEnabled(i)

                    Bool requiredValue = \
                        _mcmData.GetBooleanInstructionRequiredValue(i)

                    Bool wasActive = \
                        abOldValue == requiredValue

                    Bool isActive = \
                        abNewValue == requiredValue

                    if !wasActive && isActive

                        ExecuteBooleanRuleAction(i, aiStateID, queueToken, False)

                        if _mcmData.GetBooleanInstructionExecutionMode(i) == EXECUTION_RECURRING

                            Float interval = \
                                _mcmData.GetBooleanInstructionExecutionInterval(i)

                            if interval > 0.0

                                _booleanRecurringActive[i] = True

                                _booleanNextExecutionTime[i] = \
                                    Utility.GetCurrentRealTime() + interval

                            endif

                        endif

                    elseif wasActive && !isActive

                        _booleanRecurringActive[i] = False

                        _booleanNextExecutionTime[i] = 0.0

                    endif

                endif

            endif

        endif

        cursor += 1

    endwhile

EndFunction


;==============================================================================
; EXECUTE BOOLEAN RULE ACTION
;==============================================================================

Function ExecuteBooleanRuleAction(Int aiIndex, Int aiStateID, String asQueueToken = "", Bool abRepeat = False)

    Int actionID = \
        _mcmData.GetBooleanInstructionActionID(aiIndex)

    Int ruleID = \
        _mcmData.GetBooleanInstructionRuleID(aiIndex)

    String ruleNamespace = \
        _mcmData.GetBooleanInstructionNamespace(aiIndex)

    String ruleMessage = \
        _mcmData.GetBooleanInstructionMessage(aiIndex)

    if actionID < 0

        Debug.Trace( \
            "[PSF][RuleManager] Boolean rule " + \
            ruleID + \
            " has invalid Action ID." \
        )

        return

    endif

    ExecuteRuleAction( \
        actionID, \
        ruleID, \
        ruleNamespace, \
        ruleMessage, \
        asQueueToken, abRepeat \
    )

EndFunction


;==============================================================================
; NUMERIC STATE CHANGE
;==============================================================================

Function OnNumericStateChanged( \
    String asNamespace, \
    Float afOldValue, \
    Float afNewValue \
)
    OnNumericStateTransition(asNamespace, afOldValue, afNewValue, False)
EndFunction

Function OnNumericStateTransition(String asNamespace, Float afOldValue, Float afNewValue, Bool abBaseline)
    String queueToken = PSFAPIExecutionManager.GetRuleActionQueueToken()


    if !_initialized

        return

    endif

    if !PrepareGlobalRuleSession()
        return
    endif

    String ruleNamespace = asNamespace

    if ruleNamespace == ""

        return

    endif

    Int count = _mcmData.GetNumericInstructionCount()
    Int[] matchingRules
    Bool indexed = False

    if EnsureNativeRuleIndex(queueToken)
        matchingRules = PSFAPIExecutionManager.GetMatchingRuleIndices(queueToken, asNamespace, True)

        if matchingRules != None
            if matchingRules.Length == 0
                UpdateExecutionScheduler()
                return
            elseif matchingRules[0] >= 0
                indexed = True
                count = matchingRules.Length
            endif
        endif
    endif

    Int cursor = 0
    Int i = 0

    while cursor < count

        if indexed
            i = matchingRules[cursor]
        else
            i = cursor
        endif

        if PSFAPIExecutionManager.GetRuleActionQueueToken() != queueToken || queueToken == ""
            return
        endif

        if _mcmData.GetNumericInstructionNamespace(i) == ruleNamespace

            Int sourceType = \
                _mcmData.GetNumericInstructionSourceType(i)

            if sourceType == SOURCE_ADAPTER

                if _mcmData.IsNumericInstructionEnabled(i)

                    Int ruleOperator = \
                        _mcmData.GetNumericInstructionOperator(i)

                    if ruleOperator >= 6 && ruleOperator <= 8
                        ; Change conditions are events, not persistent matches.
                        _numericAdapterConditionActive[i] = False
                        _numericRecurringActive[i] = False
                        _numericNextExecutionTime[i] = 0.0
                        if !abBaseline && EvaluateNumericChange(ruleOperator, afOldValue, afNewValue)
                            ExecuteNumericRuleAction(i, 0, queueToken, False)
                        endif
                    else
                        Float threshold = \
                            _mcmData.GetNumericInstructionThreshold(i)



                        Bool newMatch = EvaluateNumericCondition( \
                            ruleOperator, \
                            afNewValue, \
                            threshold \
                        )

                        ; Use tracked rule condition rather than the old state value.
                        ; Rules created while the state is already true must still fire.
                        if newMatch && !_numericAdapterConditionActive[i]
                            _numericAdapterConditionActive[i] = True
                            ExecuteNumericRuleAction(i, 0, queueToken, False)
                            if _mcmData.GetNumericInstructionExecutionMode(i) == EXECUTION_RECURRING
                                Float interval = _mcmData.GetNumericInstructionExecutionInterval(i)
                                if interval > 0.0
                                    _numericRecurringActive[i] = True
                                    _numericNextExecutionTime[i] = Utility.GetCurrentRealTime() + interval
                                endif
                            endif
                        elseif !newMatch
                            _numericAdapterConditionActive[i] = False
                            _numericRecurringActive[i] = False
                            _numericNextExecutionTime[i] = 0.0
                        endif

                    endif
                endif

            endif

        endif

        cursor += 1

    endwhile

    UpdateExecutionScheduler()

EndFunction


;==============================================================================
; EVALUATE NUMERIC RULE
;==============================================================================

Bool Function EvaluateNumericRule( \
    Int aiIndex, \
    Float afValue \
)
    String queueToken = PSFAPIExecutionManager.GetRuleActionQueueToken()


    if !_initialized

        return False

    endif

    if aiIndex < 0 || aiIndex >= _mcmData.GetNumericInstructionCount()

        return False

    endif

    if !_mcmData.IsNumericInstructionEnabled(aiIndex)

        return False

    endif

    Int ruleOperator = \
        _mcmData.GetNumericInstructionOperator(aiIndex)

    Float threshold = \
        _mcmData.GetNumericInstructionThreshold(aiIndex)

    Int actionID = \
        _mcmData.GetNumericInstructionActionID(aiIndex)

    Int ruleID = \
        _mcmData.GetNumericInstructionRuleID(aiIndex)

    String ruleMessage = \
        _mcmData.GetNumericInstructionMessage(aiIndex)

    Bool condition = EvaluateNumericCondition( \
        ruleOperator, \
        afValue, \
        threshold \
    )

    if condition

        ExecuteRuleAction( \
            actionID, \
            ruleID, \
            _mcmData.GetNumericInstructionNamespace(aiIndex), \
            ruleMessage, \
            queueToken, False \
        )

    endif

    return condition

EndFunction


;==============================================================================
; EVALUATE NUMERIC CONDITION
;==============================================================================

Bool Function EvaluateNumericCondition( \
    Int aiOperator, \
    Float afValue, \
    Float afThreshold \
)

    if aiOperator == 0

        return afValue > afThreshold

    elseif aiOperator == 1

        return afValue >= afThreshold

    elseif aiOperator == 2

        return afValue < afThreshold

    elseif aiOperator == 3

        return afValue <= afThreshold

    elseif aiOperator == 4

        return afValue == afThreshold

    elseif aiOperator == 5

        return afValue != afThreshold

    endif

    return False

EndFunction


;==============================================================================
; EXECUTE NUMERIC RULE ACTION
;==============================================================================

Function ExecuteNumericRuleAction(Int aiIndex, Int aiStateID, String asQueueToken = "", Bool abRepeat = False)
    Debug.Trace("[PSF NUMERIC TEST] Action reached. Index=" + aiIndex + " StateID=" + aiStateID)

    Int actionID = \
        _mcmData.GetNumericInstructionActionID(aiIndex)

    Int ruleID = \
        _mcmData.GetNumericInstructionRuleID(aiIndex)

    String ruleNamespace = \
        _mcmData.GetNumericInstructionNamespace(aiIndex)

    String ruleMessage = \
        _mcmData.GetNumericInstructionMessage(aiIndex)

    if actionID < 0

        Debug.Trace( \
            "[PSF][RuleManager] Numeric rule " + \
            ruleID + \
            " has invalid Action ID." \
        )

        return

    endif

    Debug.Trace("[PSF NUMERIC TEST] Dispatching ActionID=" + actionID + " Namespace=" + ruleNamespace)
    Bool actionSucceeded = ExecuteRuleAction( \
        actionID, \
        ruleID, \
        ruleNamespace, \
        ruleMessage, \
        asQueueToken, abRepeat \
    )

    Debug.Trace("[PSF NUMERIC TEST] Action accepted/synchronous success=" + actionSucceeded)
EndFunction


;==============================================================================
; BOOLEAN API RULES
;==============================================================================

Function ProcessBooleanAPIRules(Float afCurrentTime)
    String queueToken = PSFAPIExecutionManager.GetRuleActionQueueToken()



if _mcmData == None
    return
endif

if _apiExecutionManager == None
    return
endif

Int count = _mcmData.GetBooleanInstructionCount()


Int i = 0

    while i < count

        Int sourceType = \
            _mcmData.GetBooleanInstructionSourceType(i)

        if sourceType == SOURCE_API

            if _mcmData.IsBooleanInstructionEnabled(i)

                Int definitionID = \
                    _mcmData.GetBooleanInstructionAPIDefinitionID(i)

                String parameter = \
                    _mcmData.GetBooleanInstructionAPIParameter(i)

                Bool requiredValue = \
                    _mcmData.GetBooleanInstructionRequiredValue(i)

                Int executionMode = \
                    _mcmData.GetBooleanInstructionExecutionMode(i)

                Float interval = \
                    _mcmData.GetBooleanInstructionExecutionInterval(i)

                Int ruleID = \
                    _mcmData.GetBooleanInstructionRuleID(i)

                Int actionID = \
                    _mcmData.GetBooleanInstructionActionID(i)

                String ruleMessage = \
                    _mcmData.GetBooleanInstructionMessage(i)

                String apiScript = \
                    _mcmData.GetBooleanInstructionAPIScript(i)

                String apiFunction = \
                    _mcmData.GetBooleanInstructionAPIFunction(i)

                if apiScript != "" && apiFunction != ""

                   if parameter == ""
    parameter = "0"
endif

Int resultStatus = _apiExecutionManager.ExecuteBooleanAPIStatus(apiScript, apiFunction, parameter)
                    if resultStatus >= 0
                        Bool result = resultStatus == 1

                    Bool conditionActive = \
                        result == requiredValue

                    Bool previousActive = \
                        _booleanAPIConditionActive[i]

                    Debug.Trace( \
                        "[PSF][RuleManager] Boolean API Rule ID=" + ruleID + \
                        " API=" + apiScript + "." + apiFunction + \
                        " Definition=" + definitionID + \
                        " Result=" + result + \
                        " Required=" + requiredValue + \
                        " Active=" + conditionActive \
                    )

                    ;----------------------------------------------------------
                    ; FALSE -> TRUE
                    ;----------------------------------------------------------

                    if !previousActive && conditionActive

                        ExecuteRuleAction( \
                            actionID, \
                            ruleID, \
                            "", \
                            ruleMessage, \
                            queueToken, False \
                        )

                        if executionMode == EXECUTION_RECURRING

                            if interval > 0.0

                                _booleanRecurringActive[i] = True

                                _booleanNextExecutionTime[i] = \
                                    afCurrentTime + interval

                            endif

                        endif


                    ;----------------------------------------------------------
                    ; TRUE -> FALSE
                    ;----------------------------------------------------------

                    elseif previousActive && !conditionActive

                        _booleanRecurringActive[i] = False

                        _booleanNextExecutionTime[i] = 0.0


                    ;----------------------------------------------------------
                    ; TRUE -> TRUE
                    ;----------------------------------------------------------

                    elseif previousActive && conditionActive

                        if executionMode == EXECUTION_RECURRING

                            if _booleanRecurringActive[i]

                                if afCurrentTime >= _booleanNextExecutionTime[i]

                                    ExecuteRuleAction( \
                                        actionID, \
                                        ruleID, \
                                        "", \
                                        ruleMessage, \
                                        queueToken, True \
                                    )

                                    if interval > 0.0

                                        _booleanNextExecutionTime[i] = \
                                            afCurrentTime + interval

                                    else

                                        _booleanRecurringActive[i] = False

                                        _booleanNextExecutionTime[i] = 0.0

                                    endif

                                endif

                            endif

                        endif

                    endif

                    _booleanAPIConditionActive[i] = conditionActive

                else

                    _booleanAPIConditionActive[i] = False

                    _booleanRecurringActive[i] = False

                    _booleanNextExecutionTime[i] = 0.0

                endif

            else

                _booleanAPIConditionActive[i] = False

                _booleanRecurringActive[i] = False

                _booleanNextExecutionTime[i] = 0.0

                    endif
            endif

        endif

        i += 1

    endwhile

EndFunction


;==============================================================================
; NUMERIC API RULES
;==============================================================================

Function ProcessNumericAPIRules(Float afCurrentTime)
    String queueToken = PSFAPIExecutionManager.GetRuleActionQueueToken()


    if _mcmData == None

        return

    endif

    if _apiExecutionManager == None

        return

    endif

    Int count = _mcmData.GetNumericInstructionCount()
    Int i = 0

    while i < count

        Int sourceType = \
            _mcmData.GetNumericInstructionSourceType(i)

        if sourceType == SOURCE_API

            if _mcmData.IsNumericInstructionEnabled(i)

                Int definitionID = \
                    _mcmData.GetNumericInstructionAPIDefinitionID(i)

                String parameter = \
                    _mcmData.GetNumericInstructionAPIParameter(i)

                Int ruleOperator = \
                    _mcmData.GetNumericInstructionOperator(i)

                Float threshold = \
                    _mcmData.GetNumericInstructionThreshold(i)

                Int executionMode = \
                    _mcmData.GetNumericInstructionExecutionMode(i)

                Float interval = \
                    _mcmData.GetNumericInstructionExecutionInterval(i)

                Int ruleID = \
                    _mcmData.GetNumericInstructionRuleID(i)

                Int actionID = \
                    _mcmData.GetNumericInstructionActionID(i)

                String ruleMessage = \
                    _mcmData.GetNumericInstructionMessage(i)

                String apiScript = \
                    _mcmData.GetNumericInstructionAPIScript(i)

                String apiFunction = \
                    _mcmData.GetNumericInstructionAPIFunction(i)

                if definitionID >= 0

                    Float result = \
                        _apiExecutionManager.ExecuteNumericAPI( \
                            definitionID, \
                            parameter \
                        )

                    Bool conditionActive = \
                        EvaluateNumericCondition( \
                            ruleOperator, \
                            result, \
                            threshold \
                        )

                    Bool previousActive = \
                        _numericAPIConditionActive[i]

                    Debug.Trace( \
                        "[PSF][RuleManager] Numeric API Rule ID=" + ruleID + \
                        " API=" + apiScript + "." + apiFunction + \
                        " Definition=" + definitionID + \
                        " Parameter=" + parameter + \
                        " Result=" + result + \
                        " Threshold=" + threshold + \
                        " Active=" + conditionActive \
                    )

                    ;----------------------------------------------------------
                    ; FALSE -> TRUE
                    ;----------------------------------------------------------

                    if !previousActive && conditionActive

                        ExecuteRuleAction( \
                            actionID, \
                            ruleID, \
                            "", \
                            ruleMessage, \
                            queueToken, False \
                        )

                        if executionMode == EXECUTION_RECURRING

                            if interval > 0.0

                                _numericRecurringActive[i] = True

                                _numericNextExecutionTime[i] = \
                                    afCurrentTime + interval

                            endif

                        endif


                    ;----------------------------------------------------------
                    ; TRUE -> FALSE
                    ;----------------------------------------------------------

                    elseif previousActive && !conditionActive

                        _numericRecurringActive[i] = False

                        _numericNextExecutionTime[i] = 0.0


                    ;----------------------------------------------------------
                    ; TRUE -> TRUE
                    ;----------------------------------------------------------

                    elseif previousActive && conditionActive

                        if executionMode == EXECUTION_RECURRING

                            if _numericRecurringActive[i]

                                if afCurrentTime >= _numericNextExecutionTime[i]

                                    ExecuteRuleAction( \
                                        actionID, \
                                        ruleID, \
                                        "", \
                                        ruleMessage, \
                                        queueToken, True \
                                    )

                                    if interval > 0.0

                                        _numericNextExecutionTime[i] = \
                                            afCurrentTime + interval

                                    else

                                        _numericRecurringActive[i] = False

                                        _numericNextExecutionTime[i] = 0.0

                                    endif

                                endif

                            endif

                        endif

                    endif

                    _numericAPIConditionActive[i] = conditionActive

                else

                    _numericAPIConditionActive[i] = False

                    _numericRecurringActive[i] = False

                    _numericNextExecutionTime[i] = 0.0

                endif

            else

                _numericAPIConditionActive[i] = False

                _numericRecurringActive[i] = False

                _numericNextExecutionTime[i] = 0.0

            endif

        endif

        i += 1

    endwhile

EndFunction


;==============================================================================
; BOOLEAN ADAPTER RECURRING RULES
;==============================================================================

Function ProcessBooleanRecurringRules(Float afCurrentTime)
    String queueToken = PSFAPIExecutionManager.GetRuleActionQueueToken()


    if _mcmData == None

        return

    endif

    Int count = _mcmData.GetBooleanInstructionCount()
    Int i = 0

    while i < count

        if _mcmData.GetBooleanInstructionSourceType(i) == SOURCE_ADAPTER

            if _mcmData.IsBooleanInstructionEnabled(i)

                if _booleanRecurringActive[i]

                    if afCurrentTime >= _booleanNextExecutionTime[i]

                        String ruleNamespace = \
                            _mcmData.GetBooleanInstructionNamespace(i)

                        Int stateID = \
                            _registry.GetStateID(ruleNamespace)

                        if stateID >= 0

                            Bool currentValue = \
                                _stateStore.GetCurrentState(stateID)

                            Bool requiredValue = \
                                _mcmData.GetBooleanInstructionRequiredValue(i)

                            if currentValue == requiredValue

                                ExecuteBooleanRuleAction(i, stateID, queueToken, True)

                                Float interval = \
                                    _mcmData.GetBooleanInstructionExecutionInterval(i)

                                if interval > 0.0

                                    _booleanNextExecutionTime[i] = \
                                        afCurrentTime + interval

                                else

                                    _booleanRecurringActive[i] = False

                                    _booleanNextExecutionTime[i] = 0.0

                                endif

                            else

                                _booleanRecurringActive[i] = False

                                _booleanNextExecutionTime[i] = 0.0

                            endif

                        else

                            _booleanRecurringActive[i] = False

                            _booleanNextExecutionTime[i] = 0.0

                        endif

                    endif

                endif

            endif

        endif

        i += 1

    endwhile

EndFunction


;==============================================================================
; NUMERIC ADAPTER RULE INITIAL EVALUATION
;==============================================================================

Function ProcessNumericAdapterRules(Float afCurrentTime)
    String queueToken = PSFAPIExecutionManager.GetRuleActionQueueToken()

    if _mcmData == None || _stateStore == None
        return
    endif

    Int count = _mcmData.GetNumericInstructionCount()
    Int i = 0
    while i < count && i < 64
        if _mcmData.GetNumericInstructionSourceType(i) == SOURCE_ADAPTER
            if _mcmData.IsNumericInstructionEnabled(i)
                String ruleNamespace = _mcmData.GetNumericInstructionNamespace(i)
                if _stateStore.HasNumericState(ruleNamespace)
                    Float currentValue = _stateStore.GetNumericState(ruleNamespace)
                    Bool matches = EvaluateNumericCondition( \
                        _mcmData.GetNumericInstructionOperator(i), \
                        currentValue, \
                        _mcmData.GetNumericInstructionThreshold(i) \
                    )
                    if matches && !_numericAdapterConditionActive[i]
                        _numericAdapterConditionActive[i] = True
                        Debug.Trace("[PSF][RuleManager] Initial numeric adapter match: " + ruleNamespace)
                        ExecuteNumericRuleAction(i, 0, queueToken, False)
                        if _mcmData.GetNumericInstructionExecutionMode(i) == EXECUTION_RECURRING
                            Float interval = _mcmData.GetNumericInstructionExecutionInterval(i)
                            if interval > 0.0
                                _numericRecurringActive[i] = True
                                _numericNextExecutionTime[i] = afCurrentTime + interval
                            endif
                        endif
                    elseif !matches
                        _numericAdapterConditionActive[i] = False
                        _numericRecurringActive[i] = False
                        _numericNextExecutionTime[i] = 0.0
                    endif
                endif
            else
                _numericAdapterConditionActive[i] = False
                _numericRecurringActive[i] = False
                _numericNextExecutionTime[i] = 0.0
            endif
        endif
        i += 1
    endwhile
EndFunction


;==============================================================================
; NUMERIC ADAPTER RECURRING RULES
;==============================================================================

Function ProcessNumericRecurringRules(Float afCurrentTime)
    String queueToken = PSFAPIExecutionManager.GetRuleActionQueueToken()


    if _mcmData == None

        return

    endif

    Int count = _mcmData.GetNumericInstructionCount()
    Int i = 0

    while i < count

        if _mcmData.GetNumericInstructionSourceType(i) == SOURCE_ADAPTER

            if _mcmData.IsNumericInstructionEnabled(i)

                if _numericRecurringActive[i]

                    if afCurrentTime >= _numericNextExecutionTime[i]

                        String ruleNamespace = \
                            _mcmData.GetNumericInstructionNamespace(i)

                        Int stateID = \
                            _registry.GetStateID(ruleNamespace)

                        if stateID >= 0

                            if _stateStore.HasNumericState(ruleNamespace)

                            Float currentValue = \
                                _stateStore.GetNumericState(ruleNamespace)

                                Int ruleOperator = \
                                    _mcmData.GetNumericInstructionOperator(i)

                                Float threshold = \
                                    _mcmData.GetNumericInstructionThreshold(i)

                                Bool conditionActive = \
                                    EvaluateNumericCondition( \
                                        ruleOperator, \
                                        currentValue, \
                                        threshold \
                                    )

                                if conditionActive

                                    ExecuteNumericRuleAction(i, stateID, queueToken, True)

                                    Float interval = \
                                        _mcmData.GetNumericInstructionExecutionInterval(i)

                                    if interval > 0.0

                                        _numericNextExecutionTime[i] = \
                                            afCurrentTime + interval

                                    else

                                        _numericRecurringActive[i] = False

                                        _numericNextExecutionTime[i] = 0.0

                                    endif

                                else

                                    _numericRecurringActive[i] = False

                                    _numericNextExecutionTime[i] = 0.0

                                endif

                            else

                                Float interval = \
                                    _mcmData.GetNumericInstructionExecutionInterval(i)

                                if interval > 0.0

                                    _numericNextExecutionTime[i] = \
                                        afCurrentTime + interval

                                else

                                    _numericRecurringActive[i] = False

                                    _numericNextExecutionTime[i] = 0.0

                                endif

                            endif

                        else

                            _numericRecurringActive[i] = False

                            _numericNextExecutionTime[i] = 0.0

                        endif

                    endif

                endif

            endif

        endif

        i += 1

    endwhile

EndFunction


;==============================================================================
; CHECK FOR ENABLED API RULES
;==============================================================================

Bool Function HasEnabledAPIRules()

    if _mcmData == None

        return False

    endif

    Int booleanCount = \
        _mcmData.GetBooleanInstructionCount()

    Int numericCount = \
        _mcmData.GetNumericInstructionCount()

    Int i = 0

    while i < booleanCount

        if _mcmData.GetBooleanInstructionSourceType(i) == SOURCE_API

            if _mcmData.IsBooleanInstructionEnabled(i)

                return True

            endif

        endif

        i += 1

    endwhile

    i = 0

    while i < numericCount

        if _mcmData.GetNumericInstructionSourceType(i) == SOURCE_API

            if _mcmData.IsNumericInstructionEnabled(i)

                return True

            endif

        endif

        i += 1

    endwhile

    return False

EndFunction


;==============================================================================
; UPDATE EXECUTION SCHEDULER
;==============================================================================

Bool Function HasNumericAdapterRules()
    if _mcmData == None
        return False
    endif
    Int i = 0
    Int count = _mcmData.GetNumericInstructionCount()
    while i < count && i < 64
        if _mcmData.GetNumericInstructionSourceType(i) == SOURCE_ADAPTER
            return True
        endif
        i += 1
    endwhile
    ; Keep a slow heartbeat so newly added adapter rules are discovered.
    return True
EndFunction


Function UpdateExecutionScheduler()

    if !_initialized

        return

    endif

    if !PrepareGlobalRuleSession()
        _executionTimerRunning = False
        return
    endif

    Float currentTime = \
        Utility.GetCurrentRealTime()

    Float nextDelay = \
        GetNextExecutionDelay(currentTime)

    Bool hasAPIRules = \
        HasEnabledAPIRules()

    ;--------------------------------------------------------------------------
    ; API rules must be polled regularly.
    ;--------------------------------------------------------------------------

    if hasAPIRules || HasNumericAdapterRules()

        if nextDelay <= 0.0

            nextDelay = SchedulerMinimumInterval

        elseif nextDelay > SchedulerMinimumInterval

            nextDelay = SchedulerMinimumInterval

        endif

    endif

    if nextDelay > 0.0

        RegisterForSingleUpdate(nextDelay)

        _executionTimerRunning = True

    else

        _executionTimerRunning = False

    endif

EndFunction


;==============================================================================
; GET NEXT EXECUTION DELAY
;==============================================================================

Float Function GetNextExecutionDelay(Float afCurrentTime)

    Float nearestTime = 0.0
    Bool foundExecution = False

    Int booleanCount = \
        _mcmData.GetBooleanInstructionCount()

    Int numericCount = \
        _mcmData.GetNumericInstructionCount()

    Int i = 0


    ;--------------------------------------------------------------------------
    ; BOOLEAN
    ;--------------------------------------------------------------------------

    while i < booleanCount

        if _booleanRecurringActive[i]

            Float executionTime = \
                _booleanNextExecutionTime[i]

            if !foundExecution || executionTime < nearestTime

                nearestTime = executionTime

                foundExecution = True

            endif

        endif

        i += 1

    endwhile


    ;--------------------------------------------------------------------------
    ; NUMERIC
    ;--------------------------------------------------------------------------

    i = 0

    while i < numericCount

        if _numericRecurringActive[i]

            Float executionTime = \
                _numericNextExecutionTime[i]

            if !foundExecution || executionTime < nearestTime

                nearestTime = executionTime

                foundExecution = True

            endif

        endif

        i += 1

    endwhile


    if !foundExecution

        return 0.0

    endif

    Float delay = \
        nearestTime - afCurrentTime

    if delay < SchedulerMinimumInterval

        delay = SchedulerMinimumInterval

    endif

    return delay

EndFunction


;==============================================================================
; RESET BOOLEAN RULE EXECUTION STATE
;==============================================================================

Function ResetBooleanRuleExecutionState(Int aiIndex)

    if aiIndex < 0 || aiIndex >= 64

        return

    endif

    _booleanRecurringActive[aiIndex] = False

    _booleanNextExecutionTime[aiIndex] = 0.0

    _booleanAPIConditionActive[aiIndex] = False

    UpdateExecutionScheduler()

EndFunction


;==============================================================================
; RESET NUMERIC RULE EXECUTION STATE
;==============================================================================

Function ResetNumericRuleExecutionState(Int aiIndex)

    if aiIndex < 0 || aiIndex >= 64

        return

    endif

    _numericRecurringActive[aiIndex] = False

    _numericNextExecutionTime[aiIndex] = 0.0

    _numericAPIConditionActive[aiIndex] = False
    _numericAdapterConditionActive[aiIndex] = False

    UpdateExecutionScheduler()

EndFunction


;==============================================================================
; BOOLEAN RUNTIME GETTERS
;==============================================================================

Bool Function IsBooleanRuleRecurringActive(Int aiIndex)

    if aiIndex < 0 || aiIndex >= 64

        return False

    endif

    return _booleanRecurringActive[aiIndex]

EndFunction


Float Function GetBooleanRuleNextExecution(Int aiIndex)

    if aiIndex < 0 || aiIndex >= 64

        return 0.0

    endif

    return _booleanNextExecutionTime[aiIndex]

EndFunction


;==============================================================================
; NUMERIC RUNTIME GETTERS
;==============================================================================

Bool Function IsNumericRuleRecurringActive(Int aiIndex)

    if aiIndex < 0 || aiIndex >= 64

        return False

    endif

    return _numericRecurringActive[aiIndex]

EndFunction


Float Function GetNumericRuleNextExecution(Int aiIndex)

    if aiIndex < 0 || aiIndex >= 64

        return 0.0

    endif

    return _numericNextExecutionTime[aiIndex]

EndFunction


;==============================================================================
; RULE COUNTS
;==============================================================================

Int Function GetNumericRuleCount()

    if _mcmData == None

        return 0

    endif

    return _mcmData.GetNumericInstructionCount()

EndFunction


Int Function GetBooleanRuleCount()

    if _mcmData == None

        return 0

    endif

    return _mcmData.GetBooleanInstructionCount()

EndFunction


Int Function GetRuleCount()

    if _mcmData == None

        return 0

    endif

    return _mcmData.GetRuleCount()

EndFunction


;==============================================================================
; STATUS
;==============================================================================

Bool Function IsInitialized()

    return _initialized

EndFunction


Bool Function IsExecutionSchedulerRunning()

    return _executionTimerRunning

EndFunction


;==============================================================================
; END OF FILE
;==============================================================================



Bool Function ExecuteRuleAction(Int aiActionID, Int aiRuleID, String asNamespace, String asMessage, String asQueueToken = "", Bool abRepeat = False)
    if !IsGlobalRuleSessionReady()
        return False
    endif
    if aiActionID >= 10000
        if _actionManager == None || !_actionManager.IsReady() || asQueueToken == ""
            Debug.Trace("[PSF ACTION QUEUE] Rejected unavailable worker/token. RuleID=" + aiRuleID)
            return False
        endif
        PSFLogging.SetCategoryEnabled(6, True)
        Int ticket = PSFAPIExecutionManager.EnqueueRuleAPIAction(asQueueToken, aiActionID, aiRuleID, abRepeat)
        PSFLogging.WriteLog(6, "[PSF ACTION QUEUE] RuleID=" + aiRuleID + " ActionID=" + aiActionID + " Repeat=" + abRepeat + " Ticket=" + ticket)
        if ticket > 0
            _actionManager.WakeRuleActionWorker()
            EmitRuleNotifications(aiRuleID, aiActionID, asMessage)
        endif
        return ticket >= 0
    endif

    Float actionStarted = Utility.GetCurrentRealTime()

    Bool actionSucceeded = ExecuteRuleActionCore(aiActionID, aiRuleID, asNamespace, asMessage)

    Float actionElapsed = Utility.GetCurrentRealTime() - actionStarted

    Debug.Trace("[PSF ACTION PERF] RuleID=" + aiRuleID + " ActionID=" + aiActionID + " Namespace=" + asNamespace + " Success=" + actionSucceeded + " Duration=" + actionElapsed)

    if actionSucceeded
        EmitRuleNotifications(aiRuleID, aiActionID, asMessage)
    endif

    return actionSucceeded

EndFunction

Bool Function ExecuteRuleActionCore(Int aiActionID, Int aiRuleID, String asNamespace, String asMessage)
    if aiActionID < 10000
        return _actionManager.ExecuteByIDWithContext(aiActionID, aiRuleID, asNamespace, asMessage)
    endif
    if ServiceHub == None || _apiExecutionManager == None
        return False
    endif
    PSFAPIActionConfigurationManager config = ServiceHub.GetAPIActionConfigurationManager()
    if config == None
        return False
    endif
    if !config.IsConfigurationReady()
        if !ServiceHub.InitializeAPIActionConfigurationManager()
            return False
        endif
    endif
    return _apiExecutionManager.ExecuteSavedRuleAction(config, aiActionID)
EndFunction


;==============================================================================
; RULE REMOVAL - RUNTIME STATE COMPACTION
;==============================================================================

Bool Function CompactBooleanRuleRuntimeState(Int aiRemovedIndex, Int aiPreviousCount)

    if !_initialized
        return False
    endif

    if aiPreviousCount < 1 || aiPreviousCount > 64
        return False
    endif

    if aiRemovedIndex < 0 || aiRemovedIndex >= aiPreviousCount
        return False
    endif

    if _booleanRecurringActive.Length < aiPreviousCount || _booleanNextExecutionTime.Length < aiPreviousCount || _booleanAPIConditionActive.Length < aiPreviousCount
        return False
    endif

    Int i = aiRemovedIndex
    Int lastIndex = aiPreviousCount - 1

    while i < lastIndex

        _booleanRecurringActive[i] = _booleanRecurringActive[i + 1]
        _booleanNextExecutionTime[i] = _booleanNextExecutionTime[i + 1]
        _booleanAPIConditionActive[i] = _booleanAPIConditionActive[i + 1]

        i += 1

    endwhile

    _booleanRecurringActive[lastIndex] = False
    _booleanNextExecutionTime[lastIndex] = 0.0
    _booleanAPIConditionActive[lastIndex] = False

    Debug.Trace("[PSF][RuleManager] Boolean runtime state compacted at index " + aiRemovedIndex)

    return True

EndFunction


Bool Function CompactNumericRuleRuntimeState(Int aiRemovedIndex, Int aiPreviousCount)

    if !_initialized
        return False
    endif

    if aiPreviousCount < 1 || aiPreviousCount > 64
        return False
    endif

    if aiRemovedIndex < 0 || aiRemovedIndex >= aiPreviousCount
        return False
    endif

    if _numericRecurringActive.Length < aiPreviousCount || _numericNextExecutionTime.Length < aiPreviousCount || _numericAPIConditionActive.Length < aiPreviousCount || _numericAdapterConditionActive.Length < aiPreviousCount
        return False
    endif

    Int i = aiRemovedIndex
    Int lastIndex = aiPreviousCount - 1

    while i < lastIndex

        _numericRecurringActive[i] = _numericRecurringActive[i + 1]
        _numericNextExecutionTime[i] = _numericNextExecutionTime[i + 1]
        _numericAPIConditionActive[i] = _numericAPIConditionActive[i + 1]
        _numericAdapterConditionActive[i] = _numericAdapterConditionActive[i + 1]

        i += 1

    endwhile

    _numericRecurringActive[lastIndex] = False
    _numericNextExecutionTime[lastIndex] = 0.0
    _numericAPIConditionActive[lastIndex] = False
    _numericAdapterConditionActive[lastIndex] = False

    Debug.Trace("[PSF][RuleManager] Numeric runtime state compacted at index " + aiRemovedIndex)

    return True

EndFunction


; The existing API adapter session hook also calls this for rule-empty saves.
; No additional timer and no file read on the normal matching-session path.
Bool Function PrepareGlobalRuleSession()
    if !_initialized || _mcmData == None
        return False
    endif
    String session = PSFAPIExecutionManager.GetRuntimeSessionID()
    if session == ""
        return False
    endif
    Int result = _mcmData.EnsureGlobalSeedSession(session)
    if result <= 0
        return False
    endif
    Int serial = _mcmData.GetGlobalLiveRefreshSerial()
    if _globalRuleRuntimeSession != session || _globalRuleRuntimeSerial != serial
        ; Drop all timer and edge state from the previous runtime session.
        _booleanRecurringActive = new Bool[64]
        _booleanNextExecutionTime = new Float[64]
        _numericRecurringActive = new Bool[64]
        _numericNextExecutionTime = new Float[64]
        _booleanAPIConditionActive = new Bool[64]
        _numericAPIConditionActive = new Bool[64]
        _numericAdapterConditionActive = new Bool[64]
        _executionTimerRunning = False
        _globalRuleRuntimeSession = session
        _globalRuleRuntimeSerial = serial
        Debug.Trace("[PSF GLOBAL SESSION] Rule runtime reset. Result=" + result)
    endif
    return True
EndFunction

Bool Function IsGlobalRuleSessionReady()
    if _mcmData == None
        return False
    endif
    String session = PSFAPIExecutionManager.GetRuntimeSessionID()
    if session == "" || _globalRuleRuntimeSession != session || _globalRuleRuntimeSerial != _mcmData.GetGlobalLiveRefreshSerial()
        return False
    endif
    return _mcmData.EnsureGlobalSeedSession(session) > 0
EndFunction

Bool Function NeedsGlobalRuleRuntimeRefresh()
    If _mcmData == None
        Return False
    EndIf
    Return _globalRuleRuntimeSerial != _mcmData.GetGlobalLiveRefreshSerial()
EndFunction


; ARGUS NATIVE RULE INDEX SYNCHRONIZATION

String _nativeRuleIndexToken = ""
Int _nativeRuleRefreshSerial = -1
Int _nativeRuleActivationRevision = -1

Bool Function EnsureNativeRuleIndex(String asToken)

    if asToken == "" || _mcmData == None
        return False
    endif

    if _mcmData.GlobalDefinitionsDirty()
        return False
    endif

    Int serial = _mcmData.GetGlobalLiveRefreshSerial()
    Int activation = _mcmData.GetRuntimeActivationRevision()

    if _nativeRuleIndexToken == asToken && _nativeRuleRefreshSerial == serial && _nativeRuleActivationRevision == activation
        return True
    endif

    String[] booleanNamespaces = new String[64]
    String[] numericNamespaces = new String[64]

    Int bc = _mcmData.GetBooleanInstructionCount()
    Int nc = _mcmData.GetNumericInstructionCount()

    if bc < 0 || bc > 64 || nc < 0 || nc > 64
        return False
    endif

    Int i = 0

    while i < bc
        if _mcmData.IsBooleanInstructionEnabled(i)
            if _mcmData.GetBooleanInstructionSourceType(i) == SOURCE_ADAPTER
                booleanNamespaces[i] = _mcmData.GetBooleanInstructionNamespace(i)
            endif
        endif
        i += 1
    endwhile

    i = 0

    while i < nc
        if _mcmData.IsNumericInstructionEnabled(i)
            if _mcmData.GetNumericInstructionSourceType(i) == SOURCE_ADAPTER
                numericNamespaces[i] = _mcmData.GetNumericInstructionNamespace(i)
            endif
        endif
        i += 1
    endwhile

    if _mcmData.GlobalDefinitionsDirty() || _mcmData.GetGlobalLiveRefreshSerial() != serial || _mcmData.GetRuntimeActivationRevision() != activation
        return False
    endif

    if PSFAPIExecutionManager.GetRuleActionQueueToken() != asToken
        return False
    endif

    if !PSFAPIExecutionManager.RebuildRuntimeRuleIndex(asToken, booleanNamespaces, numericNamespaces)
        return False
    endif

    if _mcmData.GlobalDefinitionsDirty() || _mcmData.GetGlobalLiveRefreshSerial() != serial || _mcmData.GetRuntimeActivationRevision() != activation || PSFAPIExecutionManager.GetRuleActionQueueToken() != asToken
        return False
    endif

    _nativeRuleIndexToken = asToken
    _nativeRuleRefreshSerial = serial
    _nativeRuleActivationRevision = activation

    return True

EndFunction

;==============================================================================
; INDEPENDENT RULE NOTIFICATIONS
;==============================================================================

Function EmitRuleNotifications(Int aiRuleID, Int aiActionID, String asMessage)

    if _mcmData == None || asMessage == ""
        return
    endif

    ; Preserve the existing legacy Notification action.
    ; It already handles its own log and HUD output.

    if aiActionID == 1000
        return
    endif

    Bool notifyDebug = False
    Bool notifyHUD = False

    Int ruleIndex = _mcmData.FindBooleanRuleIndexByID(aiRuleID)

    if ruleIndex >= 0

        notifyDebug = \
            _mcmData.GetBooleanInstructionDebugNotification(ruleIndex)

        notifyHUD = \
            _mcmData.GetBooleanInstructionHUDNotification(ruleIndex)

    else

        ruleIndex = _mcmData.FindNumericRuleIndexByID(aiRuleID)

        if ruleIndex < 0
            return
        endif

        notifyDebug = \
            _mcmData.GetNumericInstructionDebugNotification(ruleIndex)

        notifyHUD = \
            _mcmData.GetNumericInstructionHUDNotification(ruleIndex)

    endif

    if notifyDebug
        PSFLogging.WriteNotification(asMessage)
    endif

    if notifyHUD
        Debug.Notification(asMessage)
    endif

EndFunction


; Operators 6-8 are only evaluated for real state transitions.
Bool Function EvaluateNumericChange(Int aiOperator, Float afOldValue, Float afNewValue)
    if aiOperator == 6
        return afNewValue > afOldValue
    elseif aiOperator == 7
        return afNewValue < afOldValue
    elseif aiOperator == 8
        return afNewValue != afOldValue
    endif
    return False
EndFunction
