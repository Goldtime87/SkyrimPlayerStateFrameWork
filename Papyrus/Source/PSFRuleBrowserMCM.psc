
Scriptname PSFRuleBrowserMCM extends SKI_ConfigBase

;==============================================================================
; PSF Rule Browser MCM
;
; Stage 2:
;     - Rule Browser page
;     - Boolean Rules page
;     - Numeric Rules page
;     - Compact selectable rule entries
;     - Boolean rule detail/edit view
;     - Numeric rule detail/edit view
;     - Delete selected rule
;     - Save rules to named package
;     - Select existing package
;     - Load selected package
;     - Clear all loaded rules
;
; IMPORTANT:
;
;     PSFMCMData remains the authoritative storage for player rules.
;
;     PSFRuleBrowserMCM only reads and requests changes.
;
;     PSFRulePackageManager owns JSON persistence.
;
;     PSFRuleManager is NOT used for persistence.
;==============================================================================


;==============================================================================
; REFERENCES
;==============================================================================

PSFMCMData Property MCMData Auto

PSFRulePackageManager Property PackageManager Auto


;==============================================================================
; SETTINGS
;==============================================================================

Int Property RulesPerPage = 6 AutoReadOnly


;==============================================================================
; INTERNAL STATE
;==============================================================================

Int _currentBrowserPage = 0
Int _currentBooleanPage = 0
Int _currentNumericPage = 0

;------------------------------------------------------------------------------
; Selected rule
;
; Type:
;     0 = BOOLEAN
;     1 = NUMERIC
;------------------------------------------------------------------------------

Int _selectedRuleType = -1
Int _selectedRuleIndex = -1
Int _selectedRuleID = -1

;------------------------------------------------------------------------------
; Detail mode
;
; False = list
; True  = detail view
;------------------------------------------------------------------------------

Bool _showDetails = False


;==============================================================================
; PAGE NAMES
;==============================================================================

String Property PAGE_BROWSER = "Rule Browser" AutoReadOnly
String Property PAGE_BOOLEAN = "Boolean Rules" AutoReadOnly
String Property PAGE_NUMERIC = "Numeric Rules" AutoReadOnly


;==============================================================================
; OPTION STORAGE
;==============================================================================

Int[] _browserRuleOptions
Int[] _booleanRuleOptions
Int[] _numericRuleOptions

Int _browserPreviousOption = -1
Int _browserNextOption = -1

Int _booleanPreviousOption = -1
Int _booleanNextOption = -1

Int _numericPreviousOption = -1
Int _numericNextOption = -1


;==============================================================================
; DETAIL OPTIONS
;==============================================================================

Int _detailBackOption = -1
Int _detailDeleteOption = -1
Int _detailSaveOption = -1

Int _detailEnabledOption = -1
Int _detailRequiredOption = -1
Int _detailExecutionOption = -1
Int _detailIntervalOption = -1
Int _detailMessageOption = -1

;------------------------------------------------------------------------------
; Numeric detail options
;------------------------------------------------------------------------------

Int _numericEnabledOption = -1
Int _numericOperatorOption = -1
Int _numericThresholdOption = -1
Int _numericExecutionOption = -1
Int _numericIntervalOption = -1


;==============================================================================
; PERSISTENCE OPTIONS
;==============================================================================

Int _saveOption = -1
Int _loadSelectedOption = -1
Int _packageNameOption = -1
Int _clearAllPackagesOption = -1

String _packageName = "PSF_PlayerRules"

;------------------------------------------------------------------------------
; Existing package selection
;------------------------------------------------------------------------------

String[] _packageFiles
Int[] _packageOptions
Int _packageOptionCount = 0

Int _selectedPackageIndex = -1
String _selectedPackageFile = ""
String _selectedPackageName = ""

; 146.2A: selection uses permanent IDs, never mutable array positions.
Int[] _pmBooleanIDs
Int[] _pmNumericIDs
Int _pmBooleanCount = 0
Int _pmNumericCount = 0
Int[] _pmOptions
Int[] _pmVisibleIDs
Int[] _pmVisibleTypes
Int _pmVisibleCount = 0
Int _pmPrev = -1
Int _pmNext = -1
Int _pmSave = -1
Int _pmClear = -1
Int _pmName = -1
Int _pmDelete = -1
Int _pmPreviewPrev = -1
Int _pmPreviewNext = -1
Int _pmRulePage = 0
Int _pmFilePage = 0
Int _pmPreviewPage = 0
String _pmPage = "Rule Packages"
String _pmDraftName = "My Package"
String _pmFile = ""
String[] _pmFiles
Int _pmManagedSlot = 0
Int _pmEditSlot = 0
Bool _pmShowFiles = False
Int _pmManagedPage = 0
Int _pmSwitch = -1
Int _pmEdit = -1
Int _pmManagedSave = -1
Int _pmCancel = -1
Int _pmManagedDelete = -1



;==============================================================================
; MCM INITIALIZATION
;==============================================================================

Event OnConfigInit()

    ModName = "Argus Package Manager"

    PMSetupPages()
    PMResetSelection()

    ;----------------------------------------------------------------------
    ; OPTION ARRAYS
    ;----------------------------------------------------------------------

    _browserRuleOptions = new Int[6]
    _booleanRuleOptions = new Int[6]
    _numericRuleOptions = new Int[6]

    ;----------------------------------------------------------------------
    ; PACKAGE OPTIONS
    ;----------------------------------------------------------------------

    _packageOptions = new Int[6]
    _packageOptionCount = 0

    ;----------------------------------------------------------------------
    ; PACKAGE MANAGER REFERENCE
    ;----------------------------------------------------------------------

    If PackageManager != None

        PackageManager.MCMData = MCMData
        If MCMData != None
            MCMData.RCBindStandalonePackageManager(PackageManager)
        EndIf

        Debug.Trace( \
            "[PSF][RuleBrowser] PackageManager.MCMData reference assigned." \
        )

    Else

        Debug.Trace( \
            "[PSF][RuleBrowser] ERROR: PackageManager is NONE." \
        )

    EndIf

    ;----------------------------------------------------------------------
    ; INITIALIZATION LOG
    ;----------------------------------------------------------------------

    Debug.Trace( \
        "[PSF][RuleBrowser] OnConfigInit called." \
    )

    Debug.Trace( \
        "[PSF][RuleBrowser] MCM initialized." \
    )

EndEvent


;==============================================================================
; PAGE RESET
;==============================================================================

Event OnPageReset(String asPage)
    PMSetupPages()
    If asPage == "Create Package" || asPage == "API Packages"
        _pmPage = asPage
    Else
        _pmPage = "Rule Packages"
    EndIf
    If _pmPage != "Rule Packages" && _pmEditSlot > 0
        _pmEditSlot = 0
        PMResetSelection()
        _pmDraftName = "My Package"
    EndIf
    PMResetOptions()
    SetCursorFillMode(TOP_TO_BOTTOM)
    If !ValidateMCMData()
        Return
    EndIf
    If PackageManager == None
        AddTextOption("Package Manager", "Unavailable")
        Return
    EndIf
    MCMData.RCBindStandalonePackageManager(PackageManager)
    If _pmPage == "Create Package"
        PMBuildCreatePage()
    ElseIf _pmPage == "API Packages"
        AddHeaderOption("API PACKAGES")
        _pmName = AddInputOption("Package Name", _pmDraftName)
        _rcAPIExport = AddTextOption("Export All Saved APIs", "EXPORT")
        AddTextOption("Import API Packages", "Use Saved JSON Files")
    Else
        If _pmEditSlot > 0
            PMBuildCreatePage()
        ElseIf _pmShowFiles
            _pmSwitch = AddTextOption("Managed Packages", "VIEW")
            PMBuildFilesPage()
        Else
            PMBuildManagedPage()
        EndIf
    EndIf
EndEvent


;==============================================================================
; VALIDATE REFERENCES
;==============================================================================

Bool Function ValidateMCMData()

    If MCMData == None

        AddHeaderOption("PSF RULE BROWSER")

        AddTextOption( \
            "ERROR: MCM Data not assigned.", \
            0 \
        )

        Debug.Trace( \
            "[PSF][RuleBrowser] ERROR: MCMData is NONE." \
        )

        Return False

    EndIf

    Return True

EndFunction


;==============================================================================
; BROWSER PAGE
;==============================================================================

Function BuildBrowserPage()

    Int totalRules = 0
    Int pageCount = 0
    Int startPosition = 0
    Int endPosition = 0
    Int displayPosition = 0

    If !ValidateMCMData()

        Return

    EndIf

    totalRules = MCMData.GetRuleCount()

    If totalRules > 0

        pageCount = ((totalRules - 1) / RulesPerPage) + 1

    Else

        pageCount = 0

    EndIf

    If pageCount <= 0

        _currentBrowserPage = 0

    ElseIf _currentBrowserPage >= pageCount

        _currentBrowserPage = pageCount - 1

    EndIf

    AddHeaderOption("PSF RULE BROWSER")

    AddTextOption( \
        "Total Rules", \
        totalRules as String \
    )

    If pageCount > 0

        AddTextOption( \
            "Page", \
            (_currentBrowserPage + 1) + " / " + pageCount \
        )

    Else

        AddTextOption( \
            "Page", \
            "0 / 0" \
        )

    EndIf

    AddEmptyOption()


    ;----------------------------------------------------------------------
    ; RULE PERSISTENCE
    ;----------------------------------------------------------------------

    AddHeaderOption("RULE PERSISTENCE")

    If PackageManager != None

        _packageNameOption = AddInputOption( \
            "Package Name", \
            _packageName \
        )

        _saveOption = AddTextOption( \
            "Save Rules", \
            "SAVE" \
        )

        BuildPackageSelection()

        If _selectedPackageIndex >= 0

            _loadSelectedOption = AddTextOption( \
                "Load Selected Package", \
                "LOAD" \
            )

        Else

            _loadSelectedOption = AddTextOption( \
                "Load Selected Package", \
                "SELECT PACKAGE" \
            )

        EndIf

        _clearAllPackagesOption = AddTextOption( \
            "Clear All Loaded Packages", \
            "CLEAR" \
        )

    Else

        AddTextOption( \
            "Save Rules", \
            "Package Manager unavailable" \
        )

        AddTextOption( \
            "Load Selected Package", \
            "Package Manager unavailable" \
        )

        _saveOption = -1
        _loadSelectedOption = -1
        _clearAllPackagesOption = -1

    EndIf

    AddEmptyOption()


    ;----------------------------------------------------------------------
    ; NO RULES
    ;----------------------------------------------------------------------

    If totalRules <= 0

        AddHeaderOption("RULES")

        AddTextOption( \
            "No PSF rules have been created.", \
            "" \
        )

        Return

    EndIf


    ;----------------------------------------------------------------------
    ; RULE RANGE
    ;----------------------------------------------------------------------

    startPosition = _currentBrowserPage * 6

    endPosition = startPosition + 6

    If endPosition > totalRules

        endPosition = totalRules

    EndIf

    AddHeaderOption("RULES")

    _browserRuleOptions = new Int[6]

    displayPosition = startPosition

    While displayPosition < endPosition

        AddBrowserRule( \
            displayPosition, \
            displayPosition - startPosition \
        )

        displayPosition += 1

    EndWhile


    ;----------------------------------------------------------------------
    ; PAGE NAVIGATION
    ;----------------------------------------------------------------------

    AddEmptyOption()

    AddHeaderOption("PAGE NAVIGATION")

    _browserPreviousOption = AddTextOption( \
        "Previous Page", \
        "" \
    )

    _browserNextOption = AddTextOption( \
        "Next Page", \
        "" \
    )

EndFunction


;==============================================================================
; BUILD PACKAGE SELECTION
;==============================================================================

Function BuildPackageSelection()

    Int packageCount = 0
    Int i = 0
    String packageName = ""

    _packageOptionCount = 0

    If PackageManager == None

        Return

    EndIf

    _packageFiles = PackageManager.GetPackageFiles()

    If _packageFiles == None

        _packageOptions = new Int[6]

        AddTextOption( \
            "No packages found.", \
            "" \
        )

        Return

    EndIf

    packageCount = _packageFiles.Length

    If packageCount <= 0

        _packageOptions = new Int[6]

        AddTextOption( \
            "No packages found.", \
            "" \
        )

        Return

    EndIf

    _packageOptions = new Int[6]

    If packageCount > 6

        packageCount = 6

    EndIf

    i = 0

    While i < packageCount

        packageName = PackageManager.GetPackageFileName(i)

        _packageOptions[i] = AddTextOption( \
            packageName, \
            "SELECT" \
        )

        i += 1

    EndWhile

    _packageOptionCount = packageCount

EndFunction


;==============================================================================
; SELECT PACKAGE
;==============================================================================

Function SelectPackage(Int aiIndex)

    If PackageManager == None

        Return

    EndIf

    If _packageFiles == None

        Return

    EndIf

    If aiIndex < 0

        Return

    EndIf

    If aiIndex >= _packageFiles.Length

        Return

    EndIf

    _selectedPackageIndex = aiIndex

    _selectedPackageFile = PackageManager.GetPackageFileName(aiIndex)

    _selectedPackageName = PackageManager.GetPackageName(aiIndex)

    If _selectedPackageName == ""

        _selectedPackageName = _selectedPackageFile

    EndIf

    Debug.Trace( \
        "[PSF][RuleBrowser] Package selected: " + \
        _selectedPackageName \
    )

    Debug.Trace( \
        "[PSF][RuleBrowser] Package file: " + \
        _selectedPackageFile \
    )

    ForcePageReset()

EndFunction


;==============================================================================
; LOAD SELECTED PACKAGE
;==============================================================================

Function LoadSelectedPackage()

    If PackageManager == None

        Debug.Trace( \
            "[PSF][RuleBrowser] ERROR: PackageManager is NONE." \
        )

        Return

    EndIf

    If _selectedPackageIndex < 0

        Debug.Trace( \
            "[PSF][RuleBrowser] ERROR: No package selected." \
        )

        Return

    EndIf

    If _selectedPackageFile == ""

        Debug.Trace( \
            "[PSF][RuleBrowser] ERROR: Selected package filename is empty." \
        )

        Return

    EndIf

    Debug.Trace( \
        "[PSF][RuleBrowser] Loading selected package: " + \
        _selectedPackageName \
    )

    Debug.Trace( \
        "[PSF][RuleBrowser] Package file: " + \
        _selectedPackageFile \
    )

    PackageManager.LoadPackageFile( \
        _selectedPackageFile \
    )

    _selectedRuleType = -1
    _selectedRuleIndex = -1
    _selectedRuleID = -1

    _showDetails = False

    ForcePageReset()

EndFunction


;==============================================================================
; ADD BROWSER RULE
;==============================================================================

Function AddBrowserRule( \
    Int aiDisplayPosition, \
    Int aiOptionIndex \
)

    Int booleanCount = 0
    Int numericIndex = -1
    Int ruleID = -1

    String ruleType = ""
    String sourceText = ""
    String displayText = ""

    booleanCount = MCMData.GetBooleanInstructionCount()


    ;----------------------------------------------------------------------
    ; BOOLEAN
    ;----------------------------------------------------------------------

    If aiDisplayPosition < booleanCount

        ruleID = MCMData.GetBooleanInstructionRuleID( \
            aiDisplayPosition \
        )

        sourceText = GetBooleanSourceText( \
            aiDisplayPosition \
        )

        ruleType = "BOOLEAN"

        displayText = "Rule " + ruleID
        displayText = displayText + " | "
        displayText = displayText + ruleType
        displayText = displayText + " | "
        displayText = displayText + sourceText

        _browserRuleOptions[aiOptionIndex] = AddTextOption( \
            displayText, \
            "SELECT" \
        )

        Return

    EndIf


    ;----------------------------------------------------------------------
    ; NUMERIC
    ;----------------------------------------------------------------------

    numericIndex = aiDisplayPosition - booleanCount

    ruleID = MCMData.GetNumericInstructionRuleID( \
        numericIndex \
    )

    sourceText = GetNumericSourceText( \
        numericIndex \
    )

    ruleType = "NUMERIC"

    displayText = "Rule " + ruleID
    displayText = displayText + " | "
    displayText = displayText + ruleType
    displayText = displayText + " | "
    displayText = displayText + sourceText

    _browserRuleOptions[aiOptionIndex] = AddTextOption( \
        displayText, \
        "SELECT" \
    )

EndFunction


;==============================================================================
; BOOLEAN PAGE
;==============================================================================

Function BuildBooleanPage()

    Int totalRules = 0
    Int pageCount = 0
    Int startIndex = 0
    Int endIndex = 0
    Int i = 0
    Int optionIndex = 0

    String displayText = ""

    If !ValidateMCMData()

        Return

    EndIf

    totalRules = MCMData.GetBooleanInstructionCount()

    If totalRules > 0

        pageCount = ((totalRules - 1) / RulesPerPage) + 1

    Else

        pageCount = 0

    EndIf

    If pageCount <= 0

        _currentBooleanPage = 0

    ElseIf _currentBooleanPage >= pageCount

        _currentBooleanPage = pageCount - 1

    EndIf

    AddHeaderOption("BOOLEAN RULES")

    AddTextOption( \
        "Total Boolean Rules", \
        totalRules as String \
    )

    If pageCount > 0

        AddTextOption( \
            "Page", \
            (_currentBooleanPage + 1) + " / " + pageCount \
        )

    Else

        AddTextOption( \
            "Page", \
            "0 / 0" \
        )

    EndIf

    AddEmptyOption()

    If totalRules <= 0

        AddTextOption( \
            "No Boolean rules have been created.", \
            "" \
        )

        Return

    EndIf

    startIndex = _currentBooleanPage * 6

    endIndex = startIndex + 6

    If endIndex > totalRules

        endIndex = totalRules

    EndIf

    AddHeaderOption("RULES")

    _booleanRuleOptions = new Int[6]

    i = startIndex
    optionIndex = 0

    While i < endIndex

        displayText = "Rule "
        displayText = displayText + MCMData.GetBooleanInstructionRuleID(i)
        displayText = displayText + " | BOOLEAN | "
        displayText = displayText + GetBooleanSourceText(i)

        _booleanRuleOptions[optionIndex] = AddTextOption( \
            displayText, \
            "SELECT" \
        )

        i += 1
        optionIndex += 1

    EndWhile

    AddEmptyOption()

    AddHeaderOption("PAGE NAVIGATION")

    _booleanPreviousOption = AddTextOption( \
        "Previous Page", \
        "" \
    )

    _booleanNextOption = AddTextOption( \
        "Next Page", \
        "" \
    )

EndFunction


;==============================================================================
; NUMERIC PAGE
;==============================================================================

Function BuildNumericPage()

    Int totalRules = 0
    Int pageCount = 0
    Int startIndex = 0
    Int endIndex = 0
    Int i = 0
    Int optionIndex = 0

    String displayText = ""

    If !ValidateMCMData()

        Return

    EndIf

    totalRules = MCMData.GetNumericInstructionCount()

    If totalRules > 0

        pageCount = ((totalRules - 1) / RulesPerPage) + 1

    Else

        pageCount = 0

    EndIf

    If pageCount <= 0

        _currentNumericPage = 0

    ElseIf _currentNumericPage >= pageCount

        _currentNumericPage = pageCount - 1

    EndIf

    AddHeaderOption("NUMERIC RULES")

    AddTextOption( \
        "Total Numeric Rules", \
        totalRules as String \
    )

    If pageCount > 0

        AddTextOption( \
            "Page", \
            (_currentNumericPage + 1) + " / " + pageCount \
        )

    Else

        AddTextOption( \
            "Page", \
            "0 / 0" \
        )

    EndIf

    AddEmptyOption()

    If totalRules <= 0

        AddTextOption( \
            "No Numeric rules have been created.", \
            "" \
        )

        Return

    EndIf

    startIndex = _currentNumericPage * 6

    endIndex = startIndex + 6

    If endIndex > totalRules

        endIndex = totalRules

    EndIf

    AddHeaderOption("RULES")

    _numericRuleOptions = new Int[6]

    i = startIndex
    optionIndex = 0

    While i < endIndex

        displayText = "Rule "
        displayText = displayText + MCMData.GetNumericInstructionRuleID(i)
        displayText = displayText + " | NUMERIC | "
        displayText = displayText + GetNumericSourceText(i)

        _numericRuleOptions[optionIndex] = AddTextOption( \
            displayText, \
            "SELECT" \
        )

        i += 1
        optionIndex += 1

    EndWhile

    AddEmptyOption()

    AddHeaderOption("PAGE NAVIGATION")

    _numericPreviousOption = AddTextOption( \
        "Previous Page", \
        "" \
    )

    _numericNextOption = AddTextOption( \
        "Next Page", \
        "" \
    )

EndFunction


;==============================================================================
; BROWSER DETAILS
;==============================================================================

Function BuildBrowserDetails()

    If !SelectedRuleStillExists()

        AddHeaderOption("RULE DETAILS")

        AddTextOption( \
            "Selected rule no longer exists.", \
            "" \
        )

        _detailBackOption = AddTextOption( \
            "Back", \
            "" \
        )

        Return

    EndIf

    If _selectedRuleType == 0

        BuildBooleanDetails()

    ElseIf _selectedRuleType == 1

        BuildNumericDetails()

    EndIf

EndFunction


;==============================================================================
; BOOLEAN DETAILS
;==============================================================================

Function BuildBooleanDetails()

    Int ruleID = -1
    Bool enabled = False
    Bool requiredValue = True

    Int actionID = -1
    Int executionMode = 0

    Float executionInterval = 0.0

    String sourceText = ""
    String ruleMessage = ""

    ruleID = MCMData.GetBooleanInstructionRuleID( \
        _selectedRuleIndex \
    )

    enabled = MCMData.IsBooleanInstructionEnabled( \
        _selectedRuleIndex \
    )

    requiredValue = MCMData.GetBooleanInstructionRequiredValue( \
        _selectedRuleIndex \
    )

    actionID = MCMData.GetBooleanInstructionActionID( \
        _selectedRuleIndex \
    )

    executionMode = MCMData.GetBooleanInstructionExecutionMode( \
        _selectedRuleIndex \
    )

    executionInterval = MCMData.GetBooleanInstructionExecutionInterval( \
        _selectedRuleIndex \
    )

    sourceText = GetBooleanSourceText( \
        _selectedRuleIndex \
    )

    ruleMessage = MCMData.GetBooleanInstructionMessage( \
        _selectedRuleIndex \
    )

    AddHeaderOption("BOOLEAN RULE " + ruleID)

    AddTextOption( \
        "Source", \
        sourceText \
    )

    AddTextOption( \
        "Action ID", \
        actionID as String \
    )

    _detailEnabledOption = AddToggleOption( \
        "Enabled", \
        enabled \
    )

    _detailRequiredOption = AddToggleOption( \
        "Required", \
        requiredValue \
    )

    _detailExecutionOption = AddToggleOption( \
        "Recurring", \
        executionMode == MCMData.EXECUTION_RECURRING \
    )

    If executionMode == MCMData.EXECUTION_RECURRING

        _detailIntervalOption = AddSliderOption( \
            "Interval", \
            executionInterval, \
            "{1} seconds" \
        )

    Else

        _detailIntervalOption = -1

    EndIf

    _detailMessageOption = AddInputOption( \
        "Message", \
        ruleMessage \
    )

    AddEmptyOption()

    AddHeaderOption("RULE ACTIONS")

    _detailSaveOption = AddTextOption( \
        "Save Changes", \
        "APPLY" \
    )

    _detailDeleteOption = AddTextOption( \
        "DELETE RULE", \
        "DELETE" \
    )

    _detailBackOption = AddTextOption( \
        "Back", \
        "" \
    )

EndFunction


;==============================================================================
; NUMERIC DETAILS
;==============================================================================

Function BuildNumericDetails()

    Int ruleID = -1
    Bool enabled = False

    Int operatorMode = 0
    Float threshold = 0.0

    Int actionID = -1
    Int executionMode = 0

    Float executionInterval = 0.0

    String sourceText = ""
    String ruleMessage = ""

    ruleID = MCMData.GetNumericInstructionRuleID( \
        _selectedRuleIndex \
    )

    enabled = MCMData.IsNumericInstructionEnabled( \
        _selectedRuleIndex \
    )

    operatorMode = MCMData.GetNumericInstructionOperator( \
        _selectedRuleIndex \
    )

    threshold = MCMData.GetNumericInstructionThreshold( \
        _selectedRuleIndex \
    )

    actionID = MCMData.GetNumericInstructionActionID( \
        _selectedRuleIndex \
    )

    executionMode = MCMData.GetNumericInstructionExecutionMode( \
        _selectedRuleIndex \
    )

    executionInterval = MCMData.GetNumericInstructionExecutionInterval( \
        _selectedRuleIndex \
    )

    sourceText = GetNumericSourceText( \
        _selectedRuleIndex \
    )

    ruleMessage = MCMData.GetNumericInstructionMessage( \
        _selectedRuleIndex \
    )

    AddHeaderOption("NUMERIC RULE " + ruleID)

    AddTextOption( \
        "Source", \
        sourceText \
    )

    AddTextOption( \
        "Action ID", \
        actionID as String \
    )

    _numericEnabledOption = AddToggleOption( \
        "Enabled", \
        enabled \
    )

    _numericOperatorOption = AddMenuOption( \
        "Operator", \
        GetOperatorText(operatorMode) \
    )

    if operatorMode >= 6
        _numericThresholdOption = AddInputOption( \
            "Threshold", \
            threshold as String, \
            OPTION_FLAG_DISABLED \
        )
    else
        _numericThresholdOption = AddInputOption( \
            "Threshold", \
            threshold as String \
        )
    endif

    if operatorMode >= 6
        _numericExecutionOption = AddToggleOption( \
            "Recurring", \
            executionMode == MCMData.EXECUTION_RECURRING, \
            OPTION_FLAG_DISABLED \
        )
    else
        _numericExecutionOption = AddToggleOption( \
            "Recurring", \
            executionMode == MCMData.EXECUTION_RECURRING \
        )
    endif

    If executionMode == MCMData.EXECUTION_RECURRING

        _numericIntervalOption = AddSliderOption( \
            "Interval", \
            executionInterval, \
            "{1} seconds" \
        )

    Else

        _numericIntervalOption = -1

    EndIf

    _detailMessageOption = AddInputOption( \
        "Message", \
        ruleMessage \
    )

    AddEmptyOption()

    AddHeaderOption("RULE ACTIONS")

    _detailSaveOption = AddTextOption( \
        "Save Changes", \
        "APPLY" \
    )

    _detailDeleteOption = AddTextOption( \
        "DELETE RULE", \
        "DELETE" \
    )

    _detailBackOption = AddTextOption( \
        "Back", \
        "" \
    )

EndFunction


;==============================================================================
; BOOLEAN SOURCE
;==============================================================================

String Function GetBooleanSourceText(Int aiIndex)

    Int sourceType = 0

    sourceType = MCMData.GetBooleanInstructionSourceType( \
        aiIndex \
    )

    If sourceType == MCMData.SOURCE_API

        Return MCMData.GetBooleanInstructionAPIScript(aiIndex) + "." + MCMData.GetBooleanInstructionAPIFunction(aiIndex)

    EndIf

    Return MCMData.GetBooleanInstructionNamespace(aiIndex)

EndFunction


;==============================================================================
; NUMERIC SOURCE
;==============================================================================

String Function GetNumericSourceText(Int aiIndex)

    Int sourceType = 0

    sourceType = MCMData.GetNumericInstructionSourceType( \
        aiIndex \
    )

    If sourceType == MCMData.SOURCE_API

        Return MCMData.GetNumericInstructionAPIScript(aiIndex) + "." + MCMData.GetNumericInstructionAPIFunction(aiIndex)

    EndIf

    Return MCMData.GetNumericInstructionNamespace(aiIndex)

EndFunction


;==============================================================================
; BOOLEAN CONDITION TEXT
;==============================================================================

String Function GetBooleanConditionText(Bool abRequired)

    If abRequired

        Return "= TRUE"

    EndIf

    Return "!= TRUE"

EndFunction


;==============================================================================
; BOOL TEXT
;==============================================================================

String Function GetBoolText(Bool abValue)

    If abValue

        Return "ON"

    EndIf

    Return "OFF"

EndFunction


;==============================================================================
; EXECUTION MODE TEXT
;==============================================================================

String Function GetExecutionModeText(Int aiMode)

    If aiMode == MCMData.EXECUTION_RECURRING

        Return "RECURRING"

    EndIf

    Return "ONCE"

EndFunction


;==============================================================================
; OPERATOR TEXT
;==============================================================================

String Function GetOperatorText(Int aiOperator)

    If aiOperator == MCMData.OP_GREATER_THAN

        Return ">"

    ElseIf aiOperator == MCMData.OP_GREATER_EQUAL

        Return ">="

    ElseIf aiOperator == MCMData.OP_LESS_THAN

        Return "<"

    ElseIf aiOperator == MCMData.OP_LESS_EQUAL

        Return "<="

    ElseIf aiOperator == MCMData.OP_EQUAL

        Return "="

    ElseIf aiOperator == MCMData.OP_NOT_EQUAL

        Return "!="

    elseif aiOperator == 6
        return "Value increased"
    elseif aiOperator == 7
        return "Value decreased"
    elseif aiOperator == 8
        return "Value changed"
    EndIf

    Return "?"

EndFunction


;==============================================================================
; NUMERIC OPERATOR OPTIONS
;==============================================================================

String[] Function GetNumericOperatorOptions()

    String[] options = new String[9]

    options[0] = ">"
    options[1] = ">="
    options[2] = "<"
    options[3] = "<="
    options[4] = "="
    options[5] = "!="
    options[6] = "Value increased"
    options[7] = "Value decreased"
    options[8] = "Value changed"

    Return options

EndFunction


;==============================================================================
; SELECT BOOLEAN RULE
;==============================================================================

Function SelectBooleanRule(Int aiIndex)

    If MCMData == None

        Return

    EndIf

    If aiIndex < 0

        Return

    EndIf

    If aiIndex >= MCMData.GetBooleanInstructionCount()

        Return

    EndIf

    _selectedRuleType = 0

    _selectedRuleIndex = aiIndex

    _selectedRuleID = MCMData.GetBooleanInstructionRuleID( \
        aiIndex \
    )

    _showDetails = True

    Debug.Trace( \
        "[PSF][RuleBrowser] Selected Boolean Rule ID = " + _selectedRuleID \
    )

    ForcePageReset()

EndFunction


;==============================================================================
; SELECT NUMERIC RULE
;==============================================================================

Function SelectNumericRule(Int aiIndex)

    If MCMData == None

        Return

    EndIf

    If aiIndex < 0

        Return

    EndIf

    If aiIndex >= MCMData.GetNumericInstructionCount()

        Return

    EndIf

    _selectedRuleType = 1

    _selectedRuleIndex = aiIndex

    _selectedRuleID = MCMData.GetNumericInstructionRuleID( \
        aiIndex \
    )

    _showDetails = True

    Debug.Trace( \
        "[PSF][RuleBrowser] Selected Numeric Rule ID = " + _selectedRuleID \
    )

    ForcePageReset()

EndFunction


;==============================================================================
; SELECTED RULE VALIDATION
;==============================================================================

Bool Function SelectedRuleStillExists()

    If MCMData == None

        Return False

    EndIf

    If _selectedRuleType == 0

        If _selectedRuleIndex < 0

            Return False

        EndIf

        If _selectedRuleIndex >= MCMData.GetBooleanInstructionCount()

            Return False

        EndIf

        If MCMData.GetBooleanInstructionRuleID( \
            _selectedRuleIndex \
        ) != _selectedRuleID

            Return False

        EndIf

        Return True

    EndIf

    If _selectedRuleType == 1

        If _selectedRuleIndex < 0

            Return False

        EndIf

        If _selectedRuleIndex >= MCMData.GetNumericInstructionCount()

            Return False

        EndIf

        If MCMData.GetNumericInstructionRuleID( \
            _selectedRuleIndex \
        ) != _selectedRuleID

            Return False

        EndIf

        Return True

    EndIf

    Return False

EndFunction


;==============================================================================
; DELETE SELECTED RULE
;==============================================================================

Function DeleteSelectedRule()

    Int deletedRuleID = -1

    If !SelectedRuleStillExists()

        Debug.Trace( \
            "[PSF][RuleBrowser] Delete failed. Selected rule no longer exists." \
        )

        Return

    EndIf

    deletedRuleID = _selectedRuleID

    Debug.Trace( \
        "[PSF][RuleBrowser] Deleting Rule ID = " + deletedRuleID \
    )

    If _selectedRuleType == 0

        MCMData.RemoveBooleanInstruction( \
            _selectedRuleIndex \
        )

    ElseIf _selectedRuleType == 1

        MCMData.RemoveNumericInstruction( \
            _selectedRuleIndex \
        )

    EndIf

    Debug.Trace( \
        "[PSF][RuleBrowser] Deleted Rule ID = " + deletedRuleID \
    )

    _selectedRuleType = -1
    _selectedRuleIndex = -1
    _selectedRuleID = -1

    _showDetails = False

    ForcePageReset()

EndFunction


;==============================================================================
; BACK FROM DETAILS
;==============================================================================

Function BackFromDetails()

    _selectedRuleType = -1
    _selectedRuleIndex = -1
    _selectedRuleID = -1

    _showDetails = False

    ForcePageReset()

EndFunction


;==============================================================================
; BOOLEAN ENABLED
;==============================================================================

Function ToggleBooleanEnabled()

    Bool currentValue = False

    If !SelectedRuleStillExists()

        Return

    EndIf

    currentValue = MCMData.IsBooleanInstructionEnabled( \
        _selectedRuleIndex \
    )

    MCMData.SetBooleanInstructionEnabledByIndex( \
        _selectedRuleIndex, \
        !currentValue \
    )

    Debug.Trace( \
        "[PSF][RuleBrowser] Boolean Rule ID = " + _selectedRuleID + \
        " Enabled = " + (!currentValue) \
    )

    ForcePageReset()

EndFunction


;==============================================================================
; BOOLEAN REQUIRED VALUE
;==============================================================================

Function ToggleBooleanRequired()

    Bool currentValue = True

    If !SelectedRuleStillExists()

        Return

    EndIf

    currentValue = MCMData.GetBooleanInstructionRequiredValue( \
        _selectedRuleIndex \
    )

    MCMData.SetBooleanInstructionRequiredValue( \
        _selectedRuleIndex, \
        !currentValue \
    )

    Debug.Trace( \
        "[PSF][RuleBrowser] Boolean Rule ID = " + _selectedRuleID + \
        " Required = " + (!currentValue) \
    )

    ForcePageReset()

EndFunction


;==============================================================================
; BOOLEAN EXECUTION MODE
;==============================================================================

Function ToggleBooleanExecution()

    Int currentMode = 0
    Int newMode = 0

    If !SelectedRuleStillExists()

        Return

    EndIf

    currentMode = MCMData.GetBooleanInstructionExecutionMode( \
        _selectedRuleIndex \
    )

    If currentMode == MCMData.EXECUTION_RECURRING

        newMode = MCMData.EXECUTION_ONCE

    Else

        newMode = MCMData.EXECUTION_RECURRING

    EndIf

    MCMData.SetBooleanInstructionExecutionMode( \
        _selectedRuleIndex, \
        newMode \
    )

    Debug.Trace( \
        "[PSF][RuleBrowser] Boolean Rule ID = " + _selectedRuleID + \
        " Execution Mode = " + newMode \
    )

    ForcePageReset()

EndFunction


;==============================================================================
; BOOLEAN INTERVAL
;==============================================================================

Function SetBooleanInterval(Float afValue)

    If !SelectedRuleStillExists()

        Return

    EndIf

    If afValue < 0.1

        afValue = 0.1

    EndIf

    MCMData.SetBooleanInstructionExecutionInterval( \
        _selectedRuleIndex, \
        afValue \
    )

    Debug.Trace( \
        "[PSF][RuleBrowser] Boolean Rule ID = " + _selectedRuleID + \
        " Interval = " + afValue \
    )

    ForcePageReset()

EndFunction


;==============================================================================
; BOOLEAN MESSAGE
;==============================================================================

Function SetBooleanMessage(String asMessage)

    If !SelectedRuleStillExists()

        Return

    EndIf

    MCMData.SetBooleanInstructionMessage( \
        _selectedRuleIndex, \
        asMessage \
    )

    Debug.Trace( \
        "[PSF][RuleBrowser] Boolean Rule ID = " + _selectedRuleID + \
        " Message updated." \
    )

    ForcePageReset()

EndFunction


;==============================================================================
; NUMERIC ENABLED
;==============================================================================

Function ToggleNumericEnabled()

    Bool currentValue = False

    If !SelectedRuleStillExists()

        Return

    EndIf

    currentValue = MCMData.IsNumericInstructionEnabled( \
        _selectedRuleIndex \
    )

    MCMData.SetNumericInstructionEnabledByIndex( \
        _selectedRuleIndex, \
        !currentValue \
    )

    Debug.Trace( \
        "[PSF][RuleBrowser] Numeric Rule ID = " + _selectedRuleID + \
        " Enabled = " + (!currentValue) \
    )

    ForcePageReset()

EndFunction


;==============================================================================
; NUMERIC OPERATOR
;==============================================================================

Function SetNumericOperator(Int aiOperator)

    If !SelectedRuleStillExists()

        Return

    EndIf

    MCMData.SetNumericInstructionOperator( \
        _selectedRuleIndex, \
        aiOperator \
    )

    Debug.Trace( \
        "[PSF][RuleBrowser] Numeric Rule ID = " + _selectedRuleID + \
        " Operator = " + aiOperator \
    )

    ForcePageReset()

EndFunction


;==============================================================================
; NUMERIC THRESHOLD
;==============================================================================

Function SetNumericThreshold(String asValue)

    Float thresholdValue = 0.0

    If !SelectedRuleStillExists()

        Return

    EndIf

    thresholdValue = ParseFloat(asValue)

    MCMData.SetNumericInstructionThreshold( \
        _selectedRuleIndex, \
        thresholdValue \
    )

    Debug.Trace( \
        "[PSF][RuleBrowser] Numeric Rule ID = " + _selectedRuleID + \
        " Threshold = " + thresholdValue \
    )

    ForcePageReset()

EndFunction


;==============================================================================
; NUMERIC EXECUTION MODE
;==============================================================================

Function ToggleNumericExecution()

    Int currentMode = 0
    Int newMode = 0

    If !SelectedRuleStillExists()

        Return

    EndIf

    currentMode = MCMData.GetNumericInstructionExecutionMode( \
        _selectedRuleIndex \
    )

    If currentMode == MCMData.EXECUTION_RECURRING

        newMode = MCMData.EXECUTION_ONCE

    Else

        newMode = MCMData.EXECUTION_RECURRING

    EndIf

    MCMData.SetNumericInstructionExecutionMode( \
        _selectedRuleIndex, \
        newMode \
    )

    Debug.Trace( \
        "[PSF][RuleBrowser] Numeric Rule ID = " + _selectedRuleID + \
        " Execution Mode = " + newMode \
    )

    ForcePageReset()

EndFunction


;==============================================================================
; NUMERIC INTERVAL
;==============================================================================

Function SetNumericInterval(Float afValue)

    If !SelectedRuleStillExists()

        Return

    EndIf

    If afValue < 0.1

        afValue = 0.1

    EndIf

    MCMData.SetNumericInstructionExecutionInterval( \
        _selectedRuleIndex, \
        afValue \
    )

    Debug.Trace( \
        "[PSF][RuleBrowser] Numeric Rule ID = " + _selectedRuleID + \
        " Interval = " + afValue \
    )

    ForcePageReset()

EndFunction


;==============================================================================
; NUMERIC MESSAGE
;==============================================================================

Function SetNumericMessage(String asMessage)

    If !SelectedRuleStillExists()

        Return

    EndIf

    MCMData.SetNumericInstructionMessage( \
        _selectedRuleIndex, \
        asMessage \
    )

    Debug.Trace( \
        "[PSF][RuleBrowser] Numeric Rule ID = " + _selectedRuleID + \
        " Message updated." \
    )

    ForcePageReset()

EndFunction


;==============================================================================
; PARSE FLOAT
;==============================================================================

Float Function ParseFloat(String asValue)

    Int textLength = 0
    Int i = 0
    Int characterCode = 0

    Bool negative = False
    Bool decimalFound = False

    Float wholeValue = 0.0
    Float decimalValue = 0.0
    Float decimalMultiplier = 0.1

    textLength = StringUtil.GetLength(asValue)

    If textLength <= 0

        Return 0.0

    EndIf

    If StringUtil.GetNthChar(asValue, 0) == "-"

        negative = True
        i = 1

    EndIf

    While i < textLength

        String currentCharacter = StringUtil.GetNthChar( \
            asValue, \
            i \
        )

        If currentCharacter == "."

            If decimalFound

                Return 0.0

            EndIf

            decimalFound = True

        Else

            characterCode = StringUtil.AsOrd(currentCharacter)

            If characterCode < 48 || characterCode > 57

                Return 0.0

            EndIf

            If !decimalFound

                wholeValue = (wholeValue * 10.0) + \
                    (characterCode - 48)

            Else

                decimalValue = decimalValue + \
                    ((characterCode - 48) * decimalMultiplier)

                decimalMultiplier = decimalMultiplier * 0.1

            EndIf

        EndIf

        i += 1

    EndWhile

    wholeValue = wholeValue + decimalValue

    If negative

        wholeValue = -wholeValue

    EndIf

    Return wholeValue

EndFunction


;==============================================================================
; CLEAR ALL LOADED RULES
;==============================================================================

Function ClearAllLoadedPackages()

    Int booleanCount = 0
    Int numericCount = 0
    Int i = 0

    If MCMData == None

        Debug.Trace( \
            "[PSF][RuleBrowser] ERROR: MCMData is NONE." \
        )

        Return

    EndIf

    booleanCount = MCMData.GetBooleanInstructionCount()
    numericCount = MCMData.GetNumericInstructionCount()

    Debug.Trace( \
        "[PSF][RuleBrowser] Clearing all loaded rules." \
    )

    Debug.Trace( \
        "[PSF][RuleBrowser] Boolean rules before clear = " + \
        booleanCount \
    )

    Debug.Trace( \
        "[PSF][RuleBrowser] Numeric rules before clear = " + \
        numericCount \
    )

    i = booleanCount - 1

    While i >= 0

        MCMData.RemoveBooleanInstruction(i)

        i -= 1

    EndWhile

    i = numericCount - 1

    While i >= 0

        MCMData.RemoveNumericInstruction(i)

        i -= 1

    EndWhile

    _selectedRuleType = -1
    _selectedRuleIndex = -1
    _selectedRuleID = -1

    _showDetails = False

    _selectedPackageIndex = -1
    _selectedPackageFile = ""
    _selectedPackageName = ""

    Debug.Trace( \
        "[PSF][RuleBrowser] All loaded rules cleared." \
    )

    ForcePageReset()

EndFunction


;==============================================================================
; OPTION SELECT
;==============================================================================

Event OnOptionSelect(Int aiOption)
    Int i = 0
    Int ruleID = -1
    If MCMData == None || PackageManager == None
        Return
    EndIf
    If aiOption < 0
        Return
    EndIf
    If _pmPage == "Create Package" || (_pmPage == "Rule Packages" && _pmEditSlot > 0)
        If aiOption == _pmCancel
            _pmEditSlot = 0
            PMResetSelection()
        ElseIf aiOption == _pmManagedSave
            If PackageManager.IsSafeDraftName(_pmDraftName)
                Int savedSlot = MCMData.SaveManagedPackage(_pmEditSlot, _pmDraftName, _pmBooleanIDs, _pmBooleanCount, _pmNumericIDs, _pmNumericCount)
                If savedSlot > 0
                    _pmManagedSlot = savedSlot
                    _pmEditSlot = 0
                    _pmShowFiles = False
                    _pmManagedPage = 0
                    _pmPreviewPage = 0
                    PMResetSelection()
                    ShowMessage("Managed package saved in this game save. Existing rule settings unchanged.", False)
                Else
                    ShowMessage("Not saved: duplicate name, empty selection, rule already in another package, stale selection or package limit.", False)
                EndIf
            Else
                ShowMessage("Use a name of 1-64 letters, numbers, spaces, underscores or hyphens.", False)
            EndIf
        ElseIf aiOption == _pmPrev
            _pmRulePage -= 1
        ElseIf aiOption == _pmNext
            _pmRulePage += 1
        ElseIf aiOption == _pmClear
            PMResetSelection()
        ElseIf aiOption == _pmSave
            If PackageManager != None
                If PackageManager.RCExport(_pmDraftName, _pmBooleanIDs, _pmBooleanCount, _pmNumericIDs, _pmNumericCount)
                    ShowMessage("Portable rule package saved with API dependencies.", False)
                    PMResetSelection()
                Else
                    ShowMessage("Export failed: " + PackageManager.RCGetExportFailure(), False)
                EndIf
            EndIf
        Else
            While i < _pmVisibleCount
                If aiOption == _pmOptions[i]
                    ruleID = _pmVisibleIDs[i]
                    If _pmVisibleTypes[i] == 0
                        _pmBooleanCount = PMToggleID(_pmBooleanIDs, _pmBooleanCount, ruleID)
                    Else
                        _pmNumericCount = PMToggleID(_pmNumericIDs, _pmNumericCount, ruleID)
                    EndIf
                    i = _pmVisibleCount
                Else
                    i += 1
                EndIf
            EndWhile
        EndIf
        ForcePageReset()
    ElseIf _pmPage == "API Packages"
        If aiOption == _rcAPIExport
            If PackageManager.RCExport(_pmDraftName, _pmBooleanIDs, 0, _pmNumericIDs, 0, True)
                ShowMessage("API package saved.", False)
            Else
                ShowMessage("Export failed: " + PackageManager.RCGetExportFailure(), False)
            EndIf
        EndIf
        ForcePageReset()
    ElseIf _pmPage == "Rule Packages"
        If aiOption == _pmSwitch
            _pmShowFiles = !_pmShowFiles
            _pmPreviewPage = 0
        ElseIf !_pmShowFiles
            PMSelectManagedOption(aiOption)
        ElseIf aiOption == _pmPrev
            _pmFilePage -= 1
        ElseIf aiOption == _pmNext
            _pmFilePage += 1
        ElseIf aiOption == _pmPreviewPrev
            _pmPreviewPage -= 1
        ElseIf aiOption == _pmPreviewNext
            _pmPreviewPage += 1
        ElseIf aiOption == _rcImport && _pmFile != ""
            If ShowMessage("Import this package? New rules stay disabled. Matching API configurations may be enabled globally to satisfy dependencies.", True, "Import", "Cancel")
                Int imported = PackageManager.RCImport(_pmFile)
                If imported == -2
                    If ShowMessage("A package with this name already exists. Replace it and all its member rules? Replacement rules start disabled.", True, "Replace", "Cancel")
                        imported = PackageManager.RCImportMode(_pmFile, True)
                    Else
                        ForcePageReset()
                        Return
                    EndIf
                EndIf
                If imported == 33
                    ShowMessage("API configurations imported. Review enabled status in Argus.", False)
                ElseIf imported > 0
                    _pmManagedSlot = imported
                    _pmShowFiles = False
                    _pmPreviewPage = 0
                    ShowMessage("Package imported. Rules are disabled. Review and enable its members.", False)
                    RCShowConflict(imported)
                ElseIf imported == -1
                    ShowMessage("Rules changed locally but global publication failed. Retry Publish global changes.", False)
                Else
                    ShowMessage("Import refused or failed. No new rules activated. Check name, capacity, dependencies and log. Unused API entries may remain.", False)
                EndIf
            EndIf
        ElseIf aiOption == _pmDelete && _pmFile != "" && PackageManager != None
            If ShowMessage("Delete this saved JSON file? Active rules are not changed.", True, "Delete", "Cancel")
                If PackageManager.RCDeleteFile(_pmFile)
                    _pmFile = ""
                    _pmPreviewPage = 0
                Else
                    ShowMessage("File could not be deleted.", False)
                EndIf
            EndIf
        Else
            While i < _pmVisibleCount
                If aiOption == _pmOptions[i]
                    _pmFile = PackageManager.PackageBaseName(_pmFiles[_pmVisibleIDs[i]])
                    _pmPreviewPage = 0
                    i = _pmVisibleCount
                Else
                    i += 1
                EndIf
            EndWhile
        EndIf
        ForcePageReset()
    EndIf
EndEvent


;==============================================================================
; SLIDER OPEN
;==============================================================================

Event OnOptionSliderOpen(Int aiOption)
    ; Legacy rule-edit controls are no longer exposed here.
EndEvent


;==============================================================================
; SLIDER ACCEPT
;==============================================================================

Event OnOptionSliderAccept(Int aiOption, Float afValue)
    ; Legacy rule-edit controls are no longer exposed here.
EndEvent


;==============================================================================
; INPUT OPEN
;==============================================================================

Event OnOptionInputOpen(Int aiOption)
    If (_pmPage == "Create Package" || _pmPage == "API Packages" || (_pmPage == "Rule Packages" && _pmEditSlot > 0)) && aiOption == _pmName
        SetInputDialogStartText(_pmDraftName)
    EndIf
EndEvent


;==============================================================================
; INPUT ACCEPT
;==============================================================================

Event OnOptionInputAccept(Int aiOption, String asValue)
    If (_pmPage == "Create Package" || _pmPage == "API Packages" || (_pmPage == "Rule Packages" && _pmEditSlot > 0)) && aiOption == _pmName
        _pmDraftName = asValue
        ForcePageReset()
    EndIf
EndEvent


;==============================================================================
; MENU OPEN
;==============================================================================

Event OnOptionMenuOpen(Int aiOption)
    ; Legacy rule-edit controls are no longer exposed here.
EndEvent


;==============================================================================
; MENU ACCEPT
;==============================================================================

Event OnOptionMenuAccept(Int aiOption, Int aiIndex)
    ; Legacy rule-edit controls are no longer exposed here.
EndEvent


;==============================================================================
; PREVIOUS BROWSER PAGE
;==============================================================================

Function PreviousBrowserPage()

    If _currentBrowserPage <= 0

        Return

    EndIf

    _currentBrowserPage -= 1

    ForcePageReset()

EndFunction


;==============================================================================
; NEXT BROWSER PAGE
;==============================================================================

Function NextBrowserPage()

    Int totalRules = 0
    Int pageCount = 0

    totalRules = MCMData.GetRuleCount()

    If totalRules > 0

        pageCount = ((totalRules - 1) / 6) + 1

    EndIf

    If _currentBrowserPage >= pageCount - 1

        Return

    EndIf

    _currentBrowserPage += 1

    ForcePageReset()

EndFunction


;==============================================================================
; PREVIOUS BOOLEAN PAGE
;==============================================================================

Function PreviousBooleanPage()

    If _currentBooleanPage <= 0

        Return

    EndIf

    _currentBooleanPage -= 1

    ForcePageReset()

EndFunction


;==============================================================================
; NEXT BOOLEAN PAGE
;==============================================================================

Function NextBooleanPage()

    Int totalRules = 0
    Int pageCount = 0

    totalRules = MCMData.GetBooleanInstructionCount()

    If totalRules > 0

        pageCount = ((totalRules - 1) / 6) + 1

    EndIf

    If _currentBooleanPage >= pageCount - 1

        Return

    EndIf

    _currentBooleanPage += 1

    ForcePageReset()

EndFunction


;==============================================================================
; PREVIOUS NUMERIC PAGE
;==============================================================================

Function PreviousNumericPage()

    If _currentNumericPage <= 0

        Return

    EndIf

    _currentNumericPage -= 1

    ForcePageReset()

EndFunction


;==============================================================================
; NEXT NUMERIC PAGE
;==============================================================================

Function NextNumericPage()

    Int totalRules = 0
    Int pageCount = 0

    totalRules = MCMData.GetNumericInstructionCount()

    If totalRules > 0

        pageCount = ((totalRules - 1) / 6) + 1

    EndIf

    If _currentNumericPage >= pageCount - 1

        Return

    EndIf

    _currentNumericPage += 1

    ForcePageReset()

EndFunction


;==============================================================================
; 146.2A - package-only UI and draft creation.
;==============================================================================
Int Function GetVersion()
    Return 4
EndFunction

Event OnVersionUpdate(Int aiVersion)
    PMSetupPages()
    PMResetSelection()
EndEvent

Event OnConfigOpen()
    PMSetupPages()
    PMResetSelection()
    _pmFilePage = 0
    _pmPreviewPage = 0
    _pmFile = ""
    _pmEditSlot = 0
    _pmShowFiles = False
    _pmManagedPage = 0
EndEvent

Function PMSetupPages()
    If Pages.Length != 3
        Pages = new String[3]
    EndIf
    Pages[0] = "Rule Packages"
    Pages[1] = "API Packages"
    Pages[2] = "Create Package"
EndFunction

Function PMResetSelection()
    _pmBooleanIDs = new Int[64]
    _pmNumericIDs = new Int[64]
    _pmBooleanCount = 0
    _pmNumericCount = 0
    _pmRulePage = 0
EndFunction

Int _pmGlobalSeed = -1
Int _pmGlobalRestore = -1
Int _pmGlobalPublish = -1
Int _rcImport = -1
Int _rcAPIExport = -1
Int _rcExportManaged = -1
Int _rcEnableAll = -1
Int _rcDisableAll = -1
Int[] _rcMemberOptions
Int[] _rcMemberIDs
Bool[] _rcMemberNumeric
Int _rcMemberCount
Int _rcScan = -1

Function PMResetOptions()
    _pmGlobalSeed = -1
    _pmGlobalRestore = -1
    _pmGlobalPublish = -1
    _rcImport = -1
    _rcScan = -1
    _rcAPIExport = -1
    _rcExportManaged = -1
    _rcEnableAll = -1
    _rcDisableAll = -1
    _rcMemberOptions = new Int[8]
    _rcMemberIDs = new Int[8]
    _rcMemberNumeric = new Bool[8]
    _rcMemberCount = 0
    _pmOptions = new Int[8]
    _pmVisibleIDs = new Int[8]
    _pmVisibleTypes = new Int[8]
    _pmVisibleCount = 0
    _pmPrev = -1
    _pmNext = -1
    _pmSave = -1
    _pmClear = -1
    _pmName = -1
    _pmDelete = -1
    _pmPreviewPrev = -1
    _pmPreviewNext = -1
    _pmSwitch = -1
    _pmEdit = -1
    _pmManagedSave = -1
    _pmCancel = -1
    _pmManagedDelete = -1
    If _pmBooleanIDs.Length != 64 || _pmNumericIDs.Length != 64
        PMResetSelection()
    EndIf
EndFunction

Int Function PMFindID(Int[] aiIDs, Int aiCount, Int aiID)
    Int i = 0
    While i < aiCount
        If aiIDs[i] == aiID
            Return i
        EndIf
        i += 1
    EndWhile
    Return -1
EndFunction

Int Function PMToggleID(Int[] aiIDs, Int aiCount, Int aiID)
    Int found = PMFindID(aiIDs, aiCount, aiID)
    If found >= 0
        aiCount -= 1
        aiIDs[found] = aiIDs[aiCount]
        Return aiCount
    EndIf
    If aiCount < aiIDs.Length
        aiIDs[aiCount] = aiID
        Return aiCount + 1
    EndIf
    Return aiCount
EndFunction

Int Function PMClampPage(Int aiPage, Int aiCount)
    Int lastPage = 0
    If aiCount > 0
        lastPage = (aiCount - 1) / 8
    EndIf
    If aiPage < 0
        Return 0
    ElseIf aiPage > lastPage
        Return lastPage
    EndIf
    Return aiPage
EndFunction

String Function PMRuleName(String asMessage, Int aiID, String asNamespace)
    If asMessage != ""
        Return asMessage
    EndIf
    Return "Rule " + aiID + " - " + asNamespace
EndFunction

Function PMBuildCreatePage()
    Int booleanCount = MCMData.GetBooleanInstructionCount()
    Int numericCount = MCMData.GetNumericInstructionCount()
    Int total = booleanCount + numericCount
    Int i = 0
    Int index = 0
    Int ruleID = -1
    String ruleName = ""
    Bool selected = False
    Int owner = 0
    _pmRulePage = PMClampPage(_pmRulePage, total)
    If _pmEditSlot > 0
        AddHeaderOption("EDIT MANAGED PACKAGE")
        _pmCancel = AddTextOption("Cancel Changes", "BACK")
    Else
        AddHeaderOption("CREATE RULE PACKAGE")
        _pmSave = AddTextOption("Export Selected Rules", "EXPORT")
    EndIf
    _pmName = AddInputOption("Package Name", _pmDraftName)
    AddTextOption("Selected Rules", (_pmBooleanCount + _pmNumericCount) as String)
    _pmManagedSave = AddTextOption("Save Managed Package", "SAVE")
    _pmClear = AddTextOption("Deselect All", "CLEAR SELECTION")
    AddHeaderOption("SELECT RULES")
    i = _pmRulePage * 8
    While i < total && _pmVisibleCount < 8
        If i < booleanCount
            ruleID = MCMData.GetBooleanInstructionRuleID(i)
            ruleName = PMRuleName(MCMData.GetBooleanInstructionMessage(i), ruleID, MCMData.GetBooleanInstructionNamespace(i))
            owner = MCMData.GetManagedRulePackage(i, False)
            If owner > 0 && owner != _pmEditSlot
                ruleName = ruleName + " [" + MCMData.GetManagedPackageName(owner) + "]"
            EndIf
            selected = PMFindID(_pmBooleanIDs, _pmBooleanCount, ruleID) >= 0
            _pmVisibleTypes[_pmVisibleCount] = 0
            _pmOptions[_pmVisibleCount] = AddToggleOption("B: [" + ruleID + "] " + ruleName, selected)
        Else
            index = i - booleanCount
            ruleID = MCMData.GetNumericInstructionRuleID(index)
            ruleName = PMRuleName(MCMData.GetNumericInstructionMessage(index), ruleID, MCMData.GetNumericInstructionNamespace(index))
            owner = MCMData.GetManagedRulePackage(index, True)
            If owner > 0 && owner != _pmEditSlot
                ruleName = ruleName + " [" + MCMData.GetManagedPackageName(owner) + "]"
            EndIf
            selected = PMFindID(_pmNumericIDs, _pmNumericCount, ruleID) >= 0
            _pmVisibleTypes[_pmVisibleCount] = 1
            _pmOptions[_pmVisibleCount] = AddToggleOption("N: [" + ruleID + "] " + ruleName, selected)
        EndIf
        _pmVisibleIDs[_pmVisibleCount] = ruleID
        _pmVisibleCount += 1
        i += 1
    EndWhile
    If total == 0
        AddTextOption("Rules", "None created")
    EndIf
    If _pmRulePage > 0
        _pmPrev = AddTextOption("Previous Rules", "<<")
    EndIf
    If i < total
        _pmNext = AddTextOption("Next Rules", ">>")
    EndIf
    AddTextOption("Rule Page", (_pmRulePage + 1) as String)
EndFunction

Function PMBuildFilesPage()
    Int count = 0
    Int i = 0
    String fileName = ""
    _pmFiles = PackageManager.GetPackageFiles()
    If _pmFiles != None
        count = _pmFiles.Length
    EndIf
    _pmFilePage = PMClampPage(_pmFilePage, count)
    AddHeaderOption("SAVED RULE PACKAGES")
    AddTextOption("Files", count as String)
    i = _pmFilePage * 8
    While i < count && _pmVisibleCount < 8
        fileName = PackageManager.PackageBaseName(_pmFiles[i])
        _pmOptions[_pmVisibleCount] = AddTextOption(fileName, "VIEW")
        _pmVisibleIDs[_pmVisibleCount] = i
        _pmVisibleCount += 1
        i += 1
    EndWhile
    If count == 0
        AddTextOption("Packages", "None found")
    EndIf
    If _pmFilePage > 0
        _pmPrev = AddTextOption("Previous Packages", "<<")
    EndIf
    If i < count
        _pmNext = AddTextOption("Next Packages", ">>")
    EndIf
    SetCursorPosition(1)
    AddHeaderOption("PACKAGE CONTENTS")
    If _pmFile == ""
        AddTextOption("Selection", "Select a saved package")
    Else
        PMBuildPreview()
    EndIf
    AddTextOption("Import", "Select a portable package")
EndFunction

Function PMBuildPreview()
    Int root = PackageManager.ReadPackagePreview(_pmFile)
    Int info = 0
    Int rules = 0
    Int item = 0
    Int condition = 0
    Int count = 0
    Int i = 0
    String name = ""
    String ruleName = ""
    String kind = ""
    If _pmFile != PackageManager.PlayerRulesFileName
        _pmDelete = AddTextOption("Delete JSON File", "DELETE")
    EndIf
    If root <= 0
        AddTextOption("Package", "Cannot read file")
        Return
    EndIf
    info = JMap.getObj(root, "information")
    String portableType = JMap.getStr(info, "type")
    If portableType == "ArgusPortableRules" || portableType == "ArgusPortableAPI"
        AddTextOption("Name", JMap.getStr(info, "name"))
        AddTextOption("Format", portableType)
        AddTextOption("Boolean rules", JArray.count(JMap.getObj(root, "booleanRules")) as String)
        AddTextOption("Numeric rules", JArray.count(JMap.getObj(root, "numericRules")) as String)
        AddTextOption("API inputs", JArray.count(JMap.getObj(root, "apiInputs")) as String)
        AddTextOption("API actions", JArray.count(JMap.getObj(root, "apiActions")) as String)
        _rcImport = AddTextOption("Import Package", "IMPORT")
        JValue.release(root)
        Return
    EndIf
    rules = JMap.getObj(root, "rules")
    If !JValue.isMap(info) || !JValue.isArray(rules)
        AddTextOption("Package", "Invalid package structure")
        JValue.release(root)
        Return
    EndIf
    name = JMap.getStr(info, "name")
    If name == ""
        name = _pmFile
    EndIf
    AddTextOption("Name", name)
    If JMap.getStr(info, "type") == "RulePackageDraft"
        AddTextOption("Status", "Local draft")

    Else
        AddTextOption("Status", "Legacy file - not importable")
    EndIf
    If rules > 0
        count = JArray.count(rules)
    EndIf
    AddTextOption("Rules", count as String)
    _pmPreviewPage = PMClampPage(_pmPreviewPage, count)
    i = _pmPreviewPage * 8
    While i < count && i < (_pmPreviewPage * 8 + 8)
        item = JArray.getObj(rules, i)
        If JValue.isMap(item)
            condition = JMap.getObj(item, "condition")
            ruleName = JMap.getStr(item, "message")
        Else
            condition = 0
            ruleName = "Invalid rule record"
        EndIf
        If ruleName == ""
            ruleName = JMap.getStr(item, "packageRuleID")
        EndIf
        If !JValue.isMap(condition)
            kind = "Unknown"
        ElseIf JMap.getInt(condition, "type", -1) == 1
            kind = "Boolean"
        ElseIf JMap.getInt(condition, "type", -1) == 0
            kind = "Numeric"
        Else
            kind = "Unknown"
        EndIf
        AddTextOption(ruleName, kind)
        i += 1
    EndWhile
    If _pmPreviewPage > 0
        _pmPreviewPrev = AddTextOption("Previous Contents", "<<")
    EndIf
    If i < count
        _pmPreviewNext = AddTextOption("Next Contents", ">>")
    EndIf
    JValue.release(root)
EndFunction

; 146.2C: managed packages and existing exported drafts are separate views.
Function PMBuildManagedPage()
    Int count = MCMData.GetManagedPackageCount()
    Int i = 0
    Int slot = 0
    _pmManagedPage = PMClampPage(_pmManagedPage, count)
    AddHeaderOption("MANAGED RULE PACKAGES")
    _pmSwitch = AddTextOption("Saved JSON Files", "VIEW")
    _rcScan = AddTextOption("Conflict Scanner", "SCAN")
    AddTextOption("Packages", count as String)
    AddTextOption("Global rule status", MCMData.GetGlobalSeedSessionStatusText())
    If MCMData.GlobalDefinitionsDirty()
        _pmGlobalPublish = AddTextOption("Publish global changes", "SAVE")
    EndIf
    If MCMData.GlobalRuleSeedExists()
        _pmGlobalRestore = AddTextOption("Synchronize Global Rules", "SYNC")
    Else
        _pmGlobalSeed = AddTextOption("Create Global Rule Seed", "CREATE")
    EndIf
    i = _pmManagedPage * 8
    While i < count && _pmVisibleCount < 8
        slot = MCMData.GetManagedPackageAt(i)
        _pmOptions[_pmVisibleCount] = AddTextOption(MCMData.GetManagedPackageName(slot), "VIEW")
        _pmVisibleIDs[_pmVisibleCount] = slot
        _pmVisibleCount += 1
        i += 1
    EndWhile
    If _pmManagedPage > 0
        _pmPrev = AddTextOption("Previous Packages", "<<")
    EndIf
    If i < count
        _pmNext = AddTextOption("Next Packages", ">>")
    EndIf
    If count == 0
        AddTextOption("Create Package", "Use Create Package page")
    EndIf
    SetCursorPosition(1)
    AddHeaderOption("PACKAGE CONTENTS")
    If MCMData.GetManagedPackageName(_pmManagedSlot) == ""
        AddTextOption("Selection", "Select a managed package")
        Return
    EndIf
    AddTextOption("Name", MCMData.GetManagedPackageName(_pmManagedSlot))
    AddTextOption("Rules", MCMData.GetManagedMemberCount(_pmManagedSlot) as String)
    _pmEdit = AddTextOption("Add / Remove Rules", "EDIT")
    _pmManagedDelete = AddTextOption("Delete Package", "DELETE")
    _rcExportManaged = AddTextOption("Export Package", "EXPORT")
    _rcEnableAll = AddTextOption("Enable All Rules", "ENABLE")
    _rcDisableAll = AddTextOption("Disable All Rules", "DISABLE")
    PMBuildManagedContents()
EndFunction

Function PMBuildManagedContents()
    Int bc = MCMData.GetBooleanInstructionCount()
    Int nc = MCMData.GetNumericInstructionCount()
    Int count = MCMData.GetManagedMemberCount(_pmManagedSlot)
    Int i = 0
    Int n = 0
    Int start = 0
    Int index = 0
    String name = ""
    String value = ""
    _pmPreviewPage = PMClampPage(_pmPreviewPage, count)
    start = _pmPreviewPage * 8
    While i < bc + nc && n < start + 8
        If i < bc
            If MCMData.GetManagedRulePackage(i, False) == _pmManagedSlot
                If n >= start
                    name = PMRuleName(MCMData.GetBooleanInstructionMessage(i), MCMData.GetBooleanInstructionRuleID(i), MCMData.GetBooleanInstructionNamespace(i))
                    value = "Disabled"
                    If MCMData.IsBooleanInstructionEnabled(i)
                        value = "Enabled"
                    EndIf
                    _rcMemberOptions[_rcMemberCount] = AddToggleOption("B: " + name, MCMData.IsBooleanInstructionEnabled(i))
                    _rcMemberIDs[_rcMemberCount] = MCMData.GetBooleanInstructionRuleID(i)
                    _rcMemberNumeric[_rcMemberCount] = False
                    _rcMemberCount += 1
                EndIf
                n += 1
            EndIf
        Else
            index = i - bc
            If MCMData.GetManagedRulePackage(index, True) == _pmManagedSlot
                If n >= start
                    name = PMRuleName(MCMData.GetNumericInstructionMessage(index), MCMData.GetNumericInstructionRuleID(index), MCMData.GetNumericInstructionNamespace(index))
                    value = "Disabled"
                    If MCMData.IsNumericInstructionEnabled(index)
                        value = "Enabled"
                    EndIf
                    _rcMemberOptions[_rcMemberCount] = AddToggleOption("N: " + name, MCMData.IsNumericInstructionEnabled(index))
                    _rcMemberIDs[_rcMemberCount] = MCMData.GetNumericInstructionRuleID(index)
                    _rcMemberNumeric[_rcMemberCount] = True
                    _rcMemberCount += 1
                EndIf
                n += 1
            EndIf
        EndIf
        i += 1
    EndWhile
    If _pmPreviewPage > 0
        _pmPreviewPrev = AddTextOption("Previous Contents", "<<")
    EndIf
    If count > start + 8
        _pmPreviewNext = AddTextOption("Next Contents", ">>")
    EndIf
EndFunction

Function PMLoadManagedSelection()
    Int i = 0
    PMResetSelection()
    _pmEditSlot = _pmManagedSlot
    _pmDraftName = MCMData.GetManagedPackageName(_pmEditSlot)
    While i < MCMData.GetBooleanInstructionCount()
        If MCMData.GetManagedRulePackage(i, False) == _pmEditSlot
            _pmBooleanIDs[_pmBooleanCount] = MCMData.GetBooleanInstructionRuleID(i)
            _pmBooleanCount += 1
        EndIf
        i += 1
    EndWhile
    i = 0
    While i < MCMData.GetNumericInstructionCount()
        If MCMData.GetManagedRulePackage(i, True) == _pmEditSlot
            _pmNumericIDs[_pmNumericCount] = MCMData.GetNumericInstructionRuleID(i)
            _pmNumericCount += 1
        EndIf
        i += 1
    EndWhile
EndFunction

Function PMSelectManagedOption(Int aiOption)
    Int i = 0
    If aiOption == _pmGlobalPublish && _pmGlobalPublish >= 0
        If MCMData.PublishGlobalDefinitions()
            ShowMessage("Global changes published and verified.", False)
        Else
            ShowMessage("Global changes not published. Rules paused. Check Papyrus log.", False)
        EndIf
    ElseIf aiOption == _pmGlobalSeed && _pmGlobalSeed >= 0
        If ShowMessage("Create the initial global rule definition snapshot from this save? Existing rules and enabled states remain unchanged.", True, "Create", "Cancel")
            If MCMData.CreateGlobalRuleSeed()
                MCMData.RetryGlobalSeedSession()
                ShowMessage("Global seed written and verified. Global synchronization will promote it.", False)
            Else
                ShowMessage("Global seed not verified. Check Papyrus log. Existing rules unchanged.", False)
            EndIf
        EndIf
    ElseIf aiOption == _pmGlobalRestore && _pmGlobalRestore >= 0
        If ShowMessage("Synchronize global definitions? New rules stay disabled. Unverified legacy saves are protected.", True, "Load", "Cancel")
            MCMData.RetryGlobalSeedSession()
            Int restoreResult = MCMData.EnsureGlobalSeedSession(PSFAPIExecutionManager.GetRuntimeSessionID())
            If restoreResult == 1
                _pmManagedSlot = 0
                _pmPreviewPage = 0
                ShowMessage("Global definitions loaded. All restored rules are disabled. Save your game to retain them.", False)
            ElseIf restoreResult == 2
                ShowMessage("This save already matches the seed. Enabled states are unchanged.", False)
            ElseIf restoreResult == 4
                ShowMessage("Global definitions synchronized. Known activation retained; new rules disabled.", False)
            Else
                ShowMessage("Seed not loaded. Invalid seed or different/previously used rule storage. No existing rules were replaced.", False)
            EndIf
        EndIf
    ElseIf aiOption == _pmPrev
        _pmManagedPage -= 1
    ElseIf aiOption == _pmNext
        _pmManagedPage += 1
    ElseIf aiOption == _pmPreviewPrev
        _pmPreviewPage -= 1
    ElseIf aiOption == _pmPreviewNext
        _pmPreviewPage += 1
    ElseIf aiOption == _rcScan
        RCShowConflict(0)
    ElseIf aiOption == _rcEnableAll || aiOption == _rcDisableAll
        If ShowMessage("Change all member rule enabled settings in this save? Individual settings will be replaced.", True, "Apply", "Cancel")
            If !MCMData.RCBulkMembers(_pmManagedSlot, aiOption == _rcEnableAll)
                ShowMessage("Change failed.", False)
            EndIf
        EndIf
    ElseIf aiOption == _rcExportManaged
        PMLoadManagedSelection()
        Bool exported = PackageManager.RCExport(_pmDraftName, _pmBooleanIDs, _pmBooleanCount, _pmNumericIDs, _pmNumericCount)
        _pmEditSlot = 0
        PMResetSelection()
        If exported
            ShowMessage("Portable package exported.", False)
        Else
            ShowMessage("Export failed: " + PackageManager.RCGetExportFailure(), False)
        EndIf
    ElseIf aiOption == _pmEdit && MCMData.GetManagedPackageName(_pmManagedSlot) != ""
        PMLoadManagedSelection()
    ElseIf aiOption == _pmManagedDelete && MCMData.GetManagedPackageName(_pmManagedSlot) != ""
        If ShowMessage("Delete this managed package and all its Boolean and Numeric rules? The saved JSON file and API configurations will remain.", True, "Delete", "Cancel")
            If MCMData.DeleteManagedPackage(_pmManagedSlot)
                _pmManagedSlot = 0
                _pmPreviewPage = 0
                If MCMData.PublishGlobalDefinitions()
                    ShowMessage("Package and member rules deleted. Global definitions published.", False)
                Else
                    ShowMessage("Package deleted locally but publication failed. Rules paused. Retry Publish global changes.", False)
                EndIf
            Else
                ShowMessage("Package deletion failed.", False)
            EndIf
        EndIf
    Else
        While i < _rcMemberCount
            If aiOption == _rcMemberOptions[i]
                Int idx = -1
                If _rcMemberNumeric[i]
                    idx = MCMData.FindNumericRuleIndexByID(_rcMemberIDs[i])
                    If idx >= 0
                        If MCMData.SetNumericInstructionEnabledByIndex(idx, !MCMData.IsNumericInstructionEnabled(idx))
                            MCMData.RCActivationChanged()
                        EndIf
                    EndIf
                Else
                    idx = MCMData.FindBooleanRuleIndexByID(_rcMemberIDs[i])
                    If idx >= 0
                        If MCMData.SetBooleanInstructionEnabledByIndex(idx, !MCMData.IsBooleanInstructionEnabled(idx))
                            MCMData.RCActivationChanged()
                        EndIf
                    EndIf
                EndIf
                Return
            EndIf
            i += 1
        EndWhile
        i = 0
        While i < _pmVisibleCount
            If aiOption == _pmOptions[i]
                _pmManagedSlot = _pmVisibleIDs[i]
                _pmPreviewPage = 0
                Return
            EndIf
            i += 1
        EndWhile
    EndIf
EndFunction

Event OnConfigClose()
    If MCMData != None && MCMData.GlobalDefinitionsDirty()
        MCMData.PublishGlobalDefinitions()
    EndIf
EndEvent

Function RCShowConflict(Int importSlot)
    Int[] pair = PackageManager.RCFindConflict(importSlot)
    If pair[0] < 0
        ShowMessage("No matching input/output conflicts found in the scanned rules.", False)
        Return
    EndIf
    String a = PackageManager.RCScanName(pair[0])
    String b = PackageManager.RCScanName(pair[1])
    If importSlot > 0
        ShowMessage("Potential conflict: " + a + " / " + b + ". Both monitor the same input and modify the same output. Imported rules remain disabled. Use member toggles or scan active rules after enabling.", False)
        Return
    EndIf
    If ShowMessage("Potential conflict: " + a + " / " + b + ". Disable first rule?", True, "Disable First", "Other Options")
        PackageManager.RCScanSetEnabled(pair[0], False)
    ElseIf ShowMessage("Disable second rule: " + b + "?", True, "Disable Second", "Keep Both")
        PackageManager.RCScanSetEnabled(pair[1], False)
    EndIf
EndFunction
