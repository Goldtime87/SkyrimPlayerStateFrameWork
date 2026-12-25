Scriptname PSFAPIAdapter extends PSFAdapter

Bool _startupRegistrationInProgress = False

String _pollingStartupSession = ""

;==============================================================================
; Player State Framework (PSF)
;
; Generic API Adapter
;
; Generic API execution, state discovery, and StateStore publication.
; Bounded batch polling: configurable 1-32 outstanding requests.
;==============================================================================

;==============================================================================
; SETTINGS
;==============================================================================

Int Property MaxAPIEntries = 100 AutoReadOnly

Float Property UpdateInterval = 1.0 Auto

PSFAPIConfigurationManager _configurationManager
PSFAPIExecutionManager _executionManager

; Runtime-only request scheduling. Configuration remains authoritative.
Int _pendingRequest = 0
Int _pendingEntryID = 0
Int _pendingConfigurationRevision = -1
Int _pendingCatalogueRevision = -1
Float _pendingStarted = 0.0
Int[] _batchRequests
Int[] _batchEntries
Int[] _batchConfig
Int[] _batchCatalogue
Float[] _batchStarted
Int _pollingCapacity = 1
Int[] _scheduleIDs
Int[] _schedulePriorities
Float[] _scheduleIntervals
Bool[] _stablePayload
Float[] _nextPollAt
Int _nextEntryIndex = 0
String _runtimeSessionID = ""
String _globalSeedHookSession = ""

; Static validation cache, indexed by runtime schedule slot.
Bool[] _staticValidated
; Prepared payload cache; contains no game result or object reference.
String[] _preparedPayloads
Int[] _preparedTargetIDs
; 0 = not classified, 1 = primitive-only, -1 = reference/form arguments
Int[] _preparedCacheModes
Int _staticCacheConfigurationRevision = -1
Int _staticCacheCatalogueRevision = -1
;==============================================================================
; LIFECYCLE
;==============================================================================

Event OnInit()

    Debug.Trace("[PSF] API Adapter starting.")

    EnsurePollingStartup()

EndEvent

Event OnUpdate()

    if !IsRunning()
        return
    endif

    if _startupRegistrationInProgress
        return
    endif

    if !IsRegistered()
        RegisterSelf()
        RegisterForSingleUpdate(1.0)
        return
    endif

    if !IsInitialized()
        Initialize()
        RegisterForSingleUpdate(1.0)
        return
    endif

    ; Process all configured API inputs through the shared scheduler.
    PSFLogging.SetCategoryEnabled(7, True)
    Float perfStart = Utility.GetCurrentRealTime()
    ProcessAPIEntries()
    Float perfElapsed = Utility.GetCurrentRealTime() - perfStart
    PSFLogging.WriteLog(7, "[PSF POLL PERF] Processing=" + perfElapsed + " Scheduler=" + 0.1 + " Start=" + perfStart)

    ; Schedule the next runtime update.
    RegisterForSingleUpdate(0.1)

EndEvent




;==============================================================================
; INITIALIZATION
;==============================================================================

Function Initialize()

    if IsInitialized()
        return
    endif

    ; Verify ServiceHub
    if ServiceHub == None
        Debug.Trace("[PSF] API Adapter: ServiceHub unavailable.")
        return
    endif

    if !ServiceHub.IsInitialized()
        Debug.Trace("[PSF] API Adapter: ServiceHub not initialized.")
        return
    endif

    ; Retrieve API Configuration Manager
    _configurationManager = ServiceHub.GetAPIConfigurationManager()

    if _configurationManager == None
        Debug.Trace("[PSF] API Adapter: Configuration Manager unavailable.")
        return
    endif

    if !_configurationManager.IsInitialized()
        Debug.Trace("[PSF] API Adapter: Configuration Manager not initialized.")
        return
    endif

    Debug.Trace("[PSF] API Adapter: Configuration Manager connected.")

    ; Retrieve API Execution Manager
    _executionManager = ServiceHub.GetAPIExecutionManager()

    if _executionManager == None
        Debug.Trace("[PSF] API Adapter: Execution Manager unavailable.")
        return
    endif

    if !_executionManager.IsInitialized()
        Debug.Trace("[PSF] API Adapter: Execution Manager not initialized.")
        return
    endif

    Debug.Trace("[PSF] API Adapter: Execution Manager connected.")

    ; Initialize runtime schedule without changing persistent configuration.
    ; Papyrus arrays should be checked by truthiness, not compared to None.
    ; Comparing an Int[] to None can emit "Cannot cast from None to Int[]".
    if !_scheduleIDs
        _scheduleIDs = new Int[100]
    endif
    if !_nextPollAt
        _nextPollAt = new Float[100]
    endif

    ; Initialize the base adapter only after dependencies are ready.
    parent.Initialize()

    Debug.Trace("[PSF] API Adapter initialized.")

EndFunction


;==============================================================================
; ADAPTER INFORMATION
;==============================================================================

String Function GetAdapterID()

    return "psf.api"

EndFunction


String Function GetAdapterName()

    return "API Adapter"

EndFunction


Int Function GetAdapterVersion()

    return 1

EndFunction


;==============================================================================
; CONFIGURED ADAPTER DISCOVERY HELPERS
;==============================================================================

; aiType:
;   0 = Boolean
;   1 = Numeric (Int or Float)

Int Function GetConfiguredAdapterCount(Int aiType)

    if _configurationManager == None

        return 0

    endif

    if !_configurationManager.IsInitialized()

        return 0

    endif


    Int matchedCount = 0

    Int adapterCount = _configurationManager.GetAdapterCount()

    Int i = 0


    While i < adapterCount

        Int adapter = _configurationManager.GetAdapterByIndex(i)


        if adapter

                String adapterReturnType = JMap.getStr(adapter, "returnType")


                if aiType == 0

                    if adapterReturnType == "Bool"

                        matchedCount += 1

                    endif

                elseif aiType == 1

                    if adapterReturnType == "Int" || adapterReturnType == "Float"

                        matchedCount += 1

                    endif

                endif

            endif



        i += 1

    EndWhile


    return matchedCount

EndFunction


;==============================================================================
; GET CONFIGURED ADAPTER BY DISCOVERY INDEX
;==============================================================================

Int Function GetConfiguredAdapterByTypeIndex(Int aiType, Int aiIndex)

    if aiIndex < 0 || _configurationManager == None

        return 0

    endif

    if !_configurationManager.IsInitialized()

        return 0

    endif


    Int matchedIndex = 0

    Int adapterCount = _configurationManager.GetAdapterCount()

    Int i = 0


    While i < adapterCount

        Int adapter = _configurationManager.GetAdapterByIndex(i)


        if adapter

                String adapterReturnType = JMap.getStr(adapter, "returnType")

                Bool typeMatch = False


                if aiType == 0

                    if adapterReturnType == "Bool"

                        typeMatch = True

                    endif

                elseif aiType == 1

                    if adapterReturnType == "Int" || adapterReturnType == "Float"

                        typeMatch = True

                    endif

                endif


                if typeMatch

                    if matchedIndex == aiIndex

                        return adapter

                    endif

                    matchedIndex += 1

                endif

            endif



        i += 1

    EndWhile


    return 0

EndFunction

;==============================================================================
; BOOLEAN STATE CONTRACT
; Saved Bool entries are discoverable regardless of execution status.
; Runtime values will be populated by the API execution loop.
;==============================================================================

Int Function GetStateCount()
    return GetConfiguredAdapterCount(0)
EndFunction

String Function GetStateNamespace(Int aiIndex)
    Int entry = GetConfiguredAdapterByTypeIndex(0, aiIndex)
    if entry
        return JMap.getStr(entry, "namespace")
    endif
    return ""
EndFunction

String Function GetStateName(Int aiIndex)
    Int entry = GetConfiguredAdapterByTypeIndex(0, aiIndex)
    if entry
        return JMap.getStr(entry, "name")
    endif
    return ""
EndFunction

Bool Function GetStateValue(Int aiIndex)
    Int entry = GetConfiguredAdapterByTypeIndex(0, aiIndex)
    if entry && ServiceHub != None
        PSFRegistry registry = ServiceHub.GetRegistry()
        PSFStateStore store = ServiceHub.GetStateStore()
        if registry != None && store != None
            Int stateID = registry.GetStateID(JMap.getStr(entry, "namespace"))
            if stateID > 0
                return store.GetCurrentState(stateID)
            endif
        endif
    endif
    return False
EndFunction


;==============================================================================
; NUMERIC VALUE CONTRACT
;==============================================================================

Int Function GetValueCount()

    return GetConfiguredAdapterCount(1)

EndFunction


String Function GetValueNamespace(Int aiIndex)

    Int adapter = GetConfiguredAdapterByTypeIndex(1, aiIndex)

    if adapter

        return JMap.getStr(adapter, "namespace")

    endif

    return ""

EndFunction


String Function GetValueName(Int aiIndex)

    Int adapter = GetConfiguredAdapterByTypeIndex(1, aiIndex)

    if adapter

        return JMap.getStr(adapter, "name")

    endif

    return ""

EndFunction


String Function GetValueType(Int aiIndex)

    Int adapter = GetConfiguredAdapterByTypeIndex(1, aiIndex)

    if adapter

        return "Float"

    endif

    return ""

EndFunction


Float Function GetNumericValue(Int aiIndex)
    Int entry = GetConfiguredAdapterByTypeIndex(1, aiIndex)
    if entry && ServiceHub != None
        PSFStateStore store = ServiceHub.GetStateStore()
        if store != None
            return store.GetNumericState(JMap.getStr(entry, "namespace"))
        endif
    endif
    return 0.0
EndFunction


;==============================================================================
; GENERIC API RUNTIME
;==============================================================================

; Native payload arguments: count|type|value|type|value ...
; Unsupported or unsafe values fail closed rather than dispatch malformed calls.
String Function EncodeAPIArguments(Int aiArguments)
    if !JValue.isArray(aiArguments)
        return ""
    endif
    Int count = JArray.count(aiArguments)
    String encoded = count as String
    Int i = 0
    While i < count
        Int argument = JArray.getObj(aiArguments, i)
        String kind = JMap.getStr(argument, "type")
        String value = ""
        if kind == "Int"
            value = JMap.getInt(argument, "intValue") as String
        elseif kind == "Float"
            value = JMap.getFlt(argument, "floatValue") as String
        elseif kind == "Bool"
            value = JMap.getInt(argument, "boolValue") as String
        elseif kind == "String"
            value = JMap.getStr(argument, "stringValue")
        elseif kind == "Spell"
            value = JMap.getStr(argument, "spellValue")
        elseif kind == "Form" || kind == "Perk" || kind == "Faction"
            value = JMap.getStr(argument, "formValue")
            if value == ""
                return ""
            endif
        elseif kind == "Actor" || kind == "ObjectReference"
            value = JMap.getStr(argument, "referenceValue")
            if value == ""
                return ""
            endif
        else
            return ""
        endif
        if !ValidateAPIArgumentValue(kind, value)
            Debug.Trace("[PSF API SAFETY] Invalid argument at index " + i + ": " + kind + " = " + value)
            return ""
        endif

        ; The native wire protocol has no escaping for pipe separators.
        if StringUtil.Find(value, "|") >= 0
            return ""
        endif
        encoded = encoded + "|" + kind + "|" + value
        i += 1
    EndWhile
    return encoded
EndFunction

; Only primitive arguments are eligible in this first optimisation.
; Form and reference arguments retain their existing validation every poll.
Bool Function CanCachePreparedArguments(Int aiArguments)
    if !JValue.isArray(aiArguments)
        return False
    endif

    Int count = JArray.count(aiArguments)
    Int i = 0
    While i < count
        Int argument = JArray.getObj(aiArguments, i)
        String kind = JMap.getStr(argument, "type")
        if kind != "Int" && kind != "Float" && kind != "Bool" && kind != "String"
            return False
        endif
        i += 1
    EndWhile
    return True
EndFunction

Int Function GetScheduleSlot(Int aiEntryID)
    if aiEntryID <= 0
        return -1
    endif
    if !_scheduleIDs
        _scheduleIDs = new Int[100]
    endif
    if !_nextPollAt
        _nextPollAt = new Float[100]
    endif
    Int i = 0
    While i < _scheduleIDs.Length
        if _scheduleIDs[i] == aiEntryID
            return i
        endif
        i += 1
    EndWhile
    i = 0
    While i < _scheduleIDs.Length
        if _scheduleIDs[i] == 0
            _scheduleIDs[i] = aiEntryID
            return i
        endif
        i += 1
    EndWhile
    return -1
EndFunction

Function PublishAPIResult(Int aiEntry, Int aiRequest)
    if ServiceHub == None
        return
    endif
    PSFRegistry registry = ServiceHub.GetRegistry()
    PSFStateStore store = ServiceHub.GetStateStore()
    if registry == None || store == None
        return
    endif
    String namespace = JMap.getStr(aiEntry, "namespace")
    String kind = JMap.getStr(aiEntry, "returnType")
    if kind == "Bool"
        Int stateID = registry.GetStateID(namespace)
        if stateID <= 0
            Debug.Trace("[PSF API] Boolean state not registered: " + namespace)
            return
        endif
        store.SetState(stateID, PSFAPIExecutionManager.GetAPIRequestBoolResult(aiRequest))
    elseif kind == "Int"
        store.SetNumericState(namespace, PSFAPIExecutionManager.GetAPIRequestIntResult(aiRequest) as Float)
    elseif kind == "Float"
        store.SetNumericState(namespace, PSFAPIExecutionManager.GetAPIRequestFloatResult(aiRequest))
    endif
EndFunction

Bool Function EnsureRuntimeSession()

    String currentSession = PSFAPIExecutionManager.GetRuntimeSessionID()

    if currentSession == ""
        return False
    endif

    if currentSession != _runtimeSessionID

        Debug.Trace("[PSF API SESSION] Runtime session changed.")
        Debug.Trace("[PSF API SESSION] Previous=" + _runtimeSessionID + " Current=" + currentSession)
        Debug.Trace("[PSF API SESSION] Discarding pending request=" + _pendingRequest + " Entry=" + _pendingEntryID)

        ; Never release a request ID belonging to an older session.
        _pendingRequest = 0
        _pendingEntryID = 0
        _pendingStarted = 0.0
        _pendingConfigurationRevision = -1
        _pendingCatalogueRevision = -1

        ResetBatchSlots()

        ResetHotkeyRuntime()

        ; Polling timestamps are only valid within their original session.
        _scheduleIDs = new Int[100]
        _nextPollAt = new Float[100]
        _nextEntryIndex = 0

        _staticCacheConfigurationRevision = -1
        _staticCacheCatalogueRevision = -1

        _runtimeSessionID = currentSession

        Debug.Trace("[PSF API SESSION] Scheduler reset complete.")

    endif

    ; 146.2D3: migrate rules once on session change, even with zero API inputs.
    ; Failure does not stop input polling; only the rule execution path is gated.
    if ServiceHub != None
        if _globalSeedHookSession != currentSession
            PSFMCMData rcData = ServiceHub.GetMCMData()
            if rcData == None || !rcData.RCBindServices(ServiceHub, Self, currentSession)
                return False
            endif
        endif
        PSFRuleManager globalRules = ServiceHub.GetRuleManager()
        if globalRules != None
            if (_globalSeedHookSession != currentSession || globalRules.NeedsGlobalRuleRuntimeRefresh()) && globalRules.PrepareGlobalRuleSession()
                _globalSeedHookSession = currentSession
                globalRules.UpdateExecutionScheduler()
            endif
        endif
    endif

    if !_batchRequests
        ; Migration from the single-request scheduler in the same session.
        if _pendingRequest > 0
            PSFAPIExecutionManager.AbandonAPIRequest(_pendingRequest)
            _pendingRequest = 0
        endif
        ResetBatchSlots()
    endif
    if _batchRequests.Length == 8
        ; Preserve outstanding requests during same-session migration.
        Int[] oldRequests = _batchRequests
        Int[] oldEntries = _batchEntries
        Int[] oldConfig = _batchConfig
        Int[] oldCatalogue = _batchCatalogue
        Float[] oldStarted = _batchStarted
        ResetBatchSlots()
        Int i = 0
        while i < 8
            _batchRequests[i] = oldRequests[i]
            _batchEntries[i] = oldEntries[i]
            _batchConfig[i] = oldConfig[i]
            _batchCatalogue[i] = oldCatalogue[i]
            _batchStarted[i] = oldStarted[i]
            i += 1
        endwhile
    endif
    return True

EndFunction

Int Function GetPollingCapacity()
    if _configurationManager != None
        return _configurationManager.GetPollingCapacity()
    endif
    return 8
EndFunction

Bool Function SetPollingCapacity(Int aiCapacity)
    if _configurationManager == None
        return False
    endif
    return _configurationManager.SetPollingCapacity(aiCapacity)
EndFunction

Function ResetBatchSlots()
    _batchRequests = new Int[32]
    _batchEntries = new Int[32]
    _batchConfig = new Int[32]
    _batchCatalogue = new Int[32]
    _batchStarted = new Float[32]
EndFunction

Bool Function HasPendingBatchEntry(Int aiID)
    Int i = 0
    while i < 32
        if _batchRequests[i] > 0 && _batchEntries[i] == aiID
            return True
        endif
        i += 1
    endwhile
    return False
EndFunction

Function ProcessAPIEntries()
    if _configurationManager == None || _executionManager == None
        return
    endif

    ; Recover session-local state before accessing pending native requests.
    if !EnsureRuntimeSession()
        return
    endif

    if ServiceHub == None
        return
    endif

    PSFAPIManager pollingMetadata = ServiceHub.GetAPIManager()

    if pollingMetadata == None
        return
    endif

    Int configurationRevision = _configurationManager.GetConfigurationRevision()
    Int catalogueRevision = pollingMetadata.GetCatalogueRevision()

    if configurationRevision < 0 || catalogueRevision < 0
        return
    endif

    Float now = Utility.GetCurrentRealTime()
    Float profPublish = 0.0

    Int[] statuses = PSFAPIExecutionManager.GetPollingBatchStatus(_batchRequests, _runtimeSessionID)
    if statuses.Length != 32
        return
    endif
    Int bi = 0
    Int collected = 0
    Int freeCount = 0
    while bi < 32
        Int finished = _batchRequests[bi]
        if finished > 0
            if statuses[bi] == 0
                ; Keep timed-out calls tracked until completion or session reset.
                ; Other slots remain usable; do not retry a potentially running call.
                if _batchStarted[bi] > 0.0 && now - _batchStarted[bi] > 15.0
                    Debug.Trace("[PSF API] Batch request timed out; slot retained. ID=" + finished)
                    _batchStarted[bi] = -1.0
                endif
            else
                if statuses[bi] == 1 && _batchStarted[bi] >= 0.0 && _batchConfig[bi] == configurationRevision && _batchCatalogue[bi] == catalogueRevision
                    Int entry = _configurationManager.GetAdapterByID(_batchEntries[bi])
                    if entry && JMap.getInt(entry, "enabled") == 1 && ArePollingRevisionsCurrent(configurationRevision, catalogueRevision, pollingMetadata)
                        if PSFAPIExecutionManager.GetAPIRequestResultType(finished) == JMap.getStr(entry, "returnType")
                            Float publishStart = Utility.GetCurrentRealTime()
                            PublishAPIResult(entry, finished)
                            profPublish += Utility.GetCurrentRealTime() - publishStart
                        endif
                    endif
                endif
                PSFAPIExecutionManager.ReleaseAPIRequest(finished)
                _batchRequests[bi] = 0
                _batchEntries[bi] = 0
                collected += 1
            endif
        endif
        if _batchRequests[bi] == 0
            _batchEntries[bi] = 0
            freeCount += 1
        endif
        bi += 1
    endwhile
    Int outstanding = 32 - freeCount
    Int capacity = GetPollingCapacity()
    freeCount = capacity - outstanding
    if freeCount <= 0
        return
    endif
    String[] payloads = new String[32]
    Int[] entryIDs = new Int[32]
    Int[] scheduleSlots = new Int[32]
    Int prepared = 0
    Int stableHits = 0

    Float profPreviousDone = Utility.GetCurrentRealTime()

    if !PSFAPIExecutionManager.BridgeIsReady()
        return
    endif
    ; Rebuild runtime slots when the authoritative configuration changes.
    if !_schedulePriorities || !_scheduleIntervals || !_stablePayload || !_staticValidated || !_preparedPayloads || !_preparedTargetIDs || !_preparedCacheModes || _staticCacheConfigurationRevision != configurationRevision || _staticCacheCatalogueRevision != catalogueRevision

        _staticValidated = new Bool[100]
        _preparedPayloads = new String[100]
        _preparedTargetIDs = new Int[100]
        _preparedCacheModes = new Int[100]
        _scheduleIDs = new Int[100]
        _nextPollAt = new Float[100]
        _nextEntryIndex = 0

        UnregisterForAllKeys()
        _hotkeyEntryIDs = new Int[100]
        _hotkeyCodes = new Int[100]
        _hotkeyEdges = new Int[100]
        _hotkeyPending = new Int[100]

        _schedulePriorities = new Int[100]
        _scheduleIntervals = new Float[100]
        _stablePayload = new Bool[100]
        Int scan = 0
        Int totalEntries = _configurationManager.GetAdapterCount()
        while scan < totalEntries && scan < 100
            Int savedEntry = _configurationManager.GetAdapterByIndex(scan)
            if savedEntry && JMap.getInt(savedEntry, "enabled") == 1
                String savedKind = JMap.getStr(savedEntry, "returnType")
                if savedKind == "Bool" || savedKind == "Int" || savedKind == "Float"
                    Int savedID = JMap.getInt(savedEntry, "id")
                    Int triggerMode = _configurationManager.GetAdapterTriggerMode(savedEntry)

                    if triggerMode == 1
                        _hotkeyEntryIDs[scan] = savedID
                        _hotkeyCodes[scan] = _configurationManager.GetAdapterTriggerKey(savedEntry)
                        _hotkeyEdges[scan] = _configurationManager.GetAdapterTriggerEdge(savedEntry)
                        _scheduleIDs[scan] = 0
                    else
                        _scheduleIDs[scan] = savedID
                    endif
                    _schedulePriorities[scan] = _configurationManager.GetAdapterPollingPriority(savedEntry)
                    Float savedInterval = JMap.getFlt(savedEntry, "updateInterval")
                    if savedInterval < 0.1
                        savedInterval = 0.1
                    endif
                    _scheduleIntervals[scan] = savedInterval
                    ; Primitive-only arguments and session-stable target identities.
                    ; Native dispatch still resolves the runtime FormID every time.
                    String savedMode = JMap.getStr(savedEntry, "targetMode")
                    if savedMode == "G" || (savedMode == "I" && JMap.getStr(savedEntry, "targetPlugin") != "")
                        _stablePayload[scan] = CanCachePreparedArguments(JMap.getObj(savedEntry, "arguments"))
                    endif
                endif
            endif
            scan += 1
        endwhile
        if !ArePollingRevisionsCurrent(configurationRevision, catalogueRevision, pollingMetadata)
            _staticCacheConfigurationRevision = -1
            return
        endif
        _staticCacheConfigurationRevision = configurationRevision
        _staticCacheCatalogueRevision = catalogueRevision

        RegisterConfiguredHotkeys()
        Debug.Trace("[PSF API CACHE] Static validation cache reset.")

    endif

    ActivatePendingHotkeys(now)

    ; Native selector ranks cached due times and excludes all pending entry IDs.
    Int[] selected = PSFAPIExecutionManager.SelectPollingSlots(_scheduleIDs, _nextPollAt, _schedulePriorities, _batchEntries, now, capacity, _runtimeSessionID)
    if selected.Length != 32
        return
    endif
    Int pick = 0
    while pick < freeCount && selected[pick] > 0
        Int slot = selected[pick] - 1
        Int entryID = _scheduleIDs[slot]
        if _hotkeyEntryIDs[slot] > 0
            _nextPollAt[slot] = now + 0.1
        else
            _nextPollAt[slot] = now + _scheduleIntervals[slot]
        endif
        String preparedPayload = ""
        if _stablePayload[slot] && _staticValidated[slot] && _preparedPayloads[slot] != ""
            preparedPayload = _preparedPayloads[slot]
            stableHits += 1
        else
            Int candidate = _configurationManager.GetAdapterByIndex(slot)
            if candidate && JMap.getInt(candidate, "id") == entryID && JMap.getInt(candidate, "enabled") == 1
                String kind = JMap.getStr(candidate, "returnType")
                String arguments = ""
                String payload = ""
                Bool cacheHit = _staticValidated[slot]
                Bool payloadHit = False
                Int runtimeTargetFormID = 0
                String runtimeTargetMode = JMap.getStr(candidate, "targetMode")
                ObjectReference runtimeTarget = None

                ; Resolve once per poll. Validation uses exactly this reference.
                if runtimeTargetMode == "I"
                    runtimeTarget = _executionManager.ResolveSavedAPIInputTarget(candidate)
                endif

                String validationError = ValidateRuntimeAPIEntryResolved(candidate, cacheHit, runtimeTarget, True)


                if validationError == ""
                    _staticValidated[slot] = True

                    if _preparedCacheModes[slot] == 0
                        if CanCachePreparedArguments(JMap.getObj(candidate, "arguments"))
                            _preparedCacheModes[slot] = 1
                        else
                            _preparedCacheModes[slot] = -1
                        endif
                    endif

                    if _preparedCacheModes[slot] == 1
                        if runtimeTargetMode == "I" && runtimeTarget != None
                            runtimeTargetFormID = runtimeTarget.GetFormID()
                        endif

                        ; Instance targets must have a nonzero current FormID.
                        if runtimeTargetMode == "G" || runtimeTargetFormID != 0
                            if _preparedPayloads[slot] != "" && _preparedTargetIDs[slot] == runtimeTargetFormID
                                payload = _preparedPayloads[slot]
                                payloadHit = True
                            endif
                        endif
                    endif

                    if !payloadHit
                        arguments = EncodeAPIArguments(JMap.getObj(candidate, "arguments"))
                    endif
                else
                    Debug.Trace("[PSF API SAFETY] Blocked entry " + entryID + ": " + validationError)
                    _nextPollAt[slot] = now + 30.0
                endif

                String runtimeTargetID = "0"

                if !payloadHit && arguments != ""
                    if runtimeTargetMode == "I"
                        runtimeTargetID = ""
                        if runtimeTarget != None
                            runtimeTargetID = _executionManager.EncodeAPIRuntimeFormID(runtimeTarget)
                        endif
                        if runtimeTargetID == ""
                            Debug.Trace("[PSF API SAFETY] Could not resolve runtime target for entry " + entryID)
                            _nextPollAt[slot] = now + 30.0
                        endif
                    elseif runtimeTargetMode != "G"
                        runtimeTargetID = ""
                        Debug.Trace("[PSF API SAFETY] Invalid invocation mode for entry " + entryID)
                        _nextPollAt[slot] = now + 30.0
                    endif
                endif


                if !payloadHit && arguments != "" && runtimeTargetID != ""
                    payload = _executionManager.BuildGenericAPIPayload( \
                        runtimeTargetMode, \
                        JMap.getStr(candidate, "script"), \
                        JMap.getStr(candidate, "function"), \
                        runtimeTargetID, kind, arguments)
                endif


                if payload != ""
                    if !ArePollingRevisionsCurrent(configurationRevision, catalogueRevision, pollingMetadata)
                        return
                    endif
                    if !payloadHit && _preparedCacheModes[slot] == 1
                        if runtimeTargetMode == "G" || runtimeTargetFormID != 0
                            _preparedTargetIDs[slot] = runtimeTargetFormID
                            _preparedPayloads[slot] = payload
                        endif
                    endif
                    preparedPayload = payload
                endif
            endif
        endif
        if preparedPayload != ""
            payloads[prepared] = preparedPayload
            entryIDs[prepared] = entryID
            scheduleSlots[prepared] = slot
            prepared += 1
        endif
        pick += 1
    endwhile
    if prepared > 0 && ArePollingRevisionsCurrent(configurationRevision, catalogueRevision, pollingMetadata)
        Float dispatchStart = Utility.GetCurrentRealTime()
        Int[] ids = PSFAPIExecutionManager.BeginPollingBatch(payloads, _runtimeSessionID)
        if ids.Length != 32
            Debug.Trace("[PSF API] Unexpected batch result length.")
            return
        endif
        Int j = 0
        Int accepted = 0
        bi = 0
        while j < prepared
            if ids[j] > 0
                while _batchRequests[bi] > 0
                    bi += 1
                endwhile
                Int hotkeySlot = scheduleSlots[j]

                if _hotkeyEntryIDs[hotkeySlot] > 0

                    if _hotkeyPending[hotkeySlot] > 0
                        _hotkeyPending[hotkeySlot] = _hotkeyPending[hotkeySlot] - 1
                    endif

                    _scheduleIDs[hotkeySlot] = 0

                    PSFLogging.WriteLog(7, "[ARGUS HOTKEY] Dispatched Entry=" + entryIDs[j] + " Request=" + ids[j] + " Remaining=" + _hotkeyPending[hotkeySlot])

                endif

                _batchRequests[bi] = ids[j]
                _batchEntries[bi] = entryIDs[j]
                _batchConfig[bi] = configurationRevision
                _batchCatalogue[bi] = catalogueRevision
                _batchStarted[bi] = dispatchStart
                accepted += 1
                bi += 1
            else
                _preparedPayloads[scheduleSlots[j]] = ""
                _staticValidated[scheduleSlots[j]] = False
            endif
            j += 1
        endwhile
        PSFLogging.WriteLog(7, "[PSF POLL BATCH] Prepared=" + prepared + " Accepted=" + accepted + " Collected=" + collected + " Outstanding=" + (outstanding + accepted) + " CacheHits=" + stableHits + " Capacity=" + capacity + " Prepare=" + (dispatchStart - profPreviousDone) + " Publish=" + profPublish + " Total=" + (Utility.GetCurrentRealTime() - now))
    elseif collected > 0
        PSFLogging.WriteLog(7, "[PSF POLL BATCH] Prepared=0 Accepted=0 Collected=" + collected + " Outstanding=" + outstanding + " Publish=" + profPublish + " Total=" + (Utility.GetCurrentRealTime() - now))
    endif

EndFunction

;==============================================================================
; DIAGNOSTICS
;==============================================================================

Function DumpAPIAdapter()

    Debug.Trace("[PSF] ========================================")
    Debug.Trace("[PSF] API Adapter")
    Debug.Trace("[PSF] Adapter ID = " + GetAdapterID())
    Debug.Trace("[PSF] Adapter Name = " + GetAdapterName())
    Debug.Trace("[PSF] Adapter Version = " + GetAdapterVersion())
    Debug.Trace("[PSF] Initialized = " + IsInitialized())
    Debug.Trace("[PSF] Registered = " + IsRegistered())
    Debug.Trace("[PSF] Maximum API Entries = " + MaxAPIEntries)
    Debug.Trace("[PSF] ========================================")

EndFunction



;==============================================================================
; END
;==============================================================================

;==============================================================================
; RUNTIME API INPUT VALIDATION
;==============================================================================

String Function ValidateRuntimeAPIEntry(Int aiEntry, Bool abStaticAlreadyValidated = False)
    return ValidateRuntimeAPIEntryResolved(aiEntry, abStaticAlreadyValidated, None, False)
EndFunction

String Function ValidateRuntimeAPIEntryResolved(Int aiEntry, Bool abStaticAlreadyValidated, ObjectReference akResolvedTarget, Bool abTargetAlreadyResolved)

    if aiEntry <= 0 || ServiceHub == None
        return "Invalid entry or unavailable ServiceHub"
    endif

    String apiScriptName = JMap.getStr(aiEntry, "script")
    String targetMode = JMap.getStr(aiEntry, "targetMode")

    ; Static validation is reusable until the configuration or catalogue changes.
    if !abStaticAlreadyValidated && RequiresLiveInputSignature(aiEntry, ServiceHub.GetAPIManager())

        String liveError = ValidateLiveInputSignature(aiEntry)

        if liveError != ""
            return liveError
        endif

    elseif !abStaticAlreadyValidated

        PSFAPIManager metadata = ServiceHub.GetAPIManager()

        if metadata == None
            return "API metadata unavailable"
        endif

        if !metadata.IsReady()
            return "API metadata not ready"
        endif

        String functionName = JMap.getStr(aiEntry, "function")
        String returnType = JMap.getStr(aiEntry, "returnType")
        String targetID = JMap.getStr(aiEntry, "targetFormID")

        Int scriptObject = metadata.FindScript(apiScriptName)

        if scriptObject <= 0
            return "Script not found"
        endif

        Int functionObject = metadata.FindFunction(scriptObject, functionName)

        if functionObject <= 0
            return "Function not found"
        endif

        String eligibilityError = metadata.GetRuntimeAPIEligibilityError(apiScriptName, functionObject)
        if eligibilityError != ""
            return eligibilityError
        endif

        if returnType != "Bool" && returnType != "Int" && returnType != "Float"
            return "Unsupported return type"
        endif

        if metadata.GetFunctionReturnType(functionObject) != returnType
            return "Return type mismatch"
        endif

        Int globalFlag = JMap.getInt(functionObject, "global", -1)

        if globalFlag != 0 && globalFlag != 1
            return "Missing or invalid invocation metadata"
        endif

        if metadata.IsFunctionGlobal(functionObject)

            if targetMode != "G"
                return "Global invocation required"
            endif

            if targetID != "0" || JMap.hasKey(aiEntry, "targetPlugin")
                return "Unexpected global target"
            endif

        else

            if targetMode != "I"
                return "Instance invocation required"
            endif

        endif

        Int argumentArray = JMap.getObj(aiEntry, "arguments")
        Int expectedCount = metadata.GetParameterCount(functionObject)
        Int actualCount = 0

        if argumentArray > 0
            actualCount = JValue.count(argumentArray)
        endif

        if actualCount != expectedCount
            return "Argument count mismatch"
        endif

        Int argIndex = 0

        While argIndex < expectedCount

            Int parameterObject = metadata.GetParameterByIndex(functionObject, argIndex)
            Int argumentObject = JArray.getObj(argumentArray, argIndex)

            if parameterObject <= 0 || argumentObject <= 0
                return "Invalid argument metadata"
            endif

            String expectedType = metadata.GetParameterType(parameterObject)
            String actualType = JMap.getStr(argumentObject, "type")

            if expectedType == "" || expectedType != actualType
                return "Argument type mismatch at index " + argIndex
            endif

            argIndex += 1

        EndWhile

    endif

    ; Dynamic target checks remain mandatory on every execution.
    if targetMode == "I"

        if _executionManager == None
            return "API Execution Manager unavailable"
        endif

        ObjectReference targetReference = akResolvedTarget
        if !abTargetAlreadyResolved
            targetReference = _executionManager.ResolveSavedAPIInputTarget(aiEntry)
        endif

        if targetReference == None
            return "Missing or invalid instance target"
        endif

        if apiScriptName == "Actor"

            if (targetReference as Actor) == None
                return "Target is not a valid Actor"
            endif

        elseif apiScriptName != "ObjectReference"

            return "Unsupported instance target type"

        endif

    elseif targetMode != "G"

        return "Invalid invocation mode"

    endif

    return ""

EndFunction


Bool Function ValidateAPIArgumentValue(String asKind, String asValue)

    if asKind != "Spell" && asKind != "Form" && asKind != "Perk" && asKind != "Faction" && asKind != "Actor" && asKind != "ObjectReference"
        return True
    endif

    if _executionManager == None
        return False
    endif

    return _executionManager.ValidateAPIArgumentValue(asKind, asValue)

EndFunction

; Verify that a prepared request still belongs to the current configuration.
Bool Function ArePollingRevisionsCurrent(Int aiConfigurationRevision, Int aiCatalogueRevision, PSFAPIManager akMetadata)

    if _configurationManager == None || akMetadata == None
        return False
    endif

    if aiConfigurationRevision < 0 || aiCatalogueRevision < 0
        return False
    endif

    if _configurationManager.GetConfigurationRevision() != aiConfigurationRevision
        return False
    endif

    if akMetadata.GetCatalogueRevision() != aiCatalogueRevision
        return False
    endif

    String currentSession = PSFAPIExecutionManager.GetRuntimeSessionID()

    return currentSession != "" && currentSession == _runtimeSessionID

EndFunction


; ARGUS HOTKEY RUNTIME STORAGE

Int[] _hotkeyEntryIDs
Int[] _hotkeyCodes
Int[] _hotkeyEdges
Int[] _hotkeyPending


; ARGUS HOTKEY REGISTRATION

Function RegisterConfiguredHotkeys()

    if !_hotkeyEntryIDs || !_hotkeyCodes
        return
    endif

    Int i = 0

    while i < _hotkeyEntryIDs.Length

        if _hotkeyEntryIDs[i] > 0

            Int keyCode = _hotkeyCodes[i]

            if keyCode >= 1 && keyCode <= 281

                RegisterForKey(keyCode)

                PSFLogging.WriteLog(7, "[ARGUS HOTKEY] Registered Entry=" + _hotkeyEntryIDs[i] + " Key=" + keyCode)

            endif

        endif

        i += 1

    endwhile

EndFunction


; ARGUS HOTKEY EVENT HANDLERS

Event OnKeyDown(Int aiKeyCode)

    QueueHotkeyTrigger(aiKeyCode, 0)

EndEvent


Event OnKeyUp(Int aiKeyCode, Float afHoldTime)

    QueueHotkeyTrigger(aiKeyCode, 1)

EndEvent


Function QueueHotkeyTrigger(Int aiKeyCode, Int aiEdge)

    if !IsInitialized() || _configurationManager == None
        return
    endif

    if Utility.IsInMenuMode()
        return
    endif

    if PSFAPIExecutionManager.GetRuntimeSessionID() != _runtimeSessionID
        return
    endif

    if !_hotkeyEntryIDs || !_hotkeyCodes || !_hotkeyEdges || !_hotkeyPending
        return
    endif

    Int i = 0

    while i < _hotkeyEntryIDs.Length

        if _hotkeyEntryIDs[i] > 0 && _hotkeyCodes[i] == aiKeyCode

            if _hotkeyEdges[i] == aiEdge || _hotkeyEdges[i] == 2

                if _hotkeyPending[i] < 8

                    _hotkeyPending[i] = _hotkeyPending[i] + 1

                    PSFLogging.WriteLog(7, "[ARGUS HOTKEY] Triggered Entry=" + _hotkeyEntryIDs[i] + " Key=" + aiKeyCode + " Edge=" + aiEdge + " Pending=" + _hotkeyPending[i])

                else

                    PSFLogging.WriteLog(7, "[ARGUS HOTKEY] Pending limit reached Entry=" + _hotkeyEntryIDs[i])

                endif

            endif

        endif

        i += 1

    endwhile

EndFunction


; ARGUS HOTKEY SCHEDULER INTEGRATION

Function ActivatePendingHotkeys(Float afNow)

    if !_hotkeyEntryIDs || !_hotkeyPending
        return
    endif

    Int i = 0

    while i < _hotkeyEntryIDs.Length

        if _hotkeyEntryIDs[i] > 0

            if _hotkeyPending[i] > 0

                _scheduleIDs[i] = _hotkeyEntryIDs[i]
                ; Preserve the existing scheduler retry deadline.

            else

                _scheduleIDs[i] = 0

            endif

        endif

        i += 1

    endwhile

EndFunction


; ARGUS HOTKEY SESSION CLEANUP

Function ResetHotkeyRuntime()

    UnregisterForAllKeys()

    _hotkeyEntryIDs = new Int[100]
    _hotkeyCodes = new Int[100]
    _hotkeyEdges = new Int[100]
    _hotkeyPending = new Int[100]

    PSFLogging.WriteLog(7, "[ARGUS HOTKEY] Runtime session reset.")

EndFunction


;==============================================================================
; LIVE GLOBAL API INPUT VALIDATION
;==============================================================================

Bool Function RequiresLiveGlobalInputSignature(Int aiEntry, PSFAPIManager akMetadata) Global
    if JMap.getStr(aiEntry, "targetMode") != "G"
        return False
    endif
    return RequiresLiveInputSignature(aiEntry, akMetadata)
EndFunction

Bool Function RequiresLiveInputSignature(Int aiEntry, PSFAPIManager akMetadata) Global

    String mode = JMap.getStr(aiEntry, "targetMode")

    if mode != "G" && mode != "I"
        return False
    endif

    if akMetadata == None || !akMetadata.IsReady()
        return False
    endif

    Int scriptObject = akMetadata.FindScript(JMap.getStr(aiEntry, "script"))

    if scriptObject <= 0
        return True
    endif

    return akMetadata.FindFunction(scriptObject, JMap.getStr(aiEntry, "function")) <= 0

EndFunction


String Function BuildLiveGlobalInputSignature(Int aiEntry) Global
    if JMap.getStr(aiEntry, "targetMode") != "G"
        return ""
    endif
    return BuildLiveInputSignature(aiEntry)
EndFunction

String Function BuildLiveInputSignature(Int aiEntry) Global

    if !JValue.isMap(aiEntry)
        return ""
    endif

    String mode = JMap.getStr(aiEntry, "targetMode")
    String targetScript = JMap.getStr(aiEntry, "script")

    if mode == "G"

        if JMap.getStr(aiEntry, "targetFormID") != "0" || JMap.hasKey(aiEntry, "targetPlugin")
            return ""
        endif

    elseif mode == "I"

        if targetScript != "Actor" && targetScript != "ObjectReference"
            return ""
        endif

        if JMap.valueType(aiEntry, "targetPlugin") != 6 || JMap.getStr(aiEntry, "targetPlugin") == ""
            return ""
        endif

        String targetID = JMap.getStr(aiEntry, "targetFormID")

        if targetID == "" || targetID == "0"
            return ""
        endif

    else
        return ""
    endif

    String kind = JMap.getStr(aiEntry, "returnType")

    if kind != "Bool" && kind != "Int" && kind != "Float"
        return ""
    endif

    Int args = JMap.getObj(aiEntry, "arguments")

    if !JValue.isArray(args)
        return ""
    endif

    Int count = JArray.count(args)
    String signature = mode + "|" + kind + "|" + count
    Int i = 0

    While i < count

        Int arg = JArray.getObj(args, i)

        if !JValue.isMap(arg)
            return ""
        endif

        kind = JMap.getStr(arg, "type")

        if kind != "Int" && kind != "Float" && kind != "Bool" && kind != "String" && kind != "Spell" && kind != "Form" && kind != "Perk" && kind != "Faction" && kind != "Actor" && kind != "ObjectReference"
            return ""
        endif

        signature += "|" + kind
        i += 1

    EndWhile

    return signature

EndFunction


String Function ValidateLiveGlobalInputSignature(Int aiEntry) Global
    if JMap.getStr(aiEntry, "targetMode") != "G"
        return "Global invocation required"
    endif
    return ValidateLiveInputSignature(aiEntry)
EndFunction

String Function ValidateLiveInputSignature(Int aiEntry) Global

    if !PSFAPIExecutionManager.BridgeIsReady()
        return "Native API bridge unavailable"
    endif

    String expected = BuildLiveInputSignature(aiEntry)

    if expected == ""
        return "Unsupported live API input definition"
    endif

    String liveScriptName = JMap.getStr(aiEntry, "script")
    String functionName = JMap.getStr(aiEntry, "function")
    String actual = ""

    if JMap.getStr(aiEntry, "targetMode") == "G"
        actual = PSFAPIExecutionManager.InspectGlobalAPISignature(liveScriptName, functionName)
    else
        actual = PSFAPIExecutionManager.InspectInstanceAPISignature(liveScriptName, functionName)
    endif

    if actual != expected
        PSFLogging.WriteLog(6, "[LIVE API INPUT] FAILED: " + liveScriptName + "." + functionName + " Expected=" + expected + " Actual=" + actual)
        return "Live API input signature mismatch"
    endif

    PSFLogging.WriteLog(6, "[LIVE API INPUT] PASS: " + liveScriptName + "." + functionName)

    return ""

EndFunction


Function EnsurePollingStartup()

    if !IsRunning()
        return
    endif

    String currentSession = PSFAPIExecutionManager.GetRuntimeSessionID()

    if currentSession == ""
        RegisterForSingleUpdate(1.0)
        return
    endif

    if _pollingStartupSession == currentSession
        return
    endif

    _pollingStartupSession = currentSession
    _startupRegistrationInProgress = True

    Debug.Trace("[API STARTUP] Preparing adapter registration.")

    if !IsRegistered()
        RegisterSelf()
    endif

    if IsRegistered() && !IsInitialized()
        Initialize()
    endif

    Debug.Trace("[API STARTUP] Registered = " + IsRegistered())
    Debug.Trace("[API STARTUP] Initialized = " + IsInitialized())

    _startupRegistrationInProgress = False

    Debug.Trace("[API STARTUP] Scheduling API Adapter update.")

    RegisterForSingleUpdate(1.0)

EndFunction
