# Copyright (C) 2026 Goldtime87
# SPDX-License-Identifier: GPL-3.0-only
# Argus API Catalogue Tools v1.0

import json
import os
import shutil
import tempfile
from datetime import datetime
import tkinter as tk
from tkinter import ttk, messagebox, filedialog


# ==============================================================================
# PSF API EXPLORER
# ==============================================================================
# Browser and catalogue curation tool for PSF_API_Catalogue.json
#
# PSFAPIScanner.py remains completely separate.
#
# The Explorer:
#
#     1. Loads the master catalogue
#     2. Allows normal API filtering
#     3. Allows multi-select Script/Class filtering
#     4. Provides Common Scripts shortcuts
#     5. Provides deeper, user-friendly filters
#     6. Allows the user to select the Skyrim Data folder
#     7. Generates a filtered catalogue
#     8. Backs up the existing game catalogue and search index
#     9. Saves the new catalogue as Data\PSF\API\PSF_API_Catalogue.json
#
# ==============================================================================


APP_TITLE = "Argus API Explorer v1.0"


# ==============================================================================
# CATALOGUE LOCATION
# ==============================================================================

SCRIPT_DIR = os.path.dirname(
    os.path.abspath(__file__)
)

CATALOGUE_FILE = os.path.join(
    SCRIPT_DIR,
    "Scripts",
    "Source",
    "PSF_API_Catalogue.json"
)


# ==============================================================================
# COMMON SCRIPT DESCRIPTIONS
# ==============================================================================

COMMON_SCRIPT_DESCRIPTIONS = {

    "Actor":
        "Skyrim actor/character object",

    "ObjectReference":
        "Objects placed in the Skyrim world",

    "Form":
        "Base type for Skyrim forms",

    "Quest":
        "Quest script and quest control",

    "ActiveMagicEffect":
        "Script attached to an active magic effect",

    "ActorBase":
        "Base data and definition for an actor",

    "Spell":
        "Spell form and spell-related functions",

    "Weapon":
        "Weapon form and weapon-related functions",

    "Armor":
        "Armor form and armor-related functions",

    "MagicEffect":
        "Magic effect form",

    "LeveledActor":
        "Leveled actor form",

    "LeveledItem":
        "Leveled item form",

    "LeveledSpell":
        "Leveled spell form",

    "Package":
        "AI package used by actors",

    "Faction":
        "Faction form and faction information",

    "Race":
        "Race form and race information",

    "Cell":
        "World cell",

    "WorldSpace":
        "World space",

    "Location":
        "Location form",

    "Container":
        "Container reference",

    "Door":
        "Door reference",

    "Furniture":
        "Furniture reference",

    "Light":
        "Light form",

    "Message":
        "Message form",

    "GlobalVariable":
        "Global variable form",

    "Keyword":
        "Keyword form",

    "Idle":
        "Idle animation form",

    "Scene":
        "Scene form",

    "Topic":
        "Dialogue topic",

    "TopicInfo":
        "Dialogue topic information",

    "Shout":
        "Dragon shout",

    "SoulGem":
        "Soul gem form",

    "Potion":
        "Potion form",

    "Book":
        "Book form",

    "Ingredient":
        "Ingredient form",

    "Ammo":
        "Ammunition form",

    "TreeObject":
        "Tree object",

    "Flora":
        "Flora object",

    "Activator":
        "Activator reference",

    "MovableStatic":
        "Movable static object",

    "Static":
        "Static world object",

    "MiscObject":
        "Miscellaneous object",

    "Sound":
        "Sound form",

    "MusicType":
        "Music type form",

    "MusicTrack":
        "Music track form",

    "EffectShader":
        "Effect shader form",

    "VisualEffect":
        "Visual effect form",

    "Hazard":
        "Hazard reference",

    "Projectile":
        "Projectile reference",

    "Explosion":
        "Explosion form",

    "Debris":
        "Debris form",

    "FurnitureMarker":
        "Furniture marker",

    "HeadPart":
        "Actor head part",

    "Outfit":
        "Actor outfit",

    "VoiceType":
        "Voice type",

    "Weather":
        "Weather form",

    "ImageSpace":
        "Image space",

    "ImageSpaceModifier":
        "Image space modifier",

    "TextureSet":
        "Texture set",

    "MaterialObject":
        "Material object",

    "Apparatus":
        "Alchemy apparatus",

    "ConstructibleObject":
        "Constructible object",

    "FormList":
        "List of forms",

    "Perk":
        "Perk form",

    "Enchantment":
        "Enchantment form",

    "SoulTrap":
        "Soul trap effect",

    "Alias":
        "Quest alias",

    "ReferenceAlias":
        "Reference-based quest alias",

    "LocationAlias":
        "Location-based quest alias",

    "RefCollectionAlias":
        "Reference collection quest alias",

    "FactionAlias":
        "Faction-based quest alias",

    "PackageAlias":
        "Package-based quest alias",

    "CollectionAlias":
        "Quest collection alias"
}


# ==============================================================================
# LOAD CATALOGUE
# ==============================================================================


def validate_api_catalogue(data):
    import os
    import re
    from pathlib import Path
    from collections import defaultdict

    groups = defaultdict(list)
    accepted = []
    issues = []
    invalid_sources = 0
    duplicate_sources = 0
    conflicting_scripts = 0
    duplicate_functions = 0
    conflicting_functions = 0

    source_root = Path(
        data.get("source_directory") or
        os.path.dirname(CATALOGUE_FILE)
    )

    def source_path(entry):
        p = Path(entry.get("source_file") or "")
        if not p.is_absolute():
            p = source_root / p
        return p

    def signature(entry):
        return re.sub(
            r"\\s+", "",
            entry.get("declaration") or ""
        ).casefold()

    for script in data.get("scripts", []):
        name = script.get("name") or ""
        p = source_path(script)

        if (
            not name
            or p.suffix.casefold() != ".psc"
            or p.stem.casefold() != name.casefold()
        ):
            invalid_sources += 1
            issues.append(
                f"Invalid source name: {name} | {p}"
            )
            continue

        groups[name.casefold()].append(script)

    for name, candidates in sorted(groups.items()):

        if len(candidates) > 1:
            try:
                contents = [
                    source_path(s).read_bytes()
                    for s in candidates
                ]
                identical = all(
                    content == contents[0]
                    for content in contents
                )
            except OSError:
                identical = False

            if not identical:
                conflicting_scripts += 1
                issues.append(
                    f"Conflicting script: {name} | " +
                    " | ".join(
                        str(source_path(s))
                        for s in candidates
                    )
                )
                continue

            duplicate_sources += len(candidates) - 1

        chosen = min(
            candidates,
            key=lambda s: (
                len(source_path(s).parts),
                str(source_path(s)).casefold()
            )
        )

        clean = dict(chosen)
        function_groups = defaultdict(list)

        for function in chosen.get("functions", []):
            fname = function.get("name") or ""

            if fname:
                function_groups[
                    fname.casefold()
                ].append(function)

        clean_functions = []

        for fname, entries in function_groups.items():

            signatures = {
                signature(entry)
                for entry in entries
            }

            if len(signatures) != 1:
                conflicting_functions += 1
                issues.append(
                    f"Conflicting function: {name}.{fname}"
                )
                continue

            duplicate_functions += len(entries) - 1

            clean_functions.append(
                dict(entries[0])
            )

        clean["functions"] = clean_functions
        accepted.append(clean)

    result = dict(data)
    result["scripts"] = accepted

    for kind in ("functions", "events", "properties"):
        result[kind] = [
            entry
            for script in accepted
            for entry in script.get(kind, [])
        ]

    summary = dict(data.get("summary", {}))

    summary.update({
        "scripts_parsed": len(accepted),
        "functions_found": len(result["functions"]),
        "events_found": len(result["events"]),
        "properties_found": len(result["properties"])
    })

    result["summary"] = summary

    print("\\n=== API CATALOGUE VALIDATION ===")
    print("Accepted scripts:", len(accepted))
    print("Accepted functions:", len(result["functions"]))
    print("Invalid source names:", invalid_sources)
    print("Duplicate sources removed:", duplicate_sources)
    print("Conflicting scripts excluded:", conflicting_scripts)
    print("Duplicate functions removed:", duplicate_functions)
    print("Conflicting functions excluded:", conflicting_functions)

    for issue in issues:
        print(issue)

    print("PASS: Catalogue validation completed.")

    return result


def load_catalogue():

    if not os.path.exists(CATALOGUE_FILE):

        messagebox.showerror(
            "Catalogue Not Found",
            "PSF_API_Catalogue.json was not found.\n\n"
            "The Explorer expects the source catalogue here:\n\n"
            + CATALOGUE_FILE
        )

        return None

    try:

        with open(
            CATALOGUE_FILE,
            "r",
            encoding="utf-8"
        ) as file:

            return validate_api_catalogue(json.load(file))

    except Exception as error:

        messagebox.showerror(
            "Catalogue Error",
            "Could not read PSF_API_Catalogue.json.\n\n"
            + str(error)
        )

        return None


root = tk.Tk()
root.withdraw()
selected_file = filedialog.askopenfilename(
    parent=root,
    title="Select the master PSF_API_Catalogue.json created by the scanner",
    initialdir=os.path.dirname(CATALOGUE_FILE) if os.path.isdir(os.path.dirname(CATALOGUE_FILE)) else SCRIPT_DIR,
    filetypes=[("JSON catalogue", "*.json"), ("All files", "*.*")]
)
if not selected_file:
    root.destroy()
    raise SystemExit(0)

CATALOGUE_FILE = os.path.abspath(selected_file)
catalogue = load_catalogue()


if catalogue is None:

    root.destroy()
    raise SystemExit(1)


# ==============================================================================
# LOAD DATA
# ==============================================================================

functions = catalogue.get(
    "functions",
    []
)

events = catalogue.get(
    "events",
    []
)

properties = catalogue.get(
    "properties",
    []
)


all_items = []


for item in functions:

    entry = dict(item)

    entry["_kind"] = "Function"

    all_items.append(
        entry
    )


for item in events:

    entry = dict(item)

    entry["_kind"] = "Event"

    all_items.append(
        entry
    )


for item in properties:

    entry = dict(item)

    entry["_kind"] = "Property"

    all_items.append(
        entry
    )


# ==============================================================================
# SCRIPT INFORMATION
# ==============================================================================

script_objects = {}

for script in catalogue.get(
    "scripts",
    []
):

    script_name = script.get(
        "name",
        ""
    )

    if script_name:

        script_objects[
            script_name
        ] = script


scripts = sorted(
    {
        item.get(
            "script",
            ""
        )
        for item in all_items
        if item.get(
            "script",
            ""
        )
    },
    key=str.lower
)


# ==============================================================================
# HELPER FUNCTIONS
# ==============================================================================

def value_text(value):

    if value is None:

        return "None"

    if isinstance(
        value,
        bool
    ):

        return (
            "Yes"
            if value
            else "No"
        )

    return str(value)


def get_parameter_count(item):

    return len(
        item.get(
            "parameters",
            []
        )
    )


def parameters_text(parameters):

    if not parameters:

        return "None"

    lines = []

    for parameter in parameters:

        parameter_type = parameter.get(
            "type",
            ""
        )

        parameter_name = parameter.get(
            "name",
            ""
        )

        default = parameter.get(
            "default"
        )

        if default is not None:

            lines.append(
                f"{parameter_type} "
                f"{parameter_name} = "
                f"{default}"
            )

        else:

            lines.append(
                f"{parameter_type} "
                f"{parameter_name}"
            )

    return "\n".join(
        lines
    )


def searchable_text(item):

    parts = [

        item.get(
            "script",
            ""
        ),

        item.get(
            "name",
            ""
        ),

        item.get(
            "return_type",
            ""
        ),

        item.get(
            "source_file",
            ""
        ),

        item.get(
            "declaration",
            ""
        ),

        item.get(
            "_kind",
            ""
        )
    ]

    for parameter in item.get(
        "parameters",
        []
    ):

        parts.append(
            parameter.get(
                "type",
                ""
            )
        )

        parts.append(
            parameter.get(
                "name",
                ""
            )
        )

    return " ".join(
        str(value)
        for value in parts
        if value is not None
    ).lower()


def item_key(item):

    return (
        item.get(
            "_kind",
            ""
        ),
        item.get(
            "script",
            ""
        ),
        item.get(
            "name",
            ""
        ),
        item.get(
            "source_file",
            ""
        ),
        item.get(
            "line",
            0
        )
    )


def script_function_count(script_name):

    script = script_objects.get(
        script_name
    )

    if script is None:

        return 0

    return len(
        script.get(
            "functions",
            []
        )
    )


def script_event_count(script_name):

    script = script_objects.get(
        script_name
    )

    if script is None:

        return 0

    return len(
        script.get(
            "events",
            []
        )
    )


def script_property_count(script_name):

    script = script_objects.get(
        script_name
    )

    if script is None:

        return 0

    return len(
        script.get(
            "properties",
            []
        )
    )


def script_total_api_count(script_name):

    return (
        script_function_count(script_name)
        + script_event_count(script_name)
        + script_property_count(script_name)
    )


def is_common_script(script_name):

    return script_name in COMMON_SCRIPT_DESCRIPTIONS


# ==============================================================================
# MAIN WINDOW
# ==============================================================================

root.deiconify()

root.title(
    APP_TITLE
)

root.geometry(
    "1500x850"
)

root.minsize(
    1100,
    650
)


# ==============================================================================
# FILTER STATE
# ==============================================================================

selected_scripts = set()

more_filter_state = {
    "tells": False,
    "does": False,
    "needs": False,
    "needs_none": False,
    "native": False,
    "global": False,
    "events": False,
    "properties": False
}


# ==============================================================================
# HEADER
# ==============================================================================

header_frame = ttk.Frame(
    root,
    padding=(12, 10)
)

header_frame.pack(
    fill="x"
)


title_label = ttk.Label(
    header_frame,
    text="PSF API EXPLORER",
    font=(
        "Segoe UI",
        18,
        "bold"
    )
)

title_label.pack(
    anchor="w"
)


subtitle_label = ttk.Label(
    header_frame,
    text=(
        "API browser and catalogue curator    "
        f"Functions: {len(functions):,}    "
        f"Events: {len(events):,}    "
        f"Properties: {len(properties):,}"
    )
)

subtitle_label.pack(
    anchor="w",
    pady=(3, 0)
)


# ==============================================================================
# SEARCH
# ==============================================================================

search_frame = ttk.Frame(
    root,
    padding=(12, 5)
)

search_frame.pack(
    fill="x"
)


ttk.Label(
    search_frame,
    text="Search:"
).pack(
    side="left",
    padx=(0, 6)
)


search_var = tk.StringVar()


search_entry = ttk.Entry(
    search_frame,
    textvariable=search_var
)

search_entry.pack(
    side="left",
    fill="x",
    expand=True
)


# ==============================================================================
# FILTER FRAME
# ==============================================================================

filter_frame = ttk.Frame(
    root,
    padding=(12, 5)
)

filter_frame.pack(
    fill="x"
)


# ==============================================================================
# TYPE FILTER
# ==============================================================================

ttk.Label(
    filter_frame,
    text="Type:"
).pack(
    side="left",
    padx=(0, 5)
)


type_var = tk.StringVar(
    value="All"
)


type_combo = ttk.Combobox(
    filter_frame,
    textvariable=type_var,
    values=[
        "All",
        "Function",
        "Event",
        "Property"
    ],
    state="readonly",
    width=11
)

type_combo.pack(
    side="left",
    padx=(0, 12)
)


# ==============================================================================
# SCRIPT FILTER
# ==============================================================================

ttk.Label(
    filter_frame,
    text="Script/Class:"
).pack(
    side="left",
    padx=(0, 5)
)


script_selection_button = ttk.Button(
    filter_frame,
    text="All Scripts"
)

script_selection_button.pack(
    side="left",
    padx=(0, 12)
)


# ==============================================================================
# RETURN TYPE FILTER
# ==============================================================================

ttk.Label(
    filter_frame,
    text="Return:"
).pack(
    side="left",
    padx=(0, 5)
)


return_types = sorted(
    {
        str(
            item.get(
                "return_type"
            )
        )
        for item in all_items
        if item.get(
            "return_type"
        ) is not None
    },
    key=str.lower
)


return_type_values = [
    "Any"
] + return_types


return_type_var = tk.StringVar(
    value="Any"
)


return_type_combo = ttk.Combobox(
    filter_frame,
    textvariable=return_type_var,
    values=return_type_values,
    state="readonly",
    width=12
)

return_type_combo.pack(
    side="left",
    padx=(0, 12)
)


# ==============================================================================
# PARAMETER COUNT FILTER
# ==============================================================================

ttk.Label(
    filter_frame,
    text="Parameters:"
).pack(
    side="left",
    padx=(0, 5)
)


parameter_counts = sorted(
    {
        get_parameter_count(item)
        for item in all_items
    }
)


parameter_values = [
    "Any"
] + [
    str(count)
    for count in parameter_counts
]


parameter_var = tk.StringVar(
    value="Any"
)


parameter_combo = ttk.Combobox(
    filter_frame,
    textvariable=parameter_var,
    values=parameter_values,
    state="readonly",
    width=10
)

parameter_combo.pack(
    side="left",
    padx=(0, 12)
)


# ==============================================================================
# NATIVE FILTER
# ==============================================================================

ttk.Label(
    filter_frame,
    text="Native:"
).pack(
    side="left",
    padx=(0, 5)
)


native_var = tk.StringVar(
    value="Any"
)


native_combo = ttk.Combobox(
    filter_frame,
    textvariable=native_var,
    values=[
        "Any",
        "Native",
        "Non-native"
    ],
    state="readonly",
    width=11
)

native_combo.pack(
    side="left",
    padx=(0, 12)
)


# ==============================================================================
# GLOBAL FILTER
# ==============================================================================

ttk.Label(
    filter_frame,
    text="Global:"
).pack(
    side="left",
    padx=(0, 5)
)


global_var = tk.StringVar(
    value="Any"
)


global_combo = ttk.Combobox(
    filter_frame,
    textvariable=global_var,
    values=[
        "Any",
        "Global",
        "Non-global"
    ],
    state="readonly",
    width=11
)

global_combo.pack(
    side="left",
    padx=(0, 12)
)


# ==============================================================================
# RESULT COUNT
# ==============================================================================

result_count_label = ttk.Label(
    filter_frame,
    text=""
)

result_count_label.pack(
    side="right",
    padx=(10, 0)
)


# ==============================================================================
# STATUS BAR
# ==============================================================================

status_label = ttk.Label(
    root,
    text="Ready",
    relief="sunken",
    anchor="w",
    padding=(6, 3)
)

status_label.pack(
    fill="x",
    side="bottom"
)


# ==============================================================================
# CONTENT
# ==============================================================================

content = ttk.PanedWindow(
    root,
    orient="horizontal"
)

content.pack(
    fill="both",
    expand=True,
    padx=12,
    pady=8
)


# ==============================================================================
# RESULTS PANEL
# ==============================================================================

results_frame = ttk.Frame(
    content
)

content.add(
    results_frame,
    weight=1
)


columns = (
    "kind",
    "qualified",
    "return_type",
    "parameters",
    "native",
    "global"
)


tree = ttk.Treeview(
    results_frame,
    columns=columns,
    show="headings",
    selectmode="browse"
)


tree.heading(
    "kind",
    text="Type"
)

tree.heading(
    "qualified",
    text="API"
)

tree.heading(
    "return_type",
    text="Return"
)

tree.heading(
    "parameters",
    text="Parameters"
)

tree.heading(
    "native",
    text="Native"
)

tree.heading(
    "global",
    text="Global"
)


tree.column(
    "kind",
    width=90,
    anchor="center"
)

tree.column(
    "qualified",
    width=400
)

tree.column(
    "return_type",
    width=120
)

tree.column(
    "parameters",
    width=90,
    anchor="center"
)

tree.column(
    "native",
    width=75,
    anchor="center"
)

tree.column(
    "global",
    width=75,
    anchor="center"
)


tree_scroll_y = ttk.Scrollbar(
    results_frame,
    orient="vertical",
    command=tree.yview
)

tree_scroll_x = ttk.Scrollbar(
    results_frame,
    orient="horizontal",
    command=tree.xview
)


tree.configure(
    yscrollcommand=tree_scroll_y.set,
    xscrollcommand=tree_scroll_x.set
)


tree.grid(
    row=0,
    column=0,
    sticky="nsew"
)

tree_scroll_y.grid(
    row=0,
    column=1,
    sticky="ns"
)

tree_scroll_x.grid(
    row=1,
    column=0,
    sticky="ew"
)


results_frame.rowconfigure(
    0,
    weight=1
)

results_frame.columnconfigure(
    0,
    weight=1
)


# ==============================================================================
# DETAILS PANEL
# ==============================================================================

details_frame = ttk.Frame(
    content
)

content.add(
    details_frame,
    weight=1
)


details_title = ttk.Label(
    details_frame,
    text="SELECT AN API ENTRY",
    font=(
        "Segoe UI",
        14,
        "bold"
    )
)

details_title.pack(
    anchor="w",
    padx=10,
    pady=(10, 5)
)


details_text = tk.Text(
    details_frame,
    wrap="word",
    state="disabled",
    font=(
        "Consolas",
        10
    )
)


details_scroll = ttk.Scrollbar(
    details_frame,
    orient="vertical",
    command=details_text.yview
)


details_text.configure(
    yscrollcommand=details_scroll.set
)


details_text.pack(
    side="left",
    fill="both",
    expand=True,
    padx=(10, 0),
    pady=(0, 10)
)


details_scroll.pack(
    side="right",
    fill="y",
    padx=(0, 10),
    pady=(0, 10)
)


# ==============================================================================
# CLEAR DETAILS
# ==============================================================================

def clear_details():

    details_title.config(
        text="SELECT AN API ENTRY"
    )

    details_text.config(
        state="normal"
    )

    details_text.delete(
        "1.0",
        "end"
    )

    details_text.config(
        state="disabled"
    )


# ==============================================================================
# MORE FILTERS
# ==============================================================================

def more_filters():

    window = tk.Toplevel(
        root
    )

    window.title(
        "More Filters"
    )

    window.geometry(
        "520x650"
    )

    window.minsize(
        480,
        580
    )

    window.transient(
        root
    )

    window.grab_set()


    outer = ttk.Frame(
        window,
        padding=15
    )

    outer.pack(
        fill="both",
        expand=True
    )


    ttk.Label(
        outer,
        text="MORE FILTERS",
        font=(
            "Segoe UI",
            15,
            "bold"
        )
    ).pack(
        anchor="w"
    )


    ttk.Label(
        outer,
        text=(
            "Choose additional characteristics for the "
            "functions and scripts you want."
        )
    ).pack(
        anchor="w",
        pady=(3, 15)
    )


    functions_frame = ttk.LabelFrame(
        outer,
        text="Functions",
        padding=12
    )

    functions_frame.pack(
        fill="x",
        pady=(0, 12)
    )


    tells_var = tk.BooleanVar(
        value=more_filter_state["tells"]
    )

    does_var = tk.BooleanVar(
        value=more_filter_state["does"]
    )

    needs_var = tk.BooleanVar(
        value=more_filter_state["needs"]
    )

    needs_none_var = tk.BooleanVar(
        value=more_filter_state["needs_none"]
    )


    ttk.Checkbutton(
        functions_frame,
        text="Tells me something",
        variable=tells_var
    ).pack(
        anchor="w"
    )

    ttk.Label(
        functions_frame,
        text="Has a return value",
        foreground="gray"
    ).pack(
        anchor="w",
        padx=(25, 0),
        pady=(0, 8)
    )


    ttk.Checkbutton(
        functions_frame,
        text="Makes something happen",
        variable=does_var
    ).pack(
        anchor="w"
    )

    ttk.Label(
        functions_frame,
        text="Has no return value",
        foreground="gray"
    ).pack(
        anchor="w",
        padx=(25, 0),
        pady=(0, 8)
    )


    ttk.Checkbutton(
        functions_frame,
        text="Needs information",
        variable=needs_var
    ).pack(
        anchor="w"
    )

    ttk.Label(
        functions_frame,
        text="Has one or more parameters",
        foreground="gray"
    ).pack(
        anchor="w",
        padx=(25, 0),
        pady=(0, 8)
    )


    ttk.Checkbutton(
        functions_frame,
        text="Needs no information",
        variable=needs_none_var
    ).pack(
        anchor="w"
    )

    ttk.Label(
        functions_frame,
        text="Has zero parameters",
        foreground="gray"
    ).pack(
        anchor="w",
        padx=(25, 0)
    )


    other_frame = ttk.LabelFrame(
        outer,
        text="Other",
        padding=12
    )

    other_frame.pack(
        fill="x",
        pady=(0, 12)
    )


    native_filter_var = tk.BooleanVar(
        value=more_filter_state["native"]
    )

    global_filter_var = tk.BooleanVar(
        value=more_filter_state["global"]
    )

    events_filter_var = tk.BooleanVar(
        value=more_filter_state["events"]
    )

    properties_filter_var = tk.BooleanVar(
        value=more_filter_state["properties"]
    )


    ttk.Checkbutton(
        other_frame,
        text="Built into the game",
        variable=native_filter_var
    ).pack(
        anchor="w"
    )

    ttk.Label(
        other_frame,
        text="Native function",
        foreground="gray"
    ).pack(
        anchor="w",
        padx=(25, 0),
        pady=(0, 8)
    )


    ttk.Checkbutton(
        other_frame,
        text="Can be called without an object",
        variable=global_filter_var
    ).pack(
        anchor="w"
    )

    ttk.Label(
        other_frame,
        text="Global function",
        foreground="gray"
    ).pack(
        anchor="w",
        padx=(25, 0),
        pady=(0, 8)
    )


    ttk.Checkbutton(
        other_frame,
        text="Has events",
        variable=events_filter_var
    ).pack(
        anchor="w"
    )

    ttk.Label(
        other_frame,
        text="Script contains one or more events",
        foreground="gray"
    ).pack(
        anchor="w",
        padx=(25, 0),
        pady=(0, 8)
    )


    ttk.Checkbutton(
        other_frame,
        text="Has properties",
        variable=properties_filter_var
    ).pack(
        anchor="w"
    )

    ttk.Label(
        other_frame,
        text="Script contains one or more properties",
        foreground="gray"
    ).pack(
        anchor="w"
    )


    button_frame = ttk.Frame(
        outer
    )

    button_frame.pack(
        side="bottom",
        fill="x",
        pady=(10, 0)
    )


    def apply_filters():

        more_filter_state["tells"] = tells_var.get()
        more_filter_state["does"] = does_var.get()
        more_filter_state["needs"] = needs_var.get()
        more_filter_state["needs_none"] = needs_none_var.get()

        more_filter_state["native"] = native_filter_var.get()
        more_filter_state["global"] = global_filter_var.get()
        more_filter_state["events"] = events_filter_var.get()
        more_filter_state["properties"] = properties_filter_var.get()

        perform_search()

        status_label.config(
            text="Additional filters applied."
        )

        window.destroy()


    def cancel_filters():

        window.destroy()


    ttk.Button(
        button_frame,
        text="Apply",
        command=apply_filters
    ).pack(
        side="right",
        padx=(5, 0)
    )


    ttk.Button(
        button_frame,
        text="Cancel",
        command=cancel_filters
    ).pack(
        side="right"
    )


# ==============================================================================
# SCRIPT SELECTION WINDOW
# ==============================================================================

def select_scripts():

    window = tk.Toplevel(
        root
    )

    window.title(
        "Script / Class Selection"
    )

    window.geometry(
        "850x700"
    )

    window.minsize(
        700,
        550
    )

    window.transient(
        root
    )

    window.grab_set()


    outer = ttk.Frame(
        window,
        padding=12
    )

    outer.pack(
        fill="both",
        expand=True
    )


    ttk.Label(
        outer,
        text="SCRIPT / CLASS SELECTION",
        font=(
            "Segoe UI",
            15,
            "bold"
        )
    ).pack(
        anchor="w"
    )


    ttk.Label(
        outer,
        text=(
            "Select the scripts/classes whose APIs you want "
            "to include."
        )
    ).pack(
        anchor="w",
        pady=(3, 10)
    )


    search_frame_local = ttk.Frame(
        outer
    )

    search_frame_local.pack(
        fill="x",
        pady=(0, 10)
    )


    ttk.Label(
        search_frame_local,
        text="Find script:"
    ).pack(
        side="left",
        padx=(0, 6)
    )


    local_search_var = tk.StringVar()


    local_search = ttk.Entry(
        search_frame_local,
        textvariable=local_search_var
    )

    local_search.pack(
        side="left",
        fill="x",
        expand=True
    )


    selection_button_frame = ttk.Frame(
        outer
    )

    selection_button_frame.pack(
        fill="x",
        pady=(0, 8)
    )


    common_frame = ttk.LabelFrame(
        outer,
        text="Common Scripts",
        padding=8
    )

    common_frame.pack(
        fill="x",
        pady=(0, 10)
    )


    common_tree = ttk.Treeview(
        common_frame,
        columns=(
            "check",
            "script",
            "description",
            "functions",
            "events",
            "properties"
        ),
        show="headings",
        height=8,
        selectmode="browse"
    )


    common_tree.heading(
        "check",
        text=""
    )

    common_tree.heading(
        "script",
        text="Script / Class"
    )

    common_tree.heading(
        "description",
        text="Description"
    )

    common_tree.heading(
        "functions",
        text="Functions"
    )

    common_tree.heading(
        "events",
        text="Events"
    )

    common_tree.heading(
        "properties",
        text="Properties"
    )


    common_tree.column(
        "check",
        width=35,
        anchor="center",
        stretch=False
    )

    common_tree.column(
        "script",
        width=180
    )

    common_tree.column(
        "description",
        width=360
    )

    common_tree.column(
        "functions",
        width=75,
        anchor="center"
    )

    common_tree.column(
        "events",
        width=65,
        anchor="center"
    )

    common_tree.column(
        "properties",
        width=80,
        anchor="center"
    )


    common_scroll = ttk.Scrollbar(
        common_frame,
        orient="vertical",
        command=common_tree.yview
    )


    common_tree.configure(
        yscrollcommand=common_scroll.set
    )


    common_tree.pack(
        side="left",
        fill="x",
        expand=True
    )


    common_scroll.pack(
        side="right",
        fill="y"
    )


    common_names = [
        name
        for name in COMMON_SCRIPT_DESCRIPTIONS
        if name in scripts
    ]


    common_names.sort(
        key=str.lower
    )


    common_rows = {}


    for script_name in common_names:

        checked = (
            script_name in selected_scripts
        )

        symbol = (
            "☑"
            if checked
            else "☐"
        )


        iid = (
            "common_"
            + script_name
        )


        common_tree.insert(
            "",
            "end",
            iid=iid,
            values=(
                symbol,
                script_name,
                COMMON_SCRIPT_DESCRIPTIONS.get(
                    script_name,
                    ""
                ),
                script_function_count(
                    script_name
                ),
                script_event_count(
                    script_name
                ),
                script_property_count(
                    script_name
                )
            )
        )


        common_rows[
            iid
        ] = script_name


    all_frame = ttk.LabelFrame(
        outer,
        text="All Scripts / Classes",
        padding=8
    )

    all_frame.pack(
        fill="both",
        expand=True
    )


    all_tree = ttk.Treeview(
        all_frame,
        columns=(
            "check",
            "script",
            "functions",
            "events",
            "properties",
            "total"
        ),
        show="headings",
        selectmode="browse"
    )


    all_tree.heading(
        "check",
        text=""
    )

    all_tree.heading(
        "script",
        text="Script / Class"
    )

    all_tree.heading(
        "functions",
        text="Functions"
    )

    all_tree.heading(
        "events",
        text="Events"
    )

    all_tree.heading(
        "properties",
        text="Properties"
    )

    all_tree.heading(
        "total",
        text="Total APIs"
    )


    all_tree.column(
        "check",
        width=35,
        anchor="center",
        stretch=False
    )

    all_tree.column(
        "script",
        width=350
    )

    all_tree.column(
        "functions",
        width=90,
        anchor="center"
    )

    all_tree.column(
        "events",
        width=80,
        anchor="center"
    )

    all_tree.column(
        "properties",
        width=90,
        anchor="center"
    )

    all_tree.column(
        "total",
        width=90,
        anchor="center"
    )


    all_scroll = ttk.Scrollbar(
        all_frame,
        orient="vertical",
        command=all_tree.yview
    )


    all_tree.configure(
        yscrollcommand=all_scroll.set
    )


    all_tree.pack(
        side="left",
        fill="both",
        expand=True
    )


    all_scroll.pack(
        side="right",
        fill="y"
    )


    def populate_all_scripts():

        all_tree.delete(
            *all_tree.get_children()
        )


        search = (
            local_search_var.get()
            .strip()
            .lower()
        )


        for script_name in scripts:

            if search:

                if search not in script_name.lower():

                    continue


            checked = (
                script_name in selected_scripts
            )


            symbol = (
                "☑"
                if checked
                else "☐"
            )


            iid = (
                "all_"
                + str(
                    scripts.index(
                        script_name
                    )
                )
            )


            all_tree.insert(
                "",
                "end",
                iid=iid,
                values=(
                    symbol,
                    script_name,
                    script_function_count(
                        script_name
                    ),
                    script_event_count(
                        script_name
                    ),
                    script_property_count(
                        script_name
                    ),
                    script_total_api_count(
                        script_name
                    )
                )
            )


    def refresh_common():

        for iid in common_tree.get_children():

            script_name = common_rows.get(
                iid
            )

            if script_name is None:

                continue


            checked = (
                script_name in selected_scripts
            )


            values = list(
                common_tree.item(
                    iid,
                    "values"
                )
            )


            values[0] = (
                "☑"
                if checked
                else "☐"
            )


            common_tree.item(
                iid,
                values=values
            )


    def toggle_common(event=None):

        selection = common_tree.selection()

        if not selection:

            return


        iid = selection[0]

        script_name = common_rows.get(
            iid
        )

        if script_name is None:

            return


        if script_name in selected_scripts:

            selected_scripts.remove(
                script_name
            )

        else:

            selected_scripts.add(
                script_name
            )


        refresh_common()

        populate_all_scripts()


    def toggle_all(event=None):

        selection = all_tree.selection()

        if not selection:

            return


        iid = selection[0]

        values = all_tree.item(
            iid,
            "values"
        )


        if not values:

            return


        script_name = values[1]


        if script_name in selected_scripts:

            selected_scripts.remove(
                script_name
            )

        else:

            selected_scripts.add(
                script_name
            )


        populate_all_scripts()

        refresh_common()


    def select_all_scripts():

        for script_name in scripts:

            selected_scripts.add(
                script_name
            )


        populate_all_scripts()

        refresh_common()

        update_selected_label()


    def select_all_common_scripts():

        for script_name in common_names:

            selected_scripts.add(
                script_name
            )


        populate_all_scripts()

        refresh_common()

        update_selected_label()


    def clear_all_scripts():

        selected_scripts.clear()

        populate_all_scripts()

        refresh_common()

        update_selected_label()


    ttk.Button(
        selection_button_frame,
        text="Select All Scripts",
        command=select_all_scripts
    ).pack(
        side="left"
    )


    ttk.Button(
        selection_button_frame,
        text="Select All Common",
        command=select_all_common_scripts
    ).pack(
        side="left",
        padx=(5, 0)
    )


    ttk.Button(
        selection_button_frame,
        text="Clear All",
        command=clear_all_scripts
    ).pack(
        side="left",
        padx=(5, 0)
    )


    selected_label = ttk.Label(
        selection_button_frame,
        text=""
    )


    selected_label.pack(
        side="right"
    )


    def update_selected_label():

        selected_label.config(
            text=(
                f"Selected scripts: "
                f"{len(selected_scripts):,}"
            )
        )


    original_update = update_selected_label


    def update_everything():

        populate_all_scripts()

        refresh_common()

        update_selected_label()


    local_search_var.trace_add(
        "write",
        lambda *args: update_everything()
    )


    common_tree.bind(
        "<ButtonRelease-1>",
        toggle_common
    )


    all_tree.bind(
        "<ButtonRelease-1>",
        toggle_all
    )


    populate_all_scripts()

    refresh_common()

    update_selected_label()


    bottom_frame = ttk.Frame(
        outer
    )

    bottom_frame.pack(
        fill="x",
        pady=(10, 0)
    )


    def apply_selection():

        if not selected_scripts:

            script_selection_button.config(
                text="All Scripts"
            )

        elif len(
            selected_scripts
        ) == 1:

            script_selection_button.config(
                text=next(
                    iter(
                        selected_scripts
                    )
                )
            )

        else:

            script_selection_button.config(
                text=(
                    f"{len(selected_scripts):,} Scripts"
                )
            )


        perform_search()

        status_label.config(
            text=(
                f"Selected {len(selected_scripts):,} "
                "script(s)."
            )
        )

        window.destroy()


    def cancel_selection():

        window.destroy()


    ttk.Button(
        bottom_frame,
        text="Apply",
        command=apply_selection
    ).pack(
        side="right",
        padx=(5, 0)
    )


    ttk.Button(
        bottom_frame,
        text="Cancel",
        command=cancel_selection
    ).pack(
        side="right"
    )


# ==============================================================================
# BUTTON FOR SCRIPT SELECTION
# ==============================================================================

script_selection_button.config(
    command=select_scripts
)


# ==============================================================================
# GET FILTERED RESULTS
# ==============================================================================

def get_filtered_results():

    search = (
        search_var.get()
        .strip()
        .lower()
    )


    selected_type = type_var.get()

    selected_return = return_type_var.get()

    selected_parameters = parameter_var.get()

    selected_native = native_var.get()

    selected_global = global_var.get()


    matches = []


    for item in all_items:

        if search:

            if search not in searchable_text(
                item
            ):

                continue


        if selected_type != "All":

            if item.get(
                "_kind"
            ) != selected_type:

                continue


        if selected_scripts:

            if item.get(
                "script",
                ""
            ) not in selected_scripts:

                continue


        if selected_return != "Any":

            item_return = item.get(
                "return_type"
            )


            if item_return is None:

                continue


            if str(
                item_return
            ).lower() != selected_return.lower():

                continue


        if selected_parameters != "Any":

            try:

                required_count = int(
                    selected_parameters
                )

            except ValueError:

                required_count = None


            if required_count is not None:

                if get_parameter_count(
                    item
                ) != required_count:

                    continue


        if selected_native == "Native":

            if not item.get(
                "native",
                False
            ):

                continue


        elif selected_native == "Non-native":

            if item.get(
                "native",
                False
            ):

                continue


        if selected_global == "Global":

            if not item.get(
                "global_function",
                False
            ):

                continue


        elif selected_global == "Non-global":

            if item.get(
                "global_function",
                False
            ):

                continue


        kind = item.get(
            "_kind",
            ""
        )


        if more_filter_state["tells"]:

            if kind != "Function":

                continue

            if item.get(
                "return_type"
            ) is None:

                continue


        if more_filter_state["does"]:

            if kind != "Function":

                continue

            if item.get(
                "return_type"
            ) is not None:

                continue


        if more_filter_state["needs"]:

            if kind != "Function":

                continue

            if get_parameter_count(
                item
            ) <= 0:

                continue


        if more_filter_state["needs_none"]:

            if kind != "Function":

                continue

            if get_parameter_count(
                item
            ) != 0:

                continue


        if more_filter_state["native"]:

            if kind != "Function":

                continue

            if not item.get(
                "native",
                False
            ):

                continue


        if more_filter_state["global"]:

            if kind != "Function":

                continue

            if not item.get(
                "global_function",
                False
            ):

                continue


        if more_filter_state["events"]:

            script_name = item.get(
                "script",
                ""
            )

            if script_event_count(
                script_name
            ) <= 0:

                continue


        if more_filter_state["properties"]:

            script_name = item.get(
                "script",
                ""
            )

            if script_property_count(
                script_name
            ) <= 0:

                continue


        matches.append(
            item
        )


    return matches


# ==============================================================================
# PERFORM SEARCH
# ==============================================================================

def perform_search(*args):

    tree.delete(
        *tree.get_children()
    )


    matches = get_filtered_results()


    for index, item in enumerate(
        matches
    ):

        kind = item.get(
            "_kind",
            ""
        )

        script = item.get(
            "script",
            ""
        )

        name = item.get(
            "name",
            ""
        )

        return_type = value_text(
            item.get(
                "return_type"
            )
        )

        parameter_count = get_parameter_count(
            item
        )

        native = (
            "Yes"
            if item.get(
                "native",
                False
            )
            else "No"
        )

        global_function = (
            "Yes"
            if item.get(
                "global_function",
                False
            )
            else "No"
        )


        if kind == "Function":

            qualified = (
                f"{script}.{name}()"
            )

        else:

            qualified = (
                f"{script}.{name}"
            )


        tree.insert(
            "",
            "end",
            iid=str(index),
            values=(
                kind,
                qualified,
                return_type,
                parameter_count,
                native,
                global_function
            )
        )


    tree._matches = matches


    result_count_label.config(
        text=(
            f"{len(matches):,} result(s)"
        )
    )


    clear_details()


# ==============================================================================
# SHOW DETAILS
# ==============================================================================

def show_details(event=None):

    selection = tree.selection()


    if not selection:

        return


    index = int(
        selection[0]
    )


    matches = getattr(
        tree,
        "_matches",
        []
    )


    if index >= len(matches):

        return


    item = matches[index]


    kind = item.get(
        "_kind",
        ""
    )

    script = item.get(
        "script",
        ""
    )

    name = item.get(
        "name",
        ""
    )

    return_type = value_text(
        item.get(
            "return_type"
        )
    )

    native = (
        "Yes"
        if item.get(
            "native",
            False
        )
        else "No"
    )

    global_function = (
        "Yes"
        if item.get(
            "global_function",
            False
        )
        else "No"
    )

    source_file = item.get(
        "source_file",
        ""
    )

    line = item.get(
        "line",
        ""
    )

    declaration = item.get(
        "declaration",
        ""
    )

    parameters = parameters_text(
        item.get(
            "parameters",
            []
        )
    )


    if kind == "Function":

        details_title.config(
            text=f"{script}.{name}()"
        )

    else:

        details_title.config(
            text=f"{script}.{name}"
        )


    lines = [

        "TYPE",
        kind,
        "",

        "SCRIPT / CLASS",
        script,
        "",

        "NAME",
        name,
        "",

        "RETURN TYPE",
        return_type,
        "",

        "PARAMETER COUNT",
        str(
            get_parameter_count(item)
        ),
        "",

        "PARAMETERS",
        parameters,
        "",

        "NATIVE",
        native,
        "",

        "GLOBAL",
        global_function,
        "",

        "SOURCE",
        source_file,
        "",

        "LINE",
        str(line),
        "",

        "DECLARATION",
        declaration
    ]


    details_text.config(
        state="normal"
    )


    details_text.delete(
        "1.0",
        "end"
    )


    details_text.insert(
        "1.0",
        "\n".join(
            lines
        )
    )


    details_text.config(
        state="disabled"
    )


    status_label.config(
        text=(
            f"Selected: "
            f"{script}.{name}"
        )
    )


# ==============================================================================
# COPY DECLARATION
# ==============================================================================

def copy_declaration():

    selection = tree.selection()


    if not selection:

        messagebox.showinfo(
            "Copy Declaration",
            "Please select an API entry first."
        )

        return


    index = int(
        selection[0]
    )


    matches = getattr(
        tree,
        "_matches",
        []
    )


    if index >= len(matches):

        return


    item = matches[index]


    declaration = item.get(
        "declaration",
        ""
    )


    if not declaration:

        messagebox.showinfo(
            "Copy Declaration",
            "This API entry does not contain a declaration."
        )

        return


    root.clipboard_clear()

    root.clipboard_append(
        declaration
    )

    root.update()


    status_label.config(
        text="Declaration copied to clipboard."
    )


# ==============================================================================
# COPY RESULTS
# ==============================================================================

def copy_results():

    matches = getattr(
        tree,
        "_matches",
        []
    )


    if not matches:

        messagebox.showinfo(
            "Copy Results",
            "There are no results to copy."
        )

        return


    lines = []


    for item in matches:

        kind = item.get(
            "_kind",
            ""
        )

        script = item.get(
            "script",
            ""
        )

        name = item.get(
            "name",
            ""
        )

        declaration = item.get(
            "declaration",
            ""
        )


        if kind == "Function":

            qualified = (
                f"{script}.{name}()"
            )

        else:

            qualified = (
                f"{script}.{name}"
            )


        lines.append(
            qualified
        )


        if declaration:

            lines.append(
                "    " + declaration
            )

        else:

            lines.append(
                "    [No declaration]"
            )


        lines.append(
            ""
        )


    output = "\n".join(
        lines
    )


    root.clipboard_clear()

    root.clipboard_append(
        output
    )

    root.update()


    status_label.config(
        text=(
            f"Copied {len(matches):,} "
            "result(s) to clipboard."
        )
    )


# ==============================================================================
# CLEAR FILTERS
# ==============================================================================

def clear_filters():

    search_var.set(
        ""
    )

    type_var.set(
        "All"
    )

    selected_scripts.clear()


    script_selection_button.config(
        text="All Scripts"
    )


    return_type_var.set(
        "Any"
    )

    parameter_var.set(
        "Any"
    )

    native_var.set(
        "Any"
    )

    global_var.set(
        "Any"
    )


    for key in more_filter_state:

        more_filter_state[key] = False


    perform_search()


    status_label.config(
        text="Filters cleared."
    )


# ==============================================================================
# BUILD FILTERED CATALOGUE
# ==============================================================================

def build_script_browser(scripts):
    """Prepare browsing and substring candidates without changing catalogue order."""
    common = set("Actor ActorBase Game ObjectReference Spell Weather Utility Quest Form MagicEffect ActiveMagicEffect GlobalVariable Faction Cell Location Race Armor Weapon Potion Shout Perk Keyword Input UI Math StringUtil SKSE".lower().split())
    names = [script["name"] for script in scripts]
    lower_names = [name.lower() for name in names]
    categories = {str(i): [] for i in (0, 2, 3, 4, 5, 6, 7)}
    exact = {}
    grams = {}
    ordered = sorted(range(len(names)), key=lambda i: (lower_names[i], i))
    for i in ordered:
        name = lower_names[i]
        if not name or name in exact:
            raise ValueError("Missing or duplicate script name: " + names[i])
        exact[name] = i
        if name in common:
            categories["0"].append(i)
        first = name[0]
        category = next((j for j, letters in ((2,"abcdef"),(3,"ghijk"),(4,"lmnop"),(5,"qrstu"),(6,"vwxyz")) if first in letters), 7)
        categories[str(category)].append(i)
        for gram in {name[start:start+n] for n in (1,2,3) for start in range(len(name)-n+1)}:
            grams.setdefault(gram, []).append(i)
    return {"version": 1, "names": names, "lower_names": lower_names,
            "exact": exact, "categories": categories, "grams": grams}


def build_filtered_catalogue(matches):

    selected_keys = {
        item_key(item)
        for item in matches
    }


    filtered_scripts = []

    filtered_functions = []

    filtered_events = []

    filtered_properties = []


    for original_script in catalogue.get(
        "scripts",
        []
    ):

        script_name = original_script.get(
            "name",
            ""
        )


        if selected_scripts:

            if script_name not in selected_scripts:

                continue


        original_functions = (
            original_script.get(
                "functions",
                []
            )
        )

        original_events = (
            original_script.get(
                "events",
                []
            )
        )

        original_properties = (
            original_script.get(
                "properties",
                []
            )
        )


        script_functions = []

        script_events = []

        script_properties = []


        for function in original_functions:

            entry = dict(function)

            entry["_kind"] = "Function"


            if item_key(
                entry
            ) in selected_keys:

                clean_entry = dict(
                    function
                )

                script_functions.append(
                    clean_entry
                )

                filtered_functions.append(
                    clean_entry
                )


        for event in original_events:

            entry = dict(event)

            entry["_kind"] = "Event"


            if item_key(
                entry
            ) in selected_keys:

                clean_entry = dict(
                    event
                )

                script_events.append(
                    clean_entry
                )

                filtered_events.append(
                    clean_entry
                )


        for prop in original_properties:

            entry = dict(prop)

            entry["_kind"] = "Property"


            if item_key(
                entry
            ) in selected_keys:

                clean_entry = dict(
                    prop
                )

                script_properties.append(
                    clean_entry
                )

                filtered_properties.append(
                    clean_entry
                )


        if (
            len(script_functions) == 0
            and len(script_events) == 0
            and len(script_properties) == 0
        ):

            continue


        filtered_script = {
            "name":
                original_script.get(
                    "name",
                    ""
                ),

            "extends":
                original_script.get(
                    "extends"
                ),

            "source_file":
                original_script.get(
                    "source_file",
                    ""
                ),

            "functions":
                script_functions,

            "events":
                script_events,

            "properties":
                script_properties
        }


        filtered_scripts.append(
            filtered_script
        )


    original_summary = catalogue.get(
        "summary",
        {}
    )


    filtered_summary = {

        "psc_files_found":
            original_summary.get(
                "psc_files_found",
                0
            ),

        "scripts_parsed":
            len(
                filtered_scripts
            ),

        "functions_found":
            len(
                filtered_functions
            ),

        "events_found":
            len(
                filtered_events
            ),

        "properties_found":
            len(
                filtered_properties
            ),

        "parse_warnings":
            original_summary.get(
                "parse_warnings",
                0
            )
    }


    generated_catalogue = {

        "catalogue_version":
            catalogue.get(
                "catalogue_version",
                "1.0.0"
            ),

        "scanner":
            catalogue.get(
                "scanner",
                "PSFAPIScanner"
            ),

        "source_directory":
            catalogue.get(
                "source_directory",
                ""
            ),

        "summary":
            filtered_summary,

        "scripts":
            filtered_scripts,

        "functions":
            filtered_functions,

        "events":
            filtered_events,

        "properties":
            filtered_properties,

        "warnings":
            catalogue.get(
                "warnings",
                []
            )
    }


    generated_catalogue["script_browser"] = build_script_browser(filtered_scripts)
    return generated_catalogue


# ==============================================================================
# GENERATE CATALOGUE
# ==============================================================================


def write_api_search_index(generated_catalogue, destination_file):
    import hashlib
    import os
    import tempfile

    scripts = generated_catalogue["scripts"]
    rows = []
    function_count = 0

    def field(value):
        value = str(value or "")
        if any(c in value for c in ("\t", "\r", "\n", "\x00")):
            raise ValueError("Invalid search index field")
        return value

    for script_index, script in enumerate(scripts):
        script_name = field(script["name"])
        parent_name = field(script.get("extends"))

        rows.append(
            f"S\t{script_index}\t{script_name}\t{parent_name}"
        )

        for function_index, function in enumerate(
            script.get("functions", [])
        ):
            function_name = field(function["name"])

            rows.append(
                f"F\t{script_index}\t{function_index}\t{function_name}"
            )

            function_count += 1

    if function_count != len(generated_catalogue["functions"]):
        raise ValueError("Function count mismatch")

    checksum = hashlib.sha256()

    with open(destination_file, "rb") as catalogue_file:
        for chunk in iter(
            lambda: catalogue_file.read(1048576), b""
        ):
            checksum.update(chunk)

    index_file = os.path.join(
        os.path.dirname(destination_file),
        "PSF_API_SearchIndex.tsv"
    )

    temp_file = None

    try:
        with tempfile.NamedTemporaryFile(
            mode="w",
            encoding="utf-8",
            newline="\n",
            dir=os.path.dirname(index_file),
            delete=False
        ) as output:

            temp_file = output.name

            output.write("PSF_API_INDEX_V1\n")
            output.write(
                f"H\t{checksum.hexdigest()}\t"
                f"{len(scripts)}\t{function_count}\n"
            )

            for row in rows:
                output.write(row + "\n")

        os.replace(temp_file, index_file)
        temp_file = None

    finally:
        if temp_file and os.path.exists(temp_file):
            os.remove(temp_file)

    return index_file


def deploy_catalogue_pair(generated_catalogue, destination_file):
    """Stage both files, preserve the old pair, and roll back a failed deployment."""
    api_folder = os.path.dirname(destination_file)
    index_file = os.path.join(api_folder, "PSF_API_SearchIndex.tsv")
    targets = (destination_file, index_file)
    backup_dir = None

    with tempfile.TemporaryDirectory(prefix="PSF_stage_", dir=api_folder) as stage:
        staged_catalogue = os.path.join(stage, os.path.basename(destination_file))
        with open(staged_catalogue, "w", encoding="utf-8") as file:
            json.dump(generated_catalogue, file, indent=2, ensure_ascii=False)
        staged_index = write_api_search_index(generated_catalogue, staged_catalogue)

        existing = [target for target in targets if os.path.exists(target)]
        if existing:
            backup_dir = os.path.join(api_folder, "PSF_API_backup_" +
                                      datetime.now().strftime("%Y%m%d_%H%M%S_%f"))
            os.makedirs(backup_dir)
            for target in existing:
                shutil.copy2(target, os.path.join(backup_dir, os.path.basename(target)))

        installed = []
        try:
            for staged, target in zip((staged_catalogue, staged_index), targets):
                os.replace(staged, target)
                installed.append(target)
        except Exception as error:
            try:
                for target in reversed(installed):
                    if target in existing:
                        # Restore from a staged copy so the backup is retained.
                        recovery = os.path.join(stage, "restore_" + os.path.basename(target))
                        shutil.copy2(os.path.join(backup_dir, os.path.basename(target)), recovery)
                        os.replace(recovery, target)
                    else:
                        os.remove(target)
            except Exception as restore_error:
                raise RuntimeError(
                    f"Deployment failed: {error}\n"
                    f"Automatic recovery failed: {restore_error}\n"
                    f"Backup folder: {backup_dir}"
                ) from error
            raise RuntimeError(f"Deployment failed; original files preserved: {error}") from error

    return index_file, backup_dir


def generate_catalogue():

    matches = get_filtered_results()


    if not matches:

        messagebox.showwarning(
            "No APIs Selected",
            "The current filters produce no API entries.\n\n"
            "Nothing was written."
        )

        return


    # --------------------------------------------------------------------------
    # Select Skyrim Data Folder
    # --------------------------------------------------------------------------

    data_folder = filedialog.askdirectory(
        parent=root,
        title="Select Skyrim Data Folder"
    )


    if not data_folder:

        status_label.config(
            text="Catalogue generation cancelled."
        )

        return


    data_folder = os.path.abspath(
        data_folder
    )


    # --------------------------------------------------------------------------
    # Build destination
    # --------------------------------------------------------------------------

    api_folder = os.path.join(
        data_folder,
        "PSF",
        "API"
    )


    destination_file = os.path.join(
        api_folder,
        "PSF_API_Catalogue.json"
    )


    if os.path.normcase(os.path.realpath(destination_file)) == os.path.normcase(os.path.realpath(CATALOGUE_FILE)):
        messagebox.showerror(
            "Choose a Separate Destination",
            "The selected master catalogue must not be overwritten. "
            "Select a different Data folder or scan into a separate output folder."
        )
        return

    # --------------------------------------------------------------------------
    # Verify selected folder
    # --------------------------------------------------------------------------

    if not os.path.isdir(
        data_folder
    ):

        messagebox.showerror(
            "Invalid Folder",
            "The selected location is not a valid folder."
        )

        return


    # --------------------------------------------------------------------------
    # Verify PSF API folder
    # --------------------------------------------------------------------------

    if not os.path.isdir(
        api_folder
    ):

        create_api_folder = messagebox.askyesno(
            "PSF API Folder Not Found",
            "The following folder does not exist:\n\n"
            + api_folder
            + "\n\n"
            "Create it?"
        )


        if not create_api_folder:

            status_label.config(
                text="Catalogue generation cancelled."
            )

            return


        try:

            os.makedirs(
                api_folder,
                exist_ok=True
            )

        except Exception as error:

            messagebox.showerror(
                "Folder Creation Failed",
                "The PSF API folder could not be created.\n\n"
                + str(error)
            )

            return


    generated_catalogue = build_filtered_catalogue(
        matches
    )


    generated_summary = generated_catalogue.get(
        "summary",
        {}
    )


    current_functions = len(functions)

    current_events = len(events)

    current_properties = len(properties)


    if os.path.exists(
        destination_file
    ):

        try:

            with open(
                destination_file,
                "r",
                encoding="utf-8"
            ) as file:

                destination_catalogue = json.load(
                    file
                )


            destination_summary = destination_catalogue.get(
                "summary",
                {}
            )


            current_functions = destination_summary.get(
                "functions_found",
                current_functions
            )

            current_events = destination_summary.get(
                "events_found",
                current_events
            )

            current_properties = destination_summary.get(
                "properties_found",
                current_properties
            )

        except Exception:

            pass


    new_scripts = generated_summary.get(
        "scripts_parsed",
        0
    )

    new_functions = generated_summary.get(
        "functions_found",
        0
    )

    new_events = generated_summary.get(
        "events_found",
        0
    )

    new_properties = generated_summary.get(
        "properties_found",
        0
    )


    # --------------------------------------------------------------------------
    # Confirmation
    # --------------------------------------------------------------------------

    confirmation_text = (
        "The catalogue will be generated in the selected Skyrim Data folder.\n\n"

        "DESTINATION\n"
        + destination_file
        + "\n\n"

        "CURRENT CATALOGUE\n"
        f"Functions:   {current_functions:,}\n"
        f"Events:      {current_events:,}\n"
        f"Properties:  {current_properties:,}\n\n"

        "NEW CATALOGUE\n"
        f"Scripts:     {new_scripts:,}\n"
        f"Functions:   {new_functions:,}\n"
        f"Events:      {new_events:,}\n"
        f"Properties:  {new_properties:,}\n\n"

        "Close Skyrim before continuing. The existing catalogue and search "
        "index will be copied into a timestamped backup folder.\n\n"

        "Continue?"
    )


    confirmed = messagebox.askyesno(
        "Generate Catalogue",
        confirmation_text
    )


    if not confirmed:

        return


    try:
        index_file, backup_dir = deploy_catalogue_pair(
            generated_catalogue, destination_file
        )
    except Exception as error:
        messagebox.showerror("Catalogue Write Failed", str(error))
        return


    # --------------------------------------------------------------------------
    # Success
    # --------------------------------------------------------------------------

    status_label.config(
        text=(
            "Catalogue generated successfully in the Skyrim PSF API folder."
        )
    )


    backup_message = (
        "\n\nPrevious files backed up to:\n" + backup_dir
        if backup_dir else ""
    )


    messagebox.showinfo(
        "Catalogue Generated",
        "The filtered catalogue has been generated successfully.\n\n"

        "New catalogue:\n"
        + destination_file
        + "\n\nSearch index:\n" + index_file
        + backup_message
        + "\n\n"

        f"Scripts: {new_scripts:,}\n"
        f"Functions: {new_functions:,}\n"
        f"Events: {new_events:,}\n"
        f"Properties: {new_properties:,}"
    )


# ==============================================================================
# BUTTONS
# ==============================================================================

clear_button = ttk.Button(
    filter_frame,
    text="Clear Filters",
    command=clear_filters
)

clear_button.pack(
    side="right",
    padx=(5, 0)
)


more_filters_button = ttk.Button(
    filter_frame,
    text="More Filters...",
    command=more_filters
)

more_filters_button.pack(
    side="right",
    padx=(5, 0)
)


generate_button = ttk.Button(
    filter_frame,
    text="Generate Catalogue",
    command=generate_catalogue
)

generate_button.pack(
    side="right",
    padx=(5, 0)
)


copy_button = ttk.Button(
    filter_frame,
    text="Copy Declaration",
    command=copy_declaration
)

copy_button.pack(
    side="right",
    padx=(5, 0)
)


copy_results_button = ttk.Button(
    filter_frame,
    text="Copy Results",
    command=copy_results
)

copy_results_button.pack(
    side="right",
    padx=(5, 0)
)


# ==============================================================================
# EVENTS
# ==============================================================================

tree.bind(
    "<<TreeviewSelect>>",
    show_details
)


search_var.trace_add(
    "write",
    perform_search
)


type_combo.bind(
    "<<ComboboxSelected>>",
    perform_search
)


return_type_combo.bind(
    "<<ComboboxSelected>>",
    perform_search
)


parameter_combo.bind(
    "<<ComboboxSelected>>",
    perform_search
)


native_combo.bind(
    "<<ComboboxSelected>>",
    perform_search
)


global_combo.bind(
    "<<ComboboxSelected>>",
    perform_search
)


# ==============================================================================
# KEYBOARD SHORTCUT
# ==============================================================================

def focus_search(event=None):

    search_entry.focus_set()

    search_entry.selection_range(
        0,
        "end"
    )


root.bind(
    "<Control-f>",
    focus_search
)


# ==============================================================================
# INITIAL SEARCH
# ==============================================================================

perform_search()

search_entry.focus_set()


# ==============================================================================
# RUN
# ==============================================================================

root.mainloop()
