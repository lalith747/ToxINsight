"""
EBI Clustal Omega REST API service.
Docs: https://www.ebi.ac.uk/Tools/services/rest/clustalo

EBI Clustal Omega limits:
- Up to 2000 sequences per submission
- Individual sequence length up to ~10,000 AA
- Neither limit is practically relevant for VenomScope (venom proteins are typically 50-200 AA)

This service is stateless: submit, check_status, and get_result are pure functions
that only talk to EBI's REST API. State (job_id, status, cached result) lives in the DB
and is managed by the route layer.
"""
import requests
import logging

logger = logging.getLogger(__name__)

EBI_BASE_URL = "https://www.ebi.ac.uk/Tools/services/rest/clustalo"
# EBI requires a contact email for job submissions. They validate that the domain exists.
CONTACT_EMAIL = "venomscope@gmail.com"


def submit_alignment(sequences: list[tuple[str, str]]) -> str:
    """
    Submit a multiple sequence alignment job to EBI Clustal Omega.

    Args:
        sequences: List of (uniprot_id, sequence) pairs.

    Returns:
        The EBI job ID string (e.g. "clustalo-R20240101-123456-0001-12345678-p1m")

    Raises:
        Exception: If EBI returns a non-200 response, with the full response body included.
    """
    # Build FASTA string: >uniprot_id\nSEQUENCE\n per entry
    fasta_text = ""
    for uniprot_id, sequence in sequences:
        fasta_text += f">{uniprot_id}\n{sequence}\n"

    payload = {
        "email": CONTACT_EMAIL,
        "sequence": fasta_text,
        "stype": "protein",
    }

    resp = requests.post(
        f"{EBI_BASE_URL}/run",
        data=payload,
        timeout=30,
    )

    if not resp.ok:
        raise Exception(
            f"EBI Clustal Omega submission failed (HTTP {resp.status_code}): {resp.text}"
        )

    job_id = resp.text.strip()
    if not job_id:
        raise Exception("EBI Clustal Omega returned an empty job ID.")

    logger.info(f"Submitted MSA job to EBI: {job_id}")
    return job_id


def check_status(job_id: str) -> str:
    """
    Check the status of a Clustal Omega job.

    Returns:
        Raw status string from EBI: one of RUNNING, FINISHED, ERROR, NOT_FOUND, FAILURE, QUEUED

    Raises:
        Exception: If EBI returns a non-200 response.
    """
    resp = requests.get(
        f"{EBI_BASE_URL}/status/{job_id}",
        timeout=15,
    )

    if not resp.ok:
        raise Exception(
            f"EBI Clustal Omega status check failed (HTTP {resp.status_code}): {resp.text}"
        )

    return resp.text.strip()


def get_result(job_id: str) -> str:
    """
    Fetch the alignment result for a finished Clustal Omega job.
    Uses the 'aln-clustal_num' result type which returns the classic Clustal format
    with numbered positions and conservation markers (*, :, .) under each column.

    Returns:
        Raw Clustal-format alignment text string.

    Raises:
        Exception: If EBI returns a non-200 response.
    """
    resp = requests.get(
        f"{EBI_BASE_URL}/result/{job_id}/aln-clustal_num",
        timeout=30,
    )

    if not resp.ok:
        raise Exception(
            f"EBI Clustal Omega result fetch failed (HTTP {resp.status_code}): {resp.text}"
        )

    return resp.text
