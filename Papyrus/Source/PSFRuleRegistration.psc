Scriptname PSFRuleRegistration


String Property StateNamespace Auto

Bool Property RequiredValue Auto

Int Property ActionID Auto

Int Property Priority Auto


Function Setup(String asNamespace, Bool abValue, Int aiActionID)

    StateNamespace = asNamespace

    RequiredValue = abValue

    ActionID = aiActionID

    Priority = 0


EndFunction