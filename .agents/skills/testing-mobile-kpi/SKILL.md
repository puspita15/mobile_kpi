---
name: testing-mobile-kpi
description: How to run and UI-test the mobile_kpi Flutter app (KPI/presensi) locally in a browser, including logging in without the real FastAPI backend and reaching the KPI screens.
---

# Testing mobile_kpi locally

## Run the app in a browser
Flutter SDK is at `/home/ubuntu/flutter`. From the repo root:

```bash
/home/ubuntu/flutter/bin/flutter run -d web-server --web-port 8080 --web-hostname 0.0.0.0
```

Then open `http://localhost:8080` in Chrome (maximize with
`wmctrl -r :ACTIVE: -b add,maximized_vert,maximized_horz`). Routes are hash-based
(`localhost:8080/#/kpi`), but prefer clicking through the UI.

Note: `flutter run` may auto-edit `analysis_options.yaml` (adds analyzer excludes) — revert it with
`git checkout analysis_options.yaml` before reporting a clean tree.

## Login without the real backend
`lib/config/api_config.dart` points at a hard-coded LAN IP (`http://192.168.0.137:8000`) for a
FastAPI backend that is not available in the sandbox. Login POSTs
`{email,password}` to `${baseUrl}/api/auth/login` and expects `{"user": {...}}`.

Workaround (temporary edit, revert before finishing):
1. `sed -i "s|http://192.168.0.137:8000|http://localhost:8000|" lib/config/api_config.dart`
2. Run a tiny Python `http.server` on port 8000 that answers `POST /api/auth/login` with
   `{"user": {"id_karyawan":1,"nama_karyawan":"Puspita","email":...,"role":"Team Leader",
   "nip":"1001","posisi":"Team Leader","foto_karyawan":""}}` and permissive CORS headers
   (`Access-Control-Allow-Origin: *` plus an `OPTIONS` handler) — the web build sends a preflight.
3. Log in with any email/password.

## Reaching the KPI screens
- Bottom nav "KPI" opens a "Menu KPI" sheet with `Dashboard KPI Saya` (`/kpi`) and
  `Evaluasi KPI (TL)` (`/evaluate-kpi`).
- Dashboard KPI → "Indikator" tab → tap an indicator card → `Detail KPI`
  (`KpiIndicatorDetailScreen`). `Double Job` is displayed as `Kontribusi Tambahan (Double Job)`.
- Most KPI data is hard-coded mock data; the only persisted data is the team evaluation.

## Team evaluation data (Penilaian tab)
`lib/screens/tl/evaluate_kpi_screen.dart` stores the evaluation in SharedPreferences (browser
localStorage on web) under key `kpi_kerja_sama_evaluation` as JSON with `scores` (list of 4 ints on a
1–4 scale), `final_score`, `notes`, `year`. The `Penilaian` tab of `Kerja Sama Tim` reads that key,
so the UI-driven way to populate it is: KPI → `Evaluasi KPI (TL)` → pick an evaluatee + year, answer
all 4 questions, add notes → `Simpan Penilaian` (green snackbar "Evaluasi berhasil disimpan!").
Without it the Penilaian tab shows "Data belum tersedia".

## Checks
- `/home/ubuntu/flutter/bin/flutter analyze` → expect ~66 warnings/infos, 0 errors (pre-existing;
  exit code 1 is due to those infos).
- `/home/ubuntu/flutter/bin/flutter test` → `test/widget_test.dart` ("app loads login screen") fails
  with a pending `animate_do` animation timer; this is pre-existing (reproducible on the initial
  commit `41a7401`), not caused by feature changes.

## Devin Secrets Needed
None — login is stubbed locally; no real credentials or API keys are required.
