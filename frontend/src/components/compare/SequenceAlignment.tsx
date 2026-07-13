

interface SequenceAlignmentProps {
  seq1: string;
  seq2: string;
  match: string;
  name1: string;
  name2: string;
}

export default function SequenceAlignment({ seq1, seq2, match, name1, name2 }: SequenceAlignmentProps) {
  // We want to chunk the alignment into blocks of say, 60 characters
  const CHUNK_SIZE = 60;
  
  const chunks = [];
  for (let i = 0; i < seq1.length; i += CHUNK_SIZE) {
    chunks.push({
      s1: seq1.substring(i, i + CHUNK_SIZE),
      s2: seq2.substring(i, i + CHUNK_SIZE),
      m: match.substring(i, i + CHUNK_SIZE),
      start: i + 1,
    });
  }

  return (
    <div className="font-mono text-sm bg-gray-50 p-4 border border-gray-300 overflow-x-auto whitespace-pre">
      {chunks.map((chunk, idx) => (
        <div key={idx} className="mb-6 last:mb-0">
          <div className="flex">
            <span className="w-24 shrink-0 text-gray-500 truncate pr-2">{name1}</span>
            <span className="text-gray-800 tracking-[0.1em]">{chunk.s1}</span>
          </div>
          <div className="flex">
            <span className="w-24 shrink-0"></span>
            <span className="text-blue-500 font-bold tracking-[0.1em]">{chunk.m}</span>
          </div>
          <div className="flex">
            <span className="w-24 shrink-0 text-gray-500 truncate pr-2">{name2}</span>
            <span className="text-gray-800 tracking-[0.1em]">{chunk.s2}</span>
          </div>
        </div>
      ))}
    </div>
  );
}
