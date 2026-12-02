import { clamp } from './dom.js';

const IGNORE = 'button, input, label, select, textarea, a, .search-field, .dropdown, .window-control';

export function makeDraggable(windowEl, handle, options = {}) {
  if (!windowEl || !handle) return () => {};
  let dragging = false;
  let offsetX = 0;
  let offsetY = 0;

  const stage = windowEl.parentElement;

  const onPointerMove = (event) => {
    if (!dragging) return;
    const stageRect = stage.getBoundingClientRect();
    const maxLeft = stageRect.width - windowEl.offsetWidth;
    const maxTop = stageRect.height - windowEl.offsetHeight;
    const left = clamp(event.clientX - stageRect.left - offsetX, 0, Math.max(0, maxLeft));
    const top = clamp(event.clientY - stageRect.top - offsetY, 0, Math.max(0, maxTop));
    windowEl.style.left = `${left}px`;
    windowEl.style.top = `${top}px`;
  };

  const stop = () => {
    dragging = false;
    windowEl.classList.remove('dragging');
    document.removeEventListener('pointermove', onPointerMove);
    document.removeEventListener('pointerup', stop);
    options.onEnd?.(windowEl.getBoundingClientRect());
  };

  const start = (event) => {
    if (event.button !== 0) return;
    if (event.target.closest(IGNORE)) return;
    if (windowEl.dataset.minimized === 'true') return;
    if (window.innerWidth <= 920) return;
    const rect = windowEl.getBoundingClientRect();
    const stageRect = stage.getBoundingClientRect();
    windowEl.style.position = 'absolute';
    windowEl.style.left = `${rect.left - stageRect.left}px`;
    windowEl.style.top = `${rect.top - stageRect.top}px`;
    windowEl.style.margin = '0';
    offsetX = event.clientX - rect.left;
    offsetY = event.clientY - rect.top;
    dragging = true;
    windowEl.classList.add('dragging');
    document.addEventListener('pointermove', onPointerMove);
    document.addEventListener('pointerup', stop);
    event.preventDefault();
  };

  handle.addEventListener('pointerdown', start);

  return () => {
    handle.removeEventListener('pointerdown', start);
    stop();
  };
}

export function resetPosition(windowEl) {
  if (!windowEl) return;
  windowEl.style.position = '';
  windowEl.style.left = '';
  windowEl.style.top = '';
  windowEl.style.margin = '';
}
