
Scriptname PSFAPIDefinitionManager extends Quest

;==============================================================================
; Player State Framework
;------------------------------------------------------------------------------
; PSF API Definition Manager
;
; Provides the player-facing definitions for APIs that PSF currently supports
; directly through the API Rule Builder.
;
; This manager does NOT:
;
;     - Execute API functions
;     - Create rules
;     - Evaluate rules
;     - Execute actions
;     - Modify the API catalogue
;
; PSFAPIManager:
;     Reads the complete API catalogue.
;
; PSFAPIDefinitionManager:
;     Defines supported player-facing APIs.
;
; PSFAPIExecutionManager:
;     Executes supported API calls.
;
; PSFAdapter:
;     Provides an extension path for APIs not directly supported by PSF.
;
;==============================================================================


;==============================================================================
; SERVICE HUB
;==============================================================================

PSFServiceHub Property ServiceHub Auto


;==============================================================================
; RUNTIME
;==============================================================================

PSFAPIManager _apiManager
Bool _initialized = False


;==============================================================================
; LIFECYCLE
;==============================================================================

Event OnInit()

    Debug.Trace("[PSF API DEF] Starting.")

    RegisterForSingleUpdate(1.0)

EndEvent


;==============================================================================
; UPDATE
;==============================================================================

Event OnUpdate()

    if !_initialized

        Initialize()

    endif

EndEvent


;==============================================================================
; INITIALIZE
;==============================================================================

Function Initialize()

    if _initialized

        return

    endif


    Debug.Trace("[PSF API DEF] Initialize().")


    if ServiceHub == None

        Debug.Trace("[PSF API DEF] ServiceHub unavailable.")

        RegisterForSingleUpdate(1.0)

        return

    endif


    if !ServiceHub.IsInitialized()

        Debug.Trace("[PSF API DEF] ServiceHub not initialized.")

        RegisterForSingleUpdate(1.0)

        return

    endif


    _apiManager = ServiceHub.GetAPIManager()


    if _apiManager == None

        Debug.Trace("[PSF API DEF] API Manager unavailable.")

        RegisterForSingleUpdate(1.0)

        return

    endif


    if !_apiManager.IsReady()

        Debug.Trace("[PSF API DEF] API Manager not ready.")

        RegisterForSingleUpdate(1.0)

        return

    endif


    _initialized = True


    Debug.Trace("[PSF API DEF] API Definition Manager initialized.")
    DumpDefinitions()

EndFunction


;==============================================================================
; STATUS
;==============================================================================

Bool Function IsInitialized()

    return _initialized

EndFunction


;==============================================================================
; GET API MANAGER
;==============================================================================

PSFAPIManager Function GetAPIManager()

    return _apiManager

EndFunction


;==============================================================================
; DEFINITION COUNT
;==============================================================================

Int Function GetDefinitionCount()

    return 3

EndFunction


;==============================================================================
; DEFINITION ID
;==============================================================================

Int Function GetDefinitionIDByIndex(Int aiIndex)

    if aiIndex == 0

        return 0

    elseif aiIndex == 1

        return 1

    elseif aiIndex == 2

        return 2

    endif


    return -1

EndFunction


;==============================================================================
; DEFINITION NAME
;==============================================================================

String Function GetDefinitionName(Int aiDefinitionID)

    if aiDefinitionID == 0

        return "Actor Value"

    elseif aiDefinitionID == 1

        return "Spell Count"

    elseif aiDefinitionID == 2

        return "Weapon Drawn"

    endif


    return ""

EndFunction


;==============================================================================
; DISPLAY NAME
;==============================================================================

String Function GetDisplayName(Int aiDefinitionID)

    return GetDefinitionName(aiDefinitionID)

EndFunction


;==============================================================================
; CATEGORY
;==============================================================================

String Function GetCategory(Int aiDefinitionID)

    if aiDefinitionID == 0

        return "Actor"

    elseif aiDefinitionID == 1

        return "Actor"

    elseif aiDefinitionID == 2

        return "Actor"

    endif


    return ""

EndFunction


;==============================================================================
; TARGET TYPE
;==============================================================================

String Function GetTargetType(Int aiDefinitionID)

    if aiDefinitionID == 0

        return "Player"

    elseif aiDefinitionID == 1

        return "Player"

    elseif aiDefinitionID == 2

        return "Player"

    endif


    return ""

EndFunction


;==============================================================================
; SCRIPT NAME
;==============================================================================

String Function GetScriptName(Int aiDefinitionID)

    if aiDefinitionID == 0

        return "Actor"

    elseif aiDefinitionID == 1

        return "Actor"

    elseif aiDefinitionID == 2

        return "Actor"

    endif


    return ""

EndFunction


;==============================================================================
; FUNCTION NAME
;==============================================================================

String Function GetFunctionName(Int aiDefinitionID)

    if aiDefinitionID == 0

        return "GetActorValue"

    elseif aiDefinitionID == 1

        return "GetSpellCount"

    elseif aiDefinitionID == 2

        return "IsWeaponDrawn"

    endif


    return ""

EndFunction


;==============================================================================
; RETURN TYPE
;==============================================================================

String Function GetReturnType(Int aiDefinitionID)

    if aiDefinitionID == 0

        return "Float"

    elseif aiDefinitionID == 1

        return "Int"

    elseif aiDefinitionID == 2

        return "Bool"

    endif


    return ""

EndFunction


;==============================================================================
; RULE TYPE
;
; 0 = Boolean
; 1 = Numeric
;==============================================================================

Int Function GetRuleType(Int aiDefinitionID)

    if aiDefinitionID == 0

        return 1

    elseif aiDefinitionID == 1

        return 1

    elseif aiDefinitionID == 2

        return 0

    endif


    return -1

EndFunction


;==============================================================================
; PARAMETER COUNT
;==============================================================================

Int Function GetParameterCount(Int aiDefinitionID)

    if aiDefinitionID == 0

        return 1

    elseif aiDefinitionID == 1

        return 0

    elseif aiDefinitionID == 2

        return 0

    endif


    return -1

EndFunction


;==============================================================================
; PARAMETER NAME
;==============================================================================

String Function GetParameterName( \
    Int aiDefinitionID, \
    Int aiParameterIndex)

    if aiDefinitionID == 0

        if aiParameterIndex == 0

            return "Actor Value"

        endif

    endif


    return ""

EndFunction


;==============================================================================
; PARAMETER TYPE
;==============================================================================

String Function GetParameterType( \
    Int aiDefinitionID, \
    Int aiParameterIndex)

    if aiDefinitionID == 0

        if aiParameterIndex == 0

            return "String"

        endif

    endif


    return ""

EndFunction


;==============================================================================
; PARAMETER DEFAULT
;==============================================================================

String Function GetParameterDefault( \
    Int aiDefinitionID, \
    Int aiParameterIndex)

    if aiDefinitionID == 0

        if aiParameterIndex == 0

            return ""

        endif

    endif


    return ""

EndFunction


;==============================================================================
; VALID DEFINITION
;==============================================================================

Bool Function IsValidDefinition(Int aiDefinitionID)

    if aiDefinitionID >= 0 && aiDefinitionID < 3

        return True

    endif


    return False

EndFunction


;==============================================================================
; BOOLEAN RESULT
;==============================================================================

Bool Function CanReturnBoolean(Int aiDefinitionID)

    if GetRuleType(aiDefinitionID) == 0

        return True

    endif


    return False

EndFunction


;==============================================================================
; NUMERIC RESULT
;==============================================================================

Bool Function CanReturnNumeric(Int aiDefinitionID)

    if GetRuleType(aiDefinitionID) == 1

        return True

    endif


    return False

EndFunction


;==============================================================================
; PARAMETERS
;==============================================================================

Bool Function RequiresParameters(Int aiDefinitionID)

    if GetParameterCount(aiDefinitionID) > 0

        return True

    endif


    return False

EndFunction


;==============================================================================
; RESOLVE CATALOGUE FUNCTION
;==============================================================================
Int Function GetCatalogueFunction(Int aiDefinitionID)

    Int scriptObject = 0
    Int functionObject = 0

    if !_initialized
        return 0
    endif

    if _apiManager == None
        return 0
    endif

    if GetScriptName(aiDefinitionID) == ""
        return 0
    endif

    if GetFunctionName(aiDefinitionID) == ""
        return 0
    endif

    scriptObject = _apiManager.FindScript( \
        GetScriptName(aiDefinitionID))

    if scriptObject <= 0
        Debug.Trace( \
            "[PSF API DEF] Script not found: " + \
            GetScriptName(aiDefinitionID))
        return 0
    endif

    functionObject = _apiManager.FindFunction( \
        scriptObject, \
        GetFunctionName(aiDefinitionID))

    if functionObject <= 0
        Debug.Trace( \
            "[PSF API DEF] Function not found: " + \
            GetScriptName(aiDefinitionID) + "." + \
            GetFunctionName(aiDefinitionID))
        return 0
    endif

    return functionObject

EndFunction

;==============================================================================
; VERIFY DEFINITION
;==============================================================================

Bool Function VerifyDefinition(Int aiDefinitionID)

    Int functionObject = 0


    if !_initialized

        return False

    endif


    if !IsValidDefinition(aiDefinitionID)

        return False

    endif


    functionObject = \
        GetCatalogueFunction(aiDefinitionID)


    if functionObject <= 0

        return False

    endif


    Debug.Trace( \
        "[PSF API DEF] Verified: " + \
        GetScriptName(aiDefinitionID) + "." + \
        GetFunctionName(aiDefinitionID))


    Debug.Trace( \
        "[PSF API DEF] Return Type = " + \
        GetReturnType(aiDefinitionID))


    Debug.Trace( \
        "[PSF API DEF] Declaration = " + \
        _apiManager.GetFunctionDeclaration(functionObject))


    return True

EndFunction


;==============================================================================
; DIAGNOSTICS
;==============================================================================

Function DumpDefinitions()

    Int count = 0
    Int i = 0
    Int definitionID = -1


    Debug.Trace( \
        "[PSF API DEF] =======================================")


    Debug.Trace( \
        "[PSF API DEF] DEFINITION DUMP")


    Debug.Trace( \
        "[PSF API DEF] =======================================")


    count = GetDefinitionCount()


    While i < count

        definitionID = \
            GetDefinitionIDByIndex(i)


        Debug.Trace( \
            "[PSF API DEF] Definition[" + \
            i + "]")


        Debug.Trace( \
            "[PSF API DEF] ID = " + \
            definitionID)


        Debug.Trace( \
            "[PSF API DEF] Name = " + \
            GetDefinitionName(definitionID))


        Debug.Trace( \
            "[PSF API DEF] Category = " + \
            GetCategory(definitionID))


        Debug.Trace( \
            "[PSF API DEF] Target = " + \
            GetTargetType(definitionID))


        Debug.Trace( \
            "[PSF API DEF] Script = " + \
            GetScriptName(definitionID))


        Debug.Trace( \
            "[PSF API DEF] Function = " + \
            GetFunctionName(definitionID))


        Debug.Trace( \
            "[PSF API DEF] Return Type = " + \
            GetReturnType(definitionID))


        Debug.Trace( \
            "[PSF API DEF] Rule Type = " + \
            GetRuleType(definitionID))


        Debug.Trace( \
            "[PSF API DEF] Parameters = " + \
            GetParameterCount(definitionID))


        if _initialized

            VerifyDefinition(definitionID)

        endif


        i += 1

    EndWhile


    Debug.Trace( \
        "[PSF API DEF] =======================================")

EndFunction

