## v0.2.2 Beta - Live API and Portability Update (25 December 2026)

### Live API support

- Added native runtime signature inspection for global and instance API functions.
- Added support for importing, validating, polling and editing eligible saved API inputs whose function metadata is absent from the local catalogue.
- Added support for importing, validating, editing and executing eligible saved API actions without local catalogue function metadata.
- Retained the API catalogue for normal browsing, discovery and configuration.
- Retained supported argument, return-type and target validation.

### Portable packages

- Extended portable API and rule package validation to supported live API definitions.
- Added verified plugin-backed specific Actor and ObjectReference action arguments.
- Improved duplicate detection using persistent reference identity.
- Preserved local ID resolution during compatible package imports.
- Corrected export restrictions affecting supported persistent action references.

### Reliability and cleanup

- Improved API Adapter quest startup, registration and initialization handling.
- Improved configuration retention and runtime validation.
- Removed hardcoded development signature tests and polling test traces.
- Retained general diagnostics for troubleshooting.

### Testing

- Tested global and instance signature inspection, import, input polling, action execution, editing and saving.
- Exported a package containing 21 API inputs and 46 API actions.
- Reimported four selected configurations without creating duplicates.
- Recorded 15 successful queued action executions with an average queue-to-completion latency of 479 ms in one test environment.

### Known limitations

- Runtime support remains limited to supported signatures, targets and argument types.
- Package imports may enable existing compatible configurations.
- Initialization delays and API polling optimization remain areas for future development.
- Performance results depend on game load, configuration and Papyrus scheduling.

---

## v0.2.1 Beta - Maintenance Hotfix (20 December 2026)

- Fixed first-time API Action configuration initialization.
- Automatically creates and verifies a missing API action database.
- Fixed a failure preventing new users from saving API actions.
- Added visible error messages for failed action saves and updates.
- Includes the reduced API catalogue and matching search index.
- Retained existing API configurations, action IDs and diagnostics.
- Tested fresh installation, first action creation, package import,
  keyboard configuration and persistence after restarting Skyrim.
- Distributed as a maintenance update requiring v0.2.0 Beta.

---
# Argus Player State Framework — v0.2.0 Beta

19 December 2026 · v0.2.0-beta (preceded by v0.1.0 Beta RC1E). Merge into the existing changelog rather than replacing earlier history.

## Rules and interface
- Added independent rule names and notification text to Boolean and Numeric rules.
- Added independent Debug Notification and HUD Notification controls, including the built-in Notification action when invoked by a rule.
- Renamed Required Value to Inverted Value in the main Boolean Rules MCM. Unchecked requires True; checked requires False. Existing saved Boolean conditions and portable package semantics are unchanged.
- Reorganized the Boolean and Numeric rule editors into creation/import controls and paged registered-rule controls. The final source shows one registered rule per page.
- Added numeric change operators: Value increased (6), Value decreased (7), Value changed (8). Existing threshold operator IDs 0–5 retain their meaning. The first valid observation establishes the baseline; a qualifying sampled change dispatches one action.

## Runtime and portability
- Improved package preflight and remapping checks and ServiceHub recovery without bypassing database identity checks.
- Corrected the ServiceHub local FormID in the adapter, MCM and MCM data fallback paths.
- Fixed API action configuration retention during JSON loading and guarded readiness against missing configuration handles. Existing saved IDs remain intact.
- Corrected keyboard adapter array compatibility.
- Changed the normal API polling capacity default to 1 when a valid configuration lacks a saved setting. Existing saved settings remain unchanged; missing/invalid configuration fallback remains 8.
- Retained diagnostic logging for field troubleshooting.

## Release cleanup
- Removed two obsolete test quests and detached the retired Wetness Adapter; removed its stale Adapter Manager property.
- Excluded nine unmatched legacy/test source scripts, the obsolete Wetness PEX and three backup API catalogues from the release archive.
- Removed two redundant legacy SWF files after successful HUD testing. Retained the primary API catalogue, search index and optional legacy spell catalogue.
- The verified snapshot contains 56 matched PSC/PEX pairs, one ESP, one native DLL, two JSON catalogues, one TSV search index and a SHA256 manifest.

## Upgrade note
Back up saves and the entire JCUser directory before installing. Older versions may not understand operator IDs 6–8. Use the complete matching release, not isolated old scripts.

