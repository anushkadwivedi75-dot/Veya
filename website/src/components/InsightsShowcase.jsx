import { useState } from 'react';
import { motion } from 'framer-motion';

const MARKER_DATA = {
  LH: {
    name: 'Luteinizing Hormone',
    unit: 'mIU/mL',
    color: '#765B91',
    note: 'Observation only: LH rises briefly before ovulation and can fluctuate day to day with cycle timing and hydration.',
    points: [
      { label: '19 Nov', value: 14.2 },
      { label: '03 Dec', value: 8.9 },
      { label: '11 Dec', value: 10.1 },
      { label: '18 Dec', value: 11.4 },
    ],
  },
  PdG: {
    name: 'Pregnanediol Glucuronide',
    unit: 'ug/mL',
    color: '#5A7A5D',
    note: 'Observation only: Urinary progesterone metabolite tracked over multiple days across the luteal window.',
    points: [
      { label: '22 Nov', value: 2.1 },
      { label: '01 Dec', value: 3.4 },
      { label: '08 Dec', value: 5.6 },
      { label: '16 Dec', value: 4.9 },
    ],
  },
  FSH: {
    name: 'Follicle-Stimulating Hormone',
    unit: 'mIU/mL',
    color: '#9C596B',
    note: 'Observation only: FSH fluctuates widely during perimenopause; one elevated entry does not confirm a diagnosis.',
    points: [
      { label: '24 Nov', value: 22.1 },
      { label: '04 Dec', value: 16.4 },
      { label: '10 Dec', value: 19.2 },
      { label: '14 Dec', value: 18.5 },
    ],
  },
  E3G: {
    name: 'Estrone-3-Glucuronide',
    unit: 'ng/mL',
    color: '#8B6EB8',
    note: 'Observation only: Urinary estrogen metabolite shown for longitudinal pattern demonstration.',
    points: [
      { label: '25 Nov', value: 52 },
      { label: '03 Dec', value: 74 },
      { label: '10 Dec', value: 58 },
      { label: '17 Dec', value: 64 },
    ],
  },
};

export function InsightsShowcase() {
  const [marker, setMarker] = useState('LH');
  const current = MARKER_DATA[marker];
  const values = current.points.map((p) => p.value);
  const min = Math.min(...values) * 0.72;
  const max = Math.max(...values) * 1.18;

  const width = 560;
  const height = 210;
  const padX = 40;
  const padY = 24;

  const coords = current.points.map((pt, i) => {
    const x = padX + (i * (width - padX * 2)) / (current.points.length - 1);
    const y =
      height -
      padY -
      ((pt.value - min) / (max - min || 1)) * (height - padY * 2);
    return { ...pt, x, y };
  });

  const linePath = coords
    .map((c, i) => `${i === 0 ? 'M' : 'L'} ${c.x} ${c.y}`)
    .join(' ');
  const areaPath = `${linePath} L ${coords[coords.length - 1].x} ${height - padY} L ${coords[0].x} ${height - padY} Z`;

  return (
    <div className="insights-shell">
      <div>
        <div style={{ display: 'flex', flexWrap: 'wrap', justifyContent: 'space-between', alignItems: 'center', gap: 12, marginBottom: 16 }}>
          <div className="marker-chips" style={{ marginBottom: 0 }}>
            {Object.keys(MARKER_DATA).map((m) => (
              <button
                key={m}
                type="button"
                className={`marker-chip ${marker === m ? 'active' : ''}`}
                onClick={() => setMarker(m)}
              >
                {m}
              </button>
            ))}
          </div>
          <span className="demo-pill">DEMO DATA · NON-DIAGNOSTIC</span>
        </div>

        <div className="chart-box">
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'baseline', marginBottom: 10 }}>
            <div>
              <div style={{ fontFamily: 'var(--font-display)', fontWeight: 700, fontSize: 17 }}>
                {current.name} ({marker})
              </div>
              <div style={{ fontSize: 12.5, color: 'var(--muted)' }}>Unit: {current.unit} · Simulated sample history</div>
            </div>
            <div style={{ fontFamily: 'var(--font-display)', fontWeight: 800, fontSize: 22, color: current.color }}>
              {current.points[current.points.length - 1].value}{' '}
              <span style={{ fontSize: 12, fontWeight: 600, color: 'var(--muted)' }}>{current.unit}</span>
            </div>
          </div>

          <svg viewBox={`0 0 ${width} ${height}`} style={{ width: '100%', height: 'auto' }} aria-label={`${marker} longitudinal demo chart`}>
            {[0.2, 0.5, 0.8].map((t) => (
              <line
                key={t}
                x1={padX}
                x2={width - padX}
                y1={padY + t * (height - padY * 2)}
                y2={padY + t * (height - padY * 2)}
                stroke="#E4DCEE"
                strokeDasharray="4 4"
              />
            ))}
            <motion.path
              key={`area-${marker}`}
              initial={{ opacity: 0 }}
              animate={{ opacity: 1 }}
              transition={{ duration: 0.45 }}
              d={areaPath}
              fill={current.color}
              fillOpacity="0.12"
            />
            <motion.path
              key={`line-${marker}`}
              initial={{ pathLength: 0 }}
              animate={{ pathLength: 1 }}
              transition={{ duration: 0.7, ease: 'easeOut' }}
              d={linePath}
              fill="none"
              stroke={current.color}
              strokeWidth="3.2"
              strokeLinecap="round"
              strokeLinejoin="round"
            />
            {coords.map((pt) => (
              <g key={pt.label}>
                <circle cx={pt.x} cy={pt.y} r="6" fill="#FFFFFF" stroke={current.color} strokeWidth="2.8" />
                <text
                  x={pt.x}
                  y={height - 4}
                  textAnchor="middle"
                  fill="#6F6A77"
                  fontSize="11.5"
                  fontFamily="DM Sans, sans-serif"
                >
                  {pt.label}
                </text>
              </g>
            ))}
          </svg>

          <p style={{ margin: '10px 4px 0', fontSize: 12.5, color: 'var(--muted)' }}>{current.note}</p>
        </div>
      </div>

      <div className="timeline-feed">
        <div style={{ fontFamily: 'var(--font-display)', fontWeight: 700, fontSize: 16, marginBottom: 4 }}>
          Unified Health Timeline
        </div>
        {[
          { color: '#765B91', title: 'LH · 11.4 mIU/mL (Demo)', meta: 'PCOS-related strip · 18 Dec' },
          { color: '#5A7A5D', title: 'Fatigue / low afternoon energy', meta: 'Symptom journal · Severity 3/5' },
          { color: '#9C596B', title: 'Sample Hormone Lab Panel (PDF)', meta: '2 fields flagged for review · 23 Nov' },
          { color: '#A78BCE', title: 'Gynecologist Consultation Note', meta: 'Follow-up questions prepared · 29 Nov' },
        ].map((item) => (
          <div className="timeline-entry" key={item.title}>
            <span className="tl-dot" style={{ background: item.color }} />
            <div>
              <h4>{item.title}</h4>
              <p>{item.meta}</p>
            </div>
          </div>
        ))}
      </div>
    </div>
  );
}
