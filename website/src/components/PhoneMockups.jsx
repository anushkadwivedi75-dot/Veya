import {
  Camera,
  CheckCircle2,
  FileText,
  BookOpen,
  Edit3,
  LineChart,
  ShieldCheck,
} from 'lucide-react';
import { motion } from 'framer-motion';
import { DiagnosticStripSvg } from './VeyaGraphics.jsx';

/**
 * Reusable smartphone mockup reflecting the real VEYA Flutter application screens.
 */
export function PhoneMockup({ screen = 'home' }) {
  return (
    <div className="phone-frame" role="img" aria-label={`VEYA app preview: ${screen} screen`}>
      <div className="phone-notch" />
      <div className="phone-screen">
        {screen === 'home' && <HomeScreenMock />}
        {screen === 'scanner' && <ScannerScreenMock />}
        {screen === 'quality' && <QualityScreenMock />}
        {screen === 'result' && <ResultScreenMock />}
        {screen === 'insights' && <InsightsScreenMock />}
        {screen === 'passport' && <PassportScreenMock />}
        <div className="app-bottom-nav">
          <span className={screen === 'home' ? 'active' : ''}>Home</span>
          <span className={['scanner', 'quality', 'result'].includes(screen) ? 'active' : ''}>Test</span>
          <span className={screen === 'insights' ? 'active' : ''}>Insights</span>
          <span>Learn</span>
          <span className={screen === 'passport' ? 'active' : ''}>Health</span>
        </div>
      </div>
    </div>
  );
}

function HomeScreenMock() {
  return (
    <>
      <div className="app-header">
        <div>
          <div className="app-date">Mon, 21 Dec</div>
          <div className="app-greeting">Good evening, Ananya</div>
        </div>
        <div className="app-avatar">AS</div>
      </div>

      <div className="app-card app-hero-card">
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 8 }}>
          <span style={{ fontSize: 11, fontWeight: 700, fontFamily: 'var(--font-display)' }}>Health Overview</span>
          <span className="demo-pill">DEMO DATA</span>
        </div>
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', gap: 8 }}>
          <div>
            <div style={{ fontFamily: 'var(--font-display)', fontSize: 18, fontWeight: 700, color: 'var(--plum)' }}>
              LH · 11.4
            </div>
            <div style={{ fontSize: 10, color: 'var(--muted)' }}>mIU/mL · PCOS-related</div>
            <div style={{ fontSize: 9.5, color: 'var(--muted)', marginTop: 4 }}>Recorded 3 days ago</div>
          </div>
          <DiagnosticStripSvg height={68} intensity={0.62} />
        </div>
      </div>

      <div style={{ fontSize: 11, fontWeight: 700, fontFamily: 'var(--font-display)', margin: '4px 2px 7px' }}>
        Quick Actions
      </div>
      <div className="app-mini-grid">
        {[
          { label: 'Scan a Test', sub: 'Strip camera', bg: '#F2ECF9', color: '#765B91', Icon: Camera },
          { label: 'Add Record', sub: 'PDF or photo', bg: '#F9EFF2', color: '#9C596B', Icon: FileText },
          { label: 'Log Symptoms', sub: 'Daily check-in', bg: '#EBE4F2', color: '#6E5487', Icon: Edit3 },
          { label: 'Library', sub: 'Hormone guides', bg: '#EDF4EE', color: '#5A7A5D', Icon: BookOpen },
        ].map(({ label, sub, bg, color, Icon }) => (
          <div className="app-action-tile" key={label}>
            <div className="app-action-dot" style={{ background: bg, color }}>
              <Icon size={13} />
            </div>
            <div className="app-action-title">{label}</div>
            <div className="app-action-sub">{sub}</div>
          </div>
        ))}
      </div>

      <div className="app-card" style={{ background: '#EDF4EE', borderColor: 'rgba(90,122,93,0.18)', padding: '10px 12px' }}>
        <div style={{ fontSize: 10.5, fontWeight: 700, fontFamily: 'var(--font-display)', color: '#3E5941' }}>
          Ask Veya Assist
        </div>
        <div style={{ fontSize: 9.5, color: '#526B54', marginTop: 2 }}>
          Textbook hormone guides in English, Hindi &amp; Marathi.
        </div>
      </div>
    </>
  );
}

function ScannerScreenMock() {
  return (
    <>
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 10 }}>
        <span style={{ fontSize: 13, fontWeight: 700, fontFamily: 'var(--font-display)' }}>Smart Strip Scanner</span>
        <span className="demo-pill">DEMO</span>
      </div>
      <div
        style={{
          flex: 1,
          borderRadius: 20,
          background: 'linear-gradient(180deg, #211B2B 0%, #322742 100%)',
          position: 'relative',
          display: 'grid',
          placeItems: 'center',
          minHeight: 290,
          overflow: 'hidden',
          marginBottom: 12,
        }}
      >
        <div
          style={{
            width: 112,
            height: 214,
            borderRadius: 18,
            border: '2px solid rgba(167,139,206,0.9)',
            display: 'grid',
            placeItems: 'center',
            position: 'relative',
          }}
        >
          <DiagnosticStripSvg height={164} intensity={0.55} />
          <motion.div
            animate={{ y: [-76, 76, -76] }}
            transition={{ duration: 3.2, repeat: Infinity, ease: 'easeInOut' }}
            style={{
              position: 'absolute',
              left: 8,
              right: 8,
              height: 2.5,
              borderRadius: 2,
              background: 'linear-gradient(90deg, transparent, #A7BFA9, transparent)',
            }}
          />
        </div>
        <div
          style={{
            position: 'absolute',
            top: 12,
            fontSize: 9.5,
            fontWeight: 600,
            color: '#fff',
            background: 'rgba(0,0,0,0.45)',
            padding: '4px 10px',
            borderRadius: 99,
          }}
        >
          Align C &amp; T lines inside frame
        </div>
      </div>
      <div
        style={{
          background: 'var(--plum)',
          color: '#fff',
          textAlign: 'center',
          borderRadius: 14,
          padding: '10px 0',
          fontSize: 12,
          fontWeight: 600,
          fontFamily: 'var(--font-display)',
          marginBottom: 10,
        }}
      >
        Capture strip
      </div>
    </>
  );
}

function QualityScreenMock() {
  return (
    <>
      <div style={{ fontSize: 13, fontWeight: 700, fontFamily: 'var(--font-display)', marginBottom: 10 }}>
        Image Quality Check
      </div>
      <div className="app-card" style={{ textAlign: 'center', background: '#262033', padding: '24px 0' }}>
        <div style={{ display: 'inline-block' }}>
          <DiagnosticStripSvg height={138} intensity={0.68} />
        </div>
      </div>
      <div className="app-card">
        <div style={{ display: 'flex', alignItems: 'center', gap: 6, marginBottom: 8 }}>
          <CheckCircle2 size={16} color="#5A7A5D" />
          <span style={{ fontSize: 12.5, fontWeight: 700, fontFamily: 'var(--font-display)' }}>Quality Score: 91%</span>
        </div>
        {[
          ['Resolution', '1080×1440 px'],
          ['Lighting balance', 'Even daylight'],
          ['Edge contrast', 'Clear separation'],
        ].map(([k, v]) => (
          <div key={k} style={{ display: 'flex', justifyContent: 'space-between', fontSize: 10.5, padding: '5px 0', borderTop: '1px solid var(--border)' }}>
            <span style={{ fontWeight: 600 }}>{k}</span>
            <span style={{ color: 'var(--muted)' }}>{v}</span>
          </div>
        ))}
      </div>
    </>
  );
}

function ResultScreenMock() {
  return (
    <>
      <div style={{ fontSize: 13, fontWeight: 700, fontFamily: 'var(--font-display)', marginBottom: 10 }}>
        Recorded Result
      </div>
      <div className="app-card app-hero-card">
        <div style={{ display: 'flex', justifyContent: 'space-between', marginBottom: 12 }}>
          <span style={{ fontSize: 9.5, fontWeight: 700, padding: '3px 8px', borderRadius: 99, background: '#EDF4EE', color: '#5A7A5D' }}>
            PCOS-Related
          </span>
          <span className="demo-pill">DEMO DATA</span>
        </div>
        <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'center', gap: 16 }}>
          <DiagnosticStripSvg height={116} intensity={0.66} />
          <div>
            <div style={{ fontSize: 10, color: 'var(--muted)', fontWeight: 700 }}>LH</div>
            <div style={{ fontFamily: 'var(--font-display)', fontSize: 22, fontWeight: 800, color: 'var(--plum)' }}>
              11.4
            </div>
            <div style={{ fontSize: 10, color: 'var(--muted)' }}>mIU/mL</div>
            <div style={{ fontSize: 10.5, fontWeight: 700, marginTop: 6 }}>Moderate (Demo)</div>
          </div>
        </div>
      </div>
      <div className="app-card">
        <div style={{ fontSize: 11, fontWeight: 700, fontFamily: 'var(--font-display)', marginBottom: 4 }}>
          Limitations &amp; context
        </div>
        <div style={{ fontSize: 10, color: 'var(--muted)', lineHeight: 1.45 }}>
          A single urine strip does not diagnose PCOS or perimenopause. Discuss longitudinal patterns with your clinician.
        </div>
      </div>
    </>
  );
}

function InsightsScreenMock() {
  return (
    <>
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 10 }}>
        <span style={{ fontSize: 13, fontWeight: 700, fontFamily: 'var(--font-display)' }}>Hormone Insights</span>
        <LineChart size={15} color="#765B91" />
      </div>
      <div className="app-card">
        <div style={{ display: 'flex', justifyContent: 'space-between', marginBottom: 8 }}>
          <span style={{ fontSize: 11, fontWeight: 700 }}>FSH Trend</span>
          <span className="demo-pill">DEMO</span>
        </div>
        <svg viewBox="0 0 210 92" style={{ width: '100%' }}>
          <defs>
            <linearGradient id="miniArea" x1="0" y1="0" x2="0" y2="1">
              <stop stopColor="#A78BCE" stopOpacity="0.32" />
              <stop offset="1" stopColor="#A78BCE" stopOpacity="0.02" />
            </linearGradient>
          </defs>
          <path d="M8 68 C 48 54, 78 24, 114 42 S 170 28, 202 36 L 202 86 L 8 86 Z" fill="url(#miniArea)" />
          <path d="M8 68 C 48 54, 78 24, 114 42 S 170 28, 202 36" fill="none" stroke="#765B91" strokeWidth="2.8" strokeLinecap="round" />
          {[
            [8, 68],
            [72, 34],
            [136, 40],
            [202, 36],
          ].map(([cx, cy], i) => (
            <circle key={i} cx={cx} cy={cy} r="4.2" fill="#fff" stroke="#765B91" strokeWidth="2.2" />
          ))}
        </svg>
      </div>
      <div className="app-card">
        <div style={{ fontSize: 10.5, fontWeight: 700, fontFamily: 'var(--font-display)', marginBottom: 3 }}>
          Contextual observation
        </div>
        <div style={{ fontSize: 9.8, color: 'var(--muted)', lineHeight: 1.45 }}>
          3 sleep &amp; symptom notes logged alongside recent FSH entries. Observations only — never a diagnosis.
        </div>
      </div>
    </>
  );
}

function PassportScreenMock() {
  return (
    <>
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 10 }}>
        <span style={{ fontSize: 13, fontWeight: 700, fontFamily: 'var(--font-display)' }}>Health Passport</span>
        <ShieldCheck size={15} color="#5A7A5D" />
      </div>
      <div className="app-card app-hero-card">
        <div style={{ fontSize: 12, fontWeight: 700, fontFamily: 'var(--font-display)' }}>Ananya Sharma</div>
        <div style={{ fontSize: 10, color: 'var(--muted)' }}>Age 25–34 · Focus: PCOS</div>
      </div>
      <div className="app-card">
        {['Test records (7)', 'Symptom history (5)', 'Lab reports (2)', 'Consultation notes (1)'].map((item) => (
          <div key={item} style={{ display: 'flex', alignItems: 'center', gap: 7, fontSize: 10.5, padding: '6px 0', borderBottom: '1px solid var(--border)' }}>
            <CheckCircle2 size={13} color="#765B91" />
            <span>{item}</span>
          </div>
        ))}
        <div style={{ fontSize: 9.5, color: 'var(--muted)', marginTop: 8 }}>
          Exported only after explicit user consent.
        </div>
      </div>
      <div
        style={{
          background: 'var(--plum)',
          color: '#fff',
          textAlign: 'center',
          borderRadius: 12,
          padding: '9px 0',
          fontSize: 11,
          fontWeight: 600,
          fontFamily: 'var(--font-display)',
          marginBottom: 8,
        }}
      >
        Export Clinician PDF
      </div>
    </>
  );
}
