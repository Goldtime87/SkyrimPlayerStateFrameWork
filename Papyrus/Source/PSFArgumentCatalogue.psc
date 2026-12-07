Scriptname PSFArgumentCatalogue Hidden

;==============================================================================
; Argus - Player State Framework
; PSFArgumentCatalogue
;
; Shared native catalogue interface for API Inputs and API Actions.
;
; Provides access to loaded plugins and searchable game records.
; Implemented by PSFSKSEBridge.dll.
;==============================================================================

;==============================================================================
; LOADED PLUGIN DISCOVERY
;==============================================================================

Bool Function IsCatalogueReady() Global Native

Int Function GetLoadedPluginCount() Global Native

String Function GetLoadedPluginName(Int aiIndex) Global Native


;==============================================================================
; SHARED ARGUMENT CATALOGUE SEARCH
;==============================================================================

Bool Function IsSearchReady() Global Native

; Returns total matches followed by up to 64 snapshot record indices.
; Element 0 is -1 when the search is unavailable or invalid.
; Element 0 is 0 when no matching records exist.
; Form type 0 searches all supported record types.
; An empty plugin name searches all loaded plugins.

Int[] Function SearchForms(String asSearch, String asPlugin, Int aiFormType) Global Native

;==============================================================================
; SNAPSHOT RECORD ACCESS
;==============================================================================

; Snapshot indices are temporary session identifiers.
; Persist plugin names and local Form IDs instead.

String Function GetRecordName(Int aiIndex) Global Native

String Function GetRecordEditorID(Int aiIndex) Global Native

String Function GetRecordPlugin(Int aiIndex) Global Native

String Function GetRecordLocalFormID(Int aiIndex) Global Native

Int Function GetRecordFormType(Int aiIndex) Global Native

