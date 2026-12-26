// The default speed for every video. The work is done by Video Speed Controller (github.com/igrigorik/videospeed, MIT),
// the open source code behind the Safari app of that name; these first lines give it its settings.
// Running this again in the same page changes the speed there.
(() => {
  const root = document.documentElement, mark = Symbol.for('autopsy.speed');
  if (!root || location.host === '127.0.0.1:8866') return;
  const again = window[mark];
  if (again) {
    again.speed = AUTOPSY_SPEED;
    root.dispatchEvent(new CustomEvent('VSC_MESSAGE', { detail: { type: 'VSC_TEARDOWN' } }));
  } else {
    const choice = { speed: AUTOPSY_SPEED };
    Object.defineProperty(window, mark, { value: choice });
    // No buttons on the videos, no keys, and music stays as it is.
    root.addEventListener('VSC_REQUEST_SETTINGS', () => root.dispatchEvent(new CustomEvent('VSC_SETTINGS_READY', { detail: { settings: {
      initialSpeed: choice.speed, startHidden: true, audioBoolean: false, keyBindings: [{ action: 'display', code: 'None', value: 0 }],
    } } })));
  }
  const requestIdleCallback = window.requestIdleCallback ? (f, o) => window.requestIdleCallback(f, o) : (f) => setTimeout(() => f({ didTimeout: true, timeRemaining: () => 8 }), 1);
