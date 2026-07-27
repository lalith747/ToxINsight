import { useQuery } from '@tanstack/react-query';
import { apiClient } from '../client';
import { type SpeciesResponse, type FamilyResponse } from './useSearch';

export interface PropertyResponse {
  id: number;
  molecular_weight?: number;
  isoelectric_point?: number;
  charge_at_ph7?: number;
  gravy?: number;
  instability_index?: number;
  aliphatic_index?: number;
  aromaticity?: number;
  extinction_coefficient?: number;
}

export interface StructureResponse {
  id: number;
  pdb_id?: string;
  source: string;
  method?: string;
  resolution?: number;
  chains?: string;
  ligands?: string;
  plddt?: number;
  ptm?: number;
  iptm?: number;
  file_path?: string;
}

export interface GoTermResponse {
  id: number;
  go_id: string;
  category?: string;
  term: string;
}

export interface ReferenceResponse {
  id: number;
  pubmed_id?: string;
  doi?: string;
  title?: string;
  authors?: string;
  journal?: string;
  year?: number;
}

export interface ProteinDetail {
  id: number;
  uniprot_id: string;
  name: string;
  function?: string;
  length: number;
  reviewed: boolean;
  species: SpeciesResponse;
  family: FamilyResponse;
  sequence: string;
  signal_peptide?: string;
  domains?: string;
  properties?: PropertyResponse;
  structures: StructureResponse[];
  go_terms: GoTermResponse[];
  references: ReferenceResponse[];
}

export function useProtein(uniprot_id: string | undefined) {
  return useQuery<ProteinDetail>({
    queryKey: ['protein', uniprot_id],
    queryFn: async () => {
      const response = await apiClient.get(`/proteins/${uniprot_id}`);
      return response.data;
    },
    enabled: !!uniprot_id,
    staleTime: 1000 * 60 * 5, // Cache for 5 minutes
  });
}
