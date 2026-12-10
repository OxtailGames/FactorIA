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

const make = (win, config = {}, ui = fakeUi()) => {
  const p = FaPlayable(win, win).create({ win, config: { storeUrl: 'store://x', ...config }, ui, now: () => win.now || 0 });
  // The player pressing Install: two touches (the first never opens the store), then the click.
  p.press = () => { p.touch(); p.touch(); return p.install('button'); };
  return { ui, win, p };
};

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
    assert.equal(p.press(), how, network);
    assert.ok(ok(win), network + ' called its API');
    assert.deepEqual(win.calls, [], 'the page does not open a window');
  }
  for (const network of ['applovin', 'unity_ads', 'ironsource']) {
    const mraid = fakeMraid('default', true);
    const { p } = make(fakeWindow({ mraid }), { network });
    assert.equal(p.press(), 'mraid');
    assert.deepEqual(mraid.calls, [['open', 'store://x']]);
  }
  const posted = [];
  const win = fakeWindow();
  win.parent = { postMessage: (...a) => posted.push(a) };
  assert.equal(make(win, { network: 'vungle' }).p.press(), 'vungle');
  assert.deepEqual(posted, [['download', '*']]);
});

test('no network: the first API that is there, in the order Google, Meta, TikTok, MRAID, else window.open', () => {
  const both = fakeWindow({ ExitApi: { exit() { this.n = 1; } }, FbPlayableAd: { onCTAClick() { this.n = 1; } } });
  assert.equal(make(both).p.press(), 'exitapi');
  assert.equal(both.FbPlayableAd.n, undefined);
  assert.equal(make(fakeWindow({ FbPlayableAd: { onCTAClick() {} }, openAppStore() {} })).p.press(), 'fb');
  assert.equal(make(fakeWindow({ openAppStore() {} })).p.press(), 'tiktok');
  const mraid = fakeMraid('default', true);
  assert.equal(make(fakeWindow({ mraid })).p.press(), 'mraid');
  const plain = fakeWindow();
  assert.equal(make(plain).p.press(), 'window.open');
  assert.deepEqual(plain.calls, [['window.open', 'store://x', '_blank']]);
});

test('a network whose API is missing falls back to the store URL, and no URL warns', () => {
  const win = fakeWindow();
  assert.equal(make(win, { network: 'google' }).p.press(), 'window.open');
  const bare = fakeWindow();
  const { p } = make(bare, { storeUrl: '' });
  assert.equal(p.press(), '');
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

test('playable.install() from a script only counts just after a touch that is not the first, and runs at the end of that touch', () => {
  const win = fakeWindow();
  const { p } = make(win);
  assert.equal(p.install('script'), '', 'before any touch');
  p.touch();
  assert.equal(p.install('script'), '', 'the first touch never opens the store');
  assert.equal(p.gesture(), '');
  win.now = 5000;
  p.touch();
  win.now = 5500;
  assert.equal(p.install('script'), 'queued', 'from the frame loop: not a gesture, so nothing opens yet');
  assert.ok(!win.calls.some((c) => c[0] === 'window.open'));
  win.now = 5600;
  assert.equal(p.gesture(), 'window.open', 'the end of the touch (pointerup, click, keyup) opens it');
  assert.equal(p.gesture(), '', 'once');
  assert.equal(win.calls.filter((c) => c[0] === 'window.open').length, 1);
  win.now = 7000;
  assert.equal(p.install('script'), '', 'a call long after the touch is not the player\'s');
  win.now = 7100;
  p.touch();
  win.now = 7200;
  assert.equal(p.install('script'), 'queued');
  win.now = 9000;
  assert.equal(p.gesture(), '', 'a touch that ends more than a second after the call drops it');
  assert.equal(win.calls.filter((c) => c[0] === 'window.open').length, 1);
});

test('the Install button of an end card shown before any touch does not open the store on the first touch', () => {
  const win = fakeWindow();
  const { p } = make(win);
  p.end('won');  // playable.end() before any touch
  assert.equal(p.install('button'), '', 'a click with no touch before it');
  p.touch();  // pointerdown on the button: touch 1
  assert.equal(p.install('button'), '', 'the click that follows the first touch');
  assert.ok(!win.calls.some((c) => c[0] === 'window.open'));
  p.touch();  // the next pointerdown
  assert.equal(p.install('button'), 'window.open');
});

test('playable.install() from a script after a tap that already ended opens at once, within the second of the touch', () => {
  const win = fakeWindow();
  const { p } = make(win);
  p.touch();
  p.gesture();
  win.now = 5000;
  p.touch();
  win.now = 5010;
  assert.equal(p.gesture(), '', 'pointerup and click of a fast tap come before the next game frame: nothing is queued yet');
  win.now = 5200;
  assert.equal(p.install('script'), 'window.open', 'the frame loop asks after the tap ended: it opens now, inside the grace');
  win.now = 5300;
  p.touch();  // another finger is down: a call now is queued for its end, as before
  assert.equal(p.install('script'), 'queued');
  assert.equal(p.gesture(), 'window.open');
  win.now = 7000;
  assert.equal(p.install('script'), '', 'the grace is still one second from the touch');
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

// ---- the page script, against a minimal DOM that records attribute changes -------------------------------------------------------
// The hint is an <svg>: its elements have no `hidden` property, so only setAttribute/removeAttribute work (a plain `el.hidden =`
// there sets a JavaScript property and the [hidden] rule keeps hiding it).
function runPage(config = {}) {
  const pageScript = /<script>\s*\(function \(\) \{\s*'use strict';\s*var cfg = JSON\.parse[\s\S]*?<\/script>/.exec(html);
  assert.ok(pageScript, 'the template has the page script');
  const listeners = {};
  const elements = {};
  const svgIds = new Set(['fa-hint']);
  const element = (id) => {
    const attrs = new Map();
    const el = {
      id, attrs, style: {}, textContent: '', listeners: {},
      setAttribute: (n, v) => attrs.set(n, String(v)),
      removeAttribute: (n) => attrs.delete(n),
      hasAttribute: (n) => attrs.has(n),
      getAttribute: (n) => (attrs.has(n) ? attrs.get(n) : null),  // takeBlock reads data-encoding
      addEventListener: (ev, fn) => { (el.listeners[ev] ||= []).push(fn); },
      focus() {}, appendChild() {},
      getContext: () => ({}),
    };
    if (!svgIds.has(id)) {
      Object.defineProperty(el, 'hidden', { get: () => attrs.has('hidden'), set: (v) => (v ? attrs.set('hidden', '') : attrs.delete('hidden')) });
    }
    return el;
  };
  const hiddenAtStart = new Set(['fa-hint', 'fa-install', 'fa-end', 'error']);
  const document = {
    title: 'Game',
    getElementById: (id) => {
      if (!elements[id]) {
        elements[id] = element(id);
        if (hiddenAtStart.has(id)) elements[id].attrs.set('hidden', '');
        if (id === 'fa-playable-config') elements[id].textContent = JSON.stringify(config);
      }
      return elements[id];
    },
    createElement: () => element('created'),
    addEventListener() {}, dispatchEvent() {},
    head: { appendChild: (s) => setImmediate(() => s.onload && s.onload()) },
    body: { style: {} },
  };
  let players = 0, readyOptions = null;
  const win = {
    document, console: { warn() {}, log() {}, error() {} },
    navigator: { userAgent: 'Mozilla/5.0 (Linux; Android 14)', maxTouchPoints: 5 },
    PointerEvent: class {}, Event: class { constructor(t) { this.type = t; } },
    requestAnimationFrame: (cb) => setImmediate(cb),
    addEventListener: (ev, fn) => { (listeners[ev] ||= []).push(fn); },
    open: () => {},
    createFactoriaPlayer: (opts) => { players++; readyOptions = opts; return Promise.resolve(); },
    URL: { createObjectURL: () => 'blob:x' }, Blob: class {}, WebAssembly: {},
    atob: (t) => Buffer.from(t, 'base64').toString('binary'),
    setTimeout, document_: null,
  };
  win.window = win;
  win.globalThis = win;
  win.parseInt = parseInt;
  const code = match[1] + '\n' + pageScript[0].replace(/^<script>/, '').replace(/<\/script>$/, '').replace("'{{wasmBytes}}'", "'0'").replace("'{{pakBytes}}'", "'0'");
  new Function(...Object.keys(win), code)(...Object.values(win));
  return { elements, listeners, ready: () => readyOptions, players: () => players, win };
}

// Waits (up to 10 s, a slow VM included) until the page asked for the player, instead of a fixed pause.
async function until(done) {
  for (let i = 0; i < 1000 && !done(); i++) await new Promise((r) => setTimeout(r, 10));
  assert.ok(done(), 'the page did not reach createFactoriaPlayer in 10 s');
}

test('the page: the hint hand (an svg) is shown by the game start and hidden by the first touch, by attribute', async () => {
  const page = runPage({ network: '', hint: { enabled: true, x: 0.5, y: 0.65 }, installButton: true });
  const hint = page.elements['fa-hint'];
  assert.ok(hint.hasAttribute('hidden'), 'hidden at the start');
  await until(() => page.players() === 1);
  assert.equal(page.players(), 1, 'the player was asked to start');
  page.ready().faReady();
  assert.ok(!hint.hasAttribute('hidden'), 'the hint is shown: the attribute is gone (a property on an svg would not remove it)');
  assert.equal(hint.style.left, '50%');
  page.listeners.pointerdown.forEach((fn) => fn({}));
  assert.ok(hint.hasAttribute('hidden'), 'the first touch hides it again');
  assert.ok(!page.elements['fa-install'].hasAttribute('hidden'), 'and shows the small install button');
  page.win.faPlayable('end', 'won');
  assert.ok(!page.elements['fa-end'].hasAttribute('hidden'), 'the end card is shown');
  assert.ok(page.elements['fa-install'].hasAttribute('hidden'), 'the small button goes');
});

test('the page: a store asked for by playable.install() opens at the end of the touch, not from the frame loop', async () => {
  const opened = [];
  const page = runPage({ network: '', storeUrl: 'https://store.example/app', hint: { enabled: true } });
  page.win.open = (u) => opened.push(u);
  await until(() => page.players() === 1);
  page.ready().faReady();
  page.listeners.pointerdown.forEach((fn) => fn({}));
  page.listeners.pointerdown.forEach((fn) => fn({}));
  page.win.faPlayable('install', '');
  assert.deepEqual(opened, [], 'not inside the frame loop');
  page.listeners.pointerup.forEach((fn) => fn({}));
  assert.deepEqual(opened, ['https://store.example/app']);
});

test('the page: a key held down counts as one touch (keydown repeats are not touches)', async () => {
  const page = runPage({ network: '', storeUrl: 'https://store.example/app', hint: { enabled: true } });
  const opened = [];
  page.win.open = (u) => opened.push(u);
  await until(() => page.players() === 1);
  page.ready().faReady();
  page.listeners.keydown.forEach((fn) => fn({ type: 'keydown', repeat: false }));
  for (let i = 0; i < 5; i++) page.listeners.keydown.forEach((fn) => fn({ type: 'keydown', repeat: true }));
  page.win.faPlayable('install', '');
  page.listeners.keyup.forEach((fn) => fn({ type: 'keyup' }));
  assert.deepEqual(opened, [], 'the repeats of one key did not make a second touch: the first touch never opens the store');
});
