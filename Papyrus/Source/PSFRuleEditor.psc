Scriptname PSFRuleEditor extends Quest

;==============================================================================
; Player State Framework (PSF)
;------------------------------------------------------------------------------
; PSFRuleEditor
;
; Editing and validation layer between PSFMCM and PSFMCMData.
;
; Responsibilities:
;   - Create Boolean rules
;   - Create Numeric rules
;   - Create Boolean API source rules
;   - Create Numeric API source rules
;   - Create fully configured rules
;   - Modify Boolean rules
;   - Modify Numeric rules
;   - Enable / disable rules
;   - Modify notification messages
;   - Modify rule execution mode
;   - Modify rule execution interval
;   - Validate rule changes
;   - Expose PSF API catalogue to rule editors
;
; Does NOT:
;   - detect states
;   - evaluate conditions
;   - execute actions
;   - modify the API catalogue
;
; The API catalogue is read-only.
;
; IMPORTANT:
;
; PSFRuleEditor does NOT initialize PSFMCMData.
; PSFMCMData is initialized by the framework / MCM startup.
;
;==============================================================================

;==============================================================================
; REFERENCES
;==============================================================================

PSFServiceHub _serviceHub
PSFMCMData _mcmData
PSFAPIManager _apiManager

;==============================================================================
; STATE
;==============================================================================

Bool _initialized = False

;==============================================================================
; INITIALIZATION
;==============================================================================

Function Initialize(PSFServiceHub akServiceHub)


if _initialized
    Debug.Trace("[PSF] Rule Editor already initialized.")
    return
endif

if akServiceHub == None
    Debug.Trace("[PSF] ERROR: Rule Editor received invalid Service Hub.")
    return
endif

_serviceHub = akServiceHub
_mcmData = _serviceHub.GetMCMData()

if _mcmData == None
    Debug.Trace("[PSF] ERROR: Rule Editor MCM Data unavailable.")
    return
endif

;----------------------------------------------------------------------
; IMPORTANT:
;
; Do NOT call:
;
;     _mcmData.Initialize()
;
; MCM Data owns its own initialization.
; Calling Initialize() here could reset stored instructions.
;----------------------------------------------------------------------

if !_mcmData.IsInitialized()

    Debug.Trace("[PSF] ERROR: Rule Editor MCM Data is not initialized.")
    return

endif


;----------------------------------------------------------------------
; API Manager
;----------------------------------------------------------------------

_apiManager = _serviceHub.APIManager

if _apiManager == None

    Debug.Trace("[PSF] WARNING: API Manager unavailable.")

else

    if _apiManager.Initialize()
        Debug.Trace("[PSF] Rule Editor API Manager ready.")
    else
        Debug.Trace("[PSF] WARNING: Rule Editor API Manager failed to initialize.")
    endif

endif


_initialized = True

Debug.Trace("[PSF] Rule Editor initialized.")


EndFunction

;==============================================================================
; STATUS
;==============================================================================

Bool Function IsInitialized()


return _initialized


EndFunction

;==============================================================================
; API MANAGER STATUS
;==============================================================================

Bool Function IsAPIReady()


if !_initialized
    return False
endif

if _apiManager == None
    return False
endif

return _apiManager.IsReady()


EndFunction

PSFAPIManager Function GetAPIManager()


if !_initialized
    return None
endif

return _apiManager


EndFunction

;==============================================================================
; API SCRIPT ACCESS
;==============================================================================

Int Function GetAPIScriptCount()


if !IsAPIReady()
    return 0
endif

return _apiManager.GetScriptCount()


EndFunction

Int Function GetAPIScriptByIndex(Int aiIndex)


if !IsAPIReady()
    return 0
endif

return _apiManager.GetScriptByIndex(aiIndex)


EndFunction

String Function GetAPIScriptName(Int aiIndex)


Int scriptObject = GetAPIScriptByIndex(aiIndex)

if scriptObject <= 0
    return ""
endif

return _apiManager.GetScriptName(scriptObject)


EndFunction

Int Function FindAPIScript(String asScriptName)


if !IsAPIReady()
    return 0
endif

return _apiManager.FindScript(asScriptName)


EndFunction

Int Function FindAPIScriptIndex(String asScriptName)


if !IsAPIReady()
    return -1
endif

return _apiManager.FindScriptIndex(asScriptName)


EndFunction

;==============================================================================
; API FUNCTION ACCESS
;==============================================================================

Int Function GetAPIFunctionCount(Int aiScriptObject)


if !IsAPIReady()
    return 0
endif

return _apiManager.GetFunctionCount(aiScriptObject)


EndFunction

Int Function GetAPIFunctionByIndex(Int aiScriptObject, Int aiIndex)


if !IsAPIReady()
    return 0
endif

return _apiManager.GetFunctionByIndex(aiScriptObject, aiIndex)


EndFunction

Int Function FindAPIFunction(Int aiScriptObject, String asFunctionName)


if !IsAPIReady()
    return 0
endif

return _apiManager.FindFunction(aiScriptObject, asFunctionName)


EndFunction
String Function GetAPIFunctionName(Int aiFunctionObject)


if !IsAPIReady()
    return ""
endif

return _apiManager.GetFunctionName(aiFunctionObject)


EndFunction

String Function GetAPIFunctionReturnType(Int aiFunctionObject)


if !IsAPIReady()
    return ""
endif

return _apiManager.GetFunctionReturnType(aiFunctionObject)


EndFunction

String Function GetAPIFunctionDeclaration(Int aiFunctionObject)


if !IsAPIReady()
    return ""
endif

return _apiManager.GetFunctionDeclaration(aiFunctionObject)


EndFunction

String Function GetAPIFunctionSourceFile(Int aiFunctionObject)


if !IsAPIReady()
    return ""
endif

return _apiManager.GetFunctionSourceFile(aiFunctionObject)


EndFunction

Int Function GetAPIFunctionLine(Int aiFunctionObject)


if !IsAPIReady()
    return 0
endif

return _apiManager.GetFunctionLine(aiFunctionObject)


EndFunction

Bool Function IsAPIFunctionNative(Int aiFunctionObject)


if !IsAPIReady()
    return False
endif

return _apiManager.IsFunctionNative(aiFunctionObject)


EndFunction

Bool Function IsAPIFunctionGlobal(Int aiFunctionObject)


if !IsAPIReady()
    return False
endif

return _apiManager.IsFunctionGlobal(aiFunctionObject)


EndFunction

;==============================================================================
; API PARAMETER ACCESS
;==============================================================================

Int Function GetAPIParameterCount(Int aiFunctionObject)


if !IsAPIReady()
    return 0
endif

return _apiManager.GetParameterCount(aiFunctionObject)


EndFunction

Int Function GetAPIParameterByIndex(Int aiFunctionObject, Int aiIndex)


if !IsAPIReady()
    return 0
endif

return _apiManager.GetParameterByIndex(aiFunctionObject, aiIndex)


EndFunction

String Function GetAPIParameterType(Int aiParameterObject)


if !IsAPIReady()
    return ""
endif

return _apiManager.GetParameterType(aiParameterObject)


EndFunction

String Function GetAPIParameterName(Int aiParameterObject)


if !IsAPIReady()
    return ""
endif

return _apiManager.GetParameterName(aiParameterObject)


EndFunction

String Function GetAPIParameterDefault(Int aiParameterObject)


if !IsAPIReady()
    return ""
endif

return _apiManager.GetParameterDefault(aiParameterObject)


EndFunction

;==============================================================================
; API CONVENIENCE ACCESS
;==============================================================================

String Function GetAPIFunctionNameByIndex(Int aiScriptObject, Int aiIndex)


Int functionObject = GetAPIFunctionByIndex(aiScriptObject, aiIndex)

if functionObject <= 0
    return ""
endif

return GetAPIFunctionName(functionObject)


EndFunction

String Function GetAPIFunctionDeclarationByIndex(Int aiScriptObject, Int aiIndex)


Int functionObject = GetAPIFunctionByIndex(aiScriptObject, aiIndex)

if functionObject <= 0
    return ""
endif

return GetAPIFunctionDeclaration(functionObject)


EndFunction

;==============================================================================
; VALIDATION
;==============================================================================

Bool Function ValidateNamespace(String asNamespace)


if !_initialized
    Debug.Trace("[PSF] ERROR: Rule Editor not initialized.")
    return False
endif

if asNamespace == ""
    Debug.Trace("[PSF] ERROR: Rule Editor received empty namespace.")
    return False
endif

return True


EndFunction

Bool Function ValidateActionID(Int aiActionID)


if aiActionID < 0
    Debug.Trace("[PSF] ERROR: Invalid Action ID.")
    return False
endif

return True


EndFunction

Bool Function ValidateOperator(Int aiOperator)


if aiOperator < 0
    return False
endif

if aiOperator > 8
    return False
endif

return True


EndFunction

;==============================================================================
; EXECUTION MODE VALIDATION
;==============================================================================

Bool Function ValidateExecutionMode(Int aiMode)


if aiMode < 0
    return False
endif

if aiMode > 1
    return False
endif

return True


EndFunction

Bool Function ValidateExecutionInterval(Float afInterval)


if afInterval < 0.0
    return False
endif

return True


EndFunction

;==============================================================================
; COMPLETE RULE CONFIGURATION
;==============================================================================

;------------------------------------------------------------------------------
; CONFIGURE BOOLEAN RULE
;
; Applies the parts of a Boolean rule that are not supplied during creation.
;
; The rule itself must already exist.
;
; Returns:
;     True  = success
;     False = failure
;------------------------------------------------------------------------------

Bool Function ConfigureBooleanRule(Int aiRuleID, Int aiExecutionMode, Float afExecutionInterval, String asMessage, Bool abEnabled)


if !_initialized
    return False
endif

if !ValidateExecutionMode(aiExecutionMode)
    Debug.Trace("[PSF] ERROR: Invalid Boolean execution mode.")
    return False
endif

if !ValidateExecutionInterval(afExecutionInterval)
    Debug.Trace("[PSF] ERROR: Invalid Boolean execution interval.")
    return False
endif


Int index = _mcmData.FindBooleanRuleIndexByID(aiRuleID)

if index < 0

    Debug.Trace("[PSF] ERROR: Boolean Rule ID not found.")
    Debug.Trace("[PSF] Rule ID = " + aiRuleID)

    return False

endif


;----------------------------------------------------------------------
; Execution mode
;----------------------------------------------------------------------

if !SetBooleanExecutionMode(index, aiExecutionMode)

    return False

endif


;----------------------------------------------------------------------
; Recurring interval
;
; MCMData deliberately rejects interval <= 0.
;
; ONCE rules do not require an interval.
;----------------------------------------------------------------------

if aiExecutionMode == _mcmData.EXECUTION_RECURRING

    if afExecutionInterval <= 0.0

        Debug.Trace("[PSF] ERROR: Recurring Boolean rule requires interval > 0.")
        return False

    endif

    if !SetBooleanExecutionInterval(index, afExecutionInterval)

        return False

    endif

endif


;----------------------------------------------------------------------
; Message
;----------------------------------------------------------------------

if !SetBooleanMessage(index, asMessage)

    return False

endif


;----------------------------------------------------------------------
; Enabled
;----------------------------------------------------------------------

if !SetBooleanEnabled(index, abEnabled)

    return False

endif


Debug.Trace("[PSF] Rule Editor configured Boolean rule.")
Debug.Trace("[PSF] Rule ID = " + aiRuleID)

return True


EndFunction

;------------------------------------------------------------------------------
; CONFIGURE NUMERIC RULE
;------------------------------------------------------------------------------

Bool Function ConfigureNumericRule(Int aiRuleID, Int aiExecutionMode, Float afExecutionInterval, String asMessage, Bool abEnabled)


if !_initialized
    return False
endif

if !ValidateExecutionMode(aiExecutionMode)
    Debug.Trace("[PSF] ERROR: Invalid Numeric execution mode.")
    return False
endif

if !ValidateExecutionInterval(afExecutionInterval)
    Debug.Trace("[PSF] ERROR: Invalid Numeric execution interval.")
    return False
endif


Int index = _mcmData.FindNumericRuleIndexByID(aiRuleID)

if index < 0

    Debug.Trace("[PSF] ERROR: Numeric Rule ID not found.")
    Debug.Trace("[PSF] Rule ID = " + aiRuleID)

    return False

endif


;----------------------------------------------------------------------
; Execution mode
;----------------------------------------------------------------------

if !SetNumericExecutionMode(index, aiExecutionMode)

    return False

endif


;----------------------------------------------------------------------
; Recurring interval
;----------------------------------------------------------------------

if aiExecutionMode == _mcmData.EXECUTION_RECURRING

    if afExecutionInterval <= 0.0

        Debug.Trace("[PSF] ERROR: Recurring Numeric rule requires interval > 0.")
        return False

    endif

    if !SetNumericExecutionInterval(index, afExecutionInterval)

        return False

    endif

endif


;----------------------------------------------------------------------
; Message
;----------------------------------------------------------------------

if !SetNumericMessage(index, asMessage)

    return False

endif


;----------------------------------------------------------------------
; Enabled
;----------------------------------------------------------------------

if !SetNumericEnabled(index, abEnabled)

    return False

endif


Debug.Trace("[PSF] Rule Editor configured Numeric rule.")
Debug.Trace("[PSF] Rule ID = " + aiRuleID)

return True


EndFunction

;==============================================================================
; BOOLEAN RULE CREATION
;==============================================================================

;------------------------------------------------------------------------------
; CREATE GENERIC BOOLEAN RULE
;------------------------------------------------------------------------------

Int Function CreateBooleanRule(String asNamespace, Bool abRequiredValue, Int aiActionID)


if !ValidateNamespace(asNamespace)
    return -1
endif

if !ValidateActionID(aiActionID)
    return -1
endif

Int result = _mcmData.AddBooleanInstruction(asNamespace, abRequiredValue, aiActionID)

if result < 0

    Debug.Trace("[PSF] Rule Editor failed to create Boolean rule.")

    return -1

endif

Debug.Trace("[PSF] Rule Editor created Boolean rule.")
Debug.Trace("[PSF] Permanent Rule ID = " + result)
Debug.Trace("[PSF] Source Type = ADAPTER")
Debug.Trace("[PSF] Namespace = " + asNamespace)
Debug.Trace("[PSF] Required Value = " + abRequiredValue)
Debug.Trace("[PSF] Action ID = " + aiActionID)

return result


EndFunction

;------------------------------------------------------------------------------
; CREATE BOOLEAN ADAPTER RULE
;------------------------------------------------------------------------------

Int Function CreateBooleanAdapterRule(String asNamespace, Bool abRequiredValue, Int aiActionID)


if !_initialized

    Debug.Trace("[PSF] ERROR: Rule Editor not initialized.")

    return -1

endif

if !ValidateNamespace(asNamespace)
    return -1
endif

if !ValidateActionID(aiActionID)
    return -1
endif

Int result = CreateBooleanRule(asNamespace, abRequiredValue, aiActionID)

if result < 0

    Debug.Trace("[PSF] Rule Editor failed to create Boolean Adapter rule.")

    return -1

endif

Debug.Trace("[PSF] Rule Editor created Boolean Adapter rule.")
Debug.Trace("[PSF] Rule ID = " + result)
Debug.Trace("[PSF] Source Type = ADAPTER")
Debug.Trace("[PSF] Namespace = " + asNamespace)

return result


EndFunction

;------------------------------------------------------------------------------
; CREATE FULL BOOLEAN ADAPTER RULE
;------------------------------------------------------------------------------

Int Function CreateConfiguredBooleanAdapterRule(String asNamespace, Bool abRequiredValue, Int aiActionID, Int aiExecutionMode, Float afExecutionInterval, String asMessage, Bool abEnabled)


Int ruleID = CreateBooleanAdapterRule(asNamespace, abRequiredValue, aiActionID)

if ruleID < 0
    return -1
endif


if !ConfigureBooleanRule(ruleID, aiExecutionMode, afExecutionInterval, asMessage, abEnabled)

    Debug.Trace("[PSF] ERROR: Failed to configure Boolean Adapter rule.")
    Debug.Trace("[PSF] Rule ID = " + ruleID)

    return -1

endif


return ruleID


EndFunction

;------------------------------------------------------------------------------
; CREATE BOOLEAN API SOURCE RULE
;------------------------------------------------------------------------------

Int Function CreateBooleanAPISourceRule(String asScriptName, String asFunctionName, Bool abRequiredValue, Int aiActionID)


if !_initialized

    Debug.Trace("[PSF] ERROR: Rule Editor not initialized.")

    return -1

endif

if asScriptName == ""

    Debug.Trace("[PSF] ERROR: Empty API script name.")

    return -1

endif

if asFunctionName == ""

    Debug.Trace("[PSF] ERROR: Empty API function name.")

    return -1

endif

if !ValidateActionID(aiActionID)
    return -1
endif


;----------------------------------------------------------------------
; API Manager must be available.
;----------------------------------------------------------------------

if !IsAPIReady()

    Debug.Trace("[PSF] ERROR: API Manager is not ready.")

    return -1

endif


;----------------------------------------------------------------------
; Verify script.
;----------------------------------------------------------------------

Int scriptObject = _apiManager.FindScript(asScriptName)

if scriptObject <= 0

    Debug.Trace("[PSF] ERROR: API script not found.")
    Debug.Trace("[PSF] Script = " + asScriptName)

    return -1

endif


;----------------------------------------------------------------------
; Verify function.
;----------------------------------------------------------------------

Int functionObject = _apiManager.FindFunction(scriptObject, asFunctionName)

if functionObject <= 0

    Debug.Trace("[PSF] ERROR: API function not found.")
    Debug.Trace("[PSF] Script = " + asScriptName)
    Debug.Trace("[PSF] Function = " + asFunctionName)

    return -1

endif
Int parameterCount = _apiManager.GetParameterCount(functionObject)

if parameterCount != 0

    Debug.Trace("[PSF] ERROR: Boolean API rules currently require a zero-parameter function.")
    Debug.Trace("[PSF] Function = " + asScriptName + "." + asFunctionName)
    Debug.Trace("[PSF] Parameter Count = " + parameterCount)

    return -1

endif

String returnType = _apiManager.GetFunctionReturnType(functionObject)

if returnType != "Bool"

    Debug.Trace("[PSF] ERROR: API function is not Boolean.")
    Debug.Trace("[PSF] Script = " + asScriptName)
    Debug.Trace("[PSF] Function = " + asFunctionName)
    Debug.Trace("[PSF] Return Type = " + returnType)

    return -1

endif

;----------------------------------------------------------------------
; Store API instruction.
;----------------------------------------------------------------------

Int result = _mcmData.AddBooleanAPIInstruction(asScriptName, asFunctionName, abRequiredValue, aiActionID)

if result < 0

    Debug.Trace("[PSF] Rule Editor failed to create Boolean API rule.")

    return -1

endif


;----------------------------------------------------------------------
; Diagnostics.
;----------------------------------------------------------------------

Debug.Trace("[PSF] Rule Editor created Boolean API rule.")
Debug.Trace("[PSF] Permanent Rule ID = " + result)
Debug.Trace("[PSF] Source Type = API")
Debug.Trace("[PSF] API Script = " + asScriptName)
Debug.Trace("[PSF] API Function = " + asFunctionName)
Debug.Trace("[PSF] Required Value = " + abRequiredValue)
Debug.Trace("[PSF] Action ID = " + aiActionID)


return result


EndFunction

;------------------------------------------------------------------------------
; CREATE FULL BOOLEAN API RULE
;------------------------------------------------------------------------------

Int Function CreateConfiguredBooleanAPIRule(String asScriptName, String asFunctionName, Bool abRequiredValue, Int aiActionID, Int aiExecutionMode, Float afExecutionInterval, String asMessage, Bool abEnabled)


Int ruleID = CreateBooleanAPISourceRule(asScriptName, asFunctionName, abRequiredValue, aiActionID)

if ruleID < 0
    return -1
endif


if !ConfigureBooleanRule(ruleID, aiExecutionMode, afExecutionInterval, asMessage, abEnabled)

    Debug.Trace("[PSF] ERROR: Failed to configure Boolean API rule.")
    Debug.Trace("[PSF] Rule ID = " + ruleID)

    return -1

endif


return ruleID


EndFunction

;==============================================================================
; NUMERIC RULE CREATION
;==============================================================================

Int Function CreateNumericRule(String asNamespace, Int aiOperator, Float afThreshold, Int aiActionID)


if !ValidateNamespace(asNamespace)
    return -1
endif

if !ValidateOperator(aiOperator)

    Debug.Trace("[PSF] ERROR: Invalid Numeric Operator.")

    return -1

endif

if !ValidateActionID(aiActionID)
    return -1
endif


Int result = _mcmData.AddNumericInstruction(asNamespace, aiOperator, afThreshold, aiActionID)

if result < 0

    Debug.Trace("[PSF] Rule Editor failed to create Numeric rule.")

    return -1

endif


Debug.Trace("[PSF] Rule Editor created Numeric rule.")
Debug.Trace("[PSF] Permanent Rule ID = " + result)
Debug.Trace("[PSF] Source Type = ADAPTER")
Debug.Trace("[PSF] Namespace = " + asNamespace)
Debug.Trace("[PSF] Operator = " + aiOperator)
Debug.Trace("[PSF] Threshold = " + afThreshold)
Debug.Trace("[PSF] Action ID = " + aiActionID)


return result


EndFunction

;------------------------------------------------------------------------------
; CREATE FULL NUMERIC ADAPTER RULE
;------------------------------------------------------------------------------

Int Function CreateConfiguredNumericAdapterRule(String asNamespace, Int aiOperator, Float afThreshold, Int aiActionID, Int aiExecutionMode, Float afExecutionInterval, String asMessage, Bool abEnabled)


if aiOperator >= 6 && aiExecutionMode != _mcmData.EXECUTION_ONCE
    return -1
endif

Int ruleID = CreateNumericRule(asNamespace, aiOperator, afThreshold, aiActionID)

if ruleID < 0
    return -1
endif


if !ConfigureNumericRule(ruleID, aiExecutionMode, afExecutionInterval, asMessage, abEnabled)

    Debug.Trace("[PSF] ERROR: Failed to configure Numeric Adapter rule.")
    Debug.Trace("[PSF] Rule ID = " + ruleID)

    return -1

endif


return ruleID


EndFunction

;------------------------------------------------------------------------------
; CREATE NUMERIC API SOURCE RULE
;------------------------------------------------------------------------------

Int Function CreateNumericAPISourceRule(String asScriptName, String asFunctionName, Int aiOperator, Float afThreshold, Int aiActionID)


if !_initialized

    Debug.Trace("[PSF] ERROR: Rule Editor not initialized.")

    return -1

endif

if asScriptName == ""

    Debug.Trace("[PSF] ERROR: Empty Numeric API script name.")

    return -1

endif

if asFunctionName == ""

    Debug.Trace("[PSF] ERROR: Empty Numeric API function name.")

    return -1

endif

if aiOperator > 5 || !ValidateOperator(aiOperator)

    Debug.Trace("[PSF] ERROR: Invalid Numeric Operator.")

    return -1

endif

if !ValidateActionID(aiActionID)

    return -1

endif


;----------------------------------------------------------------------
; API Manager
;----------------------------------------------------------------------

if !IsAPIReady()

    Debug.Trace("[PSF] ERROR: API Manager is not ready.")

    return -1

endif


;----------------------------------------------------------------------
; Verify script.
;----------------------------------------------------------------------

Int scriptObject = _apiManager.FindScript(asScriptName)

if scriptObject <= 0

    Debug.Trace("[PSF] ERROR: Numeric API script not found.")
    Debug.Trace("[PSF] Script = " + asScriptName)

    return -1

endif


;----------------------------------------------------------------------
; Verify function.
;----------------------------------------------------------------------

Int functionObject = _apiManager.FindFunction(scriptObject, asFunctionName)

if functionObject <= 0

    Debug.Trace("[PSF] ERROR: Numeric API function not found.")
    Debug.Trace("[PSF] Script = " + asScriptName)
    Debug.Trace("[PSF] Function = " + asFunctionName)

    return -1

endif
String returnType = _apiManager.GetFunctionReturnType(functionObject)

if returnType != "Float" && returnType != "Int"

    Debug.Trace("[PSF] ERROR: API function is not Numeric.")
    Debug.Trace("[PSF] Script = " + asScriptName)
    Debug.Trace("[PSF] Function = " + asFunctionName)
    Debug.Trace("[PSF] Return Type = " + returnType)

    return -1

endif

;----------------------------------------------------------------------
; Store instruction.
;----------------------------------------------------------------------

Int result = _mcmData.AddNumericAPIInstruction(asScriptName, asFunctionName, aiOperator, afThreshold, aiActionID)

if result < 0

    Debug.Trace("[PSF] Rule Editor failed to create Numeric API rule.")

    return -1

endif


Debug.Trace("[PSF] Rule Editor created Numeric API rule.")
Debug.Trace("[PSF] Permanent Rule ID = " + result)
Debug.Trace("[PSF] Source Type = API")
Debug.Trace("[PSF] API Script = " + asScriptName)
Debug.Trace("[PSF] API Function = " + asFunctionName)
Debug.Trace("[PSF] Operator = " + aiOperator)
Debug.Trace("[PSF] Threshold = " + afThreshold)
Debug.Trace("[PSF] Action ID = " + aiActionID)


return result


EndFunction

;------------------------------------------------------------------------------
; CREATE FULL NUMERIC API RULE
;------------------------------------------------------------------------------

Int Function CreateConfiguredNumericAPIRule(String asScriptName, String asFunctionName, Int aiOperator, Float afThreshold, Int aiActionID, Int aiExecutionMode, Float afExecutionInterval, String asMessage, Bool abEnabled)


Int ruleID = CreateNumericAPISourceRule(asScriptName, asFunctionName, aiOperator, afThreshold, aiActionID)

if ruleID < 0
    return -1
endif


if !ConfigureNumericRule(ruleID, aiExecutionMode, afExecutionInterval, asMessage, abEnabled)

    Debug.Trace("[PSF] ERROR: Failed to configure Numeric API rule.")
    Debug.Trace("[PSF] Rule ID = " + ruleID)

    return -1

endif


return ruleID


EndFunction

;==============================================================================
; BOOLEAN REQUIRED VALUE
;==============================================================================

Bool Function SetBooleanRequiredValue(Int aiIndex, Bool abRequiredValue)


if !_initialized
    return False
endif


if aiIndex < 0 || aiIndex >= _mcmData.GetBooleanInstructionCount()

    Debug.Trace("[PSF] ERROR: Invalid Boolean rule index.")

    return False

endif


Bool result = _mcmData.SetBooleanInstructionRequiredValue(aiIndex, abRequiredValue)

if result
    Debug.Trace("[PSF] Rule Editor Boolean Required Value = " + abRequiredValue)
endif


return result


EndFunction

;==============================================================================
; BOOLEAN ENABLED
;==============================================================================

Bool Function SetBooleanEnabled(Int aiIndex, Bool abEnabled)


if !_initialized
    return False
endif


if aiIndex < 0 || aiIndex >= _mcmData.GetBooleanInstructionCount()

    Debug.Trace("[PSF] ERROR: Invalid Boolean rule index.")

    return False

endif


Bool result = _mcmData.SetBooleanInstructionEnabledByIndex(aiIndex, abEnabled)

if result
    Debug.Trace("[PSF] Rule Editor Boolean Enabled = " + abEnabled)
endif


return result


EndFunction

;==============================================================================
; BOOLEAN MESSAGE
;==============================================================================

Bool Function SetBooleanMessage(Int aiIndex, String asMessage)


if !_initialized
    return False
endif


if aiIndex < 0 || aiIndex >= _mcmData.GetBooleanInstructionCount()

    Debug.Trace("[PSF] ERROR: Invalid Boolean rule index.")

    return False

endif


Bool result = _mcmData.SetBooleanInstructionMessage(aiIndex, asMessage)

if result
    Debug.Trace("[PSF] Rule Editor Boolean Message Updated.")
endif


return result


EndFunction

;==============================================================================
; BOOLEAN EXECUTION MODE
;==============================================================================

Bool Function SetBooleanExecutionMode(Int aiIndex, Int aiMode)


if !_initialized
    return False
endif


if !ValidateExecutionMode(aiMode)

    Debug.Trace("[PSF] ERROR: Invalid Boolean Execution Mode.")

    return False

endif


if aiIndex < 0 || aiIndex >= _mcmData.GetBooleanInstructionCount()

    Debug.Trace("[PSF] ERROR: Invalid Boolean rule index.")

    return False

endif


Bool result = _mcmData.SetBooleanInstructionExecutionMode(aiIndex, aiMode)

if result
    Debug.Trace("[PSF] Rule Editor Boolean Execution Mode = " + aiMode)
endif


return result


EndFunction

;==============================================================================
; BOOLEAN EXECUTION INTERVAL
;==============================================================================

Bool Function SetBooleanExecutionInterval(Int aiIndex, Float afInterval)


if !_initialized
    return False
endif


if !ValidateExecutionInterval(afInterval)

    Debug.Trace("[PSF] ERROR: Invalid Boolean Execution Interval.")

    return False

endif


if aiIndex < 0 || aiIndex >= _mcmData.GetBooleanInstructionCount()

    Debug.Trace("[PSF] ERROR: Invalid Boolean rule index.")

    return False

endif


Bool result = _mcmData.SetBooleanInstructionExecutionInterval(aiIndex, afInterval)

if result
    Debug.Trace("[PSF] Rule Editor Boolean Execution Interval = " + afInterval)
endif


return result


EndFunction

;==============================================================================
; NUMERIC OPERATOR
;==============================================================================

Bool Function SetNumericOperator(Int aiIndex, Int aiOperator)


if !_initialized
    return False
endif


if !ValidateOperator(aiOperator)

    Debug.Trace("[PSF] ERROR: Invalid Numeric Operator.")

    return False

endif


if aiIndex < 0 || aiIndex >= _mcmData.GetNumericInstructionCount()

    Debug.Trace("[PSF] ERROR: Invalid Numeric rule index.")

    return False

endif


Bool result = _mcmData.SetNumericInstructionOperator(aiIndex, aiOperator)

if result
    Debug.Trace("[PSF] Rule Editor Numeric Operator = " + aiOperator)
endif


return result


EndFunction

;==============================================================================
; NUMERIC THRESHOLD
;==============================================================================

Bool Function SetNumericThreshold(Int aiIndex, Float afThreshold)


if !_initialized
    return False
endif


if aiIndex < 0 || aiIndex >= _mcmData.GetNumericInstructionCount()

    Debug.Trace("[PSF] ERROR: Invalid Numeric rule index.")

    return False

endif


Bool result = _mcmData.SetNumericInstructionThreshold(aiIndex, afThreshold)

if result
    Debug.Trace("[PSF] Rule Editor Numeric Threshold = " + afThreshold)
endif


return result


EndFunction

;==============================================================================
; NUMERIC ENABLED
;==============================================================================

Bool Function SetNumericEnabled(Int aiIndex, Bool abEnabled)


if !_initialized
    return False
endif


if aiIndex < 0 || aiIndex >= _mcmData.GetNumericInstructionCount()

    Debug.Trace("[PSF] ERROR: Invalid Numeric rule index.")

    return False

endif


Bool result = _mcmData.SetNumericInstructionEnabledByIndex(aiIndex, abEnabled)

if result
    Debug.Trace("[PSF] Rule Editor Numeric Enabled = " + abEnabled)
endif


return result


EndFunction

;==============================================================================
; NUMERIC MESSAGE
;==============================================================================

Bool Function SetNumericMessage(Int aiIndex, String asMessage)


if !_initialized
    return False
endif


if aiIndex < 0 || aiIndex >= _mcmData.GetNumericInstructionCount()

    Debug.Trace("[PSF] ERROR: Invalid Numeric rule index.")

    return False

endif


Bool result = _mcmData.SetNumericInstructionMessage(aiIndex, asMessage)

if result
    Debug.Trace("[PSF] Rule Editor Numeric Message Updated.")
endif


return result


EndFunction

;==============================================================================
; NUMERIC EXECUTION MODE
;==============================================================================

Bool Function SetNumericExecutionMode(Int aiIndex, Int aiMode)


if !_initialized
    return False
endif


if !ValidateExecutionMode(aiMode)

    Debug.Trace("[PSF] ERROR: Invalid Numeric Execution Mode.")

    return False

endif


if aiIndex < 0 || aiIndex >= _mcmData.GetNumericInstructionCount()

    Debug.Trace("[PSF] ERROR: Invalid Numeric rule index.")

    return False

endif


Bool result = _mcmData.SetNumericInstructionExecutionMode(aiIndex, aiMode)

if result
    Debug.Trace("[PSF] Rule Editor Numeric Execution Mode = " + aiMode)
endif


return result


EndFunction

;==============================================================================
; NUMERIC EXECUTION INTERVAL
;==============================================================================

Bool Function SetNumericExecutionInterval(Int aiIndex, Float afInterval)


if !_initialized
    return False
endif


if !ValidateExecutionInterval(afInterval)

    Debug.Trace("[PSF] ERROR: Invalid Numeric Execution Interval.")

    return False

endif


if aiIndex < 0 || aiIndex >= _mcmData.GetNumericInstructionCount()

    Debug.Trace("[PSF] ERROR: Invalid Numeric rule index.")

    return False

endif


Bool result = _mcmData.SetNumericInstructionExecutionInterval(aiIndex, afInterval)

if result
    Debug.Trace("[PSF] Rule Editor Numeric Execution Interval = " + afInterval)
endif


return result


EndFunction

;==============================================================================
; GET BOOLEAN RULE COUNT
;==============================================================================

Int Function GetBooleanRuleCount()


if !_initialized || _mcmData == None
    return 0
endif

return _mcmData.GetBooleanInstructionCount()


EndFunction

;==============================================================================
; GET NUMERIC RULE COUNT
;==============================================================================

Int Function GetNumericRuleCount()


if !_initialized || _mcmData == None
    return 0
endif

return _mcmData.GetNumericInstructionCount()


EndFunction

;==============================================================================
; RULE ID ACCESS
;==============================================================================

Int Function GetBooleanRuleID(Int aiIndex)


if !_initialized
    return -1
endif

return _mcmData.GetBooleanInstructionRuleID(aiIndex)


EndFunction

Int Function GetNumericRuleID(Int aiIndex)


if !_initialized
    return -1
endif

return _mcmData.GetNumericInstructionRuleID(aiIndex)


EndFunction

;==============================================================================
; FIND RULE INDEX BY ID
;==============================================================================

Int Function FindBooleanRuleIndexByID(Int aiRuleID)


if !_initialized
    return -1
endif

return _mcmData.FindBooleanRuleIndexByID(aiRuleID)


EndFunction

Int Function FindNumericRuleIndexByID(Int aiRuleID)


if !_initialized
    return -1
endif

return _mcmData.FindNumericRuleIndexByID(aiRuleID)


EndFunction

;==============================================================================
; GET BOOLEAN RULE DATA
;==============================================================================

String Function GetBooleanNamespace(Int aiIndex)


if !_initialized
    return ""
endif

return _mcmData.GetBooleanInstructionNamespace(aiIndex)


EndFunction

Bool Function GetBooleanRequiredValue(Int aiIndex)


if !_initialized
    return False
endif

return _mcmData.GetBooleanInstructionRequiredValue(aiIndex)


EndFunction

Int Function GetBooleanActionID(Int aiIndex)


if !_initialized
    return -1
endif

return _mcmData.GetBooleanInstructionActionID(aiIndex)


EndFunction

Bool Function IsBooleanEnabled(Int aiIndex)


if !_initialized
    return False
endif

return _mcmData.IsBooleanInstructionEnabled(aiIndex)


EndFunction

String Function GetBooleanMessage(Int aiIndex)


if !_initialized
    return ""
endif

return _mcmData.GetBooleanInstructionMessage(aiIndex)


EndFunction

;==============================================================================
; GET BOOLEAN SOURCE DATA
;==============================================================================

Int Function GetBooleanSourceType(Int aiIndex)


if !_initialized
    return 0
endif

return _mcmData.GetBooleanInstructionSourceType(aiIndex)


EndFunction

String Function GetBooleanAPIScript(Int aiIndex)


if !_initialized
    return ""
endif

return _mcmData.GetBooleanInstructionAPIScript(aiIndex)


EndFunction

String Function GetBooleanAPIFunction(Int aiIndex)


if !_initialized
    return ""
endif

return _mcmData.GetBooleanInstructionAPIFunction(aiIndex)


EndFunction

;==============================================================================
; GET BOOLEAN EXECUTION MODE
;==============================================================================

Int Function GetBooleanExecutionMode(Int aiIndex)


if !_initialized
    return 0
endif

return _mcmData.GetBooleanInstructionExecutionMode(aiIndex)


EndFunction

;==============================================================================
; GET BOOLEAN EXECUTION INTERVAL
;==============================================================================

Float Function GetBooleanExecutionInterval(Int aiIndex)


if !_initialized
    return 0.0
endif

return _mcmData.GetBooleanInstructionExecutionInterval(aiIndex)


EndFunction

;==============================================================================
; GET NUMERIC RULE DATA
;==============================================================================

String Function GetNumericNamespace(Int aiIndex)


if !_initialized
    return ""
endif

return _mcmData.GetNumericInstructionNamespace(aiIndex)


EndFunction

Int Function GetNumericOperator(Int aiIndex)


if !_initialized
    return -1
endif

return _mcmData.GetNumericInstructionOperator(aiIndex)


EndFunction

Float Function GetNumericThreshold(Int aiIndex)


if !_initialized
    return 0.0
endif

return _mcmData.GetNumericInstructionThreshold(aiIndex)


EndFunction

Int Function GetNumericActionID(Int aiIndex)


if !_initialized
    return -1
endif

return _mcmData.GetNumericInstructionActionID(aiIndex)


EndFunction

Bool Function IsNumericEnabled(Int aiIndex)


if !_initialized
    return False
endif

return _mcmData.IsNumericInstructionEnabled(aiIndex)


EndFunction

String Function GetNumericMessage(Int aiIndex)


if !_initialized
    return ""
endif

return _mcmData.GetNumericInstructionMessage(aiIndex)


EndFunction

;==============================================================================
; GET NUMERIC SOURCE DATA
;==============================================================================

Int Function GetNumericSourceType(Int aiIndex)


if !_initialized
    return 0
endif

return _mcmData.GetNumericInstructionSourceType(aiIndex)


EndFunction

String Function GetNumericAPIScript(Int aiIndex)


if !_initialized
    return ""
endif

return _mcmData.GetNumericInstructionAPIScript(aiIndex)


EndFunction

String Function GetNumericAPIFunction(Int aiIndex)


if !_initialized
    return ""
endif

return _mcmData.GetNumericInstructionAPIFunction(aiIndex)


EndFunction

;==============================================================================
; GET NUMERIC EXECUTION MODE
;==============================================================================

Int Function GetNumericExecutionMode(Int aiIndex)


if !_initialized
    return 0
endif

return _mcmData.GetNumericInstructionExecutionMode(aiIndex)


EndFunction

;==============================================================================
; GET NUMERIC EXECUTION INTERVAL
;==============================================================================

Float Function GetNumericExecutionInterval(Int aiIndex)


if !_initialized
    return 0.0
endif

return _mcmData.GetNumericInstructionExecutionInterval(aiIndex)


EndFunction

;==============================================================================
; DIAGNOSTICS
;==============================================================================

Function DumpRules()


if !_initialized

    Debug.Trace("[PSF] ERROR: Rule Editor not initialized.")

    return

endif


Debug.Trace("[PSF] ================================")
Debug.Trace("[PSF] RULE EDITOR")
Debug.Trace("[PSF] Boolean Rules = " + GetBooleanRuleCount())
Debug.Trace("[PSF] Numeric Rules = " + GetNumericRuleCount())
Debug.Trace("[PSF] API Ready = " + IsAPIReady())
Debug.Trace("[PSF] ================================")


Int i = 0

While i < GetBooleanRuleCount()

    Debug.Trace("[PSF] Boolean Rule Index = " + i)
    Debug.Trace("[PSF] Rule ID = " + GetBooleanRuleID(i))
    Debug.Trace("[PSF] Source Type = " + GetBooleanSourceType(i))
    Debug.Trace("[PSF] Namespace = " + GetBooleanNamespace(i))
    Debug.Trace("[PSF] API Script = " + GetBooleanAPIScript(i))
    Debug.Trace("[PSF] API Function = " + GetBooleanAPIFunction(i))
    Debug.Trace("[PSF] Required = " + GetBooleanRequiredValue(i))
    Debug.Trace("[PSF] Action ID = " + GetBooleanActionID(i))
    Debug.Trace("[PSF] Enabled = " + IsBooleanEnabled(i))
    Debug.Trace("[PSF] Execution Mode = " + GetBooleanExecutionMode(i))
    Debug.Trace("[PSF] Execution Interval = " + GetBooleanExecutionInterval(i))
    Debug.Trace("[PSF] Message = " + GetBooleanMessage(i))

    i += 1

EndWhile


i = 0

While i < GetNumericRuleCount()

    Debug.Trace("[PSF] Numeric Rule Index = " + i)
    Debug.Trace("[PSF] Rule ID = " + GetNumericRuleID(i))
    Debug.Trace("[PSF] Source Type = " + GetNumericSourceType(i))
    Debug.Trace("[PSF] Namespace = " + GetNumericNamespace(i))
    Debug.Trace("[PSF] API Script = " + GetNumericAPIScript(i))
    Debug.Trace("[PSF] API Function = " + GetNumericAPIFunction(i))
    Debug.Trace("[PSF] Operator = " + GetNumericOperator(i))
    Debug.Trace("[PSF] Threshold = " + GetNumericThreshold(i))
    Debug.Trace("[PSF] Action ID = " + GetNumericActionID(i))
    Debug.Trace("[PSF] Enabled = " + IsNumericEnabled(i))
    Debug.Trace("[PSF] Execution Mode = " + GetNumericExecutionMode(i))
    Debug.Trace("[PSF] Execution Interval = " + GetNumericExecutionInterval(i))
    Debug.Trace("[PSF] Message = " + GetNumericMessage(i))

    i += 1

EndWhile


Debug.Trace("[PSF] ================================")


EndFunction

;==============================================================================
; END
;==============================================================================
