import { Outlet, Link, useLocation } from 'react-router-dom'
import { Database, Search, Library, Activity, GitCompare, Dna, BookOpen, ChevronDown, ChevronRight, Globe, Bookmark } from 'lucide-react'
const mahindraLogo = new URL('../../assets/mahindra_logo.png', import.meta.url).href;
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
      ? 'text-white font-bold underline decoration-2 underline-offset-4'
      : 'text-blue-100 hover:text-white hover:underline';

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
    <div className="min-h-screen flex flex-col bg-transparent">
      {/* Top Navy Bar */}
      <header className="bg-[var(--color-primary)] text-white relative z-10 shadow-sm">
        <div className="max-w-[1600px] mx-auto px-4 lg:px-8 h-12 flex items-center justify-between">
          <div className="flex items-center gap-8">
            <Link to="/" className="font-bold text-xl tracking-tight text-white hover:opacity-90 flex items-center gap-2">
              <span>ToxINsight</span>
            </Link>
            <nav className="flex gap-5 text-sm font-medium">
              <Link to="/atlas" className={navLink('/atlas')}>Atlas</Link>
              <Link to="/taxonomy" className={navLink('/taxonomy')}>Taxonomy</Link>
              <Link to="/search" className={navLink('/search')}>Search</Link>
              <Link to="/analysis" className={navLink('/analysis')}>Structures</Link>
              <Link to="/workspace" className={navLink('/workspace')}>Workspace</Link>
              <Link to="/guide" className={navLink('/guide')}>Guide</Link>
            </nav>
          </div>
          <nav className="flex gap-4 text-sm font-medium">
            <Link to="/about" className={navLink('/about')}>About</Link>
            <Link to="/contact" className={navLink('/contact')}>Contact</Link>
          </nav>
        </div>
      </header>

      {/* Sub-header / Stats Bar with Mahindra Logo */}
      <div className="bg-white border-b border-gray-200 relative z-10 shadow-xs">
        <div className="max-w-[1600px] mx-auto px-4 lg:px-8 py-2 flex items-center justify-between gap-4">
          <div className="flex items-center gap-3">
            <img 
              src={mahindraLogo} 
              alt="Mahindra University Centre for Life Sciences" 
              className="h-7 md:h-8 w-auto object-contain" 
            />
          </div>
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

          <Link to="/atlas" className={sideLink('/atlas')}>
            <Globe className="w-4 h-4 shrink-0" /> Atlas
          </Link>
          <Link to="/taxonomy" className={sideLink('/taxonomy')}>
            <Library className="w-4 h-4 shrink-0" /> Taxonomy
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
            <Activity className="w-4 h-4 shrink-0" /> Structural Features
          </Link>
          <Link to="/workspace" className={`${sideLink('/workspace')} relative`}>
            <Bookmark className="w-4 h-4 shrink-0" /> Workspace
            {totalSaved > 0 && (
              <span className="ml-auto text-[10px] font-bold bg-white/20 text-white px-1.5 py-0.5 rounded-full min-w-[18px] text-center leading-none">
                {totalSaved > 99 ? '99+' : totalSaved}
              </span>
            )}
          </Link>
          <Link to="/guide" className={sideLink('/guide')}>
            <BookOpen className="w-4 h-4 shrink-0" /> Guide
          </Link>

        </aside>

        {/* Content Area */}
        <main className="flex-1 min-w-0 flex flex-col">
          <div className="flex-1">
            <Outlet />
          </div>
          
          {/* Global Footer (UniProt Multi-Column Style) */}
          <footer className="mt-12 border-t border-slate-300 bg-[#f4f7fa] text-slate-700">
            {/* Main multi-column footer */}
            <div className="max-w-[1600px] mx-auto px-4 lg:px-8 py-10">
              <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-5 gap-8">

                {/* Col 1 — Institution & Brand */}
                <div className="lg:col-span-2 flex flex-col gap-4">
                  <Link to="/" className="inline-block">
                    <img 
                      src={mahindraLogo} 
                      alt="Mahindra University Centre for Life Sciences" 
                      className="h-12 w-auto object-contain bg-white p-1 rounded border border-slate-200" 
                    />
                  </Link>
                  <div className="text-xs text-slate-600 leading-relaxed max-w-sm">
                    <p className="font-semibold text-slate-800 text-sm mb-1">ToxINsight</p>
                    <p>
                      Developed at the <strong>Centre for Life Sciences</strong>, Mahindra University, Hyderabad.
                      An integrated sequence–structure–ligand database for snake venom toxins supporting
                      antivenom engineering, drug discovery, machine learning, and venomics research.
                    </p>
                  </div>
                  <div className="text-xs text-slate-500 mt-2">
                    <p>© {new Date().getFullYear()} Mahindra University Centre for Life Sciences</p>
                    <p className="mt-1">
                      <Link to="/about" className="text-[var(--color-primary)] hover:underline">About</Link>
                      {' · '}
                      <Link to="/contact" className="text-[var(--color-primary)] hover:underline">Contact</Link>
                      {' · '}
                      <Link to="/guide" className="text-[var(--color-primary)] hover:underline">Documentation</Link>
                    </p>
                  </div>
                </div>

                {/* Col 2 — Database & Tools */}
                <div className="flex flex-col gap-3">
                  <h3 className="text-xs font-bold text-slate-900 uppercase tracking-wider border-b border-slate-200 pb-2">
                    Core Resources
                  </h3>
                  <ul className="flex flex-col gap-1.5 text-xs">
                    <li><Link to="/atlas" className="text-[var(--color-primary)] hover:underline">Toxin Atlas</Link></li>
                    <li><Link to="/taxonomy" className="text-[var(--color-primary)] hover:underline">Taxonomy Browser</Link></li>
                    <li><Link to="/search" className="text-[var(--color-primary)] hover:underline">Advanced Search</Link></li>
                    <li><Link to="/analysis" className="text-[var(--color-primary)] hover:underline">3D Structures & Pockets</Link></li>
                    <li><Link to="/compare" className="text-[var(--color-primary)] hover:underline">Pairwise Comparison</Link></li>
                    <li><Link to="/msa" className="text-[var(--color-primary)] hover:underline">Multiple Sequence Alignment</Link></li>
                    <li><Link to="/workspace" className="text-[var(--color-primary)] hover:underline">Saved Workspace</Link></li>
                  </ul>
                </div>

                {/* Col 3 — People (from Image 3) */}
                <div className="flex flex-col gap-3">
                  <h3 className="text-xs font-bold text-slate-900 uppercase tracking-wider border-b border-slate-200 pb-2">
                    People
                  </h3>
                  <div className="flex flex-col gap-3 text-xs text-slate-700">
                    <div>
                      <p className="font-bold text-slate-900">Bipin Singh</p>
                      <p className="text-slate-500">Associate Professor</p>
                      <a 
                        href="mailto:bipin.singh@mahindrauniversity.edu.in" 
                        className="text-[var(--color-primary)] hover:underline break-all text-[11px]"
                      >
                        bipin.singh@mahindrauniversity.edu.in
                      </a>
                    </div>
                    <div>
                      <p className="font-bold text-slate-900">Aayushi Gupta</p>
                      <p className="text-slate-500">PhD Candidate</p>
                    </div>
                    <div>
                      <p className="font-bold text-slate-900">Lalith Krishna</p>
                      <p className="text-slate-500">Final Year Student</p>
                      <p className="text-[11px] text-slate-500">B.Tech Computational Biology</p>
                    </div>
                  </div>
                </div>

                {/* Col 4 — Contact & Address (from Image 3) */}
                <div className="flex flex-col gap-3">
                  <h3 className="text-xs font-bold text-slate-900 uppercase tracking-wider border-b border-slate-200 pb-2">
                    Get in Touch
                  </h3>
                  <div className="flex flex-col gap-2.5 text-xs text-slate-700">
                    <div>
                      <span className="text-slate-500 block text-[11px] uppercase tracking-wide">Inquiries:</span>
                      <a 
                        href="mailto:toxnsight@gmail.com" 
                        className="font-semibold text-[var(--color-primary)] hover:underline break-all"
                      >
                        toxnsight@gmail.com
                      </a>
                    </div>
                    <div>
                      <span className="text-slate-500 block text-[11px] uppercase tracking-wide">Location:</span>
                      <address className="not-italic text-slate-600 leading-relaxed text-[11px]">
                        Centre for Life Sciences,<br />
                        Mahindra University,<br />
                        Survey No: 62/1A, Bahadurpally,<br />
                        Jeedimetla, Hyderabad, 500043,<br />
                        Telangana, India
                      </address>
                    </div>
                  </div>
                </div>

              </div>
            </div>

            {/* Bottom bar */}
            <div className="border-t border-slate-200 bg-slate-200/60 py-3">
              <div className="max-w-[1600px] mx-auto px-4 lg:px-8 flex flex-col sm:flex-row items-center justify-between gap-2 text-xs text-slate-600">
                <p>ToxINsight · An Integrated Sequence–Structure–Ligand Database for Snake Venom Toxins</p>
                <p className="text-slate-500 text-[11px]">Mahindra University · Hyderabad, India</p>
              </div>
            </div>
          </footer>
        </main>
      </div>
    </div>
  )
}
