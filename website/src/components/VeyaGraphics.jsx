/**
 * Custom VEYA brand mark, organic molecule artwork, and diagnostic strip SVGs.
 * Mirrors the Flutter app's CustomPainter visual language verbatim.
 */

export function VeyaLogo({ size = 34, showWordmark = true, light = false }) {
  return (
    <span style={{ display: 'inline-flex', alignItems: 'center', gap: size * 0.28 }}>
      <svg width={size} height={size} viewBox="0 0 48 48" fill="none" aria-hidden="true">
        <defs>
          <linearGradient id="veyaLogoBg" x1="0" y1="0" x2="48" y2="48" gradientUnits="userSpaceOnUse">
            <stop stopColor="#A78BCE" stopOpacity="0.24" />
            <stop offset="1" stopColor="#765B91" stopOpacity="0.14" />
          </linearGradient>
        </defs>
        <rect width="48" height="48" rx="14" fill="url(#veyaLogoBg)" />
        <path d="M12 14C13 30 24 37 24 37C21 23 12 14 12 14Z" fill={light ? '#C9B4E6' : '#765B91'} />
        <path d="M36 14C35 30 24 37 24 37C27 23 36 14 36 14Z" fill="#A78BCE" />
        <circle cx="24" cy="17.5" r="4" fill="#A7BFA9" />
      </svg>
      {showWordmark && (
        <span
          style={{
            fontFamily: 'var(--font-display)',
            fontWeight: 700,
            fontSize: size * 0.56,
            letterSpacing: '0.2em',
            color: light ? '#FFFFFF' : 'var(--charcoal)',
          }}
        >
          VEYA
        </span>
      )}
    </span>
  );
}

export function DiagnosticStripSvg({ intensity = 0.68, height = 166 }) {
  const width = (height * 58) / 166;
  return (
    <svg width={width + 24} height={height} viewBox="0 0 82 166" fill="none" aria-label="Compatible lateral-flow hormone test strip illustration">
      <rect x="2" y="2" width="54" height="162" rx="12" fill="#FFFFFF" stroke="#DDD5E8" strokeWidth="1.6" />
      <path d="M3 13C3 7.477 7.477 3 13 3H45C50.523 3 55 7.477 55 13V32H3V13Z" fill="#A78BCE" fillOpacity="0.22" />
      <rect x="13" y="48" width="32" height="58" rx="6" fill="#F6F2F9" stroke="#E5DDF0" />
      {/* Control (C) Line */}
      <rect x="17" y="65" width="24" height="4.5" rx="2.25" fill="#A46173" fillOpacity="0.9" />
      {/* Test (T) Line */}
      <rect x="17" y="85" width="24" height="4.5" rx="2.25" fill="#A46173" fillOpacity={0.18 + intensity * 0.72} />
      <rect x="11" y="124" width="36" height="32" rx="6" fill="#F4F0F8" />
      <text x="64" y="71" fill="#6F6A77" fontSize="11" fontWeight="700" fontFamily="Plus Jakarta Sans, sans-serif">
        C
      </text>
      <text x="64" y="91" fill="#6F6A77" fontSize="11" fontWeight="700" fontFamily="Plus Jakarta Sans, sans-serif">
        T
      </text>
    </svg>
  );
}

export function MoleculeArtwork({ variant = 'pcos' }) {
  const isPeri = variant === 'perimenopause';
  const c1 = isPeri ? '#D9A6B3' : '#A78BCE';
  const c2 = isPeri ? '#A78BCE' : '#765B91';
  const c3 = isPeri ? '#765B91' : '#A7BFA9';

  return (
    <svg viewBox="0 0 380 260" fill="none" style={{ width: '100%', maxWidth: 380 }} aria-hidden="true">
      <circle cx="105" cy="118" r="84" fill={c1} fillOpacity="0.17" />
      <circle cx="272" cy="134" r="76" fill={c3} fillOpacity="0.18" />
      <circle cx="194" cy="74" r="48" fill={c2} fillOpacity="0.12" />
      <ellipse cx="190" cy="132" rx="146" ry="74" stroke={c1} strokeOpacity="0.34" strokeWidth="1.4" />
      <ellipse cx="190" cy="132" rx="96" ry="102" stroke={c2} strokeOpacity="0.26" strokeWidth="1.3" />

      {/* Hexagonal molecular structure */}
      <polygon
        points="190,82 232,106 232,154 190,178 148,154 148,106"
        fill="#FFFFFF"
        fillOpacity="0.72"
        stroke={c2}
        strokeWidth="2"
      />
      <polygon
        points="265,68 294,85 294,119 265,136 236,119 236,85"
        fill="none"
        stroke={c2}
        strokeOpacity="0.58"
        strokeWidth="1.6"
      />
      <line x1="148" y1="154" x2="96" y2="174" stroke={c2} strokeOpacity="0.55" strokeWidth="1.8" />
      <line x1="148" y1="106" x2="112" y2="72" stroke={c2} strokeOpacity="0.55" strokeWidth="1.8" />

      {/* Accent Nodes */}
      {[
        [232, 106, c1, 8],
        [190, 178, c3, 7.5],
        [148, 106, c2, 6.5],
        [294, 85, c1, 6.5],
        [96, 174, c3, 9],
        [112, 72, c1, 6.5],
      ].map(([cx, cy, color, r], idx) => (
        <g key={idx}>
          <circle cx={cx} cy={cy} r={r + 5} fill={color} fillOpacity="0.22" />
          <circle cx={cx} cy={cy} r={r} fill={color} />
          <circle cx={cx} cy={cy} r={r * 0.36} fill="#FFFFFF" fillOpacity="0.88" />
        </g>
      ))}

      {/* Gentle rhythmic wave */}
      <path
        d="M24 218 C 92 190, 152 246, 218 218 S 314 192, 356 218"
        stroke={c1}
        strokeOpacity="0.48"
        strokeWidth="2"
        strokeLinecap="round"
      />
    </svg>
  );
}
