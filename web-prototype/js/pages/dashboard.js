import { qs, on, clamp } from '../core/dom.js';
import { notify } from '../services/toast.js';
import { showPage } from '../core/router.js';
import { store } from '../core/state.js';

const TOTAL_EXPENSES = 3049;

function animateValue(node, target, duration = 900) {
  if (!node) return;
  const start = performance.now();
  const step = (now) => {
    const progress = clamp((now - start) / duration, 0, 1);
    const eased = 1 - Math.pow(1 - progress, 3);
    const value = target * eased;
    node.textContent = `$${(value / 1000).toFixed(3)}K`;
    if (progress < 1) requestAnimationFrame(step);
  };
  requestAnimationFrame(step);
}

export function initDashboard() {
  const statValue = qs('#stat-value');
  if (statValue) {
    statValue.textContent = '$0.000K';
    window.setTimeout(() => animateValue(statValue, TOTAL_EXPENSES), 240);
  }

  const delta = qs('#stat-delta');
  if (delta) {
    on(delta, 'click', () => {
      const positive = delta.classList.contains('up');
      delta.classList.toggle('up', !positive);
      delta.classList.toggle('down', positive);
      delta.innerHTML = `<i data-icon="arrow-${positive ? 'down' : 'up'}" class="icon"></i> ${positive ? '1.4%' : '2.3%'}`;
      document.dispatchEvent(new CustomEvent('arena:icons'));
    });
  }

  const report = qs('#report-button');
  if (report) {
    on(report, 'click', () => {
      notify({
        title: 'Report created',
        description: 'Payroll summary for May 2024 is ready in the reports folder.',
        kind: 'success',
      });
    });
  }

  const layout = qs('#layout-button');
  if (layout) {
    on(layout, 'click', () => {
      const compact = store.toggle('compact');
      document.dispatchEvent(new CustomEvent('arena:visual'));
      notify({
        title: compact ? 'Compact layout enabled' : 'Comfort layout enabled',
        description: compact ? 'Sections now use tighter spacing.' : 'Sections restored their default spacing.',
        kind: 'info',
        duration: 3,
      });
    });
  }

  const bell = qs('#bell-button');
  if (bell) {
    on(bell, 'click', () => {
      notify({
        title: '3 new notifications',
        description: 'Payroll for May 2024 finished processing with 2 pending reviews.',
        kind: 'info',
      });
    });
  }

  const chip = qs('#assistant-chip');
  if (chip) {
    on(chip, 'click', () => {
      notify({
        title: 'Arena Assistant',
        description: 'Ask about payroll trends, pending reviews or employee records.',
        kind: 'info',
      });
    });
  }

  const help = qs('#help-button');
  if (help) {
    on(help, 'click', () => {
      notify({
        title: 'Keyboard shortcuts',
        description: 'Ctrl K focuses search · Right Shift toggles the window · Esc closes overlays.',
        kind: 'info',
        duration: 6,
      });
    });
  }

  const seeAll = qs('.table-footer .table-footer-title');
  if (seeAll) {
    on(seeAll, 'click', () => showPage('employees'));
  }

  initTimeline();
}

function initTimeline() {
  const track = qs('.timeline-bar');
  const handle = qs('#timeline-handle');
  const fill = qs('#timeline-fill');
  const soft = qs('.timeline-soft');
  const hatch = qs('.timeline-hatch');
  const today = qs('.timeline-today');
  if (!track || !handle) return;

  let percent = 58;

  function apply(value, updateLabel = true) {
    percent = clamp(value, 12, 84);
    const softTo = Math.min(100, percent + 28);
    handle.style.setProperty('--at', `${percent}%`);
    fill?.style.setProperty('--progress', `${percent}%`);
    soft?.style.setProperty('--from', `${percent}%`);
    soft?.style.setProperty('--to', `${softTo}%`);
    hatch?.style.setProperty('--from', `${softTo}%`);
    today?.style.setProperty('--at', `${percent}%`);
    if (!updateLabel) return;
    const day = Math.round(1 + (percent / 100) * 30);
    const label = handle.querySelector('.timeline-handle-label');
    if (label) label.textContent = `${day}th`;
  }

  function commit(clientX) {
    const rect = track.getBoundingClientRect();
    apply(((clientX - rect.left) / rect.width) * 100);
  }

  on(track, 'pointerdown', (event) => {
    commit(event.clientX);
    const move = (moveEvent) => commit(moveEvent.clientX);
    const up = () => {
      track.removeEventListener('pointermove', move);
      track.removeEventListener('pointerup', up);
    };
    track.addEventListener('pointermove', move);
    track.addEventListener('pointerup', up);
  });

  apply(58, false);
}

export { animateValue };
