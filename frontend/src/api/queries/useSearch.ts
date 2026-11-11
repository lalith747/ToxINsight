import { useQuery } from '@tanstack/react-query';
import { apiClient } from '../client';

// Interfaces mapping to backend schemas
export interface SearchFilters {
  q?: string;
  species_id?: number;
  protein_family?: string;
  taxonomic_family?: string;
  has_experimental_structure?: boolean;
  reviewed_only?: boolean;
  min_length?: number;
  max_length?: number;
  uniprot_ids?: string[];
}

export interface SpeciesResponse {
  id: number;
  taxonomy_id: string;
  scientific_name: string;
  common_name?: string;
  genus?: string;
  taxonomic_family?: string;
}

export interface FamilyResponse {
  id: number;
  code: string;
  name: string;
}

export interface ProteinSummary {
  id: number;
  uniprot_id: string;
  name: string;
  function?: string;
  length: number;
  reviewed: boolean;
  species: SpeciesResponse;
  family: FamilyResponse;
}

export interface SearchResult {
  total: number;
  page: number;
  size: number;
  pages: number;
  items: ProteinSummary[];
}

export function useSearch(filters: SearchFilters, skip: number = 0, limit: number = 20) {
  return useQuery<SearchResult>({
    queryKey: ['search', filters, skip, limit],
    queryFn: async () => {
      // Clean filters to remove undefined/empty strings before POSTing
      const cleanedFilters = Object.fromEntries(
        Object.entries(filters).filter(([_, v]) => v !== undefined && v !== '')
      );
      const response = await apiClient.post(`/search/?skip=${skip}&limit=${limit}`, cleanedFilters);
      return response.data;
    },
    // Don't refetch on window focus for heavy search queries
    refetchOnWindowFocus: false,
  });
}

export function useSpeciesList() {
  return useQuery<SpeciesResponse[]>({
    queryKey: ['species'],
    queryFn: async () => {
      const response = await apiClient.get('/species/');
      return response.data;
    },
  });
}

export function useProteinFamiliesList() {
  return useQuery<FamilyResponse[]>({
    queryKey: ['families'],
    queryFn: async () => {
      const response = await apiClient.get('/families/');
      return response.data;
    },
  });
}
