import { qs, qsa, on, clamp } from '../core/dom.js';

export function setSliderValue(node, value, options = {}) {
  if (!node) return;
  const min = Number(node.dataset.min) || 0;
  const max = Number(node.dataset.max) || 100;
  const step = Number(node.dataset.step) || 1;
  const snapped = Math.round((clamp(Number(value), min, max) - min) / step) * step + min;
  const percent = ((snapped - min) / (max - min)) * 100;
  node.dataset.value = String(snapped);
  const fill = qs('.slider-fill', node);
  const thumb = qs('.slider-thumb', node);
  if (fill) fill.style.width = `${percent}%`;
  if (thumb) thumb.style.left = `${percent}%`;
  const targetId = node.dataset.target;
  const container = node.closest('.slider-block') || node.parentElement;
  const chip = targetId ? qs(`#${targetId}`) : qs('.value-chip', container);
  const suffix = node.dataset.suffix || '';
  if (chip) chip.textContent = `${snapped}${suffix}`;
  if (options.emit) {
    document.dispatchEvent(
      new CustomEvent('arena:slider', {
        detail: { key: node.dataset.slider, value: snapped, percent },
      }),
    );
  }
  return snapped;
}

export function initSliders(scope = document) {
  qsa('[data-slider]', scope).forEach((node) => {
    if (node.dataset.bound === 'true') return;
    node.dataset.bound = 'true';
    setSliderValue(node, node.dataset.value || node.dataset.min || 0);

    const commit = (clientX) => {
      const rect = node.getBoundingClientRect();
      const min = Number(node.dataset.min) || 0;
      const max = Number(node.dataset.max) || 100;
      const ratio = clamp((clientX - rect.left) / rect.width, 0, 1);
      const value = min + ratio * (max - min);
      setSliderValue(node, value, { emit: true });
    };

    on(node, 'pointerdown', (event) => {
      node.classList.add('dragging');
      node.setPointerCapture?.(event.pointerId);
      commit(event.clientX);
      const move = (moveEvent) => commit(moveEvent.clientX);
      const up = () => {
        node.classList.remove('dragging');
        node.removeEventListener('pointermove', move);
        node.removeEventListener('pointerup', up);
      };
      node.addEventListener('pointermove', move);
      node.addEventListener('pointerup', up);
    });

    on(node, 'keydown', (event) => {
      const step = Number(node.dataset.step) || 1;
      const current = Number(node.dataset.value);
      if (event.key === 'ArrowRight' || event.key === 'ArrowUp') {
        event.preventDefault();
        setSliderValue(node, current + step, { emit: true });
      }
      if (event.key === 'ArrowLeft' || event.key === 'ArrowDown') {
        event.preventDefault();
        setSliderValue(node, current - step, { emit: true });
      }
    });
  });
}
