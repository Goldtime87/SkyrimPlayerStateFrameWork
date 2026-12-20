Scriptname PSFAPIActionConfigurationManager extends Quest

;==============================================================================
; Player State Framework
; Generic API Action Configuration Manager
;
; Responsibilities:
;   - Own persistent API Action configuration
;   - Allocate stable API Action IDs
;   - Validate configuration and arguments
;   - Manage configuration lifecycle
;
; This manager does not execute API Actions.
;==============================================================================

String Property ConfigurationFileName = "PSF_APIActions.json" AutoReadOnly
Int Property MaxAPIEntries = 100 AutoReadOnly
Int Property MaxAPIArguments = 64 AutoReadOnly
Int Property FirstAPIActionID = 10000 AutoReadOnly

Int _configuration
Int _information
Int _actions

Bool _initialized = False
Bool _loadFailed = False
Bool _configurationReady = False

;==============================================================================
; INITIALIZATION
;==============================================================================

Bool Function Initialize()
    Int queueMutationTicket = PSFAPIExecutionManager.BeginRuleActionMutation()
    Bool queueMutationResult = InitializeH9B2Core()
    if queueMutationTicket > 0
        PSFAPIExecutionManager.EndRuleActionMutation(queueMutationTicket)
    endif
    return queueMutationResult
EndFunction

Bool Function InitializeH9B2Core()

    If _initialized
        Return True
    EndIf

    Debug.Trace("[PSF][APIActionConfig] Initializing.")

    _configuration = JMap.object()

    If !_configuration
        Debug.Trace("[PSF][APIActionConfig] ERROR: Cannot create root.")
        Return False
    EndIf

    JValue.retain(_configuration, "PSFAPIActionConfigurationManager")

    _information = JMap.object()

    If !_information
        JValue.release(_configuration)
        _configuration = 0
        Return False
    EndIf

    _actions = JArray.object()

    If !_actions
        JValue.release(_configuration)
        _configuration = 0
        _information = 0
        Return False
    EndIf

    JMap.setStr(_information, "id", "PSF.APIActions")
    JMap.setStr(_information, "type", "APIActionConfiguration")
    JMap.setInt(_information, "version", 1)

    JMap.setObj(_configuration, "information", _information)
    JMap.setInt(_configuration, "nextActionID", FirstAPIActionID)
    JMap.setObj(_configuration, "actions", _actions)

    _initialized = True
    _loadFailed = False
    _configurationReady = False

    Debug.Trace("[PSF][APIActionConfig] Initialized.")

    Return True

EndFunction

;==============================================================================
; ACCESSORS
;==============================================================================

Bool Function IsInitialized()
    Return _initialized
EndFunction

Bool Function HasLoadFailed()
    Return _loadFailed
EndFunction

Bool Function IsConfigurationReady()

    Return _initialized && _configurationReady && !_loadFailed && _configuration > 0 && _information > 0 && _actions > 0

EndFunction

String Function GetConfigurationPath()
    Return JContainers.userDirectory() + ConfigurationFileName
EndFunction

Int Function GetActionCount()

    If !_initialized || !_actions
        Return 0
    EndIf

    Return JArray.count(_actions)

EndFunction

Int Function GetNextActionID()

    If !_initialized || !_configuration
        Return -1
    EndIf

    Return JMap.getInt(_configuration, "nextActionID", -1)

EndFunction

;==============================================================================
; DIAGNOSTICS
;==============================================================================

Function DumpConfiguration()

    Debug.Trace("[PSF][APIActionConfig] ===============================")
    Debug.Trace("[PSF][APIActionConfig] Initialized = " + _initialized)
    Debug.Trace("[PSF][APIActionConfig] Load Failed = " + _loadFailed)
    Debug.Trace("[PSF][APIActionConfig] Path = " + GetConfigurationPath())
    Debug.Trace("[PSF][APIActionConfig] Action Count = " + GetActionCount())
    Debug.Trace("[PSF][APIActionConfig] Next Action ID = " + GetNextActionID())
    Debug.Trace("[PSF][APIActionConfig] ===============================")

EndFunction
;==============================================================================
; CONFIGURATION VALIDATION
;==============================================================================

Bool Function ValidateConfiguration(Int aiConfiguration, Bool abValidateEntries = True)

    If !aiConfiguration || !JValue.isMap(aiConfiguration)
        Return False
    EndIf

    If JMap.valueType(aiConfiguration, "information") != 5 || \
       JMap.valueType(aiConfiguration, "nextActionID") != 2 || \
       JMap.valueType(aiConfiguration, "actions") != 5
        Return False
    EndIf

    Int information = JMap.getObj(aiConfiguration, "information")
    Int actions = JMap.getObj(aiConfiguration, "actions")
    Int nextID = JMap.getInt(aiConfiguration, "nextActionID")

    If !JValue.isMap(information) || !JValue.isArray(actions)
        Return False
    EndIf

    If JMap.valueType(information, "id") != 6 || \
       JMap.valueType(information, "type") != 6 || \
       JMap.valueType(information, "version") != 2
        Return False
    EndIf

    If JMap.getStr(information, "id") != "PSF.APIActions" || \
       JMap.getStr(information, "type") != "APIActionConfiguration" || \
       JMap.getInt(information, "version") != 1
        Return False
    EndIf

    If nextID < FirstAPIActionID
        Return False
    EndIf

    Int actionCount = JArray.count(actions)

    If actionCount > MaxAPIEntries
        Return False
    EndIf

    Int i = 0
    Int highestID = FirstAPIActionID - 1

    While i < actionCount

        If JArray.valueType(actions, i) != 5
            Return False
        EndIf

        Int actionEntry = JArray.getObj(actions, i)

        If !actionEntry || !JValue.isMap(actionEntry)
            Return False
        EndIf

        If JMap.valueType(actionEntry, "id") != 2
            Return False
        EndIf

        Int actionID = JMap.getInt(actionEntry, "id")

        If actionID < FirstAPIActionID || actionID >= nextID
            Return False
        EndIf

        If abValidateEntries
            If !ValidateActionEntry(actionEntry, nextID)
                Return False
            EndIf
        EndIf

        If actionID > highestID
            highestID = actionID
        EndIf

        Int j = 0

        While j < i

            Int previousAction = JArray.getObj(actions, j)

            If JMap.getInt(previousAction, "id") == actionID
                Debug.Trace("[PSF][APIActionConfig] Duplicate action ID.")
                Return False
            EndIf

            j += 1

        EndWhile

        i += 1

    EndWhile

    If nextID <= highestID
        Return False
    EndIf

    Return True

EndFunction

;==============================================================================
; ACTION ENTRY VALIDATION
;==============================================================================

Bool Function ValidateActionEntry(Int aiAction, Int aiNextID)

    If !aiAction || !JValue.isMap(aiAction)
        Return False
    EndIf

    If JMap.valueType(aiAction, "id") != 2 || \
       JMap.valueType(aiAction, "name") != 6 || \
       JMap.valueType(aiAction, "script") != 6 || \
       JMap.valueType(aiAction, "function") != 6 || \
       JMap.valueType(aiAction, "returnType") != 6 || \
       JMap.valueType(aiAction, "targetMode") != 6 || \
       JMap.valueType(aiAction, "targetFormID") != 6 || \
       JMap.valueType(aiAction, "arguments") != 5 || \
       JMap.valueType(aiAction, "enabled") != 2
        Return False
    EndIf

    Int actionID = JMap.getInt(aiAction, "id")

    If actionID < FirstAPIActionID || actionID >= aiNextID
        Return False
    EndIf

    If JMap.getStr(aiAction, "name") == "" || \
       JMap.getStr(aiAction, "script") == "" || \
       JMap.getStr(aiAction, "function") == ""
        Return False
    EndIf

    String returnType = JMap.getStr(aiAction, "returnType")

    If returnType != "None" && \
       returnType != "Bool" && \
       returnType != "Int" && \
       returnType != "Float" && \
       returnType != "String"
        Return False
    EndIf

    String targetMode = JMap.getStr(aiAction, "targetMode")
    String targetFormID = JMap.getStr(aiAction, "targetFormID")
    String apiScriptName = JMap.getStr(aiAction, "script")

    If targetMode == "G"

        If targetFormID != "0"
            Return False
        EndIf

    ElseIf targetMode == "I"

        If targetFormID == "" || targetFormID == "0"
            Return False
        EndIf

        If apiScriptName == "Actor"

            ; Legacy Actor targets may omit targetPlugin.
            If JMap.hasKey(aiAction, "targetPlugin")

                If JMap.valueType(aiAction, "targetPlugin") != 6
                    Return False
                EndIf

                If JMap.getStr(aiAction, "targetPlugin") == ""
                    Return False
                EndIf

            EndIf

        ElseIf apiScriptName == "ObjectReference"

            If JMap.valueType(aiAction, "targetPlugin") != 6
                Return False
            EndIf

            If JMap.getStr(aiAction, "targetPlugin") == ""
                Return False
            EndIf

        ElseIf apiScriptName == "Spell"

            If JMap.valueType(aiAction, "targetPlugin") != 6
                Return False
            EndIf

            If JMap.getStr(aiAction, "targetPlugin") == ""
                Return False
            EndIf

        Else

            Return False

        EndIf

    Else

        Return False

    EndIf

    Int enabled = JMap.getInt(aiAction, "enabled")

    If enabled != 0 && enabled != 1
        Return False
    EndIf

    Int arguments = JMap.getObj(aiAction, "arguments")

    If !ValidateArgumentArray(arguments)
        Return False
    EndIf

    Return True

EndFunction

;==============================================================================
; ARGUMENT ARRAY VALIDATION
;==============================================================================

Bool Function ValidateArgumentArray(Int aiArguments)

    If !aiArguments || !JValue.isArray(aiArguments)
        Return False
    EndIf

    Int argumentCount = JArray.count(aiArguments)

    If argumentCount > MaxAPIArguments
        Return False
    EndIf

    Int i = 0

    While i < argumentCount

        If JArray.valueType(aiArguments, i) != 5
            Return False
        EndIf

        Int argument = JArray.getObj(aiArguments, i)

        If !JValue.isMap(argument)
            Return False
        EndIf

        If JMap.valueType(argument, "type") != 6
            Return False
        EndIf

        String argumentType = JMap.getStr(argument, "type")

        If argumentType == "Int"

            If JMap.valueType(argument, "intValue") != 2
                Return False
            EndIf

        ElseIf argumentType == "Float"

            If JMap.valueType(argument, "floatValue") != 3
                Return False
            EndIf

        ElseIf argumentType == "Bool"

            If JMap.valueType(argument, "boolValue") != 2
                Return False
            EndIf

            Int boolValue = JMap.getInt(argument, "boolValue")

            If boolValue != 0 && boolValue != 1
                Return False
            EndIf

        ElseIf argumentType == "String"

            If JMap.valueType(argument, "stringValue") != 6
                Return False
            EndIf

        ElseIf argumentType == "Actor" || argumentType == "ObjectReference"

            If JMap.valueType(argument, "referenceMode") != 2
                Return False
            EndIf

            Int referenceMode = JMap.getInt(argument, "referenceMode")

            If referenceMode < 1 || referenceMode > 4
                Return False
            EndIf

            If referenceMode == 3

                If JMap.valueType(argument, "referenceForm") != 4
                    Return False
                EndIf

            EndIf

        ElseIf argumentType == "Spell"

            If JMap.valueType(argument, "spellValue") != 6 || \
               JMap.getStr(argument, "spellValue") == ""
                Return False
            EndIf

            If StringUtil.Find(JMap.getStr(argument, "spellValue"), "|") >= 0
                Return False
            EndIf

        ElseIf argumentType == "Form" || argumentType == "Perk" || argumentType == "Faction"

            If JMap.valueType(argument, "formValue") != 6 || \
               JMap.getStr(argument, "formValue") == ""
                Return False
            EndIf

            If StringUtil.Find(JMap.getStr(argument, "formValue"), "|") >= 0
                Return False
            EndIf

        Else

            Return False

        EndIf

        i += 1

    EndWhile

    Return True

EndFunction
;==============================================================================
; CONFIGURATION LOADING
;==============================================================================

Bool Function LoadConfiguration()
    Int queueMutationTicket = PSFAPIExecutionManager.BeginRuleActionMutation()
    Bool queueMutationResult = LoadConfigurationH9B2Core()
    if queueMutationTicket > 0
        PSFAPIExecutionManager.EndRuleActionMutation(queueMutationTicket)
    endif
    return queueMutationResult
EndFunction

Bool Function LoadConfigurationH9B2Core()

    _configurationReady = False

    If !_initialized
        Debug.Trace("[PSF][APIActionConfig] ERROR: Manager not initialized.")
        Return False
    EndIf

    String configPath = GetConfigurationPath()

    If !JContainers.fileExistsAtPath(configPath)
        Return CreateInitialConfigurationH9B2Core()
    EndIf

    Int loadedConfig = JValue.readFromFile(configPath)

    If loadedConfig <= 0
        Debug.Trace("[PSF][APIActionConfig] ERROR: Cannot read configuration.")
        _loadFailed = True
        Return False
    EndIf

    ; Retain before potentially lengthy validation.
    JValue.retain(loadedConfig, "PSFAPIActionConfigurationManager")

    If !ValidateConfiguration(loadedConfig)
        JValue.release(loadedConfig)
        Debug.Trace("[PSF][APIActionConfig] ERROR: Invalid configuration.")
        _loadFailed = True
        Return False
    EndIf

    Int loadedInformation = JMap.getObj(loadedConfig, "information")
    Int loadedActions = JMap.getObj(loadedConfig, "actions")

    If !JValue.isMap(loadedInformation) || !JValue.isArray(loadedActions)
        JValue.release(loadedConfig)
        _loadFailed = True
        Debug.Trace("[ACTION CONFIG FIX] Invalid configuration objects.")
        Return False
    EndIf

    ; Release the previous root only after the new root is retained.
    If _configuration > 0
        JValue.release(_configuration)
    EndIf

    _configuration = loadedConfig
    _information = loadedInformation
    _actions = loadedActions

    _loadFailed = False
    _configurationReady = True

    Debug.Trace("[PSF][APIActionConfig] Configuration loaded.")
    Debug.Trace("[ACTION CONFIG FIX] Root=" + _configuration + " Array=" + _actions + " Count=" + JArray.count(_actions))

    Return True

EndFunction
;==============================================================================
; FIRST-TIME CONFIGURATION CREATION
;==============================================================================

Bool Function CreateInitialConfiguration()
    Int queueMutationTicket = PSFAPIExecutionManager.BeginRuleActionMutation()
    Bool queueMutationResult = CreateInitialConfigurationH9B2Core()
    if queueMutationTicket > 0
        PSFAPIExecutionManager.EndRuleActionMutation(queueMutationTicket)
    endif
    return queueMutationResult
EndFunction

Bool Function CreateInitialConfigurationH9B2Core()

    String configPath = GetConfigurationPath()

    If JContainers.fileExistsAtPath(configPath)
        Debug.Trace("[ACTION CONFIG INIT] Existing file preserved.")
        Return False
    EndIf

    _configurationReady = False

    If !_initialized || !ValidateConfiguration(_configuration)
        _loadFailed = True
        Debug.Trace("[ACTION CONFIG INIT] FAILED: Invalid configuration.")
        Return False
    EndIf

    If JMap.getObj(_configuration, "information") != _information || JMap.getObj(_configuration, "actions") != _actions
        _loadFailed = True
        Debug.Trace("[ACTION CONFIG INIT] FAILED: Invalid references.")
        Return False
    EndIf

    If GetActionCount() != 0 || GetNextActionID() != FirstAPIActionID
        _loadFailed = True
        Debug.Trace("[ACTION CONFIG INIT] FAILED: Existing action data; restore missing JSON.")
        Return False
    EndIf

    _loadFailed = False
    _configurationReady = True

    If !SaveConfiguration()
        _configurationReady = False
        _loadFailed = True
        Debug.Trace("[ACTION CONFIG INIT] FAILED: Cannot write or verify JSON.")
        Return False
    EndIf

    Debug.Trace("[ACTION CONFIG INIT] Created and verified empty action database.")

    Return True

EndFunction
;==============================================================================
; CONFIGURATION SAVING
;==============================================================================

Bool Function SaveConfiguration(Bool abValidateEntries = True)

    If !IsConfigurationReady()
        Debug.Trace("[PSF][APIActionConfig] ERROR: Configuration not ready for saving.")
        Return False
    EndIf

    If !ValidateConfiguration(_configuration, abValidateEntries)
        Debug.Trace("[PSF][APIActionConfig] ERROR: Cannot save invalid configuration.")
        Return False
    EndIf

    String configPath = GetConfigurationPath()
    Int expectedNextID = JMap.getInt(_configuration, "nextActionID")
    Int expectedCount = JArray.count(_actions)

    JValue.writeToFile(_configuration, configPath)

    Int verifiedConfig = JValue.readFromFile(configPath)

    If !verifiedConfig
        Debug.Trace("[PSF][APIActionConfig] ERROR: Cannot verify saved configuration.")
        Return False
    EndIf

    If !ValidateConfiguration(verifiedConfig, abValidateEntries)
        Debug.Trace("[PSF][APIActionConfig] ERROR: Saved configuration failed validation.")
        Return False
    EndIf

    If JMap.getInt(verifiedConfig, "nextActionID") != expectedNextID
        Debug.Trace("[PSF][APIActionConfig] ERROR: Saved action ID counter mismatch.")
        Return False
    EndIf

    Int verifiedActions = JMap.getObj(verifiedConfig, "actions")

    If JArray.count(verifiedActions) != expectedCount
        Debug.Trace("[PSF][APIActionConfig] ERROR: Saved action count mismatch.")
        Return False
    EndIf

    Debug.Trace("[PSF][APIActionConfig] Configuration saved and verified.")
    Return True

EndFunction

;==============================================================================
; ACTION RETRIEVAL
;==============================================================================

Int Function FindActionIndexByID(Int aiActionID)

    If !IsConfigurationReady()
        Return -1
    EndIf

    If aiActionID < FirstAPIActionID
        Return -1
    EndIf

    Int i = 0
    Int actionCount = JArray.count(_actions)

    While i < actionCount

        Int actionEntry = JArray.getObj(_actions, i)

        If JMap.getInt(actionEntry, "id", -1) == aiActionID
            Return i
        EndIf

        i += 1

    EndWhile

    Return -1

EndFunction

Int Function GetActionByIndex(Int aiIndex)

    If !IsConfigurationReady()
        Return 0
    EndIf

    If aiIndex < 0 || aiIndex >= JArray.count(_actions)
        Return 0
    EndIf

    Int actionEntry = JArray.getObj(_actions, aiIndex)

    If actionEntry <= 0
        Return 0
    EndIf

    Return JValue.deepCopy(actionEntry)

EndFunction

Int Function GetActionByID(Int aiActionID)

    Int actionIndex = FindActionIndexByID(aiActionID)

    Debug.Trace("[ACTION LOOKUP] ID=" + aiActionID + " Ready=" + IsConfigurationReady() + " Initialized=" + _initialized + " LoadFailed=" + _loadFailed + " Root=" + _configuration + " Array=" + _actions + " Count=" + JArray.count(_actions) + " Index=" + actionIndex)

    If actionIndex < 0
        Return 0
    EndIf

    Int entry = GetActionByIndex(actionIndex)

    Debug.Trace("[ACTION LOOKUP] ID=" + aiActionID + " Result=" + entry)

    Return entry

EndFunction

;==============================================================================
; ADD API ACTION
;==============================================================================

Int Function AddAction(Int aiAction)
    Int queueMutationTicket = PSFAPIExecutionManager.BeginRuleActionMutation()
    Int queueMutationResult = AddActionH9B2Core(aiAction)
    if queueMutationTicket > 0
        PSFAPIExecutionManager.EndRuleActionMutation(queueMutationTicket)
    endif
    return queueMutationResult
EndFunction

Int Function AddActionH9B2Core(Int aiAction)

    If !IsConfigurationReady()
        Debug.Trace("[PSF][APIActionConfig] ERROR: Configuration not ready.")
        Return -1
    EndIf

    If !aiAction || !JValue.isMap(aiAction)
        Return -1
    EndIf

    Int actionCount = JArray.count(_actions)

    If actionCount >= MaxAPIEntries
        Debug.Trace("[PSF][APIActionConfig] ERROR: Maximum action count reached.")
        Return -1
    EndIf

    Int newActionID = GetNextActionID()

    If newActionID < FirstAPIActionID || newActionID >= 2147483647
        Return -1
    EndIf

    If FindActionIndexByID(newActionID) >= 0
        Return -1
    EndIf

    Int newEntry = JValue.deepCopy(aiAction)

    If newEntry <= 0
        Return -1
    EndIf

    JMap.setInt(newEntry, "id", newActionID)

    If !ValidateActionEntry(newEntry, newActionID + 1)
        Debug.Trace("[PSF][APIActionConfig] ERROR: Invalid new action.")
        Return -1
    EndIf

    JArray.addObj(_actions, newEntry)
    JMap.setInt(_configuration, "nextActionID", newActionID + 1)

    If !SaveConfiguration(False)

        JArray.eraseIndex(_actions, actionCount)
        JMap.setInt(_configuration, "nextActionID", newActionID)

        Debug.Trace("[PSF][APIActionConfig] ERROR: Add action rolled back in memory.")

        Return -1

    EndIf

    Debug.Trace("[PSF][APIActionConfig] Action added. ID = " + newActionID)

    Return newActionID

EndFunction

;==============================================================================
; UPDATE API ACTION
;==============================================================================

Bool Function UpdateAction(Int aiActionID, Int aiAction)
    Int queueMutationTicket = PSFAPIExecutionManager.BeginRuleActionMutation()
    Bool queueMutationResult = UpdateActionH9B2Core(aiActionID, aiAction)
    if queueMutationTicket > 0
        PSFAPIExecutionManager.EndRuleActionMutation(queueMutationTicket)
    endif
    return queueMutationResult
EndFunction

Bool Function UpdateActionH9B2Core(Int aiActionID, Int aiAction)

    If !IsConfigurationReady()
        Return False
    EndIf

    If !aiAction || !JValue.isMap(aiAction)
        Return False
    EndIf

    Int actionIndex = FindActionIndexByID(aiActionID)

    If actionIndex < 0
        Debug.Trace("[PSF][APIActionConfig] ERROR: Action not found.")
        Return False
    EndIf

    Int updatedEntry = JValue.deepCopy(aiAction)

    If updatedEntry <= 0
        Return False
    EndIf

    JMap.setInt(updatedEntry, "id", aiActionID)

    If !ValidateActionEntry(updatedEntry, GetNextActionID())
        Debug.Trace("[PSF][APIActionConfig] ERROR: Invalid updated action.")
        Return False
    EndIf

    Int previousEntry = JArray.getObj(_actions, actionIndex)

    If previousEntry <= 0
        Return False
    EndIf

    JValue.retain(previousEntry)

    JArray.setObj(_actions, actionIndex, updatedEntry)

    If !SaveConfiguration(False)

        JArray.setObj(_actions, actionIndex, previousEntry)

        JValue.release(previousEntry)

        Debug.Trace("[PSF][APIActionConfig] ERROR: Update rolled back in memory.")

        Return False

    EndIf

    JValue.release(previousEntry)

    Debug.Trace("[PSF][APIActionConfig] Action updated. ID = " + aiActionID)

    Return True

EndFunction

;==============================================================================
; DELETE API ACTION
;==============================================================================

Bool Function DeleteAction(Int aiActionID)
    Int queueMutationTicket = PSFAPIExecutionManager.BeginRuleActionMutation()
    Bool queueMutationResult = DeleteActionH9B2Core(aiActionID)
    if queueMutationTicket > 0
        PSFAPIExecutionManager.EndRuleActionMutation(queueMutationTicket)
    endif
    return queueMutationResult
EndFunction

Bool Function DeleteActionH9B2Core(Int aiActionID)

    If !IsConfigurationReady()
        Return False
    EndIf

    Int actionIndex = FindActionIndexByID(aiActionID)

    If actionIndex < 0
        Debug.Trace("[PSF][APIActionConfig] ERROR: Action not found.")
        Return False
    EndIf

    Int previousEntry = JArray.getObj(_actions, actionIndex)

    If previousEntry <= 0
        Return False
    EndIf

    JValue.retain(previousEntry)

    JArray.eraseIndex(_actions, actionIndex)

    If !SaveConfiguration(False)

        JArray.addObj(_actions, previousEntry, actionIndex)

        JValue.release(previousEntry)

        Debug.Trace("[PSF][APIActionConfig] ERROR: Delete rolled back in memory.")

        Return False

    EndIf

    JValue.release(previousEntry)

    Debug.Trace("[PSF][APIActionConfig] Action deleted. ID = " + aiActionID)

    Return True

EndFunction
