# Copyright (C) 2026 Goldtime87
# SPDX-License-Identifier: GPL-3.0-only
# Argus API Catalogue Tools v1.0

import csv
import json
import os
import re
import shutil
from datetime import datetime
import time
from dataclasses import dataclass, field, asdict
from pathlib import Path
from typing import Optional


# ============================================================
# CONFIGURATION
# ============================================================

DEFAULT_SOURCE_DIRECTORY = (
    r"C:\Program Files (x86)\Steam\steamapps\common"
    r"\Skyrim Special Edition\Data\Scripts\Source"
)

API_CATALOGUE_FILENAME = "PSF_API_Catalogue.json"
API_FUNCTIONS_FILENAME = "PSF_API_Functions.csv"
PSF_CATALOGUE_FILENAME = "PSF_Catalogue.json"
ADAPTER_CATALOGUE_FILENAME = "PSF_Adapter_Catalogue.json"

CATALOGUE_VERSION = "1.1.0"
SCANNER_NAME = "PSFAPIScanner"

# Console progress update interval.
# Updating the Windows console for every file is expensive.
PROGRESS_INTERVAL = 0.25


# ============================================================
# PSF CLASSIFICATION
# ============================================================

PSF_ADAPTER_BASE = "PSFAdapter"
PSF_PROVIDER_BASE = "PSFProviderBase"
PSF_ACTION_BASE = "PSFActionBase"

PSF_FRAMEWORK_COMPONENTS = {
    "PSFServiceHub",
    "PSFRegistry",
    "PSFStateStore",
    "PSFEventBus",
    "PSFRuleManager",
    "PSFActionManager",
    "PSFProviderManager",
    "PSFAdapterManager",
    "PSFAPIManager",
}

PSF_BASE_CLASSES = {
    "PSFAdapter",
    "PSFProviderBase",
    "PSFActionBase",
}

# Pre-normalized classification sets.
PSF_BASE_CLASSES_NORMALIZED = {
    value.lower()
    for value in PSF_BASE_CLASSES
}

PSF_FRAMEWORK_COMPONENTS_NORMALIZED = {
    value.lower()
    for value in PSF_FRAMEWORK_COMPONENTS
}


# ============================================================
# ADAPTER CONTRACT
# ============================================================

ADAPTER_CONTRACT = [
    "GetAdapterID",
    "GetAdapterName",
    "GetAdapterVersion",
    "GetStateCount",
    "GetStateNamespace",
    "GetStateName",
    "GetStateValue",
    "GetValueCount",
    "GetValueNamespace",
    "GetValueName",
    "GetValueType",
    "GetNumericValue",
    "GetBoolValue",
    "GetStringValue",
]


# Pre-normalized adapter contract.
ADAPTER_CONTRACT_NORMALIZED = {
    value.lower()
    for value in ADAPTER_CONTRACT
}


# ============================================================
# REGEX
# ============================================================

SCRIPT_RE = re.compile(
    r"^\s*Scriptname\s+"
    r"(?P<name>[A-Za-z_][A-Za-z0-9_]*)"
    r"(?:\s+extends\s+(?P<extends>[A-Za-z_][A-Za-z0-9_:]*))?",
    re.IGNORECASE,
)

FUNCTION_RE = re.compile(
    r"^\s*"
    r"(?:(?P<return>[A-Za-z_][A-Za-z0-9_:]*(?:\[\])?)\s+)?"
    r"Function\s+"
    r"(?P<name>[A-Za-z_][A-Za-z0-9_]*)"
    r"\s*\((?P<params>[^)]*)\)"
    r"(?P<mods>.*)$",
    re.IGNORECASE,
)

EVENT_RE = re.compile(
    r"^\s*Event\s+"
    r"(?P<name>[A-Za-z_][A-Za-z0-9_]*)"
    r"\s*\((?P<params>[^)]*)\)"
    r"(?P<mods>.*)$",
    re.IGNORECASE,
)

PROPERTY_RE = re.compile(
    r"^\s*"
    r"(?P<type>[A-Za-z_][A-Za-z0-9_:]*(?:\[\])?)"
    r"\s+Property\s+"
    r"(?P<name>[A-Za-z_][A-Za-z0-9_]*)"
    r"(?P<rest>.*)$",
    re.IGNORECASE,
)

COMMENT_RE = re.compile(r";.*$")


# ============================================================
# DATA CLASSES
# ============================================================

@dataclass
class Parameter:
    type: str
    name: str
    default: Optional[str] = None


@dataclass
class FunctionDefinition:
    script: str
    name: str
    return_type: Optional[str]
    parameters: list[Parameter]
    native: bool
    global_function: bool
    source_file: str
    line: int
    declaration: str


@dataclass
class EventDefinition:
    script: str
    name: str
    parameters: list[Parameter]
    native: bool
    source_file: str
    line: int
    declaration: str


@dataclass
class PropertyDefinition:
    script: str
    name: str
    type: str
    auto: bool
    source_file: str
    line: int
    declaration: str


@dataclass
class ScriptDefinition:
    name: str
    extends: Optional[str]
    source_file: str
    functions: list[FunctionDefinition] = field(default_factory=list)
    events: list[EventDefinition] = field(default_factory=list)
    properties: list[PropertyDefinition] = field(default_factory=list)


# ============================================================
# GENERAL HELPERS
# ============================================================

def normalize_name(value: Optional[str]) -> str:
    if not value:
        return ""

    return value.strip().lower()


def normalize_path(path: Path) -> str:
    """
    Fast path normalization.

    Avoids Path.resolve() because resolve() can cause additional
    filesystem work when processing thousands of files.
    """

    try:
        return os.path.normcase(
            os.path.abspath(
                os.fspath(path)
            )
        )

    except Exception:
        return os.path.normcase(
            os.fspath(path)
        )


def sort_path_key(path: Path) -> str:
    """
    Cheap path sorting key.

    This deliberately does not call resolve() or stat().
    """

    return os.path.normcase(
        os.fspath(path)
    )


def strip_comments(line: str) -> str:
    return COMMENT_RE.sub("", line).rstrip()


def split_parameters(text: str) -> list[str]:
    if not text.strip():
        return []

    result = []
    current = []
    depth = 0

    for char in text:

        if char == "(":
            depth += 1

        elif char == ")":
            depth = max(
                0,
                depth - 1,
            )

        if char == "," and depth == 0:

            result.append(
                "".join(current).strip()
            )

            current = []

        else:

            current.append(char)

    if current:
        result.append(
            "".join(current).strip()
        )

    return result


def parse_parameter(
    parameter_text: str,
) -> Optional[Parameter]:

    text = parameter_text.strip()

    if not text:
        return None

    default = None

    if "=" in text:

        left, default = text.split(
            "=",
            1,
        )

        text = left.strip()
        default = default.strip()

    parts = text.split()

    if len(parts) < 2:

        return Parameter(
            type=parts[0] if parts else "",
            name="",
            default=default,
        )

    parameter_type = parts[0]
    parameter_name = parts[1]

    return Parameter(
        type=parameter_type,
        name=parameter_name,
        default=default,
    )


def parse_parameters(
    text: str,
) -> list[Parameter]:

    parameters = []

    for parameter_text in split_parameters(text):

        parameter = parse_parameter(
            parameter_text
        )

        if parameter is not None:
            parameters.append(parameter)

    return parameters


# ============================================================
# PARSING
# ============================================================

def parse_script_file(
    path: Path,
) -> tuple[
    Optional[ScriptDefinition],
    list[str],
]:

    warnings = []

    try:

        text = path.read_text(
            encoding="utf-8",
            errors="replace",
        )

    except Exception as exc:

        warnings.append(
            f"{path}: unable to read file: {exc}"
        )

        return None, warnings

    script_name = None
    extends_name = None

    functions = []
    events = []
    properties = []
    inside_property = False

    lines = text.splitlines()

    for line_number, raw_line in enumerate(
        lines,
        start=1,
    ):

        line = strip_comments(raw_line)

        if not line.strip():
            continue

        # ----------------------------------------------------
        # Scriptname
        # ----------------------------------------------------

        if script_name is None:

            match = SCRIPT_RE.match(line)

            if match:

                script_name = match.group(
                    "name"
                )

                extends_name = match.group(
                    "extends"
                )

                continue

        # ----------------------------------------------------
        # Function
        # ----------------------------------------------------

        if inside_property:
            if re.match(
                r"^\s*EndProperty\b",
                line,
                re.IGNORECASE
            ):
                inside_property = False
            continue

        match = FUNCTION_RE.match(line)

        if match:

            return_type = match.group(
                "return"
            )

            function_name = match.group(
                "name"
            )

            parameters_text = match.group(
                "params"
            )

            modifiers = (
                match.group("mods")
                or ""
            )

            modifiers_lower = (
                modifiers.lower()
            )

            functions.append(
                FunctionDefinition(
                    script=(
                        script_name
                        or path.stem
                    ),
                    name=function_name,
                    return_type=return_type,
                    parameters=parse_parameters(
                        parameters_text
                    ),
                    native=(
                        "native"
                        in modifiers_lower
                    ),
                    global_function=(
                        "global"
                        in modifiers_lower
                    ),
                    source_file=str(path),
                    line=line_number,
                    declaration=line.strip(),
                )
            )

            continue

        # ----------------------------------------------------
        # Event
        # ----------------------------------------------------

        match = EVENT_RE.match(line)

        if match:

            event_name = match.group(
                "name"
            )

            parameters_text = match.group(
                "params"
            )

            modifiers = (
                match.group("mods")
                or ""
            )

            modifiers_lower = (
                modifiers.lower()
            )

            events.append(
                EventDefinition(
                    script=(
                        script_name
                        or path.stem
                    ),
                    name=event_name,
                    parameters=parse_parameters(
                        parameters_text
                    ),
                    native=(
                        "native"
                        in modifiers_lower
                    ),
                    source_file=str(path),
                    line=line_number,
                    declaration=line.strip(),
                )
            )

            continue

        # ----------------------------------------------------
        # Property
        # ----------------------------------------------------

        match = PROPERTY_RE.match(line)

        if match:

            property_type = match.group(
                "type"
            )

            property_name = match.group(
                "name"
            )

            remainder = (
                match.group("rest")
                or ""
            )

            modifier_text = re.sub(
                r'"(?:\\.|[^"\\])*"',
                '""',
                remainder
            )

            is_auto = bool(
                re.search(
                    r"\b(?:Auto|AutoReadOnly)\b",
                    modifier_text,
                    re.IGNORECASE
                )
            )

            inside_property = not is_auto

            properties.append(
                PropertyDefinition(
                    script=(
                        script_name
                        or path.stem
                    ),
                    name=property_name,
                    type=property_type,
                    auto=is_auto,
                    source_file=str(path),
                    line=line_number,
                    declaration=line.strip(),
                )
            )

            continue

    if script_name is None:

        warnings.append(
            f"{path}: no Scriptname declaration found"
        )

        return None, warnings

    script = ScriptDefinition(
        name=script_name,
        extends=extends_name,
        source_file=str(path),
        functions=functions,
        events=events,
        properties=properties,
    )

    return script, warnings


# ============================================================
# SERIALIZATION
# ============================================================

def parameter_to_dict(
    parameter: Parameter,
) -> dict:

    return asdict(parameter)


def function_to_dict(
    function: FunctionDefinition,
) -> dict:

    return {
        "script": function.script,
        "name": function.name,
        "return_type": function.return_type,
        "parameters": [
            parameter_to_dict(parameter)
            for parameter in function.parameters
        ],
        "native": function.native,
        "global": function.global_function,
        "source_file": function.source_file,
        "line": function.line,
        "declaration": function.declaration,
    }


def event_to_dict(
    event: EventDefinition,
) -> dict:

    return {
        "script": event.script,
        "name": event.name,
        "parameters": [
            parameter_to_dict(parameter)
            for parameter in event.parameters
        ],
        "native": event.native,
        "source_file": event.source_file,
        "line": event.line,
        "declaration": event.declaration,
    }


def property_to_dict(
    prop: PropertyDefinition,
) -> dict:

    return {
        "script": prop.script,
        "name": prop.name,
        "type": prop.type,
        "auto": prop.auto,
        "source_file": prop.source_file,
        "line": prop.line,
        "declaration": prop.declaration,
    }


def script_to_dict(
    script: ScriptDefinition,
) -> dict:

    return {
        "name": script.name,
        "extends": script.extends,
        "source_file": script.source_file,
        "functions": [
            function_to_dict(function)
            for function in script.functions
        ],
        "events": [
            event_to_dict(event)
            for event in script.events
        ],
        "properties": [
            property_to_dict(prop)
            for prop in script.properties
        ],
    }


# ============================================================
# INHERITANCE
# ============================================================

def build_script_map(
    scripts: list[ScriptDefinition],
) -> tuple[
    dict[str, ScriptDefinition],
    dict[str, list[ScriptDefinition]],
]:

    scripts_by_name = {}
    duplicates = {}

    sorted_scripts = sorted(
        scripts,
        key=lambda script: (
            normalize_name(
                script.name
            ),
            os.path.normcase(
                script.source_file
            ),
        ),
    )

    for script in sorted_scripts:

        key = normalize_name(
            script.name
        )

        if key not in scripts_by_name:

            scripts_by_name[key] = script

        else:

            duplicates.setdefault(
                key,
                [],
            ).append(script)

    return (
        scripts_by_name,
        duplicates,
    )


def get_effective_functions(
    script_name: str,
    scripts_by_name: dict[str, ScriptDefinition],
    cache: Optional[
        dict[str, set[str]]
    ] = None,
    visiting: Optional[
        set[str]
    ] = None,
) -> set[str]:

    if cache is None:
        cache = {}

    if visiting is None:
        visiting = set()

    key = normalize_name(
        script_name
    )

    if key in cache:
        return cache[key]

    if key in visiting:
        return set()

    script = scripts_by_name.get(
        key
    )

    if script is None:
        return set()

    visiting.add(key)

    functions = {
        normalize_name(function.name)
        for function in script.functions
    }

    if script.extends:

        parent_functions = (
            get_effective_functions(
                script.extends,
                scripts_by_name,
                cache,
                visiting,
            )
        )

        functions.update(
            parent_functions
        )

    visiting.remove(key)

    cache[key] = functions

    return functions


def get_inherited_function_names(
    script: ScriptDefinition,
    scripts_by_name: dict[str, ScriptDefinition],
) -> set[str]:

    if not script.extends:
        return set()

    cache = {}

    parent_functions = (
        get_effective_functions(
            script.extends,
            scripts_by_name,
            cache,
            set(),
        )
    )

    direct_functions = {
        normalize_name(function.name)
        for function in script.functions
    }

    return (
        parent_functions
        - direct_functions
    )


# ============================================================
# PSF CLASSIFICATION
# ============================================================

def inherits_from(
    script: ScriptDefinition,
    target_base: str,
    scripts_by_name: dict[str, ScriptDefinition],
) -> bool:

    target_key = normalize_name(
        target_base
    )

    current_parent = script.extends
    visited = set()

    while current_parent:

        parent_key = normalize_name(
            current_parent
        )

        if parent_key in visited:
            return False

        visited.add(
            parent_key
        )

        if parent_key == target_key:
            return True

        parent_script = (
            scripts_by_name.get(
                parent_key
            )
        )

        if parent_script is None:
            return False

        current_parent = (
            parent_script.extends
        )

    return False


def is_named_psf_adapter(
    script_name: str,
) -> bool:

    name = normalize_name(
        script_name
    )

    if name == normalize_name(
        PSF_ADAPTER_BASE
    ):
        return False

    if name in {
        "psfadaptermanager",
        "psfadapterhelper",
    }:
        return False

    return (
        name.startswith("psf")
        and name.endswith("adapter")
    )


def classify_psf_script(
    script: ScriptDefinition,
    scripts_by_name: dict[str, ScriptDefinition],
) -> str:

    name_key = normalize_name(
        script.name
    )

    # --------------------------------------------------------
    # Base classes
    # --------------------------------------------------------

    if name_key in PSF_BASE_CLASSES_NORMALIZED:
        return "Base Classes"

    # --------------------------------------------------------
    # Framework components
    # --------------------------------------------------------

    if (
        name_key
        in PSF_FRAMEWORK_COMPONENTS_NORMALIZED
    ):
        return "Framework Components"

    # --------------------------------------------------------
    # Adapters
    # --------------------------------------------------------

    if inherits_from(
        script,
        PSF_ADAPTER_BASE,
        scripts_by_name,
    ):

        return "Adapters"

    if is_named_psf_adapter(
        script.name
    ):

        return "Adapters"

    # --------------------------------------------------------
    # Providers
    # --------------------------------------------------------

    if inherits_from(
        script,
        PSF_PROVIDER_BASE,
        scripts_by_name,
    ):

        return "Providers"

    # --------------------------------------------------------
    # Actions
    # --------------------------------------------------------

    if inherits_from(
        script,
        PSF_ACTION_BASE,
        scripts_by_name,
    ):

        return "Actions"

    # --------------------------------------------------------
    # Other PSF scripts
    # --------------------------------------------------------

    if name_key.startswith("psf"):
        return "PSF Scripts / Other"

    return ""


# ============================================================
# ADAPTER CONTRACT VALIDATION
# ============================================================

def validate_adapter_contract(
    script: ScriptDefinition,
    scripts_by_name: dict[str, ScriptDefinition],
) -> dict:

    effective_functions = (
        get_effective_functions(
            script.name,
            scripts_by_name,
        )
    )

    direct_functions = {
        normalize_name(function.name)
        for function in script.functions
    }

    missing = []
    inherited = []

    for required in ADAPTER_CONTRACT:

        required_key = normalize_name(
            required
        )

        if required_key not in effective_functions:

            missing.append(required)

        elif required_key not in direct_functions:

            inherited.append(required)

    return {
        "valid": len(missing) == 0,
        "missing": missing,
        "inherited": inherited,
        "contract_count": len(
            ADAPTER_CONTRACT
        ),
        "implemented_count": (
            len(ADAPTER_CONTRACT)
            - len(missing)
        ),
    }


# ============================================================
# BUILD PSF CATALOGUE
# ============================================================

def build_psf_catalogue(
    scripts: list[ScriptDefinition],
) -> dict:

    scripts_by_name, duplicates = (
        build_script_map(scripts)
    )

    psf_entries = []

    for key in sorted(
        scripts_by_name.keys()
    ):

        script = scripts_by_name[key]

        category = classify_psf_script(
            script,
            scripts_by_name,
        )

        if not category:
            continue

        # ----------------------------------------------------
        # Adapters are stored separately.
        # ----------------------------------------------------

        if category == "Adapters":
            continue

        entry = {
            "name": script.name,
            "category": category,
            "extends": script.extends,
            "source_file": script.source_file,

            "functions": [
                function_to_dict(function)
                for function in script.functions
            ],

            "events": [
                event_to_dict(event)
                for event in script.events
            ],

            "properties": [
                property_to_dict(prop)
                for prop in script.properties
            ],
        }

        psf_entries.append(
            entry
        )

    duplicate_entries = []

    for key in sorted(
        duplicates.keys()
    ):

        primary = scripts_by_name[key]

        duplicate_entries.append(
            {
                "name": primary.name,
                "selected_source": (
                    primary.source_file
                ),
                "duplicate_sources": [
                    script.source_file
                    for script in duplicates[key]
                ],
            }
        )

    category_counts = {}

    for entry in psf_entries:

        category = entry["category"]

        category_counts[category] = (
            category_counts.get(
                category,
                0,
            )
            + 1
        )

    return {
        "catalogue_version": CATALOGUE_VERSION,
        "scanner": SCANNER_NAME,

        "summary": {
            "psf_scripts_found": len(
                psf_entries
            ),

            "framework_components": (
                category_counts.get(
                    "Framework Components",
                    0,
                )
            ),

            "providers": (
                category_counts.get(
                    "Providers",
                    0,
                )
            ),

            "actions": (
                category_counts.get(
                    "Actions",
                    0,
                )
            ),

            "base_classes": (
                category_counts.get(
                    "Base Classes",
                    0,
                )
            ),

            "other_psf_scripts": (
                category_counts.get(
                    "PSF Scripts / Other",
                    0,
                )
            ),

            "duplicate_script_names": len(
                duplicate_entries
            ),
        },

        "duplicate_scripts": duplicate_entries,

        "scripts": psf_entries,
    }


# ============================================================
# BUILD ADAPTER CATALOGUE
# ============================================================

def build_adapter_catalogue(
    scripts: list[ScriptDefinition],
) -> dict:

    scripts_by_name, duplicates = (
        build_script_map(scripts)
    )

    adapters = []

    for key in sorted(
        scripts_by_name.keys()
    ):

        script = scripts_by_name[key]

        category = classify_psf_script(
            script,
            scripts_by_name,
        )

        if category != "Adapters":
            continue

        contract = (
            validate_adapter_contract(
                script,
                scripts_by_name,
            )
        )

        inherited_functions = sorted(
            get_inherited_function_names(
                script,
                scripts_by_name,
            )
        )

        entry = {
            "name": script.name,
            "category": "Adapter",
            "extends": script.extends,
            "source_file": script.source_file,

            "contract": contract,

            "inherited_functions": (
                inherited_functions
            ),

            "functions": [
                function_to_dict(function)
                for function in script.functions
            ],

            "events": [
                event_to_dict(event)
                for event in script.events
            ],

            "properties": [
                property_to_dict(prop)
                for prop in script.properties
            ],
        }

        adapters.append(
            entry
        )

    duplicate_entries = []

    for key in sorted(
        duplicates.keys()
    ):

        primary = scripts_by_name[key]

        category = classify_psf_script(
            primary,
            scripts_by_name,
        )

        if category != "Adapters":
            continue

        duplicate_entries.append(
            {
                "name": primary.name,
                "selected_source": (
                    primary.source_file
                ),
                "duplicate_sources": [
                    script.source_file
                    for script in duplicates[key]
                ],
            }
        )

    valid_count = sum(
        1
        for adapter in adapters
        if adapter["contract"]["valid"]
    )

    incomplete_count = (
        len(adapters)
        - valid_count
    )

    return {
        "catalogue_version": CATALOGUE_VERSION,
        "scanner": SCANNER_NAME,

        "summary": {
            "adapters_found": len(
                adapters
            ),

            "valid_adapters": valid_count,

            "incomplete_adapters": (
                incomplete_count
            ),

            "duplicate_script_names": len(
                duplicate_entries
            ),
        },

        "duplicate_scripts": duplicate_entries,

        "adapters": adapters,
    }


# ============================================================
# API CATALOGUE
# ============================================================

def build_api_catalogue(
    scripts: list[ScriptDefinition],
    warnings: list[str],
    source_directory: str,
    file_records: dict,
) -> dict:

    scripts_sorted = sorted(
        scripts,
        key=lambda script: (
            normalize_name(
                script.name
            ),
            os.path.normcase(
                script.source_file
            ),
        ),
    )

    functions = []
    events = []
    properties = []

    for script in scripts_sorted:

        functions.extend(
            function_to_dict(function)
            for function in script.functions
        )

        events.extend(
            event_to_dict(event)
            for event in script.events
        )

        properties.extend(
            property_to_dict(prop)
            for prop in script.properties
        )

    return {
        "catalogue_version": CATALOGUE_VERSION,
        "scanner": SCANNER_NAME,
        "source_directory": source_directory,

        "summary": {
            "psc_files_found": len(
                file_records
            ),

            "scripts_parsed": len(
                scripts_sorted
            ),

            "functions_found": len(
                functions
            ),

            "events_found": len(
                events
            ),

            "properties_found": len(
                properties
            ),

            "parse_warnings": len(
                warnings
            ),
        },

        "scripts": [
            script_to_dict(script)
            for script in scripts_sorted
        ],

        "functions": functions,
        "events": events,
        "properties": properties,

        "warnings": warnings,

        "file_records": file_records,
    }


# ============================================================
# FILE RECORDS
# ============================================================

def get_file_record(
    path: Path,
) -> dict:

    try:

        stat = path.stat()

        return {
            "size": stat.st_size,
            "modified": stat.st_mtime,
        }

    except Exception:

        return {
            "size": 0,
            "modified": 0,
        }


def load_existing_catalogue(
    path: Path,
) -> Optional[dict]:

    if not path.exists():
        return None

    try:

        with path.open(
            "r",
            encoding="utf-8",
        ) as file:

            return json.load(file)

    except Exception as exc:

        print()
        print(
            f"WARNING: Could not read existing catalogue: {exc}"
        )

        return None


# ============================================================
# SCRIPT DESERIALIZATION
# ============================================================

def parameter_from_dict(
    data: dict,
) -> Parameter:

    return Parameter(
        type=data.get(
            "type",
            "",
        ),
        name=data.get(
            "name",
            "",
        ),
        default=data.get(
            "default"
        ),
    )


def function_from_dict(
    data: dict,
) -> FunctionDefinition:

    return FunctionDefinition(
        script=data.get(
            "script",
            "",
        ),
        name=data.get(
            "name",
            "",
        ),
        return_type=data.get(
            "return_type"
        ),
        parameters=[
            parameter_from_dict(parameter)
            for parameter in data.get(
                "parameters",
                [],
            )
        ],
        native=data.get(
            "native",
            False,
        ),
        global_function=data.get(
            "global",
            False,
        ),
        source_file=data.get(
            "source_file",
            "",
        ),
        line=data.get(
            "line",
            0,
        ),
        declaration=data.get(
            "declaration",
            "",
        ),
    )


def event_from_dict(
    data: dict,
) -> EventDefinition:

    return EventDefinition(
        script=data.get(
            "script",
            "",
        ),
        name=data.get(
            "name",
            "",
        ),
        parameters=[
            parameter_from_dict(parameter)
            for parameter in data.get(
                "parameters",
                [],
            )
        ],
        native=data.get(
            "native",
            False,
        ),
        source_file=data.get(
            "source_file",
            "",
        ),
        line=data.get(
            "line",
            0,
        ),
        declaration=data.get(
            "declaration",
            "",
        ),
    )


def property_from_dict(
    data: dict,
) -> PropertyDefinition:

    return PropertyDefinition(
        script=data.get(
            "script",
            "",
        ),
        name=data.get(
            "name",
            "",
        ),
        type=data.get(
            "type",
            "",
        ),
        auto=data.get(
            "auto",
            False,
        ),
        source_file=data.get(
            "source_file",
            "",
        ),
        line=data.get(
            "line",
            0,
        ),
        declaration=data.get(
            "declaration",
            "",
        ),
    )


def script_from_dict(
    data: dict,
) -> ScriptDefinition:

    return ScriptDefinition(
        name=data.get(
            "name",
            "",
        ),
        extends=data.get(
            "extends"
        ),
        source_file=data.get(
            "source_file",
            "",
        ),

        functions=[
            function_from_dict(function)
            for function in data.get(
                "functions",
                [],
            )
        ],

        events=[
            event_from_dict(event)
            for event in data.get(
                "events",
                [],
            )
        ],

        properties=[
            property_from_dict(prop)
            for prop in data.get(
                "properties",
                [],
            )
        ],
    )


# ============================================================
# FULL SCAN
# ============================================================

def discover_psc_files(source_directory: Path):
    for path in source_directory.rglob("*.psc"):
        directories = path.relative_to(source_directory).parts[:-1]
        if any(
            name.casefold() in {"backup", "backups", "ssebackup", "ssedraft"}
            or name.casefold().startswith((
                "backup_", "backup-", "backups_", "backups-",
                "ssebackup_", "ssebackup-",
            ))
            or re.fullmatch(
                r"psf_.*_backup_[0-9]{8}_[0-9]{6}",
                name,
                re.IGNORECASE
            )
            for name in directories
        ):
            continue
        if path.is_file():
            yield path


def perform_full_scan(
    source_directory: Path,
) -> tuple[
    list[ScriptDefinition],
    list[str],
    dict,
]:

    print()
    print("=" * 70)
    print("FULL SCAN")
    print("=" * 70)

    # --------------------------------------------------------
    # Discover all PSC files
    # --------------------------------------------------------
    #
    # Do not use normalize_path() as the sort key.
    # That would perform unnecessary path normalization for
    # every file before scanning even begins.
    # --------------------------------------------------------

    psc_files = list(
        discover_psc_files(source_directory)
    )

    psc_files.sort(
        key=sort_path_key
    )

    total_files = len(
        psc_files
    )

    print()
    print(
        f"Source folder: {source_directory}"
    )

    print(
        f"PSC files found: {total_files}"
    )

    print()

    scripts = []
    warnings = []
    file_records = {}

    # --------------------------------------------------------
    # Progress
    # --------------------------------------------------------

    last_progress_time = (
        time.monotonic()
    )

    for index, path in enumerate(
        psc_files,
        start=1,
    ):

        current_time = (
            time.monotonic()
        )

        if (
            current_time
            - last_progress_time
            >= PROGRESS_INTERVAL
            or index == total_files
        ):

            print(
                f"\rScanning "
                f"{index}/{total_files}: "
                f"{path.name}",
                end="",
                flush=True,
            )

            last_progress_time = (
                current_time
            )

        # ----------------------------------------------------
        # Parse
        # ----------------------------------------------------

        script, script_warnings = (
            parse_script_file(path)
        )

        # ----------------------------------------------------
        # Record file state
        # ----------------------------------------------------

        normalized = normalize_path(
            path
        )

        file_records[
            normalized
        ] = get_file_record(
            path
        )

        # ----------------------------------------------------
        # Store parsed script
        # ----------------------------------------------------

        if script is not None:
            scripts.append(
                script
            )

        if script_warnings:
            warnings.extend(
                script_warnings
            )

    print()
    print()

    return (
        scripts,
        warnings,
        file_records,
    )


# ============================================================
# INCREMENTAL SCAN
# ============================================================

def perform_incremental_scan(
    source_directory: Path,
    existing_catalogue: dict,
) -> tuple[
    list[ScriptDefinition],
    list[str],
    dict,
]:

    print()
    print("=" * 70)
    print("INCREMENTAL SCAN")
    print("=" * 70)

    # --------------------------------------------------------
    # Discover current PSC files
    # --------------------------------------------------------

    current_files = list(
        discover_psc_files(source_directory)
    )

    current_files.sort(
        key=sort_path_key
    )

    old_records = (
        existing_catalogue.get(
            "file_records",
            {},
        )
    )

    old_scripts = (
        existing_catalogue.get(
            "scripts",
            [],
        )
    )

    # --------------------------------------------------------
    # Rebuild scripts indexed by source file
    # --------------------------------------------------------

    scripts_by_file = {}

    for script_data in old_scripts:

        source_file = (
            script_data.get(
                "source_file",
                "",
            )
        )

        if source_file:

            scripts_by_file[
                normalize_path(
                    Path(source_file)
                )
            ] = script_from_dict(
                script_data
            )

    # --------------------------------------------------------
    # Compare current files against catalogue
    # --------------------------------------------------------

    current_records = {}

    changed_files = []
    unchanged_files = []

    for path in current_files:

        normalized = normalize_path(
            path
        )

        current_record = (
            get_file_record(path)
        )

        current_records[
            normalized
        ] = current_record

        old_record = old_records.get(
            normalized
        )

        if old_record is None:

            changed_files.append(
                path
            )

            continue

        if (
            old_record.get("size")
            != current_record.get("size")
            or
            old_record.get("modified")
            != current_record.get("modified")
        ):

            changed_files.append(
                path
            )

        else:

            unchanged_files.append(
                path
            )

    # --------------------------------------------------------
    # Detect deleted files
    # --------------------------------------------------------

    deleted_files = [
        old_path
        for old_path in old_records
        if old_path
        not in current_records
    ]

    print()
    print(
        f"Current PSC files: {len(current_files)}"
    )

    print(
        f"Unchanged files:    {len(unchanged_files)}"
    )

    print(
        f"Changed/new files:  {len(changed_files)}"
    )

    print(
        f"Deleted files:      {len(deleted_files)}"
    )

    print()

    # --------------------------------------------------------
    # Parse changed files
    # --------------------------------------------------------

    warnings = []

    total_changed = len(
        changed_files
    )

    last_progress_time = (
        time.monotonic()
    )

    for index, path in enumerate(
        changed_files,
        start=1,
    ):

        current_time = (
            time.monotonic()
        )

        if (
            current_time
            - last_progress_time
            >= PROGRESS_INTERVAL
            or index == total_changed
        ):

            print(
                f"\rParsing changed files "
                f"{index}/{total_changed}: "
                f"{path.name}",
                end="",
                flush=True,
            )

            last_progress_time = (
                current_time
            )

        normalized = normalize_path(
            path
        )

        script, script_warnings = (
            parse_script_file(path)
        )

        if script_warnings:

            warnings.extend(
                script_warnings
            )

        if script is None:

            scripts_by_file.pop(
                normalized,
                None,
            )

        else:

            scripts_by_file[
                normalized
            ] = script

    if total_changed:
        print()
        print()

    # --------------------------------------------------------
    # Remove deleted files
    # --------------------------------------------------------

    for deleted_file in deleted_files:

        scripts_by_file.pop(
            deleted_file,
            None,
        )

    scripts = list(
        scripts_by_file.values()
    )

    return (
        scripts,
        warnings,
        current_records,
    )


# ============================================================
# SAVE CATALOGUES
# ============================================================

def save_json(
    path: Path,
    data: dict,
) -> None:

    path.parent.mkdir(
        parents=True,
        exist_ok=True,
    )

    with path.open(
        "w",
        encoding="utf-8",
    ) as file:

        json.dump(
            data,
            file,
            indent=2,
            ensure_ascii=False,
        )


def save_functions_csv(
    path: Path,
    scripts: list[ScriptDefinition],
) -> None:

    path.parent.mkdir(
        parents=True,
        exist_ok=True,
    )

    with path.open(
        "w",
        encoding="utf-8-sig",
        newline="",
    ) as file:

        writer = csv.writer(file)

        writer.writerow(
            [
                "Script",
                "Function",
                "Return Type",
                "Parameters",
                "Native",
                "Global",
                "Source File",
                "Line",
                "Declaration",
            ]
        )

        sorted_scripts = sorted(
            scripts,
            key=lambda item: normalize_name(
                item.name
            ),
        )

        for script in sorted_scripts:

            for function in script.functions:

                parameters = ", ".join(
                    (
                        f"{parameter.type} "
                        f"{parameter.name}"
                        + (
                            f" = {parameter.default}"
                            if parameter.default
                            is not None
                            else ""
                        )
                    )
                    for parameter
                    in function.parameters
                )

                writer.writerow(
                    [
                        function.script,
                        function.name,
                        function.return_type
                        or "",
                        parameters,
                        function.native,
                        function.global_function,
                        function.source_file,
                        function.line,
                        function.declaration,
                    ]
                )


# ============================================================
# REPORTING
# ============================================================

def print_summary(
    scripts: list[ScriptDefinition],
    warnings: list[str],
    psf_catalogue: dict,
    adapter_catalogue: dict,
) -> None:

    function_count = sum(
        len(script.functions)
        for script in scripts
    )

    event_count = sum(
        len(script.events)
        for script in scripts
    )

    property_count = sum(
        len(script.properties)
        for script in scripts
    )

    print()
    print("=" * 70)
    print("SCAN COMPLETE")
    print("=" * 70)

    print()
    print(
        f"Scripts parsed:    {len(scripts)}"
    )

    print(
        f"Functions found:   {function_count}"
    )

    print(
        f"Events found:      {event_count}"
    )

    print(
        f"Properties found:  {property_count}"
    )

    print(
        f"Parse warnings:    {len(warnings)}"
    )

    # --------------------------------------------------------
    # PSF CATALOGUE
    # --------------------------------------------------------

    print()
    print("PSF CATALOGUE")
    print("-" * 70)

    summary = psf_catalogue[
        "summary"
    ]

    print(
        f"PSF scripts:       "
        f"{summary['psf_scripts_found']}"
    )

    print(
        f"Framework:         "
        f"{summary['framework_components']}"
    )

    print(
        f"Providers:         "
        f"{summary['providers']}"
    )

    print(
        f"Actions:           "
        f"{summary['actions']}"
    )

    print(
        f"Base classes:      "
        f"{summary['base_classes']}"
    )

    print(
        f"Other PSF:         "
        f"{summary['other_psf_scripts']}"
    )

    print(
        f"Duplicate names:   "
        f"{summary['duplicate_script_names']}"
    )

    # --------------------------------------------------------
    # ADAPTER CATALOGUE
    # --------------------------------------------------------

    print()
    print("ADAPTER CATALOGUE")
    print("-" * 70)

    adapter_summary = (
        adapter_catalogue[
            "summary"
        ]
    )

    print(
        f"Adapters found:    "
        f"{adapter_summary['adapters_found']}"
    )

    print(
        f"Valid adapters:    "
        f"{adapter_summary['valid_adapters']}"
    )

    print(
        f"Incomplete:        "
        f"{adapter_summary['incomplete_adapters']}"
    )

    print(
        f"Duplicate names:   "
        f"{adapter_summary['duplicate_script_names']}"
    )

    print()
    print("DISCOVERED PSF ADAPTERS")
    print("-" * 70)

    adapters = adapter_catalogue[
        "adapters"
    ]

    if not adapters:

        print("  None found.")

    else:

        for adapter in adapters:

            contract = adapter.get(
                "contract",
                {},
            )

            if contract.get("valid"):

                status = "VALID"

            else:

                missing = contract.get(
                    "missing",
                    [],
                )

                status = (
                    "INCOMPLETE: "
                    + ", ".join(missing)
                )

            print(
                f"  {adapter['name']}  "
                f"[{status}]"
            )

            inherited = contract.get(
                "inherited",
                [],
            )

            if inherited:

                print(
                    "      Inherited contract: "
                    + ", ".join(inherited)
                )

    # --------------------------------------------------------
    # DUPLICATES
    # --------------------------------------------------------

    duplicate_entries = (
        psf_catalogue.get(
            "duplicate_scripts",
            [],
        )
    )

    adapter_duplicates = (
        adapter_catalogue.get(
            "duplicate_scripts",
            [],
        )
    )

    if duplicate_entries:

        print()
        print("DUPLICATE PSF SCRIPT NAMES")
        print("-" * 70)

        for duplicate in duplicate_entries:

            print(
                f"  {duplicate['name']}"
            )

            print(
                f"      Selected: "
                f"{duplicate['selected_source']}"
            )

            for source in duplicate[
                "duplicate_sources"
            ]:

                print(
                    f"      Duplicate: "
                    f"{source}"
                )

    if adapter_duplicates:

        print()
        print("DUPLICATE ADAPTER SCRIPT NAMES")
        print("-" * 70)

        for duplicate in adapter_duplicates:

            print(
                f"  {duplicate['name']}"
            )

            print(
                f"      Selected: "
                f"{duplicate['selected_source']}"
            )

            for source in duplicate[
                "duplicate_sources"
            ]:

                print(
                    f"      Duplicate: "
                    f"{source}"
                )

    # --------------------------------------------------------
    # WARNINGS
    # --------------------------------------------------------

    if warnings:

        print()
        print("PARSE WARNINGS")
        print("-" * 70)

        for warning in warnings[:25]:

            print(
                f"  {warning}"
            )

        if len(warnings) > 25:

            print(
                f"  ... and "
                f"{len(warnings) - 25} more."
            )


# ============================================================
# ADAPTER REPORT
# ============================================================

def print_adapter_report(
    adapter_catalogue: dict,
) -> None:

    print()
    print("=" * 70)
    print("ADAPTER CONTRACT REPORT")
    print("=" * 70)

    adapters = adapter_catalogue[
        "adapters"
    ]

    if not adapters:

        print()
        print(
            "No PSF adapters discovered."
        )

        return

    for adapter in adapters:

        contract = adapter.get(
            "contract",
            {},
        )

        print()
        print(
            adapter["name"]
        )

        print("-" * 70)

        print(
            f"Source:   "
            f"{adapter['source_file']}"
        )

        print(
            f"Extends:  "
            f"{adapter.get('extends') or '(none)'}"
        )

        print(
            f"Status:   "
            f"{'VALID' if contract.get('valid') else 'INCOMPLETE'}"
        )

        print(
            f"Contract: "
            f"{contract.get('implemented_count', 0)}/"
            f"{contract.get('contract_count', 0)}"
        )

        inherited = contract.get(
            "inherited",
            [],
        )

        if inherited:

            print(
                "Inherited:"
            )

            for name in inherited:

                print(
                    f"  + {name}"
                )

        missing = contract.get(
            "missing",
            [],
        )

        if missing:

            print(
                "Missing:"
            )

            for name in missing:

                print(
                    f"  - {name}"
                )


# ============================================================
# MAIN SCANNER
# ============================================================

def choose_source_directory() -> Optional[Path]:

    print()
    print("=" * 70)
    print("PSF API / PSF CATALOGUE SCANNER")
    print("=" * 70)

    print()
    print(
        "Default Skyrim source folder:"
    )

    print(
        DEFAULT_SOURCE_DIRECTORY
    )

    print()

    user_input = input(
        "Press ENTER to use the default, "
        "or enter another folder:\n> "
    ).strip()

    if not user_input:

        directory = Path(
            DEFAULT_SOURCE_DIRECTORY
        )

    else:

        directory = Path(
            user_input.strip('"')
        )

    if not directory.exists():

        print()
        print(
            "ERROR: Source folder does not exist:"
        )

        print(
            directory
        )

        return None

    if not directory.is_dir():

        print()
        print(
            "ERROR: Selected path is not a folder:"
        )

        print(
            directory
        )

        return None

    return directory.resolve()


def choose_scan_mode(
    api_catalogue_path: Path,
) -> str:

    if not api_catalogue_path.exists():

        print()
        print(
            "No existing API catalogue found."
        )

        print(
            "A full scan will be performed."
        )

        return "full"

    print()
    print(
        "Existing API catalogue found."
    )

    print()
    print(
        "1. Incremental Scan"
    )

    print(
        "2. Full Rescan"
    )

    print()

    while True:

        choice = input(
            "Select scan mode [1/2]: "
        ).strip()

        if choice == "1":
            return "incremental"

        if choice == "2":
            return "full"

        print(
            "Please enter 1 or 2."
        )


def main() -> None:

    source_directory = (
        choose_source_directory()
    )

    if source_directory is None:

        input(
            "\nPress ENTER to exit..."
        )

        return

    output_input = input(
        "\nOutput folder for the master catalogue and reports "
        "(ENTER = source folder):\n> "
    ).strip().strip('"')
    output_directory = (
        Path(output_input).expanduser().resolve()
        if output_input else source_directory
    )
    print(f"Output folder: {output_directory}")
    if input("Continue with this output folder? [y/N]: ").strip().lower() != "y":
        print("Cancelled; no files written.")
        return

    api_catalogue_path = (
        output_directory
        / API_CATALOGUE_FILENAME
    )

    api_functions_path = (
        output_directory
        / API_FUNCTIONS_FILENAME
    )

    psf_catalogue_path = (
        output_directory
        / PSF_CATALOGUE_FILENAME
    )

    adapter_catalogue_path = (
        output_directory
        / ADAPTER_CATALOGUE_FILENAME
    )

    scan_mode = choose_scan_mode(
        api_catalogue_path
    )

    existing_catalogue = None

    if scan_mode == "incremental":

        existing_catalogue = (
            load_existing_catalogue(
                api_catalogue_path
            )
        )

        if existing_catalogue is None:

            print()
            print(
                "Existing catalogue could not be "
                "loaded."
            )

            print(
                "Falling back to full scan."
            )

            scan_mode = "full"

    if scan_mode == "incremental":
        recorded_source = existing_catalogue.get("source_directory", "")
        if not recorded_source or Path(recorded_source).resolve() != source_directory:
            print("Source folder changed; performing a full scan.")
            scan_mode = "full"

    # --------------------------------------------------------
    # SCAN
    # --------------------------------------------------------

    if scan_mode == "full":

        scripts, warnings, file_records = (
            perform_full_scan(
                source_directory
            )
        )

    else:

        scripts, warnings, file_records = (
            perform_incremental_scan(
                source_directory,
                existing_catalogue,
            )
        )

    if not scripts:
        print("ERROR: No scripts parsed. Existing outputs were not changed.")
        input("\nPress ENTER to exit...")
        return

    # --------------------------------------------------------
    # BUILD API CATALOGUE
    # --------------------------------------------------------

    api_catalogue = build_api_catalogue(
        scripts=scripts,
        warnings=warnings,
        source_directory=str(
            source_directory
        ),
        file_records=file_records,
    )

    # --------------------------------------------------------
    # BUILD PSF CATALOGUE
    # --------------------------------------------------------

    psf_catalogue = (
        build_psf_catalogue(
            scripts
        )
    )

    psf_catalogue[
        "source_directory"
    ] = str(
        source_directory
    )

    # --------------------------------------------------------
    # BUILD ADAPTER CATALOGUE
    # --------------------------------------------------------

    adapter_catalogue = (
        build_adapter_catalogue(
            scripts
        )
    )

    adapter_catalogue[
        "source_directory"
    ] = str(
        source_directory
    )

    # --------------------------------------------------------
    # SAVE
    # --------------------------------------------------------

    existing_files = [
        path for path in (api_catalogue_path, psf_catalogue_path,
                          adapter_catalogue_path, api_functions_path)
        if path.exists()
    ]
    if existing_files:
        backup = output_directory / ("PSF_Scanner_backup_" +
                                     datetime.now().strftime("%Y%m%d_%H%M%S_%f"))
        backup.mkdir(parents=True)
        for path in existing_files:
            shutil.copy2(path, backup / path.name)
        print(f"Previous outputs backed up to: {backup}")

    save_json(
        api_catalogue_path,
        api_catalogue,
    )

    save_json(
        psf_catalogue_path,
        psf_catalogue,
    )

    save_json(
        adapter_catalogue_path,
        adapter_catalogue,
    )

    save_functions_csv(
        api_functions_path,
        scripts,
    )

    # --------------------------------------------------------
    # DISPLAY RESULTS
    # --------------------------------------------------------

    print_summary(
        scripts,
        warnings,
        psf_catalogue,
        adapter_catalogue,
    )

    print_adapter_report(
        adapter_catalogue
    )

    # --------------------------------------------------------
    # OUTPUT FILES
    # --------------------------------------------------------

    print()
    print("=" * 70)
    print("OUTPUT FILES")
    print("=" * 70)

    print()
    print("API Catalogue:")
    print(
        f"  {api_catalogue_path}"
    )

    print()
    print("API Functions CSV:")
    print(
        f"  {api_functions_path}"
    )

    print()
    print("PSF Catalogue:")
    print(
        f"  {psf_catalogue_path}"
    )

    print()
    print("Adapter Catalogue:")
    print(
        f"  {adapter_catalogue_path}"
    )

    print()
    print("=" * 70)
    print("DONE")
    print("=" * 70)

    input(
        "\nPress ENTER to exit..."
    )


if __name__ == "__main__":
    main()
