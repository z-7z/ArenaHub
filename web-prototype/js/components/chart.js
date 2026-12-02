import { qs, el, clamp, formatCurrency, on } from '../core/dom.js';
import { iconSvg } from '../core/icons.js';
import { notify } from '../services/toast.js';

const TIMEFRAMES = [
  {
    id: '9m',
    label: 'Last 9 months',
    months: [
      { label: 'Jan', value: 2380, month: 'January 2024' },
      { label: 'Feb', value: 2510, month: 'February 2024' },
      { label: 'Mar', value: 3049, month: 'March 2024' },
      { label: 'Apr', value: 2870, month: 'April 2024' },
      { label: 'May', value: 2600, month: 'May 2024' },
      { label: 'Jun', value: 2910, month: 'June 2024' },
      { label: 'Jul', value: 2760, month: 'July 2024' },
      { label: 'Aug', value: 2984, month: 'August 2024' },
      { label: 'Sep', value: 2895, month: 'September 2024' },
    ],
  },
  {
    id: '6m',
    label: 'Last 6 months',
    months: [
      { label: 'Apr', value: 2870, month: 'April 2024' },
      { label: 'May', value: 2600, month: 'May 2024' },
      { label: 'Jun', value: 2910, month: 'June 2024' },
      { label: 'Jul', value: 2760, month: 'July 2024' },
      { label: 'Aug', value: 2984, month: 'August 2024' },
      { label: 'Sep', value: 2895, month: 'September 2024' },
    ],
  },
  {
    id: '12m',
    label: 'Last 12 months',
    months: [
      { label: 'Oct', value: 2410, month: 'October 2023' },
      { label: 'Nov', value: 2560, month: 'November 2023' },
      { label: 'Dec', value: 3120, month: 'December 2023' },
      { label: 'Jan', value: 2380, month: 'January 2024' },
      { label: 'Feb', value: 2510, month: 'February 2024' },
      { label: 'Mar', value: 3049, month: 'March 2024' },
      { label: 'Apr', value: 2870, month: 'April 2024' },
      { label: 'May', value: 2600, month: 'May 2024' },
      { label: 'Jun', value: 2910, month: 'June 2024' },
      { label: 'Jul', value: 2760, month: 'July 2024' },
      { label: 'Aug', value: 2984, month: 'August 2024' },
      { label: 'Sep', value: 2895, month: 'September 2024' },
    ],
  },
];

const BREAKDOWN = [
  { key: 'base', label: 'Base Salary', color: 'var(--accent-soft)' },
  { key: 'overtime', label: 'Overtime', color: 'var(--accent-2)' },
  { key: 'bonus', label: 'Bonuses', color: 'var(--accent)' },
];

function breakdownFor(month) {
  if (month.label === 'Mar') {
    return { base: 2378.22, overtime: 467.94, bonus: 182.94 };
  }
  return {
    base: month.value * 0.781,
    overtime: month.value * 0.153,
    bonus: month.value * 0.066,
  };
}

export function initExpenseChart() {
  const root = qs('#expense-chart');
  if (!root) return null;

  const barsHost = qs('#chart-bars', root);
  const axisHost = qs('#chart-axis', root);
  const tooltip = qs('#chart-tooltip', root);
  const tooltipMonth = qs('#tooltip-month', root);
  const tooltipRows = qs('#tooltip-rows', root);
  const play = el('span', { class: 'chart-play', html: iconSvg('play', 7) });
  const card = root.closest('.chart-card');

  let timeframe = TIMEFRAMES[0];
  let activeIndex = 2;
  let pinned = true;

  const barNodes = [];

  function renderTooltip(index) {
    const month = timeframe.months[index];
    if (!month) return;
    tooltipMonth.textContent = `${month.month}`;
    const values = breakdownFor(month);
    tooltipRows.replaceChildren(
      ...BREAKDOWN.map((entry) =>
        el('div', { class: 'tooltip-row' }, [
          el('span', { class: 'dot', style: { background: entry.color } }),
          el('span', { class: 'name', text: entry.label }),
          el('strong', { text: formatCurrency(values[entry.key]) }),
        ]),
      ),
    );
  }

  function positionTooltip(index) {
    const column = barNodes[index];
    if (!column || !tooltip) return;
    const chartRect = root.getBoundingClientRect();
    const colRect = column.getBoundingClientRect();
    const width = tooltip.offsetWidth || 186;
    const center = colRect.left - chartRect.left + colRect.width / 2;
    const left = clamp(center - width / 2, 0, Math.max(0, chartRect.width - width));
    tooltip.style.left = `${left}px`;
    tooltip.style.top = '2px';

    const barRect = column.querySelector('.chart-bar').getBoundingClientRect();
    play.style.left = `${center - 16}px`;
    play.style.top = `${barRect.top - chartRect.top + 18}px`;
  }

  function focus(index, pinnedState = false) {
    activeIndex = clamp(index, 0, timeframe.months.length - 1);
    pinned = pinnedState;
    barNodes.forEach((node, i) => node.classList.toggle('active', i === activeIndex));
    axisHost.querySelectorAll('span').forEach((node, i) => node.classList.toggle('active', i === activeIndex));
    renderTooltip(activeIndex);
    positionTooltip(activeIndex);
    tooltip.classList.add('visible');
    play.classList.add('visible');
  }

  function render(current) {
    timeframe = current;
    barsHost.replaceChildren();
    axisHost.replaceChildren();
    barNodes.length = 0;

    const max = Math.max(...timeframe.months.map((month) => month.value));
    timeframe.months.forEach((month, index) => {
      const column = el('div', {
        class: 'chart-col',
        dataset: { index: String(index) },
        title: `${month.month} · ${formatCurrency(month.value)}`,
      });
      const bar = el('div', { class: 'chart-bar', style: { '--h': `${Math.round((month.value / max) * 92) + 6}%` } });
      column.append(bar);
      barsHost.append(column);
      barNodes.push(column);
      axisHost.append(el('span', { text: month.label }));

      on(column, 'pointerenter', () => {
        focus(index, false);
      });
      on(column, 'click', () => {
        focus(index, true);
      });
    });

    barsHost.append(play);
    const target = Math.min(2, timeframe.months.length - 1);
    requestAnimationFrame(() => focus(target, true));
  }

  root.addEventListener('pointerleave', () => {
    if (pinned) return;
    focus(activeIndex, true);
  });

  render(TIMEFRAMES[0]);
  window.addEventListener('resize', () => positionTooltip(activeIndex));

  const expandButton = qs('[data-chart-expand]', card);
  const optionsButton = qs('[data-chart-options]', card);

  function closeExpanded() {
    card.classList.remove('expanded');
    document.querySelector('.chart-backdrop')?.remove();
    requestAnimationFrame(() => positionTooltip(activeIndex));
  }

  if (expandButton) {
    on(expandButton, 'click', () => {
      if (card.classList.contains('expanded')) {
        closeExpanded();
        return;
      }
      const backdrop = el('div', { class: 'chart-backdrop' });
      on(backdrop, 'click', closeExpanded);
      qs('#window').append(backdrop);
      card.classList.add('expanded');
      requestAnimationFrame(() => positionTooltip(activeIndex));
    });
  }

  if (optionsButton) {
    on(optionsButton, 'click', () => {
      const index = TIMEFRAMES.findIndex((item) => item.id === timeframe.id);
      const next = TIMEFRAMES[(index + 1) % TIMEFRAMES.length];
      render(next);
      requestAnimationFrame(() => positionTooltip(activeIndex));
      notify({
        title: 'Chart range updated',
        description: `Showing ${next.label.toLowerCase()} of payroll expenses.`,
        kind: 'info',
        duration: 3,
      });
    });
  }

  document.addEventListener('keydown', (event) => {
    if (event.key === 'Escape') closeExpanded();
  });

  return { render, focus, get timeframe() { return timeframe; } };
}

export function initAnalyticsChart() {
  const host = qs('#analytics-bars');
  if (!host) return;
  const data = [
    { label: 'Jan', base: 62, extra: 34 },
    { label: 'Feb', base: 70, extra: 42 },
    { label: 'Mar', base: 88, extra: 54 },
    { label: 'Apr', base: 74, extra: 40 },
    { label: 'May', base: 66, extra: 36 },
    { label: 'Jun', base: 80, extra: 48 },
    { label: 'Jul', base: 72, extra: 38 },
  ];
  data.forEach((entry) => {
    host.append(
      el('div', { class: 'dual-col' }, [
        el('div', { class: 'dual-bar', style: { '--h': `${entry.base}%` } }),
        el('div', { class: 'dual-bar soft', style: { '--h': `${entry.extra}%` } }),
        el('span', { text: entry.label }),
      ]),
    );
  });
  host.parentElement.classList.add('bars-dual-wrap');

  const legendHost = qs('#donut-legend');
  if (!legendHost) return;
  const departments = [
    { name: 'Engineering', share: '38%', color: 'var(--accent)' },
    { name: 'Marketing', share: '24%', color: 'var(--accent-2)' },
    { name: 'Operations', share: '20%', color: '#6366f1' },
    { name: 'Support', share: '18%', color: 'var(--surface-3)' },
  ];
  departments.forEach((department) => {
    legendHost.append(
      el('div', { class: 'donut-item' }, [
        el('i', { style: { background: department.color } }),
        el('span', { text: department.name }),
        el('strong', { text: department.share }),
      ]),
    );
  });
}

