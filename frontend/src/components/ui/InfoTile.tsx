import React from 'react';

interface InfoTileProps {
  title: string;
  children: React.ReactNode;
  headerClassName?: string;
}

export function InfoTile({ title, children, headerClassName = 'bg-[var(--color-primary)] text-white' }: InfoTileProps) {
  return (
    <div className="border border-gray-300 bg-white flex flex-col">
      <div className={`px-4 py-2 font-bold text-sm tracking-wide ${headerClassName}`}>
        {title}
      </div>
      <div className="p-4 flex-1">
        {children}
      </div>
    </div>
  );
}
