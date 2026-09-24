import { useQuery } from '@tanstack/react-query';
import { apiClient } from '../client';

export interface TaxonomyStat {
  name: string;
  species_count: number;
  protein_count: number;
}

export interface SpeciesNode {
  id: number;
  scientific_name: string;
  common_name: string | null;
  protein_count: number;
}

export interface GenusNode {
  name: string;
  species: SpeciesNode[];
  protein_count: number;
}

export interface FamilyNode {
  name: string;
  genera: GenusNode[];
  species_count: number;
  protein_count: number;
}

export interface TaxonomyTree {
  families: FamilyNode[];
}

export function useTaxonomyFamilies() {
  return useQuery<TaxonomyStat[]>({
    queryKey: ['taxonomy', 'families'],
    queryFn: async () => {
      const response = await apiClient.get('/taxonomy/families');
      return response.data;
    },
  });
}

export function useTaxonomyGenera() {
  return useQuery<TaxonomyStat[]>({
    queryKey: ['taxonomy', 'genera'],
    queryFn: async () => {
      const response = await apiClient.get('/taxonomy/genera');
      return response.data;
    },
  });
}

export function useTaxonomyTree() {
  return useQuery<TaxonomyTree>({
    queryKey: ['taxonomy', 'tree'],
    queryFn: async () => {
      const response = await apiClient.get('/taxonomy/tree');
      return response.data;
    },
    staleTime: 1000 * 60 * 10, // 10 min cache — data rarely changes
  });
}
