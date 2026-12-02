import { qsa, on } from '../core/dom.js';
import { store } from '../core/state.js';
import { formatKeybinding } from '../core/shortcuts.js';

let recording = null;

function startRecording(node) {
  if (recording && recording !== node) stopRecording(recording, false);
  recording = node;
  node.classList.add('recording');
  const value = node.querySelector('.keybind-value');
  if (value) value.textContent = 'Press a key...';
}

function stopRecording(node, cancelled = true) {
  node.classList.remove('recording');
  const value = node.querySelector('.keybind-value');
  if (value) value.textContent = node.dataset.value || store.get(node.dataset.store) || 'Unbound';
  if (cancelled) recording = null;
}

export function initKeybinds(scope = document) {
  qsa('.keybind', scope).forEach((node) => {
    if (node.dataset.bound === 'true') return;
    node.dataset.bound = 'true';
    const stored = node.dataset.store ? store.get(node.dataset.store) : null;
    if (stored) node.dataset.value = stored;
    const value = node.querySelector('.keybind-value');
    if (value) value.textContent = node.dataset.value || 'Unbound';

    on(node, 'click', (event) => {
      event.stopPropagation();
      if (node.classList.contains('recording')) {
        stopRecording(node, true);
        recording = null;
        return;
      }
      startRecording(node);
    });
  });
}

export function initKeybindRecorder() {
  window.addEventListener(
    'keydown',
    (event) => {
      if (!recording) return;
      event.preventDefault();
      event.stopPropagation();
      if (event.key === 'Escape') {
        stopRecording(recording, true);
        recording = null;
        return;
      }
      const binding = formatKeybinding(event);
      if (!binding) return;
      const node = recording;
      node.dataset.value = binding;
      if (node.dataset.store) store.set(node.dataset.store, binding);
      stopRecording(node, false);
      recording = null;
      document.dispatchEvent(new CustomEvent('arena:keybind', { detail: { key: node.dataset.store, value: binding } }));
    },
    true,
  );

  document.addEventListener('pointerdown', (event) => {
    if (!recording) return;
    if (event.target.closest('.keybind') === recording) return;
    stopRecording(recording, true);
    recording = null;
  });
}

export function getBinding(node) {
  return node?.dataset.value || 'Unbound';
}
