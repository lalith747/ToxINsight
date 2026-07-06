"""
Master pipeline orchestrator for VenomScope data ingestion.

This is the ONE COMMAND you run to populate the entire database from scratch.
It executes all ingestion steps in the correct order:

  Step 1: Scan structure filenames → extract UniProt IDs
  Step 2: Fetch protein metadata from UniProt → populate proteins, species,
          families, GO terms, references
  Step 3: Parse structure files → populate experimental structures
  Step 4: Compute physicochemical properties → populate properties table
  Step 5: Fetch AlphaFold predictions → download predicted structures

Each step is:
  - Idempotent (safe to re-run; skips already-processed records)
  - Individually skippable via flags (--skip-uniprot, --skip-structures, etc.)
  - Timed (reports how long each step took)
  - Summarized (reports counts at the end)

The pipeline is designed for 500+ structure files. It will:
  - Auto-parse UniProt IDs and PDB IDs from filenames (UniProtID_PDBID.cif)
  - Rate-limit all external API calls (UniProt, AlphaFold)
  - Commit in batches, not per-row
  - Handle Ctrl+C gracefully (commits work done so far)

Run from the backend/ directory:
    python -m scripts.pipeline --source-dir /path/to/your/pdb/files
    python -m scripts.pipeline --source-dir data/structures/experimental/ --dry-run
    python -m scripts.pipeline --source-dir data/structures/experimental/ --skip-alphafold
"""

from __future__ import annotations

import argparse
import sys
import time
from pathlib import Path

sys.path.append(str(Path(__file__).resolve().parents[1]))

from scripts.utils import extract_unique_uniprot_ids, scan_structure_files  # noqa: E402

BASE_DIR = Path(__file__).resolve().parents[1]


def _print_banner(step_num: int, title: str, char: str = "═") -> None:
    """Print a formatted step banner."""
    print(f"\n{'╔' + char*58 + '╗'}")
    print(f"{'║'} Step {step_num}: {title:<51}{'║'}")
    print(f"{'╚' + char*58 + '╝'}\n")


def _print_timing(step_name: str, elapsed: float) -> None:
    """Print how long a step took."""
    if elapsed < 60:
        print(f"  ⏱  {step_name} completed in {elapsed:.1f}s")
    else:
        mins = int(elapsed // 60)
        secs = elapsed % 60
        print(f"  ⏱  {step_name} completed in {mins}m {secs:.1f}s")


def run_pipeline(
    source_dir: Path,
    dry_run: bool = False,
    skip_uniprot: bool = False,
    skip_structures: bool = False,
    skip_properties: bool = False,
    skip_alphafold: bool = False,
    batch_size: int = 50,
) -> None:
    """
    Run the full data ingestion pipeline.

    Args:
        source_dir: Directory containing structure files (UniProtID_PDBID.cif).
        dry_run: If True, run all steps without writing to the database.
        skip_uniprot: Skip the UniProt protein ingestion step.
        skip_structures: Skip the experimental structure ingestion step.
        skip_properties: Skip the physicochemical properties computation.
        skip_alphafold: Skip the AlphaFold structure fetching.
        batch_size: Batch commit size for database operations.
    """
    overall_start = time.time()
    all_results: dict[str, dict] = {}

    print("\n" + "█" * 60)
    print("█" + " " * 58 + "█")
    print("█" + "  VenomScope Data Ingestion Pipeline".center(58) + "█")
    print("█" + " " * 58 + "█")
    print("█" * 60)
    print(f"\n  Source directory: {source_dir}")
    print(f"  Mode:            {'DRY RUN' if dry_run else 'LIVE'}")
    skipped_steps = []
    if skip_uniprot:
        skipped_steps.append("UniProt")
    if skip_structures:
        skipped_steps.append("Structures")
    if skip_properties:
        skipped_steps.append("Properties")
    if skip_alphafold:
        skipped_steps.append("AlphaFold")
    if skipped_steps:
        print(f"  Skipping:        {', '.join(skipped_steps)}")
    print()

    # ────────────────────────────────────────────────────────────────────
    # Step 1: Scan filenames
    # ────────────────────────────────────────────────────────────────────
    _print_banner(1, "Scan Structure Filenames")
    t0 = time.time()

    entries = scan_structure_files(source_dir)
    uniprot_ids = extract_unique_uniprot_ids(source_dir)

    print(f"  Found {len(entries)} structure file(s)")
    print(f"  Found {len(uniprot_ids)} unique UniProt ID(s)")

    if not entries:
        print("\n  [error] No structure files found. Check your --source-dir path.")
        print(f"  Expected files like: P0C1Z0_1JD0.cif in {source_dir}")
        return

    _print_timing("Filename scan", time.time() - t0)

    # ────────────────────────────────────────────────────────────────────
    # Step 2: UniProt protein ingestion
    # ────────────────────────────────────────────────────────────────────
    if skip_uniprot:
        print(f"\n  ⏭  Skipping UniProt ingestion (--skip-uniprot)")
    else:
        _print_banner(2, "Fetch Protein Metadata from UniProt")
        t0 = time.time()

        from scripts.ingest_proteins_from_uniprot import ingest_proteins  # noqa: E402

        results = ingest_proteins(
            uniprot_ids=uniprot_ids,
            dry_run=dry_run,
            batch_size=batch_size,
        )
        all_results["UniProt Ingestion"] = results
        _print_timing("UniProt ingestion", time.time() - t0)

    # ────────────────────────────────────────────────────────────────────
    # Step 3: Structure file ingestion
    # ────────────────────────────────────────────────────────────────────
    if skip_structures:
        print(f"\n  ⏭  Skipping structure ingestion (--skip-structures)")
    else:
        _print_banner(3, "Ingest Experimental Structures")
        t0 = time.time()

        from scripts.ingest_structures import ingest  # noqa: E402

        results = ingest(
            source_dir=source_dir,
            dry_run=dry_run,
            batch_size=batch_size,
        )
        all_results["Structure Ingestion"] = results
        _print_timing("Structure ingestion", time.time() - t0)

    # ────────────────────────────────────────────────────────────────────
    # Step 4: Physicochemical properties
    # ────────────────────────────────────────────────────────────────────
    if skip_properties:
        print(f"\n  ⏭  Skipping properties computation (--skip-properties)")
    else:
        _print_banner(4, "Compute Physicochemical Properties")
        t0 = time.time()

        from scripts.compute_properties import compute_all_properties  # noqa: E402

        results = compute_all_properties(
            dry_run=dry_run,
            batch_size=batch_size,
        )
        all_results["Properties"] = results
        _print_timing("Properties computation", time.time() - t0)

    # ────────────────────────────────────────────────────────────────────
    # Step 5: AlphaFold predictions
    # ────────────────────────────────────────────────────────────────────
    if skip_alphafold:
        print(f"\n  ⏭  Skipping AlphaFold fetching (--skip-alphafold)")
    else:
        _print_banner(5, "Fetch AlphaFold Predicted Structures")
        t0 = time.time()

        from scripts.fetch_alphafold import fetch_all_alphafold  # noqa: E402

        results = fetch_all_alphafold(
            dry_run=dry_run,
            batch_size=batch_size,
        )
        all_results["AlphaFold"] = results
        _print_timing("AlphaFold fetching", time.time() - t0)

    # ────────────────────────────────────────────────────────────────────
    # Final Summary
    # ────────────────────────────────────────────────────────────────────
    total_elapsed = time.time() - overall_start

    print("\n" + "█" * 60)
    print("█" + " " * 58 + "█")
    print("█" + "  Pipeline Complete — Summary".center(58) + "█")
    print("█" + " " * 58 + "█")
    print("█" * 60)

    for step_name, results in all_results.items():
        print(f"\n  {step_name}:")
        for key, value in results.items():
            print(f"    {key}: {value}")

    print()
    _print_timing("Total pipeline", total_elapsed)
    print()


def main() -> None:
    parser = argparse.ArgumentParser(
        description="Run the full VenomScope data ingestion pipeline.",
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog="""
Examples:
  # Run full pipeline on your structure files:
  python -m scripts.pipeline --source-dir /path/to/your/pdb/files

  # Run with dry-run (no DB writes, no downloads):
  python -m scripts.pipeline --source-dir data/structures/experimental/ --dry-run

  # Skip specific steps:
  python -m scripts.pipeline --source-dir data/structures/experimental/ --skip-alphafold

  # Re-run only properties (skip everything else):
  python -m scripts.pipeline --source-dir data/structures/experimental/ \\
      --skip-uniprot --skip-structures --skip-alphafold
        """,
    )
    parser.add_argument(
        "--source-dir",
        type=Path,
        default=BASE_DIR / "data" / "structures" / "experimental",
        help="Directory containing structure files (default: data/structures/experimental/)",
    )
    parser.add_argument(
        "--dry-run",
        action="store_true",
        help="Run all steps without writing to the database or downloading files.",
    )
    parser.add_argument(
        "--skip-uniprot",
        action="store_true",
        help="Skip the UniProt protein metadata ingestion step.",
    )
    parser.add_argument(
        "--skip-structures",
        action="store_true",
        help="Skip the experimental structure file ingestion step.",
    )
    parser.add_argument(
        "--skip-properties",
        action="store_true",
        help="Skip the physicochemical properties computation step.",
    )
    parser.add_argument(
        "--skip-alphafold",
        action="store_true",
        help="Skip the AlphaFold predicted structure fetching step.",
    )
    parser.add_argument(
        "--batch-size",
        type=int,
        default=50,
        help="Batch commit size for database operations (default: 50).",
    )
    args = parser.parse_args()

    if not args.source_dir.is_dir():
        print(f"[error] Source directory does not exist: {args.source_dir}")
        print(f"  Create it and add your structure files, or use --source-dir")
        sys.exit(1)

    try:
        run_pipeline(
            source_dir=args.source_dir,
            dry_run=args.dry_run,
            skip_uniprot=args.skip_uniprot,
            skip_structures=args.skip_structures,
            skip_properties=args.skip_properties,
            skip_alphafold=args.skip_alphafold,
            batch_size=args.batch_size,
        )
    except KeyboardInterrupt:
        print("\n\n[interrupted] Pipeline stopped. Work committed up to last batch.")
        sys.exit(1)


if __name__ == "__main__":
    main()
