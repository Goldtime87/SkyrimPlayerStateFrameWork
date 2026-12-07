Scriptname PSFPackageBrowser extends SKI_ConfigBase

;==============================================================================
; PSF PACKAGE BROWSER
;
; Responsibilities:
;
;     - Display available PSF rule packages
;     - Allow package selection
;     - Display selected package details
;     - Load selected package
;     - Delete selected package
;     - Navigate package list pages
;
; Package file operations are handled by:
;
;     PSFRulePackageManager
;
; This script does NOT directly read or write JSON files.
;
; IMPORTANT:
;
;     SkyUI SKI_ConfigBase does not provide SetPage().
;
;     Page refresh/navigation in this browser is therefore handled by:
;
;         1. Internal state variables
;         2. ForcePageReset()
;
;==============================================================================


;==============================================================================
; PROPERTIES
;==============================================================================

PSFRulePackageManager Property PackageManager Auto


;==============================================================================
; PACKAGE DATA
;==============================================================================

String[] _packageFiles

Int[] _packageOptions

Int _packageOptionCount = 0


;==============================================================================
; SELECTED PACKAGE
;==============================================================================

Int _selectedPackageIndex = -1

String _selectedPackageFile = ""

String _selectedPackageName = ""


;==============================================================================
; PAGE STATE
;==============================================================================

Int _currentPage = 0

Int _pageCount = 0


;==============================================================================
; OPTION IDS
;==============================================================================

Int _loadOption = -1

Int _deleteOption = -1

Int _backOption = -1

Int _previousPageOption = -1

Int _nextPageOption = -1


;==============================================================================
; INITIALIZATION
;==============================================================================

Event OnConfigInit()

    Debug.Trace( \
        "[PSF][PackageBrowser] OnConfigInit()" \
    )


    ;--------------------------------------------------------------------------
    ; Allocate package option storage.
    ;
    ; Maximum packages displayed per page = 6.
    ;--------------------------------------------------------------------------

    _packageOptions = new Int[6]


    Int i = 0

    While i < 6

        _packageOptions[i] = -1

        i += 1

    EndWhile


    ;--------------------------------------------------------------------------
    ; Reset state.
    ;--------------------------------------------------------------------------

    _packageOptionCount = 0

    _selectedPackageIndex = -1

    _selectedPackageFile = ""

    _selectedPackageName = ""

    _currentPage = 0

    _pageCount = 0

EndEvent


;==============================================================================
; PAGE RESET
;==============================================================================

Event OnPageReset(String asPage)

    Debug.Trace( \
        "[PSF][PackageBrowser] OnPageReset() page = " + \
        asPage \
    )


    ;--------------------------------------------------------------------------
    ; Main MCM page list.
    ;
    ; The empty page is the SkyUI root page.
    ;--------------------------------------------------------------------------

    If asPage == ""

        SetCursorFillMode(TOP_TO_BOTTOM)


        AddHeaderOption( \
            "PSF Package Browser" \
        )


        AddTextOption( \
            "Open Package Browser", \
            "SELECT" \
        )


        Return

    EndIf


    ;--------------------------------------------------------------------------
    ; Package Browser page.
    ;--------------------------------------------------------------------------

    If asPage == "Package Browser"

        BuildBrowserPage()

        Return

    EndIf

EndEvent


;==============================================================================
; BUILD BROWSER PAGE
;==============================================================================

Function BuildBrowserPage()

    Debug.Trace( \
        "[PSF][PackageBrowser] Building Package Browser page." \
    )


    SetCursorFillMode(TOP_TO_BOTTOM)


    ;--------------------------------------------------------------------------
    ; HEADER
    ;--------------------------------------------------------------------------

    AddHeaderOption( \
        "PSF Rule Packages" \
    )


    ;--------------------------------------------------------------------------
    ; VALIDATE PACKAGE MANAGER
    ;--------------------------------------------------------------------------

    If PackageManager == None

        AddTextOption( \
            "Package Manager", \
            "NOT AVAILABLE" \
        )


        Debug.Trace( \
            "[PSF][PackageBrowser] ERROR: PackageManager is None." \
        )


        Return

    EndIf


    ;--------------------------------------------------------------------------
    ; GET PACKAGE FILES
    ;--------------------------------------------------------------------------

    _packageFiles = \
        PackageManager.GetPackageFiles()


    ;--------------------------------------------------------------------------
    ; NO PACKAGE ARRAY
    ;--------------------------------------------------------------------------

    If _packageFiles == None

        AddTextOption( \
            "Packages", \
            "NONE FOUND" \
        )


        Debug.Trace( \
            "[PSF][PackageBrowser] No package files returned." \
        )


        _packageOptionCount = 0

        _pageCount = 0


        BuildSelectedPackageSection()


        Return

    EndIf


    ;--------------------------------------------------------------------------
    ; PACKAGE COUNT
    ;--------------------------------------------------------------------------

    Int packageCount = \
        _packageFiles.Length


    If packageCount <= 0

        AddTextOption( \
            "Packages", \
            "NONE FOUND" \
        )


        Debug.Trace( \
            "[PSF][PackageBrowser] Package directory is empty." \
        )


        _packageOptionCount = 0

        _pageCount = 0


        BuildSelectedPackageSection()


        Return

    EndIf


    ;--------------------------------------------------------------------------
    ; PACKAGE COUNT DISPLAY
    ;--------------------------------------------------------------------------

    AddTextOption( \
        "Package Count", \
        packageCount \
    )


    ;--------------------------------------------------------------------------
    ; PAGE COUNT
    ;
    ; Six packages are displayed per page.
    ;--------------------------------------------------------------------------

    _pageCount = \
        (packageCount + 5) / 6


    ;--------------------------------------------------------------------------
    ; SAFETY CHECK CURRENT PAGE
    ;--------------------------------------------------------------------------

    If _currentPage < 0

        _currentPage = 0

    EndIf


    If _currentPage >= _pageCount

        _currentPage = _pageCount - 1

    EndIf


    ;--------------------------------------------------------------------------
    ; PACKAGE LIST
    ;--------------------------------------------------------------------------

    BuildPackageSelection()


    ;--------------------------------------------------------------------------
    ; SELECTED PACKAGE
    ;--------------------------------------------------------------------------

    BuildSelectedPackageSection()


    ;--------------------------------------------------------------------------
    ; PAGE NAVIGATION
    ;--------------------------------------------------------------------------

    BuildPageNavigation()


    ;--------------------------------------------------------------------------
    ; BACK
    ;--------------------------------------------------------------------------

    _backOption = \
        AddTextOption( \
            "Back", \
            "RETURN" \
        )

EndFunction


;==============================================================================
; BUILD PACKAGE SELECTION
;==============================================================================

Function BuildPackageSelection()

    Debug.Trace( \
        "[PSF][PackageBrowser] BuildPackageSelection()" \
    )


    ;--------------------------------------------------------------------------
    ; Reset package option state.
    ;--------------------------------------------------------------------------

    _packageOptionCount = 0


    Int i = 0

    While i < 6

        _packageOptions[i] = -1

        i += 1

    EndWhile


    If _packageFiles == None

        Return

    EndIf


    Int packageCount = \
        _packageFiles.Length


    If packageCount <= 0

        Return

    EndIf


    ;--------------------------------------------------------------------------
    ; Determine package range for current page.
    ;--------------------------------------------------------------------------

    Int startIndex = \
        _currentPage * 6


    Int endIndex = \
        startIndex + 6


    If endIndex > packageCount

        endIndex = packageCount

    EndIf


    ;--------------------------------------------------------------------------
    ; Package list header.
    ;--------------------------------------------------------------------------

    AddHeaderOption( \
        "Available Packages" \
    )


    ;--------------------------------------------------------------------------
    ; Build package options.
    ;--------------------------------------------------------------------------

    i = startIndex


    While i < endIndex

        String fileName = \
            PackageManager.GetPackageFileName(i)


        ;----------------------------------------------------------------------
        ; Fallback to raw directory entry.
        ;----------------------------------------------------------------------

        If fileName == ""

            fileName = \
                _packageFiles[i]

        EndIf


        ;----------------------------------------------------------------------
        ; Get package display name.
        ;----------------------------------------------------------------------

        String packageName = \
            PackageManager.GetPackageName(i)


        ;----------------------------------------------------------------------
        ; Fallback to filename.
        ;----------------------------------------------------------------------

        If packageName == ""

            packageName = \
                fileName

        EndIf


        ;----------------------------------------------------------------------
        ; Calculate local option index.
        ;----------------------------------------------------------------------

        Int localIndex = \
            i - startIndex


        If localIndex >= 0 && localIndex < 6

            _packageOptions[localIndex] = \
                AddTextOption( \
                    packageName, \
                    "SELECT" \
                )


            _packageOptionCount += 1


            Debug.Trace( \
                "[PSF][PackageBrowser] Package option created." \
            )


            Debug.Trace( \
                "[PSF][PackageBrowser] Local index = " + \
                localIndex \
            )


            Debug.Trace( \
                "[PSF][PackageBrowser] Actual index = " + \
                i \
            )


            Debug.Trace( \
                "[PSF][PackageBrowser] Package name = " + \
                packageName \
            )


            Debug.Trace( \
                "[PSF][PackageBrowser] Package file = " + \
                fileName \
            )

        EndIf


        i += 1

    EndWhile

EndFunction


;==============================================================================
; BUILD SELECTED PACKAGE SECTION
;==============================================================================

Function BuildSelectedPackageSection()

    ;--------------------------------------------------------------------------
    ; No package selected.
    ;--------------------------------------------------------------------------

    If _selectedPackageIndex < 0

        Return

    EndIf


    ;--------------------------------------------------------------------------
    ; Selected package header.
    ;--------------------------------------------------------------------------

    AddHeaderOption( \
        "Selected Package" \
    )


    ;--------------------------------------------------------------------------
    ; Package name.
    ;--------------------------------------------------------------------------

    AddTextOption( \
        "Name", \
        _selectedPackageName \
    )


    ;--------------------------------------------------------------------------
    ; Package filename.
    ;--------------------------------------------------------------------------

    AddTextOption( \
        "File", \
        _selectedPackageFile \
    )


    ;--------------------------------------------------------------------------
    ; Package index.
    ;--------------------------------------------------------------------------

    AddTextOption( \
        "Package Index", \
        _selectedPackageIndex \
    )


    ;--------------------------------------------------------------------------
    ; Load option.
    ;--------------------------------------------------------------------------

    _loadOption = \
        AddTextOption( \
            "Load Package", \
            "LOAD" \
        )


    ;--------------------------------------------------------------------------
    ; Delete option.
    ;--------------------------------------------------------------------------

    _deleteOption = \
        AddTextOption( \
            "Delete Package", \
            "DELETE" \
        )


    Debug.Trace( \
        "[PSF][PackageBrowser] Selected package section built." \
    )


    Debug.Trace( \
        "[PSF][PackageBrowser] Selected package index = " + \
        _selectedPackageIndex \
    )


    Debug.Trace( \
        "[PSF][PackageBrowser] Selected package name = " + \
        _selectedPackageName \
    )


    Debug.Trace( \
        "[PSF][PackageBrowser] Selected package file = " + \
        _selectedPackageFile \
    )

EndFunction


;==============================================================================
; BUILD PAGE NAVIGATION
;==============================================================================

Function BuildPageNavigation()

    ;--------------------------------------------------------------------------
    ; Reset navigation option IDs.
    ;--------------------------------------------------------------------------

    _previousPageOption = -1

    _nextPageOption = -1


    ;--------------------------------------------------------------------------
    ; Only display navigation when there is more than one page.
    ;--------------------------------------------------------------------------

    If _pageCount <= 1

        Return

    EndIf


    AddHeaderOption( \
        "Page Navigation" \
    )


    ;--------------------------------------------------------------------------
    ; Previous page.
    ;--------------------------------------------------------------------------

    If _currentPage > 0

        _previousPageOption = \
            AddTextOption( \
                "Previous Page", \
                "<<" \
            )

    EndIf


    ;--------------------------------------------------------------------------
    ; Next page.
    ;--------------------------------------------------------------------------

    If _currentPage < (_pageCount - 1)

        _nextPageOption = \
            AddTextOption( \
                "Next Page", \
                ">>" \
            )

    EndIf


    ;--------------------------------------------------------------------------
    ; Current page information.
    ;--------------------------------------------------------------------------

    AddTextOption( \
        "Current Page", \
        _currentPage + 1 \
    )


    AddTextOption( \
        "Total Pages", \
        _pageCount \
    )

EndFunction


;==============================================================================
; SELECT PACKAGE
;==============================================================================

Function SelectPackage(Int aiIndex)

    Debug.Trace( \
        "[PSF][PackageBrowser] SelectPackage() index = " + \
        aiIndex \
    )


    ;--------------------------------------------------------------------------
    ; Validate package manager.
    ;--------------------------------------------------------------------------

    If PackageManager == None

        Debug.Trace( \
            "[PSF][PackageBrowser] ERROR: PackageManager is None." \
        )

        Return

    EndIf


    ;--------------------------------------------------------------------------
    ; Validate package array.
    ;--------------------------------------------------------------------------

    If _packageFiles == None

        Debug.Trace( \
            "[PSF][PackageBrowser] ERROR: Package file list is None." \
        )

        Return

    EndIf


    ;--------------------------------------------------------------------------
    ; Validate index.
    ;--------------------------------------------------------------------------

    If aiIndex < 0 || aiIndex >= _packageFiles.Length

        Debug.Trace( \
            "[PSF][PackageBrowser] ERROR: Invalid package index." \
        )

        Return

    EndIf


    ;--------------------------------------------------------------------------
    ; Store permanent selection index.
    ;--------------------------------------------------------------------------

    _selectedPackageIndex = \
        aiIndex


    ;--------------------------------------------------------------------------
    ; Get filename from Package Manager.
    ;----------------------------------------------------------------------

    _selectedPackageFile = \
        PackageManager.GetPackageFileName(aiIndex)


    ;--------------------------------------------------------------------------
    ; Fallback to directory result.
    ;--------------------------------------------------------------------------

    If _selectedPackageFile == ""

        _selectedPackageFile = \
            _packageFiles[aiIndex]

    EndIf


    ;--------------------------------------------------------------------------
    ; Get display name.
    ;--------------------------------------------------------------------------

    _selectedPackageName = \
        PackageManager.GetPackageName(aiIndex)


    ;--------------------------------------------------------------------------
    ; Fallback to filename.
    ;--------------------------------------------------------------------------

    If _selectedPackageName == ""

        _selectedPackageName = \
            _selectedPackageFile

    EndIf


    ;--------------------------------------------------------------------------
    ; Logging.
    ;--------------------------------------------------------------------------

    Debug.Trace( \
        "[PSF][PackageBrowser] Selected package index = " + \
        _selectedPackageIndex \
    )


    Debug.Trace( \
        "[PSF][PackageBrowser] Selected package file = " + \
        _selectedPackageFile \
    )


    Debug.Trace( \
        "[PSF][PackageBrowser] Selected package name = " + \
        _selectedPackageName \
    )


    ;--------------------------------------------------------------------------
    ; Refresh current MCM page.
    ;
    ; ForcePageReset() does NOT switch pages.
    ; It rebuilds the currently displayed page.
    ;
    ; The selected package section will therefore appear below the package
    ; list on the refreshed Package Browser page.
    ;--------------------------------------------------------------------------

    ForcePageReset()

EndFunction


;==============================================================================
; LOAD SELECTED PACKAGE
;==============================================================================

Function LoadSelectedPackage()

    Debug.Trace( \
        "[PSF][PackageBrowser] LoadSelectedPackage()" \
    )


    ;--------------------------------------------------------------------------
    ; Validate package manager.
    ;--------------------------------------------------------------------------

    If PackageManager == None

        Debug.Trace( \
            "[PSF][PackageBrowser] ERROR: PackageManager is None." \
        )

        Return

    EndIf


    ;--------------------------------------------------------------------------
    ; Validate selection.
    ;--------------------------------------------------------------------------

    If _selectedPackageIndex < 0

        Debug.Trace( \
            "[PSF][PackageBrowser] ERROR: No package selected." \
        )

        Return

    EndIf


    ;--------------------------------------------------------------------------
    ; Logging.
    ;--------------------------------------------------------------------------

    Debug.Trace( \
        "[PSF][PackageBrowser] Loading selected package: " + \
        _selectedPackageName \
    )


    Debug.Trace( \
        "[PSF][PackageBrowser] Package file: " + \
        _selectedPackageFile \
    )


    ;--------------------------------------------------------------------------
    ; Load through Package Manager.
    ;
    ; The Package Manager already knows how to:
    ;
    ;     - resolve the package filename
    ;     - read the JSON
    ;     - validate the package
    ;     - clear current rules
    ;     - import package rules
    ;     - restore permanent Rule IDs
    ;--------------------------------------------------------------------------

    Bool success = \
        PackageManager.LoadPackageByIndex( \
            _selectedPackageIndex \
        )


    If success

        Debug.Trace( \
            "[PSF][PackageBrowser] Package loaded successfully." \
        )

    Else

        Debug.Trace( \
            "[PSF][PackageBrowser] ERROR: Package failed to load." \
        )

    EndIf


    ;--------------------------------------------------------------------------
    ; Refresh browser.
    ;--------------------------------------------------------------------------

    ForcePageReset()

EndFunction


;==============================================================================
; DELETE SELECTED PACKAGE
;==============================================================================

Function DeleteSelectedPackage()

    Debug.Trace( \
        "[PSF][PackageBrowser] DeleteSelectedPackage()" \
    )


    ;--------------------------------------------------------------------------
    ; Validate package manager.
    ;--------------------------------------------------------------------------

    If PackageManager == None

        Debug.Trace( \
            "[PSF][PackageBrowser] ERROR: PackageManager is None." \
        )

        Return

    EndIf


    ;--------------------------------------------------------------------------
    ; Validate selection.
    ;--------------------------------------------------------------------------

    If _selectedPackageIndex < 0

        Debug.Trace( \
            "[PSF][PackageBrowser] ERROR: No package selected." \
        )

        Return

    EndIf


    ;--------------------------------------------------------------------------
    ; Validate filename.
    ;--------------------------------------------------------------------------

    If _selectedPackageFile == ""

        Debug.Trace( \
            "[PSF][PackageBrowser] ERROR: Selected package file is empty." \
        )

        Return

    EndIf


    ;--------------------------------------------------------------------------
    ; Logging.
    ;--------------------------------------------------------------------------

    Debug.Trace( \
        "[PSF][PackageBrowser] Deleting package: " + \
        _selectedPackageFile \
    )


    ;--------------------------------------------------------------------------
    ; Delete through Package Manager.
    ;--------------------------------------------------------------------------

    Bool success = \
        PackageManager.DeletePackage( \
            _selectedPackageFile \
        )


    If success

        Debug.Trace( \
            "[PSF][PackageBrowser] Package deleted successfully." \
        )


        ;----------------------------------------------------------------------
        ; Clear selected package.
        ;----------------------------------------------------------------------

        _selectedPackageIndex = -1

        _selectedPackageFile = ""

        _selectedPackageName = ""


        ;----------------------------------------------------------------------
        ; Reset to first package page.
        ;----------------------------------------------------------------------

        _currentPage = 0


        ;----------------------------------------------------------------------
        ; Refresh current MCM page.
        ;----------------------------------------------------------------------

        ForcePageReset()

    Else

        Debug.Trace( \
            "[PSF][PackageBrowser] ERROR: Package deletion failed." \
        )

    EndIf

EndFunction


;==============================================================================
; PREVIOUS PAGE
;==============================================================================

Function PreviousPage()

    If _currentPage <= 0

        Debug.Trace( \
            "[PSF][PackageBrowser] Already on first page." \
        )

        Return

    EndIf


    ;--------------------------------------------------------------------------
    ; Move back one page.
    ;--------------------------------------------------------------------------

    _currentPage -= 1


    Debug.Trace( \
        "[PSF][PackageBrowser] Moving to previous page: " + \
        _currentPage \
    )


    ;--------------------------------------------------------------------------
    ; Refresh current page.
    ;--------------------------------------------------------------------------

    ForcePageReset()

EndFunction


;==============================================================================
; NEXT PAGE
;==============================================================================

Function NextPage()

    If _currentPage >= (_pageCount - 1)

        Debug.Trace( \
            "[PSF][PackageBrowser] Already on last page." \
        )

        Return

    EndIf


    ;--------------------------------------------------------------------------
    ; Move forward one page.
    ;--------------------------------------------------------------------------

    _currentPage += 1


    Debug.Trace( \
        "[PSF][PackageBrowser] Moving to next page: " + \
        _currentPage \
    )


    ;--------------------------------------------------------------------------
    ; Refresh current page.
    ;--------------------------------------------------------------------------

    ForcePageReset()

EndFunction


;==============================================================================
; BACK
;==============================================================================

Function BackToBrowser()

    Debug.Trace( \
        "[PSF][PackageBrowser] Back option selected." \
    )


    ;--------------------------------------------------------------------------
    ; There is no programmatic SetPage() call here.
    ;
    ; The browser is already the current page.
    ;
    ; Clear the selected package and refresh.
    ;--------------------------------------------------------------------------

    _selectedPackageIndex = -1

    _selectedPackageFile = ""

    _selectedPackageName = ""


    ForcePageReset()

EndFunction


;==============================================================================
; OPTION SELECT
;==============================================================================

Event OnOptionSelect(Int aiOption)

    Debug.Trace( \
        "[PSF][PackageBrowser] OnOptionSelect() option = " + \
        aiOption \
    )


    ;--------------------------------------------------------------------------
    ; PACKAGE OPTIONS
    ;--------------------------------------------------------------------------

    Int i = 0


    While i < _packageOptionCount

        If _packageOptions[i] == aiOption

            ;------------------------------------------------------------------
            ; Convert local page position to actual package index.
            ;------------------------------------------------------------------

            Int actualIndex = \
                (_currentPage * 6) + i


            Debug.Trace( \
                "[PSF][PackageBrowser] Package option selected." \
            )


            Debug.Trace( \
                "[PSF][PackageBrowser] Local option index = " + \
                i \
            )


            Debug.Trace( \
                "[PSF][PackageBrowser] Actual package index = " + \
                actualIndex \
            )


            SelectPackage(actualIndex)

            Return

        EndIf


        i += 1

    EndWhile


    ;--------------------------------------------------------------------------
    ; LOAD
    ;--------------------------------------------------------------------------

    If aiOption == _loadOption

        LoadSelectedPackage()

        Return

    EndIf


    ;--------------------------------------------------------------------------
    ; DELETE
    ;--------------------------------------------------------------------------

    If aiOption == _deleteOption

        DeleteSelectedPackage()

        Return

    EndIf


    ;--------------------------------------------------------------------------
    ; PREVIOUS PAGE
    ;--------------------------------------------------------------------------

    If aiOption == _previousPageOption

        PreviousPage()

        Return

    EndIf


    ;--------------------------------------------------------------------------
    ; NEXT PAGE
    ;--------------------------------------------------------------------------

    If aiOption == _nextPageOption

        NextPage()

        Return

    EndIf


    ;--------------------------------------------------------------------------
    ; BACK
    ;--------------------------------------------------------------------------

    If aiOption == _backOption

        BackToBrowser()

        Return

    EndIf

EndEvent


;==============================================================================
; OPTION HIGHLIGHT
;==============================================================================

Event OnOptionHighlight(Int aiOption)

    ;--------------------------------------------------------------------------
    ; PACKAGE OPTIONS
    ;--------------------------------------------------------------------------

    Int i = 0


    While i < _packageOptionCount

        If _packageOptions[i] == aiOption

            Int actualIndex = \
                (_currentPage * 6) + i


            If _packageFiles != None && \
               actualIndex >= 0 && \
               actualIndex < _packageFiles.Length


                String fileName = \
                    PackageManager.GetPackageFileName( \
                        actualIndex \
                    )


                String packageName = \
                    PackageManager.GetPackageName( \
                        actualIndex \
                    )


                ;--------------------------------------------------------------
                ; Filename fallback.
                ;--------------------------------------------------------------

                If fileName == ""

                    fileName = \
                        _packageFiles[actualIndex]

                EndIf


                ;--------------------------------------------------------------
                ; Package name fallback.
                ;--------------------------------------------------------------

                If packageName == ""

                    packageName = \
                        fileName

                EndIf


                ;--------------------------------------------------------------
                ; Information panel.
                ;--------------------------------------------------------------

                SetInfoText( \
                    "Package: " + \
                    packageName + \
                    "\nFile: " + \
                    fileName \
                )

            EndIf


            Return

        EndIf


        i += 1

    EndWhile


    ;--------------------------------------------------------------------------
    ; LOAD
    ;--------------------------------------------------------------------------

    If aiOption == _loadOption

        SetInfoText( \
            "Load the selected PSF rule package into the current player rules." \
        )

        Return

    EndIf


    ;--------------------------------------------------------------------------
    ; DELETE
    ;--------------------------------------------------------------------------

    If aiOption == _deleteOption

        SetInfoText( \
            "Delete the selected PSF rule package from the package directory." \
        )

        Return

    EndIf


    ;--------------------------------------------------------------------------
    ; PREVIOUS PAGE
    ;--------------------------------------------------------------------------

    If aiOption == _previousPageOption

        SetInfoText( \
            "Display the previous page of PSF rule packages." \
        )

        Return

    EndIf


    ;--------------------------------------------------------------------------
    ; NEXT PAGE
    ;--------------------------------------------------------------------------

    If aiOption == _nextPageOption

        SetInfoText( \
            "Display the next page of PSF rule packages." \
        )

        Return

    EndIf


    ;--------------------------------------------------------------------------
    ; BACK
    ;--------------------------------------------------------------------------

    If aiOption == _backOption

        SetInfoText( \
            "Clear the selected package and refresh the package browser." \
        )

        Return

    EndIf

EndEvent


;==============================================================================
; OPEN PACKAGE BROWSER
;==============================================================================

Function OpenPackageBrowser()

    Debug.Trace( \
        "[PSF][PackageBrowser] OpenPackageBrowser()" \
    )


    ;--------------------------------------------------------------------------
    ; Reset package browser state.
    ;--------------------------------------------------------------------------

    _currentPage = 0

    _selectedPackageIndex = -1

    _selectedPackageFile = ""

    _selectedPackageName = ""


    ;--------------------------------------------------------------------------
    ; Refresh the current MCM page.
    ;
    ; IMPORTANT:
    ;
    ; There is deliberately NO SetPage() here.
    ;--------------------------------------------------------------------------

    ForcePageReset()

EndFunction