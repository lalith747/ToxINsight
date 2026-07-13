import { Outlet, Link } from 'react-router-dom'
import { Database, Search, Library, Wrench, Activity, GitCompare } from 'lucide-react'

export default function Layout() {
  return (
    <div className="min-h-screen flex flex-col bg-[var(--color-background)]">
      {/* Top Navy Bar */}
      <header className="bg-[var(--color-primary)] text-white">
        <div className="max-w-7xl mx-auto px-4 h-12 flex items-center justify-between">
          <div className="flex items-center gap-6">
            <Link to="/" className="font-bold text-xl tracking-tight">VenomScope</Link>
            <nav className="flex gap-4 text-sm font-medium">
              <Link to="/taxonomy" className="hover:underline hover:text-blue-200">Browse</Link>
              <Link to="/search" className="hover:underline hover:text-blue-200">Search</Link>
              <Link to="/query/sequence" className="hover:underline hover:text-blue-200">BLAST</Link>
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
      <div className="bg-[#f0f0f0] border-b border-gray-300">
        <div className="max-w-7xl mx-auto px-4 py-3 flex flex-col sm:flex-row items-center justify-between gap-4">
          <form 
            className="flex-1 w-full max-w-2xl relative flex"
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
            256,550 PROTEINS | 19,870 TOXINS
          </div>
        </div>
      </div>

      {/* Main Container */}
      <div className="flex-1 max-w-7xl mx-auto w-full flex gap-4 p-4">
        {/* Left Sidebar */}
        <aside className="w-48 shrink-0 flex flex-col gap-1">
          <Link to="/" className="flex items-center gap-2 px-3 py-2 text-sm text-gray-700 hover:bg-gray-200 border border-transparent hover:border-gray-300 font-medium">
            <Database className="w-4 h-4 text-gray-500" /> Dashboard
          </Link>
          <Link to="/search" className="flex items-center gap-2 px-3 py-2 text-sm text-gray-700 hover:bg-gray-200 border border-transparent hover:border-gray-300 font-medium">
            <Search className="w-4 h-4 text-gray-500" /> Search
          </Link>
          <Link to="/analysis" className="flex items-center gap-2 px-3 py-2 text-sm text-gray-700 hover:bg-gray-200 border border-transparent hover:border-gray-300 font-medium">
            <Activity className="w-4 h-4 text-gray-500" /> Analysis Hub
          </Link>
          <Link to="/taxonomy" className="flex items-center gap-2 px-3 py-2 text-sm text-gray-700 hover:bg-gray-200 border border-transparent hover:border-gray-300 font-medium">
            <Library className="w-4 h-4 text-gray-500" /> Taxonomy
          </Link>
          <Link to="/query/sequence" className="flex items-center gap-2 px-3 py-2 text-sm text-gray-700 hover:bg-gray-200 border border-transparent hover:border-gray-300 font-medium">
            <Wrench className="w-4 h-4 text-gray-500" /> BLAST
          </Link>
          <Link to="/compare" className="flex items-center gap-2 px-3 py-2 text-sm text-gray-700 hover:bg-gray-200 border border-transparent hover:border-gray-300 font-medium">
            <GitCompare className="w-4 h-4 text-gray-500" /> Compare
          </Link>
        </aside>

        {/* Content Area */}
        <main className="flex-1 min-w-0">
          <Outlet />
        </main>
      </div>
    </div>
  )
}
