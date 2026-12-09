(() => {
  const DISMISS_KEY = 'see_install_prompt_dismissed_v1';
  let deferredPrompt = null;
  let cardEl = null;

  function isStandalone() {
    return (
      window.matchMedia('(display-mode: standalone)').matches ||
      window.navigator.standalone === true
    );
  }

  function isDismissed() {
    try {
      return localStorage.getItem(DISMISS_KEY) === '1';
    } catch (_) {
      return false;
    }
  }

  function markDismissed() {
    try {
      localStorage.setItem(DISMISS_KEY, '1');
    } catch (_) {
      // Ignore storage errors in private browsing.
    }
  }

  function removeCard() {
    if (cardEl && cardEl.parentNode) {
      cardEl.parentNode.removeChild(cardEl);
    }
    cardEl = null;
  }

  function isIosDevice() {
    const ua = window.navigator.userAgent || '';
    return /iPhone|iPad|iPod/i.test(ua) || (navigator.platform === 'MacIntel' && navigator.maxTouchPoints > 1);
  }

  function isIosSafari() {
    const ua = window.navigator.userAgent || '';
    return isIosDevice() && /Safari/i.test(ua) && !/CriOS|FxiOS|EdgiOS|OPiOS/i.test(ua);
  }

  if (isStandalone() || isDismissed()) return;

  function renderCard({ title, subtitleHtml, primaryLabel, onPrimary, secondaryLabel }) {
    if (cardEl) return;

    const iconUrl = new URL('icons/Icon-192.png', document.baseURI).toString();
    const card = document.createElement('div');
    card.id = 'see-install-prompt';
    card.setAttribute('role', 'dialog');
    card.setAttribute('aria-label', title);
    card.style.cssText = [
      'position:fixed',
      'left:16px',
      'right:16px',
      'bottom:max(16px, env(safe-area-inset-bottom))',
      'max-width:420px',
      'margin:0 auto',
      'z-index:2147483646',
      'background:#FFFFFF',
      'color:#111827',
      'border:1px solid rgba(11,58,106,0.14)',
      'border-radius:16px',
      'padding:14px 16px',
      'box-shadow:0 12px 32px rgba(0,0,0,0.22)',
      'font-family:-apple-system,BlinkMacSystemFont,"Segoe UI",Roboto,sans-serif',
    ].join(';');

    const topRow = document.createElement('div');
    topRow.style.cssText = 'display:flex;align-items:center;gap:12px;';

    const img = document.createElement('img');
    img.src = iconUrl;
    img.alt = '18SEE';
    img.style.cssText = 'width:44px;height:44px;border-radius:10px;object-fit:cover;flex-shrink:0;';

    const textWrap = document.createElement('div');
    textWrap.style.cssText = 'flex:1;min-width:0;';

    const heading = document.createElement('div');
    heading.textContent = title;
    heading.style.cssText = 'font-weight:700;font-size:15px;line-height:1.25;color:#0B3A6A;';

    const subtitle = document.createElement('div');
    subtitle.innerHTML = subtitleHtml;
    subtitle.style.cssText = 'font-size:13px;line-height:1.4;color:#4B5563;margin-top:3px;';

    textWrap.append(heading, subtitle);

    const closeBtn = document.createElement('button');
    closeBtn.type = 'button';
    closeBtn.setAttribute('aria-label', 'Close');
    closeBtn.textContent = '\u00D7';
    closeBtn.style.cssText = [
      'border:none',
      'background:transparent',
      'color:#6B7280',
      'font-size:20px',
      'line-height:1',
      'padding:4px 6px',
      'cursor:pointer',
      'align-self:flex-start',
    ].join(';');
    closeBtn.addEventListener('click', () => {
      markDismissed();
      removeCard();
    });

    topRow.append(img, textWrap, closeBtn);

    const actions = document.createElement('div');
    actions.style.cssText = 'display:flex;justify-content:flex-end;gap:8px;margin-top:12px;';

    if (secondaryLabel) {
      const secBtn = document.createElement('button');
      secBtn.type = 'button';
      secBtn.textContent = secondaryLabel;
      secBtn.style.cssText = [
        'border:1px solid #D1D5DB',
        'background:#FFFFFF',
        'color:#374151',
        'border-radius:10px',
        'padding:8px 14px',
        'font-size:13px',
        'font-weight:600',
        'cursor:pointer',
      ].join(';');
      secBtn.addEventListener('click', () => {
        markDismissed();
        removeCard();
      });
      actions.append(secBtn);
    }

    const priBtn = document.createElement('button');
    priBtn.type = 'button';
    priBtn.textContent = primaryLabel;
    priBtn.style.cssText = [
      'border:none',
      'background:#0B3A6A',
      'color:#FFFFFF',
      'border-radius:10px',
      'padding:8px 16px',
      'font-size:13px',
      'font-weight:600',
      'cursor:pointer',
    ].join(';');
    priBtn.addEventListener('click', onPrimary);
    actions.append(priBtn);

    card.append(topRow, actions);
    document.body.append(card);
    cardEl = card;
  }

  // Android / Chrome / Edge one-tap install via beforeinstallprompt.
  window.addEventListener('beforeinstallprompt', (event) => {
    event.preventDefault();
    if (isStandalone() || isDismissed()) return;
    deferredPrompt = event;
    renderCard({
      title: 'Install 18SEE App',
      subtitleHtml: 'Add 18SEE to your home screen for quick, full-screen access.',
      primaryLabel: 'Install',
      secondaryLabel: 'Not now',
      onPrimary: async () => {
        if (!deferredPrompt) return;
        deferredPrompt.prompt();
        try {
          await deferredPrompt.userChoice;
        } catch (_) {}
        deferredPrompt = null;
        markDismissed();
        removeCard();
      },
    });
  });

  window.addEventListener('appinstalled', () => {
    deferredPrompt = null;
    markDismissed();
    removeCard();
  });

  // iOS Safari fallback: Apple does not support beforeinstallprompt.
  if (isIosDevice()) {
    setTimeout(() => {
      if (isStandalone() || isDismissed() || deferredPrompt) return;
      const shareIcon =
        '<svg style="display:inline-block;vertical-align:-3px;width:15px;height:15px;margin:0 2px" viewBox="0 0 24 24" fill="none" stroke="#0B3A6A" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><path d="M12 3v12"/><path d="m7 8 5-5 5 5"/><path d="M5 13v6a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2v-6"/></svg>';
      const subtitleHtml = isIosSafari()
        ? `Tap <strong>Share</strong> ${shareIcon} at the bottom, then choose <strong>Add to Home Screen</strong>.`
        : `Open this page in <strong>Safari</strong>, tap <strong>Share</strong> ${shareIcon}, then choose <strong>Add to Home Screen</strong>.`;
      renderCard({
        title: 'Add 18SEE to Home Screen',
        subtitleHtml,
        primaryLabel: 'Got it',
        secondaryLabel: null,
        onPrimary: () => {
          markDismissed();
          removeCard();
        },
      });
    }, 1500);
  }
})();
