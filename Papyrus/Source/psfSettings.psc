Scriptname PSFSettings extends Quest


Bool Property FrameworkEnabled = True Auto
Bool Property DebugLogging = True Auto
Bool Property ShowStateNotifications = False Auto


Function SetFrameworkEnabled(Bool Value)

    FrameworkEnabled = Value

    Debug.Trace("[PSF] Framework Enabled = " + Value)

EndFunction



Function SetDebugLogging(Bool Value)

    DebugLogging = Value

    Debug.Trace("[PSF] Debug Logging = " + Value)

EndFunction



Function SetStateNotifications(Bool Value)

    ShowStateNotifications = Value

    Debug.Trace("[PSF] State Notifications = " + Value)

EndFunction



Bool Function IsFrameworkEnabled()

    return FrameworkEnabled

EndFunction


Bool Function IsDebugLoggingEnabled()

    return DebugLogging

EndFunction


Bool Function AreStateNotificationsEnabled()

    return ShowStateNotifications

EndFunction