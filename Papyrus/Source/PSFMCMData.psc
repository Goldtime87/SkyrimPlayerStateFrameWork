
Scriptname PSFMCMData extends Quest

;==============================================================================
; Player State Framework (PSF)
;
; MCM DATA / PLAYER INSTRUCTION STORAGE
;
; Responsibilities:
;     - Store player instructions created through MCM
;     - Store player instructions imported externally
;     - Provide controlled read/write access to rule data
;
; Does NOT:
;     - Detect states
;     - Evaluate conditions
;     - Execute actions
;     - Own runtime timers
;
; PSFRuleEditor:
;     - Edits rules created through the MCM
;
; PSFRuleManager:
;     - Evaluates rules
;     - Owns runtime execution timing
;
; PSFRuleImporter:
;     - Can create externally defined rules through the import interface
;
; API RULE DATA:
;
;     API rules store:
;
;         Source Type
;         API Script Name
;         API Function Name
;         API Definition ID
;         API Parameter
;
;     API Definition ID identifies the PSF-supported execution definition.
;
;     API Parameter contains the runtime parameter required by that
;     definition, for example "Health" for Actor.GetActorValue().
;
;==============================================================================


;==============================================================================
; CONSTANTS
;==============================================================================

Int Property SOURCE_ADAPTER = 0 AutoReadOnly

Int Property SOURCE_API = 1 AutoReadOnly


Int Property EXECUTION_ONCE = 0 AutoReadOnly

Int Property EXECUTION_RECURRING = 1 AutoReadOnly


Int Property OP_GREATER_THAN = 0 AutoReadOnly

Int Property OP_GREATER_EQUAL = 1 AutoReadOnly

Int Property OP_LESS_THAN = 2 AutoReadOnly

Int Property OP_LESS_EQUAL = 3 AutoReadOnly

Int Property OP_EQUAL = 4 AutoReadOnly

Int Property OP_NOT_EQUAL = 5 AutoReadOnly
Int Property OP_VALUE_INCREASED = 6 AutoReadOnly
Int Property OP_VALUE_DECREASED = 7 AutoReadOnly
Int Property OP_VALUE_CHANGED = 8 AutoReadOnly


;==============================================================================
; INITIALIZATION
;==============================================================================

Bool _initialized = False


;==============================================================================
; FRAMEWORK SETTINGS
;==============================================================================

Bool _frameworkEnabled = True

Bool _debugLoggingEnabled = False

Bool _stateNotificationsEnabled = True

String _frameworkVersion = "1.0.0"


;==============================================================================
; BOOLEAN STORAGE
;==============================================================================

String[] _booleanNamespaces

Bool[] _booleanRequiredValues

Int[] _booleanActionIDs

Bool[] _booleanEnabled

String[] _booleanMessages
String[] _booleanRuleNames
Bool[] _booleanDebugNotification
Bool[] _booleanHUDNotification

Int[] _booleanExecutionModes

Float[] _booleanExecutionIntervals

Int[] _booleanSourceTypes

String[] _booleanAPIScriptNames

String[] _booleanAPIFunctionNames

Int[] _booleanAPIDefinitionIDs

String[] _booleanAPIParameters

Int[] _booleanRuleIDs

Int _booleanInstructionCount = 0


;==============================================================================
; NUMERIC STORAGE
;==============================================================================

String[] _numericNamespaces

Int[] _numericOperators

Float[] _numericThresholds

Int[] _numericActionIDs

Bool[] _numericEnabled

String[] _numericMessages
String[] _numericRuleNames
Bool[] _numericDebugNotification
Bool[] _numericHUDNotification

Int[] _numericExecutionModes

Float[] _numericExecutionIntervals

Int[] _numericSourceTypes

String[] _numericAPIScriptNames

String[] _numericAPIFunctionNames

Int[] _numericAPIDefinitionIDs

String[] _numericAPIParameters

Int[] _numericRuleIDs

Int _numericInstructionCount = 0


;==============================================================================
; RULE ID
;==============================================================================

Int _nextRuleID = 0

; 146.2D3: runtime-session migration result. Never a global activation flag.
String _globalSeedCheckedSession = ""
String _globalSeedBusySession = ""
Int _globalSeedSessionResult = 0
Bool _globalSeedSeen = False
; D4: lineage and activation remain save-local; definitions are global.
String _globalLiveDatabaseID = ""
Int _globalLiveRevision = 0
Int _globalLiveBaseNextID = 0
Bool _globalLiveDirty = False
Int _globalLiveRefreshSerial = 0
Int _runtimeActivationRevision = 0

; 146.2C: save-local package membership. Zero means standalone.
String[] _managedPackageNames
Int[] _booleanPackageSlots
Int[] _numericPackageSlots


;==============================================================================
; INITIALIZATION
;==============================================================================

Function Initialize()

    if _initialized

        return

    endif


    ;--------------------------------------------------------------------------
    ; BOOLEAN STORAGE
    ;--------------------------------------------------------------------------

    _booleanNamespaces = new String[64]

    _booleanRequiredValues = new Bool[64]

    _booleanActionIDs = new Int[64]

    _booleanEnabled = new Bool[64]

    _booleanMessages = new String[64]
    _booleanRuleNames = new String[64]
    _booleanDebugNotification = new Bool[64]
    _booleanHUDNotification = new Bool[64]

    _booleanExecutionModes = new Int[64]

    _booleanExecutionIntervals = new Float[64]

    _booleanSourceTypes = new Int[64]

    _booleanAPIScriptNames = new String[64]

    _booleanAPIFunctionNames = new String[64]

    _booleanAPIDefinitionIDs = new Int[64]

    _booleanAPIParameters = new String[64]

    _booleanRuleIDs = new Int[64]


    ;--------------------------------------------------------------------------
    ; NUMERIC STORAGE
    ;--------------------------------------------------------------------------

    _numericNamespaces = new String[64]

    _numericOperators = new Int[64]

    _numericThresholds = new Float[64]

    _numericActionIDs = new Int[64]

    _numericEnabled = new Bool[64]

    _numericMessages = new String[64]
    _numericRuleNames = new String[64]
    _numericDebugNotification = new Bool[64]
    _numericHUDNotification = new Bool[64]

    _numericExecutionModes = new Int[64]

    _numericExecutionIntervals = new Float[64]

    _numericSourceTypes = new Int[64]

    _numericAPIScriptNames = new String[64]

    _numericAPIFunctionNames = new String[64]

    _numericAPIDefinitionIDs = new Int[64]

    _numericAPIParameters = new String[64]

    _numericRuleIDs = new Int[64]


    ;--------------------------------------------------------------------------
    ; COUNTERS
    ;--------------------------------------------------------------------------

    _booleanInstructionCount = 0

    _numericInstructionCount = 0

    _nextRuleID = 0
    _managedPackageNames = new String[32]
    _booleanPackageSlots = new Int[64]
    _numericPackageSlots = new Int[64]


    _initialized = True


    Debug.Trace("[PSF] MCM Data initialized.")

EndFunction


;==============================================================================
; INITIALIZATION ACCESS
;==============================================================================

Function EnsureInitialized()

    if !_initialized

        Initialize()

    endif

EndFunction


Bool Function IsInitialized()

    return _initialized

EndFunction


;==============================================================================
; FRAMEWORK SETTINGS ACCESS
;==============================================================================

Bool Function IsFrameworkEnabled()

    EnsureInitialized()

    return _frameworkEnabled

EndFunction


Bool Function IsDebugLoggingEnabled()

    EnsureInitialized()

    return _debugLoggingEnabled

EndFunction


Bool Function AreStateNotificationsEnabled()

    EnsureInitialized()

    return _stateNotificationsEnabled

EndFunction


String Function GetFrameworkVersion()

    return _frameworkVersion

EndFunction


Function SetFrameworkEnabled(Bool abEnabled)
    Int queueMutationTicket = PSFAPIExecutionManager.BeginRuleActionMutation()
    SetFrameworkEnabledH9B2Core(abEnabled)
    if queueMutationTicket > 0
        PSFAPIExecutionManager.EndRuleActionMutation(queueMutationTicket)
    endif
EndFunction

Function SetFrameworkEnabledH9B2Core(Bool abEnabled)

    EnsureInitialized()

    _frameworkEnabled = abEnabled

    Debug.Trace("[PSF] Framework Enabled = " + _frameworkEnabled)

EndFunction


Function SetDebugLoggingEnabled(Bool abEnabled)

    EnsureInitialized()

    _debugLoggingEnabled = abEnabled

    Debug.Trace("[PSF] Debug Logging Enabled = " + _debugLoggingEnabled)

EndFunction


Function SetStateNotificationsEnabled(Bool abEnabled)

    EnsureInitialized()

    _stateNotificationsEnabled = abEnabled

    Debug.Trace("[PSF] State Notifications Enabled = " + _stateNotificationsEnabled)

EndFunction


;==============================================================================
; BOOLEAN INSTRUCTION CREATION
;==============================================================================

Int Function AddBooleanInstruction(String asNamespace, Bool abRequired, Int aiActionID)
    PSFLogging.WriteLog(8, "[RULE CREATE DIAG] Checking database edit permission")
    If !CanEditGlobalDefinitions()
        Return -1
    EndIf
    PSFLogging.WriteLog(8, "[RULE CREATE DIAG] Edit permitted. NextRuleID=" + _nextRuleID)
    If _nextRuleID >= 2147483646
        Return -1
    EndIf
    Int queueMutationTicket = PSFAPIExecutionManager.BeginRuleActionMutation()
    PSFLogging.WriteLog(8, "[RULE CREATE DIAG] Mutation ticket=" + queueMutationTicket)
    If queueMutationTicket <= 0
        Return -1
    EndIf
    Int queueMutationResult = AddBooleanInstructionH9B2Core(asNamespace, abRequired, aiActionID)
    PSFLogging.WriteLog(8, "[RULE CREATE DIAG] Core result=" + queueMutationResult)
    If queueMutationResult >= 0
        MarkGlobalDefinitionsDirty()
    EndIf
    if queueMutationTicket > 0
        PSFAPIExecutionManager.EndRuleActionMutation(queueMutationTicket)
    endif
    return queueMutationResult
EndFunction

Int Function AddBooleanInstructionH9B2Core(String asNamespace, Bool abRequired, Int aiActionID)

    EnsureInitialized()


    if _booleanInstructionCount >= 64

        Debug.Trace("[PSF] ERROR: Maximum Boolean instruction count reached.")

        return -1

    endif


    Int index = _booleanInstructionCount

    Int ruleID = _nextRuleID


    _booleanNamespaces[index] = asNamespace

    _booleanRequiredValues[index] = abRequired

    _booleanActionIDs[index] = aiActionID

    _booleanEnabled[index] = True

    EnsureNotificationArrays()
    EnsureRuleNameArrays()
    _booleanMessages[index] = ""
    _booleanRuleNames[index] = ""
    _booleanDebugNotification[index] = False
    _booleanHUDNotification[index] = False

    _booleanExecutionModes[index] = EXECUTION_ONCE

    _booleanExecutionIntervals[index] = 0.0

    _booleanSourceTypes[index] = SOURCE_ADAPTER

    _booleanAPIScriptNames[index] = ""

    _booleanAPIFunctionNames[index] = ""

    _booleanAPIDefinitionIDs[index] = -1

    _booleanAPIParameters[index] = ""

    _booleanRuleIDs[index] = ruleID
    EnsureManagedPackages()
    _booleanPackageSlots[index] = 0


    _booleanInstructionCount += 1

    _nextRuleID += 1


    Debug.Trace("[PSF] Added Boolean Adapter Instruction. Rule ID = " + ruleID)


    return ruleID

EndFunction


;==============================================================================
; BOOLEAN API INSTRUCTION CREATION
;
; Existing signature deliberately preserved.
;
; API Definition ID and API Parameter are assigned afterwards through:
;
;     SetBooleanInstructionAPIDefinition()
;     SetBooleanInstructionAPIParameter()
;
;==============================================================================

Int Function AddBooleanAPIInstruction(String asScriptName, String asFunctionName, Bool abRequired, Int aiActionID)
    If !CanEditGlobalDefinitions()
        Return -1
    EndIf
    If _nextRuleID >= 2147483646
        Return -1
    EndIf
    Int queueMutationTicket = PSFAPIExecutionManager.BeginRuleActionMutation()
    If queueMutationTicket <= 0
        Return -1
    EndIf
    Int queueMutationResult = AddBooleanAPIInstructionH9B2Core(asScriptName, asFunctionName, abRequired, aiActionID)
    If queueMutationResult >= 0
        MarkGlobalDefinitionsDirty()
    EndIf
    if queueMutationTicket > 0
        PSFAPIExecutionManager.EndRuleActionMutation(queueMutationTicket)
    endif
    return queueMutationResult
EndFunction

Int Function AddBooleanAPIInstructionH9B2Core(String asScriptName, String asFunctionName, Bool abRequired, Int aiActionID)

    EnsureInitialized()


    if _booleanInstructionCount >= 64

        Debug.Trace("[PSF] ERROR: Maximum Boolean instruction count reached.")

        return -1

    endif


    Int index = _booleanInstructionCount

    Int ruleID = _nextRuleID


    _booleanNamespaces[index] = ""

    _booleanRequiredValues[index] = abRequired

    _booleanActionIDs[index] = aiActionID

    _booleanEnabled[index] = True

    EnsureNotificationArrays()
    EnsureRuleNameArrays()
    _booleanMessages[index] = ""
    _booleanRuleNames[index] = ""
    _booleanDebugNotification[index] = False
    _booleanHUDNotification[index] = False

    _booleanExecutionModes[index] = EXECUTION_ONCE

    _booleanExecutionIntervals[index] = 0.0

    _booleanSourceTypes[index] = SOURCE_API

    _booleanAPIScriptNames[index] = asScriptName

    _booleanAPIFunctionNames[index] = asFunctionName

    _booleanAPIDefinitionIDs[index] = -1

    _booleanAPIParameters[index] = ""

    _booleanRuleIDs[index] = ruleID
    EnsureManagedPackages()
    _booleanPackageSlots[index] = 0


    _booleanInstructionCount += 1

    _nextRuleID += 1


    Debug.Trace("[PSF] Added Boolean API Instruction. Rule ID = " + ruleID)


    return ruleID

EndFunction


;==============================================================================
; NUMERIC INSTRUCTION CREATION
;==============================================================================

Int Function AddNumericInstruction(String asNamespace, Int aiOperator, Float afThreshold, Int aiActionID)
    If !CanEditGlobalDefinitions()
        Return -1
    EndIf
    If _nextRuleID >= 2147483646
        Return -1
    EndIf
    Int queueMutationTicket = PSFAPIExecutionManager.BeginRuleActionMutation()
    If queueMutationTicket <= 0
        Return -1
    EndIf
    Int queueMutationResult = AddNumericInstructionH9B2Core(asNamespace, aiOperator, afThreshold, aiActionID)
    If queueMutationResult >= 0
        MarkGlobalDefinitionsDirty()
    EndIf
    if queueMutationTicket > 0
        PSFAPIExecutionManager.EndRuleActionMutation(queueMutationTicket)
    endif
    return queueMutationResult
EndFunction

Int Function AddNumericInstructionH9B2Core(String asNamespace, Int aiOperator, Float afThreshold, Int aiActionID)

    EnsureInitialized()
    if aiOperator < 0 || aiOperator > 8
        return -1
    endif
    if aiOperator >= 6
        afThreshold = 0.0
    endif


    if _numericInstructionCount >= 64

        Debug.Trace("[PSF] ERROR: Maximum Numeric instruction count reached.")

        return -1

    endif


    Int index = _numericInstructionCount

    Int ruleID = _nextRuleID


    _numericNamespaces[index] = asNamespace

    _numericOperators[index] = aiOperator

    _numericThresholds[index] = afThreshold

    _numericActionIDs[index] = aiActionID

    _numericEnabled[index] = True

    EnsureNotificationArrays()
    EnsureRuleNameArrays()
    _numericMessages[index] = ""
    _numericRuleNames[index] = ""
    _numericDebugNotification[index] = False
    _numericHUDNotification[index] = False

    _numericExecutionModes[index] = EXECUTION_ONCE

    _numericExecutionIntervals[index] = 0.0

    _numericSourceTypes[index] = SOURCE_ADAPTER

    _numericAPIScriptNames[index] = ""

    _numericAPIFunctionNames[index] = ""

    _numericAPIDefinitionIDs[index] = -1

    _numericAPIParameters[index] = ""

    _numericRuleIDs[index] = ruleID
    EnsureManagedPackages()
    _numericPackageSlots[index] = 0


    _numericInstructionCount += 1

    _nextRuleID += 1


    Debug.Trace("[PSF] Added Numeric Adapter Instruction. Rule ID = " + ruleID)


    return ruleID

EndFunction


;==============================================================================
; NUMERIC API INSTRUCTION CREATION
;
; Existing signature deliberately preserved.
;==============================================================================

Int Function AddNumericAPIInstruction(String asScriptName, String asFunctionName, Int aiOperator, Float afThreshold, Int aiActionID)
    If !CanEditGlobalDefinitions()
        Return -1
    EndIf
    If _nextRuleID >= 2147483646
        Return -1
    EndIf
    Int queueMutationTicket = PSFAPIExecutionManager.BeginRuleActionMutation()
    If queueMutationTicket <= 0
        Return -1
    EndIf
    Int queueMutationResult = AddNumericAPIInstructionH9B2Core(asScriptName, asFunctionName, aiOperator, afThreshold, aiActionID)
    If queueMutationResult >= 0
        MarkGlobalDefinitionsDirty()
    EndIf
    if queueMutationTicket > 0
        PSFAPIExecutionManager.EndRuleActionMutation(queueMutationTicket)
    endif
    return queueMutationResult
EndFunction

Int Function AddNumericAPIInstructionH9B2Core(String asScriptName, String asFunctionName, Int aiOperator, Float afThreshold, Int aiActionID)

    EnsureInitialized()
    ; Legacy direct API rules have no state transitions.
    if aiOperator < 0 || aiOperator > 5
        return -1
    endif


    if _numericInstructionCount >= 64

        Debug.Trace("[PSF] ERROR: Maximum Numeric instruction count reached.")

        return -1

    endif


    Int index = _numericInstructionCount

    Int ruleID = _nextRuleID


    _numericNamespaces[index] = ""

    _numericOperators[index] = aiOperator

    _numericThresholds[index] = afThreshold

    _numericActionIDs[index] = aiActionID

    _numericEnabled[index] = True

    EnsureNotificationArrays()
    EnsureRuleNameArrays()
    _numericMessages[index] = ""
    _numericRuleNames[index] = ""
    _numericDebugNotification[index] = False
    _numericHUDNotification[index] = False

    _numericExecutionModes[index] = EXECUTION_ONCE

    _numericExecutionIntervals[index] = 0.0

    _numericSourceTypes[index] = SOURCE_API

    _numericAPIScriptNames[index] = asScriptName

    _numericAPIFunctionNames[index] = asFunctionName

    _numericAPIDefinitionIDs[index] = -1

    _numericAPIParameters[index] = ""

    _numericRuleIDs[index] = ruleID
    EnsureManagedPackages()
    _numericPackageSlots[index] = 0


    _numericInstructionCount += 1

    _nextRuleID += 1


    Debug.Trace("[PSF] Added Numeric API Instruction. Rule ID = " + ruleID)


    return ruleID

EndFunction


;==============================================================================
; BOOLEAN GETTERS
;==============================================================================

Int Function GetBooleanInstructionCount()

    EnsureInitialized()

    return _booleanInstructionCount

EndFunction


String Function GetBooleanInstructionNamespace(Int aiIndex)

    EnsureInitialized()

    if aiIndex < 0 || aiIndex >= _booleanInstructionCount

        return ""

    endif

    return _booleanNamespaces[aiIndex]

EndFunction


Bool Function GetBooleanInstructionRequiredValue(Int aiIndex)

    EnsureInitialized()

    if aiIndex < 0 || aiIndex >= _booleanInstructionCount

        return False

    endif

    return _booleanRequiredValues[aiIndex]

EndFunction


Int Function GetBooleanInstructionActionID(Int aiIndex)

    EnsureInitialized()

    if aiIndex < 0 || aiIndex >= _booleanInstructionCount

        return -1

    endif

    return _booleanActionIDs[aiIndex]

EndFunction


Bool Function IsBooleanInstructionEnabled(Int aiIndex)

    EnsureInitialized()

    if aiIndex < 0 || aiIndex >= _booleanInstructionCount

        return False

    endif

    return _booleanEnabled[aiIndex]

EndFunction


Int Function GetBooleanInstructionSourceType(Int aiIndex)

    EnsureInitialized()

    if aiIndex < 0 || aiIndex >= _booleanInstructionCount

        return -1

    endif

    return _booleanSourceTypes[aiIndex]

EndFunction


String Function GetBooleanInstructionAPIScript(Int aiIndex)

    EnsureInitialized()

    if aiIndex < 0 || aiIndex >= _booleanInstructionCount

        return ""

    endif

    return _booleanAPIScriptNames[aiIndex]

EndFunction


String Function GetBooleanInstructionAPIFunction(Int aiIndex)

    EnsureInitialized()

    if aiIndex < 0 || aiIndex >= _booleanInstructionCount

        return ""

    endif

    return _booleanAPIFunctionNames[aiIndex]

EndFunction


Int Function GetBooleanInstructionAPIDefinitionID(Int aiIndex)

    EnsureInitialized()

    if aiIndex < 0 || aiIndex >= _booleanInstructionCount

        return -1

    endif

    return _booleanAPIDefinitionIDs[aiIndex]

EndFunction


String Function GetBooleanInstructionAPIParameter(Int aiIndex)

    EnsureInitialized()

    if aiIndex < 0 || aiIndex >= _booleanInstructionCount

        return ""

    endif

    return _booleanAPIParameters[aiIndex]

EndFunction


String Function GetBooleanInstructionMessage(Int aiIndex)

    EnsureInitialized()

    if aiIndex < 0 || aiIndex >= _booleanInstructionCount

        return ""

    endif

    return _booleanMessages[aiIndex]

EndFunction


Int Function GetBooleanInstructionExecutionMode(Int aiIndex)

    EnsureInitialized()

    if aiIndex < 0 || aiIndex >= _booleanInstructionCount

        return EXECUTION_ONCE

    endif

    return _booleanExecutionModes[aiIndex]

EndFunction


Float Function GetBooleanInstructionExecutionInterval(Int aiIndex)

    EnsureInitialized()

    if aiIndex < 0 || aiIndex >= _booleanInstructionCount

        return 0.0

    endif

    return _booleanExecutionIntervals[aiIndex]

EndFunction


Int Function GetBooleanInstructionRuleID(Int aiIndex)

    EnsureInitialized()

    if aiIndex < 0 || aiIndex >= _booleanInstructionCount

        return -1

    endif

    return _booleanRuleIDs[aiIndex]

EndFunction


;==============================================================================
; BOOLEAN API SETTERS
;==============================================================================

Bool Function SetBooleanInstructionAPIDefinition(Int aiIndex, Int aiDefinitionID)
    If !CanEditGlobalDefinitions()
        Return False
    EndIf
    Int queueMutationTicket = PSFAPIExecutionManager.BeginRuleActionMutation()
    If queueMutationTicket <= 0
        Return False
    EndIf
    Bool queueMutationResult = SetBooleanInstructionAPIDefinitionH9B2Core(aiIndex, aiDefinitionID)
    If queueMutationResult
        MarkGlobalDefinitionsDirty()
    EndIf
    if queueMutationTicket > 0
        PSFAPIExecutionManager.EndRuleActionMutation(queueMutationTicket)
    endif
    return queueMutationResult
EndFunction

Bool Function SetBooleanInstructionAPIDefinitionH9B2Core(Int aiIndex, Int aiDefinitionID)

    EnsureInitialized()


    if aiIndex < 0 || aiIndex >= _booleanInstructionCount

        return False

    endif


    if _booleanSourceTypes[aiIndex] != SOURCE_API

        return False

    endif


    if aiDefinitionID < 0

        return False

    endif


    _booleanAPIDefinitionIDs[aiIndex] = aiDefinitionID


    return True

EndFunction


Bool Function SetBooleanInstructionAPIParameter(Int aiIndex, String asParameter)
    If !CanEditGlobalDefinitions()
        Return False
    EndIf
    Int queueMutationTicket = PSFAPIExecutionManager.BeginRuleActionMutation()
    If queueMutationTicket <= 0
        Return False
    EndIf
    Bool queueMutationResult = SetBooleanInstructionAPIParameterH9B2Core(aiIndex, asParameter)
    If queueMutationResult
        MarkGlobalDefinitionsDirty()
    EndIf
    if queueMutationTicket > 0
        PSFAPIExecutionManager.EndRuleActionMutation(queueMutationTicket)
    endif
    return queueMutationResult
EndFunction

Bool Function SetBooleanInstructionAPIParameterH9B2Core(Int aiIndex, String asParameter)

    EnsureInitialized()


    if aiIndex < 0 || aiIndex >= _booleanInstructionCount

        return False

    endif


    if _booleanSourceTypes[aiIndex] != SOURCE_API

        return False

    endif


    _booleanAPIParameters[aiIndex] = asParameter


    return True

EndFunction


;==============================================================================
; BOOLEAN SEARCH
;==============================================================================

Int Function FindBooleanInstruction(String asNamespace)

    EnsureInitialized()


    Int i = 0

    while i < _booleanInstructionCount

        if _booleanNamespaces[i] == asNamespace

            return i

        endif

        i += 1

    endwhile


    return -1

EndFunction


Int Function FindBooleanRuleIndexByID(Int aiRuleID)

    EnsureInitialized()


    Int i = 0

    while i < _booleanInstructionCount

        if _booleanRuleIDs[i] == aiRuleID

            return i

        endif

        i += 1

    endwhile


    return -1

EndFunction


Function RestoreBooleanInstructionRuleID(Int aiIndex, Int aiRuleID)
    If GlobalPersistencePresent()
        Debug.Trace("[PSF GLOBAL LIVE] Legacy import/ID restore blocked.")
        Return
    EndIf
    Int queueMutationTicket = PSFAPIExecutionManager.BeginRuleActionMutation()
    RestoreBooleanInstructionRuleIDH9B2Core(aiIndex, aiRuleID)
    if queueMutationTicket > 0
        PSFAPIExecutionManager.EndRuleActionMutation(queueMutationTicket)
    endif
EndFunction

Function RestoreBooleanInstructionRuleIDH9B2Core(Int aiIndex, Int aiRuleID)

    If aiIndex < 0
        Return
    EndIf

    If aiIndex >= _booleanInstructionCount
        Return
    EndIf

    _booleanRuleIDs[aiIndex] = aiRuleID

    If aiRuleID >= _nextRuleID
        _nextRuleID = aiRuleID + 1
    EndIf

    Debug.Trace( \
        "[PSF] Restored Boolean Rule ID " + aiRuleID + \
        " at index " + aiIndex \
    )

EndFunction


Function RestoreNumericInstructionRuleID(Int aiIndex, Int aiRuleID)
    If GlobalPersistencePresent()
        Debug.Trace("[PSF GLOBAL LIVE] Legacy import/ID restore blocked.")
        Return
    EndIf
    Int queueMutationTicket = PSFAPIExecutionManager.BeginRuleActionMutation()
    RestoreNumericInstructionRuleIDH9B2Core(aiIndex, aiRuleID)
    if queueMutationTicket > 0
        PSFAPIExecutionManager.EndRuleActionMutation(queueMutationTicket)
    endif
EndFunction

Function RestoreNumericInstructionRuleIDH9B2Core(Int aiIndex, Int aiRuleID)

    If aiIndex < 0
        Return
    EndIf

    If aiIndex >= _numericInstructionCount
        Return
    EndIf

    _numericRuleIDs[aiIndex] = aiRuleID

    If aiRuleID >= _nextRuleID
        _nextRuleID = aiRuleID + 1
    EndIf

    Debug.Trace( \
        "[PSF] Restored Numeric Rule ID " + aiRuleID + \
        " at index " + aiIndex \
    )

EndFunction


;==============================================================================
; BOOLEAN SETTERS
;==============================================================================

Bool Function SetBooleanInstructionEnabledByIndex(Int aiIndex, Bool abEnabled)
    If !CanEditGlobalDefinitions()
        Return False
    EndIf
    Int queueMutationTicket = PSFAPIExecutionManager.BeginRuleActionMutation()
    If queueMutationTicket <= 0
        Return False
    EndIf
    Bool queueMutationResult = SetBooleanInstructionEnabledByIndexH9B2Core(aiIndex, abEnabled)
    if queueMutationTicket > 0
        PSFAPIExecutionManager.EndRuleActionMutation(queueMutationTicket)
    endif
    return queueMutationResult
EndFunction

Bool Function SetBooleanInstructionEnabledByIndexH9B2Core(Int aiIndex, Bool abEnabled)

    EnsureInitialized()


    if aiIndex < 0 || aiIndex >= _booleanInstructionCount

        return False

    endif


    if _booleanEnabled[aiIndex] != abEnabled
        _booleanEnabled[aiIndex] = abEnabled
        _runtimeActivationRevision += 1
    endif

    return True

EndFunction


Bool Function SetBooleanInstructionRequiredValue(Int aiIndex, Bool abRequired)
    If !CanEditGlobalDefinitions()
        Return False
    EndIf
    Int queueMutationTicket = PSFAPIExecutionManager.BeginRuleActionMutation()
    If queueMutationTicket <= 0
        Return False
    EndIf
    Bool queueMutationResult = SetBooleanInstructionRequiredValueH9B2Core(aiIndex, abRequired)
    If queueMutationResult
        MarkGlobalDefinitionsDirty()
    EndIf
    if queueMutationTicket > 0
        PSFAPIExecutionManager.EndRuleActionMutation(queueMutationTicket)
    endif
    return queueMutationResult
EndFunction

Bool Function SetBooleanInstructionRequiredValueH9B2Core(Int aiIndex, Bool abRequired)

    EnsureInitialized()


    if aiIndex < 0 || aiIndex >= _booleanInstructionCount

        return False

    endif


    _booleanRequiredValues[aiIndex] = abRequired

    return True

EndFunction


Bool Function SetBooleanInstructionMessage(Int aiIndex, String asMessage)
    If !CanEditGlobalDefinitions()
        Return False
    EndIf
    Int queueMutationTicket = PSFAPIExecutionManager.BeginRuleActionMutation()
    If queueMutationTicket <= 0
        Return False
    EndIf
    Bool queueMutationResult = SetBooleanInstructionMessageH9B2Core(aiIndex, asMessage)
    If queueMutationResult
        MarkGlobalDefinitionsDirty()
    EndIf
    if queueMutationTicket > 0
        PSFAPIExecutionManager.EndRuleActionMutation(queueMutationTicket)
    endif
    return queueMutationResult
EndFunction

Bool Function SetBooleanInstructionMessageH9B2Core(Int aiIndex, String asMessage)

    EnsureInitialized()


    if aiIndex < 0 || aiIndex >= _booleanInstructionCount

        return False

    endif


    _booleanMessages[aiIndex] = asMessage

    return True

EndFunction


Bool Function SetBooleanInstructionExecutionMode(Int aiIndex, Int aiMode)
    If !CanEditGlobalDefinitions()
        Return False
    EndIf
    Int queueMutationTicket = PSFAPIExecutionManager.BeginRuleActionMutation()
    If queueMutationTicket <= 0
        Return False
    EndIf
    Bool queueMutationResult = SetBooleanInstructionExecutionModeH9B2Core(aiIndex, aiMode)
    If queueMutationResult
        MarkGlobalDefinitionsDirty()
    EndIf
    if queueMutationTicket > 0
        PSFAPIExecutionManager.EndRuleActionMutation(queueMutationTicket)
    endif
    return queueMutationResult
EndFunction

Bool Function SetBooleanInstructionExecutionModeH9B2Core(Int aiIndex, Int aiMode)

    EnsureInitialized()


    if aiIndex < 0 || aiIndex >= _booleanInstructionCount

        return False

    endif


    if aiMode < EXECUTION_ONCE || aiMode > EXECUTION_RECURRING

        return False

    endif


    _booleanExecutionModes[aiIndex] = aiMode


    if aiMode == EXECUTION_ONCE

        _booleanExecutionIntervals[aiIndex] = 0.0

    elseif _booleanExecutionIntervals[aiIndex] <= 0.0
        _booleanExecutionIntervals[aiIndex] = 1.0
    endif


    return True

EndFunction


Bool Function SetBooleanInstructionExecutionInterval(Int aiIndex, Float afInterval)
    If !CanEditGlobalDefinitions()
        Return False
    EndIf
    Int queueMutationTicket = PSFAPIExecutionManager.BeginRuleActionMutation()
    If queueMutationTicket <= 0
        Return False
    EndIf
    Bool queueMutationResult = SetBooleanInstructionExecutionIntervalH9B2Core(aiIndex, afInterval)
    If queueMutationResult
        MarkGlobalDefinitionsDirty()
    EndIf
    if queueMutationTicket > 0
        PSFAPIExecutionManager.EndRuleActionMutation(queueMutationTicket)
    endif
    return queueMutationResult
EndFunction

Bool Function SetBooleanInstructionExecutionIntervalH9B2Core(Int aiIndex, Float afInterval)

    EnsureInitialized()


    if aiIndex < 0 || aiIndex >= _booleanInstructionCount

        return False

    endif


    if afInterval <= 0.0

        return False

    endif


    _booleanExecutionIntervals[aiIndex] = afInterval

    return True

EndFunction


;==============================================================================
; NUMERIC GETTERS
;==============================================================================

Int Function GetNumericInstructionCount()

    EnsureInitialized()

    return _numericInstructionCount

EndFunction


String Function GetNumericInstructionNamespace(Int aiIndex)

    EnsureInitialized()

    if aiIndex < 0 || aiIndex >= _numericInstructionCount

        return ""

    endif

    return _numericNamespaces[aiIndex]

EndFunction


Int Function GetNumericInstructionOperator(Int aiIndex)

    EnsureInitialized()

    if aiIndex < 0 || aiIndex >= _numericInstructionCount

        return OP_GREATER_THAN

    endif

    return _numericOperators[aiIndex]

EndFunction


Float Function GetNumericInstructionThreshold(Int aiIndex)

    EnsureInitialized()

    if aiIndex < 0 || aiIndex >= _numericInstructionCount

        return 0.0

    endif

    return _numericThresholds[aiIndex]

EndFunction


Int Function GetNumericInstructionActionID(Int aiIndex)

    EnsureInitialized()

    if aiIndex < 0 || aiIndex >= _numericInstructionCount

        return -1

    endif

    return _numericActionIDs[aiIndex]

EndFunction


Bool Function IsNumericInstructionEnabled(Int aiIndex)

    EnsureInitialized()

    if aiIndex < 0 || aiIndex >= _numericInstructionCount

        return False

    endif

    return _numericEnabled[aiIndex]

EndFunction


Int Function GetNumericInstructionSourceType(Int aiIndex)

    EnsureInitialized()

    if aiIndex < 0 || aiIndex >= _numericInstructionCount

        return -1

    endif

    return _numericSourceTypes[aiIndex]

EndFunction


String Function GetNumericInstructionAPIScript(Int aiIndex)

    EnsureInitialized()

    if aiIndex < 0 || aiIndex >= _numericInstructionCount

        return ""

    endif

    return _numericAPIScriptNames[aiIndex]

EndFunction


String Function GetNumericInstructionAPIFunction(Int aiIndex)

    EnsureInitialized()

    if aiIndex < 0 || aiIndex >= _numericInstructionCount

        return ""

    endif

    return _numericAPIFunctionNames[aiIndex]

EndFunction


Int Function GetNumericInstructionAPIDefinitionID(Int aiIndex)

    EnsureInitialized()

    if aiIndex < 0 || aiIndex >= _numericInstructionCount

        return -1

    endif

    return _numericAPIDefinitionIDs[aiIndex]

EndFunction


String Function GetNumericInstructionAPIParameter(Int aiIndex)

    EnsureInitialized()

    if aiIndex < 0 || aiIndex >= _numericInstructionCount

        return ""

    endif

    return _numericAPIParameters[aiIndex]

EndFunction


String Function GetNumericInstructionMessage(Int aiIndex)

    EnsureInitialized()

    if aiIndex < 0 || aiIndex >= _numericInstructionCount

        return ""

    endif

    return _numericMessages[aiIndex]

EndFunction


Int Function GetNumericInstructionExecutionMode(Int aiIndex)

    EnsureInitialized()

    if aiIndex < 0 || aiIndex >= _numericInstructionCount

        return EXECUTION_ONCE

    endif

    return _numericExecutionModes[aiIndex]

EndFunction


Float Function GetNumericInstructionExecutionInterval(Int aiIndex)

    EnsureInitialized()

    if aiIndex < 0 || aiIndex >= _numericInstructionCount

        return 0.0

    endif

    return _numericExecutionIntervals[aiIndex]

EndFunction


Int Function GetNumericInstructionRuleID(Int aiIndex)

    EnsureInitialized()

    if aiIndex < 0 || aiIndex >= _numericInstructionCount

        return -1

    endif

    return _numericRuleIDs[aiIndex]

EndFunction


;==============================================================================
; NUMERIC API SETTERS
;==============================================================================

Bool Function SetNumericInstructionAPIDefinition(Int aiIndex, Int aiDefinitionID)
    If !CanEditGlobalDefinitions()
        Return False
    EndIf
    Int queueMutationTicket = PSFAPIExecutionManager.BeginRuleActionMutation()
    If queueMutationTicket <= 0
        Return False
    EndIf
    Bool queueMutationResult = SetNumericInstructionAPIDefinitionH9B2Core(aiIndex, aiDefinitionID)
    If queueMutationResult
        MarkGlobalDefinitionsDirty()
    EndIf
    if queueMutationTicket > 0
        PSFAPIExecutionManager.EndRuleActionMutation(queueMutationTicket)
    endif
    return queueMutationResult
EndFunction

Bool Function SetNumericInstructionAPIDefinitionH9B2Core(Int aiIndex, Int aiDefinitionID)

    EnsureInitialized()


    if aiIndex < 0 || aiIndex >= _numericInstructionCount

        return False

    endif


    if _numericSourceTypes[aiIndex] != SOURCE_API

        return False

    endif


    if aiDefinitionID < 0

        return False

    endif


    _numericAPIDefinitionIDs[aiIndex] = aiDefinitionID


    return True

EndFunction


Bool Function SetNumericInstructionAPIParameter(Int aiIndex, String asParameter)
    If !CanEditGlobalDefinitions()
        Return False
    EndIf
    Int queueMutationTicket = PSFAPIExecutionManager.BeginRuleActionMutation()
    If queueMutationTicket <= 0
        Return False
    EndIf
    Bool queueMutationResult = SetNumericInstructionAPIParameterH9B2Core(aiIndex, asParameter)
    If queueMutationResult
        MarkGlobalDefinitionsDirty()
    EndIf
    if queueMutationTicket > 0
        PSFAPIExecutionManager.EndRuleActionMutation(queueMutationTicket)
    endif
    return queueMutationResult
EndFunction

Bool Function SetNumericInstructionAPIParameterH9B2Core(Int aiIndex, String asParameter)

    EnsureInitialized()


    if aiIndex < 0 || aiIndex >= _numericInstructionCount

        return False

    endif


    if _numericSourceTypes[aiIndex] != SOURCE_API

        return False

    endif


    _numericAPIParameters[aiIndex] = asParameter


    return True

EndFunction


;==============================================================================
; NUMERIC SEARCH
;==============================================================================

Int Function FindNumericInstruction(String asNamespace)

    EnsureInitialized()


    Int i = 0

    while i < _numericInstructionCount

        if _numericNamespaces[i] == asNamespace

            return i

        endif

        i += 1

    endwhile


    return -1

EndFunction


Int Function FindNumericRuleIndexByID(Int aiRuleID)

    EnsureInitialized()


    Int i = 0

    while i < _numericInstructionCount

        if _numericRuleIDs[i] == aiRuleID

            return i

        endif

        i += 1

    endwhile


    return -1

EndFunction


;==============================================================================
; NUMERIC SETTERS
;==============================================================================

Bool Function SetNumericInstructionEnabledByIndex(Int aiIndex, Bool abEnabled)
    If !CanEditGlobalDefinitions()
        Return False
    EndIf
    Int queueMutationTicket = PSFAPIExecutionManager.BeginRuleActionMutation()
    If queueMutationTicket <= 0
        Return False
    EndIf
    Bool queueMutationResult = SetNumericInstructionEnabledByIndexH9B2Core(aiIndex, abEnabled)
    if queueMutationTicket > 0
        PSFAPIExecutionManager.EndRuleActionMutation(queueMutationTicket)
    endif
    return queueMutationResult
EndFunction

Bool Function SetNumericInstructionEnabledByIndexH9B2Core(Int aiIndex, Bool abEnabled)

    EnsureInitialized()


    if aiIndex < 0 || aiIndex >= _numericInstructionCount

        return False

    endif


    if _numericEnabled[aiIndex] != abEnabled
        _numericEnabled[aiIndex] = abEnabled
        _runtimeActivationRevision += 1
    endif

    return True

EndFunction


Bool Function SetNumericInstructionOperator(Int aiIndex, Int aiOperator)
    If !CanEditGlobalDefinitions()
        Return False
    EndIf
    Int queueMutationTicket = PSFAPIExecutionManager.BeginRuleActionMutation()
    If queueMutationTicket <= 0
        Return False
    EndIf
    Bool queueMutationResult = SetNumericInstructionOperatorH9B2Core(aiIndex, aiOperator)
    If queueMutationResult
        MarkGlobalDefinitionsDirty()
    EndIf
    if queueMutationTicket > 0
        PSFAPIExecutionManager.EndRuleActionMutation(queueMutationTicket)
    endif
    return queueMutationResult
EndFunction

Bool Function SetNumericInstructionOperatorH9B2Core(Int aiIndex, Int aiOperator)

    EnsureInitialized()


    if aiIndex < 0 || aiIndex >= _numericInstructionCount

        return False

    endif


    if aiOperator < 0 || aiOperator > 8

        return False

    endif


    if aiOperator >= 6
        if _numericSourceTypes[aiIndex] != SOURCE_ADAPTER
            return False
        endif
        _numericExecutionModes[aiIndex] = EXECUTION_ONCE
        _numericExecutionIntervals[aiIndex] = 0.0
        _numericThresholds[aiIndex] = 0.0
    endif
    _numericOperators[aiIndex] = aiOperator

    return True

EndFunction


Bool Function SetNumericInstructionThreshold(Int aiIndex, Float afThreshold)
    If !CanEditGlobalDefinitions()
        Return False
    EndIf
    Int queueMutationTicket = PSFAPIExecutionManager.BeginRuleActionMutation()
    If queueMutationTicket <= 0
        Return False
    EndIf
    Bool queueMutationResult = SetNumericInstructionThresholdH9B2Core(aiIndex, afThreshold)
    If queueMutationResult
        MarkGlobalDefinitionsDirty()
    EndIf
    if queueMutationTicket > 0
        PSFAPIExecutionManager.EndRuleActionMutation(queueMutationTicket)
    endif
    return queueMutationResult
EndFunction

Bool Function SetNumericInstructionThresholdH9B2Core(Int aiIndex, Float afThreshold)

    EnsureInitialized()


    if aiIndex < 0 || aiIndex >= _numericInstructionCount

        return False

    endif


    if _numericOperators[aiIndex] >= 6
        return False
    endif
    _numericThresholds[aiIndex] = afThreshold

    return True

EndFunction


Bool Function SetNumericInstructionMessage(Int aiIndex, String asMessage)
    If !CanEditGlobalDefinitions()
        Return False
    EndIf
    Int queueMutationTicket = PSFAPIExecutionManager.BeginRuleActionMutation()
    If queueMutationTicket <= 0
        Return False
    EndIf
    Bool queueMutationResult = SetNumericInstructionMessageH9B2Core(aiIndex, asMessage)
    If queueMutationResult
        MarkGlobalDefinitionsDirty()
    EndIf
    if queueMutationTicket > 0
        PSFAPIExecutionManager.EndRuleActionMutation(queueMutationTicket)
    endif
    return queueMutationResult
EndFunction

Bool Function SetNumericInstructionMessageH9B2Core(Int aiIndex, String asMessage)

    EnsureInitialized()


    if aiIndex < 0 || aiIndex >= _numericInstructionCount

        return False

    endif


    _numericMessages[aiIndex] = asMessage

    return True

EndFunction


Bool Function SetNumericInstructionExecutionMode(Int aiIndex, Int aiMode)
    If !CanEditGlobalDefinitions()
        Return False
    EndIf
    Int queueMutationTicket = PSFAPIExecutionManager.BeginRuleActionMutation()
    If queueMutationTicket <= 0
        Return False
    EndIf
    Bool queueMutationResult = SetNumericInstructionExecutionModeH9B2Core(aiIndex, aiMode)
    If queueMutationResult
        MarkGlobalDefinitionsDirty()
    EndIf
    if queueMutationTicket > 0
        PSFAPIExecutionManager.EndRuleActionMutation(queueMutationTicket)
    endif
    return queueMutationResult
EndFunction

Bool Function SetNumericInstructionExecutionModeH9B2Core(Int aiIndex, Int aiMode)

    EnsureInitialized()


    if aiIndex < 0 || aiIndex >= _numericInstructionCount

        return False

    endif


    if aiMode < EXECUTION_ONCE || aiMode > EXECUTION_RECURRING

        return False

    endif


    if _numericOperators[aiIndex] >= 6 && aiMode != EXECUTION_ONCE
        return False
    endif
    _numericExecutionModes[aiIndex] = aiMode


    if aiMode == EXECUTION_ONCE

        _numericExecutionIntervals[aiIndex] = 0.0

    elseif _numericExecutionIntervals[aiIndex] <= 0.0
        _numericExecutionIntervals[aiIndex] = 1.0
    endif


    return True

EndFunction


Bool Function SetNumericInstructionExecutionInterval(Int aiIndex, Float afInterval)
    If !CanEditGlobalDefinitions()
        Return False
    EndIf
    Int queueMutationTicket = PSFAPIExecutionManager.BeginRuleActionMutation()
    If queueMutationTicket <= 0
        Return False
    EndIf
    Bool queueMutationResult = SetNumericInstructionExecutionIntervalH9B2Core(aiIndex, afInterval)
    If queueMutationResult
        MarkGlobalDefinitionsDirty()
    EndIf
    if queueMutationTicket > 0
        PSFAPIExecutionManager.EndRuleActionMutation(queueMutationTicket)
    endif
    return queueMutationResult
EndFunction

Bool Function SetNumericInstructionExecutionIntervalH9B2Core(Int aiIndex, Float afInterval)

    EnsureInitialized()


    if aiIndex < 0 || aiIndex >= _numericInstructionCount

        return False

    endif


    if _numericOperators[aiIndex] >= 6 || afInterval <= 0.0

        return False

    endif


    _numericExecutionIntervals[aiIndex] = afInterval

    return True

EndFunction


;==============================================================================
; REMOVE / DISABLE
;==============================================================================

Bool Function RemoveBooleanInstruction(Int aiIndex)
    If !CanEditGlobalDefinitions()
        Return False
    EndIf
    Int queueMutationTicket = PSFAPIExecutionManager.BeginRuleActionMutation()
    If queueMutationTicket <= 0
        Return False
    EndIf
    Bool queueMutationResult = RemoveBooleanInstructionH9B2Core(aiIndex)
    If queueMutationResult
        MarkGlobalDefinitionsDirty()
    EndIf
    if queueMutationTicket > 0
        PSFAPIExecutionManager.EndRuleActionMutation(queueMutationTicket)
    endif
    return queueMutationResult
EndFunction

Bool Function RemoveBooleanInstructionH9B2Core(Int aiIndex)

    EnsureInitialized()


    if aiIndex < 0 || aiIndex >= _booleanInstructionCount

        Debug.Trace("[PSF] Remove Boolean ERROR: Invalid index = " + aiIndex)

        return False

    endif


    EnsureManagedPackages()
    Debug.Trace("[PSF] Removing Boolean instruction at index = " + aiIndex)

    Debug.Trace("[PSF] Rule ID = " + _booleanRuleIDs[aiIndex])


    Int i = aiIndex

    while i < (_booleanInstructionCount - 1)

        _booleanNamespaces[i] = _booleanNamespaces[i + 1]

        _booleanRequiredValues[i] = _booleanRequiredValues[i + 1]

        _booleanActionIDs[i] = _booleanActionIDs[i + 1]

        _booleanEnabled[i] = _booleanEnabled[i + 1]

        EnsureNotificationArrays()
        EnsureRuleNameArrays()
        _booleanMessages[i] = _booleanMessages[i + 1]
        _booleanRuleNames[i] = _booleanRuleNames[i + 1]
        _booleanDebugNotification[i] = _booleanDebugNotification[i + 1]
        _booleanHUDNotification[i] = _booleanHUDNotification[i + 1]

        _booleanExecutionModes[i] = _booleanExecutionModes[i + 1]

        _booleanExecutionIntervals[i] = _booleanExecutionIntervals[i + 1]

        _booleanSourceTypes[i] = _booleanSourceTypes[i + 1]

        _booleanAPIScriptNames[i] = _booleanAPIScriptNames[i + 1]

        _booleanAPIFunctionNames[i] = _booleanAPIFunctionNames[i + 1]

        _booleanAPIDefinitionIDs[i] = _booleanAPIDefinitionIDs[i + 1]

        _booleanAPIParameters[i] = _booleanAPIParameters[i + 1]

        _booleanRuleIDs[i] = _booleanRuleIDs[i + 1]
        _booleanPackageSlots[i] = _booleanPackageSlots[i + 1]

        i += 1

    endwhile


    Int lastIndex = _booleanInstructionCount - 1


    _booleanNamespaces[lastIndex] = ""

    _booleanRequiredValues[lastIndex] = False

    _booleanActionIDs[lastIndex] = -1

    _booleanEnabled[lastIndex] = False

    EnsureNotificationArrays()
    EnsureRuleNameArrays()
    _booleanMessages[lastIndex] = ""
    _booleanRuleNames[lastIndex] = ""
    _booleanDebugNotification[lastIndex] = False
    _booleanHUDNotification[lastIndex] = False

    _booleanExecutionModes[lastIndex] = EXECUTION_ONCE

    _booleanExecutionIntervals[lastIndex] = 0.0

    _booleanSourceTypes[lastIndex] = -1

    _booleanAPIScriptNames[lastIndex] = ""

    _booleanAPIFunctionNames[lastIndex] = ""

    _booleanAPIDefinitionIDs[lastIndex] = -1

    _booleanAPIParameters[lastIndex] = ""

    _booleanRuleIDs[lastIndex] = -1
    _booleanPackageSlots[lastIndex] = 0


    _booleanInstructionCount -= 1


    Debug.Trace("[PSF] Boolean instruction removed.")

    Debug.Trace("[PSF] New Boolean instruction count = " + _booleanInstructionCount)


    return True

EndFunction


Bool Function RemoveNumericInstruction(Int aiIndex)
    If !CanEditGlobalDefinitions()
        Return False
    EndIf
    Int queueMutationTicket = PSFAPIExecutionManager.BeginRuleActionMutation()
    If queueMutationTicket <= 0
        Return False
    EndIf
    Bool queueMutationResult = RemoveNumericInstructionH9B2Core(aiIndex)
    If queueMutationResult
        MarkGlobalDefinitionsDirty()
    EndIf
    if queueMutationTicket > 0
        PSFAPIExecutionManager.EndRuleActionMutation(queueMutationTicket)
    endif
    return queueMutationResult
EndFunction

Bool Function RemoveNumericInstructionH9B2Core(Int aiIndex)

    EnsureInitialized()


    if aiIndex < 0 || aiIndex >= _numericInstructionCount

        Debug.Trace("[PSF] Remove Numeric ERROR: Invalid index = " + aiIndex)

        return False

    endif


    EnsureManagedPackages()
    Debug.Trace("[PSF] Removing Numeric instruction at index = " + aiIndex)

    Debug.Trace("[PSF] Rule ID = " + _numericRuleIDs[aiIndex])


    Int i = aiIndex

    while i < (_numericInstructionCount - 1)

        _numericNamespaces[i] = _numericNamespaces[i + 1]

        _numericOperators[i] = _numericOperators[i + 1]

        _numericThresholds[i] = _numericThresholds[i + 1]

        _numericActionIDs[i] = _numericActionIDs[i + 1]

        _numericEnabled[i] = _numericEnabled[i + 1]

        EnsureNotificationArrays()
        EnsureRuleNameArrays()
        _numericMessages[i] = _numericMessages[i + 1]
        _numericRuleNames[i] = _numericRuleNames[i + 1]
        _numericDebugNotification[i] = _numericDebugNotification[i + 1]
        _numericHUDNotification[i] = _numericHUDNotification[i + 1]

        _numericExecutionModes[i] = _numericExecutionModes[i + 1]

        _numericExecutionIntervals[i] = _numericExecutionIntervals[i + 1]

        _numericSourceTypes[i] = _numericSourceTypes[i + 1]

        _numericAPIScriptNames[i] = _numericAPIScriptNames[i + 1]

        _numericAPIFunctionNames[i] = _numericAPIFunctionNames[i + 1]

        _numericAPIDefinitionIDs[i] = _numericAPIDefinitionIDs[i + 1]

        _numericAPIParameters[i] = _numericAPIParameters[i + 1]

        _numericRuleIDs[i] = _numericRuleIDs[i + 1]
        _numericPackageSlots[i] = _numericPackageSlots[i + 1]

        i += 1

    endwhile


    Int lastIndex = _numericInstructionCount - 1


    _numericNamespaces[lastIndex] = ""

    _numericOperators[lastIndex] = OP_GREATER_THAN

    _numericThresholds[lastIndex] = 0.0

    _numericActionIDs[lastIndex] = -1

    _numericEnabled[lastIndex] = False

    EnsureNotificationArrays()
    EnsureRuleNameArrays()
    _numericMessages[lastIndex] = ""
    _numericRuleNames[lastIndex] = ""
    _numericDebugNotification[lastIndex] = False
    _numericHUDNotification[lastIndex] = False

    _numericExecutionModes[lastIndex] = EXECUTION_ONCE

    _numericExecutionIntervals[lastIndex] = 0.0

    _numericSourceTypes[lastIndex] = -1

    _numericAPIScriptNames[lastIndex] = ""

    _numericAPIFunctionNames[lastIndex] = ""

    _numericAPIDefinitionIDs[lastIndex] = -1

    _numericAPIParameters[lastIndex] = ""

    _numericRuleIDs[lastIndex] = -1
    _numericPackageSlots[lastIndex] = 0


    _numericInstructionCount -= 1


    Debug.Trace("[PSF] Numeric instruction removed.")

    Debug.Trace("[PSF] New Numeric instruction count = " + _numericInstructionCount)


    return True

EndFunction


;==============================================================================
; EXTERNAL IMPORT INTERFACE
;==============================================================================

Int Function ImportBooleanAdapterRule( \
    String asNamespace, \
    Bool abRequired, \
    Int aiActionID, \
    Int aiExecutionMode, \
    Float afExecutionInterval, \
    Bool abEnabled, \
    String asMessage \
)
    If GlobalPersistencePresent()
        Debug.Trace("[PSF GLOBAL LIVE] Legacy import/ID restore blocked.")
        Return -1
    EndIf
    Int queueMutationTicket = PSFAPIExecutionManager.BeginRuleActionMutation()
    Int queueMutationResult = ImportBooleanAdapterRuleH9B2Core(asNamespace, abRequired, aiActionID, aiExecutionMode, afExecutionInterval, abEnabled, asMessage)
    if queueMutationTicket > 0
        PSFAPIExecutionManager.EndRuleActionMutation(queueMutationTicket)
    endif
    return queueMutationResult
EndFunction

Int Function ImportBooleanAdapterRuleH9B2Core( \
    String asNamespace, \
    Bool abRequired, \
    Int aiActionID, \
    Int aiExecutionMode, \
    Float afExecutionInterval, \
    Bool abEnabled, \
    String asMessage \
)

    EnsureInitialized()


    if asNamespace == ""

        Debug.Trace("[PSF] Import ERROR: Boolean Adapter namespace is empty.")

        return -1

    endif


    if aiActionID < 0

        Debug.Trace("[PSF] Import ERROR: Invalid Boolean Adapter action ID.")

        return -1

    endif


    if aiExecutionMode < EXECUTION_ONCE || aiExecutionMode > EXECUTION_RECURRING

        Debug.Trace("[PSF] Import ERROR: Invalid Boolean Adapter execution mode.")

        return -1

    endif


    if aiExecutionMode == EXECUTION_RECURRING && afExecutionInterval <= 0.0

        Debug.Trace("[PSF] Import ERROR: Recurring Boolean Adapter rule requires interval > 0.")

        return -1

    endif


    Int ruleID = AddBooleanInstruction( \
        asNamespace, \
        abRequired, \
        aiActionID \
    )


    if ruleID < 0

        return -1

    endif


    Int index = FindBooleanRuleIndexByID(ruleID)


    if index < 0

        Debug.Trace("[PSF] Import ERROR: Created Boolean Adapter rule could not be located.")

        return -1

    endif


    _booleanEnabled[index] = abEnabled

    EnsureNotificationArrays()
    EnsureRuleNameArrays()
    _booleanMessages[index] = asMessage
    _booleanRuleNames[index] = asMessage
    _booleanDebugNotification[index] = False
    _booleanHUDNotification[index] = False

    _booleanExecutionModes[index] = aiExecutionMode


    if aiExecutionMode == EXECUTION_RECURRING

        _booleanExecutionIntervals[index] = afExecutionInterval

    else

        _booleanExecutionIntervals[index] = 0.0

    endif


    Debug.Trace("[PSF] Imported Boolean Adapter Rule.")

    Debug.Trace("[PSF] Rule ID = " + ruleID)

    Debug.Trace("[PSF] Namespace = " + asNamespace)


    return ruleID

EndFunction


;==============================================================================
; IMPORT BOOLEAN API RULE
;==============================================================================

Int Function ImportBooleanAPIRule( \
    String asScriptName, \
    String asFunctionName, \
    Bool abRequired, \
    Int aiActionID, \
    Int aiExecutionMode, \
    Float afExecutionInterval, \
    Bool abEnabled, \
    String asMessage \
)
    If GlobalPersistencePresent()
        Debug.Trace("[PSF GLOBAL LIVE] Legacy import/ID restore blocked.")
        Return -1
    EndIf
    Int queueMutationTicket = PSFAPIExecutionManager.BeginRuleActionMutation()
    Int queueMutationResult = ImportBooleanAPIRuleH9B2Core(asScriptName, asFunctionName, abRequired, aiActionID, aiExecutionMode, afExecutionInterval, abEnabled, asMessage)
    if queueMutationTicket > 0
        PSFAPIExecutionManager.EndRuleActionMutation(queueMutationTicket)
    endif
    return queueMutationResult
EndFunction

Int Function ImportBooleanAPIRuleH9B2Core( \
    String asScriptName, \
    String asFunctionName, \
    Bool abRequired, \
    Int aiActionID, \
    Int aiExecutionMode, \
    Float afExecutionInterval, \
    Bool abEnabled, \
    String asMessage \
)

    EnsureInitialized()


    if asScriptName == ""

        Debug.Trace("[PSF] Import ERROR: Boolean API script name is empty.")

        return -1

    endif


    if asFunctionName == ""

        Debug.Trace("[PSF] Import ERROR: Boolean API function name is empty.")

        return -1

    endif


    if aiActionID < 0

        Debug.Trace("[PSF] Import ERROR: Invalid Boolean API action ID.")

        return -1

    endif


    if aiExecutionMode < EXECUTION_ONCE || aiExecutionMode > EXECUTION_RECURRING

        Debug.Trace("[PSF] Import ERROR: Invalid Boolean API execution mode.")

        return -1

    endif


    if aiExecutionMode == EXECUTION_RECURRING && afExecutionInterval <= 0.0

        Debug.Trace("[PSF] Import ERROR: Recurring Boolean API rule requires interval > 0.")

        return -1

    endif


    Int ruleID = AddBooleanAPIInstruction( \
        asScriptName, \
        asFunctionName, \
        abRequired, \
        aiActionID \
    )


    if ruleID < 0

        return -1

    endif


    Int index = FindBooleanRuleIndexByID(ruleID)


    if index < 0

        Debug.Trace("[PSF] Import ERROR: Created Boolean API rule could not be located.")

        return -1

    endif


    _booleanEnabled[index] = abEnabled

    EnsureNotificationArrays()
    EnsureRuleNameArrays()
    _booleanMessages[index] = asMessage
    _booleanRuleNames[index] = asMessage
    _booleanDebugNotification[index] = False
    _booleanHUDNotification[index] = False

    _booleanExecutionModes[index] = aiExecutionMode


    if aiExecutionMode == EXECUTION_RECURRING

        _booleanExecutionIntervals[index] = afExecutionInterval

    else

        _booleanExecutionIntervals[index] = 0.0

    endif


    Debug.Trace("[PSF] Imported Boolean API Rule.")

    Debug.Trace("[PSF] Rule ID = " + ruleID)

    Debug.Trace("[PSF] API = " + asScriptName + "." + asFunctionName)


    return ruleID

EndFunction


;==============================================================================
; IMPORT NUMERIC ADAPTER RULE
;==============================================================================

Int Function ImportNumericAdapterRule( \
    String asNamespace, \
    Int aiOperator, \
    Float afThreshold, \
    Int aiActionID, \
    Int aiExecutionMode, \
    Float afExecutionInterval, \
    Bool abEnabled, \
    String asMessage \
)
    If GlobalPersistencePresent()
        Debug.Trace("[PSF GLOBAL LIVE] Legacy import/ID restore blocked.")
        Return -1
    EndIf
    Int queueMutationTicket = PSFAPIExecutionManager.BeginRuleActionMutation()
    Int queueMutationResult = ImportNumericAdapterRuleH9B2Core(asNamespace, aiOperator, afThreshold, aiActionID, aiExecutionMode, afExecutionInterval, abEnabled, asMessage)
    if queueMutationTicket > 0
        PSFAPIExecutionManager.EndRuleActionMutation(queueMutationTicket)
    endif
    return queueMutationResult
EndFunction

Int Function ImportNumericAdapterRuleH9B2Core( \
    String asNamespace, \
    Int aiOperator, \
    Float afThreshold, \
    Int aiActionID, \
    Int aiExecutionMode, \
    Float afExecutionInterval, \
    Bool abEnabled, \
    String asMessage \
)

    EnsureInitialized()


    if asNamespace == ""

        Debug.Trace("[PSF] Import ERROR: Numeric Adapter namespace is empty.")

        return -1

    endif


    if aiActionID < 0

        Debug.Trace("[PSF] Import ERROR: Invalid Numeric Adapter action ID.")

        return -1

    endif


    if aiOperator < 0 || aiOperator > 8

        Debug.Trace("[PSF] Import ERROR: Invalid Numeric Adapter operator.")

        return -1

    endif


    if aiOperator >= 6 && aiExecutionMode != EXECUTION_ONCE
        return -1
    endif

    if aiExecutionMode < EXECUTION_ONCE || aiExecutionMode > EXECUTION_RECURRING

        Debug.Trace("[PSF] Import ERROR: Invalid Numeric Adapter execution mode.")

        return -1

    endif


    if aiExecutionMode == EXECUTION_RECURRING && afExecutionInterval <= 0.0

        Debug.Trace("[PSF] Import ERROR: Recurring Numeric Adapter rule requires interval > 0.")

        return -1

    endif


    Int ruleID = AddNumericInstruction( \
        asNamespace, \
        aiOperator, \
        afThreshold, \
        aiActionID \
    )


    if ruleID < 0

        return -1

    endif


    Int index = FindNumericRuleIndexByID(ruleID)


    if index < 0

        Debug.Trace("[PSF] Import ERROR: Created Numeric Adapter rule could not be located.")

        return -1

    endif


    _numericEnabled[index] = abEnabled

    EnsureNotificationArrays()
    EnsureRuleNameArrays()
    _numericMessages[index] = asMessage
    _numericRuleNames[index] = asMessage
    _numericDebugNotification[index] = False
    _numericHUDNotification[index] = False

    _numericExecutionModes[index] = aiExecutionMode


    if aiExecutionMode == EXECUTION_RECURRING

        _numericExecutionIntervals[index] = afExecutionInterval

    else

        _numericExecutionIntervals[index] = 0.0

    endif


    Debug.Trace("[PSF] Imported Numeric Adapter Rule.")

    Debug.Trace("[PSF] Rule ID = " + ruleID)

    Debug.Trace("[PSF] Namespace = " + asNamespace)


    return ruleID

EndFunction


;==============================================================================
; IMPORT NUMERIC API RULE
;==============================================================================

Int Function ImportNumericAPIRule( \
    String asScriptName, \
    String asFunctionName, \
    Int aiOperator, \
    Float afThreshold, \
    Int aiActionID, \
    Int aiExecutionMode, \
    Float afExecutionInterval, \
    Bool abEnabled, \
    String asMessage \
)
    If GlobalPersistencePresent()
        Debug.Trace("[PSF GLOBAL LIVE] Legacy import/ID restore blocked.")
        Return -1
    EndIf
    Int queueMutationTicket = PSFAPIExecutionManager.BeginRuleActionMutation()
    Int queueMutationResult = ImportNumericAPIRuleH9B2Core(asScriptName, asFunctionName, aiOperator, afThreshold, aiActionID, aiExecutionMode, afExecutionInterval, abEnabled, asMessage)
    if queueMutationTicket > 0
        PSFAPIExecutionManager.EndRuleActionMutation(queueMutationTicket)
    endif
    return queueMutationResult
EndFunction

Int Function ImportNumericAPIRuleH9B2Core( \
    String asScriptName, \
    String asFunctionName, \
    Int aiOperator, \
    Float afThreshold, \
    Int aiActionID, \
    Int aiExecutionMode, \
    Float afExecutionInterval, \
    Bool abEnabled, \
    String asMessage \
)

    EnsureInitialized()


    if asScriptName == ""

        Debug.Trace("[PSF] Import ERROR: Numeric API script name is empty.")

        return -1

    endif


    if asFunctionName == ""

        Debug.Trace("[PSF] Import ERROR: Numeric API function name is empty.")

        return -1

    endif


    if aiActionID < 0

        Debug.Trace("[PSF] Import ERROR: Invalid Numeric API action ID.")

        return -1

    endif


    if aiOperator < OP_GREATER_THAN || aiOperator > OP_NOT_EQUAL

        Debug.Trace("[PSF] Import ERROR: Invalid Numeric API operator.")

        return -1

    endif


    if aiExecutionMode < EXECUTION_ONCE || aiExecutionMode > EXECUTION_RECURRING

        Debug.Trace("[PSF] Import ERROR: Invalid Numeric API execution mode.")

        return -1

    endif


    if aiExecutionMode == EXECUTION_RECURRING && afExecutionInterval <= 0.0

        Debug.Trace("[PSF] Import ERROR: Recurring Numeric API rule requires interval > 0.")

        return -1

    endif


    Int ruleID = AddNumericAPIInstruction( \
        asScriptName, \
        asFunctionName, \
        aiOperator, \
        afThreshold, \
        aiActionID \
    )


    if ruleID < 0

        return -1

    endif


    Int index = FindNumericRuleIndexByID(ruleID)


    if index < 0

        Debug.Trace("[PSF] Import ERROR: Created Numeric API rule could not be located.")

        return -1

    endif


    _numericEnabled[index] = abEnabled

    EnsureNotificationArrays()
    EnsureRuleNameArrays()
    _numericMessages[index] = asMessage
    _numericRuleNames[index] = asMessage
    _numericDebugNotification[index] = False
    _numericHUDNotification[index] = False

    _numericExecutionModes[index] = aiExecutionMode


    if aiExecutionMode == EXECUTION_RECURRING

        _numericExecutionIntervals[index] = afExecutionInterval

    else

        _numericExecutionIntervals[index] = 0.0

    endif


    Debug.Trace("[PSF] Imported Numeric API Rule.")

    Debug.Trace("[PSF] Rule ID = " + ruleID)

    Debug.Trace("[PSF] API = " + asScriptName + "." + asFunctionName)


    return ruleID

EndFunction


;==============================================================================
; RULE COUNT
;==============================================================================

Int Function GetRuleCount()

    EnsureInitialized()

    return _booleanInstructionCount + _numericInstructionCount

EndFunction


;==============================================================================
; DIAGNOSTICS
;==============================================================================

Function DumpBooleanInstructions()

    EnsureInitialized()


    Debug.Trace("[PSF] ===== BOOLEAN INSTRUCTIONS =====")


    Int i = 0

    while i < _booleanInstructionCount

        Debug.Trace( \
            "[PSF] Boolean[" + i + "] " + \
            "ID=" + _booleanRuleIDs[i] + \
            " Source=" + _booleanSourceTypes[i] + \
            " Namespace=" + _booleanNamespaces[i] + \
            " API=" + _booleanAPIScriptNames[i] + "." + _booleanAPIFunctionNames[i] + \
            " Definition=" + _booleanAPIDefinitionIDs[i] + \
            " Parameter=" + _booleanAPIParameters[i] + \
            " Required=" + _booleanRequiredValues[i] + \
            " Action=" + _booleanActionIDs[i] + \
            " Enabled=" + _booleanEnabled[i] + \
            " Mode=" + _booleanExecutionModes[i] + \
            " Interval=" + _booleanExecutionIntervals[i] + \
            " Message=" + _booleanMessages[i] \
        )

        i += 1

    endwhile

EndFunction


Function DumpNumericInstructions()

    EnsureInitialized()


    Debug.Trace("[PSF] ===== NUMERIC INSTRUCTIONS =====")


    Int i = 0

    while i < _numericInstructionCount

        Debug.Trace( \
            "[PSF] Numeric[" + i + "] " + \
            "ID=" + _numericRuleIDs[i] + \
            " Source=" + _numericSourceTypes[i] + \
            " Namespace=" + _numericNamespaces[i] + \
            " API=" + _numericAPIScriptNames[i] + "." + _numericAPIFunctionNames[i] + \
            " Definition=" + _numericAPIDefinitionIDs[i] + \
            " Parameter=" + _numericAPIParameters[i] + \
            " Operator=" + _numericOperators[i] + \
            " Threshold=" + _numericThresholds[i] + \
            " Action=" + _numericActionIDs[i] + \
            " Enabled=" + _numericEnabled[i] + \
            " Mode=" + _numericExecutionModes[i] + \
            " Interval=" + _numericExecutionIntervals[i] + \
            " Message=" + _numericMessages[i] \
        )

        i += 1

    endwhile

EndFunction


;==============================================================================
; END OF FILE
;==============================================================================


;==============================================================================
; 146.2C: managed groups belong to the current save, not exported JSON IDs.
; All operations below change membership only, not rule enabled states.
;==============================================================================
Function EnsureManagedPackages()
    If _managedPackageNames == None
        _managedPackageNames = new String[32]
    ElseIf _managedPackageNames.Length != 32
        _managedPackageNames = new String[32]
    EndIf
    If _booleanPackageSlots == None
        _booleanPackageSlots = new Int[64]
    ElseIf _booleanPackageSlots.Length != 64
        _booleanPackageSlots = new Int[64]
    EndIf
    If _numericPackageSlots == None
        _numericPackageSlots = new Int[64]
    ElseIf _numericPackageSlots.Length != 64
        _numericPackageSlots = new Int[64]
    EndIf
EndFunction

String Function GetManagedPackageName(Int aiSlot)
    EnsureManagedPackages()
    If aiSlot < 1 || aiSlot > 32
        Return ""
    EndIf
    Return _managedPackageNames[aiSlot - 1]
EndFunction

Int Function GetManagedRulePackage(Int aiIndex, Bool abNumeric)
    EnsureManagedPackages()
    If aiIndex < 0
        Return 0
    EndIf
    If abNumeric
        If aiIndex < _numericInstructionCount
            Return _numericPackageSlots[aiIndex]
        EndIf
    ElseIf aiIndex < _booleanInstructionCount
        Return _booleanPackageSlots[aiIndex]
    EndIf
    Return 0
EndFunction

Int Function GetManagedPackageCount()
    EnsureManagedPackages()
    Int i = 0
    Int total = 0
    While i < 32
        If _managedPackageNames[i] != ""
            total += 1
        EndIf
        i += 1
    EndWhile
    Return total
EndFunction

Int Function GetManagedPackageAt(Int aiOrdinal)
    EnsureManagedPackages()
    Int i = 0
    Int found = 0
    While i < 32
        If _managedPackageNames[i] != ""
            If found == aiOrdinal
                Return i + 1
            EndIf
            found += 1
        EndIf
        i += 1
    EndWhile
    Return 0
EndFunction

Int Function GetManagedMemberCount(Int aiSlot)
    EnsureManagedPackages()
    Int i = 0
    Int total = 0
    If GetManagedPackageName(aiSlot) == ""
        Return 0
    EndIf
    While i < _booleanInstructionCount
        If _booleanPackageSlots[i] == aiSlot
            total += 1
        EndIf
        i += 1
    EndWhile
    i = 0
    While i < _numericInstructionCount
        If _numericPackageSlots[i] == aiSlot
            total += 1
        EndIf
        i += 1
    EndWhile
    Return total
EndFunction

Bool Function ValidateManagedSelection(Int aiSlot, Int[] aiIDs, Int aiCount, Bool abNumeric)
    Int i = 0
    Int j = 0
    Int index = -1
    Int owner = 0
    If aiCount < 0 || aiCount > 64 || aiCount > aiIDs.Length
        Return False
    EndIf
    While i < aiCount
        If abNumeric
            index = FindNumericRuleIndexByID(aiIDs[i])
        Else
            index = FindBooleanRuleIndexByID(aiIDs[i])
        EndIf
        If index < 0
            Return False
        EndIf
        owner = GetManagedRulePackage(index, abNumeric)
        If owner != 0 && owner != aiSlot
            Return False
        EndIf
        j = 0
        While j < i
            If aiIDs[i] == aiIDs[j]
                Return False
            EndIf
            j += 1
        EndWhile
        i += 1
    EndWhile
    Return True
EndFunction

Int Function SaveManagedPackage(Int aiSlot, String asName, Int[] aiB, Int aiBC, Int[] aiN, Int aiNC)
    If !CanEditGlobalDefinitions()
        Return 0
    EndIf
    Int ticket = PSFAPIExecutionManager.BeginRuleActionMutation()
    If ticket <= 0
        Return 0
    EndIf
    Int result = SaveManagedPackageD4Core(aiSlot, asName, aiB, aiBC, aiN, aiNC)
    If result > 0
        MarkGlobalDefinitionsDirty()
    EndIf
    PSFAPIExecutionManager.EndRuleActionMutation(ticket)
    Return result
EndFunction

Int Function SaveManagedPackageD4Core(Int aiSlot, String asName, Int[] aiB, Int aiBC, Int[] aiN, Int aiNC)
    EnsureInitialized()
    EnsureManagedPackages()
    Int i = 0
    Int freeSlot = 0
    Int index = 0
    If asName == "" || StringUtil.GetLength(asName) > 64 || aiSlot < 0 || aiSlot > 32
        Return 0
    EndIf
    If aiSlot > 0
        If GetManagedPackageName(aiSlot) == ""
            Return 0
        EndIf
    ElseIf aiBC + aiNC <= 0
        Return 0
    EndIf
    While i < 32
        If _managedPackageNames[i] == asName && i + 1 != aiSlot
            Return 0
        ElseIf _managedPackageNames[i] == "" && freeSlot == 0
            freeSlot = i + 1
        EndIf
        i += 1
    EndWhile
    If !ValidateManagedSelection(aiSlot, aiB, aiBC, False) || !ValidateManagedSelection(aiSlot, aiN, aiNC, True)
        Return 0
    EndIf
    If aiSlot == 0
        aiSlot = freeSlot
    EndIf
    If aiSlot == 0
        Return 0
    EndIf
    ; All selections validated before modifying ownership.
    i = 0
    While i < _booleanInstructionCount
        If _booleanPackageSlots[i] == aiSlot
            _booleanPackageSlots[i] = 0
        EndIf
        i += 1
    EndWhile
    i = 0
    While i < _numericInstructionCount
        If _numericPackageSlots[i] == aiSlot
            _numericPackageSlots[i] = 0
        EndIf
        i += 1
    EndWhile
    i = 0
    While i < aiBC
        index = FindBooleanRuleIndexByID(aiB[i])
        _booleanPackageSlots[index] = aiSlot
        i += 1
    EndWhile
    i = 0
    While i < aiNC
        index = FindNumericRuleIndexByID(aiN[i])
        _numericPackageSlots[index] = aiSlot
        i += 1
    EndWhile
    _managedPackageNames[aiSlot - 1] = asName
    Debug.Trace("[PSF PACKAGE] Saved managed package Slot=" + aiSlot + " Name=" + asName + " Members=" + (aiBC + aiNC))
    Return aiSlot
EndFunction

Bool Function DeleteManagedPackage(Int aiSlot)
    If !CanEditGlobalDefinitions()
        Return False
    EndIf
    Int ticket = PSFAPIExecutionManager.BeginRuleActionMutation()
    If ticket <= 0
        Return False
    EndIf
    Bool result = DeleteManagedPackageD4Core(aiSlot)
    If result
        MarkGlobalDefinitionsDirty()
    EndIf
    PSFAPIExecutionManager.EndRuleActionMutation(ticket)
    Return result
EndFunction

Bool Function DeleteManagedPackageD4Core(Int aiSlot)
    EnsureManagedPackages()
    If GetManagedPackageName(aiSlot) == ""
        Return False
    EndIf
    ; Outer DeleteManagedPackage holds the mutation ticket. Remove backwards
    ; through the existing core removers to preserve surviving rule IDs/flags.
    Int i = _booleanInstructionCount - 1
    While i >= 0
        If _booleanPackageSlots[i] == aiSlot
            RemoveBooleanInstructionH9B2Core(i)
        EndIf
        i -= 1
    EndWhile
    i = _numericInstructionCount - 1
    While i >= 0
        If _numericPackageSlots[i] == aiSlot
            RemoveNumericInstructionH9B2Core(i)
        EndIf
        i -= 1
    EndWhile
    _managedPackageNames[aiSlot - 1] = ""
    _globalLiveRefreshSerial += 1
    Debug.Trace("[PSF PACKAGE] Deleted managed package and member rules Slot=" + aiSlot)
    Return True
EndFunction


; 146.2D1: seed snapshot only. Never reads into or replaces live rule arrays.
; Enabled flags intentionally remain in the current Skyrim save.
String Function GetGlobalRuleSeedPath()
    Return JContainers.userDirectory() + "Argus_GlobalRules.seed.json"
EndFunction

Bool Function GlobalRuleSeedExists()
    Return JContainers.fileExistsAtPath(GetGlobalRuleSeedPath())
EndFunction

Int Function GlobalSeedBool(Bool abValue)
    If abValue
        Return 1
    EndIf
    Return 0
EndFunction

Int Function BuildGlobalSeedBoolean(Int aiIndex)
    Int row = JMap.object()
    JMap.setInt(row, "id", _booleanRuleIDs[aiIndex])
    JMap.setStr(row, "namespace", _booleanNamespaces[aiIndex])
    JMap.setInt(row, "actionID", _booleanActionIDs[aiIndex])
    EnsureNotificationArrays()
    EnsureRuleNameArrays()
    JMap.setStr(row, "message", _booleanMessages[aiIndex])
    JMap.setStr(row, "ruleName", _booleanRuleNames[aiIndex])
    JMap.setInt(row, "debugNotification", _booleanDebugNotification[aiIndex] as Int)
    JMap.setInt(row, "hudNotification", _booleanHUDNotification[aiIndex] as Int)
    JMap.setInt(row, "executionMode", _booleanExecutionModes[aiIndex])
    JMap.setFlt(row, "executionInterval", _booleanExecutionIntervals[aiIndex])
    JMap.setInt(row, "sourceType", _booleanSourceTypes[aiIndex])
    JMap.setStr(row, "apiScript", _booleanAPIScriptNames[aiIndex])
    JMap.setStr(row, "apiFunction", _booleanAPIFunctionNames[aiIndex])
    JMap.setInt(row, "apiDefinitionID", _booleanAPIDefinitionIDs[aiIndex])
    JMap.setStr(row, "apiParameter", _booleanAPIParameters[aiIndex])
    JMap.setInt(row, "packageSlot", _booleanPackageSlots[aiIndex])
    JMap.setInt(row, "required", GlobalSeedBool(_booleanRequiredValues[aiIndex]))
    Return row
EndFunction

Bool Function VerifyGlobalSeedBoolean(Int row, Int aiIndex)
    If !JValue.isMap(row) || JMap.hasKey(row, "enabled")
        Return False
    EndIf
    If !JMap.hasKey(row, "id") || JMap.getInt(row, "id") != _booleanRuleIDs[aiIndex]
        Return False
    EndIf
    If !JMap.hasKey(row, "namespace") || JMap.getStr(row, "namespace") != _booleanNamespaces[aiIndex]
        Return False
    EndIf
    If !JMap.hasKey(row, "actionID") || JMap.getInt(row, "actionID") != _booleanActionIDs[aiIndex]
        Return False
    EndIf
    EnsureNotificationArrays()
    EnsureRuleNameArrays()
    String expectedRuleName = JMap.getStr(row, "message")
    If JMap.hasKey(row, "ruleName")
        expectedRuleName = JMap.getStr(row, "ruleName")
    EndIf

    If expectedRuleName != _booleanRuleNames[aiIndex] || !JMap.hasKey(row, "message") || JMap.getStr(row, "message") != _booleanMessages[aiIndex] || JMap.getInt(row, "debugNotification") != (_booleanDebugNotification[aiIndex] as Int) || JMap.getInt(row, "hudNotification") != (_booleanHUDNotification[aiIndex] as Int)
        Return False
    EndIf
    If !JMap.hasKey(row, "executionMode") || JMap.getInt(row, "executionMode") != _booleanExecutionModes[aiIndex]
        Return False
    EndIf
    If !JMap.hasKey(row, "executionInterval") || JMap.getFlt(row, "executionInterval") != _booleanExecutionIntervals[aiIndex]
        Return False
    EndIf
    If !JMap.hasKey(row, "sourceType") || JMap.getInt(row, "sourceType") != _booleanSourceTypes[aiIndex]
        Return False
    EndIf
    If !JMap.hasKey(row, "apiScript") || JMap.getStr(row, "apiScript") != _booleanAPIScriptNames[aiIndex]
        Return False
    EndIf
    If !JMap.hasKey(row, "apiFunction") || JMap.getStr(row, "apiFunction") != _booleanAPIFunctionNames[aiIndex]
        Return False
    EndIf
    If !JMap.hasKey(row, "apiDefinitionID") || JMap.getInt(row, "apiDefinitionID") != _booleanAPIDefinitionIDs[aiIndex]
        Return False
    EndIf
    If !JMap.hasKey(row, "apiParameter") || JMap.getStr(row, "apiParameter") != _booleanAPIParameters[aiIndex]
        Return False
    EndIf
    If !JMap.hasKey(row, "packageSlot") || JMap.getInt(row, "packageSlot") != _booleanPackageSlots[aiIndex]
        Return False
    EndIf
    If !JMap.hasKey(row, "required") || JMap.getInt(row, "required") != GlobalSeedBool(_booleanRequiredValues[aiIndex])
        Return False
    EndIf
    Return True
EndFunction

Int Function BuildGlobalSeedNumeric(Int aiIndex)
    Int row = JMap.object()
    JMap.setInt(row, "id", _numericRuleIDs[aiIndex])
    JMap.setStr(row, "namespace", _numericNamespaces[aiIndex])
    JMap.setInt(row, "actionID", _numericActionIDs[aiIndex])
    EnsureNotificationArrays()
    EnsureRuleNameArrays()
    JMap.setStr(row, "message", _numericMessages[aiIndex])
    JMap.setStr(row, "ruleName", _numericRuleNames[aiIndex])
    JMap.setInt(row, "debugNotification", _numericDebugNotification[aiIndex] as Int)
    JMap.setInt(row, "hudNotification", _numericHUDNotification[aiIndex] as Int)
    JMap.setInt(row, "executionMode", _numericExecutionModes[aiIndex])
    JMap.setFlt(row, "executionInterval", _numericExecutionIntervals[aiIndex])
    JMap.setInt(row, "sourceType", _numericSourceTypes[aiIndex])
    JMap.setStr(row, "apiScript", _numericAPIScriptNames[aiIndex])
    JMap.setStr(row, "apiFunction", _numericAPIFunctionNames[aiIndex])
    JMap.setInt(row, "apiDefinitionID", _numericAPIDefinitionIDs[aiIndex])
    JMap.setStr(row, "apiParameter", _numericAPIParameters[aiIndex])
    JMap.setInt(row, "packageSlot", _numericPackageSlots[aiIndex])
    JMap.setInt(row, "operator", _numericOperators[aiIndex])
    JMap.setFlt(row, "threshold", _numericThresholds[aiIndex])
    Return row
EndFunction

Bool Function VerifyGlobalSeedNumeric(Int row, Int aiIndex)
    If !JValue.isMap(row) || JMap.hasKey(row, "enabled")
        Return False
    EndIf
    If !JMap.hasKey(row, "id") || JMap.getInt(row, "id") != _numericRuleIDs[aiIndex]
        Return False
    EndIf
    If !JMap.hasKey(row, "namespace") || JMap.getStr(row, "namespace") != _numericNamespaces[aiIndex]
        Return False
    EndIf
    If !JMap.hasKey(row, "actionID") || JMap.getInt(row, "actionID") != _numericActionIDs[aiIndex]
        Return False
    EndIf
    EnsureNotificationArrays()
    EnsureRuleNameArrays()
    String expectedRuleName = JMap.getStr(row, "message")
    If JMap.hasKey(row, "ruleName")
        expectedRuleName = JMap.getStr(row, "ruleName")
    EndIf

    If expectedRuleName != _numericRuleNames[aiIndex] || !JMap.hasKey(row, "message") || JMap.getStr(row, "message") != _numericMessages[aiIndex] || JMap.getInt(row, "debugNotification") != (_numericDebugNotification[aiIndex] as Int) || JMap.getInt(row, "hudNotification") != (_numericHUDNotification[aiIndex] as Int)
        Return False
    EndIf
    If !JMap.hasKey(row, "executionMode") || JMap.getInt(row, "executionMode") != _numericExecutionModes[aiIndex]
        Return False
    EndIf
    If !JMap.hasKey(row, "executionInterval") || JMap.getFlt(row, "executionInterval") != _numericExecutionIntervals[aiIndex]
        Return False
    EndIf
    If !JMap.hasKey(row, "sourceType") || JMap.getInt(row, "sourceType") != _numericSourceTypes[aiIndex]
        Return False
    EndIf
    If !JMap.hasKey(row, "apiScript") || JMap.getStr(row, "apiScript") != _numericAPIScriptNames[aiIndex]
        Return False
    EndIf
    If !JMap.hasKey(row, "apiFunction") || JMap.getStr(row, "apiFunction") != _numericAPIFunctionNames[aiIndex]
        Return False
    EndIf
    If !JMap.hasKey(row, "apiDefinitionID") || JMap.getInt(row, "apiDefinitionID") != _numericAPIDefinitionIDs[aiIndex]
        Return False
    EndIf
    If !JMap.hasKey(row, "apiParameter") || JMap.getStr(row, "apiParameter") != _numericAPIParameters[aiIndex]
        Return False
    EndIf
    If !JMap.hasKey(row, "packageSlot") || JMap.getInt(row, "packageSlot") != _numericPackageSlots[aiIndex]
        Return False
    EndIf
    If !JMap.hasKey(row, "operator") || JMap.getInt(row, "operator") != _numericOperators[aiIndex]
        Return False
    EndIf
    If !JMap.hasKey(row, "threshold") || JMap.getFlt(row, "threshold") != _numericThresholds[aiIndex]
        Return False
    EndIf
    Return True
EndFunction

Bool Function VerifyGlobalRuleSeed(Int root)
    If !JValue.isMap(root)
        Return False
    EndIf
    If JMap.getStr(root, "type") != "ArgusGlobalRuleSeed" || JMap.getInt(root, "schemaVersion") != 1 || !JMap.hasKey(root, "nextRuleID") || JMap.getInt(root, "nextRuleID") != _nextRuleID
        Return False
    EndIf
    Int b = JMap.getObj(root, "booleanRules")
    Int n = JMap.getObj(root, "numericRules")
    Int packages = JMap.getObj(root, "packages")
    If !JValue.isArray(b) || !JValue.isArray(n) || !JValue.isArray(packages)
        Return False
    EndIf
    If JArray.count(b) != _booleanInstructionCount || JArray.count(n) != _numericInstructionCount || JArray.count(packages) != GetManagedPackageCount()
        Return False
    EndIf
    Int i = 0
    While i < _booleanInstructionCount
        If !VerifyGlobalSeedBoolean(JArray.getObj(b, i), i)
            Return False
        EndIf
        i += 1
    EndWhile
    i = 0
    While i < _numericInstructionCount
        If !VerifyGlobalSeedNumeric(JArray.getObj(n, i), i)
            Return False
        EndIf
        i += 1
    EndWhile
    i = 0
    While i < JArray.count(packages)
        Int row = JArray.getObj(packages, i)
        Int slot = GetManagedPackageAt(i)
        If !JValue.isMap(row) || JMap.getInt(row, "slot") != slot || JMap.getStr(row, "name") != GetManagedPackageName(slot)
            Return False
        EndIf
        i += 1
    EndWhile
    Return True
EndFunction

; Explicit one-time migration seed; existing files are never overwritten.
Bool Function CreateGlobalRuleSeed()
    EnsureInitialized()
    EnsureManagedPackages()
    String path = GetGlobalRuleSeedPath()
    If GlobalRuleSeedExists()
        Debug.Trace("[PSF GLOBAL SEED] Refused: seed already exists.")
        Return False
    EndIf
    Int root = BuildGlobalDefinitionRoot()
    If !VerifyGlobalRuleSeed(root) || GlobalRuleSeedExists()
        JValue.release(root)
        Debug.Trace("[PSF GLOBAL SEED] FAIL: snapshot changed or file already exists.")
        Return False
    EndIf
    JValue.writeToFile(root, path)
    JValue.release(root)
    Int check = JValue.readFromFile(path)
    If check <= 0
        Debug.Trace("[PSF GLOBAL SEED] FAIL: file could not be read back.")
        Return False
    EndIf
    JValue.retain(check)
    Bool verified = VerifyGlobalRuleSeed(check)
    JValue.release(check)
    If verified
        Debug.Trace("[PSF GLOBAL SEED] PASS: Boolean=" + _booleanInstructionCount + " Numeric=" + _numericInstructionCount + " Packages=" + GetManagedPackageCount() + " NextID=" + _nextRuleID)
    Else
        Debug.Trace("[PSF GLOBAL SEED] FAIL: read-back mismatch. Preserve file for inspection.")
    EndIf
    Return verified
EndFunction


; 146.2D2: explicit, non-destructive seed restore into a rule-empty save.
; This is not automatic synchronization or a writable global database.
Bool Function GlobalSeedValidRow(Int row, Bool abNumeric, Int aiNextID, String[] asPackages)
    If !JValue.isMap(row) || JMap.hasKey(row, "enabled")
        Return False
    EndIf
    If JMap.valueType(row, "id") != 2
        Return False
    EndIf
    If JMap.valueType(row, "namespace") != 6
        Return False
    EndIf
    If JMap.valueType(row, "actionID") != 2
        Return False
    EndIf
    If JMap.valueType(row, "message") != 6
        Return False
    EndIf
    If JMap.valueType(row, "executionMode") != 2
        Return False
    EndIf
    If JMap.valueType(row, "executionInterval") != 3 && JMap.valueType(row, "executionInterval") != 2
        Return False
    EndIf
    If JMap.valueType(row, "sourceType") != 2
        Return False
    EndIf
    If JMap.valueType(row, "apiScript") != 6
        Return False
    EndIf
    If JMap.valueType(row, "apiFunction") != 6
        Return False
    EndIf
    If JMap.valueType(row, "apiDefinitionID") != 2
        Return False
    EndIf
    If JMap.valueType(row, "apiParameter") != 6
        Return False
    EndIf
    If JMap.valueType(row, "packageSlot") != 2
        Return False
    EndIf
    Int ruleID = JMap.getInt(row, "id")
    Int slot = JMap.getInt(row, "packageSlot")
    Int mode = JMap.getInt(row, "executionMode")
    Int sourceType = JMap.getInt(row, "sourceType")
    Float interval = JMap.getFlt(row, "executionInterval")
    If ruleID < 0 || ruleID >= aiNextID || JMap.getInt(row, "actionID") < 0 || slot < 0 || slot > 32
        Return False
    EndIf
    If slot > 0
        If asPackages[slot - 1] == ""
            Return False
        EndIf
    EndIf
    If mode < 0 || mode > 1 || interval < 0.0
        Return False
    EndIf
    If mode == 1 && interval <= 0.0
        Return False
    EndIf
    If sourceType == SOURCE_ADAPTER
        If JMap.getStr(row, "namespace") == ""
            Return False
        EndIf
    ElseIf sourceType == SOURCE_API
        If JMap.getStr(row, "apiScript") == "" || JMap.getStr(row, "apiFunction") == ""
            Return False
        EndIf
    Else
        Return False
    EndIf
    If abNumeric
        If JMap.valueType(row, "operator") != 2
            Return False
        EndIf
        Int op = JMap.getInt(row, "operator")
        If op < 0 || op > 8
            Return False
        EndIf
        If op >= 6 && (sourceType != SOURCE_ADAPTER || mode != EXECUTION_ONCE)
            Return False
        EndIf
        If JMap.valueType(row, "threshold") != 3 && JMap.valueType(row, "threshold") != 2
            Return False
        EndIf
    Else
        If JMap.valueType(row, "required") != 2
            Return False
        EndIf
        Int requiredValue = JMap.getInt(row, "required")
        If requiredValue < 0 || requiredValue > 1
            Return False
        EndIf
    EndIf
    Return True
EndFunction

Bool Function GlobalSeedValidateForRestore(Int root, String[] asPackages)
    If !JValue.isMap(root)
        Return False
    EndIf
    If JMap.getStr(root, "type") != "ArgusGlobalRuleSeed" || JMap.valueType(root, "schemaVersion") != 2 || JMap.getInt(root, "schemaVersion") != 1 || JMap.valueType(root, "nextRuleID") != 2
        Return False
    EndIf
    Int nextID = JMap.getInt(root, "nextRuleID")
    If nextID < 0 || nextID >= 2147483647
        Return False
    EndIf
    Int b = JMap.getObj(root, "booleanRules")
    Int n = JMap.getObj(root, "numericRules")
    Int packages = JMap.getObj(root, "packages")
    If !JValue.isArray(b) || !JValue.isArray(n) || !JValue.isArray(packages)
        Return False
    EndIf
    Int bc = JArray.count(b)
    Int nc = JArray.count(n)
    Int pc = JArray.count(packages)
    If bc > 64 || nc > 64 || pc > 32
        Return False
    EndIf
    Int i = 0
    Int row = 0
    Int slot = 0
    String packageName = ""
    While i < pc
        row = JArray.getObj(packages, i)
        If !JValue.isMap(row)
            Return False
        EndIf
        If JMap.valueType(row, "slot") != 2 || JMap.valueType(row, "name") != 6
            Return False
        EndIf
        slot = JMap.getInt(row, "slot")
        packageName = JMap.getStr(row, "name")
        If slot < 1 || slot > 32 || packageName == ""
            Return False
        EndIf
        If asPackages[slot - 1] != ""
            Return False
        EndIf
        Int p = 0
        While p < 32
            If asPackages[p] == packageName
                Return False
            EndIf
            p += 1
        EndWhile
        asPackages[slot - 1] = packageName
        i += 1
    EndWhile
    Int[] ids = new Int[128]
    Int used = 0
    Int idValue = 0
    Int j = 0
    i = 0
    While i < bc + nc
        If i < bc
            row = JArray.getObj(b, i)
        Else
            row = JArray.getObj(n, i - bc)
        EndIf
        If !GlobalSeedValidRow(row, i >= bc, nextID, asPackages)
            Return False
        EndIf
        idValue = JMap.getInt(row, "id")
        j = 0
        While j < used
            If ids[j] == idValue
                Return False
            EndIf
            j += 1
        EndWhile
        ids[used] = idValue
        used += 1
        i += 1
    EndWhile
    Return True
EndFunction

Function RestoreGlobalSeedBooleanRow(Int row, Int aiIndex)
    _booleanEnabled[aiIndex] = False
    _booleanRuleIDs[aiIndex] = JMap.getInt(row, "id")
    _booleanNamespaces[aiIndex] = JMap.getStr(row, "namespace")
    _booleanActionIDs[aiIndex] = JMap.getInt(row, "actionID")
    EnsureNotificationArrays()
    EnsureRuleNameArrays()
    _booleanMessages[aiIndex] = JMap.getStr(row, "message")

    if JMap.hasKey(row, "ruleName")
        _booleanRuleNames[aiIndex] = JMap.getStr(row, "ruleName")
    else
        _booleanRuleNames[aiIndex] = _booleanMessages[aiIndex]
    endif
    _booleanDebugNotification[aiIndex] = JMap.getInt(row, "debugNotification") != 0
    _booleanHUDNotification[aiIndex] = JMap.getInt(row, "hudNotification") != 0
    _booleanExecutionModes[aiIndex] = JMap.getInt(row, "executionMode")
    _booleanExecutionIntervals[aiIndex] = JMap.getFlt(row, "executionInterval")
    _booleanSourceTypes[aiIndex] = JMap.getInt(row, "sourceType")
    _booleanAPIScriptNames[aiIndex] = JMap.getStr(row, "apiScript")
    _booleanAPIFunctionNames[aiIndex] = JMap.getStr(row, "apiFunction")
    _booleanAPIDefinitionIDs[aiIndex] = JMap.getInt(row, "apiDefinitionID")
    _booleanAPIParameters[aiIndex] = JMap.getStr(row, "apiParameter")
    _booleanPackageSlots[aiIndex] = JMap.getInt(row, "packageSlot")
    _booleanRequiredValues[aiIndex] = JMap.getInt(row, "required") == 1
EndFunction

Function RestoreGlobalSeedNumericRow(Int row, Int aiIndex)
    _numericEnabled[aiIndex] = False
    _numericRuleIDs[aiIndex] = JMap.getInt(row, "id")
    _numericNamespaces[aiIndex] = JMap.getStr(row, "namespace")
    _numericActionIDs[aiIndex] = JMap.getInt(row, "actionID")
    EnsureNotificationArrays()
    EnsureRuleNameArrays()
    _numericMessages[aiIndex] = JMap.getStr(row, "message")

    if JMap.hasKey(row, "ruleName")
        _numericRuleNames[aiIndex] = JMap.getStr(row, "ruleName")
    else
        _numericRuleNames[aiIndex] = _numericMessages[aiIndex]
    endif
    _numericDebugNotification[aiIndex] = JMap.getInt(row, "debugNotification") != 0
    _numericHUDNotification[aiIndex] = JMap.getInt(row, "hudNotification") != 0
    _numericExecutionModes[aiIndex] = JMap.getInt(row, "executionMode")
    _numericExecutionIntervals[aiIndex] = JMap.getFlt(row, "executionInterval")
    _numericSourceTypes[aiIndex] = JMap.getInt(row, "sourceType")
    _numericAPIScriptNames[aiIndex] = JMap.getStr(row, "apiScript")
    _numericAPIFunctionNames[aiIndex] = JMap.getStr(row, "apiFunction")
    _numericAPIDefinitionIDs[aiIndex] = JMap.getInt(row, "apiDefinitionID")
    _numericAPIParameters[aiIndex] = JMap.getStr(row, "apiParameter")
    _numericPackageSlots[aiIndex] = JMap.getInt(row, "packageSlot")
    _numericOperators[aiIndex] = JMap.getInt(row, "operator")
    _numericThresholds[aiIndex] = JMap.getFlt(row, "threshold")
EndFunction

; Return 1 = restored disabled, 2 = already matches, 0 = refused/invalid.
Int Function RestoreGlobalRuleSeed()
    String restoreSession = PSFAPIExecutionManager.GetRuntimeSessionID()
    If restoreSession == ""
        Return 0
    EndIf
    EnsureInitialized()
    EnsureManagedPackages()
    If !GlobalRuleSeedExists()
        Return 0
    EndIf
    Int root = JValue.readFromFile(GetGlobalRuleSeedPath())
    If root <= 0
        Return 0
    EndIf
    JValue.retain(root)
    String[] packageNames = new String[32]
    If !GlobalSeedValidateForRestore(root, packageNames)
        JValue.release(root)
        Debug.Trace("[PSF GLOBAL RESTORE] FAIL: Invalid seed. No rules changed.")
        Return 0
    EndIf
    If VerifyGlobalRuleSeed(root)
        JValue.release(root)
        Debug.Trace("[PSF GLOBAL RESTORE] PASS: Existing definitions match; activation unchanged.")
        Return 2
    EndIf
    If _booleanInstructionCount != 0 || _numericInstructionCount != 0 || GetManagedPackageCount() != 0 || _nextRuleID != 0
        JValue.release(root)
        Debug.Trace("[PSF GLOBAL RESTORE] REFUSED: Different or previously used local rule storage. No rules changed.")
        Return 0
    EndIf
    Int ticket = PSFAPIExecutionManager.BeginRuleActionMutation()
    If ticket <= 0
        JValue.release(root)
        Return 0
    EndIf
    ; Verify again after acquiring the mutation ticket. No latent calls in the write block.
    If PSFAPIExecutionManager.GetRuntimeSessionID() != restoreSession
        PSFAPIExecutionManager.EndRuleActionMutation(ticket)
        JValue.release(root)
        Return 0
    EndIf
    If _booleanInstructionCount != 0 || _numericInstructionCount != 0 || GetManagedPackageCount() != 0 || _nextRuleID != 0
        PSFAPIExecutionManager.EndRuleActionMutation(ticket)
        JValue.release(root)
        Return 0
    EndIf
    Int b = JMap.getObj(root, "booleanRules")
    Int n = JMap.getObj(root, "numericRules")
    Int bc = JArray.count(b)
    Int nc = JArray.count(n)
    Int i = 0
    While i < bc
        RestoreGlobalSeedBooleanRow(JArray.getObj(b, i), i)
        i += 1
    EndWhile
    i = 0
    While i < nc
        RestoreGlobalSeedNumericRow(JArray.getObj(n, i), i)
        i += 1
    EndWhile
    _managedPackageNames = packageNames
    _nextRuleID = JMap.getInt(root, "nextRuleID")
    ; Publish counts last. All newly published rules have their enabled flags false.
    _booleanInstructionCount = bc
    _numericInstructionCount = nc
    Bool verified = VerifyGlobalRuleSeed(root)
    If !verified
        ; Original storage had no visible rules or packages. Roll back the published metadata.
        _booleanInstructionCount = 0
        _numericInstructionCount = 0
        _nextRuleID = 0
        _managedPackageNames = new String[32]
        _booleanPackageSlots = new Int[64]
        _numericPackageSlots = new Int[64]
    EndIf
    PSFAPIExecutionManager.EndRuleActionMutation(ticket)
    JValue.release(root)
    If verified
        Debug.Trace("[PSF GLOBAL RESTORE] PASS: Boolean=" + bc + " Numeric=" + nc + " All new rules disabled.")
        Return 1
    EndIf
    Debug.Trace("[PSF GLOBAL RESTORE] FAIL: Read-back mismatch. Empty storage restored.")
    Return 0
EndFunction


; 146.2D3 automatic migration, using the native runtime-session identity.
; 1 restored disabled; 2 existing match; 3 no seed (legacy); -1 refused;
; 0 = transition, not ready, or another caller is checking.
Int Function EnsureGlobalSeedSession(String asSession)
    If asSession == "" || !_initialized || _rcAPISession != asSession
        Return 0
    EndIf
    If _globalSeedBusySession == asSession
        Return 0
    EndIf
    If _globalSeedCheckedSession == asSession
        If _globalLiveDirty
            Return 0
        EndIf
        Return _globalSeedSessionResult
    EndIf
    _globalSeedBusySession = asSession
    If PSFAPIExecutionManager.GetRuntimeSessionID() != asSession
        _globalSeedBusySession = ""
        Return 0
    EndIf
    Int result = SynchronizeGlobalLive(asSession)
    If PSFAPIExecutionManager.GetRuntimeSessionID() != asSession || _globalSeedBusySession != asSession
        If _globalSeedBusySession == asSession
            _globalSeedBusySession = ""
        EndIf
        Return 0
    EndIf
    _globalSeedSessionResult = result
    _globalSeedCheckedSession = asSession
    _globalSeedBusySession = ""
    Debug.Trace("[PSF GLOBAL SESSION] Result=" + result + " Session=" + asSession)
    Return result
EndFunction

Function RetryGlobalSeedSession()
    String session = PSFAPIExecutionManager.GetRuntimeSessionID()
    If session != "" && _globalSeedBusySession != session && !_globalLiveDirty
        _globalSeedCheckedSession = ""
        _globalSeedSessionResult = 0
    EndIf
EndFunction

String Function GetGlobalSeedSessionStatusText()
    String session = PSFAPIExecutionManager.GetRuntimeSessionID()
    If session == "" || _globalSeedCheckedSession != session
        Return "Pending"
    ElseIf _globalLiveDirty
        Return "Unpublished - paused"
    ElseIf _globalSeedSessionResult == 4
        Return "Live revision " + _globalLiveRevision
    ElseIf _globalSeedSessionResult == 1
        Return "Restored - disabled"
    ElseIf _globalSeedSessionResult == 2
        Return "Matched - activation kept"
    ElseIf _globalSeedSessionResult == 3
        Return "No seed - local mode"
    ElseIf _globalSeedSessionResult == -1
        Return "Refused - rules paused"
    EndIf
    Return "Pending"
EndFunction

Int Function BuildGlobalDefinitionRoot()
    EnsureManagedPackages()
    Int root = JValue.retain(JMap.object())
    Int b = JArray.object()
    Int n = JArray.object()
    Int packages = JArray.object()
    JMap.setStr(root, "type", "ArgusGlobalRuleSeed")
    JMap.setInt(root, "schemaVersion", 1)
    JMap.setInt(root, "nextRuleID", _nextRuleID)
    JMap.setObj(root, "booleanRules", b)
    JMap.setObj(root, "numericRules", n)
    JMap.setObj(root, "packages", packages)
    Int i = 0
    While i < _booleanInstructionCount
        JArray.addObj(b, BuildGlobalSeedBoolean(i))
        i += 1
    EndWhile
    i = 0
    While i < _numericInstructionCount
        JArray.addObj(n, BuildGlobalSeedNumeric(i))
        i += 1
    EndWhile
    i = 1
    While i <= 32
        If GetManagedPackageName(i) != ""
            Int row = JMap.object()
            JMap.setInt(row, "slot", i)
            JMap.setStr(row, "name", GetManagedPackageName(i))
            JArray.addObj(packages, row)
        EndIf
        i += 1
    EndWhile
    Return root
EndFunction

; D4: two alternating verified revisions. The D1 migration seed is immutable.
String Function GlobalLivePath(Int aiSlot)
    If aiSlot == 0
        Return JContainers.userDirectory() + "Argus_GlobalRules.A.json"
    EndIf
    Return JContainers.userDirectory() + "Argus_GlobalRules.B.json"
EndFunction

String Function GlobalLiveMarkerPath()
    Return JContainers.userDirectory() + "Argus_GlobalRules.state.json"
EndFunction

Bool Function GlobalPersistencePresent()
    Return _globalLiveDatabaseID != "" || GlobalRuleSeedExists() || JContainers.fileExistsAtPath(GlobalLivePath(0)) || JContainers.fileExistsAtPath(GlobalLivePath(1)) || JContainers.fileExistsAtPath(GlobalLiveMarkerPath())
EndFunction

Bool Function ValidateGlobalLiveRoot(Int root, Int aiSlot)
    String[] packageNames = new String[32]
    If !GlobalSeedValidateForRestore(root, packageNames)
        Return False
    EndIf
    If JMap.valueType(root, "databaseID") != 6 || JMap.getStr(root, "databaseID") == "" || JMap.valueType(root, "revision") != 2
        Return False
    EndIf
    Int rev = JMap.getInt(root, "revision")
    Return rev > 0 && rev % 2 == aiSlot
EndFunction

; Returned positive handle is retained; caller releases. 0=absent, -1=invalid.
Int Function ReadGlobalLiveSlots()
    Int a = 0
    Int b = 0
    If JContainers.fileExistsAtPath(GlobalLivePath(0))
        a = JValue.readFromFile(GlobalLivePath(0))
        If a <= 0
            Return -1
        EndIf
        JValue.retain(a)
        If !ValidateGlobalLiveRoot(a, 0)
            JValue.release(a)
            Return -1
        EndIf
    EndIf
    If JContainers.fileExistsAtPath(GlobalLivePath(1))
        b = JValue.readFromFile(GlobalLivePath(1))
        If b <= 0
            If a > 0
                JValue.release(a)
            EndIf
            Return -1
        EndIf
        JValue.retain(b)
        If !ValidateGlobalLiveRoot(b, 1)
            JValue.release(b)
            If a > 0
                JValue.release(a)
            EndIf
            Return -1
        EndIf
    EndIf
    If a == 0 && b == 0
        Return 0
    EndIf
    If a == 0
        If JMap.getInt(b, "revision") == 1
            Return b
        EndIf
        JValue.release(b)
        Return -1
    ElseIf b == 0
        JValue.release(a)
        Return -1
    EndIf
    Int ar = JMap.getInt(a, "revision")
    Int br = JMap.getInt(b, "revision")
    If JMap.getStr(a, "databaseID") != JMap.getStr(b, "databaseID") || (ar - br != 1 && br - ar != 1)
        JValue.release(a)
        JValue.release(b)
        Return -1
    EndIf
    If ar > br
        If JMap.getInt(a, "nextRuleID") < JMap.getInt(b, "nextRuleID")
            JValue.release(a)
            JValue.release(b)
            Return -1
        EndIf
        JValue.release(b)
        Return a
    EndIf
    If JMap.getInt(b, "nextRuleID") < JMap.getInt(a, "nextRuleID")
        JValue.release(a)
        JValue.release(b)
        Return -1
    EndIf
    JValue.release(a)
    Return b
EndFunction

Bool Function ValidateGlobalLiveMarker(Int marker, Int root)
    If !JValue.isMap(marker) || JMap.valueType(marker, "databaseID") != 6 || JMap.valueType(marker, "revision") != 2 || JMap.valueType(marker, "nextRuleID") != 2
        Return False
    EndIf
    Int rev = JMap.getInt(marker, "revision")
    Int current = JMap.getInt(root, "revision")
    Int nextID = JMap.getInt(marker, "nextRuleID")
    Return JMap.getStr(marker, "databaseID") == JMap.getStr(root, "databaseID") && rev > 0 && current >= rev && current - rev <= 1 && nextID >= 0 && nextID <= JMap.getInt(root, "nextRuleID")
EndFunction

Int Function ReadGlobalLive()
    Int root = ReadGlobalLiveSlots()
    Bool exists = JContainers.fileExistsAtPath(GlobalLiveMarkerPath())
    If root <= 0
        If exists
            Return -1
        EndIf
        Return root
    EndIf
    If !exists
        JValue.release(root)
        Return -1
    EndIf
    Int marker = JValue.readFromFile(GlobalLiveMarkerPath())
    If marker <= 0
        JValue.release(root)
        Return -1
    EndIf
    JValue.retain(marker)
    Bool valid = ValidateGlobalLiveMarker(marker, root)
    JValue.release(marker)
    If !valid
        JValue.release(root)
        Return -1
    EndIf
    Return root
EndFunction

Bool Function WriteGlobalLiveMarker(Int root)
    Int marker = JValue.retain(JMap.object())
    JMap.setStr(marker, "databaseID", JMap.getStr(root, "databaseID"))
    JMap.setInt(marker, "revision", JMap.getInt(root, "revision"))
    JMap.setInt(marker, "nextRuleID", JMap.getInt(root, "nextRuleID"))
    JValue.writeToFile(marker, GlobalLiveMarkerPath())
    JValue.release(marker)
    Int check = JValue.readFromFile(GlobalLiveMarkerPath())
    If check <= 0
        Return False
    EndIf
    JValue.retain(check)
    Bool valid = ValidateGlobalLiveMarker(check, root) && JMap.getInt(check, "revision") == JMap.getInt(root, "revision") && JMap.getInt(check, "nextRuleID") == JMap.getInt(root, "nextRuleID")
    JValue.release(check)
    Return valid
EndFunction

Bool Function WriteGlobalLive(String asDatabaseID, Int aiRevision, String asSession)
    If asDatabaseID == "" || aiRevision <= 0 || PSFAPIExecutionManager.GetRuntimeSessionID() != asSession
        Return False
    EndIf
    Int root = BuildGlobalDefinitionRoot()
    JMap.setStr(root, "databaseID", asDatabaseID)
    JMap.setInt(root, "revision", aiRevision)
    Int slot = aiRevision % 2
    If !ValidateGlobalLiveRoot(root, slot) || !VerifyGlobalRuleSeed(root)
        JValue.release(root)
        Debug.Trace("[PSF GLOBAL LIVE] Invalid local definitions. No file written.")
        Return False
    EndIf
    If PSFAPIExecutionManager.GetRuntimeSessionID() != asSession
        JValue.release(root)
        Return False
    EndIf
    JValue.writeToFile(root, GlobalLivePath(slot))
    JValue.release(root)
    Int check = ReadGlobalLiveSlots()
    If check <= 0
        Return False
    EndIf
    Bool verified = JMap.getStr(check, "databaseID") == asDatabaseID && JMap.getInt(check, "revision") == aiRevision && VerifyGlobalRuleSeed(check)
    If verified && PSFAPIExecutionManager.GetRuntimeSessionID() == asSession
        verified = WriteGlobalLiveMarker(check)
    Else
        verified = False
    EndIf
    JValue.release(check)
    If verified && PSFAPIExecutionManager.GetRuntimeSessionID() == asSession
        _globalLiveDatabaseID = asDatabaseID
        _globalLiveRevision = aiRevision
        _globalLiveBaseNextID = _nextRuleID
        _globalLiveDirty = False
        _globalLiveRefreshSerial += 1
        Debug.Trace("[PSF GLOBAL LIVE] PUBLISHED Revision=" + aiRevision + " Boolean=" + _booleanInstructionCount + " Numeric=" + _numericInstructionCount + " NextID=" + _nextRuleID)
        Return True
    EndIf
    Return False
EndFunction

; Copy a validated snapshot with activation flags supplied by the caller.
Function ApplyGlobalLiveRoot(Int root, String[] asPackages, Bool[] abB, Bool[] abN)
    Int b = JMap.getObj(root, "booleanRules")
    Int n = JMap.getObj(root, "numericRules")
    Int bc = JArray.count(b)
    Int nc = JArray.count(n)
    Int i = 0
    While i < bc
        RestoreGlobalSeedBooleanRow(JArray.getObj(b, i), i)
        _booleanEnabled[i] = abB[i]
        i += 1
    EndWhile
    i = 0
    While i < nc
        RestoreGlobalSeedNumericRow(JArray.getObj(n, i), i)
        _numericEnabled[i] = abN[i]
        i += 1
    EndWhile
    _managedPackageNames = asPackages
    _nextRuleID = JMap.getInt(root, "nextRuleID")
    _booleanInstructionCount = bc
    _numericInstructionCount = nc
EndFunction

Int Function ReconcileGlobalLive(Int root, String asSession)
    String databaseID = JMap.getStr(root, "databaseID")
    Int rev = JMap.getInt(root, "revision")
    Int priorNext = _globalLiveBaseNextID
    If _globalLiveDatabaseID == ""
        ; A pre-D4 save may inherit flags ONLY if it exactly matches the immutable seed.
        ; Empty unused saves can migrate with all flags false.
        Int seedResult = RestoreGlobalRuleSeed()
        If seedResult <= 0
            Debug.Trace("[PSF GLOBAL LIVE] REFUSED: Unverified legacy rule identity.")
            Return -1
        EndIf
        priorNext = _nextRuleID
    ElseIf _globalLiveDatabaseID != databaseID || _globalLiveRevision > rev || priorNext > JMap.getInt(root, "nextRuleID")
        Debug.Trace("[PSF GLOBAL LIVE] REFUSED: Database identity or revision mismatch.")
        Return -1
    EndIf
    String[] packageNames = new String[32]
    If !GlobalSeedValidateForRestore(root, packageNames)
        Return -1
    EndIf
    Int ticket = PSFAPIExecutionManager.BeginRuleActionMutation()
    If ticket <= 0
        Return -1
    EndIf
    If PSFAPIExecutionManager.GetRuntimeSessionID() != asSession
        PSFAPIExecutionManager.EndRuleActionMutation(ticket)
        Return -1
    EndIf
    ; Build rollback data before touching the live arrays.
    Int previous = BuildGlobalDefinitionRoot()
    String[] oldPackages = new String[32]
    If !GlobalSeedValidateForRestore(previous, oldPackages)
        JValue.release(previous)
        PSFAPIExecutionManager.EndRuleActionMutation(ticket)
        Return -1
    EndIf
    Bool[] oldB = new Bool[64]
    Bool[] oldN = new Bool[64]
    Bool[] newB = new Bool[64]
    Bool[] newN = new Bool[64]
    Int i = 0
    While i < _booleanInstructionCount
        oldB[i] = _booleanEnabled[i]
        i += 1
    EndWhile
    i = 0
    While i < _numericInstructionCount
        oldN[i] = _numericEnabled[i]
        i += 1
    EndWhile
    Int b = JMap.getObj(root, "booleanRules")
    Int n = JMap.getObj(root, "numericRules")
    Int idValue = 0
    Int oldIndex = 0
    Int kept = 0
    i = 0
    While i < JArray.count(b)
        idValue = JMap.getInt(JArray.getObj(b, i), "id")
        oldIndex = FindBooleanRuleIndexByID(idValue)
        If oldIndex >= 0 && idValue < priorNext
            newB[i] = oldB[oldIndex]
            If newB[i]
                kept += 1
            EndIf
        EndIf
        i += 1
    EndWhile
    i = 0
    While i < JArray.count(n)
        idValue = JMap.getInt(JArray.getObj(n, i), "id")
        oldIndex = FindNumericRuleIndexByID(idValue)
        If oldIndex >= 0 && idValue < priorNext
            newN[i] = oldN[oldIndex]
            If newN[i]
                kept += 1
            EndIf
        EndIf
        i += 1
    EndWhile
    ApplyGlobalLiveRoot(root, packageNames, newB, newN)
    Bool verified = VerifyGlobalRuleSeed(root)
    If !verified
        ApplyGlobalLiveRoot(previous, oldPackages, oldB, oldN)
    Else
        _globalLiveDatabaseID = databaseID
        _globalLiveRevision = rev
        _globalLiveBaseNextID = _nextRuleID
        _globalLiveDirty = False
        _globalLiveRefreshSerial += 1
    EndIf
    JValue.release(previous)
    PSFAPIExecutionManager.EndRuleActionMutation(ticket)
    If !verified
        Debug.Trace("[PSF GLOBAL LIVE] Reconciliation failed. Local definitions restored.")
        Return -1
    EndIf
    Debug.Trace("[PSF GLOBAL LIVE] SYNC Revision=" + rev + " EnabledKept=" + kept + " Boolean=" + _booleanInstructionCount + " Numeric=" + _numericInstructionCount + " NextID=" + _nextRuleID)
    Return 4
EndFunction

Int Function SynchronizeGlobalLive(String asSession)
    Int root = ReadGlobalLive()
    If root < 0
        Debug.Trace("[PSF GLOBAL LIVE] Invalid revision files. Rules paused.")
        Return -1
    ElseIf root > 0
        _globalSeedSeen = True
        Int result = ReconcileGlobalLive(root, asSession)
        JValue.release(root)
        Return result
    EndIf
    If _globalLiveDatabaseID != ""
        Debug.Trace("[PSF GLOBAL LIVE] Database missing. Rules paused.")
        Return -1
    EndIf
    If !GlobalRuleSeedExists()
        If _globalSeedSeen
            Return -1
        EndIf
        ; First clean installation creates its own empty migration baseline.
        If _booleanInstructionCount == 0 && _numericInstructionCount == 0 && _nextRuleID == 0 && GetManagedPackageCount() == 0
            If !CreateGlobalRuleSeed()
                Return -1
            EndIf
        Else
            Return 3
        EndIf
    EndIf
    _globalSeedSeen = True
    Int migrated = RestoreGlobalRuleSeed()
    If migrated <= 0
        Return -1
    EndIf
    ; Promote the verified seed, not an unrelated save. Leave seed intact.
    Int ticket = PSFAPIExecutionManager.BeginRuleActionMutation()
    If ticket <= 0
        Return -1
    EndIf
    Bool published = WriteGlobalLive(asSession, 1, asSession)
    PSFAPIExecutionManager.EndRuleActionMutation(ticket)
    If published
        Return 4
    EndIf
    Return -1
EndFunction

Bool Function CanEditGlobalDefinitions()
    EnsureInitialized()
    String session = PSFAPIExecutionManager.GetRuntimeSessionID()
    PSFLogging.WriteLog(8, "[RULE CREATE DIAG] Session=" + session + " Busy=" + _globalSeedBusySession + " RCAPI=" + _rcAPISession + " SeedChecked=" + _globalSeedCheckedSession + " SeedResult=" + _globalSeedSessionResult + " BooleanCount=" + _booleanInstructionCount)
    If session == "" || _globalSeedBusySession == session || _rcAPISession != session
        Return False
    EndIf
    If _globalSeedCheckedSession != session
        If EnsureGlobalSeedSession(session) <= 0
            Debug.Notification("[Argus] Global rules unavailable. Edit blocked.")
            Return False
        EndIf
    EndIf
    If _globalSeedSessionResult <= 0
        Debug.Notification("[Argus] Global rules unavailable. Edit blocked.")
        Return False
    EndIf
    Return True
EndFunction

Function MarkGlobalDefinitionsDirty()
    If _globalLiveDatabaseID != ""
        _globalLiveDirty = True
    EndIf
EndFunction

Int Function GetGlobalLiveRefreshSerial()
    Return _globalLiveRefreshSerial
EndFunction

Bool Function GlobalDefinitionsDirty()
    Return _globalLiveDirty
EndFunction

; Commit a completed MCM configuration session, not each intermediate setter.
Bool Function PublishGlobalDefinitions()
    If !_globalLiveDirty
        Return True
    EndIf
    String session = PSFAPIExecutionManager.GetRuntimeSessionID()
    If session == "" || _globalSeedCheckedSession != session || _globalSeedBusySession == session || _globalSeedSessionResult <= 0 || _globalLiveRevision >= 2147483646
        Return False
    EndIf
    _globalSeedBusySession = session
    Int ticket = PSFAPIExecutionManager.BeginRuleActionMutation()
    If ticket <= 0
        _globalSeedBusySession = ""
        Return False
    EndIf
    Int root = ReadGlobalLive()
    Bool ok = False
    If root > 0
        If JMap.getStr(root, "databaseID") == _globalLiveDatabaseID && JMap.getInt(root, "revision") == _globalLiveRevision && JMap.getInt(root, "nextRuleID") <= _nextRuleID
            If VerifyGlobalRuleSeed(root)
                _globalLiveDirty = False
                _globalLiveRefreshSerial += 1
                ok = True
            Else
                ok = WriteGlobalLive(_globalLiveDatabaseID, _globalLiveRevision + 1, session)
            EndIf
        EndIf
        JValue.release(root)
    EndIf
    PSFAPIExecutionManager.EndRuleActionMutation(ticket)
    _globalSeedBusySession = ""
    If !ok
        Debug.Trace("[PSF GLOBAL LIVE] PUBLISH FAILED. Unpublished edits retained locally; rules paused.")
        Debug.Notification("[Argus] Global save failed. Rules paused; retry in Package Manager.")
    EndIf
    Return ok
EndFunction

; RC package operations. Service references are bound by the existing adapter.
PSFServiceHub _rcHub
PSFAPIAdapter _rcAdapter
String _rcAPISession = ""
String _rcAPIAttempt = ""
Bool Function RCBindServices(PSFServiceHub hub, PSFAPIAdapter adapter, String session)
    If _rcAPISession == session && session != ""
        Return True
    EndIf
    If session == "" || _rcAPIAttempt == session || hub == None
        Return False
    EndIf
    _rcAPIAttempt = session
    _rcHub = hub
    _rcAdapter = adapter
    PSFAPIConfigurationManager inputs = hub.GetAPIConfigurationManager()
    PSFAPIActionConfigurationManager actions = hub.GetAPIActionConfigurationManager()
    If inputs == None || actions == None
        Return False
    EndIf
    If !inputs.LoadConfiguration()
        Debug.Trace("[ARGUS RC] API input reload failed; rules paused.")
        Return False
    EndIf
    If !actions.LoadConfiguration()
        Debug.Trace("[ARGUS RC] API action reload failed; rules paused.")
        Return False
    EndIf
    PSFAdapterManager manager = hub.GetAdapterManager()
    If manager == None || !manager.RefreshAdapterStates(adapter)
        Debug.Trace("[ARGUS RC] API state refresh failed; rules paused.")
        Return False
    EndIf
    If PSFAPIExecutionManager.GetRuntimeSessionID() != session
        Return False
    EndIf
    _rcAPISession = session
    Debug.Trace("[ARGUS RC] Global APIs synchronized. Session=" + session)
    Return True
EndFunction
PSFServiceHub Function RCGetHub()

    if _rcHub != None
        return _rcHub
    endif

    PSFLogging.WriteLog(6, "[PM HUB] Cached ServiceHub missing. Attempting recovery.")

    PSFServiceHub hub = Game.GetFormFromFile(0x48AE, "PSF_Framework.esp") as PSFServiceHub

    if hub == None
        PSFLogging.WriteLog(6, "[PM HUB] Recovery failed: ServiceHub quest unavailable.")
        return None
    endif

    if hub.GetMCMData() != Self
        PSFLogging.WriteLog(6, "[PM HUB] Recovery refused: MCMData instance mismatch.")
        return None
    endif

    _rcHub = hub

    PSFLogging.WriteLog(6, "[PM HUB] ServiceHub recovered successfully.")

    return _rcHub

EndFunction
PSFAPIAdapter Function RCGetAdapter()
    Return _rcAdapter
EndFunction

; Validate and append a complete, already remapped package as one rule mutation.
; Incoming IDs are never used, and new rules always start disabled.
Int Function RCAppendPackage(String packageName, Int b, Int n)
    Return RCAppendOrReplacePackage(packageName, b, n, 0)
EndFunction

; replacementSlot is zero for new packages, otherwise the confirmed existing slot.
Int Function RCAppendOrReplacePackage(String packageName, Int b, Int n, Int replacementSlot)
    If !RCHasLiveDatabase() || !JValue.isArray(b) || !JValue.isArray(n)
        Return 0
    EndIf
    Int ticket = PSFAPIExecutionManager.BeginRuleActionMutation()
    If ticket <= 0
        Return 0
    EndIf
    Int result = RCAppendOrReplacePackageCore(packageName, b, n, replacementSlot)
    PSFAPIExecutionManager.EndRuleActionMutation(ticket)
    Return result
EndFunction

Int Function RCAppendOrReplacePackageCore(String packageName, Int b, Int n, Int replacementSlot)
    Int bc = JArray.count(b)
    Int nc = JArray.count(n)
    If bc + nc <= 0 || _nextRuleID > 2147483646 - bc - nc || packageName == "" || replacementSlot < 0 || replacementSlot > 32
        Return 0
    EndIf
    Int slot = 0
    Int i = 1
    While i <= 32
        If GetManagedPackageName(i) == packageName
            If i != replacementSlot
                Return 0
            EndIf
            slot = i
        ElseIf replacementSlot == 0 && slot == 0 && GetManagedPackageName(i) == ""
            slot = i
        EndIf
        i += 1
    EndWhile
    If slot == 0 || (replacementSlot > 0 && slot != replacementSlot)
        Return 0
    EndIf
    Int root = BuildGlobalDefinitionRoot()
    Int rb = JMap.getObj(root, "booleanRules")
    Int rn = JMap.getObj(root, "numericRules")
    Int packages = JMap.getObj(root, "packages")
    ; Modify only a candidate snapshot. The live package is untouched until
    ; the complete remapped replacement passes database validation.
    If replacementSlot > 0
        RCRemovePackageRows(rb, replacementSlot)
        RCRemovePackageRows(rn, replacementSlot)
    Else
        Int p = JMap.object()
        JMap.setStr(p, "name", packageName)
        JMap.setInt(p, "slot", slot)
        JArray.addObj(packages, p)
    EndIf
    If JArray.count(rb) + bc > 64 || JArray.count(rn) + nc > 64
        JValue.release(root)
        Return 0
    EndIf
    Int nextID = _nextRuleID
    Int row = 0
    i = 0
    While i < bc + nc
        If i < bc
            row = JValue.deepCopy(JArray.getObj(b, i))
        Else
            row = JValue.deepCopy(JArray.getObj(n, i - bc))
        EndIf
        JMap.setInt(row, "id", nextID)
        JMap.setInt(row, "packageSlot", slot)
        If i < bc
            JArray.addObj(rb, row)
        Else
            JArray.addObj(rn, row)
        EndIf
        nextID += 1
        i += 1
    EndWhile
    JMap.setInt(root, "nextRuleID", nextID)
    String[] packageNames = new String[32]
    If !GlobalSeedValidateForRestore(root, packageNames)
        JValue.release(root)
        Return 0
    EndIf
    ; Preserve activation only for surviving IDs. Replacement/new IDs are
    ; deliberately not found in the old arrays and start disabled.
    Bool[] keepB = new Bool[64]
    Bool[] keepN = new Bool[64]
    Int oldIndex = -1
    i = 0
    While i < JArray.count(rb)
        oldIndex = FindBooleanRuleIndexByID(JMap.getInt(JArray.getObj(rb, i), "id"))
        If oldIndex >= 0
            keepB[i] = _booleanEnabled[oldIndex]
        EndIf
        i += 1
    EndWhile
    i = 0
    While i < JArray.count(rn)
        oldIndex = FindNumericRuleIndexByID(JMap.getInt(JArray.getObj(rn, i), "id"))
        If oldIndex >= 0
            keepN[i] = _numericEnabled[oldIndex]
        EndIf
        i += 1
    EndWhile
    ApplyGlobalLiveRoot(root, packageNames, keepB, keepN)
    MarkGlobalDefinitionsDirty()
    _globalLiveRefreshSerial += 1
    JValue.release(root)
    Debug.Trace("[ARGUS RC] Stored package " + packageName + " B=" + bc + " N=" + nc + " ReplacedSlot=" + replacementSlot)
    Return slot
EndFunction

Function RCRemovePackageRows(Int rows, Int slot)
    Int i = JArray.count(rows) - 1
    While i >= 0
        If JMap.getInt(JArray.getObj(rows, i), "packageSlot") == slot
            JArray.eraseIndex(rows, i)
        EndIf
        i -= 1
    EndWhile
EndFunction

Bool Function RCHasLiveDatabase()
    Return _globalLiveDatabaseID != "" && CanEditGlobalDefinitions()
EndFunction

; Explicit bulk activation (not a reversible package suspension).
Bool Function RCBulkMembers(Int slot, Bool enabled)
    If GetManagedPackageName(slot) == "" || !CanEditGlobalDefinitions()
        Return False
    EndIf
    Int ticket = PSFAPIExecutionManager.BeginRuleActionMutation()
    If ticket <= 0
        Return False
    EndIf
    Int i = 0
    While i < _booleanInstructionCount
        If GetManagedRulePackage(i, False) == slot
            _booleanEnabled[i] = enabled
        EndIf
        i += 1
    EndWhile
    i = 0
    While i < _numericInstructionCount
        If GetManagedRulePackage(i, True) == slot
            _numericEnabled[i] = enabled
        EndIf
        i += 1
    EndWhile
    _globalLiveRefreshSerial += 1
    PSFAPIExecutionManager.EndRuleActionMutation(ticket)
    Return True
EndFunction

Bool Function RCDependencyUsed(Int idValue, Bool abIsAction)
    If !CanEditGlobalDefinitions()
        Return True
    EndIf
    Int i = 0
    String ns = "psf.api.entry." + idValue
    While i < GetBooleanInstructionCount()
        If abIsAction && GetBooleanInstructionActionID(i) == idValue
            Return True
        ElseIf !abIsAction && GetBooleanInstructionNamespace(i) == ns
            Return True
        EndIf
        i += 1
    EndWhile
    i = 0
    While i < GetNumericInstructionCount()
        If abIsAction && GetNumericInstructionActionID(i) == idValue
            Return True
        ElseIf !abIsAction && GetNumericInstructionNamespace(i) == ns
            Return True
        EndIf
        i += 1
    EndWhile
    Return False
EndFunction

Function RCActivationChanged()
    _globalLiveRefreshSerial += 1
EndFunction


;==============================================================================
; STANDALONE PORTABLE RULE IMPORT
;==============================================================================

Int Function RCStoreStandaloneRule(Int row, Bool numeric, Int replaceID, Bool replaceNumeric, Bool enabled)
    If !RCHasLiveDatabase() || !JValue.isMap(row) || replaceID < -1
        Return -1
    EndIf
    Int ticket = PSFAPIExecutionManager.BeginRuleActionMutation()
    If ticket <= 0
        Return -1
    EndIf
    Int result = RCStoreStandaloneRuleCore(row, numeric, replaceID, replaceNumeric, enabled)
    PSFAPIExecutionManager.EndRuleActionMutation(ticket)
    Return result
EndFunction


; Standalone importer uses the already assigned package manager reference.
PSFRulePackageManager _standalonePackageManager

Function RCBindStandalonePackageManager(PSFRulePackageManager manager)
    _standalonePackageManager = manager
EndFunction

PSFRulePackageManager Function RCGetStandalonePackageManager()
    Return _standalonePackageManager
EndFunction


Int Function RCStoreStandaloneRuleCore(Int row, Bool numeric, Int replaceID, Bool replaceNumeric, Bool enabled)
    If !RCHasLiveDatabase() || _nextRuleID >= 2147483646
        Return -1
    EndIf
    Int replaceIndex = -1
    If replaceID >= 0
        If replaceNumeric
            replaceIndex = FindNumericRuleIndexByID(replaceID)
            If replaceIndex < 0 || GetNumericInstructionMessage(replaceIndex) != JMap.getStr(row, "message")
                Return -1
            EndIf
        Else
            replaceIndex = FindBooleanRuleIndexByID(replaceID)
            If replaceIndex < 0 || GetBooleanInstructionMessage(replaceIndex) != JMap.getStr(row, "message")
                Return -1
            EndIf
        EndIf
    EndIf
    Int count = _booleanInstructionCount
    If numeric
        count = _numericInstructionCount
    EndIf
    If count >= 64 && (replaceIndex < 0 || replaceNumeric != numeric)
        Return -1
    EndIf
    Int root = BuildGlobalDefinitionRoot()
    Int rb = JMap.getObj(root, "booleanRules")
    Int rn = JMap.getObj(root, "numericRules")
    Int rows = rb
    If numeric
        rows = rn
    EndIf
    Int newID = _nextRuleID
    Int importedRow = JValue.deepCopy(row)
    JMap.setInt(importedRow, "id", newID)
    JMap.setInt(importedRow, "packageSlot", 0)
    If replaceIndex >= 0 && replaceNumeric == numeric
        JArray.setObj(rows, replaceIndex, importedRow)
    Else
        If replaceIndex >= 0
            If replaceNumeric
                JArray.eraseIndex(rn, replaceIndex)
            Else
                JArray.eraseIndex(rb, replaceIndex)
            EndIf
        EndIf
        JArray.addObj(rows, importedRow)
    EndIf
    JMap.setInt(root, "nextRuleID", newID + 1)
    String[] packageNames = new String[32]
    If !GlobalSeedValidateForRestore(root, packageNames)
        JValue.release(root)
        Return -1
    EndIf
    Bool[] keepB = new Bool[64]
    Bool[] keepN = new Bool[64]
    Int i = 0
    Int idValue = 0
    Int oldIndex = 0
    While i < JArray.count(rb)
        idValue = JMap.getInt(JArray.getObj(rb, i), "id")
        If idValue == newID
            keepB[i] = enabled
        Else
            oldIndex = FindBooleanRuleIndexByID(idValue)
            If oldIndex >= 0
                keepB[i] = _booleanEnabled[oldIndex]
            EndIf
        EndIf
        i += 1
    EndWhile
    i = 0
    While i < JArray.count(rn)
        idValue = JMap.getInt(JArray.getObj(rn, i), "id")
        If idValue == newID
            keepN[i] = enabled
        Else
            oldIndex = FindNumericRuleIndexByID(idValue)
            If oldIndex >= 0
                keepN[i] = _numericEnabled[oldIndex]
            EndIf
        EndIf
        i += 1
    EndWhile
    ApplyGlobalLiveRoot(root, packageNames, keepB, keepN)
    MarkGlobalDefinitionsDirty()
    JValue.release(root)
    Debug.Trace("[ARGUS IMPORT] Standalone rule stored. ID=" + newID)
    Return newID
EndFunction


Int Function GetRuntimeActivationRevision()
    Return _runtimeActivationRevision
EndFunction

Bool Function GetBooleanInstructionDebugNotification(Int aiIndex)
    EnsureInitialized()
    EnsureNotificationArrays()

    if aiIndex < 0 || aiIndex >= _booleanInstructionCount
        return False
    endif

    return _booleanDebugNotification[aiIndex]
EndFunction

Bool Function SetBooleanInstructionDebugNotification(Int aiIndex, Bool abEnabled)

    if !CanEditGlobalDefinitions()
        return False
    endif

    EnsureInitialized()
    EnsureNotificationArrays()

    if aiIndex < 0 || aiIndex >= _booleanInstructionCount
        return False
    endif

    Int queueMutationTicket = PSFAPIExecutionManager.BeginRuleActionMutation()

    if queueMutationTicket <= 0
        return False
    endif

    _booleanDebugNotification[aiIndex] = abEnabled

    MarkGlobalDefinitionsDirty()

    PSFAPIExecutionManager.EndRuleActionMutation(queueMutationTicket)

    return True
EndFunction

Bool Function GetBooleanInstructionHUDNotification(Int aiIndex)
    EnsureInitialized()
    EnsureNotificationArrays()

    if aiIndex < 0 || aiIndex >= _booleanInstructionCount
        return False
    endif

    return _booleanHUDNotification[aiIndex]
EndFunction

Bool Function SetBooleanInstructionHUDNotification(Int aiIndex, Bool abEnabled)

    if !CanEditGlobalDefinitions()
        return False
    endif

    EnsureInitialized()
    EnsureNotificationArrays()

    if aiIndex < 0 || aiIndex >= _booleanInstructionCount
        return False
    endif

    Int queueMutationTicket = PSFAPIExecutionManager.BeginRuleActionMutation()

    if queueMutationTicket <= 0
        return False
    endif

    _booleanHUDNotification[aiIndex] = abEnabled

    MarkGlobalDefinitionsDirty()

    PSFAPIExecutionManager.EndRuleActionMutation(queueMutationTicket)

    return True
EndFunction

Bool Function GetNumericInstructionDebugNotification(Int aiIndex)
    EnsureInitialized()
    EnsureNotificationArrays()

    if aiIndex < 0 || aiIndex >= _numericInstructionCount
        return False
    endif

    return _numericDebugNotification[aiIndex]
EndFunction

Bool Function SetNumericInstructionDebugNotification(Int aiIndex, Bool abEnabled)

    if !CanEditGlobalDefinitions()
        return False
    endif

    EnsureInitialized()
    EnsureNotificationArrays()

    if aiIndex < 0 || aiIndex >= _numericInstructionCount
        return False
    endif

    Int queueMutationTicket = PSFAPIExecutionManager.BeginRuleActionMutation()

    if queueMutationTicket <= 0
        return False
    endif

    _numericDebugNotification[aiIndex] = abEnabled

    MarkGlobalDefinitionsDirty()

    PSFAPIExecutionManager.EndRuleActionMutation(queueMutationTicket)

    return True
EndFunction

Bool Function GetNumericInstructionHUDNotification(Int aiIndex)
    EnsureInitialized()
    EnsureNotificationArrays()

    if aiIndex < 0 || aiIndex >= _numericInstructionCount
        return False
    endif

    return _numericHUDNotification[aiIndex]
EndFunction

Bool Function SetNumericInstructionHUDNotification(Int aiIndex, Bool abEnabled)

    if !CanEditGlobalDefinitions()
        return False
    endif

    EnsureInitialized()
    EnsureNotificationArrays()

    if aiIndex < 0 || aiIndex >= _numericInstructionCount
        return False
    endif

    Int queueMutationTicket = PSFAPIExecutionManager.BeginRuleActionMutation()

    if queueMutationTicket <= 0
        return False
    endif

    _numericHUDNotification[aiIndex] = abEnabled

    MarkGlobalDefinitionsDirty()

    PSFAPIExecutionManager.EndRuleActionMutation(queueMutationTicket)

    return True
EndFunction

Function EnsureNotificationArrays()

    if _booleanDebugNotification.Length != 64
        _booleanDebugNotification = new Bool[64]
    endif

    if _booleanHUDNotification.Length != 64
        _booleanHUDNotification = new Bool[64]
    endif

    if _numericDebugNotification.Length != 64
        _numericDebugNotification = new Bool[64]
    endif

    if _numericHUDNotification.Length != 64
        _numericHUDNotification = new Bool[64]
    endif

EndFunction

String Function GetBooleanInstructionRuleName(Int aiIndex)

    EnsureInitialized()
    EnsureRuleNameArrays()

    if aiIndex < 0 || aiIndex >= _booleanInstructionCount
        return ""
    endif

    return _booleanRuleNames[aiIndex]

EndFunction

Bool Function SetBooleanInstructionRuleName(Int aiIndex, String asName)

    if !CanEditGlobalDefinitions()
        return False
    endif

    EnsureInitialized()
    EnsureRuleNameArrays()

    if aiIndex < 0 || aiIndex >= _booleanInstructionCount
        return False
    endif

    Int queueMutationTicket = PSFAPIExecutionManager.BeginRuleActionMutation()

    if queueMutationTicket <= 0
        return False
    endif

    _booleanRuleNames[aiIndex] = asName

    MarkGlobalDefinitionsDirty()

    PSFAPIExecutionManager.EndRuleActionMutation(queueMutationTicket)

    return True

EndFunction

String Function GetNumericInstructionRuleName(Int aiIndex)

    EnsureInitialized()
    EnsureRuleNameArrays()

    if aiIndex < 0 || aiIndex >= _numericInstructionCount
        return ""
    endif

    return _numericRuleNames[aiIndex]

EndFunction

Bool Function SetNumericInstructionRuleName(Int aiIndex, String asName)

    if !CanEditGlobalDefinitions()
        return False
    endif

    EnsureInitialized()
    EnsureRuleNameArrays()

    if aiIndex < 0 || aiIndex >= _numericInstructionCount
        return False
    endif

    Int queueMutationTicket = PSFAPIExecutionManager.BeginRuleActionMutation()

    if queueMutationTicket <= 0
        return False
    endif

    _numericRuleNames[aiIndex] = asName

    MarkGlobalDefinitionsDirty()

    PSFAPIExecutionManager.EndRuleActionMutation(queueMutationTicket)

    return True

EndFunction

Function EnsureRuleNameArrays()

    if _booleanRuleNames.Length != 64
        _booleanRuleNames = new String[64]

        Int b = 0

        while b < _booleanInstructionCount
            _booleanRuleNames[b] = _booleanMessages[b]
            b += 1
        endwhile
    endif

    if _numericRuleNames.Length != 64
        _numericRuleNames = new String[64]

        Int n = 0

        while n < _numericInstructionCount
            _numericRuleNames[n] = _numericMessages[n]
            n += 1
        endwhile
    endif

EndFunction
