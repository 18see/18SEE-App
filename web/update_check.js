(() => {
  const CHECK_INTERVAL_MS = 5 * 60 * 1000;
  let currentVersion = null;
  let bannerShown = false;

  // Unregister any legacy Flutter service workers so stale caches never trap users.
  if ('serviceWorker' in navigator) {
    navigator.serviceWorker.getRegistrations().then((regs) => {
      for (const reg of regs) {
        reg.unregister().catch(() => {});
      }
    }).catch(() => {});
  }

  async function fetchServerVersion() {
    try {
      const url = new URL('version.json', document.baseURI);
      url.searchParams.set('t', String(Date.now()));
      const res = await fetch(url.toString(), { cache: 'no-store' });
      if (!res.ok) return null;
      const data = await res.json();
      if (!data || !data.version) return null;
      return `${data.version}+${data.build_number ?? ''}`;
    } catch (_) {
      return null;
    }
  }

  async function hardReload() {
    try {
      if ('caches' in window) {
        const keys = await caches.keys();
        await Promise.all(keys.map((k) => caches.delete(k)));
      }
      if ('serviceWorker' in navigator) {
        const regs = await navigator.serviceWorker.getRegistrations();
        await Promise.all(regs.map((r) => r.unregister()));
      }
    } catch (_) {
      // Best-effort cleanup before reload.
    }
    window.location.reload();
  }

  function showUpdateBanner() {
    if (bannerShown) return;
    bannerShown = true;

    const bar = document.createElement('div');
    bar.id = 'see-update-banner';
    bar.setAttribute('role', 'status');
    bar.style.cssText = [
      'position:fixed',
      'left:16px',
      'right:16px',
      'bottom:max(16px, env(safe-area-inset-bottom))',
      'max-width:440px',
      'margin:0 auto',
      'z-index:2147483647',
      'display:flex',
      'align-items:center',
      'justify-content:space-between',
      'gap:12px',
      'padding:12px 14px',
      'border-radius:12px',
      'background:#0B3A6A',
      'color:#FFFFFF',
      'font-family:-apple-system,BlinkMacSystemFont,"Segoe UI",Roboto,sans-serif',
      'font-size:14px',
      'box-shadow:0 8px 24px rgba(0,0,0,0.28)',
    ].join(';');

    const text = document.createElement('span');
    text.textContent = 'New version of 18SEE is available.';

    const actions = document.createElement('div');
    actions.style.cssText = 'display:flex;align-items:center;gap:8px;flex-shrink:0;';

    const refreshBtn = document.createElement('button');
    refreshBtn.type = 'button';
    refreshBtn.textContent = 'Refresh';
    refreshBtn.style.cssText = [
      'border:none',
      'border-radius:8px',
      'padding:6px 12px',
      'background:#FFFFFF',
      'color:#0B3A6A',
      'font-weight:600',
      'font-size:13px',
      'cursor:pointer',
    ].join(';');
    refreshBtn.addEventListener('click', () => {
      refreshBtn.disabled = true;
      refreshBtn.textContent = 'Updating...';
      hardReload();
    });

    const closeBtn = document.createElement('button');
    closeBtn.type = 'button';
    closeBtn.setAttribute('aria-label', 'Dismiss');
    closeBtn.textContent = '\u00D7';
    closeBtn.style.cssText = [
      'border:none',
      'background:transparent',
      'color:#FFFFFF',
      'font-size:18px',
      'line-height:1',
      'padding:4px 6px',
      'cursor:pointer',
      'opacity:0.85',
    ].join(';');
    closeBtn.addEventListener('click', () => {
      bar.remove();
      bannerShown = false;
    });

    actions.append(refreshBtn, closeBtn);
    bar.append(text, actions);
    document.body.append(bar);
  }

  async function checkForUpdate() {
    const latest = await fetchServerVersion();
    if (!latest) return;
    if (currentVersion === null) {
      currentVersion = latest;
      return;
    }
    if (latest !== currentVersion) {
      showUpdateBanner();
    }
  }

  checkForUpdate();

  document.addEventListener('visibilitychange', () => {
    if (document.visibilityState === 'visible') {
      checkForUpdate();
    }
  });

  window.addEventListener('focus', () => {
    checkForUpdate();
  });

  window.addEventListener('pageshow', (event) => {
    if (event.persisted) {
      checkForUpdate();
    }
  });

  setInterval(() => {
    if (document.visibilityState === 'visible') {
      checkForUpdate();
    }
  }, CHECK_INTERVAL_MS);
})();
