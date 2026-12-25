
Scriptname PSFAPIConfigurationManager extends Quest

;==============================================================================
; Player State Framework
; API Adapter Configuration Manager
;
; Responsibilities:
;   - Own API adapter configuration storage
;   - Initialize the configuration root
;   - Save the configuration to JSON
;   - Provide basic configuration access
;
; This manager does NOT execute API requests.
; PSFAPIAdapter owns runtime execution.
;==============================================================================


;==============================================================================
; CONFIGURATION
;==============================================================================

String Property ConfigurationFileName = "PSF_APIAdapters.json" AutoReadOnly

Int Property MaxAPIEntries = 100 AutoReadOnly

Int Property MaxAPIArguments = 64 AutoReadOnly


;==============================================================================
; RUNTIME STORAGE
;==============================================================================

Int _configuration

Int _information

Int _adapters

Bool _initialized = False

Int _configurationRevision = 0
Bool _configurationMutationInProgress = False


;==============================================================================
; INITIALIZATION
;==============================================================================

Bool Function InitializeInternal()

    If _initialized

        Return True

    EndIf


    Debug.Trace("[PSF] API Configuration Manager starting.")


    ;----------------------------------------------------------------------
    ; Release previous configuration if present
    ;----------------------------------------------------------------------

    If _configuration

        JValue.release(_configuration)

        _configuration = 0

    EndIf


    ;----------------------------------------------------------------------
    ; Create configuration root
    ;----------------------------------------------------------------------

    _configuration = JMap.object()


    If !_configuration

        Debug.Trace("[PSF] ERROR: Failed to create API configuration root.")

        Return False

    EndIf


    JValue.retain(_configuration, "PSFAPIConfigurationManager")


    ;----------------------------------------------------------------------
    ; Create information object
    ;----------------------------------------------------------------------

    _information = JMap.object()


    If !_information

        Debug.Trace("[PSF] ERROR: Failed to create information object.")

        JValue.release(_configuration)

        _configuration = 0

        Return False

    EndIf


    JMap.setStr(_information, "id", "PSF.APIAdapters")

    JMap.setStr(_information, "type", "APIAdapterConfiguration")

    JMap.setInt(_information, "version", 1)


    ;----------------------------------------------------------------------
    ; Create adapter collection
    ;----------------------------------------------------------------------

    _adapters = JArray.object()


    If !_adapters

        Debug.Trace("[PSF] ERROR: Failed to create adapter array.")

        JValue.release(_configuration)

        _configuration = 0

        Return False

    EndIf


    ;----------------------------------------------------------------------
    ; Assemble configuration
    ;----------------------------------------------------------------------

    JMap.setObj( \
        _configuration, \
        "information", \
        _information \
    )

    JMap.setInt( \
        _configuration, \
        "nextAdapterID", \
        1 \
    )

    JMap.setObj( \
        _configuration, \
        "adapters", \
        _adapters \
    )


    _initialized = True
    _configurationRevision += 1


    Debug.Trace("[PSF] API Configuration Manager initialized.")

    Return True

EndFunction


;==============================================================================
; FILE ACCESS
;==============================================================================

String Function GetConfigurationPath()

    Return JContainers.userDirectory() + ConfigurationFileName

EndFunction


;==============================================================================
; SAVE CONFIGURATION
;==============================================================================

Bool Function SaveConfiguration()

    If !_initialized || !_configuration

        Debug.Trace("[PSF] ERROR: Cannot save. Configuration is unavailable.")

        Return False

    EndIf


    String filePath = GetConfigurationPath()


    Debug.Trace("[PSF] Saving API configuration: " + filePath)


    JValue.writeToFile(_configuration, filePath)


    Debug.Trace("[PSF] API configuration save requested.")

    Return True

EndFunction


;==============================================================================
; ACCESSORS
;==============================================================================

Bool Function IsInitialized()

    Return _initialized

EndFunction


Int Function GetAdapterCount()

    If !_initialized || !_adapters

        Return 0

    EndIf


    Return JArray.count(_adapters)

EndFunction


Int Function GetNextAdapterID()

    If !_initialized

        Return -1

    EndIf


    Return JMap.getInt(_configuration, "nextAdapterID", 1)

EndFunction


;==============================================================================
; DIAGNOSTICS
;==============================================================================

Function DumpConfiguration()

    Debug.Trace("[PSF] ========================================")

    Debug.Trace("[PSF] API Configuration Manager")

    Debug.Trace("[PSF] Initialized = " + _initialized)

    Debug.Trace("[PSF] Configuration Path = " + GetConfigurationPath())

    Debug.Trace("[PSF] Adapter Count = " + GetAdapterCount())

    Debug.Trace("[PSF] Next Adapter ID = " + GetNextAdapterID())

    Debug.Trace("[PSF] Maximum Entries = " + MaxAPIEntries)

    Debug.Trace("[PSF] Maximum Arguments = " + MaxAPIArguments)

    Debug.Trace("[PSF] ========================================")

EndFunction

;==============================================================================
; CONFIGURATION VALIDATION
;==============================================================================

Bool Function ValidateConfiguration(Int aiConfiguration)

    If !aiConfiguration || !JValue.isMap(aiConfiguration)

        Debug.Trace("[PSF] API Configuration ERROR: Invalid root object.")

        Return False

    EndIf


    ;----------------------------------------------------------------------
    ; Information block
    ;----------------------------------------------------------------------

    If JMap.valueType(aiConfiguration, "information") != 5

        Debug.Trace("[PSF] API Configuration ERROR: Missing information object.")

        Return False

    EndIf


    Int information = JMap.getObj(aiConfiguration, "information")


    If !JValue.isMap(information)

        Return False

    EndIf


    If JMap.valueType(information, "id") != 6 || \
       JMap.valueType(information, "type") != 6 || \
       JMap.valueType(information, "version") != 2

        Debug.Trace("[PSF] API Configuration ERROR: Invalid information fields.")

        Return False

    EndIf


    If JMap.getStr(information, "id") != "PSF.APIAdapters" || \
       JMap.getStr(information, "type") != "APIAdapterConfiguration" || \
       JMap.getInt(information, "version") != 1

        Debug.Trace("[PSF] API Configuration ERROR: Unsupported configuration format.")

        Return False

    EndIf


    ;----------------------------------------------------------------------
    ; Next adapter ID
    ;----------------------------------------------------------------------

    If JMap.valueType(aiConfiguration, "nextAdapterID") != 2

        Debug.Trace("[PSF] API Configuration ERROR: Invalid nextAdapterID.")

        Return False

    EndIf


    Int nextID = JMap.getInt(aiConfiguration, "nextAdapterID")


    If nextID < 1

        Return False

    EndIf


    ;----------------------------------------------------------------------
    ; Adapter array
    ;----------------------------------------------------------------------

    If JMap.valueType(aiConfiguration, "adapters") != 5

        Debug.Trace("[PSF] API Configuration ERROR: Missing adapters array.")

        Return False

    EndIf


    Int adapters = JMap.getObj(aiConfiguration, "adapters")


    If !JValue.isArray(adapters)

        Debug.Trace("[PSF] API Configuration ERROR: Invalid adapters array.")

        Return False

    EndIf


    Int adapterCount = JArray.count(adapters)


    If adapterCount > MaxAPIEntries

        Debug.Trace("[PSF] API Configuration ERROR: Adapter limit exceeded.")

        Return False

    EndIf


    ;----------------------------------------------------------------------
    ; Validate each adapter
    ;----------------------------------------------------------------------

    Int i = 0

    Int highestID = 0


    While i < adapterCount

        If JArray.valueType(adapters, i) != 5

            Debug.Trace("[PSF] API Configuration ERROR: Invalid adapter object.")

            Return False

        EndIf


        Int adapter = JArray.getObj(adapters, i)


        If !ValidateAdapterEntry(adapter, nextID)

            Debug.Trace("[PSF] API Configuration ERROR: Invalid adapter at index " + i)

            Return False

        EndIf


        Int adapterID = JMap.getInt(adapter, "id")

        If adapterID > highestID
            highestID = adapterID
        EndIf


        ;------------------------------------------------------------------
        ; Check duplicate IDs and namespaces
        ;------------------------------------------------------------------

        Int j = 0

        While j < i

            Int previousAdapter = JArray.getObj(adapters, j)

            If JMap.getInt(previousAdapter, "id") == adapterID

                Debug.Trace("[PSF] API Configuration ERROR: Duplicate adapter ID.")

                Return False

            EndIf


            If JMap.getStr(previousAdapter, "namespace") == \
               JMap.getStr(adapter, "namespace")

                Debug.Trace("[PSF] API Configuration ERROR: Duplicate namespace.")

                Return False

            EndIf


            j += 1

        EndWhile


        i += 1

    EndWhile


    ;----------------------------------------------------------------------
    ; Ensure the next ID is never reused
    ;----------------------------------------------------------------------

    If nextID <= highestID

        Debug.Trace("[PSF] API Configuration ERROR: nextAdapterID is not valid.")

        Return False

    EndIf


    Debug.Trace("[PSF] API Configuration validation successful.")

    Return True

EndFunction


;==============================================================================
; ADAPTER ENTRY VALIDATION
;==============================================================================

Bool Function ValidateAdapterEntry(Int aiAdapter, Int aiNextID)

    If !aiAdapter || !JValue.isMap(aiAdapter)

        Return False

    EndIf


    ;----------------------------------------------------------------------
    ; Required field types
    ;----------------------------------------------------------------------

    If JMap.valueType(aiAdapter, "id") != 2 || \
       JMap.valueType(aiAdapter, "namespace") != 6 || \
       JMap.valueType(aiAdapter, "name") != 6 || \
       JMap.valueType(aiAdapter, "script") != 6 || \
       JMap.valueType(aiAdapter, "function") != 6 || \
       JMap.valueType(aiAdapter, "returnType") != 6 || \
       JMap.valueType(aiAdapter, "targetMode") != 6 || \
       JMap.valueType(aiAdapter, "targetFormID") != 6 || \
       JMap.valueType(aiAdapter, "arguments") != 5 || \
       JMap.valueType(aiAdapter, "updateInterval") != 3 || \
       JMap.valueType(aiAdapter, "enabled") != 2

        Return False

    EndIf


    ;----------------------------------------------------------------------
    ; Adapter identity
    ;----------------------------------------------------------------------

    if JMap.hasKey(aiAdapter, "pollingPriority")
        if JMap.valueType(aiAdapter, "pollingPriority") != 2
            return False
        endif
        Int priority = JMap.getInt(aiAdapter, "pollingPriority")
        if priority < 0 || priority > 2
            return False
        endif
    endif

    ; ARGUS TRIGGER CONFIGURATION VALIDATION

    if JMap.hasKey(aiAdapter, "triggerMode")
        if JMap.valueType(aiAdapter, "triggerMode") != 2
            return False
        endif
    endif

    if JMap.hasKey(aiAdapter, "triggerKey")
        if JMap.valueType(aiAdapter, "triggerKey") != 2
            return False
        endif
    endif

    if JMap.hasKey(aiAdapter, "triggerEdge")
        if JMap.valueType(aiAdapter, "triggerEdge") != 2
            return False
        endif
    endif

    Int triggerMode = GetAdapterTriggerMode(aiAdapter)
    Int triggerKey = GetAdapterTriggerKey(aiAdapter)
    Int triggerEdge = GetAdapterTriggerEdge(aiAdapter)

    if triggerMode < 0 || triggerMode > 1
        return False
    endif

    if triggerEdge < 0 || triggerEdge > 2
        return False
    endif

    if triggerMode == 1
        if triggerKey < 1 || triggerKey > 281
            return False
        endif
    endif

    Int adapterID = JMap.getInt(aiAdapter, "id")

    If adapterID < 1 || adapterID >= aiNextID

        Return False

    EndIf


    String expectedNamespace = "psf.api.entry." + adapterID

    String namespace = JMap.getStr(aiAdapter, "namespace")


    If namespace != expectedNamespace

        Return False

    EndIf


    ;----------------------------------------------------------------------
    ; Basic information
    ;----------------------------------------------------------------------

    If JMap.getStr(aiAdapter, "name") == "" || \
       JMap.getStr(aiAdapter, "script") == "" || \
       JMap.getStr(aiAdapter, "function") == ""

        Return False

    EndIf


    ;----------------------------------------------------------------------
    ; Return type
    ;----------------------------------------------------------------------

    String returnType = JMap.getStr(aiAdapter, "returnType")


    If returnType != "Bool" && \
       returnType != "Int" && \
       returnType != "Float" && \
       returnType != "String"

        Return False

    EndIf


    ;----------------------------------------------------------------------
    ; Target configuration
    ;----------------------------------------------------------------------

    String targetMode = JMap.getStr(aiAdapter, "targetMode")

    String targetFormID = JMap.getStr(aiAdapter, "targetFormID")

    String apiScriptName = JMap.getStr(aiAdapter, "script")

    If JMap.hasKey(aiAdapter, "targetPlugin")

        If JMap.valueType(aiAdapter, "targetPlugin") != 6
            Return False
        EndIf

        If JMap.getStr(aiAdapter, "targetPlugin") == ""
            Return False
        EndIf

        If targetMode != "I"
            Return False
        EndIf

    EndIf


    If targetMode == "G"

        If targetFormID != "0"

            Return False

        EndIf

    ElseIf targetMode == "I"

        If (apiScriptName != "Actor" && apiScriptName != "ObjectReference") || \
           targetFormID == "" || \
           targetFormID == "0"

            Return False

        EndIf

    Else

        Return False

    EndIf


    ;----------------------------------------------------------------------
    ; Update interval
    ;----------------------------------------------------------------------

    Float updateInterval = JMap.getFlt(aiAdapter, "updateInterval")


    If updateInterval <= 0.0

        Return False

    EndIf


    ;----------------------------------------------------------------------
    ; Enabled status
    ;----------------------------------------------------------------------

    Int enabled = JMap.getInt(aiAdapter, "enabled")


    If enabled != 0 && enabled != 1

        Return False

    EndIf


    ;----------------------------------------------------------------------
    ; Arguments
    ;----------------------------------------------------------------------

    Int arguments = JMap.getObj(aiAdapter, "arguments")


    If !JValue.isArray(arguments)

        Return False

    EndIf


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


        ;------------------------------------------------------------------
        ; Integer
        ;------------------------------------------------------------------

        If argumentType == "Int"

            If JMap.valueType(argument, "intValue") != 2

                Return False

            EndIf


        ;------------------------------------------------------------------
        ; Float
        ;------------------------------------------------------------------

        ElseIf argumentType == "Float"

            If JMap.valueType(argument, "floatValue") != 3

                Return False

            EndIf


        ;------------------------------------------------------------------
        ; Boolean stored as integer
        ;----------------------------------------------------------------------

        ElseIf argumentType == "Bool"

            If JMap.valueType(argument, "boolValue") != 2

                Return False

            EndIf


            Int boolValue = JMap.getInt(argument, "boolValue")


            If boolValue != 0 && boolValue != 1

                Return False

            EndIf


        ;------------------------------------------------------------------
        ; String
        ;----------------------------------------------------------------------

        ElseIf argumentType == "String"

            If JMap.valueType(argument, "stringValue") != 6

                Return False

            EndIf


        ;------------------------------------------------------------------
        ; Spell
        ;----------------------------------------------------------------------

        ElseIf argumentType == "Spell"

            If JMap.valueType(argument, "spellValue") != 6

                Return False

            EndIf


            If JMap.getStr(argument, "spellValue") == ""

                Return False

            EndIf


        ElseIf argumentType == "Form" || argumentType == "Perk" || argumentType == "Faction"

            If JMap.valueType(argument, "formValue") != 6
                Return False
            EndIf

            String formValue = JMap.getStr(argument, "formValue")
            Int separator = StringUtil.Find(formValue, ":")

            If separator <= 0 || separator >= StringUtil.GetLength(formValue) - 1
                Return False
            EndIf

            If StringUtil.Find(formValue, "|") >= 0
                Return False
            EndIf

        ElseIf argumentType == "Actor" || argumentType == "ObjectReference"

            If JMap.valueType(argument, "referenceValue") != 6
                Return False
            EndIf

            String referenceValue = JMap.getStr(argument, "referenceValue")
            Int referenceLength = StringUtil.GetLength(referenceValue)

            If referenceLength < 1 || referenceLength > 8
                Return False
            EndIf

            Int characterIndex = 0

            While characterIndex < referenceLength
                String hexCharacter = StringUtil.Substring(referenceValue, characterIndex, 1)

                If StringUtil.Find("0123456789ABCDEFabcdef", hexCharacter) < 0
                    Return False
                EndIf

                characterIndex += 1
            EndWhile

        Else
            Debug.Trace("[PSF] API Configuration ERROR: Unsupported argument type.")

            Return False

        EndIf


        i += 1

    EndWhile


    Return True

EndFunction

;==============================================================================
; CREATE API ADAPTER
;==============================================================================

Int Function CreateAdapterInternal( \
    String asName, \
    String asScript, \
    String asFunction, \
    String asReturnType, \
    String asTargetMode, \
    String asTargetFormID, \
    Int aiArguments, \
    Float afUpdateInterval, \
    Int aiEnabled, \
    String asTargetPlugin = "", \
    Int aiPriority = -1, \
    Int aiTriggerMode = -1, \
    Int aiTriggerKey = -1, \
    Int aiTriggerEdge = 0 \
)

    If !_initialized || !_configuration || !_adapters

        Debug.Trace("[PSF] API Configuration ERROR: Manager unavailable.")

        Return -1

    EndIf


    ;----------------------------------------------------------------------
    ; Check capacity
    ;----------------------------------------------------------------------

    Int adapterCount = JArray.count(_adapters)

    If adapterCount >= MaxAPIEntries

        Debug.Trace("[PSF] API Configuration ERROR: Maximum entries reached.")

        Return -1

    EndIf


    ;----------------------------------------------------------------------
    ; Check arguments
    ;----------------------------------------------------------------------

    If !ValidateArgumentArray(aiArguments)

        Debug.Trace("[PSF] API Configuration ERROR: Invalid arguments.")

        Return -1

    EndIf


    ;----------------------------------------------------------------------
    ; Allocate permanent identity
    ;----------------------------------------------------------------------

    Int adapterID = GetNextAdapterID()

    If adapterID < 1

        Return -1

    EndIf


    String namespace = "psf.api.entry." + adapterID


    ;----------------------------------------------------------------------
    ; Create adapter object
    ;----------------------------------------------------------------------

    Int adapter = JMap.object()

    If !adapter

        Debug.Trace("[PSF] API Configuration ERROR: Cannot create adapter.")

        Return -1

    EndIf


    ;----------------------------------------------------------------------
    ; Copy argument array
    ;----------------------------------------------------------------------

    Int copiedArguments = JValue.deepCopy(aiArguments)

    If !copiedArguments

        JValue.release(adapter)

        Debug.Trace("[PSF] API Configuration ERROR: Cannot copy arguments.")

        Return -1

    EndIf


    ;----------------------------------------------------------------------
    ; Populate adapter
    ;----------------------------------------------------------------------

    JMap.setInt(adapter, "id", adapterID)

    JMap.setStr(adapter, "namespace", namespace)

    JMap.setStr(adapter, "name", asName)

    JMap.setStr(adapter, "script", asScript)

    JMap.setStr(adapter, "function", asFunction)

    JMap.setStr(adapter, "returnType", asReturnType)

    JMap.setStr(adapter, "targetMode", asTargetMode)

    JMap.setStr(adapter, "targetFormID", asTargetFormID)

    If asTargetPlugin != ""
        JMap.setStr(adapter, "targetPlugin", asTargetPlugin)
    Else
        JMap.removeKey(adapter, "targetPlugin")
    EndIf

    JMap.setObj(adapter, "arguments", copiedArguments)

    if afUpdateInterval > 0.0 && afUpdateInterval < 0.1
        afUpdateInterval = 0.1
    endif
    if aiPriority < 0 || aiPriority > 2
        aiPriority = 1
    endif
    JMap.setInt(adapter, "pollingPriority", aiPriority)
    if aiTriggerMode == -1
        aiTriggerMode = 0
    endif

    if aiTriggerMode == 0
        aiTriggerKey = -1
        aiTriggerEdge = 0
    endif

    JMap.setInt(adapter, "triggerMode", aiTriggerMode)
    JMap.setInt(adapter, "triggerKey", aiTriggerKey)
    JMap.setInt(adapter, "triggerEdge", aiTriggerEdge)
    JMap.setFlt(adapter, "updateInterval", afUpdateInterval)

    JMap.setInt(adapter, "enabled", aiEnabled)


    ;----------------------------------------------------------------------
    ; Validate complete entry before adding
    ;----------------------------------------------------------------------

    If !ValidateAdapterEntry(adapter, adapterID + 1)

        JValue.release(adapter)

        Debug.Trace("[PSF] API Configuration ERROR: Adapter validation failed.")

        Return -1

    EndIf


    ;----------------------------------------------------------------------
    ; Add adapter to configuration
    ;----------------------------------------------------------------------

    JArray.addObj(_adapters, adapter)
    _configurationRevision += 1


    ;----------------------------------------------------------------------
    ; Advance permanent ID counter
    ;----------------------------------------------------------------------

    JMap.setInt( \
        _configuration, \
        "nextAdapterID", \
        adapterID + 1 \
    )


    ;----------------------------------------------------------------------
    ; Save configuration
    ;----------------------------------------------------------------------

    SaveConfiguration()


    Debug.Trace("[PSF] API adapter created.")

    Debug.Trace("[PSF] Adapter ID = " + adapterID)

    Debug.Trace("[PSF] Adapter Namespace = " + namespace)


    Return adapterID

EndFunction


;==============================================================================
; GET ADAPTER BY INDEX
;==============================================================================

Int Function GetAdapterByIndex(Int aiIndex)

    If !_initialized || !_adapters

        Return 0

    EndIf


    If aiIndex < 0 || aiIndex >= JArray.count(_adapters)

        Return 0

    EndIf


    If JArray.valueType(_adapters, aiIndex) != 5

        Return 0

    EndIf


    Return JArray.getObj(_adapters, aiIndex)

EndFunction


;==============================================================================
; GET ADAPTER BY ID
;==============================================================================

Int Function GetAdapterByID(Int aiAdapterID)

    If !_initialized || !_adapters || aiAdapterID < 1

        Return 0

    EndIf


    Int i = 0

    Int adapterCount = JArray.count(_adapters)


    While i < adapterCount

        Int adapter = GetAdapterByIndex(i)


        If adapter

            If JMap.getInt(adapter, "id") == aiAdapterID

                Return adapter

            EndIf

        EndIf


        i += 1

    EndWhile


    Return 0

EndFunction

;==============================================================================
; LOAD CONFIGURATION
;==============================================================================

Bool Function LoadConfigurationInternal()

    If !_initialized || !_configuration

        Debug.Trace("[PSF] API Configuration ERROR: Manager not initialized.")

        Return False

    EndIf


    String filePath = GetConfigurationPath()


    ;----------------------------------------------------------------------
    ; Check whether a saved configuration exists
    ;----------------------------------------------------------------------

    If !JContainers.fileExistsAtPath(filePath)

        Debug.Trace("[PSF] No saved API configuration found.")

        Debug.Trace("[PSF] Using empty configuration.")

        Return True

    EndIf


    ;----------------------------------------------------------------------
    ; Read into temporary object
    ;----------------------------------------------------------------------

    Debug.Trace("[PSF] Loading API configuration: " + filePath)


    Int loadedConfiguration = JValue.readFromFile(filePath)


    If !loadedConfiguration

        Debug.Trace("[PSF] API Configuration ERROR: JSON read failed.")

        Return False

    EndIf


    ;----------------------------------------------------------------------
    ; Validate complete configuration
    ;----------------------------------------------------------------------

    JValue.retain(loadedConfiguration, "PSFAPIConfigurationManager")
    Debug.Trace("[API INPUT RETAIN] Root retained before validation.")

    If !ValidateConfiguration(loadedConfiguration)

        Debug.Trace("[PSF] API Configuration ERROR: Validation failed.")

        JValue.release(loadedConfiguration)

        Return False

    EndIf


    ;----------------------------------------------------------------------
    ; Retain new configuration before replacing active configuration
    ;----------------------------------------------------------------------

    ; New configuration already retained before validation.


    ;----------------------------------------------------------------------
    ; Release previous configuration
    ;----------------------------------------------------------------------

    If _configuration

        JValue.release(_configuration)

    EndIf


    ;----------------------------------------------------------------------
    ; Activate loaded configuration
    ;----------------------------------------------------------------------

    _configuration = loadedConfiguration

    _information = JMap.getObj(_configuration, "information")

    _adapters = JMap.getObj(_configuration, "adapters")
    _configurationRevision += 1


    Debug.Trace("[PSF] API configuration loaded successfully.")

    Debug.Trace("[PSF] Loaded adapter count = " + GetAdapterCount())

    Debug.Trace("[PSF] Next adapter ID = " + GetNextAdapterID())


    Return True

EndFunction



;==============================================================================
; UPDATE API ADAPTER
;==============================================================================

Bool Function UpdateAdapterInternal( \
    Int aiAdapterID, \
    String asName, \
    String asScript, \
    String asFunction, \
    String asReturnType, \
    String asTargetMode, \
    String asTargetFormID, \
    Int aiArguments, \
    Float afUpdateInterval, \
    Int aiEnabled, \
    String asTargetPlugin = "", \
    Int aiPriority = -1, \
    Int aiTriggerMode = -1, \
    Int aiTriggerKey = -1, \
    Int aiTriggerEdge = 0 \
)

    If !_initialized || !_configuration || !_adapters || aiAdapterID < 1

        Debug.Trace("[PSF] API Configuration ERROR: Manager unavailable or invalid ID.")

        Return False

    EndIf


    ;----------------------------------------------------------------------
    ; Locate existing adapter
    ;----------------------------------------------------------------------

    Int existingAdapter = 0

    Int adapterIndex = -1

    Int i = 0

    Int adapterCount = JArray.count(_adapters)


    While i < adapterCount

        Int checkAdapter = GetAdapterByIndex(i)

        If checkAdapter

            If JMap.getInt(checkAdapter, "id") == aiAdapterID

                existingAdapter = checkAdapter

                adapterIndex = i

                i = adapterCount

            EndIf

        EndIf

        i += 1

    EndWhile


    If !existingAdapter || adapterIndex < 0

        Debug.Trace("[PSF] API Configuration ERROR: Adapter not found.")

        Return False

    EndIf


    ;----------------------------------------------------------------------
    ; Validate and copy arguments
    ;----------------------------------------------------------------------

    If !ValidateArgumentArray(aiArguments)

        Debug.Trace("[PSF] API Configuration ERROR: Invalid update arguments.")

        Return False

    EndIf


    Int copiedArguments = JValue.deepCopy(aiArguments)

    If !copiedArguments

        Debug.Trace("[PSF] API Configuration ERROR: Cannot copy update arguments.")

        Return False

    EndIf


    ;----------------------------------------------------------------------
    ; Create temporary candidate for validation
    ;----------------------------------------------------------------------

    Int candidate = JMap.object()

    If !candidate

        JValue.release(copiedArguments)

        Debug.Trace("[PSF] API Configuration ERROR: Cannot create update candidate.")

        Return False

    EndIf


    ;----------------------------------------------------------------------
    ; Preserve permanent identity
    ;----------------------------------------------------------------------

    JMap.setInt(candidate, "id", aiAdapterID)

    JMap.setStr(candidate, "namespace", JMap.getStr(existingAdapter, "namespace"))

    JMap.setStr(candidate, "name", asName)

    JMap.setStr(candidate, "script", asScript)

    JMap.setStr(candidate, "function", asFunction)

    JMap.setStr(candidate, "returnType", asReturnType)

    JMap.setStr(candidate, "targetMode", asTargetMode)

    JMap.setStr(candidate, "targetFormID", asTargetFormID)

    If asTargetPlugin != ""
        JMap.setStr(candidate, "targetPlugin", asTargetPlugin)
    Else
        JMap.removeKey(candidate, "targetPlugin")
    EndIf

    JMap.setObj(candidate, "arguments", copiedArguments)

    if afUpdateInterval > 0.0 && afUpdateInterval < 0.1
        afUpdateInterval = 0.1
    endif
    if aiPriority < 0 || aiPriority > 2
        aiPriority = GetAdapterPollingPriority(existingAdapter)
    endif
    JMap.setInt(candidate, "pollingPriority", aiPriority)
    if aiTriggerMode == -1
        aiTriggerMode = GetAdapterTriggerMode(existingAdapter)
        aiTriggerKey = GetAdapterTriggerKey(existingAdapter)
        aiTriggerEdge = GetAdapterTriggerEdge(existingAdapter)
    endif

    if aiTriggerMode == 0
        aiTriggerKey = -1
        aiTriggerEdge = 0
    endif

    JMap.setInt(candidate, "triggerMode", aiTriggerMode)
    JMap.setInt(candidate, "triggerKey", aiTriggerKey)
    JMap.setInt(candidate, "triggerEdge", aiTriggerEdge)
    JMap.setFlt(candidate, "updateInterval", afUpdateInterval)

    JMap.setInt(candidate, "enabled", aiEnabled)


    ;----------------------------------------------------------------------
    ; Validate complete candidate before modifying saved adapter
    ;----------------------------------------------------------------------

    If !ValidateAdapterEntry(candidate, GetNextAdapterID())

        JValue.release(candidate)

        Debug.Trace("[PSF] API Configuration ERROR: Updated adapter validation failed.")

        Return False

    EndIf


    ;----------------------------------------------------------------------
    ; Replace argument array first
    ;----------------------------------------------------------------------

    JMap.setObj(existingAdapter, "arguments", copiedArguments)

    If JMap.getObj(existingAdapter, "arguments") != copiedArguments

        JValue.release(candidate)

        Debug.Trace("[PSF] API Configuration ERROR: Could not update arguments.")
        _configurationRevision += 1

        Return False

    EndIf


    ;----------------------------------------------------------------------
    ; Update remaining fields
    ;----------------------------------------------------------------------

    JMap.setStr(existingAdapter, "name", asName)

    JMap.setStr(existingAdapter, "script", asScript)

    JMap.setStr(existingAdapter, "function", asFunction)

    JMap.setStr(existingAdapter, "returnType", asReturnType)

    JMap.setStr(existingAdapter, "targetMode", asTargetMode)

    JMap.setStr(existingAdapter, "targetFormID", asTargetFormID)

    If asTargetPlugin != ""
        JMap.setStr(existingAdapter, "targetPlugin", asTargetPlugin)
    Else
        JMap.removeKey(existingAdapter, "targetPlugin")
    EndIf

    JMap.setInt(existingAdapter, "pollingPriority", aiPriority)
    JMap.setInt(existingAdapter, "triggerMode", aiTriggerMode)
    JMap.setInt(existingAdapter, "triggerKey", aiTriggerKey)
    JMap.setInt(existingAdapter, "triggerEdge", aiTriggerEdge)
    JMap.setFlt(existingAdapter, "updateInterval", afUpdateInterval)

    JMap.setInt(existingAdapter, "enabled", aiEnabled)
    _configurationRevision += 1


    ;----------------------------------------------------------------------
    ; Release temporary candidate
    ;----------------------------------------------------------------------

    JValue.release(candidate)


    ;----------------------------------------------------------------------
    ; Save updated configuration
    ;----------------------------------------------------------------------

    SaveConfiguration()


    Debug.Trace("[PSF] API adapter updated successfully.")

    Debug.Trace("[PSF] Adapter ID = " + aiAdapterID)

    Debug.Trace("[PSF] Adapter Index = " + adapterIndex)


    Return True

EndFunction

; Remove a disabled configuration only. IDs are never recycled.
Bool Function DeleteAdapterInternal(Int aiAdapterID)

    If !_initialized || !_configuration || !_adapters || aiAdapterID < 1
        Return False
    EndIf

    Int i = 0
    Int entry = 0

    While i < JArray.count(_adapters)

        entry = JArray.getObj(_adapters, i)

        If entry && JMap.getInt(entry, "id") == aiAdapterID

            Int retainedEntry = JValue.retain(entry)

            If !retainedEntry
                Return False
            EndIf

            JArray.eraseIndex(_adapters, i)
            _configurationRevision += 1

            If !SaveConfiguration()

                JArray.addObj(_adapters, retainedEntry, i)
                _configurationRevision += 1

                JValue.release(retainedEntry)

                Debug.Trace("[PSF] API adapter deletion failed: " + aiAdapterID)

                Return False

            EndIf

            JValue.release(retainedEntry)

            Debug.Trace("[PSF] Deleted API adapter ID = " + aiAdapterID)

            Return True

        EndIf

        i += 1

    EndWhile

    Return False

EndFunction


;==============================================================================
; SET ADAPTER ENABLED STATUS
;==============================================================================

Bool Function SetAdapterEnabledInternal(Int aiAdapterID, Int aiEnabled)

    If !_initialized || !_configuration || !_adapters
        Return False
    EndIf

    If aiAdapterID < 1
        Return False
    EndIf

    If aiEnabled != 0 && aiEnabled != 1
        Return False
    EndIf

    Int entry = GetAdapterByID(aiAdapterID)

    If !entry
        Return False
    EndIf

    Int previousEnabled = JMap.getInt(entry, "enabled")

    If previousEnabled == aiEnabled
        Return True
    EndIf

    JMap.setInt(entry, "enabled", aiEnabled)
    _configurationRevision += 1

    If !SaveConfiguration()
        JMap.setInt(entry, "enabled", previousEnabled)
        _configurationRevision += 1
        Debug.Trace("[PSF] Failed to save adapter enabled status.")
        Return False
    EndIf

    Debug.Trace("[PSF] API adapter ID " + aiAdapterID + " enabled = " + aiEnabled)

    Return True

EndFunction


;==============================================================================
; BULK ADAPTER ENABLED STATUS
;==============================================================================

Int Function SetAllAdaptersEnabledInternal(Int aiEnabled)

    If !_initialized || !_configuration || !_adapters
        Return -1
    EndIf

    If aiEnabled != 0 && aiEnabled != 1
        Return -1
    EndIf

    Int adapterCount = JArray.count(_adapters)

    If adapterCount == 0
        Return 0
    EndIf

    Int previousStates = JValue.retain(JArray.object())

    If !previousStates
        Return -1
    EndIf

    Int i = 0
    Int entry = 0
    Int previousEnabled = 0
    Int changedCount = 0

    While i < adapterCount

        entry = GetAdapterByIndex(i)
        previousEnabled = 0

        If entry
            previousEnabled = JMap.getInt(entry, "enabled")
        EndIf

        JArray.addInt(previousStates, previousEnabled)

        i += 1

    EndWhile

    i = 0

    While i < adapterCount

        entry = GetAdapterByIndex(i)

        If entry

            previousEnabled = JArray.getInt(previousStates, i)

            If previousEnabled != aiEnabled || JMap.valueType(entry, "enabled") != 2

                JMap.setInt(entry, "enabled", aiEnabled)

                changedCount += 1

            EndIf

        EndIf

        i += 1

    EndWhile

    If changedCount > 0
    _configurationRevision += 1

        If !SaveConfiguration()

            i = 0

            While i < adapterCount

                entry = GetAdapterByIndex(i)

                If entry
                    JMap.setInt(entry, "enabled", JArray.getInt(previousStates, i))
                EndIf

                i += 1

            EndWhile

            JValue.release(previousStates)

            Debug.Trace("[PSF] Bulk API enabled status update failed.")
            _configurationRevision += 1

            Return -1

        EndIf

    EndIf

    JValue.release(previousStates)

    Debug.Trace("[PSF] Bulk API enabled = " + aiEnabled + ", changed = " + changedCount)

    Return changedCount

EndFunction

; Runtime configuration revision for prepared API Input caches.
Int Function GetConfigurationRevision()

    if _configurationMutationInProgress
        return -1
    endif

    if !_initialized || !_configuration || !_adapters
        return -1
    endif

    return _configurationRevision

EndFunction

; Configuration mutation wrappers.

Bool Function Initialize()

    if _configurationMutationInProgress
        Debug.Trace("[PSF API CONFIG] Mutation busy: Initialize")
        return False
    endif

    Int queueMutationTicket = PSFAPIExecutionManager.BeginRuleActionMutation()
    _configurationMutationInProgress = True

    Bool result = InitializeInternal()

    _configurationMutationInProgress = False
    if queueMutationTicket > 0
        PSFAPIExecutionManager.EndRuleActionMutation(queueMutationTicket)
    endif

    return result

EndFunction

Int Function CreateAdapterWithPriority( \
    String asName, \
    String asScript, \
    String asFunction, \
    String asReturnType, \
    String asTargetMode, \
    String asTargetFormID, \
    Int aiArguments, \
    Float afUpdateInterval, \
    Int aiEnabled, \
    String asTargetPlugin = "", \
    Int aiPriority = -1, \
    Int aiTriggerMode = -1, \
    Int aiTriggerKey = -1, \
    Int aiTriggerEdge = 0 \
)

    if _configurationMutationInProgress
        Debug.Trace("[PSF API CONFIG] Mutation busy: CreateAdapter")
        return -1
    endif

    Int queueMutationTicket = PSFAPIExecutionManager.BeginRuleActionMutation()
    _configurationMutationInProgress = True

    Int result = CreateAdapterInternal(asName, asScript, asFunction, asReturnType, asTargetMode, asTargetFormID, aiArguments, afUpdateInterval, aiEnabled, asTargetPlugin, aiPriority, aiTriggerMode, aiTriggerKey, aiTriggerEdge)

    _configurationMutationInProgress = False
    if queueMutationTicket > 0
        PSFAPIExecutionManager.EndRuleActionMutation(queueMutationTicket)
    endif

    return result

EndFunction

Bool Function UpdateAdapterWithPriority( \
    Int aiAdapterID, \
    String asName, \
    String asScript, \
    String asFunction, \
    String asReturnType, \
    String asTargetMode, \
    String asTargetFormID, \
    Int aiArguments, \
    Float afUpdateInterval, \
    Int aiEnabled, \
    String asTargetPlugin = "", \
    Int aiPriority = -1, \
    Int aiTriggerMode = -1, \
    Int aiTriggerKey = -1, \
    Int aiTriggerEdge = 0 \
)

    if _configurationMutationInProgress
        Debug.Trace("[PSF API CONFIG] Mutation busy: UpdateAdapter")
        return False
    endif

    Int queueMutationTicket = PSFAPIExecutionManager.BeginRuleActionMutation()
    _configurationMutationInProgress = True

    Bool result = UpdateAdapterInternal(aiAdapterID, asName, asScript, asFunction, asReturnType, asTargetMode, asTargetFormID, aiArguments, afUpdateInterval, aiEnabled, asTargetPlugin, aiPriority, aiTriggerMode, aiTriggerKey, aiTriggerEdge)

    _configurationMutationInProgress = False
    if queueMutationTicket > 0
        PSFAPIExecutionManager.EndRuleActionMutation(queueMutationTicket)
    endif

    return result

EndFunction

Bool Function DeleteAdapter(Int aiAdapterID)

    if _configurationMutationInProgress
        Debug.Trace("[PSF API CONFIG] Mutation busy: DeleteAdapter")
        return False
    endif

    Int queueMutationTicket = PSFAPIExecutionManager.BeginRuleActionMutation()
    _configurationMutationInProgress = True

    Bool result = DeleteAdapterInternal(aiAdapterID)

    _configurationMutationInProgress = False
    if queueMutationTicket > 0
        PSFAPIExecutionManager.EndRuleActionMutation(queueMutationTicket)
    endif

    return result

EndFunction

Bool Function LoadConfiguration()

    if _configurationMutationInProgress
        Debug.Trace("[PSF API CONFIG] Mutation busy: LoadConfiguration")
        return False
    endif

    Int queueMutationTicket = PSFAPIExecutionManager.BeginRuleActionMutation()
    _configurationMutationInProgress = True

    Bool result = LoadConfigurationInternal()

    _configurationMutationInProgress = False
    if queueMutationTicket > 0
        PSFAPIExecutionManager.EndRuleActionMutation(queueMutationTicket)
    endif

    return result

EndFunction

Bool Function SetAdapterEnabled(Int aiAdapterID, Int aiEnabled)

    if _configurationMutationInProgress
        Debug.Trace("[PSF API CONFIG] Mutation busy: SetAdapterEnabled")
        return False
    endif

    Int queueMutationTicket = PSFAPIExecutionManager.BeginRuleActionMutation()
    _configurationMutationInProgress = True

    Bool result = SetAdapterEnabledInternal(aiAdapterID, aiEnabled)

    _configurationMutationInProgress = False
    if queueMutationTicket > 0
        PSFAPIExecutionManager.EndRuleActionMutation(queueMutationTicket)
    endif

    return result

EndFunction

Int Function SetAllAdaptersEnabled(Int aiEnabled)

    if _configurationMutationInProgress
        Debug.Trace("[PSF API CONFIG] Mutation busy: SetAllAdaptersEnabled")
        return -1
    endif

    Int queueMutationTicket = PSFAPIExecutionManager.BeginRuleActionMutation()
    _configurationMutationInProgress = True

    Int result = SetAllAdaptersEnabledInternal(aiEnabled)

    _configurationMutationInProgress = False
    if queueMutationTicket > 0
        PSFAPIExecutionManager.EndRuleActionMutation(queueMutationTicket)
    endif

    return result

EndFunction

; 145.4: optional fields preserve version-1 configuration compatibility.
Int Function GetAdapterPollingPriority(Int aiEntry)
    if aiEntry <= 0
        return 1
    endif
    Int priority = JMap.getInt(aiEntry, "pollingPriority", 1)
    if priority < 0 || priority > 2
        return 1
    endif
    return priority
EndFunction

Int Function GetPollingCapacity()
    if !_configuration
        return 8
    endif
    Int capacity = JMap.getInt(_configuration, "pollingCapacity", 1)
    if capacity < 1 || capacity > 32
        return 8
    endif
    return capacity
EndFunction

Bool Function SetPollingCapacity(Int aiCapacity)
    if !_initialized || !_configuration || _configurationMutationInProgress || aiCapacity < 1 || aiCapacity > 32
        return False
    endif
    _configurationMutationInProgress = True
    JMap.setInt(_configuration, "pollingCapacity", aiCapacity)
    Bool saved = SaveConfiguration()
    _configurationMutationInProgress = False
    return saved
EndFunction

; Compatibility entry points for existing compiled callers.
Int Function CreateAdapter( \
    String asName, String asScript, String asFunction, String asReturnType, \
    String asTargetMode, String asTargetFormID, Int aiArguments, \
    Float afUpdateInterval, Int aiEnabled, String asTargetPlugin = "" \
)
    return CreateAdapterWithPriority(asName, asScript, asFunction, asReturnType, asTargetMode, asTargetFormID, aiArguments, afUpdateInterval, aiEnabled, asTargetPlugin, -1)
EndFunction

Bool Function UpdateAdapter( \
    Int aiAdapterID, String asName, String asScript, String asFunction, String asReturnType, \
    String asTargetMode, String asTargetFormID, Int aiArguments, \
    Float afUpdateInterval, Int aiEnabled, String asTargetPlugin = "" \
)
    return UpdateAdapterWithPriority(aiAdapterID, asName, asScript, asFunction, asReturnType, asTargetMode, asTargetFormID, aiArguments, afUpdateInterval, aiEnabled, asTargetPlugin, -1)
EndFunction


; ARGUS API INPUT TRIGGER CONFIGURATION
; Mode: 0 = Polling, 1 = Hotkey
; Edge: 0 = Press, 1 = Release, 2 = Both

Int Function GetAdapterTriggerMode(Int aiEntry)
    if aiEntry <= 0
        return 0
    endif
    return JMap.getInt(aiEntry, "triggerMode", 0)
EndFunction

Int Function GetAdapterTriggerKey(Int aiEntry)
    if aiEntry <= 0
        return -1
    endif
    return JMap.getInt(aiEntry, "triggerKey", -1)
EndFunction

Int Function GetAdapterTriggerEdge(Int aiEntry)
    if aiEntry <= 0
        return 0
    endif
    return JMap.getInt(aiEntry, "triggerEdge", 0)
EndFunction


; ARGUS API INPUT TRIGGER CONFIGURATION SETTER

Bool Function SetAdapterTriggerConfiguration(Int aiAdapterID, Int aiMode, Int aiKey, Int aiEdge)

    if _configurationMutationInProgress
        return False
    endif

    if aiMode < 0 || aiMode > 1
        return False
    endif

    if aiEdge < 0 || aiEdge > 2
        return False
    endif

    if aiMode == 1
        if aiKey < 1 || aiKey > 281
            return False
        endif
    else
        aiKey = -1
        aiEdge = 0
    endif

    Int ticket = PSFAPIExecutionManager.BeginRuleActionMutation()

    if ticket <= 0
        return False
    endif

    _configurationMutationInProgress = True

    Bool result = SetAdapterTriggerConfigurationInternal(aiAdapterID, aiMode, aiKey, aiEdge)

    _configurationMutationInProgress = False

    PSFAPIExecutionManager.EndRuleActionMutation(ticket)

    return result

EndFunction


Bool Function SetAdapterTriggerConfigurationInternal(Int aiAdapterID, Int aiMode, Int aiKey, Int aiEdge)

    if !_initialized || !_configuration || !_adapters
        return False
    endif

    Int entry = GetAdapterByID(aiAdapterID)

    if !entry
        return False
    endif

    Int oldMode = GetAdapterTriggerMode(entry)
    Int oldKey = GetAdapterTriggerKey(entry)
    Int oldEdge = GetAdapterTriggerEdge(entry)

    if oldMode == aiMode && oldKey == aiKey && oldEdge == aiEdge
        return True
    endif

    JMap.setInt(entry, "triggerMode", aiMode)
    JMap.setInt(entry, "triggerKey", aiKey)
    JMap.setInt(entry, "triggerEdge", aiEdge)

    _configurationRevision += 1

    if !SaveConfiguration()

        JMap.setInt(entry, "triggerMode", oldMode)
        JMap.setInt(entry, "triggerKey", oldKey)
        JMap.setInt(entry, "triggerEdge", oldEdge)

        _configurationRevision += 1

        return False

    endif

    return True

EndFunction
