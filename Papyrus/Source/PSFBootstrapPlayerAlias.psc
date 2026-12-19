Scriptname PSFBootstrapPlayerAlias extends ReferenceAlias

Event OnInit()
    StartBootstrap()
EndEvent

Event OnPlayerLoadGame()
    StartBootstrap()
EndEvent

Function StartBootstrap()
    PSFBootStrap bootstrap = GetOwningQuest() as PSFBootStrap

    if bootstrap != None
        Debug.Trace("[PSF STARTUP] Player alias triggering Bootstrap.")
        bootstrap.Initialize()
        bootstrap.ResetKeyInputAdapter()
        bootstrap.ResetMovementProvider()
    else
        Debug.Trace("[PSF STARTUP] Bootstrap reference unavailable.")
    endif
EndFunction


