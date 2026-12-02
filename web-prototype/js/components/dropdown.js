import { qs, qsa, on } from '../core/dom.js';
import { iconSvg } from '../core/icons.js';

const openDropdowns = new Set();

export function closeAllDropdowns(except = null) {
  openDropdowns.forEach((node) => {
    if (node !== except) node.classList.remove('open');
  });
  if (!except) openDropdowns.clear();
}

export function initDropdowns(scope = document) {
  qsa('.dropdown', scope).forEach((node) => {
    if (node.dataset.bound === 'true') return;
    node.dataset.bound = 'true';
    const trigger = qs('[data-dropdown-trigger]', node);
    const label = qs('[data-dropdown-value]', node);
    const multi = node.classList.contains('multi');
    if (!trigger) return;

    qsa('.dropdown-item', node).forEach((item) => {
      if (!qs('.check', item)) {
        const check = document.createElement('span');
        check.className = 'check';
        check.innerHTML = iconSvg('check', 12);
        item.append(check);
      }
    });

    on(trigger, 'click', (event) => {
      event.stopPropagation();
      const willOpen = !node.classList.contains('open');
      closeAllDropdowns(node);
      node.classList.toggle('open', willOpen);
      if (willOpen) openDropdowns.add(node);
      else openDropdowns.delete(node);
    });

    qsa('.dropdown-item', node).forEach((item) => {
      on(item, 'click', (event) => {
        event.stopPropagation();
        if (multi) {
          item.classList.toggle('active');
          const selected = qsa('.dropdown-item.active', node).map((entry) => entry.dataset.value);
          if (label) label.textContent = selected.length ? `${selected.join(', ')}` : 'None selected';
          node.dispatchEvent(
            new CustomEvent('arena:select', {
              bubbles: true,
              detail: { id: node.id, value: selected, values: selected, multi: true },
            }),
          );
          return;
        }
        qsa('.dropdown-item', node).forEach((entry) => entry.classList.remove('active'));
        item.classList.add('active');
        if (label) label.textContent = item.dataset.value;
        node.classList.remove('open');
        openDropdowns.delete(node);
        node.dispatchEvent(
          new CustomEvent('arena:select', {
            bubbles: true,
            detail: { id: node.id, value: item.dataset.value, multi: false },
          }),
        );
      });
    });
  });
}

export function setDropdownValue(node, value) {
  if (!node) return;
  const label = qs('[data-dropdown-value]', node);
  qsa('.dropdown-item', node).forEach((item) => {
    item.classList.toggle('active', item.dataset.value === value);
  });
  if (label) label.textContent = value;
}

export function initDropdownDismiss() {
  document.addEventListener('click', () => closeAllDropdowns());
  document.addEventListener('keydown', (event) => {
    if (event.key === 'Escape') closeAllDropdowns();
  });
}
