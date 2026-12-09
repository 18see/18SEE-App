# Host 18SEE on the web

Use this when you want iPhone (and other) testers to open the app in Safari and **Add to Home Screen**, without App Store signing or BetaDrop.

## GitHub Pages (recommended, CI)

CI builds Flutter web on every push to `main` (and on manual **Run workflow**) and deploys to GitHub Pages.

Workflow: [`.github/workflows/deploy-web.yml`](../.github/workflows/deploy-web.yml)

### One-time repo setup

1. Push the workflow to `main`.
2. In GitHub: **Settings → Pages → Build and deployment → Source** → choose **GitHub Actions**.
3. After the first green run, open:

   **https://darshancode2005.github.io/18SEE-App/**

The workflow builds with `--base-href "/18SEE-App/"` so assets resolve under that path. It also:
- disables the legacy Flutter service worker (`--pwa-strategy=none`), stamps `--build-number` per CI run, and cache-busts `flutter_bootstrap.js`, `update_check.js`, and `main.dart.js` so reopening the PWA loads the latest build;
- ships `web/update_check.js`, which checks `version.json` on resume/focus and every 5 minutes and shows a **"New version of 18SEE is available — Refresh"** banner when a newer deploy is live;
- copies `index.html` to `404.html` so path-based routes (GoRouter + `usePathUrlStrategy`) still load the app on refresh.

### Manual re-deploy

GitHub → **Actions** → **Deploy web to GitHub Pages** → **Run workflow**.

### Local build that matches Pages

```bash
flutter pub get
flutter build web --release --base-href "/18SEE-App/"
```

Output folder: `build/web`

## Netlify Drop (manual alternative)

1. `flutter build web --release` (use `--base-href "/"` for a root Netlify site).
2. Open [Netlify Drop](https://app.netlify.com/drop) and drag `build/web`.
3. Share the HTTPS URL Netlify gives you.

For a permanent Netlify site: **Add new site** → deploy manually (or connect the repo later). Optional custom domain under **Domain settings**.

## Tester steps on iPhone

1. Open the site URL in **Safari** (not an in-app browser inside Mail, Slack, Instagram, etc.).
2. Tap **Share** → **Add to Home Screen**.
3. Open the **18SEE** icon. It should open fullscreen-ish (`display: standalone` in `web/manifest.json`).

## Known limits on web

- **Push notifications (FCM)** are not used on web; the app skips device-token sync when `kIsWeb`.
- **Camera / QR scan** can work in Safari but is often flakier than the native Android/iOS apps.
- This is not a full offline PWA; an internet connection is required for Supabase auth and data.

## Local smoke check (optional)

```bash
flutter run -d chrome --release
# or serve the built folder:
# python3 -m http.server 8080 --directory build/web
```

For a realistic Add to Home Screen test, use the public HTTPS GitHub Pages URL (or Netlify).
