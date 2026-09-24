import React, { createContext, useContext, useEffect, useState, useCallback } from 'react';

// ─── Types ────────────────────────────────────────────────────────────────────

export interface SavedProtein {
  id: number;
  uniprot_id: string;
  name: string;
  species_scientific_name: string;
  family_name: string | null;
  family_code: string | null;
  sequence_length: number;
  savedAt: number; // Unix ms timestamp
  collectionId: string;
}

export interface Collection {
  id: string;
  name: string;
  createdAt: number;
}

export interface WorkspaceStore {
  collections: Collection[];
  proteins: SavedProtein[];
}

interface WorkspaceContextValue {
  collections: Collection[];
  proteins: SavedProtein[];
  // Protein actions
  saveProtein: (protein: Omit<SavedProtein, 'savedAt' | 'collectionId'>, collectionId?: string) => void;
  removeProtein: (proteinId: number, collectionId: string) => void;
  moveProtein: (proteinId: number, fromCollectionId: string, toCollectionId: string) => void;
  isSaved: (proteinId: number) => boolean;
  getCollectionsForProtein: (proteinId: number) => Collection[];
  // Collection actions
  createCollection: (name: string) => Collection;
  renameCollection: (id: string, newName: string) => void;
  deleteCollection: (id: string) => void;
  getProteinsInCollection: (collectionId: string) => SavedProtein[];
  // Bulk actions
  clearCollection: (collectionId: string) => void;
  totalSaved: number;
}

// ─── Default collection ───────────────────────────────────────────────────────

const DEFAULT_COLLECTION: Collection = {
  id: 'default',
  name: 'Saved Proteins',
  createdAt: 0,
};

// ─── Storage helpers ──────────────────────────────────────────────────────────

const STORAGE_KEY = 'toxinsight_workspace';

function loadFromStorage(): WorkspaceStore {
  try {
    const raw = localStorage.getItem(STORAGE_KEY);
    if (!raw) return { collections: [DEFAULT_COLLECTION], proteins: [] };
    const parsed = JSON.parse(raw) as WorkspaceStore;
    // Ensure default collection always exists
    if (!parsed.collections.find(c => c.id === 'default')) {
      parsed.collections.unshift(DEFAULT_COLLECTION);
    }
    return parsed;
  } catch {
    return { collections: [DEFAULT_COLLECTION], proteins: [] };
  }
}

function saveToStorage(store: WorkspaceStore) {
  try {
    localStorage.setItem(STORAGE_KEY, JSON.stringify(store));
  } catch {
    // localStorage full or unavailable — fail silently
  }
}

// ─── Context ──────────────────────────────────────────────────────────────────

const WorkspaceContext = createContext<WorkspaceContextValue | null>(null);

export function WorkspaceProvider({ children }: { children: React.ReactNode }) {
  const [store, setStore] = useState<WorkspaceStore>(loadFromStorage);

  // Persist on every change
  useEffect(() => {
    saveToStorage(store);
  }, [store]);

  const saveProtein = useCallback(
    (protein: Omit<SavedProtein, 'savedAt' | 'collectionId'>, collectionId = 'default') => {
      setStore(prev => {
        // Avoid duplicates in the same collection
        const alreadyInCollection = prev.proteins.some(
          p => p.id === protein.id && p.collectionId === collectionId
        );
        if (alreadyInCollection) return prev;
        return {
          ...prev,
          proteins: [
            ...prev.proteins,
            { ...protein, savedAt: Date.now(), collectionId },
          ],
        };
      });
    },
    []
  );

  const removeProtein = useCallback((proteinId: number, collectionId: string) => {
    setStore(prev => ({
      ...prev,
      proteins: prev.proteins.filter(
        p => !(p.id === proteinId && p.collectionId === collectionId)
      ),
    }));
  }, []);

  const moveProtein = useCallback(
    (proteinId: number, fromCollectionId: string, toCollectionId: string) => {
      setStore(prev => {
        const protein = prev.proteins.find(
          p => p.id === proteinId && p.collectionId === fromCollectionId
        );
        if (!protein) return prev;
        const alreadyInTarget = prev.proteins.some(
          p => p.id === proteinId && p.collectionId === toCollectionId
        );
        if (alreadyInTarget) {
          // Just remove from source
          return {
            ...prev,
            proteins: prev.proteins.filter(
              p => !(p.id === proteinId && p.collectionId === fromCollectionId)
            ),
          };
        }
        return {
          ...prev,
          proteins: prev.proteins.map(p =>
            p.id === proteinId && p.collectionId === fromCollectionId
              ? { ...p, collectionId: toCollectionId }
              : p
          ),
        };
      });
    },
    []
  );

  const isSaved = useCallback(
    (proteinId: number) => store.proteins.some(p => p.id === proteinId),
    [store.proteins]
  );

  const getCollectionsForProtein = useCallback(
    (proteinId: number) => {
      const collectionIds = store.proteins
        .filter(p => p.id === proteinId)
        .map(p => p.collectionId);
      return store.collections.filter(c => collectionIds.includes(c.id));
    },
    [store]
  );

  const createCollection = useCallback((name: string): Collection => {
    const newCollection: Collection = {
      id: `col_${Date.now()}_${Math.random().toString(36).slice(2, 7)}`,
      name: name.trim(),
      createdAt: Date.now(),
    };
    setStore(prev => ({
      ...prev,
      collections: [...prev.collections, newCollection],
    }));
    return newCollection;
  }, []);

  const renameCollection = useCallback((id: string, newName: string) => {
    if (id === 'default') return; // Cannot rename default
    setStore(prev => ({
      ...prev,
      collections: prev.collections.map(c =>
        c.id === id ? { ...c, name: newName.trim() } : c
      ),
    }));
  }, []);

  const deleteCollection = useCallback((id: string) => {
    if (id === 'default') return; // Cannot delete default
    setStore(prev => ({
      ...prev,
      collections: prev.collections.filter(c => c.id !== id),
      proteins: prev.proteins.filter(p => p.collectionId !== id),
    }));
  }, []);

  const getProteinsInCollection = useCallback(
    (collectionId: string) =>
      store.proteins.filter(p => p.collectionId === collectionId),
    [store.proteins]
  );

  const clearCollection = useCallback((collectionId: string) => {
    setStore(prev => ({
      ...prev,
      proteins: prev.proteins.filter(p => p.collectionId !== collectionId),
    }));
  }, []);

  return (
    <WorkspaceContext.Provider
      value={{
        collections: store.collections,
        proteins: store.proteins,
        saveProtein,
        removeProtein,
        moveProtein,
        isSaved,
        getCollectionsForProtein,
        createCollection,
        renameCollection,
        deleteCollection,
        getProteinsInCollection,
        clearCollection,
        totalSaved: store.proteins.length,
      }}
    >
      {children}
    </WorkspaceContext.Provider>
  );
}

export function useWorkspace(): WorkspaceContextValue {
  const ctx = useContext(WorkspaceContext);
  if (!ctx) throw new Error('useWorkspace must be used inside <WorkspaceProvider>');
  return ctx;
}
