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

