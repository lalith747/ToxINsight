import { useEffect, useRef } from 'react';
import 'pdbe-molstar/build/pdbe-molstar-plugin';
import 'pdbe-molstar/build/pdbe-molstar-light.css';

interface SideBySideMolstarProps {
  structureId1: number | null;
  structureId2: number | null;
  format1: string;
  format2: string;
  name1: string;
  name2: string;
  uniprotId1: string;
  uniprotId2: string;
}

function SingleViewer({ structureId, format, label, uniprotId, color }: {
  structureId: number | null;
  format: string;
  label: string;
  uniprotId: string;
  color: string;
}) {
  const viewerRef = useRef<HTMLDivElement>(null);
  const pluginRef = useRef<any>(null);
  const isInitialized = useRef(false);

  useEffect(() => {
    if (!viewerRef.current || isInitialized.current || !structureId) return;
    isInitialized.current = true;

    const PDBeMolstarPlugin = (window as any).PDBeMolstarPlugin;
    if (!PDBeMolstarPlugin) {
      console.error('PDBeMolstarPlugin not found');
      return;
    }

    const baseUrl = import.meta.env.VITE_API_URL || 'http://localhost:8000/api/v1';
    const plugin = new PDBeMolstarPlugin();
    pluginRef.current = plugin;

    plugin.render(viewerRef.current, {
      customData: {
        url: `${baseUrl}/structures/${structureId}/download`,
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
      {structureId ? (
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
  structureId1, structureId2,
  format1, format2,
  name1, name2,
  uniprotId1, uniprotId2,
}: SideBySideMolstarProps) {
  return (
    <div className="w-full flex flex-col gap-2">
      <div className="flex gap-3 w-full">
        <SingleViewer structureId={structureId1} format={format1 || 'cif'} label={name1} uniprotId={uniprotId1} color="#1e3a5f" />
        <SingleViewer structureId={structureId2} format={format2 || 'cif'} label={name2} uniprotId={uniprotId2} color="#c2410c" />
      </div>
      <p className="text-xs text-gray-400 italic text-center border-t border-gray-100 pt-2">
        ⚠ Structures shown independently; not mathematically superimposed — comparing non-homologous folds would be biologically misleading.
      </p>
    </div>
  );
}
