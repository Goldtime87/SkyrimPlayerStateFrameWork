
Scriptname PSFRulePackageManager extends Quest

;==============================================================================
; Player State Framework
; Rule Package Manager
;
; Responsibilities:
;   - Build PSF rule packages using JContainers
;   - Save actual PSFMCMData player rules to JSON
;   - Load JSON rules back into PSFMCMData
;   - Preserve package information
;   - Preserve dependencies
;   - Preserve groups
;   - Preserve scalable actions[] structure
;   - Discover PSF rule packages
;   - Load selected PSF rule packages
;   - Delete PSF rule packages
;
; IMPORTANT:
;
;   PSFMCMData remains the authoritative runtime storage for player rules.
;
;   PSFRulePackageManager is responsible for persistence only.
;
;   PSFRuleManager is NOT involved in JSON persistence.
;
;   Current PSFMCMData runtime model supports one ActionID per rule.
;   The package format still supports multiple actions per rule.
;
; PACKAGE STORAGE:
;
;   All normal PSF rule packages are stored in:
;
;       JCUser\PSFRulePackages\
;
;   Example:
;
;       JCUser\
;           PSFRulePackages\
;               MovementNotifications.json
;               MovementSounds.json
;               SurvivalRules.json
;
;   The filename is the storage filename.
;
;   information.name is the user-facing package name.
;
;   information.id identifies the PSF package format.
;
;   information.type identifies the package as a RulePackage.
;
;==============================================================================


;==============================================================================
; REFERENCES
;==============================================================================

PSFMCMData Property MCMData Auto


;==============================================================================
; PACKAGE ROOT
;==============================================================================

Int _package

Int _information
Int _dependencies
Int _groups
Int _rules

Bool _initialized = False


;==============================================================================
; FILES
;==============================================================================

String Property PlayerRulesFileName = "PSF_PlayerRules.json" Auto

String Property TestFileName = "PSF_TestPackage.json" Auto

String Function GetPackageDirectoryPath()

    Return JContainers.userDirectory() + PackageDirectoryName + "/"

EndFunction
;==============================================================================
; PACKAGE DIRECTORY
;==============================================================================

String Property PackageDirectoryName = "PSFRulePackages" AutoReadOnly

String Property PackageExtension = ".json" AutoReadOnly


;==============================================================================
; PACKAGE INITIALIZATION
;==============================================================================

Function Initialize()

    ;----------------------------------------------------------------------
    ; Release previous package if one exists
    ;----------------------------------------------------------------------

    If _initialized

        If _package
            JValue.release(_package)
        EndIf

    EndIf


    ;----------------------------------------------------------------------
    ; Create package root
    ;----------------------------------------------------------------------

    _package = JMap.object()

    JValue.retain(_package, "PSFRulePackageManager")


    ;----------------------------------------------------------------------
    ; PACKAGE INFORMATION
    ;----------------------------------------------------------------------

    _information = JMap.object()

    JMap.setStr( \
        _information, \
        "id", \
        "PSF.PlayerRules" \
    )

    JMap.setStr( \
        _information, \
        "type", \
        "RulePackage" \
    )

    JMap.setStr( \
        _information, \
        "name", \
        "PSF Player Rules" \
    )

    JMap.setStr( \
        _information, \
        "version", \
        "1.0.0" \
    )

    JMap.setStr( \
        _information, \
        "author", \
        "PSF" \
    )

    JMap.setStr( \
        _information, \
        "description", \
        "Player State Framework rule package." \
    )

    JMap.setStr( \
        _information, \
        "psfVersion", \
        "1.0.0" \
    )


    ;----------------------------------------------------------------------
    ; DEPENDENCIES
    ;----------------------------------------------------------------------

    _dependencies = JMap.object()

    Int providersArray = JArray.object()
    Int statesArray = JArray.object()
    Int actionsArray = JArray.object()
    Int modsArray = JArray.object()

    JMap.setObj( \
        _dependencies, \
        "providers", \
        providersArray \
    )

    JMap.setObj( \
        _dependencies, \
        "states", \
        statesArray \
    )

    JMap.setObj( \
        _dependencies, \
        "actions", \
        actionsArray \
    )

    JMap.setObj( \
        _dependencies, \
        "mods", \
        modsArray \
    )


    ;----------------------------------------------------------------------
    ; GROUPS
    ;----------------------------------------------------------------------

    _groups = JArray.object()


    ;----------------------------------------------------------------------
    ; RULES
    ;----------------------------------------------------------------------

    _rules = JArray.object()


    ;----------------------------------------------------------------------
    ; Assemble package
    ;----------------------------------------------------------------------

    JMap.setObj( \
        _package, \
        "information", \
        _information \
    )

    JMap.setObj( \
        _package, \
        "dependencies", \
        _dependencies \
    )

    JMap.setObj( \
        _package, \
        "groups", \
        _groups \
    )

    JMap.setObj( \
        _package, \
        "rules", \
        _rules \
    )


    _initialized = True

EndFunction


;==============================================================================
; INITIALIZE RULE SET
;
; Used by normal player-rule saving.
;
; Keeps the original Initialize() function untouched so existing
; package-format diagnostics and tests continue to work.
;==============================================================================

Function InitializeForRuleSet(String asRuleSetName)

    ;----------------------------------------------------------------------
    ; Initialize the package structure first
    ;----------------------------------------------------------------------

    Initialize()


    ;----------------------------------------------------------------------
    ; Validate name
    ;----------------------------------------------------------------------

    If asRuleSetName == ""

        Debug.Trace( \
            "[PSFRulePackageManager] WARNING: Rule Set name is empty." \
        )

        asRuleSetName = "PSF Player Rules"

    EndIf


    ;----------------------------------------------------------------------
    ; Apply Rule Set name
    ;----------------------------------------------------------------------

    If _information

        JMap.setStr( \
            _information, \
            "name", \
            asRuleSetName \
        )

    EndIf


    Debug.Trace( \
        "[PSFRulePackageManager] Rule Set initialized: " + \
        asRuleSetName \
    )

EndFunction


;==============================================================================
; PACKAGE DIRECTORY
;==============================================================================

String Function GetPackageDirectory()

    Return \
        JContainers.userDirectory() + \
        PackageDirectoryName + \
        "\\"

EndFunction


;==============================================================================
; GET PACKAGE FILES
;
; Returns the JSON filenames in:
;
;     JCUser\PSFRulePackages\
;
;
String[] Function GetPackageFiles()

    String directoryPath = \
        GetPackageDirectory()

    Debug.Trace( \
        "[PSFRulePackageManager] Scanning package directory: " + \
        directoryPath \
    )

    String[] files = \
        JContainers.contentsOfDirectoryAtPath( \
            directoryPath, \
            PackageExtension \
        )

    If files == None

        Debug.Trace( \
            "[PSFRulePackageManager] No package files found." \
        )

        Return None

    EndIf

    Debug.Trace( \
        "[PSFRulePackageManager] Package files found: " + \
        files.Length \
    )

    Int i = 0

    While i < files.Length

        If StringUtil.Find(files[i], directoryPath, 0) == 0

            files[i] = StringUtil.Substring( \
                files[i], \
                StringUtil.GetLength(directoryPath) \
            )

        EndIf

        Debug.Trace( \
            "[PSFRulePackageManager] Package file[" + \
            i + \
            "] = " + \
            files[i] \
        )

        i += 1

    EndWhile

    Return files

EndFunction

;==============================================================================
; GET PACKAGE FILE NAME
;
; Returns the actual filename for a package list index.
;==============================================================================
String Function GetPackageFileName(Int aiIndex)

    String[] files = GetPackageFiles()

    If files == None
        Return ""
    EndIf

    If aiIndex < 0
        Return ""
    EndIf

    If aiIndex >= files.Length
        Return ""
    EndIf

    String fileName = files[aiIndex]

    Int slash = StringUtil.Find(fileName, "/", 0)

    While slash >= 0

        fileName = StringUtil.Substring(fileName, slash + 1)

        slash = StringUtil.Find(fileName, "/", 0)

    EndWhile

    slash = StringUtil.Find(fileName, "\\", 0)

    While slash >= 0

        fileName = StringUtil.Substring(fileName, slash + 1)

        slash = StringUtil.Find(fileName, "\\", 0)

    EndWhile

    Return fileName

EndFunction

;==============================================================================
; GET PACKAGE NAME
;
; Reads information.name directly from the selected JSON file.
;
; This intentionally does NOT depend on a second directory scan having
; exactly the same ordering as GetPackageFiles().
;==============================================================================

String Function GetPackageName(Int aiIndex)

    String fileName = \
        GetPackageFileName(aiIndex)


    If fileName == ""

        Return ""

    EndIf


    String filePath = \
        GetPackageDirectory() + \
        fileName


    If !JContainers.fileExistsAtPath(filePath)

        Return ""

    EndIf


    Int packageObject = \
        JValue.readFromFile(filePath)


    If !packageObject

        Debug.Trace( \
            "[PSFRulePackageManager] ERROR: Failed to read package: " + \
            filePath \
        )

        Return ""

    EndIf


    Int information = \
        JMap.getObj( \
            packageObject, \
            "information" \
        )


    String packageName = ""


    If information

        packageName = \
            JMap.getStr( \
                information, \
                "name" \
            )

    EndIf


    If packageName == ""

        packageName = \
            fileName

    EndIf


    JValue.release(packageObject)


    Return packageName

EndFunction



;==============================================================
;==============================================================================
; BUILD PLAYER RULE PACKAGE
;==============================================================================

Function BuildPlayerRulePackage()

    If !_initialized

        Initialize()

    EndIf


    If MCMData == None

        Debug.Trace( \
            "[PSFRulePackageManager] ERROR: MCMData is NONE." \
        )

        Return

    EndIf


    Int booleanCount = \
        MCMData.GetBooleanInstructionCount()

    Int numericCount = \
        MCMData.GetNumericInstructionCount()

    Int i = 0


    Debug.Trace( \
        "[PSFRulePackageManager] Building player rule package." \
    )

    Debug.Trace( \
        "[PSFRulePackageManager] Boolean rules: " + \
        booleanCount \
    )

    Debug.Trace( \
        "[PSFRulePackageManager] Numeric rules: " + \
        numericCount \
    )


    ;----------------------------------------------------------------------
    ; BOOLEAN RULES
    ;----------------------------------------------------------------------

    i = 0

    While i < booleanCount

        AddBooleanPlayerRule(i)

        i += 1

    EndWhile


    ;----------------------------------------------------------------------
    ; NUMERIC RULES
    ;----------------------------------------------------------------------

    i = 0

    While i < numericCount

        AddNumericPlayerRule(i)

        i += 1

    EndWhile


    Debug.Trace( \
        "[PSFRulePackageManager] Player rule package built." \
    )

EndFunction


;==============================================================================
; ADD BOOLEAN PLAYER RULE
;==============================================================================

Function AddBooleanPlayerRule(Int aiIndex)

    If MCMData == None
        Return
    EndIf


    ;----------------------------------------------------------------------
    ; Read runtime rule data
    ;----------------------------------------------------------------------

    Int ruleID = \
        MCMData.GetBooleanInstructionRuleID(aiIndex)

    String namespace = \
        MCMData.GetBooleanInstructionNamespace(aiIndex)

    Bool requiredValue = \
        MCMData.GetBooleanInstructionRequiredValue(aiIndex)

    Int actionID = \
        MCMData.GetBooleanInstructionActionID(aiIndex)

    Bool enabled = \
        MCMData.IsBooleanInstructionEnabled(aiIndex)

    Int sourceType = \
        MCMData.GetBooleanInstructionSourceType(aiIndex)

    String apiScript = \
        MCMData.GetBooleanInstructionAPIScript(aiIndex)

    String apiFunction = \
        MCMData.GetBooleanInstructionAPIFunction(aiIndex)

    String ruleMessage = \
        MCMData.GetBooleanInstructionMessage(aiIndex)

    Int executionMode = \
        MCMData.GetBooleanInstructionExecutionMode(aiIndex)

    Float executionInterval = \
        MCMData.GetBooleanInstructionExecutionInterval(aiIndex)


    ;----------------------------------------------------------------------
    ; RULE ROOT
    ;----------------------------------------------------------------------

    Int ruleObject = JMap.object()


    JMap.setStr( \
        ruleObject, \
        "packageRuleID", \
        "player.boolean." + ruleID \
    )


    JMap.setStr( \
        ruleObject, \
        "groupID", \
        "player" \
    )


    ; Permanent PSF runtime Rule ID

    JMap.setInt( \
        ruleObject, \
        "localRuleID", \
        ruleID \
    )


    JMap.setInt( \
        ruleObject, \
        "enabled", \
        BoolToInt(enabled) \
    )


    ; Current runtime model has one ActionID

    JMap.setInt( \
        ruleObject, \
        "actionID", \
        actionID \
    )


    ;----------------------------------------------------------------------
    ; SOURCE
    ;----------------------------------------------------------------------

    Int sourceObject = JMap.object()


    If sourceType == MCMData.SOURCE_API

        JMap.setStr( \
            sourceObject, \
            "type", \
            "API" \
        )

    Else

        JMap.setStr( \
            sourceObject, \
            "type", \
            "Adapter" \
        )

    EndIf


    JMap.setStr( \
        sourceObject, \
        "namespace", \
        namespace \
    )


    JMap.setStr( \
        sourceObject, \
        "script", \
        apiScript \
    )


    JMap.setStr( \
        sourceObject, \
        "function", \
        apiFunction \
    )


    JMap.setObj( \
        ruleObject, \
        "source", \
        sourceObject \
    )


    ;----------------------------------------------------------------------
    ; CONDITION
    ;----------------------------------------------------------------------

    Int conditionObject = JMap.object()


    ; 1 = Boolean

    JMap.setInt( \
        conditionObject, \
        "type", \
        1 \
    )


    JMap.setInt( \
        conditionObject, \
        "required", \
        BoolToInt(requiredValue) \
    )


    JMap.setObj( \
        ruleObject, \
        "condition", \
        conditionObject \
    )


    ;----------------------------------------------------------------------
    ; EXECUTION
    ;----------------------------------------------------------------------

    Int executionObject = JMap.object()


    JMap.setInt( \
        executionObject, \
        "mode", \
        executionMode \
    )


    JMap.setFlt( \
        executionObject, \
        "interval", \
        executionInterval \
    )


    JMap.setObj( \
        ruleObject, \
        "execution", \
        executionObject \
    )


    ;----------------------------------------------------------------------
    ; MESSAGE
    ;----------------------------------------------------------------------

    JMap.setStr( \
        ruleObject, \
        "message", \
        ruleMessage \
    )


    ;----------------------------------------------------------------------
    ; ACTIONS
    ;
    ; Current runtime model supports one ActionID.
    ;
    ; Package schema remains scalable and supports multiple actions.
    ;----------------------------------------------------------------------

    Int actionsArray = JArray.object()

    Int actionObject = JMap.object()


    JMap.setStr( \
        actionObject, \
        "action", \
        "PSF.ActionID" \
    )


    JMap.setInt( \
        actionObject, \
        "actionID", \
        actionID \
    )


    Int parameterObject = JMap.object()


    JMap.setInt( \
        parameterObject, \
        "actionID", \
        actionID \
    )


    JMap.setObj( \
        actionObject, \
        "parameters", \
        parameterObject \
    )


    JArray.addObj( \
        actionsArray, \
        actionObject \
    )


    JMap.setObj( \
        ruleObject, \
        "actions", \
        actionsArray \
    )


    ;----------------------------------------------------------------------
    ; ADD RULE
    ;----------------------------------------------------------------------

    JArray.addObj( \
        _rules, \
        ruleObject \
    )

EndFunction


;==============================================================================
; ADD NUMERIC PLAYER RULE
;==============================================================================

Function AddNumericPlayerRule(Int aiIndex)

    If MCMData == None
        Return
    EndIf


    ;----------------------------------------------------------------------
    ; Read runtime rule data
    ;----------------------------------------------------------------------

    Int ruleID = \
        MCMData.GetNumericInstructionRuleID(aiIndex)

    String namespace = \
        MCMData.GetNumericInstructionNamespace(aiIndex)

    Int operatorMode = \
        MCMData.GetNumericInstructionOperator(aiIndex)

    Float threshold = \
        MCMData.GetNumericInstructionThreshold(aiIndex)

    Int actionID = \
        MCMData.GetNumericInstructionActionID(aiIndex)

    Bool enabled = \
        MCMData.IsNumericInstructionEnabled(aiIndex)

    Int sourceType = \
        MCMData.GetNumericInstructionSourceType(aiIndex)

    String apiScript = \
        MCMData.GetNumericInstructionAPIScript(aiIndex)

    String apiFunction = \
        MCMData.GetNumericInstructionAPIFunction(aiIndex)

    String ruleMessage = \
        MCMData.GetNumericInstructionMessage(aiIndex)

    Int executionMode = \
        MCMData.GetNumericInstructionExecutionMode(aiIndex)

    Float executionInterval = \
        MCMData.GetNumericInstructionExecutionInterval(aiIndex)


    ;----------------------------------------------------------------------
    ; RULE ROOT
    ;----------------------------------------------------------------------

    Int ruleObject = JMap.object()


    JMap.setStr( \
        ruleObject, \
        "packageRuleID", \
        "player.numeric." + ruleID \
    )


    JMap.setStr( \
        ruleObject, \
        "groupID", \
        "player" \
    )


    ; Permanent PSF runtime Rule ID

    JMap.setInt( \
        ruleObject, \
        "localRuleID", \
        ruleID \
    )


    JMap.setInt( \
        ruleObject, \
        "enabled", \
        BoolToInt(enabled) \
    )


    ; Current runtime model has one ActionID

    JMap.setInt( \
        ruleObject, \
        "actionID", \
        actionID \
    )


    ;----------------------------------------------------------------------
    ; SOURCE
    ;----------------------------------------------------------------------

    Int sourceObject = JMap.object()


    If sourceType == MCMData.SOURCE_API

        JMap.setStr( \
            sourceObject, \
            "type", \
            "API" \
        )

    Else

        JMap.setStr( \
            sourceObject, \
            "type", \
            "Adapter" \
        )

    EndIf


    JMap.setStr( \
        sourceObject, \
        "namespace", \
        namespace \
    )


    JMap.setStr( \
        sourceObject, \
        "script", \
        apiScript \
    )


    JMap.setStr( \
        sourceObject, \
        "function", \
        apiFunction \
    )


    JMap.setObj( \
        ruleObject, \
        "source", \
        sourceObject \
    )


    ;----------------------------------------------------------------------
    ; CONDITION
    ;----------------------------------------------------------------------

    Int conditionObject = JMap.object()


    ; 0 = Numeric

    JMap.setInt( \
        conditionObject, \
        "type", \
        0 \
    )


    JMap.setInt( \
        conditionObject, \
        "operator", \
        operatorMode \
    )


    JMap.setFlt( \
        conditionObject, \
        "value", \
        threshold \
    )


    JMap.setObj( \
        ruleObject, \
        "condition", \
        conditionObject \
    )


    ;----------------------------------------------------------------------
    ; EXECUTION
    ;----------------------------------------------------------------------

    Int executionObject = JMap.object()


    JMap.setInt( \
        executionObject, \
        "mode", \
        executionMode \
    )


    JMap.setFlt( \
        executionObject, \
        "interval", \
        executionInterval \
    )


    JMap.setObj( \
        ruleObject, \
        "execution", \
        executionObject \
    )


    ;----------------------------------------------------------------------
    ; MESSAGE
    ;----------------------------------------------------------------------

    JMap.setStr( \
        ruleObject, \
        "message", \
        ruleMessage \
    )


    ;----------------------------------------------------------------------
    ; ACTIONS
    ;----------------------------------------------------------------------

    Int actionsArray = JArray.object()

    Int actionObject = JMap.object()


    JMap.setStr( \
        actionObject, \
        "action", \
        "PSF.ActionID" \
    )


    JMap.setInt( \
        actionObject, \
        "actionID", \
        actionID \
    )


    Int parameterObject = JMap.object()


    JMap.setInt( \
        parameterObject, \
        "actionID", \
        actionID \
    )


    JMap.setObj( \
        actionObject, \
        "parameters", \
        parameterObject \
    )


    JArray.addObj( \
        actionsArray, \
        actionObject \
    )


    JMap.setObj( \
        ruleObject, \
        "actions", \
        actionsArray \
    )


    ;----------------------------------------------------------------------
    ; ADD RULE
    ;----------------------------------------------------------------------

    JArray.addObj( \
        _rules, \
        ruleObject \
    )

EndFunction


;==============================================================================
; SAVE PLAYER RULES
;==============================================================================

Function SavePlayerRules(String asRuleSetName)

    If MCMData == None

        Debug.Trace( \
            "[PSFRulePackageManager] ERROR: Cannot save. MCMData is NONE." \
        )

        Return

    EndIf


    ;----------------------------------------------------------------------
    ; Validate Rule Set name
    ;----------------------------------------------------------------------

    If asRuleSetName == ""

        Debug.Trace( \
            "[PSFRulePackageManager] ERROR: Cannot save. Rule Set name is empty." \
        )

        Return

    EndIf


    Debug.Trace( \
        "[PSFRulePackageManager] Saving Rule Set: " + \
        asRuleSetName \
    )


    ;----------------------------------------------------------------------
    ; Build package from actual PSFMCMData
    ;----------------------------------------------------------------------

    InitializeForRuleSet(asRuleSetName)

    BuildPlayerRulePackage()


    ;----------------------------------------------------------------------
    ; Save package
    ;----------------------------------------------------------------------

    String fileName = \
        asRuleSetName + ".json"


    String filePath = \
        GetPackageDirectory() + \
        fileName


    JValue.writeToFile( \
        _package, \
        filePath \
    )


    Debug.Trace( \
        "[PSFRulePackageManager] Player rules saved to: " + \
        filePath \
    )


    Debug.Trace( \
        "[PSFRulePackageManager] Rule Set Name: " + \
        asRuleSetName \
    )


    Debug.Trace( \
        "[PSFRulePackageManager] Saved rule count: " + \
        JArray.count(_rules) \
    )

EndFunction


;==============================================================================
; LOAD PACKAGE BY INDEX
;
; Used by PSFPackageBrowserMCM.
;
; The Package Browser selects the package.
; This function then resolves the filename and loads it.
;==============================================================================

Bool Function LoadPackageByIndex(Int aiIndex)

    String fileName = \
        GetPackageFileName(aiIndex)


    If fileName == ""

        Debug.Trace( \
            "[PSFRulePackageManager] ERROR: Invalid package index: " + \
            aiIndex \
        )

        Return False

    EndIf


    Return \
        LoadPackageFile(fileName)

EndFunction


;==============================================================================
; LOAD PACKAGE FILE
;
; Loads an explicitly selected package from PSFRulePackages.
;==============================================================================

Bool Function LoadPackageFile(String asFileName)
    Int queueMutationTicket = PSFAPIExecutionManager.BeginRuleActionMutation()
    Bool queueMutationResult = LoadPackageFileH9B2Core(asFileName)
    if queueMutationTicket > 0
        PSFAPIExecutionManager.EndRuleActionMutation(queueMutationTicket)
    endif
    return queueMutationResult
EndFunction

Bool Function LoadPackageFileH9B2Core(String asFileName)
    If MCMData != None && MCMData.GlobalPersistencePresent()
        Debug.Trace("[PSF GLOBAL LIVE] Legacy destructive import blocked.")
        Return False
    EndIf

    If MCMData == None

        Debug.Trace( \
            "[PSFRulePackageManager] ERROR: Cannot load. MCMData is NONE." \
        )

        Return False

    EndIf


    If asFileName == ""

        Debug.Trace( \
            "[PSFRulePackageManager] ERROR: Package filename is empty." \
        )

        Return False

    EndIf


    ;----------------------------------------------------------------------
    ; Build package path
    ;----------------------------------------------------------------------

    String filePath = \
        GetPackageDirectory() + \
        asFileName


    ;----------------------------------------------------------------------
    ; Check file
    ;----------------------------------------------------------------------

    If !JContainers.fileExistsAtPath(filePath)

        Debug.Trace( \
            "[PSFRulePackageManager] ERROR: Package does not exist: " + \
            filePath \
        )

        Return False

    EndIf


    Debug.Trace( \
        "[PSFRulePackageManager] Loading package: " + \
        filePath \
    )


    ;----------------------------------------------------------------------
    ; Read JSON
    ;----------------------------------------------------------------------

    Int loadedPackage = \
        JValue.readFromFile(filePath)


    If !loadedPackage

        Debug.Trace( \
            "[PSFRulePackageManager] ERROR: Failed to load package." \
        )

        Return False

    EndIf


    ;----------------------------------------------------------------------
    ; Validate package information
    ;----------------------------------------------------------------------

    Int loadedInformation = \
        JMap.getObj( \
            loadedPackage, \
            "information" \
        )


    If !loadedInformation

        Debug.Trace( \
            "[PSFRulePackageManager] ERROR: Package has no information block." \
        )

        JValue.release(loadedPackage)

        Return False

    EndIf


    String packageID = \
        JMap.getStr( \
            loadedInformation, \
            "id" \
        )


    String packageType = \
        JMap.getStr( \
            loadedInformation, \
            "type" \
        )


    String packageName = \
        JMap.getStr( \
            loadedInformation, \
            "name" \
        )


    ;----------------------------------------------------------------------
    ; Validate PSF package type
    ;----------------------------------------------------------------------

    If packageID != "PSF.PlayerRules"

        Debug.Trace( \
            "[PSFRulePackageManager] ERROR: Invalid PSF package ID: " + \
            packageID \
        )

        JValue.release(loadedPackage)

        Return False

    EndIf


    If packageType != "RulePackage"

        Debug.Trace( \
            "[PSFRulePackageManager] ERROR: Invalid PSF package type: " + \
            packageType \
        )

        JValue.release(loadedPackage)

        Return False

    EndIf


    Debug.Trace( \
        "[PSFRulePackageManager] Package Name: " + \
        packageName \
    )


    ;----------------------------------------------------------------------
    ; Get rules array
    ;----------------------------------------------------------------------

    Int loadedRules = \
        JMap.getObj( \
            loadedPackage, \
            "rules" \
        )


    If !loadedRules

        Debug.Trace( \
            "[PSFRulePackageManager] ERROR: Package contains no rules array." \
        )

        JValue.release(loadedPackage)

        Return False

    EndIf


    Int ruleCount = \
        JArray.count(loadedRules)


    Debug.Trace( \
        "[PSFRulePackageManager] Rules found in package: " + \
        ruleCount \
    )


    ;----------------------------------------------------------------------
    ; Remove current player rules
    ;
    ; PSFMCMData remains authoritative.
    ;----------------------------------------------------------------------

    ClearCurrentPlayerRules()


    ;----------------------------------------------------------------------
    ; Import rules
    ;----------------------------------------------------------------------

    Int i = 0
    Int loadedCount = 0


    While i < ruleCount

        If ImportPackageRule( \
            JArray.getObj(loadedRules, i) \
        )

            loadedCount += 1

        EndIf


        i += 1

    EndWhile


    ;----------------------------------------------------------------------
    ; Release loaded package
    ;----------------------------------------------------------------------

    JValue.release(loadedPackage)


    Debug.Trace( \
        "[PSFRulePackageManager] Package loaded successfully." \
    )


    Debug.Trace( \
        "[PSFRulePackageManager] Imported rules: " + \
        loadedCount \
    )


    Return True

EndFunction


;==============================================================================
; LOAD PLAYER RULES
;
; LEGACY COMPATIBILITY FUNCTION
;
; This continues to load the old:
;
;     JCUser\PSF_PlayerRules.json
;
; Normal package loading should use:
;
;     LoadPackageByIndex()
;
;==============================================================================

Function LoadPlayerRules()
    Int queueMutationTicket = PSFAPIExecutionManager.BeginRuleActionMutation()
    LoadPlayerRulesH9B2Core()
    if queueMutationTicket > 0
        PSFAPIExecutionManager.EndRuleActionMutation(queueMutationTicket)
    endif
EndFunction

Function LoadPlayerRulesH9B2Core()

    If MCMData == None
        Debug.Trace("[PSFRulePackageManager] ERROR: Cannot load. MCMData is NONE.")
        Return
    EndIf

    String filePath = \
        GetPackageDirectoryPath() + PlayerRulesFileName

    Debug.Trace("[PSFRulePackageManager] Loading player rules from: " + filePath)

    If !JContainers.fileExistsAtPath(filePath)
        Debug.Trace("[PSFRulePackageManager] ERROR: Player rules file not found.")
        Return
    EndIf

    ;----------------------------------------------------------------------
    ; Check file
    ;----------------------------------------------------------------------

    If !JContainers.fileExistsAtPath(filePath)

        Debug.Trace( \
            "[PSFRulePackageManager] No player rule package found: " + \
            filePath \
        )

        Return

    EndIf


    Debug.Trace( \
        "[PSFRulePackageManager] Loading player rules from: " + \
        filePath \
    )


    ;----------------------------------------------------------------------
    ; Read JSON
    ;----------------------------------------------------------------------

    Int loadedPackage = \
        JValue.readFromFile(filePath)


    If !loadedPackage

        Debug.Trace( \
            "[PSFRulePackageManager] ERROR: Failed to load player rule package." \
        )

        Return

    EndIf


    ;----------------------------------------------------------------------
    ; Get rules array
    ;----------------------------------------------------------------------

    Int loadedRules = \
        JMap.getObj( \
            loadedPackage, \
            "rules" \
        )


    If !loadedRules

        Debug.Trace( \
            "[PSFRulePackageManager] ERROR: Package contains no rules array." \
        )

        JValue.release(loadedPackage)

        Return

    EndIf


    Int ruleCount = \
        JArray.count(loadedRules)


    Debug.Trace( \
        "[PSFRulePackageManager] Rules found in package: " + \
        ruleCount \
    )


    ;----------------------------------------------------------------------
    ; Read Rule Set name
    ;----------------------------------------------------------------------

    Int loadedInformation = \
        JMap.getObj( \
            loadedPackage, \
            "information" \
        )


    If loadedInformation

        String loadedRuleSetName = \
            JMap.getStr( \
                loadedInformation, \
                "name" \
            )


        If loadedRuleSetName != ""

            Debug.Trace( \
                "[PSFRulePackageManager] Rule Set Name: " + \
                loadedRuleSetName \
            )

        EndIf

    EndIf


    ;----------------------------------------------------------------------
    ; Remove current player rules
    ;----------------------------------------------------------------------

    ClearCurrentPlayerRules()


    ;----------------------------------------------------------------------
    ; Import rules
    ;----------------------------------------------------------------------

    Int i = 0
    Int loadedCount = 0


    While i < ruleCount

        If ImportPackageRule( \
            JArray.getObj(loadedRules, i) \
        )

            loadedCount += 1

        EndIf


        i += 1

    EndWhile


    ;----------------------------------------------------------------------
    ; Release loaded package
    ;----------------------------------------------------------------------

    JValue.release(loadedPackage)


    Debug.Trace( \
        "[PSFRulePackageManager] Player rules loaded successfully." \
    )


    Debug.Trace( \
        "[PSFRulePackageManager] Imported rules: " + \
        loadedCount \
    )

EndFunction


;==============================================================================
; DELETE PACKAGE
;==============================================================================

Bool Function DeletePackage(String asFileName)

    If asFileName == ""

        Debug.Trace( \
            "[PSFRulePackageManager] ERROR: Cannot delete empty filename." \
        )

        Return False

    EndIf


    String filePath = \
        GetPackageDirectory() + \
        asFileName


    If !JContainers.fileExistsAtPath(filePath)

        Debug.Trace( \
            "[PSFRulePackageManager] ERROR: Package does not exist: " + \
            filePath \
        )

        Return False

    EndIf


    JContainers.removeFileAtPath( \
        filePath \
    )


    Debug.Trace( \
        "[PSFRulePackageManager] Package deleted: " + \
        filePath \
    )


    Return True

EndFunction


;==============================================================================
; CLEAR CURRENT PLAYER RULES
;==============================================================================

Function ClearCurrentPlayerRules()
    Int queueMutationTicket = PSFAPIExecutionManager.BeginRuleActionMutation()
    ClearCurrentPlayerRulesH9B2Core()
    if queueMutationTicket > 0
        PSFAPIExecutionManager.EndRuleActionMutation(queueMutationTicket)
    endif
EndFunction

Function ClearCurrentPlayerRulesH9B2Core()
    If MCMData != None && MCMData.GlobalPersistencePresent()
        Debug.Trace("[PSF GLOBAL LIVE] Legacy destructive import blocked.")
        Return
    EndIf

    If MCMData == None
        Return
    EndIf


    ;----------------------------------------------------------------------
    ; Remove Boolean rules
    ;
    ; Always remove index 0 because RemoveBooleanInstruction()
    ; shifts the remaining rules down.
    ;----------------------------------------------------------------------

    Int booleanCount = \
        MCMData.GetBooleanInstructionCount()


    While booleanCount > 0

        MCMData.RemoveBooleanInstruction(0)

        booleanCount -= 1

    EndWhile


    ;----------------------------------------------------------------------
    ; Remove Numeric rules
    ;----------------------------------------------------------------------

    Int numericCount = \
        MCMData.GetNumericInstructionCount()


    While numericCount > 0

        MCMData.RemoveNumericInstruction(0)

        numericCount -= 1

    EndWhile


    Debug.Trace( \
        "[PSFRulePackageManager] Current player rules cleared." \
    )

EndFunction


;==============================================================================
; IMPORT PACKAGE RULE
;==============================================================================

Bool Function ImportPackageRule(Int aiRule)
    Int queueMutationTicket = PSFAPIExecutionManager.BeginRuleActionMutation()
    Bool queueMutationResult = ImportPackageRuleH9B2Core(aiRule)
    if queueMutationTicket > 0
        PSFAPIExecutionManager.EndRuleActionMutation(queueMutationTicket)
    endif
    return queueMutationResult
EndFunction

Bool Function ImportPackageRuleH9B2Core(Int aiRule)
    If MCMData != None && MCMData.GlobalPersistencePresent()
        Debug.Trace("[PSF GLOBAL LIVE] Legacy destructive import blocked.")
        Return False
    EndIf

    If !aiRule

        Debug.Trace( \
            "[PSFRulePackageManager] ERROR: Invalid rule object." \
        )

        Return False

    EndIf


    ;----------------------------------------------------------------------
    ; Basic information
    ;----------------------------------------------------------------------

    Int localRuleID = \
        JMap.getInt( \
            aiRule, \
            "localRuleID" \
        )


    Int enabledInt = \
        JMap.getInt( \
            aiRule, \
            "enabled" \
        )


    Bool enabled = \
        IntToBool(enabledInt)


    ;----------------------------------------------------------------------
    ; Source
    ;----------------------------------------------------------------------

    Int sourceObject = \
        JMap.getObj( \
            aiRule, \
            "source" \
        )


    If !sourceObject

        Debug.Trace( \
            "[PSFRulePackageManager] ERROR: Rule has no source." \
        )

        Return False

    EndIf


    String sourceType = \
        JMap.getStr( \
            sourceObject, \
            "type" \
        )


    String namespace = \
        JMap.getStr( \
            sourceObject, \
            "namespace" \
        )


    String apiScript = \
        JMap.getStr( \
            sourceObject, \
            "script" \
        )


    String apiFunction = \
        JMap.getStr( \
            sourceObject, \
            "function" \
        )


    ;----------------------------------------------------------------------
    ; Condition
    ;----------------------------------------------------------------------

    Int conditionObject = \
        JMap.getObj( \
            aiRule, \
            "condition" \
        )


    If !conditionObject

        Debug.Trace( \
            "[PSFRulePackageManager] ERROR: Rule has no condition." \
        )

        Return False

    EndIf


    Int conditionType = \
        JMap.getInt( \
            conditionObject, \
            "type" \
        )


    ;----------------------------------------------------------------------
    ; Execution
    ;----------------------------------------------------------------------

    Int executionObject = \
        JMap.getObj( \
            aiRule, \
            "execution" \
        )


    Int executionMode = \
        MCMData.EXECUTION_ONCE


    Float executionInterval = 0.0


    If executionObject

        executionMode = \
            JMap.getInt( \
                executionObject, \
                "mode" \
            )


        executionInterval = \
            JMap.getFlt( \
                executionObject, \
                "interval" \
            )

    EndIf


    ;----------------------------------------------------------------------
    ; Action ID
    ;----------------------------------------------------------------------

    Int actionID = \
        JMap.getInt( \
            aiRule, \
            "actionID" \
        )


    ;----------------------------------------------------------------------
    ; Message
    ;----------------------------------------------------------------------

    String ruleMessage = \
        JMap.getStr( \
            aiRule, \
            "message" \
        )


    ;----------------------------------------------------------------------
    ; BOOLEAN
    ;----------------------------------------------------------------------

    If conditionType == 1

        Bool requiredValue = \
            IntToBool( \
                JMap.getInt( \
                    conditionObject, \
                    "required" \
                ) \
            )


        Int newIndex = -1


        If sourceType == "API"

            newIndex = \
                MCMData.ImportBooleanAPIRule( \
                    apiScript, \
                    apiFunction, \
                    requiredValue, \
                    actionID, \
                    executionMode, \
                    executionInterval, \
                    enabled, \
                    ruleMessage \
                )

        Else

            newIndex = \
                MCMData.ImportBooleanAdapterRule( \
                    namespace, \
                    requiredValue, \
                    actionID, \
                    executionMode, \
                    executionInterval, \
                    enabled, \
                    ruleMessage \
                )

        EndIf


        If newIndex < 0

            Debug.Trace( \
                "[PSFRulePackageManager] ERROR: Failed to import Boolean rule " + \
                localRuleID \
            )

            Return False

        EndIf


        ;------------------------------------------------------------------
        ; Restore permanent PSF Rule ID
        ;----------------------------------------------------------------------

        MCMData.RestoreBooleanInstructionRuleID( \
            newIndex, \
            localRuleID \
        )


        Debug.Trace( \
            "[PSFRulePackageManager] Imported Boolean rule ID " + \
            localRuleID + \
            " as index " + \
            newIndex \
        )


        Return True

    EndIf


    ;----------------------------------------------------------------------
    ; NUMERIC
    ;----------------------------------------------------------------------

    If conditionType == 0

        Int operatorMode = \
            JMap.getInt( \
                conditionObject, \
                "operator" \
            )


        Float threshold = \
            JMap.getFlt( \
                conditionObject, \
                "value" \
            )


        Int newIndex = -1


        If sourceType == "API"

            newIndex = \
                MCMData.ImportNumericAPIRule( \
                    apiScript, \
                    apiFunction, \
                    operatorMode, \
                    threshold, \
                    actionID, \
                    executionMode, \
                    executionInterval, \
                    enabled, \
                    ruleMessage \
                )

        Else

            newIndex = \
                MCMData.ImportNumericAdapterRule( \
                    namespace, \
                    operatorMode, \
                    threshold, \
                    actionID, \
                    executionMode, \
                    executionInterval, \
                    enabled, \
                    ruleMessage \
                )

        EndIf


        If newIndex < 0

            Debug.Trace( \
                "[PSFRulePackageManager] ERROR: Failed to import Numeric rule " + \
                localRuleID \
            )

            Return False

        EndIf


        ;------------------------------------------------------------------
        ; Restore permanent PSF Rule ID
        ;----------------------------------------------------------------------

        MCMData.RestoreNumericInstructionRuleID( \
            newIndex, \
            localRuleID \
        )


        Debug.Trace( \
            "[PSFRulePackageManager] Imported Numeric rule ID " + \
            localRuleID + \
            " as index " + \
            newIndex \
        )


        Return True

    EndIf


    ;----------------------------------------------------------------------
    ; UNKNOWN CONDITION TYPE
    ;----------------------------------------------------------------------

    Debug.Trace( \
        "[PSFRulePackageManager] ERROR: Unknown condition type " + \
        conditionType \
    )


    Return False

EndFunction


;==============================================================================
; BOOLEAN / INTEGER HELPERS
;==============================================================================

Int Function BoolToInt(Bool abValue)

    If abValue

        Return 1

    EndIf


    Return 0

EndFunction


Bool Function IntToBool(Int aiValue)

    If aiValue != 0

        Return True

    EndIf


    Return False

EndFunction


;==============================================================================
; TEST GROUP
;
; Retained for package-format diagnostics.
;==============================================================================

Function TestAddGroup()

    If !_initialized
        Initialize()
    EndIf


    Int groupObject = JMap.object()


    JMap.setStr( \
        groupObject, \
        "id", \
        "survival" \
    )


    JMap.setStr( \
        groupObject, \
        "name", \
        "Survival Rules" \
    )


    JMap.setStr( \
        groupObject, \
        "description", \
        "Rules related to player survival." \
    )


    JArray.addObj( \
        _groups, \
        groupObject \
    )

EndFunction


;==============================================================================
; TEST RULE
;
; Retained for package-format diagnostics.
;
; IMPORTANT:
;   This deliberately uses localRuleID = 0.
;   It is NOT a test of the real persistent Rule ID system.
;==============================================================================

Function TestAddRule()

    If !_initialized
        Initialize()
    EndIf


    ;----------------------------------------------------------------------
    ; Rule root
    ;----------------------------------------------------------------------

    Int ruleObject = JMap.object()


    JMap.setStr( \
        ruleObject, \
        "packageRuleID", \
        "test.health_low" \
    )


    JMap.setStr( \
        ruleObject, \
        "groupID", \
        "survival" \
    )


    JMap.setInt( \
        ruleObject, \
        "localRuleID", \
        0 \
    )


    JMap.setInt( \
        ruleObject, \
        "enabled", \
        1 \
    )


    JMap.setInt( \
        ruleObject, \
        "actionID", \
        3 \
    )


    ;----------------------------------------------------------------------
    ; SOURCE
    ;----------------------------------------------------------------------

    Int sourceObject = JMap.object()


    JMap.setStr( \
        sourceObject, \
        "type", \
        "Adapter" \
    )


    JMap.setStr( \
        sourceObject, \
        "namespace", \
        "skyrim.player.health" \
    )


    JMap.setStr( \
        sourceObject, \
        "script", \
        "" \
    )


    JMap.setStr( \
        sourceObject, \
        "function", \
        "" \
    )


    JMap.setObj( \
        ruleObject, \
        "source", \
        sourceObject \
    )


    ;----------------------------------------------------------------------
    ; CONDITION
    ;----------------------------------------------------------------------

    Int conditionObject = JMap.object()


    JMap.setInt( \
        conditionObject, \
        "type", \
        0 \
    )


    JMap.setInt( \
        conditionObject, \
        "operator", \
        0 \
    )


    JMap.setFlt( \
        conditionObject, \
        "value", \
        50.0 \
    )


    JMap.setObj( \
        ruleObject, \
        "condition", \
        conditionObject \
    )


    ;----------------------------------------------------------------------
    ; EXECUTION
    ;----------------------------------------------------------------------

    Int executionObject = JMap.object()


    JMap.setInt( \
        executionObject, \
        "mode", \
        0 \
    )


    JMap.setFlt( \
        executionObject, \
        "interval", \
        0.0 \
    )


    JMap.setObj( \
        ruleObject, \
        "execution", \
        executionObject \
    )


    ;----------------------------------------------------------------------
    ; MESSAGE
    ;----------------------------------------------------------------------

    JMap.setStr( \
        ruleObject, \
        "message", \
        "Health is low" \
    )


    ;----------------------------------------------------------------------
    ; ACTIONS
    ;----------------------------------------------------------------------

    Int actionsArray = JArray.object()


    Int notificationAction = JMap.object()


    JMap.setStr( \
        notificationAction, \
        "action", \
        "PSF.Notification" \
    )


    JMap.setInt( \
        notificationAction, \
        "actionID", \
        3 \
    )


    Int notificationParameters = JMap.object()


    JMap.setStr( \
        notificationParameters, \
        "message", \
        "Health is low" \
    )


    JMap.setObj( \
        notificationAction, \
        "parameters", \
        notificationParameters \
    )


    JArray.addObj( \
        actionsArray, \
        notificationAction \
    )


    Int spellAction = JMap.object()


    JMap.setStr( \
        spellAction, \
        "action", \
        "PSF.ApplySpell" \
    )


    Int spellParameters = JMap.object()


    JMap.setStr( \
        spellParameters, \
        "spell", \
        "TestHealthSpell" \
    )


    JMap.setObj( \
        spellAction, \
        "parameters", \
        spellParameters \
    )


    JArray.addObj( \
        actionsArray, \
        spellAction \
    )


    JMap.setObj( \
        ruleObject, \
        "actions", \
        actionsArray \
    )


    ;----------------------------------------------------------------------
    ; Add rule
    ;----------------------------------------------------------------------

    JArray.addObj( \
        _rules, \
        ruleObject \
    )

EndFunction


;==============================================================================
; TEST SAVE PACKAGE
;==============================================================================

Function TestSavePackage()

    If !_initialized
        Initialize()
    EndIf


    String filePath = \
        JContainers.userDirectory() + \
        TestFileName


    JValue.writeToFile( \
        _package, \
        filePath \
    )


    Debug.Trace( \
        "[PSFRulePackageManager] Test package saved to: " + \
        filePath \
    )

EndFunction


;==============================================================================
; TEST LOAD PACKAGE
;==============================================================================

Function TestLoadPackage()

    String filePath = \
        JContainers.userDirectory() + \
        TestFileName


    If !JContainers.fileExistsAtPath(filePath)

        Debug.Trace( \
            "[PSFRulePackageManager] Test package file does not exist: " + \
            filePath \
        )

        Return

    EndIf


    Int loadedPackage = \
        JValue.readFromFile(filePath)


    If !loadedPackage

        Debug.Trace( \
            "[PSFRulePackageManager] ERROR: Failed to load test package." \
        )

        Return

    EndIf


    ;----------------------------------------------------------------------
    ; INFORMATION
    ;----------------------------------------------------------------------

    Int loadedInformation = \
        JMap.getObj( \
            loadedPackage, \
            "information" \
        )


    String packageID = \
        JMap.getStr( \
            loadedInformation, \
            "id" \
        )


    String packageName = \
        JMap.getStr( \
            loadedInformation, \
            "name" \
        )


    String packageVersion = \
        JMap.getStr( \
            loadedInformation, \
            "version" \
        )


    ;----------------------------------------------------------------------
    ; RULES
    ;----------------------------------------------------------------------

    Int loadedRules = \
        JMap.getObj( \
            loadedPackage, \
            "rules" \
        )


    Int ruleCount = \
        JArray.count(loadedRules)


    ;----------------------------------------------------------------------
    ; VERIFICATION
    ;----------------------------------------------------------------------

    Debug.Trace( \
        "[PSFRulePackageManager] Package loaded successfully." \
    )


    Debug.Trace( \
        "[PSFRulePackageManager] ID: " + \
        packageID \
    )


    Debug.Trace( \
        "[PSFRulePackageManager] Name: " + \
        packageName \
    )


    Debug.Trace( \
        "[PSFRulePackageManager] Version: " + \
        packageVersion \
    )


    Debug.Trace( \
        "[PSFRulePackageManager] Rule count: " + \
        ruleCount \
    )


    ;----------------------------------------------------------------------
    ; VERIFY FIRST RULE
    ;----------------------------------------------------------------------

    If ruleCount > 0

        Int loadedRule = \
            JArray.getObj( \
                loadedRules, \
                0 \
            )


        String packageRuleID = \
            JMap.getStr( \
                loadedRule, \
                "packageRuleID" \
            )


        String groupID = \
            JMap.getStr( \
                loadedRule, \
                "groupID" \
            )


        Int loadedActions = \
            JMap.getObj( \
                loadedRule, \
                "actions" \
            )


        Int actionCount = \
            JArray.count(loadedActions)


        Debug.Trace( \
            "[PSFRulePackageManager] First rule: " + \
            packageRuleID \
        )


        Debug.Trace( \
            "[PSFRulePackageManager] Group: " + \
            groupID \
        )


        Debug.Trace( \
            "[PSFRulePackageManager] Action count: " + \
            actionCount \
        )

    EndIf


    ;----------------------------------------------------------------------
    ; RELEASE
    ;----------------------------------------------------------------------

    JValue.release(loadedPackage)

EndFunction


;==============================================================================
; COMPLETE TEST
;
; This can still be called manually for package-format testing.
;==============================================================================

Function TestPersistence()

    Debug.Trace( \
        "[PSFRulePackageManager] Starting persistence test." \
    )


    Initialize()

    TestAddGroup()

    TestAddRule()

    TestSavePackage()

    TestLoadPackage()


    Debug.Trace( \
        "[PSFRulePackageManager] Persistence test complete." \
    )

EndFunction


;==============================================================================
; ON INIT
;
; IMPORTANT:
;   Do NOT automatically create a test package here.
;==============================================================================

Event OnInit()

    Debug.Trace( \
        "[PSFRulePackageManager] Initialized." \
    )

EndEvent

;==============================================================================
; 146.2A - local selected-rule drafts. No changes to live rules or API configs.
; Separate type/ID intentionally prevents the legacy destructive package loader
; from treating these files as portable rule packages.
;==============================================================================
String Function PackageBaseName(String asPath)
    Int slash = StringUtil.Find(asPath, "/", 0)
    While slash >= 0
        asPath = StringUtil.Substring(asPath, slash + 1)
        slash = StringUtil.Find(asPath, "/", 0)
    EndWhile
    slash = StringUtil.Find(asPath, "\\", 0)
    While slash >= 0
        asPath = StringUtil.Substring(asPath, slash + 1)
        slash = StringUtil.Find(asPath, "\\", 0)
    EndWhile
    Return asPath
EndFunction

Bool Function IsSafePackageFileName(String asFileName)
    Int size = StringUtil.GetLength(asFileName)
    If size < 6 || size > 200
        Return False
    EndIf
    If PackageBaseName(asFileName) != asFileName || StringUtil.Find(asFileName, ":", 0) >= 0 || StringUtil.Find(asFileName, "..", 0) >= 0
        Return False
    EndIf
    Return StringUtil.Substring(asFileName, size - 5, 5) == ".json"
EndFunction

Bool Function IsSafeDraftName(String asName)
    Int size = StringUtil.GetLength(asName)
    Int i = 0
    String allowed = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789 _-"
    If size < 1 || size > 64
        Return False
    EndIf
    If StringUtil.Substring(asName, 0, 1) == " " || StringUtil.Substring(asName, size - 1, 1) == " "
        Return False
    EndIf
    While i < size
        If StringUtil.Find(allowed, StringUtil.Substring(asName, i, 1), 0) < 0
            Return False
        EndIf
        i += 1
    EndWhile
    Return True
EndFunction

Int Function ReadPackagePreview(String asFileName)
    String filePath = ""
    Int root = 0
    If !IsSafePackageFileName(asFileName)
        Return 0
    EndIf
    filePath = GetPackageDirectory() + asFileName
    If !JContainers.fileExistsAtPath(filePath)
        Return 0
    EndIf
    root = JValue.readFromFile(filePath)
    If root > 0
        If !JValue.isMap(root)
            Return 0
        EndIf
        JValue.retain(root)
    EndIf
    Return root
EndFunction

Bool Function ValidateDraftRuleIDs(Int[] aiIDs, Int aiCount, Bool abNumeric)
    Int i = 0
    Int j = 0
    Int index = -1
    If aiCount < 0 || aiCount > 64 || aiCount > aiIDs.Length
        Return False
    EndIf
    While i < aiCount
        If abNumeric
            index = MCMData.FindNumericRuleIndexByID(aiIDs[i])
        Else
            index = MCMData.FindBooleanRuleIndexByID(aiIDs[i])
        EndIf
        If index < 0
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

Bool Function SaveSelectedRuleDraft(String asName, Int[] aiBooleanIDs, Int aiBooleanCount, Int[] aiNumericIDs, Int aiNumericCount)
    Int i = 0
    Int index = -1
    String fileName = ""
    String filePath = ""
    Int check = 0
    Int info = 0
    Int rules = 0
    Bool success = False
    If MCMData == None || !IsSafeDraftName(asName) || aiBooleanCount + aiNumericCount <= 0
        Return False
    EndIf
    If !ValidateDraftRuleIDs(aiBooleanIDs, aiBooleanCount, False) || !ValidateDraftRuleIDs(aiNumericIDs, aiNumericCount, True)
        Debug.Trace("[PSFRulePackageManager] Draft selection contains invalid or stale rule IDs.")
        Return False
    EndIf
    fileName = "ArgusDraft_" + asName + ".json"
    filePath = GetPackageDirectory() + fileName
    If fileName == PlayerRulesFileName || JContainers.fileExistsAtPath(filePath)
        Debug.Trace("[PSFRulePackageManager] Draft name already exists: " + fileName)
        Return False
    EndIf
    InitializeForRuleSet(asName)
    JMap.setStr(_information, "id", "Argus.RulePackageDraft")
    JMap.setStr(_information, "type", "RulePackageDraft")
    JMap.setStr(_information, "description", "Local rule selection draft. API dependencies not bundled. Do not distribute.")
    i = 0
    While i < aiBooleanCount
        index = MCMData.FindBooleanRuleIndexByID(aiBooleanIDs[i])
        If index < 0
            Return False
        EndIf
        AddBooleanPlayerRule(index)
        i += 1
    EndWhile
    i = 0
    While i < aiNumericCount
        index = MCMData.FindNumericRuleIndexByID(aiNumericIDs[i])
        If index < 0
            Return False
        EndIf
        AddNumericPlayerRule(index)
        i += 1
    EndWhile
    If JArray.count(_rules) != aiBooleanCount + aiNumericCount || JContainers.fileExistsAtPath(filePath)
        Return False
    EndIf
    JValue.writeToFile(_package, filePath)
    check = ReadPackagePreview(fileName)
    If check > 0
        info = JMap.getObj(check, "information")
        rules = JMap.getObj(check, "rules")
        If JValue.isMap(info) && JValue.isArray(rules)
            success = JMap.getStr(info, "type") == "RulePackageDraft" && JMap.getStr(info, "name") == asName && JArray.count(rules) == aiBooleanCount + aiNumericCount
        EndIf
        If success
            i = 0
            While i < aiBooleanCount && success
                Int row = JArray.getObj(rules, i)
                Int condition = JMap.getObj(row, "condition")
                success = JMap.getInt(row, "localRuleID", -1) == aiBooleanIDs[i] && JMap.getInt(condition, "type", -1) == 1
                i += 1
            EndWhile
            i = 0
            While i < aiNumericCount && success
                Int numericRow = JArray.getObj(rules, aiBooleanCount + i)
                Int numericCondition = JMap.getObj(numericRow, "condition")
                success = JMap.getInt(numericRow, "localRuleID", -1) == aiNumericIDs[i] && JMap.getInt(numericCondition, "type", -1) == 0
                i += 1
            EndWhile
        EndIf
        JValue.release(check)
    EndIf
    Debug.Trace("[PSFRulePackageManager] Draft saved and verified=" + success + " File=" + fileName)
    Return success
EndFunction

Bool Function DeleteSelectedRuleDraft(String asFileName)
    Int root = 0
    Int info = 0
    Bool isDraft = False
    String filePath = ""
    If !IsSafePackageFileName(asFileName) || StringUtil.Find(asFileName, "ArgusDraft_", 0) != 0 || asFileName == PlayerRulesFileName
        Return False
    EndIf
    root = ReadPackagePreview(asFileName)
    If root <= 0
        Return False
    EndIf
    info = JMap.getObj(root, "information")
    If JValue.isMap(info)
        isDraft = JMap.getStr(info, "type") == "RulePackageDraft" && JMap.getStr(info, "id") == "Argus.RulePackageDraft"
    EndIf
    JValue.release(root)
    If !isDraft
        Return False
    EndIf
    filePath = GetPackageDirectory() + asFileName
    JContainers.removeFileAtPath(filePath)
    Return !JContainers.fileExistsAtPath(filePath)
EndFunction

; RC: portable version 1. Only safe filenames in the package directory.
Bool Function RCDeleteFile(String fileName)
    If !IsSafePackageFileName(fileName) || fileName == PlayerRulesFileName
        Return False
    EndIf
    String path = GetPackageDirectory() + fileName
    If !JContainers.fileExistsAtPath(path)
        Return False
    EndIf
    JContainers.removeFileAtPath(path)
    Return !JContainers.fileExistsAtPath(path)
EndFunction

; Compare complete invocation parameters, ignoring local IDs and display names.
String Function RCArgSignature(Int arg)
    String kind = JMap.getStr(arg, "type")
    String value = ""
    If kind == "Int"
        value = JMap.getInt(arg, "intValue") as String
    ElseIf kind == "Float"
        value = JMap.getFlt(arg, "floatValue") as String
    ElseIf kind == "Bool"
        value = JMap.getInt(arg, "boolValue") as String
    ElseIf kind == "String"
        value = JMap.getStr(arg, "stringValue")
    ElseIf kind == "Spell"
        value = JMap.getStr(arg, "spellValue")
    ElseIf kind == "Form" || kind == "Perk" || kind == "Faction"
        value = JMap.getStr(arg, "formValue")
    ElseIf kind == "Actor" || kind == "ObjectReference"
        Int refMode = JMap.getInt(arg, "referenceMode")
        value = refMode as String

        If refMode == 3

            ObjectReference specificRef = JMap.getForm(arg, "referenceForm") as ObjectReference

            String refPlugin = ""
            String refLocalID = ""

            If specificRef != None && MCMData != None

                PSFServiceHub hub = MCMData.RCGetHub()

                If hub != None

                    PSFAPIExecutionManager exec = hub.GetAPIExecutionManager()

                    If exec != None
                        refPlugin = exec.GetPersistentReferencePlugin(specificRef)
                        refLocalID = exec.GetPersistentReferenceLocalID(specificRef)
                    EndIf

                EndIf

            EndIf

            If refPlugin != "" && refLocalID != ""
                value += "|" + refPlugin + "|" + refLocalID
            Else
                value += "|UNRESOLVED"
            EndIf

        EndIf
    EndIf
    Return kind + ":" + StringUtil.GetLength(value) + ":" + value
EndFunction

String Function RCInvocation(Int entry)
    If !JValue.isMap(entry)
        Return ""
    EndIf
    String result = JMap.getStr(entry, "script") + "|" + JMap.getStr(entry, "function") + "|" + JMap.getStr(entry, "returnType") + "|" + RCTargetSignature(entry)
    Int args = JMap.getObj(entry, "arguments")
    Int i = 0
    While i < JArray.count(args)
        result += "|" + RCArgSignature(JArray.getObj(args, i))
        i += 1
    EndWhile
    Return result
EndFunction

; Portable targets must use plugin-relative identity. Legacy player ID is normalized.
Int Function RCCopyEntry(Int entry)
    If !JValue.isMap(entry)
        RCExportReject("API configuration not found or not a map.")
        Return 0
    EndIf
    Int copy = JValue.deepCopy(entry)
    If JMap.getStr(copy, "targetMode") == "I" && JMap.getStr(copy, "targetPlugin") == ""
        PSFServiceHub hub = MCMData.RCGetHub()
        If hub == None
            RCExportReject("API service hub unavailable while normalizing legacy target.")
            Return 0
        EndIf
        PSFAPIExecutionManager exec = hub.GetAPIExecutionManager()
        If exec == None || JMap.getStr(copy, "script") != "Actor"
            RCExportReject("Legacy API target is not a supported player Actor reference.")
            Return 0
        EndIf
        If exec.DecodeFullRuntimeFormID(JMap.getStr(copy, "targetFormID")) != 20
            RCExportReject("Legacy API target is not the player reference (0x14).")
            Return 0
        EndIf
        JMap.setStr(copy, "targetPlugin", "Skyrim.esm")
        JMap.setStr(copy, "targetFormID", "14")
    EndIf
    Return copy
EndFunction

Bool Function RCValidateEntry(Int entry, Bool abIsAction)
    PSFServiceHub hub = MCMData.RCGetHub()
    If hub == None || !JValue.isMap(entry)
        Return RCExportReject("API service hub or configuration entry unavailable.")
    EndIf
    PSFAPIManager meta = hub.GetAPIManager()
    PSFAPIExecutionManager exec = hub.GetAPIExecutionManager()
    PSFAPIConfigurationManager inputs = hub.GetAPIConfigurationManager()
    PSFAPIActionConfigurationManager actions = hub.GetAPIActionConfigurationManager()
    If exec == None || inputs == None || actions == None
        Return RCExportReject("API metadata or configuration manager unavailable.")
    EndIf
    Int idValue = JMap.getInt(entry, "id", -1)
    If idValue < 1 || idValue >= 2147483646
        Return RCExportReject("Invalid API configuration ID: " + idValue)
    EndIf
    PSFLogging.WriteLog(6, "[ARGUS RC DIAG] Entry validation: " + JMap.getStr(entry, "script") + "." + JMap.getStr(entry, "function") + " action=" + abIsAction)
    If abIsAction
        If !actions.ValidateActionEntry(entry, idValue + 1)
            Return RCExportReject("Saved API action definition failed validation. ID=" + idValue)
        EndIf
    ElseIf !inputs.ValidateAdapterEntry(entry, idValue + 1)
        Return RCExportReject("Saved API input definition failed validation. ID=" + idValue)
    EndIf
    String sTargetScript = JMap.getStr(entry, "script")
    String functionName = JMap.getStr(entry, "function")
    String mode = JMap.getStr(entry, "targetMode")
    Bool useLiveSignature = abIsAction && mode == "G"

    If abIsAction && mode == "I"
        If meta == None || !meta.IsReady()
            useLiveSignature = True
        Else
            Int instanceScriptObject = meta.FindScript(sTargetScript)
            If instanceScriptObject <= 0
                useLiveSignature = True
            ElseIf meta.FindFunction(instanceScriptObject, functionName) <= 0
                useLiveSignature = True
            EndIf
        EndIf
    EndIf

    If !abIsAction && PSFAPIAdapter.RequiresLiveInputSignature(entry, meta)
        useLiveSignature = True
    EndIf
    String liveSignature = ""
    Int fn = 0

    If useLiveSignature

        If !abIsAction && PSFAPIAdapter.BuildLiveInputSignature(entry) == ""
            Debug.Trace("[LIVE EXPORT CHECK] ID=" + idValue + " API=" + sTargetScript + "." + functionName)
            Debug.Trace("[LIVE EXPORT CHECK] Mode=" + mode + " Return=" + JMap.getStr(entry, "returnType"))
            Debug.Trace("[LIVE EXPORT CHECK] Target=" + JMap.getStr(entry, "targetFormID"))
            Debug.Trace("[LIVE EXPORT CHECK] Plugin=" + JMap.getStr(entry, "targetPlugin"))
            Debug.Trace("[LIVE EXPORT CHECK] HasPlugin=" + JMap.hasKey(entry, "targetPlugin"))
            Debug.Trace("[LIVE EXPORT CHECK] PluginType=" + JMap.valueType(entry, "targetPlugin"))

            Int diagArgs = JMap.getObj(entry, "arguments")
            Debug.Trace("[LIVE EXPORT CHECK] ArgumentsArray=" + JValue.isArray(diagArgs))

            If JValue.isArray(diagArgs)
                Int diagIndex = 0
                Int diagCount = JArray.count(diagArgs)

                Debug.Trace("[LIVE EXPORT CHECK] ArgumentCount=" + diagCount)

                While diagIndex < diagCount
                    Debug.Trace("[LIVE EXPORT CHECK] Arg=" + diagIndex + " Type=" + JMap.getStr(JArray.getObj(diagArgs, diagIndex), "type"))
                    diagIndex += 1
                EndWhile
            EndIf

            Return RCExportReject("Unsupported live API input definition. ID=" + idValue + " " + sTargetScript + "." + functionName)
        EndIf

        If !PSFAPIExecutionManager.BridgeIsReady()
            Return RCExportReject("Native API bridge unavailable.")
        EndIf

        If mode == "G"
            If JMap.getStr(entry, "targetFormID") != "0" || JMap.getStr(entry, "targetPlugin") != ""
                Return RCExportReject("Invalid global API target.")
            EndIf
            liveSignature = PSFAPIExecutionManager.InspectGlobalAPISignature(sTargetScript, functionName)

        ElseIf mode == "I"
            If sTargetScript != "Actor" && sTargetScript != "ObjectReference" && sTargetScript != "Spell"
                Return RCExportReject("Unsupported live instance target type.")
            EndIf
            If JMap.getStr(entry, "targetPlugin") == ""
                Return RCExportReject("Persistent instance target required.")
            EndIf
            If exec.ResolveSavedAPIActionTarget(entry) == None
                Return RCExportReject("Instance target could not be resolved.")
            EndIf
            If !abIsAction

                ObjectReference liveInputTarget = exec.ResolveSavedAPIInputTarget(entry)

                If liveInputTarget == None
                    Return RCExportReject("Live instance input target could not be resolved.")
                EndIf

                If sTargetScript == "Actor" && (liveInputTarget as Actor) == None
                    Return RCExportReject("Live instance input requires an Actor.")
                EndIf

            EndIf

            liveSignature = PSFAPIExecutionManager.InspectInstanceAPISignature(sTargetScript, functionName)

        Else
            Return RCExportReject("Unsupported live invocation mode.")
        EndIf

        PSFLogging.WriteLog(6, "[LIVE API IMPORT] " + sTargetScript + "." + functionName + " = " + liveSignature)

        If liveSignature == ""
            Return RCExportReject("Live API function unavailable: " + sTargetScript + "." + functionName)
        EndIf

    Else

        ; ResolveAPIFunction returns a rule classification, not a catalogue handle.
        If meta == None || !meta.IsReady()
            Return RCExportReject("API catalogue is not ready.")
        EndIf
        PSFLogging.WriteLog(6, "[ARGUS RC DIAG] FindScript start: " + sTargetScript)
        Int targetScriptObject = meta.FindScript(sTargetScript)
        PSFLogging.WriteLog(6, "[ARGUS RC DIAG] FindScript returned=" + targetScriptObject)
        If targetScriptObject <= 0
            Return RCExportReject("API script not found: " + sTargetScript)
        EndIf
        PSFLogging.WriteLog(6, "[ARGUS RC DIAG] FindFunction start: " + functionName)
        fn = meta.FindFunction(targetScriptObject, functionName)
        PSFLogging.WriteLog(6, "[ARGUS RC DIAG] FindFunction returned=" + fn)
        If fn <= 0
            Return RCExportReject("API function not found: " + sTargetScript + "." + functionName)
        EndIf
        String returnKind = meta.GetFunctionReturnType(fn)
        If abIsAction && (returnKind == "Void" || returnKind == "")
            returnKind = "None"
        EndIf
        If returnKind != JMap.getStr(entry, "returnType")
            Return RCExportReject("API return type mismatch: " + returnKind + " vs " + JMap.getStr(entry, "returnType"))
        EndIf
        If !abIsAction
            PSFLogging.WriteLog(6, "[ARGUS RC DIAG] Eligibility check started")
            String eligibilityError = meta.GetRuntimeAPIEligibilityError(sTargetScript, fn)
            PSFLogging.WriteLog(6, "[ARGUS RC DIAG] Eligibility result=" + eligibilityError)
            If eligibilityError != ""
                Return RCExportReject("API input not supported: " + sTargetScript + "." + functionName + " - " + eligibilityError)
            EndIf
        EndIf
        PSFLogging.WriteLog(6, "[ARGUS RC DIAG] Checking invocation and target")

        If meta.IsFunctionGlobal(fn)
            If mode != "G"
                Return RCExportReject("Global API function requires global target mode.")
            EndIf
        ElseIf mode != "I" || JMap.getStr(entry, "targetPlugin") == "" || exec.ResolveSavedAPIActionTarget(entry) == None
            Return RCExportReject("API instance target could not be resolved: " + JMap.getStr(entry, "targetPlugin") + ":" + JMap.getStr(entry, "targetFormID"))
        ElseIf !abIsAction
            ObjectReference inputTarget = exec.ResolveSavedAPIInputTarget(entry)
            If inputTarget == None
                Return RCExportReject("API input instance target could not be resolved.")
            EndIf
            If sTargetScript == "Actor" && (inputTarget as Actor) == None
                Return RCExportReject("API input target is not an Actor.")
            EndIf
        EndIf
    EndIf
    PSFLogging.WriteLog(6, "[ARGUS RC DIAG] Target checks passed; checking arguments")
    Int args = JMap.getObj(entry, "arguments")
    String expectedSignature = mode + "|" + JMap.getStr(entry, "returnType") + "|" + JArray.count(args)

    If !useLiveSignature
        If JArray.count(args) != meta.GetParameterCount(fn)
            Return RCExportReject("API argument count differs from catalogue for " + functionName)
        EndIf
    EndIf
    Int i = 0
    While i < JArray.count(args)
        Int arg = JArray.getObj(args, i)
        String kind = JMap.getStr(arg, "type")
        If useLiveSignature
            expectedSignature += "|" + kind
        Else
            Int param = meta.GetParameterByIndex(fn, i)
            If kind != meta.GetParameterType(param)
                Return RCExportReject("API argument type mismatch at index " + i + ": " + kind + " vs " + meta.GetParameterType(param))
            EndIf
        EndIf
        If kind == "Actor" || kind == "ObjectReference"
            ; Verify mode 3 action references against persistent plugin records.
            If JMap.getInt(arg, "referenceMode") == 3
                If !abIsAction
                    Return RCExportReject("Unsupported input reference mode.")
                EndIf

                ObjectReference portableReference = JMap.getForm(arg, "referenceForm") as ObjectReference

                If portableReference == None
                    Return RCExportReject("Saved API reference could not be resolved. ID=" + idValue)
                EndIf

                If kind == "Actor" && (portableReference as Actor) == None
                    Return RCExportReject("Saved API reference is not an Actor. ID=" + idValue)
                EndIf

                String portablePlugin = exec.GetPersistentReferencePlugin(portableReference)
                String portableLocalID = exec.GetPersistentReferenceLocalID(portableReference)

                If portablePlugin == "" || portableLocalID == ""
                    Return RCExportReject("API reference is not plugin-backed. ID=" + idValue)
                EndIf

                If exec.ResolvePersistentAPIReference(portablePlugin, portableLocalID) != portableReference
                    Return RCExportReject("Persistent API reference verification failed. ID=" + idValue)
                EndIf
            EndIf
        ElseIf kind == "String"
            If StringUtil.Find(JMap.getStr(arg, "stringValue"), "|") >= 0
                Return RCExportReject("API string argument contains unsupported pipe character.")
            EndIf
        ElseIf kind == "Spell"
            If !exec.ValidateAPIArgumentValue(kind, JMap.getStr(arg, "spellValue"))
                Return RCExportReject("API spell argument could not be resolved.")
            EndIf
        ElseIf kind == "Form" || kind == "Perk" || kind == "Faction"
            If !exec.ValidateAPIArgumentValue(kind, JMap.getStr(arg, "formValue"))
                Return RCExportReject("API form, perk or faction argument could not be resolved.")
            EndIf
        EndIf
        i += 1
    EndWhile
    If useLiveSignature
        If liveSignature != expectedSignature
            PSFLogging.WriteLog(6, "[LIVE API IMPORT] FAILED: Expected=" + expectedSignature + " Actual=" + liveSignature)
            Return RCExportReject("Live API signature mismatch: " + sTargetScript + "." + functionName)
        EndIf

        PSFLogging.WriteLog(6, "[LIVE API IMPORT] PASS: " + sTargetScript + "." + functionName)
    EndIf

    PSFLogging.WriteLog(6, "[ARGUS RC DIAG] Entry validation passed: " + sTargetScript + "." + functionName)
    Return True
EndFunction

Int Function RCResolveEntry(Int entry, Bool abIsAction)
    PSFServiceHub hub = MCMData.RCGetHub()
    If hub == None || !RCValidateEntry(entry, abIsAction)
        Return -1
    EndIf
    PSFAPIConfigurationManager inputs = hub.GetAPIConfigurationManager()
    PSFAPIActionConfigurationManager actions = hub.GetAPIActionConfigurationManager()
    Int i = 0
    Int candidate = 0
    PSFLogging.WriteLog(6, "[ARGUS RC DIAG] Resolution signature lookup started")
    String signature = RCInvocation(entry)
    PSFLogging.WriteLog(6, "[ARGUS RC DIAG] Resolution signature ready; action=" + abIsAction)
    If abIsAction
        While i < actions.GetActionCount()
            candidate = actions.GetActionByIndex(i)
            If RCInvocation(candidate) == signature
                Int matchedAction = JMap.getInt(candidate, "id")
                If JMap.getInt(candidate, "enabled") != 1
                    Int enabledCopy = JValue.deepCopy(candidate)
                    JMap.setInt(enabledCopy, "enabled", 1)
                    PSFLogging.WriteLog(6, "[ARGUS RC DIAG] Enabling existing action ID=" + matchedAction)
                    If !actions.UpdateAction(matchedAction, enabledCopy)
                        Return -1
                    EndIf
                EndIf
                PSFLogging.WriteLog(6, "[ARGUS RC DIAG] Reusing action ID=" + matchedAction)
                Return matchedAction
            EndIf
            i += 1
        EndWhile
        Int copy = JValue.deepCopy(entry)
        JMap.setInt(copy, "enabled", 1)
        PSFLogging.WriteLog(6, "[ARGUS RC DIAG] Creating action")
        Return actions.AddAction(copy)
    EndIf
    While i < inputs.GetAdapterCount()
        candidate = inputs.GetAdapterByIndex(i)
        If RCInvocation(candidate) == signature
            Int matchedInput = JMap.getInt(candidate, "id")
            If JMap.getInt(candidate, "enabled") != 1
                PSFLogging.WriteLog(6, "[ARGUS RC DIAG] Enabling existing input ID=" + matchedInput)
                If !inputs.SetAdapterEnabled(matchedInput, 1)
                    Return -1
                EndIf
            EndIf
            PSFLogging.WriteLog(6, "[ARGUS RC DIAG] Reusing input ID=" + matchedInput)
            Return matchedInput
        EndIf
        i += 1
    EndWhile
    PSFLogging.WriteLog(6, "[ARGUS RC DIAG] Creating API input")
    Return inputs.CreateAdapterWithPriority(JMap.getStr(entry, "name"), JMap.getStr(entry, "script"), JMap.getStr(entry, "function"), JMap.getStr(entry, "returnType"), JMap.getStr(entry, "targetMode"), JMap.getStr(entry, "targetFormID"), JMap.getObj(entry, "arguments"), JMap.getFlt(entry, "updateInterval"), 1, JMap.getStr(entry, "targetPlugin"), JMap.getInt(entry, "pollingPriority", 1), JMap.getInt(entry, "triggerMode", 0), JMap.getInt(entry, "triggerKey", -1), JMap.getInt(entry, "triggerEdge", 0))
EndFunction

Int Function RCBuildPortableRow(Int index, Bool numeric)
    PSFServiceHub hub = MCMData.RCGetHub()
    If hub == None
        RCExportReject("Rule export service hub unavailable.")
        Return 0
    EndIf
    PSFAPIConfigurationManager inputConfig = hub.GetAPIConfigurationManager()
    PSFAPIActionConfigurationManager actionConfig = hub.GetAPIActionConfigurationManager()
    PSFRegistry registry = hub.GetRegistry()
    PSFActionManager actionManager = hub.GetActionManager()
    If inputConfig == None || actionConfig == None || registry == None || actionManager == None
        RCExportReject("Rule export manager unavailable.")
        Return 0
    EndIf
    Int row = 0
    If numeric
        row = MCMData.BuildGlobalSeedNumeric(index)
    Else
        row = MCMData.BuildGlobalSeedBoolean(index)
    EndIf
    If JMap.getInt(row, "sourceType") != 0
        RCExportReject("Rule source type is not supported for portable export: " + JMap.getInt(row, "sourceType"))
        Return 0
    EndIf
    String ns = JMap.getStr(row, "namespace")
    Int actionID = JMap.getInt(row, "actionID")
    Int entry = 0
    If StringUtil.Find(ns, "psf.api.entry.") == 0
        entry = RCCopyEntry(inputConfig.GetAdapterByID(StringUtil.Substring(ns, 14) as Int))
        If entry <= 0
            Return 0
        EndIf
        JMap.setObj(row, "apiInput", entry)
    ElseIf !registry.HasState(ns)
        RCExportReject("Registered input state not found: " + ns)
        Return 0
    EndIf
    If actionID >= 10000
        entry = RCCopyEntry(actionConfig.GetActionByID(actionID))
        If entry <= 0
            Return 0
        EndIf
        JMap.setObj(row, "apiAction", entry)
    Else
        Int actionIndex = actionManager.FindActionIndexByID(actionID)
        If actionIndex < 0
            RCExportReject("Built-in action not found: " + actionID)
            Return 0
        EndIf
        JMap.setStr(row, "legacyActionName", actionManager.GetActionDisplayNameByIndex(actionIndex))
    EndIf
    If !RCValidateRow(row, numeric)
        If _rcExportFailure == ""
            RCExportReject("Rule would fail import validation: " + JMap.getStr(row, "message"))
        EndIf
        Return 0
    EndIf
    Return row
EndFunction

Bool Function RCExport(String name, Int[] b, Int bc, Int[] n, Int nc, Bool apiOnly = False)
    _rcExportFailure = ""
    If !IsSafeDraftName(name)
        Return RCExportReject("Invalid package name.")
    EndIf
    If MCMData.RCGetHub() == None
        Return RCExportReject("API services are not bound in this save.")
    EndIf
    If !MCMData.CanEditGlobalDefinitions()
        Return RCExportReject("Global definitions are not ready in this session.")
    EndIf
    If !apiOnly && (bc + nc <= 0 || !ValidateDraftRuleIDs(b, bc, False) || !ValidateDraftRuleIDs(n, nc, True))
        Return RCExportReject("No rules selected, or selected rule IDs are invalid.")
    EndIf
    String fileName = "Argus_" + name + ".json"
    String path = GetPackageDirectory() + fileName
    If JContainers.fileExistsAtPath(path)
        Return RCExportReject("File already exists: " + fileName)
    EndIf
    Int root = JValue.retain(JMap.object())
    Int info = JMap.object()
    Int rowsB = JArray.object()
    Int rowsN = JArray.object()
    Int apiB = JArray.object()
    Int apiA = JArray.object()
    JMap.setStr(info, "name", name)
    JMap.setStr(info, "type", "ArgusPortableRules")
    If apiOnly
        JMap.setStr(info, "type", "ArgusPortableAPI")
    EndIf
    JMap.setInt(root, "schemaVersion", 1)
    JMap.setObj(root, "information", info)
    JMap.setObj(root, "booleanRules", rowsB)
    JMap.setObj(root, "numericRules", rowsN)
    JMap.setObj(root, "apiInputs", apiB)
    JMap.setObj(root, "apiActions", apiA)
    Int i = 0
    Int row = 0
    Bool ok = True
    If apiOnly
        PSFServiceHub hub = MCMData.RCGetHub()
        PSFAPIConfigurationManager inputs = hub.GetAPIConfigurationManager()
        PSFAPIActionConfigurationManager actions = hub.GetAPIActionConfigurationManager()
        While i < inputs.GetAdapterCount() && ok
            row = RCCopyEntry(inputs.GetAdapterByIndex(i))
            ok = row > 0 && RCValidateEntry(row, False)
            If ok
                JArray.addObj(apiB, row)
            EndIf
            i += 1
        EndWhile
        i = 0
        While i < actions.GetActionCount() && ok
            row = RCCopyEntry(actions.GetActionByIndex(i))
            ok = row > 0 && RCValidateEntry(row, True)
            If ok
                JArray.addObj(apiA, row)
            EndIf
            i += 1
        EndWhile
        ok = ok && JArray.count(apiB) + JArray.count(apiA) > 0
    Else
        While i < bc + nc && ok
            If i < bc
                row = RCBuildPortableRow(MCMData.FindBooleanRuleIndexByID(b[i]), False)
            Else
                row = RCBuildPortableRow(MCMData.FindNumericRuleIndexByID(n[i - bc]), True)
            EndIf
            ok = row > 0
            If ok
                If i < bc
                    JArray.addObj(rowsB, row)
                Else
                    JArray.addObj(rowsN, row)
                EndIf
            EndIf
            i += 1
        EndWhile
    EndIf
    If ok
        JValue.writeToFile(root, path)
        Int check = ReadPackagePreview(fileName)
        ok = check > 0 && JMap.getInt(check, "schemaVersion") == 1 && JMap.getStr(JMap.getObj(check, "information"), "name") == name && JArray.count(JMap.getObj(check, "booleanRules")) == JArray.count(rowsB) && JArray.count(JMap.getObj(check, "numericRules")) == JArray.count(rowsN) && JArray.count(JMap.getObj(check, "apiInputs")) == JArray.count(apiB) && JArray.count(JMap.getObj(check, "apiActions")) == JArray.count(apiA)
        If check > 0
            JValue.release(check)
        EndIf
    EndIf
    JValue.release(root)
    If !ok && _rcExportFailure == ""
        Return RCExportReject("Package write/read-back failed, or no API configurations were selected: " + path)
    EndIf
    If ok
        Debug.Trace("[ARGUS RC EXPORT] PASS: " + path)
    EndIf
    Return ok
EndFunction

Bool Function RCValidateRow(Int row, Bool numeric)
    If !JValue.isMap(row)
        Return False
    EndIf
    String[] dummy = new String[32]
    Int copy = JValue.deepCopy(row)
    JMap.setInt(copy, "packageSlot", 0)
    JMap.setInt(copy, "id", 0)
    PSFLogging.WriteLog(6, "[ARGUS RC DIAG] Checking rule structure: " + JMap.getStr(row, "Message"))
    If !MCMData.GlobalSeedValidRow(copy, numeric, 1, dummy) || JMap.getInt(row, "sourceType") != 0
        Return False
    EndIf
    PSFLogging.WriteLog(6, "[ARGUS RC DIAG] Rule structure passed")
    PSFServiceHub hub = MCMData.RCGetHub()
    If hub == None
        Return False
    EndIf
    String ns = JMap.getStr(row, "namespace")
    Int idValue = JMap.getInt(row, "actionID")
    If StringUtil.Find(ns, "psf.api.entry.") == 0
        Int entry = JMap.getObj(row, "apiInput")
        If !RCValidateEntry(entry, False)
            Return False
        EndIf
        String kind = JMap.getStr(entry, "returnType")
        If numeric && kind != "Int" && kind != "Float"
            Return False
        ElseIf !numeric && kind != "Bool"
            Return False
        EndIf
    Else
        PSFRegistry registry = hub.GetRegistry()
        If registry == None || !registry.HasState(ns)
            Return False
        EndIf
    EndIf
    If idValue >= 10000
        Return RCValidateEntry(JMap.getObj(row, "apiAction"), True)
    EndIf
    PSFActionManager actionManager = hub.GetActionManager()
    If actionManager == None || JMap.getStr(row, "legacyActionName") == ""
        Return False
    EndIf
    Return RCLegacyActionID(JMap.getStr(row, "legacyActionName")) >= 0
EndFunction

Bool Function RCRemapRow(Int row)
    Int idValue = 0
    If StringUtil.Find(JMap.getStr(row, "namespace"), "psf.api.entry.") == 0
        idValue = RCResolveEntry(JMap.getObj(row, "apiInput"), False)
        If idValue < 1
            Return False
        EndIf
        JMap.setStr(row, "namespace", "psf.api.entry." + idValue)
    EndIf
    If JMap.getInt(row, "actionID") >= 10000
        idValue = RCResolveEntry(JMap.getObj(row, "apiAction"), True)
        If idValue < 10000
            Return False
        EndIf
        JMap.setInt(row, "actionID", idValue)
    Else
        idValue = RCLegacyActionID(JMap.getStr(row, "legacyActionName"))
        If idValue < 0
            Return False
        EndIf
        JMap.setInt(row, "actionID", idValue)
    EndIf
    JMap.removeKey(row, "legacyActionName")
    JMap.removeKey(row, "apiInput")
    JMap.removeKey(row, "apiAction")
    Return True
EndFunction

Int Function RCImport(String fileName)
    Return RCImportMode(fileName, False)
EndFunction

; -2 means duplicate package, no rule or dependency changes were made.
Int Function RCImportMode(String fileName, Bool replaceExisting)
    PSFLogging.SetCategoryEnabled(6, True)
    PSFLogging.WriteLog(6, "[ARGUS RC DIAG] Import started: " + fileName)
    Int root = ReadPackagePreview(fileName)
    PSFLogging.WriteLog(6, "[ARGUS RC DIAG] Preview read; root=" + root)
    If root <= 0
        Return 0
    EndIf
    Int result = RCImportRootMode(root, replaceExisting)
    PSFLogging.WriteLog(6, "[ARGUS RC DIAG] Root import returned=" + result)
    JValue.release(root)
    PSFLogging.WriteLog(6, "[ARGUS RC DIAG] Root released; final result=" + result)
    Return result
EndFunction

Int Function RCImportRoot(Int root)
    Return RCImportRootMode(root, False)
EndFunction

Int Function RCImportRootMode(Int root, Bool replaceExisting)
    PSFLogging.WriteLog(6, "[ARGUS RC DIAG] Root validation started")
    If MCMData == None
        PSFLogging.WriteLog(6, "[IMPORT CHECK] FAILED: MCMData unavailable")
        Return 0
    EndIf

    If MCMData.RCGetHub() == None
        PSFLogging.WriteLog(6, "[IMPORT CHECK] FAILED: ServiceHub unavailable")
        Return 0
    EndIf

    PSFLogging.WriteLog(6, "[IMPORT CHECK] ServiceHub ready")

    Bool previousDiagState = PSFLogging.IsCategoryEnabled(8)
    PSFLogging.SetCategoryEnabled(8, True)

    Bool liveDatabaseReady = MCMData.RCHasLiveDatabase()

    PSFLogging.SetCategoryEnabled(8, previousDiagState)

    If !liveDatabaseReady
        PSFLogging.WriteLog(6, "[IMPORT CHECK] FAILED: Global rule database unavailable")
        Return 0
    EndIf

    PSFLogging.WriteLog(6, "[IMPORT CHECK] Global database ready")

    Int packageSchema = JMap.getInt(root, "schemaVersion")

    PSFLogging.WriteLog(6, "[IMPORT CHECK] Schema version=" + packageSchema)

    If packageSchema != 1
        PSFLogging.WriteLog(6, "[IMPORT CHECK] FAILED: Unsupported schema")
        Return 0
    EndIf

    PSFLogging.WriteLog(6, "[IMPORT CHECK] Initial validation passed")
    Int info = JMap.getObj(root, "information")
    String kind = JMap.getStr(info, "type")
    If replaceExisting && kind != "ArgusPortableRules"
        Return 0
    EndIf
    String name = JMap.getStr(info, "name")
    Int b = JMap.getObj(root, "booleanRules")
    Int n = JMap.getObj(root, "numericRules")
    Int inputs = JMap.getObj(root, "apiInputs")
    Int actions = JMap.getObj(root, "apiActions")
    If !IsSafeDraftName(name) || !JValue.isArray(b) || !JValue.isArray(n) || !JValue.isArray(inputs) || !JValue.isArray(actions)
        Return 0
    EndIf
    Int bc = JArray.count(b)
    Int nc = JArray.count(n)
    Int ic = JArray.count(inputs)
    Int ac = JArray.count(actions)
    Int i = 0
    Int row = 0
    Bool ok = True
    Int replacementSlot = 0
    PSFLogging.WriteLog(6, "[ARGUS RC DIAG] Structure accepted: " + name + " type=" + kind + " B=" + bc + " N=" + nc + " I=" + ic + " A=" + ac)
    If kind == "ArgusPortableRules"
        PSFLogging.WriteLog(6, "[ARGUS RC DIAG] Checking capacity and managed package count")
        If bc + nc <= 0 || ic + ac != 0
            Return 0
        EndIf
        i = 1
        While i <= 32
            If MCMData.GetManagedPackageName(i) == name
                replacementSlot = i
                i = 33
            Else
                i += 1
            EndIf
        EndWhile
        If replacementSlot > 0 && !replaceExisting
            PSFLogging.WriteLog(6, "[ARGUS RC DIAG] Replacement confirmation required: " + name)
            Return -2
        ElseIf replacementSlot == 0 && replaceExisting
            ; A confirmed replacement must not silently become a new import.
            Return 0
        EndIf
        Int remainingB = MCMData.GetBooleanInstructionCount()
        Int remainingN = MCMData.GetNumericInstructionCount()
        If replacementSlot > 0
            i = 0
            While i < MCMData.GetBooleanInstructionCount()
                If MCMData.GetManagedRulePackage(i, False) == replacementSlot
                    remainingB -= 1
                EndIf
                i += 1
            EndWhile
            i = 0
            While i < MCMData.GetNumericInstructionCount()
                If MCMData.GetManagedRulePackage(i, True) == replacementSlot
                    remainingN -= 1
                EndIf
                i += 1
            EndWhile
        ElseIf MCMData.GetManagedPackageCount() >= 32
            Return 0
        EndIf
        If bc + remainingB > 64 || nc + remainingN > 64
            Return 0
        EndIf
        PSFLogging.WriteLog(6, "[ARGUS RC DIAG] Capacity checks passed; replacement slot=" + replacementSlot)
        i = 0
        While i < bc + nc && ok
            If i < bc
                row = JArray.getObj(b, i)
            Else
                row = JArray.getObj(n, i - bc)
            EndIf
            PSFLogging.WriteLog(6, "[ARGUS RC DIAG] Preflight rule " + (i + 1) + "/" + (bc + nc) + " : " + JMap.getStr(row, "Message"))
            ok = RCValidateRow(row, i >= bc)
            PSFLogging.WriteLog(6, "[ARGUS RC DIAG] Preflight rule result=" + ok)
            i += 1
        EndWhile
    ElseIf kind == "ArgusPortableAPI"
        If bc + nc != 0 || ic + ac <= 0 || ic > 100 || ac > 100
            Return 0
        EndIf
        While i < ic + ac && ok
            If i < ic
                ok = RCValidateEntry(JArray.getObj(inputs, i), False)
            Else
                ok = RCValidateEntry(JArray.getObj(actions, i - ic), True)
            EndIf
            i += 1
        EndWhile
    Else
        Return 0
    EndIf
    If !ok
        PSFLogging.WriteLog(6, "[ARGUS RC] Import preflight failed; no rules or dependencies changed.")
        Return 0
    EndIf
    i = 0
    If kind == "ArgusPortableRules"
        While i < bc + nc && ok
            If i < bc
                row = JArray.getObj(b, i)
            Else
                row = JArray.getObj(n, i - bc)
            EndIf
            PSFLogging.WriteLog(6, "[ARGUS RC DIAG] Resolving rule " + (i + 1) + "/" + (bc + nc) + " : " + JMap.getStr(row, "Message"))
            ok = RCRemapRow(row)
            PSFLogging.WriteLog(6, "[ARGUS RC DIAG] Remap result=" + ok)
            i += 1
        EndWhile
    Else
        While i < ic + ac && ok
            If i < ic
                ok = RCResolveEntry(JArray.getObj(inputs, i), False) > 0
            Else
                ok = RCResolveEntry(JArray.getObj(actions, i - ic), True) >= 10000
            EndIf
            i += 1
        EndWhile
    EndIf
    PSFLogging.WriteLog(6, "[ARGUS RC DIAG] Dependency processing ended; refreshing adapter states; ok=" + ok)
    PSFServiceHub hub = MCMData.RCGetHub()
    PSFAPIAdapter adapter = MCMData.RCGetAdapter()
    If hub != None && adapter != None
        PSFAdapterManager adapterManager = hub.GetAdapterManager()
        If adapterManager != None
            adapterManager.RefreshAdapterStates(adapter)
            PSFLogging.WriteLog(6, "[ARGUS RC DIAG] Adapter refresh returned")
        EndIf
    EndIf
    If !ok
        PSFLogging.WriteLog(6, "[ARGUS RC] Dependency import failed; no rules appended. Previously created dependencies retained.")
        Return 0
    EndIf
    If kind == "ArgusPortableAPI"
        Return 33
    EndIf
    PSFLogging.WriteLog(6, "[ARGUS RC DIAG] Appending package: " + name)
    Int slot = MCMData.RCAppendOrReplacePackage(name, b, n, replacementSlot)
    PSFLogging.WriteLog(6, "[ARGUS RC DIAG] Append returned slot=" + slot)
    If slot > 0
        PSFLogging.WriteLog(6, "[ARGUS RC DIAG] Publishing global definitions")
        If !MCMData.PublishGlobalDefinitions()
            Return -1
        EndIf
    EndIf
    PSFLogging.WriteLog(6, "[ARGUS RC DIAG] Import root completed; slot=" + slot)
    Return slot
EndFunction

Int Function RCLegacyActionID(String actionName)
    PSFServiceHub hub = MCMData.RCGetHub()
    If hub == None || actionName == ""
        Return -1
    EndIf
    PSFActionManager manager = hub.GetActionManager()
    If manager == None
        Return -1
    EndIf
    Int i = 0
    While i < manager.GetActionCount()
        If manager.GetActionDisplayNameByIndex(i) == actionName
            Return manager.GetActionIDByIndex(i)
        EndIf
        i += 1
    EndWhile
    Return -1
EndFunction

; Scanner is explicitly invoked by the player or at import, never by the polling loop.
Int Function RCScanRow(Int ordinal)
    Int bc = MCMData.GetBooleanInstructionCount()
    If ordinal < bc
        Return MCMData.BuildGlobalSeedBoolean(ordinal)
    EndIf
    Return MCMData.BuildGlobalSeedNumeric(ordinal - bc)
EndFunction

Bool Function RCScanEnabled(Int ordinal)
    Int bc = MCMData.GetBooleanInstructionCount()
    If ordinal < bc
        Return MCMData.IsBooleanInstructionEnabled(ordinal)
    EndIf
    Return MCMData.IsNumericInstructionEnabled(ordinal - bc)
EndFunction

Bool Function RCScanSetEnabled(Int ordinal, Bool enabled)
    Int bc = MCMData.GetBooleanInstructionCount()
    Bool ok = False
    If ordinal < 0
        Return False
    ElseIf ordinal < bc
        ok = MCMData.SetBooleanInstructionEnabledByIndex(ordinal, enabled)
    Else
        ok = MCMData.SetNumericInstructionEnabledByIndex(ordinal - bc, enabled)
    EndIf
    If ok
        MCMData.RCActivationChanged()
    EndIf
    Return ok
EndFunction

String Function RCScanName(Int ordinal)

    Int bc = MCMData.GetBooleanInstructionCount()
    String ruleName = ""
    Int ruleID = -1

    If ordinal < bc
        ruleName = MCMData.GetBooleanInstructionRuleName(ordinal)
        ruleID = MCMData.GetBooleanInstructionRuleID(ordinal)
    Else
        ruleName = MCMData.GetNumericInstructionRuleName(ordinal - bc)
        ruleID = MCMData.GetNumericInstructionRuleID(ordinal - bc)
    EndIf

    If ruleName == ""
        ruleName = "Rule " + ruleID
    EndIf

    Return ruleName + " [" + ruleID + "]"

EndFunction

String Function RCInputSignature(Int row)
    String ns = JMap.getStr(row, "namespace")
    If JMap.getInt(row, "sourceType") != 0
        Return ""
    EndIf
    If ns == "psf.player.incombat"
        Return "Player|Combat"
    EndIf
    If StringUtil.Find(ns, "psf.api.entry.") != 0
        Return ns
    EndIf
    PSFServiceHub hub = MCMData.RCGetHub()
    If hub == None
        Return ""
    EndIf
    PSFAPIConfigurationManager inputs = hub.GetAPIConfigurationManager()
    If inputs == None
        Return ""
    EndIf
    Int entry = RCCopyEntry(inputs.GetAdapterByID(StringUtil.Substring(ns, 14) as Int))
    If entry <= 0
        Return ""
    EndIf
    If JMap.getStr(entry, "script") == "Actor" && JMap.getStr(entry, "function") == "IsInCombat" && JMap.getStr(entry, "targetPlugin") == "Skyrim.esm" && (JMap.getStr(entry, "targetFormID") == "14" || JMap.getStr(entry, "targetFormID") == "00000014")
        Return "Player|Combat"
    EndIf
    Return RCInvocation(entry)
EndFunction

String Function RCOutputSignature(Int row)
    PSFServiceHub hub = MCMData.RCGetHub()
    If hub == None
        Return ""
    EndIf
    Int actionID = JMap.getInt(row, "actionID")
    If actionID < 10000
        PSFActionManager manager = hub.GetActionManager()
        If manager == None
            Return ""
        EndIf
        Int idx = manager.FindActionIndexByID(actionID)
        If idx < 0
            Return ""
        EndIf
        String name = manager.GetActionDisplayNameByIndex(idx)
        If name == "Force First Person" || name == "Force Third Person"
            Return "Player|Camera"
        EndIf
        Return "Legacy|" + name
    EndIf
    PSFAPIActionConfigurationManager actions = hub.GetAPIActionConfigurationManager()
    If actions == None
        Return ""
    EndIf
    Int entry = RCCopyEntry(actions.GetActionByID(actionID))
    If entry <= 0
        Return ""
    EndIf
    String sTargetScript = JMap.getStr(entry, "script")
    String fn = JMap.getStr(entry, "function")
    If sTargetScript == "Game" && (fn == "ForceFirstPerson" || fn == "ForceThirdPerson")
        Return "Player|Camera"
    EndIf
    String target = sTargetScript + "|" + RCTargetSignature(entry)
    Int args = JMap.getObj(entry, "arguments")
    If sTargetScript == "Actor" && JArray.count(args) > 0
        String first = RCArgSignature(JArray.getObj(args, 0))
        If fn == "SetActorValue" || fn == "ModActorValue" || fn == "RestoreActorValue" || fn == "DamageActorValue" || fn == "ForceActorValue"
            Return target + "|ActorValue|" + first
        ElseIf fn == "AddSpell" || fn == "RemoveSpell"
            Return target + "|Spell|" + first
        ElseIf fn == "EquipItem" || fn == "UnequipItem"
            Return target + "|Item|" + first
        EndIf
    EndIf
    Return RCInvocation(entry)
EndFunction

; Returns first conflicting pair, or [-1,-1]. Import compares new disabled rules
; against enabled rules and each other; manual scan compares enabled rules only.
Int[] Function RCFindConflict(Int importSlot = 0)
    Int[] found = new Int[2]
    found[0] = -1
    found[1] = -1
    Int bc = MCMData.GetBooleanInstructionCount()
    Int count = bc + MCMData.GetNumericInstructionCount()
    String[] ins = new String[128]
    String[] outs = new String[128]
    Int[] req = new Int[128]
    Bool[] included = new Bool[128]
    Bool[] incoming = new Bool[128]
    Int i = 0
    While i < count
        Int row = RCScanRow(i)
        incoming[i] = importSlot > 0 && JMap.getInt(row, "packageSlot") == importSlot
        included[i] = RCScanEnabled(i) || incoming[i]
        If included[i]
            ins[i] = RCInputSignature(row)
            outs[i] = RCOutputSignature(row)
            req[i] = JMap.getInt(row, "required", -1)
        EndIf
        i += 1
    EndWhile
    i = 0
    While i < count
        If included[i] && ins[i] != "" && outs[i] != ""
            Int j = i + 1
            While j < count
                If included[j] && (importSlot == 0 || incoming[i] || incoming[j]) && ins[i] == ins[j] && outs[i] == outs[j]
                    If i >= bc || j >= bc || req[i] == req[j]
                        found[0] = i
                        found[1] = j
                        Return found
                    EndIf
                EndIf
                j += 1
            EndWhile
        EndIf
        i += 1
    EndWhile
    Return found
EndFunction

String Function RCTargetSignature(Int entry)
    String mode = JMap.getStr(entry, "targetMode")
    String plugin = JMap.getStr(entry, "targetPlugin")
    String hexValue = JMap.getStr(entry, "targetFormID")
    While StringUtil.GetLength(hexValue) > 1 && StringUtil.Substring(hexValue, 0, 1) == "0"
        hexValue = StringUtil.Substring(hexValue, 1)
    EndWhile
    If mode == "I" && plugin == "" && JMap.getStr(entry, "script") == "Actor" && hexValue == "14"
        plugin = "Skyrim.esm"
    EndIf
    Return mode + "|" + plugin + "|" + hexValue
EndFunction

; RC1C: Report export validation errors without relaxing portable dependency checks.
String _rcExportFailure = ""
Bool Function RCExportReject(String asReason)
    _rcExportFailure = asReason
    Debug.Trace("[ARGUS RC EXPORT] FAIL: " + asReason)
    Return False
EndFunction
String Function RCGetExportFailure()
    If _rcExportFailure == ""
        Return "Unknown export failure."
    EndIf
    Return _rcExportFailure
EndFunction


;==============================================================================
; STANDALONE PORTABLE RULE IMPORT
;==============================================================================

Int Function RCImportStandaloneRow(Int row, Bool numeric, Int replaceID, Bool replaceNumeric, Bool enabled)
    PSFLogging.SetCategoryEnabled(6, True)
    PSFLogging.WriteLog(6, "[STANDALONE DIAG] Import started: " + JMap.getStr(row, "Message"))
    If MCMData == None || !MCMData.RCHasLiveDatabase() || !RCValidateRow(row, numeric)
        PSFLogging.WriteLog(6, "[STANDALONE DIAG] Initial validation FAILED")
        Return -1
    EndIf
    Int copy = JValue.retain(JValue.deepCopy(row))
    If copy <= 0
        PSFLogging.WriteLog(6, "[STANDALONE DIAG] JSON copy FAILED")
        Return -1
    EndIf
    If !RCRemapRow(copy)
        PSFLogging.WriteLog(6, "[STANDALONE DIAG] Dependency resolution FAILED")
        JValue.release(copy)
        Debug.Trace("[ARGUS IMPORT] Dependency resolution failed.")
        Return -1
    EndIf
    PSFServiceHub hub = MCMData.RCGetHub()
    PSFAPIAdapter adapter = MCMData.RCGetAdapter()
    If hub != None && adapter != None
        PSFAdapterManager adapterManager = hub.GetAdapterManager()
        If adapterManager != None
            adapterManager.RefreshAdapterStates(adapter)
        EndIf
    EndIf
    Int ruleID = MCMData.RCStoreStandaloneRule(copy, numeric, replaceID, replaceNumeric, enabled)
    JValue.release(copy)
    If ruleID < 0
        PSFLogging.WriteLog(6, "[STANDALONE DIAG] Rule storage FAILED")
        Return -1
    EndIf
    If !MCMData.PublishGlobalDefinitions()
        PSFLogging.WriteLog(6, "[STANDALONE DIAG] Publication FAILED")
        Return -2
    EndIf
    Debug.Trace("[ARGUS IMPORT] Standalone import successful. ID=" + ruleID)
    PSFLogging.WriteLog(6, "[STANDALONE DIAG] SUCCESS ID=" + ruleID)
    Return ruleID
EndFunction


; Return retained portable rules root, or zero. Caller releases positive result.
Int Function RCReadStandaloneFile(String fileName)
    Int root = ReadPackagePreview(fileName)
    If root <= 0
        Return 0
    EndIf
    If JMap.getInt(root, "schemaVersion") != 1 || JMap.getStr(JMap.getObj(root, "information"), "type") != "ArgusPortableRules" || !JValue.isArray(JMap.getObj(root, "booleanRules")) || !JValue.isArray(JMap.getObj(root, "numericRules")) || !JValue.isArray(JMap.getObj(root, "apiInputs")) || !JValue.isArray(JMap.getObj(root, "apiActions"))
        JValue.release(root)
        Return 0
    EndIf
    If JArray.count(JMap.getObj(root, "apiInputs")) + JArray.count(JMap.getObj(root, "apiActions")) != 0
        JValue.release(root)
        Return 0
    EndIf
    Return root
EndFunction

String[] Function RCStandaloneFiles(Bool numeric)
    String[] files = GetPackageFiles()
    If files == None || files.Length == 0
        Return None
    EndIf
    String[] matches = Utility.CreateStringArray(files.Length)
    Int used = 0
    Int i = 0
    String fileName = ""
    Int root = 0
    Int rows = 0
    While i < files.Length
        fileName = PackageBaseName(files[i])
        root = RCReadStandaloneFile(fileName)
        If root > 0
            rows = JMap.getObj(root, "booleanRules")
            If numeric
                rows = JMap.getObj(root, "numericRules")
            EndIf
            If JArray.count(rows) > 0
                matches[used] = fileName
                used += 1
            EndIf
            JValue.release(root)
        EndIf
        i += 1
    EndWhile
    If used == 0
        Return None
    EndIf
    String[] result = Utility.CreateStringArray(used)
    i = 0
    While i < used
        result[i] = matches[i]
        i += 1
    EndWhile
    Return result
EndFunction
