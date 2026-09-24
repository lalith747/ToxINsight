import { useEffect, useRef, useState } from 'react';
import { Layers, SplitSquareHorizontal } from 'lucide-react';
import 'pdbe-molstar/build/pdbe-molstar-plugin';
import 'pdbe-molstar/build/pdbe-molstar-light.css';
import { type SuperimposeResponse } from '../../api/queries/useCompare';

interface SideBySideMolstarProps {
  id1: number;
  id2: number;
  structureId1: number | null;
  structureId2: number | null;
  format1: string;
  format2: string;
  name1: string;
  name2: string;
  uniprotId1: string;
  uniprotId2: string;
  superimposeData?: SuperimposeResponse;
  superimposePending?: boolean;
}

function SingleViewer({ structureId, format, label, uniprotId, color, customUrl }: {
  structureId: number | null;
  format: string;
  label: string;
  uniprotId: string;
  color: string;
  customUrl?: string;
}) {
  const viewerRef = useRef<HTMLDivElement>(null);
  const pluginRef = useRef<any>(null);
  const isInitialized = useRef(false);

    useEffect(() => {
    if (!viewerRef.current || isInitialized.current || (!structureId && !customUrl)) return;
    isInitialized.current = true;

    const PDBeMolstarPlugin = (window as any).PDBeMolstarPlugin;
    if (!PDBeMolstarPlugin) {
      console.error('PDBeMolstarPlugin not found');
      return;
    }

    const baseUrl = import.meta.env.VITE_API_URL || 'http://localhost:8000/api/v1';
    const plugin = new PDBeMolstarPlugin();
    pluginRef.current = plugin;

    const url = customUrl || `${baseUrl}/structures/${structureId}/download`;

    plugin.render(viewerRef.current, {
      customData: {
        url: url,
        format: format,
      },
      hideControls: true,
      hideCanvasControls: ['expand', 'selection', 'animation', 'controlToggle', 'controlInfo'],
      bgColor: { r: 248, g: 250, b: 252 },
      landscape: false,
      selectInteraction: false,
    });

    return () => {
      try {
        if (pluginRef.current?.plugin) {
          pluginRef.current.plugin.clear();
          pluginRef.current.plugin.dispose();
        }
      } catch (_) { /* ignore */ }
      if (viewerRef.current) viewerRef.current.innerHTML = '';
      isInitialized.current = false;
    };
  }, [structureId]);

  return (
    <div className="flex-1 flex flex-col min-w-0">
      <div
        className="text-sm font-bold text-center py-2 px-3 text-white tracking-wide"
        style={{ background: color }}
      >
        {label} · <span className="font-mono font-normal opacity-90">{uniprotId}</span>
      </div>
      {(structureId || customUrl) ? (
        <div className="relative border border-gray-200 bg-gray-50" style={{ height: 380 }}>
          <div ref={viewerRef} className="absolute inset-0" />
        </div>
      ) : (
        <div className="flex items-center justify-center border border-gray-200 bg-gray-50 text-gray-400 text-sm font-semibold" style={{ height: 380 }}>
          No 3D structure available
        </div>
      )}
    </div>
  );
}

export default function SideBySideMolstar({
  id1, id2,
  structureId1, structureId2,
  format1, format2,
  name1, name2,
  uniprotId1, uniprotId2,
  superimposeData,
  superimposePending
}: SideBySideMolstarProps) {
  const [viewMode, setViewMode] = useState<'split' | 'overlay'>('overlay');
  
  const canSuperimpose = structureId1 && structureId2 && (superimposeData || superimposePending);

  return (
    <div className="w-full flex flex-col gap-3">
      {canSuperimpose && (
        <div className="flex items-center justify-between bg-gray-50 border border-gray-200 p-2">
          <div className="flex gap-2">
            <button
              onClick={() => setViewMode('overlay')}
              className={`flex items-center gap-1.5 px-3 py-1.5 text-sm font-bold transition-colors ${viewMode === 'overlay' ? 'bg-[var(--color-primary)] text-white' : 'bg-white border border-gray-300 text-gray-600 hover:bg-gray-100'}`}
            >
              <Layers className="w-4 h-4" /> Superimposed Overlay
            </button>
            <button
              onClick={() => setViewMode('split')}
              className={`flex items-center gap-1.5 px-3 py-1.5 text-sm font-bold transition-colors ${viewMode === 'split' ? 'bg-[var(--color-primary)] text-white' : 'bg-white border border-gray-300 text-gray-600 hover:bg-gray-100'}`}
            >
              <SplitSquareHorizontal className="w-4 h-4" /> Side-by-Side
            </button>
          </div>
          
          {viewMode === 'overlay' && superimposePending && (
            <div className="text-sm font-bold text-gray-500 animate-pulse">Running US-align...</div>
          )}
          {viewMode === 'overlay' && superimposeData && (
            <div className="flex gap-4 text-xs font-mono text-gray-600">
              <span className="font-bold">RMSD: <span className="text-gray-900">{superimposeData.rmsd?.toFixed(2)} Å</span></span>
              <span className="font-bold">TM-Score (Ref 1): <span className="text-gray-900">{superimposeData.tm_score_1?.toFixed(4)}</span></span>
            </div>
          )}
        </div>
      )}

      {(!canSuperimpose || viewMode === 'split') ? (
        <div className="flex flex-col gap-2">
          <div className="flex gap-3 w-full">
            <SingleViewer structureId={structureId1} format={format1 || 'cif'} label={name1} uniprotId={uniprotId1} color="#1e3a5f" />
            <SingleViewer structureId={structureId2} format={format2 || 'cif'} label={name2} uniprotId={uniprotId2} color="#c2410c" />
          </div>
          <p className="text-xs text-gray-400 italic text-center border-t border-gray-100 pt-2">
            ⚠ Structures shown independently; not mathematically superimposed.
          </p>
        </div>
      ) : (
        <div className="w-full flex flex-col gap-2">
          {/* Overlay viewer */}
          <div className="flex gap-3 w-full">
            {/* Download endpoint returns the merged PDB containing both models */}
            <SingleViewer 
              structureId={null} 
              format="pdb" 
              label={`Superposed: ${name1} (Blue) onto ${name2} (Orange)`} 
              uniprotId={`${uniprotId1} + ${uniprotId2}`} 
              color="#0f172a"
              customUrl={`${import.meta.env.VITE_API_URL || 'http://localhost:8000/api/v1'}/compare/superimpose/download?id1=${id1}&id2=${id2}`}
            />
          </div>
          <p className="text-xs text-gray-500 italic text-center border-t border-gray-100 pt-2">
            Superimposition powered by US-align. Structure 1 is mathematically transformed to align with Structure 2.
          </p>
        </div>
      )}
    </div>
  );
}
