import { qs, qsa, on } from '../core/dom.js';

let emptyState = null;

function ensureEmptyState(scope) {
  if (!emptyState) {
    emptyState = document.createElement('div');
    emptyState.className = 'search-empty card';
    emptyState.innerHTML =
      '<p class="card-title">No matches found</p><p class="card-subtitle">Try a different keyword, or clear the search field.</p>';
    emptyState.style.display = 'none';
    emptyState.style.alignItems = 'flex-start';
    emptyState.style.gridColumn = '1 / -1';
    emptyState.style.gap = '4px';
  }
  if (emptyState.parentElement !== scope) scope.append(emptyState);
  return emptyState;
}

export function initGlobalSearch() {
  const input = qs('#global-search');
  if (!input) return;

  const run = () => {
    const query = input.value.trim().toLowerCase();
    const activePage = qs('.page.active');
    if (!activePage) return;
    const scoped = qsa('[data-search]', activePage);
    const cards = scoped.length ? scoped : qsa('.card:not(.search-empty)', activePage);
    const empty = ensureEmptyState(activePage);
    let matches = 0;

    cards.forEach((card) => {
      const haystack = `${card.dataset.search} ${card.textContent}`.toLowerCase();
      const visible = !query || haystack.includes(query);
      card.style.display = visible ? '' : 'none';
      if (visible) matches += 1;
    });

    empty.style.display = query && cards.length && matches === 0 ? 'flex' : 'none';
    activePage.dataset.searchActive = query ? 'true' : 'false';

    const pageId = activePage.dataset.page;
    const tableSearch = pageId === 'employees' ? qs('#directory-search') : pageId === 'dashboard' ? qs('#table-search') : null;
    if (tableSearch && tableSearch.value !== input.value) {
      tableSearch.value = input.value;
      tableSearch.dispatchEvent(new Event('input', { bubbles: true }));
    }
  };

  on(input, 'input', run);
  on(input, 'keydown', (event) => {
    if (event.key === 'Escape') {
      input.value = '';
      run();
      input.blur();
    }
  });
  document.addEventListener('arena:page', () => {
    if (input.value) run();
  });
  return run;
}

export function filterRows(rows, query, fields = ['name', 'role', 'department']) {
  const needle = query.trim().toLowerCase();
  if (!needle) return rows;
  return rows.filter((row) => fields.some((field) => String(row[field] || '').toLowerCase().includes(needle)));
}
