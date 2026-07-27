import { useState, useEffect, useRef } from 'react';
import { apiClient } from '../../api/client';

interface ESMFoldPredictorProps {
  sequence: string;
  uniprotId: string;
}

interface PredictResult {
  pdb_content: string;
  properties: Record<string, number>;
}

// We need to serve the PDB content via a blob URL for the viewer
// The StructureViewer needs a structureId (backend ID), so for ESMFold
// we render a lightweight inline 3Dmol viewer instead.
function InlinePDBViewer({ pdbContent }: { pdbContent: string }) {
  const containerRef = useRef<HTMLDivElement>(null);

  useEffect(() => {
    if (!containerRef.current || !pdbContent) return;
    const $3Dmol = (window as any).$3Dmol;
    if (!$3Dmol) return;

    containerRef.current.innerHTML = '';
    const viewer = $3Dmol.createViewer(containerRef.current, {
      backgroundColor: 'white',
    });
    viewer.addModel(pdbContent, 'pdb');
    viewer.setStyle({}, { cartoon: { colorscheme: 'spectrum' } });
    viewer.zoomTo();
    viewer.render();

    return () => {
      try { viewer.clear(); } catch {}
    };
  }, [pdbContent]);

  return (
    <div
      ref={containerRef}
      className="w-full border border-gray-300 relative"
      style={{ height: '350px' }}
    />
  );
}

const PROP_LABELS: Record<string, string> = {
  molecular_weight: 'Mol. Weight (Da)',
  isoelectric_point: 'Isoelectric Point (pI)',
  charge_at_ph7: 'Charge at pH 7',
  gravy: 'GRAVY Index',
  instability_index: 'Instability Index',
  aliphatic_index: 'Aliphatic Index',
  aromaticity: 'Aromaticity',
};

export default function ESMFoldPredictor({ sequence, uniprotId }: ESMFoldPredictorProps) {
  const [result, setResult] = useState<PredictResult | null>(null);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [elapsed, setElapsed] = useState(0);
  const timerRef = useRef<ReturnType<typeof setInterval> | null>(null);

  const startTimer = () => {
    setElapsed(0);
    timerRef.current = setInterval(() => setElapsed(e => e + 1), 1000);
  };

  const stopTimer = () => {
    if (timerRef.current) clearInterval(timerRef.current);
  };

  const runPrediction = async () => {
    setLoading(true);
    setError(null);
    setResult(null);
    startTimer();
    try {
      const res = await apiClient.post('/predict/structure', { sequence });
      setResult(res.data);
    } catch (e: any) {
      setError(e?.response?.data?.detail || 'ESMFold prediction failed. The server may be busy — try again shortly.');
    } finally {
      setLoading(false);
      stopTimer();
    }
  };

  const [dmolReady, setDmolReady] = useState(false);

  // 3Dmol loads from CDN asynchronously — poll until it's available
  useEffect(() => {
    if ((window as any).$3Dmol) { setDmolReady(true); return; }
    const interval = setInterval(() => {
      if ((window as any).$3Dmol) {
        setDmolReady(true);
        clearInterval(interval);
      }
    }, 200);
    return () => clearInterval(interval);
  }, []);

  return (
    <div className="flex flex-col gap-4">
      <div className="bg-blue-50 border border-blue-200 p-3 text-xs text-blue-900">
        <strong>ESMFold</strong> predicts a 3D structure from sequence alone using Meta's large language model — no homology templates required. Prediction typically takes 30–90 seconds.
      </div>

      {!result && !loading && (
        <div>
          <p className="text-sm text-gray-600 mb-3">
            Predict the structure of <strong className="font-mono">{uniprotId}</strong> ({sequence.length} AA) using ESMFold.
          </p>
          <button
            onClick={runPrediction}
            className="btn-primary"
          >
            <svg className="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M13 10V3L4 14h7v7l9-11h-7z" />
            </svg>
            Run ESMFold Prediction
          </button>
        </div>
      )}

      {loading && (
        <div className="flex items-center gap-4 bg-blue-50 border border-blue-200 p-4">
          <div className="spinner" />
          <div>
            <p className="text-sm font-bold text-blue-900">Predicting structure...</p>
            <p className="text-xs text-blue-700 mt-0.5">Elapsed: {elapsed}s — ESMFold can take up to 90 seconds</p>
          </div>
        </div>
      )}

      {error && (
        <div className="bg-red-50 border border-red-300 p-3">
          <p className="text-sm font-bold text-red-700 mb-1">Prediction Failed</p>
          <p className="text-xs text-red-600">{error}</p>
          <button onClick={runPrediction} className="btn-secondary mt-3 text-xs">
            Retry
          </button>
        </div>
      )}

      {result && (
        <div className="flex flex-col gap-4">
          <div className="flex items-center justify-between">
            <p className="text-sm font-bold text-green-700 flex items-center gap-2">
              <svg className="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M5 13l4 4L19 7" />
              </svg>
              Prediction complete
            </p>
            <div className="flex gap-2">
              <button
                onClick={() => {
                  const blob = new Blob([result.pdb_content], { type: 'text/plain' });
                  const url = URL.createObjectURL(blob);
                  const a = document.createElement('a');
                  a.href = url; a.download = `${uniprotId}_esmfold.pdb`;
                  a.click(); URL.revokeObjectURL(url);
                }}
                className="btn-secondary text-xs"
              >
                ↓ Download PDB
              </button>
              <button onClick={runPrediction} className="btn-secondary text-xs">
                Re-run
              </button>
            </div>
          </div>

          {dmolReady ? (
            <InlinePDBViewer pdbContent={result.pdb_content} />
          ) : (
            <div className="bg-gray-50 border border-gray-200 p-4 text-center">
              <div className="spinner mx-auto mb-2" />
              <p className="text-xs text-gray-500">Loading 3D viewer...</p>
            </div>
          )}

          {result.properties && Object.keys(result.properties).length > 0 && (
            <div>
              <p className="text-xs font-bold uppercase tracking-widest text-gray-500 mb-2">Computed Properties</p>
              <div className="grid grid-cols-2 gap-x-6 gap-y-2">
                {Object.entries(result.properties)
                  .filter(([k]) => PROP_LABELS[k])
                  .map(([k, v]) => (
                    <div key={k} className="flex justify-between border-b border-gray-100 py-1">
                      <span className="text-xs text-gray-500">{PROP_LABELS[k]}</span>
                      <span className="text-xs font-bold text-gray-800 font-mono">
                        {typeof v === 'number' ? v.toFixed(3) : String(v)}
                      </span>
                    </div>
                  ))}
              </div>
            </div>
          )}
        </div>
      )}
    </div>
  );
}
