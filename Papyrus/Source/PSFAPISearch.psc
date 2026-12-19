Scriptname PSFAPISearch Hidden

; Argus RC1F.1C
; Native API catalogue search interface

Bool Function IsReady() Global Native

Int Function GetScriptCount() Global Native

Int Function GetFunctionCount() Global Native

Int[] Function SearchScripts(String asSearch, Int aiCategory, String[] asFavourites) Global Native

Int[] Function SearchFunctions(String asSearch, Int aiScriptScope) Global Native

String Function GetScriptName(Int aiIndex) Global Native

String Function GetFunctionName(Int aiIndex) Global Native

Int Function GetFunctionScriptIndex(Int aiIndex) Global Native

Int Function GetFunctionLocalIndex(Int aiIndex) Global Native

; Exact internal resolution; -1 means not found. Function result is local.
Int Function FindScriptExact(String asName) Global Native
Int Function FindFunctionExact(Int aiScriptIndex, String asName) Global Native
