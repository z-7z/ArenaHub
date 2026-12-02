import { qs, qsa, el, on, formatCurrency, initials, avatarGradient } from '../core/dom.js';
import { filterRows } from '../services/search.js';
import { store } from '../core/state.js';
import { notify } from '../services/toast.js';

const EMPLOYEES = [
  { name: 'Darlene Stefey', role: 'Marketing', salary: 478.5, status: 'Paid', views: ['recent', 'employees'], department: 'Marketing' },
  { name: 'Darrell Steward', role: 'Customer Service', salary: 393.2, status: 'Pending', views: ['recent', 'employees'], department: 'Customer Service' },
  { name: 'Bessie Cooper', role: 'Reports', salary: 252.5, status: 'Paid', views: ['recent', 'attendance'], department: 'Reports' },
  { name: 'Marvin McKinney', role: 'Software Engineer', salary: 653.1, status: 'Paid', views: ['recent', 'employees', 'retirement'], department: 'Software Engineer' },
  { name: 'Kristin Watson', role: 'Software Engineer', salary: 712.4, status: 'Pending', views: ['employees'], department: 'Software Engineer' },
  { name: 'Cody Fisher', role: 'Marketing', salary: 486.0, status: 'Paid', views: ['employees', 'attendance'], department: 'Marketing' },
  { name: 'Esther Howard', role: 'Customer Service', salary: 331.8, status: 'Paid', views: ['attendance'], department: 'Customer Service' },
  { name: 'Jenny Wilson', role: 'Reports', salary: 288.3, status: 'Hold', views: ['attendance', 'retirement'], department: 'Reports' },
  { name: 'Guy Hawkins', role: 'Software Engineer', salary: 694.2, status: 'Paid', views: ['employees', 'retirement'], department: 'Software Engineer' },
  { name: 'Savannah Nguyen', role: 'Marketing', salary: 512.6, status: 'Pending', views: ['retirement'], department: 'Marketing' },
  { name: 'Cameron Williamson', role: 'Reports', salary: 402.1, status: 'Paid', views: ['attendance'], department: 'Reports' },
  { name: 'Leslie Alexander', role: 'Customer Service', salary: 364.9, status: 'Paid', views: ['employees', 'retirement'], department: 'Customer Service' },
  { name: 'Wade Warren', role: 'Design', salary: 548.7, status: 'Paid', views: ['recent', 'employees'], department: 'Design' },
  { name: 'Courtney Henry', role: 'Finance', salary: 621.3, status: 'Pending', views: ['employees'], department: 'Finance' },
  { name: 'Theresa Webb', role: 'Operations', salary: 459.4, status: 'Paid', views: ['attendance'], department: 'Operations' },
  { name: 'Ronald Richards', role: 'Human Resources', salary: 398.6, status: 'Hold', views: ['retirement'], department: 'Human Resources' },
];

const STATUS_CLASS = { Paid: 'paid', Pending: 'pending', Hold: 'hold' };
const DIRECTORY_PER_PAGE = 8;

function employeeCell(record) {
  return el('div', { class: 'employee' }, [
    el('div', {
      class: 'employee-avatar',
      style: { background: avatarGradient(record.name) },
      text: initials(record.name),
    }),
    el('div', { class: 'employee-text' }, [
      el('div', { class: 'employee-name', text: record.name }),
      el('div', { class: 'employee-role', text: record.role }),
    ]),
  ]);
}

function statusCell(status) {
  return el('span', { class: `status ${STATUS_CLASS[status] || 'paid'}`, text: status });
}

export function initPayrollTable() {
  const body = qs('#table-body');
  if (!body) return;
  const tabs = qs('#table-tabs');
  const search = qs('#table-search');
  const sortButton = qs('#sort-button');
  const sortMenu = qs('#sort-menu');
  const sortLabel = qs('#sort-label');
  const seeMore = qs('#see-more');
  const footerCount = qs('.table-footer .muted');
  const sortWrap = sortButton.parentElement;

  let view = store.get('tableTab') || 'recent';
  let sortKey = store.get('sort') || 'name';
  let direction = 1;
  let expanded = false;

  const labelFor = (key) => ({ name: 'Name', salary: 'Salary', status: 'Status' })[key] || 'Sort by';

  function rowsForView() {
    const base = EMPLOYEES.filter((record) => record.views.includes(view));
    const searched = filterRows(base, search.value, ['name', 'role']);
    const sorted = [...searched].sort((a, b) => {
      if (sortKey === 'salary') return (a.salary - b.salary) * direction;
      if (sortKey === 'status') return a.status.localeCompare(b.status) * direction;
      return a.name.localeCompare(b.name) * direction;
    });
    return sorted;
  }

  function render() {
    const rows = rowsForView();
    const visible = expanded ? rows : rows.slice(0, 4);
    body.replaceChildren();

    if (!visible.length) {
      body.append(el('div', { class: 'table-empty', text: 'No employees match this search.' }));
    }

    visible.forEach((record) => {
      body.append(
        el('div', { class: 'table-row' }, [
          employeeCell(record),
          el('div', { class: 'salary', text: formatCurrency(record.salary) }),
          statusCell(record.status),
        ]),
      );
    });

    if (seeMore) {
      seeMore.textContent = expanded ? 'Show Less' : 'See More';
      seeMore.style.display = rows.length > 4 ? '' : 'none';
    }
    if (footerCount) {
      footerCount.textContent = `${rows.length} record${rows.length === 1 ? '' : 's'} in this cycle`;
    }
    sortLabel.textContent = `${labelFor(sortKey)} ${direction === 1 ? '↑' : '↓'}`;
  }

  if (tabs) {
    qsa('.mini-tab', tabs).forEach((tab) => {
      tab.classList.toggle('active', tab.dataset.view === view);
      on(tab, 'click', () => {
        qsa('.mini-tab', tabs).forEach((entry) => entry.classList.remove('active'));
        tab.classList.add('active');
        view = tab.dataset.view;
        expanded = false;
        store.set('tableTab', view);
        render();
      });
    });
  }

  if (search) on(search, 'input', render);

  if (sortButton) {
    on(sortButton, 'click', (event) => {
      event.stopPropagation();
      sortWrap.classList.toggle('open');
    });
    document.addEventListener('click', () => sortWrap.classList.remove('open'));
  }

  qsa('.dropdown-item', sortMenu || document.createElement('div')).forEach((item) => {
    on(item, 'click', (event) => {
      event.stopPropagation();
      if (item.dataset.sort === sortKey) direction *= -1;
      else direction = 1;
      sortKey = item.dataset.sort;
      qsa('.dropdown-item', sortMenu).forEach((entry) => entry.classList.toggle('active', entry === item));
      store.set('sort', sortKey);
      sortWrap.classList.remove('open');
      render();
    });
  });

  if (seeMore) {
    on(seeMore, 'click', () => {
      expanded = !expanded;
      render();
    });
  }

  render();
  return { render };
}

export function initDirectoryTable() {
  const body = qs('#directory-body');
  if (!body) return;
  const search = qs('#directory-search');
  const count = qs('#directory-count');
  const pageLabel = qs('#page-label');
  const prev = qs('#page-prev');
  const next = qs('#page-next');
  const filter = qs('#department-filter');

  let page = Number(store.get('directoryPage')) || 1;
  let department = store.get('department') || 'All departments';

  function data() {
    const filtered = EMPLOYEES.filter((record) => department === 'All departments' || record.department === department);
    return filterRows(filtered, search.value, ['name', 'role', 'department']).sort((a, b) => a.name.localeCompare(b.name));
  }

  function render() {
    const rows = data();
    const pages = Math.max(1, Math.ceil(rows.length / DIRECTORY_PER_PAGE));
    page = Math.min(page, pages);
    const start = (page - 1) * DIRECTORY_PER_PAGE;
    const visible = rows.slice(start, start + DIRECTORY_PER_PAGE);

    body.replaceChildren();
    if (!visible.length) {
      body.append(el('div', { class: 'table-empty', text: 'No employees found for this filter.' }));
    }
    visible.forEach((record) => {
      body.append(
        el('div', { class: 'table-row' }, [
          employeeCell(record),
          el('span', { class: 'department-chip', text: record.department }),
          el('div', { class: 'salary', text: formatCurrency(record.salary) }),
          statusCell(record.status),
        ]),
      );
    });

    if (count) count.textContent = `${rows.length} employees · page ${page} of ${pages}`;
    if (pageLabel) pageLabel.textContent = `${page} / ${pages}`;
    if (prev) prev.disabled = page <= 1;
    if (next) next.disabled = page >= pages;
    store.set('directoryPage', page);
  }

  if (search) on(search, 'input', () => {
    page = 1;
    render();
  });

  on(prev, 'click', () => {
    page = Math.max(1, page - 1);
    render();
  });

  on(next, 'click', () => {
    page += 1;
    render();
  });

  if (filter) {
    filter.addEventListener('arena:select', (event) => {
      department = event.detail.value;
      page = 1;
      store.set('department', department);
      render();
    });
  }

  render();
  return { render };
}

export function initEmployeeActions() {
  const addEmployee = qs('#add-employee');
  if (addEmployee) {
    on(addEmployee, 'click', () => {
      notify({
        title: 'Invite created',
        description: 'A new employee invitation is ready to be shared.',
        kind: 'success',
      });
    });
  }
}

export { EMPLOYEES };
