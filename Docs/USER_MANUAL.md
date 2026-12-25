# Argus v0.2.2 Beta - Live API user guide update

## What has changed?

Argus can validate supported API functions directly against the running game when a saved or imported configuration refers to a function missing from the local catalogue.

The catalogue remains the normal way to discover and select functions. Live validation does not make every Papyrus function safe or technically supported.

## Importing portable API configurations

1. Install the mods required by the package.
2. Start Skyrim through SKSE and allow Argus to initialize.
3. Open Argus Package Manager.
4. Select the portable package and import it.
5. Review the imported inputs and actions in their configuration pages.
6. Test the configurations before using them in rules.

Argus checks supported function signatures, argument types and target requirements. Missing functions, incompatible definitions and unresolved persistent references can be rejected.

Compatible existing configurations may be reused and enabled rather than duplicated.

## Specific Actor and ObjectReference arguments

A specific reference can be shared when it is backed by an installed plugin and can be resolved using that plugin's local FormID.

The receiving user must have the required plugin installed. Temporary or unresolved references are not supported for portable specific action arguments.

## Exporting API configurations

Open Argus Package Manager, select API Packages, enter a package name and choose Export All Saved APIs.

Portable export validates all selected configurations. An incompatible entry may prevent the entire export.

## Troubleshooting

Allow Argus to finish initialization before importing or exporting packages. Exit the MCM when testing actions that require active gameplay.

Always back up your saves and JCUser configurations before updating or importing packages.

---

# Argus — User Manual & Configuration Guide
## v0.2.0 Beta — release update supplement, 19 December 2026

Companion to the 26-page crimson illustrated RC1D manual dated 7 December 2026. This is a chapter-aligned update manuscript, not a replacement for its illustrations or verified menu screenshots. This supplement reflects the frozen 19 December source snapshot; the illustrated PDF still needs a separate refresh.

### 1. Welcome to Argus
Argus is a configurable player-state framework. Inputs observe Skyrim, rules evaluate what they receive, and actions perform the configured response. It does not dictate gameplay or require a particular external integration. You can start with a single rule and add more as you learn.

### 2. Installing and updating
Use your usual mod manager and the matching published Skyrim/SKSE build. Before upgrading, close Skyrim and copy your saves and the entire JCUser directory (see chapter 14). Install the full matching release; do not manually mix compiled scripts and bridge binaries from different builds. Requirements include a compatible Skyrim/SKSE runtime, SkyUI, JContainers and iWant Widgets. Confirm exact supported versions before installing. There is no verified universal mid-save uninstall procedure.

### 3. Understanding the MCM
Think in three groups: inputs, rules and actions. The configuration/editor pages create reusable inputs and actions; Boolean and Numeric rules select these; the Package Manager imports/exports configurations. The API Catalogue helps find existing functions or game records. Boolean and Numeric Rules use a two-column layout and one registered rule per page; use Next Page and Previous Page to browse.

### 4. Understanding inputs
A Boolean input returns True/False (e.g. player is sneaking); a Numeric input returns Int/Float (e.g. current gold or stamina percentage). Native/player states are available without creating a separate API Input where supported. API Inputs are saved configurations of supported game functions. Use only the right rule type. An unavailable or uninitialized input is not proof of False.

### 5. Creating an API Input
Open the API Input/Adapter creator. Search across all scripts or restrict to a specific script. Pick an eligible Bool, Int or Float function, then choose the target and any arguments. Verify manual test result before saving and enabling. The catalogue is broader than the eligible runtime function set. If a function does not appear, broaden the scope, narrow the search terms or check that your installed mod is present. Use the selected function metadata to configure the target and arguments.

### 6. Configuring a function
Global functions may not need an instance; instance methods require a suitable target (often Player). An argument is extra information: an actor value name, an item record, a faction, or another reference, depending on the function. A Form ID is not interchangeable with every argument type. Review targets and arguments whenever you switch functions. Test trusted functions only; return values do not imply that a function is read-only.

### 7. Game record catalogue
The catalogue discovers supported records in installed plugins. Supported ESM/ESP/ESL records can include spells, items, factions and perks. Manual identifiers use the expected plugin/local-ID format where applicable. A catalogue result does not guarantee runtime validity; reference versus base-form requirements matter. Keep the separate Offline API Reference for function-specific argument guidance.

### 8. Your first API Input
Use Actor.GetGoldAmount with player target and no additional arguments if eligible. Save as Player Gold, verify the returned amount against inventory, then choose it in a Numeric rule. If testing gets stuck at the warning or returns no result, cancel/close the menu and record what happened rather than repeatedly submitting requests. An end-to-end test of every manual API path has not been completed for the frozen build.

### 9. Creating Boolean and Numeric rules

| Field | Meaning |
|---|---|
| Rule Name | Descriptive label for the rule list; separate from message text. |
| Input / state | Which game value to monitor. |
| Inverted Value / comparison | Boolean: unchecked requires True, checked requires False. Numeric: select the comparison or change operator. |
| Action | What Argus should perform. |
| Execution Mode / Interval | One-time or recurring behaviour and applicable timing. |
| Debug Notification | Optional exact notification in bridge log for supported paths. |
| HUD Notification | Optional in-game notification for supported paths. |
| Notification Text | Message payload; preserve exact text for external listeners. |
| Enabled | Whether the rule is active. An input/action dependency may independently be disabled. |

**Example: Sneaking notification.** Choose the built-in sneaking state, Inverted Value unchecked, one-time execution, Notification action, and text `Player started sneaking`. Enable HUD Notification for visible text or Debug Notification for a log entry. Test by entering/exiting sneaking in game. For a supported API Action you may enable Debug Notification on the same rule, supply the exact message, and leave HUD Notification off. No additional notification rule is necessary on the tested API action path.

**Numeric example:** monitor a compatible health-percentage Float and choose Less Than 0.4 if the function returns a fraction from 0 to 1 (40%). Verify the function's actual unit and threshold in game; do not enter 40 into a fractional input. Numeric conditions belong on Numeric rules, never Boolean rules.

**Recurring rules:** use restrained intervals and verify the required condition stays valid. Current development build needs testing for initial False conditions. Do not assume a rule will recur simply because False is the expected value at startup.

**Editor:** one registered rule is displayed per page. Use search (where available) and next/previous page; if a row is missing, compare the registered count and report it. A missing UI row does not establish that the rule was deleted.

### 10. Understanding actions and notifications
Built-in actions are predefined operations. API Actions invoke supported functions configured by the player. The native queue accepts jobs and later reports execution outcome. A successful queue operation is not proof an external mod produced the expected effect.

For the built-in Notification action invoked by a registered rule, the frozen source reads that rule’s Debug and HUD notification flags independently. Calls outside a registered rule context retain legacy defaults. Other supported rule actions use a separate notification path. HUD Notification does not suppress messages produced independently by an external API or another mod. Debug notification text is distinct from diagnostic logging. The complete four-combination matrix has not been independently tested.

### 11. Creating API Actions
Search for a trusted function; choose target and arguments, manually test, save, then use it in a single rule. Example: Actor.RestoreActorValue with a player target, actor value Stamina and a deliberately small amount. Test on a backup save and verify the actual result before automating. Do not assume every catalogue function is executable or safe to repeat.

### 12. Practical gameplay examples
Start small: first-person camera on combat if the built-in action is available; low-gold notification from a Numeric rule; a simple keyboard/control-triggered action if supported. For temporary state changes, use distinct entry and exit rules when needed. Test each action independently before enabling multiple rules. No example implies that every mod combination has been tested.

### 13. Other Skyrim mods and external tools
PSF Adapters provide dedicated mod integration. API Adapters invoke supported game functions. A discovered custom function is not guaranteed eligible. For external applications, the generic bridge notification is an optional integration mechanism. Example marker: `[ARGUS NOTIFICATION] Player started sneaking`. The external application decides what to do with the message. Argus does not contain Persona/Fuz-specific speech, mood, or XML logic.

### 14. Sharing, exporting and backing up configurations
Portable rule packages are JSON files for shareable rule definitions and relevant dependency information. Export selected rules in Package Manager; import compatible packages and inspect required input/action dependencies. Back up before attempting import, review duplicate/conflict warnings and enable only intended rules. Do not edit permanent local IDs to match another user's system. Import recovery has been tested in the user’s installation; a controlled clean-install export/import round-trip is still recommended.

Default user directory (may be redirected):
```
%USERPROFILE%\Documents\My Games\Skyrim Special Edition\JCUser\
```
Rule definitions: `Argus_GlobalRules.A.json`, `.B.json`, `.state.json`, `.seed.json`. The state revision identifies the committed database revision; retain both slots and pointer together. Saved API Inputs: `PSF_APIAdapters.json`. Saved API Actions: `PSF_APIActions.json`. API favourites: `PSF_APIFavourites.json`. Portable rule packages typically reside in `JCUser\PSFRulePackages\` (verify your MCM export destination). Close Skyrim before copying/restoring any files. Do not replace the active database piecemeal.

### 15. Testing configurations
Test one input, confirm its value, manually test the selected action, then enable one rule. Close menu, change state in game, and check the expected result. For integration, check the exact notification appears in the native bridge log. Repeat entry/exit transitions. Test reloading a save and restarting Skyrim to confirm persistence, not just immediate behaviour.

### 16. Troubleshooting and performance
- No result: check input and action are enabled, correct return type, target/arguments and rule execution mode. If a manual test stalls, avoid repeated request submissions.
- No notification: check message, relevant action/notification settings and whether the rule actually met its condition. Use the correct bridge log; queue diagnostics do not substitute for the exact message.
- No visible rule: compare registered counts, pages and search; inspect saved database only with care. Do not delete/recreate duplicates to compensate for a UI issue.
- Slow responsiveness: check how many API Inputs are actively polled, their intervals, rule count and diagnostics. Begin with a low concurrent request capacity; the normal default is 1 when a valid configuration has no saved pollingCapacity setting. Existing settings are retained; missing or invalid configuration falls back to 8. Use Settings to adjust Maximum Concurrent Requests (1–32). Native state, rule dispatch and action completion are separate timings.
- No current state: avoid assuming unknown means False. Check provider and input configuration.

### 17. Frequently asked questions
**Do I need two rules to trigger an API action and notify another program?** Not on the tested API-action path: use one rule with the chosen action and Debug Notification enabled. The built-in Notification action handles its own output and reads the registered rule switches.

**Can I rename a rule?** Yes; keep Notification Text unchanged when an external program matches that string.

**Can I hide all notifications?** The independent controls are intended to do this for supported paths. For the built-in Notification action, both flags are applied when a registered rule context is supplied. External mods may produce their own messages independently.

**Does Argus replace Papyrus?** No. The native SKSE bridge supports runtime services and API execution while Papyrus remains part of MCM/rule coordination.

**Does a successful import guarantee gameplay compatibility?** No. Verify dependencies, enable only intended rules, and test.

### 18. Release verification
The frozen snapshot passed archive integrity, manifest hash, PSC/PEX pairing and ESP reference checks. The user reported successful API action recovery and save/reload behaviour. Diagnostics remain enabled by design. Clean-install compatibility, all notification switch combinations, all manual API tests, recurring initial-False behavior and a controlled package round-trip are not independently certified. Report issues with reproduction steps and current logs.

### 19. Additional documentation
Maintain separate documents for the beginner player guide, offline API reference, developer/integration guide, changelog and package notes. Reference/catalogue counts are build dependent; do not reuse old totals as current metrics without regenerating the catalogue. Persona is documented independently. The optional Argus API Catalogue Scanner has its own [user guide](Tools/APICatalogueScanner/USER_MANUAL.md); normal players do not need to run it when a compatible catalogue is already installed. It scans Papyrus source, not the native plugin-record catalogue, and is not a runtime eligibility test.

### 20. Getting started quickly
One input. One condition. One action. Test it in game. Only then add another. For external integration, verify the precise message without changing the rule name/speech slot unless intentionally required. Keep a backup of the configuration and game saves.

### Additional configuration notes

**Numeric change rules.** Create an enabled numeric input and choose the corresponding Numeric Rules input. Select *Value increased*, *Value decreased*, or *Value changed*. The first valid published value establishes the baseline. A subsequent qualifying change produces one action. Threshold, interval and recurring mode do not apply to these operators; use one-time execution. Example: a numeric statistic counter can trigger on an increase. Verify the exact statistic and sampling interval. One increase observed by Argus is not necessarily one underlying event if polling batches several increments.

**Independent notifications.** Rule Name is for navigation. Notification Text is the message. Debug Notification is intended for the bridge notification stream; HUD Notification is for in-game presentation. Test both on and off, individually and together, for the selected action. An action completion acknowledgement is not proof of successful third-party execution.

**Package recovery and missing APIs.** A rule can exist while its API action cannot be resolved by the runtime manager. Do not delete action definitions or reimport over an active package merely to repair a missing label. Verify the saved definitions, manager readiness, permanent local IDs, and package content. If import reports ServiceHub unavailable, capture the current diagnostics, back up the database, and check the matching installation. Do not bypass validation or overwrite the A/B databases independently.

**Two-column rule pages.** Creation/import controls are on the left and registered-rule controls on the right. Use Previous Page and Next Page to view the next individual rule. Some symbols may not display in the collapsed operator field; select the field to inspect the available choices.

The illustrated PDF should be updated using current MCM captures; this supplement does not claim that all layout edge cases have been resolved.
