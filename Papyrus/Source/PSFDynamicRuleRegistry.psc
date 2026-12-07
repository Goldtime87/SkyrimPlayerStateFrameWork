Scriptname PSFDynamicRuleRegistry extends Quest


;==============================================================================
; PSF Dynamic Rule Registry
;
; Purpose:
;     Stores external mod rule registrations.
;
;==============================================================================


;==============================================================================
; STORAGE
;==============================================================================

String[] _stateNamespaces

Bool[] _requiredValues

Int[] _actionIDs


Int _count = 0

Bool _initialized = False



;==============================================================================
; LIFECYCLE
;==============================================================================

Event OnInit()

    Initialize()

EndEvent



Function Initialize()

    if _initialized

        return

    endif


    _stateNamespaces = new String[128]

    _requiredValues = new Bool[128]

    _actionIDs = new Int[128]


    _count = 0


    _initialized = True


    Debug.Trace("[PSF] Dynamic Rule Registry initialized.")

EndFunction



;==============================================================================
; REGISTRATION
;==============================================================================

Bool Function RegisterRule(String asStateNamespace, Bool abRequiredValue, Int aiActionID)


    if !_initialized

        Initialize()

    endif



    if _count >= 128

        Debug.Trace("[PSF] Dynamic Rule Registry full.")

        return False

    endif



    _stateNamespaces[_count] = asStateNamespace

    _requiredValues[_count] = abRequiredValue

    _actionIDs[_count] = aiActionID



    Debug.Trace("[PSF] Dynamic Rule Added")

    Debug.Trace("[PSF] State: " + asStateNamespace)

    Debug.Trace("[PSF] Value: " + abRequiredValue)

    Debug.Trace("[PSF] Action: " + aiActionID)



    _count += 1


    return True


EndFunction



;==============================================================================
; LOOKUP
;==============================================================================

Int Function GetCount()

    return _count

EndFunction



String Function GetStateNamespace(Int aiIndex)


    if aiIndex < 0 || aiIndex >= _count

        return ""

    endif


    return _stateNamespaces[aiIndex]


EndFunction



Bool Function GetRequiredValue(Int aiIndex)


    if aiIndex < 0 || aiIndex >= _count

        return False

    endif


    return _requiredValues[aiIndex]


EndFunction



Int Function GetActionID(Int aiIndex)


    if aiIndex < 0 || aiIndex >= _count

        return -1

    endif


    return _actionIDs[aiIndex]


EndFunction



;==============================================================================
; DEBUG
;==============================================================================

Function DumpRules()


    Debug.Trace("[PSF] Dynamic Rule Registry Dump")

    Debug.Trace("[PSF] Count: " + _count)



    Int i = 0


    While i < _count


        Debug.Trace("[PSF] Rule [" + i + "]")

        Debug.Trace("[PSF] State: " + _stateNamespaces[i])

        Debug.Trace("[PSF] Value: " + _requiredValues[i])

        Debug.Trace("[PSF] Action: " + _actionIDs[i])


        i += 1


    EndWhile


EndFunction