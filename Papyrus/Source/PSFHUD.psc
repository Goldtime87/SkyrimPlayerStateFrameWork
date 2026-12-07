Scriptname PSFHUD extends Quest

;==============================================================================
; Player State Framework
;------------------------------------------------------------------------------
; HUD using iWant Widgets
;==============================================================================


;==============================================================================
; PROPERTIES
;==============================================================================

iWant_Widgets Property Widget Auto


;==============================================================================
; PRIVATE MEMBERS
;==============================================================================

Int _stateWidget = -1

String _currentState = ""
String _pendingState = ""

Bool _visible = False
Bool _ready = False

Float _displayTime = 2.0


;==============================================================================
; LIFECYCLE
;==============================================================================

Event OnInit()

    Debug.Trace("[PSF] HUD initializing")

    _stateWidget = -1
    _currentState = ""
    _pendingState = ""
    _visible = False
    _ready = False

    RegisterForModEvent("iWantWidgetsReset", "OnWidgetsReady")

    Debug.Trace("[PSF] HUD registered for iWantWidgetsReset")

EndEvent


;==============================================================================
; IWANT WIDGETS READY
;==============================================================================

Event OnWidgetsReady(String eventName, String strArg, Float numArg, Form sender)

    Debug.Trace("[PSF] iWant Widgets Ready")
    Debug.Trace("[PSF] Event Sender = " + sender)

    Widget = sender as iWant_Widgets

    Debug.Trace("[PSF] Widget after cast = " + Widget)

    if Widget == None

        Debug.Trace("[PSF] ERROR: Widget manager is NONE.")

        return

    endif

    Debug.Trace("[PSF] Widget manager acquired.")

    ; Invalidate widget state after an iWant Widgets reset.
    Debug.Trace("[PSF HUD RESET] Previous widget ID = " + _stateWidget)

    _ready = False
    _stateWidget = -1
    _visible = False
    _currentState = ""

    UnregisterForUpdate()

    Debug.Trace("[PSF HUD RESET] Recreating HUD widget.")

    InitializeHUD()

EndEvent


;==============================================================================
; HUD INITIALIZATION
;==============================================================================

Function InitializeHUD()

    Debug.Trace("[PSF] InitializeHUD()")

    if _ready

        Debug.Trace("[PSF] HUD already ready.")

        return

    endif


    if Widget == None

        Debug.Trace("[PSF] HUD initialization failed: Widget is NONE.")

        return

    endif


    Debug.Trace("[PSF] Creating PSF HUD widget.")
    Debug.Trace("[PSF] About to call loadText().")


    _stateWidget = Widget.loadText("PSF HUD ONLINE")


    Debug.Trace("[PSF] loadText() returned.")
    Debug.Trace("[PSF] Widget ID = " + _stateWidget)


    if _stateWidget < 0

        Debug.Trace("[PSF] ERROR: Failed to create HUD widget.")

        return

    endif


    Debug.Trace("[PSF] loadText() SUCCESS.")


    Debug.Trace("[PSF] About to call setPos().")

    Widget.setPos(_stateWidget, 640, 100)

    Debug.Trace("[PSF] setPos() completed.")


    Debug.Trace("[PSF] About to call setVisible().")

    Widget.setVisible(_stateWidget, 0)

    Debug.Trace("[PSF] setVisible() completed.")


    _visible = False
    _ready = True


    Debug.Trace("[PSF] HUD READY.")


    if _pendingState != ""

        String queuedState = _pendingState

        _pendingState = ""

        Debug.Trace("[PSF] Displaying queued notification: " + queuedState)

        ShowState(queuedState)

    endif

EndFunction


;==============================================================================
; READY
;==============================================================================

Bool Function IsReady()

    if Widget == None

        return False

    endif


    if _stateWidget < 0

        return False

    endif


    if !_ready

        return False

    endif


    return True

EndFunction


;==============================================================================
; DISPLAY
;==============================================================================

Function ShowState(String asState)

    Debug.Trace("[PSFHUD] ========================================")
    Debug.Trace("[PSFHUD] ShowState() ENTER")
    Debug.Trace("[PSFHUD] Text = " + asState)
    Debug.Trace("[PSFHUD] Widget = " + Widget)
    Debug.Trace("[PSFHUD] Widget ID = " + _stateWidget)
    Debug.Trace("[PSFHUD] Ready = " + _ready)


    _currentState = asState


    if !IsReady()

        Debug.Trace("[PSFHUD] HUD NOT READY.")

        _pendingState = asState

        Debug.Trace("[PSFHUD] Notification queued: " + asState)

        return

    endif


    Debug.Trace("[PSFHUD] HUD IS READY.")


    Debug.Trace("[PSFHUD] About to call setText().")

    Widget.setText(_stateWidget, asState)

    Debug.Trace("[PSFHUD] setText() completed.")


    Debug.Trace("[PSFHUD] About to call setVisible().")

    Widget.setVisible(_stateWidget, 1)

    Debug.Trace("[PSFHUD] setVisible() completed.")


    _visible = True


    UnregisterForUpdate()

    RegisterForSingleUpdate(_displayTime)


    Debug.Trace("[PSFHUD] HUD Updated: " + asState)
    Debug.Trace("[PSFHUD] ShowState() EXIT")

EndFunction


;==============================================================================
; AUTO CLEAR
;==============================================================================

Event OnUpdate()

    if _visible

        Clear()

    endif

EndEvent


;==============================================================================
; CLEAR
;==============================================================================

Function Clear()

    Debug.Trace("[PSFHUD] Clear()")

    _currentState = ""


    if Widget == None

        _visible = False

        return

    endif


    if _stateWidget >= 0

        Debug.Trace("[PSFHUD] About to clear text.")

        Widget.setText(_stateWidget, "")

        Debug.Trace("[PSFHUD] About to hide widget.")

        Widget.setVisible(_stateWidget, 0)

    endif


    _visible = False

EndFunction


;==============================================================================
; INFORMATION
;==============================================================================

String Function GetCurrentState()

    return _currentState

EndFunction


Bool Function IsVisible()

    return _visible

EndFunction


Bool Function GetReadyState()

    return _ready

EndFunction


;==============================================================================
; END OF FILE
;==============================================================================