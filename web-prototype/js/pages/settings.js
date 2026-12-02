import { qs, qsa, el, on } from '../core/dom.js';
import { store } from '../core/state.js';
import { THEMES, applyTheme, setAccent, applyVisualSettings } from '../core/theme.js';
import { setSliderValue } from '../components/slider.js';
import { setDropdownValue } from '../components/dropdown.js';
import { setToastPosition, notify } from '../services/toast.js';

const ACCENT_PRESETS = ['#a855f7', '#8b5cf6', '#6366f1', '#0ea5e9', '#10b981', '#f59e0b', '#f43f5e', '#ec4899'];

export function initSettingsPage() {
  renderThemePresets();
  renderAccentSwatches();

  const accentInput = qs('#accent-input');
  if (accentInput) {
    accentInput.value = store.get('accent');
    on(accentInput, 'input', () => setAccent(accentInput.value));
  }

  const presets = qs('#theme-presets');
  if (presets) {
    presets.addEventListener('click', (event) => {
      const node = event.target.closest('.theme-swatch');
      if (!node) return;
      applyTheme(node.dataset.theme);
      applyVisualSettings();
      const theme = THEMES.find((item) => item.id === node.dataset.theme);
      notify({
        title: `${theme.label} theme applied`,
        description: 'Colors, accents and surfaces were updated across the interface.',
        kind: 'success',
        duration: 3,
      });
    });
  }

  const reset = qs('#reset-settings');
  if (reset) {
    on(reset, 'click', () => {
      store.reset();
      store.set('autosave', store.defaults.autosave);
      applyTheme(store.get('theme'), { syncAccent: false });
      setAccent(store.get('accent'), false);
      syncControls();
      notify({ title: 'Settings restored', description: 'Every preference is back to its default value.', kind: 'info' });
    });
  }

  const titleInput = qs('#window-title');
  if (titleInput) {
    titleInput.value = store.get('windowTitle');
    on(titleInput, 'input', () => {
      store.set('windowTitle', titleInput.value || 'Arena Hub');
      const label = qs('.minimized-bar > span');
      if (label) label.textContent = titleInput.value || 'Arena Hub';
    });
  }

  syncControls();
}

let syncing = false;

export function syncControls() {
  if (syncing) return;
  syncing = true;

  qsa('.switch[data-toggle]').forEach((node) => {
    const key = node.dataset.toggle;
    if (key in store.defaults) node.dataset.on = String(Boolean(store.get(key)));
  });

  qsa('[data-slider]').forEach((node) => {
    const key = node.dataset.store;
    if (!key) return;
    const value = store.get(key);
    if (value !== undefined) setSliderValue(node, value);
  });

  const positionSelect = qs('#toast-position');
  if (positionSelect) setDropdownValue(positionSelect, store.get('toastPosition'));
  setToastPosition(store.get('toastPosition'));

  const themeSelect = qs('#theme-select');
  const activeTheme = THEMES.find((theme) => theme.id === store.get('theme'));
  if (themeSelect && activeTheme) setDropdownValue(themeSelect, activeTheme.label);

  qsa('.keybind[data-store]').forEach((node) => {
    const value = store.get(node.dataset.store);
    if (!value) return;
    node.dataset.value = value;
    const label = node.querySelector('.keybind-value');
    if (label) label.textContent = value;
  });

  qsa('.search-key').forEach((node) => {
    node.textContent = store.get('searchKeybind') || 'Ctrl K';
  });

  qsa('.launcher-key').forEach((node) => {
    node.textContent = store.get('toggleKeybind') || 'Right Shift';
  });

  const accentInput = qs('#accent-input');
  if (accentInput) accentInput.value = store.get('accent');

  const modeSwitch = qs('#mode-switch .switch');
  if (modeSwitch) modeSwitch.dataset.on = String(store.get('theme') !== 'light');

  applyVisualSettings();
  syncing = false;
}

function renderThemePresets() {
  const host = qs('#theme-presets');
  if (!host) return;
  host.replaceChildren(
    ...THEMES.map((theme) =>
      el('button', {
        class: `theme-swatch${store.get('theme') === theme.id ? ' active' : ''}`,
        type: 'button',
        dataset: { theme: theme.id },
      }, [
        el('span', {
          class: 'theme-swatch-preview',
          style: { background: theme.preview, color: theme.accent },
        }),
        el('span', { class: 'theme-swatch-label', text: theme.label }),
      ]),
    ),
  );
}

function renderAccentSwatches() {
  const host = qs('#swatch-row');
  if (!host) return;
  host.replaceChildren(
    ...ACCENT_PRESETS.map((color) =>
      el('button', {
        class: `swatch${store.get('accent') === color ? ' active' : ''}`,
        type: 'button',
        style: { background: color },
        dataset: { color },
        'aria-label': `Accent ${color}`,
      }),
    ),
  );
  on(host, 'click', (event) => {
    const node = event.target.closest('.swatch');
    if (!node) return;
    setAccent(node.dataset.color);
    host.querySelectorAll('.swatch').forEach((entry) => entry.classList.toggle('active', entry === node));
    applyVisualSettings();
  });
}

export function bindToastPosition() {
  const node = qs('#toast-position');
  if (!node) return;
  node.addEventListener('arena:select', (event) => {
    store.set('toastPosition', event.detail.value);
    setToastPosition(event.detail.value);
    notify({
      title: 'Notification position',
      description: `New notifications will appear in the ${event.detail.value.toLowerCase()} corner.`,
      kind: 'info',
      duration: 3,
    });
  });
}
