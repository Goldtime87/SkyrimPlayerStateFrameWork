Scriptname PSFMovementProvider extends PSFProviderBase

;==============================================================================
; Player State Framework (PSF)
;------------------------------------------------------------------------------
; Movement Provider
;
; Purpose:
;     Detect player movement states and publish them to the PSF State Store.
;
; States provided:
;
;     psf.player.running
;     psf.player.walking
;     psf.player.sprinting
;     psf.player.sneaking
;     psf.player.swimming
;     psf.player.jumping
;
; Architecture:
;
;     Skyrim Actor
;          |
;          v
;     PSFMovementProvider
;          |
;          v
;     PSFStateStore
;          |
;          v
;     PSF Rule Manager
;
; The provider does NOT:
;     - evaluate rules
;     - execute actions
;     - create rules
;     - modify MCM configuration
;
;==============================================================================


;==============================================================================
; STATE IDS
;==============================================================================

Int _runningStateID = -1
Int _walkingStateID = -1
Int _sprintingStateID = -1
Int _sneakingStateID = -1
Int _swimmingStateID = -1
Int _jumpingStateID = -1


;==============================================================================
; SETTINGS
;==============================================================================

Float Property UpdateInterval = 1.00 Auto

Bool _monitoring = False


;==============================================================================
; INITIALIZATION
;==============================================================================

Function Initialize(PSFServiceHub akServiceHub)

    Debug.Trace("[PSF][MovementProvider] Initialize() called.")


    ;--------------------------------------------------------------------------
    ; Prevent duplicate initialization
    ;--------------------------------------------------------------------------

    if IsInitialized()

        Debug.Trace( \
            "[PSF][MovementProvider] Already initialized. Skipping.")

        return

    endif


    ;--------------------------------------------------------------------------
    ; Initialize shared provider services
    ;--------------------------------------------------------------------------

    Debug.Trace( \
        "[PSF][MovementProvider] Calling Parent.Initialize().")

    Parent.Initialize(akServiceHub)


    ;--------------------------------------------------------------------------
    ; Parent initialization may fail if PSF services are not ready yet
    ;--------------------------------------------------------------------------
if !IsInitialized()

    Debug.Trace( \
        "[PSF][MovementProvider] Parent initialization NOT READY.")

    return

endif


    Debug.Trace( \
        "[PSF][MovementProvider] Parent initialization successful.")


    ;--------------------------------------------------------------------------
    ; Register movement states
    ;--------------------------------------------------------------------------
if !RegisterMovementStates()

    Debug.Trace( \
        "[PSF][MovementProvider] ERROR: Movement state registration failed.")

    Debug.Trace( \
        "[PSF][MovementProvider] Retrying initialization in 1 second.")

        RegisterForSingleUpdate(2.0)

    return

endif


    ;--------------------------------------------------------------------------
    ; Start monitoring
    ;--------------------------------------------------------------------------

    Debug.Trace( \
        "[PSF][MovementProvider] Movement states registered successfully.")

    StartMonitoring()


    ;--------------------------------------------------------------------------
    ; Provider is now genuinely ready
    ;--------------------------------------------------------------------------

    SetReady()


    Debug.Trace( \
        "[PSF][MovementProvider] Provider READY.")

EndFunction


;==============================================================================
; PROVIDER INFORMATION
;==============================================================================

String Function GetProviderName()

    return "Movement"

EndFunction


;==============================================================================
; STATE REGISTRATION
;==============================================================================

Bool Function RegisterMovementStates()

    Debug.Trace( \
        "[PSF][MovementProvider] RegisterMovementStates() called.")


    PSFRegistry registry = GetRegistry()


    ;--------------------------------------------------------------------------
    ; Registry validation
    ;--------------------------------------------------------------------------

    if registry == None

        Debug.Trace( \
            "[PSF][MovementProvider] ERROR: Registry is NONE.")

        return False

    endif


    Debug.Trace( \
        "[PSF][MovementProvider] Registry available.")

    Debug.Trace( \
        "[PSF][MovementProvider] Existing Registry State Count = " + \
        registry.GetStateCount())


    ;--------------------------------------------------------------------------
    ; Running
    ;--------------------------------------------------------------------------

    Debug.Trace( \
        "[PSF][MovementProvider] Registering state: psf.player.running")

    _runningStateID = registry.RegisterState( \
        "psf.player.running", \
        "Running", \
        "Movement")


    Debug.Trace( \
        "[PSF][MovementProvider] Running State ID = " + \
        _runningStateID)


    ;--------------------------------------------------------------------------
    ; Walking
    ;--------------------------------------------------------------------------

    Debug.Trace( \
        "[PSF][MovementProvider] Registering state: psf.player.walking")

    _walkingStateID = registry.RegisterState( \
        "psf.player.walking", \
        "Walking", \
        "Movement")


    Debug.Trace( \
        "[PSF][MovementProvider] Walking State ID = " + \
        _walkingStateID)


    ;--------------------------------------------------------------------------
    ; Sprinting
    ;--------------------------------------------------------------------------

    Debug.Trace( \
        "[PSF][MovementProvider] Registering state: psf.player.sprinting")

    _sprintingStateID = registry.RegisterState( \
        "psf.player.sprinting", \
        "Sprinting", \
        "Movement")


    Debug.Trace( \
        "[PSF][MovementProvider] Sprinting State ID = " + \
        _sprintingStateID)


    ;--------------------------------------------------------------------------
    ; Sneaking
    ;--------------------------------------------------------------------------

    Debug.Trace( \
        "[PSF][MovementProvider] Registering state: psf.player.sneaking")

    _sneakingStateID = registry.RegisterState( \
        "psf.player.sneaking", \
        "Sneaking", \
        "Movement")


    Debug.Trace( \
        "[PSF][MovementProvider] Sneaking State ID = " + \
        _sneakingStateID)


    ;--------------------------------------------------------------------------
    ; Swimming
    ;--------------------------------------------------------------------------

    Debug.Trace( \
        "[PSF][MovementProvider] Registering state: psf.player.swimming")

    _swimmingStateID = registry.RegisterState( \
        "psf.player.swimming", \
        "Swimming", \
        "Movement")


    Debug.Trace( \
        "[PSF][MovementProvider] Swimming State ID = " + \
        _swimmingStateID)


    ;--------------------------------------------------------------------------
    ; Jumping
    ;--------------------------------------------------------------------------

    Debug.Trace( \
        "[PSF][MovementProvider] Registering state: psf.player.jumping")

    _jumpingStateID = registry.RegisterState( \
        "psf.player.jumping", \
        "Jumping", \
        "Movement")


    Debug.Trace( \
        "[PSF][MovementProvider] Jumping State ID = " + \
        _jumpingStateID)


    ;--------------------------------------------------------------------------
    ; Final registration diagnostics
    ;--------------------------------------------------------------------------

    Debug.Trace( \
        "[PSF][MovementProvider] --------------------------------")

    Debug.Trace( \
        "[PSF][MovementProvider] MOVEMENT STATE REGISTRATION")

    Debug.Trace( \
        "[PSF][MovementProvider] Running   = " + \
        _runningStateID)

    Debug.Trace( \
        "[PSF][MovementProvider] Walking   = " + \
        _walkingStateID)

    Debug.Trace( \
        "[PSF][MovementProvider] Sprinting = " + \
        _sprintingStateID)

    Debug.Trace( \
        "[PSF][MovementProvider] Sneaking  = " + \
        _sneakingStateID)

    Debug.Trace( \
        "[PSF][MovementProvider] Swimming  = " + \
        _swimmingStateID)

    Debug.Trace( \
        "[PSF][MovementProvider] Jumping   = " + \
        _jumpingStateID)

    Debug.Trace( \
        "[PSF][MovementProvider] --------------------------------")


    ;--------------------------------------------------------------------------
    ; Verify every registration
    ;--------------------------------------------------------------------------

    if _runningStateID < 0

        Debug.Trace( \
            "[PSF][MovementProvider] ERROR: Running registration failed.")

        return False

    endif


    if _walkingStateID < 0

        Debug.Trace( \
            "[PSF][MovementProvider] ERROR: Walking registration failed.")

        return False

    endif


    if _sprintingStateID < 0

        Debug.Trace( \
            "[PSF][MovementProvider] ERROR: Sprinting registration failed.")

        return False

    endif


    if _sneakingStateID < 0

        Debug.Trace( \
            "[PSF][MovementProvider] ERROR: Sneaking registration failed.")

        return False

    endif


    if _swimmingStateID < 0

        Debug.Trace( \
            "[PSF][MovementProvider] ERROR: Swimming registration failed.")

        return False

    endif


    if _jumpingStateID < 0

        Debug.Trace( \
            "[PSF][MovementProvider] ERROR: Jumping registration failed.")

        return False

    endif


    Debug.Trace( \
        "[PSF][MovementProvider] ALL movement states registered successfully.")


    return True

EndFunction


;==============================================================================
; MONITORING
;==============================================================================

Function StartMonitoring()

    UnregisterForUpdate()

    _monitoring = True

    UnregisterForActorAction(8)
    UnregisterForActorAction(10)

    RegisterForActorAction(8)
    RegisterForActorAction(10)

    PSFLogging.WriteLog(8, "[PSF MOVEMENT] Monitoring started. Interval=" + UpdateInterval)

    RegisterForSingleUpdate(UpdateInterval)

EndFunction
;==============================================================================
; UPDATE EVENT
;==============================================================================

Event OnUpdate()

    if !_monitoring

        Debug.Trace( \
            "[PSF][MovementProvider] OnUpdate received while monitoring disabled.")

        return

    endif





    EnsureWeaponEventRegistration()
    UpdateMovementStates()


    RegisterForSingleUpdate(UpdateInterval)

EndEvent


;==============================================================================
; STATE UPDATE
;==============================================================================

Function UpdateMovementStates()

    Actor player = GetPlayer()


    ;--------------------------------------------------------------------------
    ; Player validation
    ;--------------------------------------------------------------------------

    if player == None

        Debug.Trace( \
            "[PSF][MovementProvider] ERROR: Player is NONE.")

        return

    endif


    ;--------------------------------------------------------------------------
    ; State Store validation
    ;--------------------------------------------------------------------------

    PSFStateStore store = GetStateStore()


    if store == None

        Debug.Trace( \
            "[PSF][MovementProvider] ERROR: State Store is NONE.")

        return

    endif


    ;--------------------------------------------------------------------------
    ; Read Skyrim movement state
    ;--------------------------------------------------------------------------

    Bool sprinting = player.IsSprinting()
    Bool sneaking = player.IsSneaking()
    Bool swimming = player.IsSwimming()
    Bool running = player.IsRunning()

    ;--------------------------------------------------------------------------
    ; Actual locomotion state
    ;
    ; IsMoving() tells us whether the player is physically moving.
    ; GetPlayerMovementMode() tells us whether the player is in Walk or Run
    ; movement mode.
    ;--------------------------------------------------------------------------





    ;--------------------------------------------------------------------------
    ; Walking determination
    ;
    ; Walking requires:
    ;
    ;     1. Player is actually moving.
    ;     2. Player is not sprinting.
    ;     3. Player is not sneaking.
    ;     4. Player is not swimming.
    ;     5. Player is in Walk movement mode.
    ;
    ; This prevents a stationary player from being reported as Walking.
    ; It also avoids using a movement-speed threshold.
    ;--------------------------------------------------------------------------

Bool movementMode = Game.GetPlayerMovementMode()

Bool walking = False

if !sprinting && !sneaking && !swimming

    if !movementMode

        walking = True

    endif

endif

    ;--------------------------------------------------------------------------
    ; Debug state snapshot
    ;--------------------------------------------------------------------------











    ;--------------------------------------------------------------------------
    ; Write states to State Store
    ;--------------------------------------------------------------------------

    if _runningStateID >= 0
        PSFLogging.WriteLog(4, "[PSF MOVEMENT DIAG] RUNNING=" + running + " StateID=" + _runningStateID)

        store.SetState( \
            _runningStateID, \
            running)


    endif


    if _walkingStateID >= 0
        PSFLogging.WriteLog(4, "[PSF MOVEMENT DIAG] WALKING=" + walking + " StateID=" + _walkingStateID)

        store.SetState( \
            _walkingStateID, \
            walking)


    endif


    if _sprintingStateID >= 0
        PSFLogging.WriteLog(4, "[PSF MOVEMENT DIAG] SPRINTING=" + sprinting + " StateID=" + _sprintingStateID)

        store.SetState( \
            _sprintingStateID, \
            sprinting)


    endif


    if _sneakingStateID >= 0
        PSFLogging.WriteLog(4, "[PSF MOVEMENT DIAG] SNEAKING=" + sneaking + " StateID=" + _sneakingStateID)

        store.SetState( \
            _sneakingStateID, \
            sneaking)


    endif


    if _swimmingStateID >= 0
        PSFLogging.WriteLog(4, "[PSF MOVEMENT DIAG] SWIMMING=" + swimming + " StateID=" + _swimmingStateID)

        store.SetState( \
            _swimmingStateID, \
            swimming)


    endif


    ; Jumping state publishing disabled.




    ; PHASE 145.5A CORE STATES

    PSFRegistry coreRegistry = GetRegistry()

    if coreRegistry != None

        Int combatID = coreRegistry.GetStateID("psf.player.incombat")
        Int weaponID = coreRegistry.GetStateID("psf.player.weapondrawn")
        Int sleepID = coreRegistry.GetStateID("psf.player.sleeping")
        Int sitID = coreRegistry.GetStateID("psf.player.sitting")

        if combatID > 0
            store.SetState(combatID, player.IsInCombat())
        endif

        if weaponID > 0
            store.SetState(weaponID, player.IsWeaponDrawn())
        endif

        if sleepID > 0
            store.SetState(sleepID, player.GetSleepState() == 3)
        endif

        if sitID > 0
            store.SetState(sitID, player.GetSitState() == 3)
        endif

    endif

    ; END PHASE 145.5A CORE STATES

EndFunction


;==============================================================================
; SHUTDOWN
;==============================================================================

Function StopMonitoring()

    Debug.Trace( \
        "[PSF][MovementProvider] StopMonitoring() called.")


    _monitoring = False
    UnregisterForActorAction(8)
    UnregisterForActorAction(10)
    _weaponEventsRegistered = False


    UnregisterForUpdate()


    Debug.Trace( \
        "[PSF][MovementProvider] Monitoring STOPPED.")

EndFunction


;==============================================================================
; END OF FILE
;==============================================================================

; EVENT-DRIVEN WEAPON DETECTION

Bool _weaponEventsRegistered = False

Function EnsureWeaponEventRegistration()
    if !_weaponEventsRegistered
        RegisterForActorAction(8)
        RegisterForActorAction(10)
        _weaponEventsRegistered = True
        PSFLogging.SetCategoryEnabled(4, True)
        PSFLogging.WriteLog(4, "[PSF WEAPON EVENT] Registered")
    endif
EndFunction

Event OnActorAction(Int actionType, Actor akActor, Form akSource, Int aiSlot)

    if !_monitoring || akActor != GetPlayer()
        return
    endif

    if actionType != 8 && actionType != 10
        return
    endif

    PSFLogging.SetCategoryEnabled(4, True)
    PSFLogging.WriteLog(4, "[PSF WEAPON EVENT] Received Type=" + actionType)

    PSFRegistry registry = GetRegistry()
    PSFStateStore store = GetStateStore()

    if registry == None || store == None
        return
    endif

    Int weaponID = registry.GetStateID("psf.player.weapondrawn")

    if weaponID > 0
        Bool drawn = actionType == 8
        store.SetState(weaponID, drawn)
        PSFLogging.WriteLog(4, "[PSF WEAPON EVENT] Published Drawn=" + drawn)
    endif

EndEvent

