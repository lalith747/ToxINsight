import { Outlet, Link, useLocation } from 'react-router-dom'
import { Database, Search, Library, Wrench, Activity, GitCompare, Dna, BookOpen, ChevronDown, ChevronRight, Globe, Bookmark } from 'lucide-react'
import { useEffect, useState } from 'react'
import { apiClient } from '../../api/client'
import { useWorkspace } from '../../context/WorkspaceContext'

export default function Layout() {
  const [stats, setStats] = useState<{ total_proteins: number; total_structures: number } | null>(null);
  const location = useLocation();
  const { totalSaved } = useWorkspace();

  // Search group is expanded when on /search, /compare, or /msa
  const searchGroupPaths = ['/search', '/compare', '/msa'];
  const [searchOpen, setSearchOpen] = useState(
    searchGroupPaths.some(p => location.pathname.startsWith(p))
  );

  // Auto-expand when navigating into the group
  useEffect(() => {
    if (searchGroupPaths.some(p => location.pathname.startsWith(p))) {
      setSearchOpen(true);
    }
  }, [location.pathname]);

  useEffect(() => {
    const fetchStats = async () => {
      try {
        const response = await apiClient.get('/stats/');
        setStats(response.data);
      } catch (err) {
        console.error("Failed to load stats", err);
      }
    };
    fetchStats();
  }, []);

  const navLink = (to: string) =>
    location.pathname === to || location.pathname.startsWith(to + '/')
      ? 'text-[var(--color-primary)] font-bold underline'
      : 'hover:underline hover:text-blue-200';

  const sideLink = (to: string) =>
    `flex items-center gap-2 px-3 py-2 text-sm border border-transparent font-medium transition-colors ${
      location.pathname === to || location.pathname.startsWith(to + '/')
        ? 'bg-[var(--color-primary)] text-white border-[var(--color-primary)]'
        : 'text-gray-700 hover:bg-gray-200 hover:border-gray-300'
    }`;

  const subLink = (to: string) =>
    `flex items-center gap-2 pl-8 pr-3 py-1.5 text-xs border border-transparent font-medium transition-colors ${
      location.pathname === to || location.pathname.startsWith(to + '/')
        ? 'bg-[var(--color-primary)] text-white border-[var(--color-primary)]'
        : 'text-gray-600 hover:bg-gray-200 hover:border-gray-300'
    }`;

  return (
    <div className="min-h-screen flex flex-col">
      {/* Top Navy Bar */}
      <header className="bg-[var(--color-primary)] text-white relative z-10">
        <div className="max-w-[1600px] mx-auto px-4 lg:px-8 h-12 flex items-center justify-between">
          <div className="flex items-center gap-6">
            <Link to="/" className="font-bold text-xl tracking-tight">ToxINsight</Link>
            <nav className="flex gap-4 text-sm font-medium">
              <Link to="/atlas" className={navLink('/atlas')}>Atlas</Link>
              <Link to="/guide" className={`${navLink('/guide')} font-bold`}>Guide</Link>
              <Link to="/taxonomy" className={navLink('/taxonomy')}>Browse</Link>
              <Link to="/search" className={navLink('/search')}>Search</Link>
              <Link to="/query/sequence" className={navLink('/query/sequence')}>BLAST</Link>
            </nav>
          </div>
          <nav className="flex gap-4 text-sm font-medium">
            <Link to="/tools" className="hover:underline hover:text-blue-200">Tools</Link>
            <Link to="/submit" className="hover:underline hover:text-blue-200">Submit</Link>
            <Link to="/about" className="hover:underline hover:text-blue-200">About</Link>
          </nav>
        </div>
      </header>

      {/* Secondary Grey Bar */}
      <div className="bg-[#f0f0f0] border-b border-gray-300 relative z-10 shadow-sm">
        <div className="max-w-[1600px] mx-auto px-4 lg:px-8 py-3 flex flex-col sm:flex-row items-center justify-between gap-4">
          <form
            className="flex-1 w-full max-w-3xl relative flex"
            onSubmit={(e) => {
              e.preventDefault();
              const q = (e.currentTarget.elements.namedItem('q') as HTMLInputElement).value;
              if (q) window.location.href = `/search?q=${encodeURIComponent(q)}`;
            }}
          >
            <input
              name="q"
              type="text"
              placeholder="Search proteins, species, or families..."
              className="w-full border border-gray-400 bg-white px-3 py-1.5 text-sm focus:outline-none focus:border-[var(--color-primary)] focus:ring-1 focus:ring-[var(--color-primary)]"
            />
            <button type="submit" className="bg-[var(--color-primary)] text-white px-4 py-1.5 text-sm font-bold hover:bg-blue-900 transition-colors border border-[var(--color-primary)]">
              Search
            </button>
          </form>
          <div className="text-xs text-gray-600 font-bold tracking-wide">
            {stats ? (
              `${stats.total_proteins.toLocaleString()} PROTEINS | ${stats.total_structures.toLocaleString()} STRUCTURES`
            ) : (
              'LOADING STATS...'
            )}
          </div>
        </div>
      </div>

      {/* Main Container */}
      <div className="flex-1 max-w-[1600px] mx-auto w-full flex gap-4 lg:gap-8 px-4 lg:px-8 py-4 lg:py-6">
        {/* Left Sidebar */}
        <aside className="w-48 shrink-0 flex flex-col gap-1">

          <Link to="/" className={sideLink('/__home__').replace('/__home__', '').trimEnd() + ' ' + (location.pathname === '/' ? 'bg-[var(--color-primary)] text-white border-[var(--color-primary)]' : 'text-gray-700 hover:bg-gray-200 hover:border-gray-300') + ' flex items-center gap-2 px-3 py-2 text-sm border font-medium transition-colors'}>
            <Database className="w-4 h-4 shrink-0" /> Dashboard
          </Link>

          {/* ── Search collapsible group ─────────────────── */}
          <div>
            {/* Parent row — click navigates to /search AND toggles */}
            <button
              className={`w-full flex items-center justify-between gap-2 px-3 py-2 text-sm border border-transparent font-medium transition-colors ${
                searchGroupPaths.some(p => location.pathname.startsWith(p))
                  ? 'text-[var(--color-primary)] border-[var(--color-primary)] bg-blue-50'
                  : 'text-gray-700 hover:bg-gray-200 hover:border-gray-300'
              }`}
              onClick={() => setSearchOpen(o => !o)}
            >
              <span className="flex items-center gap-2">
                <Search className="w-4 h-4 shrink-0" /> Search
              </span>
              {searchOpen
                ? <ChevronDown className="w-3.5 h-3.5 shrink-0" />
                : <ChevronRight className="w-3.5 h-3.5 shrink-0" />
              }
            </button>

            {/* Sub-items */}
            {searchOpen && (
              <div className="flex flex-col gap-0.5 mt-0.5 border-l-2 border-[var(--color-primary)] border-opacity-20 ml-3">
                <Link to="/search" className={subLink('/search')}>
                  <Search className="w-3 h-3 shrink-0" /> Search
                </Link>
                <Link to="/compare" className={subLink('/compare')}>
                  <GitCompare className="w-3 h-3 shrink-0" /> Pairwise Compare
                </Link>
                <Link to="/msa" className={subLink('/msa')}>
                  <Dna className="w-3 h-3 shrink-0" /> MSA
                </Link>
              </div>
            )}
          </div>

          <Link to="/analysis" className={sideLink('/analysis')}>
            <Activity className="w-4 h-4 shrink-0" /> Structure & Features
          </Link>
          <Link to="/taxonomy" className={sideLink('/taxonomy')}>
            <Library className="w-4 h-4 shrink-0" /> Taxonomy
          </Link>
          <Link to="/query/sequence" className={sideLink('/query/sequence')}>
            <Wrench className="w-4 h-4 shrink-0" /> BLAST
          </Link>
          <Link to="/atlas" className={sideLink('/atlas')}>
            <Globe className="w-4 h-4 shrink-0" /> Atlas
          </Link>
          <Link to="/guide" className={sideLink('/guide')}>
            <BookOpen className="w-4 h-4 shrink-0" /> Guide
          </Link>
          <Link to="/workspace" className={`${sideLink('/workspace')} relative`}>
            <Bookmark className="w-4 h-4 shrink-0" /> Workspace
            {totalSaved > 0 && (
              <span className="ml-auto text-[10px] font-bold bg-white/20 text-white px-1.5 py-0.5 rounded-full min-w-[18px] text-center leading-none">
                {totalSaved > 99 ? '99+' : totalSaved}
              </span>
            )}
          </Link>
        </aside>

        {/* Content Area */}
        <main className="flex-1 min-w-0 flex flex-col">
          <div className="flex-1">
            <Outlet />
          </div>
          
          {/* Global Footer */}
          <footer className="mt-auto border-t border-gray-200 bg-white py-6">
            <div className="max-w-6xl mx-auto px-4 sm:px-6 lg:px-8 flex flex-col sm:flex-row items-center justify-between gap-4">
              <div className="text-sm text-gray-500">
                © {new Date().getFullYear()} ToxINsight. All rights reserved.
              </div>
              <div className="flex items-center gap-2 text-sm text-gray-500">
                <span>Contact us:</span>
                <a href="mailto:toxnsight@gmail.com" className="font-medium text-[var(--color-primary)] hover:underline">
                  toxnsight@gmail.com
                </a>
              </div>
            </div>
          </footer>
        </main>
      </div>
    </div>
  )
}
