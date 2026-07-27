import { useState, useEffect } from 'react';
import { useSearchParams, Link, useNavigate } from 'react-router-dom';
import { ChevronRight, Dna, RotateCcw } from 'lucide-react';
import { useMSASubmit, useMSAStatus, useMSAResult } from '../api/queries/useMSA';
import { InfoTile } from '../components/ui/InfoTile';
import { apiClient } from '../api/client';
import type { ProteinSummary } from '../api/queries/useSearch';
import Legend, { type LegendItem } from '../components/ui/Legend';

const MSA_LEGEND_ITEMS: LegendItem[] = [
  { type: 'term', label: 'MSA', description: 'Multiple Sequence Alignment — aligning 2 or more protein sequences to identify conserved and variable regions across them.' },
  { type: 'symbol', label: '* (asterisk)', description: 'Fully conserved residue — all sequences have the identical amino acid at this position.' },
  { type: 'symbol', label: ': (colon)', description: 'Strongly similar residue — amino acids at this position have similar physicochemical properties.' },
  { type: 'symbol', label: '. (period)', description: 'Weakly similar residue — amino acids share some properties but differ more significantly.' },
  { type: 'symbol', label: '  (blank)', description: 'Not conserved — no meaningful similarity between sequences at this column position.' },
];

// Fetch basic protein info for each ID so we can display names during loading
async function fetchProteinSummaries(ids: number[]): Promise<ProteinSummary[]> {
  if (ids.length === 0) return [];
  const results = await Promise.all(
    ids.map(async (id) => {
      try {
        const res = await apiClient.post(`/search/?skip=0&limit=1`, { q: String(id) });
        return res.data.items?.[0] ?? null;
      } catch {
        return null;
      }
    })
  );
  return results.filter(Boolean) as ProteinSummary[];
}

export default function MSAPage() {
  const [searchParams] = useSearchParams();
  const navigate = useNavigate();

  // Parse the comma-separated IDs from the URL
  const idsParam = searchParams.get('ids') ?? '';
  const proteinIds = idsParam
    .split(',')
    .map((s) => parseInt(s.trim(), 10))
    .filter((n) => !isNaN(n));

  const [proteins, setProteins] = useState<ProteinSummary[]>([]);
  const [jobId, setJobId] = useState<string | null>(null);
  const [submitError, setSubmitError] = useState<string | null>(null);
  const [submitted, setSubmitted] = useState(false);

  const submitMutation = useMSASubmit();
  const { data: statusData } = useMSAStatus(jobId);
  const status = statusData?.status ?? '';
  const isTerminal = ['FINISHED', 'ERROR', 'FAILURE', 'NOT_FOUND'].includes(status);
  const { data: resultData } = useMSAResult(jobId, status === 'FINISHED');

  // Load protein display info from IDs
  useEffect(() => {
    if (proteinIds.length === 0) return;
    fetchProteinSummaries(proteinIds).then(setProteins);
  }, [idsParam]);

  // Auto-submit as soon as we have valid IDs
  useEffect(() => {
    if (proteinIds.length < 2 || submitted) return;
    setSubmitted(true);
    submitMutation.mutate(proteinIds, {
      onSuccess: (data) => setJobId(data.job_id),
      onError: (err) => setSubmitError(err.message),
    });
  }, [idsParam]);

  // ── No valid IDs ─────────────────────────────────────────────────────────────
  if (proteinIds.length < 2) {
    return (
      <div className="p-8 max-w-xl mx-auto text-center flex flex-col gap-4">
        <div className="bg-white border border-gray-200 p-8">
          <Dna className="w-10 h-10 text-[var(--color-primary)] mx-auto mb-4" />
          <h1 className="text-xl font-bold text-gray-900 mb-2">Multiple Sequence Alignment</h1>
          <p className="text-gray-600 text-sm mb-6">
            Select <strong>2 or more proteins</strong> from the Search page using the checkboxes,
            then click <strong>Align Selected</strong>.
          </p>
          <Link
            to="/search"
            className="inline-block bg-[var(--color-primary)] text-white px-6 py-2 font-bold text-sm hover:bg-blue-900 transition-colors"
          >
            Go to Search
          </Link>
        </div>
      </div>
    );
  }

  // ── Submission error ──────────────────────────────────────────────────────────
  if (submitError) {
    return (
      <div className="p-6 max-w-2xl mx-auto flex flex-col gap-4">
        <div className="p-4 bg-red-50 border border-red-300 text-red-700 text-sm font-medium">
          <strong>Failed to submit alignment:</strong> {submitError}
        </div>
        <button
          onClick={() => navigate('/search')}
          className="self-start flex items-center gap-2 border border-gray-300 bg-white text-gray-700 px-4 py-2 text-sm font-bold hover:bg-gray-50"
        >
          <RotateCcw className="w-4 h-4" /> Back to Search
        </button>
      </div>
    );
  }

  return (
    <div className="flex flex-col gap-4 max-w-4xl mx-auto">

      {/* Breadcrumb */}
      <div className="flex items-center gap-2 text-sm text-gray-600 font-medium">
        <Link to="/search" className="hover:text-[var(--color-primary)] hover:underline">Search</Link>
        <ChevronRight className="w-4 h-4" />
        <span className="text-gray-900 font-bold flex items-center gap-1">
          <Dna className="w-4 h-4 text-[var(--color-primary)]" /> Multiple Sequence Alignment
        </span>
      </div>

      {/* Protein chips */}
      <div className="bg-white border border-gray-200 px-4 py-3 flex flex-wrap gap-2 items-center">
        <span className="text-xs font-bold text-gray-500 uppercase tracking-wider mr-1">
          Aligning:
        </span>
        {proteins.length > 0
          ? proteins.map((p) => (
              <Link
                key={p.id}
                to={`/proteins/${p.uniprot_id}`}
                className="flex flex-col border border-gray-200 px-3 py-1 hover:border-blue-400 transition-colors group"
              >
                <span className="font-mono text-xs text-blue-600 font-bold group-hover:underline">
                  {p.uniprot_id}
                </span>
                <span className="text-xs text-gray-500 truncate max-w-[140px]">{p.name}</span>
              </Link>
            ))
          : proteinIds.map((id) => (
              <span key={id} className="font-mono text-xs bg-gray-100 border border-gray-200 px-2 py-1 text-gray-600">
                ID: {id}
              </span>
            ))}
      </div>

      {/* Disclaimer */}
      <p className="text-xs text-gray-500 italic border-l-2 border-gray-300 pl-3">
        <strong>Note:</strong> Sequences from different protein families may show minimal alignment
        quality — this is expected. Conservation markers (<code>*</code> identical,{' '}
        <code>:</code> strongly similar, <code>.</code> weakly similar) will be sparse when
        sequences are unrelated.
      </p>

      {/* Submitting / waiting for job_id */}
      {!jobId && !submitError && (
        <InfoTile title="Submitting Job">
          <div className="flex items-center gap-3 py-2">
            <div className="spinner" style={{ width: 20, height: 20, borderWidth: 2 }} />
            <span className="text-sm text-gray-600 font-medium">
              Submitting {proteinIds.length} sequences to EBI Clustal Omega…
            </span>
          </div>
        </InfoTile>
      )}

      {/* Polling status */}
      {jobId && !isTerminal && (
        <InfoTile title="Alignment In Progress">
          <div className="flex flex-col gap-3">
            <div className="flex items-center gap-3">
              <div className="spinner" style={{ width: 20, height: 20, borderWidth: 2 }} />
              <div>
                <div className="font-bold text-sm text-gray-800">
                  Status:{' '}
                  <span className="text-[var(--color-primary)]">{status || 'RUNNING'}</span>
                </div>
                <div className="text-xs text-gray-500 mt-0.5 font-mono">{jobId}</div>
              </div>
            </div>
            <p className="text-xs text-gray-500 italic">
              EBI Clustal Omega typically finishes in 10–60 seconds. This page polls automatically.
            </p>
          </div>
        </InfoTile>
      )}

      {/* EBI error */}
      {isTerminal && status !== 'FINISHED' && (
        <div className="p-4 bg-red-50 border border-red-300 text-red-700 text-sm font-medium">
          <strong>Alignment failed.</strong> EBI returned status:{' '}
          <code className="font-mono">{status}</code>. This may be a temporary issue — please go
          back and try again.
        </div>
      )}

      {/* Fetching result */}
      {status === 'FINISHED' && !resultData && (
        <InfoTile title="Fetching Result">
          <div className="flex items-center gap-3 py-2">
            <div className="spinner" style={{ width: 20, height: 20, borderWidth: 2 }} />
            <span className="text-sm text-gray-600">Downloading alignment from EBI…</span>
          </div>
        </InfoTile>
      )}

      {/* Alignment result */}
      {resultData?.alignment && (
        <InfoTile title={`Clustal Omega Alignment — ${proteinIds.length} Sequences`}>
          <pre className="font-mono text-xs leading-5 overflow-x-auto bg-gray-50 border border-gray-200 p-4 whitespace-pre text-gray-800">
            {resultData.alignment}
          </pre>
        </InfoTile>
      )}

      {/* Back / new alignment */}
      {isTerminal && (
        <div className="flex gap-3">
          <button
            onClick={() => navigate(-1)}
            className="flex items-center gap-2 border border-gray-300 bg-white text-gray-700 px-4 py-2 text-sm font-bold hover:bg-gray-50 transition-colors"
          >
            <RotateCcw className="w-4 h-4" /> Back to Search
          </button>
        </div>
      )}
      <Legend items={MSA_LEGEND_ITEMS} />
    </div>
  );
}
