Scriptname PSFActionProvider extends Quest

;==============================================================================
; Player State Framework (PSF)
;------------------------------------------------------------------------------
; Action Provider
;
; Purpose:
;     Provides the built-in Skyrim actions used by PSF.
;
; Architecture:
;
;     PSF Rule Manager
;            |
;            v
;     PSF Action Manager
;            |
;            v
;     PSF Action Provider
;            |
;            +-- Notification
;            +-- Debug Trace
;            +-- Play Sound
;            +-- Apply Spell
;            +-- Remove Spell
;            +-- Set Actor Value
;            +-- Modify Actor Value
;            +-- Force Third Person
;            +-- Force First Person
;
; The Action Provider:
;     - Does NOT evaluate rules
;     - Does NOT manage Action IDs
;     - Does NOT manage assignments
;     - Does NOT modify MCM data
;
;==============================================================================


;==============================================================================
; ACTION TYPES
;==============================================================================

Int Property ACTION_NOTIFICATION = 0 Auto
Int Property ACTION_DEBUG_TRACE = 1 Auto
Int Property ACTION_PLAY_SOUND = 2 Auto
Int Property ACTION_APPLY_SPELL = 3 Auto
Int Property ACTION_REMOVE_SPELL = 4 Auto
Int Property ACTION_SET_ACTOR_VALUE = 5 Auto
Int Property ACTION_MODIFY_ACTOR_VALUE = 6 Auto
Int Property ACTION_FORCE_THIRD_PERSON = 7 Auto
Int Property ACTION_FORCE_FIRST_PERSON = 8 Auto


;==============================================================================
; PROPERTIES
;==============================================================================

PSFServiceHub Property ServiceHub Auto

PSFNotificationAction Property NotificationAction Auto

Sound Property SoundToPlay Auto

Spell Property SpellToApply Auto

Spell Property SpellToRemove Auto

String Property ActorValueToSet Auto
Float Property ActorValueSetTo Auto

String Property ActorValueToModify Auto
Float Property ActorValueModification Auto


;==============================================================================
; PRIVATE MEMBERS
;==============================================================================

Bool _initialized = False


;==============================================================================
; INITIALIZATION
;==============================================================================

Function Initialize(PSFServiceHub akServiceHub)

    Debug.Trace("[PSF][ActionProvider] Initialize() called.")


    if _initialized

        Debug.Trace( \
            "[PSF][ActionProvider] Already initialized. Skipping.")

        return

    endif


    if akServiceHub == None

        Debug.Trace( \
            "[PSF][ActionProvider] ERROR: ServiceHub is NONE.")

        return

    endif


    ServiceHub = akServiceHub

    _initialized = True


    Debug.Trace( \
        "[PSF][ActionProvider] Initialized successfully.")

EndFunction


;==============================================================================
; STATUS
;==============================================================================
Int Function GetActionCount()
    return 9
EndFunction

String Function GetActionName(Int aiIndex)

    if aiIndex == 0
        return "Apply Spell"
    elseif aiIndex == 1
        return "Debug Trace"
    elseif aiIndex == 2
        return "Force First Person"
    elseif aiIndex == 3
        return "Force Third Person"
    elseif aiIndex == 4
        return "Modify Actor Value"
    elseif aiIndex == 5
        return "Notification"
    elseif aiIndex == 6
        return "Play Sound"
    elseif aiIndex == 7
        return "Remove Spell"
    elseif aiIndex == 8
        return "Set Actor Value"
    endif

    return ""
EndFunction

Int Function GetActionType(Int aiIndex)

    if aiIndex == 0
        return ACTION_APPLY_SPELL
    elseif aiIndex == 1
        return ACTION_DEBUG_TRACE
    elseif aiIndex == 2
        return ACTION_FORCE_FIRST_PERSON
    elseif aiIndex == 3
        return ACTION_FORCE_THIRD_PERSON
    elseif aiIndex == 4
        return ACTION_MODIFY_ACTOR_VALUE
    elseif aiIndex == 5
        return ACTION_NOTIFICATION
    elseif aiIndex == 6
        return ACTION_PLAY_SOUND
    elseif aiIndex == 7
        return ACTION_REMOVE_SPELL
    elseif aiIndex == 8
        return ACTION_SET_ACTOR_VALUE
    endif

    return -1
EndFunction
;==============================================================================
; ACTION DISPATCH
;==============================================================================

Function ExecuteAction(Int aiActionType, Float afDelay = 0.0)

    if !_initialized

        Debug.Trace( \
            "[PSF][ActionProvider] ERROR: Provider not initialized.")

        return

    endif


    if afDelay > 0.0

        Utility.Wait(afDelay)

    endif


    Debug.Trace( \
        "[PSF][ActionProvider] ExecuteAction() Type = " + \
        aiActionType)


    if aiActionType == ACTION_NOTIFICATION

        ExecuteNotification()


    elseif aiActionType == ACTION_DEBUG_TRACE

        ExecuteDebugTrace()


    elseif aiActionType == ACTION_PLAY_SOUND

        ExecutePlaySound()


    elseif aiActionType == ACTION_APPLY_SPELL

        ExecuteApplySpell()


    elseif aiActionType == ACTION_REMOVE_SPELL

        ExecuteRemoveSpell()


    elseif aiActionType == ACTION_SET_ACTOR_VALUE

        ExecuteSetActorValue()


    elseif aiActionType == ACTION_MODIFY_ACTOR_VALUE

        ExecuteModifyActorValue()


    elseif aiActionType == ACTION_FORCE_THIRD_PERSON

        ExecuteForceThirdPerson()


    elseif aiActionType == ACTION_FORCE_FIRST_PERSON

        ExecuteForceFirstPerson()


    else

        Debug.Trace( \
            "[PSF][ActionProvider] ERROR: Unknown action type = " + \
            aiActionType)

    endif

EndFunction


;==============================================================================
; NOTIFICATION
;==============================================================================

Function ExecuteNotification()

    Debug.Trace( \
        "[PSF][ActionProvider] Executing Notification.")


    if NotificationAction == None

        Debug.Trace( \
            "[PSF][ActionProvider] ERROR: NotificationAction is NONE.")

        return

    endif


    NotificationAction.Execute()


EndFunction


;==============================================================================
; DEBUG TRACE
;==============================================================================

Function ExecuteDebugTrace()

    Debug.Trace( \
        "[PSF][ActionProvider] Executing Debug Trace.")


    if ServiceHub == None

        Debug.Trace( \
            "[PSF][ActionProvider] ERROR: ServiceHub is NONE.")

        return

    endif


    PSFActionManager actionManager = \
        ServiceHub.GetActionManager()


    if actionManager == None

        Debug.Trace( \
            "[PSF][ActionProvider] ERROR: ActionManager is NONE.")

        return

    endif


    String ruleNamespace = \
        actionManager.GetExecutionNamespace()


    String ruleMessage = \
        actionManager.GetExecutionMessage()


    Debug.Trace( \
        "[PSF][ActionProvider] Namespace = " + \
        ruleNamespace)


    Debug.Trace( \
        "[PSF][ActionProvider] Message = " + \
        ruleMessage)

EndFunction


;==============================================================================
; PLAY SOUND
;==============================================================================

Function ExecutePlaySound()

    Debug.Trace( \
        "[PSF][ActionProvider] Executing Play Sound.")


    if SoundToPlay == None

        Debug.Trace( \
            "[PSF][ActionProvider] ERROR: SoundToPlay is NONE.")

        return

    endif


    Actor player = Game.GetPlayer()


    if player == None

        Debug.Trace( \
            "[PSF][ActionProvider] ERROR: Player is NONE.")

        return

    endif


    SoundToPlay.Play(player)


    Debug.Trace( \
        "[PSF][ActionProvider] Sound played.")

EndFunction


;==============================================================================
; APPLY SPELL
;==============================================================================

Function ExecuteApplySpell()

    Debug.Trace( \
        "[PSF][ActionProvider] Executing Apply Spell.")


    if SpellToApply == None

        Debug.Trace( \
            "[PSF][ActionProvider] ERROR: SpellToApply is NONE.")

        return

    endif


    Actor player = Game.GetPlayer()


    if player == None

        Debug.Trace( \
            "[PSF][ActionProvider] ERROR: Player is NONE.")

        return

    endif


    SpellToApply.Cast(player, player)


    Debug.Trace( \
        "[PSF][ActionProvider] Spell applied.")

EndFunction


;==============================================================================
; REMOVE SPELL
;==============================================================================

Function ExecuteRemoveSpell()

    Debug.Trace( \
        "[PSF][ActionProvider] Executing Remove Spell.")


    if SpellToRemove == None

        Debug.Trace( \
            "[PSF][ActionProvider] ERROR: SpellToRemove is NONE.")

        return

    endif


    Actor player = Game.GetPlayer()


    if player == None

        Debug.Trace( \
            "[PSF][ActionProvider] ERROR: Player is NONE.")

        return

    endif


    player.DispelSpell(SpellToRemove)


    Debug.Trace( \
        "[PSF][ActionProvider] Spell removed.")

EndFunction


;==============================================================================
; SET ACTOR VALUE
;==============================================================================

Function ExecuteSetActorValue()

    Debug.Trace( \
        "[PSF][ActionProvider] Executing Set Actor Value.")


    if ActorValueToSet == ""

        Debug.Trace( \
            "[PSF][ActionProvider] ERROR: ActorValueToSet is empty.")

        return

    endif


    Actor player = Game.GetPlayer()


    if player == None

        Debug.Trace( \
            "[PSF][ActionProvider] ERROR: Player is NONE.")

        return

    endif


    Float currentValue = \
        player.GetActorValue(ActorValueToSet)


    Float difference = \
        ActorValueSetTo - currentValue


    player.ModActorValue( \
        ActorValueToSet, \
        difference)


    Debug.Trace( \
        "[PSF][ActionProvider] Actor Value set.")

EndFunction


;==============================================================================
; MODIFY ACTOR VALUE
;==============================================================================

Function ExecuteModifyActorValue()

    Debug.Trace( \
        "[PSF][ActionProvider] Executing Modify Actor Value.")


    if ActorValueToModify == ""

        Debug.Trace( \
            "[PSF][ActionProvider] ERROR: ActorValueToModify is empty.")

        return

    endif


    Actor player = Game.GetPlayer()


    if player == None

        Debug.Trace( \
            "[PSF][ActionProvider] ERROR: Player is NONE.")

        return

    endif


    player.ModActorValue( \
        ActorValueToModify, \
        ActorValueModification)


    Debug.Trace( \
        "[PSF][ActionProvider] Actor Value modified.")

EndFunction


;==============================================================================
; FORCE THIRD PERSON
;==============================================================================

Function ExecuteForceThirdPerson()

    Debug.Trace( \
        "[PSF][ActionProvider] Executing Force Third Person.")


    Game.ForceThirdPerson()


    Debug.Trace( \
        "[PSF][ActionProvider] Third person forced.")

EndFunction


;==============================================================================
; FORCE FIRST PERSON
;==============================================================================

Function ExecuteForceFirstPerson()

    Debug.Trace( \
        "[PSF][ActionProvider] Executing Force First Person.")


    Game.ForceFirstPerson()


    Debug.Trace( \
        "[PSF][ActionProvider] First person forced.")

EndFunction


;==============================================================================
; DIAGNOSTICS
;==============================================================================

Function DumpProvider()

    Debug.Trace("[PSF][ActionProvider] ================================")
    Debug.Trace("[PSF][ActionProvider] ACTION PROVIDER")
    Debug.Trace("[PSF][ActionProvider] Initialized = " + _initialized)
    Debug.Trace("[PSF][ActionProvider] Notification = " + (NotificationAction != None))
    Debug.Trace("[PSF][ActionProvider] Sound = " + (SoundToPlay != None))
    Debug.Trace("[PSF][ActionProvider] Apply Spell = " + (SpellToApply != None))
    Debug.Trace("[PSF][ActionProvider] Remove Spell = " + (SpellToRemove != None))
    Debug.Trace("[PSF][ActionProvider] Actor Value Set = " + ActorValueToSet)
    Debug.Trace("[PSF][ActionProvider] Actor Value Modify = " + ActorValueToModify)
    Debug.Trace("[PSF][ActionProvider] ================================")

EndFunction


;==============================================================================
; END OF FILE
;==============================================================================