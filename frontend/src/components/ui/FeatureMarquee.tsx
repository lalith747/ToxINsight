const DEFAULT_ITEMS = [
  'Structure Prediction',
  'Sequence–Structure Integration',
  'Structural Motifs',
  'Binding Pockets',
  'STRING Interactions',
  'Physicochemical Profiling',
  'MSA',
  'Taxonomy Browser',
  '3D Superimposition',
];

interface FeatureMarqueeProps {
  items?: string[];
  /** Full-cycle duration in seconds. Default: 30 */
  speed?: number;
}

export default function FeatureMarquee({
  items = DEFAULT_ITEMS,
  speed = 30,
}: FeatureMarqueeProps) {
  // Duplicate the list so the second copy is already in position when the
  // first scrolls fully off — gives a perfectly seamless infinite loop.
  const doubled = [...items, ...items];

  return (
    <>
      <style>{`
        @keyframes marquee-scroll {
          from { transform: translateX(0); }
          to   { transform: translateX(-50%); }
        }
        .marquee-track {
          animation: marquee-scroll ${speed}s linear infinite;
        }
        .marquee-track:hover {
          animation-play-state: paused;
        }
      `}</style>

      {/* Outer container — overflow:hidden keeps scroll internal, no page scrollbar */}
      <div
        className="w-full overflow-hidden bg-[var(--color-primary)]"
        style={{ paddingTop: '0.875rem', paddingBottom: '0.875rem' }}
        aria-hidden="true"
      >
        {/* Inner track — one wide flex row, animated */}
        <div className="marquee-track flex items-center whitespace-nowrap w-max">
          {doubled.map((label, idx) => (
            <span key={idx} className="flex items-center">
              <span
                className="text-white font-semibold tracking-widest uppercase"
                style={{ padding: '0 1.75rem', fontSize: '0.8rem', letterSpacing: '0.1em' }}
              >
                {label}
              </span>
              <span
                className="text-white select-none"
                style={{ opacity: 0.3, fontSize: '0.9rem' }}
              >
                ◆
              </span>
            </span>
          ))}
        </div>
      </div>
    </>
  );
}
