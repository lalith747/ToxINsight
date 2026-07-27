import {
  Radar, RadarChart, PolarGrid, PolarAngleAxis, PolarRadiusAxis,
  ResponsiveContainer, Tooltip
} from 'recharts';

interface PropertyRadarChartProps {
  p1: any;
  p2: any;
}

/**
 * Dynamic normalization: scale each property so the shapes fill the chart.
 * For each axis, we take the two values, find min/max, add 30% padding,
 * and scale both into 0.15–1.0 range so nothing sits at the dead center.
 */
function dynamicNormalize(v1: number | null, v2: number | null): [number, number] {
  const a = v1 ?? 0;
  const b = v2 ?? 0;

  if (a === 0 && b === 0) return [0.15, 0.15];

  const minVal = Math.min(a, b);
  const maxVal = Math.max(a, b);

  // If both values are the same, show them both at 0.7
  if (maxVal === minVal) return [0.7, 0.7];

  const range = maxVal - minVal;
  const padded_min = minVal - range * 0.3;
  const padded_max = maxVal + range * 0.3;
  const padded_range = padded_max - padded_min;

  // Map into 0.15 .. 1.0 so even the smaller value is visible
  const scale = (v: number) => 0.15 + ((v - padded_min) / padded_range) * 0.85;

  return [scale(a), scale(b)];
}

const fmt = (val: number | null | undefined, decimals = 2) =>
  val != null ? val.toFixed(decimals) : 'N/A';

const P1_COLOR = '#ef4444'; // Bright Red
const P2_COLOR = '#eab308'; // Bright Yellow

export default function PropertyRadarChart({ p1, p2 }: PropertyRadarChartProps) {
  const [massA, massB] = dynamicNormalize(p1.mass, p2.mass);
  const [piA, piB] = dynamicNormalize(p1.isoelectric_point, p2.isoelectric_point);
  const [gravyA, gravyB] = dynamicNormalize(p1.hydrophobicity_gravy, p2.hydrophobicity_gravy);
  const [aliA, aliB] = dynamicNormalize(p1.aliphatic_index, p2.aliphatic_index);
  const [instA, instB] = dynamicNormalize(p1.instability_index, p2.instability_index);
  const [chargeA, chargeB] = dynamicNormalize(p1.charge_at_ph7, p2.charge_at_ph7);

  const data = [
    { subject: 'Mass (kDa)', A: massA, B: massB, rawA: p1.mass != null ? (p1.mass / 1000).toFixed(1) + ' kDa' : 'N/A', rawB: p2.mass != null ? (p2.mass / 1000).toFixed(1) + ' kDa' : 'N/A' },
    { subject: 'Isoelectric Pt', A: piA, B: piB, rawA: fmt(p1.isoelectric_point), rawB: fmt(p2.isoelectric_point) },
    { subject: 'GRAVY', A: gravyA, B: gravyB, rawA: fmt(p1.hydrophobicity_gravy, 3), rawB: fmt(p2.hydrophobicity_gravy, 3) },
    { subject: 'Aliphatic Index', A: aliA, B: aliB, rawA: fmt(p1.aliphatic_index, 1), rawB: fmt(p2.aliphatic_index, 1) },
    { subject: 'Instability', A: instA, B: instB, rawA: fmt(p1.instability_index, 1), rawB: fmt(p2.instability_index, 1) },
    { subject: 'Net Charge', A: chargeA, B: chargeB, rawA: fmt(p1.charge_at_ph7, 2), rawB: fmt(p2.charge_at_ph7, 2) },
  ];

  const p1Short = p1.name?.split(' ').slice(0, 3).join(' ') || p1.uniprot_id;
  const p2Short = p2.name?.split(' ').slice(0, 3).join(' ') || p2.uniprot_id;

  const CustomTooltip = ({ active, payload }: any) => {
    if (!active || !payload?.length) return null;
    const d = payload[0].payload;
    return (
      <div className="bg-gray-900 border border-gray-700 shadow-2xl p-3 text-sm min-w-[180px] z-50 rounded text-gray-200">
        <p className="font-bold text-white mb-2 border-b border-gray-700 pb-1">{d.subject}</p>
        <div className="flex items-center gap-2 mb-1">
          <span className="inline-block w-3 h-3 rounded-full flex-shrink-0" style={{ background: P1_COLOR }} />
          <span className="truncate text-gray-300">{p1Short}</span>
          <span className="font-mono font-bold ml-auto text-white">{d.rawA}</span>
        </div>
        <div className="flex items-center gap-2">
          <span className="inline-block w-3 h-3 rounded-full flex-shrink-0" style={{ background: P2_COLOR }} />
          <span className="truncate text-gray-300">{p2Short}</span>
          <span className="font-mono font-bold ml-auto text-white">{d.rawB}</span>
        </div>
      </div>
    );
  };

  return (
    <div className="w-full flex flex-col">
      {/* Chart container with dark background matching reference */}
      <div className="bg-[#111827] rounded-lg p-6 w-full flex flex-col items-center border border-gray-800 shadow-inner">
        {/* Legend */}
        <div className="flex justify-center gap-10 mb-4 w-full">
          <div className="flex items-center gap-3">
            <span className="inline-block w-4 h-4 rounded-full" style={{ background: P1_COLOR }} />
            <span className="text-base font-semibold text-gray-200 truncate max-w-[300px]">{p1.name}</span>
          </div>
          <div className="flex items-center gap-3">
            <span className="inline-block w-4 h-4 rounded-full" style={{ background: P2_COLOR }} />
            <span className="text-base font-semibold text-gray-200 truncate max-w-[300px]">{p2.name}</span>
          </div>
        </div>

        {/* Chart — large */}
        <div style={{ width: '100%', height: 600 }}>
          <ResponsiveContainer width="100%" height="100%">
            <RadarChart cx="50%" cy="50%" outerRadius="75%" data={data}>
              <PolarGrid gridType="polygon" stroke="#4b5563" strokeWidth={2.5} />
              <PolarAngleAxis
                dataKey="subject"
                tick={{ fill: '#f3f4f6', fontSize: 16, fontWeight: 600 }}
                tickLine={false}
              />
              <PolarRadiusAxis domain={[0, 1]} tick={false} axisLine={false} />
              <Radar
                name={p1Short}
                dataKey="A"
                stroke={P1_COLOR}
                fill={P1_COLOR}
                fillOpacity={0}
                strokeWidth={3}
                dot={{ r: 6, fill: P1_COLOR, strokeWidth: 0 }}
                activeDot={{ r: 8, fill: P1_COLOR, strokeWidth: 0 }}
              />
              <Radar
                name={p2Short}
                dataKey="B"
                stroke={P2_COLOR}
                fill={P2_COLOR}
                fillOpacity={0}
                strokeWidth={3}
                dot={{ r: 6, fill: P2_COLOR, strokeWidth: 0 }}
                activeDot={{ r: 8, fill: P2_COLOR, strokeWidth: 0 }}
              />
              <Tooltip content={<CustomTooltip />} cursor={{ stroke: 'rgba(255,255,255,0.1)', strokeWidth: 2 }} />
            </RadarChart>
          </ResponsiveContainer>
        </div>
      </div>

      {/* Raw value comparison table */}
      <div className="mt-4 border border-gray-200 overflow-hidden">
        <table className="w-full text-sm text-left border-collapse">
          <thead>
            <tr className="bg-gray-50 border-b border-gray-200">
              <th className="px-3 py-2 font-bold text-gray-600 text-xs uppercase tracking-wide">Property</th>
              <th className="px-3 py-2 font-bold text-xs uppercase tracking-wide" style={{ color: P1_COLOR }}>{p1Short}</th>
              <th className="px-3 py-2 font-bold text-xs uppercase tracking-wide" style={{ color: P2_COLOR }}>{p2Short}</th>
            </tr>
          </thead>
          <tbody>
            {data.map((row, i) => (
              <tr key={row.subject} className={i % 2 === 0 ? 'bg-white' : 'bg-gray-50'}>
                <td className="px-3 py-2 font-semibold text-gray-700 text-xs">{row.subject}</td>
                <td className="px-3 py-2 font-mono text-gray-800">{row.rawA}</td>
                <td className="px-3 py-2 font-mono text-gray-800">{row.rawB}</td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  );
}
