# Argus Player State Framework — v0.2.2 Beta
Mature Content Notice

Argus Player State Framework - v0.2.2 Beta is intended for mature audiences and may include strong language, profanity and mature dialogue themes. User-created catalogues may contain additional mature content.

Argus lets you build gameplay automation in Skyrim through the Mod Configuration Menu (MCM). Monitor a player state or API input, define a condition and choose an action. No voice mod or Persona installation is required by Argus itself.

## Features

- Built-in player states, movement, weapon state and configurable keyboard inputs.
- Searchable Papyrus API catalogue and native game-record argument catalogue.
- Reusable saved Boolean and Numeric API inputs and API actions.
- Live runtime signature validation for eligible saved and imported APIs missing from the local catalogue.
- Portable API packages with verified persistent reference arguments and reference-aware duplicate matching.
- Boolean conditions with an **Inverted Value** option, six numeric comparisons and three numeric change operators.
- One-time or recurring execution for eligible conditions.
- Separate rule names, notification text, debug-log notifications and HUD notifications.
- Portable JSON rule packages with dependency validation and local ID remapping.
- Two-column rule pages with one registered rule per page.

Argus combines Papyrus configuration and rule coordination with a native SKSE bridge. API discovery is not a guarantee that a function can be invoked at runtime. Test trusted functions before automating them.

## Requirements and installation

The installation uses Skyrim Special Edition, a compatible SKSE runtime, SkyUI (MCM), JContainers and iWant Widgets. Use the exact supported dependency versions listed with the published download. A full runtime compatibility matrix has not been established by this archive audit.

1. Back up your saves and Skyrim JCUser directory with the game closed.
2. Install the complete matching release through your mod manager. The archive's Data folder contains the game plugin, compiled scripts, source scripts, native bridge and catalogues.
3. Ensure PSF_Framework.esp and required masters are enabled.
4. Launch Skyrim through SKSE and allow Argus to initialize. Open Argus [PSF] in MCM.

Do not mix scripts or DLLs from different builds. Do not assume that uninstalling from an active save is safe.

## Create your first rule

1. Open Boolean Rules and select the PSF Adapter input type.
2. Select Sneaking as the state.
3. Leave Inverted Value unchecked (the rule requires True).
4. Select the built-in Notification action and Once execution.
5. Give the rule a name and a notification message. Enable HUD Notification to display it, or Debug Notification to write the message to the bridge log.
6. Create the rule, check that it is enabled and close the menu.
7. Enter sneaking in game and observe the result.

To respond to leaving sneaking, create a separate rule with Inverted Value checked. For numeric inputs, use Numeric Rules and choose a comparison or change operator.

## Sharing and persistence

Export compatible rules through Argus Package Manager. Review dependencies and conflicts before importing; local action and input IDs are resolved during import. No package compatibility with every external mod configuration is implied.

Global rule definitions and API configurations live in Skyrim's JCUser directory, normally under Documents/My Games/Skyrim Special Edition/JCUser. Back up the entire directory with Skyrim closed. Do not replace individual A/B database files or recreate rules just because an MCM lookup fails.

The native bridge log is normally found at Documents/My Games/Skyrim Special Edition/SKSE/PSF SKSE Bridge.log. Exact notification messages use the [ARGUS NOTIFICATION] prefix. Diagnostic and action queue messages are separate. Development diagnostics are retained in this release candidate to support troubleshooting.

## Optional tools and integrations

- **Argus API Catalogue Scanner:** optional standalone Papyrus source scanning tool, distributed under Argus. Ordinary users with a working catalogue do not need to run it. It does not determine runtime eligibility.
- **Argus Persona:** separate optional application/mod requiring Argus; it consumes generic notification messages. Argus does not contain Persona-specific speech, mood or XML logic.

## Documentation

See USER_MANUAL_UPDATE.md for the updated chapter-by-chapter configuration guidance, and the existing illustrated Player Guide and Offline API Reference for additional examples. The illustrated PDF requires a separate refresh.

Source repository: https://github.com/Goldtime87/SkyrimPlayerStateFrameWork

Release baseline: 19 December 2026. Public version: 0.2.0-beta. Exact runtime compatibility and licence notices must be confirmed before publishing.
