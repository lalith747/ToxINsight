import { BrowserRouter, Routes, Route } from 'react-router-dom'
import Layout from './components/layout/Layout'
import TaxonomyBrowse from './pages/TaxonomyBrowse'
import Search from './pages/Search'
import ProteinDetail from './pages/ProteinDetail'
import ProteinAnalysisPage from './pages/ProteinAnalysisPage'
import AnalysisHubPage from './pages/AnalysisHubPage'
import ComparePage from './pages/ComparePage'
import MSAPage from './pages/MSAPage'
import Guide from './pages/Guide'
import DistributionAtlas from './pages/DistributionAtlas'
import Workspace from './pages/Workspace'
import Home from './pages/Home'
import About from './pages/About'
import Contact from './pages/Contact'

function App() {
  return (
    <BrowserRouter>
      <Routes>
        <Route path="/" element={<Layout />}>
          <Route index element={<Home />} />
          <Route path="search" element={<Search />} />
          <Route path="analysis" element={<AnalysisHubPage />} />
          <Route path="proteins/:id" element={<ProteinDetail />} />
          <Route path="proteins/:id/analysis" element={<ProteinAnalysisPage />} />
          <Route path="taxonomy" element={<TaxonomyBrowse />} />
          <Route path="compare" element={<ComparePage />} />
          <Route path="msa" element={<MSAPage />} />
          <Route path="guide" element={<Guide />} />
          <Route path="atlas" element={<DistributionAtlas />} />
          <Route path="about" element={<About />} />
          <Route path="contact" element={<Contact />} />
          <Route path="workspace" element={<Workspace />} />
        </Route>
      </Routes>
    </BrowserRouter>
  )
}

export default App
