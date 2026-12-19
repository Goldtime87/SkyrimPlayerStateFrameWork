Scriptname PSFActionManager extends Quest

;==============================================================================RegisterProviderActions
; Player State Framework (PSF)
;
; PSF Action Manager
;
; Responsibilities:
;   - Register native/core actions
;   - Discover provider actions
;   - Assign PSF Action IDs
;   - Store registered actions
;   - Look up actions
;   - Execute actions
;   - Provide execution context
;   - Provide MCM enumeration
;
; IMPORTANT:
;
;   PSF Action IDs are assigned by this manager.
;
;   Provider Action Types are LOCAL to their provider.
;
;   Example:
;
;       PSF Action ID 1002
;           -> Provider = PSFActionProvider
;           -> Provider Type = 3
;           -> Apply Spell
;
;   The provider does NOT assign PSF Action IDs.
;
;==============================================================================


;==============================================================================
; REFERENCES
;==============================================================================

PSFServiceHub Property ServiceHub Auto


;==============================================================================
; NATIVE / CORE ACTIONS
;==============================================================================

PSFNotificationAction Property NotificationAction Auto
PSFDebugTraceAction Property DebugTraceAction Auto
PSFActionProvider Property ActionProvider Auto


;==============================================================================
; FIXED ACTION STORAGE
;==============================================================================

Form Property ActionSlot0 Auto
Form Property ActionSlot1 Auto
Form Property ActionSlot2 Auto
Form Property ActionSlot3 Auto
Form Property ActionSlot4 Auto
Form Property ActionSlot5 Auto
Form Property ActionSlot6 Auto
Form Property ActionSlot7 Auto
Form Property ActionSlot8 Auto
Form Property ActionSlot9 Auto
Form Property ActionSlot10 Auto
Form Property ActionSlot11 Auto
Form Property ActionSlot12 Auto
Form Property ActionSlot13 Auto
Form Property ActionSlot14 Auto
Form Property ActionSlot15 Auto


;==============================================================================
; ACTION IDS
;==============================================================================

Int _actionID0 = -1
Int _actionID1 = -1
Int _actionID2 = -1
Int _actionID3 = -1
Int _actionID4 = -1
Int _actionID5 = -1
Int _actionID6 = -1
Int _actionID7 = -1
Int _actionID8 = -1
Int _actionID9 = -1
Int _actionID10 = -1
Int _actionID11 = -1
Int _actionID12 = -1
Int _actionID13 = -1
Int _actionID14 = -1
Int _actionID15 = -1


;==============================================================================
; PROVIDER ACTION TYPES
;==============================================================================

Int _providerActionType0 = -1
Int _providerActionType1 = -1
Int _providerActionType2 = -1
Int _providerActionType3 = -1
Int _providerActionType4 = -1
Int _providerActionType5 = -1
Int _providerActionType6 = -1
Int _providerActionType7 = -1
Int _providerActionType8 = -1
Int _providerActionType9 = -1
Int _providerActionType10 = -1
Int _providerActionType11 = -1
Int _providerActionType12 = -1
Int _providerActionType13 = -1
Int _providerActionType14 = -1
Int _providerActionType15 = -1


;==============================================================================
; PROVIDER ACTION NAMES
;==============================================================================

String _providerActionName0 = ""
String _providerActionName1 = ""
String _providerActionName2 = ""
String _providerActionName3 = ""
String _providerActionName4 = ""
String _providerActionName5 = ""
String _providerActionName6 = ""
String _providerActionName7 = ""
String _providerActionName8 = ""
String _providerActionName9 = ""
String _providerActionName10 = ""
String _providerActionName11 = ""
String _providerActionName12 = ""
String _providerActionName13 = ""
String _providerActionName14 = ""
String _providerActionName15 = ""


;==============================================================================
; STATE
;==============================================================================

Int _actionCount = 0
Int _nextActionID = 1000

Bool _initialized = False
Bool _ready = False


;==============================================================================
; EXECUTION CONTEXT
;==============================================================================

Int _executionRuleID = -1
Int _executionActionID = -1
String _executionNamespace = ""
String _executionMessage = ""


;==============================================================================
; LIFECYCLE
;==============================================================================

Event OnInit()

    Debug.Trace("[PSF][PSFActionManager] OnInit()")

    Initialize()

EndEvent


;==============================================================================
; INITIALIZATION
;==============================================================================

Function Initialize()

    Debug.Trace("[PSF][PSFActionManager] Initialize()")

    if _initialized

        Debug.Trace("[PSF][PSFActionManager] Already initialized.")

        return

    endif


    ;--------------------------------------------------------------------------
    ; RESET MANAGER STATE
    ;--------------------------------------------------------------------------

    _actionCount = 0
    _nextActionID = 1000
    _ready = False

    _executionRuleID = -1
    _executionActionID = -1
    _executionNamespace = ""
    _executionMessage = ""


    ;--------------------------------------------------------------------------
    ; RESET ACTION IDS
    ;--------------------------------------------------------------------------

    _actionID0 = -1
    _actionID1 = -1
    _actionID2 = -1
    _actionID3 = -1
    _actionID4 = -1
    _actionID5 = -1
    _actionID6 = -1
    _actionID7 = -1
    _actionID8 = -1
    _actionID9 = -1
    _actionID10 = -1
    _actionID11 = -1
    _actionID12 = -1
    _actionID13 = -1
    _actionID14 = -1
    _actionID15 = -1


    ;--------------------------------------------------------------------------
    ; RESET PROVIDER TYPES
    ;--------------------------------------------------------------------------

    _providerActionType0 = -1
    _providerActionType1 = -1
    _providerActionType2 = -1
    _providerActionType3 = -1
    _providerActionType4 = -1
    _providerActionType5 = -1
    _providerActionType6 = -1
    _providerActionType7 = -1
    _providerActionType8 = -1
    _providerActionType9 = -1
    _providerActionType10 = -1
    _providerActionType11 = -1
    _providerActionType12 = -1
    _providerActionType13 = -1
    _providerActionType14 = -1
    _providerActionType15 = -1


    ;--------------------------------------------------------------------------
    ; RESET PROVIDER NAMES
    ;--------------------------------------------------------------------------

    _providerActionName0 = ""
    _providerActionName1 = ""
    _providerActionName2 = ""
    _providerActionName3 = ""
    _providerActionName4 = ""
    _providerActionName5 = ""
    _providerActionName6 = ""
    _providerActionName7 = ""
    _providerActionName8 = ""
    _providerActionName9 = ""
    _providerActionName10 = ""
    _providerActionName11 = ""
    _providerActionName12 = ""
    _providerActionName13 = ""
    _providerActionName14 = ""
    _providerActionName15 = ""


    ;--------------------------------------------------------------------------
    ; RESET FORM SLOTS
    ;--------------------------------------------------------------------------

    ActionSlot0 = None
    ActionSlot1 = None
    ActionSlot2 = None
    ActionSlot3 = None
    ActionSlot4 = None
    ActionSlot5 = None
    ActionSlot6 = None
    ActionSlot7 = None
    ActionSlot8 = None
    ActionSlot9 = None
    ActionSlot10 = None
    ActionSlot11 = None
    ActionSlot12 = None
    ActionSlot13 = None
    ActionSlot14 = None
    ActionSlot15 = None


    _initialized = True


    ;--------------------------------------------------------------------------
    ; SERVICE HUB
    ;--------------------------------------------------------------------------

    if ServiceHub == None

        Debug.Trace("[PSF][PSFActionManager] WARNING: ServiceHub property is NONE.")

    else

        Debug.Trace("[PSF][PSFActionManager] ServiceHub found.")

    endif


    ;--------------------------------------------------------------------------
    ; NATIVE ACTION REGISTRATION
    ;--------------------------------------------------------------------------

    Debug.Trace("[PSF][PSFActionManager] NotificationAction = " + NotificationAction)

    if NotificationAction != None

        RegisterAction(NotificationAction)

    else

        Debug.Trace("[PSF][PSFActionManager] NotificationAction property is NONE.")

    endif


    Debug.Trace("[PSF][PSFActionManager] DebugTraceAction = " + DebugTraceAction)

    if DebugTraceAction != None

        RegisterAction(DebugTraceAction)

    else

        Debug.Trace("[PSF][PSFActionManager] DebugTraceAction property is NONE.")

    endif


    ;--------------------------------------------------------------------------
    ; PROVIDER ACTION REGISTRATION
    ;--------------------------------------------------------------------------

    if ActionProvider != None

        ActionProvider.Initialize(ServiceHub)

    endif

    RegisterProviderActions()


    ;--------------------------------------------------------------------------
    ; DIAGNOSTICS
    ;--------------------------------------------------------------------------

    DumpActions()


    _ready = True


    Debug.Trace("[PSF][PSFActionManager] Action Manager ready.")

EndFunction


;==============================================================================
; REGISTER PROVIDER ACTIONS
;==============================================================================

Function RegisterProviderActions()

    Debug.Trace("[PSF][PSFActionManager] RegisterProviderActions()")


    if ActionProvider == None

        Debug.Trace("[PSF][PSFActionManager] ActionProvider is NONE.")

        return

    endif


    Int providerCount = ActionProvider.GetActionCount()

    Debug.Trace("[PSF][PSFActionManager] Provider Action Count = " + providerCount)


    Int i = 0


    while i < providerCount

        String actionName = ActionProvider.GetActionName(i)
        Int providerType = ActionProvider.GetActionType(i)


        Debug.Trace("[PSF][PSFActionManager] Provider Action = " + actionName)
        Debug.Trace("[PSF][PSFActionManager] Provider Type = " + providerType)


        if actionName != "" && providerType >= 0

            if providerType == ActionProvider.ACTION_NOTIFICATION

                Debug.Trace("[PSF][PSFActionManager] Skipping duplicate Notification provider action.")

            elseif providerType == ActionProvider.ACTION_DEBUG_TRACE

                Debug.Trace("[PSF][PSFActionManager] Skipping duplicate Debug Trace provider action.")

            else

                RegisterProviderAction(actionName, providerType)

            endif

        endif


        i += 1

    endwhile

EndFunction


;==============================================================================
; ACTION DISPLAY NAME
;==============================================================================

String Function GetActionDisplayNameByIndex(Int aiIndex)

    if aiIndex < 0 || aiIndex >= _actionCount

        return ""

    endif

    PSFActionBase nativeAction = GetActionByIndex(aiIndex)

    if nativeAction != None

        return nativeAction.GetDisplayName()

    endif

    return GetProviderActionNameByIndex(aiIndex)

EndFunction


;==============================================================================
; REGISTER PROVIDER ACTION
;==============================================================================

Bool Function RegisterProviderAction(String asName, Int aiProviderType)

    Debug.Trace("[PSF][PSFActionManager] RegisterProviderAction()")


    if ActionProvider == None

        Debug.Trace("[PSF][PSFActionManager] Cannot register provider action. Provider is NONE.")

        return False

    endif


    if asName == ""

        Debug.Trace("[PSF][PSFActionManager] Cannot register provider action with empty name.")

        return False

    endif


    if aiProviderType < 0

        Debug.Trace("[PSF][PSFActionManager] Cannot register invalid provider action type.")

        return False

    endif


    if _actionCount >= 16

        Debug.Trace("[PSF][PSFActionManager] No free action slot.")

        return False

    endif


    Int existingIndex = FindProviderActionIndex(aiProviderType)

    if existingIndex != -1

        Debug.Trace("[PSF][PSFActionManager] Provider action already registered.")
        Debug.Trace("[PSF][PSFActionManager] Existing Slot = " + existingIndex)

        return False

    endif


    Int newID = GenerateActionID()

    if newID < 0
        Debug.Trace("[PSF][PSFActionManager] Provider registration failed. Legacy ID range exhausted.")
        return False
    endif

    Int slot = _actionCount


    SetActionFormByIndex(slot, ActionProvider)

    SetActionIDByIndex(slot, newID)

    SetProviderActionTypeByIndex(slot, aiProviderType)

    SetProviderActionNameByIndex(slot, asName)


    _actionCount += 1


    Debug.Trace("[PSF][PSFActionManager] Provider action registered.")
    Debug.Trace("[PSF][PSFActionManager] Slot = " + slot)
    Debug.Trace("[PSF][PSFActionManager] ID = " + newID)
    Debug.Trace("[PSF][PSFActionManager] Name = " + asName)
    Debug.Trace("[PSF][PSFActionManager] Provider Type = " + aiProviderType)
    Debug.Trace("[PSF][PSFActionManager] Action Count = " + _actionCount)


    return True

EndFunction


;==============================================================================
; REGISTER NATIVE ACTION
;==============================================================================

Bool Function RegisterAction(PSFActionBase akAction)

    Debug.Trace("[PSF][PSFActionManager] RegisterAction()")


    if akAction == None

        Debug.Trace("[PSF][PSFActionManager] Cannot register NONE action.")

        return False

    endif


    String internalName = akAction.GetInternalName()


    if internalName == ""

        Debug.Trace("[PSF][PSFActionManager] Cannot register action with empty internal name.")

        return False

    endif


    if ContainsAction(internalName)

        Debug.Trace("[PSF][PSFActionManager] Duplicate action rejected: " + internalName)

        return False

    endif


    if _actionCount >= 16

        Debug.Trace("[PSF][PSFActionManager] Action capacity reached.")

        return False

    endif


    Int newID = GenerateActionID()

    if newID < 0
        Debug.Trace("[PSF][PSFActionManager] Native registration failed. Legacy ID range exhausted.")
        return False
    endif


    Debug.Trace("[PSF][PSFActionManager] BEFORE SetActionID")

    akAction.SetActionID(newID)

    Debug.Trace("[PSF][PSFActionManager] AFTER SetActionID")


    Debug.Trace("[PSF][PSFActionManager] BEFORE Initializing Action: " + internalName)

    akAction.Initialize(ServiceHub)

    Debug.Trace("[PSF][PSFActionManager] AFTER Initializing Action: " + internalName)


    Debug.Trace("[PSF][PSFActionManager] Action initialization complete.")


    if !akAction.IsInitialized()

        Debug.Trace("[PSF][PSFActionManager] Action failed initialization: " + internalName)

        return False

    endif


    if !StoreAction(akAction, newID)

        Debug.Trace("[PSF][PSFActionManager] Failed to store action: " + internalName)

        return False

    endif


    Debug.Trace("[PSF][PSFActionManager] Registered Action")
    Debug.Trace("[PSF][PSFActionManager] ID = " + newID)
    Debug.Trace("[PSF][PSFActionManager] Internal Name = " + internalName)
    Debug.Trace("[PSF][PSFActionManager] Display Name = " + akAction.GetDisplayName())
    Debug.Trace("[PSF][PSFActionManager] Provider = " + akAction.GetProvider())
    Debug.Trace("[PSF][PSFActionManager] Action Count = " + _actionCount)


    return True

EndFunction


;==============================================================================
; STORE NATIVE ACTION
;==============================================================================

Bool Function StoreAction(PSFActionBase akAction, Int aiActionID)

    if akAction == None

        Debug.Trace("[PSF][PSFActionManager] StoreAction() received NONE.")

        return False

    endif


    Int slot = _actionCount


    if slot < 0 || slot >= 16

        Debug.Trace("[PSF][PSFActionManager] StoreAction() failed. No free slot.")

        return False

    endif


    SetActionFormByIndex(slot, akAction)
    SetActionIDByIndex(slot, aiActionID)

    SetProviderActionTypeByIndex(slot, -1)
    SetProviderActionNameByIndex(slot, "")


    _actionCount += 1


    Debug.Trace("[PSF][PSFActionManager] Action stored. ID = " + aiActionID)
    Debug.Trace("[PSF][PSFActionManager] New Action Count = " + _actionCount)


    return True

EndFunction


;==============================================================================
; REMOVAL
;==============================================================================

Bool Function RemoveAction(Int aiActionID)

    Debug.Trace("[PSF][PSFActionManager] RemoveAction()")
    Debug.Trace("[PSF][PSFActionManager] Requested Action ID = " + aiActionID)


    Int index = FindActionIndexByID(aiActionID)


    if index == -1

        Debug.Trace("[PSF][PSFActionManager] Remove failed. Action ID not found.")

        return False

    endif


    Debug.Trace("[PSF][PSFActionManager] Removing Action at index = " + index)


    Int i = index


    while i < (_actionCount - 1)

        Form nextAction = GetActionFormByIndex(i + 1)
        Int nextID = GetActionIDByIndex(i + 1)
        Int nextProviderType = GetProviderActionTypeByIndex(i + 1)
        String nextProviderName = GetProviderActionNameByIndex(i + 1)


        SetActionFormByIndex(i, nextAction)
        SetActionIDByIndex(i, nextID)
        SetProviderActionTypeByIndex(i, nextProviderType)
        SetProviderActionNameByIndex(i, nextProviderName)


        i += 1

    endwhile


    if _actionCount > 0

        Int lastIndex = _actionCount - 1

        SetActionFormByIndex(lastIndex, None)
        SetActionIDByIndex(lastIndex, -1)
        SetProviderActionTypeByIndex(lastIndex, -1)
        SetProviderActionNameByIndex(lastIndex, "")

        _actionCount -= 1

    endif


    Debug.Trace("[PSF][PSFActionManager] Removed Action ID = " + aiActionID)
    Debug.Trace("[PSF][PSFActionManager] Action Count = " + _actionCount)


    return True

EndFunction


;==============================================================================
; LOOKUP
;==============================================================================

Int Function GetActionIDByName(String asName)

    if asName == ""

        return -1

    endif


    Int i = 0


    while i < _actionCount

        String registeredName = GetActionInternalNameByIndex(i)


        if registeredName == asName

            return GetActionIDByIndex(i)

        endif


        i += 1

    endwhile


    return -1

EndFunction


PSFActionBase Function GetActionByID(Int aiActionID)

    Int index = FindActionIndexByID(aiActionID)


    if index == -1

        return None

    endif


    return GetActionByIndex(index)

EndFunction


PSFActionBase Function GetActionByIndex(Int aiIndex)

    if aiIndex < 0

        return None

    endif


    if aiIndex >= _actionCount

        return None

    endif


    if IsProviderActionByIndex(aiIndex)

        return None

    endif


    Form storedForm = GetActionFormByIndex(aiIndex)


    if storedForm == None

        return None

    endif


    PSFActionBase storedAction = storedForm as PSFActionBase


    return storedAction

EndFunction


PSFActionBase Function GetActionByName(String asName)

    if asName == ""

        return None

    endif


    Int i = 0


    while i < _actionCount

        if !IsProviderActionByIndex(i)

            PSFActionBase storedAction = GetActionByIndex(i)


            if storedAction != None

                if storedAction.GetInternalName() == asName

                    return storedAction

                endif

            endif

        endif


        i += 1

    endwhile


    return None

EndFunction


Bool Function ContainsAction(String asName)

    if asName == ""

        return False

    endif


    Int i = 0


    while i < _actionCount

        if GetActionInternalNameByIndex(i) == asName

            return True

        endif

        i += 1

    endwhile


    return False

EndFunction


;==============================================================================
; ENUMERATION
;==============================================================================

Int Function GetActionCount()

    return _actionCount

EndFunction


String Function GetActionNameByIndex(Int aiIndex)

    if aiIndex < 0 || aiIndex >= _actionCount

        return ""

    endif


    if IsProviderActionByIndex(aiIndex)

        return GetProviderActionNameByIndex(aiIndex)

    endif


    PSFActionBase storedAction = GetActionByIndex(aiIndex)


    if storedAction == None

        return ""

    endif


    return storedAction.GetDisplayName()

EndFunction


String Function GetActionInternalNameByIndex(Int aiIndex)

    if aiIndex < 0 || aiIndex >= _actionCount

        return ""

    endif


    if IsProviderActionByIndex(aiIndex)

        String providerName = GetProviderActionNameByIndex(aiIndex)

        if providerName == ""

            return ""

        endif

        return "psf.provider." + providerName

    endif


    PSFActionBase storedAction = GetActionByIndex(aiIndex)


    if storedAction == None

        return ""

    endif


    return storedAction.GetInternalName()

EndFunction


String Function GetActionProviderByIndex(Int aiIndex)

    if aiIndex < 0 || aiIndex >= _actionCount

        return ""

    endif


    if IsProviderActionByIndex(aiIndex)

        return "PSFActionProvider"

    endif


    PSFActionBase storedAction = GetActionByIndex(aiIndex)


    if storedAction == None

        return ""

    endif


    return storedAction.GetProvider()

EndFunction


Int Function GetActionIDByIndex(Int aiIndex)

    if aiIndex < 0

        return -1

    endif


    if aiIndex >= _actionCount

        return -1

    endif


    if aiIndex == 0

        return _actionID0

    elseif aiIndex == 1

        return _actionID1

    elseif aiIndex == 2

        return _actionID2

    elseif aiIndex == 3

        return _actionID3

    elseif aiIndex == 4

        return _actionID4

    elseif aiIndex == 5

        return _actionID5

    elseif aiIndex == 6

        return _actionID6

    elseif aiIndex == 7

        return _actionID7

    elseif aiIndex == 8

        return _actionID8

    elseif aiIndex == 9

        return _actionID9

    elseif aiIndex == 10

        return _actionID10

    elseif aiIndex == 11

        return _actionID11

    elseif aiIndex == 12

        return _actionID12

    elseif aiIndex == 13

        return _actionID13

    elseif aiIndex == 14

        return _actionID14

    elseif aiIndex == 15

        return _actionID15

    endif


    return -1

EndFunction


;==============================================================================
; EXECUTION
;==============================================================================

Bool Function ExecuteAction(Int aiIndex)

    Debug.Trace("[PSF][PSFActionManager] ExecuteAction()")
    Debug.Trace("[PSF][PSFActionManager] Requested Index = " + aiIndex)


    if aiIndex < 0 || aiIndex >= _actionCount

        Debug.Trace("[PSF][PSFActionManager] Execution failed. Invalid index.")

        return False

    endif


    if IsProviderActionByIndex(aiIndex)

        return ExecuteProviderActionByIndex(aiIndex)

    endif


    PSFActionBase selectedAction = GetActionByIndex(aiIndex)


    if selectedAction == None

        Debug.Trace("[PSF][PSFActionManager] Execution failed. Invalid action.")

        return False

    endif


    Debug.Trace("[PSF][PSFActionManager] Selected Action ID = " + GetActionIDByIndex(aiIndex))
    Debug.Trace("[PSF][PSFActionManager] Selected Action = " + selectedAction.GetInternalName())


    return ExecuteByObject(selectedAction)

EndFunction


;==============================================================================
; EXECUTE BY ID
;==============================================================================

Bool Function ExecuteByID(Int aiActionID)

    Debug.Trace("[PSF][PSFActionManager] ExecuteByID()")
    Debug.Trace("[PSF][PSFActionManager] Requested Action ID = " + aiActionID)


    Int index = FindActionIndexByID(aiActionID)


    if index == -1

        Debug.Trace("[PSF][PSFActionManager] Action execution failed. ID not found.")

        return False

    endif


    if IsProviderActionByIndex(index)

        return ExecuteProviderActionByIndex(index)

    endif


    PSFActionBase selectedAction = GetActionByIndex(index)


    if selectedAction == None

        Debug.Trace("[PSF][PSFActionManager] Action execution failed. Action object not found.")

        return False

    endif


    Debug.Trace("[PSF][PSFActionManager] Action found.")
    Debug.Trace("[PSF][PSFActionManager] Action ID = " + aiActionID)
    Debug.Trace("[PSF][PSFActionManager] Action Name = " + selectedAction.GetInternalName())
    Debug.Trace("[PSF][PSFActionManager] Action Display Name = " + selectedAction.GetDisplayName())


    return ExecuteByObject(selectedAction)

EndFunction


;==============================================================================
; EXECUTE BY ID WITH CONTEXT
;==============================================================================

Bool Function ExecuteByIDWithContext(Int aiActionID, Int aiRuleID, String asNamespace, String asMessage)

    Debug.Trace("[PSF][PSFActionManager] ExecuteByIDWithContext()")

    Debug.Trace("[PSF][PSFActionManager] Requested Action ID = " + aiActionID)
    Debug.Trace("[PSF][PSFActionManager] Execution Rule ID = " + aiRuleID)
    Debug.Trace("[PSF][PSFActionManager] Execution Namespace = " + asNamespace)
    Debug.Trace("[PSF][PSFActionManager] Execution Message = " + asMessage)


    Int index = FindActionIndexByID(aiActionID)


    if index == -1

        Debug.Trace("[PSF][PSFActionManager] Action execution failed. ID not found.")

        return False

    endif


    _executionRuleID = aiRuleID
    _executionActionID = aiActionID
    _executionNamespace = asNamespace
    _executionMessage = asMessage


    Bool result = False


    if IsProviderActionByIndex(index)

        Debug.Trace("[PSF][PSFActionManager] Provider-backed action selected.")

        result = ExecuteProviderActionByIndex(index)


    else

        PSFActionBase selectedAction = GetActionByIndex(index)


        if selectedAction == None

            Debug.Trace("[PSF][PSFActionManager] Action object not found.")

            ClearExecutionContext()

            return False

        endif


        Debug.Trace("[PSF][PSFActionManager] Action found.")
        Debug.Trace("[PSF][PSFActionManager] Action ID = " + aiActionID)
        Debug.Trace("[PSF][PSFActionManager] Rule ID = " + aiRuleID)
        Debug.Trace("[PSF][PSFActionManager] Action Name = " + selectedAction.GetInternalName())


        result = ExecuteByObject(selectedAction)

    endif


    ClearExecutionContext()


    return result

EndFunction


;==============================================================================
; EXECUTE BY NAME
;==============================================================================

Bool Function ExecuteByName(String asName)

    Debug.Trace("[PSF][PSFActionManager] ExecuteByName()")
    Debug.Trace("[PSF][PSFActionManager] Requested Action Name = " + asName)


    if asName == ""

        return False

    endif


    Int i = 0


    while i < _actionCount

        if GetActionInternalNameByIndex(i) == asName

            if IsProviderActionByIndex(i)

                return ExecuteProviderActionByIndex(i)

            endif


            PSFActionBase selectedAction = GetActionByIndex(i)


            if selectedAction == None

                return False

            endif


            Debug.Trace("[PSF][PSFActionManager] Action found.")
            Debug.Trace("[PSF][PSFActionManager] Action ID = " + selectedAction.GetActionID())
            Debug.Trace("[PSF][PSFActionManager] Action Name = " + selectedAction.GetInternalName())


            return ExecuteByObject(selectedAction)

        endif


        i += 1

    endwhile


    Debug.Trace("[PSF][PSFActionManager] Action execution failed. Name not found.")

    return False

EndFunction


;==============================================================================
; EXECUTE PROVIDER ACTION
;==============================================================================

Bool Function ExecuteProviderActionByIndex(Int aiIndex)

    if ActionProvider == None

        Debug.Trace("[PSF][PSFActionManager] Provider execution failed. Provider is NONE.")

        return False

    endif


    Int providerType = GetProviderActionTypeByIndex(aiIndex)


    if providerType < 0

        Debug.Trace("[PSF][PSFActionManager] Provider execution failed. Invalid provider type.")

        return False

    endif


    String actionName = GetProviderActionNameByIndex(aiIndex)
    Int actionID = GetActionIDByIndex(aiIndex)


    Debug.Trace("[PSF][PSFActionManager] Executing provider action.")
    Debug.Trace("[PSF][PSFActionManager] Action ID = " + actionID)
    Debug.Trace("[PSF][PSFActionManager] Action Name = " + actionName)
    Debug.Trace("[PSF][PSFActionManager] Provider Type = " + providerType)


    ActionProvider.ExecuteAction(providerType)


    Debug.Trace("[PSF][PSFActionManager] Provider action execution completed.")


    return True

EndFunction


;==============================================================================
; EXECUTION CONTEXT
;==============================================================================

Int Function GetExecutionRuleID()

    return _executionRuleID

EndFunction


Int Function GetExecutionActionID()

    return _executionActionID

EndFunction


String Function GetExecutionNamespace()

    return _executionNamespace

EndFunction


String Function GetExecutionMessage()

    return _executionMessage

EndFunction


Function ClearExecutionContext()

    Debug.Trace("[PSF][PSFActionManager] Clearing execution context.")

    _executionRuleID = -1
    _executionActionID = -1
    _executionNamespace = ""
    _executionMessage = ""

EndFunction


;==============================================================================
; EXECUTE OBJECT
;==============================================================================

Bool Function ExecuteByObject(PSFActionBase akAction)

    if akAction == None

        Debug.Trace("[PSF][PSFActionManager] Cannot execute NONE action.")

        return False

    endif


    if !akAction.CanExecute()

        Debug.Trace("[PSF][PSFActionManager] Action cannot execute: " + akAction.GetInternalName())

        return False

    endif


    Debug.Trace("[PSF][PSFActionManager] Action found.")
    Debug.Trace("[PSF][PSFActionManager] Action ID = " + akAction.GetActionID())
    Debug.Trace("[PSF][PSFActionManager] Internal Name = " + akAction.GetInternalName())
    Debug.Trace("[PSF][PSFActionManager] Display Name = " + akAction.GetDisplayName())

    Debug.Trace("[PSF][PSFActionManager] Execution Rule ID = " + _executionRuleID)
    Debug.Trace("[PSF][PSFActionManager] Execution Namespace = " + _executionNamespace)
    Debug.Trace("[PSF][PSFActionManager] Execution Message = " + _executionMessage)

    Debug.Trace("[PSF][PSFActionManager] Executing Action.")


    akAction.Execute()


    Debug.Trace("[PSF][PSFActionManager] Action execution completed.")


    return True

EndFunction


;==============================================================================
; VALIDATION
;==============================================================================

Bool Function ValidateManager()

    Debug.Trace("[PSF][PSFActionManager] ValidateManager()")
    Debug.Trace("[PSF][PSFActionManager] _initialized = " + _initialized)
    Debug.Trace("[PSF][PSFActionManager] _ready = " + _ready)
    Debug.Trace("[PSF][PSFActionManager] _actionCount = " + _actionCount)


    if _actionCount < 0

        Debug.Trace("[PSF][PSFActionManager] WARNING: Invalid negative action count.")

        _actionCount = 0

    endif


    if _actionCount > 16

        Debug.Trace("[PSF][PSFActionManager] ERROR: Invalid action count.")

        _actionCount = 0

        return False

    endif


    Debug.Trace("[PSF][PSFActionManager] Action Manager validation successful.")


    return True

EndFunction


;==============================================================================
; DIAGNOSTICS
;==============================================================================

Function DumpAction(Int aiIndex)

    Debug.Trace("[PSF][PSFActionManager] DumpAction()")
    Debug.Trace("[PSF][PSFActionManager] Index = " + aiIndex)


    if aiIndex < 0 || aiIndex >= _actionCount

        Debug.Trace("[PSF][PSFActionManager] No action at requested index.")

        return

    endif


    Debug.Trace("[PSF][PSFActionManager] Action Index = " + aiIndex)
    Debug.Trace("[PSF][PSFActionManager] Action ID = " + GetActionIDByIndex(aiIndex))
    Debug.Trace("[PSF][PSFActionManager] Display Name = " + GetActionNameByIndex(aiIndex))
    Debug.Trace("[PSF][PSFActionManager] Internal Name = " + GetActionInternalNameByIndex(aiIndex))
    Debug.Trace("[PSF][PSFActionManager] Provider = " + GetActionProviderByIndex(aiIndex))


    if IsProviderActionByIndex(aiIndex)

        Debug.Trace("[PSF][PSFActionManager] Provider Type = " + GetProviderActionTypeByIndex(aiIndex))

    else

        PSFActionBase selectedAction = GetActionByIndex(aiIndex)


        if selectedAction != None

            selectedAction.DumpAction()

        endif

    endif

EndFunction


Function DumpActions()

    Debug.Trace("[PSF][PSFActionManager] DumpActions()")
    Debug.Trace("[PSF][PSFActionManager] Registered Actions = " + _actionCount)


    Int i = 0


    while i < _actionCount

        DumpAction(i)

        i += 1

    endwhile

EndFunction


;==============================================================================
; INTERNAL
;==============================================================================

Int Function GenerateActionID()

    if _nextActionID < 1000 || _nextActionID >= 10000
        Debug.Trace("[PSF][PSFActionManager] ERROR: Legacy action ID range exhausted.")
        return -1
    endif

    Int id = _nextActionID


    _nextActionID += 1


    Debug.Trace("[PSF][PSFActionManager] Generated Action ID = " + id)


    return id

EndFunction


Int Function FindActionIndexByID(Int aiActionID)

    Int i = 0


    while i < _actionCount

        if GetActionIDByIndex(i) == aiActionID

            Form storedForm = GetActionFormByIndex(i)


            if storedForm != None

                return i

            endif

        endif


        i += 1

    endwhile


    return -1

EndFunction


Int Function FindProviderActionIndex(Int aiProviderType)

    Int i = 0


    while i < _actionCount

        if IsProviderActionByIndex(i)

            if GetProviderActionTypeByIndex(i) == aiProviderType

                return i

            endif

        endif


        i += 1

    endwhile


    return -1

EndFunction


Bool Function IsProviderActionByIndex(Int aiIndex)

    if aiIndex < 0 || aiIndex >= _actionCount

        return False

    endif


    return GetProviderActionTypeByIndex(aiIndex) >= 0

EndFunction


;==============================================================================
; FORM SLOT ACCESS
;==============================================================================

Form Function GetActionFormByIndex(Int aiIndex)

    if aiIndex == 0

        return ActionSlot0

    elseif aiIndex == 1

        return ActionSlot1

    elseif aiIndex == 2

        return ActionSlot2

    elseif aiIndex == 3

        return ActionSlot3

    elseif aiIndex == 4

        return ActionSlot4

    elseif aiIndex == 5

        return ActionSlot5

    elseif aiIndex == 6

        return ActionSlot6

    elseif aiIndex == 7

        return ActionSlot7

    elseif aiIndex == 8

        return ActionSlot8

    elseif aiIndex == 9

        return ActionSlot9

    elseif aiIndex == 10

        return ActionSlot10

    elseif aiIndex == 11

        return ActionSlot11

    elseif aiIndex == 12

        return ActionSlot12

    elseif aiIndex == 13

        return ActionSlot13

    elseif aiIndex == 14

        return ActionSlot14

    elseif aiIndex == 15

        return ActionSlot15

    endif


    return None

EndFunction


Function SetActionFormByIndex(Int aiIndex, Form akForm)

    if aiIndex == 0

        ActionSlot0 = akForm

    elseif aiIndex == 1

        ActionSlot1 = akForm

    elseif aiIndex == 2

        ActionSlot2 = akForm

    elseif aiIndex == 3

        ActionSlot3 = akForm

    elseif aiIndex == 4

        ActionSlot4 = akForm

    elseif aiIndex == 5

        ActionSlot5 = akForm

    elseif aiIndex == 6

        ActionSlot6 = akForm

    elseif aiIndex == 7

        ActionSlot7 = akForm

    elseif aiIndex == 8

        ActionSlot8 = akForm

    elseif aiIndex == 9

        ActionSlot9 = akForm

    elseif aiIndex == 10

        ActionSlot10 = akForm

    elseif aiIndex == 11

        ActionSlot11 = akForm

    elseif aiIndex == 12

        ActionSlot12 = akForm

    elseif aiIndex == 13

        ActionSlot13 = akForm

    elseif aiIndex == 14

        ActionSlot14 = akForm

    elseif aiIndex == 15

        ActionSlot15 = akForm

    endif

EndFunction


;==============================================================================
; ID SLOT ACCESS
;==============================================================================

Function SetActionIDByIndex(Int aiIndex, Int aiID)

    if aiIndex == 0

        _actionID0 = aiID

    elseif aiIndex == 1

        _actionID1 = aiID

    elseif aiIndex == 2

        _actionID2 = aiID

    elseif aiIndex == 3

        _actionID3 = aiID

    elseif aiIndex == 4

        _actionID4 = aiID

    elseif aiIndex == 5

        _actionID5 = aiID

    elseif aiIndex == 6

        _actionID6 = aiID

    elseif aiIndex == 7

        _actionID7 = aiID

    elseif aiIndex == 8

        _actionID8 = aiID

    elseif aiIndex == 9

        _actionID9 = aiID

    elseif aiIndex == 10

        _actionID10 = aiID

    elseif aiIndex == 11

        _actionID11 = aiID

    elseif aiIndex == 12

        _actionID12 = aiID

    elseif aiIndex == 13

        _actionID13 = aiID

    elseif aiIndex == 14

        _actionID14 = aiID

    elseif aiIndex == 15

        _actionID15 = aiID

    endif

EndFunction


;==============================================================================
; PROVIDER TYPE SLOT ACCESS
;==============================================================================

Int Function GetProviderActionTypeByIndex(Int aiIndex)

    if aiIndex == 0

        return _providerActionType0

    elseif aiIndex == 1

        return _providerActionType1

    elseif aiIndex == 2

        return _providerActionType2

    elseif aiIndex == 3

        return _providerActionType3

    elseif aiIndex == 4

        return _providerActionType4

    elseif aiIndex == 5

        return _providerActionType5

    elseif aiIndex == 6

        return _providerActionType6

    elseif aiIndex == 7

        return _providerActionType7

    elseif aiIndex == 8

        return _providerActionType8

    elseif aiIndex == 9

        return _providerActionType9

    elseif aiIndex == 10

        return _providerActionType10

    elseif aiIndex == 11

        return _providerActionType11

    elseif aiIndex == 12

        return _providerActionType12

    elseif aiIndex == 13

        return _providerActionType13

    elseif aiIndex == 14

        return _providerActionType14

    elseif aiIndex == 15

        return _providerActionType15

    endif


    return -1

EndFunction


Function SetProviderActionTypeByIndex(Int aiIndex, Int aiType)

    if aiIndex == 0

        _providerActionType0 = aiType

    elseif aiIndex == 1

        _providerActionType1 = aiType

    elseif aiIndex == 2

        _providerActionType2 = aiType

    elseif aiIndex == 3

        _providerActionType3 = aiType

    elseif aiIndex == 4

        _providerActionType4 = aiType

    elseif aiIndex == 5

        _providerActionType5 = aiType

    elseif aiIndex == 6

        _providerActionType6 = aiType

    elseif aiIndex == 7

        _providerActionType7 = aiType

    elseif aiIndex == 8

        _providerActionType8 = aiType

    elseif aiIndex == 9

        _providerActionType9 = aiType

    elseif aiIndex == 10

        _providerActionType10 = aiType

    elseif aiIndex == 11

        _providerActionType11 = aiType

    elseif aiIndex == 12

        _providerActionType12 = aiType

    elseif aiIndex == 13

        _providerActionType13 = aiType

    elseif aiIndex == 14

        _providerActionType14 = aiType

    elseif aiIndex == 15

        _providerActionType15 = aiType

    endif

EndFunction


;==============================================================================
; PROVIDER NAME SLOT ACCESS
;==============================================================================

String Function GetProviderActionNameByIndex(Int aiIndex)

    if aiIndex == 0

        return _providerActionName0

    elseif aiIndex == 1

        return _providerActionName1

    elseif aiIndex == 2

        return _providerActionName2

    elseif aiIndex == 3

        return _providerActionName3

    elseif aiIndex == 4

        return _providerActionName4

    elseif aiIndex == 5

        return _providerActionName5

    elseif aiIndex == 6

        return _providerActionName6

    elseif aiIndex == 7

        return _providerActionName7

    elseif aiIndex == 8

        return _providerActionName8

    elseif aiIndex == 9

        return _providerActionName9

    elseif aiIndex == 10

        return _providerActionName10

    elseif aiIndex == 11

        return _providerActionName11

    elseif aiIndex == 12

        return _providerActionName12

    elseif aiIndex == 13

        return _providerActionName13

    elseif aiIndex == 14

        return _providerActionName14

    elseif aiIndex == 15

        return _providerActionName15

    endif


    return ""

EndFunction


Function SetProviderActionNameByIndex(Int aiIndex, String asName)

    if aiIndex == 0

        _providerActionName0 = asName

    elseif aiIndex == 1

        _providerActionName1 = asName

    elseif aiIndex == 2

        _providerActionName2 = asName

    elseif aiIndex == 3

        _providerActionName3 = asName

    elseif aiIndex == 4

        _providerActionName4 = asName

    elseif aiIndex == 5

        _providerActionName5 = asName

    elseif aiIndex == 6

        _providerActionName6 = asName

    elseif aiIndex == 7

        _providerActionName7 = asName

    elseif aiIndex == 8

        _providerActionName8 = asName

    elseif aiIndex == 9

        _providerActionName9 = asName

    elseif aiIndex == 10

        _providerActionName10 = asName

    elseif aiIndex == 11

        _providerActionName11 = asName

    elseif aiIndex == 12

        _providerActionName12 = asName

    elseif aiIndex == 13

        _providerActionName13 = asName

    elseif aiIndex == 14

        _providerActionName14 = asName

    elseif aiIndex == 15

        _providerActionName15 = asName

    endif

EndFunction


;==============================================================================
; STATUS
;==============================================================================

Bool Function IsInitialized()

    return _initialized

EndFunction


Bool Function IsReady()

    return _ready

EndFunction


;==============================================================================
; END OF FILE
;==============================================================================

;==============================================================================
; H.9A - DORMANT CONFIGURED API ACTION WORKER
; Native claim ownership serializes work. No live rule producer in H.9A.
;==============================================================================

Function WakeRuleActionWorker()
    if _ready && ServiceHub != None
        RegisterForSingleUpdate(0.05)
    endif
EndFunction

Event OnUpdate()
    if !_ready || ServiceHub == None
        return
    endif

    ; 146.2D3: do not claim actions until the current save has been checked.
    PSFRuleManager globalRules = ServiceHub.GetRuleManager()
    if globalRules == None
        return
    endif
    if !globalRules.PrepareGlobalRuleSession()
        return
    endif
    String queueToken = PSFAPIExecutionManager.GetRuleActionQueueToken()
    if queueToken == ""
        return
    endif

    Int[] claim = PSFAPIExecutionManager.ClaimRuleAPIAction(queueToken)
    if claim.Length != 4
        Debug.Trace("[PSF ACTION QUEUE] ERROR: Invalid claim shape.")
        return
    endif

    Int ticket = claim[0]
    if ticket <= 0
        ; Empty, stale token, or a different worker event owns the claim.
        return
    endif

    Float started = Utility.GetCurrentRealTime()
    Bool succeeded = ProcessQueuedRuleAction(queueToken, ticket, claim[1], claim[2], claim[3] == 1)
    Bool finished = PSFAPIExecutionManager.FinishRuleAPIAction(ticket)
    PSFLogging.WriteLog(6, "[PSF ACTION WORKER] Ticket=" + ticket + " RuleID=" + claim[2] + " ActionID=" + claim[1] + " Success=" + succeeded + " Acknowledged=" + finished + " Duration=" + (Utility.GetCurrentRealTime() - started))

    ; Drain remaining work, with one final empty check. No idle polling.
    if finished
        WakeRuleActionWorker()
    endif
EndEvent

Bool Function ProcessQueuedRuleAction(String asToken, Int aiTicket, Int aiActionID, Int aiRuleID, Bool abRecurring)
    if aiActionID < 10000 || aiRuleID < 0
        return False
    endif
    if !PSFAPIExecutionManager.IsRuleAPIActionClaimCurrent(asToken, aiTicket)
        return False
    endif
    PSFMCMData data = ServiceHub.GetMCMData()
    if data == None
        return False
    endif
    if !data.IsFrameworkEnabled()
        return False
    endif
    PSFRuleManager globalRules = ServiceHub.GetRuleManager()
    if globalRules == None
        return False
    endif
    if !globalRules.IsGlobalRuleSessionReady()
        return False
    endif
    Int booleanIndex = data.FindBooleanRuleIndexByID(aiRuleID)
    Int numericIndex = data.FindNumericRuleIndexByID(aiRuleID)
    if booleanIndex >= 0 && numericIndex >= 0
        Debug.Trace("[PSF ACTION QUEUE] ERROR: Ambiguous RuleID=" + aiRuleID)
        return False
    endif
    if booleanIndex >= 0
        if !data.IsBooleanInstructionEnabled(booleanIndex) || data.GetBooleanInstructionActionID(booleanIndex) != aiActionID
            return False
        endif
        if abRecurring && data.GetBooleanInstructionExecutionMode(booleanIndex) != 1
            return False
        endif
    elseif numericIndex >= 0
        if !data.IsNumericInstructionEnabled(numericIndex) || data.GetNumericInstructionActionID(numericIndex) != aiActionID
            return False
        endif
        if abRecurring && data.GetNumericInstructionExecutionMode(numericIndex) != 1
            return False
        endif
    else
        Debug.Trace("[PSF ACTION QUEUE] Skipped missing RuleID=" + aiRuleID)
        return False
    endif
    PSFAPIActionConfigurationManager config = ServiceHub.GetAPIActionConfigurationManager()
    PSFAPIExecutionManager execution = ServiceHub.GetAPIExecutionManager()
    if config == None || execution == None
        return False
    endif
    if !config.IsConfigurationReady()
        return False
    endif
    if !PSFAPIExecutionManager.IsRuleAPIActionClaimCurrent(asToken, aiTicket)
        return False
    endif
    ; H.9B.1 native commitment rechecks the token and claim under the queue mutex.
    ; Live producers remain disabled until mutation and timeout safeguards exist.
    return execution.ExecuteQueuedSavedRuleAction(config, aiActionID, asToken, aiTicket)
EndFunction
