
Scriptname PSFAPIExecutionManager extends Quest

;==============================================================================
; Player State Framework (PSF)
;
; API Execution Manager
;
; Stage 1:
;     - Typed API execution
;     - Player target
;     - Supported API definitions
;
; IMPORTANT:
;     This manager does NOT execute arbitrary Papyrus functions by string name.
;
;     The API Definition Manager identifies supported API definitions.
;     This manager contains the actual Papyrus execution handlers.
;
; Supported definitions:
;
;     0 = Actor.GetActorValue(String) -> Float
;     1 = Actor.GetSpellCount()        -> Int
;     2 = Actor.IsWeaponDrawn()        -> Bool
;
;==============================================================================


Bool _initialized = False
Int _asyncTestRequestID = 0
Int _asyncTestPollCount = 0

Bool Function BridgeIsReady() Global Native
String Function InspectGlobalAPISignature(String asScript, String asFunction) Global Native
String Function InspectInstanceAPISignature(String asScript, String asFunction) Global Native
String Function GetRuntimeSessionID() Global Native
Int Function BeginAPIRequest(Int aiDefinitionID, String asParameter) Global Native
Int Function BeginGenericAPIRequest(String asPayload) Global Native
Int Function BeginQueuedGenericAPIRequest(String asPayload, String asToken, Int aiTicket) Global Native
Int[] Function SelectPollingSlots(Int[] aiEntries, Float[] afDue, Int[] aiPriorities, Int[] aiPending, Float afNow, Int aiCapacity, String asSession) Global Native
Int[] Function BeginPollingBatch(String[] asPayloads, String asSession) Global Native
Int[] Function GetPollingBatchStatus(Int[] aiRequestIDs, String asSession) Global Native
Bool Function IsAPIRequestComplete(Int aiRequestID) Global Native
Bool Function DidAPIRequestSucceed(Int aiRequestID) Global Native
String Function GetAPIRequestResultType(Int aiRequestID) Global Native
Int Function GetAPIRequestIntResult(Int aiRequestID) Global Native
Float Function GetAPIRequestFloatResult(Int aiRequestID) Global Native
Bool Function GetAPIRequestBoolResult(Int aiRequestID) Global Native
String Function GetAPIRequestStringResult(Int aiRequestID) Global Native
Bool Function ReleaseAPIRequest(Int aiRequestID) Global Native

; 145.2H.8 - native action queue foundation (not yet routed from rules)
String Function GetRuleActionQueueToken() Global Native
Int Function EnqueueRuleAPIAction(String asToken, Int aiActionID, Int aiRuleID, Bool abRecurring) Global Native
Int[] Function ClaimRuleAPIAction(String asToken) Global Native
Bool Function IsRuleAPIActionClaimCurrent(String asToken, Int aiTicket) Global Native
Bool Function FinishRuleAPIAction(Int aiTicket) Global Native
Int Function InvalidateRuleAPIActionQueue() Global Native
Bool Function AbandonAPIRequest(Int aiRequestID) Global Native
Int Function BeginRuleActionMutation() Global Native
Bool Function EndRuleActionMutation(Int aiMutationTicket) Global Native
Bool Function FaultRuleActionQueue(Int aiTicket) Global Native
;==============================================================================
; INITIALIZATION
;==============================================================================

Event OnInit()

    Debug.Trace("[PSF API EXEC] Starting.")

    Initialize()

    TestBridgeIsReady()
    TestAsyncSpellCount()

EndEvent


Function Initialize()

    if _initialized
        return
    endif

    Debug.Trace("[PSF API EXEC] Initialize()")

    _initialized = True

    Debug.Trace("[PSF API EXEC] Initialized.")

EndFunction


Bool Function IsInitialized()

    return _initialized

EndFunction

Event OnPlayerLoadGame()
    Debug.Trace("[PSF API EXEC] Player load game test trigger.")
    TestBridgeIsReady()
    TestAsyncSpellCount()
    Utility.Wait(4.0)
    if _asyncTestRequestID <= 0
        TestGenericSkyMode()
    else
        Debug.Trace("[PSF API EXEC] Generic test skipped because regression tests are still running.")
    endif
EndEvent

Function TestBridgeIsReady()

    Debug.Trace("[PSF API EXEC] Testing native BridgeIsReady().")

    Bool result = BridgeIsReady()

    Debug.Trace("[PSF API EXEC] BridgeIsReady result = " + result)

EndFunction


;==============================================================================
; NUMERIC API EXECUTION
;==============================================================================

Float Function ExecuteNumericAPI(Int aiDefinitionID, String asParameter)

    Actor player = Game.GetPlayer()
    Float result = 0.0
    Int spellCount = 0

    if player == None

        Debug.Trace("[PSF API EXEC] ERROR: Player unavailable.")

        return 0.0

    endif


    ;----------------------------------------------------------------------
    ; Definition 0
    ; Actor.GetActorValue(String) -> Float
    ;----------------------------------------------------------------------

    if aiDefinitionID == 0

        if asParameter == ""

            Debug.Trace("[PSF API EXEC] ERROR: Actor Value parameter is empty.")

            return 0.0

        endif

        result = player.GetActorValue(asParameter)

        Debug.Trace("[PSF API EXEC] Actor.GetActorValue result = " + result)

        return result

    endif


    ;----------------------------------------------------------------------
    ; Definition 1
    ; Actor.GetSpellCount() -> Int
    ;----------------------------------------------------------------------

    if aiDefinitionID == 1

        spellCount = player.GetSpellCount()

        Debug.Trace("[PSF API EXEC] Actor.GetSpellCount result = " + spellCount)

        return spellCount as Float

    endif


    ;----------------------------------------------------------------------
    ; Unsupported definition
    ;----------------------------------------------------------------------

    Debug.Trace("[PSF API EXEC] ERROR: Unsupported numeric definition ID = " + aiDefinitionID)

    return 0.0

EndFunction


String Function BuildGenericAPIPayload(String asMode, String asScriptName, String asFunctionName, String asTargetFormID, String asReturnType, String asEncodedArguments)

    if asMode != "G" && asMode != "I"
        Debug.Trace("[PSF API EXEC] ERROR: Invalid API mode.")
        return ""
    endif

    if asScriptName == "" || asFunctionName == "" || asTargetFormID == "" || asEncodedArguments == ""
        Debug.Trace("[PSF API EXEC] ERROR: Missing generic API payload details.")
        return ""
    endif

    if asReturnType != "None" && asReturnType != "Int" && asReturnType != "Float" && asReturnType != "Bool" && asReturnType != "String"
        Debug.Trace("[PSF API EXEC] ERROR: Unsupported return type = " + asReturnType)
        return ""
    endif

    if asMode == "G" && asTargetFormID != "0"
        Debug.Trace("[PSF API EXEC] ERROR: Global API target must be 0.")
        return ""
    endif

    if asMode == "I" && asTargetFormID == "0"
        Debug.Trace("[PSF API EXEC] ERROR: Instance API target cannot be 0.")
        return ""
    endif

    return "PSF1|" + asMode + "|" + asScriptName + "|" + asFunctionName + "|" + asTargetFormID + "|" + asReturnType + "|" + asEncodedArguments

EndFunction

Float Function ExecuteGenericNumericAPI(String asScriptName, String asFunctionName, String asEncodedArguments, String asReturnType)
    if asScriptName == "" || asFunctionName == "" || asEncodedArguments == ""
        Debug.Trace("[PSF API EXEC] ERROR: Missing generic numeric API details.")
        return 0.0
    endif

    if asReturnType != "Int" && asReturnType != "Float"
        Debug.Trace("[PSF API EXEC] ERROR: Unsupported numeric return type = " + asReturnType)
        return 0.0
    endif

    if !BridgeIsReady()
        Debug.Trace("[PSF API EXEC] ERROR: Generic API bridge is not ready.")
        return 0.0
    endif

    String payload = BuildGenericAPIPayload("G", asScriptName, asFunctionName, "0", asReturnType, asEncodedArguments)
    Int requestID = BeginGenericAPIRequest(payload)

    if requestID <= 0
        Debug.Trace("[PSF API EXEC] ERROR: Could not start generic numeric request.")
        return 0.0
    endif

    Int pollCount = 0
    while pollCount < 20 && !IsAPIRequestComplete(requestID)
        Utility.Wait(0.25)
        pollCount += 1
    endwhile

    Float result = 0.0
    if IsAPIRequestComplete(requestID) && DidAPIRequestSucceed(requestID)
        String actualType = GetAPIRequestResultType(requestID)

        if actualType == "Float" && asReturnType == "Float"
            result = GetAPIRequestFloatResult(requestID)
        elseif actualType == "Int" && asReturnType == "Int"
            result = GetAPIRequestIntResult(requestID) as Float
        else
            Debug.Trace("[PSF API EXEC] ERROR: Numeric result type mismatch. Expected=" + asReturnType + " Actual=" + actualType)
        endif
    else
        Debug.Trace("[PSF API EXEC] ERROR: Generic numeric API request failed or timed out.")
    endif

    ReleaseAPIRequest(requestID)
    return result
EndFunction

Int Function ExecuteBooleanAPIStatus(String asScriptName, String asFunctionName, String asEncodedArguments)
    if asScriptName == "" || asFunctionName == "" || asEncodedArguments == ""
        return -1
    endif
    if !BridgeIsReady()
        return -1
    endif
    String payload = BuildGenericAPIPayload("G", asScriptName, asFunctionName, "0", "Bool", asEncodedArguments)
    Int requestID = BeginGenericAPIRequest(payload)
    if requestID <= 0
        return -1
    endif
    Int pollCount = 0
    While pollCount < 20 && !IsAPIRequestComplete(requestID)
        Utility.Wait(0.25)
        pollCount += 1
    EndWhile
    Int resultStatus = -1
    if IsAPIRequestComplete(requestID)
        if DidAPIRequestSucceed(requestID) && GetAPIRequestResultType(requestID) == "Bool"
            if GetAPIRequestBoolResult(requestID)
                resultStatus = 1
            else
                resultStatus = 0
            endif
        endif
    endif
    ReleaseAPIRequest(requestID)
    return resultStatus
EndFunction
Bool Function ExecuteBooleanAPI(String asScriptName, String asFunctionName)
    if asScriptName == "" || asFunctionName == ""
        return False
    endif
    if !BridgeIsReady()
        return False
    endif
    String payload = BuildGenericAPIPayload("G", asScriptName, asFunctionName, "0", "Bool", "0")
    Int requestID = BeginGenericAPIRequest(payload)
    if requestID <= 0
        return False
    endif
    Int pollCount = 0
    While pollCount < 20 && !IsAPIRequestComplete(requestID)
        Utility.Wait(0.25)
        pollCount += 1
    EndWhile
    Bool result = False
    if IsAPIRequestComplete(requestID)
        if DidAPIRequestSucceed(requestID) && GetAPIRequestResultType(requestID) == "Bool"
            result = GetAPIRequestBoolResult(requestID)
        endif
    endif
    ReleaseAPIRequest(requestID)
    return result
EndFunction

;==============================================================================
; LEGACY TEST
;==============================================================================

Int Function TestPlayerGetSpellCount()

    Actor player = Game.GetPlayer()
    Int spellCount = 0

    Debug.Trace("[PSF API EXEC] =======================================")
    Debug.Trace("[PSF API EXEC] PLAYER API TEST START")
    Debug.Trace("[PSF API EXEC] =======================================")

    player = Game.GetPlayer()

    if player == None

        Debug.Trace("[PSF API EXEC] ERROR: Player unavailable.")

        return -1

    endif

    Debug.Trace("[PSF API EXEC] Target = Player")
    Debug.Trace("[PSF API EXEC] Calling Actor.GetSpellCount().")

    spellCount = player.GetSpellCount()

    Debug.Trace("[PSF API EXEC] GetSpellCount() = " + spellCount)

    Debug.Trace("[PSF API EXEC] =======================================")
    Debug.Trace("[PSF API EXEC] PLAYER API TEST END")
    Debug.Trace("[PSF API EXEC] =======================================")

    return spellCount

EndFunction


;==============================================================================
; ASYNCHRONOUS API REQUEST TEST
;==============================================================================

Function TestAsyncSpellCount()
    if _asyncTestRequestID > 0
        Debug.Trace("[PSF API EXEC] Async test already running.")
        return
    endif

    Debug.Trace("[PSF API EXEC] Starting async GetSpellCount request.")
    _asyncTestRequestID = BeginAPIRequest(1, "")
    _asyncTestPollCount = 0

    if _asyncTestRequestID <= 0
        Debug.Trace("[PSF API EXEC] ERROR: BeginAPIRequest failed.")
        _asyncTestRequestID = 0
        return
    endif

    Debug.Trace("[PSF API EXEC] Async request ID = " + _asyncTestRequestID)
    RegisterForSingleUpdate(0.25)
EndFunction

Event OnUpdate()
    if _asyncTestRequestID <= 0
        return
    endif

    _asyncTestPollCount += 1

    if IsAPIRequestComplete(_asyncTestRequestID)
        String resultType = GetAPIRequestResultType(_asyncTestRequestID)
        Bool succeeded = DidAPIRequestSucceed(_asyncTestRequestID)

        Debug.Trace("[PSF API EXEC] Async request complete. ID = " + _asyncTestRequestID)
        Debug.Trace("[PSF API EXEC] Result type = " + resultType)
        Debug.Trace("[PSF API EXEC] Succeeded = " + succeeded)

        if succeeded && resultType == "Int"
            Int spellCount = GetAPIRequestIntResult(_asyncTestRequestID)
            Debug.Trace("[PSF API EXEC] ASYNC GetSpellCount result = " + spellCount)

        elseif succeeded && resultType == "Float"
            Float health = GetAPIRequestFloatResult(_asyncTestRequestID)
            Debug.Trace("[PSF API EXEC] ASYNC GetActorValue Health result = " + health)

        elseif succeeded && resultType == "Bool"
            Bool weaponDrawn = GetAPIRequestBoolResult(_asyncTestRequestID)
            Debug.Trace("[PSF API EXEC] ASYNC IsWeaponDrawn result = " + weaponDrawn)

        else
            Debug.Trace("[PSF API EXEC] ERROR: Async request failed or returned unexpected type.")
        endif

        Bool released = ReleaseAPIRequest(_asyncTestRequestID)
        Debug.Trace("[PSF API EXEC] Request released = " + released)

        if succeeded && resultType == "Int"
            Debug.Trace("[PSF API EXEC] Starting async Health request.")
            _asyncTestRequestID = BeginAPIRequest(0, "Health")
            _asyncTestPollCount = 0

            if _asyncTestRequestID > 0
                Debug.Trace("[PSF API EXEC] Health request ID = " + _asyncTestRequestID)
                RegisterForSingleUpdate(0.25)
            else
                Debug.Trace("[PSF API EXEC] ERROR: Health request failed to start.")
                _asyncTestRequestID = 0
                _asyncTestPollCount = 0
            endif

        elseif succeeded && resultType == "Float"
            Debug.Trace("[PSF API EXEC] Starting async IsWeaponDrawn request.")
            _asyncTestRequestID = BeginAPIRequest(2, "")
            _asyncTestPollCount = 0

            if _asyncTestRequestID > 0
                Debug.Trace("[PSF API EXEC] IsWeaponDrawn request ID = " + _asyncTestRequestID)
                RegisterForSingleUpdate(0.25)
            else
                Debug.Trace("[PSF API EXEC] ERROR: IsWeaponDrawn request failed to start.")
                _asyncTestRequestID = 0
                _asyncTestPollCount = 0
            endif

        elseif succeeded && resultType == "Bool"
            _asyncTestRequestID = 0
            _asyncTestPollCount = 0
            Debug.Trace("[PSF API EXEC] Regression tests complete. Starting generic test.")
            TestGenericSkyMode()

        else
            _asyncTestRequestID = 0
            _asyncTestPollCount = 0
        endif

        return
    endif

    RegisterForSingleUpdate(0.25)
EndEvent
;==============================================================================
; GENERIC API DISPATCH TEST
;==============================================================================

Function TestGenericSkyMode()
    Debug.Trace("[PSF API EXEC] Starting generic Weather.GetSkyMode request.")

    String payload = BuildGenericAPIPayload("G", "Weather", "GetSkyMode", "0", "Int", "0")
    Int requestID = BeginGenericAPIRequest(payload)

    if requestID <= 0
        Debug.Trace("[PSF API EXEC] ERROR: Generic request failed to start.")
        return
    endif

    Int pollCount = 0
    While pollCount < 20 && !IsAPIRequestComplete(requestID)
        Utility.Wait(0.25)
        pollCount += 1
    EndWhile

    if IsAPIRequestComplete(requestID)
        String resultType = GetAPIRequestResultType(requestID)
        Bool succeeded = DidAPIRequestSucceed(requestID)

        Debug.Trace("[PSF API EXEC] Generic request complete. ID = " + requestID)
        Debug.Trace("[PSF API EXEC] Generic result type = " + resultType)
        Debug.Trace("[PSF API EXEC] Generic succeeded = " + succeeded)

        if succeeded && resultType == "Int"
            Int skyMode = GetAPIRequestIntResult(requestID)
            Debug.Trace("[PSF API EXEC] Weather.GetSkyMode result = " + skyMode)
        endif
    else
        Debug.Trace("[PSF API EXEC] ERROR: Generic request timed out.")
    endif

    Bool released = ReleaseAPIRequest(requestID)
    Debug.Trace("[PSF API EXEC] Generic request released = " + released)
    TestGenericActorHealth()
EndFunction

Function TestGenericActorHealth()
    Debug.Trace("[PSF API EXEC] Starting generic Actor.GetActorValue(Health) request.")

    String payload = BuildGenericAPIPayload("I", "Actor", "GetActorValue", "14", "Float", "1|String|Health")
    Int requestID = BeginGenericAPIRequest(payload)

    if requestID <= 0
        Debug.Trace("[PSF API EXEC] ERROR: Actor instance request failed to start.")
        return
    endif

    Int pollCount = 0
    While pollCount < 20 && !IsAPIRequestComplete(requestID)
        Utility.Wait(0.25)
        pollCount += 1
    EndWhile

    if IsAPIRequestComplete(requestID)
        String resultType = GetAPIRequestResultType(requestID)
        Bool succeeded = DidAPIRequestSucceed(requestID)

        Debug.Trace("[PSF API EXEC] Actor instance request complete. ID = " + requestID)
        Debug.Trace("[PSF API EXEC] Actor instance result type = " + resultType)
        Debug.Trace("[PSF API EXEC] Actor instance succeeded = " + succeeded)

        if succeeded && resultType == "Float"
            Float health = GetAPIRequestFloatResult(requestID)
            Debug.Trace("[PSF API EXEC] Actor.GetActorValue(Health) result = " + health)
        endif
    else
        Debug.Trace("[PSF API EXEC] ERROR: Actor instance request timed out.")
    endif

    Bool released = ReleaseAPIRequest(requestID)
    Debug.Trace("[PSF API EXEC] Actor instance request released = " + released)
    TestGenericNoneReturn()
EndFunction










;==============================================================================
; GENERIC NONE RETURN TEST
;==============================================================================

Function TestGenericNoneReturn()

    Debug.Trace("[PSF API EXEC] Starting generic Debug.Trace None test.")

    String payload = BuildGenericAPIPayload("G", "Debug", "Trace", "0", "None", "2|String|PSF Generic None callback test|Int|0")

    Int requestID = BeginGenericAPIRequest(payload)

    if requestID <= 0
        Debug.Trace("[PSF API EXEC] ERROR: None test dispatch failed.")
        return
    endif

    Int pollCount = 0

    while pollCount < 20 && !IsAPIRequestComplete(requestID)
        Utility.Wait(0.25)
        pollCount += 1
    endwhile

    if IsAPIRequestComplete(requestID)
        String resultType = GetAPIRequestResultType(requestID)
        Bool succeeded = DidAPIRequestSucceed(requestID)

        Debug.Trace("[PSF API EXEC] None test result type = " + resultType)
        Debug.Trace("[PSF API EXEC] None test succeeded = " + succeeded)
    else
        Debug.Trace("[PSF API EXEC] ERROR: None test timed out.")
    endif

    ReleaseAPIRequest(requestID)

EndFunction


;==============================================================================
; GENERIC API ACTION EXECUTION
;==============================================================================

Bool Function ExecuteGenericAPIAction(String asMode, String asScriptName, String asFunctionName, String asTargetFormID, String asReturnType, String asEncodedArguments)
    return ExecuteGenericAPIActionCore(asMode, asScriptName, asFunctionName, asTargetFormID, asReturnType, asEncodedArguments, "", 0)
EndFunction

Bool Function ExecuteGenericAPIActionCore(String asMode, String asScriptName, String asFunctionName, String asTargetFormID, String asReturnType, String asEncodedArguments, String asToken, Int aiTicket)

    if !BridgeIsReady()
        Debug.Trace("[PSF API ACTION] ERROR: Native bridge unavailable.")
        return False
    endif

    String payload = BuildGenericAPIPayload(asMode, asScriptName, asFunctionName, asTargetFormID, asReturnType, asEncodedArguments)

    if payload == ""
        Debug.Trace("[PSF API ACTION] ERROR: Invalid action payload.")
        return False
    endif

    Debug.Trace("[PSF API ACTION] Executing " + asScriptName + "." + asFunctionName)
    Debug.Trace("[PSF API ACTION DIAG] Ticket=" + aiTicket + " Payload=" + payload)

    Int requestID = 0
    if aiTicket > 0
        if asToken == ""
            return False
        endif

        String queuedPayload = "PSFQ1|" + asToken + "|" + aiTicket + "|" + payload
        requestID = BeginGenericAPIRequest(queuedPayload)
    else
        requestID = BeginGenericAPIRequest(payload)
    endif

    if requestID <= 0
        Debug.Trace("[PSF API ACTION] ERROR: Dispatch failed.")
        return False
    endif

    Int pollCount = 0

    While pollCount < 20 && !IsAPIRequestComplete(requestID)
        Utility.Wait(0.25)
        pollCount += 1
    EndWhile

    Bool succeeded = False

    if IsAPIRequestComplete(requestID)

        String actualType = GetAPIRequestResultType(requestID)

        succeeded = DidAPIRequestSucceed(requestID) && actualType == asReturnType

        Debug.Trace("[PSF API ACTION] Expected return type = " + asReturnType)
        Debug.Trace("[PSF API ACTION] Actual return type = " + actualType)
        Debug.Trace("[PSF API ACTION] Execution succeeded = " + succeeded + " WaitIterations=" + pollCount)

    else

        Debug.Trace("[PSF API ACTION] ERROR: Request timed out. WaitIterations=" + pollCount)
        if aiTicket > 0
            if FaultRuleActionQueue(aiTicket)
                Debug.Trace("[PSF ACTION QUEUE] ERROR: Queue suspended after timeout. Reload a save to reset.")
            endif
        endif
        AbandonAPIRequest(requestID)
        return False

    endif

    ReleaseAPIRequest(requestID)

    return succeeded

EndFunction

Int Function DecodeAPIHexFormID(String asHex)

    Int hexLength = StringUtil.GetLength(asHex)

    if hexLength < 1 || hexLength > 8
        return -1
    endif

    String upperDigits = "0123456789ABCDEF"
    String lowerDigits = "0123456789abcdef"

    Int result = 0
    Int i = 0

    While i < hexLength

        String character = StringUtil.Substring(asHex, i, 1)

        Int digit = StringUtil.Find(upperDigits, character)

        if digit < 0
            digit = StringUtil.Find(lowerDigits, character)
        endif

        if digit < 0
            return -1
        endif

        ; Prevent plugin-local Form ID overflow.
        if result > 1048575
            return -1
        endif

        result = (result * 16) + digit
        i += 1

    EndWhile

    return result

EndFunction

Int Function DecodeAPIActionActorFormID(String asHex)

    Int hexLength = StringUtil.GetLength(asHex)

    if hexLength < 1 || hexLength > 8
        return -1
    endif

    String digits = "0123456789ABCDEF"
    Int result = 0
    Int i = 0

    While i < hexLength

        Int digit = StringUtil.Find(digits, StringUtil.Substring(asHex, i, 1))

        if digit < 0
            return -1
        endif

        if result > 134217727
            return -1
        endif

        result = (result * 16) + digit
        i += 1

    EndWhile

    if result <= 0
        return -1
    endif

    return result

EndFunction

Form Function ResolveSavedAPIActionTarget(Int aiEntry)

    if aiEntry <= 0
        return None
    endif

    if JMap.getStr(aiEntry, "targetMode") != "I"
        return None
    endif

    String apiScriptName = JMap.getStr(aiEntry, "script")
    String hexID = JMap.getStr(aiEntry, "targetFormID")
    String pluginName = JMap.getStr(aiEntry, "targetPlugin")

    if apiScriptName == "Spell"

        Int localID = DecodeAPIHexFormID(hexID)

        if pluginName == "" || localID <= 0
            return None
        endif

        return Game.GetFormFromFile(localID, pluginName) as Spell

    elseif apiScriptName == "Actor" || apiScriptName == "ObjectReference"

        ObjectReference resolvedReference = None

        if pluginName != ""

            resolvedReference = ResolvePersistentAPIReference(pluginName, hexID)

        elseif apiScriptName == "Actor"

            ; Legacy Actor configuration compatibility.
            Int actorID = DecodeAPIActionActorFormID(hexID)

            if actorID <= 0
                return None
            endif

            resolvedReference = Game.GetForm(actorID) as Actor

        endif

        if resolvedReference == None
            return None
        endif

        if apiScriptName == "Actor"
            return resolvedReference as Actor
        endif

        return resolvedReference

    endif

    return None

EndFunction


ObjectReference Function ResolvePersistentAPIReference(String asPlugin, String asLocalID)

    if asPlugin == "" || asLocalID == ""
        return None
    endif

    Int localID = DecodeAPIHexFormID(asLocalID)

    if localID <= 0
        return None
    endif

    ObjectReference resolvedReference = Game.GetFormFromFile(localID, asPlugin) as ObjectReference

    if resolvedReference == None
        return None
    endif

    if GetPersistentReferencePlugin(resolvedReference) != asPlugin
        return None
    endif

    String verifiedID = GetPersistentReferenceLocalID(resolvedReference)

    if verifiedID == ""
        return None
    endif

    if DecodeAPIHexFormID(verifiedID) != localID
        return None
    endif

    return resolvedReference

EndFunction

String Function EncodeAPIRuntimeFormID(Form akForm)

    if akForm == None
        return ""
    endif

    Int formID = akForm.GetFormID()

    if formID == 0
        return ""
    endif

    String digits = "0123456789ABCDEF"
    String encoded = ""
    Int remaining = formID
    Int i = 0

    While i < 8

        Int digit = Math.LogicalAnd(remaining, 15)

        encoded = StringUtil.Substring(digits, digit, 1) + encoded

        remaining = Math.RightShift(remaining, 4)

        i += 1

    EndWhile

    return encoded

EndFunction

Bool Function ExecuteSavedRuleAction(PSFAPIActionConfigurationManager akConfig, Int aiID)
    return ExecuteSavedRuleActionCore(akConfig, aiID, "", 0)
EndFunction

Bool Function ExecuteQueuedSavedRuleAction(PSFAPIActionConfigurationManager akConfig, Int aiID, String asToken, Int aiTicket)
    if aiTicket <= 0 || asToken == ""
        return False
    endif
    return ExecuteSavedRuleActionCore(akConfig, aiID, asToken, aiTicket)
EndFunction

Bool Function ExecuteSavedRuleActionCore(PSFAPIActionConfigurationManager akConfig, Int aiID, String asToken, Int aiTicket)
    Int entry = akConfig.GetActionByID(aiID)
    if entry <= 0
        return False
    endif
    JValue.retain(entry)
    Bool result = ExecuteSavedRuleEntryCore(entry, asToken, aiTicket)
    JValue.release(entry)
    return result
EndFunction
Bool Function ExecuteSavedRuleEntry(Int aiEntry)
    return ExecuteSavedRuleEntryCore(aiEntry, "", 0)
EndFunction

Bool Function ExecuteSavedRuleEntryCore(Int aiEntry, String asToken, Int aiTicket)
    if JMap.getInt(aiEntry, "enabled") != 1
        return False
    endif
    String mode = JMap.getStr(aiEntry, "targetMode")
    String targetID = "0"
    if mode == "I"
        targetID = EncodeAPIRuntimeFormID(ResolveSavedAPIActionTarget(aiEntry))
        if targetID == ""
            return False
        endif
    endif
    Int args = JMap.getObj(aiEntry, "arguments")
    Int count = JArray.count(args)
    String encoded = count as String
    Int i = 0
    While i < count
        Int arg = JArray.getObj(args, i)
        String kind = JMap.getStr(arg, "type")
        String value = ""
        if kind == "Int"
            value = JMap.getInt(arg, "intValue") as String
        elseif kind == "Float"
            value = JMap.getFlt(arg, "floatValue") as String
        elseif kind == "Bool"
            value = "False"
            if JMap.getInt(arg, "boolValue") == 1
                value = "True"
            endif
        elseif kind == "String"
            value = JMap.getStr(arg, "stringValue")
        elseif kind == "Spell"

            value = JMap.getStr(arg, "spellValue")

            if !ValidateAPIArgumentValue(kind, value)
                Debug.Trace("[PSF API ACTION] ERROR: Invalid Spell argument at index " + i)
                return False
            endif

        elseif kind == "Form" || kind == "Perk" || kind == "Faction"

            value = JMap.getStr(arg, "formValue")

            if !ValidateAPIArgumentValue(kind, value)
                Debug.Trace("[PSF API ACTION] ERROR: Invalid " + kind + " argument at index " + i)
                return False
            endif

        elseif kind == "Actor" || kind == "ObjectReference"
            Int refMode = JMap.getInt(arg, "referenceMode")
            ObjectReference refValue = None
            if refMode == 1
                refValue = Game.GetPlayer()
            elseif refMode == 2
                refValue = Game.GetCurrentCrosshairRef()
            elseif refMode == 3
                refValue = JMap.getForm(arg, "referenceForm") as ObjectReference
            elseif refMode == 4
                value = "00000000"
            endif
            if refMode != 4
                if refValue == None || (kind == "Actor" && (refValue as Actor) == None)
                    return False
                endif
                value = EncodeAPIRuntimeFormID(refValue)
            endif
        else
            return False
        endif
        if StringUtil.Find(value, "|") >= 0 || (value == "" && i == count - 1)
            return False
        endif
        encoded = encoded + "|" + kind + "|" + value
        i += 1
    EndWhile
    return ExecuteGenericAPIActionCore(mode, JMap.getStr(aiEntry, "script"), JMap.getStr(aiEntry, "function"), targetID, JMap.getStr(aiEntry, "returnType"), encoded, asToken, aiTicket)
EndFunction


; Decode a complete 32-bit runtime FormID.
; Returns 0 for invalid input.
; Negative signed values may represent valid FormIDs.

Int Function DecodeFullRuntimeFormID(String asHex)

    Int hexLength = StringUtil.GetLength(asHex)

    if hexLength < 1 || hexLength > 8
        return 0
    endif

    String upperDigits = "0123456789ABCDEF"
    String lowerDigits = "0123456789abcdef"

    Int result = 0
    Int i = 0

    While i < hexLength

        String character = StringUtil.Substring(asHex, i, 1)
        Int digit = StringUtil.Find(upperDigits, character)

        if digit < 0
            digit = StringUtil.Find(lowerDigits, character)
        endif

        if digit < 0
            return 0
        endif

        if i == 0 && hexLength == 8 && digit >= 8
            digit -= 16
        endif

        result = (result * 16) + digit
        i += 1

    EndWhile

    return result

EndFunction


;==============================================================================
; SHARED PERSISTENT REFERENCE IDENTIFICATION
;==============================================================================

String Function GetPersistentReferencePlugin(ObjectReference akReference)

    if akReference == None
        return ""
    endif

    Int formID = akReference.GetFormID()

    if formID == 0
        return ""
    endif

    Int modIndex = Math.LogicalAnd(Math.RightShift(formID, 24), 255)

    if modIndex == 255
        return ""
    elseif modIndex == 254

        Int lightIndex = Math.LogicalAnd(Math.RightShift(formID, 12), 4095)

        if lightIndex >= Game.GetLightModCount()
            return ""
        endif

        return Game.GetLightModName(lightIndex)

    endif

    if modIndex >= Game.GetModCount()
        return ""
    endif

    return Game.GetModName(modIndex)

EndFunction

String Function GetPersistentReferenceLocalID(ObjectReference akReference)

    if akReference == None
        return ""
    endif

    String pluginName = GetPersistentReferencePlugin(akReference)

    if pluginName == ""
        return ""
    endif

    Int formID = akReference.GetFormID()
    Int modIndex = Math.LogicalAnd(Math.RightShift(formID, 24), 255)
    Int localID = 0

    if modIndex == 254
        localID = Math.LogicalAnd(formID, 4095)
    else
        localID = Math.LogicalAnd(formID, 16777215)
    endif

    if localID <= 0
        return ""
    endif

    Form resolvedForm = Game.GetFormFromFile(localID, pluginName)

    if resolvedForm != akReference
        return ""
    endif

    String digits = "0123456789ABCDEF"
    String encoded = ""
    Int remaining = localID

    While remaining > 0

        Int digit = Math.LogicalAnd(remaining, 15)
        encoded = StringUtil.Substring(digits, digit, 1) + encoded
        remaining = Math.RightShift(remaining, 4)

    EndWhile

    return encoded

EndFunction

Bool Function ValidateAPIArgumentValue(String asKind, String asValue)

    if asKind != "Spell" && asKind != "Form" && asKind != "Perk" && asKind != "Faction" && asKind != "Actor" && asKind != "ObjectReference"
        return True
    endif

    if asValue == ""
        return False
    endif

    Form resolvedForm = None

    if asKind == "Actor" || asKind == "ObjectReference"

        Int referenceID = DecodeFullRuntimeFormID(asValue)

        if referenceID == 0
            return False
        endif

        resolvedForm = Game.GetForm(referenceID)

    else

        Int separator = StringUtil.Find(asValue, ":")
        Int valueLength = StringUtil.GetLength(asValue)

        if separator <= 0 || separator >= valueLength - 1
            return False
        endif

        String pluginName = StringUtil.Substring(asValue, 0, separator)
        String localHex = StringUtil.Substring(asValue, separator + 1)

        Int localID = DecodeAPIHexFormID(localHex)

        if localID <= 0
            return False
        endif

        resolvedForm = Game.GetFormFromFile(localID, pluginName)

    endif

    if resolvedForm == None
        return False
    endif

    if asKind == "Spell"
        return (resolvedForm as Spell) != None
    elseif asKind == "Perk"
        return (resolvedForm as Perk) != None
    elseif asKind == "Faction"
        return (resolvedForm as Faction) != None
    elseif asKind == "Actor"
        return (resolvedForm as Actor) != None
    elseif asKind == "ObjectReference"
        return (resolvedForm as ObjectReference) != None
    endif

    return True

EndFunction


ObjectReference Function ResolveSavedAPIInputTarget(Int aiEntry)

    if aiEntry <= 0
        return None
    endif

    if JMap.getStr(aiEntry, "targetMode") != "I"
        return None
    endif

    String apiScriptName = JMap.getStr(aiEntry, "script")

    if apiScriptName != "Actor" && apiScriptName != "ObjectReference"
        return None
    endif

    String pluginName = JMap.getStr(aiEntry, "targetPlugin")

    if JMap.hasKey(aiEntry, "targetPlugin")

        if JMap.valueType(aiEntry, "targetPlugin") != 6 || pluginName == ""
            return None
        endif

        return ResolveSavedAPIActionTarget(aiEntry) as ObjectReference

    endif

    ; Legacy Inputs only supported Actor instance targets.
    ; Preserve the original runtime FormID resolution behaviour.

    String hexID = JMap.getStr(aiEntry, "targetFormID")
    Int legacyID = DecodeFullRuntimeFormID(hexID)

    if legacyID <= 0
        return None
    endif

    return Game.GetForm(legacyID) as Actor

EndFunction


; ARGUS NATIVE RUNTIME RULE INDEX

Bool Function RebuildRuntimeRuleIndex(String asToken, String[] asBooleanNamespaces, String[] asNumericNamespaces) Global Native

Int[] Function GetMatchingRuleIndices(String asToken, String asNamespace, Bool abNumeric) Global Native

Function InvalidateRuntimeRuleIndex() Global Native
