# VEYA — AI-Powered Hormonal Health & Diagnostics Platform

India-focused FemTech platform for PCOS and perimenopause education, longitudinal health records, and guided lateral-flow test strip scanning.

> **Medical Disclaimer:** Prototype readings generated inside VEYA are clearly labeled **DEMO DATA**. VEYA does not diagnose PCOS, perimenopause, or any medical condition.

---

## Repository Structure

| Path | Description |
| --- | --- |
| `lib/` | **Flutter mobile & web application** (Riverpod, GoRouter, fl_chart, camera, PDF Health Passport, EN/HI/MR localization, Tremor Control & Blind/Screen-Reader accessibility) |
| `website/` | **React + Vite + Framer Motion companion website** (production-ready marketing & product storytelling site) |
| `backend/` | **FastAPI + PostgreSQL scaffold** (Docker & Docker Compose ready) |

---

## 1. Deploy Companion Website (`website/`)

Preconfigured with `vercel.json`, `netlify.toml`, `public/_redirects`, security headers, favicon, `robots.txt`, `sitemap.xml`, and `manifest.webmanifest`.

### Vercel (Recommended)
1. Import this repository in Vercel.
2. Set **Root Directory** to `website`.
3. Build command: `npm run build` · Output directory: `dist`.
4. *(Optional)* Add `VITE_WAITLIST_ENDPOINT` in Environment Variables (see `website/.env.example`).

### Netlify / Cloudflare Pages
1. Set **Base directory** to `website`.
2. Build command: `npm run build` · Publish directory: `dist`.

### Local Production Build
```powershell
cd website
npm install
npm run build
npm run preview
```

---

## 2. Build & Deploy Flutter App (`lib/`)

### Flutter Web Release
```powershell
flutter build web --release
```
Deploy the generated `build/web/` folder to Firebase Hosting, Vercel, Netlify, or Cloudflare Pages (with SPA fallback to `/index.html`).

### Android App Bundle (Play Store) / APK
```powershell
flutter build appbundle --release
# or for direct install testing:
flutter build apk --release
```

### Verification Commands
```powershell
flutter analyze
flutter test
```

---

## 3. Deploy Backend Scaffold (`backend/`)

Copy `backend/.env.example` to `backend/.env`, set strong secrets, and run:
```powershell
cd backend
docker compose up --build -d
```
API docs are available at `http://localhost:8000/docs` and health check at `http://localhost:8000/health`.

---

## External Integrations Ready for Production Keys
- **Optical Strip Calibration:** Replace `PrototypeStripProcessingService` in `lib/core/services/image_processing_service.dart` with a validated OpenCV pipeline.
- **OCR / AI Explanations:** Connect live OCR/LLM APIs behind `lib/core/services/ocr_report_service.dart` and `lib/core/services/assistant_service.dart`.
- **Push Notifications:** Add Firebase config files and wire `FirebaseMessaging` inside `lib/core/services/notification_service.dart`.
