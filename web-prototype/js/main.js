import { qs, qsa, on, debounce, clamp } from './core/dom.js';
import { hydrateIcons } from './core/icons.js';
import { store } from './core/state.js';
import { applyStoredTheme, applyTheme, applyVisualSettings } from './core/theme.js';
import { makeDraggable } from './core/drag.js';
import { initRouter, showPage } from './core/router.js';
import { matchKeybinding } from './core/shortcuts.js';
import { initTooltips } from './services/tooltip.js';
import { initToasts, notify } from './services/toast.js';
import { initGlobalSearch } from './services/search.js';
import { initButtons } from './components/button.js';
import { initToggles, bindToggle } from './components/toggle.js';
import { initSliders } from './components/slider.js';
import { initDropdowns, initDropdownDismiss } from './components/dropdown.js';
import { initKeybinds, initKeybindRecorder } from './components/keybind.js';
import { initExpenseChart, initAnalyticsChart } from './components/chart.js';
import { initPayrollTable, initDirectoryTable, initEmployeeActions } from './components/table.js';
import { initDashboard } from './pages/dashboard.js';
import { initSettingsPage, syncControls, bindToastPosition } from './pages/settings.js';

const windowEl = qs('#window');
const stageEl = qs('#stage');

function setWindowState(open) {
  if (!windowEl) return;
  windowEl.dataset.open = String(open);
  if (stageEl) stageEl.dataset.closed = String(!open);
}

function setMinimized(minimized) {
  if (!windowEl) return;
  windowEl.dataset.minimized = String(minimized);
  windowEl.dataset.open = 'true';
  if (stageEl) stageEl.dataset.closed = 'false';
}

function persistPosition() {
  if (!store.get('remember') || !windowEl) return;
  store.set('windowX', windowEl.offsetLeft);
  store.set('windowY', windowEl.offsetTop);
}

function restorePosition() {
  if (!store.get('remember') || !windowEl || !stageEl) return;
  if (window.innerWidth <= 920) return;
  const x = Number(store.get('windowX'));
  const y = Number(store.get('windowY'));
  if (!Number.isFinite(x) || !Number.isFinite(y)) return;
  const stageRect = stageEl.getBoundingClientRect();
  windowEl.style.position = 'absolute';
  windowEl.style.left = `${clamp(x, 0, Math.max(0, stageRect.width - windowEl.offsetWidth))}px`;
  windowEl.style.top = `${clamp(y, 0, Math.max(0, stageRect.height - windowEl.offsetHeight))}px`;
  windowEl.style.margin = '0';
}

function initWindowControls() {
  const minimizeButton = qs('#minimize-button');
  const closeButton = qs('#close-button');
  const restoreButton = qs('#restore-button');
  const relaunch = qs('#relaunch');

  on(minimizeButton, 'click', () => {
    setMinimized(true);
    notify({
      title: 'Window minimized',
      description: 'Restore it from the title bar or with the toggle keybind.',
      kind: 'info',
      duration: 3,
    });
  });

  on(restoreButton, 'click', () => setMinimized(false));

  on(closeButton, 'click', () => {
    if (!store.get('closable')) {
      notify({ title: 'Close disabled', description: 'Enable the close button in Settings to hide the window.', kind: 'warning', duration: 3 });
      return;
    }
    setWindowState(false);
  });

  on(relaunch, 'click', () => setWindowState(true));

  makeDraggable(windowEl, qs('#titlebar'), { onEnd: persistPosition });

  const modeSwitch = qs('#mode-switch');
  on(modeSwitch, 'click', () => {
    const next = store.get('theme') === 'light' ? 'dark' : 'light';
    applyTheme(next);
    applyVisualSettings();
    document.dispatchEvent(new CustomEvent('arena:icons'));
    notify({
      title: `${next === 'light' ? 'Light' : 'Dark'} mode enabled`,
      description: 'Interface surfaces and contrast were updated.',
      kind: 'info',
      duration: 3,
    });
  });

  document.addEventListener('arena:visual', () => {
    applyVisualSettings();
    document.dispatchEvent(new CustomEvent('arena:icons'));
  });
}

function initStateBindings() {
  initToggles();
  qsa('.switch[data-toggle]').forEach((node) => {
    bindToggle(node, (value) => {
      const key = node.dataset.toggle;
      if (key) store.set(key, value);
      applyVisualSettings();
      document.dispatchEvent(new CustomEvent('arena:visual'));
    });
  });

  document.addEventListener('arena:toggle', (event) => {
    const { key, value } = event.detail;
    if (!key) return;
    store.set(key, value);
    if (['compact', 'blur', 'animations'].includes(key)) applyVisualSettings();
  });

  document.addEventListener('arena:slider', (event) => {
    const { key, value } = event.detail;
    const node = qs(`[data-slider="${key}"]`);
    const storeKey = node?.dataset.store;
    if (storeKey) store.set(storeKey, value);
    applyVisualSettings();
  });

  document.addEventListener('arena:select', (event) => {
    const { id, value } = event.detail;
    if (id === 'theme-select') {
      applyTheme(String(value).toLowerCase());
      applyVisualSettings();
      notify({
        title: `${value} theme applied`,
        description: 'Colors, accents and surfaces were updated across the interface.',
        kind: 'success',
        duration: 3,
      });
    }
  });

  document.addEventListener('arena:keybind', (event) => {
    const { value } = event.detail;
    syncControls();
    notify({
      title: 'Keybind updated',
      description: `The shortcut was bound to ${value}.`,
      kind: 'success',
      duration: 3,
    });
  });

  document.addEventListener('arena:icons', hydrateIcons);
}

function initGlobalShortcuts(searchFocus) {
  window.addEventListener('keydown', (event) => {
    const tag = document.activeElement?.tagName;
    const typing = tag === 'INPUT' || tag === 'TEXTAREA';
    const recording = document.querySelector('.keybind.recording');
    if (typing || recording) return;

    const toggleBinding = store.get('toggleKeybind');
    const searchBinding = store.get('searchKeybind');

    if (toggleBinding && matchKeybinding(event, toggleBinding)) {
      event.preventDefault();
      const closed = windowEl.dataset.open === 'false';
      setWindowState(closed);
      return;
    }

    if (matchKeybinding(event, 'Ctrl K') || (searchBinding && matchKeybinding(event, searchBinding))) {
      event.preventDefault();
      setWindowState(true);
      searchFocus?.();
      return;
    }

    if (event.key === 'Escape') {
      document.dispatchEvent(new CustomEvent('arena:escape'));
    }
  });
}

function boot() {
  hydrateIcons();
  initTooltips();
  initToasts();
  applyStoredTheme();
  initRouter();
  initButtons();
  initStateBindings();
  initSliders();
  initDropdowns();
  initDropdownDismiss();
  initKeybinds();
  initKeybindRecorder();
  initSettingsPage();
  bindToastPosition();
  initPayrollTable();
  initDirectoryTable();
  initEmployeeActions();

  const chart = initExpenseChart();
  initAnalyticsChart();
  initDashboard();
  const search = initGlobalSearch();

  const searchInput = qs('#global-search');
  const focusSearch = () => {
    searchInput?.focus();
    searchInput?.select();
  };

  initWindowControls();
  initGlobalShortcuts(focusSearch);

  if (chart) {
    document.addEventListener('arena:page', (event) => {
      if (event.detail.page === 'dashboard') window.setTimeout(() => chart.focus(2, true), 120);
    });
    const recreate = debounce(() => window.dispatchEvent(new Event('resize')), 180);
    document.addEventListener('arena:visual', recreate);
    document.addEventListener('arena:theme', recreate);
  }

  syncControls();
  setWindowState(true);
  window.requestAnimationFrame(() => requestAnimationFrame(restorePosition));

  window.setTimeout(() => {
    notify({
      title: 'Arena Gui loaded',
      description: 'The premium interface is ready. Press Ctrl K to search.',
      kind: 'success',
      duration: 5,
    });
  }, 700);

  document.addEventListener('arena:escape', () => {
    document.querySelector('.chart-card.expanded')?.classList.remove('expanded');
    document.querySelector('.chart-backdrop')?.remove();
    if (searchInput?.value) {
      searchInput.value = '';
      search?.();
    }
  });

  window.addEventListener('resize', debounce(applyVisualSettings, 180));

  document.addEventListener('arena:page', (event) => {
    if (event.detail.page === 'settings') syncControls();
  });

  showPage('dashboard');
}

if (document.readyState === 'loading') {
  document.addEventListener('DOMContentLoaded', boot);
} else {
  boot();
}
