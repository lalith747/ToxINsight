import React, { useEffect, useRef } from 'react';
import 'pdbe-molstar/build/pdbe-molstar-plugin';
import 'pdbe-molstar/build/pdbe-molstar-light.css';

interface StructureViewerProps {
  structureId: number;
  format?: 'cif' | 'pdb';
}

export const StructureViewer: React.FC<StructureViewerProps> = ({ structureId, format = 'cif' }) => {
  const viewerRef = useRef<HTMLDivElement>(null);
  const pluginRef = useRef<any>(null);
  const isInitialized = useRef<boolean>(false);

  useEffect(() => {
    if (!viewerRef.current) return;
    
    // In React 18 strict mode, useEffect runs twice. We don't want to init WebGL twice concurrently.
    if (isInitialized.current) return;
    isInitialized.current = true;

    // Build the dynamic URL for the backend structure download endpoint
    const baseUrl = import.meta.env.VITE_API_URL || 'http://localhost:8000/api/v1';
    const customDataUrl = `${baseUrl}/structures/${structureId}/download`;

    // Instantiate the wrapper plugin using the globally injected class
    const PDBeMolstarPlugin = (window as any).PDBeMolstarPlugin;
    if (!PDBeMolstarPlugin) {
      console.error('PDBeMolstarPlugin is not defined on window.');
      return;
    }
    const pluginInstance = new PDBeMolstarPlugin();
    pluginRef.current = pluginInstance;

    const options = {
      customData: {
        url: customDataUrl,
        format: format,
      },
      hideControls: true,
      hideCanvasControls: ['expand', 'selection', 'animation', 'controlToggle', 'controlInfo'],
      bgColor: { r: 255, g: 255, b: 255 },
      landscape: false,
      selectInteraction: false,
    };

    // Render into the div
    pluginInstance.render(viewerRef.current, options);

    // Cleanup to prevent memory leaks when navigating away or switching structures
    return () => {
      if (pluginRef.current && pluginRef.current.plugin) {
        pluginRef.current.plugin.clear();
        pluginRef.current.plugin.dispose();
      }
      if (viewerRef.current) {
        viewerRef.current.innerHTML = ''; // Ensure DOM is purged for next mount
      }
      isInitialized.current = false;
    };
  }, [structureId]);

  return (
    <div
      style={{
        position: 'relative',
        width: '100%',
        height: '420px',
        overflow: 'hidden',
      }}
    >
      <div
        ref={viewerRef}
        style={{ position: 'absolute', inset: 0 }}
        className="border border-gray-300"
      />
    </div>
  );
};
