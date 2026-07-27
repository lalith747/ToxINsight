import { useQuery } from '@tanstack/react-query';
import { apiClient } from '../client';
import type { SearchResult } from './useSearch';

export function useSearchSuggestions(query: string) {
  return useQuery<SearchResult>({
    queryKey: ['search-suggestions', query],
    queryFn: async () => {
      // Small limit for autocomplete suggestions
      const response = await apiClient.post(`/search/?skip=0&limit=5`, { q: query });
      return response.data;
    },
    // Only fetch if the query is at least 2 characters
    enabled: query.trim().length >= 2,
    staleTime: 1000 * 60 * 5, // Cache for 5 minutes
  });
}
