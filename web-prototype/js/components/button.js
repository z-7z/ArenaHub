import { qsa, on } from '../core/dom.js';

export function initButtons(scope = document) {
  qsa('.button, .icon-button', scope).forEach((node) => {
    if (node.dataset.ripple === 'true') return;
    node.dataset.ripple = 'true';
    on(node, 'pointerdown', (event) => {
      if (node.disabled) return;
      const rect = node.getBoundingClientRect();
      const wave = document.createElement('span');
      const size = Math.max(rect.width, rect.height) * 1.6;
      wave.className = 'ripple';
      wave.style.width = `${size}px`;
      wave.style.height = `${size}px`;
      wave.style.left = `${event.clientX - rect.left - size / 2}px`;
      wave.style.top = `${event.clientY - rect.top - size / 2}px`;
      node.append(wave);
      window.setTimeout(() => wave.remove(), 520);
    });
  });
}
