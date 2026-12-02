import { store } from './state.js';
import { qs } from './dom.js';

export const THEMES = [
  { id: 'dark', label: 'Dark', accent: '#a855f7', preview: 'linear-gradient(150deg, #121214, #2a1b34)' },
  { id: 'midnight', label: 'Midnight', accent: '#6366f1', preview: 'linear-gradient(150deg, #11141e, #1c2c4a)' },
  { id: 'amethyst', label: 'Amethyst', accent: '#c084fc', preview: 'linear-gradient(150deg, #1a1224, #3b1d4a)' },
  { id: 'light', label: 'Light', accent: '#8b5cf6', preview: 'linear-gradient(150deg, #fbfbfd, #ddd8ea)' },
];

const THEME_LABELS = { dark: 'Dark Mode', midnight: 'Midnight Mode', amethyst: 'Amethyst Mode', light: 'Light Mode' };

export function hexToHsl(hex) {
  const normalized = hex.replace('#', '');
  const full = normalized.length === 3 ? normalized.split('').map((c) => c + c).join('') : normalized;
  const r = parseInt(full.slice(0, 2), 16) / 255;
  const g = parseInt(full.slice(2, 4), 16) / 255;
  const b = parseInt(full.slice(4, 6), 16) / 255;
  const max = Math.max(r, g, b);
  const min = Math.min(r, g, b);
  const delta = max - min;
  let h = 0;
  if (delta !== 0) {
    if (max === r) h = ((g - b) / delta) % 6;
    else if (max === g) h = (b - r) / delta + 2;
    else h = (r - g) / delta + 4;
  }
  h = Math.round(h * 60);
  if (h < 0) h += 360;
  const l = (max + min) / 2;
  const s = delta === 0 ? 0 : delta / (1 - Math.abs(2 * l - 1));
  return { h, s: Math.round(s * 100), l: Math.round(l * 100) };
}

export function hslToHex(h, s, l) {
  const hue = ((h % 360) + 360) % 360;
  const sat = s / 100;
  const light = l / 100;
  const c = (1 - Math.abs(2 * light - 1)) * sat;
  const x = c * (1 - Math.abs(((hue / 60) % 2) - 1));
  const m = light - c / 2;
  let rgb = [0, 0, 0];
  if (hue < 60) rgb = [c, x, 0];
  else if (hue < 120) rgb = [x, c, 0];
  else if (hue < 180) rgb = [0, c, x];
  else if (hue < 240) rgb = [0, x, c];
  else if (hue < 300) rgb = [x, 0, c];
  else rgb = [c, 0, x];
  return `#${rgb
    .map((channel) =>
      Math.round((channel + m) * 255)
        .toString(16)
        .padStart(2, '0'),
    )
    .join('')}`;
}

export function getAccentPair(hex) {
  const { h, s, l } = hexToHsl(hex);
  return {
    accent: hex,
    soft: hslToHex(h + 8, Math.min(96, s + 8), Math.min(78, l + 14)),
    second: hslToHex(h + 62, Math.min(96, s + 6), Math.max(44, l - 4)),
    third: hslToHex(h + 74, 92, 78),
  };
}

export function setAccent(hex, persist = true) {
  const pair = getAccentPair(hex);
  const root = document.documentElement;
  root.style.setProperty('--accent', pair.accent);
  root.style.setProperty('--accent-soft', pair.soft);
  root.style.setProperty('--accent-2', pair.second);
  root.style.setProperty('--accent-3', pair.third);
  root.style.setProperty(
    '--accent-gradient',
    `linear-gradient(90deg, ${pair.accent} 0%, ${pair.soft} 45%, ${pair.second} 100%)`,
  );
  root.style.setProperty(
    '--accent-gradient-vertical',
    `linear-gradient(180deg, ${pair.second} 0%, ${pair.soft} 48%, ${pair.accent} 100%)`,
  );
  const input = qs('#accent-input');
  if (input) input.value = pair.accent;
  const preview = qs('#gradient-preview');
  if (preview) {
    preview.style.background = `linear-gradient(90deg, ${pair.accent} 0%, ${pair.soft} 48%, ${pair.second} 100%)`;
  }
  document.querySelectorAll('.swatch').forEach((node) => {
    node.classList.toggle('active', node.dataset.color === pair.accent);
  });
  if (persist) store.set('accent', pair.accent);
  return pair;
}

export function applyTheme(id, options = {}) {
  const theme = THEMES.find((item) => item.id === id) || THEMES[0];
  document.documentElement.dataset.theme = theme.id;
  store.set('theme', theme.id);
  const label = qs('#mode-label');
  if (label) label.textContent = THEME_LABELS[theme.id] || 'Dark Mode';
  const modeSwitch = qs('#mode-switch .switch');
  if (modeSwitch) modeSwitch.dataset.on = String(theme.id !== 'light');
  const aboutTheme = qs('#about-theme');
  if (aboutTheme) aboutTheme.textContent = theme.label;
  document.querySelectorAll('.theme-swatch').forEach((node) => {
    node.classList.toggle('active', node.dataset.theme === theme.id);
  });
  if (options.syncAccent !== false) setAccent(theme.accent);
}

export function applyStoredTheme() {
  applyTheme(store.get('theme') || 'dark', { syncAccent: false });
  setAccent(store.get('accent') || '#a855f7', false);
  applyVisualSettings();
}

export function applyVisualSettings() {
  const root = document.documentElement;
  const windowEl = qs('#window');
  const radius = Number(store.get('radius')) || 0;
  root.style.setProperty('--radius-lg', `${Math.round(14 + radius * 0.42)}px`);
  root.style.setProperty('--radius-xl', `${Math.round(18 + radius * 0.55)}px`);
  if (windowEl) {
    windowEl.classList.toggle('compact', Boolean(store.get('compact')));
    windowEl.classList.toggle('no-blur', !store.get('blur'));
    windowEl.style.setProperty('--window-opacity', String(Number(store.get('windowOpacity')) / 100));
  }
  const viewport = qs('#viewport');
  if (viewport) {
    const opacity = Number(store.get('opacity'));
    viewport.style.opacity = String(0.55 + (Number.isFinite(opacity) ? opacity : 100) / 100 * 0.45);
  }
  document.documentElement.style.scrollBehavior = store.get('animations') ? 'smooth' : 'auto';
  document.body.classList.toggle('reduce-motion', !store.get('animations'));
}
