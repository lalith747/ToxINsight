import React, { useState, useRef, useEffect } from 'react';
import { useNavigate } from 'react-router-dom';
import { useDebounce } from '../../hooks/useDebounce';
import { useSearchSuggestions } from '../../api/queries/useSearchSuggestions';
import type { ProteinSummary } from '../../api/queries/useSearch';

interface SearchAutocompleteProps {
  value: string;
  onChange: (val: string) => void;
  placeholder?: string;
  className?: string;
  /** When provided, intercepts suggestion selection instead of navigating to /proteins/:id */
  onSelect?: (item: ProteinSummary) => void;
}

export default function SearchAutocomplete({ value, onChange, placeholder, className, onSelect }: SearchAutocompleteProps) {
  const [isOpen, setIsOpen] = useState(false);
  const [selectedIndex, setSelectedIndex] = useState(-1);
  const containerRef = useRef<HTMLDivElement>(null);
  const navigate = useNavigate();

  const debouncedValue = useDebounce(value, 300);
  const { data, isFetching } = useSearchSuggestions(debouncedValue);

  // Close when clicking outside
  useEffect(() => {
    const handleClickOutside = (e: MouseEvent) => {
      if (containerRef.current && !containerRef.current.contains(e.target as Node)) {
        setIsOpen(false);
      }
    };
    document.addEventListener('mousedown', handleClickOutside);
    return () => document.removeEventListener('mousedown', handleClickOutside);
  }, []);

  // Reset selected index when results change
  useEffect(() => {
    setSelectedIndex(-1);
  }, [data?.items]);

  const items = data?.items || [];
  const showDropdown = isOpen && debouncedValue.trim().length >= 2;

  const handleKeyDown = (e: React.KeyboardEvent) => {
    if (!showDropdown) return;

    if (e.key === 'ArrowDown') {
      e.preventDefault();
      setSelectedIndex(prev => (prev < items.length - 1 ? prev + 1 : prev));
    } else if (e.key === 'ArrowUp') {
      e.preventDefault();
      setSelectedIndex(prev => (prev > 0 ? prev - 1 : -1));
    } else if (e.key === 'Enter') {
      if (selectedIndex >= 0 && selectedIndex < items.length) {
        e.preventDefault();
        if (onSelect) {
          onSelect(items[selectedIndex]);
        } else {
          navigate(`/proteins/${items[selectedIndex].uniprot_id}`);
        }
        setIsOpen(false);
      }
      // If no item is selected, let the event bubble up to submit the form
    } else if (e.key === 'Escape') {
      setIsOpen(false);
    }
  };

  return (
    <div className="relative w-full" ref={containerRef}>
      <input
        type="text"
        value={value}
        onChange={(e) => {
          onChange(e.target.value);
          setIsOpen(true);
        }}
        onFocus={() => setIsOpen(true)}
        onKeyDown={handleKeyDown}
        placeholder={placeholder}
        className={className}
        autoComplete="off"
      />
      
      {showDropdown && (
        <div className="absolute top-full left-0 right-0 mt-1 bg-white border border-gray-300 z-50 max-h-96 overflow-y-auto">
          {isFetching ? (
            <div className="p-3 text-sm text-gray-500 italic">Searching...</div>
          ) : items.length > 0 ? (
            <ul className="m-0 p-0 list-none">
              {items.map((item, idx) => (
                <li
                  key={item.id}
                  className={`p-3 cursor-pointer border-b border-gray-100 last:border-b-0 transition-colors ${
                    idx === selectedIndex ? 'bg-gray-100' : 'hover:bg-gray-50'
                  }`}
                  onClick={() => {
                    if (onSelect) {
                      onSelect(item);
                    } else {
                      navigate(`/proteins/${item.uniprot_id}`);
                    }
                    setIsOpen(false);
                  }}
                  onMouseEnter={() => setSelectedIndex(idx)}
                >
                  <div className="flex flex-col">
                    <span className="font-bold text-gray-900 text-sm truncate">{item.name}</span>
                    <div className="flex gap-2 text-xs text-gray-600 mt-1">
                      <span className="font-mono text-blue-600">{item.uniprot_id}</span>
                      <span>•</span>
                      <span className="italic truncate">{item.species.scientific_name}</span>
                    </div>
                  </div>
                </li>
              ))}
            </ul>
          ) : (
            <div className="p-3 text-sm text-gray-500 italic">No matches found.</div>
          )}
        </div>
      )}
    </div>
  );
}
