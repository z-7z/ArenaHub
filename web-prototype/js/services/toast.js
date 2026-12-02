import { qs, escapeHtml } from '../core/dom.js';
import { store } from '../core/state.js';
import { iconSvg } from '../core/icons.js';

const KIND_ICON = {
  info: 'sparkle',
  success: 'check',
  warning: 'bell',
  error: 'close',
  message: 'mail',
};

const MAX_VISIBLE = 4;
let stack = null;

function ensureStack() {
  if (!stack) stack = qs('#toast-stack');
  return stack;
}

export function setToastPosition(position) {
  const node = ensureStack();
  if (!node) return;
  const slug = position.toLowerCase().replace(/\s+/g, '-');
  node.dataset.position = slug;
}

export function notify({ title = 'Notification', description = '', kind = 'info', duration = null } = {}) {
  const node = ensureStack();
  if (!node) return null;

  const seconds = Number(duration ?? store.get('toastDuration')) || 5;
  const toast = document.createElement('div');
  toast.className = 'toast';
  toast.dataset.kind = kind;
  toast.innerHTML = `
    <span class="toast-icon">${iconSvg(KIND_ICON[kind] || KIND_ICON.info)}</span>
    <div class="toast-body">
      <strong>${escapeHtml(title)}</strong>
      ${description ? `<p>${escapeHtml(description)}</p>` : ''}
    </div>
    <button class="toast-close" type="button" aria-label="Dismiss notification">${iconSvg('close')}</button>
    <span class="toast-progress" style="animation-duration:${seconds}s"></span>
  `;

  node.append(toast);
  while (node.children.length > MAX_VISIBLE) node.firstElementChild.remove();

  let closed = false;
  const close = () => {
    if (closed) return;
    closed = true;
    toast.classList.add('out');
    window.setTimeout(() => toast.remove(), 240);
  };

  toast.querySelector('.toast-close').addEventListener('click', close);
  const timer = window.setTimeout(close, seconds * 1000);
  toast.addEventListener('pointerenter', () => {
    window.clearTimeout(timer);
    const progress = toast.querySelector('.toast-progress');
    if (progress) progress.style.animationPlayState = 'paused';
  });
  toast.addEventListener('pointerleave', close);

  return { close, element: toast };
}

export function initToasts() {
  setToastPosition(store.get('toastPosition'));
}
