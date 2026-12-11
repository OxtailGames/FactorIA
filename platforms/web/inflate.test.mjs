// Tests of the inflate fallback and of the block decoder of the single-file pages (platforms/web/shell.html and playable.html), in Node:
// the code between the "fa-inflate:begin" and "fa-inflate:end" comments of both pages must be the same text, inflate what
// zlib and the engine's compressor (tools/common/tests/fixtures/inflate_cases.json, made by export_web_test.cpp) produce, and
// refuse damaged data with a message. ctest runs it with playable.test.mjs when Node.js 20 or newer is found.
//   node --test platforms/web/inflate.test.mjs
// FA_INFLATE_WASM=<file.wasm>: also checks the engine's compressor on that real wasm (a player's factoria_player.wasm).
import assert from 'node:assert/strict';
import crypto from 'node:crypto';
import fs from 'node:fs';
import path from 'node:path';
import test from 'node:test';
import zlib from 'node:zlib';
import { fileURLToPath } from 'node:url';

const here = path.dirname(fileURLToPath(import.meta.url));
const root = path.join(here, '..', '..');

function fragment(file) {
  const html = fs.readFileSync(path.join(here, file), 'utf8'); // CRLF on a Windows checkout
  const m = /\/\/ fa-inflate:begin\r?\n([\s\S]*?)\r?\n\s*\/\/ fa-inflate:end/.exec(html);
  assert.ok(m, file + ' has the inflate block');
  return m[1];
}

const code = fragment('shell.html');
test('both pages carry the same inflate and block decoder', () => {
  assert.equal(fragment('playable.html'), code);
  assert.ok(code.length < 9000, 'the fallback stays small (' + code.length + ' characters)');
});

// The fragment needs `document` (takeBlock) and takeBase64; faInflate stands alone.
function load(doc, takeBase64, globals = {}) {
  const names = Object.keys(globals);
  return new Function('document', 'takeBase64', ...names, code + '\nreturn { faInflate: faInflate, takeBlock: takeBlock };')(
    doc, takeBase64, ...names.map((n) => globals[n]));
}
const { faInflate } = load(null, null);
const bytes = (b) => new Uint8Array(b.buffer, b.byteOffset, b.length);

function noise(n, seed = 1) {
  const out = Buffer.alloc(n);
  let s = seed >>> 0;
  for (let i = 0; i < n; i++) { s = (Math.imul(s, 1664525) + 1013904223) >>> 0; out[i] = s >>> 24; }
  return out;
}

test('inflates what zlib makes at every level and strategy', () => {
  const text = Buffer.from('the quick brown fox jumps over the lazy dog\n'.repeat(500));
  const inputs = [Buffer.alloc(0), Buffer.from('a'), noise(70000), text, Buffer.concat([noise(900), text, Buffer.alloc(100000, 7), noise(40000, 9)])];
  for (const input of inputs) {
    for (const level of [0, 1, 6, 9]) {
      for (const strategy of [zlib.constants.Z_DEFAULT_STRATEGY, zlib.constants.Z_FIXED, zlib.constants.Z_HUFFMAN_ONLY, zlib.constants.Z_RLE]) {
        const packed = zlib.deflateRawSync(input, { level, strategy });
        assert.deepEqual(Buffer.from(faInflate(bytes(packed), input.length)), input, 'level ' + level + ' strategy ' + strategy + ' size ' + input.length);
      }
    }
  }
});

test('inflates the engine\'s own compressor output (the fixture)', () => {
  const doc = JSON.parse(fs.readFileSync(path.join(root, 'tools/common/tests/fixtures/inflate_cases.json'), 'utf8'));
  assert.ok(doc.cases.length >= 4);
  for (const c of doc.cases) {
    const input = Buffer.from(c.input, 'base64');
    assert.deepEqual(Buffer.from(faInflate(bytes(Buffer.from(c.deflate, 'base64')), input.length)), input, c.name);
  }
});

test('inflates a real wasm when FA_INFLATE_WASM names one', { skip: !process.env.FA_INFLATE_WASM }, () => {
  const wasm = fs.readFileSync(process.env.FA_INFLATE_WASM);
  const packed = zlib.deflateRawSync(wasm, { level: 9 });
  const out = faInflate(bytes(packed), wasm.length);
  assert.equal(crypto.createHash('sha256').update(out).digest('hex'), crypto.createHash('sha256').update(wasm).digest('hex'));
});

test('refuses damaged data with a message, never reads or writes out of range', () => {
  const input = Buffer.from('hello hello hello hello hello hello'.repeat(20));
  const packed = zlib.deflateRawSync(input);
  assert.throws(() => faInflate(bytes(packed.subarray(0, packed.length - 4)), input.length), /damaged/);
  assert.throws(() => faInflate(bytes(packed), input.length - 1), /damaged/);  // more bytes than the page said
  assert.throws(() => faInflate(bytes(packed), input.length + 1), /damaged/);  // fewer
  assert.throws(() => faInflate(new Uint8Array([0x07]), 0), /damaged/);  // block type 3
  assert.throws(() => faInflate(new Uint8Array(0), 0), /damaged/);
  for (let seed = 1; seed < 200; seed++) {  // random bytes: an error or some bytes, never a crash or a hang
    const junk = noise(64, seed);
    try { faInflate(bytes(junk), 300); } catch (e) { assert.match(e.message, /damaged/); }
  }
});

function fakeDocument(id, text, attrs) {
  const el = { textContent: text, getAttribute: (n) => (n in attrs ? attrs[n] : null) };
  return { getElementById: (i) => (i === id ? el : null) };
}

test('takeBlock: plain base64, DecompressionStream, and the script fallback', async () => {
  const wasm = Buffer.concat([Buffer.from('\0asm\x01\0\0\0'), noise(2000, 3), Buffer.alloc(30000, 5)]);
  const packed = zlib.deflateRawSync(wasm, { level: 9 });
  const take = (b64) => (id) => new Uint8Array(Buffer.from(b64, 'base64'));
  const timers = { setTimeout: (fn) => fn() };
  // no data-encoding: the bytes as they are
  let page = load(fakeDocument('fa-pak', 'x', {}), take(wasm.toString('base64')), timers);
  assert.deepEqual(Buffer.from(await page.takeBlock('fa-pak')), wasm);
  const doc = fakeDocument('fa-wasm', 'x', { 'data-encoding': 'deflate-raw', 'data-size': String(wasm.length) });
  // with DecompressionStream (Node 20 has it)
  page = load(doc, take(packed.toString('base64')), { ...timers, DecompressionStream, Response, Blob });
  assert.deepEqual(Buffer.from(await page.takeBlock('fa-wasm')), wasm);
  // without it: the script's own inflate
  page = load(doc, take(packed.toString('base64')), { ...timers, DecompressionStream: undefined, Response, Blob });
  assert.deepEqual(Buffer.from(await page.takeBlock('fa-wasm')), wasm);
  // a stream that fails falls back to the script (here the data is fine, the stream is broken)
  class Broken { constructor() { throw new Error('no'); } }
  page = load(doc, take(packed.toString('base64')), { ...timers, DecompressionStream: Broken, Response, Blob });
  assert.deepEqual(Buffer.from(await page.takeBlock('fa-wasm')), wasm);
  // an encoding this page does not know is an error that says so
  const odd = fakeDocument('fa-wasm', 'x', { 'data-encoding': 'zstd', 'data-size': '1' });
  page = load(odd, take(''), timers);
  await assert.rejects(page.takeBlock('fa-wasm'), /cannot read/);
});

test('takeBlock: a size that cannot be right is a damaged page, before anything is allocated', async () => {
  const wasm = Buffer.concat([Buffer.from('\0asm\x01\0\0\0'), Buffer.alloc(30000, 5)]);
  const packed = zlib.deflateRawSync(wasm, { level: 9 });
  const take = (id) => new Uint8Array(packed);
  const timers = { setTimeout: (fn) => fn() };
  const globals = { ...timers, DecompressionStream, Response, Blob };
  const blockOf = (size) => fakeDocument('fa-wasm', 'x', { 'data-encoding': 'deflate-raw', 'data-size': size });
  // more than deflate can expand to (1032 times the data), none, or not a number
  for (const size of [String(packed.length * 1032 + 1), '0', 'abc', null])
    await assert.rejects(load(blockOf(size), take, globals).takeBlock('fa-wasm'), /damaged/, 'size ' + size);
  // a size that fits the ratio but is not what the stream inflates to: refused on the DecompressionStream path too
  await assert.rejects(load(blockOf(String(wasm.length - 1)), take, globals).takeBlock('fa-wasm'), /damaged/);
  await assert.rejects(load(blockOf(String(wasm.length + 1)), take, globals).takeBlock('fa-wasm'), /damaged/);
  // and the right size still works
  assert.deepEqual(Buffer.from(await load(blockOf(String(wasm.length)), take, globals).takeBlock('fa-wasm')), wasm);
});
