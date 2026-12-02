const KEY_LABELS = {
  ' ': 'Space',
  ArrowUp: 'Up',
  ArrowDown: 'Down',
  ArrowLeft: 'Left',
  ArrowRight: 'Right',
  Control: 'Ctrl',
  Escape: 'Esc',
};

export function formatKeybinding(event) {
  if (event.key === 'Shift' && event.location === 2) return 'Right Shift';
  if (event.key === 'Shift' && event.location === 1) return 'Left Shift';
  if (['Control', 'Shift', 'Alt', 'Meta'].includes(event.key)) return null;
  const parts = [];
  if (event.ctrlKey) parts.push('Ctrl');
  if (event.altKey) parts.push('Alt');
  if (event.shiftKey && event.key.length > 1) parts.push('Shift');
  if (event.metaKey) parts.push('Meta');

  let key = event.key;
  if (key.length === 1) key = key.toUpperCase();
  else key = KEY_LABELS[key] || key.replace('Key', '').replace('Digit', '');
  parts.push(key);
  return parts.join(' ');
}

export function matchKeybinding(event, binding) {
  if (!binding) return false;
  const parts = binding.split(' ');
  const key = parts[parts.length - 1];
  const ctrl = parts.includes('Ctrl');
  const alt = parts.includes('Alt');
  const shift = parts.includes('Shift') || binding === 'Left Shift' || binding === 'Right Shift';

  if (ctrl !== event.ctrlKey || alt !== event.altKey) return false;

  if (binding === 'Right Shift') return event.key === 'Shift' && event.location === 2;
  if (binding === 'Left Shift') return event.key === 'Shift' && event.location === 1;
  if (shift && !event.shiftKey) return false;

  let eventKey = event.key.length === 1 ? event.key.toUpperCase() : event.key;
  if (event.location === 3) return false;
  if (eventKey === ' ') eventKey = 'Space';
  return eventKey === key;
}
