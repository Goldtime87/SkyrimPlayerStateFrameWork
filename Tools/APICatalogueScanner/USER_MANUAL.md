# Argus API Catalogue Scanner & Explorer v1.0

An optional companion tool for **Argus – Player State Framework v0.2.0 Beta**.

## 1. What these tools do

The scanner reads available Papyrus source scripts (`.psc`) and extracts
declarations of functions, events and properties, including parameter and
return types, inheritance and PSF adapter information. The Explorer is a
graphical catalogue browser and lets you choose which APIs are included in the
catalogue used by Argus.

Discovery is not proof of runtime compatibility. A discovered function may
require a specific mod, target object, parameters or native plugin. Argus must
support the invocation and the required dependencies must be installed.

The scanner does not decompile PEX files, unpack BSA archives, discover scripts
from running game memory or install a third-party mod. A mod that provides only
compiled scripts cannot be discovered using this tool unless matching source
files are made available.

## 2. Requirements and installation

- Windows, Python 3.10 or newer with Tkinter (Tcl/Tk). No extra pip packages are required.
- Argus PSF v0.2.0 Beta installed for in-game use.
- Accessible Papyrus source files matching the installed scripts.

Extract the archive to a writable folder, for example:
`Documents\Argus_API_Catalogue_Tools`. Do not copy the Python programs to
Skyrim's Data directory. They run independently of Skyrim.

If the launcher reports no Python installation, install Python and make sure
the `py` or `python` command is available. Check Tkinter with
`py -3 -m tkinter` (or `python -m tkinter`).

## 3. Scan your installed source scripts

1. Close Skyrim.
2. Double-click `Run_PSFAPIScanner.bat`.
3. Use the displayed default path if it matches your installation, or paste
   your own source directory. The default is:
   `C:\Program Files (x86)\Steam\steamapps\common\Skyrim Special Edition\Data\Scripts\Source`.
   Some installations use `Data\Source\Scripts` instead.
4. Choose a separate writable output folder, such as
   `Documents\Argus_API_Master` (enter the full absolute path). Pressing Enter
   retains the source folder as the output location, as in the original scanner.
5. Confirm with `y`. New scans run in full mode. For an existing catalogue, select
   **1 – Incremental Scan** or **2 – Full Rescan**.
6. Review counts, warnings and output paths. A zero-script scan leaves existing
   master outputs unchanged.

Incremental scans reuse unchanged source metadata; choose Full Rescan if the
source tree has been reorganized or you suspect stale entries. If the recorded
source folder differs, the tool automatically performs a full scan.

### Scanner output

| File | Purpose |
|---|---|
| PSF_API_Catalogue.json | Master catalogue for Explorer |
| PSF_API_Functions.csv | Function list for external inspection |
| PSF_Catalogue.json | PSF-specific script classification |
| PSF_Adapter_Catalogue.json | Adapter discovery and contract report |

Previously existing output files are copied to a timestamped
`PSF_Scanner_backup_...` folder before overwriting. If a scan fails while
writing, restore the previous outputs from that backup. The scanner does not
install the runtime search index.

## 4. Browse the catalogue

1. Double-click `Run_PSFAPIExplorer.bat`.
2. Select the **master** PSF_API_Catalogue.json produced by the scanner.
3. Use the search field, Script/Class selector, Common Scripts and More Filters
   to narrow results. Clear Filters to restore the broad selection.
4. Check the declaration, return type, parameters and whether a function is global
   or instance-based.
5. Use Copy Declaration or Copy Results as needed.

The Explorer validates script filenames against declarations, consolidates
identical duplicate sources when it can compare them, and excludes conflicting
scripts or functions. Check its console report if a script or function is missing.

## 5. Generate the Argus runtime catalogue

1. Close Skyrim.
2. Clear all restrictive filters for a broad catalogue, or retain only the
   scripts and API entries you want available. Generation uses the current
   filtered results, not merely the selected row.
3. Click **Generate Catalogue**.
4. Select the Skyrim **Data** directory (NOT Data/PSF/API), or a separate
   staging directory representing Data.
5. Review the destination and counts, and confirm.

The tool writes:
```
Data/
  PSF/
    API/
      PSF_API_Catalogue.json
      PSF_API_SearchIndex.tsv
```

Keep these two files together. The search index includes the SHA256 checksum
of the generated JSON. The master catalogue remains separate and must not
be overwritten by the Explorer.

The Explorer stages both new files before replacing the runtime files, and
backs up any existing pair in `Data/PSF/API/PSF_API_backup_...`.
It attempts to roll back a failed replacement. An interrupted process or
power loss between replacements can still leave an incomplete pair: restore
both previous files from the same backup, or generate the pair again.
Do not mix files from different generations.

## 6. Verify Argus

Launch Skyrim after generation. Open the Argus MCM API Catalogue and search
for a known function from an installed mod. Use the API Input or API Action
configuration as appropriate and test a simple known-good function.

For example, search for Actor.GetLevel or Game.QueryStat.
Availability of a function declaration alone does not guarantee
that the function is supported for execution through Argus.
Always test the function before configuring an automated rule.

Existing Argus rules, input settings, actions and save files are not edited by
these tools. A narrower generated catalogue can nevertheless remove functions
from catalogue browsing, so retain the entries needed by your configuration.

## 7. Mod managers and source folders

For Vortex, scan the deployed source files, and use a managed staging mod for
the generated runtime pair if desired. For MO2, the physical game directory may
not contain the winning virtual files: make the effective source folder
available through the virtual filesystem or assemble a local merged source
folder reflecting the active profile. Scan that folder. Use a dedicated
generated-catalogue mod containing the `PSF/API` directory and make sure it
wins conflicts with the bundled Argus catalogue. No native MO2 or Vortex
integration is provided.

The scanner skips directories named Backup, Backups, SSEBackup or SSEDraft,
Backup/Backups/SSEBackup names followed by an underscore or hyphen, and
the original PSF timestamped backup naming pattern. Other duplicate sources
may still need review. Avoid mixing obsolete and current source versions. If the mod supplies no
matching PSC sources, obtain them from its author where available.

## 8. Recovery and troubleshooting

- Scanner finds no scripts: verify the directory contains actual PSC files.
- Access denied: choose a writable master or staging folder; deploy with your
  mod manager instead of writing directly into Program Files.
- Missing function: inspect the source and conflict report; remove stale
  duplicate copies from the staging source tree; rescan and clear restrictive filters.
- Runtime catalogue or search problems: close Skyrim and restore the previous
  JSON and TSV from one backup, or regenerate both.
- No need to delete JCUser, reinstall Argus or start a new save just to generate
  a catalogue.

## 9. Licence and privacy

The tool source is included and licensed under GPL v3. See LICENSE and
THIRD_PARTY_NOTICES.md. Outputs can retain local paths and third-party API
metadata. Review them and any third-party permissions before sharing them.

Project: https://github.com/Goldtime87/SkyrimPlayerStateFrameWork

## 10. Release validation

Python syntax, full and incremental scanning, filtered catalogue construction,
checksum/index generation and simulated deployment rollback were checked in
a test environment with synthetic PSC sources. Windows GUI behavior and
in-game integration of the packaged copy still require a local smoke test.
