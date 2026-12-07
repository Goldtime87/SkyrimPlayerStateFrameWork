
Scriptname PSFAdapterManager extends Quest

;==============================================================================
; Player State Framework (PSF)
;
; Adapter Manager
;
; Responsibilities:
;   - Maintain the runtime collection of external adapters
;   - Accept self-registration from PSFAdapter instances
;   - Initialize registered adapters
;   - Discover adapter-provided states and values
;   - Register discovered states with PSFRegistry
;
; IMPORTANT:
;
;   The Adapter Manager does NOT contain references to specific adapters.
;
;   Adapters register themselves at runtime.
;
;   There is deliberately NO:
;
;       PSFAdapter[] Property Adapters Auto
;
;   CK configuration is therefore not required for adapter registration.
;
; NAMESPACE CONTRACT:
;
;   GetValueNamespace() returns the COMPLETE canonical PSF namespace.
;
;   The Adapter Manager must NOT append GetValueName() to the namespace.
;
;   Example:
;
;       Namespace = wetfunction.player.wetness
;       Name      = Wetness
;
;   Registered namespace:
;
;       wetfunction.player.wetness
;
;==============================================================================


;==============================================================================
; PROPERTIES
;==============================================================================

PSFServiceHub Property ServiceHub Auto


;==============================================================================
; RUNTIME STORAGE
;==============================================================================

PSFAdapter[] _adapters

Int _adapterCount = 0

Bool _initialized = False


;==============================================================================
; LIFECYCLE
;==============================================================================

Event OnInit()

    Debug.Trace("[PSF] Adapter Manager starting.")

    ;--------------------------------------------------------------------------
    ; Do NOT allocate the adapter array here.
    ;
    ; Initialize() owns adapter storage allocation once the ServiceHub is
    ; confirmed ready.
    ;--------------------------------------------------------------------------

    _adapterCount = 0

    RegisterForSingleUpdate(1.0)

EndEvent


;==============================================================================
; UPDATE
;==============================================================================

Event OnUpdate()

    if _initialized

        return

    endif


    Initialize()

EndEvent


;==============================================================================
; INITIALIZATION
;==============================================================================

Function Initialize()

    if _initialized

        return

    endif


    Debug.Trace("[PSF] Adapter Manager Initialize()")


    ;--------------------------------------------------------------------------
    ; Confirm ServiceHub
    ;--------------------------------------------------------------------------

    if ServiceHub == None

        Debug.Trace("[PSF] Adapter Manager: ServiceHub is NONE.")

        RegisterForSingleUpdate(1.0)

        return

    endif


    Debug.Trace("[PSF] Adapter Manager: ServiceHub found.")


    ;--------------------------------------------------------------------------
    ; Wait until the PSF ServiceHub is fully initialized.
    ;--------------------------------------------------------------------------

    if !ServiceHub.IsInitialized()

        Debug.Trace("[PSF] Adapter Manager: ServiceHub not initialized.")

        RegisterForSingleUpdate(1.0)

        return

    endif


    ;--------------------------------------------------------------------------
    ; Allocate adapter storage only after the ServiceHub is ready.
    ;
    ; This is deliberately the authoritative allocation point.
    ;--------------------------------------------------------------------------

    _adapters = new PSFAdapter[128]

    _adapterCount = 0


    ;--------------------------------------------------------------------------
    ; Manager is now ready to receive self-registration requests.
    ;--------------------------------------------------------------------------

    _initialized = True


    Debug.Trace("[PSF] Adapter Manager initialized.")

    Debug.Trace("[PSF] Adapter Manager waiting for external adapters to self-register.")

EndFunction


;==============================================================================
; ADAPTER REGISTRATION
;==============================================================================

Int Function RegisterAdapter(PSFAdapter akAdapter)

    Debug.Trace("[PSF] RegisterAdapter called.")


    ;--------------------------------------------------------------------------
    ; Validate adapter reference.
    ;--------------------------------------------------------------------------

    if akAdapter == None

        Debug.Trace("[PSF] Adapter Manager ERROR: Adapter is NONE.")

        return -1

    endif


    ;--------------------------------------------------------------------------
    ; Manager must be initialized before accepting registrations.
    ;--------------------------------------------------------------------------

    if !_initialized

        Debug.Trace("[PSF] Adapter Manager: Manager not initialized yet.")

        return -1

    endif


    ;--------------------------------------------------------------------------
    ; Check for duplicate registration.
    ;--------------------------------------------------------------------------

    Int i = 0

    While i < _adapterCount

        if _adapters[i] == akAdapter

            Debug.Trace("[PSF] Adapter already registered.")

            return i

        endif

        i += 1

    EndWhile


    ;--------------------------------------------------------------------------
    ; Capacity check.
    ;--------------------------------------------------------------------------

    if _adapterCount >= 128

        Debug.Trace("[PSF] Adapter Manager ERROR: Maximum of 128 adapters reached.")

        return -1

    endif


    ;--------------------------------------------------------------------------
    ; Store adapter.
    ;--------------------------------------------------------------------------

    Int slot = _adapterCount

    _adapters[slot] = akAdapter

    _adapterCount += 1


    Debug.Trace("[PSF] External adapter registered.")

    Debug.Trace("[PSF] Adapter Slot = " + slot)

    Debug.Trace("[PSF] Adapter ID = " + akAdapter.GetAdapterID())

    Debug.Trace("[PSF] Adapter Name = " + akAdapter.GetAdapterName())


    ;--------------------------------------------------------------------------
    ; Inject ServiceHub into adapter.
    ;--------------------------------------------------------------------------

    Debug.Trace("[PSF] Injecting ServiceHub into adapter.")

    akAdapter.SetServiceHub(ServiceHub)


    ;--------------------------------------------------------------------------
    ; Initialize external adapter.
    ;--------------------------------------------------------------------------

    Debug.Trace("[PSF] Initializing external adapter.")

    akAdapter.Initialize()

    Debug.Trace("[PSF] External adapter initialization requested.")


    ;--------------------------------------------------------------------------
    ; Discover adapter-provided states and values.
    ;--------------------------------------------------------------------------

    DiscoverAdapter(akAdapter)


    ;--------------------------------------------------------------------------
    ; Mark adapter registration complete.
    ;--------------------------------------------------------------------------

    akAdapter.MarkRegistered()


    Debug.Trace("[PSF] Adapter registration complete.")

    Debug.Trace("[PSF] Adapter Slot = " + slot)


    return slot

EndFunction

;==============================================================================
; REFRESH ADAPTER STATES
;==============================================================================
Bool Function RefreshAdapterStates(PSFAdapter akAdapter)

    if !_initialized
        Debug.Trace("[PSF] Adapter Manager: Cannot refresh before initialization.")
        return False
    endif

    if akAdapter == None
        Debug.Trace("[PSF] Adapter Manager: Cannot refresh NONE adapter.")
        return False
    endif

    ; Confirm that this adapter is already registered.
    Int i = 0

    While i < _adapterCount

        if _adapters[i] == akAdapter

            if ServiceHub == None
                return False
            endif

            PSFRegistry registry = ServiceHub.GetRegistry()

            if registry == None
                return False
            endif

            if registry.IsLocked()
                Debug.Trace("[PSF] Adapter Manager: Registry locked, refresh rejected.")
                return False
            endif

            Debug.Trace("[PSF] Adapter Manager: Refreshing adapter states: " + akAdapter.GetAdapterID())

            DiscoverAdapter(akAdapter)

            return True

        endif

        i += 1

    EndWhile

    Debug.Trace("[PSF] Adapter Manager: Refresh rejected, adapter not registered.")

    return False

EndFunction


;==============================================================================
; ADAPTER DISCOVERY
;==============================================================================

Function DiscoverAdapter(PSFAdapter akAdapter)

    if akAdapter == None

        return

    endif


    Debug.Trace("[PSF] ----------------------------------------")

    Debug.Trace("[PSF] Discovering External Adapter")


    ;--------------------------------------------------------------------------
    ; Adapter information.
    ;--------------------------------------------------------------------------

    String adapterID = akAdapter.GetAdapterID()

    String adapterName = akAdapter.GetAdapterName()


    Debug.Trace("[PSF] Adapter ID = " + adapterID)

    Debug.Trace("[PSF] Adapter Name = " + adapterName)

    Debug.Trace("[PSF] Adapter Version = " + akAdapter.GetAdapterVersion())


    ;--------------------------------------------------------------------------
    ; Obtain Registry.
    ;--------------------------------------------------------------------------

    PSFRegistry registry = ServiceHub.GetRegistry()


    if registry == None

        Debug.Trace("[PSF] Adapter Manager ERROR: Registry unavailable.")

        return

    endif


    ;==============================================================================
    ; BOOLEAN STATES
    ;==============================================================================

    Int stateCount = akAdapter.GetStateCount()


    Debug.Trace("[PSF] Adapter State Count = " + stateCount)


    Int i = 0


    While i < stateCount

        String namespace = akAdapter.GetStateNamespace(i)

        String name = akAdapter.GetStateName(i)


        Debug.Trace("[PSF] State [" + i + "]")

        Debug.Trace("[PSF]     Namespace = " + namespace)

        Debug.Trace("[PSF]     Name = " + name)

        Debug.Trace("[PSF]     Type = Bool")


        if namespace != ""

            registry.RegisterStateWithType(namespace, name, adapterName, "External", "Bool")

        endif


        i += 1

    EndWhile


    ;==============================================================================
    ; NUMERIC / VALUE STATES
    ;==============================================================================

    Int valueCount = akAdapter.GetValueCount()


    Debug.Trace("[PSF] Adapter Value Count = " + valueCount)


    i = 0


    While i < valueCount

        String valueNamespace = akAdapter.GetValueNamespace(i)

        String valueName = akAdapter.GetValueName(i)

        String valueType = akAdapter.GetValueType(i)


        Debug.Trace("[PSF] Value [" + i + "]")

        Debug.Trace("[PSF]     Namespace = " + valueNamespace)

        Debug.Trace("[PSF]     Name = " + valueName)

        Debug.Trace("[PSF]     Type = " + valueType)


        ;--------------------------------------------------------------------------
        ; IMPORTANT:
        ;
        ; GetValueNamespace() returns the COMPLETE canonical PSF namespace.
        ;
        ; Do NOT append valueName.
        ;
        ; Example:
        ;
        ;     valueNamespace = wetfunction.player.wetness
        ;     valueName      = Wetness
        ;
        ; Correct:
        ;
        ;     wetfunction.player.wetness
        ;
        ; Incorrect:
        ;
        ;     wetfunction.player.wetness.Wetness
        ;
        ;--------------------------------------------------------------------------

        if valueNamespace != ""

            String fullNamespace = valueNamespace


            Debug.Trace("[PSF]     Full Namespace = " + fullNamespace)


            registry.RegisterStateWithType(fullNamespace, valueName, adapterName, "External", valueType)

        endif


        i += 1

    EndWhile


    Debug.Trace("[PSF] Adapter discovery complete.")

    Debug.Trace("[PSF] ----------------------------------------")

EndFunction


;==============================================================================
; ACCESSORS
;==============================================================================

Int Function GetAdapterCount()

    return _adapterCount

EndFunction


PSFAdapter Function GetAdapterByIndex(Int aiIndex)

    if aiIndex < 0

        return None

    endif


    if aiIndex >= _adapterCount

        return None

    endif


    return _adapters[aiIndex]

EndFunction


;==============================================================================
; NUMERIC VALUE ACCESS
;==============================================================================

Float Function GetNumericValue(String asNamespace)

    if asNamespace == ""

        return 0.0

    endif


    Int i = 0


    While i < _adapterCount

        PSFAdapter adapter = _adapters[i]


        if adapter != None

            Int valueCount = adapter.GetValueCount()

            Int valueIndex = 0


            While valueIndex < valueCount

                String valueNamespace = adapter.GetValueNamespace(valueIndex)


                if valueNamespace == asNamespace

                    return adapter.GetNumericValue(valueIndex)

                endif


                valueIndex += 1

            EndWhile

        endif


        i += 1

    EndWhile


    return 0.0

EndFunction


;==============================================================================
; STATUS
;==============================================================================

Bool Function IsInitialized()

    return _initialized

EndFunction


;==============================================================================
; DIAGNOSTICS
;==============================================================================

Function DumpAdapters()

    Debug.Trace("[PSF] ========================================")

    Debug.Trace("[PSF] Registered External Adapters = " + _adapterCount)


    if _adapters == None

        Debug.Trace("[PSF] Adapter storage = NONE")

        Debug.Trace("[PSF] ========================================")

        return

    endif


    Debug.Trace("[PSF] Adapter Storage Capacity = " + _adapters.Length)


    Int i = 0


    While i < _adapterCount

        PSFAdapter adapter = _adapters[i]


        if adapter != None

            Debug.Trace("[PSF] Adapter [" + i + "]")

            Debug.Trace("[PSF] ID = " + adapter.GetAdapterID())

            Debug.Trace("[PSF] Name = " + adapter.GetAdapterName())

            Debug.Trace("[PSF] Version = " + adapter.GetAdapterVersion())

            Debug.Trace("[PSF] Initialized = " + adapter.IsInitialized())

            Debug.Trace("[PSF] Registered = " + adapter.IsRegistered())

        endif


        i += 1

    EndWhile


    Debug.Trace("[PSF] ========================================")

EndFunction


;==============================================================================
; END
;==============================================================================

