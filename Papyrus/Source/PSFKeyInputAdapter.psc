Scriptname PSFKeyInputAdapter extends PSFAdapter

String Property ConfigurationFileName = "PSF_KeyInputs.json" AutoReadOnly

String Function GetAdapterID()
    return "psf.keys"
EndFunction

String Function GetAdapterName()
    return "Key Inputs"
EndFunction

Int Function GetAdapterVersion()
    return 1
EndFunction

String Function GetConfigurationPath()
    return JContainers.userDirectory() + ConfigurationFileName
EndFunction

Function Initialize()
    if IsInitialized()
        return
    endif

    if ServiceHub == None
        return
    endif

    EnsureKeyStorage()

    if !InitializeKeyConfiguration()
        _keyConfigurationReady = False

        PSFLogging.WriteLog(8, "[ARGUS KEYS] Configuration unavailable. Waiting for configuration setup.")
    endif

    if _keyConfigurationReady
        Int i = 0
        while i < _inputCount
            _inputValues[i] = _inputEnabled[i] && _inputInverted[i]
            i += 1
        endwhile
    endif
    parent.Initialize()

    if _keyConfigurationReady
        RebuildKeyRegistrations()
    endif

    PSFLogging.WriteLog(8, "[ARGUS KEYS] Adapter initialized.")
EndFunction

; KEY INPUT RUNTIME

String[] _inputNames
String[] _inputNamespaces
Int[] _primaryKeys
Int[] _secondaryKeys
Bool[] _inputValues
Bool[] _inputEnabled
Int[] _inputModes
Bool[] _inputInverted
Bool[] _inputHeld
Bool[] _inputToggleValues

Int _inputCount = 0

Function EnsureKeyStorage()

    if _inputNames.Length == 0
        _inputNames = new String[64]
        _inputNamespaces = new String[64]
        _primaryKeys = new Int[64]
        _secondaryKeys = new Int[64]
        _inputValues = new Bool[64]
        _inputEnabled = new Bool[64]
    endif
    if _inputModes.Length == 0
        _inputModes = new Int[64]
    endif
    if _inputInverted.Length == 0
        _inputInverted = new Bool[64]
    endif
    if _inputHeld.Length == 0
        _inputHeld = new Bool[64]
    endif
    if _inputToggleValues.Length == 0
        _inputToggleValues = new Bool[64]
    endif

EndFunction

Int Function GetStateCount()
    return _inputCount
EndFunction

String Function GetStateNamespace(Int aiIndex)

    if aiIndex < 0 || aiIndex >= _inputCount
        return ""
    endif

    return _inputNamespaces[aiIndex]

EndFunction

String Function GetStateName(Int aiIndex)

    if aiIndex < 0 || aiIndex >= _inputCount
        return ""
    endif

    return _inputNames[aiIndex]

EndFunction

Bool Function GetStateValue(Int aiIndex)

    if aiIndex < 0 || aiIndex >= _inputCount
        return False
    endif

    return _inputValues[aiIndex]

EndFunction

Function RebuildKeyRegistrations()

    UnregisterForAllKeys()

    Int i = 0

    while i < _inputCount

        if _inputEnabled[i]

            if _primaryKeys[i] > 0
                RegisterForKey(_primaryKeys[i])
            endif

            if _secondaryKeys[i] > 0
                RegisterForKey(_secondaryKeys[i])
            endif

        endif

        i += 1

    endwhile

EndFunction

Event OnKeyDown(Int aiKeyCode)

    if Utility.IsInMenuMode()
        return
    endif

    EvaluateMatchingKeys(aiKeyCode, True)

EndEvent

Event OnKeyUp(Int aiKeyCode, Float afHoldTime)

    EvaluateMatchingKeys(aiKeyCode, False)

EndEvent

Function EvaluateMatchingKeys(Int aiKeyCode, Bool abPressed)

    if !IsInitialized() || !_keyConfigurationReady || _inputHeld.Length == 0
        return
    endif

    Int i = 0

    while i < _inputCount

        if _inputEnabled[i]

            if _primaryKeys[i] == aiKeyCode || _secondaryKeys[i] == aiKeyCode

                Bool active = False

                if abPressed

                    active = Input.IsKeyPressed(_primaryKeys[i])

                    if active && _secondaryKeys[i] > 0
                        active = Input.IsKeyPressed(_secondaryKeys[i])
                    endif

                endif

                Bool previousHeld = _inputHeld[i]
                _inputHeld[i] = active
                Bool rawValue = active
                if _inputModes[i] == 1
                    if active && !previousHeld
                        _inputToggleValues[i] = !_inputToggleValues[i]
                    endif
                    rawValue = _inputToggleValues[i]
                endif
                Bool outputValue = rawValue != _inputInverted[i]
                if outputValue != _inputValues[i]
                    PublishKeyState(i, outputValue)
                endif

            endif

        endif

        i += 1

    endwhile

EndFunction

Function PublishKeyState(Int aiIndex, Bool abValue)

    if ServiceHub == None
        return
    endif

    PSFRegistry registry = ServiceHub.GetRegistry()
    PSFStateStore store = ServiceHub.GetStateStore()

    if registry == None || store == None
        return
    endif

    Int stateID = registry.GetStateID(_inputNamespaces[aiIndex])

    if stateID < 0
        return
    endif

    _inputValues[aiIndex] = abValue

    store.SetState(stateID, abValue)

    PSFLogging.WriteLog(4, "[ARGUS KEYS] " + _inputNames[aiIndex] + " = " + abValue)

EndFunction



; CONFIGURATION MANAGEMENT

Bool Function InitializeKeyConfiguration()

    EnsureKeyStorage()

    if JContainers.fileExistsAtPath(GetConfigurationPath())
        return LoadKeyConfiguration()
    endif

    _inputCount = 0
    _nextInputID = 1
    _keyConfigurationReady = True

    if !SaveKeyConfiguration()
        _keyConfigurationReady = False
        return False
    endif

    return True

EndFunction

Bool Function IsKeyConfigurationReady()
    return _keyConfigurationReady
EndFunction

Int Function GetPrimaryKey(Int aiIndex)

    if aiIndex < 0 || aiIndex >= _inputCount
        return -1
    endif

    return _primaryKeys[aiIndex]

EndFunction

Int Function GetSecondaryKey(Int aiIndex)

    if aiIndex < 0 || aiIndex >= _inputCount
        return -1
    endif

    return _secondaryKeys[aiIndex]

EndFunction

Bool Function IsKeyInputEnabled(Int aiIndex)

    if aiIndex < 0 || aiIndex >= _inputCount
        return False
    endif

    return _inputEnabled[aiIndex]

EndFunction

Bool Function UpdateKeyInput(Int aiIndex, String asName, Int aiPrimary, Int aiSecondary = -1, Int aiMode = 0, Bool abInvert = False)

    if !_keyConfigurationReady
        return False
    endif

    if aiIndex < 0 || aiIndex >= _inputCount
        return False
    endif

    if !ValidateKeyInput(asName, aiPrimary, aiSecondary) || aiMode < 0 || aiMode > 1
        return False
    endif

    EnsureKeyStorage()
    Int oldMode = _inputModes[aiIndex]
    Bool oldInvert = _inputInverted[aiIndex]
    String oldName = _inputNames[aiIndex]
    Int oldPrimary = _primaryKeys[aiIndex]
    Int oldSecondary = _secondaryKeys[aiIndex]

    _inputModes[aiIndex] = aiMode
    _inputInverted[aiIndex] = abInvert
    _inputNames[aiIndex] = asName
    _primaryKeys[aiIndex] = aiPrimary
    _secondaryKeys[aiIndex] = aiSecondary

    if !SaveKeyConfiguration()

        _inputModes[aiIndex] = oldMode
        _inputInverted[aiIndex] = oldInvert
        _inputNames[aiIndex] = oldName
        _primaryKeys[aiIndex] = oldPrimary
        _secondaryKeys[aiIndex] = oldSecondary

        return False

    endif

    ResetOneKey(aiIndex)

    PSFAdapterManager manager = ServiceHub.GetAdapterManager()

    if manager != None
        manager.RefreshAdapterStates(Self)
    endif

    RebuildKeyRegistrations()

    return True

EndFunction

Bool Function SetKeyInputEnabled(Int aiIndex, Bool abEnabled)

    if !_keyConfigurationReady
        return False
    endif

    if aiIndex < 0 || aiIndex >= _inputCount
        return False
    endif

    EnsureKeyStorage()
    Bool oldEnabled = _inputEnabled[aiIndex]

    _inputEnabled[aiIndex] = abEnabled

    if !SaveKeyConfiguration()

        _inputEnabled[aiIndex] = oldEnabled

        return False

    endif

    ResetOneKey(aiIndex)

    RebuildKeyRegistrations()

    return True

EndFunction

Bool Function DeleteKeyInput(Int aiIndex)

    if !_keyConfigurationReady
        return False
    endif

    if aiIndex < 0 || aiIndex >= _inputCount
        return False
    endif

    String oldName = _inputNames[aiIndex]
    String oldNamespace = _inputNamespaces[aiIndex]
    EnsureKeyStorage()
    Int oldMode = _inputModes[aiIndex]
    Bool oldInvert = _inputInverted[aiIndex]
    Int oldPrimary = _primaryKeys[aiIndex]
    Int oldSecondary = _secondaryKeys[aiIndex]
    Bool oldEnabled = _inputEnabled[aiIndex]

    UnregisterForAllKeys()

    PublishKeyState(aiIndex, False)

    Int i = aiIndex

    while i < _inputCount - 1

        _inputNames[i] = _inputNames[i + 1]
        _inputNamespaces[i] = _inputNamespaces[i + 1]
        _primaryKeys[i] = _primaryKeys[i + 1]
        _secondaryKeys[i] = _secondaryKeys[i + 1]
        _inputEnabled[i] = _inputEnabled[i + 1]
        _inputValues[i] = _inputValues[i + 1]
        _inputModes[i] = _inputModes[i + 1]
        _inputInverted[i] = _inputInverted[i + 1]
        _inputHeld[i] = _inputHeld[i + 1]
        _inputToggleValues[i] = _inputToggleValues[i + 1]

        i += 1

    endwhile

    _inputCount -= 1

    if !SaveKeyConfiguration()

        i = _inputCount

        while i > aiIndex

            _inputNames[i] = _inputNames[i - 1]
            _inputNamespaces[i] = _inputNamespaces[i - 1]
            _primaryKeys[i] = _primaryKeys[i - 1]
            _secondaryKeys[i] = _secondaryKeys[i - 1]
            _inputEnabled[i] = _inputEnabled[i - 1]
            _inputValues[i] = _inputValues[i - 1]
            _inputModes[i] = _inputModes[i - 1]
            _inputInverted[i] = _inputInverted[i - 1]
            _inputHeld[i] = _inputHeld[i - 1]
            _inputToggleValues[i] = _inputToggleValues[i - 1]

            i -= 1

        endwhile

        _inputNames[aiIndex] = oldName
        _inputNamespaces[aiIndex] = oldNamespace
        _inputModes[aiIndex] = oldMode
        _inputInverted[aiIndex] = oldInvert
        _inputHeld[aiIndex] = False
        _inputToggleValues[aiIndex] = False
        _primaryKeys[aiIndex] = oldPrimary
        _secondaryKeys[aiIndex] = oldSecondary
        _inputEnabled[aiIndex] = oldEnabled
        _inputValues[aiIndex] = False

        _inputCount += 1
        ResetOneKey(aiIndex)

        RebuildKeyRegistrations()

        return False

    endif

    _inputNames[_inputCount] = ""
    _inputNamespaces[_inputCount] = ""
    _primaryKeys[_inputCount] = -1
    _secondaryKeys[_inputCount] = -1
    _inputEnabled[_inputCount] = False
    _inputValues[_inputCount] = False
    _inputModes[_inputCount] = 0
    _inputInverted[_inputCount] = False
    _inputHeld[_inputCount] = False
    _inputToggleValues[_inputCount] = False

    RebuildKeyRegistrations()

    return True

EndFunction


; KEY INPUT CONFIGURATION

Int _nextInputID = 1
Bool _keyConfigurationReady = False

Bool Function ValidateKeyInput(String asName, Int aiPrimary, Int aiSecondary)

    if StringUtil.GetLength(asName) == 0
        return False
    endif

    if aiPrimary < 1 || aiPrimary > 281
        return False
    endif

    if aiSecondary != -1

        if aiSecondary < 1 || aiSecondary > 281
            return False
        endif

        if aiPrimary == aiSecondary
            return False
        endif

    endif

    return True

EndFunction

Bool Function SaveKeyConfiguration()

    if !_keyConfigurationReady
        return False
    endif

    EnsureKeyStorage()
    Int checkIndex = 0
    while checkIndex < _inputCount
        if !ValidateKeyInput(_inputNames[checkIndex], _primaryKeys[checkIndex], _secondaryKeys[checkIndex]) || StringUtil.Find(_inputNamespaces[checkIndex], "psf.keys.") != 0
            return False
        endif
        checkIndex += 1
    endwhile

    Int root = JValue.retain(JMap.object())
    Int entries = JArray.object()

    if root <= 0 || entries <= 0

        if root > 0
            JValue.release(root)
        endif

        return False

    endif

    JMap.setInt(root, "version", 2)
    JMap.setInt(root, "nextInputID", _nextInputID)
    JMap.setObj(root, "inputs", entries)

    Int i = 0

    while i < _inputCount

        Int entry = JMap.object()

        if entry <= 0
            JValue.release(root)
            return False
        endif

        JMap.setStr(entry, "name", _inputNames[i])
        JMap.setStr(entry, "namespace", _inputNamespaces[i])
        JMap.setInt(entry, "primaryKey", _primaryKeys[i])
        JMap.setInt(entry, "secondaryKey", _secondaryKeys[i])
        JMap.setInt(entry, "enabled", _inputEnabled[i] as Int)
        JMap.setInt(entry, "mode", _inputModes[i])
        JMap.setInt(entry, "invert", _inputInverted[i] as Int)

        JArray.addObj(entries, entry)

        i += 1

    endwhile

    String stagingPath = GetConfigurationPath() + ".pending"
    JValue.writeToFile(root, stagingPath)

    Int verified = JValue.readFromFile(stagingPath)
    Bool success = False

    if verified > 0 && JValue.isMap(verified)

        Int verifiedEntries = JMap.getObj(verified, "inputs")

        if JValue.isArray(verifiedEntries)

            success = JArray.count(verifiedEntries) == _inputCount
            success = success && JMap.getInt(verified, "nextInputID") == _nextInputID

            i = 0

            while success && i < _inputCount

                Int saved = JArray.getObj(verifiedEntries, i)

                success = JMap.getStr(saved, "name") == _inputNames[i]
                success = success && JMap.getStr(saved, "namespace") == _inputNamespaces[i]
                success = success && JMap.getInt(saved, "primaryKey") == _primaryKeys[i]
                success = success && JMap.getInt(saved, "secondaryKey") == _secondaryKeys[i]
                success = success && JMap.getInt(saved, "enabled") == (_inputEnabled[i] as Int)
                success = success && JMap.getInt(saved, "mode", -1) == _inputModes[i]
                success = success && JMap.getInt(saved, "invert", -1) == (_inputInverted[i] as Int)

                i += 1

            endwhile

        endif

    endif

    if success
        JValue.writeToFile(root, GetConfigurationPath())
    endif

    JValue.release(root)

    return success

EndFunction

Bool Function LoadKeyConfiguration()

    EnsureKeyStorage()

    Int root = JValue.readFromFile(GetConfigurationPath())

    if root <= 0 || !JValue.isMap(root)
        return False
    endif

    Int entries = JMap.getObj(root, "inputs")

    if !JValue.isArray(entries)
        return False
    endif

    Int count = JArray.count(entries)
    Int nextID = JMap.getInt(root, "nextInputID", -1)

    if count < 0 || count > 64 || nextID < 1
        return False
    endif

    String[] names = new String[64]
    String[] namespaces = new String[64]
    Int[] primary = new Int[64]
    Int[] secondary = new Int[64]
    Bool[] enabled = new Bool[64]
    Int[] modes = new Int[64]
    Bool[] inverted = new Bool[64]

    Int i = 0

    while i < count

        Int entry = JArray.getObj(entries, i)

        if !JValue.isMap(entry)
            return False
        endif

        names[i] = JMap.getStr(entry, "name")
        namespaces[i] = JMap.getStr(entry, "namespace")
        primary[i] = JMap.getInt(entry, "primaryKey", -1)
        secondary[i] = JMap.getInt(entry, "secondaryKey", -1)

        Int enabledValue = JMap.getInt(entry, "enabled", -1)

        if enabledValue < 0 || enabledValue > 1
            return False
        endif

        enabled[i] = enabledValue == 1
        modes[i] = JMap.getInt(entry, "mode", 0)
        Int invertValue = JMap.getInt(entry, "invert", 0)
        if modes[i] < 0 || modes[i] > 1 || invertValue < 0 || invertValue > 1
            return False
        endif
        inverted[i] = invertValue == 1

        if !ValidateKeyInput(names[i], primary[i], secondary[i])
            return False
        endif

        if StringUtil.Find(namespaces[i], "psf.keys.") != 0
            return False
        endif

        Int inputID = StringUtil.Substring(namespaces[i], 9) as Int

        if inputID < 1 || inputID >= nextID
            return False
        endif

        if namespaces[i] != ("psf.keys." + inputID)
            return False
        endif

        Int j = 0

        while j < i

            if namespaces[j] == namespaces[i]
                return False
            endif

            j += 1

        endwhile

        i += 1

    endwhile

    UnregisterForAllKeys()

    i = 0

    while i < _inputCount

        if _inputValues[i]
            PublishKeyState(i, False)
        endif

        i += 1

    endwhile

    _inputNames = names
    _inputNamespaces = namespaces
    _primaryKeys = primary
    _secondaryKeys = secondary
    _inputEnabled = enabled
    _inputModes = modes
    _inputInverted = inverted
    _inputHeld = new Bool[64]
    _inputToggleValues = new Bool[64]
    _inputValues = new Bool[64]

    _inputCount = count
    _nextInputID = nextID
    _keyConfigurationReady = True

    return True

EndFunction

Int Function CreateKeyInput(String asName, Int aiPrimary, Int aiSecondary = -1, Int aiMode = 0, Bool abInvert = False)

    if !_keyConfigurationReady || !IsInitialized()
        return -1
    endif

    if _inputCount >= 64 || _nextInputID >= 2147483647
        return -1
    endif

    if !ValidateKeyInput(asName, aiPrimary, aiSecondary) || aiMode < 0 || aiMode > 1
        return -1
    endif

    EnsureKeyStorage()
    Int slot = _inputCount
    Int inputID = _nextInputID

    _inputNames[slot] = asName
    _inputNamespaces[slot] = "psf.keys." + inputID

    if _inputNames[slot] == "" || _inputNamespaces[slot] != ("psf.keys." + inputID)
        return -1
    endif
    _inputModes[slot] = aiMode
    _inputInverted[slot] = abInvert
    _inputHeld[slot] = False
    _inputToggleValues[slot] = False
    _primaryKeys[slot] = aiPrimary
    _secondaryKeys[slot] = aiSecondary
    _inputValues[slot] = False
    _inputEnabled[slot] = True

    _inputCount += 1
    _nextInputID += 1

    if !SaveKeyConfiguration()

        _inputCount -= 1
        _nextInputID -= 1

        return -1

    endif

    PSFAdapterManager manager = ServiceHub.GetAdapterManager()

    if manager != None
        manager.RefreshAdapterStates(Self)
    endif

    ResetOneKey(slot)
    RebuildKeyRegistrations()

    return inputID

EndFunction


; KEY INPUT RUNTIME RESET

Function ResetKeyRuntime()
    if !IsInitialized()
        return
    endif
    UnregisterForAllKeys()
    EnsureKeyStorage()
    if JContainers.fileExistsAtPath(GetConfigurationPath())
        if !LoadKeyConfiguration()
            _keyConfigurationReady = False
        endif
    endif
    if _keyConfigurationReady
        PSFAdapterManager manager = ServiceHub.GetAdapterManager()
        if manager != None
            manager.RefreshAdapterStates(Self)
        endif
    endif
    Int i = 0
    while i < _inputCount
        ResetOneKey(i)
        i += 1
    endwhile
    if _keyConfigurationReady
        RebuildKeyRegistrations()
    endif
EndFunction

Int Function GetKeyInputMode(Int aiIndex)
    EnsureKeyStorage()
    if aiIndex < 0 || aiIndex >= _inputCount
        return 0
    endif
    return _inputModes[aiIndex]
EndFunction

Bool Function IsKeyInputInverted(Int aiIndex)
    EnsureKeyStorage()
    if aiIndex < 0 || aiIndex >= _inputCount
        return False
    endif
    return _inputInverted[aiIndex]
EndFunction

Function ResetOneKey(Int aiIndex)
    _inputHeld[aiIndex] = False
    _inputToggleValues[aiIndex] = False
    PublishKeyState(aiIndex, _keyConfigurationReady && _inputEnabled[aiIndex] && _inputInverted[aiIndex])
EndFunction
