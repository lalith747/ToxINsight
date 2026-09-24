import os
import subprocess
import tempfile
import re
import numpy as np
from Bio.PDB import PDBParser, MMCIFParser, PDBIO, Structure, Model, Chain
import io

USALIGN_BIN = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', 'bin', 'USalign'))

def run_usalign(pdb1_path: str, pdb2_path: str):
    """
    Run US-align on two PDB/CIF files.
    Returns parsed alignment scores and the transformation matrix.
    """
    if not os.path.exists(pdb1_path):
        raise FileNotFoundError(f"Structure 1 not found: {pdb1_path}")
    if not os.path.exists(pdb2_path):
        raise FileNotFoundError(f"Structure 2 not found: {pdb2_path}")

    with tempfile.NamedTemporaryFile(suffix='.txt', delete=False) as mat_file:
        mat_path = mat_file.name

    try:
        cmd = [USALIGN_BIN, pdb1_path, pdb2_path, '-m', mat_path]
        result = subprocess.run(cmd, capture_output=True, text=True)
        
        if result.returncode != 0:
            raise Exception(f"US-align failed: {result.stderr or result.stdout}")

        stdout = result.stdout
        
        # Parse stdout
        rmsd = None
        rmsd_match = re.search(r'RMSD=\s*([0-9.]+)', stdout)
        if rmsd_match:
            rmsd = float(rmsd_match.group(1))

        tm_scores = re.findall(r'TM-score=\s*([0-9.]+)', stdout)
        tm1 = float(tm_scores[0]) if len(tm_scores) > 0 else None
        tm2 = float(tm_scores[1]) if len(tm_scores) > 1 else None

        # Parse alignment
        lines = stdout.split('\n')
        seq1_aligned = ""
        match_string = ""
        seq2_aligned = ""
        for i, line in enumerate(lines):
            if '(":" denotes residue pairs of' in line:
                if i + 3 < len(lines):
                    seq1_aligned = lines[i+1].strip()
                    match_string = lines[i+2].rstrip('\n')
                    seq2_aligned = lines[i+3].strip()
                break
                
        # Parse matrix
        matrix = []
        if os.path.exists(mat_path):
            with open(mat_path, 'r') as f:
                mat_lines = f.readlines()
            
            # 0      -5.5668743120  -0.4924165019   0.6608238757   0.5664254531
            for line in mat_lines[2:5]:
                parts = line.split()
                if len(parts) >= 5:
                    row = [float(parts[1]), float(parts[2]), float(parts[3]), float(parts[4])]
                    matrix.append(row)
        
        return {
            "rmsd": rmsd,
            "tm_score_1": tm1,
            "tm_score_2": tm2,
            "seq1_aligned": seq1_aligned,
            "match_string": match_string,
            "seq2_aligned": seq2_aligned,
            "matrix": matrix
        }
    finally:
        if os.path.exists(mat_path):
            os.remove(mat_path)

def generate_superposed_pdb(pdb1_path: str, pdb2_path: str, matrix_data: list) -> str:
    """
    matrix_data: 3x4 list where each row is [translation, rot1, rot2, rot3]
    Applies transformation to Structure 1 and merges it with Structure 2.
    Returns the merged PDB string.
    """
    parser1 = MMCIFParser(QUIET=True) if pdb1_path.endswith('.cif') else PDBParser(QUIET=True)
    s1 = parser1.get_structure('S1', pdb1_path)
    
    parser2 = MMCIFParser(QUIET=True) if pdb2_path.endswith('.cif') else PDBParser(QUIET=True)
    s2 = parser2.get_structure('S2', pdb2_path)
    
    rot = np.array([
        [matrix_data[0][1], matrix_data[0][2], matrix_data[0][3]],
        [matrix_data[1][1], matrix_data[1][2], matrix_data[1][3]],
        [matrix_data[2][1], matrix_data[2][2], matrix_data[2][3]]
    ], dtype=float)
    
    tran = np.array([matrix_data[0][0], matrix_data[1][0], matrix_data[2][0]], dtype=float)
    
    rot_bp = rot.T
    s1.transform(rot_bp, tran)
    
    merged = Structure.Structure("Superposed")
    
    m1 = list(s1.get_models())[0]
    m2 = list(s2.get_models())[0]
    
    merged_model = Model.Model(0)
    
    def copy_chains(source_model):
        for c in source_model.get_chains():
            c_copy = c.copy()
            if merged_model.has_id(c_copy.id):
                for char in "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789":
                    if not merged_model.has_id(char):
                        c_copy.id = char
                        break
            merged_model.add(c_copy)
            
    copy_chains(m1)
    copy_chains(m2)
    
    merged.add(merged_model)
    
    pdb_io = PDBIO()
    pdb_io.set_structure(merged)
    output = io.StringIO()
    pdb_io.save(output)
    return output.getvalue()
