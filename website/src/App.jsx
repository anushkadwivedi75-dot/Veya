import { useEffect, useState } from 'react';
import { AnimatePresence, motion } from 'framer-motion';
import {
  ArrowRight,
  BookOpen,
  Camera,
  Check,
  Clock,
  FileCheck2,
  HeartHandshake,
  Info,
  Languages,
  LineChart,
  Lock,
  Menu,
  ScanLine,
  ShieldCheck,
  Sparkles,
  UserCheck,
  X,
} from 'lucide-react';
import { DiagnosticStripSvg, MoleculeArtwork, VeyaLogo } from './components/VeyaGraphics.jsx';
import { PhoneMockup } from './components/PhoneMockups.jsx';
import { InsightsShowcase } from './components/InsightsShowcase.jsx';

const fadeUp = {
  initial: { opacity: 0, y: 22 },
  whileInView: { opacity: 1, y: 0 },
  viewport: { once: true, amount: 0.16 },
  transition: { duration: 0.55, ease: [0.22, 1, 0.36, 1] },
};

const TECH_FEATURES = [
  {
    id: 'scanner',
    title: 'Smart Strip Scanning',
    desc: 'Guided framing overlays align compatible lateral-flow C and T indicator lines cleanly inside the viewfinder.',
    Icon: ScanLine,
  },
  {
    id: 'quality',
    title: 'Image-Quality Verification',
    desc: 'Checks resolution, lighting balance, and visual contrast before recording so poor photos can be retaken.',
    Icon: Camera,
  },
  {
    id: 'result',
    title: 'Calm Result Visualization',
    desc: 'Structured readings with units, kit reference notes, plain-language context, and explicit DEMO DATA labeling in prototype mode.',
    Icon: Sparkles,
  },
  {
    id: 'insights',
    title: 'Historical Health Insights',
    desc: 'Connects repeated entries with symptoms, sleep notes, and observations — distinguishing trends from diagnoses.',
    Icon: LineChart,
  },
  {
    id: 'passport',
    title: 'Digital Health Passport',
    desc: 'Organize lab PDFs, medications, and consultation questions into an exportable clinician summary shared only with consent.',
    Icon: FileCheck2,
  },
];

export default function App() {
  const [scrolled, setScrolled] = useState(false);
  const [menuOpen, setMenuOpen] = useState(false);
  const [activeTech, setActiveTech] = useState('scanner');
  const [modalOpen, setModalOpen] = useState(false);
  const [email, setEmail] = useState('');
  const [submitting, setSubmitting] = useState(false);
  const [submitError, setSubmitError] = useState('');
  const [submitted, setSubmitted] = useState(false);

  useEffect(() => {
    const onScroll = () => setScrolled(window.scrollY > 18);
    window.addEventListener('scroll', onScroll, { passive: true });
    return () => window.removeEventListener('scroll', onScroll);
  }, []);

  const handleEarlyAccess = async (e) => {
    e.preventDefault();
    const cleaned = email.trim();
    if (!cleaned.includes('@') || !cleaned.includes('.')) {
      setSubmitError('Please enter a valid email address.');
      return;
    }
    setSubmitError('');
    const endpoint = import.meta.env.VITE_WAITLIST_ENDPOINT;
    if (!endpoint) {
      setSubmitted(true);
      return;
    }
    try {
      setSubmitting(true);
      const res = await fetch(endpoint, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ email: cleaned, source: 'veya-website' }),
      });
      if (!res.ok) throw new Error('Request failed');
      setSubmitted(true);
    } catch {
      setSubmitError('Could not submit right now. Please try again in a moment.');
    } finally {
      setSubmitting(false);
    }
  };

  return (
    <>
      {/* ── SECTION 1: STICKY NAVIGATION ─────────────────────────────────── */}
      <header className={`navbar ${scrolled ? 'scrolled' : ''}`}>
        <div className="container nav-inner">
          <a href="#top" aria-label="VEYA Home">
            <VeyaLogo size={34} />
          </a>

          <nav className="nav-links" aria-label="Primary navigation">
            <a className="nav-link" href="#approach">Our Approach</a>
            <a className="nav-link" href="#technology">Technology</a>
            <a className="nav-link" href="#pcos">PCOS</a>
            <a className="nav-link" href="#perimenopause">Perimenopause</a>
            <a className="nav-link" href="#trust">About Us</a>
          </nav>

          <div className="nav-actions">
            <button type="button" className="btn btn-primary btn-sm" onClick={() => setModalOpen(true)}>
              Explore VEYA
            </button>
            <button
              type="button"
              className="menu-toggle"
              aria-label={menuOpen ? 'Close navigation menu' : 'Open navigation menu'}
              onClick={() => setMenuOpen((o) => !o)}
            >
              {menuOpen ? <X size={20} /> : <Menu size={20} />}
            </button>
          </div>
        </div>
      </header>

      <AnimatePresence>
        {menuOpen && (
          <motion.nav
            className="mobile-drawer"
            aria-label="Mobile navigation"
            initial={{ opacity: 0, y: -12 }}
            animate={{ opacity: 1, y: 0 }}
            exit={{ opacity: 0, y: -12 }}
            transition={{ duration: 0.2 }}
          >
            {[
              ['Our Approach', '#approach'],
              ['Technology', '#technology'],
              ['PCOS', '#pcos'],
              ['Perimenopause', '#perimenopause'],
              ['About Us', '#trust'],
            ].map(([label, href]) => (
              <a key={href} href={href} onClick={() => setMenuOpen(false)}>
                {label}
              </a>
            ))}
            <button
              type="button"
              className="btn btn-primary"
              style={{ marginTop: 20 }}
              onClick={() => {
                setMenuOpen(false);
                setModalOpen(true);
              }}
            >
              Explore VEYA
            </button>
          </motion.nav>
        )}
      </AnimatePresence>

      <main id="top">
        {/* ── SECTION 2: HERO ────────────────────────────────────────────── */}
        <section className="hero">
          <div className="hero-bg-wash" />
          <div className="hero-bg-wash-left" />
          <div className="container hero-grid">
            <motion.div
              initial={{ opacity: 0, y: 18 }}
              animate={{ opacity: 1, y: 0 }}
              transition={{ duration: 0.65, ease: [0.22, 1, 0.36, 1] }}
            >
              <div className="eyebrow">
                <span className="eyebrow-dot" />
                India-First Hormonal Health &amp; At-Home Diagnostics
              </div>
              <h1 className="hero-title">
                Understand your hormones. <span>Understand yourself.</span>
              </h1>
              <p className="hero-copy">
                Making hormonal health more accessible through at-home diagnostics, meaningful insights, and personalized health information — designed with clarity for PCOS and perimenopause.
              </p>

              <div className="hero-cta-row">
                <button type="button" className="btn btn-primary" onClick={() => setModalOpen(true)}>
                  Discover VEYA <ArrowRight size={17} />
                </button>
                <a href="#how-it-works" className="btn btn-secondary">
                  How It Works
                </a>
              </div>

              <div className="hero-meta">
                <span className="hero-meta-item">
                  <Languages size={15} color="#765B91" /> English · हिन्दी · मराठी
                </span>
                <span className="hero-meta-item">
                  <HeartHandshake size={15} color="#5A7A5D" /> Tremor &amp; screen-reader ready
                </span>
                <span className="hero-meta-item">
                  <ShieldCheck size={15} color="#9C596B" /> Non-diagnostic &amp; privacy-first
                </span>
              </div>
            </motion.div>

            <motion.div
              className="hero-visual"
              initial={{ opacity: 0, scale: 0.96 }}
              animate={{ opacity: 1, scale: 1 }}
              transition={{ duration: 0.72, delay: 0.1, ease: [0.22, 1, 0.36, 1] }}
            >
              <div className="organic-backdrop" />

              <PhoneMockup screen="home" />

              <motion.div
                className="hero-strip-wrap"
                animate={{ y: [0, -6, 0] }}
                transition={{ duration: 4.5, repeat: Infinity, ease: 'easeInOut' }}
              >
                <DiagnosticStripSvg height={158} intensity={0.65} />
              </motion.div>

              <motion.div
                className="float-card float-card-top"
                animate={{ y: [0, -5, 0] }}
                transition={{ duration: 5, repeat: Infinity, ease: 'easeInOut' }}
              >
                <div className="float-label">FSH Snapshot</div>
                <div className="float-value">18.5 mIU/mL</div>
                <div className="float-sub">
                  <span className="demo-pill" style={{ marginTop: 4 }}>DEMO DATA</span>
                </div>
              </motion.div>

              <motion.div
                className="float-card float-card-bottom"
                animate={{ y: [0, 6, 0] }}
                transition={{ duration: 5.5, repeat: Infinity, ease: 'easeInOut' }}
              >
                <div className="float-label">Image Quality</div>
                <div style={{ display: 'flex', alignItems: 'center', gap: 6, fontWeight: 700, fontSize: 14, color: '#3E5941' }}>
                  <Check size={15} /> Framing verified · 91%
                </div>
                <div className="float-sub">Ready for longitudinal log</div>
              </motion.div>
            </motion.div>
          </div>
        </section>

        {/* ── SECTION 3: THE PROBLEM ─────────────────────────────────────── */}
        <section id="approach" className="section section-plum-wash">
          <div className="container problem-grid">
            <motion.div {...fadeUp}>
              <div className="eyebrow">
                <span className="eyebrow-dot" />
                Our Approach
              </div>
              <h2 className="section-title">Hormonal health deserves more than guesswork.</h2>
              <p className="section-lead">
                For millions of women across India, hormonal care starts with confusion — conflicting advice online, scattered PDF reports, and rushed clinic visits that rarely show the full picture.
              </p>
            </motion.div>

            <motion.div className="editorial-list" {...fadeUp}>
              {[
                {
                  num: '01',
                  title: 'More than a period calendar',
                  body: 'Conventional trackers count bleed dates while missing energy dips, sleep shifts, hot flushes, skin changes, and the broader context of PCOS or perimenopause.',
                },
                {
                  num: '02',
                  title: 'Hard-to-read lab terminology',
                  body: 'Printed pathology panels often feel intimidating. Understanding what a hormone marker represents — and why lab ranges vary — helps patients ask better questions.',
                },
                {
                  num: '03',
                  title: 'Disconnected health moments',
                  body: 'When test readings, symptoms, and doctor notes live in separate folders, patterns get lost. Structured timelines turn isolated days into meaningful context.',
                },
              ].map((row) => (
                <div className="editorial-row" key={row.num}>
                  <div className="editorial-num">{row.num}</div>
                  <div>
                    <h3>{row.title}</h3>
                    <p>{row.body}</p>
                  </div>
                </div>
              ))}
            </motion.div>
          </div>
        </section>

        {/* ── SECTION 4: HOW VEYA WORKS ──────────────────────────────────── */}
        <section id="how-it-works" className="section">
          <div className="container">
            <motion.div {...fadeUp} style={{ maxWidth: 640 }}>
              <div className="eyebrow eyebrow-sage">
                <span className="eyebrow-dot" />
                How VEYA Works
              </div>
              <h2 className="section-title">A calm, guided four-step experience.</h2>
              <p className="section-lead">
                Built around compatible urine-based lateral-flow test strips and thoughtful record keeping — private, approachable, and structured for clinical conversations.
              </p>
            </motion.div>

            <div className="steps-track">
              <div className="steps-line" aria-hidden="true" />
              {[
                {
                  step: 'STEP 01',
                  title: 'Choose a compatible test',
                  body: 'Review what each PCOS- or perimenopause-related marker represents, preparation steps, and limitations.',
                  Icon: BookOpen,
                  tint: '#F2ECF9',
                },
                {
                  step: 'STEP 02',
                  title: 'Capture with VEYA scanner',
                  body: 'Align the C and T lines inside the guided frame. VEYA verifies lighting, framing, and image clarity.',
                  Icon: ScanLine,
                  tint: '#EDF4EE',
                },
                {
                  step: 'STEP 03',
                  title: 'Understand recorded results',
                  body: 'View recorded readings alongside plain-language explanations, kit references, and uncertainty notes.',
                  Icon: Sparkles,
                  tint: '#F9EFF2',
                },
                {
                  step: 'STEP 04',
                  title: 'Build your health timeline',
                  body: 'Pair longitudinal test records with symptoms, lab reports, and consultation summaries in one place.',
                  Icon: Clock,
                  tint: '#EBE4F2',
                },
              ].map(({ step, title, body, Icon, tint }, idx) => (
                <motion.div
                  className="step-item"
                  key={step}
                  initial={{ opacity: 0, y: 18 }}
                  whileInView={{ opacity: 1, y: 0 }}
                  viewport={{ once: true, amount: 0.2 }}
                  transition={{ duration: 0.5, delay: idx * 0.08 }}
                >
                  <div className="step-badge" style={{ background: tint }}>
                    <Icon size={28} />
                  </div>
                  <div className="step-num">{step}</div>
                  <h3>{title}</h3>
                  <p>{body}</p>
                </motion.div>
              ))}
            </div>

            <motion.div className="honesty-note" {...fadeUp}>
              <Info size={18} color="#765B91" style={{ flexShrink: 0, marginTop: 2 }} />
              <span>
                <strong>Transparency note:</strong> Diagnostic interpretation depends on validated, compatible test assays and proper optical calibration. In the current prototype, simulated readings are clearly labeled <strong>DEMO DATA</strong> and never represent a medical diagnosis.
              </span>
            </motion.div>
          </div>
        </section>

        {/* ── SECTION 5: PRODUCT TECHNOLOGY ──────────────────────────────── */}
        <section id="technology" className="section tech-section">
          <div className="container">
            <motion.div {...fadeUp} style={{ maxWidth: 620 }}>
              <div className="eyebrow">
                <span className="eyebrow-dot" />
                Product Technology
              </div>
              <h2 className="section-title">Your health data, made meaningful.</h2>
              <p className="section-lead">
                Every interface inside the VEYA mobile app is engineered for calm clarity — from guided camera capture to clinician-ready exports.
              </p>
            </motion.div>

            <div className="tech-grid">
              <div className="tech-tabs" role="tablist" aria-label="VEYA app capabilities">
                {TECH_FEATURES.map(({ id, title, desc, Icon }) => {
                  const active = activeTech === id;
                  return (
                    <button
                      key={id}
                      type="button"
                      role="tab"
                      aria-selected={active}
                      className={`tech-tab ${active ? 'active' : ''}`}
                      onClick={() => setActiveTech(id)}
                    >
                      <div className="tech-tab-icon">
                        <Icon size={19} />
                      </div>
                      <div>
                        <h3>{title}</h3>
                        <p>{desc}</p>
                      </div>
                    </button>
                  );
                })}
              </div>

              <div className="tech-stage">
                <AnimatePresence mode="wait">
                  <motion.div
                    key={activeTech}
                    initial={{ opacity: 0, y: 12, scale: 0.98 }}
                    animate={{ opacity: 1, y: 0, scale: 1 }}
                    exit={{ opacity: 0, y: -10, scale: 0.98 }}
                    transition={{ duration: 0.28 }}
                  >
                    <PhoneMockup screen={activeTech} />
                  </motion.div>
                </AnimatePresence>
              </div>
            </div>
          </div>
        </section>

        {/* ── SECTION 6: HEALTH JOURNEYS ─────────────────────────────────── */}
        <section id="pcos" className="journey-band journey-pcos">
          <div className="container journey-grid">
            <motion.div {...fadeUp}>
              <div className="eyebrow">
                <span className="eyebrow-dot" />
                Health Journey · 01
              </div>
              <h2 className="section-title">PCOS Health Companion</h2>
              <p className="section-lead">
                PCOS involves more than irregular cycles. VEYA brings together ovulatory context, metabolic education, symptoms, and lab records so consultations feel focused and informed.
              </p>
              <ul className="journey-points">
                {[
                  'Understand symptoms across skin, energy, hair, and cycle spacing',
                  'Organize relevant lab reports and hormonal test history together',
                  'Explore plain-language education on androgens and insulin resistance',
                  'Prepare structured questions and summaries for medical consultations',
                ].map((pt) => (
                  <li key={pt}>
                    <span className="check-circle check-pcos">
                      <Check size={14} />
                    </span>
                    <span>{pt}</span>
                  </li>
                ))}
              </ul>
            </motion.div>

            <motion.div className="journey-art" {...fadeUp}>
              <MoleculeArtwork variant="pcos" />
              <div style={{ marginTop: 18, fontFamily: 'var(--font-display)', fontSize: 13, fontWeight: 600, color: 'var(--plum)' }}>
                LH · PdG · Androgen &amp; Metabolic Context
              </div>
            </motion.div>
          </div>
        </section>

        <section id="perimenopause" className="journey-band journey-peri">
          <div className="container journey-grid reverse">
            <motion.div {...fadeUp}>
              <div className="eyebrow eyebrow-rose">
                <span className="eyebrow-dot" />
                Health Journey · 02
              </div>
              <h2 className="section-title">Perimenopause Companion</h2>
              <p className="section-lead">
                Midlife hormonal transitions deserve calm visibility. Track hot flushes, sleep shifts, mood, and energy alongside fluctuating FSH and estrogen patterns.
              </p>
              <ul className="journey-points">
                {[
                  'Understand hormonal changes across the years leading to menopause',
                  'Record hot flushes, sleep hours, mood, energy, and pattern changes',
                  'Follow longitudinal trends without alarming colors or guesswork',
                  'Access supportive, easy-to-read educational resources anytime',
                ].map((pt) => (
                  <li key={pt}>
                    <span className="check-circle check-peri">
                      <Check size={14} />
                    </span>
                    <span>{pt}</span>
                  </li>
                ))}
              </ul>
            </motion.div>

            <motion.div className="journey-art" {...fadeUp}>
              <MoleculeArtwork variant="perimenopause" />
              <div style={{ marginTop: 18, fontFamily: 'var(--font-display)', fontSize: 13, fontWeight: 600, color: 'var(--rose-deep)' }}>
                FSH · E3G · Sleep, Warmth &amp; Transition Support
              </div>
            </motion.div>
          </div>
        </section>

        {/* ── SECTION 7: INTELLIGENCE & INSIGHTS ─────────────────────────── */}
        <section id="insights" className="section">
          <div className="container">
            <motion.div {...fadeUp} style={{ maxWidth: 660 }}>
              <div className="eyebrow">
                <span className="eyebrow-dot" />
                Intelligence &amp; Insights
              </div>
              <h2 className="section-title">Longitudinal context, clearly separated from diagnosis.</h2>
              <p className="section-lead">
                Switch between sample markers below to explore how VEYA visualizes historical readings alongside symptoms and uploaded reports.
              </p>
            </motion.div>

            <motion.div {...fadeUp}>
              <InsightsShowcase />
            </motion.div>
          </div>
        </section>

        {/* ── SECTION 8: HEALTH EDUCATION ────────────────────────────────── */}
        <section id="education" className="section section-plum-wash">
          <div className="container">
            <motion.div {...fadeUp} style={{ maxWidth: 640 }}>
              <div className="eyebrow eyebrow-sage">
                <span className="eyebrow-dot" />
                Health Education
              </div>
              <h2 className="section-title">Knowledge makes healthcare more accessible.</h2>
              <p className="section-lead">
                Written in clear, reassuring language — supported by Veya Assist in English, Hindi, and Marathi for textbook explanations of hormone markers and lab terms.
              </p>
            </motion.div>

            <div className="edu-bento">
              <motion.article className="edu-tile edu-wide" {...fadeUp}>
                <span className="eyebrow eyebrow-sage" style={{ marginBottom: 0 }}>Core Library</span>
                <div>
                  <h3>Understanding Hormones</h3>
                  <p>
                    Learn how pituitary and ovarian hormones pulse dynamically across cycles and life stages — and why hydration, sleep, and timing shift readings.
                  </p>
                </div>
              </motion.article>

              <motion.article className="edu-tile edu-narrow" {...fadeUp}>
                <span className="eyebrow" style={{ marginBottom: 0 }}>PCOS</span>
                <div>
                  <h3>PCOS vs PCOD Education</h3>
                  <p>
                    Clear Indian-context guides on ovulatory health, insulin resistance, androgen balance, and questions to ask your doctor.
                  </p>
                </div>
              </motion.article>

              <motion.article className="edu-tile edu-third edu-rose" {...fadeUp}>
                <span className="eyebrow eyebrow-rose" style={{ marginBottom: 0 }}>Midlife</span>
                <div>
                  <h3>Perimenopause Guides</h3>
                  <p>Understanding sleep shifts, hot flushes, mood changes, and why FSH fluctuates naturally.</p>
                </div>
              </motion.article>

              <motion.article className="edu-tile edu-third" {...fadeUp}>
                <span className="eyebrow" style={{ marginBottom: 0 }}>Diagnostics</span>
                <div>
                  <h3>Understanding Reports</h3>
                  <p>Plain-language explanations of lab terms, reference intervals, and why labs should never be compared blindly.</p>
                </div>
              </motion.article>

              <motion.article className="edu-tile edu-third" {...fadeUp}>
                <span className="eyebrow eyebrow-sage" style={{ marginBottom: 0 }}>Standards</span>
                <div>
                  <h3>Expert-Reviewed Architecture</h3>
                  <p>Built to separate sample demo editorial content from verified clinician-reviewed resources as the platform scales.</p>
                </div>
              </motion.article>
            </div>
          </div>
        </section>

        {/* ── SECTION 9: PRIVACY & TRUST ─────────────────────────────────── */}
        <section id="trust" className="trust-section">
          <div className="container">
            <motion.div {...fadeUp} style={{ maxWidth: 660 }}>
              <div className="eyebrow">
                <span className="eyebrow-dot" />
                Privacy &amp; Trust
              </div>
              <h2 className="section-title">Designed around consent, honesty, and care.</h2>
              <p className="section-lead">
                Hormonal health records are deeply personal. VEYA is architected to keep you in control — and to be transparent about what software can and cannot claim today.
              </p>
            </motion.div>

            <div className="trust-grid">
              {[
                {
                  Icon: UserCheck,
                  title: 'User-controlled information',
                  body: 'You decide what to log, what to export in your Health Passport PDF, and when to delete local records completely.',
                },
                {
                  Icon: Lock,
                  title: 'Secure record architecture',
                  body: 'Passwords are cryptographically hashed rather than stored in plain text, backed by modular consent controls.',
                },
                {
                  Icon: ShieldCheck,
                  title: 'Transparent consent & limits',
                  body: 'Sharing with clinicians requires explicit opt-in. VEYA clearly marks demo data and never claims unobtained clinical certifications or standalone diagnoses.',
                },
              ].map(({ Icon, title, body }) => (
                <motion.div className="trust-item" key={title} {...fadeUp}>
                  <div className="trust-item-icon">
                    <Icon size={20} />
                  </div>
                  <h3>{title}</h3>
                  <p>{body}</p>
                </motion.div>
              ))}
            </div>
          </div>
        </section>

        {/* ── SECTION 10: FINAL CTA ──────────────────────────────────────── */}
        <section className="final-cta">
          <div className="container">
            <motion.div {...fadeUp}>
              <div className="eyebrow" style={{ justifyContent: 'center' }}>
                <span className="eyebrow-dot" />
                Begin with VEYA
              </div>
              <h2>Your health deserves to be understood.</h2>
              <p>Discover a more informed, calm, and accessible approach to hormonal health.</p>
              <button type="button" className="btn btn-primary" onClick={() => setModalOpen(true)}>
                Explore VEYA <ArrowRight size={17} />
              </button>
            </motion.div>
          </div>
        </section>
      </main>

      {/* ── SECTION 11: FOOTER ───────────────────────────────────────────── */}
      <footer className="footer">
        <div className="container">
          <div className="footer-grid">
            <div>
              <VeyaLogo size={32} />
              <p style={{ color: 'var(--muted)', fontSize: 14.5, maxWidth: 320, marginTop: 14 }}>
                An India-focused FemTech platform making hormonal health education and at-home diagnostic tracking calmer and more accessible.
              </p>
            </div>
            <div className="footer-col">
              <h4>Platform</h4>
              <a href="#approach">Our Approach</a>
              <a href="#technology">Technology</a>
              <a href="#pcos">PCOS</a>
              <a href="#perimenopause">Perimenopause</a>
            </div>
            <div className="footer-col">
              <h4>Company</h4>
              <a href="#trust">About</a>
              <a href="#trust">Privacy Policy</a>
              <a href="#trust">Terms</a>
              <a href="mailto:hello@veyahealth.in">Contact</a>
            </div>
            <div className="footer-col">
              <h4>Connect</h4>
              <a href="#top" onClick={(e) => { e.preventDefault(); setModalOpen(true); }}>Early Access</a>
              <a href="#education">Health Library</a>
              <a href="mailto:hello@veyahealth.in">hello@veyahealth.in</a>
            </div>
          </div>
          <div className="footer-bottom">
            <span>© {new Date().getFullYear()} VEYA Health. Prototype showcase.</span>
            <span>VEYA provides educational information only and does not diagnose medical conditions.</span>
          </div>
        </div>
      </footer>

      {/* ── EXPLORE / EARLY ACCESS MODAL ─────────────────────────────────── */}
      <AnimatePresence>
        {modalOpen && (
          <motion.div
            className="modal-backdrop"
            initial={{ opacity: 0 }}
            animate={{ opacity: 1 }}
            exit={{ opacity: 0 }}
            onClick={() => setModalOpen(false)}
          >
            <motion.div
              className="modal-card"
              role="dialog"
              aria-modal="true"
              aria-labelledby="veya-modal-title"
              initial={{ opacity: 0, y: 18, scale: 0.97 }}
              animate={{ opacity: 1, y: 0, scale: 1 }}
              exit={{ opacity: 0, y: 12, scale: 0.97 }}
              onClick={(e) => e.stopPropagation()}
            >
              <button
                type="button"
                className="modal-close"
                aria-label="Close modal"
                onClick={() => {
                  setModalOpen(false);
                  setSubmitted(false);
                }}
              >
                <X size={18} />
              </button>

              <VeyaLogo size={32} />
              <h3 id="veya-modal-title" style={{ fontSize: 24, marginTop: 18 }}>
                {submitted ? 'You are on the list' : 'Explore VEYA early access'}
              </h3>
              <p style={{ color: 'var(--muted)', fontSize: 15, marginTop: 8 }}>
                {submitted
                  ? 'Thank you for your interest. We will share updates as validated diagnostic compatibility and mobile beta access roll out.'
                  : 'Leave your email for updates on the VEYA mobile companion app (Flutter) and compatible at-home testing launches in India.'}
              </p>

              {submitted ? (
                <button
                  type="button"
                  className="btn btn-primary"
                  style={{ width: '100%', marginTop: 12 }}
                  onClick={() => {
                    setModalOpen(false);
                    setSubmitted(false);
                    setEmail('');
                  }}
                >
                  Back to VEYA
                </button>
              ) : (
                <form onSubmit={handleEarlyAccess}>
                  <input
                    className="modal-input"
                    type="email"
                    required
                    value={email}
                    onChange={(e) => setEmail(e.target.value)}
                    placeholder="you@example.com"
                    aria-label="Email address"
                  />
                  <button type="submit" className="btn btn-primary" style={{ width: '100%' }} disabled={submitting}>
                    {submitting ? 'Submitting...' : 'Request early access'}
                  </button>
                  {submitError && (
                    <p style={{ fontSize: 12.5, color: '#A4474C', marginTop: 8, textAlign: 'center' }}>
                      {submitError}
                    </p>
                  )}
                  <p style={{ fontSize: 11.5, color: 'var(--muted)', marginTop: 10, textAlign: 'center' }}>
                    {import.meta.env.VITE_WAITLIST_ENDPOINT
                      ? 'Your email is used only for VEYA beta updates.'
                      : 'Prototype demo form — configure VITE_WAITLIST_ENDPOINT to store submissions.'}
                  </p>
                </form>
              )}
            </motion.div>
          </motion.div>
        )}
      </AnimatePresence>
    </>
  );
}
