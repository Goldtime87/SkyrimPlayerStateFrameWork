;=========================================================
; Player State Framework
; Foundation v1.0
;
; Script: PSFStateValue
;
; Purpose:
; Stores the current runtime value for a Player State.
;
; Responsibilities:
; - Store the current state value.
; - Reference a PSFStateDefinition by Identifier.
; - Never query Skyrim.
; - Never update itself.
; - Never register itself.
;
; Author:
; Player State Framework
;=========================================================

Scriptname PSFStateValue extends Quest

;---------------------------------------------------------
; Identity
;---------------------------------------------------------

String Property Identifier Auto

;---------------------------------------------------------
; Runtime Values
; Only ONE value should be used according to the
; corresponding PSFStateDefinition.ValueType.
;---------------------------------------------------------

Bool   Property BoolValue   Auto
Int    Property IntValue    Auto
Float  Property FloatValue  Auto
String Property StringValue Auto
Form   Property FormValue   Auto

;---------------------------------------------------------
; Version Information
;---------------------------------------------------------

Int Property Version = 1 Auto

;=========================================================
; End of Script
;=========================================================