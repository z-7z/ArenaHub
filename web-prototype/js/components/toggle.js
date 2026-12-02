import { qsa, on } from '../core/dom.js';
import { store } from '../core/state.js';

export function initToggles(scope = document) {
  qsa('.switch[data-toggle]', scope).forEach((node) => {
    const key = node.dataset.toggle;
    if (key in store.defaults) node.dataset.on = String(Boolean(store.get(key)));
  });
}

export function bindToggle(node, onChange) {
  if (!node || node.dataset.bound === 'true') return;
  node.dataset.bound = 'true';
  on(node, 'click', (event) => {
    event.preventDefault();
    const next = node.dataset.on !== 'true';
    node.dataset.on = String(next);
    onChange?.(next);
    document.dispatchEvent(
      new CustomEvent('arena:toggle', { detail: { key: node.dataset.toggle, value: next } }),
    );
  });
}

export function setToggle(node, value) {
  if (!node) return;
  node.dataset.on = String(Boolean(value));
}
