Scriptname PSFDynamicRule extends PSFRuleBase

;==============================================================================
; Player State Framework (PSF)
;------------------------------------------------------------------------------
; Script:
;     PSFDynamicRule.psc
;
; Purpose:
;     Configurable dynamic rule.
;
; Allows modders to create rules without writing new scripts.
;
;==============================================================================


;==============================================================================
; CONFIGURATION PROPERTIES
;==============================================================================

String Property RuleName Auto

String Property StateNamespace Auto

Bool Property RequiredValue Auto

Int Property ActionID Auto 

;==============================================================================
; CONFIGURATION
;==============================================================================

Function Configure(String asRuleName, String asStateNamespace, Bool abRequiredValue, Int aiActionID)

    RuleName = asRuleName

    StateNamespace = asStateNamespace

    RequiredValue = abRequiredValue

    ActionID = aiActionID


    Debug.Trace("[PSF] Dynamic Rule Configured")
    Debug.Trace("[PSF] Name: " + RuleName)
    Debug.Trace("[PSF] State: " + StateNamespace)
    Debug.Trace("[PSF] Required: " + RequiredValue)
    Debug.Trace("[PSF] Action: " + ActionID)

EndFunction

;==============================================================================
; PRIVATE
;==============================================================================

Int _stateID = -1

Bool _resolved = False



;==============================================================================
; INFORMATION
;==============================================================================

String Function GetRuleName()

    if RuleName == ""

        return "Unnamed Dynamic Rule"

    endif

    return RuleName

EndFunction



;==============================================================================
; INITIALIZATION
;==============================================================================

Function Initialize(PSFServiceHub akServiceHub)

    Parent.Initialize(akServiceHub)


    ResolveState()


EndFunction



;==============================================================================
; STATE RESOLUTION
;==============================================================================

Function ResolveState()


    PSFRegistry registry = GetRegistry()


    if registry == None

        Debug.Trace("[PSF] Dynamic Rule: Registry unavailable.")

        return

    endif



    if StateNamespace == ""

        Debug.Trace("[PSF] Dynamic Rule has no State Namespace.")

        return

    endif



    _stateID = registry.GetStateID(StateNamespace)



    if _stateID == -1

        Debug.Trace("[PSF] Dynamic Rule could not resolve state: " + StateNamespace)

        return

    endif



    _resolved = True



    Debug.Trace("[PSF] Dynamic Rule resolved.")

    Debug.Trace("[PSF] Name: " + GetRuleName())

    Debug.Trace("[PSF] Namespace: " + StateNamespace)

    Debug.Trace("[PSF] State ID: " + _stateID)


EndFunction



;==============================================================================
; EVALUATION
;==============================================================================

Bool Function Evaluate()


    if !_resolved

        ResolveState()

    endif



    if !_resolved

        Debug.Trace("[PSF] Dynamic Rule invalid state.")

        return False

    endif



    PSFStateStore store = GetStateStore()



    if store == None

        Debug.Trace("[PSF] Dynamic Rule missing State Store.")

        return False

    endif



    Bool current = store.GetCurrentState(_stateID)



    Debug.Trace("[PSF] Dynamic Rule Evaluate")

    Debug.Trace("[PSF] Rule: " + GetRuleName())

    Debug.Trace("[PSF] Current: " + current)

    Debug.Trace("[PSF] Required: " + RequiredValue)



    if current == RequiredValue

        Debug.Trace("[PSF] Dynamic Rule Condition TRUE")

        return True

    endif



    Debug.Trace("[PSF] Dynamic Rule Condition FALSE")


    return False


EndFunction



;==============================================================================
; EXECUTION
;==============================================================================

Function Execute()


    Debug.Trace("[PSF] Dynamic Rule Execute Triggered")



    if ActionID < 0

        Debug.Trace("[PSF] Dynamic Rule has no Action assigned.")

        return

    endif



    PSFActionManager manager = GetActionManager()



    if manager == None

        Debug.Trace("[PSF] Action Manager unavailable.")

        return

    endif



    Debug.Trace("[PSF] Executing Action ID: " + ActionID)



    manager.ExecuteByID(ActionID)


EndFunction



;==============================================================================
; CLEAR STATE
;==============================================================================

Function ClearState()

    Debug.Trace("[PSF] Dynamic Rule Cleared.")

EndFunction