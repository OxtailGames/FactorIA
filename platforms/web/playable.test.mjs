// Tests of the playable ad wrapper's logic (the fa-playable-core script of platforms/web/playable.html) in Node, against a fake
// window with a fake mraid: no browser needed. ctest runs it when Node.js 20 or newer is found (tools/common/CMakeLists.txt).
//   node --test platforms/web/playable.test.mjs
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import test from 'node:test';
import { fileURLToPath } from 'node:url';

const here = path.dirname(fileURLToPath(import.meta.url));
const html = fs.readFileSync(path.join(here, 'playable.html'), 'utf8');
const match = /<script id="fa-playable-core">([\s\S]*?)<\/script>/.exec(html);
assert.ok(match, 'the template has the fa-playable-core script');
const FaPlayable = new Function('window', 'globalThis', match[1] + '\nreturn globalThis.FaPlayable;');

function fakeUi() {
  const calls = [];
  const rec = (name) => (...a) => calls.push([name, ...a]);
  return {
    calls,
    setPaused: rec('setPaused'), setSize: rec('setSize'), showHint: rec('showHint'), hideHint: rec('hideHint'),
    showInstallButton: rec('showInstallButton'), hideInstallButton: rec('hideInstallButton'), showEndCard: rec('showEndCard'),
  };
}

function fakeWindow(extra = {}) {
  const calls = [];
  const win = {
    calls,
    console: { warn: (t) => calls.push(['warn', t]) },
    navigator: { userAgent: 'Mozilla/5.0 (Linux; Android 14)', maxTouchPoints: 5 },
    open: (url, target) => calls.push(['window.open', url, target]),
    setTimeout: (fn, ms) => { win.timers.push({ fn, ms }); return win.timers.length; },
    timers: [],
    ...extra,
  };
  win.parent = win;
  return win;
}

function fakeMraid(state = 'loading', viewable = false) {
  const listeners = {};
  const m = {
    calls: [],
    getState: () => state,
    isViewable: () => viewable,
    getMaxSize: () => ({ width: 360, height: 640 }),
    addEventListener: (ev, fn) => { (listeners[ev] ||= []).push(fn); },
    open: (url) => m.calls.push(['open', url]),
    expand: () => m.calls.push(['expand']),
    resize: () => m.calls.push(['resize']),
    close: () => m.calls.push(['close']),
    fire: (ev, ...args) => (listeners[ev] || []).forEach((fn) => fn(...args)),
    setState: (s) => { state = s; },
    setViewable: (v) => { viewable = v; },
  };
  return m;
}

const make = (win, config = {}, ui = fakeUi()) => ({
  ui,
  win,
  p: FaPlayable(win, win).create({ win, config: { storeUrl: 'store://x', ...config }, ui, now: () => win.now || 0 }),
});

test('mraid: waits for ready and for isViewable() before starting, never expands, resizes or closes', () => {
  const mraid = fakeMraid('loading', false);
  const { p, ui } = make(fakeWindow({ mraid }), { network: 'unity_ads' });
  let started = 0;
  p.whenReady(() => { started++; });
  assert.equal(started, 0, 'not before ready');
  mraid.setState('default');
  mraid.fire('ready');
  assert.equal(started, 0, 'ready but not viewable');
  assert.deepEqual(ui.calls.find((c) => c[0] === 'setSize'), ['setSize', 360, 640], 'the size comes from getMaxSize()');
  mraid.fire('viewableChange', true);
  assert.equal(started, 1);
  mraid.fire('viewableChange', false);
  mraid.fire('viewableChange', true);
  assert.equal(started, 1, 'a second viewable does not start the game again');
  assert.deepEqual(ui.calls.filter((c) => c[0] === 'setPaused'), [['setPaused', true], ['setPaused', false]]);
  assert.deepEqual(mraid.calls, [], 'it never expands, resizes or closes');
});

test('mraid: an ad that is ready and viewable starts at once; with no mraid the game starts at once', () => {
  let n = 0;
  make(fakeWindow({ mraid: fakeMraid('default', true) })).p.whenReady(() => { n++; });
  make(fakeWindow()).p.whenReady(() => { n++; });
  assert.equal(n, 2);
});

test('the install call of each network', () => {
  const cases = [
    ['google', 'exitapi', { ExitApi: { exit() { this.n = (this.n || 0) + 1; } } }, (w) => w.ExitApi.n === 1],
    ['meta', 'fb', { FbPlayableAd: { onCTAClick() { this.n = 1; } } }, (w) => w.FbPlayableAd.n === 1],
    ['tiktok', 'tiktok', { openAppStore() { this.n = 1; } }, (w) => w.n === 1],
  ];
  for (const [network, how, extra, ok] of cases) {
    const win = fakeWindow(extra);
    const { p } = make(win, { network });
    assert.equal(p.install('button'), how, network);
    assert.ok(ok(win), network + ' called its API');
    assert.deepEqual(win.calls, [], 'the page does not open a window');
  }
  for (const network of ['applovin', 'unity_ads', 'ironsource']) {
    const mraid = fakeMraid('default', true);
    const { p } = make(fakeWindow({ mraid }), { network });
    assert.equal(p.install('button'), 'mraid');
    assert.deepEqual(mraid.calls, [['open', 'store://x']]);
  }
  const posted = [];
  const win = fakeWindow();
  win.parent = { postMessage: (...a) => posted.push(a) };
  assert.equal(make(win, { network: 'vungle' }).p.install('button'), 'vungle');
  assert.deepEqual(posted, [['download', '*']]);
});

test('no network: the first API that is there, in the order Google, Meta, TikTok, MRAID, else window.open', () => {
  const both = fakeWindow({ ExitApi: { exit() { this.n = 1; } }, FbPlayableAd: { onCTAClick() { this.n = 1; } } });
  assert.equal(make(both).p.install('button'), 'exitapi');
  assert.equal(both.FbPlayableAd.n, undefined);
  assert.equal(make(fakeWindow({ FbPlayableAd: { onCTAClick() {} }, openAppStore() {} })).p.install('button'), 'fb');
  assert.equal(make(fakeWindow({ openAppStore() {} })).p.install('button'), 'tiktok');
  const mraid = fakeMraid('default', true);
  assert.equal(make(fakeWindow({ mraid })).p.install('button'), 'mraid');
  const plain = fakeWindow();
  assert.equal(make(plain).p.install('button'), 'window.open');
  assert.deepEqual(plain.calls, [['window.open', 'store://x', '_blank']]);
});

test('a network whose API is missing falls back to the store URL, and no URL warns', () => {
  const win = fakeWindow();
  assert.equal(make(win, { network: 'google' }).p.install('button'), 'window.open');
  const bare = fakeWindow();
  const { p } = make(bare, { storeUrl: '' });
  assert.equal(p.install('button'), '');
  assert.ok(bare.calls.some((c) => c[0] === 'warn' && /no store URL/.test(c[1])));
});

test('the store URL follows the device', () => {
  const urls = { storeUrl: 'web://', iosUrl: 'ios://', androidUrl: 'and://' };
  const pick = (ua, touches = 0) => make(fakeWindow({ navigator: { userAgent: ua, maxTouchPoints: touches } }), urls).p.storeUrl();
  assert.equal(pick('Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X)'), 'ios://');
  assert.equal(pick('Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7)', 5), 'ios://', 'an iPad that says it is a Mac');
  assert.equal(pick('Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7)', 0), 'web://');
  assert.equal(pick('Mozilla/5.0 (Linux; Android 14)'), 'and://');
  assert.equal(pick('Mozilla/5.0 (X11; Linux x86_64)'), 'web://');
});

test('playable.install() from a script only counts just after a touch that is not the first', () => {
  const win = fakeWindow();
  const { p } = make(win);
  assert.equal(p.install('script'), '', 'before any touch');
  p.touch();
  assert.equal(p.install('script'), '', 'the first touch never opens the store');
  win.now = 5000;
  p.touch();
  win.now = 5500;
  assert.equal(p.install('script'), 'window.open');
  win.now = 7000;
  assert.equal(p.install('script'), '', 'a call long after the touch is not the player\'s');
  assert.equal(p.install('button'), 'window.open', 'the Install button always works');
});

test('the first touch hides the hint and shows the install button; the end card comes once', () => {
  const { p, ui } = make(fakeWindow(), { hint: { enabled: true } });
  p.gameStarted();
  assert.ok(ui.calls.some((c) => c[0] === 'showHint'));
  p.touch();
  assert.ok(ui.calls.some((c) => c[0] === 'hideHint'));
  assert.ok(ui.calls.some((c) => c[0] === 'showInstallButton'));
  p.end('won');
  p.end('lost');
  assert.deepEqual(ui.calls.filter((c) => c[0] === 'showEndCard'), [['showEndCard', 'won']]);
  assert.ok(ui.calls.some((c) => c[0] === 'hideInstallButton'));
});

test('options: no hint hand, no install button', () => {
  const { p, ui } = make(fakeWindow(), { hint: { enabled: false }, installButton: false });
  p.gameStarted();
  p.touch();
  assert.ok(!ui.calls.some((c) => c[0] === 'showHint' || c[0] === 'showInstallButton'));
});

test('maxSeconds shows the end card after the first touch, except for a network that forbids a timer', () => {
  const run = (network) => {
    const win = fakeWindow();
    const { p, ui } = make(win, { maxSeconds: 20, network });
    p.touch();
    p.touch();
    assert.ok(win.timers.length <= 1, 'one timer');
    win.timers.forEach((t) => { assert.equal(t.ms, 20000); t.fn(); });
    return { win, ui };
  };
  assert.deepEqual(run('').ui.calls.filter((c) => c[0] === 'showEndCard'), [['showEndCard', 'timeout']]);
  assert.equal(run('ironsource').win.timers.length, 0);
});

test('audio waits for the first touch, and for the ad to be viewable', () => {
  class Ctx {
    constructor() { this.state = 'running'; this.log = []; Ctx.all.push(this); }
    resume() { this.log.push('resume'); this.state = 'running'; return Promise.resolve(); }
    suspend() { this.log.push('suspend'); this.state = 'suspended'; return Promise.resolve(); }
  }
  Ctx.all = [];
  const win = fakeWindow({ AudioContext: Ctx });
  const { p } = make(win);
  p.whenReady(() => {});
  const ctx = new win.AudioContext();
  assert.equal(ctx.state, 'suspended', 'a context that starts running is suspended');
  ctx.resume();
  assert.equal(ctx.state, 'suspended', 'the engine asking to resume is not enough');
  p.touch();
  assert.equal(ctx.state, 'running', 'the first touch lets it run');
  p.pause(true);
  assert.equal(ctx.state, 'suspended', 'not viewable: silent');
  ctx.resume();
  assert.equal(ctx.state, 'suspended');
  p.pause(false);
  assert.equal(ctx.state, 'running');
});

test('Google: no local storage', () => {
  const win = fakeWindow();
  make(win, { network: 'google' });
  const name = 'local' + 'Storage';
  win[name].setItem('a', '1');
  assert.equal(win[name].getItem('a'), '1');
  assert.equal(win[name].length, 1);
  const other = fakeWindow();
  make(other, { network: 'unity_ads' });
  assert.equal(Object.getOwnPropertyDescriptor(other, name), undefined, 'the other networks keep the real one');
});

test('Vungle and Mintegral are told what they expect', () => {
  const posted = [];
  const win = fakeWindow();
  win.parent = { postMessage: (...a) => posted.push(a) };
  const v = make(win, { network: 'vungle' });
  v.p.end('won');
  assert.deepEqual(posted, [['complete', '*']]);

  const m = fakeWindow({ gameReady() { this.ready = 1; }, gameEnd() { this.ended = 1; } });
  const mm = make(m, { network: 'mintegral' });
  mm.p.gameStarted();
  mm.p.end('lost');
  assert.equal(m.ready, 1);
  assert.equal(m.ended, 1);
});

test('the page never fetches and loads nothing from the network', () => {
  const page = html.replace(/<script type="application\/json" id="fa-playable-config">[\s\S]*?<\/script>/, '');
  assert.ok(!/\bfetch\s*\(/.test(page));
  assert.ok(!/XMLHttpRequest/.test(page));
  assert.ok(!/https?:\/\//.test(page.replace(/<!--[\s\S]*?-->/, '')));
});
