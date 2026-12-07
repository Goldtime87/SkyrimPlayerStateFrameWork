Scriptname PSFRuleImporter extends Quest

PSFServiceHub Property ServiceHub Auto

Int RULE_TYPE_BOOLEAN = 0
Int RULE_TYPE_NUMERIC = 1

Int SOURCE_ADAPTER = 0
Int SOURCE_API = 1

String[] _ruleNames
Int[] _ruleTypes
Int[] _ruleSourceTypes

String[] _ruleNamespaces
String[] _ruleApiScripts
String[] _ruleApiFunctions

Bool[] _ruleRequiredValues
Int[] _ruleOperators
Float[] _ruleThresholds

Int[] _ruleActionIDs
Int[] _ruleExecutionModes
Float[] _ruleExecutionIntervals

Bool[] _ruleEnabled
String[] _ruleMessages

Int _ruleCount = 0
Bool _catalogueInitialized = False


;==============================================================================
; INITIALIZATION
;==============================================================================

Event OnInit()

    Debug.Trace("[PSFRuleImporter] OnInit().")

    InitializeRuleCatalogue()

EndEvent


Function InitializeRuleCatalogue()

    If _catalogueInitialized
        return
    EndIf

    Debug.Trace("[PSFRuleImporter] InitializeRuleCatalogue().")

    _ruleNames = new String[64]
    _ruleTypes = new Int[64]
    _ruleSourceTypes = new Int[64]

    _ruleNamespaces = new String[64]
    _ruleApiScripts = new String[64]
    _ruleApiFunctions = new String[64]

    _ruleRequiredValues = new Bool[64]
    _ruleOperators = new Int[64]
    _ruleThresholds = new Float[64]

    _ruleActionIDs = new Int[64]
    _ruleExecutionModes = new Int[64]
    _ruleExecutionIntervals = new Float[64]

    _ruleEnabled = new Bool[64]
    _ruleMessages = new String[64]

    _ruleCount = 0
    ;----------------------------------------------------------------------
    ; TEMPORARY TEST DEFINITION
    ;----------------------------------------------------------------------

    AddBooleanAdapterDefinition("Player Running Test", "test.player.running", True, 1000, 0, 0.0, True, "External importer test")

    _catalogueInitialized = True

    Debug.Trace("[PSFRuleImporter] Rule catalogue initialized.")
    Debug.Trace("[PSFRuleImporter] Available rule definitions = " + _ruleCount)

EndFunction


;==============================================================================
; BOOLEAN ADAPTER DEFINITION
;==============================================================================

Function AddBooleanAdapterDefinition(String defName, String defNamespace, Bool defRequired, Int defActionID, Int defExecutionMode, Float defExecutionInterval, Bool defEnabled, String defMessage)

    If _ruleCount >= 64

        Debug.Trace("[PSFRuleImporter] ERROR: Rule catalogue is full.")

        return

    EndIf


    Int index = _ruleCount


    _ruleNames[index] = defName

    _ruleTypes[index] = RULE_TYPE_BOOLEAN

    _ruleSourceTypes[index] = SOURCE_ADAPTER


    _ruleNamespaces[index] = defNamespace

    _ruleApiScripts[index] = ""

    _ruleApiFunctions[index] = ""


    _ruleRequiredValues[index] = defRequired

    _ruleOperators[index] = 0

    _ruleThresholds[index] = 0.0


    _ruleActionIDs[index] = defActionID

    _ruleExecutionModes[index] = defExecutionMode

    _ruleExecutionIntervals[index] = defExecutionInterval


    _ruleEnabled[index] = defEnabled

    _ruleMessages[index] = defMessage


    _ruleCount += 1


    Debug.Trace("[PSFRuleImporter] Added Boolean Adapter Definition: " + defName)

EndFunction


;==============================================================================
; BOOLEAN API DEFINITION
;==============================================================================

Function AddBooleanAPIDefinition(String defName, String apiScript, String apiFunction, Bool defRequired, Int defActionID, Int defExecutionMode, Float defExecutionInterval, Bool defEnabled, String defMessage)

    If _ruleCount >= 64

        Debug.Trace("[PSFRuleImporter] ERROR: Rule catalogue is full.")

        return

    EndIf


    Int index = _ruleCount


    _ruleNames[index] = defName

    _ruleTypes[index] = RULE_TYPE_BOOLEAN

    _ruleSourceTypes[index] = SOURCE_API


    _ruleNamespaces[index] = ""

    _ruleApiScripts[index] = apiScript

    _ruleApiFunctions[index] = apiFunction


    _ruleRequiredValues[index] = defRequired

    _ruleOperators[index] = 0

    _ruleThresholds[index] = 0.0


    _ruleActionIDs[index] = defActionID

    _ruleExecutionModes[index] = defExecutionMode

    _ruleExecutionIntervals[index] = defExecutionInterval


    _ruleEnabled[index] = defEnabled

    _ruleMessages[index] = defMessage


    _ruleCount += 1


    Debug.Trace("[PSFRuleImporter] Added Boolean API Definition: " + defName)

EndFunction


;==============================================================================
; NUMERIC ADAPTER DEFINITION
;==============================================================================

Function AddNumericAdapterDefinition(String defName, String defNamespace, Int defOperator, Float defThreshold, Int defActionID, Int defExecutionMode, Float defExecutionInterval, Bool defEnabled, String defMessage)

    If _ruleCount >= 64

        Debug.Trace("[PSFRuleImporter] ERROR: Rule catalogue is full.")

        return

    EndIf


    Int index = _ruleCount


    _ruleNames[index] = defName

    _ruleTypes[index] = RULE_TYPE_NUMERIC

    _ruleSourceTypes[index] = SOURCE_ADAPTER


    _ruleNamespaces[index] = defNamespace

    _ruleApiScripts[index] = ""

    _ruleApiFunctions[index] = ""


    _ruleRequiredValues[index] = False

    _ruleOperators[index] = defOperator

    _ruleThresholds[index] = defThreshold


    _ruleActionIDs[index] = defActionID

    _ruleExecutionModes[index] = defExecutionMode

    _ruleExecutionIntervals[index] = defExecutionInterval


    _ruleEnabled[index] = defEnabled

    _ruleMessages[index] = defMessage


    _ruleCount += 1


    Debug.Trace("[PSFRuleImporter] Added Numeric Adapter Definition: " + defName)

EndFunction


;==============================================================================
; NUMERIC API DEFINITION
;==============================================================================

Function AddNumericAPIDefinition(String defName, String apiScript, String apiFunction, Int defOperator, Float defThreshold, Int defActionID, Int defExecutionMode, Float defExecutionInterval, Bool defEnabled, String defMessage)

    If _ruleCount >= 64

        Debug.Trace("[PSFRuleImporter] ERROR: Rule catalogue is full.")

        return

    EndIf


    Int index = _ruleCount


    _ruleNames[index] = defName

    _ruleTypes[index] = RULE_TYPE_NUMERIC

    _ruleSourceTypes[index] = SOURCE_API


    _ruleNamespaces[index] = ""

    _ruleApiScripts[index] = apiScript

    _ruleApiFunctions[index] = apiFunction


    _ruleRequiredValues[index] = False

    _ruleOperators[index] = defOperator

    _ruleThresholds[index] = defThreshold


    _ruleActionIDs[index] = defActionID

    _ruleExecutionModes[index] = defExecutionMode

    _ruleExecutionIntervals[index] = defExecutionInterval


    _ruleEnabled[index] = defEnabled

    _ruleMessages[index] = defMessage


    _ruleCount += 1


    Debug.Trace("[PSFRuleImporter] Added Numeric API Definition: " + defName)

EndFunction


;==============================================================================
; CATALOGUE ACCESS
;==============================================================================

Int Function GetAvailableRuleCount()

    InitializeRuleCatalogue()

    return _ruleCount

EndFunction


String Function GetAvailableRuleName(Int index)

    InitializeRuleCatalogue()

    If index < 0
        return ""
    EndIf

    If index >= _ruleCount
        return ""
    EndIf

    return _ruleNames[index]

EndFunction


Int Function GetAvailableRuleType(Int index)

    InitializeRuleCatalogue()

    If index < 0
        return -1
    EndIf

    If index >= _ruleCount
        return -1
    EndIf

    return _ruleTypes[index]

EndFunction


Int Function GetAvailableRuleSourceType(Int index)

    InitializeRuleCatalogue()

    If index < 0
        return -1
    EndIf

    If index >= _ruleCount
        return -1
    EndIf

    return _ruleSourceTypes[index]

EndFunction


String Function GetAvailableRuleDescription(Int index)

    InitializeRuleCatalogue()

    If index < 0
        return ""
    EndIf

    If index >= _ruleCount
        return ""
    EndIf


    String description = ""


    If _ruleTypes[index] == RULE_TYPE_BOOLEAN

        If _ruleSourceTypes[index] == SOURCE_ADAPTER

            description = "Boolean Adapter: " + _ruleNamespaces[index]

        ElseIf _ruleSourceTypes[index] == SOURCE_API

            description = "Boolean API: " + _ruleApiScripts[index] + "." + _ruleApiFunctions[index]

        EndIf


    ElseIf _ruleTypes[index] == RULE_TYPE_NUMERIC

        If _ruleSourceTypes[index] == SOURCE_ADAPTER

            description = "Numeric Adapter: " + _ruleNamespaces[index]

        ElseIf _ruleSourceTypes[index] == SOURCE_API

            description = "Numeric API: " + _ruleApiScripts[index] + "." + _ruleApiFunctions[index]

        EndIf

    EndIf


    return description

EndFunction


;==============================================================================
; IMPORT SELECTED RULE
;==============================================================================

Int Function ImportRule(Int index)
    Int queueMutationTicket = PSFAPIExecutionManager.BeginRuleActionMutation()
    Int queueMutationResult = ImportRuleH9B2Core(index)
    if queueMutationTicket > 0
        PSFAPIExecutionManager.EndRuleActionMutation(queueMutationTicket)
    endif
    return queueMutationResult
EndFunction

Int Function ImportRuleH9B2Core(Int index)

    InitializeRuleCatalogue()


    If index < 0

        Debug.Trace("[PSFRuleImporter] ERROR: Invalid rule index: " + index)

        return -1

    EndIf


    If index >= _ruleCount

        Debug.Trace("[PSFRuleImporter] ERROR: Rule index outside catalogue: " + index)

        return -1

    EndIf


    If ServiceHub == None

        Debug.Trace("[PSFRuleImporter] ERROR: ServiceHub is not assigned.")

        return -1

    EndIf


    PSFMCMData data = ServiceHub.GetMCMData()


    If data == None

        Debug.Trace("[PSFRuleImporter] ERROR: PSFMCMData unavailable.")

        return -1

    EndIf


    String defName = _ruleNames[index]

    Int ruleType = _ruleTypes[index]

    Int sourceType = _ruleSourceTypes[index]

    Int runtimeRuleID = -1


    Debug.Trace("[PSFRuleImporter] Importing definition: " + defName)

    Debug.Trace("[PSFRuleImporter] Definition index = " + index)


    ;----------------------------------------------------------------------
    ; BOOLEAN
    ;----------------------------------------------------------------------

    If ruleType == RULE_TYPE_BOOLEAN


        If sourceType == SOURCE_ADAPTER

            Debug.Trace("[PSFRuleImporter] Source = Boolean Adapter.")


            runtimeRuleID = data.ImportBooleanAdapterRule( \
                _ruleNamespaces[index], \
                _ruleRequiredValues[index], \
                _ruleActionIDs[index], \
                _ruleExecutionModes[index], \
                _ruleExecutionIntervals[index], \
                _ruleEnabled[index], \
                _ruleMessages[index] \
            )


        ElseIf sourceType == SOURCE_API

            Debug.Trace("[PSFRuleImporter] Source = Boolean API.")


            runtimeRuleID = data.ImportBooleanAPIRule( \
                _ruleApiScripts[index], \
                _ruleApiFunctions[index], \
                _ruleRequiredValues[index], \
                _ruleActionIDs[index], \
                _ruleExecutionModes[index], \
                _ruleExecutionIntervals[index], \
                _ruleEnabled[index], \
                _ruleMessages[index] \
            )


        Else

            Debug.Trace("[PSFRuleImporter] ERROR: Unknown Boolean source type = " + sourceType)

            return -1

        EndIf


    ;----------------------------------------------------------------------
    ; NUMERIC
    ;----------------------------------------------------------------------

    ElseIf ruleType == RULE_TYPE_NUMERIC


        If sourceType == SOURCE_ADAPTER

            Debug.Trace("[PSFRuleImporter] Source = Numeric Adapter.")


            runtimeRuleID = data.ImportNumericAdapterRule( \
                _ruleNamespaces[index], \
                _ruleOperators[index], \
                _ruleThresholds[index], \
                _ruleActionIDs[index], \
                _ruleExecutionModes[index], \
                _ruleExecutionIntervals[index], \
                _ruleEnabled[index], \
                _ruleMessages[index] \
            )


        ElseIf sourceType == SOURCE_API

            Debug.Trace("[PSFRuleImporter] Source = Numeric API.")


            runtimeRuleID = data.ImportNumericAPIRule( \
                _ruleApiScripts[index], \
                _ruleApiFunctions[index], \
                _ruleOperators[index], \
                _ruleThresholds[index], \
                _ruleActionIDs[index], \
                _ruleExecutionModes[index], \
                _ruleExecutionIntervals[index], \
                _ruleEnabled[index], \
                _ruleMessages[index] \
            )


        Else

            Debug.Trace("[PSFRuleImporter] ERROR: Unknown Numeric source type = " + sourceType)

            return -1

        EndIf


    Else

        Debug.Trace("[PSFRuleImporter] ERROR: Unknown rule type = " + ruleType)

        return -1

    EndIf


    ;----------------------------------------------------------------------
    ; RESULT
    ;----------------------------------------------------------------------

    If runtimeRuleID < 0

        Debug.Trace("[PSFRuleImporter] ERROR: Import failed for definition: " + defName)

        return -1

    EndIf


    Debug.Trace("[PSFRuleImporter] Rule imported successfully.")

    Debug.Trace("[PSFRuleImporter] Definition = " + defName)

    Debug.Trace("[PSFRuleImporter] Runtime Rule ID = " + runtimeRuleID)

    Debug.Trace("[PSFRuleImporter] IMPORT SUCCESSFUL.")


    return runtimeRuleID

EndFunction


;==============================================================================
; DEBUG
;==============================================================================

Function DumpRuleCatalogue()

    InitializeRuleCatalogue()


    Debug.Trace("[PSFRuleImporter] ===== RULE CATALOGUE =====")

    Debug.Trace("[PSFRuleImporter] Rule count = " + _ruleCount)


    Int index = 0


    While index < _ruleCount

        Debug.Trace("[PSFRuleImporter] Rule[" + index + "] = " + _ruleNames[index])

        Debug.Trace("[PSFRuleImporter]   Type = " + _ruleTypes[index])

        Debug.Trace("[PSFRuleImporter]   Source = " + _ruleSourceTypes[index])

        Debug.Trace("[PSFRuleImporter]   Namespace = " + _ruleNamespaces[index])

        Debug.Trace("[PSFRuleImporter]   API Script = " + _ruleApiScripts[index])

        Debug.Trace("[PSFRuleImporter]   API Function = " + _ruleApiFunctions[index])

        Debug.Trace("[PSFRuleImporter]   Action ID = " + _ruleActionIDs[index])

        Debug.Trace("[PSFRuleImporter]   Execution Mode = " + _ruleExecutionModes[index])

        Debug.Trace("[PSFRuleImporter]   Execution Interval = " + _ruleExecutionIntervals[index])

        Debug.Trace("[PSFRuleImporter]   Enabled = " + _ruleEnabled[index])


        index += 1

    EndWhile


    Debug.Trace("[PSFRuleImporter] ===== END RULE CATALOGUE =====")

EndFunction