
Scriptname PSFRegistry extends Quest

String[] _namespaces
String[] _displayNames
String[] _providers
String[] _categories
String[] _types
Int[] _stateIDs

Int _stateCount = 0
Int _nextStateID = 1
Bool _initialized = False
Bool _ready = False
Bool _locked = False

Event OnInit()
    Debug.Trace("[PSF] Registry OnInit")
    Initialize()
EndEvent

Function Initialize()
    if _initialized
        return
    endif

    Debug.Trace("[PSF] Registry initialization starting.")

    _namespaces = new String[128]
    _displayNames = new String[128]
    _providers = new String[128]
    _categories = new String[128]
    _types = new String[128]
    _stateIDs = new Int[128]

    _stateCount = 0
    _nextStateID = 1
    _locked = False

    _initialized = True
    _ready = True

    Debug.Trace("[PSF] Registry initialized successfully.")
EndFunction

Bool Function IsInitialized()
    return _initialized
EndFunction

Bool Function IsReady()
    return _ready
EndFunction

Bool Function IsLocked()
    return _locked
EndFunction

Function SetLocked(Bool abLocked)
    _locked = abLocked
    Debug.Trace("[PSF] Registry Locked = " + _locked)
EndFunction

Int Function RegisterState(String asNamespace, String asDisplayName, String asProvider)
    return RegisterStateWithType(asNamespace, asDisplayName, asProvider, "", "")
EndFunction

Int Function RegisterStateWithCategory(String asNamespace, String asDisplayName, String asProvider, String asCategory)
    return RegisterStateWithType(asNamespace, asDisplayName, asProvider, asCategory, "")
EndFunction

Int Function RegisterStateWithType(String asNamespace, String asDisplayName, String asProvider, String asCategory, String asType)

    if !_initialized
        Initialize()
    endif

    if asNamespace == ""
        Debug.Trace("[PSF] Registry ERROR: Empty namespace.")
        return -1
    endif

    if _locked
        Debug.Trace("[PSF] Registry ERROR: Registry is locked.")
        return -1
    endif

    Int existingID = GetStateID(asNamespace)

    if existingID >= 0
        Debug.Trace("[PSF] Registry: State already registered.")
        return existingID
    endif

    if _stateCount >= 128
        Debug.Trace("[PSF] Registry ERROR: Maximum state capacity reached.")
        return -1
    endif

    Int index = _stateCount
    Int newStateID = _nextStateID

    _namespaces[index] = asNamespace
    _displayNames[index] = asDisplayName
    _providers[index] = asProvider
    _categories[index] = asCategory
    _types[index] = asType
    _stateIDs[index] = newStateID

    _stateCount += 1
    _nextStateID += 1

    Debug.Trace("[PSF] State registered.")
    Debug.Trace("[PSF] ID = " + newStateID)
    Debug.Trace("[PSF] Namespace = " + asNamespace)
    Debug.Trace("[PSF] Display Name = " + asDisplayName)
    Debug.Trace("[PSF] Provider = " + asProvider)
    Debug.Trace("[PSF] Category = " + asCategory)
    Debug.Trace("[PSF] Type = " + asType)

    return newStateID
EndFunction

Int Function GetStateID(String asNamespace)

    if !_initialized || asNamespace == ""
        return -1
    endif

    Int i = 0

    While i < _stateCount

        if _namespaces[i] == asNamespace
            return _stateIDs[i]
        endif

        i += 1
    EndWhile

    return -1
EndFunction

String Function GetNamespace(Int aiStateID)

    if !_initialized || aiStateID < 0
        return ""
    endif

    Int i = 0

    While i < _stateCount

        if _stateIDs[i] == aiStateID
            return _namespaces[i]
        endif

        i += 1
    EndWhile

    return ""
EndFunction

String Function GetDisplayName(Int aiStateID)

    if !_initialized || aiStateID < 0
        return ""
    endif

    Int i = 0

    While i < _stateCount

        if _stateIDs[i] == aiStateID
            return _displayNames[i]
        endif

        i += 1
    EndWhile

    return ""
EndFunction

String Function GetProvider(Int aiStateID)

    if !_initialized || aiStateID < 0
        return ""
    endif

    Int i = 0

    While i < _stateCount

        if _stateIDs[i] == aiStateID
            return _providers[i]
        endif

        i += 1
    EndWhile

    return ""
EndFunction

String Function GetCategory(Int aiStateID)

    if !_initialized || aiStateID < 0
        return ""
    endif

    Int i = 0

    While i < _stateCount

        if _stateIDs[i] == aiStateID
            return _categories[i]
        endif

        i += 1
    EndWhile

    return ""
EndFunction
String Function GetStateValueType(Int aiStateID)

    if !_initialized || aiStateID < 0
        return ""
    endif

    Int i = 0

    While i < _stateCount

        if _stateIDs[i] == aiStateID
            return _types[i]
        endif

        i += 1
    EndWhile

    return ""
EndFunction

Int Function GetStateCount()
    return _stateCount
EndFunction

Int Function GetStateIDByIndex(Int aiIndex)

    if !_initialized
        return -1
    endif

    if aiIndex < 0 || aiIndex >= _stateCount
        return -1
    endif

    return _stateIDs[aiIndex]
EndFunction

String Function GetNamespaceByIndex(Int aiIndex)

    if !_initialized
        return ""
    endif

    if aiIndex < 0 || aiIndex >= _stateCount
        return ""
    endif

    return _namespaces[aiIndex]
EndFunction

String Function GetDisplayNameByIndex(Int aiIndex)

    if !_initialized
        return ""
    endif

    if aiIndex < 0 || aiIndex >= _stateCount
        return ""
    endif

    return _displayNames[aiIndex]
EndFunction

String Function GetProviderByIndex(Int aiIndex)

    if !_initialized
        return ""
    endif

    if aiIndex < 0 || aiIndex >= _stateCount
        return ""
    endif

    return _providers[aiIndex]
EndFunction

String Function GetCategoryByIndex(Int aiIndex)

    if !_initialized
        return ""
    endif

    if aiIndex < 0 || aiIndex >= _stateCount
        return ""
    endif

    return _categories[aiIndex]
EndFunction

String Function GetTypeByIndex(Int aiIndex)

    if !_initialized
        return ""
    endif

    if aiIndex < 0 || aiIndex >= _stateCount
        return ""
    endif

    return _types[aiIndex]
EndFunction

String Function GetStateNamespaceByIndex(Int aiIndex)
    return GetNamespaceByIndex(aiIndex)
EndFunction

String Function GetStateDisplayNameByIndex(Int aiIndex)
    return GetDisplayNameByIndex(aiIndex)
EndFunction

String Function GetStateProviderByIndex(Int aiIndex)
    return GetProviderByIndex(aiIndex)
EndFunction

String Function GetStateCategoryByIndex(Int aiIndex)
    return GetCategoryByIndex(aiIndex)
EndFunction

String Function GetStateTypeByIndex(Int aiIndex)
    return GetTypeByIndex(aiIndex)
EndFunction

Int Function GetIndexByStateID(Int aiStateID)

    if !_initialized || aiStateID < 0
        return -1
    endif

    Int i = 0

    While i < _stateCount

        if _stateIDs[i] == aiStateID
            return i
        endif

        i += 1
    EndWhile

    return -1
EndFunction

Int Function GetIndexByNamespace(String asNamespace)

    if !_initialized || asNamespace == ""
        return -1
    endif

    Int i = 0

    While i < _stateCount

        if _namespaces[i] == asNamespace
            return i
        endif

        i += 1
    EndWhile

    return -1
EndFunction

Bool Function HasState(String asNamespace)

    if !_initialized || asNamespace == ""
        return False
    endif

    return GetStateID(asNamespace) >= 0
EndFunction

Bool Function HasStateID(Int aiStateID)

    if !_initialized
        return False
    endif

    return GetIndexByStateID(aiStateID) >= 0
EndFunction

Function DumpStates()

    Debug.Trace("[PSF] Registry State Dump")
    Debug.Trace("[PSF] State Count = " + _stateCount)
    Debug.Trace("[PSF] Registry Locked = " + _locked)

    Int i = 0

    While i < _stateCount

        Debug.Trace("[PSF] State [" + i + "]")
        Debug.Trace("[PSF] ID = " + _stateIDs[i])
        Debug.Trace("[PSF] Namespace = " + _namespaces[i])
        Debug.Trace("[PSF] Display Name = " + _displayNames[i])
        Debug.Trace("[PSF] Provider = " + _providers[i])
        Debug.Trace("[PSF] Category = " + _categories[i])
        Debug.Trace("[PSF] Type = " + _types[i])

        i += 1
    EndWhile
EndFunction

