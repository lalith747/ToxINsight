import { useQuery } from '@tanstack/react-query';
import { apiClient } from '../client';

export interface CompareSummary {
  p1_data: {
    id: number;
    uniprot_id: string;
    name: string;
    species: string;
    family: string;
    sequence_length: number;
    mass: number | null;
    isoelectric_point: number | null;
    hydrophobicity_gravy: number | null;
    instability_index: number | null;
    aliphatic_index: number | null;
    charge_at_ph7: number | null;
    structure_id: number | null;
    structure_format: string | null;
  };
  p2_data: {
    id: number;
    uniprot_id: string;
    name: string;
    species: string;
    family: string;
    sequence_length: number;
    mass: number | null;
    isoelectric_point: number | null;
    hydrophobicity_gravy: number | null;
    instability_index: number | null;
    aliphatic_index: number | null;
    charge_at_ph7: number | null;
    structure_id: number | null;
    structure_format: string | null;
  };
}

export interface CompareSequence {
  seq1_aligned: string;
  seq2_aligned: string;
  match_string: string;
  score: number;
  identity_percent: number;
}

export const useCompareSummary = (id1?: number, id2?: number) => {
  return useQuery<CompareSummary>({
    queryKey: ['compare', 'summary', id1, id2],
    queryFn: async () => {
      const res = await apiClient.get(`/compare/summary?id1=${id1}&id2=${id2}`);
      return res.data;
    },
    enabled: !!id1 && !!id2
  });
};

export const useCompareSequence = (id1?: number, id2?: number) => {
  return useQuery<CompareSequence>({
    queryKey: ['compare', 'sequence', id1, id2],
    queryFn: async () => {
      const res = await apiClient.get(`/compare/sequence?id1=${id1}&id2=${id2}`);
      return res.data;
    },
    enabled: !!id1 && !!id2
  });
};
