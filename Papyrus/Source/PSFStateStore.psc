
Scriptname PSFStateStore extends Quest

;==============================================================================
; Player State Framework (PSF)
;------------------------------------------------------------------------------
; Script:
;     PSFStateStore.psc
;
; Purpose:
;     Runtime storage for PSF state values.
;
; Responsibilities:
;     • Store current state values
;     • Store previous state values
;     • Track state transitions
;     • Track change timestamps
;     • Store numeric state values
;     • Provide runtime state queries
;     • Provide transition information for future Rule Engine
;
; Version:
;     1.5.0
;
; Changes:
;     • Added defensive boolean storage initialization
;     • Boolean storage now uses explicit initialization tracking
;     • Numeric storage retains defensive initialization
;     • Prevents boolean storage from being accessed before initialization
;
;==============================================================================


;==============================================================================
; BOOLEAN STATE STORAGE
;==============================================================================

Int[] _stateIDs

Bool[] _currentValues

Bool[] _previousValues

Float[] _changeTimes

Int _stateCount = 0

Bool _booleanStorageInitialized = False


;==============================================================================
; LAST BOOLEAN TRANSITION TRACKING
;==============================================================================

Int _lastChangedStateID = -1

Bool _lastOldValue = False

Bool _lastNewValue = False

Float _lastChangeTime = 0.0


;==============================================================================
; NUMERIC STATE STORAGE
;==============================================================================

String[] _numericNamespaces

Float[] _numericValues

Float[] _numericOldValues

String _numericChangeSession = ""
Bool[] _numericSampledThisSession

Int _numericStateCount = 0

Bool _numericStorageInitialized = False


;==============================================================================
; REFERENCES
;==============================================================================

PSFServiceHub Property ServiceHub Auto


;==============================================================================
; LIFECYCLE
;==============================================================================

Event OnInit()

    ;----------------------------------------------------------------------
    ; Boolean state storage
    ;----------------------------------------------------------------------

    EnsureBooleanStorage()


    ;----------------------------------------------------------------------
    ; Numeric state storage
    ;----------------------------------------------------------------------

    EnsureNumericStorage()


    Debug.Trace("[PSF] State Store initialized.")

    Debug.Trace("[PSF] Boolean State Storage initialized.")

    Debug.Trace("[PSF] Numeric State Storage initialized.")

EndEvent


;==============================================================================
; BOOLEAN STORAGE VALIDATION
;==============================================================================

Bool Function EnsureBooleanStorage()

    ;----------------------------------------------------------------------
    ; Boolean storage already initialized
    ;----------------------------------------------------------------------

    if _booleanStorageInitialized

        return True

    endif


    ;----------------------------------------------------------------------
    ; Initialize boolean storage
    ;----------------------------------------------------------------------

    Debug.Trace("[PSF] Initializing boolean state storage.")


    _stateIDs = new Int[128]

    _currentValues = new Bool[128]

    _previousValues = new Bool[128]

    _changeTimes = new Float[128]

    _stateCount = 0


    _booleanStorageInitialized = True


    Debug.Trace("[PSF] Boolean State Storage initialized.")

    return True

EndFunction


;==============================================================================
; REGISTER BOOLEAN STATE
;==============================================================================

Function RegisterState(Int aiStateID)

    if aiStateID <= 0

        return

    endif


    ;----------------------------------------------------------------------
    ; Ensure storage exists
    ;----------------------------------------------------------------------

    if !EnsureBooleanStorage()

        Debug.Trace("[PSF] ERROR: Boolean state storage unavailable.")

        return

    endif


    ;----------------------------------------------------------------------
    ; Capacity
    ;----------------------------------------------------------------------

    if _stateCount >= _stateIDs.Length

        Debug.Trace("[PSF] State Store capacity reached.")

        return

    endif


    ;----------------------------------------------------------------------
    ; Check whether state already exists
    ;----------------------------------------------------------------------

    Int index = FindIndex(aiStateID)


    if index != -1

        return

    endif


    ;----------------------------------------------------------------------
    ; Register state
    ;----------------------------------------------------------------------

    _stateIDs[_stateCount] = aiStateID

    _currentValues[_stateCount] = False

    _previousValues[_stateCount] = False

    _changeTimes[_stateCount] = Utility.GetCurrentGameTime()


    _stateCount += 1


    Debug.Trace("[PSF] State Store registered ID: " + aiStateID)

EndFunction


;==============================================================================
; UPDATE BOOLEAN STATE
;==============================================================================

Function SetState(Int aiStateID, Bool abValue)

    ;----------------------------------------------------------------------
    ; Ensure storage exists
    ;----------------------------------------------------------------------

    if !EnsureBooleanStorage()

        Debug.Trace("[PSF] ERROR: Boolean state storage unavailable.")

        return

    endif


    ;----------------------------------------------------------------------
    ; Locate state
    ;----------------------------------------------------------------------

    Int index = FindIndex(aiStateID)


    ;----------------------------------------------------------------------
    ; Automatically register unknown state
    ;----------------------------------------------------------------------

    if index == -1

        RegisterState(aiStateID)

        index = FindIndex(aiStateID)

    endif


    if index == -1

        return

    endif


    ;----------------------------------------------------------------------
    ; No state change
    ;----------------------------------------------------------------------

    if _currentValues[index] == abValue

        return

    endif


    ;----------------------------------------------------------------------
    ; Store transition
    ;----------------------------------------------------------------------

    _previousValues[index] = _currentValues[index]

    _currentValues[index] = abValue

    _changeTimes[index] = Utility.GetCurrentGameTime()


    ;----------------------------------------------------------------------
    ; Store last transition
    ;----------------------------------------------------------------------

    _lastChangedStateID = aiStateID

    _lastOldValue = _previousValues[index]

    _lastNewValue = abValue

    _lastChangeTime = _changeTimes[index]


    Debug.Trace("[PSF] State changed ID=" + aiStateID + \
        " Old=" + _previousValues[index] + \
        " New=" + abValue)


    ;----------------------------------------------------------------------
    ; Notify Event Bus
    ;----------------------------------------------------------------------

    if ServiceHub != None

        PSFEventBus bus = ServiceHub.GetEventBus()


        if bus != None

            bus.NotifyStateChanged( \
                aiStateID, \
                _previousValues[index], \
                abValue)

        else

            Debug.Trace("[PSF] ERROR: Event Bus unavailable.")

        endif

    else

        Debug.Trace("[PSF] ERROR: Service Hub unavailable.")

    endif

EndFunction


;==============================================================================
; CLEAR BOOLEAN STATE
;==============================================================================

Function ClearState(Int aiStateID)

    Int index = FindIndex(aiStateID)


    if index == -1

        Debug.Trace("[PSF] ClearState: State not registered ID=" + aiStateID)

        return

    endif


    if !_currentValues[index]

        return

    endif


    ; Use SetState so transition tracking and EventBus remain consistent

    SetState(aiStateID, False)

EndFunction


;==============================================================================
; READ BOOLEAN STATE
;==============================================================================

Bool Function GetCurrentState(Int aiStateID)

    if !EnsureBooleanStorage()

        return False

    endif


    Int index = FindIndex(aiStateID)


    if index == -1

        return False

    endif


    return _currentValues[index]

EndFunction


Bool Function GetPreviousState(Int aiStateID)

    if !EnsureBooleanStorage()

        return False

    endif


    Int index = FindIndex(aiStateID)


    if index == -1

        return False

    endif


    return _previousValues[index]

EndFunction


Float Function GetLastChanged(Int aiStateID)

    if !EnsureBooleanStorage()

        return 0.0

    endif


    Int index = FindIndex(aiStateID)


    if index == -1

        return 0.0

    endif


    return _changeTimes[index]

EndFunction


;==============================================================================
; BOOLEAN STATE QUERIES
;==============================================================================

Bool Function IsStateActive(Int aiStateID)

    return GetCurrentState(aiStateID)

EndFunction


Bool Function HasStateChanged(Int aiStateID)

    if _lastChangedStateID == aiStateID

        return True

    endif


    return False

EndFunction


;==============================================================================
; LAST BOOLEAN TRANSITION INFORMATION
;==============================================================================

Int Function GetLastChangedStateID()

    return _lastChangedStateID

EndFunction


Bool Function GetLastOldValue()

    return _lastOldValue

EndFunction


Bool Function GetLastNewValue()

    return _lastNewValue

EndFunction


Float Function GetLastChangeTime()

    return _lastChangeTime

EndFunction


;==============================================================================
; BOOLEAN STATE INFORMATION
;==============================================================================

Int Function GetStateCount()

    return _stateCount

EndFunction


;==============================================================================
; BOOLEAN STATE DIAGNOSTICS
;==============================================================================

Function DumpStates()

    if !EnsureBooleanStorage()

        Debug.Trace("[PSF] ERROR: Boolean state storage unavailable.")

        return

    endif


    Debug.Trace("[PSF] State Store Dump")

    Debug.Trace("[PSF] Registered States: " + _stateCount)


    Int i = 0


    While i < _stateCount

        Debug.Trace("[PSF] ID=" + _stateIDs[i] + \
            " Current=" + _currentValues[i] + \
            " Previous=" + _previousValues[i])

        i += 1

    EndWhile


    Debug.Trace("[PSF] Last Changed State ID: " + _lastChangedStateID)

EndFunction


;==============================================================================
; INTERNAL BOOLEAN STORAGE
;==============================================================================

Int Function FindIndex(Int aiStateID)

    if !EnsureBooleanStorage()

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


;==============================================================================
; NUMERIC STORAGE VALIDATION
;==============================================================================

Bool Function EnsureNumericStorage()

    ;----------------------------------------------------------------------
    ; Numeric storage already initialized
    ;----------------------------------------------------------------------

    if _numericStorageInitialized

        return True

    endif


    ;----------------------------------------------------------------------
    ; Initialize numeric storage
    ;----------------------------------------------------------------------

    Debug.Trace("[PSF] Initializing numeric state storage.")


    _numericNamespaces = new String[128]

    _numericValues = new Float[128]

    _numericOldValues = new Float[128]
    _numericSampledThisSession = new Bool[128]
    _numericChangeSession = ""

    _numericStateCount = 0


    _numericStorageInitialized = True


    Debug.Trace("[PSF] Numeric State Storage initialized.")

    return True

EndFunction


;==============================================================================
; SET NUMERIC STATE
;==============================================================================

Function SetNumericState(String asNamespace, Float afValue)

    ;----------------------------------------------------------------------
    ; Validate namespace
    ;----------------------------------------------------------------------

    if asNamespace == ""

        Debug.Trace("[PSF] Numeric State ERROR: Empty namespace.")

        return

    endif


    ;----------------------------------------------------------------------
    ; Ensure storage exists
    ;----------------------------------------------------------------------

    if !EnsureNumericStorage()

        Debug.Trace("[PSF] Numeric State ERROR: Storage unavailable.")

        return

    endif


    ;----------------------------------------------------------------------
    ; Look for existing state
    ;----------------------------------------------------------------------

    ; First sample of a namespace in a runtime session establishes a baseline.
    ; Ordinary threshold rules still receive the original old/new values.
    String changeSession = PSFAPIExecutionManager.GetRuntimeSessionID()
    if _numericChangeSession != changeSession || !_numericSampledThisSession || _numericSampledThisSession.Length != 128
        _numericSampledThisSession = new Bool[128]
        _numericChangeSession = changeSession
    endif
    Int i = 0


    While i < _numericStateCount

        if _numericNamespaces[i] == asNamespace

            Bool baselineSample = !_numericSampledThisSession[i] || changeSession == ""
            _numericSampledThisSession[i] = changeSession != ""
            Float oldValue = _numericValues[i]


            ;--------------------------------------------------------------
            ; No change
            ;--------------------------------------------------------------

            if oldValue == afValue

                return

            endif


            ;--------------------------------------------------------------
            ; Store transition
            ;--------------------------------------------------------------

            _numericOldValues[i] = oldValue

            _numericValues[i] = afValue


            Debug.Trace("[PSF] Numeric State Changed: Namespace=" + asNamespace + " Old=" + oldValue + " New=" + afValue)


            ;--------------------------------------------------------------
            ; Notify EventBus
            ;--------------------------------------------------------------

            if ServiceHub != None

                PSFEventBus bus = ServiceHub.GetEventBus()


                if bus != None

                    bus.NotifyNumericStateTransition( \
                        asNamespace, \
                        oldValue, \
                        afValue, \
                        baselineSample)

                else

                    Debug.Trace( \
                        "[PSF] Numeric State ERROR: Event Bus unavailable.")

                endif

            else

                Debug.Trace( \
                    "[PSF] Numeric State ERROR: Service Hub unavailable.")

            endif


            return

        endif


        i += 1

    EndWhile


    ;----------------------------------------------------------------------
    ; Check capacity
    ;----------------------------------------------------------------------

    if _numericStateCount >= _numericNamespaces.Length

        Debug.Trace("[PSF] Numeric State capacity reached.")

        return

    endif


    ;----------------------------------------------------------------------
    ; Register new numeric state
    ;----------------------------------------------------------------------

    _numericNamespaces[_numericStateCount] = asNamespace

    _numericValues[_numericStateCount] = afValue

    _numericOldValues[_numericStateCount] = afValue
    _numericSampledThisSession[_numericStateCount] = changeSession != ""


    _numericStateCount += 1


    Debug.Trace("[PSF] Numeric State Registered")

    Debug.Trace("[PSF] Namespace = " + asNamespace)

    Debug.Trace("[PSF] Value = " + afValue)

EndFunction


;==============================================================================
; GET NUMERIC STATE
;==============================================================================

Float Function GetNumericState(String asNamespace)

    if !EnsureNumericStorage()

        return 0.0

    endif


    Int i = 0


    While i < _numericStateCount

        if _numericNamespaces[i] == asNamespace

            return _numericValues[i]

        endif


        i += 1

    EndWhile


    return 0.0

EndFunction


;==============================================================================
; GET PREVIOUS NUMERIC STATE
;==============================================================================

Float Function GetPreviousNumericState(String asNamespace)

    if !EnsureNumericStorage()

        return 0.0

    endif


    Int i = 0


    While i < _numericStateCount

        if _numericNamespaces[i] == asNamespace

            return _numericOldValues[i]

        endif


        i += 1

    EndWhile


    return 0.0

EndFunction


;==============================================================================
; CHECK NUMERIC STATE EXISTENCE
;==============================================================================

Bool Function HasNumericState(String asNamespace)

    if !EnsureNumericStorage()

        return False

    endif


    Int i = 0


    While i < _numericStateCount

        if _numericNamespaces[i] == asNamespace

            return True

        endif


        i += 1

    EndWhile


    return False

EndFunction


;==============================================================================
; NUMERIC STATE COUNT
;==============================================================================

Int Function GetNumericStateCount()

    return _numericStateCount

EndFunction


;==============================================================================
; NUMERIC STATE NAMESPACE
;==============================================================================

String Function GetNumericStateNamespace(Int aiIndex)

    if !EnsureNumericStorage()

        return ""

    endif


    if aiIndex < 0 || aiIndex >= _numericStateCount

        return ""

    endif


    return _numericNamespaces[aiIndex]

EndFunction


;==============================================================================
; END OF FILE
;==============================================================================

