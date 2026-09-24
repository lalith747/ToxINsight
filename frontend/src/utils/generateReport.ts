import jsPDF from 'jspdf';

// ─── Types ────────────────────────────────────────────────────────────────────
interface ProteinForReport {
  uniprot_id: string;
  name: string;
  length: number;
  reviewed: boolean;
  sequence?: string;
  function?: string;
  species: { scientific_name: string; common_name?: string; taxonomic_family?: string };
  family: { name: string; code?: string };
  properties?: {
    molecular_weight?: number;
    isoelectric_point?: number;
    gravy?: number;
    instability_index?: number;
    charge_at_ph7?: number;
    aromaticity?: number;
  } | null;
  structures?: Array<{
    source: string;
    pdb_id?: string;
    resolution?: number;
    method?: string;
    plddt_score?: number;
  }>;
  go_terms?: Array<{ go_id: string; term: string; category?: string }>;
  references?: Array<{ title?: string; authors?: string; journal?: string; year?: number; doi?: string; pubmed_id?: string }>;
}

// ─── Layout constants ─────────────────────────────────────────────────────────
const MARGIN = 18;
const PAGE_W = 210;
const CONTENT_W = PAGE_W - MARGIN * 2;
const LINE_H = 6;

// ─── Helpers ──────────────────────────────────────────────────────────────────

function fmt(val: number | null | undefined, decimals = 2): string {
  return val != null ? val.toFixed(decimals) : 'N/A';
}

function truncate(str: string, max: number): string {
  if (!str) return '';
  return str.length > max ? str.slice(0, max) + '…' : str;
}

// Wraps and prints text, returns new Y position
function printWrapped(
  doc: jsPDF,
  text: string,
  x: number,
  y: number,
  maxWidth: number,
  lineHeight = LINE_H
): number {
  const lines = doc.splitTextToSize(text, maxWidth) as string[];
  lines.forEach((line: string) => {
    doc.text(line, x, y);
    y += lineHeight;
  });
  return y;
}

// Prints a section heading, returns new Y
function sectionHeading(doc: jsPDF, title: string, y: number): number {
  doc.setFillColor(26, 39, 68); // navy #1a2744
  doc.rect(MARGIN, y, CONTENT_W, 7, 'F');
  doc.setFont('helvetica', 'bold');
  doc.setFontSize(9);
  doc.setTextColor(255, 255, 255);
  doc.text(title.toUpperCase(), MARGIN + 3, y + 5);
  doc.setTextColor(30, 30, 30);
  return y + 11;
}

// Key-value row
function kvRow(
  doc: jsPDF,
  label: string,
  value: string,
  x: number,
  y: number,
  labelWidth = 42
): number {
  doc.setFont('helvetica', 'bold');
  doc.setFontSize(8);
  doc.setTextColor(80, 80, 80);
  doc.text(label, x, y);
  doc.setFont('helvetica', 'normal');
  doc.setTextColor(30, 30, 30);
  const wrapped = doc.splitTextToSize(value, CONTENT_W - labelWidth) as string[];
  wrapped.forEach((line: string, i: number) => {
    doc.text(line, x + labelWidth, y + i * LINE_H);
  });
  return y + wrapped.length * LINE_H + 1;
}

// ─── Main export function ─────────────────────────────────────────────────────
export function generateProteinReport(protein: ProteinForReport): void {
  const doc = new jsPDF({ unit: 'mm', format: 'a4' });
  let y = MARGIN;

  // ── Header bar ─────────────────────────────────────────────────────────────
  doc.setFillColor(26, 39, 68);
  doc.rect(0, 0, PAGE_W, 22, 'F');

  doc.setFont('helvetica', 'bold');
  doc.setFontSize(14);
  doc.setTextColor(255, 255, 255);
  doc.text('ToxINsight', MARGIN, 10);

  doc.setFont('helvetica', 'normal');
  doc.setFontSize(8);
  doc.setTextColor(180, 200, 230);
  doc.text('Snake Venom Toxin Database  ·  toxinsight.in', MARGIN, 16);

  const dateStr = new Date().toLocaleDateString('en-GB', { year: 'numeric', month: 'long', day: 'numeric' });
  doc.text(`Generated: ${dateStr}`, PAGE_W - MARGIN, 16, { align: 'right' });

  y = 30;

  // ── Protein title block ────────────────────────────────────────────────────
  doc.setFont('helvetica', 'bold');
  doc.setFontSize(13);
  doc.setTextColor(26, 39, 68);
  y = printWrapped(doc, protein.name, MARGIN, y, CONTENT_W, 7);
  y += 2;

  doc.setFont('helvetica', 'normal');
  doc.setFontSize(9);
  doc.setTextColor(80, 80, 80);
  doc.text(`UniProt Accession: ${protein.uniprot_id}  ·  ${protein.reviewed ? 'Swiss-Prot (Reviewed)' : 'TrEMBL (Unreviewed)'}`, MARGIN, y);
  y += 8;

  // ── 1. Identification ──────────────────────────────────────────────────────
  y = sectionHeading(doc, '1. Protein Identification', y);

  y = kvRow(doc, 'Protein Name', protein.name, MARGIN, y);
  y = kvRow(doc, 'UniProt ID', protein.uniprot_id, MARGIN, y);
  y = kvRow(doc, 'Accession Status', protein.reviewed ? 'Swiss-Prot (Manually reviewed)' : 'TrEMBL (Computationally annotated)', MARGIN, y);
  y = kvRow(doc, 'Species', `${protein.species.scientific_name}${protein.species.common_name ? ` (${protein.species.common_name})` : ''}`, MARGIN, y);
  y = kvRow(doc, 'Taxonomic Family', protein.species.taxonomic_family ?? 'N/A', MARGIN, y);
  y = kvRow(doc, 'Toxin Family', `${protein.family.name}${protein.family.code ? ` [${protein.family.code}]` : ''}`, MARGIN, y);
  y = kvRow(doc, 'Sequence Length', `${protein.length} amino acids`, MARGIN, y);
  y += 4;

  // ── 2. Function ─────────────────────────────────────────────────────────────
  if (protein.function) {
    y = sectionHeading(doc, '2. Functional Description', y);
    doc.setFont('helvetica', 'normal');
    doc.setFontSize(8.5);
    doc.setTextColor(30, 30, 30);
    y = printWrapped(doc, protein.function, MARGIN, y, CONTENT_W, LINE_H);
    y += 4;
  }

  // ── 3. Physicochemical Properties ──────────────────────────────────────────
  if (protein.properties) {
    y = sectionHeading(doc, '3. Physicochemical Properties', y);

    const props = [
      ['Molecular Weight', `${fmt(protein.properties.molecular_weight, 0)} Da`],
      ['Isoelectric Point (pI)', fmt(protein.properties.isoelectric_point)],
      ['GRAVY Index', fmt(protein.properties.gravy)],
      ['Instability Index', `${fmt(protein.properties.instability_index)} (${(protein.properties.instability_index ?? 0) > 40 ? 'Unstable' : 'Stable'})`],
      ['Net Charge at pH 7', fmt(protein.properties.charge_at_ph7)],
      ['Aromaticity', fmt(protein.properties.aromaticity)],
    ];

    // Two-column layout
    const colW = CONTENT_W / 2 - 4;
    props.forEach(([label, val], i) => {
      const col = i % 2;
      const row = Math.floor(i / 2);
      const px = MARGIN + col * (colW + 8);
      const py = y + row * (LINE_H + 1);
      doc.setFont('helvetica', 'bold');
      doc.setFontSize(7.5);
      doc.setTextColor(80, 80, 80);
      doc.text(label + ':', px, py);
      doc.setFont('helvetica', 'normal');
      doc.setTextColor(30, 30, 30);
      doc.text(val, px + 38, py);
    });
    y += Math.ceil(props.length / 2) * (LINE_H + 1) + 6;
  }

  // ── 4. 3D Structures ───────────────────────────────────────────────────────
  if (protein.structures && protein.structures.length > 0) {
    y = sectionHeading(doc, '4. Three-Dimensional Structures', y);

    protein.structures.slice(0, 6).forEach(s => {
      const sourceLabel = s.source?.toLowerCase().includes('alphafold') ? 'AlphaFold (Predicted)' : 'Experimental (PDB)';
      let detail = sourceLabel;
      if (s.pdb_id) detail += `  ·  PDB: ${s.pdb_id}`;
      if (s.resolution) detail += `  ·  Resolution: ${s.resolution.toFixed(2)} Å`;
      if (s.method) detail += `  ·  Method: ${s.method}`;
      if (s.plddt_score != null) detail += `  ·  pLDDT: ${s.plddt_score.toFixed(1)}`;

      doc.setFont('helvetica', 'normal');
      doc.setFontSize(8);
      doc.setTextColor(30, 30, 30);
      doc.text('•  ' + detail, MARGIN + 2, y);
      y += LINE_H;
    });
    y += 4;
  }

  // ── 5. GO Terms ────────────────────────────────────────────────────────────
  if (protein.go_terms && protein.go_terms.length > 0) {
    // Check if we need a new page
    if (y > 240) { doc.addPage(); y = MARGIN; }

    y = sectionHeading(doc, '5. Gene Ontology Annotations', y);

    const categories = ['Molecular Function', 'Biological Process', 'Cellular Component'];
    categories.forEach(cat => {
      const terms = protein.go_terms!.filter(t => t.category === cat);
      if (terms.length === 0) return;

      doc.setFont('helvetica', 'bold');
      doc.setFontSize(8);
      doc.setTextColor(60, 60, 120);
      doc.text(cat, MARGIN, y);
      y += LINE_H;

      terms.slice(0, 8).forEach(t => {
        doc.setFont('helvetica', 'normal');
        doc.setFontSize(7.5);
        doc.setTextColor(30, 30, 30);
        doc.text(`• ${t.go_id}  ${truncate(t.term, 80)}`, MARGIN + 3, y);
        y += LINE_H - 0.5;
      });
      y += 2;
    });
    y += 2;
  }

  // ── 6. Literature ──────────────────────────────────────────────────────────
  if (protein.references && protein.references.length > 0) {
    if (y > 230) { doc.addPage(); y = MARGIN; }
    y = sectionHeading(doc, '6. Selected Literature References', y);

    protein.references.slice(0, 8).forEach((ref, idx) => {
      doc.setFont('helvetica', 'bold');
      doc.setFontSize(7.5);
      doc.setTextColor(30, 30, 30);
      const num = `[${idx + 1}]`;
      doc.text(num, MARGIN, y);

      doc.setFont('helvetica', 'normal');
      const title = truncate(ref.title ?? 'Untitled', 100);
      const meta = [ref.authors ? truncate(ref.authors, 60) : null, ref.journal, ref.year].filter(Boolean).join('. ');
      const id = ref.doi ? `DOI: ${ref.doi}` : ref.pubmed_id ? `PMID: ${ref.pubmed_id}` : '';

      doc.setTextColor(30, 30, 30);
      y = printWrapped(doc, title, MARGIN + 8, y, CONTENT_W - 8, LINE_H - 0.5);
      if (meta) {
        doc.setTextColor(100, 100, 100);
        doc.text(meta, MARGIN + 8, y);
        y += LINE_H - 0.5;
      }
      if (id) {
        doc.setTextColor(26, 39, 120);
        doc.text(id, MARGIN + 8, y);
        y += LINE_H - 0.5;
      }
      y += 2;

      if (y > 265) { doc.addPage(); y = MARGIN; }
    });
  }

  // ── Footer on every page ───────────────────────────────────────────────────
  const pageCount = doc.getNumberOfPages();
  for (let i = 1; i <= pageCount; i++) {
    doc.setPage(i);
    doc.setFont('helvetica', 'normal');
    doc.setFontSize(7);
    doc.setTextColor(150, 150, 150);
    doc.text(`ToxINsight — toxinsight.in  ·  ${protein.uniprot_id}: ${truncate(protein.name, 50)}`, MARGIN, 293);
    doc.text(`Page ${i} of ${pageCount}`, PAGE_W - MARGIN, 293, { align: 'right' });
    doc.setDrawColor(200, 200, 200);
    doc.line(MARGIN, 290, PAGE_W - MARGIN, 290);
  }

  doc.save(`${protein.uniprot_id}_ToxINsight_Report.pdf`);
}
