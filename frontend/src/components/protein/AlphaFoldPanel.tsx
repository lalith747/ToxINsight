
import type { StructureResponse } from '../../api/queries/useProtein';

interface AlphaFoldPanelProps {
  structure: StructureResponse;
}

function getPlddt(value: number | undefined) {
  if (value === undefined || value === null) return null;
  if (value >= 90) return { label: 'Very High', className: 'plddt-very-high', desc: 'Confident — backbone reliable' };
  if (value >= 70) return { label: 'Confident', className: 'plddt-confident', desc: 'Generally accurate backbone' };
  if (value >= 50) return { label: 'Low', className: 'plddt-low', desc: 'May have inaccurate side chains' };
  return { label: 'Very Low', className: 'plddt-very-low', desc: 'Should not be used as model' };
}

export default function AlphaFoldPanel({ structure }: AlphaFoldPanelProps) {
  const isAlphaFold = structure.source?.toLowerCase().includes('alphafold');
  if (!isAlphaFold) return null;

  const plddt = getPlddt(structure.plddt);
  const plddt_val = structure.plddt;

  return (
    <div className="border-t border-gray-200 pt-4 mt-4">
      <p className="text-xs font-bold uppercase tracking-widest text-gray-500 mb-3">AlphaFold Confidence</p>

      {/* pLDDT gauge */}
      <div className="mb-4">
        <div className="flex items-baseline justify-between mb-1.5">
          <span className="text-sm font-semibold text-gray-700">pLDDT Score</span>
          {plddt_val !== undefined && plddt_val !== null && (
            <span className={`badge-score ${plddt?.className}`}>
              {plddt_val.toFixed(1)} — {plddt?.label}
            </span>
          )}
        </div>
        {plddt_val !== undefined && plddt_val !== null ? (
          <>
            <div className="w-full bg-gray-200 h-2.5 relative">
              {/* Color zones background */}
              <div className="absolute inset-0 flex">
                <div className="h-full bg-orange-400" style={{ width: '50%' }} />
                <div className="h-full bg-yellow-400" style={{ width: '20%' }} />
                <div className="h-full bg-sky-400" style={{ width: '20%' }} />
                <div className="h-full bg-blue-700" style={{ width: '10%' }} />
              </div>
              {/* Pointer */}
              <div
                className="absolute top-0 h-2.5 w-0.5 bg-gray-900 z-10"
                style={{ left: `${Math.min(plddt_val, 100)}%`, transform: 'translateX(-50%)' }}
              />
            </div>
            <p className="text-xs text-gray-500 mt-1">{plddt?.desc}</p>
          </>
        ) : (
          <p className="text-xs text-gray-500">Score not available</p>
        )}
      </div>

      {/* ptm / iptm chips */}
      {(structure.ptm !== undefined || structure.iptm !== undefined) && (
        <div className="flex gap-3 flex-wrap">
          {structure.ptm !== undefined && structure.ptm !== null && (
            <div className="flex flex-col gap-0.5">
              <span className="text-xs text-gray-500 font-semibold uppercase tracking-wider">pTM</span>
              <span className="text-sm font-bold text-gray-800">{structure.ptm.toFixed(3)}</span>
              <span className="text-xs text-gray-500">Template modelling</span>
            </div>
          )}
          {structure.iptm !== undefined && structure.iptm !== null && (
            <div className="flex flex-col gap-0.5">
              <span className="text-xs text-gray-500 font-semibold uppercase tracking-wider">ipTM</span>
              <span className="text-sm font-bold text-gray-800">{structure.iptm.toFixed(3)}</span>
              <span className="text-xs text-gray-500">Interface pTM</span>
            </div>
          )}
        </div>
      )}

      {/* Legend */}
      <div className="flex flex-wrap gap-2 mt-4">
        {[
          { label: '≥90 Very High', cls: 'plddt-very-high' },
          { label: '70–90 Confident', cls: 'plddt-confident' },
          { label: '50–70 Low', cls: 'plddt-low' },
          { label: '<50 Very Low', cls: 'plddt-very-low' },
        ].map(b => (
          <span key={b.label} className={`badge-score ${b.cls}`}>{b.label}</span>
        ))}
      </div>
    </div>
  );
}
