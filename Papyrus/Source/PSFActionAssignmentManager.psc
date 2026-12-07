
Scriptname PSFActionAssignmentManager extends Quest

;==============================================================================
; Player State Framework
;
; PSFActionAssignmentManager
;
; Stores:
;
;   Provider + State + Required Value + Action
;
; Multiple actions are allowed for the same state and condition.
;
; All debug output is tagged with the script name:
;
;   [PSF][PSFActionAssignmentManager]
;
;==============================================================================


;==============================================================================
; SCRIPT IDENTIFICATION
;==============================================================================

String SCRIPT_NAME = "PSFActionAssignmentManager"


;==============================================================================
; CONSTANTS
;==============================================================================

Int MAX_ASSIGNMENTS = 128


;==============================================================================
; STORAGE
;==============================================================================

String[] _providerNames
Int[] _stateIDs
Int[] _actionIDs
Bool[] _requiredValues
Bool[] _enabled
Int[] _priority

Int _assignmentCount = 0

Bool _initialized = False

PSFServiceHub _serviceHub


;==============================================================================
; DEBUG
;==============================================================================

Function Trace(String asMessage)

    Debug.Trace("[PSF][" + SCRIPT_NAME + "] " + asMessage)

EndFunction


;==============================================================================
; INITIALIZATION
;==============================================================================

Function Initialize(PSFServiceHub akServiceHub)

    if _initialized

        Trace("Action Assignment Manager already initialized.")

        return

    endif


    _serviceHub = akServiceHub


    _providerNames = new String[128]
    _stateIDs = new Int[128]
    _actionIDs = new Int[128]
    _requiredValues = new Bool[128]
    _enabled = new Bool[128]
    _priority = new Int[128]


    _assignmentCount = 0

    _initialized = True


    Trace("Action Assignment Manager initialized.")

EndFunction


;==============================================================================
; STATUS
;==============================================================================

Bool Function IsInitialized()

    return _initialized

EndFunction


Int Function GetAssignmentCount()

    return _assignmentCount

EndFunction


;==============================================================================
; REGISTER ASSIGNMENT
;==============================================================================

Bool Function RegisterAssignment( \
    String asProviderName, \
    Int aiStateID, \
    Bool abRequiredValue, \
    Int aiActionID)

    if !_initialized

        Trace("ERROR: Assignment Manager not initialized.")

        return False

    endif


    if asProviderName == ""

        Trace("ERROR: Empty provider.")

        return False

    endif


    if aiStateID < 0

        Trace("ERROR: Invalid State ID.")

        return False

    endif


    if aiActionID < 0

        Trace("ERROR: Invalid Action ID.")

        return False

    endif


    ;----------------------------------------------------------------------
    ; Check for exact duplicate.
    ;----------------------------------------------------------------------

    Int i = 0

    while i < _assignmentCount

        if _providerNames[i] == asProviderName

            if _stateIDs[i] == aiStateID

                if _requiredValues[i] == abRequiredValue

                    if _actionIDs[i] == aiActionID

                        Trace("Assignment already exists.")
                        Trace("Provider = " + asProviderName)
                        Trace("State ID = " + aiStateID)
                        Trace("Required Value = " + abRequiredValue)
                        Trace("Action ID = " + aiActionID)

                        return False

                    endif

                endif

            endif

        endif

        i += 1

    endwhile


    ;----------------------------------------------------------------------
    ; Capacity.
    ;----------------------------------------------------------------------

    if _assignmentCount >= MAX_ASSIGNMENTS

        Trace("ERROR: Assignment capacity reached.")

        return False

    endif


    ;----------------------------------------------------------------------
    ; Store.
    ;----------------------------------------------------------------------

    Int index = _assignmentCount


    _providerNames[index] = asProviderName
    _stateIDs[index] = aiStateID
    _actionIDs[index] = aiActionID
    _requiredValues[index] = abRequiredValue
    _enabled[index] = True
    _priority[index] = 0


    _assignmentCount += 1


    Trace("Registered Assignment")
    Trace("Assignment Index = " + index)
    Trace("Provider = " + asProviderName)
    Trace("State ID = " + aiStateID)
    Trace("Required Value = " + abRequiredValue)
    Trace("Action ID = " + aiActionID)
    Trace("Enabled = True")
    Trace("Priority = 0")


    return True

EndFunction


;==============================================================================
; FIND ASSIGNMENT
;==============================================================================

Int Function FindAssignment( \
    String asProviderName, \
    Int aiStateID)

    Int i = 0


    while i < _assignmentCount

        if _providerNames[i] == asProviderName

            if _stateIDs[i] == aiStateID

                return i

            endif

        endif

        i += 1

    endwhile


    return -1

EndFunction


;==============================================================================
; FIND FIRST ASSIGNMENT BY STATE
;==============================================================================

Int Function FindAssignmentByStateID(Int aiStateID)

    Int i = 0


    while i < _assignmentCount

        if _stateIDs[i] == aiStateID

            return i

        endif

        i += 1

    endwhile


    return -1

EndFunction


;==============================================================================
; MATCHING ASSIGNMENT COUNT
;==============================================================================

Int Function GetMatchingAssignmentCount( \
    Int aiStateID, \
    Bool abRequiredValue)

    if !_initialized

        return 0

    endif


    Int count = 0

    Int i = 0


    while i < _assignmentCount

        if _stateIDs[i] == aiStateID

            if _requiredValues[i] == abRequiredValue

                if _enabled[i]

                    count += 1

                endif

            endif

        endif

        i += 1

    endwhile


    return count

EndFunction


;==============================================================================
; GET MATCHING ASSIGNMENT INDEX
;==============================================================================

Int Function GetMatchingAssignmentIndex( \
    Int aiStateID, \
    Bool abRequiredValue, \
    Int aiMatchIndex)

    if !_initialized

        return -1

    endif


    if aiMatchIndex < 0

        return -1

    endif


    Int match = 0

    Int i = 0


    while i < _assignmentCount

        if _stateIDs[i] == aiStateID

            if _requiredValues[i] == abRequiredValue

                if _enabled[i]

                    if match == aiMatchIndex

                        return i

                    endif

                    match += 1

                endif

            endif

        endif

        i += 1

    endwhile


    return -1

EndFunction


;==============================================================================
; PROVIDER ACCESS
;==============================================================================

String Function GetProviderNameByIndex(Int aiIndex)

    if aiIndex < 0 || aiIndex >= _assignmentCount

        return ""

    endif


    return _providerNames[aiIndex]

EndFunction


String Function GetProviderNameByStateID(Int aiStateID)

    Int index = FindAssignmentByStateID(aiStateID)


    if index == -1

        return ""

    endif


    return _providerNames[index]

EndFunction


;==============================================================================
; STATE ACCESS
;==============================================================================

Int Function GetStateIDByIndex(Int aiIndex)

    if aiIndex < 0 || aiIndex >= _assignmentCount

        return -1

    endif


    return _stateIDs[aiIndex]

EndFunction


;==============================================================================
; ACTION ACCESS
;==============================================================================

Int Function GetActionIDByIndex(Int aiIndex)

    if aiIndex < 0 || aiIndex >= _assignmentCount

        return -1

    endif


    return _actionIDs[aiIndex]

EndFunction


Int Function GetAssignedAction(Int aiStateID)

    Int index = FindAssignmentByStateID(aiStateID)


    if index == -1

        return -1

    endif


    return _actionIDs[index]

EndFunction


;==============================================================================
; REQUIRED VALUE
;==============================================================================

Bool Function GetRequiredValueByIndex(Int aiIndex)

    if aiIndex < 0 || aiIndex >= _assignmentCount

        return False

    endif


    return _requiredValues[aiIndex]

EndFunction


Bool Function GetRequiredValue(Int aiStateID)

    Int index = FindAssignmentByStateID(aiStateID)


    if index == -1

        return False

    endif


    return _requiredValues[index]

EndFunction


;==============================================================================
; ENABLED
;==============================================================================

Bool Function IsEnabled(Int aiStateID)

    Int index = FindAssignmentByStateID(aiStateID)


    if index == -1

        return False

    endif


    return _enabled[index]

EndFunction


Bool Function IsEnabledByIndex(Int aiIndex)

    if aiIndex < 0 || aiIndex >= _assignmentCount

        return False

    endif


    return _enabled[aiIndex]

EndFunction


Bool Function SetEnabled( \
    Int aiStateID, \
    Bool abEnabled)

    Int index = FindAssignmentByStateID(aiStateID)


    if index == -1

        return False

    endif


    _enabled[index] = abEnabled


    return True

EndFunction


;==============================================================================
; PRIORITY
;==============================================================================

Int Function GetAssignmentPriority(Int aiStateID)

    Int index = FindAssignmentByStateID(aiStateID)


    if index == -1

        return 0

    endif


    return _priority[index]

EndFunction


Int Function GetAssignmentPriorityByIndex(Int aiIndex)

    if aiIndex < 0 || aiIndex >= _assignmentCount

        return 0

    endif


    return _priority[aiIndex]

EndFunction


Bool Function SetAssignmentPriority( \
    Int aiStateID, \
    Int aiPriority)

    Int index = FindAssignmentByStateID(aiStateID)


    if index == -1

        return False

    endif


    _priority[index] = aiPriority


    return True

EndFunction


Bool Function SetPriority( \
    Int aiStateID, \
    Int aiPriority)

    return SetAssignmentPriority( \
        aiStateID, \
        aiPriority)

EndFunction


;==============================================================================
; COMPATIBILITY ACCESSORS
;==============================================================================

String Function GetAssignmentProvider(Int aiIndex)

    return GetProviderNameByIndex(aiIndex)

EndFunction


Int Function GetAssignmentStateID(Int aiIndex)

    return GetStateIDByIndex(aiIndex)

EndFunction


Int Function GetAssignmentActionID(Int aiIndex)

    return GetActionIDByIndex(aiIndex)

EndFunction


Bool Function GetAssignmentRequiredValue(Int aiIndex)

    return GetRequiredValueByIndex(aiIndex)

EndFunction


Bool Function GetAssignmentEnabled(Int aiIndex)

    return IsEnabledByIndex(aiIndex)

EndFunction


Int Function GetAssignmentPriorityByAssignmentIndex(Int aiIndex)

    return GetAssignmentPriorityByIndex(aiIndex)

EndFunction


;==============================================================================
; LEGACY COMPATIBILITY
;==============================================================================

Bool Function HasAssignment(Int aiStateID)

    return FindAssignmentByStateID(aiStateID) != -1

EndFunction


Bool Function HasProviderAssignment( \
    String asProviderName, \
    Int aiStateID)

    return FindAssignment( \
        asProviderName, \
        aiStateID) != -1

EndFunction


Bool Function SetAssignedAction( \
    Int aiStateID, \
    Int aiActionID)

    Int index = FindAssignmentByStateID(aiStateID)


    if index == -1

        return False

    endif


    if aiActionID < 0

        return False

    endif


    _actionIDs[index] = aiActionID


    Trace("Assigned Action changed.")
    Trace("State ID = " + aiStateID)
    Trace("New Action ID = " + aiActionID)


    return True

EndFunction


Bool Function SetRequiredValue( \
    Int aiStateID, \
    Bool abRequiredValue)

    Int index = FindAssignmentByStateID(aiStateID)


    if index == -1

        return False

    endif


    _requiredValues[index] = abRequiredValue


    Trace("Required Value changed.")
    Trace("State ID = " + aiStateID)
    Trace("New Required Value = " + abRequiredValue)


    return True

EndFunction


;==============================================================================
; DIAGNOSTICS
;==============================================================================

Function DumpAssignments()

    Trace("Action Assignments")
    Trace("Count = " + _assignmentCount)


    Int i = 0


    while i < _assignmentCount

        Trace("Assignment [" + i + "]")
        Trace("Provider = " + _providerNames[i])
        Trace("State ID = " + _stateIDs[i])
        Trace("Required = " + _requiredValues[i])
        Trace("Action ID = " + _actionIDs[i])
        Trace("Enabled = " + _enabled[i])
        Trace("Priority = " + _priority[i])


        i += 1

    endwhile

EndFunction


;==============================================================================
; END
;==============================================================================

