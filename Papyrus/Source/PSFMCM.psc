
ScriptName PSFMCM extends SKI_ConfigBase

Int ArgusLiveActionEditorRoot = 0

;==============================================================================
; Player State Framework (PSF)
;------------------------------------------------------------------------------
; PSFMCM
;
; Main MCM configuration menu.
;
; Boolean Rules are created through two separate editors:
;
;     PSF / Adapter Rule Editor
;          |
;          +--> State
;          +--> Namespace
;          +--> Condition
;          +--> Action
;          +--> Message
;
;     API Rule Editor
;          |
;          +--> API Script
;          +--> API Function
;          +--> Condition
;          +--> Action
;          +--> Message
;
; Both produce normal PSF Boolean Rules.
;
; Import workflow:
;
;     PSFRuleImporter
;          |
;          +--> Available Rule Definitions
;          |
;          v
;     MCM Import Rule Menu
;          |
;          +--> Select Rule
;          |
;          +--> Import Selected Rule
;          |
;          v
;     PSFMCMData
;
;==============================================================================


;==============================================================================
; REFERENCES
;==============================================================================

PSFRuleImporter Property RuleImporter Auto
PSFServiceHub Property ServiceHub Auto
PSFRuleEditor Property RuleEditor Auto

PSFRegistry Registry
PSFProviderManager ProviderManager
PSFActionManager ActionManager
PSFRuleManager RuleManager
PSFActionAssignmentManager AssignmentManager
PSFEventBus EventBus
PSFMCMData MCMData
PSFStateStore StateStore
PSFAPIManager APIManager
PSFAPIConfigurationManager APIConfigurationManager
PSFAPIActionConfigurationManager APIActionConfigurationManager
PSFAPIDefinitionManager APIDefinitionManager
;==============================================================================
; NUMERIC RULE OPTIONS
;==============================================================================

Int[] NumericOperatorOptions
Int[] NumericThresholdOptions
Int[] NumericEnabledOptions
Int[] NumericExecutionModeOptions
Int[] NumericExecutionIntervalOptions
Int[] NumericDebugNotificationOptions
Int[] NumericHUDNotificationOptions
Int[] NumericMessageOptions
Int[] NumericRuleNameOptions
Int[] NumericDeleteOptions
;==============================================================================
; IMPORT RULE OPTIONS
;==============================================================================

Int OptionImportRule
Int OptionImportRuleSelection
Int OptionImportSelectedRule

Int SelectedImportRuleIndex = 0
String[] ImportRuleNames
String[] StandaloneImportFiles
String StandaloneBooleanFile = ""
String StandaloneNumericFile = ""


;==============================================================================
; SETTINGS
;==============================================================================

Bool FrameworkEnabled
Bool DebugLogging
Bool ShowStateNotifications


;==============================================================================
; SETTINGS OPTIONS
;==============================================================================

Int OptionFramework
Int OptionDebug
Int OptionNotifications



;==============================================================================
; BOOLEAN RULE OPTIONS
;==============================================================================

Int OptionImportBooleanRule

Int[] BooleanRequiredOptions
Int[] BooleanEnabledOptions
Int[] BooleanExecutionModeOptions
Int[] BooleanExecutionIntervalOptions
Int[] BooleanDebugNotificationOptions
Int[] BooleanHUDNotificationOptions
Int[] BooleanMessageOptions
Int[] BooleanRuleNameOptions
Int[] BooleanDeleteOptions

String BooleanRuleSearch = ""
Int OptionBooleanRuleSearch
Int BooleanListPage = 0
Int BooleanListPageCount = 1
Int OptionBooleanListPrevious = -1
Int OptionBooleanListNext = -1
Int NumericListPage = 0
Int NumericListPageCount = 1
Int OptionNumericListPrevious = -1
Int OptionNumericListNext = -1

;==============================================================================
; BOOLEAN ADAPTER RULE EDITOR
;==============================================================================

Int OptionCreateBooleanAdapterRule
Int OptionBooleanState
Int OptionBooleanNamespace
Int OptionBooleanRequired
Int OptionBooleanAction
Int OptionBooleanExecutionMode
Int OptionBooleanExecutionInterval
Int OptionBooleanAdapterMessage

Int NewBooleanStateID = -1
String NewBooleanNamespace = ""
Bool NewBooleanRequired = True
Int NewBooleanActionID = -1
Int NewBooleanExecutionMode = 0
Float NewBooleanExecutionInterval = 0.0
String NewBooleanAdapterMessage = ""
String NewBooleanRuleName = ""
Int OptionNewBooleanRuleName = -1
Bool NewBooleanDebugNotification = False
Bool NewBooleanHUDNotification = False
Int OptionNewBooleanDebugNotification = -1
Int OptionNewBooleanHUDNotification = -1


;==============================================================================
; BOOLEAN API RULE EDITOR
;==============================================================================

String BooleanAPIScriptSearch = ""
Int BooleanAPIScriptCategory = 0
String BooleanAPIFunctionSearch = ""
String BooleanAPISpellSearch = ""

Int OptionBooleanAPISpellSearch
Int OptionBooleanAPISpell

Int BooleanAPISelectedSpellIndex = -1
Int BooleanAPISelectedSpellObject = 0
Int[] BooleanAPISpellMenuMap

Int OptionBooleanAPIScriptCategory = -1
Int OptionBooleanAPIFavourite = -1
Int OptionBooleanAPIScriptSearch
Int OptionBooleanAPIScript
Int OptionBooleanAPIFunctionSearch
Int OptionBooleanAPIFunction
Int OptionBooleanAPIRequired
Int OptionBooleanAPIAction
Int OptionBooleanAPIExecutionMode
Int OptionBooleanAPIExecutionInterval
Int OptionBooleanAPIMessage
Int OptionCreateBooleanAPIRule
Int OptionAPIAdapterTargetType

Int NewAPIAdapterTargetType = 0
Int OptionAPIAdapterTargetReference
ObjectReference NewAPIAdapterTargetReference
Bool NewBooleanAPIRequired = True
Int NewBooleanAPIActionID = -1
Int NewBooleanAPIExecutionMode = 0
Float NewBooleanAPIExecutionInterval = 0.0
String NewBooleanAPIMessage = ""
String NewBooleanAPIArguments = ""
;==============================================================================
; API ADAPTER ARGUMENT EDITOR
;==============================================================================

Int Property MaxAPIArguments = 8 AutoReadOnly

Int[] APIArgumentOptionIDs
String[] APIArgumentValues

Int APIArgumentCount = 0
Int APIArgumentFunctionObject = 0
Bool APIArgumentArraysReady = False

; API Input argument catalogue editor state
Bool APIInputCatalogueArraysReady = False
Int[] APIInputCataloguePluginOptions
Int[] APIInputCatalogueSearchOptions
Int[] APIInputCatalogueRecordOptions
Int[] APIInputCatalogueTypeOptions
String[] APIInputCataloguePlugins
String[] APIInputCatalogueSearches
Int[] APIInputCatalogueTypes

Int APIInputCatalogueActiveSlot = -1
Int[] APIInputCatalogueActiveResults

Bool APIActionCatalogueArraysReady = False
Int[] APIActionCataloguePluginOptions
Int[] APIActionCatalogueSearchOptions
Int[] APIActionCatalogueRecordOptions
Int[] APIActionCatalogueTypeOptions
String[] APIActionCataloguePlugins
String[] APIActionCatalogueSearches
Int[] APIActionCatalogueTypes

Int APIActionCatalogueActiveSlot = -1
Int[] APIActionCatalogueActiveResults

Int OptionAPIAdapterName = -1
Int OptionAPIAdapterInterval = -1
Int OptionAPIAdapterPriority = -1
Int OptionAPIPollingCapacity = -1
Int NewAPIAdapterPriority = 1

; ARGUS API INPUT TRIGGER EDITOR
Int NewAPIAdapterTriggerMode = 0
Int NewAPIAdapterTriggerKey = -1
Int NewAPIAdapterTriggerEdge = 0

Int OptionAPIAdapterTriggerMode = -1
Int OptionAPIAdapterTriggerKey = -1
Int OptionAPIAdapterTriggerEdge = -1
Int OptionAPIAdapterSave = -1
Int OptionAPIAdapterNew = -1
Int OptionAPIAdapterLoad = -1
Int OptionAPIAdapterDelete = -1
Int EditingAPIAdapterID = -1
Int OptionAPIAdapterSavedSelection = -1
Int OptionAPIAdapterEnabled = -1
Int OptionAPIAdapterEnableAll = -1
Int OptionAPIAdapterDisableAll = -1
String NewAPIAdapterName = ""
String NewAPIAdapterInterval = "0.5"
Int SelectedSavedAPIAdapterID = -1


; Global API Input search state
Int APIInputSearchScope = -1
Int APIInputSearchResults = 0
Int OptionAPIInputSearchScope = -1

Int BooleanAPISelectedScriptIndex = -1
Int BooleanAPISelectedScriptObject = 0

Int BooleanAPISelectedFunctionIndex = -1
Int BooleanAPISelectedFunctionObject = 0

;==============================================================================
; API ACTION EDITOR
;==============================================================================

String APIActionScriptSearch = ""
Int APIActionScriptCategory = 0
String APIActionSpellSearch = ""
String APIActionSelectedSpellLabel = ""
String APIActionSelectedSpellPlugin = ""
String APIActionSelectedSpellLocalFormID = ""
String APIActionFunctionSearch = ""

Int APIActionSearchScope = -1
Int APIActionSearchResults = 0
Int OptionAPIActionSearchScope = -1

Int APIActionSelectedScriptIndex = -1
Int APIActionSelectedScriptObject = 0
Int APIActionSelectedFunctionIndex = -1
Int APIActionSelectedFunctionObject = 0

Int OptionAPIActionScriptCategory = -1
Int OptionAPIActionFavourite = -1
Int OptionAPIActionScriptSearch = -1
Int OptionAPIActionScript = -1
Int OptionAPIActionFunctionSearch = -1
Int OptionAPIActionFunction = -1
Int OptionAPIActionTargetType = -1
Int OptionAPIActionTargetReference = -1
Int OptionAPIActionSpellSearch = -1
Int OptionAPIActionName = -1
Int OptionAPIActionEnabled = -1
Int OptionAPIActionNew = -1
Int OptionAPIActionSave = -1
Int OptionAPIActionSavedSelection = -1
Int OptionAPIActionLoad = -1
Int OptionAPIActionDelete = -1
Int APIInputOutstandingRequest = 0
Int OptionAPIInputTest = -1
Bool APIInputTestPending = False
Bool APIInputTestRunning = False
String APIInputLastResult = "Not tested"
String APIInputTestStatus = "IDLE"
Int OptionAPIActionTest = -1

; Manual API Action execution state
Bool APIActionTestPending = False
Bool APIActionTestRunning = False

String NewAPIActionName = ""
Int NewAPIActionTargetType = 0
Form NewAPIActionTargetReference
Bool NewAPIActionEnabled = True

Int EditingAPIActionID = -1
Int SelectedSavedAPIActionID = -1

Int[] APIActionArgumentOptionIDs
String[] APIActionArgumentValues
Int APIActionArgumentCount = 0
Int APIActionArgumentFunctionObject = 0
Bool APIActionArgumentArraysReady = False

; API Action reference argument storage
; Modes: 0=Unset, 1=Player, 2=Crosshair, 3=Captured, 4=None
ObjectReference[] APIActionArgumentReferences
Int[] APIActionArgumentReferenceModes
Bool APIActionReferenceArraysReady = False

Int Function BeginGenericAPIRequest(String asPayload) Global Native
;==============================================================================
; NUMERIC RULE CREATION
;==============================================================================

Int OptionCreateNumericRule
Int OptionNumericState
Int OptionNumericNamespace
Int OptionNumericOperator
Int OptionNumericThreshold
Int OptionNumericAction
Int OptionNumericExecutionMode
Int OptionNumericExecutionInterval
Int OptionNumericMessage

Int NewNumericStateID = -1
String NewNumericNamespace = ""
Int NewNumericOperator = 0
Float NewNumericThreshold = 0.0
Int NewNumericActionID = -1
Int NewNumericExecutionMode = 0
Float NewNumericExecutionInterval = 0.0
String NewNumericMessage = ""
String NewNumericRuleName = ""
Int OptionNewNumericRuleName = -1
Bool NewNumericDebugNotification = False
Bool NewNumericHUDNotification = False
Int OptionNewNumericDebugNotification = -1
Int OptionNewNumericHUDNotification = -1


;==============================================================================
; MCM INITIALIZATION
;==============================================================================

Event OnConfigInit()
    ; API Adapter argument editor initialization

    APIArgumentOptionIDs = new Int[8]
    APIArgumentValues = new String[8]
    APIArgumentArraysReady = True
    APIActionArgumentOptionIDs = new Int[8]
    APIActionArgumentValues = new String[8]
    APIActionArgumentArraysReady = True
    APIActionArgumentCount = 0
    APIActionArgumentFunctionObject = 0

    APIArgumentCount = 0
    APIArgumentFunctionObject = 0
    ModName = "ARGUS [PSF]"

    Pages = new String[11]

Pages[0] = "Settings"
Pages[1] = "Status"
Pages[2] = "States"
Pages[3] = "Providers"
Pages[4] = "API Input Configuration"
Pages[5] = "Boolean Rules"
Pages[6] = "Numeric Rules"



Pages[7] = "Diagnostics"
        Pages[8] = "API Catalogue"
Pages[9] = "API Action Configuration"
    Pages[10] = "Key Input Configuration"

BooleanRequiredOptions = new Int[64]
BooleanEnabledOptions = new Int[64]
BooleanExecutionModeOptions = new Int[64]
BooleanExecutionIntervalOptions = new Int[64]
BooleanMessageOptions = new Int[64]
    BooleanRuleNameOptions = new Int[64]
BooleanDeleteOptions = new Int[64]

NumericOperatorOptions = new Int[64]
NumericThresholdOptions = new Int[64]
NumericEnabledOptions = new Int[64]
NumericExecutionModeOptions = new Int[64]
NumericExecutionIntervalOptions = new Int[64]
NumericMessageOptions = new Int[64]
    NumericRuleNameOptions = new Int[64]
NumericDeleteOptions = new Int[64]
    if ServiceHub == None

        Debug.Trace("[PSF] ERROR: MCM Service Hub missing.")

        return

    endif

    Registry = ServiceHub.GetRegistry()
    ProviderManager = ServiceHub.GetProviderManager()
    ActionManager = ServiceHub.GetActionManager()
    RuleManager = ServiceHub.GetRuleManager()
    AssignmentManager = ServiceHub.GetActionAssignmentManager()
    EventBus = ServiceHub.GetEventBus()
    MCMData = ServiceHub.GetMCMData()
    StateStore = ServiceHub.GetStateStore()
    APIManager = ServiceHub.GetAPIManager()
    APIConfigurationManager = ServiceHub.GetAPIConfigurationManager()
    APIDefinitionManager = ServiceHub.GetAPIDefinitionManager()
    
PSFAPIDefinitionManager definitionManager = ServiceHub.GetAPIDefinitionManager()

if definitionManager != None
    Debug.Trace("[PSF][MCM] API Definition Manager connected.")
    Debug.Trace("[PSF][MCM] Definition Count = " + definitionManager.GetDefinitionCount())
else
    Debug.Trace("[PSF][MCM] ERROR: API Definition Manager unavailable.")
endif
    if MCMData != None

        MCMData.Initialize()

    else

        Debug.Trace("[PSF] ERROR: MCM Data unavailable.")

    endif

    if RuleEditor != None

        RuleEditor.Initialize(ServiceHub)

    else

        Debug.Trace("[PSF] ERROR: Rule Editor property is missing.")

    endif

    ;----------------------------------------------------------------------
    ; PSF / Adapter Boolean editor defaults
    ;----------------------------------------------------------------------

    NewBooleanStateID = GetFirstStateID()

    if NewBooleanStateID >= 0

        NewBooleanNamespace = GetNamespaceByStateID(NewBooleanStateID)

    else

        NewBooleanNamespace = ""

    endif

    NewBooleanRequired = True
    NewBooleanActionID = GetFirstActionID()
    NewBooleanExecutionMode = 0
    NewBooleanExecutionInterval = 0.0
    NewBooleanAdapterMessage = ""
    NewBooleanRuleName = ""
    NewBooleanDebugNotification = False
    NewBooleanHUDNotification = False

    ;----------------------------------------------------------------------
    ; API Boolean editor defaults
    ;----------------------------------------------------------------------

    BooleanAPISelectedScriptIndex = -1
    BooleanAPISelectedScriptObject = 0

    BooleanAPISelectedFunctionIndex = -1
    BooleanAPISelectedFunctionObject = 0

    BooleanAPIScriptSearch = ""

    RC2ResetScriptPage(False)
    BooleanAPIFunctionSearch = ""

    NewBooleanAPIRequired = True
    NewBooleanAPIActionID = GetFirstActionID()
    NewBooleanAPIExecutionMode = 0
    NewBooleanAPIExecutionInterval = 0.0
    NewBooleanAPIMessage = ""
    NewBooleanRuleName = ""
    NewBooleanDebugNotification = False
    NewBooleanHUDNotification = False

    ;----------------------------------------------------------------------
    ; Numeric editor defaults
    ;----------------------------------------------------------------------

    NewNumericStateID = GetFirstStateID()

    if NewNumericStateID >= 0

        NewNumericNamespace = GetNamespaceByStateID(NewNumericStateID)

    else

        NewNumericNamespace = ""

    endif

    NewNumericOperator = 0
    NewNumericThreshold = 0.0
    NewNumericActionID = GetFirstActionID()
    NewNumericExecutionMode = 0
    NewNumericExecutionInterval = 0.0
    NewNumericMessage = ""
    NewNumericRuleName = ""
    NewNumericDebugNotification = False
    NewNumericHUDNotification = False

    ;----------------------------------------------------------------------
    ; Import selection defaults
    ;----------------------------------------------------------------------

    SelectedImportRuleIndex = 0
;----------------------------------------------------------------------
; Import selection defaults
;----------------------------------------------------------------------

SelectedImportRuleIndex = 0

LoadFrameworkSettings()
    LoadFrameworkSettings()

EndEvent


;==============================================================================
; LOAD SETTINGS
;==============================================================================

Function LoadFrameworkSettings()

    if MCMData == None

        return

    endif

    FrameworkEnabled = MCMData.IsFrameworkEnabled()
    DebugLogging = MCMData.IsDebugLoggingEnabled()
    ShowStateNotifications = MCMData.AreStateNotificationsEnabled()

EndFunction


; Existing saves may skip OnConfigInit after a script upgrade.  Use a
; separate scalar flag to avoid comparing an uninitialized Papyrus array
; against None (which produced runtime cast errors in the reported log).
Function EnsureAPIArgumentArrays()
    if !APIArgumentArraysReady
        APIArgumentOptionIDs = new Int[8]
        APIArgumentValues = new String[8]
        APIArgumentCount = 0
        APIArgumentFunctionObject = 0
        APIArgumentArraysReady = True
        Debug.Trace("[PSF][MCM] API argument arrays initialized for existing save.")
    endif
EndFunction

;==============================================================================
; PAGE RESET
;==============================================================================

Event OnPageReset(String Page)

    if Page == "Key Input Configuration"
        DrawKeyInputConfigurationPage()
        return
    endif


    ResetAPIActionCatalogueOptionIDs()
    ResetAPIInputCatalogueOptionIDs()

    OptionBooleanInputType = -1
    OptionBooleanAPIInput = -1
    OptionBooleanActionType = -1
    OptionNumericInputType = -1
    OptionNumericAPIInput = -1
    OptionNumericActionType = -1

    ; Reset cross-page menu option IDs
    OptionAPIAdapterTargetType = -1
    OptionImportRuleSelection = -1
    OptionImportSelectedRule = -1
    OptionBooleanState = -1
    OptionNumericState = -1
    OptionBooleanAction = -1
    OptionBooleanAPIAction = -1
    OptionNumericAction = -1

    EnsureAPIActionEditorReady()
    ResetAPIActionOptionIDs()

    OptionAPIAdapterName = -1
    OptionAPIAdapterInterval = -1
    OptionAPIAdapterPriority = -1
    OptionAPIPollingCapacity = -1
    OptionAPIAdapterSave = -1
    OptionAPIAdapterNew = -1
    OptionAPIAdapterLoad = -1
    OptionAPIAdapterDelete = -1
    OptionAPIAdapterSavedSelection = -1
    OptionAPIAdapterEnabled = -1
    OptionAPIAdapterEnableAll = -1
    OptionAPIAdapterDisableAll = -1
    EnsureAPIArgumentArrays()
    Int resetIndex = 0
    While resetIndex < MaxAPIArguments
        APIArgumentOptionIDs[resetIndex] = -1
        resetIndex += 1
    EndWhile

    if Page == "Status"

        DrawStatusPage()

    elseif Page == "States"

        DrawStatesPage()

    elseif Page == "Providers"

        DrawProvidersPage()

    elseif Page == "API Input Configuration"

        DrawAPIAdapterConfigurationPage()

    elseif Page == "Boolean Rules"

        DrawBooleanRulesPage()

    elseif Page == "Numeric Rules"

        DrawNumericRulesPage()

    elseif Page == "Diagnostics"

        DrawDiagnosticsPage()

    elseif Page == "API Catalogue"

        DrawAPICataloguePage()

    elseif Page == "API Action Configuration"

        DrawAPIActionConfigurationPage()

    else

        DrawSettingsPage()

    endif

EndEvent


;==============================================================================
; SETTINGS PAGE
;==============================================================================

Function DrawSettingsPage()

    LoadFrameworkSettings()

    SetCursorFillMode(TOP_TO_BOTTOM)

    AddHeaderOption("Framework Settings")

    OptionFramework = AddToggleOption( \
        "Framework Enabled", \
        FrameworkEnabled \
    )

    OptionDebug = AddToggleOption( \
        "Debug Logging", \
        DebugLogging \
    )

    OptionNotifications = AddToggleOption( \
        "Show State Changes", \
        ShowStateNotifications \
    )

    AddHeaderOption("API Polling Settings")
    if APIConfigurationManager != None
        OptionAPIPollingCapacity = AddSliderOption("Maximum Concurrent Requests", APIConfigurationManager.GetPollingCapacity() as Float, "{0}")
    endif

EndFunction


;==============================================================================
; STATUS PAGE
;==============================================================================

Function DrawStatusPage()

    LoadFrameworkSettings()

    SetCursorFillMode(TOP_TO_BOTTOM)

    AddHeaderOption("PSF Framework Status")
    AddHeaderOption("Framework")

    if ServiceHub != None

        AddTextOption("Service Hub", "READY")

    else

        AddTextOption("Service Hub", "MISSING")

    endif

    AddTextOption("Framework Enabled", FrameworkEnabled as String)
    AddTextOption("Debug Logging", DebugLogging as String)
    AddTextOption("Notifications", ShowStateNotifications as String)

    AddHeaderOption("Core Services")

    AddTextOption("MCM Data", GetReadyText(MCMData != None))
    AddTextOption("Event Bus", GetReadyText(EventBus != None))
    AddTextOption("State Store", GetReadyText(StateStore != None))
    AddTextOption("Registry", GetReadyText(Registry != None))
    AddTextOption("Provider Manager", GetReadyText(ProviderManager != None))
    AddTextOption("Rule Manager", GetReadyText(RuleManager != None))
    AddTextOption("Action Manager", GetReadyText(ActionManager != None))
    AddTextOption("Rule Editor", GetReadyText(RuleEditor != None))
    AddTextOption("API Manager", GetReadyText(APIManager != None))

    AddHeaderOption("Framework Objects")

    if Registry != None

        AddTextOption( \
            "Registered States", \
            Registry.GetStateCount() as String \
        )

    else

        AddTextOption("Registered States", "N/A")

    endif

    if ProviderManager != None

        AddTextOption( \
            "Registered Providers", \
            ProviderManager.GetProviderCount() as String \
        )

    else

        AddTextOption("Registered Providers", "N/A")

    endif

    if MCMData != None

        AddTextOption( \
            "Boolean Rules", \
            MCMData.GetBooleanInstructionCount() as String \
        )

        AddTextOption( \
            "Numeric Rules", \
            MCMData.GetNumericInstructionCount() as String \
        )

    else

        AddTextOption("Boolean Rules", "N/A")
        AddTextOption("Numeric Rules", "N/A")

    endif

    if ActionManager != None

        AddTextOption( \
            "Registered Actions", \
            ActionManager.GetActionCount() as String \
        )

    else

        AddTextOption("Registered Actions", "N/A")

    endif

    AddHeaderOption("Information")

    if MCMData != None

        AddTextOption( \
            "Framework Version", \
            MCMData.GetFrameworkVersion() \
        )

    else

        AddTextOption("Framework Version", "Unknown")

    endif

EndFunction


;==============================================================================
; READY TEXT
;==============================================================================

String Function GetReadyText(Bool abReady)

    if abReady

        return "READY"

    endif

    return "MISSING"

EndFunction


;==============================================================================
; API CATALOGUE PAGE
;==============================================================================

Function DrawAPICataloguePage()

    SetCursorFillMode(TOP_TO_BOTTOM)

    AddHeaderOption("PSF API Catalogue")

    if APIManager == None

        AddTextOption("API Manager", "MISSING")

        return

    endif

    if !APIManager.IsReady()

        AddTextOption("API Manager", "NOT READY")

        return

    endif

    AddTextOption("API Manager", "READY")

    AddHeaderOption("Catalogue Summary")

    AddTextOption( \
        "Scripts", \
        APIManager.GetScriptCount() as String \
    )

    AddTextOption( \
        "Functions", \
        APIManager.GetCatalogueFunctionCount() as String \
    )

    AddTextOption( \
        "Events", \
        APIManager.GetCatalogueEventCount() as String \
    )

    AddTextOption( \
        "Properties", \
        APIManager.GetCataloguePropertyCount() as String \
    )

    AddTextOption( \
        "Parse Warnings", \
        APIManager.GetCatalogueWarningCount() as String \
    )

    AddTextOption("Catalogue", "READ ONLY")

    AddHeaderOption("Catalogue Information")

    AddTextOption( \
        "Catalogue Version", \
        APIManager.GetCatalogueVersion() \
    )

    AddTextOption( \
        "Scanner", \
        APIManager.GetScannerName() \
    )

    AddHeaderOption("API Browser")

    AddTextOption( \
        "Status", \
        "Catalogue loaded successfully" \
    )

    AddTextOption( \
        "Use", \
        "Boolean Rules page" \
    )

EndFunction


;==============================================================================
; API FUNCTION DETAILS
;==============================================================================

String Function GetAPIFunctionDetails()

    if APIManager == None

        return ""

    endif

    if BooleanAPISelectedFunctionObject <= 0

        return ""

    endif

    return APIManager.GetFunctionDeclaration( \
        BooleanAPISelectedFunctionObject \
    )

EndFunction


;==============================================================================
; API SCRIPT MENU OPTIONS
;==============================================================================


;==============================================================================
; SHARED API SCRIPT BROWSER
;==============================================================================



;==============================================================================
; PERSISTENT API SCRIPT FAVOURITES
;==============================================================================

Int APIFavouritesObject = 0

String Function GetAPIFavouriteToggleText(Int aiScriptObject)
    if aiScriptObject <= 0 || APIManager == None
        return "Select Script"
    endif
    if IsAPIScriptFavourite(APIManager.GetScriptName(aiScriptObject))
        return "REMOVE"
    endif
    return "ADD"
EndFunction

String Function GetAPIFavouritesPath()

    return JContainers.userDirectory() + "PSF_APIFavourites.json"

EndFunction

Bool Function EnsureAPIFavouritesLoaded()

    if APIFavouritesObject > 0
        if JValue.isArray(APIFavouritesObject)
            return True
        endif
    endif

    Int loadedObject = JValue.readFromFile(GetAPIFavouritesPath())

    if loadedObject > 0

        if !JValue.isArray(loadedObject)
            Debug.Trace("[PSF FAVOURITES] Invalid favourites file.")
            return False
        endif

    else

        loadedObject = JArray.object()

    endif

    if loadedObject <= 0
        return False
    endif

    APIFavouritesObject = JValue.retain(loadedObject, "PSF_APIFavourites")

    return APIFavouritesObject > 0

EndFunction

Bool Function IsAPIScriptFavourite(String asName)

    if asName == ""
        return False
    endif

    if !EnsureAPIFavouritesLoaded()
        return False
    endif

    return JArray.findStr(APIFavouritesObject, asName) >= 0

EndFunction

Bool Function SaveAPIFavourites()

    if !EnsureAPIFavouritesLoaded()
        return False
    endif

    JValue.writeToFile(APIFavouritesObject, GetAPIFavouritesPath())

    Int verifiedObject = JValue.readFromFile(GetAPIFavouritesPath())

    if verifiedObject <= 0
        return False
    endif

    if !JValue.isArray(verifiedObject)
        return False
    endif

    Int count = JArray.count(APIFavouritesObject)

    if JArray.count(verifiedObject) != count
        return False
    endif

    Int i = 0

    While i < count

        if JArray.getStr(verifiedObject, i) != JArray.getStr(APIFavouritesObject, i)
            return False
        endif

        i += 1

    EndWhile

    return True

EndFunction

Bool Function ToggleAPIScriptFavourite(String asName)
    RC2ResetScriptPage(False)
    RC2ResetScriptPage(True)

    if asName == ""
        return False
    endif

    if !EnsureAPIFavouritesLoaded()
        return False
    endif

    Int index = JArray.findStr(APIFavouritesObject, asName)

    if index >= 0

        JArray.eraseIndex(APIFavouritesObject, index)

        if !SaveAPIFavourites()
            JArray.addStr(APIFavouritesObject, asName, index)
            return False
        endif

        Debug.Notification("[PSF] Removed favourite: " + asName)

    else

        JArray.addStr(APIFavouritesObject, asName)

        if !SaveAPIFavourites()
            JArray.eraseIndex(APIFavouritesObject, JArray.count(APIFavouritesObject) - 1)
            return False
        endif

        Debug.Notification("[PSF] Added favourite: " + asName)

    endif

    return True

EndFunction

String[] Function GetVisibleAPIScriptCategories()
    return GetAPIScriptCategories()
EndFunction

Int Function GetAPICategoryMenuIndex(Int aiCategory)
    if aiCategory >= 0 && aiCategory <= 7
        return aiCategory
    endif
    return 0
EndFunction

Int Function GetAPICategoryFromMenuIndex(Int aiIndex)
    if aiIndex >= 0 && aiIndex <= 7
        return aiIndex
    endif
    return 0
EndFunction

String[] Function GetAPIScriptCategories()

    String[] categories = new String[8]

    categories[0] = "Common Scripts"
    categories[1] = "Favourites"
    categories[2] = "A-F"
    categories[3] = "G-K"
    categories[4] = "L-P"
    categories[5] = "Q-U"
    categories[6] = "V-Z"
    categories[7] = "Other"

    return categories

EndFunction

String Function GetAPIScriptCategoryText(Int aiCategory)

    String[] categories = GetAPIScriptCategories()

    if aiCategory < 0 || aiCategory >= categories.Length
        return categories[0]
    endif

    return categories[aiCategory]

EndFunction

Bool Function IsCommonAPIScript(String asName)

    String commonScripts = "|Actor|ActorBase|Game|ObjectReference|Spell|Weather|Utility|Quest|Form|MagicEffect|ActiveMagicEffect|GlobalVariable|Faction|Cell|Location|Race|Armor|Weapon|Potion|Shout|Perk|Keyword|Input|UI|Math|StringUtil|SKSE|"

    return StringUtil.Find(commonScripts, "|" + asName + "|") >= 0

EndFunction

Bool Function MatchesAPIScriptCategory(String asName, String asSearch, Int aiCategory)

    if asName == ""
        return False
    endif

    ; Search overrides the selected category.

    if asSearch != ""
        return StringUtil.Find(asName, asSearch) >= 0
    endif

    if aiCategory == 0
        return IsCommonAPIScript(asName)
    endif

    ; Persistent favourites filter.

    if aiCategory == 1
        return IsAPIScriptFavourite(asName)
    endif

    String firstCharacter = StringUtil.Substring(asName, 0, 1)

    if aiCategory == 2
        return StringUtil.Find("ABCDEFabcdef", firstCharacter) >= 0
    elseif aiCategory == 3
        return StringUtil.Find("GHIJKghijk", firstCharacter) >= 0
    elseif aiCategory == 4
        return StringUtil.Find("LMNOPlmnop", firstCharacter) >= 0
    elseif aiCategory == 5
        return StringUtil.Find("QRSTUqrstu", firstCharacter) >= 0
    elseif aiCategory == 6
        return StringUtil.Find("VWXYZvwxyz", firstCharacter) >= 0
    elseif aiCategory == 7
        return StringUtil.Find("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz", firstCharacter) < 0
    endif

    return False

EndFunction

Int[] RC1FScriptMenuIndices
String[] RC1FScriptMenuNames
String RC1FScriptMenuSearch
Int RC1FScriptMenuCategory = -99
Int RC1FScriptMenuRevision = -1

Int RC2CachedOffset = -1
String RC2CachedPage = ""
Int RC2InputOffset = 0
Int RC2ActionOffset = 0
Int RC2NextOffset = -1
Int RC2PrevMenuIndex = -1
Int RC2NextMenuIndex = -1
Int[] RC2InputHistory
Int[] RC2ActionHistory
Int RC2InputPage = 0
Int RC2ActionPage = 0

String Function RC2Lower(String asText)
    String result = ""
    Int i = 0
    Int n = StringUtil.GetLength(asText)
    While i < n
        Int code = StringUtil.AsOrd(StringUtil.Substring(asText, i, 1))
        if code >= 65 && code <= 90
            code += 32
        endif
        result += StringUtil.AsChar(code)
        i += 1
    EndWhile
    return result
EndFunction

; RC1F.2A: local arrays only. No persistent array cache or dynamic SKSE allocation.
Function RC2ResetScriptPage(Bool abAction)
    if abAction
        RC2ActionPage = 0
    else
        RC2InputPage = 0
    endif
EndFunction

Int Function RC2CurrentScriptPage()
    if CurrentPage == "API Action Configuration"
        return RC2ActionPage
    endif
    return RC2InputPage
EndFunction

; Slot zero is the row count. Nonnegative values are catalogue indices.
; -2 and -3 are Previous and Next. -4 means catalogue unavailable.
Int[] Function RC2BuildScriptRows(String asSearch, Int aiCategory)
    Int[] rows = new Int[67]
    rows[0] = 0
    if APIManager == None
        rows[0] = 1
        rows[1] = -4
        return rows
    endif
    Int browser = APIManager.GetPreparedScriptBrowser()
    if browser <= 0
        rows[0] = 1
        rows[1] = -4
        return rows
    endif
    Int namesObject = JMap.getObj(browser, "names", 0)
    Int lowerObject = JMap.getObj(browser, "lower_names", 0)
    Int exactObject = JMap.getObj(browser, "exact", 0)
    String search = RC2Lower(asSearch)
    Int searchLength = StringUtil.GetLength(search)
    Int candidates = 0
    Int exactIndex = -1
    Bool favouritesOnly = search == "" && aiCategory == 1
    if search != ""
        exactIndex = JMap.getInt(exactObject, search, -1)
        Int gramLength = searchLength
        if gramLength > 3
            gramLength = 3
        endif
        Int gramMap = JMap.getObj(browser, "grams", 0)
        candidates = JMap.getObj(gramMap, StringUtil.Substring(search, 0, gramLength), 0)
        if gramLength == 3 && candidates > 0
            Int gramOffset = 1
            Int gramTotal = searchLength - 2
            Int smallest = JArray.count(candidates)
            While gramOffset < gramTotal && candidates > 0
                Int candidateGram = JMap.getObj(gramMap, StringUtil.Substring(search, gramOffset, 3), 0)
                if candidateGram <= 0
                    candidates = 0
                elseif JArray.count(candidateGram) < smallest
                    candidates = candidateGram
                    smallest = JArray.count(candidateGram)
                endif
                gramOffset += 1
            EndWhile
        endif
    elseif favouritesOnly
        if EnsureAPIFavouritesLoaded()
            candidates = APIFavouritesObject
        endif
    else
        candidates = JMap.getObj(JMap.getObj(browser, "categories", 0), aiCategory as String, 0)
    endif
    Int total = 0
    if candidates > 0
        total = JArray.count(candidates)
    endif
    Int pageNo = RC2CurrentScriptPage()
    if pageNo < 0
        pageNo = 0
    endif
    Int skipCount = pageNo * 64
    Int matched = 0
    Int rowCount = 0
    Int cursor = 0
    Bool more = False
    ; Plain categories are pre-grouped: jump directly to the requested page.
    if search == "" && !favouritesOnly
        cursor = skipCount
        matched = skipCount
    endif
    if exactIndex >= 0
        if skipCount == 0
            rowCount = 1
            rows[1] = exactIndex
        endif
        matched = 1
    endif
    While cursor < total && !more
        Int si = -1
        if favouritesOnly
            si = JMap.getInt(exactObject, RC2Lower(JArray.getStr(candidates, cursor)), -1)
        else
            si = JArray.getInt(candidates, cursor, -1)
        endif
        if si >= 0 && si != exactIndex
            Bool matches = True
            if searchLength > 3
                matches = StringUtil.Find(JArray.getStr(lowerObject, si), search) >= 0
            endif
            if matches
                if matched >= skipCount
                    if rowCount < 64
                        rowCount += 1
                        rows[rowCount] = si
                    else
                        more = True
                    endif
                endif
                matched += 1
            endif
        endif
        cursor += 1
    EndWhile
    if pageNo > 0
        rowCount += 1
        rows[rowCount] = -2
    endif
    if more
        rowCount += 1
        rows[rowCount] = -3
    endif
    rows[0] = rowCount
    return rows
EndFunction

; Vanilla Papyrus literal allocation. SkyUI receives exactly the populated rows.
String[] Function RC2AllocateMenu(Int aiCount)
    String[] result
    if aiCount == 1
        result = new String[1]
    elseif aiCount == 2
        result = new String[2]
    elseif aiCount == 3
        result = new String[3]
    elseif aiCount == 4
        result = new String[4]
    elseif aiCount == 5
        result = new String[5]
    elseif aiCount == 6
        result = new String[6]
    elseif aiCount == 7
        result = new String[7]
    elseif aiCount == 8
        result = new String[8]
    elseif aiCount == 9
        result = new String[9]
    elseif aiCount == 10
        result = new String[10]
    elseif aiCount == 11
        result = new String[11]
    elseif aiCount == 12
        result = new String[12]
    elseif aiCount == 13
        result = new String[13]
    elseif aiCount == 14
        result = new String[14]
    elseif aiCount == 15
        result = new String[15]
    elseif aiCount == 16
        result = new String[16]
    elseif aiCount == 17
        result = new String[17]
    elseif aiCount == 18
        result = new String[18]
    elseif aiCount == 19
        result = new String[19]
    elseif aiCount == 20
        result = new String[20]
    elseif aiCount == 21
        result = new String[21]
    elseif aiCount == 22
        result = new String[22]
    elseif aiCount == 23
        result = new String[23]
    elseif aiCount == 24
        result = new String[24]
    elseif aiCount == 25
        result = new String[25]
    elseif aiCount == 26
        result = new String[26]
    elseif aiCount == 27
        result = new String[27]
    elseif aiCount == 28
        result = new String[28]
    elseif aiCount == 29
        result = new String[29]
    elseif aiCount == 30
        result = new String[30]
    elseif aiCount == 31
        result = new String[31]
    elseif aiCount == 32
        result = new String[32]
    elseif aiCount == 33
        result = new String[33]
    elseif aiCount == 34
        result = new String[34]
    elseif aiCount == 35
        result = new String[35]
    elseif aiCount == 36
        result = new String[36]
    elseif aiCount == 37
        result = new String[37]
    elseif aiCount == 38
        result = new String[38]
    elseif aiCount == 39
        result = new String[39]
    elseif aiCount == 40
        result = new String[40]
    elseif aiCount == 41
        result = new String[41]
    elseif aiCount == 42
        result = new String[42]
    elseif aiCount == 43
        result = new String[43]
    elseif aiCount == 44
        result = new String[44]
    elseif aiCount == 45
        result = new String[45]
    elseif aiCount == 46
        result = new String[46]
    elseif aiCount == 47
        result = new String[47]
    elseif aiCount == 48
        result = new String[48]
    elseif aiCount == 49
        result = new String[49]
    elseif aiCount == 50
        result = new String[50]
    elseif aiCount == 51
        result = new String[51]
    elseif aiCount == 52
        result = new String[52]
    elseif aiCount == 53
        result = new String[53]
    elseif aiCount == 54
        result = new String[54]
    elseif aiCount == 55
        result = new String[55]
    elseif aiCount == 56
        result = new String[56]
    elseif aiCount == 57
        result = new String[57]
    elseif aiCount == 58
        result = new String[58]
    elseif aiCount == 59
        result = new String[59]
    elseif aiCount == 60
        result = new String[60]
    elseif aiCount == 61
        result = new String[61]
    elseif aiCount == 62
        result = new String[62]
    elseif aiCount == 63
        result = new String[63]
    elseif aiCount == 64
        result = new String[64]
    elseif aiCount == 65
        result = new String[65]
    elseif aiCount == 66
        result = new String[66]
    else
        result = new String[1]
    endif
    return result
EndFunction

String[] Function BuildFilteredAPIScriptOptions(String asSearch, Int aiCategory)
    Int[] rows = RC2BuildScriptRows(asSearch, aiCategory)
    String[] options
    if rows == None
        options = new String[1]
        options[0] = "Script browser unavailable"
        return options
    endif
    Int rowCount = rows[0]
    if rowCount <= 0 || rowCount > 66
        options = new String[1]
        options[0] = "No matching API scripts"
        return options
    endif
    options = RC2AllocateMenu(rowCount)
    if options == None
        options = new String[1]
        options[0] = "Script menu allocation failed"
        return options
    endif
    if rows[1] == -4
        options[0] = "API catalogue unavailable"
        return options
    endif
    Int browser = APIManager.GetPreparedScriptBrowser()
    Int namesObject = JMap.getObj(browser, "names", 0)
    Int i = 0
    While i < rowCount
        Int si = rows[i + 1]
        if si == -2
            options[i] = "<< Previous page"
        elseif si == -3
            options[i] = "Next page >>"
        elseif si == -4
            options[i] = "API catalogue unavailable"
        else
            options[i] = JArray.getStr(namesObject, si)
        endif
        i += 1
    EndWhile
    return options
EndFunction

Bool Function RC2NavigateScriptPage(Int aiMenuIndex, Bool abAction)
    String searchText = BooleanAPIScriptSearch
    Int category = BooleanAPIScriptCategory
    if abAction
        searchText = APIActionScriptSearch
        category = APIActionScriptCategory
    endif
    Int[] rows = RC2BuildScriptRows(searchText, category)
    if rows == None
        return False
    endif
    if aiMenuIndex < 0 || aiMenuIndex >= rows[0]
        return False
    endif
    Int si = rows[aiMenuIndex + 1]
    if si != -2 && si != -3
        return False
    endif
    Int delta = 1
    if si == -2
        delta = -1
    endif
    if abAction
        RC2ActionPage += delta
    else
        RC2InputPage += delta
    endif
    ForcePageReset()
    return True
EndFunction

Int Function ResolveFilteredAPIScriptIndex(Int aiMenuIndex, String asSearch, Int aiCategory)
    Int[] rows = RC2BuildScriptRows(asSearch, aiCategory)
    if rows == None
        return -1
    endif
    if aiMenuIndex < 0 || aiMenuIndex >= rows[0]
        return -1
    endif
    Int si = rows[aiMenuIndex + 1]
    if si < 0 || APIManager == None
        return -1
    endif
    Int scriptObject = APIManager.GetScriptByIndex(si)
    if scriptObject <= 0
        return -1
    endif
    Int browser = APIManager.GetPreparedScriptBrowser()
    if browser <= 0
        return -1
    endif
    if APIManager.GetScriptName(scriptObject) != JArray.getStr(JMap.getObj(browser, "names", 0), si)
        return -1
    endif
    return si
EndFunction

String[] Function GetAPIScriptMenuOptions()

    return BuildFilteredAPIScriptOptions(BooleanAPIScriptSearch, BooleanAPIScriptCategory)

EndFunction


;==============================================================================
; BUILD IMPORT RULE LIST
;==============================================================================

Function BuildImportRuleList()

    if RuleImporter == None

        Debug.Trace( \
            "[PSF] MCM: RuleImporter property is not assigned." \
        )

        ImportRuleNames = None

        return

    endif

    Int count = RuleImporter.GetAvailableRuleCount()

    if count <= 0

        ImportRuleNames = None
        SelectedImportRuleIndex = 0

        Debug.Trace( \
            "[PSF] MCM: No importable rules available." \
        )

        return

    endif

    if count > 64

        count = 64

    endif

    ImportRuleNames = new String[64]

    Int i = 0

    while i < count

        ImportRuleNames[i] = \
            RuleImporter.GetAvailableRuleName(i)

        i += 1

    endwhile

    if SelectedImportRuleIndex < 0

        SelectedImportRuleIndex = 0

    endif

    if SelectedImportRuleIndex >= count

        SelectedImportRuleIndex = 0

    endif

    Debug.Trace( \
        "[PSF] MCM: Import catalogue loaded. Count = " + count \
    )

EndFunction


;==============================================================================
; SELECTED IMPORT RULE TEXT
;==============================================================================

String Function GetSelectedImportRuleText()

    if RuleImporter == None

        return "Importer unavailable"

    endif

    Int count = RuleImporter.GetAvailableRuleCount()

    if count <= 0

        return "No rules available"

    endif

    if SelectedImportRuleIndex < 0

        SelectedImportRuleIndex = 0

    endif

    if SelectedImportRuleIndex >= count

        SelectedImportRuleIndex = 0

    endif

    return RuleImporter.GetAvailableRuleName( \
        SelectedImportRuleIndex \
    )

EndFunction


;==============================================================================
; API SCRIPT INDEX FROM MENU INDEX
;==============================================================================

Int Function GetAPIScriptIndexFromMenuIndex(Int aiMenuIndex)

    return ResolveFilteredAPIScriptIndex(aiMenuIndex, BooleanAPIScriptSearch, BooleanAPIScriptCategory)

EndFunction


;==============================================================================
; SELECTED API SCRIPT TEXT
;==============================================================================

String Function GetSelectedAPIScriptText()

    if APIManager == None

        return "API Manager unavailable"

    endif

    if BooleanAPISelectedScriptObject <= 0

        return "Select Script"

    endif

    return APIManager.GetScriptName( \
        BooleanAPISelectedScriptObject \
    )

EndFunction


;==============================================================================
; SELECTED API FUNCTION TEXT
;==============================================================================

String Function GetSelectedAPIFunctionText()

    if APIManager == None

        return "API Manager unavailable"

    endif

    if BooleanAPISelectedFunctionObject <= 0

        return "Select Function"

    endif

    return APIManager.GetFunctionName( \
        BooleanAPISelectedFunctionObject \
    )

EndFunction


;==============================================================================
; BOOLEAN RULE SEARCH
;==============================================================================

Bool Function MatchesBooleanRuleSearch( \
    String asNamespace, \
    Int aiActionID, \
    String asMessage, \
    String asRuleName = "" \
)

    String actionText

    if asRuleName != "" && BooleanRuleSearch != ""
        if StringUtil.Find(asRuleName, BooleanRuleSearch) >= 0
            return True
        endif
    endif

    if BooleanRuleSearch == ""

        return True

    endif

    if StringUtil.Find( \
        asNamespace, \
        BooleanRuleSearch \
    ) >= 0

        return True

    endif

    actionText = GetActionText(aiActionID)

    if StringUtil.Find( \
        actionText, \
        BooleanRuleSearch \
    ) >= 0

        return True

    endif

    if StringUtil.Find( \
        asMessage, \
        BooleanRuleSearch \
    ) >= 0

        return True

    endif

    return False

EndFunction


;==============================================================================
; BOOLEAN CONDITION TEXT
;==============================================================================

String Function GetBooleanConditionText( \
    String asNamespace, \
    Bool abRequiredValue \
)

    if abRequiredValue

        return asNamespace + " == TRUE"

    endif

    return asNamespace + " == FALSE"

EndFunction


;==============================================================================
; STATES PAGE
;==============================================================================

Function DrawStatesPage()

    Int stateCount
    Int i
    Int stateID
    String stateName
    String stateNamespace
    String stateProvider

    SetCursorFillMode(TOP_TO_BOTTOM)

    AddHeaderOption("Registered States")

    if Registry == None

        AddTextOption("Registry", "Unavailable")

        return

    endif

    stateCount = Registry.GetStateCount()

    AddTextOption( \
        "Total States (incl. hidden)", \
        stateCount as String \
    )

    if stateCount == 0

        AddTextOption( \
            "States", \
            "None registered" \
        )

        return

    endif

    i = 0

    While i < stateCount

        stateID = Registry.GetStateIDByIndex(i)
        stateName = Registry.GetDisplayNameByIndex(i)
        stateNamespace = Registry.GetNamespaceByIndex(i)
        stateProvider = Registry.GetProviderByIndex(i)

        if !IsBetaHiddenWetnessState(stateNamespace)
            AddHeaderOption(stateName)

            if IsUnsupportedMovementRuleState(stateNamespace)
                AddTextOption("Support", "Unavailable for new rules")
            endif

            AddTextOption( \
                "State ID", \
                stateID as String \
            )

            AddTextOption( \
                "Namespace", \
                stateNamespace \
            )

            AddTextOption( \
                "Owner", \
                stateProvider \
            )

        endif

        i += 1

    EndWhile

EndFunction


;==============================================================================
; PROVIDERS PAGE
;==============================================================================

Function DrawProvidersPage()

    Int providerCount

    SetCursorFillMode(TOP_TO_BOTTOM)

    AddHeaderOption("Registered Providers")

    if ProviderManager == None

        AddTextOption( \
            "Provider Manager", \
            "Unavailable" \
        )

        return

    endif

    providerCount = ProviderManager.GetProviderCount()

    AddTextOption( \
        "Total Providers", \
        providerCount as String \
    )

    if providerCount == 0

        AddTextOption( \
            "Providers", \
            "No providers registered" \
        )

        return

    endif

    AddTextOption( \
        "Provider List", \
        "Provider details unavailable" \
    )

EndFunction
;==============================================================================
; API ADAPTER ARGUMENT EDITOR
;==============================================================================

;==============================================================================
; GENERIC API ADAPTER MCM HELPERS
;==============================================================================
Function ResetAPIAdapterArguments()
    ResetAPIInputCatalogueEditor()
    EnsureAPIArgumentArrays()
    APIArgumentCount = 0
    APIArgumentFunctionObject = 0
    Int i = 0
    While i < MaxAPIArguments
        APIArgumentValues[i] = ""
        APIArgumentOptionIDs[i] = -1
        i += 1
    EndWhile
EndFunction

Int Function GetAPIArgumentOptionIndex(Int aiOption)
    EnsureAPIArgumentArrays()
    Int i = 0
    While i < APIArgumentCount
        if APIArgumentOptionIDs[i] == aiOption
            return i
        endif
        i += 1
    EndWhile
    return -1
EndFunction

Int Function BuildAPIAdapterArgumentArray()
    EnsureAPIArgumentArrays()
    if APIManager == None || BooleanAPISelectedFunctionObject <= 0
        return 0
    endif
    Int count = APIManager.GetParameterCount(BooleanAPISelectedFunctionObject)
    if count > MaxAPIArguments || count < 0
        return 0
    endif
    Int arguments = JArray.object()
    Int i = 0
    While i < count
        Int parameter = APIManager.GetParameterByIndex(BooleanAPISelectedFunctionObject, i)
        String kind = APIManager.GetParameterType(parameter)
        String value = APIArgumentValues[i]
        Int entry = JMap.object()
        JMap.setStr(entry, "type", kind)
        if kind == "Int"
            JMap.setInt(entry, "intValue", value as Int)
        elseif kind == "Float"
            JMap.setFlt(entry, "floatValue", value as Float)
        elseif kind == "Bool"
            if value == "1" || value == "True" || value == "true"
                JMap.setInt(entry, "boolValue", 1)
            else
                JMap.setInt(entry, "boolValue", 0)
            endif
        elseif kind == "String"
            JMap.setStr(entry, "stringValue", value)
        elseif kind == "Spell"
            JMap.setStr(entry, "spellValue", value)
        elseif kind == "Form" || kind == "Perk" || kind == "Faction"
            JMap.setStr(entry, "formValue", value)
        elseif kind == "Actor" || kind == "ObjectReference"
            JMap.setStr(entry, "referenceValue", value)
        else
            Debug.Notification("[PSF] Unsupported API argument type: " + kind)
            JValue.release(arguments)
            return 0
        endif
        JArray.addObj(arguments, entry)
        i += 1
    EndWhile
    return arguments
EndFunction

; The SKSE bridge parses target FormIDs as hexadecimal strings (without 0x).
; Reject runtime-created FF references: their IDs are not stable across saves.
String Function EncodeAPIActorFormID(Actor akTarget)
    if akTarget == None
        return ""
    endif
    Int formID = akTarget.GetFormID()
    if formID <= 0
        return ""
    endif
    String digits = "0123456789ABCDEF"
    String encoded = ""
    Int remaining = formID
    While remaining > 0
        Int digit = remaining - (remaining / 16) * 16
        encoded = StringUtil.Substring(digits, digit, 1) + encoded
        remaining = remaining / 16
    EndWhile
    return encoded
EndFunction

Function SaveNewAPIAdapter()

    if !ValidateLiveInputEditorSelection()
        ShowMessage("Live API signature changed or is unavailable.", False)
        return
    endif

    Debug.Trace("[PSF SAVE] SaveNewAPIAdapter entered")
    Int arguments = 0
    String apiScriptName = ""
    String functionName = ""
    String returnType = ""
    Int newID = 0
    Int existing = 0
    Bool updated = False
    String targetMode = "G"
    String targetFormID = "0"
    String targetPlugin = ""
    if APIConfigurationManager == None || APIManager == None
        Debug.Notification("[PSF] API configuration unavailable")
        return
    endif
    if BooleanAPISelectedScriptObject <= 0 || BooleanAPISelectedFunctionObject <= 0
        Debug.Notification("[PSF] Select an API function first")
        return
    endif
    if NewAPIAdapterName == ""
        Debug.Notification("[PSF] Enter an adapter name")
        return
    endif
    if (NewAPIAdapterInterval as Float) < 0.1
        Debug.Notification("[PSF] Minimum update interval is 0.1 seconds")
        return
    endif
    apiScriptName = APIManager.GetScriptName(BooleanAPISelectedScriptObject)
    String eligibilityError = APIManager.GetRuntimeAPIEligibilityError(apiScriptName, BooleanAPISelectedFunctionObject)
    if eligibilityError != ""
        Debug.Notification("[PSF] " + eligibilityError)
        return
    endif

    Bool functionIsGlobal = APIManager.IsFunctionGlobal(BooleanAPISelectedFunctionObject)

    if functionIsGlobal

        if NewAPIAdapterTargetType != 0
            Debug.Notification("[PSF] Global invocation required.")
            return
        endif

    else

        if NewAPIAdapterTargetType != 1
            Debug.Notification("[PSF] Instance invocation required.")
            return
        endif

        if NewAPIAdapterTargetReference == None
            Debug.Notification("[PSF] Select an instance target.")
            return
        endif

        if apiScriptName != "Actor" && apiScriptName != "ObjectReference"
            Debug.Notification("[PSF] Unsupported instance target type.")
            return
        endif

        if apiScriptName == "Actor"
            if (NewAPIAdapterTargetReference as Actor) == None
                Debug.Notification("[PSF] Select a valid Actor target.")
                return
            endif
        endif

        if ServiceHub == None
            Debug.Notification("[PSF] ServiceHub unavailable.")
            return
        endif

        PSFAPIExecutionManager executionManager = ServiceHub.GetAPIExecutionManager()

        if executionManager == None
            Debug.Notification("[PSF] API Execution Manager unavailable.")
            return
        endif

        targetPlugin = executionManager.GetPersistentReferencePlugin(NewAPIAdapterTargetReference)
        targetFormID = executionManager.GetPersistentReferenceLocalID(NewAPIAdapterTargetReference)

        if targetPlugin == "" || targetFormID == ""
            Debug.Notification("[PSF] Target cannot be saved as a persistent reference.")
            return
        endif

        targetMode = "I"

    endif
    arguments = BuildAPIAdapterArgumentArray()

    Debug.Trace("[PSF API DEBUG] Function = " + APIManager.GetFunctionName(BooleanAPISelectedFunctionObject))
    Debug.Trace("[PSF API DEBUG] Expected parameters = " + APIManager.GetParameterCount(BooleanAPISelectedFunctionObject))
    Debug.Trace("[PSF API DEBUG] Arguments handle = " + arguments)
    Debug.Trace("[PSF API DEBUG] Is array = " + JValue.isArray(arguments))

    if JValue.isArray(arguments)
        Debug.Trace("[PSF API DEBUG] Actual argument count = " + JArray.count(arguments))
    endif
    if !arguments
        Debug.Notification("[PSF] Could not build API arguments")
        return
    endif
    apiScriptName = APIManager.GetScriptName(BooleanAPISelectedScriptObject)
    functionName = APIManager.GetFunctionName(BooleanAPISelectedFunctionObject)
    returnType = APIManager.GetFunctionReturnType(BooleanAPISelectedFunctionObject)
    if EditingAPIAdapterID > 0
        existing = APIConfigurationManager.GetAdapterByID(EditingAPIAdapterID)
        if !existing || JMap.getInt(existing, "enabled") == 1
            JValue.release(arguments)
            Debug.Notification("[PSF] Disable the adapter before editing")
            return
        endif
        updated = APIConfigurationManager.UpdateAdapterWithPriority( \
            EditingAPIAdapterID, NewAPIAdapterName, apiScriptName, functionName, \
            returnType, targetMode, targetFormID, arguments, NewAPIAdapterInterval as Float, 0, targetPlugin, NewAPIAdapterPriority, NewAPIAdapterTriggerMode, NewAPIAdapterTriggerKey, NewAPIAdapterTriggerEdge \
        )
        JValue.release(arguments)
        if updated
            SelectedSavedAPIAdapterID = EditingAPIAdapterID
            Int savedPriorityEntry = APIConfigurationManager.GetAdapterByID(EditingAPIAdapterID)
            Debug.Trace("[PSF API INPUT EDIT] Saved ID=" + EditingAPIAdapterID + " Priority=" + GetAPIPollingPriorityText(APIConfigurationManager.GetAdapterPollingPriority(savedPriorityEntry)))
            Debug.Notification("[PSF] API adapter updated")
            ForcePageReset()
        else
            Debug.Notification("[PSF] API adapter update failed")
        endif
        return
    endif
    newID = APIConfigurationManager.CreateAdapterWithPriority( \
        NewAPIAdapterName, apiScriptName, functionName, returnType, \
        targetMode, targetFormID, arguments, NewAPIAdapterInterval as Float, 0, targetPlugin, NewAPIAdapterPriority, NewAPIAdapterTriggerMode, NewAPIAdapterTriggerKey, NewAPIAdapterTriggerEdge \
    )
    JValue.release(arguments)
    if newID > 0
        SelectedSavedAPIAdapterID = newID

        ; Register saved API inputs regardless of enabled status.
        if ServiceHub != None
            PSFAdapterManager inputAdapterManager = ServiceHub.GetAdapterManager()
            PSFAPIAdapter inputRuntimeAdapter = GetRuntimeAPIAdapter()

            if inputAdapterManager != None && inputRuntimeAdapter != None
                inputAdapterManager.RefreshAdapterStates(inputRuntimeAdapter)
            endif
        endif
        Debug.Notification("[PSF] API adapter saved (disabled): " + newID)
        ForcePageReset()
    else
        Debug.Notification("[PSF] API adapter save failed; check Papyrus log")
    endif
EndFunction

Function ClearAPIAdapterEditor()

    if ArgusLiveInputEditorRoot > 0
        if JMap.getInt(ArgusLiveInputEditorRoot, "argusLiveEditor") == 1
            JValue.release(ArgusLiveInputEditorRoot)
        endif
        ArgusLiveInputEditorRoot = 0
    endif

    APIInputSearchScope = -1

    if APIInputSearchResults > 0
        JValue.release(APIInputSearchResults)
        APIInputSearchResults = 0
    endif
    EditingAPIAdapterID = -1
    NewAPIAdapterName = ""
    NewAPIAdapterInterval = "0.5"
    NewAPIAdapterPriority = 1
    NewAPIAdapterTriggerMode = 0
    NewAPIAdapterTriggerKey = -1
    NewAPIAdapterTriggerEdge = 0
    NewAPIAdapterTargetType = 0
    NewAPIAdapterTargetReference = None
    BooleanAPISelectedScriptIndex = -1
    BooleanAPISelectedScriptObject = 0
    BooleanAPISelectedFunctionIndex = -1
    BooleanAPISelectedFunctionObject = 0
    BooleanAPIScriptSearch = ""
    RC2ResetScriptPage(False)
    BooleanAPIFunctionSearch = ""
    ResetAPIAdapterArguments()
EndFunction

Function LoadSelectedAPIAdapter()
    Int entry = 0
    Int loadedAdapterID = SelectedSavedAPIAdapterID
    Int liveRoot = 0
    String apiScriptLabel = ""
    String functionName = ""
    Int scriptIndex = -1
    Int functionIndex = -1
    Int scriptObject = 0
    Int functionObject = 0
    Int i = 0
    Int candidate = 0
    Int candidateFunction = 0
    Int args = 0
    Int count = 0
    Int arg = 0
    String kind = ""
    if APIConfigurationManager == None || APIManager == None
        return
    endif
    entry = APIConfigurationManager.GetAdapterByID(loadedAdapterID)
    if !entry
        Debug.Notification("[PSF] Select a saved adapter")
        return
    endif
    if JMap.getInt(entry, "enabled") == 1
        Debug.Notification("[PSF] Disable adapter before loading for editing")
        return
    endif
    apiScriptLabel = JMap.getStr(entry, "script")
    functionName = JMap.getStr(entry, "function")
    scriptIndex = -1
    functionIndex = -1
    scriptObject = 0
    functionObject = 0
    i = 0
    While i < APIManager.GetScriptCount() && scriptIndex < 0
        candidate = APIManager.GetScriptByIndex(i)
        if APIManager.GetScriptName(candidate) == apiScriptLabel
            scriptIndex = i
            scriptObject = candidate
        endif
        i += 1
    EndWhile
    if scriptIndex >= 0

        i = 0

        While i < APIManager.GetFunctionCount(scriptObject) && functionIndex < 0
            candidateFunction = APIManager.GetFunctionByIndex(scriptObject, i)
            if APIManager.GetFunctionName(candidateFunction) == functionName
                functionIndex = i
                functionObject = candidateFunction
            endif
            i += 1
        EndWhile

    endif

    if scriptIndex < 0 || functionIndex < 0

        liveRoot = BuildLiveInputEditorMetadata(entry)

        if liveRoot <= 0
            ShowMessage("Saved API input is unavailable or has an incompatible live signature.", False)
            return
        endif

        scriptObject = liveRoot
        functionObject = APIManager.GetFunctionByIndex(scriptObject, 0)

        scriptIndex = -1
        functionIndex = -1

        if functionObject <= 0
            JValue.release(liveRoot)
            return
        endif

    endif

    args = JMap.getObj(entry, "arguments")

    if !JValue.isArray(args)
        Debug.Notification("[PSF] Invalid saved argument array.")
        if liveRoot > 0
            JValue.release(liveRoot)
        endif
        return
    endif

    count = JArray.count(args)

    if count < 0 || count > MaxAPIArguments || count != APIManager.GetParameterCount(functionObject)
        Debug.Notification("[PSF] Saved argument count mismatch.")
        if liveRoot > 0
            JValue.release(liveRoot)
        endif
        return
    endif

    i = 0

    While i < count

        Int parameter = APIManager.GetParameterByIndex(functionObject, i)
        arg = JArray.getObj(args, i)

        if parameter <= 0 || arg <= 0
            Debug.Notification("[PSF] Invalid saved argument.")
            if liveRoot > 0
                JValue.release(liveRoot)
            endif
            return
        endif

        if APIManager.GetParameterType(parameter) != JMap.getStr(arg, "type")
            Debug.Notification("[PSF] Saved argument type mismatch.")
            if liveRoot > 0
                JValue.release(liveRoot)
            endif
            return
        endif

        i += 1

    EndWhile

    if APIManager.GetFunctionReturnType(functionObject) != JMap.getStr(entry, "returnType")
        Debug.Notification("[PSF] Saved return type mismatch.")
        if liveRoot > 0
            JValue.release(liveRoot)
        endif
        return
    endif

    String targetMode = JMap.getStr(entry, "targetMode")
    ObjectReference restoredTarget = None

    if APIManager.IsFunctionGlobal(functionObject)

        if targetMode != "G"
            Debug.Notification("[PSF] Saved invocation mode mismatch.")
            if liveRoot > 0
                JValue.release(liveRoot)
            endif
            return
        endif

    else

        if targetMode != "I"
            Debug.Notification("[PSF] Saved invocation mode mismatch.")
            if liveRoot > 0
                JValue.release(liveRoot)
            endif
            return
        endif

        if ServiceHub != None

            PSFAPIExecutionManager executionManager = ServiceHub.GetAPIExecutionManager()

            if executionManager != None
                restoredTarget = executionManager.ResolveSavedAPIInputTarget(entry)
            endif

        endif

    endif

    JValue.retain(entry)

    ClearAPIAdapterEditor()
    ArgusLiveInputEditorRoot = liveRoot
    EditingAPIAdapterID = loadedAdapterID
    BooleanAPISelectedScriptIndex = scriptIndex
    BooleanAPISelectedScriptObject = scriptObject
    BooleanAPISelectedFunctionIndex = functionIndex
    BooleanAPISelectedFunctionObject = functionObject
    NewAPIAdapterName = JMap.getStr(entry, "name")
    NewAPIAdapterInterval = JMap.getFlt(entry, "updateInterval") as String
    if targetMode == "I"

        NewAPIAdapterTargetType = 1
        NewAPIAdapterTargetReference = restoredTarget

        if restoredTarget == None
            Debug.Notification("[PSF] Reselect missing instance target.")
        endif

    else

        NewAPIAdapterTargetType = 0
        NewAPIAdapterTargetReference = None

    endif
    args = JMap.getObj(entry, "arguments")
    count = JArray.count(args)
    i = 0
    While i < count && i < MaxAPIArguments
        arg = JArray.getObj(args, i)
        kind = JMap.getStr(arg, "type")
        if kind == "Int"
            APIArgumentValues[i] = JMap.getInt(arg, "intValue") as String
        elseif kind == "Float"
            APIArgumentValues[i] = JMap.getFlt(arg, "floatValue") as String
        elseif kind == "Bool"
            APIArgumentValues[i] = JMap.getInt(arg, "boolValue") as String
        elseif kind == "String"
            APIArgumentValues[i] = JMap.getStr(arg, "stringValue")
        elseif kind == "Spell"
            APIArgumentValues[i] = JMap.getStr(arg, "spellValue")
        elseif kind == "Form" || kind == "Perk" || kind == "Faction"
            APIArgumentValues[i] = JMap.getStr(arg, "formValue")
        elseif kind == "Actor" || kind == "ObjectReference"
            APIArgumentValues[i] = JMap.getStr(arg, "referenceValue")
        endif
        i += 1
    EndWhile
    APIArgumentFunctionObject = functionObject
    APIArgumentCount = count
    ; Restore the selected entry's saved priority after all editor resets.
    NewAPIAdapterPriority = APIConfigurationManager.GetAdapterPollingPriority(entry)
    NewAPIAdapterTriggerMode = APIConfigurationManager.GetAdapterTriggerMode(entry)
    NewAPIAdapterTriggerKey = APIConfigurationManager.GetAdapterTriggerKey(entry)
    NewAPIAdapterTriggerEdge = APIConfigurationManager.GetAdapterTriggerEdge(entry)
    JValue.release(entry)

    Debug.Trace("[PSF API INPUT EDIT] Loaded ID=" + EditingAPIAdapterID + " Priority=" + GetAPIPollingPriorityText(NewAPIAdapterPriority))
    if OptionAPIAdapterPriority >= 0
        SetMenuOptionValue(OptionAPIAdapterPriority, GetAPIPollingPriorityText(NewAPIAdapterPriority))
    endif
    Debug.Notification("[PSF] Loaded adapter: " + NewAPIAdapterName)
    ForcePageReset()
EndFunction

Function DeleteSelectedAPIAdapter()
    Int entry = 0
    String name = ""
    if APIConfigurationManager == None || SelectedSavedAPIAdapterID < 1
        return
    endif
    entry = APIConfigurationManager.GetAdapterByID(SelectedSavedAPIAdapterID)
    if !entry
        return
    endif
    name = JMap.getStr(entry, "name")
    if !ShowMessage("Delete API adapter '" + name + "'? Existing rules referencing its state may need attention.", True)
        return
    endif
    if MCMData == None || MCMData.RCDependencyUsed(SelectedSavedAPIAdapterID, False)
        ShowMessage("API input is referenced by a rule or global rules are unavailable. Remove references before deleting.", False)
        return
    endif
    if APIConfigurationManager.DeleteAdapter(SelectedSavedAPIAdapterID)
        if EditingAPIAdapterID == SelectedSavedAPIAdapterID
            ClearAPIAdapterEditor()
        endif
        SelectedSavedAPIAdapterID = -1
        Debug.Notification("[PSF] Deleted adapter: " + name)
        ForcePageReset()
    else
        Debug.Notification("[PSF] Could not delete adapter")
    endif
EndFunction

Function ToggleSavedAPIAdapter()

    if APIConfigurationManager == None || SelectedSavedAPIAdapterID < 1
        return
    endif

    Int adapter = APIConfigurationManager.GetAdapterByID(SelectedSavedAPIAdapterID)

    if !adapter
        return
    endif

    Int enabled = 1

    if JMap.getInt(adapter, "enabled") == 1
        enabled = 0
    endif

    if enabled == 1
        Bool supported = False

        if APIManager != None

            if PSFAPIAdapter.RequiresLiveInputSignature(adapter, APIManager)

                supported = PSFAPIAdapter.ValidateLiveInputSignature(adapter) == ""

                if supported && JMap.getStr(adapter, "targetMode") == "I"

                    supported = False

                    if ServiceHub != None

                        PSFAPIExecutionManager liveExecutionManager = ServiceHub.GetAPIExecutionManager()

                        if liveExecutionManager != None
                            supported = liveExecutionManager.ResolveSavedAPIInputTarget(adapter) != None
                        endif

                    endif

                endif

            else

                supported = APIManager.IsRuntimeAPIApproved(JMap.getStr(adapter, "script"), JMap.getStr(adapter, "function"))

            endif

        endif

        if !supported
            ShowMessage("This API input is not technically supported by the current runtime.", False)
            return
        endif
        if !ShowMessage("Enable this API input for repeated execution? Only enable functions you trust to be polled safely.", True)
            return
        endif
    endif

    Bool changed = APIConfigurationManager.SetAdapterEnabled(SelectedSavedAPIAdapterID, enabled)

    if changed

        if enabled == 1
            Debug.Notification("[PSF] API Input enabled")
        else
            Debug.Notification("[PSF] API Input disabled")
        endif

        ForcePageReset()

    else

        Debug.Notification("[PSF] Failed to update API Input status")

    endif

EndFunction

Function SetAllSavedAPIAdaptersEnabled(Int aiEnabled)

    if APIConfigurationManager == None
        Debug.Notification("[PSF] API Configuration Manager unavailable")
        return
    endif

    if aiEnabled != 0 && aiEnabled != 1
        return
    endif

    Int savedCount = APIConfigurationManager.GetAdapterCount()

    if savedCount <= 0
        Debug.Notification("[PSF] No saved API Inputs")
        return
    endif

    String operation = "Enable"

    if aiEnabled == 0
        operation = "Disable"
    endif

    String confirmation = operation + " all " + savedCount + " saved API Inputs?"
    if aiEnabled == 1
        confirmation += " Enabled functions execute repeatedly. Only enable inputs you trust to be polled safely."
    endif
    if !ShowMessage(confirmation, True)
        return
    endif

    Int changedCount = APIConfigurationManager.SetAllAdaptersEnabled(aiEnabled)

    if changedCount < 0

        Debug.Notification("[PSF] Bulk API Input update failed")

    elseif changedCount == 0

        Debug.Notification("[PSF] No API Input status changes required")

    else

        if aiEnabled == 1
            Debug.Notification("[PSF] Enabled " + changedCount + " API Inputs")
        else
            Debug.Notification("[PSF] Disabled " + changedCount + " API Inputs")
        endif

    endif

    ForcePageReset()

EndFunction

Function DrawAPIAdapterArguments()
    EnsureAPIArgumentArrays()

    if APIManager == None
        return
    endif

    if BooleanAPISelectedFunctionObject <= 0
        AddTextOption("Function Arguments", "Select a function first")
        return
    endif

    Int parameterCount = APIManager.GetParameterCount( \
        BooleanAPISelectedFunctionObject \
    )

    if parameterCount > MaxAPIArguments
        APIArgumentCount = 0
        AddTextOption("Function Arguments", "Maximum 8 arguments supported")
        return
    endif

    if parameterCount == 0
        AddTextOption("Function Arguments", "No arguments required")
        return
    endif

    if APIArgumentFunctionObject != BooleanAPISelectedFunctionObject
        ResetAPIAdapterArguments()
        APIArgumentFunctionObject = BooleanAPISelectedFunctionObject
    endif
    APIArgumentCount = parameterCount

    Int i = 0

    While i < parameterCount

        Int parameterObject = APIManager.GetParameterByIndex( \
            BooleanAPISelectedFunctionObject, \
            i \
        )

        String parameterName = APIManager.GetParameterName(parameterObject)
        String parameterType = APIManager.GetParameterType(parameterObject)

        if IsArgumentCatalogueType(parameterType)
            DrawAPIInputCatalogueArgument(i, parameterType, parameterName)
        endif

        String argumentDisplay = APIArgumentValues[i]

        if argumentDisplay == ""
            argumentDisplay = "ENTER VALUE"
        endif

        APIArgumentOptionIDs[i] = AddInputOption( \
            "Input Source (Arg " + (i + 1) + ")", \
            argumentDisplay \
        )

        i += 1

    EndWhile

EndFunction
Function DrawAPIAdapterConfigurationPage()
    OptionAPIInputTest = -1
    OptionAPIAdapterSavedSelection = -1
    OptionAPIAdapterEnabled = -1
    OptionAPIAdapterEnableAll = -1
    OptionAPIAdapterDisableAll = -1
    OptionAPIAdapterNew = -1
    OptionAPIAdapterLoad = -1
    OptionAPIAdapterDelete = -1
 ;==========================================================================
    ; API ADAPTER CREATOR
    ;==========================================================================

    SetCursorFillMode(TOP_TO_BOTTOM)
    SetCursorPosition(0)

    ;--------------------------------------------------------------------------
    ; 1. API FUNCTION SELECTION
    ;--------------------------------------------------------------------------

    AddTextOption("Editor Mode", GetAPIInputEditorModeText(), OPTION_FLAG_DISABLED)
    AddHeaderOption(FormatMCMHeading("1. Select API Function"))

    OptionAPIInputSearchScope = AddMenuOption("Search Scope", GetAPIInputSearchScopeText())

    OptionBooleanAPIScriptCategory = -1
    OptionBooleanAPIScriptSearch = -1
    OptionBooleanAPIScript = -1
    OptionBooleanAPIFavourite = -1

    OptionBooleanAPIScriptCategory = AddMenuOption("Script Category", GetAPIScriptCategoryText(BooleanAPIScriptCategory))
    OptionBooleanAPIScriptSearch = AddInputOption("Search Scripts", FormatMCMSearch(BooleanAPIScriptSearch))
    OptionBooleanAPIScript = AddMenuOption("API Script", GetSelectedAPIScriptText())
    OptionBooleanAPIFavourite = AddTextOption("Favourite", GetAPIFavouriteToggleText(BooleanAPISelectedScriptObject))
    OptionBooleanAPIFunctionSearch = AddInputOption( \
        "Search Functions", \
        FormatMCMSearch(BooleanAPIFunctionSearch) \
    )

    OptionBooleanAPIFunction = AddMenuOption( \
        "API Function", \
        GetSelectedAPIFunctionText() \
    )

    if BooleanAPISelectedFunctionObject > 0 && APIManager != None

        AddTextOption( \
            "Declaration", \
            APIManager.GetFunctionDeclaration( \
                BooleanAPISelectedFunctionObject \
            ) \
        )

        AddTextOption( \
            "Parameters", \
            GetAPIFunctionParameterSummary() \
        )



    else

        AddTextOption( \
            "Function Details", \
            "Select an API function" \
        )

    endif


    ;--------------------------------------------------------------------------
    ; 2. INVOCATION CONFIGURATION
    ;--------------------------------------------------------------------------

    AddEmptyOption()
    AddHeaderOption(FormatMCMHeading("2. Configure Target"))

    if NewAPIAdapterTargetType == 0

    OptionAPIAdapterTargetType = AddMenuOption( \
        "Target Type", \
        "Global" \
    )

else

    OptionAPIAdapterTargetType = AddMenuOption( \
        "Target Type", \
        "Instance" \
    )

endif

if NewAPIAdapterTargetType == 1
    String inputTargetScript = ""
    if APIManager != None && BooleanAPISelectedScriptObject > 0
        inputTargetScript = APIManager.GetScriptName(BooleanAPISelectedScriptObject)
    endif

    if inputTargetScript != "Actor" && inputTargetScript != "ObjectReference"
        AddTextOption("Instance Target", "Unsupported", OPTION_FLAG_DISABLED)
    elseif NewAPIAdapterTargetReference != None
        AddMenuOptionST( \
            "APIAdapterTargetReference", \
            "Target Reference", \
            NewAPIAdapterTargetReference.GetDisplayName() \
        )
    else
        AddMenuOptionST( \
            "APIAdapterTargetReference", \
            "Target Reference", \
            "Select Target" \
        )
    endif
endif

    AddEmptyOption()
    AddHeaderOption(FormatMCMHeading("3. Configure Arguments"))
    DrawAPIAdapterArguments()

    SetCursorPosition(1)
    AddHeaderOption(FormatMCMHeading("4. Test Function"))

    if APIInputTestPending
        OptionAPIInputTest = AddTextOption("Test Input", "QUEUED", OPTION_FLAG_DISABLED)
    elseif APIInputTestRunning
        OptionAPIInputTest = AddTextOption("Test Input", "RUNNING", OPTION_FLAG_DISABLED)
    elseif BooleanAPISelectedFunctionObject > 0
        OptionAPIInputTest = AddTextOption("Test Input", "EXECUTE")
    else
        OptionAPIInputTest = AddTextOption("Test Input", "SELECT FUNCTION", OPTION_FLAG_DISABLED)
    endif

    if APIInputTestStatus == "SUCCESS"
        AddTextOption("Current Value", APIInputLastResult, OPTION_FLAG_DISABLED)
        AddTextOption("Test Status", "SUCCESS: " + APIInputLastResult, OPTION_FLAG_DISABLED)
    elseif APIInputTestStatus == "FAILED"
        AddTextOption("Current Value", "Unavailable", OPTION_FLAG_DISABLED)
        AddTextOption("Test Status", "FAILED", OPTION_FLAG_DISABLED)
    else
        AddTextOption("Current Value", APIInputLastResult, OPTION_FLAG_DISABLED)
        AddTextOption("Test Status", APIInputTestStatus, OPTION_FLAG_DISABLED)
    endif


    ;--------------------------------------------------------------------------
    ; 3. OUTPUT CONFIGURATION
    ;--------------------------------------------------------------------------

    AddEmptyOption()
    AddHeaderOption(FormatMCMHeading("5. Save Input"))

    OptionAPIAdapterName = AddInputOption("Adapter Name", NewAPIAdapterName)

    

    

    ; ARGUS API INPUT TRIGGER CONTROLS

    OptionAPIAdapterTriggerMode = -1
    OptionAPIAdapterTriggerKey = -1
    OptionAPIAdapterTriggerEdge = -1
    OptionAPIAdapterInterval = -1
    OptionAPIAdapterPriority = -1

    OptionAPIAdapterTriggerMode = AddMenuOption("Trigger Mode", GetAPITriggerModeText(NewAPIAdapterTriggerMode))

    if NewAPIAdapterTriggerMode == 1

        OptionAPIAdapterTriggerKey = AddKeyMapOption("Assigned Hotkey", NewAPIAdapterTriggerKey)
        OptionAPIAdapterTriggerEdge = AddMenuOption("Trigger On", GetAPITriggerEdgeText(NewAPIAdapterTriggerEdge))

    else

        OptionAPIAdapterInterval = AddInputOption("Update Interval (sec)", NewAPIAdapterInterval)
        OptionAPIAdapterPriority = AddMenuOption("Polling Priority", GetAPIPollingPriorityText(NewAPIAdapterPriority))

    endif



    ;--------------------------------------------------------------------------
    ; 4. SAVE AND CONTROL
    ;--------------------------------------------------------------------------

    AddEmptyOption()
    AddHeaderOption(FormatMCMHeading("6. Manage Inputs"))
    OptionAPIAdapterNew = AddTextOption("New Adapter", "CLEAR EDITOR")
    if EditingAPIAdapterID > 0
        OptionAPIAdapterSave = AddTextOption("Save Changes", "UPDATE")
    else
        OptionAPIAdapterSave = AddTextOption("Save New Adapter", "SAVE")
    endif

    if APIConfigurationManager != None
        Int savedCount = APIConfigurationManager.GetAdapterCount()
        if savedCount > 0
            Int selectedEntry = APIConfigurationManager.GetAdapterByID(SelectedSavedAPIAdapterID)
            if !selectedEntry
                selectedEntry = APIConfigurationManager.GetAdapterByIndex(0)
                SelectedSavedAPIAdapterID = JMap.getInt(selectedEntry, "id")
            endif
            OptionAPIAdapterSavedSelection = AddMenuOption( \
                "Saved Adapter", FormatMCMSelection(JMap.getStr(selectedEntry, "name")) \
            )

            AddTextOption("Saved Priority", GetAPIPollingPriorityText(APIConfigurationManager.GetAdapterPollingPriority(selectedEntry)), OPTION_FLAG_DISABLED)
            OptionAPIAdapterLoad = AddTextOption("Load Selected", FormatMCMSelection("EDIT"))
            OptionAPIAdapterDelete = AddTextOption("Delete Selected", FormatMCMError("DELETE"))

            if JMap.getInt(selectedEntry, "enabled") == 1
                OptionAPIAdapterEnabled = AddTextOption("Adapter Status", FormatMCMSuccess("ENABLED"))
            else
                OptionAPIAdapterEnabled = AddTextOption("Adapter Status", FormatMCMError("DISABLED"))
            endif

        endif

        AddEmptyOption()
        AddHeaderOption(FormatMCMHeading("Bulk Management"))

        OptionAPIAdapterEnableAll = AddTextOption("Enable All Inputs", FormatMCMSuccess("ENABLE ALL"))
        OptionAPIAdapterDisableAll = AddTextOption("Disable All Inputs", FormatMCMError("DISABLE ALL"))

    endif

    ;==========================================================================
    ;==========================================================================
EndFunction

Int OptionBooleanInputType = -1
Int OptionBooleanAPIInput = -1
Int OptionBooleanActionType = -1
Int NewBooleanActionType = 0
Int NewBooleanSavedActionID = -1
Int NewBooleanInputType = 0
Int NewBooleanAPIInputID = -1

Int OptionNumericInputType = -1
Int OptionNumericAPIInput = -1
Int OptionNumericActionType = -1
Int NewNumericActionType = 0
Int NewNumericSavedActionID = -1
Int NewNumericInputType = 0
Int NewNumericAPIInputID = -1

Function DrawBooleanRulesPage()

    Int ruleCount
    Int i
    Int ruleID
    Int visibleRuleCount
    Int matchedRuleCount
    Int displayLimit
    Int firstMatch
    Int lastMatch

    String ruleNamespace
    Bool requiredValue
    Int actionID
    Bool enabled
    String ruleMessage
    Int executionMode
    Float executionInterval
    Bool showRule

    SetCursorFillMode(TOP_TO_BOTTOM)
    SetCursorPosition(0)


    ;==========================================================================
    ; PSF / ADAPTER RULE EDITOR
    ;==========================================================================

    AddHeaderOption("PSF / Adapter Rule Editor")

    OptionBooleanInputType = AddMenuOption("Input Type", GetRuleInputTypeText(NewBooleanInputType))

    if NewBooleanInputType == 1
        OptionBooleanAPIInput = AddMenuOption("API Input", GetRuleAPIInputName(NewBooleanAPIInputID))
    else

    OptionBooleanState = AddMenuOption( \
        "State", \
        GetStateText(NewBooleanStateID) \
    )

    OptionBooleanNamespace = AddTextOption( \
        "Namespace", \
        NewBooleanNamespace \
    )
    endif

    OptionBooleanRequired = AddToggleOption( \
        "Inverted Value", \
        !NewBooleanRequired \
    )

    OptionBooleanActionType = AddMenuOption("Action Type", RuleActionTypeText(NewBooleanActionType))
    if NewBooleanActionType == 1
        OptionBooleanAction = AddMenuOption("API Action", GetActionText(NewBooleanSavedActionID))
    else
        OptionBooleanAction = AddMenuOption("Action", GetActionText(NewBooleanActionID))
    endif

    OptionBooleanExecutionMode = AddMenuOption( \
        "Execution Mode", \
        GetExecutionModeText(NewBooleanExecutionMode) \
    )

    OptionBooleanExecutionInterval = AddSliderOption( \
        "Execution Interval", \
        NewBooleanExecutionInterval, \
        "{1} sec" \
    )

    OptionNewBooleanDebugNotification = AddToggleOption("Debug Notification", NewBooleanDebugNotification)
    OptionNewBooleanHUDNotification = AddToggleOption("HUD Notification", NewBooleanHUDNotification)
    OptionNewBooleanRuleName = AddInputOption("Rule Name", NewBooleanRuleName)
    OptionBooleanAdapterMessage = AddInputOption( \
        "Notification Text", \
        NewBooleanAdapterMessage \
    )

    OptionCreateBooleanAdapterRule = AddTextOption( \
        "Create PSF Rule", \
        ">> CREATE <<" \
    )


    ;==========================================================================
    ; IMPORT RULE LIBRARY
    ;==========================================================================

    DrawStandaloneImport(False)

    ;==========================================================================
    ; REGISTERED BOOLEAN RULES
    ;==========================================================================

    SetCursorPosition(1)
    AddHeaderOption("Registered Boolean Rules")

    OptionBooleanRuleSearch = AddInputOption( \
        "Search Rules", \
        BooleanRuleSearch \
    )

    OptionBooleanListPrevious = -1
    OptionBooleanListNext = -1

    if MCMData == None

        AddTextOption("MCM Data", "Unavailable")

        return

    endif

    ruleCount = MCMData.GetBooleanInstructionCount()

    ; Keep the existing absolute rule indices and clear stale option IDs.
    i = 0
    while i < BooleanRequiredOptions.Length
        BooleanRequiredOptions[i] = -1
        BooleanEnabledOptions[i] = -1
        BooleanExecutionModeOptions[i] = -1
        BooleanExecutionIntervalOptions[i] = -1
        EnsureRuleNameOptionArrays()
        if BooleanDebugNotificationOptions.Length != 64
            BooleanDebugNotificationOptions = new Int[64]
        endif
        if BooleanHUDNotificationOptions.Length != 64
            BooleanHUDNotificationOptions = new Int[64]
        endif

        BooleanDebugNotificationOptions[i] = -1
        BooleanHUDNotificationOptions[i] = -1
        BooleanMessageOptions[i] = -1
        BooleanRuleNameOptions[i] = -1
        BooleanDeleteOptions[i] = -1
        i += 1
    endwhile

    displayLimit = ruleCount
    if displayLimit > BooleanRequiredOptions.Length
        displayLimit = BooleanRequiredOptions.Length
        AddTextOption("Display limit", "First 64 rules only")
    endif

    matchedRuleCount = displayLimit
    if BooleanRuleSearch != ""
        matchedRuleCount = 0
        i = 0
        while i < displayLimit
            if MatchesBooleanRuleSearch(MCMData.GetBooleanInstructionNamespace(i), MCMData.GetBooleanInstructionActionID(i), MCMData.GetBooleanInstructionMessage(i), MCMData.GetBooleanInstructionRuleName(i))
                matchedRuleCount += 1
            endif
            i += 1
        endwhile
    endif

    BooleanListPageCount = matchedRuleCount
    if BooleanListPageCount < 1
        BooleanListPageCount = 1
    endif
    if BooleanListPage < 0
        BooleanListPage = 0
    elseif BooleanListPage >= BooleanListPageCount
        BooleanListPage = BooleanListPageCount - 1
    endif
    firstMatch = BooleanListPage
    lastMatch = firstMatch + 1

    AddTextOption("Rule Page", (BooleanListPage + 1) as String + " / " + BooleanListPageCount as String)
    if BooleanListPage > 0
        OptionBooleanListPrevious = AddTextOption("Previous Page", "<<")
    else
        AddTextOption("Previous Page", "<<", OPTION_FLAG_DISABLED)
    endif
    if BooleanListPage + 1 < BooleanListPageCount
        OptionBooleanListNext = AddTextOption("Next Page", ">>")
    else
        AddTextOption("Next Page", ">>", OPTION_FLAG_DISABLED)
    endif

    AddTextOption( \
        "Registered Boolean Rules", \
        ruleCount as String \
    )

    if ruleCount == 0

        AddTextOption( \
            "Rules", \
            "No boolean rules registered" \
        )

    else

        i = 0
        visibleRuleCount = 0

        while i < displayLimit && visibleRuleCount < lastMatch

            ruleID = MCMData.GetBooleanInstructionRuleID(i)

            ruleNamespace = \
                MCMData.GetBooleanInstructionNamespace(i)

            requiredValue = \
                MCMData.GetBooleanInstructionRequiredValue(i)

            actionID = \
                MCMData.GetBooleanInstructionActionID(i)

            enabled = \
                MCMData.IsBooleanInstructionEnabled(i)

            ruleMessage = \
                MCMData.GetBooleanInstructionMessage(i)

            executionMode = \
                MCMData.GetBooleanInstructionExecutionMode(i)

            executionInterval = \
                MCMData.GetBooleanInstructionExecutionInterval(i)

            showRule = MatchesBooleanRuleSearch( \
                ruleNamespace, \
                actionID, \
                ruleMessage, \
                MCMData.GetBooleanInstructionRuleName(i) \
            )

            if showRule

                visibleRuleCount += 1

            endif
            if showRule && visibleRuleCount > firstMatch

                AddHeaderOption(GetPackageRuleDisplayName(MCMData.GetBooleanInstructionRuleName(i), ruleID, ruleNamespace))

                BooleanRuleNameOptions[i] = AddInputOption("Rule Name", MCMData.GetBooleanInstructionRuleName(i))

                AddTextOption( \
                    "Rule ID", \
                    ruleID as String \
                )

                BooleanRequiredOptions[i] = AddToggleOption( \
                    "Inverted Value", \
                    !requiredValue \
                )

                BooleanEnabledOptions[i] = AddToggleOption( \
                    "Enabled", \
                    enabled \
                )

                BooleanExecutionModeOptions[i] = AddMenuOption( \
                    "Execution Mode", \
                    GetExecutionModeText(executionMode) \
                )

                BooleanExecutionIntervalOptions[i] = AddSliderOption( \
                    "Execution Interval", \
                    executionInterval, \
                    "{1} sec" \
                )

                AddTextOption( \
                    "Action", \
                    GetActionText(actionID) \
                )

                AddTextOption( \
                    "Action ID", \
                    actionID as String \
                )

                AddTextOption( \
                    "Condition", \
                    GetBooleanConditionText( \
                        ruleNamespace, \
                        requiredValue \
                    ) \
                )
                
                BooleanDeleteOptions[i] = AddTextOption( \
                    "Delete Rule", \
                    ">> DELETE <<" \
                )

        BooleanDebugNotificationOptions[i] = AddToggleOption("Debug Notification", MCMData.GetBooleanInstructionDebugNotification(i))

        BooleanHUDNotificationOptions[i] = AddToggleOption("HUD Notification", MCMData.GetBooleanInstructionHUDNotification(i))

                BooleanMessageOptions[i] = AddInputOption( \
                    "Notification Text", \
                    ruleMessage \
                )


                Debug.Trace("[PSF][MCM] Delete option created.")
                Debug.Trace("[PSF][MCM] Rule index = " + i)
                Debug.Trace("[PSF][MCM] Rule ID = " + ruleID)
                Debug.Trace("[PSF][MCM] Delete Option ID = " + BooleanDeleteOptions[i])

            endif
            i += 1
        endwhile

        if BooleanRuleSearch != ""

            AddTextOption( \
                "Search Results", \
                matchedRuleCount as String \
            )

        endif

    endif


    ;==========================================================================
    ; RULE ENGINE
    ;==========================================================================

    AddHeaderOption("Rule Engine")

    if RuleManager != None

        AddTextOption( \
            "Rule Manager", \
            "READY" \
        )

    else

        AddTextOption( \
            "Rule Manager", \
            "MISSING" \
        )

    endif

EndFunction


;==============================================================================
; IMPORT SELECTED RULE
;==============================================================================

Function ImportSelectedRuleFromLibrary()

    if RuleImporter == None

        Debug.Trace( \
            "[PSF] MCM: Cannot import rule. RuleImporter missing." \
        )

        Debug.Notification( \
            "PSF: Rule importer unavailable" \
        )

        return

    endif

    Int ruleCount = RuleImporter.GetAvailableRuleCount()

    if ruleCount <= 0

        Debug.Trace( \
            "[PSF] MCM: Cannot import rule. No rules available." \
        )

        Debug.Notification( \
            "PSF: No saved rules available" \
        )

        return

    endif

    if SelectedImportRuleIndex < 0 || \
       SelectedImportRuleIndex >= ruleCount

        Debug.Trace( \
            "[PSF] MCM: Invalid selected import rule index = " + \
            SelectedImportRuleIndex \
        )

        Debug.Notification( \
            "PSF: Invalid rule selection" \
        )

        return

    endif

    String selectedName = \
        RuleImporter.GetAvailableRuleName( \
            SelectedImportRuleIndex \
        )

    Debug.Trace("[PSF] ========================================")
    Debug.Trace("[PSF] MCM IMPORT SELECTED RULE")
    Debug.Trace( \
        "[PSF] Index = " + SelectedImportRuleIndex \
    )
    Debug.Trace( \
        "[PSF] Name = " + selectedName \
    )

    Int importedRuleID = \
        RuleImporter.ImportRule( \
            SelectedImportRuleIndex \
        )

    if importedRuleID < 0

        Debug.Trace("[PSF] MCM IMPORT FAILED.")

        Debug.Trace( \
            "[PSF] Name = " + selectedName \
        )

        Debug.Trace("[PSF] ========================================")

        Debug.Notification( \
            "PSF: Import failed" \
        )

        return

    endif

    Debug.Trace("[PSF] MCM IMPORT SUCCESSFUL.")

    Debug.Trace( \
        "[PSF] Name = " + selectedName \
    )

    Debug.Trace( \
        "[PSF] Runtime Rule ID = " + importedRuleID \
    )

    Debug.Trace("[PSF] ========================================")

    Debug.Notification( \
        "PSF: Imported " + \
        selectedName + \
        " (Rule " + \
        importedRuleID + \
        ")" \
    )

    ForcePageReset()

EndFunction


;==============================================================================
; NUMERIC RULES PAGE
;==============================================================================

Function DrawNumericRulesPage()

    Int numericCount
    Int displayLimit
    Int firstRule
    Int lastRule
    Int i
    Int numericRuleID
    String numericNamespace
    Int numericOperator
    Float numericThreshold
    Int numericActionID
    Bool numericEnabled
    String numericMessage
    Int numericExecutionMode
    Float numericExecutionInterval

    SetCursorFillMode(TOP_TO_BOTTOM)
    SetCursorPosition(0)

    AddHeaderOption("Create Numeric Rule")

    OptionNumericInputType = AddMenuOption("Input Type", GetRuleInputTypeText(NewNumericInputType))

    if NewNumericInputType == 1
        OptionNumericAPIInput = AddMenuOption("API Input", GetRuleAPIInputName(NewNumericAPIInputID))
    else

    OptionNumericState = AddMenuOption( \
        "State", \
        GetStateText(NewNumericStateID) \
    )

    OptionNumericNamespace = AddTextOption( \
        "Namespace", \
        NewNumericNamespace \
    )
    endif

    OptionNumericOperator = AddMenuOption( \
        "Operator", \
        GetOperatorText(NewNumericOperator) \
    )

    if NewNumericOperator >= 6
        OptionNumericThreshold = AddSliderOption( \
            "Threshold", \
            NewNumericThreshold, \
            "{1}", \
            OPTION_FLAG_DISABLED \
        )
    else
        OptionNumericThreshold = AddSliderOption( \
            "Threshold", \
            NewNumericThreshold, \
            "{1}" \
        )
    endif

    OptionNumericActionType = AddMenuOption("Action Type", RuleActionTypeText(NewNumericActionType))
    if NewNumericActionType == 1
        OptionNumericAction = AddMenuOption("API Action", GetActionText(NewNumericSavedActionID))
    else
        OptionNumericAction = AddMenuOption("Action", GetActionText(NewNumericActionID))
    endif

    if NewNumericOperator >= 6
        OptionNumericExecutionMode = AddMenuOption( \
            "Execution Mode", \
            GetExecutionModeText(NewNumericExecutionMode), \
            OPTION_FLAG_DISABLED \
        )
    else
        OptionNumericExecutionMode = AddMenuOption( \
            "Execution Mode", \
            GetExecutionModeText(NewNumericExecutionMode) \
        )
    endif

    if NewNumericOperator >= 6
        OptionNumericExecutionInterval = AddSliderOption( \
            "Execution Interval", \
            NewNumericExecutionInterval, \
            "{1} sec", \
            OPTION_FLAG_DISABLED \
        )
    else
        OptionNumericExecutionInterval = AddSliderOption( \
            "Execution Interval", \
            NewNumericExecutionInterval, \
            "{1} sec" \
        )
    endif

    OptionNewNumericDebugNotification = AddToggleOption("Debug Notification", NewNumericDebugNotification)
    OptionNewNumericHUDNotification = AddToggleOption("HUD Notification", NewNumericHUDNotification)
    OptionNewNumericRuleName = AddInputOption("Rule Name", NewNumericRuleName)
    OptionNumericMessage = AddInputOption( \
        "Notification Text", \
        NewNumericMessage \
    )

    OptionCreateNumericRule = AddTextOption( \
        "Create Numeric Rule", \
        ">> CREATE <<" \
    )

    DrawStandaloneImport(True)

    SetCursorPosition(1)
    AddHeaderOption("Registered Numeric Rules")

    if MCMData == None

        AddTextOption("MCM Data", "Unavailable")

        return

    endif

    numericCount = MCMData.GetNumericInstructionCount()

    OptionNumericListPrevious = -1
    OptionNumericListNext = -1

    i = 0
    While i < NumericDeleteOptions.Length
        NumericOperatorOptions[i] = -1
        NumericThresholdOptions[i] = -1
        NumericEnabledOptions[i] = -1
        NumericExecutionModeOptions[i] = -1
        NumericExecutionIntervalOptions[i] = -1
        EnsureRuleNameOptionArrays()
        if NumericDebugNotificationOptions.Length != 64
            NumericDebugNotificationOptions = new Int[64]
        endif
        if NumericHUDNotificationOptions.Length != 64
            NumericHUDNotificationOptions = new Int[64]
        endif

        NumericDebugNotificationOptions[i] = -1
        NumericHUDNotificationOptions[i] = -1
        NumericMessageOptions[i] = -1
        NumericRuleNameOptions[i] = -1
        NumericDeleteOptions[i] = -1
        i += 1
    EndWhile

    displayLimit = numericCount

    if displayLimit > NumericDeleteOptions.Length
        displayLimit = NumericDeleteOptions.Length
        AddTextOption("Display limit", "Option array limit reached")
    endif

    NumericListPageCount = displayLimit

    if NumericListPageCount < 1
        NumericListPageCount = 1
    endif

    if NumericListPage < 0
        NumericListPage = 0
    elseif NumericListPage >= NumericListPageCount
        NumericListPage = NumericListPageCount - 1
    endif

    firstRule = NumericListPage
    lastRule = firstRule + 1

    if lastRule > displayLimit
        lastRule = displayLimit
    endif

    AddTextOption("Rule Page", (NumericListPage + 1) as String + " / " + NumericListPageCount as String)

    if NumericListPage > 0
        OptionNumericListPrevious = AddTextOption("Previous Page", "<<")
    else
        AddTextOption("Previous Page", "<<", OPTION_FLAG_DISABLED)
    endif

    if NumericListPage + 1 < NumericListPageCount
        OptionNumericListNext = AddTextOption("Next Page", ">>")
    else
        AddTextOption("Next Page", ">>", OPTION_FLAG_DISABLED)
    endif

    AddTextOption( \
        "Registered Numeric Rules", \
        numericCount as String \
    )

    if numericCount == 0

        AddTextOption( \
            "Rules", \
            "No numeric instructions registered" \
        )

        return

    endif

    i = firstRule
    While i < lastRule

        numericRuleID = \
            MCMData.GetNumericInstructionRuleID(i)

        numericNamespace = \
            MCMData.GetNumericInstructionNamespace(i)

        numericOperator = \
            MCMData.GetNumericInstructionOperator(i)

        numericThreshold = \
            MCMData.GetNumericInstructionThreshold(i)

        numericActionID = \
            MCMData.GetNumericInstructionActionID(i)

        numericEnabled = \
            MCMData.IsNumericInstructionEnabled(i)

        numericMessage = \
            MCMData.GetNumericInstructionMessage(i)

        numericExecutionMode = \
            MCMData.GetNumericInstructionExecutionMode(i)

        numericExecutionInterval = \
            MCMData.GetNumericInstructionExecutionInterval(i)

        AddHeaderOption(GetPackageRuleDisplayName(MCMData.GetNumericInstructionRuleName(i), numericRuleID, numericNamespace))

        NumericRuleNameOptions[i] = AddInputOption("Rule Name", MCMData.GetNumericInstructionRuleName(i))

        AddTextOption( \
            "Rule ID", \
            numericRuleID as String \
        )

        AddTextOption( \
            "Action", \
            GetActionText(numericActionID) \
        )

        NumericOperatorOptions[i] = AddMenuOption( \
            "Operator", \
            GetOperatorText(numericOperator) \
        )

        if numericOperator >= 6
            NumericThresholdOptions[i] = AddSliderOption( \
                "Threshold", \
                numericThreshold, \
                "{1}", \
                OPTION_FLAG_DISABLED \
            )
        else
            NumericThresholdOptions[i] = AddSliderOption( \
                "Threshold", \
                numericThreshold, \
                "{1}" \
            )
        endif

        NumericEnabledOptions[i] = AddToggleOption( \
            "Enabled", \
            numericEnabled \
        )

        if numericOperator >= 6
            NumericExecutionModeOptions[i] = AddMenuOption( \
                "Execution Mode", \
                GetExecutionModeText(numericExecutionMode), \
                OPTION_FLAG_DISABLED \
            )
        else
            NumericExecutionModeOptions[i] = AddMenuOption( \
                "Execution Mode", \
                GetExecutionModeText(numericExecutionMode) \
            )
        endif

        if numericOperator >= 6
            NumericExecutionIntervalOptions[i] = AddSliderOption( \
                "Execution Interval", \
                numericExecutionInterval, \
                "{1} sec", \
                OPTION_FLAG_DISABLED \
            )
        else
            NumericExecutionIntervalOptions[i] = AddSliderOption( \
                "Execution Interval", \
                numericExecutionInterval, \
                "{1} sec" \
            )
        endif

        AddTextOption( \
            "Current Value", \
            GetCurrentNumericValue(numericNamespace) \
        )

        AddTextOption( \
            "Condition", \
            GetNumericConditionText( \
                numericNamespace, \
                numericOperator, \
                numericThreshold \
            ) \
        )
        NumericDebugNotificationOptions[i] = AddToggleOption("Debug Notification", MCMData.GetNumericInstructionDebugNotification(i))

        NumericHUDNotificationOptions[i] = AddToggleOption("HUD Notification", MCMData.GetNumericInstructionHUDNotification(i))

NumericMessageOptions[i] = AddInputOption( \
    "Notification Text", \
    numericMessage \
)

NumericDeleteOptions[i] = AddTextOption( \
    "Delete Rule", \
    ">> DELETE <<" \
)

Debug.Trace("[PSF][MCM] Numeric delete option created.")
Debug.Trace("[PSF][MCM] Numeric rule index = " + i)
Debug.Trace("[PSF][MCM] Numeric rule ID = " + numericRuleID)
Debug.Trace("[PSF][MCM] Numeric Delete Option ID = " + NumericDeleteOptions[i])

i += 1

    EndWhile

EndFunction


;==============================================================================
; CURRENT NUMERIC VALUE
;==============================================================================
String Function GetCurrentNumericValue(String asNamespace)

    if asNamespace == ""

        return "Unavailable"

    endif


    ;--------------------------------------------------------------------------
    ; STATE STORE VALUE
    ;--------------------------------------------------------------------------

    if StateStore != None

        Float numericValue = StateStore.GetNumericState(asNamespace)

        return numericValue as String

    endif


    ;--------------------------------------------------------------------------
    ; EXTERNAL ADAPTER VALUE
    ;--------------------------------------------------------------------------

    if ServiceHub != None

        PSFAdapterManager AdapterManager = ServiceHub.GetAdapterManager()

        if AdapterManager != None

            Float adapterValue = AdapterManager.GetNumericValue(asNamespace)

            return adapterValue as String

        endif

    endif


    return "Unavailable"

EndFunction
;==============================================================================
; NUMERIC CONDITION TEXT
;==============================================================================

String Function GetNumericConditionText( \
    String asNamespace, \
    Int aiOperator, \
    Float afThreshold \
)

    if aiOperator >= 6 && aiOperator <= 8
        return asNamespace + " " + GetOperatorText(aiOperator)
    endif

    return asNamespace + \
        " " + \
        GetOperatorText(aiOperator) + \
        " " + \
        (afThreshold as String)

EndFunction


;==============================================================================
; ACTION TEXT
;==============================================================================

String Function GetActionText(Int aiActionID)
    if aiActionID >= 10000
        if EnsureAPIActionConfigurationReady()
            Int savedEntry = APIActionConfigurationManager.GetActionByID(aiActionID)
            if savedEntry > 0
                return JMap.getStr(savedEntry, "name")
            endif
        endif
        return "Missing API Action"
    endif

    Int actionIndex

    if ActionManager == None

        return "Unavailable"

    endif

    actionIndex = GetActionIndexByID(aiActionID)

    if actionIndex < 0

        return "Action " + aiActionID

    endif

    String actionName = \
        ActionManager.GetActionDisplayNameByIndex(actionIndex)

    if actionName != ""

        return actionName

    endif

    return "Action " + aiActionID

EndFunction

;==============================================================================
; FIRST ACTION
;==============================================================================
Int Function GetFirstActionID()

    Debug.Trace("[PSF][MCM] GetFirstActionID() entered.")

    PSFActionManager manager
    Int actionCount

    manager = ActionManager

    if manager == None

        Debug.Trace("[PSF][MCM] GetFirstActionID(): ActionManager reference is NONE.")

        if ServiceHub == None

            Debug.Trace("[PSF][MCM] GetFirstActionID(): ServiceHub is also NONE.")

        else

            Debug.Trace("[PSF][MCM] GetFirstActionID(): ServiceHub exists.")

            manager = ServiceHub.GetActionManager()

            if manager == None

                Debug.Trace("[PSF][MCM] GetFirstActionID(): ServiceHub.GetActionManager() returned NONE.")

            else

                Debug.Trace("[PSF][MCM] GetFirstActionID(): ServiceHub.GetActionManager() returned a valid manager.")

            endif

        endif

    endif

    if manager == None

        Debug.Trace("[PSF][MCM] GetFirstActionID(): No ActionManager available.")

        return -1

    endif

    actionCount = manager.GetActionCount()

    Debug.Trace( \
        "[PSF][MCM] GetFirstActionID(): Action Count = " \
        + actionCount \
    )

    if actionCount <= 0

        return -1

    endif

    return manager.GetActionIDByIndex(0)

EndFunction
;==============================================================================
; STATE TEXT
;==============================================================================

String Function GetStateText(Int aiStateID)

    Int stateCount
    Int i

    if Registry == None

        return "No States Available"

    endif

    if aiStateID < 0

        return "Select State"

    endif

    stateCount = Registry.GetStateCount()

    i = 0

    While i < stateCount

        if Registry.GetStateIDByIndex(i) == aiStateID

            if IsUnsupportedMovementRuleState(Registry.GetNamespaceByIndex(i))
                return "Unsupported - select another state"
            endif

            return Registry.GetDisplayNameByIndex(i)

        endif

        i += 1

    EndWhile

    return "State " + aiStateID

EndFunction


;==============================================================================
; STATE MENU OPTIONS
;==============================================================================

String[] Function GetStateMenuOptions()

    Int stateCount
    String[] stateOptions
    Int i
    String provider
    String displayName

    if Registry == None

        String[] noStates = new String[1]

        noStates[0] = "No states available"

        return noStates

    endif

    stateCount = Registry.GetStateCount()
    Debug.Trace("[PSF RULE MENU] Registry count = " + stateCount)

    if stateCount <= 0

        String[] emptyStates = new String[1]

        emptyStates[0] = "No states available"

        return emptyStates

    endif

    stateOptions = new String[64]

    i = 0

    While i < stateCount

        provider = Registry.GetProviderByIndex(i)

        displayName = \
            Registry.GetDisplayNameByIndex(i)

        Debug.Trace("[PSF RULE MENU] Index=" + i + " Name=" + displayName)

        if provider != ""

            stateOptions[i] = \
                provider + \
                " -> " + \
                displayName

        else

            stateOptions[i] = displayName

        endif

        i += 1

        if i >= 64

            return stateOptions

        endif

    EndWhile

    return stateOptions

EndFunction


;==============================================================================
; FIRST STATE
;==============================================================================

Int Function GetFirstStateID()

    Int stateCount

    if Registry == None

        return -1

    endif

    stateCount = Registry.GetStateCount()

    if stateCount <= 0

        return -1

    endif

    return Registry.GetStateIDByIndex(0)

EndFunction


;==============================================================================
; STATE INDEX BY ID
;==============================================================================

Int Function GetStateIndexByID(Int aiStateID)

    Int stateCount
    Int i

    if Registry == None

        return 0

    endif

    stateCount = Registry.GetStateCount()

    i = 0

    While i < stateCount

        if Registry.GetStateIDByIndex(i) == aiStateID

            return i

        endif

        i += 1

    EndWhile

    return 0

EndFunction


;==============================================================================
; STATE ID BY MENU INDEX
;==============================================================================

Int Function GetStateIDFromMenuIndex(Int aiIndex)

    Int stateCount

    if Registry == None

        return -1

    endif

    stateCount = Registry.GetStateCount()

    if aiIndex < 0

        return -1

    endif

    if aiIndex >= stateCount

        return -1

    endif

    return Registry.GetStateIDByIndex(aiIndex)

EndFunction


;==============================================================================
; NAMESPACE BY STATE ID
;==============================================================================

String Function GetNamespaceByStateID(Int aiStateID)

    Int stateCount
    Int i

    if Registry == None

        return ""

    endif

    stateCount = Registry.GetStateCount()

    i = 0

    While i < stateCount

        if Registry.GetStateIDByIndex(i) == aiStateID

            return Registry.GetNamespaceByIndex(i)

        endif

        i += 1

    EndWhile

    return ""

EndFunction


;==============================================================================
; ACTION MENU OPTIONS
;==============================================================================

Bool Function IsLegacyActionVisible(Int aiActionID)

    String actionName = GetActionText(aiActionID)

    if actionName == "Play Sound"
        return False
    elseif actionName == "Apply Spell"
        return False
    elseif actionName == "Remove Spell"
        return False
    elseif actionName == "Set Actor Value"
        return False
    elseif actionName == "Modify Actor Value"
        return False
    endif

    return True

EndFunction

Int Function GetVisibleLegacyActionCount()

    if ActionManager == None
        return 0
    endif

    Int total = ActionManager.GetActionCount()
    Int count = 0
    Int i = 0

    while i < total && count < 64
        if IsLegacyActionVisible(ActionManager.GetActionIDByIndex(i))
            count += 1
        endif
        i += 1
    endwhile

    return count

EndFunction

String[] Function GetActionMenuOptions()

    Int count = GetVisibleLegacyActionCount()

    if count <= 0
        String[] emptyActions = new String[1]
        emptyActions[0] = "No actions available"
        return emptyActions
    endif

    String[] actionOptions = Utility.CreateStringArray(count)
    Int i = 0

    while i < count
        actionOptions[i] = GetActionText(GetActionIDFromMenuIndex(i))
        i += 1
    endwhile

    return actionOptions

EndFunction


;==============================================================================
; ACTION MENU INDEX
;==============================================================================

Int Function GetActionIndexByID(Int aiActionID)

    Int actionCount
    Int i

    if ActionManager == None

        return -1

    endif

    actionCount = ActionManager.GetActionCount()

    i = 0

    While i < actionCount

        if ActionManager.GetActionIDByIndex(i) == aiActionID

            return i

        endif

        i += 1

    EndWhile

    return -1

EndFunction


;==============================================================================
; ACTION ID BY MENU INDEX
;==============================================================================

Int Function GetSafeActionMenuIndex(Int aiActionID)

    Int count = GetVisibleLegacyActionCount()
    Int i = 0

    while i < count
        if GetActionIDFromMenuIndex(i) == aiActionID
            return i
        endif
        i += 1
    endwhile

    return 0

EndFunction

Int Function GetActionIDFromMenuIndex(Int aiIndex)

    if ActionManager == None || aiIndex < 0
        return -1
    endif

    Int total = ActionManager.GetActionCount()
    Int visibleIndex = 0
    Int i = 0
    Int actionID

    while i < total && visibleIndex < 64

        actionID = ActionManager.GetActionIDByIndex(i)

        if IsLegacyActionVisible(actionID)

            if visibleIndex == aiIndex
                return actionID
            endif

            visibleIndex += 1

        endif

        i += 1

    endwhile

    return -1

EndFunction


;==============================================================================
; OPERATOR TEXT
;==============================================================================

String Function GetOperatorText(Int aiOperator)

    if aiOperator == 0

        return ">"

    elseif aiOperator == 1

        return ">="

    elseif aiOperator == 2

        return "<"

    elseif aiOperator == 3

        return "<="

    elseif aiOperator == 4

        return "=="

    elseif aiOperator == 5

        return "!="

    elseif aiOperator == 6
        return "Value increased"
    elseif aiOperator == 7
        return "Value decreased"
    elseif aiOperator == 8
        return "Value changed"
    endif

    return "?"

EndFunction


;==============================================================================
; ACTIONS PAGE
;==============================================================================

Function DrawActionsPage()

    Int actionCount
    Int i
    PSFActionBase selectedAction

    SetCursorFillMode(TOP_TO_BOTTOM)

    AddHeaderOption("Registered Actions")

    if ActionManager == None

        AddTextOption( \
            "Action Manager", \
            "Unavailable" \
        )

        return

    endif

    actionCount = ActionManager.GetActionCount()

    AddTextOption( \
        "Total Actions", \
        actionCount as String \
    )

    if actionCount == 0

        AddTextOption( \
            "Actions", \
            "No actions registered" \
        )

        return

    endif

    i = 0

    While i < actionCount

        selectedAction = \
            ActionManager.GetActionByIndex(i)

        if selectedAction != None

            AddHeaderOption( \
                selectedAction.GetDisplayName() \
            )

            AddTextOption( \
                "Internal Name", \
                selectedAction.GetInternalName() \
            )

            AddTextOption( \
                "Provider", \
                selectedAction.GetProvider() \
            )

            AddTextOption( \
                "Action ID", \
                ActionManager.GetActionIDByIndex(i) as String \
            )

        endif

        i += 1

    EndWhile

EndFunction


;==============================================================================
; ASSIGNMENTS PAGE
;==============================================================================

Function DrawAssignmentsPage()

    Int assignmentCount
    Int i
    Int assignmentStateID
    Int assignmentActionID

    SetCursorFillMode(TOP_TO_BOTTOM)

    AddHeaderOption("Action Assignments")

    if AssignmentManager == None

        AddTextOption( \
            "Assignment Manager", \
            "Unavailable" \
        )

        return

    endif

    assignmentCount = \
        AssignmentManager.GetAssignmentCount()

    AddTextOption( \
        "Total Assignments", \
        assignmentCount as String \
    )

    if assignmentCount == 0

        AddTextOption( \
            "Assignments", \
            "No assignments registered" \
        )

        return

    endif

    i = 0

    While i < assignmentCount

        assignmentStateID = \
            AssignmentManager.GetStateIDByIndex(i)

        assignmentActionID = \
            AssignmentManager.GetActionIDByIndex(i)

        AddHeaderOption( \
            "Assignment " + \
            ((i + 1) as String) \
        )

        AddTextOption( \
            "State ID", \
            assignmentStateID as String \
        )

        AddTextOption( \
            "Action ID", \
            assignmentActionID as String \
        )

        i += 1

    EndWhile

EndFunction


;==============================================================================
; DIAGNOSTICS PAGE
;==============================================================================

Function DrawDiagnosticsPage()

    LoadFrameworkSettings()

    SetCursorFillMode(TOP_TO_BOTTOM)

    AddHeaderOption("PSF Diagnostics")

    AddTextOption( \
        "Registry", \
        GetReadyText(Registry != None) \
    )

    AddTextOption( \
        "Provider Manager", \
        GetReadyText(ProviderManager != None) \
    )

    AddTextOption( \
        "Action Manager", \
        GetReadyText(ActionManager != None) \
    )

    AddTextOption( \
        "Rule Manager", \
        GetReadyText(RuleManager != None) \
    )

    AddTextOption( \
        "Rule Editor", \
        GetReadyText(RuleEditor != None) \
    )

    AddTextOption( \
        "State Store", \
        GetReadyText(StateStore != None) \
    )

    AddTextOption( \
        "MCM Data", \
        GetReadyText(MCMData != None) \
    )

    AddTextOption( \
        "Event Bus", \
        GetReadyText(EventBus != None) \
    )

    AddTextOption( \
        "API Manager", \
        GetReadyText(APIManager != None) \
    )

    AddHeaderOption("Framework Settings")

    AddTextOption( \
        "Framework Enabled", \
        FrameworkEnabled as String \
    )

    AddTextOption( \
        "Debug Logging", \
        DebugLogging as String \
    )

    AddTextOption( \
        "Notifications", \
        ShowStateNotifications as String \
    )

    if MCMData != None

        AddHeaderOption("Instruction Storage")

        AddTextOption( \
            "Boolean Instructions", \
            MCMData.GetBooleanInstructionCount() as String \
        )

        AddTextOption( \
            "Numeric Instructions", \
            MCMData.GetNumericInstructionCount() as String \
        )

    endif

    if APIManager != None

        AddHeaderOption("API Catalogue")

        AddTextOption( \
            "API Ready", \
            APIManager.IsReady() as String \
        )

        AddTextOption( \
            "Scripts", \
            APIManager.GetScriptCount() as String \
        )

        AddTextOption( \
            "Functions", \
            APIManager.GetCatalogueFunctionCount() as String \
        )

        if BooleanAPISelectedFunctionObject > 0

            AddTextOption( \
                "Selected API Function", \
                GetSelectedAPIFunctionText() \
            )

        endif

    endif

    AddHeaderOption("Rule Importer")
    if MCMData != None && MCMData.RCGetStandalonePackageManager() != None
        AddTextOption("JSON Importer", "READY")
    else
        AddTextOption("JSON Importer", "Open Package Manager once")
    endif

EndFunction
Int Function GetBooleanDeleteOptionIndex(Int Option)

    if CurrentPage != "Boolean Rules"
        return -1
    endif

    Int i = 0

    Debug.Trace("[PSF][MCM] Searching BooleanDeleteOptions.")
    Debug.Trace("[PSF][MCM] Requested Option = " + Option)
    Debug.Trace("[PSF][MCM] Array Length = " + BooleanDeleteOptions.Length)

    while i < BooleanDeleteOptions.Length

        Debug.Trace("[PSF][MCM] DeleteOptions[" + i + "] = " + BooleanDeleteOptions[i])

        if BooleanDeleteOptions[i] == Option

            Debug.Trace("[PSF][MCM] MATCH at index = " + i)

            return i

        endif

        i += 1

    endwhile

    Debug.Trace("[PSF][MCM] NO MATCH FOUND.")

    return -1

EndFunction
Function DeleteRegisteredBooleanRule(Int ruleIndex)

    if MCMData == None

        Debug.Notification("[PSF] MCM Data unavailable.")

        return

    endif


    Int ruleCount = MCMData.GetBooleanInstructionCount()


    if ruleIndex < 0 || ruleIndex >= ruleCount

        Debug.Notification("[PSF] Invalid Boolean rule index.")

        return

    endif


    Int ruleID = MCMData.GetBooleanInstructionRuleID(ruleIndex)
    String ruleNamespace = MCMData.GetBooleanInstructionNamespace(ruleIndex)


    Debug.Trace("[PSF][MCM] Deleting Boolean Rule")
    Debug.Trace("[PSF][MCM] Rule ID = " + ruleID)
    Debug.Trace("[PSF][MCM] Namespace = " + ruleNamespace)


    Int removeIndex = MCMData.FindBooleanRuleIndexByID(ruleID)


    if removeIndex < 0

        Debug.Notification("[PSF] Could not locate Rule " + ruleID)

        return

    endif


    Debug.Trace("[PSF][MCM] Storage index = " + removeIndex)


    Bool removed = MCMData.RemoveBooleanInstruction(removeIndex)


    if !removed

        Debug.Notification("[PSF] Failed to delete Rule " + ruleID)

        return

    endif


    if RuleManager != None
        if !RuleManager.CompactBooleanRuleRuntimeState(removeIndex, ruleCount)
            Debug.Trace("[PSF][MCM] WARNING: Boolean runtime compaction failed.")
        endif
    endif

    Debug.Trace("[PSF][MCM] Boolean Rule removed successfully.")
    Debug.Trace("[PSF][MCM] Removed Rule ID = " + ruleID)


    Debug.Notification("[PSF] Deleted Rule " + ruleID)


    ForcePageReset()

EndFunction
;==============================================================================
; DELETE REGISTERED NUMERIC RULE
;==============================================================================

Function DeleteRegisteredNumericRule(Int ruleIndex)

    if MCMData == None

        Debug.Notification("[PSF] MCM Data unavailable.")

        return

    endif

    Int ruleCount = MCMData.GetNumericInstructionCount()

    if ruleIndex < 0 || ruleIndex >= ruleCount

        Debug.Notification("[PSF] Invalid Numeric rule index.")

        return

    endif

    Int ruleID = \
        MCMData.GetNumericInstructionRuleID(ruleIndex)

    String ruleNamespace = \
        MCMData.GetNumericInstructionNamespace(ruleIndex)

    Debug.Trace("[PSF][MCM] Deleting Numeric Rule")
    Debug.Trace("[PSF][MCM] Rule ID = " + ruleID)
    Debug.Trace("[PSF][MCM] Namespace = " + ruleNamespace)

    Int removeIndex = \
        MCMData.FindNumericRuleIndexByID(ruleID)

    if removeIndex < 0

        Debug.Notification( \
            "[PSF] Could not locate Numeric Rule " + ruleID \
        )

        return

    endif

    Debug.Trace( \
        "[PSF][MCM] Numeric storage index = " + removeIndex \
    )

    Bool removed = \
        MCMData.RemoveNumericInstruction(removeIndex)

    if !removed

        Debug.Notification( \
            "[PSF] Failed to delete Numeric Rule " + ruleID \
        )

        return

    endif

    if RuleManager != None
        if !RuleManager.CompactNumericRuleRuntimeState(removeIndex, ruleCount)
            Debug.Trace("[PSF][MCM] WARNING: Numeric runtime compaction failed.")
        endif
    endif

    Debug.Trace( \
        "[PSF][MCM] Numeric Rule removed successfully." \
    )

    Debug.Trace( \
        "[PSF][MCM] Removed Numeric Rule ID = " + ruleID \
    )

    Debug.Notification( \
        "[PSF] Deleted Numeric Rule " + ruleID \
    )

    ForcePageReset()

EndFunction
;==============================================================================
; OPTION SELECT
;==============================================================================

Event OnOptionSelect(Int Option)

    if CurrentPage == "Boolean Rules"

        if OptionNewBooleanDebugNotification >= 0 && Option == OptionNewBooleanDebugNotification
            NewBooleanDebugNotification = !NewBooleanDebugNotification
            SetToggleOptionValue(Option, NewBooleanDebugNotification)
            return
        endif

        if OptionNewBooleanHUDNotification >= 0 && Option == OptionNewBooleanHUDNotification
            NewBooleanHUDNotification = !NewBooleanHUDNotification
            SetToggleOptionValue(Option, NewBooleanHUDNotification)
            return
        endif

    elseif CurrentPage == "Numeric Rules"

        if OptionNewNumericDebugNotification >= 0 && Option == OptionNewNumericDebugNotification
            NewNumericDebugNotification = !NewNumericDebugNotification
            SetToggleOptionValue(Option, NewNumericDebugNotification)
            return
        endif

        if OptionNewNumericHUDNotification >= 0 && Option == OptionNewNumericHUDNotification
            NewNumericHUDNotification = !NewNumericHUDNotification
            SetToggleOptionValue(Option, NewNumericHUDNotification)
            return
        endif

    endif


    if CurrentPage == "Key Input Configuration"
        HandleKeyInputSelect(Option)
        return
    endif



    if CurrentPage == "Numeric Rules"
        if OptionNumericListPrevious >= 0 && Option == OptionNumericListPrevious
            if NumericListPage > 0
                NumericListPage -= 1
            endif
            ForcePageReset()
            return
        elseif OptionNumericListNext >= 0 && Option == OptionNumericListNext
            if NumericListPage + 1 < NumericListPageCount
                NumericListPage += 1
            endif
            ForcePageReset()
            return
        endif
    endif

    if CurrentPage == "Boolean Rules"
        if OptionBooleanListPrevious >= 0 && Option == OptionBooleanListPrevious
            if BooleanListPage > 0
                BooleanListPage -= 1
            endif
            ForcePageReset()
            return
        elseif OptionBooleanListNext >= 0 && Option == OptionBooleanListNext
            if BooleanListPage + 1 < BooleanListPageCount
                BooleanListPage += 1
            endif
            ForcePageReset()
            return
        endif
    endif

    if CurrentPage == "API Input Configuration"
        if Option == OptionBooleanAPIFavourite
            if APIManager != None && BooleanAPISelectedScriptObject > 0
                if !ToggleAPIScriptFavourite(APIManager.GetScriptName(BooleanAPISelectedScriptObject))
                    Debug.Notification("[PSF] Favourite update failed")
                endif
                ForcePageReset()
            endif
            return
        endif
    elseif CurrentPage == "API Action Configuration"
        if Option == OptionAPIActionFavourite
            if APIManager != None && APIActionSelectedScriptObject > 0
                if !ToggleAPIScriptFavourite(APIManager.GetScriptName(APIActionSelectedScriptObject))
                    Debug.Notification("[PSF] Favourite update failed")
                endif
                ForcePageReset()
            endif
            return
        endif
    endif


    ; API ACTION SELECT HANDLING

    if CurrentPage == "API Action Configuration"

        if Option == OptionAPIActionEnabled

            NewAPIActionEnabled = !NewAPIActionEnabled

            SetToggleOptionValue(Option, NewAPIActionEnabled)

        elseif Option == OptionAPIActionTest

            QueueAPIActionTest()
            ForcePageReset()
            return

        elseif Option == OptionAPIActionDelete
            DeleteSelectedAPIAction()
            return

        elseif Option == OptionAPIActionLoad
            LoadSelectedAPIAction()
            return

        elseif Option == OptionAPIActionSave
            SaveConfiguredAPIAction()
            ForcePageReset()
            return
        elseif Option == OptionAPIActionNew

            ClearAPIActionEditor()
            ForcePageReset()

        else

            Int apiActionToggleIndex = GetAPIActionArgumentOptionIndex(Option)

            if apiActionToggleIndex >= 0

                if APIManager != None && APIActionSelectedFunctionObject > 0

                    Int apiActionParameter = APIManager.GetParameterByIndex(APIActionSelectedFunctionObject, apiActionToggleIndex)

                    if apiActionParameter > 0

                        if APIManager.GetParameterType(apiActionParameter) == "Bool"

                            Bool apiActionBoolValue = APIActionArgumentValues[apiActionToggleIndex] != "True"

                            if apiActionBoolValue
                                APIActionArgumentValues[apiActionToggleIndex] = "True"
                            else
                                APIActionArgumentValues[apiActionToggleIndex] = "False"
                            endif

                            SetToggleOptionValue(Option, apiActionBoolValue)

                        endif

                    endif

                endif

            endif

        endif

        return

    endif


    if Option == OptionAPIAdapterNew
        ClearAPIAdapterEditor()
        ForcePageReset()
        return
    endif
    if Option == OptionAPIAdapterLoad
        LoadSelectedAPIAdapter()
        return
    endif
    if Option == OptionAPIAdapterDelete
        DeleteSelectedAPIAdapter()
        return
    endif
    if Option == OptionAPIInputTest && OptionAPIInputTest >= 0
        if !ShowMessage("Test this API function once? Functions can change game state even when returning a value. Only test functions you trust.", True)
            return
        endif
        RunAPIInputTestInMenu()
        ForcePageReset()
        return
    endif

    if Option == OptionAPIAdapterSave
        Debug.Trace("[PSF SAVE] Save button reached")
        SaveNewAPIAdapter()
        return
    endif
    if Option == OptionAPIAdapterEnabled && OptionAPIAdapterEnabled >= 0
        ToggleSavedAPIAdapter()
        return
    endif

    if Option == OptionAPIAdapterEnableAll && OptionAPIAdapterEnableAll >= 0
        SetAllSavedAPIAdaptersEnabled(1)
        return
    endif

    if Option == OptionAPIAdapterDisableAll && OptionAPIAdapterDisableAll >= 0
        SetAllSavedAPIAdaptersEnabled(0)
        return
    endif

    ;----------------------------------------------------------------------


    ;----------------------------------------------------------------------
    ; Import selected rule
    ;----------------------------------------------------------------------

    if OptionImportSelectedRule >= 0 && Option == OptionImportSelectedRule && (CurrentPage == "Boolean Rules" || CurrentPage == "Numeric Rules")

        ImportStandaloneFile(CurrentPage == "Numeric Rules")

        return

    endif


    ;----------------------------------------------------------------------
    ; Delete registered Boolean rule
    ;----------------------------------------------------------------------

    Int deleteIndex = GetBooleanDeleteOptionIndex(Option)

    Debug.Trace("[PSF][MCM] OnOptionSelect Option = " + Option)
    Debug.Trace("[PSF][MCM] Delete option index = " + deleteIndex)

    if deleteIndex >= 0

        Debug.Trace("[PSF][MCM] Delete option matched.")

        DeleteRegisteredBooleanRule(deleteIndex)

        return

    endif


    ;----------------------------------------------------------------------
    ; Delete registered Numeric rule
    ;----------------------------------------------------------------------

    Int numericDeleteIndex = GetNumericDeleteOptionIndex(Option)

    Debug.Trace("[PSF][MCM] Numeric delete option index = " + numericDeleteIndex)

    if numericDeleteIndex >= 0

        Debug.Trace("[PSF][MCM] Numeric delete option matched.")

        DeleteRegisteredNumericRule(numericDeleteIndex)

        return

    endif


    ;----------------------------------------------------------------------
    ; Framework settings and other options continue below here.
    ;----------------------------------------------------------------------
    ;----------------------------------------------------------------------
    ; Framework settings and other options continue below here.
    ;----------------------------------------------------------------------


    if Option == OptionFramework

        FrameworkEnabled = !FrameworkEnabled

        if MCMData != None
            MCMData.SetFrameworkEnabled( \
                FrameworkEnabled \
            )
        endif


        SetToggleOptionValue( \
            Option, \
            FrameworkEnabled \
        )

        return

    endif

    if Option == OptionDebug

        DebugLogging = !DebugLogging

        if MCMData != None

            MCMData.SetDebugLoggingEnabled( \
                DebugLogging \
            )

        endif

        SetToggleOptionValue( \
            Option, \
            DebugLogging \
        )

        return

    endif

    if Option == OptionNotifications

        ShowStateNotifications = !ShowStateNotifications

        if MCMData != None

            MCMData.SetStateNotificationsEnabled( \
                ShowStateNotifications \
            )

        endif

        SetToggleOptionValue( \
            Option, \
            ShowStateNotifications \
        )

        return

    endif

    ;----------------------------------------------------------------------
    ; Boolean rule creation
    ;----------------------------------------------------------------------

    if Option == OptionCreateBooleanAdapterRule

        CreateBooleanAdapterRuleFromMCM()

        return

    endif

    if Option == OptionCreateBooleanAPIRule

        CreateBooleanAPIRuleFromMCM()

        return

    endif

    ;----------------------------------------------------------------------
    ; Numeric rule creation
    ;----------------------------------------------------------------------

    if Option == OptionCreateNumericRule

        CreateNumericRuleFromMCM()

        return

    endif

    HandleBooleanSelect(Option)
    HandleNumericToggle(Option)

EndEvent


;==============================================================================
; CREATE BOOLEAN ADAPTER RULE
;==============================================================================

Function CreateBooleanAdapterRuleFromMCM()
    PSFLogging.SetCategoryEnabled(8, True)
    PSFLogging.WriteLog(8, "[CREATE DIAG] Entered CreateBooleanAdapterRuleFromMCM")

    Int result
    Int ruleID
    Int newBooleanIndex

    if MCMData == None
        PSFLogging.WriteLog(8, "[CREATE DIAG] MCMData missing")

        Debug.Trace( \
            "[PSF] ERROR: Cannot create PSF Boolean rule. MCM Data missing." \
        )

        return

    endif

    if RuleEditor == None
        PSFLogging.WriteLog(8, "[CREATE DIAG] RuleEditor missing")

        Debug.Trace( \
            "[PSF] ERROR: Cannot create PSF Boolean rule. Rule Editor missing." \
        )

        return

    endif

    PSFLogging.WriteLog(8, "[CREATE DIAG] Resolving input")
    if NewBooleanInputType == 1
        NewBooleanNamespace = ResolveRuleInputNamespace(NewBooleanAPIInputID, False)
    else
        NewBooleanNamespace = GetNamespaceByStateID(NewBooleanStateID)
        if IsUnsupportedMovementRuleState(NewBooleanNamespace)
            PSFLogging.WriteLog(8, "[CREATE DIAG] Unsupported movement state")
            Debug.Notification("[PSF] State unsupported. Select another input.")
            return
        endif
    endif
    PSFLogging.WriteLog(8, "[CREATE DIAG] Namespace resolved=" + NewBooleanNamespace + "")
    if NewBooleanNamespace == ""
        Debug.Notification("[PSF] Select a valid input")
        return
    endif
    Int selectedActionID = NewBooleanActionID
    if NewBooleanActionType == 1
        selectedActionID = NewBooleanSavedActionID
        if !IsSavedRuleActionEnabled(selectedActionID)
            PSFLogging.WriteLog(8, "[CREATE DIAG] Saved action rejected")
            Debug.Notification("[PSF] Select an enabled API action")
            return
        endif
    endif

    PSFLogging.WriteLog(8, "[CREATE DIAG] Selected action=" + selectedActionID + "")
    if selectedActionID < 0

        Debug.Trace( \
            "[PSF] ERROR: PSF Boolean rule has no valid Action ID." \
        )

        return

    endif

    result = RuleEditor.CreateBooleanAdapterRule( \
        NewBooleanNamespace, \
        NewBooleanRequired, \
        selectedActionID \
    )

    PSFLogging.WriteLog(8, "[CREATE DIAG] Creation result=" + result + "")
    if result >= 0

        ruleID = result

        Debug.Trace( \
            "[PSF] MCM successfully created PSF / Adapter Boolean rule." \
        )

        Debug.Trace( \
            "[PSF] Rule ID = " + ruleID \
        )

        Debug.Trace( \
            "[PSF] State ID = " + NewBooleanStateID \
        )

        Debug.Trace( \
            "[PSF] Namespace = " + NewBooleanNamespace \
        )

        Debug.Trace( \
            "[PSF] Required Value = " + NewBooleanRequired \
        )

        Debug.Trace( \
            "[PSF] Action ID = " + selectedActionID \
        )

        Debug.Trace( \
            "[PSF] Message = " + NewBooleanAdapterMessage \
        )

        if NewBooleanAdapterMessage != ""

            RuleEditor.SetBooleanMessage( \
                FindBooleanRuleIndexByID(ruleID), \
                NewBooleanAdapterMessage \
            )

        endif

        newBooleanIndex = \
            FindBooleanRuleIndexByID(ruleID)

        PSFLogging.WriteLog(8, "[CREATE DIAG] Registered index=" + newBooleanIndex + "")
        if newBooleanIndex >= 0

            if NewBooleanRuleName != ""
                if !MCMData.SetBooleanInstructionRuleName(newBooleanIndex, NewBooleanRuleName)
                    Debug.Notification("Could not save Rule Name.")
                endif
            elseif NewBooleanAdapterMessage != ""
                if !MCMData.SetBooleanInstructionRuleName(newBooleanIndex, NewBooleanAdapterMessage)
                    Debug.Notification("Could not save Rule Name.")
                endif
            endif


            if !MCMData.SetBooleanInstructionDebugNotification(newBooleanIndex, NewBooleanDebugNotification)
                Debug.Notification("Could not save Debug Notification setting.")
            endif

            if !MCMData.SetBooleanInstructionHUDNotification(newBooleanIndex, NewBooleanHUDNotification)
                Debug.Notification("Could not save HUD Notification setting.")
            endif


            MCMData.SetBooleanInstructionExecutionMode( \
                newBooleanIndex, \
                NewBooleanExecutionMode \
            )

            MCMData.SetBooleanInstructionExecutionInterval( \
                newBooleanIndex, \
                NewBooleanExecutionInterval \
            )

        endif

        NewBooleanExecutionMode = 0
        NewBooleanExecutionInterval = 0.0
        NewBooleanAdapterMessage = ""
        NewBooleanRuleName = ""
        NewBooleanDebugNotification = False
        NewBooleanHUDNotification = False

        PSFLogging.WriteLog(8, "[CREATE DIAG] Creation completed. Refreshing MCM")
        ForcePageReset()

    else

        Debug.Trace( \
            "[PSF] ERROR: MCM failed to create PSF / Adapter Boolean rule." \
        )

    endif

EndFunction


;==============================================================================
; CREATE BOOLEAN API RULE
;==============================================================================

Function CreateBooleanAPIRuleFromMCM()
    PSFLogging.SetCategoryEnabled(8, True)
    PSFLogging.WriteLog(8, "[CREATE DIAG] Entered CreateBooleanAPIRuleFromMCM")

    Int result
    Int ruleID
    Int newBooleanAPIIndex
    String apiScriptName
    String apiFunctionName

    if MCMData == None

        Debug.Trace( \
            "[PSF] ERROR: Cannot create API Boolean rule. MCM Data missing." \
        )

        return

    endif

    if RuleEditor == None

        Debug.Trace( \
            "[PSF] ERROR: Cannot create API Boolean rule. Rule Editor missing." \
        )

        return

    endif

    if APIManager == None

        Debug.Trace( \
            "[PSF] ERROR: Cannot create API Boolean rule. API Manager missing." \
        )

        return

    endif

    if !APIManager.IsReady()

        Debug.Trace( \
            "[PSF] ERROR: Cannot create API Boolean rule. API Catalogue not ready." \
        )

        return

    endif

    if BooleanAPISelectedScriptObject <= 0

        Debug.Trace( \
            "[PSF] ERROR: API Boolean rule has no Script selected." \
        )

        return

    endif

    if BooleanAPISelectedFunctionObject <= 0

        Debug.Trace( \
            "[PSF] ERROR: API Boolean rule has no Function selected." \
        )

        return

    endif

    if NewBooleanAPIActionID < 0

        Debug.Trace( \
            "[PSF] ERROR: API Boolean rule has no valid Action ID." \
        )

        return

    endif

    apiScriptName = \
        APIManager.GetScriptName( \
            BooleanAPISelectedScriptObject \
        )

    apiFunctionName = \
        APIManager.GetFunctionName( \
            BooleanAPISelectedFunctionObject \
        )

    if apiScriptName == ""

        Debug.Trace( \
            "[PSF] ERROR: Selected API Script has no valid name." \
        )

        return

    endif

    if apiFunctionName == ""

        Debug.Trace( \
            "[PSF] ERROR: Selected API Function has no valid name." \
        )

        return

    endif

    Debug.Trace( \
        "[PSF API] Creating Boolean API rule." \
    )

    Debug.Trace( \
        "[PSF API] Script = " + apiScriptName \
    )

    Debug.Trace( \
        "[PSF API] Function = " + apiFunctionName \
    )

    Debug.Trace( \
        "[PSF API] Required Value = " + NewBooleanAPIRequired \
    )

    Debug.Trace( \
        "[PSF API] Action ID = " + NewBooleanAPIActionID \
    )

    Debug.Trace( \
        "[PSF API] Message = " + NewBooleanAPIMessage \
    )

    result = RuleEditor.CreateBooleanAPISourceRule( \
        apiScriptName, \
        apiFunctionName, \
        NewBooleanAPIRequired, \
        NewBooleanAPIActionID \
    )

    if result >= 0

        ruleID = result

        Debug.Trace( \
            "[PSF API] MCM successfully created Boolean API rule." \
        )

        Debug.Trace( \
            "[PSF API] Rule ID = " + ruleID \
        )

        Debug.Trace( \
            "[PSF API] Script = " + apiScriptName \
        )

        Debug.Trace( \
            "[PSF API] Function = " + apiFunctionName \
        )

        Debug.Trace( \
            "[PSF API] Action ID = " + NewBooleanAPIActionID \
        )

        Debug.Trace( \
            "[PSF API] Message = " + NewBooleanAPIMessage \
        )

        if NewBooleanAPIMessage != ""

            RuleEditor.SetBooleanMessage( \
                FindBooleanRuleIndexByID(ruleID), \
                NewBooleanAPIMessage \
            )

        endif

        newBooleanAPIIndex = \
            FindBooleanRuleIndexByID(ruleID)

        if newBooleanAPIIndex >= 0

            if NewBooleanRuleName != ""
                if !MCMData.SetBooleanInstructionRuleName(newBooleanAPIIndex, NewBooleanRuleName)
                    Debug.Notification("Could not save Rule Name.")
                endif
            elseif NewBooleanAPIMessage != ""
                if !MCMData.SetBooleanInstructionRuleName(newBooleanAPIIndex, NewBooleanAPIMessage)
                    Debug.Notification("Could not save Rule Name.")
                endif
            endif


            if !MCMData.SetBooleanInstructionDebugNotification(newBooleanAPIIndex, NewBooleanDebugNotification)
                Debug.Notification("Could not save Debug Notification setting.")
            endif

            if !MCMData.SetBooleanInstructionHUDNotification(newBooleanAPIIndex, NewBooleanHUDNotification)
                Debug.Notification("Could not save HUD Notification setting.")
            endif


            MCMData.SetBooleanInstructionExecutionMode( \
                newBooleanAPIIndex, \
                NewBooleanAPIExecutionMode \
            )

            MCMData.SetBooleanInstructionExecutionInterval( \
                newBooleanAPIIndex, \
                NewBooleanAPIExecutionInterval \
            )

        endif

        NewBooleanAPIExecutionMode = 0
        NewBooleanAPIExecutionInterval = 0.0
        NewBooleanAPIMessage = ""
        NewBooleanRuleName = ""
        NewBooleanDebugNotification = False
        NewBooleanHUDNotification = False

        ForcePageReset()

    else

        Debug.Trace( \
            "[PSF API] ERROR: MCM failed to create Boolean API rule." \
        )

    endif

EndFunction


;==============================================================================
; CREATE NUMERIC RULE
;==============================================================================

Function CreateNumericRuleFromMCM()
    PSFLogging.SetCategoryEnabled(8, True)
    PSFLogging.WriteLog(8, "[CREATE DIAG] Entered CreateNumericRuleFromMCM")

    Int result
    Int newNumericIndex

    if MCMData == None

        Debug.Trace( \
            "[PSF] ERROR: Cannot create Numeric rule. MCM Data missing." \
        )

        return

    endif

    if RuleEditor == None

        Debug.Trace( \
            "[PSF] ERROR: Cannot create Numeric rule. Rule Editor missing." \
        )

        return

    endif

    if NewNumericInputType == 1
        NewNumericNamespace = ResolveRuleInputNamespace(NewNumericAPIInputID, True)
    else
        NewNumericNamespace = GetNamespaceByStateID(NewNumericStateID)
        if IsUnsupportedMovementRuleState(NewNumericNamespace)
            Debug.Notification("[PSF] State unsupported. Select another input.")
            return
        endif
    endif
    if NewNumericNamespace == ""
        Debug.Notification("[PSF] Select a valid input")
        return
    endif
    Int selectedActionID = NewNumericActionID
    if NewNumericActionType == 1
        selectedActionID = NewNumericSavedActionID
        if !IsSavedRuleActionEnabled(selectedActionID)
            Debug.Notification("[PSF] Select an enabled API action")
            return
        endif
    endif

    if selectedActionID < 0

        Debug.Trace( \
            "[PSF] ERROR: Numeric rule has no valid Action ID." \
        )

        return

    endif

    if NewNumericOperator >= 6
        NewNumericThreshold = 0.0
        NewNumericExecutionMode = 0
        NewNumericExecutionInterval = 0.0
    endif
    result = RuleEditor.CreateNumericRule( \
        NewNumericNamespace, \
        NewNumericOperator, \
        NewNumericThreshold, \
        selectedActionID \
    )

    if result >= 0

        Debug.Trace( \
            "[PSF] MCM successfully created Numeric rule." \
        )

        Debug.Trace( \
            "[PSF] Rule ID = " + result \
        )

        Debug.Trace( \
            "[PSF] State ID = " + NewNumericStateID \
        )

        Debug.Trace( \
            "[PSF] Namespace = " + NewNumericNamespace \
        )

        Debug.Trace( \
            "[PSF] Operator = " + NewNumericOperator \
        )

        Debug.Trace( \
            "[PSF] Threshold = " + NewNumericThreshold \
        )

        Debug.Trace( \
            "[PSF] Action ID = " + selectedActionID \
        )

        Debug.Trace( \
            "[PSF] Execution Mode = " + NewNumericExecutionMode \
        )

        Debug.Trace( \
            "[PSF] Execution Interval = " + NewNumericExecutionInterval \
        )

        newNumericIndex = \
            FindNumericRuleIndexByID(result)

        if newNumericIndex >= 0

            if NewNumericRuleName != ""
                if !MCMData.SetNumericInstructionRuleName(newNumericIndex, NewNumericRuleName)
                    Debug.Notification("Could not save Rule Name.")
                endif
            elseif NewNumericMessage != ""
                if !MCMData.SetNumericInstructionRuleName(newNumericIndex, NewNumericMessage)
                    Debug.Notification("Could not save Rule Name.")
                endif
            endif


            if !MCMData.SetNumericInstructionDebugNotification(newNumericIndex, NewNumericDebugNotification)
                Debug.Notification("Could not save Debug Notification setting.")
            endif

            if !MCMData.SetNumericInstructionHUDNotification(newNumericIndex, NewNumericHUDNotification)
                Debug.Notification("Could not save HUD Notification setting.")
            endif


            MCMData.SetNumericInstructionExecutionMode( \
                newNumericIndex, \
                NewNumericExecutionMode \
            )

            MCMData.SetNumericInstructionExecutionInterval( \
                newNumericIndex, \
                NewNumericExecutionInterval \
            )

            if NewNumericMessage != ""

                RuleEditor.SetNumericMessage( \
                    newNumericIndex, \
                    NewNumericMessage \
                )

            endif

        endif

        NewNumericExecutionMode = 0
        NewNumericExecutionInterval = 0.0
        NewNumericMessage = ""
        NewNumericRuleName = ""
        NewNumericDebugNotification = False
        NewNumericHUDNotification = False

        ForcePageReset()

    else

        Debug.Trace( \
            "[PSF] ERROR: MCM failed to create Numeric rule." \
        )

    endif

EndFunction


;==============================================================================
; BOOLEAN OPTION SELECT
;==============================================================================

Function HandleBooleanSelect(Int Option)

    Int booleanCount
    Int i
    Int ruleID
    Bool requiredValue
    Bool result
    Bool enabled
    Bool resultEnabled

    if RuleEditor == None

        Debug.Trace( \
            "[PSF] ERROR: Rule Editor unavailable." \
        )

        return

    endif

    ;----------------------------------------------------------------------
    ; PSF / Adapter editor required value
    ;----------------------------------------------------------------------

    if Option == OptionBooleanRequired

        NewBooleanRequired = !NewBooleanRequired

        SetToggleOptionValue( \
            Option, \
            !NewBooleanRequired \
        )

        return

    endif

    ;----------------------------------------------------------------------
    ; API editor required value
    ;----------------------------------------------------------------------

    if Option == OptionBooleanAPIRequired

        NewBooleanAPIRequired = !NewBooleanAPIRequired

        SetToggleOptionValue( \
            Option, \
            NewBooleanAPIRequired \
        )

        return

    endif

    if MCMData == None

        return

    endif

    booleanCount = \
        MCMData.GetBooleanInstructionCount()

    i = 0

    While i < booleanCount

        ruleID = \
            MCMData.GetBooleanInstructionRuleID(i)

        if BooleanRequiredOptions[i] == Option

            requiredValue = \
                MCMData.GetBooleanInstructionRequiredValue(i)

            requiredValue = !requiredValue

            result = \
                RuleEditor.SetBooleanRequiredValue( \
                    i, \
                    requiredValue \
                )

            if result

                SetToggleOptionValue( \
                    Option, \
                    !requiredValue \
                )

                ForcePageReset()

            endif

            return

        endif

        if CurrentPage == "Boolean Rules"

            if BooleanDebugNotificationOptions[i] == Option
                if MCMData.SetBooleanInstructionDebugNotification(i, !MCMData.GetBooleanInstructionDebugNotification(i))
                    SetToggleOptionValue(Option, MCMData.GetBooleanInstructionDebugNotification(i))
                endif
                return
            endif

            if BooleanHUDNotificationOptions[i] == Option
                if MCMData.SetBooleanInstructionHUDNotification(i, !MCMData.GetBooleanInstructionHUDNotification(i))
                    SetToggleOptionValue(Option, MCMData.GetBooleanInstructionHUDNotification(i))
                endif
                return
            endif

        endif

        if BooleanEnabledOptions[i] == Option

            enabled = \
                MCMData.IsBooleanInstructionEnabled(i)

            enabled = !enabled

            resultEnabled = \
                RuleEditor.SetBooleanEnabled( \
                    i, \
                    enabled \
                )

            if resultEnabled

                SetToggleOptionValue( \
                    Option, \
                    enabled \
                )

            endif

            return

        endif

        i += 1

    EndWhile

EndFunction


;==============================================================================
; NUMERIC TOGGLE
;==============================================================================

Function HandleNumericToggle(Int Option)

    Int numericCount
    Int i
    Int ruleID
    Bool numericEnabled
    Bool result

    if MCMData == None

        return

    endif

    if RuleEditor == None

        return

    endif

    numericCount = \
        MCMData.GetNumericInstructionCount()

    i = 0

    While i < numericCount

        ruleID = \
            MCMData.GetNumericInstructionRuleID(i)

        if CurrentPage == "Numeric Rules"

            if NumericDebugNotificationOptions[i] == Option
                if MCMData.SetNumericInstructionDebugNotification(i, !MCMData.GetNumericInstructionDebugNotification(i))
                    SetToggleOptionValue(Option, MCMData.GetNumericInstructionDebugNotification(i))
                endif
                return
            endif

            if NumericHUDNotificationOptions[i] == Option
                if MCMData.SetNumericInstructionHUDNotification(i, !MCMData.GetNumericInstructionHUDNotification(i))
                    SetToggleOptionValue(Option, MCMData.GetNumericInstructionHUDNotification(i))
                endif
                return
            endif

        endif

        if NumericEnabledOptions[i] == Option

            numericEnabled = \
                MCMData.IsNumericInstructionEnabled(i)

            numericEnabled = !numericEnabled

            result = \
                RuleEditor.SetNumericEnabled( \
                    i, \
                    numericEnabled \
                )

            if result

                SetToggleOptionValue( \
                    Option, \
                    numericEnabled \
                )

            endif

            return

        endif

        i += 1

    EndWhile

EndFunction


;==============================================================================
; SLIDER OPEN
;==============================================================================

Event OnOptionSliderOpen(Int Option)
    if CurrentPage == "Settings" && Option == OptionAPIPollingCapacity && APIConfigurationManager != None
        SetSliderDialogStartValue(APIConfigurationManager.GetPollingCapacity() as Float)
        SetSliderDialogDefaultValue(8.0)
        SetSliderDialogRange(1.0, 32.0)
        SetSliderDialogInterval(1.0)
        return
    endif

    Int numericCount
    Int booleanCount
    Int i
    Float thresholdValue

    if Option == OptionNumericThreshold

        SetSliderDialogStartValue( \
            NewNumericThreshold \
        )

        SetSliderDialogDefaultValue( \
            NewNumericThreshold \
        )

        SetSliderDialogRange( \
            0.0, \
            100.0 \
        )

        SetSliderDialogInterval(0.1)

        return

    endif

    if Option == OptionBooleanExecutionInterval

        SetSliderDialogStartValue( \
            NewBooleanExecutionInterval \
        )

        SetSliderDialogDefaultValue(5.0)

        SetSliderDialogRange( \
            0.0, \
            3600.0 \
        )

        SetSliderDialogInterval(0.5)

        return

    endif

    if Option == OptionBooleanAPIExecutionInterval

        SetSliderDialogStartValue( \
            NewBooleanAPIExecutionInterval \
        )

        SetSliderDialogDefaultValue(5.0)

        SetSliderDialogRange( \
            0.0, \
            3600.0 \
        )

        SetSliderDialogInterval(0.5)

        return

    endif

    if Option == OptionNumericExecutionInterval

        SetSliderDialogStartValue( \
            NewNumericExecutionInterval \
        )

        SetSliderDialogDefaultValue(5.0)

        SetSliderDialogRange( \
            0.0, \
            3600.0 \
        )

        SetSliderDialogInterval(0.5)

        return

    endif

    if MCMData == None

        return

    endif

    ;----------------------------------------------------------------------
    ; Existing Boolean Rule execution interval
    ;----------------------------------------------------------------------

    booleanCount = \
        MCMData.GetBooleanInstructionCount()

    i = 0

    While i < booleanCount

        if BooleanExecutionIntervalOptions[i] == Option

            SetSliderDialogStartValue( \
                MCMData.GetBooleanInstructionExecutionInterval(i) \
            )

            SetSliderDialogDefaultValue(5.0)

            SetSliderDialogRange( \
                0.0, \
                3600.0 \
            )

            SetSliderDialogInterval(0.5)

            return

        endif

        i += 1

    EndWhile

    ;----------------------------------------------------------------------
    ; Existing Numeric Rule execution interval
    ;----------------------------------------------------------------------

    numericCount = \
        MCMData.GetNumericInstructionCount()

    i = 0

    While i < numericCount

        if NumericExecutionIntervalOptions[i] == Option

            SetSliderDialogStartValue( \
                MCMData.GetNumericInstructionExecutionInterval(i) \
            )

            SetSliderDialogDefaultValue(5.0)

            SetSliderDialogRange( \
                0.0, \
                3600.0 \
            )

            SetSliderDialogInterval(0.5)

            return

        endif

        if NumericThresholdOptions[i] == Option

            thresholdValue = \
                MCMData.GetNumericInstructionThreshold(i)

            SetSliderDialogStartValue( \
                thresholdValue \
            )

            SetSliderDialogDefaultValue( \
                thresholdValue \
            )

            SetSliderDialogRange( \
                0.0, \
                100.0 \
            )

            SetSliderDialogInterval(0.1)

            return

        endif

        i += 1

    EndWhile

EndEvent


;==============================================================================
; SLIDER ACCEPT
;==============================================================================

Event OnOptionSliderAccept(Int Option, Float Value)
    if CurrentPage == "Settings" && Option == OptionAPIPollingCapacity && APIConfigurationManager != None
        if APIConfigurationManager.SetPollingCapacity(Value as Int)
            SetSliderOptionValue(Option, Value, "{0}")
        else
            Debug.Notification("[PSF] Could not save polling capacity")
        endif
        return
    endif

    Int numericCount
    Int booleanCount
    Int i
    Int ruleID
    Bool result

    if Option == OptionNumericThreshold

        NewNumericThreshold = Value

        SetSliderOptionValue( \
            Option, \
            Value, \
            "{1}" \
        )

        return

    endif

    if Option == OptionBooleanExecutionInterval

        NewBooleanExecutionInterval = Value

        if NewBooleanExecutionMode == 1

            if NewBooleanExecutionInterval <= 0.0

                NewBooleanExecutionInterval = 5.0

            endif

        endif

        SetSliderOptionValue( \
            Option, \
            NewBooleanExecutionInterval, \
            "{1} sec" \
        )

        return

    endif

    if Option == OptionBooleanAPIExecutionInterval

        NewBooleanAPIExecutionInterval = Value

        if NewBooleanAPIExecutionMode == 1

            if NewBooleanAPIExecutionInterval <= 0.0

                NewBooleanAPIExecutionInterval = 5.0

            endif

        endif

        SetSliderOptionValue( \
            Option, \
            NewBooleanAPIExecutionInterval, \
            "{1} sec" \
        )

        return

    endif

    if Option == OptionNumericExecutionInterval

        NewNumericExecutionInterval = Value

        if NewNumericExecutionMode == 1

            if NewNumericExecutionInterval <= 0.0

                NewNumericExecutionInterval = 5.0

            endif

        endif

        SetSliderOptionValue( \
            Option, \
            NewNumericExecutionInterval, \
            "{1} sec" \
        )

        return

    endif

    if MCMData == None

        return

    endif

    if RuleEditor == None

        return

    endif

    ;----------------------------------------------------------------------
    ; Existing Boolean Rule execution interval
    ;----------------------------------------------------------------------

    booleanCount = \
        MCMData.GetBooleanInstructionCount()

    i = 0

    While i < booleanCount

        if BooleanExecutionIntervalOptions[i] == Option

            result = \
                MCMData.SetBooleanInstructionExecutionInterval( \
                    i, \
                    Value \
                )

            if result

                if RuleManager != None

                    RuleManager.ResetBooleanRuleExecutionState(i)

                endif

                SetSliderOptionValue( \
                    Option, \
                    Value, \
                    "{1} sec" \
                )

                ForcePageReset()

            endif

            return

        endif

        i += 1

    EndWhile

    ;----------------------------------------------------------------------
    ; Existing Numeric Rule execution interval
    ;----------------------------------------------------------------------

    numericCount = \
        MCMData.GetNumericInstructionCount()

    i = 0

    While i < numericCount

        ruleID = \
            MCMData.GetNumericInstructionRuleID(i)

        if NumericExecutionIntervalOptions[i] == Option

            result = \
                MCMData.SetNumericInstructionExecutionInterval( \
                    i, \
                    Value \
                )

            if result

                if RuleManager != None

                    RuleManager.ResetNumericRuleExecutionState(i)

                endif

                SetSliderOptionValue( \
                    Option, \
                    Value, \
                    "{1} sec" \
                )

                ForcePageReset()

            endif

            return

        endif

        if NumericThresholdOptions[i] == Option

            result = \
                RuleEditor.SetNumericThreshold( \
                    i, \
                    Value \
                )

            if result

                SetSliderOptionValue( \
                    Option, \
                    Value, \
                    "{1}" \
                )

                ForcePageReset()

            endif

            return

        endif

        i += 1

    EndWhile

EndEvent

;==============================================================================
; NUMERIC DELETE OPTION LOOKUP
;==============================================================================

Int Function GetNumericDeleteOptionIndex(Int Option)

    Int i = 0

    Debug.Trace("[PSF][MCM] Searching NumericDeleteOptions.")
    Debug.Trace("[PSF][MCM] Requested Option = " + Option)
    Debug.Trace("[PSF][MCM] Array Length = " + NumericDeleteOptions.Length)

    while i < NumericDeleteOptions.Length

        Debug.Trace( \
            "[PSF][MCM] NumericDeleteOptions[" + \
            i + \
            "] = " + \
            NumericDeleteOptions[i] \
        )

        if NumericDeleteOptions[i] == Option

            Debug.Trace("[PSF][MCM] NUMERIC MATCH at index = " + i)

            return i

        endif

        i += 1

    endwhile

    Debug.Trace("[PSF][MCM] NUMERIC NO MATCH FOUND.")

    return -1

EndFunction
;==============================================================================
; MENU OPEN
;==============================================================================
Event OnOptionMenuOpen(Int Option)

    if CurrentPage == "Key Input Configuration"

        if Option == OptionKeyInputSelection

            SetMenuDialogOptions(GetKeyInputEditorOptions())
            SetMenuDialogStartIndex(KeyInputSelectedIndex + 1)
            SetMenuDialogDefaultIndex(0)
        elseif Option == OptionKeyInputMode
            String[] keyModes = new String[2]
            keyModes[0] = "Held"
            keyModes[1] = "Toggle"
            SetMenuDialogOptions(keyModes)
            SetMenuDialogStartIndex(KeyInputEditorMode)
            SetMenuDialogDefaultIndex(0)

        endif

        return

    endif



    if CurrentPage == "API Input Configuration"
        if OptionAPIAdapterTriggerMode >= 0 && Option == OptionAPIAdapterTriggerMode
            String[] triggerModes = new String[2]
            triggerModes[0] = "Continuous Polling"
            triggerModes[1] = "Hotkey"
            SetMenuDialogOptions(triggerModes)
            SetMenuDialogStartIndex(NewAPIAdapterTriggerMode)
            SetMenuDialogDefaultIndex(0)
            return
        elseif OptionAPIAdapterTriggerEdge >= 0 && Option == OptionAPIAdapterTriggerEdge
            String[] triggerEdges = new String[3]
            triggerEdges[0] = "Key Press"
            triggerEdges[1] = "Key Release"
            triggerEdges[2] = "Press and Release"
            SetMenuDialogOptions(triggerEdges)
            SetMenuDialogStartIndex(NewAPIAdapterTriggerEdge)
            SetMenuDialogDefaultIndex(0)
            return
        endif
    endif

    if OptionImportRuleSelection >= 0 && Option == OptionImportRuleSelection && (CurrentPage == "Boolean Rules" || CurrentPage == "Numeric Rules")
        OpenStandaloneImportMenu(CurrentPage == "Numeric Rules")
        return
    endif
    if CurrentPage == "API Input Configuration" && Option == OptionAPIAdapterPriority
        String[] priorities = new String[3]
        priorities[0] = "Low"
        priorities[1] = "Normal"
        priorities[2] = "High"
        SetMenuDialogOptions(priorities)
        SetMenuDialogStartIndex(NewAPIAdapterPriority)
        SetMenuDialogDefaultIndex(1)
        return
    endif
    if HandleAPIActionCatalogueMenuOpen(Option)
        return
    endif
    if HandleAPIInputCatalogueMenuOpen(Option)
        return
    endif


    if CurrentPage == "API Input Configuration"

        if Option == OptionBooleanAPIScriptCategory
            SetMenuDialogOptions(GetVisibleAPIScriptCategories())
            SetMenuDialogStartIndex(GetAPICategoryMenuIndex(BooleanAPIScriptCategory))
            SetMenuDialogDefaultIndex(0)
            return
        endif

    elseif CurrentPage == "API Action Configuration"

        if Option == OptionAPIActionScriptCategory
            SetMenuDialogOptions(GetVisibleAPIScriptCategories())
            SetMenuDialogStartIndex(GetAPICategoryMenuIndex(APIActionScriptCategory))
            SetMenuDialogDefaultIndex(0)
            return
        endif

    endif


    ; Dedicated Rule Input Selection

    if CurrentPage == "Boolean Rules"
        if Option == OptionBooleanActionType
            String[] booleanTypes = new String[2]
            booleanTypes[0] = "Legacy Action"
            booleanTypes[1] = "API Action"
            SetMenuDialogOptions(booleanTypes)
            SetMenuDialogStartIndex(NewBooleanActionType)
            return
        elseif Option == OptionBooleanAction
            if NewBooleanActionType == 1
                SetMenuDialogOptions(RuleSavedActionOptions())
                SetMenuDialogStartIndex(0)
            else
                SetMenuDialogOptions(GetActionMenuOptions())
                SetMenuDialogStartIndex(GetSafeActionMenuIndex(NewBooleanActionID))
            endif
            return
        elseif Option == OptionBooleanInputType
            SetMenuDialogOptions(GetRuleInputTypeOptions())
            SetMenuDialogStartIndex(NewBooleanInputType)
            SetMenuDialogDefaultIndex(0)
            return
        elseif Option == OptionBooleanAPIInput
            SetMenuDialogOptions(GetRuleAPIInputOptions(False))
            SetMenuDialogStartIndex(GetRuleAPIInputMenuIndex(NewBooleanAPIInputID, False))
            SetMenuDialogDefaultIndex(0)
            return
        endif
    elseif CurrentPage == "Numeric Rules"
        if Option == OptionNumericActionType
            String[] numericTypes = new String[2]
            numericTypes[0] = "Legacy Action"
            numericTypes[1] = "API Action"
            SetMenuDialogOptions(numericTypes)
            SetMenuDialogStartIndex(NewNumericActionType)
            return
        elseif Option == OptionNumericAction
            if NewNumericActionType == 1
                SetMenuDialogOptions(RuleSavedActionOptions())
                SetMenuDialogStartIndex(0)
            else
                SetMenuDialogOptions(GetActionMenuOptions())
                SetMenuDialogStartIndex(GetSafeActionMenuIndex(NewNumericActionID))
            endif
            return
        elseif Option == OptionNumericInputType
            SetMenuDialogOptions(GetRuleInputTypeOptions(True))
            SetMenuDialogStartIndex(NewNumericInputType)
            SetMenuDialogDefaultIndex(0)
            return
        elseif Option == OptionNumericAPIInput
            SetMenuDialogOptions(GetRuleAPIInputOptions(True))
            SetMenuDialogStartIndex(GetRuleAPIInputMenuIndex(NewNumericAPIInputID, True))
            SetMenuDialogDefaultIndex(0)
            return
        endif
    endif


    ; API ACTION MENU HANDLING

    if CurrentPage == "API Action Configuration"

        if Option == OptionAPIActionSavedSelection
            SetMenuDialogOptions(GetSavedAPIActionOptions())
            SetMenuDialogStartIndex(GetSavedAPIActionMenuIndex())
            SetMenuDialogDefaultIndex(0)
            return
        endif


        String[] apiActionOptions
        Int apiActionMenuIndex = 0

        Int apiActionReferenceSlot = GetAPIActionArgumentOptionIndex(Option)

        if apiActionReferenceSlot >= 0

            if APIManager == None || APIActionSelectedFunctionObject <= 0
                return
            endif

            Int apiActionRefParameter = APIManager.GetParameterByIndex(APIActionSelectedFunctionObject, apiActionReferenceSlot)

            if apiActionRefParameter <= 0
                return
            endif

            String apiActionRefType = APIManager.GetParameterType(apiActionRefParameter)

            if apiActionRefType == "Actor" || apiActionRefType == "ObjectReference"

                EnsureAPIActionReferenceArrays()

                apiActionOptions = new String[5]

                apiActionOptions[0] = "Select Reference"
                apiActionOptions[1] = "Player"
                apiActionOptions[2] = "Crosshair"
                apiActionOptions[3] = "Capture Reference"
                apiActionOptions[4] = "None"

                apiActionMenuIndex = APIActionArgumentReferenceModes[apiActionReferenceSlot]

                if apiActionMenuIndex < 0 || apiActionMenuIndex > 4
                    apiActionMenuIndex = 0
                endif

                SetMenuDialogOptions(apiActionOptions)
                SetMenuDialogStartIndex(apiActionMenuIndex)
                SetMenuDialogDefaultIndex(0)

                return

            endif

        endif

        if Option == OptionAPIActionScript

            apiActionOptions = GetAPIActionScriptMenuOptions()

            if APIActionSelectedScriptObject > 0
                apiActionMenuIndex = apiActionOptions.Find(GetSelectedAPIActionScriptText())
            endif

        elseif Option == OptionAPIActionSearchScope

            apiActionOptions = GetAPIActionSearchScopeOptions()
            apiActionMenuIndex = GetAPIActionSearchScopeMenuIndex()

        elseif Option == OptionAPIActionFunction

            apiActionOptions = BuildAPIActionGlobalSearchOptions()
            apiActionMenuIndex = GetAPIActionGlobalSearchMenuIndex()

        elseif Option == OptionAPIActionTargetType

            apiActionOptions = new String[2]
            apiActionOptions[0] = "Global"
            apiActionOptions[1] = "Instance"

            apiActionMenuIndex = NewAPIActionTargetType

        elseif Option == OptionAPIActionTargetReference

            if NewAPIActionTargetType != 1
                return
            endif

            if GetSelectedAPIActionScriptText() == "Spell"

                apiActionOptions = GetAPISpellMenuOptions(APIActionSpellSearch)

                apiActionMenuIndex = 0

                if APIActionSelectedSpellLabel != ""
                    apiActionMenuIndex = apiActionOptions.Find(APIActionSelectedSpellLabel)
                endif

                if apiActionMenuIndex < 0 || apiActionMenuIndex >= apiActionOptions.Length
                    apiActionMenuIndex = 0
                endif

                SetMenuDialogOptions(apiActionOptions)
                SetMenuDialogStartIndex(apiActionMenuIndex)
                SetMenuDialogDefaultIndex(0)

                return

            endif

            apiActionOptions = new String[2]
            apiActionOptions[0] = "Player"
            if GetSelectedAPIActionScriptText() == "ObjectReference"
                apiActionOptions[1] = "Crosshair Reference"
            else
                apiActionOptions[1] = "Crosshair Actor"
            endif

            if NewAPIActionTargetReference != None
                if NewAPIActionTargetReference != Game.GetPlayer()
                    apiActionMenuIndex = 1
                endif
            endif

        else

            return

        endif

        if apiActionMenuIndex < 0 || apiActionMenuIndex >= apiActionOptions.Length
            apiActionMenuIndex = 0
        endif

        SetMenuDialogOptions(apiActionOptions)
        SetMenuDialogStartIndex(apiActionMenuIndex)
        SetMenuDialogDefaultIndex(0)

        return

    endif


    if Option == OptionAPIAdapterSavedSelection && APIConfigurationManager != None
        Int count = APIConfigurationManager.GetAdapterCount()
        if count > 0
            String[] options = Utility.CreateStringArray(count)
            Int savedIndex = 0
            Int selectedIndex = 0
            While savedIndex < count
                Int entry = APIConfigurationManager.GetAdapterByIndex(savedIndex)
                options[savedIndex] = JMap.getStr(entry, "name")
                if JMap.getInt(entry, "id") == SelectedSavedAPIAdapterID
                    selectedIndex = savedIndex
                endif
                savedIndex += 1
            EndWhile
            SetMenuDialogOptions(options)
            SetMenuDialogStartIndex(selectedIndex)
            SetMenuDialogDefaultIndex(0)
        endif
        return
    endif

    String[] stateOptions
    String[] numericStateOptions
    String[] actionOptions
    String[] numericActionOptions
    String[] operatorList
    String[] scriptOptions
    String[] functionOptions
    String[] noScript
    String[] existingOperators
    String[] executionModes
    String[] targetTypeOptions

    Int menuIndex
    Int functionMenuIndex
    Int numericCount
    Int booleanCount
    Int i
    Int currentOperator

    ;----------------------------------------------------------------------
    ; API Adapter Target Type
    ;----------------------------------------------------------------------

    if Option == OptionAPIAdapterTargetType

        targetTypeOptions = new String[2]

        targetTypeOptions[0] = "Global"
        targetTypeOptions[1] = "Instance"

        SetMenuDialogOptions(targetTypeOptions)

        SetMenuDialogStartIndex(NewAPIAdapterTargetType)

        SetMenuDialogDefaultIndex(0)

        return

    endif

    ;----------------------------------------------------------------------
    ; Import Rule Selection
    ;----------------------------------------------------------------------

    ;----------------------------------------------------------------------
    ; State menus
    ;----------------------------------------------------------------------

    if Option == OptionBooleanState

        stateOptions = GetRegisteredRuleStateOptions(False, NewBooleanInputType)

        SetMenuDialogOptions(stateOptions)

        SetMenuDialogStartIndex( \
            GetRegisteredRuleStateMenuIndex(NewBooleanStateID) \
        )

        SetMenuDialogDefaultIndex(0)

        return

    endif

    if Option == OptionNumericState

        numericStateOptions = GetRegisteredRuleStateOptions(True, NewNumericInputType)

        SetMenuDialogOptions(numericStateOptions)

        SetMenuDialogStartIndex( \
            GetRegisteredRuleStateMenuIndex(NewNumericStateID) \
        )

        SetMenuDialogDefaultIndex(0)

        return

    endif

    ;----------------------------------------------------------------------
    ; Action menus
    ;----------------------------------------------------------------------

    if CurrentPage == "Boolean Rules" && Option == OptionBooleanAction
        Debug.Trace("[PSF][ActionRouting] OnOptionMenuOpen / Boolean Rules")

        actionOptions = \
            GetActionMenuOptions()

        SetMenuDialogOptions(actionOptions)

        SetMenuDialogStartIndex( \
            GetSafeActionMenuIndex(NewBooleanActionID) \
        )

        SetMenuDialogDefaultIndex(0)

        return

    endif

    if Option == OptionBooleanAPIAction

        actionOptions = \
            GetActionMenuOptions()

        SetMenuDialogOptions(actionOptions)

        SetMenuDialogStartIndex( \
            GetSafeActionMenuIndex(NewBooleanAPIActionID) \
        )

        SetMenuDialogDefaultIndex(0)

        return

    endif

    if CurrentPage == "Numeric Rules" && Option == OptionNumericAction
        Debug.Trace("[PSF][ActionRouting] OnOptionMenuOpen / Numeric Rules")

        numericActionOptions = \
            GetActionMenuOptions()

        SetMenuDialogOptions(numericActionOptions)

        SetMenuDialogStartIndex( \
            GetSafeActionMenuIndex(NewNumericActionID) \
        )

        SetMenuDialogDefaultIndex(0)

        return

    endif

    ;----------------------------------------------------------------------
    ; Numeric operator
    ;----------------------------------------------------------------------

    if Option == OptionNumericOperator

        operatorList = new String[9]

        operatorList[0] = ">"
        operatorList[1] = ">="
        operatorList[2] = "<"
        operatorList[3] = "<="
        operatorList[4] = "=="
        operatorList[5] = "!="
        operatorList[6] = "Value increased"
        operatorList[7] = "Value decreased"
        operatorList[8] = "Value changed"

        SetMenuDialogOptions(operatorList)

        SetMenuDialogStartIndex( \
            NewNumericOperator \
        )

        SetMenuDialogDefaultIndex(0)

        return

    endif

    ;----------------------------------------------------------------------
    ; New-rule execution modes
    ;----------------------------------------------------------------------

    if Option == OptionBooleanExecutionMode

        executionModes = new String[2]

        executionModes[0] = "Once"
        executionModes[1] = "Recurring"

        SetMenuDialogOptions(executionModes)

        SetMenuDialogStartIndex( \
            NewBooleanExecutionMode \
        )

        SetMenuDialogDefaultIndex(0)

        return

    endif

    if Option == OptionBooleanAPIExecutionMode

        executionModes = new String[2]

        executionModes[0] = "Once"
        executionModes[1] = "Recurring"

        SetMenuDialogOptions(executionModes)

        SetMenuDialogStartIndex( \
            NewBooleanAPIExecutionMode \
        )

        SetMenuDialogDefaultIndex(0)

        return

    endif

    if Option == OptionNumericExecutionMode

        executionModes = new String[2]

        executionModes[0] = "Once"
        executionModes[1] = "Recurring"

        SetMenuDialogOptions(executionModes)

        SetMenuDialogStartIndex( \
            NewNumericExecutionMode \
        )

        SetMenuDialogDefaultIndex(0)

        return

    endif

    ;----------------------------------------------------------------------
    ; API script
    ;----------------------------------------------------------------------

    if Option == OptionBooleanAPIScript

        scriptOptions = \
            GetAPIScriptMenuOptions()

        SetMenuDialogOptions(scriptOptions)

        menuIndex = scriptOptions.Find(GetSelectedAPIScriptText())

        if menuIndex < 0

            menuIndex = 0

        endif

        SetMenuDialogStartIndex(menuIndex)
        SetMenuDialogDefaultIndex(0)

        return

    endif

    ;----------------------------------------------------------------------
    ; API function
    ;----------------------------------------------------------------------

    if CurrentPage == "API Input Configuration" && Option == OptionAPIInputSearchScope
        SetMenuDialogOptions(GetAPIInputSearchScopeOptions())
        SetMenuDialogStartIndex(GetAPIInputSearchScopeMenuIndex())
        SetMenuDialogDefaultIndex(0)
        return
    endif

    if Option == OptionBooleanAPIFunction

        SetMenuDialogOptions(BuildAPIInputGlobalSearchOptions())
        SetMenuDialogStartIndex(GetAPIInputGlobalSearchMenuIndex())
        SetMenuDialogDefaultIndex(0)

        return

    endif

    if MCMData == None

        return

    endif

    ;----------------------------------------------------------------------
    ; Existing Boolean execution mode
    ;----------------------------------------------------------------------

    booleanCount = \
        MCMData.GetBooleanInstructionCount()

    i = 0

    While i < booleanCount

        if BooleanExecutionModeOptions[i] == Option

            executionModes = new String[2]

            executionModes[0] = "Once"
            executionModes[1] = "Recurring"

            SetMenuDialogOptions(executionModes)

            SetMenuDialogStartIndex( \
                MCMData.GetBooleanInstructionExecutionMode(i) \
            )

            SetMenuDialogDefaultIndex(0)

            return

        endif

        i += 1

    EndWhile

    ;----------------------------------------------------------------------
    ; Existing Numeric execution mode / operator
    ;----------------------------------------------------------------------

    numericCount = \
        MCMData.GetNumericInstructionCount()

    i = 0

    While i < numericCount

        if NumericExecutionModeOptions[i] == Option

            executionModes = new String[2]

            executionModes[0] = "Once"
            executionModes[1] = "Recurring"

            SetMenuDialogOptions(executionModes)

            SetMenuDialogStartIndex( \
                MCMData.GetNumericInstructionExecutionMode(i) \
            )

            SetMenuDialogDefaultIndex(0)

            return

        endif

        if NumericOperatorOptions[i] == Option

            existingOperators = new String[9]

            existingOperators[0] = ">"
            existingOperators[1] = ">="
            existingOperators[2] = "<"
            existingOperators[3] = "<="
            existingOperators[4] = "=="
            existingOperators[5] = "!="
            existingOperators[6] = "Value increased"
            existingOperators[7] = "Value decreased"
            existingOperators[8] = "Value changed"

            currentOperator = \
                MCMData.GetNumericInstructionOperator(i)

            SetMenuDialogOptions(existingOperators)

            SetMenuDialogStartIndex(currentOperator)

            SetMenuDialogDefaultIndex(0)

            return

        endif

        i += 1

    EndWhile

EndEvent


;==============================================================================
; MENU ACCEPT
;==============================================================================

Event OnOptionMenuAccept(Int Option, Int Index)

    if CurrentPage == "Key Input Configuration"

        if Option == OptionKeyInputSelection
            LoadKeyInputEditor(Index - 1)
            ForcePageReset()
        elseif Option == OptionKeyInputMode
            if Index >= 0 && Index <= 1
                KeyInputEditorMode = Index
                ForcePageReset()
            endif
        endif

        return

    endif



    if CurrentPage == "API Input Configuration"
        if OptionAPIAdapterTriggerMode >= 0 && Option == OptionAPIAdapterTriggerMode
            if Index >= 0 && Index <= 1
                NewAPIAdapterTriggerMode = Index
                ForcePageReset()
            endif
            return
        elseif OptionAPIAdapterTriggerEdge >= 0 && Option == OptionAPIAdapterTriggerEdge
            if Index >= 0 && Index <= 2
                NewAPIAdapterTriggerEdge = Index
                SetMenuOptionValue(Option, GetAPITriggerEdgeText(Index))
            endif
            return
        endif
    endif

    if OptionImportRuleSelection >= 0 && Option == OptionImportRuleSelection && (CurrentPage == "Boolean Rules" || CurrentPage == "Numeric Rules")
        AcceptStandaloneImportMenu(Option, Index, CurrentPage == "Numeric Rules")
        return
    endif
    if CurrentPage == "API Input Configuration" && Option == OptionAPIAdapterPriority
        if Index >= 0 && Index <= 2
            ; Apply a preset only when the user changes priority.
            ; Loading an adapter restores its saved interval separately.
            if Index != NewAPIAdapterPriority
                if Index == 2
                    NewAPIAdapterInterval = "0.1"
                elseif Index == 0
                    NewAPIAdapterInterval = "2.0"
                else
                    NewAPIAdapterInterval = "0.5"
                endif
                if OptionAPIAdapterInterval >= 0
                    SetInputOptionValue(OptionAPIAdapterInterval, NewAPIAdapterInterval)
                endif
            endif
            NewAPIAdapterPriority = Index
            SetMenuOptionValue(Option, GetAPIPollingPriorityText(Index))
        endif
        return
    endif
    if HandleAPIActionCatalogueMenuAccept(Option, Index)
        return
    endif
    if HandleAPIInputCatalogueMenuAccept(Option, Index)
        return
    endif


    if CurrentPage == "API Input Configuration"

        if Option == OptionBooleanAPIScriptCategory

            BooleanAPIScriptCategory = GetAPICategoryFromMenuIndex(Index)
            BooleanAPIScriptSearch = ""
            RC2ResetScriptPage(False)

            ForcePageReset()
            return

        endif

    elseif CurrentPage == "API Action Configuration"

        if Option == OptionAPIActionScriptCategory

            APIActionScriptCategory = GetAPICategoryFromMenuIndex(Index)
            APIActionScriptSearch = ""
            RC2ResetScriptPage(True)

            ForcePageReset()
            return

        endif

    endif


    ; Dedicated Rule Input Selection

    if CurrentPage == "Boolean Rules"
        if Option == OptionBooleanActionType
            NewBooleanActionType = Index
            ForcePageReset()
            return
        elseif Option == OptionBooleanAction
            if NewBooleanActionType == 1
                NewBooleanSavedActionID = RuleSavedActionID(Index)
                SetMenuOptionValue(Option, GetActionText(NewBooleanSavedActionID))
            else
                NewBooleanActionID = GetActionIDFromMenuIndex(Index)
                SetMenuOptionValue(Option, GetActionText(NewBooleanActionID))
            endif
            return
        elseif Option == OptionBooleanInputType
            if Index >= 0 && Index <= 2

                if NewBooleanInputType != Index
                    NewBooleanStateID = -1
                    NewBooleanNamespace = ""
                    NewBooleanAPIInputID = -1
                endif

                NewBooleanInputType = Index
                ForcePageReset()
            endif
            return
        elseif Option == OptionBooleanAPIInput
            NewBooleanAPIInputID = GetRuleAPIInputIDByIndex(Index, False)
            SetMenuOptionValue(Option, GetRuleAPIInputName(NewBooleanAPIInputID))
            return
        endif
    elseif CurrentPage == "Numeric Rules"
        if Option == OptionNumericActionType
            NewNumericActionType = Index
            ForcePageReset()
            return
        elseif Option == OptionNumericAction
            if NewNumericActionType == 1
                NewNumericSavedActionID = RuleSavedActionID(Index)
                SetMenuOptionValue(Option, GetActionText(NewNumericSavedActionID))
            else
                NewNumericActionID = GetActionIDFromMenuIndex(Index)
                SetMenuOptionValue(Option, GetActionText(NewNumericActionID))
            endif
            return
        elseif Option == OptionNumericInputType
            if Index == 0 || Index == 1
                NewNumericInputType = Index
                ForcePageReset()
            endif
            return
        elseif Option == OptionNumericAPIInput
            NewNumericAPIInputID = GetRuleAPIInputIDByIndex(Index, True)
            SetMenuOptionValue(Option, GetRuleAPIInputName(NewNumericAPIInputID))
            return
        endif
    endif


    ; API ACTION MENU HANDLING

    if CurrentPage == "API Action Configuration"

        if Option == OptionAPIActionSavedSelection
            if EnsureAPIActionConfigurationReady()
                Int savedEntry = APIActionConfigurationManager.GetActionByIndex(Index)
                if savedEntry > 0
                    SelectedSavedAPIActionID = JMap.getInt(savedEntry, "id", -1)
                    SetMenuOptionValue(Option, GetSavedAPIActionName())
                endif
            endif
            return
        endif


        Int apiActionActualIndex
        Int apiActionCatalogueObject

        Int apiActionReferenceSlot = GetAPIActionArgumentOptionIndex(Option)

        if apiActionReferenceSlot >= 0

            if APIManager == None || APIActionSelectedFunctionObject <= 0
                return
            endif

            Int apiActionRefParameter = APIManager.GetParameterByIndex(APIActionSelectedFunctionObject, apiActionReferenceSlot)

            if apiActionRefParameter <= 0
                return
            endif

            String apiActionRefType = APIManager.GetParameterType(apiActionRefParameter)

            if apiActionRefType == "Actor" || apiActionRefType == "ObjectReference"

                if Index < 0 || Index > 4
                    return
                endif

                EnsureAPIActionReferenceArrays()

                ObjectReference selectedRef = None

                if Index == 3

                    selectedRef = Game.GetCurrentCrosshairRef()

                    if selectedRef == None
                        Debug.Notification("[PSF] No crosshair reference found")
                        return
                    endif

                    if apiActionRefType == "Actor"

                        Actor selectedActor = selectedRef as Actor

                        if selectedActor == None
                            Debug.Notification("[PSF] Reference must be an Actor")
                            return
                        endif

                    endif

                endif

                APIActionArgumentReferences[apiActionReferenceSlot] = selectedRef

                APIActionArgumentReferenceModes[apiActionReferenceSlot] = Index

                SetMenuOptionValue(Option, GetAPIActionReferenceArgumentLabel(apiActionReferenceSlot))

                return

            endif

        endif

        if Option == OptionAPIActionScript

            if APIManager == None
                return
            endif

            if RC2NavigateScriptPage(Index, True)
                return
            endif
            apiActionActualIndex = GetAPIActionScriptIndexFromMenuIndex(Index)

            if apiActionActualIndex < 0
                return
            endif

            apiActionCatalogueObject = APIManager.GetScriptByIndex(apiActionActualIndex)

            if apiActionCatalogueObject <= 0
                return
            endif

            APIActionSelectedScriptIndex = apiActionActualIndex

            ; Restrict search to the manually selected script.
            APIActionSearchScope = apiActionActualIndex

            if APIActionSearchResults > 0
                JValue.release(APIActionSearchResults)
                APIActionSearchResults = 0
            endif
            APIActionSelectedScriptObject = apiActionCatalogueObject
            NewAPIActionTargetReference = None
            APIActionSpellSearch = ""
            APIActionSelectedSpellLabel = ""
            APIActionSelectedSpellPlugin = ""
            APIActionSelectedSpellLocalFormID = ""

            APIActionSelectedFunctionIndex = -1
            APIActionSelectedFunctionObject = 0
            APIActionFunctionSearch = ""

            APIActionArgumentCount = 0
            APIActionArgumentFunctionObject = 0

            SetMenuOptionValue(Option, GetSelectedAPIActionScriptText())

            ForcePageReset()

        elseif Option == OptionAPIActionSearchScope

            if APIManager == None
                return
            endif

            if !APIManager.IsReady()
                return
            endif

            if Index < 0 || Index > 1
                return
            endif
            if Index == 1
                if APIActionSelectedScriptIndex < 0 || APIActionSelectedScriptObject <= 0
                    return
                endif
                APIActionSearchScope = APIActionSelectedScriptIndex
            else
                APIActionSearchScope = -1
            endif

            if APIActionSearchResults > 0
                JValue.release(APIActionSearchResults)
                APIActionSearchResults = 0
            endif

            ForcePageReset()
            return

        elseif Option == OptionAPIActionFunction

            if APIManager == None
                return
            endif

            if !APIManager.IsReady()
                return
            endif

            Int actionSearchEntry = GetAPIActionGlobalSearchEntry(Index)

            if actionSearchEntry <= 0
                return
            endif

            Int actionSearchScriptIndex = JMap.getInt(actionSearchEntry, "scriptIndex", -1)
            Int actionSearchScriptObject = JMap.getInt(actionSearchEntry, "scriptObject", 0)

            apiActionActualIndex = JMap.getInt(actionSearchEntry, "functionIndex", -1)
            apiActionCatalogueObject = JMap.getInt(actionSearchEntry, "functionObject", 0)

            if actionSearchScriptIndex < 0 || actionSearchScriptObject <= 0
                return
            endif

            if apiActionActualIndex < 0 || apiActionCatalogueObject <= 0
                return
            endif

            if APIManager.GetScriptByIndex(actionSearchScriptIndex) != actionSearchScriptObject
                return
            endif

            if APIManager.GetFunctionByIndex(actionSearchScriptObject, apiActionActualIndex) != apiActionCatalogueObject
                return
            endif

            if APIActionSelectedScriptObject != actionSearchScriptObject

                NewAPIActionTargetReference = None
                APIActionSpellSearch = ""
                APIActionSelectedSpellLabel = ""
                APIActionSelectedSpellPlugin = ""
                APIActionSelectedSpellLocalFormID = ""

            endif

            ResetAPIActionReferenceArguments()

            APIActionSelectedScriptIndex = actionSearchScriptIndex
            APIActionSelectedScriptObject = actionSearchScriptObject

            APIActionSelectedFunctionIndex = apiActionActualIndex
            APIActionSelectedFunctionObject = apiActionCatalogueObject

            ; Automatically configure invocation type from API metadata.
            if APIManager.IsFunctionGlobal(APIActionSelectedFunctionObject)
                NewAPIActionTargetType = 0
                NewAPIActionTargetReference = None
                APIActionSpellSearch = ""
                APIActionSelectedSpellLabel = ""
                APIActionSelectedSpellPlugin = ""
                APIActionSelectedSpellLocalFormID = ""
            else
                NewAPIActionTargetType = 1
            endif

            APIActionArgumentCount = 0
            APIActionArgumentFunctionObject = 0

            SetMenuOptionValue(Option, GetSelectedAPIActionFunctionText())

            ForcePageReset()

        elseif Option == OptionAPIActionTargetReference

            if NewAPIActionTargetType != 1
                return
            endif

            if GetSelectedAPIActionScriptText() == "Spell"

                if APIManager == None
                    return
                endif

                Int apiActionSpellIndex = GetAPISpellIndexFromMenuIndex(Index, APIActionSpellSearch)

                if apiActionSpellIndex < 0
                    return
                endif

                Int apiActionSpellObject = APIManager.GetSpellByIndex(apiActionSpellIndex)

                if apiActionSpellObject <= 0
                    return
                endif

                Spell apiActionResolvedSpell = ResolveAPICatalogueSpell(apiActionSpellObject)

                if apiActionResolvedSpell == None
                    Debug.Notification("[PSF] Unable to resolve selected spell")
                    return
                endif

                NewAPIActionTargetReference = apiActionResolvedSpell

                APIActionSelectedSpellLabel = GetAPISpellMenuLabel(apiActionSpellObject)
                APIActionSelectedSpellPlugin = APIManager.GetSpellPlugin(apiActionSpellObject)
                APIActionSelectedSpellLocalFormID = APIManager.GetSpellLocalFormID(apiActionSpellObject)

                SetMenuOptionValue(Option, APIActionSelectedSpellLabel)

                Debug.Notification("[PSF] Spell selected: " + APIActionSelectedSpellLabel)

                return

            endif

            ObjectReference apiActionTarget

            if Index == 0

                apiActionTarget = Game.GetPlayer()

            elseif Index == 1

                apiActionTarget = Game.GetCurrentCrosshairRef()

            else

                return

            endif

            if apiActionTarget == None
                Debug.Notification("[PSF] No valid reference target found")
                return
            endif

            if GetSelectedAPIActionScriptText() == "Actor"
                if (apiActionTarget as Actor) == None
                    Debug.Notification("[PSF] Select a valid Actor target")
                    return
                endif
            elseif GetSelectedAPIActionScriptText() != "ObjectReference"
                Debug.Notification("[PSF] Unsupported reference target type")
                return
            endif

            NewAPIActionTargetReference = apiActionTarget

            SetMenuOptionValue(Option, GetAPIActionTargetDisplayName())

            Debug.Notification("[PSF] API Action target selected: " + GetAPIActionTargetDisplayName())

        elseif Option == OptionAPIActionTargetType

            if Index < 0 || Index > 1
                return
            endif

            NewAPIActionTargetType = Index

            if Index == 0

                NewAPIActionTargetReference = None
                APIActionSpellSearch = ""
                APIActionSelectedSpellLabel = ""
                APIActionSelectedSpellPlugin = ""
                APIActionSelectedSpellLocalFormID = ""
                SetMenuOptionValue(Option, "Global")

            else

                SetMenuOptionValue(Option, "Instance")

            endif

            ForcePageReset()

        endif

        return

    endif


    if Option == OptionAPIAdapterSavedSelection && APIConfigurationManager != None
        Int entry = APIConfigurationManager.GetAdapterByIndex(Index)
        if entry
            SelectedSavedAPIAdapterID = JMap.getInt(entry, "id")
            ForcePageReset()
        endif
        return
    endif

    Int actualScriptIndex
    Int actualFunctionIndex
    Int numericCount
    Int booleanCount
    Int i
    Int ruleID
    Bool result

    ;----------------------------------------------------------------------
    ; API Adapter Target Type
    ;----------------------------------------------------------------------

    if Option == OptionAPIAdapterTargetType

        if Index < 0 || Index > 1
            return
        endif

        NewAPIAdapterTargetType = Index

        if NewAPIAdapterTargetType == 0

            SetMenuOptionValue(Option, "Global")

        else

            SetMenuOptionValue(Option, "Instance")

        endif

        Debug.Trace( \
            "[PSF] MCM: API Adapter target type selected = " + \
            NewAPIAdapterTargetType \
        )

        ForcePageReset()

        ForcePageReset()

        return

    endif

    ;----------------------------------------------------------------------
    ; Import Rule Selection
    ;----------------------------------------------------------------------

    ;----------------------------------------------------------------------
    ; States
    ;----------------------------------------------------------------------

    if Option == OptionBooleanState

        NewBooleanStateID = GetRegisteredRuleStateID(Index)

        if NewBooleanStateID >= 0

            NewBooleanNamespace = \
                GetNamespaceByStateID( \
                    NewBooleanStateID \
                )

            SetMenuOptionValue( \
                Option, \
                GetStateText(NewBooleanStateID) \
            )

            ForcePageReset()

        endif

        return

    endif

    if Option == OptionNumericState

        NewNumericStateID = GetRegisteredRuleStateID(Index)

        if NewNumericStateID >= 0

            NewNumericNamespace = \
                GetNamespaceByStateID( \
                    NewNumericStateID \
                )

            SetMenuOptionValue( \
                Option, \
                GetStateText(NewNumericStateID) \
            )

            ForcePageReset()

        endif

        return

    endif

    ;----------------------------------------------------------------------
    ; Actions
    ;----------------------------------------------------------------------

    if CurrentPage == "Boolean Rules" && Option == OptionBooleanAction
        Debug.Trace("[PSF][ActionRouting] OnOptionMenuAccept / Boolean Rules")

        if GetActionIDFromMenuIndex(Index) < 0
            return
        endif

        NewBooleanActionID = \
            GetActionIDFromMenuIndex(Index)

        SetMenuOptionValue( \
            Option, \
            GetActionText(NewBooleanActionID) \
        )

        return

    endif

    if Option == OptionBooleanAPIAction

        if GetActionIDFromMenuIndex(Index) < 0
            return
        endif

        NewBooleanAPIActionID = \
            GetActionIDFromMenuIndex(Index)

        SetMenuOptionValue( \
            Option, \
            GetActionText(NewBooleanAPIActionID) \
        )

        return

    endif

    if CurrentPage == "Numeric Rules" && Option == OptionNumericAction
        Debug.Trace("[PSF][ActionRouting] OnOptionMenuAccept / Numeric Rules")

        if GetActionIDFromMenuIndex(Index) < 0
            return
        endif

        NewNumericActionID = \
            GetActionIDFromMenuIndex(Index)

        SetMenuOptionValue( \
            Option, \
            GetActionText(NewNumericActionID) \
        )

        return

    endif

    ;----------------------------------------------------------------------
    ; Numeric operator
    ;----------------------------------------------------------------------

    if Option == OptionNumericOperator

        if Index < 0 || Index > 8
            return
        endif
        NewNumericOperator = Index
        if Index >= 6
            NewNumericExecutionMode = 0
            NewNumericExecutionInterval = 0.0
            NewNumericThreshold = 0.0
        endif
        ForcePageReset()
        return

    endif

    ;----------------------------------------------------------------------
    ; New-rule execution modes
    ;----------------------------------------------------------------------

    if Option == OptionBooleanExecutionMode

        NewBooleanExecutionMode = Index

        if NewBooleanExecutionMode == 1

            if NewBooleanExecutionInterval <= 0.0

                NewBooleanExecutionInterval = 5.0

            endif

        endif

        SetMenuOptionValue( \
            Option, \
            GetExecutionModeText( \
                NewBooleanExecutionMode \
            ) \
        )

        ForcePageReset()

        return

    endif

    if Option == OptionBooleanAPIExecutionMode

        NewBooleanAPIExecutionMode = Index

        if NewBooleanAPIExecutionMode == 1

            if NewBooleanAPIExecutionInterval <= 0.0

                NewBooleanAPIExecutionInterval = 5.0

            endif

        endif

        SetMenuOptionValue( \
            Option, \
            GetExecutionModeText( \
                NewBooleanAPIExecutionMode \
            ) \
        )

        ForcePageReset()

        return

    endif

    if Option == OptionNumericExecutionMode

        NewNumericExecutionMode = Index

        if NewNumericExecutionMode == 1

            if NewNumericExecutionInterval <= 0.0

                NewNumericExecutionInterval = 5.0

            endif

        endif

        SetMenuOptionValue( \
            Option, \
            GetExecutionModeText( \
                NewNumericExecutionMode \
            ) \
        )

        ForcePageReset()

        return

    endif

    ;----------------------------------------------------------------------
    ; API script
    ;----------------------------------------------------------------------

    if Option == OptionBooleanAPIScript

        if APIManager == None

            return

        endif

        if RC2NavigateScriptPage(Index, False)
            return
        endif
        actualScriptIndex = \
            GetAPIScriptIndexFromMenuIndex(Index)

        if actualScriptIndex < 0

            Debug.Trace( \
                "[PSF API] ERROR: Invalid API script menu selection." \
            )

            return

        endif

        BooleanAPISelectedScriptIndex = \
            actualScriptIndex

        ; Restrict function search to the manually selected script.
        APIInputSearchScope = actualScriptIndex

        if APIInputSearchResults > 0
            JValue.release(APIInputSearchResults)
            APIInputSearchResults = 0
        endif

        BooleanAPISelectedScriptObject = \
            APIManager.GetScriptByIndex( \
                actualScriptIndex \
            )

        BooleanAPISelectedFunctionIndex = -1
        BooleanAPISelectedFunctionObject = 0
        BooleanAPIFunctionSearch = ""

        SetMenuOptionValue( \
            Option, \
            APIManager.GetScriptName( \
                BooleanAPISelectedScriptObject \
            ) \
        )

        ForcePageReset()

        return

    endif

    ;----------------------------------------------------------------------
    ; API function
    ;----------------------------------------------------------------------

    if CurrentPage == "API Input Configuration" && Option == OptionAPIInputSearchScope

        if Index < 0
            return
        endif

        if APIManager == None
            return
        endif

        if Index > 1
            return
        endif
        if Index == 1
            if BooleanAPISelectedScriptIndex < 0 || BooleanAPISelectedScriptObject <= 0
                return
            endif
            APIInputSearchScope = BooleanAPISelectedScriptIndex
        else
            APIInputSearchScope = -1
        endif

        if APIInputSearchResults > 0
            JValue.release(APIInputSearchResults)
            APIInputSearchResults = 0
        endif

        ForcePageReset()
        return

    endif

    if Option == OptionBooleanAPIFunction

        if APIManager == None
            return
        endif

        Int globalSearchEntry = GetAPIInputGlobalSearchEntry(Index)

        if globalSearchEntry <= 0
            return
        endif

        Int resolvedScriptIndex = JMap.getInt(globalSearchEntry, "scriptIndex", -1)
        Int resolvedScriptObject = JMap.getInt(globalSearchEntry, "scriptObject", 0)
        Int resolvedFunctionIndex = JMap.getInt(globalSearchEntry, "functionIndex", -1)
        Int resolvedFunctionObject = JMap.getInt(globalSearchEntry, "functionObject", 0)

        if resolvedScriptIndex < 0 || resolvedFunctionIndex < 0
            return
        endif

        if resolvedScriptObject <= 0 || resolvedFunctionObject <= 0
            return
        endif

        if APIManager.GetScriptByIndex(resolvedScriptIndex) != resolvedScriptObject
            return
        endif

        if APIManager.GetFunctionByIndex(resolvedScriptObject, resolvedFunctionIndex) != resolvedFunctionObject
            return
        endif

        ResetAPIAdapterArguments()

        BooleanAPISelectedScriptIndex = resolvedScriptIndex
        BooleanAPISelectedScriptObject = resolvedScriptObject

        BooleanAPISelectedFunctionIndex = resolvedFunctionIndex
        BooleanAPISelectedFunctionObject = resolvedFunctionObject

        ; Configure invocation from API metadata.

        if APIManager.IsFunctionGlobal(resolvedFunctionObject)

            NewAPIAdapterTargetType = 0
            NewAPIAdapterTargetReference = None

        else

            NewAPIAdapterTargetType = 1

        endif

        APIInputLastResult = "Not tested"
        APIInputTestStatus = "IDLE"

        ForcePageReset()

        return

    endif

    if MCMData == None

        return

    endif

    ;----------------------------------------------------------------------
    ; Existing Boolean execution mode
    ;----------------------------------------------------------------------

    booleanCount = \
        MCMData.GetBooleanInstructionCount()

    i = 0

    While i < booleanCount

        ruleID = \
            MCMData.GetBooleanInstructionRuleID(i)

        if BooleanExecutionModeOptions[i] == Option

            result = \
                MCMData.SetBooleanInstructionExecutionMode( \
                    i, \
                    Index \
                )

            if result

                if RuleManager != None

                    RuleManager.ResetBooleanRuleExecutionState(i)

                endif

                SetMenuOptionValue( \
                    Option, \
                    GetExecutionModeText(Index) \
                )

                ForcePageReset()

            endif

            return

        endif

        i += 1

    EndWhile

    ;----------------------------------------------------------------------
    ; Existing Numeric execution mode / operator
    ;----------------------------------------------------------------------

    numericCount = \
        MCMData.GetNumericInstructionCount()

    i = 0

    While i < numericCount

        ruleID = \
            MCMData.GetNumericInstructionRuleID(i)

        if NumericExecutionModeOptions[i] == Option

            result = \
                MCMData.SetNumericInstructionExecutionMode( \
                    i, \
                    Index \
                )

            if result

                if RuleManager != None

                    RuleManager.ResetNumericRuleExecutionState(i)

                endif

                SetMenuOptionValue( \
                    Option, \
                    GetExecutionModeText(Index) \
                )

                ForcePageReset()

            endif

            return

        endif

        if NumericOperatorOptions[i] == Option

            result = \
                RuleEditor.SetNumericOperator( \
                    i, \
                    Index \
                )

            if result

                if RuleManager != None
                    RuleManager.ResetNumericRuleExecutionState(i)
                endif

                SetMenuOptionValue( \
                    Option, \
                    GetOperatorText(Index) \
                )

                ForcePageReset()

            endif

            return

        endif

        i += 1

    EndWhile

EndEvent


;==============================================================================
; API FUNCTION MENU OPTIONS
;==============================================================================

String[] Function GetAPIFunctionMenuOptions(Int aiScriptObject)

    String[] options
    Int functionCount
    Int i
    Int outputIndex
    Int functionObject
    String functionName

    options = new String[64]

    if APIManager == None

        options[0] = \
            "API Manager unavailable"

        return options

    endif

    if !APIManager.IsReady()

        options[0] = \
            "API Catalogue not ready"

        return options

    endif

    if aiScriptObject <= 0

        options[0] = \
            "Select a script"

        return options

    endif

    functionCount = \
        APIManager.GetFunctionCount(aiScriptObject)

    if functionCount <= 0

        options[0] = \
            "No functions found"

        return options

    endif


    i = 0
    outputIndex = 0

    While i < functionCount

        if outputIndex >= 64

            return options

        endif

        functionObject = \
            APIManager.GetFunctionByIndex( \
                aiScriptObject, \
                i \
            )

        if functionObject > 0

            functionName = \
                APIManager.GetFunctionName( \
                    functionObject \
                )


            if functionName != ""

                if BooleanAPIFunctionSearch == ""

                    options[outputIndex] = \
                        functionName

                    outputIndex += 1

                elseif StringUtil.Find( \
                    functionName, \
                    BooleanAPIFunctionSearch \
                ) >= 0

                    options[outputIndex] = \
                        functionName

                    outputIndex += 1

                endif

            endif

        endif

        i += 1

    EndWhile


    if outputIndex == 0

        options[0] = \
            "No matching functions"

    endif

    return options

EndFunction


;==============================================================================
; SELECTED API SCRIPT MENU INDEX
;==============================================================================

Int Function GetSelectedAPIScriptMenuIndex()

    if BooleanAPISelectedScriptObject <= 0 || APIManager == None
        return 0
    endif

    String[] options = BuildFilteredAPIScriptOptions(BooleanAPIScriptSearch, BooleanAPIScriptCategory)
    if options == None
        return 0
    endif
    String selectedName = APIManager.GetScriptName(BooleanAPISelectedScriptObject)

    Int index = options.Find(selectedName)

    if index < 0
        return 0
    endif

    return index

EndFunction


;==============================================================================
; API FUNCTION INDEX FROM MENU INDEX
;==============================================================================

Int Function GetAPIFunctionIndexFromMenuIndex( \
    Int aiScriptObject, \
    Int aiMenuIndex \
)

    Int functionCount
    Int menuIndex
    Int i
    Int functionObject
    String functionName

    if APIManager == None

        return -1

    endif

    if !APIManager.IsReady()

        return -1

    endif

    if aiScriptObject <= 0

        return -1

    endif

    if aiMenuIndex < 0

        return -1

    endif

    if aiMenuIndex >= 64

        return -1

    endif

    functionCount = \
        APIManager.GetFunctionCount( \
            aiScriptObject \
        )

    if functionCount <= 0

        return -1

    endif

    menuIndex = 0
    i = 0

    While i < functionCount

        functionObject = \
            APIManager.GetFunctionByIndex( \
                aiScriptObject, \
                i \
            )

        if functionObject > 0

            functionName = \
                APIManager.GetFunctionName( \
                    functionObject \
                )

            if functionName != ""

                if BooleanAPIFunctionSearch == ""

                    if menuIndex == aiMenuIndex

                        return i

                    endif

                    menuIndex += 1

                elseif StringUtil.Find( \
                    functionName, \
                    BooleanAPIFunctionSearch \
                ) >= 0

                    if menuIndex == aiMenuIndex

                        return i

                    endif

                    menuIndex += 1

                endif

            endif

        endif

        if menuIndex >= 64

            return -1

        endif

        i += 1

    EndWhile

    return -1

EndFunction


;==============================================================================
; SELECTED API FUNCTION MENU INDEX
;==============================================================================

Int Function GetSelectedAPIFunctionMenuIndex()

    String selectedName
    Int functionCount
    Int i
    Int functionObject
    String functionName
    Int menuIndex

    if BooleanAPISelectedFunctionObject <= 0

        return 0

    endif

    if APIManager == None

        return 0

    endif

    selectedName = \
        APIManager.GetFunctionName( \
            BooleanAPISelectedFunctionObject \
        )

    if BooleanAPISelectedScriptObject <= 0

        return 0

    endif

    functionCount = \
        APIManager.GetFunctionCount( \
            BooleanAPISelectedScriptObject \
        )

    menuIndex = 0
    i = 0

    While i < functionCount

        functionObject = \
            APIManager.GetFunctionByIndex( \
                BooleanAPISelectedScriptObject, \
                i \
            )

        if functionObject > 0

            functionName = \
                APIManager.GetFunctionName(functionObject)

            if functionName != ""

                if BooleanAPIFunctionSearch == ""

                    if functionName == selectedName

                        return menuIndex

                    endif

                    menuIndex += 1

                elseif StringUtil.Find( \
                    functionName, \
                    BooleanAPIFunctionSearch \
                ) >= 0

                    if functionName == selectedName

                        return menuIndex

                    endif

                    menuIndex += 1

                endif

            endif

        endif

        if menuIndex >= 64

            return 0

        endif

        i += 1

    EndWhile

    return 0

EndFunction


;==============================================================================
; INPUT OPEN
;==============================================================================

Event OnOptionInputOpen(Int Option)

    if CurrentPage == "Boolean Rules"
        if OptionNewBooleanRuleName >= 0 && Option == OptionNewBooleanRuleName
            SetInputDialogStartText(NewBooleanRuleName)
            return
        endif
    elseif CurrentPage == "Numeric Rules"
        if OptionNewNumericRuleName >= 0 && Option == OptionNewNumericRuleName
            SetInputDialogStartText(NewNumericRuleName)
            return
        endif
    endif


    if CurrentPage == "Key Input Configuration"

        if Option == OptionKeyInputName
            SetInputDialogStartText(KeyInputEditorName)
        endif

        return

    endif


    if HandleAPIActionCatalogueInputOpen(Option)
        return
    endif
    if HandleAPIInputCatalogueInputOpen(Option)
        return
    endif


    ; API ACTION INPUT HANDLING

    if CurrentPage == "API Action Configuration"

        if Option == OptionAPIActionSpellSearch
            SetInputDialogStartText(APIActionSpellSearch)

        elseif Option == OptionAPIActionScriptSearch
            SetInputDialogStartText(APIActionScriptSearch)

        elseif Option == OptionAPIActionFunctionSearch
            SetInputDialogStartText(APIActionFunctionSearch)

        elseif Option == OptionAPIActionName
            SetInputDialogStartText(NewAPIActionName)
        else
            Int apiActionInputIndex = GetAPIActionArgumentOptionIndex(Option)

            if apiActionInputIndex >= 0
                SetInputDialogStartText(APIActionArgumentValues[apiActionInputIndex])
            endif
        endif

        return

    endif


    Int argumentIndex = GetAPIArgumentOptionIndex(Option)
    if argumentIndex >= 0
        SetInputDialogStartText(APIArgumentValues[argumentIndex])
        return
    endif
    if Option == OptionAPIAdapterName
        SetInputDialogStartText(NewAPIAdapterName)
        return
    endif
    if Option == OptionAPIAdapterInterval
        SetInputDialogStartText(NewAPIAdapterInterval)
        return
    endif

    Int numericCount
    Int booleanCount
    Int i
    String currentText
    String currentBooleanText

    ;----------------------------------------------------------------------
    ; Boolean rule search
    ;----------------------------------------------------------------------

    if Option == OptionBooleanRuleSearch

        SetInputDialogStartText( \
            BooleanRuleSearch \
        )

        return

    endif

    ;----------------------------------------------------------------------
    ; API script search
    ;----------------------------------------------------------------------

    if Option == OptionBooleanAPIScriptSearch

        SetInputDialogStartText( \
            BooleanAPIScriptSearch \
        )

        return

    endif

    ;----------------------------------------------------------------------
    ; API function search
    ;----------------------------------------------------------------------

    if Option == OptionBooleanAPIFunctionSearch

        SetInputDialogStartText( \
            BooleanAPIFunctionSearch \
        )

        return

    endif

    ;----------------------------------------------------------------------
    ; New PSF / Adapter message
    ;----------------------------------------------------------------------

    if Option == OptionBooleanAdapterMessage

        SetInputDialogStartText( \
            NewBooleanAdapterMessage \
        )

        return

    endif

    ;----------------------------------------------------------------------
    ; New Numeric message
    ;----------------------------------------------------------------------

    if Option == OptionNumericMessage

        SetInputDialogStartText( \
            NewNumericMessage \
        )

        return

    endif

    ;----------------------------------------------------------------------
    ; New API message
    ;----------------------------------------------------------------------

    if Option == OptionBooleanAPIMessage

        SetInputDialogStartText( \
            NewBooleanAPIMessage \
        )

        return

    endif

    if MCMData == None

        return

    endif

    ;----------------------------------------------------------------------
    ; Existing Numeric messages
    ;----------------------------------------------------------------------

    numericCount = \
        MCMData.GetNumericInstructionCount()

    i = 0

    While i < numericCount

        if CurrentPage == "Numeric Rules"
            if NumericRuleNameOptions[i] >= 0 && NumericRuleNameOptions[i] == Option
                SetInputDialogStartText(MCMData.GetNumericInstructionRuleName(i))
                return
            endif
        endif

        if NumericMessageOptions[i] == Option

            currentText = \
                MCMData.GetNumericInstructionMessage(i)

            SetInputDialogStartText( \
                currentText \
            )

            return

        endif

        i += 1

    EndWhile

    ;----------------------------------------------------------------------
    ; Existing Boolean messages
    ;----------------------------------------------------------------------

    booleanCount = \
        MCMData.GetBooleanInstructionCount()

    i = 0

    While i < booleanCount

        if CurrentPage == "Boolean Rules"
            if BooleanRuleNameOptions[i] >= 0 && BooleanRuleNameOptions[i] == Option
                SetInputDialogStartText(MCMData.GetBooleanInstructionRuleName(i))
                return
            endif
        endif

        if BooleanMessageOptions[i] == Option

            currentBooleanText = \
                MCMData.GetBooleanInstructionMessage(i)

            SetInputDialogStartText( \
                currentBooleanText \
            )

            return

        endif

        i += 1

    EndWhile

EndEvent




;==============================================================================
; INPUT ACCEPT
;==============================================================================

Event OnOptionInputAccept(Int Option, String Value)

    if CurrentPage == "Boolean Rules"
        if OptionNewBooleanRuleName >= 0 && Option == OptionNewBooleanRuleName
            NewBooleanRuleName = Value
            SetInputOptionValue(Option, Value)
            return
        endif
    elseif CurrentPage == "Numeric Rules"
        if OptionNewNumericRuleName >= 0 && Option == OptionNewNumericRuleName
            NewNumericRuleName = Value
            SetInputOptionValue(Option, Value)
            return
        endif
    endif


    if CurrentPage == "Key Input Configuration"

        if Option == OptionKeyInputName
            KeyInputEditorName = Value
            SetInputOptionValue(Option, Value)
        endif

        return

    endif


    if HandleAPIActionCatalogueInputAccept(Option, Value)
        return
    endif
    if HandleAPIInputCatalogueInputAccept(Option, Value)
        return
    endif


    ; API ACTION INPUT HANDLING

    if CurrentPage == "API Action Configuration"

        if Option == OptionAPIActionSpellSearch

            APIActionSpellSearch = Value
            SetInputOptionValue(Option, FormatMCMSearch(Value))

        elseif Option == OptionAPIActionScriptSearch

            APIActionScriptSearch = Value
            RC2ResetScriptPage(True)
            APIActionSearchScope = -1
            NewAPIActionTargetReference = None
            APIActionSpellSearch = ""
            APIActionSelectedSpellLabel = ""
            APIActionSelectedSpellPlugin = ""
            APIActionSelectedSpellLocalFormID = ""

            APIActionSelectedScriptIndex = -1
            APIActionSelectedScriptObject = 0

            APIActionSelectedFunctionIndex = -1
            APIActionSelectedFunctionObject = 0

            APIActionFunctionSearch = ""

            APIActionArgumentCount = 0
            APIActionArgumentFunctionObject = 0

            SetInputOptionValue(Option, FormatMCMSearch(Value))
            ForcePageReset()

        elseif Option == OptionAPIActionFunctionSearch

            APIActionFunctionSearch = Value

            APIActionSelectedFunctionIndex = -1
            APIActionSelectedFunctionObject = 0

            APIActionArgumentCount = 0
            APIActionArgumentFunctionObject = 0

            SetInputOptionValue(Option, FormatMCMSearch(Value))
            ForcePageReset()

        elseif Option == OptionAPIActionName
            NewAPIActionName = Value
            SetInputOptionValue(Option, Value)
        else
            Int apiActionInputIndex = GetAPIActionArgumentOptionIndex(Option)

            if apiActionInputIndex >= 0
                APIActionArgumentValues[apiActionInputIndex] = Value
                SetInputOptionValue(Option, Value)
            endif
        endif

        return

    endif


    Int argumentIndex = GetAPIArgumentOptionIndex(Option)
    if argumentIndex >= 0
        APIArgumentValues[argumentIndex] = Value
        SetInputOptionValue(Option, Value)
        return
    endif
    if Option == OptionAPIAdapterName
        NewAPIAdapterName = Value
        SetInputOptionValue(Option, Value)
        return
    endif
    if Option == OptionAPIAdapterInterval
        NewAPIAdapterInterval = Value
        SetInputOptionValue(Option, Value)
        return
    endif
Int numericCount
Int i
Bool result

Int booleanCount
Int booleanIndex
Bool resultBoolean
    ;----------------------------------------------------------------------
    ; Boolean rule search
    ;----------------------------------------------------------------------

    if Option == OptionBooleanRuleSearch

        BooleanRuleSearch = Value
        BooleanListPage = 0

        SetInputOptionValue( \
            Option, \
            BooleanRuleSearch \
        )

        ForcePageReset()

        return

    endif

    ;----------------------------------------------------------------------
    ; API script search
    ;----------------------------------------------------------------------

    if Option == OptionBooleanAPIScriptSearch

        BooleanAPIScriptSearch = Value
        RC2ResetScriptPage(False)
        APIInputSearchScope = -1

        BooleanAPISelectedScriptIndex = -1
        BooleanAPISelectedScriptObject = 0

        BooleanAPISelectedFunctionIndex = -1
        BooleanAPISelectedFunctionObject = 0

        BooleanAPIFunctionSearch = ""

        SetInputOptionValue( \
            Option, \
            FormatMCMSearch(BooleanAPIScriptSearch) \
        )

        ForcePageReset()

        return

    endif

    ;----------------------------------------------------------------------
    ; API function search
    ;----------------------------------------------------------------------

    if Option == OptionBooleanAPIFunctionSearch

        BooleanAPIFunctionSearch = Value

        BooleanAPISelectedFunctionIndex = -1
        BooleanAPISelectedFunctionObject = 0

        SetInputOptionValue( \
            Option, \
            FormatMCMSearch(BooleanAPIFunctionSearch) \
        )

        ForcePageReset()

        return

    endif

    ;----------------------------------------------------------------------
    ; New PSF / Adapter message
    ;----------------------------------------------------------------------

    if Option == OptionBooleanAdapterMessage

        NewBooleanAdapterMessage = Value

        SetInputOptionValue( \
            Option, \
            NewBooleanAdapterMessage \
        )

        return

    endif

    ;----------------------------------------------------------------------
    ; New Numeric message
    ;----------------------------------------------------------------------

    if Option == OptionNumericMessage

        NewNumericMessage = Value

        SetInputOptionValue( \
            Option, \
            NewNumericMessage \
        )

        return

    endif

    ;----------------------------------------------------------------------
    ; New API message
    ;----------------------------------------------------------------------

    if Option == OptionBooleanAPIMessage

        NewBooleanAPIMessage = Value

        SetInputOptionValue( \
            Option, \
            NewBooleanAPIMessage \
        )

        return

    endif

    if MCMData == None
        return
    endif

    if RuleEditor == None
        return
    endif

    ;----------------------------------------------------------------------
    ; Existing Numeric messages
    ;----------------------------------------------------------------------

    numericCount = \
        MCMData.GetNumericInstructionCount()

    i = 0

    While i < numericCount


        if CurrentPage == "Numeric Rules"
            if NumericRuleNameOptions[i] >= 0 && NumericRuleNameOptions[i] == Option

                if Value != ""
                    if MCMData.SetNumericInstructionRuleName(i, Value)
                        SetInputOptionValue(Option, Value)
                        ForcePageReset()
                    endif
                endif

                return
            endif
        endif

        if NumericMessageOptions[i] == Option

            result = \
                RuleEditor.SetNumericMessage( \
                    i, \
                    Value \
                )

            if result

                SetInputOptionValue( \
                    Option, \
                    Value \
                )

                ForcePageReset()

            endif

            return

        endif

        i += 1

    EndWhile

    ;----------------------------------------------------------------------
    ; Existing Boolean messages
    ;----------------------------------------------------------------------

    booleanCount = \
        MCMData.GetBooleanInstructionCount()

    booleanIndex = 0

    While booleanIndex < booleanCount


        if CurrentPage == "Boolean Rules"
            if BooleanRuleNameOptions[booleanIndex] >= 0 && BooleanRuleNameOptions[booleanIndex] == Option

                if Value != ""
                    if MCMData.SetBooleanInstructionRuleName(booleanIndex, Value)
                        SetInputOptionValue(Option, Value)
                        ForcePageReset()
                    endif
                endif

                return
            endif
        endif

        if BooleanMessageOptions[booleanIndex] == Option

            resultBoolean = \
                RuleEditor.SetBooleanMessage( \
                    booleanIndex, \
                    Value \
                )

            if resultBoolean

                SetInputOptionValue( \
                    Option, \
                    Value \
                )

                ForcePageReset()

            endif

            return

        endif

        booleanIndex += 1

    EndWhile

EndEvent
;==============================================================================
; API FUNCTION PARAMETER SUMMARY
;==============================================================================


String Function GetAPIFunctionParameterSummary()

    Int parameterCount
    Int parameterObject
    Int i
    String parameterType
    String parameterName
    String result

    if APIManager == None

        return ""

    endif

    if BooleanAPISelectedFunctionObject <= 0

        return ""

    endif

    parameterCount = \
        APIManager.GetParameterCount( \
            BooleanAPISelectedFunctionObject \
        )

    if parameterCount <= 0

        return "Parameters: none"

    endif

    result = "Parameters: "

    i = 0

    While i < parameterCount

        parameterObject = \
            APIManager.GetParameterByIndex( \
                BooleanAPISelectedFunctionObject, \
                i \
            )

        if parameterObject > 0

            parameterType = \
                APIManager.GetParameterType( \
                    parameterObject \
                )

            parameterName = \
                APIManager.GetParameterName( \
                    parameterObject \
                )

            if i > 0

                result = result + ", "

            endif

            result = \
                result + \
                parameterType + \
                " " + \
                parameterName

        endif

        i += 1

    EndWhile

    return result

EndFunction


;==============================================================================
; EXECUTION MODE TEXT
;==============================================================================

String Function GetExecutionModeText(Int aiMode)

    if aiMode == 0

        return "Once"

    endif

    if aiMode == 1

        return "Recurring"

    endif

    return "Unknown"

EndFunction


;==============================================================================
; FIND BOOLEAN RULE INDEX BY RULE ID
;==============================================================================

Int Function FindBooleanRuleIndexByID(Int aiRuleID)

    if MCMData == None

        return -1

    endif

    Int count = \
        MCMData.GetBooleanInstructionCount()

    Int i = 0

    While i < count

        if MCMData.GetBooleanInstructionRuleID(i) == aiRuleID

            return i

        endif

        i += 1

    EndWhile

    return -1

EndFunction


;==============================================================================
; FIND NUMERIC RULE INDEX BY RULE ID
;==============================================================================

Int Function FindNumericRuleIndexByID(Int aiRuleID)

    if MCMData == None

        return -1

    endif

    Int count = \
        MCMData.GetNumericInstructionCount()

    Int i = 0

    While i < count

        if MCMData.GetNumericInstructionRuleID(i) == aiRuleID

            return i

        endif

        i += 1

    EndWhile

    return -1

EndFunction


;==============================================================================
; END OF FILE
;==============================================================================
State APIAdapterTargetReference

    Event OnMenuOpenST()

        String[] unavailableOptions = new String[1]
        unavailableOptions[0] = "Target unavailable"
        SetMenuDialogOptions(unavailableOptions)
        SetMenuDialogStartIndex(0)
        SetMenuDialogDefaultIndex(0)

        if NewAPIAdapterTargetType != 1
            Debug.Notification("Select Instance as the Target Type first.")
            return
        endif

        if APIManager == None || BooleanAPISelectedScriptObject <= 0
            return
        endif

        String apiScriptName = APIManager.GetScriptName(BooleanAPISelectedScriptObject)

        if apiScriptName != "Actor" && apiScriptName != "ObjectReference"
            Debug.Notification("[PSF] Unsupported instance target type.")
            return
        endif

        String[] options = new String[2]
        options[0] = "Player"

        if apiScriptName == "ObjectReference"
            options[1] = "Crosshair Reference"
        else
            options[1] = "Crosshair Actor"
        endif

        SetMenuDialogOptions(options)
        SetMenuDialogStartIndex(0)
        SetMenuDialogDefaultIndex(0)

    EndEvent

    Event OnMenuAcceptST(Int aiIndex)

        if NewAPIAdapterTargetType != 1
            return
        endif

        if APIManager == None || BooleanAPISelectedScriptObject <= 0
            return
        endif

        String apiScriptName = APIManager.GetScriptName(BooleanAPISelectedScriptObject)

        if apiScriptName != "Actor" && apiScriptName != "ObjectReference"
            return
        endif

        ObjectReference selectedReference = None

        if aiIndex == 0
            selectedReference = Game.GetPlayer()
        elseif aiIndex == 1
            selectedReference = Game.GetCurrentCrosshairRef()
        else
            return
        endif

        if selectedReference == None
            Debug.Notification("[PSF] No reference found.")
            return
        endif

        if apiScriptName == "Actor"
            if (selectedReference as Actor) == None
                Debug.Notification("[PSF] Select a valid Actor.")
                return
            endif
        endif

        NewAPIAdapterTargetReference = selectedReference

        SetMenuOptionValueST(NewAPIAdapterTargetReference.GetDisplayName())

        Debug.Notification("API target selected: " + NewAPIAdapterTargetReference.GetDisplayName())

    EndEvent

EndState

;==============================================================================
; API ACTION CONFIGURATION PAGE
;==============================================================================

Function DrawAPIActionConfigurationPage()

    SetCursorFillMode(TOP_TO_BOTTOM)
    SetCursorPosition(0)

    AddHeaderOption(FormatMCMHeading("1. Select API Function"))

    OptionAPIActionSearchScope = AddMenuOption("Search Scope", GetAPIActionSearchScopeText())

    OptionAPIActionScriptCategory = -1
    OptionAPIActionScriptSearch = -1
    OptionAPIActionScript = -1
    OptionAPIActionFavourite = -1

    OptionAPIActionScriptCategory = AddMenuOption("Script Category", GetAPIScriptCategoryText(APIActionScriptCategory))
    OptionAPIActionScriptSearch = AddInputOption("Search Scripts", FormatMCMSearch(APIActionScriptSearch))
    OptionAPIActionScript = AddMenuOption("API Script", GetSelectedAPIActionScriptText())
    OptionAPIActionFavourite = AddTextOption("Favourite", GetAPIFavouriteToggleText(APIActionSelectedScriptObject))
    OptionAPIActionFunctionSearch = AddInputOption("Search Functions", FormatMCMSearch(APIActionFunctionSearch))

    OptionAPIActionFunction = AddMenuOption("API Function", GetSelectedAPIActionFunctionText())

    String apiActionReturnType = "-"

    if APIManager != None && APIActionSelectedFunctionObject > 0

        apiActionReturnType = APIManager.GetFunctionReturnType(APIActionSelectedFunctionObject)

        if apiActionReturnType == ""
            apiActionReturnType = "None"
        endif

    endif

    if apiActionReturnType == "None" || apiActionReturnType == ""
        AddTextOption("Return Type", "Void")
    else
        AddTextOption("Return Type", apiActionReturnType)
    endif

    AddEmptyOption()

    AddHeaderOption(FormatMCMHeading("2. Configure Target"))

    if NewAPIActionTargetType == 0

        OptionAPIActionTargetType = AddMenuOption("Target Type", "Global")

    else

        OptionAPIActionTargetType = AddMenuOption("Target Type", "Instance")

        if GetSelectedAPIActionScriptText() == "Actor"

            if NewAPIActionTargetReference != None

                OptionAPIActionTargetReference = AddMenuOption("Target Actor", GetAPIActionTargetDisplayName())

            else

                OptionAPIActionTargetReference = AddMenuOption("Target Actor", "Select Target")

            endif

        elseif GetSelectedAPIActionScriptText() == "ObjectReference"

            if NewAPIActionTargetReference != None
                OptionAPIActionTargetReference = AddMenuOption("Target Reference", GetAPIActionTargetDisplayName())
            else
                OptionAPIActionTargetReference = AddMenuOption("Target Reference", "Select Target")
            endif

        elseif GetSelectedAPIActionScriptText() == "Spell"

            OptionAPIActionSpellSearch = AddInputOption("Search Spells", FormatMCMSearch(APIActionSpellSearch))

            if NewAPIActionTargetReference != None && APIActionSelectedSpellLabel != ""
                OptionAPIActionTargetReference = AddMenuOption("Target Spell", APIActionSelectedSpellLabel)
            else
                OptionAPIActionTargetReference = AddMenuOption("Target Spell", "Select Spell")
            endif

        else

            OptionAPIActionTargetReference = -1

            AddTextOption("Instance Target", "Unsupported", OPTION_FLAG_DISABLED)

        endif

    endif

    AddEmptyOption()

    AddHeaderOption(FormatMCMHeading("3. Configure Arguments"))

    DrawAPIActionArguments()

    SetCursorPosition(1)

    AddHeaderOption(FormatMCMHeading("4. Test Function"))

    if APIActionTestPending
        OptionAPIActionTest = AddTextOption("Test Action", "QUEUED", OPTION_FLAG_DISABLED)
    elseif APIActionTestRunning
        OptionAPIActionTest = AddTextOption("Test Action", "RUNNING", OPTION_FLAG_DISABLED)
    elseif APIActionSelectedFunctionObject > 0
        OptionAPIActionTest = AddTextOption("Test Action", "EXECUTE")
    else
        OptionAPIActionTest = AddTextOption("Test Action", "EXECUTE", OPTION_FLAG_DISABLED)
    endif
    AddEmptyOption()

    AddHeaderOption(FormatMCMHeading("5. Save Action"))

    OptionAPIActionName = AddInputOption("Action Name", NewAPIActionName)

    OptionAPIActionEnabled = AddToggleOption("Enabled", NewAPIActionEnabled)

    AddEmptyOption()

    AddHeaderOption(FormatMCMHeading("6. Manage Actions"))

    OptionAPIActionNew = AddTextOption("New Action", "CLEAR")

    if EditingAPIActionID >= 10000

        OptionAPIActionSave = AddTextOption("Save Changes", "UPDATE")

    else

        OptionAPIActionSave = AddTextOption("Save New Action", "SAVE")

    endif

    if EnsureAPIActionConfigurationReady()
        if APIActionConfigurationManager.GetActionCount() > 0
            OptionAPIActionSavedSelection = AddMenuOption("Saved Action", GetSavedAPIActionName())
        else
            OptionAPIActionSavedSelection = AddMenuOption("Saved Action", "None", OPTION_FLAG_DISABLED)
        endif
    else
        OptionAPIActionSavedSelection = AddMenuOption("Saved Action", "Unavailable", OPTION_FLAG_DISABLED)
    endif

    OptionAPIActionLoad = AddTextOption("Load Selected", "EDIT")

    OptionAPIActionDelete = AddTextOption("Delete Selected", "DELETE")

    AddEmptyOption()



EndFunction

;==============================================================================
; API ACTION SCRIPT SELECTION
;==============================================================================

String[] Function GetAPIActionScriptMenuOptions()

    return BuildFilteredAPIScriptOptions(APIActionScriptSearch, APIActionScriptCategory)

EndFunction


Int Function GetAPIActionScriptIndexFromMenuIndex(Int aiMenuIndex)

    return ResolveFilteredAPIScriptIndex(aiMenuIndex, APIActionScriptSearch, APIActionScriptCategory)

EndFunction


String Function GetSelectedAPIActionScriptText()

    if APIManager == None
        return "API Manager unavailable"
    endif

    if APIActionSelectedScriptObject <= 0
        return "Select Script"
    endif

    return APIManager.GetScriptName(APIActionSelectedScriptObject)

EndFunction

;==============================================================================
; API ACTION FUNCTION SELECTION
;==============================================================================

String[] Function GetAPIActionFunctionMenuOptions()

    String[] options = new String[64]
    Int functionCount
    Int functionObject
    String functionName
    Int i = 0
    Int outputIndex = 0

    if APIManager == None
        options[0] = "API Manager unavailable"
        return options
    endif

    if !APIManager.IsReady()
        options[0] = "API Catalogue not ready"
        return options
    endif

    if APIActionSelectedScriptObject <= 0
        options[0] = "Select a script"
        return options
    endif

    functionCount = APIManager.GetFunctionCount(APIActionSelectedScriptObject)

    While i < functionCount && outputIndex < 64

        functionObject = APIManager.GetFunctionByIndex(APIActionSelectedScriptObject, i)

        if functionObject > 0

            functionName = APIManager.GetFunctionName(functionObject)

            if functionName != ""

                if APIActionFunctionSearch == "" || StringUtil.Find(functionName, APIActionFunctionSearch) >= 0

                    options[outputIndex] = functionName
                    outputIndex += 1

                endif

            endif

        endif

        i += 1

    EndWhile

    if outputIndex == 0
        options[0] = "No matching functions"
    endif

    return options

EndFunction


Int Function GetAPIActionFunctionIndexFromMenuIndex(Int aiMenuIndex)

    Int functionCount
    Int functionObject
    String functionName
    Int i = 0
    Int outputIndex = 0

    if APIManager == None
        return -1
    endif

    if !APIManager.IsReady()
        return -1
    endif

    if APIActionSelectedScriptObject <= 0
        return -1
    endif

    if aiMenuIndex < 0 || aiMenuIndex >= 64
        return -1
    endif

    functionCount = APIManager.GetFunctionCount(APIActionSelectedScriptObject)

    While i < functionCount && outputIndex < 64

        functionObject = APIManager.GetFunctionByIndex(APIActionSelectedScriptObject, i)

        if functionObject > 0

            functionName = APIManager.GetFunctionName(functionObject)

            if functionName != ""

                if APIActionFunctionSearch == "" || StringUtil.Find(functionName, APIActionFunctionSearch) >= 0

                    if outputIndex == aiMenuIndex
                        return i
                    endif

                    outputIndex += 1

                endif

            endif

        endif

        i += 1

    EndWhile

    return -1

EndFunction


String Function GetSelectedAPIActionFunctionText()

    if APIManager == None
        return "API Manager unavailable"
    endif

    if APIActionSelectedFunctionObject <= 0
        return "Select Function"
    endif

    return APIManager.GetFunctionName(APIActionSelectedFunctionObject)

EndFunction


;==============================================================================
; CLEAR API ACTION EDITOR
;==============================================================================

Function ClearAPIActionEditor()

    if ArgusLiveActionEditorRoot > 0
        JValue.release(ArgusLiveActionEditorRoot)
        ArgusLiveActionEditorRoot = 0
    endif

    APIActionSearchScope = -1

    if APIActionSearchResults > 0
        JValue.release(APIActionSearchResults)
        APIActionSearchResults = 0
    endif

    ResetAPIActionReferenceArguments()

    EditingAPIActionID = -1
    SelectedSavedAPIActionID = -1

    NewAPIActionName = ""
    NewAPIActionEnabled = True

    NewAPIActionTargetType = 0
    NewAPIActionTargetReference = None
    APIActionSpellSearch = ""
    APIActionSelectedSpellLabel = ""
    APIActionSelectedSpellPlugin = ""
    APIActionSelectedSpellLocalFormID = ""

    APIActionScriptSearch = ""

    RC2ResetScriptPage(True)
    APIActionFunctionSearch = ""

    APIActionSelectedScriptIndex = -1
    APIActionSelectedScriptObject = 0

    APIActionSelectedFunctionIndex = -1
    APIActionSelectedFunctionObject = 0

    APIActionArgumentCount = 0
    APIActionArgumentFunctionObject = 0

    APIActionArgumentOptionIDs = new Int[8]
    APIActionArgumentValues = new String[8]

    Int i = 0

    While i < 8

        APIActionArgumentOptionIDs[i] = -1
        APIActionArgumentValues[i] = ""

        i += 1

    EndWhile

    APIActionArgumentArraysReady = True

EndFunction


;==============================================================================
; MCM VERSION AND API ACTION EDITOR MIGRATION
;==============================================================================

Int Function GetVersion()
    return 2
EndFunction

Event OnVersionUpdate(Int aVersion)

    EnsureAPIActionEditorReady()

    Debug.Trace("[PSF][MCM] Version updated to " + aVersion)

EndEvent

Event OnConfigOpen()




    if APIFavouritesObject > 0
        APIFavouritesObject = JValue.release(APIFavouritesObject)
    endif

    APIFavouritesObject = 0
    if EnsureAPIFavouritesLoaded()
        Debug.Trace("[PSF FAVOURITES] Reloaded on MCM open.")
    else
        Debug.Trace("[PSF FAVOURITES] Reload failed.")
    endif


    EnsureAPIActionEditorReady()

EndEvent

Function EnsureAPIActionEditorReady()
    EnsureAPIActionCatalogueArrays()

    EnsureAPIActionReferenceArrays()

    if Pages.Length != 11

        Pages = new String[11]

        Pages[0] = "Settings"
        Pages[1] = "Status"
        Pages[2] = "States"
        Pages[3] = "Providers"
        Pages[4] = "API Input Configuration"
        Pages[5] = "Boolean Rules"
        Pages[6] = "Numeric Rules"



        Pages[7] = "Diagnostics"
        Pages[8] = "API Catalogue"
        Pages[9] = "API Action Configuration"
    Pages[10] = "Key Input Configuration"

        Debug.Trace("[PSF][MCM] API Action page registered.")

    endif

    if !APIActionArgumentArraysReady

        ClearAPIActionEditor()

        Debug.Trace("[PSF][MCM] API Action editor initialized.")

    endif

EndFunction

Function ResetAPIActionOptionIDs()

    OptionAPIActionSearchScope = -1
    OptionAPIActionFavourite = -1
    OptionAPIActionScriptCategory = -1
    OptionAPIActionSpellSearch = -1

    OptionAPIActionScriptSearch = -1
    OptionAPIActionScript = -1
    OptionAPIActionFunctionSearch = -1
    OptionAPIActionFunction = -1
    OptionAPIActionTargetType = -1
    OptionAPIActionTargetReference = -1
    OptionAPIActionName = -1
    OptionAPIActionEnabled = -1
    OptionAPIActionNew = -1
    OptionAPIActionSave = -1
    OptionAPIActionSavedSelection = -1
    OptionAPIActionLoad = -1
    OptionAPIActionDelete = -1
    OptionAPIActionTest = -1

    Int i = 0

    While i < 8

        APIActionArgumentOptionIDs[i] = -1

        i += 1

    EndWhile

EndFunction


;==============================================================================
; API ACTION OPTION HIGHLIGHT
;==============================================================================

Event OnOptionHighlight(Int Option)
    if CurrentPage == "Settings" && Option == OptionAPIPollingCapacity && OptionAPIPollingCapacity >= 0
        SetInfoText("Global limit for outstanding API input requests. Applies to all inputs. Default: 8. Range: 1-32.")
        return
    endif

    if CurrentPage == "API Input Configuration"
        ShowAPIInputOptionHelp(Option)
        return
    endif

    if CurrentPage != "API Action Configuration"
        return
    endif

    if Option == OptionAPIActionFunction

        if APIManager != None && APIActionSelectedFunctionObject > 0

            SetInfoText(APIManager.GetFunctionDeclaration(APIActionSelectedFunctionObject))

        else

            SetInfoText("Select an API function from the catalogue.")

        endif

    elseif Option == OptionAPIActionSpellSearch

        SetInfoText("Search spells by name or EditorID. Refine your search to display up to 64 results.")

    elseif Option == OptionAPIActionScriptSearch

        SetInfoText("Filter the available API scripts by name.")

    elseif Option == OptionAPIActionFunctionSearch

        SetInfoText("Search functions across All Scripts or the selected Search Scope. Refine your search to display up to 64 results.")

    elseif Option == OptionAPIActionTargetType

        SetInfoText("Global functions require no instance. Instance functions require a compatible target object.")

    elseif GetAPIActionArgumentOptionIndex(Option) >= 0

        Int apiActionHighlightSlot = GetAPIActionArgumentOptionIndex(Option)

        if APIManager == None || APIActionSelectedFunctionObject <= 0
            SetInfoText("")
            return
        endif

        Int apiActionHighlightParameter = APIManager.GetParameterByIndex(APIActionSelectedFunctionObject, apiActionHighlightSlot)

        if apiActionHighlightParameter <= 0
            SetInfoText("")
            return
        endif

        String apiActionHighlightType = APIManager.GetParameterType(apiActionHighlightParameter)

        if apiActionHighlightType == "Actor" || apiActionHighlightType == "ObjectReference"

            SetInfoText("Player: use player. Crosshair: resolve at execution. Capture Reference: store current crosshair reference. None: pass an empty reference.")

        else

            SetInfoText("Configure the value for this " + apiActionHighlightType + " argument.")

        endif

    elseif Option == OptionAPIActionTargetReference

        SetInfoText("Select the instance on which the API function will execute.")

    elseif Option == OptionAPIActionName

        SetInfoText("Enter a descriptive name for this reusable API Action.")

    elseif Option == OptionAPIActionEnabled

        SetInfoText("Determines whether this action can execute when assigned to a rule.")

    elseif Option == OptionAPIActionNew

        SetInfoText("Clear the current editor without deleting saved actions.")

    elseif Option == OptionAPIActionTest

        SetInfoText("Queue a manual test. Close the menu to execute the configured API function.")

    else

        SetInfoText("")

    endif

EndEvent


;==============================================================================
; API ACTION ARGUMENT EDITOR
;==============================================================================

Function DrawAPIActionArguments()

    EnsureAPIActionEditorReady()

    APIActionArgumentCount = 0

    if APIManager == None
        AddTextOption("Arguments", "API unavailable", OPTION_FLAG_DISABLED)
        return
    endif

    if APIActionSelectedFunctionObject <= 0
        AddTextOption("Arguments", "Select a function", OPTION_FLAG_DISABLED)
        return
    endif

    Int parameterCount = APIManager.GetParameterCount(APIActionSelectedFunctionObject)

    if parameterCount < 0 || parameterCount > 8
        AddTextOption("Arguments", "Unsupported count", OPTION_FLAG_DISABLED)
        return
    endif

    if APIActionArgumentFunctionObject != APIActionSelectedFunctionObject

        ResetAPIActionReferenceArguments()

        Int resetSlot = 0

        While resetSlot < 8

            APIActionArgumentValues[resetSlot] = ""
            APIActionArgumentOptionIDs[resetSlot] = -1

            resetSlot += 1

        EndWhile

        APIActionArgumentFunctionObject = APIActionSelectedFunctionObject

    endif

    if parameterCount == 0
        AddTextOption("Arguments", "None required", OPTION_FLAG_DISABLED)
        return
    endif

    APIActionArgumentCount = parameterCount

    Int i = 0

    While i < parameterCount

        Int parameterObject = APIManager.GetParameterByIndex(APIActionSelectedFunctionObject, i)

        if parameterObject > 0

            String parameterName = APIManager.GetParameterName(parameterObject)
            String parameterType = APIManager.GetParameterType(parameterObject)
            String parameterLabel = parameterName + " (" + parameterType + ")"
            if parameterType == "ObjectReference"
                parameterLabel = parameterName + " (Ref)"
            endif

            if parameterType == "Int" || parameterType == "Float"

                if APIActionArgumentValues[i] == ""
                    APIActionArgumentValues[i] = "0"
                endif

                APIActionArgumentOptionIDs[i] = AddInputOption(parameterLabel, APIActionArgumentValues[i])

            elseif parameterType == "String"

                APIActionArgumentOptionIDs[i] = AddInputOption(parameterLabel, APIActionArgumentValues[i])

            elseif parameterType == "Bool"

                if APIActionArgumentValues[i] == ""
                    APIActionArgumentValues[i] = "False"
                endif

                APIActionArgumentOptionIDs[i] = AddToggleOption(parameterLabel, APIActionArgumentValues[i] == "True")

            elseif parameterType == "Actor" || parameterType == "ObjectReference"

                APIActionArgumentOptionIDs[i] = AddMenuOption(parameterLabel, GetAPIActionReferenceArgumentLabel(i))

            elseif IsArgumentCatalogueType(parameterType)

                APIActionArgumentOptionIDs[i] = -1

                DrawAPIActionCatalogueArgument(i, parameterType, parameterName)

            else

                APIActionArgumentOptionIDs[i] = -1

                AddTextOption(parameterLabel, "Unsupported", OPTION_FLAG_DISABLED)

            endif

        else

            APIActionArgumentOptionIDs[i] = -1

            AddTextOption("Parameter " + i, "Invalid metadata", OPTION_FLAG_DISABLED)

        endif

        i += 1

    EndWhile

EndFunction

Int Function GetAPIActionArgumentOptionIndex(Int aiOption)

    if aiOption < 0 || !APIActionArgumentArraysReady
        return -1
    endif

    Int i = 0

    While i < APIActionArgumentCount && i < 8

        if APIActionArgumentOptionIDs[i] == aiOption
            return i
        endif

        i += 1

    EndWhile

    return -1

EndFunction



String Function GetAPIActionTargetDisplayName()

    if NewAPIActionTargetReference == None
        return "Select Target"
    endif

    ObjectReference targetRef = NewAPIActionTargetReference as ObjectReference

    String targetName = ""

    if targetRef != None
        targetName = targetRef.GetDisplayName()
    else
        targetName = NewAPIActionTargetReference.GetName()
    endif

    if targetName == ""
        return "Unnamed Target"
    endif

    return targetName

EndFunction


; ============================================================
; GENERIC API SPELL RESOLUTION
; ============================================================

Int Function DecodeAPIHexFormID(String asHex)

    Int hexLength = StringUtil.GetLength(asHex)

    if hexLength < 1 || hexLength > 6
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

        result = (result * 16) + digit

        i += 1

    EndWhile

    return result

EndFunction


Spell Function ResolveAPICatalogueSpell(Int aiSpellObject)

    if APIManager == None
        return None
    endif

    if !APIManager.IsSpellCatalogueReady()
        return None
    endif

    if aiSpellObject <= 0
        return None
    endif

    String pluginName = APIManager.GetSpellPlugin(aiSpellObject)

    String localHexID = APIManager.GetSpellLocalFormID(aiSpellObject)

    if pluginName == "" || localHexID == ""
        return None
    endif

    Int localFormID = DecodeAPIHexFormID(localHexID)

    if localFormID <= 0
        return None
    endif

    Spell resolvedSpell = Game.GetFormFromFile(localFormID, pluginName) as Spell

    return resolvedSpell

EndFunction


; ============================================================
; GENERIC API SPELL SEARCH AND SELECTION
; ============================================================

Bool Function DoesAPISpellMatch(Int aiSpellObject, String asSearch)

    if aiSpellObject <= 0
        return False
    endif

    if asSearch == ""
        return True
    endif

    String spellName = APIManager.GetSpellName(aiSpellObject)
    String editorID = APIManager.GetSpellEditorID(aiSpellObject)

    if StringUtil.Find(spellName, asSearch) >= 0
        return True
    endif

    if StringUtil.Find(editorID, asSearch) >= 0
        return True
    endif

    return False

EndFunction


String Function GetAPISpellMenuLabel(Int aiSpellObject)

    String spellName = APIManager.GetSpellName(aiSpellObject)
    String editorID = APIManager.GetSpellEditorID(aiSpellObject)

    if spellName == ""
        return editorID
    endif

    if editorID == "" || editorID == spellName
        return spellName
    endif

    return spellName + " [" + editorID + "]"

EndFunction


String[] Function GetAPISpellMenuOptions(String asSearch)

    String[] options = new String[64]

    if APIManager == None
        options[0] = "API unavailable"
        return options
    endif

    if !APIManager.IsSpellCatalogueReady()
        options[0] = "Catalogue unavailable"
        return options
    endif

    Int spellCount = APIManager.GetSpellCount()
    Int i = 0
    Int menuIndex = 0

    While i < spellCount && menuIndex < 64

        Int spellObject = APIManager.GetSpellByIndex(i)

        if DoesAPISpellMatch(spellObject, asSearch)

            options[menuIndex] = GetAPISpellMenuLabel(spellObject)

            menuIndex += 1

        endif

        i += 1

    EndWhile

    if menuIndex == 0
        options[0] = "No matching spells"
    endif

    return options

EndFunction


Int Function GetAPISpellIndexFromMenuIndex(Int aiMenuIndex, String asSearch)

    if APIManager == None
        return -1
    endif

    if !APIManager.IsSpellCatalogueReady()
        return -1
    endif

    if aiMenuIndex < 0 || aiMenuIndex >= 64
        return -1
    endif

    Int spellCount = APIManager.GetSpellCount()
    Int i = 0
    Int menuIndex = 0

    While i < spellCount && menuIndex < 64

        Int spellObject = APIManager.GetSpellByIndex(i)

        if DoesAPISpellMatch(spellObject, asSearch)

            if menuIndex == aiMenuIndex
                return i
            endif

            menuIndex += 1

        endif

        i += 1

    EndWhile

    return -1

EndFunction


;==============================================================================
; API ACTION REFERENCE ARGUMENT INITIALIZATION
;==============================================================================

Function EnsureAPIActionReferenceArrays()

    if APIActionReferenceArraysReady
        return
    endif

    APIActionArgumentReferences = new ObjectReference[8]
    APIActionArgumentReferenceModes = new Int[8]

    APIActionReferenceArraysReady = True

    Debug.Trace("[PSF][MCM] API Action reference arrays initialized.")

EndFunction


Function ResetAPIActionReferenceArguments()
    ResetAPIActionCatalogueEditor()

    EnsureAPIActionReferenceArrays()

    Int i = 0

    While i < 8

        APIActionArgumentReferences[i] = None
        APIActionArgumentReferenceModes[i] = 0

        i += 1

    EndWhile

EndFunction


;==============================================================================
; API ACTION REFERENCE ARGUMENT DISPLAY
;==============================================================================

String Function GetAPIActionReferenceArgumentLabel(Int aiSlot)

    EnsureAPIActionReferenceArrays()

    if aiSlot < 0 || aiSlot >= 8
        return "Invalid Slot"
    endif

    Int mode = APIActionArgumentReferenceModes[aiSlot]

    if mode == 1
        return "Player"

    elseif mode == 2
        return "Crosshair"

    elseif mode == 3

        ObjectReference capturedRef = APIActionArgumentReferences[aiSlot]

        if capturedRef == None
            return "Missing Reference"
        endif

        String refName = capturedRef.GetDisplayName()

        if refName == ""
            return "Captured Reference"
        endif

        return refName

    elseif mode == 4
        return "None"

    endif

    return "Select Reference"

EndFunction


;==============================================================================
; GENERIC API ACTION RUNTIME FORMID ENCODING
;==============================================================================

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


;==============================================================================
; GENERIC API ACTION REFERENCE ARGUMENT RESOLUTION
;==============================================================================

String Function ResolveAPIActionReferenceArgument(Int aiSlot, String asParameterType)

    EnsureAPIActionReferenceArrays()

    if aiSlot < 0 || aiSlot >= 8
        return ""
    endif

    if asParameterType != "Actor" && asParameterType != "ObjectReference"
        return ""
    endif

    Int referenceMode = APIActionArgumentReferenceModes[aiSlot]

    Debug.Trace("[PSF API ACTION] Resolving reference: slot=" + aiSlot + ", type=" + asParameterType + ", mode=" + referenceMode)
    Debug.Trace("[PSF API ACTION] Stored reference=" + APIActionArgumentReferences[aiSlot])


    ObjectReference resolvedRef = None

    if referenceMode == 1

        resolvedRef = Game.GetPlayer()

    elseif referenceMode == 2

        resolvedRef = Game.GetCurrentCrosshairRef()

    elseif referenceMode == 3

        resolvedRef = APIActionArgumentReferences[aiSlot]

    elseif referenceMode == 4

        return "00000000"

    else

        Debug.Trace("[PSF API ACTION] Reference argument not configured.")
        return ""

    endif

    if resolvedRef == None

        Debug.Trace("[PSF API ACTION] Reference argument unavailable.")
        return ""

    endif

    if asParameterType == "Actor"

        Actor resolvedActor = resolvedRef as Actor

        if resolvedActor == None

            Debug.Trace("[PSF API ACTION] Reference is not an Actor.")
            return ""

        endif

    endif

    return EncodeAPIRuntimeFormID(resolvedRef)

EndFunction


;==============================================================================
; GENERIC API ACTION ARGUMENT ENCODING
;==============================================================================

String Function BuildAPIActionEncodedArguments()

    if APIManager == None || APIActionSelectedFunctionObject <= 0
        return ""
    endif

    if !APIActionArgumentArraysReady
        return ""
    endif

    if APIActionArgumentFunctionObject != APIActionSelectedFunctionObject
        return ""
    endif

    Int parameterCount = APIManager.GetParameterCount(APIActionSelectedFunctionObject)

    if parameterCount < 0 || parameterCount > 8
        Debug.Notification("[PSF] Unsupported argument count.")
        return ""
    endif

    if parameterCount != APIActionArgumentCount
        return ""
    endif

    String encoded = parameterCount as String
    Int i = 0

    While i < parameterCount

        Int parameterObject = APIManager.GetParameterByIndex(APIActionSelectedFunctionObject, i)

        if parameterObject <= 0
            Debug.Notification("[PSF] Invalid parameter metadata.")
            return ""
        endif

        String parameterType = APIManager.GetParameterType(parameterObject)
        String parameterName = APIManager.GetParameterName(parameterObject)
        String argumentValue = APIActionArgumentValues[i]

        if parameterType == "Actor" || parameterType == "ObjectReference"

            argumentValue = ResolveAPIActionReferenceArgument(i, parameterType)

            if argumentValue == ""
                Debug.Notification("[PSF] Invalid reference: " + parameterName)
                return ""
            endif

        elseif parameterType == "Bool"

            if argumentValue == "True" || argumentValue == "1"
                argumentValue = "true"
            elseif argumentValue == "False" || argumentValue == "0"
                argumentValue = "false"
            else
                Debug.Notification("[PSF] Invalid Boolean: " + parameterName)
                return ""
            endif

        elseif parameterType == "Int" || parameterType == "Float"

            if argumentValue == ""
                Debug.Notification("[PSF] Missing numeric value: " + parameterName)
                return ""
            endif

        elseif IsArgumentCatalogueType(parameterType)

            if argumentValue == ""
                Debug.Notification("[PSF] Select a record: " + parameterName)
                return ""
            endif

            PSFAPIExecutionManager recordValidator = None

            if ServiceHub != None
                recordValidator = ServiceHub.GetAPIExecutionManager()
            endif

            if recordValidator == None
                Debug.Notification("[PSF] API record validation unavailable.")
                return ""
            endif

            if !recordValidator.ValidateAPIArgumentValue(parameterType, argumentValue)
                Debug.Notification("[PSF] Invalid record: " + parameterName)
                return ""
            endif

        elseif parameterType == "String"

            if argumentValue == "" && i == parameterCount - 1
                Debug.Notification("[PSF] Empty final String is unsupported.")
                return ""
            endif

        else

            Debug.Notification("[PSF] Unsupported argument type: " + parameterType)
            return ""

        endif

        if StringUtil.Find(argumentValue, "|") >= 0
            Debug.Notification("[PSF] Argument contains an unsupported delimiter.")
            return ""
        endif

        encoded = encoded + "|" + parameterType + "|" + argumentValue

        i += 1

    EndWhile

    Debug.Trace("[PSF API ACTION] Encoded arguments = " + encoded)

    return encoded

EndFunction


;==============================================================================
; GENERIC API ACTION INVOCATION
;==============================================================================

Bool Function ExecuteConfiguredAPIAction()

    if !ValidateLiveActionEditorSelection()
        Debug.Notification("[PSF] Live API action signature mismatch.")
        return False
    endif

    if APIManager == None || ServiceHub == None
        Debug.Notification("[PSF] API services unavailable.")
        return False
    endif

    if APIActionSelectedScriptObject <= 0 || APIActionSelectedFunctionObject <= 0
        Debug.Notification("[PSF] Select an API function first.")
        return False
    endif

    PSFAPIExecutionManager executionManager = ServiceHub.GetAPIExecutionManager()

    if executionManager == None
        Debug.Notification("[PSF] API Execution Manager unavailable.")
        return False
    endif

    String apiScriptName = APIManager.GetScriptName(APIActionSelectedScriptObject)
    String functionName = APIManager.GetFunctionName(APIActionSelectedFunctionObject)
    String returnType = APIManager.GetFunctionReturnType(APIActionSelectedFunctionObject)

    if apiScriptName == "" || functionName == ""
        Debug.Notification("[PSF] Invalid API function metadata.")
        return False
    endif

    if returnType == "" || returnType == "Void"
        returnType = "None"
    endif

    if returnType != "None" && returnType != "Int" && returnType != "Float" && returnType != "Bool" && returnType != "String"
        Debug.Notification("[PSF] Unsupported return type: " + returnType)
        return False
    endif

    ; Validate invocation mode against catalogue metadata.

    Bool functionIsGlobal = APIManager.IsFunctionGlobal(APIActionSelectedFunctionObject)

    if functionIsGlobal && NewAPIActionTargetType != 0
        Debug.Notification("[PSF] This function requires Global invocation.")
        return False
    endif

    if !functionIsGlobal && NewAPIActionTargetType != 1
        Debug.Notification("[PSF] This function requires Instance invocation.")
        return False
    endif

    String targetMode = "G"
    String targetFormID = "0"

    if NewAPIActionTargetType == 1

        targetMode = "I"

        if NewAPIActionTargetReference == None
            Debug.Notification("[PSF] Select an instance target.")
            return False
        endif

        if apiScriptName == "Actor"

            if (NewAPIActionTargetReference as Actor) == None
                Debug.Notification("[PSF] Invalid Actor target.")
                return False
            endif

        elseif apiScriptName == "ObjectReference"

            if (NewAPIActionTargetReference as ObjectReference) == None
                Debug.Notification("[PSF] Invalid ObjectReference target.")
                return False
            endif

        elseif apiScriptName == "Spell"

            if (NewAPIActionTargetReference as Spell) == None
                Debug.Notification("[PSF] Invalid Spell target.")
                return False
            endif

        else

            Debug.Notification("[PSF] Unsupported instance type.")
            return False

        endif

        targetFormID = EncodeAPIRuntimeFormID(NewAPIActionTargetReference)

        if targetFormID == ""
            Debug.Notification("[PSF] Invalid target FormID.")
            return False
        endif

    elseif NewAPIActionTargetType != 0

        Debug.Notification("[PSF] Invalid invocation mode.")
        return False

    endif

    String encodedArguments = BuildAPIActionEncodedArguments()

    if encodedArguments == ""
        Debug.Notification("[PSF] Could not encode action arguments.")
        return False
    endif

    Debug.Trace("[PSF API ACTION] Script = " + apiScriptName)
    Debug.Trace("[PSF API ACTION] Function = " + functionName)
    Debug.Trace("[PSF API ACTION] Mode = " + targetMode)
    Debug.Trace("[PSF API ACTION] Target = " + targetFormID)
    Debug.Trace("[PSF API ACTION] Return type = " + returnType)

    Bool succeeded = executionManager.ExecuteGenericAPIAction(targetMode, apiScriptName, functionName, targetFormID, returnType, encodedArguments)

    if succeeded
        Debug.Notification("[PSF] API Action executed successfully.")
    else
        Debug.Notification("[PSF] API Action execution failed.")
    endif

    return succeeded

EndFunction


;==============================================================================
; DEFERRED API ACTION TEST EXECUTION
;==============================================================================

Function QueueAPIActionTest()

    if APIInputTestPending || APIInputTestRunning
        Debug.Notification("[PSF] An input test is already pending or running.")
        return
    endif

    if APIActionTestRunning
        Debug.Notification("[PSF] An API Action test is already running.")
        return
    endif

    if APIActionTestPending
        Debug.Notification("[PSF] API Action test already queued.")
        return
    endif

    if APIManager == None || APIActionSelectedFunctionObject <= 0 || APIActionSelectedScriptObject <= 0
        Debug.Notification("[PSF] Select an API function first.")
        return
    endif

    APIActionTestPending = True

    Debug.Trace("[PSF API ACTION] Manual test queued.")
    Debug.Notification("[PSF] Close the menu to execute the test.")

EndFunction


Event OnConfigClose()
    If MCMData != None && MCMData.GlobalDefinitionsDirty()
        If MCMData.PublishGlobalDefinitions() && RuleManager != None
            RuleManager.UpdateExecutionScheduler()
        EndIf
    EndIf

    if APIInputTestPending && !APIInputTestRunning && !APIActionTestRunning && !APIActionTestPending
        APIInputTestPending = False
        APIInputTestRunning = True
        APIInputTestStatus = "RUNNING"
        Debug.Trace("[PSF API INPUT] Scheduling deferred test.")
        RegisterForSingleUpdate(0.5)
        return
    endif

    if APIActionTestPending && !APIActionTestRunning

        APIActionTestPending = False
        APIActionTestRunning = True

        Debug.Trace("[PSF API ACTION] Scheduling deferred test.")

        RegisterForSingleUpdate(0.5)

    endif

EndEvent


Event OnUpdate()

    if APIInputTestRunning
        Utility.Wait(0.5)

        Debug.Trace("[PSF API INPUT] Starting deferred test.")

        APIInputLastResult = ExecuteConfiguredAPIInput()

        if StringUtil.Find(APIInputLastResult, "ERROR:") == 0
            APIInputTestStatus = "FAILED"
        else
            APIInputTestStatus = "SUCCESS"
        endif

        APIInputTestRunning = False

        Debug.Notification("[PSF] Input result: " + APIInputLastResult)
        Debug.Trace("[PSF API INPUT] Manual test completed: " + APIInputTestStatus)

        return
    endif

    if !APIActionTestRunning
        return
    endif

    ; Wait until gameplay resumes.
    Utility.Wait(0.5)

    Debug.Trace("[PSF API ACTION] Starting deferred test.")

    Bool succeeded = ExecuteConfiguredAPIAction()

    APIActionTestRunning = False

    Debug.Trace("[PSF API ACTION] Manual test completed = " + succeeded)

EndEvent

Bool Function EnsureAPIActionConfigurationReady()

    if ServiceHub == None

        Debug.Trace("[ACTION SERVICE] MCM ServiceHub missing.")

        PSFServiceHub recoveredHub = Game.GetFormFromFile(0x48AE, "PSF_Framework.esp") as PSFServiceHub

        if recoveredHub == None
            Debug.Trace("[ACTION SERVICE] Recovery failed.")
            return False
        endif

        if recoveredHub.GetMCMData() != MCMData
            Debug.Trace("[ACTION SERVICE] Recovery refused: MCMData mismatch.")
            return False
        endif

        ServiceHub = recoveredHub

        Debug.Trace("[ACTION SERVICE] ServiceHub recovered.")

    endif

    APIActionConfigurationManager = ServiceHub.GetAPIActionConfigurationManager()

    if APIActionConfigurationManager == None
        Debug.Trace("[ACTION SERVICE] Configuration manager missing.")
        return False
    endif

    if APIActionConfigurationManager.IsConfigurationReady()

        Debug.Trace("[ACTION SERVICE] Ready. Count=" + APIActionConfigurationManager.GetActionCount())

        return True

    endif

    Debug.Trace("[ACTION SERVICE] Attempting initialization.")

    Bool ready = ServiceHub.InitializeAPIActionConfigurationManager()

    Debug.Trace("[ACTION SERVICE] Initialization result=" + ready + " Count=" + APIActionConfigurationManager.GetActionCount())

    return ready

EndFunction

Int Function BuildAPIActionArgumentArray()

    if APIManager == None || APIActionSelectedFunctionObject <= 0
        return 0
    endif

    if !APIActionArgumentArraysReady
        return 0
    endif

    if APIActionArgumentFunctionObject != APIActionSelectedFunctionObject
        return 0
    endif

    Int count = APIManager.GetParameterCount(APIActionSelectedFunctionObject)

    if count < 0 || count > 8 || count != APIActionArgumentCount
        return 0
    endif

    Int arguments = JArray.object()
    Int i = 0

    While i < count

        Int parameter = APIManager.GetParameterByIndex(APIActionSelectedFunctionObject, i)

        if parameter <= 0
            return 0
        endif

        String kind = APIManager.GetParameterType(parameter)
        String value = APIActionArgumentValues[i]

        Int entry = JMap.object()

        JMap.setStr(entry, "type", kind)

        if kind == "Int"

            if value == ""
                return 0
            endif

            JMap.setInt(entry, "intValue", value as Int)

        elseif kind == "Float"

            if value == ""
                return 0
            endif

            JMap.setFlt(entry, "floatValue", value as Float)

        elseif kind == "Bool"

            if value == "True" || value == "1"
                JMap.setInt(entry, "boolValue", 1)
            elseif value == "False" || value == "0"
                JMap.setInt(entry, "boolValue", 0)
            else
                return 0
            endif

        elseif kind == "String"

            if StringUtil.Find(value, "|") >= 0
                return 0
            endif

            if value == "" && i == count - 1
                return 0
            endif

            JMap.setStr(entry, "stringValue", value)

        elseif IsArgumentCatalogueType(kind)

            if value == "" || StringUtil.Find(value, "|") >= 0
                Debug.Notification("[PSF] Select a valid " + kind + " argument.")
                return 0
            endif

            PSFAPIExecutionManager recordValidator = None

            if ServiceHub != None
                recordValidator = ServiceHub.GetAPIExecutionManager()
            endif

            if recordValidator == None
                Debug.Notification("[PSF] API runtime unavailable.")
                return 0
            endif

            if !recordValidator.ValidateAPIArgumentValue(kind, value)
                Debug.Notification("[PSF] Invalid " + kind + " argument.")
                return 0
            endif

            if kind == "Spell"
                JMap.setStr(entry, "spellValue", value)
            else
                JMap.setStr(entry, "formValue", value)
            endif

        elseif kind == "Actor" || kind == "ObjectReference"

            Int referenceMode = APIActionArgumentReferenceModes[i]

            if referenceMode < 1 || referenceMode > 4
                Debug.Notification("[PSF] Select a reference argument.")
                return 0
            endif

            JMap.setInt(entry, "referenceMode", referenceMode)

            if referenceMode == 3

                ObjectReference capturedRef = APIActionArgumentReferences[i]

                if capturedRef == None
                    return 0
                endif

                if kind == "Actor"
                    if (capturedRef as Actor) == None
                        return 0
                    endif
                endif

                JMap.setForm(entry, "referenceForm", capturedRef)

            endif

        else

            Debug.Notification("[PSF] Unsupported argument type: " + kind)
            return 0

        endif

        JArray.addObj(arguments, entry)

        i += 1

    EndWhile

    return arguments

EndFunction

Int Function BuildAPIActionEntry()

    if !ValidateLiveActionEditorSelection()
        Debug.Notification("[PSF] Live API action signature mismatch.")
        return 0
    endif

    if APIManager == None
        return 0
    endif

    if APIActionSelectedScriptObject <= 0 || APIActionSelectedFunctionObject <= 0
        Debug.Notification("[PSF] Select an API function first.")
        return 0
    endif

    if NewAPIActionName == ""
        Debug.Notification("[PSF] Enter an action name.")
        return 0
    endif

    String apiScriptName = APIManager.GetScriptName(APIActionSelectedScriptObject)
    String functionName = APIManager.GetFunctionName(APIActionSelectedFunctionObject)
    String returnType = APIManager.GetFunctionReturnType(APIActionSelectedFunctionObject)

    if returnType == "" || returnType == "Void"
        returnType = "None"
    endif

    Bool functionIsGlobal = APIManager.IsFunctionGlobal(APIActionSelectedFunctionObject)

    String targetMode = "G"
    String targetFormID = "0"
    String targetPlugin = ""

    if functionIsGlobal

        if NewAPIActionTargetType != 0
            Debug.Notification("[PSF] Global invocation required.")
            return 0
        endif

    else

        if NewAPIActionTargetType != 1
            Debug.Notification("[PSF] Instance invocation required.")
            return 0
        endif

        if NewAPIActionTargetReference == None
            Debug.Notification("[PSF] Select an instance target.")
            return 0
        endif

        targetMode = "I"

        if apiScriptName == "Spell"

            if (NewAPIActionTargetReference as Spell) == None
                return 0
            endif

            if APIActionSelectedSpellPlugin == "" || APIActionSelectedSpellLocalFormID == ""
                Debug.Notification("[PSF] Reselect the target Spell.")
                return 0
            endif

            apiScriptName = "Spell"
            targetPlugin = APIActionSelectedSpellPlugin
            targetFormID = APIActionSelectedSpellLocalFormID

        elseif apiScriptName == "Actor" || apiScriptName == "ObjectReference"

            ObjectReference persistentTarget = NewAPIActionTargetReference as ObjectReference

            if persistentTarget == None
                Debug.Notification("[PSF] Invalid reference target.")
                return 0
            endif

            if apiScriptName == "Actor"
                if (persistentTarget as Actor) == None
                    Debug.Notification("[PSF] Select a valid Actor target.")
                    return 0
                endif
            endif

            if ServiceHub == None
                Debug.Notification("[PSF] ServiceHub unavailable.")
                return 0
            endif

            PSFAPIExecutionManager executionManager = ServiceHub.GetAPIExecutionManager()

            if executionManager == None
                Debug.Notification("[PSF] API Execution Manager unavailable.")
                return 0
            endif

            targetPlugin = executionManager.GetPersistentReferencePlugin(persistentTarget)
            targetFormID = executionManager.GetPersistentReferenceLocalID(persistentTarget)

            if targetPlugin == "" || targetFormID == ""
                Debug.Notification("[PSF] Target cannot be saved as a persistent reference.")
                return 0
            endif

        else

            Debug.Notification("[PSF] Unsupported instance target type.")
            return 0

        endif

    endif

    Int arguments = BuildAPIActionArgumentArray()

    if arguments <= 0
        Debug.Notification("[PSF] Invalid action arguments.")
        return 0
    endif

    Int entry = JMap.object()

    JMap.setStr(entry, "name", NewAPIActionName)
    JMap.setStr(entry, "script", apiScriptName)
    JMap.setStr(entry, "function", functionName)
    JMap.setStr(entry, "returnType", returnType)
    JMap.setStr(entry, "targetMode", targetMode)
    JMap.setStr(entry, "targetFormID", targetFormID)
    JMap.setObj(entry, "arguments", arguments)

    if targetPlugin != ""
        JMap.setStr(entry, "targetPlugin", targetPlugin)
    endif

    if NewAPIActionEnabled
        JMap.setInt(entry, "enabled", 1)
    else
        JMap.setInt(entry, "enabled", 0)
    endif

    return entry

EndFunction

Function SaveConfiguredAPIAction()

    if !EnsureAPIActionConfigurationReady()

        ShowMessage("Argus: API Action configuration unavailable. Check PSF_APIActions.json and Papyrus log.", False)
        return

    endif

    Int entry = BuildAPIActionEntry()

    if entry <= 0
        ShowMessage("Argus: Invalid action configuration. Check function, target, arguments and name.", False)
        return
    endif

    JValue.retain(entry)

    if EditingAPIActionID >= 10000

        Bool updated = APIActionConfigurationManager.UpdateAction(EditingAPIActionID, entry)

        JValue.release(entry)

        if !updated

            ShowMessage("Argus: Failed to update API Action. Check Papyrus log.", False)
            return

        endif

        SelectedSavedAPIActionID = EditingAPIActionID

        Debug.Notification("[PSF] API Action updated.")
        Debug.Trace("[PSF API ACTION] Updated action ID = " + EditingAPIActionID)

    else

        Int newID = APIActionConfigurationManager.AddAction(entry)

        JValue.release(entry)

        if newID < 10000

            ShowMessage("Argus: Failed to save API Action. Check Papyrus log.", False)
            return

        endif

        EditingAPIActionID = newID
        SelectedSavedAPIActionID = newID

        Debug.Notification("[PSF] API Action saved.")
        Debug.Trace("[PSF API ACTION] Saved action ID = " + newID)

    endif

EndFunction


;==============================================================================
; SAVED API ACTION SELECTION
;==============================================================================

String Function GetSavedAPIActionName()

    if !EnsureAPIActionConfigurationReady()
        return "Unavailable"
    endif

    Int entry = APIActionConfigurationManager.GetActionByID(SelectedSavedAPIActionID)

    if entry <= 0
        return "Select Action"
    endif

    return JMap.getStr(entry, "name", "Unnamed Action")

EndFunction

String[] Function GetSavedAPIActionOptions()

    if !EnsureAPIActionConfigurationReady()
        String[] unavailable = new String[1]
        unavailable[0] = "Unavailable"
        return unavailable
    endif

    Int count = APIActionConfigurationManager.GetActionCount()

    if count <= 0
        String[] emptyOptions = new String[1]
        emptyOptions[0] = "No Saved Actions"
        return emptyOptions
    endif

    String[] options = Utility.CreateStringArray(count)
    Int i = 0

    While i < count
        Int entry = APIActionConfigurationManager.GetActionByIndex(i)
        options[i] = JMap.getStr(entry, "name", "Unnamed Action")
        i += 1
    EndWhile

    return options

EndFunction

Int Function GetSavedAPIActionMenuIndex()

    if !EnsureAPIActionConfigurationReady()
        return 0
    endif

    Int count = APIActionConfigurationManager.GetActionCount()
    Int i = 0

    While i < count
        Int entry = APIActionConfigurationManager.GetActionByIndex(i)

        if JMap.getInt(entry, "id", -1) == SelectedSavedAPIActionID
            return i
        endif

        i += 1
    EndWhile

    return 0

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

    if aiEntry <= 0 || ServiceHub == None
        return None
    endif

    PSFAPIExecutionManager executionManager = ServiceHub.GetAPIExecutionManager()

    if executionManager == None
        return None
    endif

    return executionManager.ResolveSavedAPIActionTarget(aiEntry)

EndFunction


Function RestoreSavedAPIActionArguments(Int aiEntry)

    Int args = JMap.getObj(aiEntry, "arguments")
    Int count = JArray.count(args)
    Int i = 0

    ResetAPIActionReferenceArguments()

    While i < count && i < 8

        Int arg = JArray.getObj(args, i)
        String kind = JMap.getStr(arg, "type")

        if kind == "Int"

            APIActionArgumentValues[i] = JMap.getInt(arg, "intValue") as String

        elseif kind == "Float"

            APIActionArgumentValues[i] = JMap.getFlt(arg, "floatValue") as String

        elseif kind == "Bool"

            if JMap.getInt(arg, "boolValue") == 1
                APIActionArgumentValues[i] = "True"
            else
                APIActionArgumentValues[i] = "False"
            endif

        elseif kind == "String"

            APIActionArgumentValues[i] = JMap.getStr(arg, "stringValue")

        elseif kind == "Spell"

            APIActionArgumentValues[i] = JMap.getStr(arg, "spellValue")

        elseif kind == "Form" || kind == "Perk" || kind == "Faction"

            APIActionArgumentValues[i] = JMap.getStr(arg, "formValue")

        elseif kind == "Actor" || kind == "ObjectReference"

            Int referenceMode = JMap.getInt(arg, "referenceMode")

            APIActionArgumentReferenceModes[i] = referenceMode

            if referenceMode == 3

                APIActionArgumentReferences[i] = JMap.getForm(arg, "referenceForm") as ObjectReference

            endif

        endif

        i += 1

    EndWhile

    APIActionArgumentFunctionObject = APIActionSelectedFunctionObject
    APIActionArgumentCount = count

EndFunction


Function LoadSelectedAPIAction()

    Int liveRoot = 0

    if !EnsureAPIActionConfigurationReady() || APIManager == None
        if liveRoot > 0
            JValue.release(liveRoot)
        endif
        return
    endif

    Int entry = APIActionConfigurationManager.GetActionByID(SelectedSavedAPIActionID)

    if entry <= 0
        Debug.Notification("[PSF] Select a saved action.")
        if liveRoot > 0
            JValue.release(liveRoot)
        endif
        return
    endif

    Int savedID = JMap.getInt(entry, "id", -1)
    String apiScriptName = JMap.getStr(entry, "script")
    String functionName = JMap.getStr(entry, "function")

    Int scriptIndex = APIManager.FindScriptIndex(apiScriptName)
    Int functionIndex = -1
    Int scriptObject = 0
    Int functionObject = 0
    Int i = 0

    if scriptIndex >= 0

        scriptObject = APIManager.GetScriptByIndex(scriptIndex)

        if APIManager.IsNativeSearchReady()
            functionIndex = PSFAPISearch.FindFunctionExact(scriptIndex, functionName)

            if functionIndex >= 0
                functionObject = APIManager.GetFunctionByIndex(scriptObject, functionIndex)
            endif

        else

            Int functionCount = APIManager.GetFunctionCount(scriptObject)

            While i < functionCount && functionIndex < 0
                Int candidateFunction = APIManager.GetFunctionByIndex(scriptObject, i)

                if APIManager.GetFunctionName(candidateFunction) == functionName
                    functionIndex = i
                    functionObject = candidateFunction
                endif

                i += 1
            EndWhile

        endif

    endif

    if functionObject <= 0

        liveRoot = BuildLiveActionEditorMetadata(entry)

        if liveRoot <= 0
            Debug.Notification("[PSF] Saved API action unavailable or signature mismatch.")
            if liveRoot > 0
                JValue.release(liveRoot)
            endif
            return
        endif

        scriptObject = liveRoot
        functionObject = APIManager.GetFunctionByIndex(liveRoot, 0)

        scriptIndex = -1
        functionIndex = -1

        if functionObject <= 0
            if liveRoot > 0
                JValue.release(liveRoot)
            endif
            return
        endif

    endif

    if APIManager.GetFunctionName(functionObject) != functionName
        Debug.Notification("[PSF] Saved function mapping mismatch.")
        if liveRoot > 0
            JValue.release(liveRoot)
        endif
        return
    endif

    Int args = JMap.getObj(entry, "arguments")
    Int count = JArray.count(args)

    if count < 0 || count > 8 || count != APIManager.GetParameterCount(functionObject)
        Debug.Notification("[PSF] Saved argument count mismatch.")
        if liveRoot > 0
            JValue.release(liveRoot)
        endif
        return
    endif

    i = 0

    While i < count

        Int parameter = APIManager.GetParameterByIndex(functionObject, i)
        Int arg = JArray.getObj(args, i)

        if parameter <= 0 || arg <= 0
            if liveRoot > 0
                JValue.release(liveRoot)
            endif
            return
        endif

        if APIManager.GetParameterType(parameter) != JMap.getStr(arg, "type")
            Debug.Notification("[PSF] Saved argument type mismatch.")
            if liveRoot > 0
                JValue.release(liveRoot)
            endif
            return
        endif

        i += 1

    EndWhile

    String targetMode = JMap.getStr(entry, "targetMode")
    Form restoredTarget = None

    if APIManager.IsFunctionGlobal(functionObject)

        if targetMode != "G"
            Debug.Notification("[PSF] Saved invocation mode mismatch.")
            if liveRoot > 0
                JValue.release(liveRoot)
            endif
            return
        endif

    else

        if targetMode != "I"
            Debug.Notification("[PSF] Saved invocation mode mismatch.")
            if liveRoot > 0
                JValue.release(liveRoot)
            endif
            return
        endif

        restoredTarget = ResolveSavedAPIActionTarget(entry)

    endif

    JValue.retain(entry)

    ClearAPIActionEditor()
    ArgusLiveActionEditorRoot = liveRoot

    EditingAPIActionID = savedID
    SelectedSavedAPIActionID = savedID

    APIActionSelectedScriptIndex = scriptIndex
    APIActionSelectedScriptObject = scriptObject
    APIActionSelectedFunctionIndex = functionIndex
    APIActionSelectedFunctionObject = functionObject

    NewAPIActionName = JMap.getStr(entry, "name")
    NewAPIActionEnabled = JMap.getInt(entry, "enabled") == 1

    if targetMode == "I"

        NewAPIActionTargetType = 1
        NewAPIActionTargetReference = restoredTarget

        if apiScriptName == "Spell"

            APIActionSelectedSpellPlugin = JMap.getStr(entry, "targetPlugin")
            APIActionSelectedSpellLocalFormID = JMap.getStr(entry, "targetFormID")

            if restoredTarget != None
                APIActionSelectedSpellLabel = restoredTarget.GetName()
            endif

        endif

        if restoredTarget == None
            Debug.Notification("[PSF] Reselect missing instance target.")
        endif

    endif

    RestoreSavedAPIActionArguments(entry)

    JValue.release(entry)

    Debug.Notification("[PSF] Loaded action: " + NewAPIActionName)

    ForcePageReset()

EndFunction


Function DeleteSelectedAPIAction()

    if !EnsureAPIActionConfigurationReady()
        return
    endif

    Int actionID = SelectedSavedAPIActionID

    if actionID < 10000
        Debug.Notification("[PSF] Select a saved action.")
        return
    endif

    Int entry = APIActionConfigurationManager.GetActionByID(actionID)

    if entry <= 0
        Debug.Notification("[PSF] Saved action not found.")
        return
    endif

    String actionName = JMap.getStr(entry, "name", "Unnamed Action")

    if !ShowMessage("Delete API Action: " + actionName + "?", True, "Delete", "Cancel")
        return
    endif

    if MCMData == None || MCMData.RCDependencyUsed(actionID, True)
        ShowMessage("API action is referenced by a rule or global rules are unavailable. Remove references before deleting.", False)
        return
    endif
    if !APIActionConfigurationManager.DeleteAction(actionID)
        Debug.Notification("[PSF] Failed to delete API Action.")
        return
    endif

    if EditingAPIActionID == actionID
        ClearAPIActionEditor()
    endif

    SelectedSavedAPIActionID = -1

    Debug.Notification("[PSF] Deleted action: " + actionName)
    Debug.Trace("[PSF API ACTION] Deleted action ID = " + actionID)

    ForcePageReset()

EndFunction


Int Function GetLegacyActionCount()

    if ActionManager == None
        return 0
    endif

    return ActionManager.GetActionCount()

EndFunction


Int Function GetConfiguredAPIActionCount()

    if !EnsureAPIActionConfigurationReady()
        return 0
    endif

    return APIActionConfigurationManager.GetActionCount()

EndFunction


Int Function GetUnifiedActionCount()

    return GetLegacyActionCount() + GetConfiguredAPIActionCount()

EndFunction


; ============================================================
; Dedicated Rule API Input Adapter Selection
; ============================================================

Bool Function IsRuleAPIInputCompatible(Int aiEntry, Bool abNumeric)

    ; Display all saved API inputs.
    return aiEntry > 0

EndFunction

Int Function GetRuleAPIInputCount(Bool abNumeric)
    if APIConfigurationManager == None
        return 0
    endif

    Int total = APIConfigurationManager.GetAdapterCount()
    Int count = 0
    Int i = 0

    While i < total
        if IsRuleAPIInputCompatible(APIConfigurationManager.GetAdapterByIndex(i), abNumeric)
            count += 1
        endif
        i += 1
    EndWhile

    return count
EndFunction

Int Function GetRuleAPIInputIDByIndex(Int aiIndex, Bool abNumeric)
    if APIConfigurationManager == None || aiIndex < 0
        return -1
    endif

    Int total = APIConfigurationManager.GetAdapterCount()
    Int matched = 0
    Int i = 0
    Int entry

    While i < total
        entry = APIConfigurationManager.GetAdapterByIndex(i)

        if IsRuleAPIInputCompatible(entry, abNumeric)
            if matched == aiIndex
                return JMap.getInt(entry, "id", -1)
            endif
            matched += 1
        endif

        i += 1
    EndWhile

    return -1
EndFunction

String Function GetRuleAPIInputName(Int aiAdapterID)
    if APIConfigurationManager == None
        return "Unavailable"
    endif

    Int entry = APIConfigurationManager.GetAdapterByID(aiAdapterID)

    if entry <= 0
        return "Select API Input"
    endif

    return JMap.getStr(entry, "name", "Unnamed Adapter")
EndFunction

String[] Function GetRuleAPIInputOptions(Bool abNumeric)
    Int count = GetRuleAPIInputCount(abNumeric)


    if count <= 0
        String[] emptyOptions = new String[1]
        emptyOptions[0] = "No compatible API inputs"
        return emptyOptions
    endif

    String[] options = Utility.CreateStringArray(count)
    Int i = 0
    Int adapterID

    While i < count
        adapterID = GetRuleAPIInputIDByIndex(i, abNumeric)
        options[i] = GetRuleAPIInputName(adapterID)


        i += 1
    EndWhile


    return options
EndFunction

Int Function GetRuleAPIInputMenuIndex(Int aiAdapterID, Bool abNumeric)
    Int count = GetRuleAPIInputCount(abNumeric)
    Int i = 0

    While i < count
        if GetRuleAPIInputIDByIndex(i, abNumeric) == aiAdapterID
            return i
        endif
        i += 1
    EndWhile

    return 0
EndFunction


String Function GetRuleInputTypeText(Int aiType)

    if aiType == 1
        return "API Input"
    elseif aiType == 2
        return "Key Input"
    endif

    return "PSF Adapter"

EndFunction

String[] Function GetRuleInputTypeOptions(Bool abNumeric = False)

    String[] options

    if abNumeric
        options = new String[2]
    else
        options = new String[3]
    endif

    options[0] = "PSF Adapter"
    options[1] = "API Input"

    if !abNumeric
        options[2] = "Key Input"
    endif

    return options

EndFunction

String Function RuleActionTypeText(Int aiType)
    if aiType == 1
        return "API Action"
    endif
    return "Legacy Action"
EndFunction
String Function ResolveRuleInputNamespace(Int aiID, Bool abNumeric)
    if APIConfigurationManager == None
        return ""
    endif
    Int entry = APIConfigurationManager.GetAdapterByID(aiID)
    if IsRuleAPIInputCompatible(entry, abNumeric)
        return JMap.getStr(entry, "namespace")
    endif
    return ""
EndFunction
Bool Function IsSavedRuleActionEnabled(Int aiID)
    if aiID < 10000 || !EnsureAPIActionConfigurationReady()
        return False
    endif
    Int entry = APIActionConfigurationManager.GetActionByID(aiID)
    return entry > 0 && JMap.getInt(entry, "enabled") == 1
EndFunction
String[] Function RuleSavedActionOptions()
    Int count = 0
    if EnsureAPIActionConfigurationReady()
        count = APIActionConfigurationManager.GetActionCount()
    endif
    String[] options = Utility.CreateStringArray(count + 1)
    options[0] = "Select API Action"
    Int i = 0
    While i < count
        Int entry = APIActionConfigurationManager.GetActionByIndex(i)
        options[i + 1] = JMap.getStr(entry, "name")
        if JMap.getInt(entry, "enabled") != 1
            options[i + 1] = options[i + 1] + " (disabled)"
        endif
        i += 1
    EndWhile
    return options
EndFunction
Int Function RuleSavedActionID(Int aiIndex)
    if aiIndex <= 0 || !EnsureAPIActionConfigurationReady()
        return -1
    endif
    Int entry = APIActionConfigurationManager.GetActionByIndex(aiIndex - 1)
    return JMap.getInt(entry, "id", -1)
EndFunction


; Retrieve the registered API adapter for manual input testing.
PSFAPIAdapter Function GetRuntimeAPIAdapter()
    if ServiceHub == None
        return None
    endif

    PSFAdapterManager manager = ServiceHub.GetAdapterManager()
    if manager == None
        return None
    endif

    Int i = 0
    While i < manager.GetAdapterCount()
        PSFAdapter registered = manager.GetAdapterByIndex(i)
        if registered != None
            if registered.GetAdapterID() == "psf.api"
                return registered as PSFAPIAdapter
            endif
        endif
        i += 1
    EndWhile

    return None
EndFunction


; Execute a configured API input without saving or publishing a state.
String Function ExecuteConfiguredAPIInput()

    if !ValidateLiveInputEditorSelection()
        return "ERROR: Live API signature changed or unavailable"
    endif


    if APIManager == None || ServiceHub == None
        return "ERROR: API services unavailable"
    endif

    if BooleanAPISelectedScriptObject <= 0 || BooleanAPISelectedFunctionObject <= 0
        return "ERROR: Select an API function"
    endif

    PSFAPIAdapter runtimeAdapter = GetRuntimeAPIAdapter()
    PSFAPIExecutionManager executionManager = ServiceHub.GetAPIExecutionManager()

    if runtimeAdapter == None || executionManager == None
        return "ERROR: API runtime unavailable"
    endif

    String apiScriptName = APIManager.GetScriptName(BooleanAPISelectedScriptObject)
    String functionName = APIManager.GetFunctionName(BooleanAPISelectedFunctionObject)
    String returnType = APIManager.GetFunctionReturnType(BooleanAPISelectedFunctionObject)

    if returnType != "Bool" && returnType != "Int" && returnType != "Float"
        return "ERROR: Unsupported return type"
    endif

    String eligibilityError = APIManager.GetRuntimeAPIEligibilityError(apiScriptName, BooleanAPISelectedFunctionObject)
    if eligibilityError != ""
        return "ERROR: " + eligibilityError
    endif

    String targetMode = "G"
    String targetFormID = "0"

    if APIManager.IsFunctionGlobal(BooleanAPISelectedFunctionObject)
        if NewAPIAdapterTargetType != 0
            return "ERROR: Global invocation required"
        endif
    else
        if NewAPIAdapterTargetType != 1
            return "ERROR: Instance invocation required"
        endif
    endif

    if NewAPIAdapterTargetType == 1

        if NewAPIAdapterTargetReference == None
            return "ERROR: Select an instance target"
        endif

        if apiScriptName == "Actor"

            if (NewAPIAdapterTargetReference as Actor) == None
                return "ERROR: Invalid Actor target"
            endif

        elseif apiScriptName != "ObjectReference"

            return "ERROR: Unsupported instance target type"

        endif

        targetFormID = EncodeAPIRuntimeFormID(NewAPIAdapterTargetReference)

        if targetFormID == ""
            return "ERROR: Invalid target FormID"
        endif

        targetMode = "I"

    endif

    Int arguments = BuildAPIAdapterArgumentArray()

    if arguments <= 0
        return "ERROR: Could not build arguments"
    endif

    String encodedArguments = runtimeAdapter.EncodeAPIArguments(arguments)
    JValue.release(arguments)

    if encodedArguments == ""
        return "ERROR: Could not encode arguments"
    endif

    if !PSFAPIExecutionManager.BridgeIsReady()
        return "ERROR: Native bridge unavailable"
    endif

    String payload = executionManager.BuildGenericAPIPayload(targetMode, apiScriptName, functionName, targetFormID, returnType, encodedArguments)

    if payload == ""
        return "ERROR: Invalid execution payload"
    endif

    Debug.Trace("[PSF API INPUT] Payload = " + payload)

    ; Do not accumulate requests if an earlier request timed out.
    if APIInputOutstandingRequest > 0
        if !PSFAPIExecutionManager.IsAPIRequestComplete(APIInputOutstandingRequest)
            return "ERROR: Previous request still pending"
        endif

        if !PSFAPIExecutionManager.ReleaseAPIRequest(APIInputOutstandingRequest)
            return "ERROR: Previous request cleanup failed"
        endif

        APIInputOutstandingRequest = 0
    endif

    Int requestID = PSFAPIExecutionManager.BeginGenericAPIRequest(payload)

    if requestID <= 0
        return "ERROR: Request dispatch failed"
    endif

    APIInputOutstandingRequest = requestID

    Int pollCount = 0

    While pollCount < 20 && !PSFAPIExecutionManager.IsAPIRequestComplete(requestID)
        Utility.WaitMenuMode(0.25)
        pollCount += 1
    EndWhile

    if !PSFAPIExecutionManager.IsAPIRequestComplete(requestID)
        return "ERROR: Request timed out"
    endif

    String result = ""

    if !PSFAPIExecutionManager.DidAPIRequestSucceed(requestID)
        result = "ERROR: Native execution failed"

    elseif PSFAPIExecutionManager.GetAPIRequestResultType(requestID) != returnType
        result = "ERROR: Return type mismatch"

    elseif returnType == "Bool"
        result = PSFAPIExecutionManager.GetAPIRequestBoolResult(requestID) as String

    elseif returnType == "Int"
        result = PSFAPIExecutionManager.GetAPIRequestIntResult(requestID) as String

    elseif returnType == "Float"
        result = PSFAPIExecutionManager.GetAPIRequestFloatResult(requestID) as String

    endif

    if PSFAPIExecutionManager.ReleaseAPIRequest(requestID)
        APIInputOutstandingRequest = 0
    else
        return "ERROR: Request cleanup failed"
    endif

    Debug.Trace("[PSF API INPUT] Function = " + apiScriptName + "." + functionName)
    Debug.Trace("[PSF API INPUT] Return type = " + returnType)
    Debug.Trace("[PSF API INPUT] Result = " + result)

    return result

EndFunction


Function QueueAPIInputTest()

    if APIInputTestPending || APIInputTestRunning
        Debug.Notification("[PSF] Input test already pending or running.")
        return
    endif

    if APIActionTestPending || APIActionTestRunning
        Debug.Notification("[PSF] An action test is pending or running.")
        return
    endif

    if BooleanAPISelectedScriptObject <= 0 || BooleanAPISelectedFunctionObject <= 0
        Debug.Notification("[PSF] Select an API function first.")
        return
    endif

    if !ShowMessage("Test this API function once after closing the menu? Only test functions you trust.", True)
        return
    endif
    APIInputTestPending = True
    APIInputLastResult = "Awaiting execution"
    APIInputTestStatus = "QUEUED"

    Debug.Trace("[PSF API INPUT] Manual test queued.")
    Debug.Notification("[PSF] Close the menu to execute the input test.")

EndFunction


Function RunAPIInputTestInMenu()

    PSFLogging.SetCategoryEnabled(8, True)
    PSFLogging.WriteLog(8, "[API TEST DIAG] Entered input test")
    PSFLogging.WriteLog(8, "[API TEST DIAG] InputPending=" + APIInputTestPending + " InputRunning=" + APIInputTestRunning)
    PSFLogging.WriteLog(8, "[API TEST DIAG] ActionPending=" + APIActionTestPending + " ActionRunning=" + APIActionTestRunning)

    if APIInputTestPending || APIInputTestRunning
        PSFLogging.WriteLog(8, "[API TEST DIAG] Blocked by input test flags")
        Debug.Notification("[Argus] Input test already pending or running.")
        return
    endif

    if APIActionTestPending || APIActionTestRunning
        PSFLogging.WriteLog(8, "[API TEST DIAG] Blocked by action test flags")
        Debug.Notification("[PSF] Action test pending or running.")
        return
    endif

    APIInputTestRunning = True
    APIInputTestStatus = "RUNNING"
    APIInputLastResult = "Reading..."

    PSFLogging.WriteLog(8, "[API TEST DIAG] Starting execution")

    APIInputLastResult = ExecuteConfiguredAPIInput()

    PSFLogging.WriteLog(8, "[API TEST DIAG] Result=" + APIInputLastResult)

    if StringUtil.Find(APIInputLastResult, "ERROR:") == 0
        APIInputTestStatus = "FAILED"
    else
        APIInputTestStatus = "SUCCESS"
    endif

    APIInputTestRunning = False

    PSFLogging.WriteLog(8, "[API TEST DIAG] Status=" + APIInputTestStatus)

EndFunction


String Function GetAPIInputEditorModeText()
    if EditingAPIAdapterID > 0
        return "EDIT MODE (ID " + EditingAPIAdapterID + ")"
    endif
    return "NEW ADAPTER"
EndFunction

Function SetAPIInputEditorInfoText(String asHelp)
    String modeText = GetAPIInputEditorModeText()
    if asHelp != ""
        modeText += ": " + asHelp
    endif
    SetInfoText(modeText)
EndFunction

; Context-sensitive guidance for API Input configuration.
Function ShowAPIInputOptionHelp(Int aiOption)

    if aiOption < 0
        SetAPIInputEditorInfoText("")
        return
    endif

    if aiOption == OptionAPIAdapterPriority
        SetAPIInputEditorInfoText("Priority orders due inputs. Changing priority sets a suggested interval: High 0.1, Normal 0.5, Low 2.0 sec. You can edit the interval. Save to apply.")
        return
    endif

    if aiOption == OptionAPIAdapterInterval
        SetAPIInputEditorInfoText("Requested polling interval in seconds. Minimum 0.1 sec; actual interval depends on polling load. Save to apply.")
        return
    endif

    if aiOption == OptionAPIAdapterSavedSelection
        SetAPIInputEditorInfoText("Choose a saved adapter. Selection alone does not replace the current editor. Disable it and use Load Selected to edit.")
        return
    endif

    if aiOption == OptionAPIAdapterLoad
        SetAPIInputEditorInfoText("Load the selected disabled adapter, including its saved priority, into the editor. Replaces the current draft.")
        return
    endif

    if aiOption == OptionAPIAdapterNew
        SetAPIInputEditorInfoText("Clear the editor and switch to new adapter mode. Saved adapters are not deleted.")
        return
    endif

    if aiOption == OptionAPIAdapterSave
        if EditingAPIAdapterID > 0
            SetAPIInputEditorInfoText("Save Changes updates the loaded adapter, not the selected item in the saved adapter list.")
        else
            SetAPIInputEditorInfoText("Save creates a new adapter.")
        endif
        return
    endif

    if aiOption == OptionAPIInputTest
        SetAPIInputEditorInfoText("Execute the configured input and display its current value without closing the menu.")
        return
    endif

    if aiOption == OptionBooleanAPIFunction
        if APIManager != None && BooleanAPISelectedFunctionObject > 0
            SetAPIInputEditorInfoText(APIManager.GetFunctionDeclaration(BooleanAPISelectedFunctionObject))
        else
            SetAPIInputEditorInfoText("Select an API input function.")
        endif
        return
    endif

    Int slot = GetAPIArgumentOptionIndex(aiOption)

    if slot < 0 || APIManager == None || BooleanAPISelectedFunctionObject <= 0
        SetAPIInputEditorInfoText("")
        return
    endif

    Int parameter = APIManager.GetParameterByIndex(BooleanAPISelectedFunctionObject, slot)

    if parameter <= 0
        SetAPIInputEditorInfoText("")
        return
    endif

    String parameterName = APIManager.GetParameterName(parameter)
    String parameterType = APIManager.GetParameterType(parameter)
    String apiInputScriptName = APIManager.GetScriptName(BooleanAPISelectedScriptObject)
    String functionName = APIManager.GetFunctionName(BooleanAPISelectedFunctionObject)

    String helpText = "Parameter: " + parameterName + " (" + parameterType + "). "

    if parameterType == "String"

        if apiInputScriptName == "Actor" && (functionName == "GetActorValue" || functionName == "GetBaseActorValue" || functionName == "GetActorValuePercentage")

            helpText += "Examples: Health, Magicka, Stamina, CarryWeight, SpeedMult, Sneak, Smithing, OneHanded, MagicResist, DamageResist."

        elseif functionName == "GetAnimationVariableBool" || functionName == "GetAnimationVariableInt" || functionName == "GetAnimationVariableFloat"

            helpText += "Enter an animation graph variable name. Examples: IsMoving, IsSprinting. Availability depends on the animation graph."

        else

            helpText += "Enter function-specific text without quotation marks."

        endif

    elseif parameterType == "Bool"

        helpText += "Examples: True, False, 1, 0."

    elseif parameterType == "Int"

        helpText += "Enter a whole number. Examples: 0, 1, 10, -5."

    elseif parameterType == "Float"

        helpText += "Enter a decimal number. Examples: 0.5, 1.0, 100.0, -2.5."

    elseif parameterType == "Spell"

        helpText += "Enter the spell identifier in the format required by the API."

    else

        helpText += "Refer to the function declaration for the required input."

    endif

    SetAPIInputEditorInfoText(helpText)

EndFunction


;==============================================================================
; REGISTERED RULE STATE FILTERING
;==============================================================================

Int[] RegisteredRuleStateIDs

; PHASE 145.5B: Keep legacy namespaces registered, but do not offer them for new rules.
; PHASE 145.6A: Exclude bundled Wetness development states from beta UI.
Bool Function IsBetaHiddenWetnessState(String asNamespace)
    return asNamespace == "wetfunction.player.wetness" || asNamespace == "psf.player.wetness" || asNamespace == "test.wetness"
EndFunction

Bool Function IsUnsupportedMovementRuleState(String asNamespace)
    return asNamespace == "psf.player.walking" || asNamespace == "psf.player.jumping" || asNamespace == "psf.player.sleeping" || IsBetaHiddenWetnessState(asNamespace)
EndFunction

String[] Function GetRegisteredRuleStateOptions(Bool abNumeric, Int aiInputType = 0)

    String[] emptyOptions = new String[1]
    emptyOptions[0] = "No compatible registered states"

    RegisteredRuleStateIDs = new Int[1]
    RegisteredRuleStateIDs[0] = -1

    if Registry == None
        return emptyOptions
    endif

    Int total = Registry.GetStateCount()

    if total <= 0
        return emptyOptions
    endif

    Int[] matchedIDs = Utility.CreateIntArray(total)
    String[] matchedNames = Utility.CreateStringArray(total)

    Int count = 0
    Int i = 0
    String ns
    String valueType
    Bool compatible

    While i < total

        ns = Registry.GetNamespaceByIndex(i)
        valueType = Registry.GetTypeByIndex(i)

        compatible = False

        if aiInputType == 2

            if StringUtil.Find(ns, "psf.keys.") == 0 && !abNumeric
                compatible = True
            endif

        elseif aiInputType == 0

            if StringUtil.Find(ns, "psf.api.entry.") != 0 && StringUtil.Find(ns, "psf.keys.") != 0 && !IsUnsupportedMovementRuleState(ns)
                compatible = True
            endif

        endif

        if compatible
            matchedIDs[count] = Registry.GetStateIDByIndex(i)
            matchedNames[count] = Registry.GetProviderByIndex(i) + " -> " + Registry.GetDisplayNameByIndex(i)
            count += 1
        endif

        i += 1

    EndWhile

    if count == 0
        return emptyOptions
    endif

    RegisteredRuleStateIDs = Utility.CreateIntArray(count)
    String[] options = Utility.CreateStringArray(count)

    i = 0

    While i < count
        RegisteredRuleStateIDs[i] = matchedIDs[i]
        options[i] = matchedNames[i]
        i += 1
    EndWhile

    return options

EndFunction


Int Function GetRegisteredRuleStateMenuIndex(Int aiStateID)

    if !RegisteredRuleStateIDs
        return 0
    endif

    Int i = 0

    While i < RegisteredRuleStateIDs.Length

        if RegisteredRuleStateIDs[i] == aiStateID
            return i
        endif

        i += 1

    EndWhile

    return 0

EndFunction


Int Function GetRegisteredRuleStateID(Int aiIndex)

    if !RegisteredRuleStateIDs
        return -1
    endif

    if aiIndex < 0 || aiIndex >= RegisteredRuleStateIDs.Length
        return -1
    endif

    return RegisteredRuleStateIDs[aiIndex]

EndFunction


;==============================================================================
; API INPUT GLOBAL SEARCH SCOPE
;==============================================================================

String[] Function GetAPIInputSearchScopeOptions()
    String[] options
    if BooleanAPISelectedScriptIndex >= 0 && BooleanAPISelectedScriptObject > 0
        options = new String[2]
        options[1] = "Selected Script"
    else
        options = new String[1]
    endif
    options[0] = "All Scripts"
    return options
EndFunction



String Function GetAPIInputSearchScopeText()
    if APIInputSearchScope >= 0 && APIInputSearchScope == BooleanAPISelectedScriptIndex && BooleanAPISelectedScriptObject > 0
        return "Selected Script"
    endif
    return "All Scripts"
EndFunction



Int Function GetAPIInputSearchScopeMenuIndex()
    if APIInputSearchScope >= 0 && APIInputSearchScope == BooleanAPISelectedScriptIndex && BooleanAPISelectedScriptObject > 0
        return 1
    endif
    return 0
EndFunction



;==============================================================================
; API INPUT GLOBAL SEARCH RESULTS
;==============================================================================

String[] Function BuildAPIInputGlobalSearchOptions()

    String[] options
    Int count
    Int visibleCount
    Int i
    Int entry

    if APIInputSearchResults > 0
        JValue.release(APIInputSearchResults)
        APIInputSearchResults = 0
    endif

    if APIManager == None
        options = new String[1]
        options[0] = "API Manager unavailable"
        return options
    endif

    if !APIManager.IsReady()
        options = new String[1]
        options[0] = "API catalogue unavailable"
        return options
    endif

    if APIInputSearchScope != BooleanAPISelectedScriptIndex || BooleanAPISelectedScriptObject <= 0
        APIInputSearchScope = -1
    endif

    APIInputSearchResults = APIManager.SearchCatalogueFunctions(BooleanAPIFunctionSearch, APIInputSearchScope)

    if APIInputSearchResults <= 0
        options = new String[1]
        options[0] = "Search unavailable"
        return options
    endif

    count = JValue.count(APIInputSearchResults)

    if count <= 0
        options = new String[1]
        options[0] = "No matching functions"
        return options
    endif

    visibleCount = count

    if visibleCount >= 64
        visibleCount = 64
        options = Utility.CreateStringArray(65)
        options[64] = "64 results shown - refine search"
    else
        options = Utility.CreateStringArray(visibleCount)
    endif

    i = 0

    While i < visibleCount

        entry = JArray.getObj(APIInputSearchResults, i)
        options[i] = JMap.getStr(entry, "name", "")

        i += 1

    EndWhile

    return options

EndFunction


Int Function GetAPIInputGlobalSearchEntry(Int aiIndex)

    if APIInputSearchResults <= 0
        return 0
    endif

    if aiIndex < 0 || aiIndex >= 64
        return 0
    endif

    if aiIndex >= JValue.count(APIInputSearchResults)
        return 0
    endif

    return JArray.getObj(APIInputSearchResults, aiIndex)

EndFunction


Int Function GetAPIInputGlobalSearchMenuIndex()

    Int i = 0
    Int entry

    if APIInputSearchResults <= 0
        return 0
    endif

    Int count = JValue.count(APIInputSearchResults)

    if count > 64
        count = 64
    endif

    While i < count

        entry = JArray.getObj(APIInputSearchResults, i)

        if JMap.getInt(entry, "scriptObject", 0) == BooleanAPISelectedScriptObject
            if JMap.getInt(entry, "functionObject", 0) == BooleanAPISelectedFunctionObject
                return i
            endif
        endif

        i += 1

    EndWhile

    return 0

EndFunction

String[] Function GetAPIActionSearchScopeOptions()
    String[] options
    if APIActionSelectedScriptIndex >= 0 && APIActionSelectedScriptObject > 0
        options = new String[2]
        options[1] = "Selected Script"
    else
        options = new String[1]
    endif
    options[0] = "All Scripts"
    return options
EndFunction


String Function GetAPIActionSearchScopeText()
    if APIActionSearchScope >= 0 && APIActionSearchScope == APIActionSelectedScriptIndex && APIActionSelectedScriptObject > 0
        return "Selected Script"
    endif
    return "All Scripts"
EndFunction


Int Function GetAPIActionSearchScopeMenuIndex()
    if APIActionSearchScope >= 0 && APIActionSearchScope == APIActionSelectedScriptIndex && APIActionSelectedScriptObject > 0
        return 1
    endif
    return 0
EndFunction


String[] Function BuildAPIActionGlobalSearchOptions()

    String[] options
    Int count
    Int visibleCount
    Int i
    Int entry

    if APIActionSearchResults > 0
        JValue.release(APIActionSearchResults)
        APIActionSearchResults = 0
    endif

    if APIManager == None
        options = new String[1]
        options[0] = "API Manager unavailable"
        return options
    endif

    if !APIManager.IsReady()
        options = new String[1]
        options[0] = "API catalogue unavailable"
        return options
    endif

    if APIActionSearchScope != APIActionSelectedScriptIndex || APIActionSelectedScriptObject <= 0
        APIActionSearchScope = -1
    endif

    APIActionSearchResults = APIManager.SearchCatalogueFunctions(APIActionFunctionSearch, APIActionSearchScope)

    if APIActionSearchResults <= 0
        options = new String[1]
        options[0] = "Search unavailable"
        return options
    endif

    count = JValue.count(APIActionSearchResults)

    if count <= 0
        options = new String[1]
        options[0] = "No matching functions"
        return options
    endif

    visibleCount = count

    if visibleCount >= 64
        visibleCount = 64
        options = Utility.CreateStringArray(65)
        options[64] = "64 results shown - refine search"
    else
        options = Utility.CreateStringArray(visibleCount)
    endif

    i = 0

    While i < visibleCount

        entry = JArray.getObj(APIActionSearchResults, i)
        options[i] = JMap.getStr(entry, "name", "")

        i += 1

    EndWhile

    return options

EndFunction

Int Function GetAPIActionGlobalSearchEntry(Int aiIndex)

    if APIActionSearchResults <= 0
        return 0
    endif

    if aiIndex < 0 || aiIndex >= 64
        return 0
    endif

    if aiIndex >= JValue.count(APIActionSearchResults)
        return 0
    endif

    return JArray.getObj(APIActionSearchResults, aiIndex)

EndFunction

Int Function GetAPIActionGlobalSearchMenuIndex()

    Int i = 0
    Int entry

    if APIActionSearchResults <= 0
        return 0
    endif

    Int count = JValue.count(APIActionSearchResults)

    if count > 64
        count = 64
    endif

    While i < count

        entry = JArray.getObj(APIActionSearchResults, i)

        if JMap.getInt(entry, "scriptObject", 0) == APIActionSelectedScriptObject
            if JMap.getInt(entry, "functionObject", 0) == APIActionSelectedFunctionObject
                return i
            endif
        endif

        i += 1

    EndWhile

    return 0

EndFunction


;==============================================================================
; SHARED API ARGUMENT CATALOGUE HELPERS
;==============================================================================

Int Function GetArgumentCatalogueFormType(String asType)
    if asType == "Spell"
        return 22
    elseif asType == "Perk"
        return 92
    elseif asType == "Faction"
        return 11
    elseif asType == "Form"
        return 0
    endif
    return -1
EndFunction

Bool Function IsArgumentCatalogueType(String asType)
    return GetArgumentCatalogueFormType(asType) >= 0
EndFunction

String[] Function GetArgumentCataloguePluginOptions()
    String[] options

    if !PSFArgumentCatalogue.IsSearchReady()
        options = new String[1]
        options[0] = "Catalogue unavailable"
        return options
    endif

    Int count = PSFArgumentCatalogue.GetLoadedPluginCount()

    if count <= 0
        options = new String[1]
        options[0] = "All Plugins"
        return options
    endif

    options = Utility.CreateStringArray(count + 1)
    options[0] = "All Plugins"

    Int i = 0
    While i < count
        options[i + 1] = PSFArgumentCatalogue.GetLoadedPluginName(i)
        i += 1
    EndWhile

    return options
EndFunction

String Function GetArgumentCatalogueRecordLabel(Int aiRecord)
    String recordName = PSFArgumentCatalogue.GetRecordName(aiRecord)
    String pluginName = PSFArgumentCatalogue.GetRecordPlugin(aiRecord)
    String localID = PSFArgumentCatalogue.GetRecordLocalFormID(aiRecord)

    if pluginName == "" || localID == ""
        return "Invalid record"
    endif

    if recordName == ""
        recordName = PSFArgumentCatalogue.GetRecordEditorID(aiRecord)
    endif

    if recordName == ""
        return pluginName + ":" + localID
    endif

    return recordName + " [" + pluginName + ":" + localID + "]"
EndFunction

String Function GetArgumentCatalogueRecordValue(Int aiRecord)
    String pluginName = PSFArgumentCatalogue.GetRecordPlugin(aiRecord)
    String localID = PSFArgumentCatalogue.GetRecordLocalFormID(aiRecord)

    if pluginName == "" || localID == ""
        return ""
    endif

    return pluginName + ":" + localID
EndFunction

String[] Function BuildArgumentCatalogueMenuOptions(Int[] aiResults)
    String[] options

    if aiResults.Length < 1
        options = new String[1]
        options[0] = "Catalogue unavailable"
        return options
    endif

    Int total = aiResults[0]

    if total < 0
        options = new String[1]
        options[0] = "Catalogue unavailable"
        return options
    elseif total == 0
        options = new String[1]
        options[0] = "No matching records"
        return options
    endif

    Int visibleCount = aiResults.Length - 1

    if visibleCount < 1 || visibleCount > 64 || visibleCount > total
        options = new String[1]
        options[0] = "Invalid catalogue results"
        return options
    endif

    if total > visibleCount
        options = Utility.CreateStringArray(visibleCount + 1)
        options[visibleCount] = "More results - refine search"
    else
        options = Utility.CreateStringArray(visibleCount)
    endif

    Int i = 0
    While i < visibleCount
        options[i] = GetArgumentCatalogueRecordLabel(aiResults[i + 1])
        i += 1
    EndWhile

    return options
EndFunction

; END SHARED API ARGUMENT CATALOGUE HELPERS


;==============================================================================
; API INPUT CATALOGUE EDITOR STATE
;==============================================================================

Function EnsureAPIInputCatalogueArrays()
    if !APIInputCatalogueArraysReady
        APIInputCataloguePluginOptions = new Int[8]
        APIInputCatalogueSearchOptions = new Int[8]
        APIInputCatalogueRecordOptions = new Int[8]
        APIInputCatalogueTypeOptions = new Int[8]
        APIInputCataloguePlugins = new String[8]
        APIInputCatalogueSearches = new String[8]
        APIInputCatalogueTypes = new Int[8]

        APIInputCatalogueActiveSlot = -1
        APIInputCatalogueActiveResults = new Int[1]
        APIInputCatalogueActiveResults[0] = -1

        Int i = 0
        While i < 8
            APIInputCataloguePluginOptions[i] = -1
            APIInputCatalogueSearchOptions[i] = -1
            APIInputCatalogueRecordOptions[i] = -1
            APIInputCatalogueTypeOptions[i] = -1
            APIInputCataloguePlugins[i] = ""
            APIInputCatalogueSearches[i] = ""
            APIInputCatalogueTypes[i] = 0
            i += 1
        EndWhile

        APIInputCatalogueArraysReady = True
    endif
EndFunction

Function ResetAPIInputCatalogueOptionIDs()
    EnsureAPIInputCatalogueArrays()

    Int i = 0
    While i < 8
        APIInputCataloguePluginOptions[i] = -1
        APIInputCatalogueSearchOptions[i] = -1
        APIInputCatalogueRecordOptions[i] = -1
        APIInputCatalogueTypeOptions[i] = -1
        i += 1
    EndWhile

    APIInputCatalogueActiveSlot = -1
EndFunction

Function ResetAPIInputCatalogueEditor()
    EnsureAPIInputCatalogueArrays()
    ResetAPIInputCatalogueOptionIDs()

    Int i = 0
    While i < 8
        APIInputCataloguePlugins[i] = ""
        APIInputCatalogueSearches[i] = ""
        APIInputCatalogueTypes[i] = 0
        i += 1
    EndWhile

    APIInputCatalogueActiveResults = new Int[1]
    APIInputCatalogueActiveResults[0] = -1
EndFunction

; END API INPUT CATALOGUE EDITOR STATE


;==============================================================================
; SHARED CATALOGUE SELECTION HELPERS
;==============================================================================

String[] Function GetArgumentCatalogueCategoryOptions()
    String[] options = new String[17]

    options[0] = "All Supported Forms"
    options[1] = "Spells"
    options[2] = "Perks"
    options[3] = "Factions"
    options[4] = "Weapons"
    options[5] = "Armor"
    options[6] = "Potions and Food"
    options[7] = "Ingredients"
    options[8] = "Books"
    options[9] = "Miscellaneous Items"
    options[10] = "Ammunition"
    options[11] = "Keywords"
    options[12] = "NPC Base Records"
    options[13] = "Keys"
    options[14] = "Enchantments"
    options[15] = "Races"
    options[16] = "Form Lists"

    return options
EndFunction

Int Function GetArgumentCatalogueCategoryType(Int aiIndex)
    Int[] types = new Int[17]

    types[0] = 0
    types[1] = 22
    types[2] = 92
    types[3] = 11
    types[4] = 41
    types[5] = 26
    types[6] = 46
    types[7] = 30
    types[8] = 27
    types[9] = 32
    types[10] = 42
    types[11] = 4
    types[12] = 43
    types[13] = 45
    types[14] = 21
    types[15] = 14
    types[16] = 91

    if aiIndex < 0 || aiIndex >= types.Length
        return -1
    endif

    return types[aiIndex]
EndFunction

Int Function GetArgumentCatalogueCategoryIndex(Int aiType)
    Int i = 0

    While i < 17
        if GetArgumentCatalogueCategoryType(i) == aiType
            return i
        endif
        i += 1
    EndWhile

    return 0
EndFunction

String Function GetArgumentCatalogueCategoryText(Int aiType)
    String[] options = GetArgumentCatalogueCategoryOptions()
    return options[GetArgumentCatalogueCategoryIndex(aiType)]
EndFunction

String Function GetArgumentCataloguePluginText(String asPlugin)
    if asPlugin == ""
        return "All Plugins"
    endif

    return asPlugin
EndFunction

Int Function GetArgumentCataloguePluginIndex(String asPlugin, String[] asOptions)
    if asPlugin == ""
        return 0
    endif

    Int i = 1

    While i < asOptions.Length
        if asOptions[i] == asPlugin
            return i
        endif
        i += 1
    EndWhile

    return 0
EndFunction

; END SHARED CATALOGUE SELECTION HELPERS


;==============================================================================
; API INPUT CATALOGUE ARGUMENT CONTROLS
;==============================================================================

Function DrawAPIInputCatalogueArgument(Int aiSlot, String asType, String asName)
    EnsureAPIInputCatalogueArrays()

    if aiSlot < 0 || aiSlot >= MaxAPIArguments
        return
    endif

    AddHeaderOption("Argument " + (aiSlot + 1) + ": " + asType)

    AddTextOption("Parameter", asName)

    if !PSFArgumentCatalogue.IsSearchReady()
        AddTextOption("Catalogue", "Unavailable")
        return
    endif

    if asType == "Form"
        APIInputCatalogueTypeOptions[aiSlot] = AddMenuOption("Form Category", GetArgumentCatalogueCategoryText(APIInputCatalogueTypes[aiSlot]))
    else
        APIInputCatalogueTypes[aiSlot] = GetArgumentCatalogueFormType(asType)
    endif

    APIInputCataloguePluginOptions[aiSlot] = AddMenuOption("Plugin", GetArgumentCataloguePluginText(APIInputCataloguePlugins[aiSlot]))

    APIInputCatalogueSearchOptions[aiSlot] = AddInputOption("Search Records", FormatMCMSearch(APIInputCatalogueSearches[aiSlot]))

    String selectedValue = APIArgumentValues[aiSlot]

    if selectedValue == ""
        selectedValue = "SELECT RECORD"
    endif

    APIInputCatalogueRecordOptions[aiSlot] = AddMenuOption("Select Record", selectedValue)
EndFunction

; END API INPUT CATALOGUE ARGUMENT CONTROLS


;==============================================================================
; API INPUT CATALOGUE OPTION IDENTIFICATION
;==============================================================================

Int Function GetAPIInputCatalogueOptionSlot(Int aiOption, Int aiControl)
    EnsureAPIInputCatalogueArrays()

    if aiOption < 0
        return -1
    endif

    if CurrentPage != "API Input Configuration"
        return -1
    endif

    Int i = 0

    While i < APIArgumentCount && i < MaxAPIArguments

        if aiControl == 1
            if APIInputCataloguePluginOptions[i] == aiOption
                return i
            endif

        elseif aiControl == 2
            if APIInputCatalogueSearchOptions[i] == aiOption
                return i
            endif

        elseif aiControl == 3
            if APIInputCatalogueRecordOptions[i] == aiOption
                return i
            endif

        elseif aiControl == 4
            if APIInputCatalogueTypeOptions[i] == aiOption
                return i
            endif
        endif

        i += 1
    EndWhile

    return -1
EndFunction

Int Function GetAPIInputCatalogueSlotType(Int aiSlot)
    EnsureAPIInputCatalogueArrays()

    if aiSlot < 0 || aiSlot >= APIArgumentCount || aiSlot >= MaxAPIArguments
        return -1
    endif

    if APIManager == None || BooleanAPISelectedFunctionObject <= 0
        return -1
    endif

    Int parameter = APIManager.GetParameterByIndex(BooleanAPISelectedFunctionObject, aiSlot)

    if parameter <= 0
        return -1
    endif

    String kind = APIManager.GetParameterType(parameter)

    if kind == "Form"
        return APIInputCatalogueTypes[aiSlot]
    endif

    return GetArgumentCatalogueFormType(kind)
EndFunction

; END API INPUT CATALOGUE OPTION IDENTIFICATION


;==============================================================================
; API INPUT CATALOGUE MENU OPEN
;==============================================================================

Bool Function HandleAPIInputCatalogueMenuOpen(Int aiOption)
    if CurrentPage != "API Input Configuration"
        return False
    endif

    Int slot = GetAPIInputCatalogueOptionSlot(aiOption, 1)

    if slot >= 0
        String[] pluginOptions = GetArgumentCataloguePluginOptions()

        SetMenuDialogOptions(pluginOptions)
        SetMenuDialogStartIndex(GetArgumentCataloguePluginIndex(APIInputCataloguePlugins[slot], pluginOptions))
        SetMenuDialogDefaultIndex(0)

        return True
    endif

    slot = GetAPIInputCatalogueOptionSlot(aiOption, 4)

    if slot >= 0
        SetMenuDialogOptions(GetArgumentCatalogueCategoryOptions())
        SetMenuDialogStartIndex(GetArgumentCatalogueCategoryIndex(APIInputCatalogueTypes[slot]))
        SetMenuDialogDefaultIndex(0)

        return True
    endif

    slot = GetAPIInputCatalogueOptionSlot(aiOption, 3)

    if slot >= 0
        APIInputCatalogueActiveSlot = -1
        APIInputCatalogueActiveResults = new Int[1]
        APIInputCatalogueActiveResults[0] = -1

        Int catalogueFormType = GetAPIInputCatalogueSlotType(slot)

        if catalogueFormType >= 0 && PSFArgumentCatalogue.IsSearchReady()
            APIInputCatalogueActiveResults = PSFArgumentCatalogue.SearchForms(APIInputCatalogueSearches[slot], APIInputCataloguePlugins[slot], catalogueFormType)
            APIInputCatalogueActiveSlot = slot
        endif

        String[] recordOptions = BuildArgumentCatalogueMenuOptions(APIInputCatalogueActiveResults)

        Int startIndex = 0
        Int i = 1
        Bool found = False

        if APIArgumentValues[slot] != ""
            While i < APIInputCatalogueActiveResults.Length && !found
                if GetArgumentCatalogueRecordValue(APIInputCatalogueActiveResults[i]) == APIArgumentValues[slot]
                    startIndex = i - 1
                    found = True
                endif
                i += 1
            EndWhile
        endif

        SetMenuDialogOptions(recordOptions)
        SetMenuDialogStartIndex(startIndex)
        SetMenuDialogDefaultIndex(0)

        return True
    endif

    return False
EndFunction

; END API INPUT CATALOGUE MENU OPEN


;==============================================================================
; API INPUT CATALOGUE MENU ACCEPT
;==============================================================================

Bool Function HandleAPIInputCatalogueMenuAccept(Int aiOption, Int aiIndex)
    if CurrentPage != "API Input Configuration"
        return False
    endif

    Int slot = GetAPIInputCatalogueOptionSlot(aiOption, 1)

    if slot >= 0
        if !PSFArgumentCatalogue.IsSearchReady()
            return True
        endif

        Int pluginCount = PSFArgumentCatalogue.GetLoadedPluginCount()

        if aiIndex < 0 || aiIndex > pluginCount
            return True
        endif

        if aiIndex == 0
            APIInputCataloguePlugins[slot] = ""
        else
            String pluginName = PSFArgumentCatalogue.GetLoadedPluginName(aiIndex - 1)

            if pluginName == ""
                return True
            endif

            APIInputCataloguePlugins[slot] = pluginName
        endif

        APIInputCatalogueActiveSlot = -1
        ForcePageReset()
        return True
    endif

    slot = GetAPIInputCatalogueOptionSlot(aiOption, 4)

    if slot >= 0
        Int categoryType = GetArgumentCatalogueCategoryType(aiIndex)

        if categoryType < 0
            return True
        endif

        APIInputCatalogueTypes[slot] = categoryType
        APIInputCatalogueActiveSlot = -1

        ForcePageReset()
        return True
    endif

    slot = GetAPIInputCatalogueOptionSlot(aiOption, 3)

    if slot >= 0

        if APIInputCatalogueActiveSlot != slot
            return True
        endif

        APIInputCatalogueActiveSlot = -1

        if !PSFArgumentCatalogue.IsSearchReady()
            return True
        endif

        if APIInputCatalogueActiveResults.Length < 2
            return True
        endif

        if APIInputCatalogueActiveResults[0] <= 0
            return True
        endif

        if aiIndex < 0 || aiIndex >= 64
            return True
        endif

        if aiIndex >= APIInputCatalogueActiveResults.Length - 1
            return True
        endif

        Int recordIndex = APIInputCatalogueActiveResults[aiIndex + 1]
        Int expectedType = GetAPIInputCatalogueSlotType(slot)
        Int actualType = PSFArgumentCatalogue.GetRecordFormType(recordIndex)

        if expectedType < 0 || actualType <= 0
            return True
        endif

        if expectedType != 0 && actualType != expectedType
            Debug.Notification("[PSF] Incompatible catalogue record")
            return True
        endif

        String recordValue = GetArgumentCatalogueRecordValue(recordIndex)

        if recordValue == ""
            Debug.Notification("[PSF] Invalid catalogue record")
            return True
        endif

        APIArgumentValues[slot] = recordValue

        APIInputLastResult = "Not tested"
        APIInputTestStatus = "IDLE"

        ForcePageReset()
        return True
    endif

    return False
EndFunction

; END API INPUT CATALOGUE MENU ACCEPT


;==============================================================================
; API INPUT CATALOGUE SEARCH INPUT HANDLERS
;==============================================================================

Bool Function HandleAPIInputCatalogueInputOpen(Int aiOption)
    if CurrentPage != "API Input Configuration"
        return False
    endif

    Int slot = GetAPIInputCatalogueOptionSlot(aiOption, 2)

    if slot < 0
        return False
    endif

    SetInputDialogStartText(APIInputCatalogueSearches[slot])

    return True
EndFunction

Bool Function HandleAPIInputCatalogueInputAccept(Int aiOption, String asValue)
    if CurrentPage != "API Input Configuration"
        return False
    endif

    Int slot = GetAPIInputCatalogueOptionSlot(aiOption, 2)

    if slot < 0
        return False
    endif

    APIInputCatalogueSearches[slot] = asValue

    APIInputCatalogueActiveSlot = -1
    APIInputCatalogueActiveResults = new Int[1]
    APIInputCatalogueActiveResults[0] = -1

    SetInputOptionValue(aiOption, FormatMCMSearch(asValue))

    return True
EndFunction

; END API INPUT CATALOGUE SEARCH INPUT HANDLERS


;==========================================================================
; SHARED MCM COLOUR FORMATTING
;==========================================================================

String Function FormatMCMColour(String asText, String asColour)
    Return "<font color='" + asColour + "'>" + asText + "</font>"
EndFunction

String Function FormatMCMHeading(String asText)
    Return FormatMCMColour(asText, "#D8C49C")
EndFunction

String Function FormatMCMSelection(String asText)
    Return FormatMCMColour(asText, "#66AAFF")
EndFunction

String Function FormatMCMSuccess(String asText)
    Return FormatMCMColour(asText, "#66DD88")
EndFunction

String Function FormatMCMWarning(String asText)
    Return FormatMCMColour(asText, "#FFCC66")
EndFunction

String Function FormatMCMError(String asText)
    Return FormatMCMColour(asText, "#FF4444")
EndFunction

String Function FormatMCMDisabled(String asText)
    Return FormatMCMColour(asText, "#999999")
EndFunction


String Function FormatMCMSearch(String asText)
    if asText == ""
        Return FormatMCMColour("ENTER SEARCH", "#FF4444")
    endif

    Return FormatMCMColour(asText, "#FF4444")
EndFunction

Function EnsureAPIActionCatalogueArrays()
    if !APIActionCatalogueArraysReady
        APIActionCataloguePluginOptions = new Int[8]
        APIActionCatalogueSearchOptions = new Int[8]
        APIActionCatalogueRecordOptions = new Int[8]
        APIActionCatalogueTypeOptions = new Int[8]
        APIActionCataloguePlugins = new String[8]
        APIActionCatalogueSearches = new String[8]
        APIActionCatalogueTypes = new Int[8]

        APIActionCatalogueActiveSlot = -1
        APIActionCatalogueActiveResults = new Int[1]
        APIActionCatalogueActiveResults[0] = -1

        Int i = 0
        While i < 8
            APIActionCataloguePluginOptions[i] = -1
            APIActionCatalogueSearchOptions[i] = -1
            APIActionCatalogueRecordOptions[i] = -1
            APIActionCatalogueTypeOptions[i] = -1
            APIActionCataloguePlugins[i] = ""
            APIActionCatalogueSearches[i] = ""
            APIActionCatalogueTypes[i] = 0
            i += 1
        EndWhile

        APIActionCatalogueArraysReady = True
    endif
EndFunction

Function ResetAPIActionCatalogueOptionIDs()
    EnsureAPIActionCatalogueArrays()

    Int i = 0
    While i < 8
        APIActionCataloguePluginOptions[i] = -1
        APIActionCatalogueSearchOptions[i] = -1
        APIActionCatalogueRecordOptions[i] = -1
        APIActionCatalogueTypeOptions[i] = -1
        i += 1
    EndWhile

    APIActionCatalogueActiveSlot = -1
EndFunction

Function ResetAPIActionCatalogueEditor()
    EnsureAPIActionCatalogueArrays()
    ResetAPIActionCatalogueOptionIDs()

    Int i = 0
    While i < 8
        APIActionCataloguePlugins[i] = ""
        APIActionCatalogueSearches[i] = ""
        APIActionCatalogueTypes[i] = 0
        i += 1
    EndWhile

    APIActionCatalogueActiveResults = new Int[1]
    APIActionCatalogueActiveResults[0] = -1
EndFunction

Function DrawAPIActionCatalogueArgument(Int aiSlot, String asType, String asName)
    EnsureAPIActionCatalogueArrays()

    if aiSlot < 0 || aiSlot >= 8
        return
    endif

    AddHeaderOption("Argument " + (aiSlot + 1) + ": " + asType)

    AddTextOption("Parameter", asName)

    if !PSFArgumentCatalogue.IsSearchReady()
        AddTextOption("Catalogue", "Unavailable")
        return
    endif

    if asType == "Form"
        APIActionCatalogueTypeOptions[aiSlot] = AddMenuOption("Form Category", GetArgumentCatalogueCategoryText(APIActionCatalogueTypes[aiSlot]))
    else
        APIActionCatalogueTypes[aiSlot] = GetArgumentCatalogueFormType(asType)
    endif

    APIActionCataloguePluginOptions[aiSlot] = AddMenuOption("Plugin", GetArgumentCataloguePluginText(APIActionCataloguePlugins[aiSlot]))

    APIActionCatalogueSearchOptions[aiSlot] = AddInputOption("Search Records", FormatMCMSearch(APIActionCatalogueSearches[aiSlot]))

    String selectedValue = APIActionArgumentValues[aiSlot]

    if selectedValue == ""
        selectedValue = "SELECT RECORD"
    endif

    APIActionCatalogueRecordOptions[aiSlot] = AddMenuOption("Select Record", selectedValue)
EndFunction

Int Function GetAPIActionCatalogueOptionSlot(Int aiOption, Int aiControl)
    EnsureAPIActionCatalogueArrays()

    if aiOption < 0
        return -1
    endif

    if CurrentPage != "API Action Configuration"
        return -1
    endif

    Int i = 0

    While i < APIActionArgumentCount && i < 8

        if aiControl == 1
            if APIActionCataloguePluginOptions[i] == aiOption
                return i
            endif

        elseif aiControl == 2
            if APIActionCatalogueSearchOptions[i] == aiOption
                return i
            endif

        elseif aiControl == 3
            if APIActionCatalogueRecordOptions[i] == aiOption
                return i
            endif

        elseif aiControl == 4
            if APIActionCatalogueTypeOptions[i] == aiOption
                return i
            endif
        endif

        i += 1
    EndWhile

    return -1
EndFunction

Int Function GetAPIActionCatalogueSlotType(Int aiSlot)
    EnsureAPIActionCatalogueArrays()

    if aiSlot < 0 || aiSlot >= APIActionArgumentCount || aiSlot >= 8
        return -1
    endif

    if APIManager == None || APIActionSelectedFunctionObject <= 0
        return -1
    endif

    Int parameter = APIManager.GetParameterByIndex(APIActionSelectedFunctionObject, aiSlot)

    if parameter <= 0
        return -1
    endif

    String kind = APIManager.GetParameterType(parameter)

    if kind == "Form"
        return APIActionCatalogueTypes[aiSlot]
    endif

    return GetArgumentCatalogueFormType(kind)
EndFunction

Bool Function HandleAPIActionCatalogueMenuOpen(Int aiOption)
    if CurrentPage != "API Action Configuration"
        return False
    endif

    Int slot = GetAPIActionCatalogueOptionSlot(aiOption, 1)

    if slot >= 0
        String[] pluginOptions = GetArgumentCataloguePluginOptions()

        SetMenuDialogOptions(pluginOptions)
        SetMenuDialogStartIndex(GetArgumentCataloguePluginIndex(APIActionCataloguePlugins[slot], pluginOptions))
        SetMenuDialogDefaultIndex(0)

        return True
    endif

    slot = GetAPIActionCatalogueOptionSlot(aiOption, 4)

    if slot >= 0
        SetMenuDialogOptions(GetArgumentCatalogueCategoryOptions())
        SetMenuDialogStartIndex(GetArgumentCatalogueCategoryIndex(APIActionCatalogueTypes[slot]))
        SetMenuDialogDefaultIndex(0)

        return True
    endif

    slot = GetAPIActionCatalogueOptionSlot(aiOption, 3)

    if slot >= 0
        APIActionCatalogueActiveSlot = -1
        APIActionCatalogueActiveResults = new Int[1]
        APIActionCatalogueActiveResults[0] = -1

        Int catalogueFormType = GetAPIActionCatalogueSlotType(slot)

        if catalogueFormType >= 0 && PSFArgumentCatalogue.IsSearchReady()
            APIActionCatalogueActiveResults = PSFArgumentCatalogue.SearchForms(APIActionCatalogueSearches[slot], APIActionCataloguePlugins[slot], catalogueFormType)
            APIActionCatalogueActiveSlot = slot
        endif

        String[] recordOptions = BuildArgumentCatalogueMenuOptions(APIActionCatalogueActiveResults)

        Int startIndex = 0
        Int i = 1
        Bool found = False

        if APIActionArgumentValues[slot] != ""
            While i < APIActionCatalogueActiveResults.Length && !found
                if GetArgumentCatalogueRecordValue(APIActionCatalogueActiveResults[i]) == APIActionArgumentValues[slot]
                    startIndex = i - 1
                    found = True
                endif
                i += 1
            EndWhile
        endif

        SetMenuDialogOptions(recordOptions)
        SetMenuDialogStartIndex(startIndex)
        SetMenuDialogDefaultIndex(0)

        return True
    endif

    return False
EndFunction

Bool Function HandleAPIActionCatalogueMenuAccept(Int aiOption, Int aiIndex)
    if CurrentPage != "API Action Configuration"
        return False
    endif

    Int slot = GetAPIActionCatalogueOptionSlot(aiOption, 1)

    if slot >= 0
        if !PSFArgumentCatalogue.IsSearchReady()
            return True
        endif

        Int pluginCount = PSFArgumentCatalogue.GetLoadedPluginCount()

        if aiIndex < 0 || aiIndex > pluginCount
            return True
        endif

        if aiIndex == 0
            APIActionCataloguePlugins[slot] = ""
        else
            String pluginName = PSFArgumentCatalogue.GetLoadedPluginName(aiIndex - 1)

            if pluginName == ""
                return True
            endif

            APIActionCataloguePlugins[slot] = pluginName
        endif

        APIActionCatalogueActiveSlot = -1
        ForcePageReset()
        return True
    endif

    slot = GetAPIActionCatalogueOptionSlot(aiOption, 4)

    if slot >= 0
        Int categoryType = GetArgumentCatalogueCategoryType(aiIndex)

        if categoryType < 0
            return True
        endif

        APIActionCatalogueTypes[slot] = categoryType
        APIActionCatalogueActiveSlot = -1

        ForcePageReset()
        return True
    endif

    slot = GetAPIActionCatalogueOptionSlot(aiOption, 3)

    if slot >= 0

        if APIActionCatalogueActiveSlot != slot
            return True
        endif

        APIActionCatalogueActiveSlot = -1

        if !PSFArgumentCatalogue.IsSearchReady()
            return True
        endif

        if APIActionCatalogueActiveResults.Length < 2
            return True
        endif

        if APIActionCatalogueActiveResults[0] <= 0
            return True
        endif

        if aiIndex < 0 || aiIndex >= 64
            return True
        endif

        if aiIndex >= APIActionCatalogueActiveResults.Length - 1
            return True
        endif

        Int recordIndex = APIActionCatalogueActiveResults[aiIndex + 1]
        Int expectedType = GetAPIActionCatalogueSlotType(slot)
        Int actualType = PSFArgumentCatalogue.GetRecordFormType(recordIndex)

        if expectedType < 0 || actualType <= 0
            return True
        endif

        if expectedType != 0 && actualType != expectedType
            Debug.Notification("[PSF] Incompatible catalogue record")
            return True
        endif

        String recordValue = GetArgumentCatalogueRecordValue(recordIndex)

        if recordValue == ""
            Debug.Notification("[PSF] Invalid catalogue record")
            return True
        endif

        APIActionArgumentValues[slot] = recordValue


        ForcePageReset()
        return True
    endif

    return False
EndFunction

Bool Function HandleAPIActionCatalogueInputOpen(Int aiOption)
    if CurrentPage != "API Action Configuration"
        return False
    endif

    Int slot = GetAPIActionCatalogueOptionSlot(aiOption, 2)

    if slot < 0
        return False
    endif

    SetInputDialogStartText(APIActionCatalogueSearches[slot])

    return True
EndFunction

Bool Function HandleAPIActionCatalogueInputAccept(Int aiOption, String asValue)
    if CurrentPage != "API Action Configuration"
        return False
    endif

    Int slot = GetAPIActionCatalogueOptionSlot(aiOption, 2)

    if slot < 0
        return False
    endif

    APIActionCatalogueSearches[slot] = asValue

    APIActionCatalogueActiveSlot = -1
    APIActionCatalogueActiveResults = new Int[1]
    APIActionCatalogueActiveResults[0] = -1

    SetInputOptionValue(aiOption, FormatMCMSearch(asValue))

    return True
EndFunction

String Function GetAPIPollingPriorityText(Int aiPriority)
    if aiPriority == 2
        return "High"
    elseif aiPriority == 0
        return "Low"
    endif
    return "Normal"
EndFunction

; 146.2A: Notification text doubles as the visible rule name.
String Function GetPackageRuleDisplayName(String asMessage, Int aiRuleID, String asNamespace)
    If asMessage != ""
        Return asMessage
    EndIf
    Return "Rule " + aiRuleID + " - " + asNamespace
EndFunction




;==============================================================================
; STANDALONE JSON IMPORT UI
;==============================================================================
String Function StandaloneSelectedFile(Bool numeric)
    If numeric
        Return StandaloneNumericFile
    EndIf
    Return StandaloneBooleanFile
EndFunction

Function DrawStandaloneImport(Bool numeric)
    AddHeaderOption("Import Rule")
    If MCMData == None
        AddTextOption("Importer", "Unavailable")
        Return
    EndIf
    If MCMData.RCGetStandalonePackageManager() == None
        AddTextOption("Importer", "Open Package Manager once")
        Return
    EndIf
    String fileName = StandaloneSelectedFile(numeric)
    If fileName == ""
        fileName = "Select JSON file"
    EndIf
    OptionImportRuleSelection = AddMenuOption("Rule File to Import", fileName)
    OptionImportSelectedRule = AddTextOption("Import Selected Rule(s)", ">> IMPORT <<")
EndFunction

Function OpenStandaloneImportMenu(Bool numeric)
    StandaloneImportFiles = None
    If MCMData != None
        PSFRulePackageManager manager = MCMData.RCGetStandalonePackageManager()
        If manager != None
            ; Use the same directory enumeration as the working Package Manager.
            ; Validate JSON content only after the player selects a file.
            StandaloneImportFiles = manager.GetPackageFiles()
            If StandaloneImportFiles != None
                Int fileIndex = 0
                While fileIndex < StandaloneImportFiles.Length
                    StandaloneImportFiles[fileIndex] = manager.PackageBaseName(StandaloneImportFiles[fileIndex])
                    fileIndex += 1
                EndWhile
                Debug.Trace("[ARGUS IMPORT] JSON selection file count=" + StandaloneImportFiles.Length)
            EndIf
        Else
            Debug.Trace("[ARGUS IMPORT] Package Manager reference unavailable.")
        EndIf
    EndIf
    If StandaloneImportFiles == None || StandaloneImportFiles.Length == 0
        String[] empty = new String[1]
        empty[0] = "No JSON files found"
        SetMenuDialogOptions(empty)
        SetMenuDialogStartIndex(0)
        SetMenuDialogDefaultIndex(0)
        Return
    EndIf
    Int selected = 0
    Int i = 0
    While i < StandaloneImportFiles.Length
        If StandaloneImportFiles[i] == StandaloneSelectedFile(numeric)
            selected = i
        EndIf
        i += 1
    EndWhile
    SetMenuDialogOptions(StandaloneImportFiles)
    SetMenuDialogStartIndex(selected)
    SetMenuDialogDefaultIndex(0)
EndFunction

Function AcceptStandaloneImportMenu(Int option, Int index, Bool numeric)
    If StandaloneImportFiles == None || index < 0 || index >= StandaloneImportFiles.Length
        Return
    EndIf
    String fileName = StandaloneImportFiles[index]
    If numeric
        StandaloneNumericFile = fileName
    Else
        StandaloneBooleanFile = fileName
    EndIf
    SetMenuOptionValue(option, fileName)
EndFunction

Function ImportStandaloneFile(Bool numeric)
    If MCMData == None || !MCMData.RCHasLiveDatabase()
        ShowMessage("Global rule database is not ready.", False)
        Return
    EndIf
    PSFRulePackageManager manager = MCMData.RCGetStandalonePackageManager()
    If manager == None
        ShowMessage("Open Argus Package Manager once, then return here.", False)
        Return
    EndIf
    String fileName = StandaloneSelectedFile(numeric)
    Int root = manager.RCReadStandaloneFile(fileName)
    If root <= 0
        ShowMessage("Select a valid portable rule JSON file first.", False)
        Return
    EndIf
    Int rows = JMap.getObj(root, "booleanRules")
    If numeric
        rows = JMap.getObj(root, "numericRules")
    EndIf
    Int total = JArray.count(rows)
    If total <= 0
        JValue.release(root)
        ShowMessage("This JSON file contains no rules for this page.", False)
        Return
    EndIf
    Int i = 0
    Int imported = 0
    Int replaced = 0
    Int skipped = 0
    Int failed = 0
    Int enabledCount = 0
    Bool stop = False
    While i < total && !stop
        Int row = JArray.getObj(rows, i)
        String name = JMap.getStr(row, "Message")
        String labelText = name
        If labelText == ""
            labelText = "Unnamed rule " + (i + 1) + " - " + JMap.getStr(row, "namespace")
        EndIf
        If ShowMessage("Rule " + (i + 1) + "/" + total + ": Import " + labelText + "?", True, "Import", "Skip")
            Int replaceID = -1
            Bool replaceNumeric = False
            Bool duplicate = False
            Int j = 0
            Int bc = MCMData.GetBooleanInstructionCount()
            Int nc = MCMData.GetNumericInstructionCount()
            While name != "" && j < bc + nc && replaceID < 0
                Bool candidateNumeric = j >= bc
                Int candidateIndex = j
                String existingName = ""
                Int candidateID = -1
                If candidateNumeric
                    candidateIndex = j - bc
                    existingName = MCMData.GetNumericInstructionMessage(candidateIndex)
                    candidateID = MCMData.GetNumericInstructionRuleID(candidateIndex)
                Else
                    existingName = MCMData.GetBooleanInstructionMessage(candidateIndex)
                    candidateID = MCMData.GetBooleanInstructionRuleID(candidateIndex)
                EndIf
                If existingName == name
                    duplicate = True
                    String typeName = "Boolean"
                    If candidateNumeric
                        typeName = "Numeric"
                    EndIf
                    If ShowMessage("Replace existing " + typeName + " rule [" + candidateID + "] " + name + "? It will become standalone and all old settings will be replaced.", True, "Replace", "Skip")
                        replaceID = candidateID
                        replaceNumeric = candidateNumeric
                    EndIf
                EndIf
                j += 1
            EndWhile
            If duplicate && replaceID < 0
                skipped += 1
            Else
                Int count = MCMData.GetBooleanInstructionCount()
                If numeric
                    count = MCMData.GetNumericInstructionCount()
                EndIf
                If count >= 64 && (replaceID < 0 || replaceNumeric != numeric)
                    ShowMessage("Rule limit reached (64 per type). Rule not imported.", False)
                    failed += 1
                Else
                    Bool activate = ShowMessage("Enable " + labelText + " after import? Required API configurations may be enabled or reused even if the rule is left disabled.", True, "Enable", "Leave Disabled")
                    Int result = manager.RCImportStandaloneRow(row, numeric, replaceID, replaceNumeric, activate)
                    If result >= 0
                        If replaceID >= 0
                            replaced += 1
                        Else
                            imported += 1
                        EndIf
                        If activate
                            enabledCount += 1
                        EndIf
                        If RuleManager != None
                            RuleManager.UpdateExecutionScheduler()
                        EndIf
                    ElseIf result == -2
                        ShowMessage("Rule stored locally, but global publication failed. Import stopped; retry publication in Package Manager.", False)
                        failed += 1
                        stop = True
                    Else
                        ShowMessage("Rule import failed. Check Papyrus log. Unused API dependencies may remain.", False)
                        failed += 1
                    EndIf
                EndIf
            EndIf
        Else
            skipped += 1
            If i + 1 < total
                If !ShowMessage("Continue with remaining rules?", True, "Continue", "Cancel remaining")
                    stop = True
                EndIf
            EndIf
        EndIf
        i += 1
    EndWhile
    JValue.release(root)
    ShowMessage("Import complete. Added: " + imported + ", Replaced: " + replaced + ", Enabled: " + enabledCount + ", Skipped: " + skipped + ", Failed: " + failed + ", Not processed: " + (total - i), False)
    ForcePageReset()
EndFunction


String Function GetAPITriggerModeText(Int aiMode)

    if aiMode == 1
        return "Hotkey"
    endif

    return "Continuous Polling"

EndFunction


String Function GetAPITriggerEdgeText(Int aiEdge)

    if aiEdge == 1
        return "Key Release"
    elseif aiEdge == 2
        return "Press and Release"
    endif

    return "Key Press"

EndFunction


; ARGUS HOTKEY ASSIGNMENT

Event OnOptionKeyMapChange(Int Option, Int KeyCode, String ConflictControl, String ConflictName)

    if CurrentPage == "Key Input Configuration"

        if Option != OptionKeyInputPrimary && Option != OptionKeyInputSecondary
            return
        endif

        if KeyCode < 1 || KeyCode > 281
            return
        endif

        if Option == OptionKeyInputPrimary

            if KeyCode == KeyInputEditorSecondary
                ShowMessage("Primary and secondary keys must be different.", False)
                return
            endif

            KeyInputEditorPrimary = KeyCode

        elseif Option == OptionKeyInputSecondary

            if KeyCode == KeyInputEditorPrimary
                ShowMessage("Primary and secondary keys must be different.", False)
                return
            endif

            KeyInputEditorSecondary = KeyCode

        endif

        SetKeyMapOptionValue(Option, KeyCode)

        return

    endif



    if CurrentPage != "API Input Configuration"
        return
    endif

    if NewAPIAdapterTriggerMode != 1
        return
    endif

    if OptionAPIAdapterTriggerKey < 0 || Option != OptionAPIAdapterTriggerKey
        return
    endif

    if KeyCode < 1 || KeyCode > 281
        ShowMessage("Please select a valid hotkey.", False)
        return
    endif

    if ConflictControl != ""
        if !ShowMessage("This key is already assigned to " + ConflictControl + ". Share this key?", True)
            return
        endif
    endif

    NewAPIAdapterTriggerKey = KeyCode
    SetKeyMapOptionValue(Option, KeyCode)

EndEvent




; KEY INPUT CONFIGURATION EDITOR

Int KeyInputSelectedIndex = -1
String KeyInputEditorName = ""
Int KeyInputEditorPrimary = -1
Int KeyInputEditorSecondary = -1

Int KeyInputEditorMode = 0
Bool KeyInputEditorInvert = False
Int OptionKeyInputMode = -1
Int OptionKeyInputInvert = -1
Int OptionKeyInputSelection = -1
Int OptionKeyInputName = -1
Int OptionKeyInputPrimary = -1
Int OptionKeyInputSecondary = -1
Int OptionKeyInputClearSecondary = -1
Int OptionKeyInputEnabled = -1
Int OptionKeyInputSave = -1
Int OptionKeyInputDelete = -1

PSFKeyInputAdapter Function GetRuntimeKeyInputAdapter()

    if ServiceHub == None
        return None
    endif

    PSFAdapterManager manager = ServiceHub.GetAdapterManager()

    if manager == None
        return None
    endif

    Int i = 0

    while i < manager.GetAdapterCount()

        PSFAdapter registered = manager.GetAdapterByIndex(i)

        if registered != None
            if registered.GetAdapterID() == "psf.keys"
                return registered as PSFKeyInputAdapter
            endif
        endif

        i += 1

    endwhile

    return None

EndFunction

Function ClearKeyInputEditor()

    KeyInputSelectedIndex = -1
    KeyInputEditorName = ""
    KeyInputEditorMode = 0
    KeyInputEditorInvert = False
    KeyInputEditorPrimary = -1
    KeyInputEditorSecondary = -1

EndFunction


Function DrawKeyInputConfigurationPage()

    SetCursorFillMode(TOP_TO_BOTTOM)

    AddHeaderOption("Key Input Configuration")

    PSFKeyInputAdapter adapter = GetRuntimeKeyInputAdapter()

    if adapter == None
        AddTextOption("Status", "Adapter unavailable")
        return
    endif

    if !adapter.IsKeyConfigurationReady()
        AddTextOption("Status", "Configuration unavailable")
        return
    endif

    if KeyInputSelectedIndex >= adapter.GetStateCount()
        ClearKeyInputEditor()
    endif

    String selectedName = "New Input"

    if KeyInputSelectedIndex >= 0
        selectedName = adapter.GetStateName(KeyInputSelectedIndex)
    endif

    OptionKeyInputSelection = AddMenuOption("Saved Input", selectedName)

    AddEmptyOption()
    AddHeaderOption("Input Settings")

    OptionKeyInputName = AddInputOption("Input Name", KeyInputEditorName)

    OptionKeyInputPrimary = AddKeyMapOption("Primary Key", KeyInputEditorPrimary)

    OptionKeyInputSecondary = AddKeyMapOption("Secondary Key", KeyInputEditorSecondary)

    OptionKeyInputClearSecondary = AddTextOption("Clear Secondary Key", "Clear")
    String modeText = "Held"
    if KeyInputEditorMode == 1
        modeText = "Toggle"
    endif
    OptionKeyInputMode = AddMenuOption("Input Mode", modeText)
    OptionKeyInputInvert = AddToggleOption("Invert Output", KeyInputEditorInvert)

    OptionKeyInputEnabled = -1
    OptionKeyInputDelete = -1

    if KeyInputSelectedIndex >= 0
        OptionKeyInputEnabled = AddToggleOption("Enabled", adapter.IsKeyInputEnabled(KeyInputSelectedIndex))
    endif

    AddEmptyOption()
    AddHeaderOption("Configuration")

    OptionKeyInputSave = AddTextOption("Save Input", "Save")

    if KeyInputSelectedIndex >= 0
        OptionKeyInputDelete = AddTextOption("Delete Input", "Delete")
    endif



EndFunction

String[] Function GetKeyInputEditorOptions()

    PSFKeyInputAdapter adapter = GetRuntimeKeyInputAdapter()

    if adapter == None
        String[] unavailable = new String[1]
        unavailable[0] = "New Input"
        return unavailable
    endif

    Int count = adapter.GetStateCount()
    String[] options = Utility.CreateStringArray(count + 1)

    options[0] = "New Input"

    Int i = 0

    while i < count
        options[i + 1] = adapter.GetStateName(i)
        i += 1
    endwhile

    return options

EndFunction

Function LoadKeyInputEditor(Int aiIndex)

    ClearKeyInputEditor()

    PSFKeyInputAdapter adapter = GetRuntimeKeyInputAdapter()

    if adapter == None
        return
    endif

    if aiIndex < 0 || aiIndex >= adapter.GetStateCount()
        return
    endif

    KeyInputSelectedIndex = aiIndex
    KeyInputEditorName = adapter.GetStateName(aiIndex)
    KeyInputEditorPrimary = adapter.GetPrimaryKey(aiIndex)
    KeyInputEditorSecondary = adapter.GetSecondaryKey(aiIndex)
    KeyInputEditorMode = adapter.GetKeyInputMode(aiIndex)
    KeyInputEditorInvert = adapter.IsKeyInputInverted(aiIndex)

EndFunction

Function HandleKeyInputSelect(Int aiOption)

    PSFKeyInputAdapter adapter = GetRuntimeKeyInputAdapter()

    if adapter == None
        return
    endif

    if !adapter.IsKeyConfigurationReady()
        return
    endif

    if aiOption == OptionKeyInputInvert
        KeyInputEditorInvert = !KeyInputEditorInvert
        SetToggleOptionValue(aiOption, KeyInputEditorInvert)
    elseif aiOption == OptionKeyInputClearSecondary

        KeyInputEditorSecondary = -1
        ForcePageReset()

    elseif aiOption == OptionKeyInputSave

        if !adapter.ValidateKeyInput(KeyInputEditorName, KeyInputEditorPrimary, KeyInputEditorSecondary)
            ShowMessage("Enter a valid name and key assignment.", False)
            return
        endif

        Bool success = False

        if KeyInputSelectedIndex < 0

            Int createdID = adapter.CreateKeyInput(KeyInputEditorName, KeyInputEditorPrimary, KeyInputEditorSecondary, KeyInputEditorMode, KeyInputEditorInvert)

            if createdID > 0
                success = True
                KeyInputSelectedIndex = adapter.GetStateCount() - 1
            endif

        else

            success = adapter.UpdateKeyInput(KeyInputSelectedIndex, KeyInputEditorName, KeyInputEditorPrimary, KeyInputEditorSecondary, KeyInputEditorMode, KeyInputEditorInvert)

        endif

        if success
            ShowMessage("Key Input saved.", False)
        else
            ShowMessage("Unable to save Key Input.", False)
        endif

        ForcePageReset()

    elseif aiOption == OptionKeyInputEnabled && KeyInputSelectedIndex >= 0

        Bool enabled = !adapter.IsKeyInputEnabled(KeyInputSelectedIndex)

        if adapter.SetKeyInputEnabled(KeyInputSelectedIndex, enabled)
            ForcePageReset()
        else
            ShowMessage("Unable to change enabled status.", False)
        endif

    elseif aiOption == OptionKeyInputDelete && KeyInputSelectedIndex >= 0

        if ShowMessage("Delete this Key Input? Existing rules may reference it.")

            if adapter.DeleteKeyInput(KeyInputSelectedIndex)
                ClearKeyInputEditor()
                ForcePageReset()
            else
                ShowMessage("Unable to delete Key Input.", False)
            endif

        endif

    endif

EndFunction


Function EnsureRuleNameOptionArrays()

    if BooleanRuleNameOptions.Length != 64
        BooleanRuleNameOptions = new Int[64]
    endif

    if NumericRuleNameOptions.Length != 64
        NumericRuleNameOptions = new Int[64]
    endif

EndFunction


;==============================================================================
; LIVE GLOBAL API INPUT EDITOR
;==============================================================================

Int ArgusLiveInputEditorRoot = 0


Int Function BuildLiveInputEditorMetadata(Int aiEntry)

    if APIManager == None
        return 0
    endif

    if PSFAPIAdapter.ValidateLiveInputSignature(aiEntry) != ""
        return 0
    endif

    Int args = JMap.getObj(aiEntry, "arguments")
    Int count = JArray.count(args)

    if count > MaxAPIArguments
        return 0
    endif

    Int root = JValue.retain(JMap.object())
    Int functions = JArray.object()
    Int fn = JMap.object()
    Int params = JArray.object()

    JMap.setInt(root, "argusLiveEditor", 1)
    JMap.setStr(root, "name", JMap.getStr(aiEntry, "script"))
    JMap.setObj(root, "functions", functions)

    JArray.addObj(functions, fn)

    JMap.setStr(fn, "name", JMap.getStr(aiEntry, "function"))
    JMap.setStr(fn, "return_type", JMap.getStr(aiEntry, "returnType"))
    if JMap.getStr(aiEntry, "targetMode") == "G"
        JMap.setInt(fn, "global", 1)
    else
        JMap.setInt(fn, "global", 0)
    endif
    JMap.setObj(fn, "parameters", params)

    String declaration = "Live: " + JMap.getStr(aiEntry, "returnType") + " " + JMap.getStr(aiEntry, "function") + "("

    Int i = 0

    While i < count

        Int arg = JArray.getObj(args, i)
        String kind = JMap.getStr(arg, "type")
        Int parameter = JMap.object()

        JMap.setStr(parameter, "type", kind)
        JMap.setStr(parameter, "name", "Arg " + (i + 1))
        JArray.addObj(params, parameter)

        if i > 0
            declaration += ", "
        endif

        declaration += kind
        i += 1

    EndWhile

    if JMap.getStr(aiEntry, "targetMode") == "G"
        declaration += ") Global"
    else
        declaration += ") Instance"
    endif

    JMap.setStr(fn, "declaration", declaration)

    Debug.Trace("[LIVE INPUT EDITOR] Metadata prepared: " + declaration)

    return root

EndFunction


Bool Function ValidateLiveInputEditorSelection()

    if ArgusLiveInputEditorRoot <= 0
        return True
    endif

    if BooleanAPISelectedScriptObject != ArgusLiveInputEditorRoot
        return True
    endif

    if APIManager == None || !PSFAPIExecutionManager.BridgeIsReady()
        return False
    endif

    if JMap.getInt(ArgusLiveInputEditorRoot, "argusLiveEditor") != 1
        return False
    endif

    Int fn = APIManager.GetFunctionByIndex(ArgusLiveInputEditorRoot, 0)

    if fn <= 0 || fn != BooleanAPISelectedFunctionObject
        return False
    endif

    String apiScriptLabel = APIManager.GetScriptName(ArgusLiveInputEditorRoot)
    String functionName = APIManager.GetFunctionName(fn)

    Int count = APIManager.GetParameterCount(fn)

    String mode = "G"

    if APIManager.IsFunctionGlobal(fn)
        if NewAPIAdapterTargetType != 0
            return False
        endif
    else
        mode = "I"

        if NewAPIAdapterTargetType != 1 || NewAPIAdapterTargetReference == None
            return False
        endif

        if apiScriptLabel == "Actor"
            if (NewAPIAdapterTargetReference as Actor) == None
                return False
            endif
        elseif apiScriptLabel != "ObjectReference"
            return False
        endif
    endif

    String expected = mode + "|" + APIManager.GetFunctionReturnType(fn) + "|" + count

    Int i = 0

    While i < count
        expected += "|" + APIManager.GetParameterType(APIManager.GetParameterByIndex(fn, i))
        i += 1
    EndWhile

    String actual = ""

    if mode == "G"
        actual = PSFAPIExecutionManager.InspectGlobalAPISignature(apiScriptLabel, functionName)
    else
        actual = PSFAPIExecutionManager.InspectInstanceAPISignature(apiScriptLabel, functionName)
    endif

    return actual == expected

EndFunction



Bool Function ValidateLiveSavedGlobalAction(Int aiEntry)

    if APIActionConfigurationManager == None || !PSFAPIExecutionManager.BridgeIsReady()
        return False
    endif

    if !JValue.isMap(aiEntry)
        return False
    endif

    Int actionID = JMap.getInt(aiEntry, "id", -1)

    if actionID < 10000 || actionID >= 2147483646
        return False
    endif

    if !APIActionConfigurationManager.ValidateActionEntry(aiEntry, actionID + 1)
        return False
    endif

    String mode = JMap.getStr(aiEntry, "targetMode")
    String liveScriptName = JMap.getStr(aiEntry, "script")

    if mode == "G"

        if JMap.getStr(aiEntry, "targetFormID") != "0" || JMap.getStr(aiEntry, "targetPlugin") != ""
            return False
        endif

    elseif mode == "I"

        if liveScriptName != "Actor" && liveScriptName != "ObjectReference" && liveScriptName != "Spell"
            return False
        endif

        if JMap.getStr(aiEntry, "targetPlugin") == ""
            return False
        endif

        if ResolveSavedAPIActionTarget(aiEntry) == None
            return False
        endif

    else

        return False

    endif

    Int args = JMap.getObj(aiEntry, "arguments")
    Int count = JArray.count(args)

    if count < 0 || count > 8
        return False
    endif

    String expected = mode + "|" + JMap.getStr(aiEntry, "returnType") + "|" + count
    Int i = 0

    While i < count
        expected += "|" + JMap.getStr(JArray.getObj(args, i), "type")
        i += 1
    EndWhile

    String actual = ""

    if mode == "G"
        actual = PSFAPIExecutionManager.InspectGlobalAPISignature(liveScriptName, JMap.getStr(aiEntry, "function"))
    else
        actual = PSFAPIExecutionManager.InspectInstanceAPISignature(liveScriptName, JMap.getStr(aiEntry, "function"))
    endif

    return actual != "" && actual == expected

EndFunction


Int Function BuildLiveActionEditorMetadata(Int aiEntry)

    if APIManager == None
        return 0
    endif

    if !ValidateLiveSavedGlobalAction(aiEntry)
        return 0
    endif

    Int args = JMap.getObj(aiEntry, "arguments")
    Int count = JArray.count(args)

    if count < 0 || count > 8
        return 0
    endif

    Int root = JValue.retain(JMap.object())
    Int functions = JArray.object()
    Int fn = JMap.object()
    Int params = JArray.object()

    JMap.setInt(root, "argusLiveEditor", 1)
    JMap.setStr(root, "name", JMap.getStr(aiEntry, "script"))
    JMap.setObj(root, "functions", functions)

    JArray.addObj(functions, fn)

    JMap.setStr(fn, "name", JMap.getStr(aiEntry, "function"))
    JMap.setStr(fn, "return_type", JMap.getStr(aiEntry, "returnType"))
    if JMap.getStr(aiEntry, "targetMode") == "G"
        JMap.setInt(fn, "global", 1)
    else
        JMap.setInt(fn, "global", 0)
    endif
    JMap.setObj(fn, "parameters", params)

    String declaration = "Live: " + JMap.getStr(aiEntry, "returnType") + " " + JMap.getStr(aiEntry, "function") + "("

    Int i = 0

    While i < count

        Int arg = JArray.getObj(args, i)
        String kind = JMap.getStr(arg, "type")
        Int parameter = JMap.object()

        JMap.setStr(parameter, "type", kind)
        JMap.setStr(parameter, "name", "Arg " + (i + 1))
        JArray.addObj(params, parameter)

        if i > 0
            declaration += ", "
        endif

        declaration += kind
        i += 1

    EndWhile

    if JMap.getStr(aiEntry, "targetMode") == "G"
        declaration += ") Global"
    else
        declaration += ") Instance"
    endif
    JMap.setStr(fn, "declaration", declaration)

    JMap.setStr(fn, "declaration", declaration)

    Debug.Trace("[LIVE ACTION EDITOR] Metadata prepared: " + declaration)

    return root

EndFunction

Bool Function ValidateLiveActionEditorSelection()

    if ArgusLiveActionEditorRoot <= 0
        return True
    endif

    if APIActionSelectedScriptObject != ArgusLiveActionEditorRoot
        return True
    endif

    if APIManager == None || !PSFAPIExecutionManager.BridgeIsReady()
        return False
    endif

    if JMap.getInt(ArgusLiveActionEditorRoot, "argusLiveEditor") != 1
        return False
    endif

    Int fn = APIManager.GetFunctionByIndex(ArgusLiveActionEditorRoot, 0)

    if fn <= 0 || fn != APIActionSelectedFunctionObject
        return False
    endif

    String apiScriptLabel = APIManager.GetScriptName(ArgusLiveActionEditorRoot)
    String functionName = APIManager.GetFunctionName(fn)

    Int count = APIManager.GetParameterCount(fn)

    String mode = "G"

    if APIManager.IsFunctionGlobal(fn)

        if NewAPIActionTargetType != 0
            return False
        endif

    else

        mode = "I"

        if NewAPIActionTargetType != 1 || NewAPIActionTargetReference == None
            return False
        endif

        if apiScriptLabel == "Actor"

            if (NewAPIActionTargetReference as Actor) == None
                return False
            endif

        elseif apiScriptLabel == "ObjectReference"

            if (NewAPIActionTargetReference as ObjectReference) == None
                return False
            endif

        elseif apiScriptLabel == "Spell"

            if (NewAPIActionTargetReference as Spell) == None
                return False
            endif

        else

            return False

        endif

    endif

    String expected = mode + "|" + APIManager.GetFunctionReturnType(fn) + "|" + count

    Int i = 0

    While i < count
        expected += "|" + APIManager.GetParameterType(APIManager.GetParameterByIndex(fn, i))
        i += 1
    EndWhile

    String actual = ""

    if mode == "G"
        actual = PSFAPIExecutionManager.InspectGlobalAPISignature(apiScriptLabel, functionName)
    else
        actual = PSFAPIExecutionManager.InspectInstanceAPISignature(apiScriptLabel, functionName)
    endif

    return actual == expected

EndFunction
