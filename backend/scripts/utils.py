"""
Shared utilities for VenomScope ingestion scripts.

Contains:
  - Filename parser (handles multiple naming patterns from real-world data)
  - Directory scanner for structure files
  - Rate limiter for API calls
  - Crystallization artifact set (excluded from ligand detection)
  - Venom protein family classifier (21 families)
  - Progress display helper
"""

from __future__ import annotations

import re
import sys
import time
from pathlib import Path


# ---------------------------------------------------------------------------
# Crystallization artifacts — HETATM residue names that are NOT real ligands.
# These are buffers, ions, cryoprotectants, and detergents commonly found in
# PDB/CIF files. Extend this set if you see junk in your ligands column.
# ---------------------------------------------------------------------------
CRYSTALLIZATION_ARTIFACTS: frozenset[str] = frozenset({
    # Water
    "HOH", "DOD", "WAT",
    # Common ions
    "NA", "CL", "MG", "ZN", "CA", "K", "MN", "FE", "FE2", "CU", "CU1",
    "CO", "NI", "CD", "BR", "IOD", "CS", "BA", "SR", "RB", "LI", "HG",
    "PT", "AU", "AG", "PB", "TL", "YB", "SM", "EU", "GD", "TB", "HO",
    "LU", "W", "OS", "IR", "RU", "RH", "PD",
    # Sulfate / phosphate
    "SO4", "PO4", "NO3", "CO3",
    # Common cryoprotectants and buffers
    "GOL", "EDO", "PEG", "PGE", "1PE", "P6G", "PE4", "PG4", "PEU",
    "MPD", "DMS", "BME", "DTT",
    "MES", "EPE", "TRS", "FMT", "IMD", "IPA", "ACT", "ACE", "ACY",
    "MLI", "SIN", "CIT", "TAR", "MAL", "SUC",
    # Detergents / lipids
    "BOG", "LDA", "SDS", "OLC", "PLM", "MYR", "LMT",
    # Modified amino acids (crystallographic artefacts, not ligands)
    "MSE", "CSO", "SEP", "TPO", "PTR", "HYP", "MLY",
    # Other common buffer/additive residues
    "UNX", "UNL",  # unknown atoms / ligands
})


# ---------------------------------------------------------------------------
# Venom protein family mapping — patterns found in UniProt SIMILARITY comments
# mapped to (family_name, family_code) pairs.
# ---------------------------------------------------------------------------
VENOM_FAMILY_PATTERNS: list[tuple[str, str, str]] = [
    (r"snake\s+venom\s+metallo\s*protease|svmp|metalloproteinase", "Snake Venom Metalloproteinases", "SVMP"),
    (r"phospholipase\s+a2|pla2|phospholipase\s+a\(2\)", "Phospholipase A2", "PLA2"),
    (r"snake\s+venom\s+serine\s+protease|svsp|serine\s+proteinase|thrombin.like|plasminogen\s+activator|prothrombin\s+activator|protein\s+c\s+activator|peptidase\s+s1", "Snake Venom Serine Protease", "SVSP"),
    (r"three.finger|3ftx|three-finger\s+toxin|3-finger", "Three-Finger Toxin", "3FTx"),
    (r"c.type\s+lectin|snaclec|ctl|venom\s+lectin", "C-type Lectin / Snaclec", "CTL"),
    (r"crisp|cysteine.rich\s+secretory", "Cysteine-Rich Secretory Protein", "CRISP"),
    (r"l.amino\s+acid\s+oxidase|laao", "L-Amino Acid Oxidase", "LAAO"),
    (r"disintegrin", "Disintegrin", "DIS"),
    (r"kunitz", "Kunitz-type Inhibitor", "KUN"),
    (r"hyaluronidase", "Hyaluronidase", "HYAL"),
    (r"nerve\s+growth\s+factor|ngf", "Nerve Growth Factor", "NGF"),
    (r"natriuretic", "Natriuretic Peptide", "NP"),
    (r"cystatin", "Cystatin", "CYS"),
    (r"ohanin", "Ohanin-like", "OHN"),
    (r"vespryn|thaicobrin", "Vespryn", "VSP"),
    (r"waprin", "Waprin", "WAP"),
    (r"vascular\s+endothelial\s+growth|vegf", "Vascular Endothelial Growth Factor", "VEGF"),
    (r"cobra\s+venom\s+factor|cvf|complement", "Cobra Venom Factor", "CVF"),
    (r"phosphodiesterase|pde", "Phosphodiesterase", "PDE"),
    (r"acetylcholinesterase|ache", "Acetylcholinesterase", "AChE"),
    (r"nucleotidase", "5'-Nucleotidase", "5NUC"),
    (r"peptidase\s+m1", "Peptidase M1", "M1"),
]


def classify_venom_family(text: str) -> tuple[str, str, str | None]:
    """
    Match text (name, similarity, keywords) against known venom protein families.
    Also extracts structural subgroups if applicable (e.g., PLA2 Group I).

    Args:
        text: The text to search for family keywords.

    Returns:
        (family_name, family_code, subgroup) tuple. Falls back to ("L-Amino Acid Oxidase", "LAAO", None).
    """
    text_lower = text.lower()
    
    family_name, family_code = "L-Amino Acid Oxidase", "LAAO"
    for pattern, name, code in VENOM_FAMILY_PATTERNS:
        if re.search(pattern, text_lower):
            family_name, family_code = name, code
            break
            
    subgroup = None
    
    # Structural subgroup extraction for specific families
    if family_code == "PLA2":
        if re.search(r"group i\b", text_lower) and not re.search(r"group ii|group iii", text_lower):
            subgroup = "Group I"
        elif re.search(r"group ii\b", text_lower) and not re.search(r"group iii", text_lower):
            subgroup = "Group II"
        elif re.search(r"group iii\b", text_lower):
            subgroup = "Group III"
    elif family_code == "3FTx":
        if "short-chain" in text_lower or "short chain" in text_lower:
            subgroup = "Short-chain"
        elif "long-chain" in text_lower or "long chain" in text_lower:
            subgroup = "Long-chain"
        elif "non-conventional" in text_lower or "non conventional" in text_lower:
            subgroup = "Non-conventional"
        elif "weak" in text_lower:
            subgroup = "Weak toxin"
    elif family_code == "SVMP":
        if re.search(r"p-iii|piii\b", text_lower):
            subgroup = "P-III"
        elif re.search(r"p-ii|pii\b", text_lower):
            subgroup = "P-II"
        elif re.search(r"p-i|pi\b", text_lower):
            subgroup = "P-I"
            
    return family_name, family_code, subgroup


# ---------------------------------------------------------------------------
# Filename parsing
#
# Real-world filenames from the user's data have these patterns:
#   P01379_1LSI.pdb         (clean underscore separator)
#   P0C1Z0 _1FSC.pdb        (space + underscore)
#   P0C1Z0 1B41.pdb         (space only, no underscore)
#   P01443 4OM5.pdb          (space only)
#   P075251CHV.pdb           (NO separator — UniProt ID glued to PDB ID)
#   P0DTS8.pdb               (UniProt ID only, no PDB ID)
#   P59071_1cl5.pdb          (lowercase PDB ID)
#   P0DI84 _3KVE.pdb         (space before underscore — duplicate of P0DI84_3KVE.pdb)
#
# Strategy:
#   1. Strip extension, clean whitespace around separators
#   2. PDB IDs are ALWAYS exactly 4 alphanumeric chars
#   3. UniProt IDs are 6-10 alphanumeric chars (some have hyphens in rare cases)
#   4. Try splitting on _ first, then space, then grab last 4 chars as PDB ID
# ---------------------------------------------------------------------------

# Regex for a standard UniProt accession (6 or 10 char alphanumeric)
_UNIPROT_RE = re.compile(r"^[A-Z0-9]{6,10}$", re.IGNORECASE)
# Regex for a PDB ID (exactly 4 chars: digit + 3 alphanumeric)
_PDB_RE = re.compile(r"^[0-9][A-Z0-9]{3}$", re.IGNORECASE)


def parse_structure_filename(filename: str) -> tuple[str, str]:
    """
    Parse a structure filename into (uniprot_id, pdb_id).

    Handles multiple real-world naming patterns:
      - P01379_1LSI.pdb      → ('P01379', '1LSI')
      - P0C1Z0 _1FSC.pdb     → ('P0C1Z0', '1FSC')
      - P0C1Z0 1B41.pdb      → ('P0C1Z0', '1B41')
      - P075251CHV.pdb        → ('P07525', '1CHV')
      - P59071_1cl5.pdb       → ('P59071', '1CL5')

    Args:
        filename: The filename (with or without extension).

    Returns:
        Tuple of (uniprot_id, pdb_id). PDB ID is always uppercased.

    Raises:
        ValueError: If the filename can't be parsed into valid UniProt + PDB IDs.
    """
    stem = Path(filename).stem.strip()

    # ── Step 1: Normalize whitespace/separators ──
    # "P0C1Z0 _1FSC" → "P0C1Z0_1FSC"
    # "P0C1Z0 1B41"  → "P0C1Z0_1B41"
    normalized = re.sub(r"\s+_\s*", "_", stem)       # " _" → "_"
    normalized = re.sub(r"\s+", "_", normalized)       # spaces → underscore
    # Now everything uses underscore or no separator

    # ── Step 2: Try splitting on underscore ──
    if "_" in normalized:
        # Split on last underscore (handles edge cases)
        parts = normalized.rsplit("_", maxsplit=1)
        uniprot_id = parts[0].strip()
        pdb_id = parts[1].strip().upper()

        if _PDB_RE.match(pdb_id) and len(uniprot_id) >= 6:
            return uniprot_id, pdb_id

    # ── Step 3: No separator — try grabbing last 4 chars as PDB ID ──
    # e.g. "P075251CHV" → uniprot="P07525", pdb="1CHV"
    if len(normalized) >= 10:
        candidate_pdb = normalized[-4:].upper()
        candidate_uniprot = normalized[:-4]

        if _PDB_RE.match(candidate_pdb) and len(candidate_uniprot) >= 6:
            return candidate_uniprot, candidate_pdb

    # ── Step 4: Maybe it's just a UniProt ID with no PDB ID ──
    # e.g. "P0DTS8.pdb"
    if _UNIPROT_RE.match(normalized):
        raise ValueError(
            f"'{filename}' looks like a UniProt ID only (no PDB ID). "
            f"Skipping — structures need both UniProt and PDB IDs."
        )

    raise ValueError(
        f"Cannot parse '{filename}': doesn't match any known pattern. "
        f"Expected 'UniProtID_PDBID.ext' or 'UniProtID PDBID.ext'"
    )


def scan_structure_files(
    directory: Path,
    extensions: tuple[str, ...] = (".cif", ".pdb", ".ent"),
    recursive: bool = True,
) -> list[tuple[str, str, Path]]:
    """
    Scan a directory for structure files and parse UniProt/PDB IDs from filenames.

    Args:
        directory: Path to the directory containing structure files.
        extensions: File extensions to include.
        recursive: If True, scan subdirectories too (for family-organized folders).

    Returns:
        List of (uniprot_id, pdb_id, file_path) tuples.
        Files that can't be parsed are skipped with a warning.
        Duplicates (same uniprot_id + pdb_id) are deduplicated (first seen wins).
    """
    if not directory.is_dir():
        print(f"[warn] Not a directory: {directory}")
        return []

    # Collect all matching files (optionally recursive)
    all_files: list[Path] = []
    if recursive:
        for ext in extensions:
            all_files.extend(directory.rglob(f"*{ext}"))
    else:
        for ext in extensions:
            all_files.extend(directory.glob(f"*{ext}"))

    all_files.sort()

    entries: list[tuple[str, str, Path]] = []
    seen: set[tuple[str, str]] = set()
    skipped = 0

    for file_path in all_files:
        if not file_path.is_file():
            continue

        try:
            uniprot_id, pdb_id = parse_structure_filename(file_path.name)
        except ValueError as e:
            print(f"  [skip] {file_path.name}: {e}")
            skipped += 1
            continue

        # Deduplicate (same protein + same PDB structure = same data)
        key = (uniprot_id, pdb_id)
        if key in seen:
            continue
        seen.add(key)

        entries.append((uniprot_id, pdb_id, file_path))

    if skipped:
        print(f"  Skipped {skipped} file(s) with unparseable names.\n")

    return entries


def extract_unique_uniprot_ids(directory: Path) -> list[str]:
    """
    Scan structure files and return a deduplicated, sorted list of UniProt IDs.

    Args:
        directory: Path to the directory containing structure files.

    Returns:
        Sorted list of unique UniProt IDs.
    """
    entries = scan_structure_files(directory)
    ids = sorted({uid for uid, _, _ in entries})
    return ids


# ---------------------------------------------------------------------------
# Rate limiter
# ---------------------------------------------------------------------------

class RateLimiter:
    """
    Simple rate limiter using time.sleep().

    Usage:
        limiter = RateLimiter(requests_per_second=10)
        for item in items:
            limiter.wait()
            response = requests.get(...)
    """

    def __init__(self, requests_per_second: float = 10.0):
        self.min_interval = 1.0 / requests_per_second
        self._last_call: float = 0.0

    def wait(self) -> None:
        """Block until enough time has passed since the last call."""
        now = time.monotonic()
        elapsed = now - self._last_call
        if elapsed < self.min_interval:
            time.sleep(self.min_interval - elapsed)
        self._last_call = time.monotonic()


# ---------------------------------------------------------------------------
# Progress display
# ---------------------------------------------------------------------------

def print_progress(current: int, total: int, prefix: str = "") -> None:
    """
    Print a simple progress indicator to stderr.

    Output: "  [Structures] 42 / 500 (8.4%)"
    Overwrites the current line for clean terminal output.
    """
    pct = (current / total * 100) if total > 0 else 0
    label = f"  [{prefix}] " if prefix else "  "
    sys.stderr.write(f"\r{label}{current} / {total} ({pct:.1f}%)")
    sys.stderr.flush()
    if current == total:
        sys.stderr.write("\n")
