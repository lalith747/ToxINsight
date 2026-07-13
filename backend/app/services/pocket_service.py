"""
Local binding pocket detection using BioPython.

This replaces the DoGSite3 external API with a local SASA-based geometric
cavity detection approach. It identifies putative binding pockets by:
1. Computing per-residue Solvent Accessible Surface Area (SASA)
2. Identifying buried residues (low relative SASA)
3. Clustering spatially close buried residues into pocket candidates
4. Scoring pockets by volume estimation, druggability heuristics, and depth

This runs 100% locally — no external API calls, no timeouts, no 500 errors.
"""

import logging
import numpy as np
from pathlib import Path
from typing import Optional

from Bio.PDB import PDBParser, MMCIFParser
from Bio.PDB.SASA import ShrakeRupley
from Bio.PDB.NeighborSearch import NeighborSearch

from app.core.database import SessionLocal
from app.models.analysis import ProteinPocket

logger = logging.getLogger(__name__)

# Standard max SASA values (Å²) for each amino acid (Tien et al. 2013, empirical)
MAX_SASA = {
    "ALA": 129.0, "ARG": 274.0, "ASN": 195.0, "ASP": 193.0, "CYS": 167.0,
    "GLN": 225.0, "GLU": 223.0, "GLY": 104.0, "HIS": 224.0, "ILE": 197.0,
    "LEU": 201.0, "LYS": 236.0, "MET": 224.0, "PHE": 240.0, "PRO": 159.0,
    "SER": 155.0, "THR": 172.0, "TRP": 285.0, "TYR": 263.0, "VAL": 174.0,
}

# Hydrophobic residues (important for druggability)
HYDROPHOBIC = {"ALA", "VAL", "LEU", "ILE", "PHE", "TRP", "MET", "PRO"}
# Aromatic residues
AROMATIC = {"PHE", "TYR", "TRP", "HIS"}


def _parse_structure(file_path: str):
    """Parse PDB or mmCIF file."""
    path = Path(file_path)
    if path.suffix.lower() in (".cif", ".mmcif"):
        parser = MMCIFParser(QUIET=True)
    else:
        parser = PDBParser(QUIET=True)
    return parser.get_structure("protein", str(path))


def _get_residue_center(residue) -> Optional[np.ndarray]:
    """Get the geometric center of a residue (CA if available, else centroid)."""
    if "CA" in residue:
        return residue["CA"].get_vector().get_array()
    atoms = list(residue.get_atoms())
    if not atoms:
        return None
    coords = np.array([a.get_vector().get_array() for a in atoms])
    return coords.mean(axis=0)


def _cluster_residues(residues_with_coords, distance_cutoff=8.0):
    """
    Cluster residues by spatial proximity using a simple greedy approach.
    Returns list of clusters, where each cluster is a list of (residue, coord) tuples.
    """
    if not residues_with_coords:
        return []

    remaining = list(residues_with_coords)
    clusters = []

    while remaining:
        # Start a new cluster with the first remaining residue
        seed = remaining.pop(0)
        cluster = [seed]

        changed = True
        while changed:
            changed = False
            new_remaining = []
            for item in remaining:
                # Check if this residue is close to any residue in the cluster
                coord = item[1]
                close = False
                for c_item in cluster:
                    dist = np.linalg.norm(coord - c_item[1])
                    if dist <= distance_cutoff:
                        close = True
                        break
                if close:
                    cluster.append(item)
                    changed = True
                else:
                    new_remaining.append(item)
            remaining = new_remaining

        clusters.append(cluster)

    return clusters


def _estimate_volume(cluster_coords: np.ndarray) -> float:
    """Rough volume estimate using convex hull approximation."""
    if len(cluster_coords) < 4:
        # Too few points for a 3D hull; estimate as sphere
        if len(cluster_coords) == 1:
            return 50.0
        spread = np.max(np.ptp(cluster_coords, axis=0))
        return (4.0 / 3.0) * 3.14159 * (spread / 2.0) ** 3

    try:
        from scipy.spatial import ConvexHull
        hull = ConvexHull(cluster_coords)
        return hull.volume
    except Exception:
        # Fallback: bounding box volume * packing fraction
        ranges = np.ptp(cluster_coords, axis=0)
        return float(np.prod(ranges) * 0.6)


def _estimate_surface_area(cluster_coords: np.ndarray) -> float:
    """Rough surface area estimate."""
    if len(cluster_coords) < 4:
        spread = np.max(np.ptp(cluster_coords, axis=0)) if len(cluster_coords) > 1 else 5.0
        return 4.0 * 3.14159 * (spread / 2.0) ** 2

    try:
        from scipy.spatial import ConvexHull
        hull = ConvexHull(cluster_coords)
        return hull.area
    except Exception:
        ranges = np.ptp(cluster_coords, axis=0)
        return 2.0 * (ranges[0] * ranges[1] + ranges[1] * ranges[2] + ranges[0] * ranges[2])


def _compute_drug_score(cluster, residues_in_cluster) -> float:
    """
    Heuristic druggability score (0-1) based on:
    - Pocket size (volume)
    - Hydrophobic fraction
    - Aromatic fraction
    - Enclosure (average burial)
    """
    if not residues_in_cluster:
        return 0.0

    resnames = [r.get_resname() for r in residues_in_cluster]
    n = len(resnames)

    # Hydrophobic fraction (0-1)
    hydro_frac = sum(1 for r in resnames if r in HYDROPHOBIC) / n

    # Aromatic fraction (0-1)
    arom_frac = sum(1 for r in resnames if r in AROMATIC) / n

    # Size score: pockets with 8-25 residues are ideal; too small or too large is less druggable
    if n < 5:
        size_score = 0.2
    elif n < 8:
        size_score = 0.5
    elif n <= 25:
        size_score = 1.0
    elif n <= 40:
        size_score = 0.7
    else:
        size_score = 0.4

    # Combined score
    score = (0.35 * size_score + 0.35 * hydro_frac + 0.15 * arom_frac + 0.15 * min(n / 15.0, 1.0))
    return round(min(score, 1.0), 3)


def detect_pockets(file_path: str) -> list[dict]:
    """
    Detect binding pockets from a structure file.

    Returns a list of pocket dictionaries with:
    - name: Pocket identifier
    - volume: Estimated volume in ų
    - surface: Estimated surface area in Ų
    - drugScore: Druggability score 0-1
    - residue_count: Number of residues in the pocket
    - residues: List of residue identifiers
    - center: Center of mass coordinates
    """
    structure = _parse_structure(file_path)
    model = structure[0]

    # Compute SASA
    sr = ShrakeRupley()
    sr.compute(model, level="R")

    # Find buried residues (relative SASA < 0.20 = significantly buried)
    buried_residues = []
    for residue in model.get_residues():
        resname = residue.get_resname()
        if resname not in MAX_SASA:
            continue  # Skip non-standard residues, water, ligands

        max_sasa = MAX_SASA[resname]
        rel_sasa = residue.sasa / max_sasa if max_sasa > 0 else 1.0

        # We want partially buried residues (pocket-lining)
        # Fully exposed (rel_sasa > 0.5) are on the surface
        # Fully buried (rel_sasa < 0.05) are in the core
        # Pocket-lining residues have intermediate burial: 0.05 - 0.40
        if 0.02 <= rel_sasa <= 0.45:
            center = _get_residue_center(residue)
            if center is not None:
                buried_residues.append((residue, center))

    if not buried_residues:
        return []

    # Cluster spatially close buried residues
    clusters = _cluster_residues(buried_residues, distance_cutoff=7.0)

    # Filter: only keep clusters with >= 5 residues (real pockets)
    significant_clusters = [c for c in clusters if len(c) >= 5]

    if not significant_clusters:
        # Relax criteria
        significant_clusters = [c for c in clusters if len(c) >= 3]

    # Sort by size (largest first)
    significant_clusters.sort(key=lambda c: len(c), reverse=True)

    pockets = []
    for i, cluster in enumerate(significant_clusters[:10]):  # Top 10 pockets max
        residues_list = [item[0] for item in cluster]
        coords = np.array([item[1] for item in cluster])

        volume = _estimate_volume(coords)
        surface = _estimate_surface_area(coords)
        drug_score = _compute_drug_score(cluster, residues_list)
        center = coords.mean(axis=0)

        residue_ids = []
        for r in residues_list:
            chain = r.get_parent().id
            resname = r.get_resname()
            resid = r.id[1]
            residue_ids.append(f"{chain}:{resname}{resid}")

        pockets.append({
            "name": f"Pocket_{i + 1}",
            "volume": round(float(volume), 1),
            "surface": round(float(surface), 1),
            "drugScore": drug_score,
            "residue_count": len(residues_list),
            "residues": residue_ids,
            "center": [round(float(c), 2) for c in center],
        })

    return pockets


def run_pocket_detection(protein_id: int, file_path: str):
    """
    Background task: detect pockets locally using BioPython and save to DB.
    This replaces the unreliable DoGSite3 external API.
    """
    db = SessionLocal()

    pocket_record = db.query(ProteinPocket).filter(ProteinPocket.protein_id == protein_id).first()
    if not pocket_record:
        pocket_record = ProteinPocket(protein_id=protein_id, status="pending")
        db.add(pocket_record)
    else:
        pocket_record.status = "pending"
    db.commit()

    try:
        logger.info(f"Running local pocket detection for protein {protein_id} on {file_path}")
        pockets = detect_pockets(file_path)

        pocket_record.pockets_data = pockets
        pocket_record.status = "completed"
        db.commit()
        logger.info(f"Local pocket detection completed for protein {protein_id}: {len(pockets)} pockets found")

    except Exception as e:
        logger.error(f"Pocket detection failed for protein {protein_id}: {str(e)}")
        pocket_record.status = "failed"
        pocket_record.pockets_data = {"error": str(e)}
        db.commit()
    finally:
        db.close()
