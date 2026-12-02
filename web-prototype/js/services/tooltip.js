import { qs } from '../core/dom.js';

let tooltipEl = null;
let activeTarget = null;
let hideTimer = 0;
let showTimer = 0;

export function initTooltips() {
  tooltipEl = qs('#tooltip');
  if (!tooltipEl) return;

  document.addEventListener('pointerover', (event) => {
    const target = event.target.closest('[data-tooltip]');
    if (!target || target === activeTarget) return;
    activeTarget = target;
    clearTimeout(hideTimer);
    clearTimeout(showTimer);
    showTimer = window.setTimeout(() => show(target), 140);
  });

  document.addEventListener('pointerout', (event) => {
    const target = event.target.closest('[data-tooltip]');
    if (!target || target !== activeTarget) return;
    if (event.relatedTarget && target.contains(event.relatedTarget)) return;
    activeTarget = null;
    clearTimeout(showTimer);
    hide();
  });

  document.addEventListener('pointerdown', () => {
    clearTimeout(showTimer);
    activeTarget = null;
    hide();
  });

  document.addEventListener('keydown', (event) => {
    if (event.key === 'Escape') hide();
  });

  window.addEventListener('scroll', hide, true);
}

function show(target) {
  const label = target.getAttribute('data-tooltip');
  if (!label || !tooltipEl) return;
  tooltipEl.textContent = label;
  tooltipEl.classList.add('visible');
  const rect = target.getBoundingClientRect();
  const tipRect = tooltipEl.getBoundingClientRect();
  let left = rect.left + rect.width / 2 - tipRect.width / 2;
  let top = rect.top - tipRect.height - 8;
  if (top < 8) top = rect.bottom + 8;
  left = Math.max(8, Math.min(window.innerWidth - tipRect.width - 8, left));
  tooltipEl.style.left = `${left}px`;
  tooltipEl.style.top = `${top}px`;
}

function hide() {
  if (!tooltipEl) return;
  tooltipEl.classList.remove('visible');
}
