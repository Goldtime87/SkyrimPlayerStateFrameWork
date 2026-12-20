ARGUS - PLAYER STATE FRAMEWORK
API Catalogue Scanner & Explorer v1.0
Copyright (C) 2026 Goldtime87

Optional companion tools for Argus PSF v0.2.0 Beta.
These tools are not an SKSE plugin and do not replace Argus.

QUICK START
1. Extract the ZIP to a writable folder outside the Skyrim installation.
2. Install Python 3.10 or later with Tkinter (Tcl/Tk).
3. Close Skyrim.
4. Run Run_PSFAPIScanner.bat. Enter the directory containing the Papyrus
   .psc source files to scan, and a separate writable output directory.
5. Run Run_PSFAPIExplorer.bat. Open the scanner's PSF_API_Catalogue.json.
6. Select or clear filters as needed. Click Generate Catalogue and choose
   the Skyrim Data folder (or a staging Data folder for your mod manager).
7. Check the confirmation and generate the catalogue. The Explorer creates
   PSF/API/PSF_API_Catalogue.json and PSF/API/PSF_API_SearchIndex.tsv together.
8. Launch Skyrim and verify the catalogue and API search in Argus MCM.

For detailed usage, filters, mod managers, and recovery, see USER_MANUAL.md.

Source code is included in this archive.
Argus project: https://github.com/Goldtime87/SkyrimPlayerStateFrameWork
Source location in the project: Tools/APICatalogueScanner

LICENSE
This program is free software: you can redistribute it and/or modify
it under the terms of the GNU General Public License version 3 as
published by the Free Software Foundation.

This program is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the GNU
General Public License for more details.

See LICENSE for the full GPL v3 text.

Skyrim, SKSE, third-party mods and their source scripts are not included.
Inspect generated catalogues before sharing; they can contain local
paths and information from third-party scripts.
