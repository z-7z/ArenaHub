const STORAGE_KEY = 'arena-gui-state';

const DEFAULTS = {
  theme: 'dark',
  accent: '#a855f7',
  animations: true,
  autosave: true,
  compact: false,
  blur: true,
  remember: true,
  closable: true,
  minimizable: true,
  opacity: 100,
  radius: 14,
  windowOpacity: 100,
  toastDuration: 5,
  toastPosition: 'Top Right',
  toggleKeybind: 'Right Shift',
  searchKeybind: 'Ctrl K',
  windowTitle: 'Arena Hub',
  department: 'All departments',
  sort: 'name',
  tableTab: 'recent',
  directoryPage: 1,
};

function load() {
  try {
    const raw = localStorage.getItem(STORAGE_KEY);
    if (!raw) return { ...DEFAULTS };
    return { ...DEFAULTS, ...JSON.parse(raw) };
  } catch {
    return { ...DEFAULTS };
  }
}

const listeners = new Map();
const state = load();

export const store = {
  get(key) {
    return key === undefined ? { ...state } : state[key];
  },
  set(key, value) {
    if (state[key] === value) return value;
    state[key] = value;
    this.save();
    (listeners.get(key) || []).forEach((fn) => fn(value, key));
    (listeners.get('*') || []).forEach((fn) => fn(value, key));
    return value;
  },
  toggle(key) {
    return this.set(key, !state[key]);
  },
  subscribe(key, fn) {
    if (!listeners.has(key)) listeners.set(key, new Set());
    listeners.get(key).add(fn);
    return () => listeners.get(key)?.delete(fn);
  },
  save() {
    if (!state.autosave) return;
    try {
      localStorage.setItem(STORAGE_KEY, JSON.stringify(state));
    } catch {
      return;
    }
  },
  reset() {
    Object.keys(state).forEach((key) => {
      state[key] = DEFAULTS[key];
    });
    try {
      localStorage.removeItem(STORAGE_KEY);
    } catch {
      return;
    }
    (listeners.get('*') || []).forEach((fn) => fn(state, '*'));
  },
  defaults: DEFAULTS,
};

export function emit(name, detail) {
  document.dispatchEvent(new CustomEvent(`arena:${name}`, { detail }));
}
