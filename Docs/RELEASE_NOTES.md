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

# Argus Player State Framework — v0.2.0 Beta release notes

This update makes it easier to configure rules, reuse API actions and share gameplay automation.

- Name rules independently of notification text.
- Use Inverted Value to react when a Boolean state becomes False.
- React to numeric increases, decreases and changes, not just thresholds.
- Choose independently whether a rule writes a notification to the bridge log or displays one in game.
- Navigate the updated Boolean and Numeric rule pages.
- Benefit from fixes to API action configuration recovery, ServiceHub lookup, keyboard storage and package handling.
- Start with a default of one concurrent API polling request for a new configuration.

Argus remains mod-agnostic. The optional Catalogue Scanner will be distributed under Argus. Persona will be released separately and requires Argus.

Before updating, back up your saves and JCUser configuration directory. Install the complete matching release and verify your saved actions and rules after restarting Skyrim. Diagnostics remain available to help diagnose issues.

