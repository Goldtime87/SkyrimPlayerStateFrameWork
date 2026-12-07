
Scriptname PSFProviderManager extends Quest

;==============================================================================
; Player State Framework (PSF)
;------------------------------------------------------------------------------
; Script:
;     PSFProviderManager.psc
;
; Purpose:
;     Manages PSF providers and waits for all registered providers to become
;     ready before allowing the framework to continue.
;
; Version:
;     1.3.0
;
; Changes:
;     - Provider readiness is now checked explicitly.
;     - Provider Manager no longer becomes ready merely because providers were
;       registered.
;     - Initialization can safely retry while PSF services become available.
;     - Provider enumeration retained.
;     - ContainsProvider() retained.
;     - Framework inspection support retained.
;
;==============================================================================


;==============================================================================
; PRIVATE MEMBERS
;==============================================================================

Bool _initialized = False
Bool _initializing = False
Bool _providersReady = False

Int _providerCount = 0

PSFProviderBase[] _providers


;==============================================================================
; REFERENCES
;==============================================================================

PSFMovementProvider Property MovementProvider Auto
PSFServiceHub Property ServiceHub Auto


;==============================================================================
; LIFECYCLE
;==============================================================================

Event OnInit()

    Debug.Trace("[PSF] Provider Manager starting...")

    _providers = new PSFProviderBase[32]

    RegisterForSingleUpdate(1.0)

EndEvent


;==============================================================================
; INITIALIZATION
;==============================================================================

Function Initialize()

    if _initialized

        Debug.Trace("[PSF] Provider Manager already initialized.")
        return

    endif


    if _initializing

        Debug.Trace("[PSF] Provider Manager initialization already in progress.")
        return

    endif


    _initializing = True


    ; Recover provider storage if OnInit was missed.
    if _providers == None
        _providers = new PSFProviderBase[32]
    endif



    ;----------------------------------------------------------------------
    ; Service Hub
    ;----------------------------------------------------------------------

    if ServiceHub == None

        Debug.Trace("[PSF] Provider Manager waiting for Service Hub.")

        _initializing = False
        RegisterForSingleUpdate(1.0)
        return

    endif


    ;----------------------------------------------------------------------
    ; Service Hub initialization
    ;----------------------------------------------------------------------

    if !ServiceHub.IsInitialized()

        Debug.Trace("[PSF] Provider Manager waiting for Service Hub initialization.")

        _initializing = False
        RegisterForSingleUpdate(1.0)
        return

    endif


    ;----------------------------------------------------------------------
    ; Register default providers only once
    ;----------------------------------------------------------------------

    if _providerCount == 0

        RegisterDefaultProviders()

    endif


    ;----------------------------------------------------------------------
    ; Initialize providers
    ;----------------------------------------------------------------------

    InitializeProviders()


    ;----------------------------------------------------------------------
    ; Check provider readiness
    ;----------------------------------------------------------------------

    if !AreAllProvidersReady()

        Debug.Trace("[PSF] Provider Manager waiting for providers.")

        _providersReady = False
        _initializing = False

        RegisterForSingleUpdate(0.5)

        return

    endif


    ;----------------------------------------------------------------------
    ; Providers are ready
    ;----------------------------------------------------------------------

    _providersReady = True
    _initialized = True
    _initializing = False


    Debug.Trace("[PSF] All providers ready.")

    DumpProviders()

    Debug.Trace("[PSF] Provider Manager initialized.")

EndFunction


;==============================================================================
; DEFAULT PROVIDERS
;==============================================================================

Function RegisterDefaultProviders()

    if MovementProvider != None

        RegisterProvider(MovementProvider)

    else

        Debug.Trace("[PSF] WARNING: Movement Provider missing.")

    endif

EndFunction


;==============================================================================
; PROVIDER REGISTRATION
;==============================================================================

Bool Function RegisterProvider(PSFProviderBase akProvider)

    Debug.Trace("[PSF RECOVERY] Provider count = " + _providerCount + ", Array length = " + _providers.Length)

    if _providers.Length == 0
        _providers = new PSFProviderBase[32]
        _providerCount = 0
        Debug.Trace("[PSF RECOVERY] Provider storage allocated. Length = " + _providers.Length)
    endif

    if akProvider == None

        Debug.Trace("[PSF] Cannot register empty provider.")

        return False

    endif


    ;----------------------------------------------------------------------
    ; Prevent duplicate registration
    ;----------------------------------------------------------------------

    Int i = 0

    While i < _providerCount

        if _providers[i] == akProvider

            Debug.Trace("[PSF] Provider already registered: " + akProvider.GetProviderName())

            return False

        endif

        i += 1

    EndWhile


    ;----------------------------------------------------------------------
    ; Check capacity
    ;----------------------------------------------------------------------

    if _providerCount >= _providers.Length

        Debug.Trace("[PSF] Provider capacity reached.")

        return False

    endif


    ;----------------------------------------------------------------------
    ; Register provider
    ;----------------------------------------------------------------------

    _providers[_providerCount] = akProvider

    Debug.Trace("[PSF] Provider registered: " + akProvider.GetProviderName())

    _providerCount += 1

    return True

EndFunction


;==============================================================================
; PROVIDER INITIALIZATION
;==============================================================================

Function InitializeProviders()

    if ServiceHub == None

        Debug.Trace("[PSF] ERROR: Provider Manager has no ServiceHub.")

        return

    endif


    Int i = 0

    While i < _providerCount

        PSFProviderBase provider = _providers[i]


        if provider != None

            if !provider.IsInitialized()

                Debug.Trace("[PSF] Initializing provider: " + provider.GetProviderName())

                provider.Initialize(ServiceHub)

            else

                Debug.Trace("[PSF] Provider already initialized: " + provider.GetProviderName())

            endif

        endif


        i += 1

    EndWhile

EndFunction


;==============================================================================
; PROVIDER READINESS
;==============================================================================

Bool Function AreAllProvidersReady()

    if _providerCount == 0

        Debug.Trace("[PSF] No providers registered.")

        return False

    endif


    Int i = 0


    While i < _providerCount

        PSFProviderBase provider = _providers[i]


        if provider == None

            Debug.Trace("[PSF] Provider [" + i + "] is NONE.")

            return False

        endif


        if !provider.IsInitialized()

            Debug.Trace("[PSF] Provider not initialized: " + provider.GetProviderName())

            return False

        endif


        if !provider.IsReady()

            Debug.Trace("[PSF] Provider not ready: " + provider.GetProviderName())

            return False

        endif


        i += 1

    EndWhile


    return True

EndFunction


;==============================================================================
; STATUS
;==============================================================================

Bool Function IsInitialized()

    return _initialized

EndFunction


Bool Function AreProvidersReady()

    return _providersReady

EndFunction


;==============================================================================
; DIAGNOSTICS
;==============================================================================

Function DumpProviders()

    Debug.Trace("[PSF] Provider Count: " + _providerCount)


    Int i = 0


    While i < _providerCount

        PSFProviderBase provider = _providers[i]


        if provider != None

            Debug.Trace("[PSF] Provider [" + i + "]: " + provider.GetProviderName())
            Debug.Trace("[PSF]    Initialized = " + provider.IsInitialized())
            Debug.Trace("[PSF]    Ready = " + provider.IsReady())

        endif


        i += 1

    EndWhile

EndFunction


;==============================================================================
; INFORMATION
;==============================================================================

Int Function GetProviderCount()

    return _providerCount

EndFunction


;==============================================================================
; PROVIDER ENUMERATION
;==============================================================================

PSFProviderBase Function GetProviderByIndex(Int aiIndex)

    if aiIndex < 0

        return None

    endif


    if aiIndex >= _providerCount

        return None

    endif


    return _providers[aiIndex]

EndFunction


String Function GetProviderNameByIndex(Int aiIndex)

    PSFProviderBase provider = GetProviderByIndex(aiIndex)


    if provider == None

        return ""

    endif


    return provider.GetProviderName()

EndFunction


;==============================================================================
; LOOKUP
;==============================================================================

Bool Function ContainsProvider(String asProviderName)

    if asProviderName == ""

        return False

    endif


    Int i = 0


    While i < _providerCount

        PSFProviderBase provider = _providers[i]


        if provider != None

            if provider.GetProviderName() == asProviderName

                return True

            endif

        endif


        i += 1

    EndWhile


    return False

EndFunction


;==============================================================================
; UPDATE / RETRY
;==============================================================================

Event OnUpdate()

    if _initialized

        return

    endif


    Debug.Trace("[PSF] Provider Manager retrying initialization.")

    Initialize()

EndEvent

