import io
import csv
from sqlalchemy.orm import Session
from fastapi.responses import StreamingResponse
from app.schemas.search import SearchFilters
from app.services.search_service import search_proteins

def generate_fasta_export(db: Session, filters: SearchFilters) -> StreamingResponse:
    _, _, proteins = search_proteins(db, filters=filters, skip=0, limit=10000)
    if filters.uniprot_ids:
        uid_set = {uid.strip().upper() for uid in filters.uniprot_ids}
        proteins = [p for p in proteins if p.uniprot_id.upper() in uid_set]
    
    output = io.StringIO()
    for p in proteins:
        output.write(f">{p.uniprot_id}|{p.name}|{p.species.scientific_name}\n")
        
        # Format sequence into 80-char lines
        seq = p.sequence
        for i in range(0, len(seq), 80):
            output.write(f"{seq[i:i+80]}\n")
            
    output.seek(0)
    return StreamingResponse(
        iter([output.getvalue()]),
        media_type="text/plain",
        headers={"Content-Disposition": "attachment; filename=venomscope_export.fasta"}
    )

def generate_csv_export(db: Session, filters: SearchFilters) -> StreamingResponse:
    _, _, proteins = search_proteins(db, filters=filters, skip=0, limit=10000)
    if filters.uniprot_ids:
        uid_set = {uid.strip().upper() for uid in filters.uniprot_ids}
        proteins = [p for p in proteins if p.uniprot_id.upper() in uid_set]
    
    output = io.StringIO()
    writer = csv.writer(output)
    
    headers = [
        "UniProt ID", "Name", "Length", "Sequence", "Reviewed", "Subfamily", 
        "Signal Peptide", "Domains", "Function", "Mechanism", "Target", 
        "Disease Association", "Keywords", 
        "Species Scientific Name", "Species Common Name", "Taxonomy ID", 
        "Family Name", 
        "Molecular Weight", "Isoelectric Point", "Charge", "GRAVY", 
        "Instability Index", "Aliphatic Index", "Aromaticity", "Extinction Coefficient",
        "Experimental Structures (PDB IDs)", "AlphaFold Structure (Available)"
    ]
    writer.writerow(headers)
    
    for p in proteins:
        props = p.properties
        exp_structs = [s.pdb_id for s in p.structures if s.source.value == "experimental" and s.pdb_id]
        af_structs = [s for s in p.structures if s.source.value == "alphafold"]
        
        writer.writerow([
            p.uniprot_id,
            p.name,
            p.length,
            p.sequence,
            p.reviewed,
            p.subfamily,
            p.signal_peptide,
            p.domains,
            p.function,
            p.mechanism,
            p.target,
            p.disease_association,
            p.keywords,
            p.species.scientific_name if p.species else None,
            p.species.common_name if p.species else None,
            p.species.taxonomy_id if p.species else None,
            p.family.name if p.family else None,
            props.molecular_weight if props else None,
            props.isoelectric_point if props else None,
            props.charge if props else None,
            props.gravy if props else None,
            props.instability_index if props else None,
            props.aliphatic_index if props else None,
            props.aromaticity if props else None,
            props.extinction_coefficient if props else None,
            ", ".join(exp_structs),
            "Yes" if af_structs else "No"
        ])
        
    output.seek(0)
    return StreamingResponse(
        iter([output.getvalue()]),
        media_type="text/csv",
        headers={"Content-Disposition": "attachment; filename=venomscope_export.csv"}
    )
