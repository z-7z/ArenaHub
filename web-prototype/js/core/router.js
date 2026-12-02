import { qs, qsa, on } from './dom.js';

const PAGE_LABELS = {
  dashboard: 'Dashboard',
  analytics: 'Analytics',
  employees: 'Employees',
  components: 'Components',
  settings: 'Settings',
};

export function showPage(id) {
  const page = qs(`.page[data-page="${id}"]`);
  if (!page) return;
  qsa('.page').forEach((node) => node.classList.toggle('active', node === page));
  qsa('.rail-item[data-page]').forEach((node) => node.classList.toggle('active', node.dataset.page === id));
  const label = qs('#status-page');
  if (label) label.textContent = PAGE_LABELS[id] || id;
  const viewport = qs('#viewport');
  if (viewport) viewport.scrollTop = 0;
  document.dispatchEvent(new CustomEvent('arena:page', { detail: { page: id } }));
}

export function initRouter() {
  qsa('.rail-item[data-page]').forEach((node) => {
    on(node, 'click', () => showPage(node.dataset.page));
  });
  const params = new URLSearchParams(window.location.search);
  const initial = params.get('page');
  if (initial && PAGE_LABELS[initial]) showPage(initial);
}
