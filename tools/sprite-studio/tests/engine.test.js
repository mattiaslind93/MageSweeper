import test from 'node:test';
import assert from 'node:assert/strict';
import { extractionTimes, fitDimensions, sheetLayout, sequenceLayout, metadata, cleanRgba, detectBackground, naturalSort, safeName, zipStore, crc32 } from '../src/engine.js';

test('video sampling excludes the end boundary and never duplicates the terminal frame', () => {
  assert.deepEqual(extractionTimes(1, 2, 4, 2), [1, 1.25, 1.5, 1.75]);
  assert.equal(extractionTimes(0, 0.1, 30, 1).length, 3);
  assert.throws(() => extractionTimes(0, 20, 30, 20), /max 300/);
  for (const args of [[2, 1, 12, 3], [-1, 2, 12, 3], [0, 4, 12, 3], [0, 2, 0, 3], [0, NaN, 12, 3]]) assert.throws(() => extractionTimes(...args));
});

test('fit preserves aspect ratio without enlarging sources', () => {
  assert.deepEqual(fitDimensions(1920, 1080, 512), { width: 512, height: 288 });
  assert.deepEqual(fitDimensions(64, 128, 512), { width: 64, height: 128 });
});

test('sheet layout handles padding, partial rows, and fractional output scale', () => {
  const layout = sheetLayout(5, 32, 48, 3, 2, 4);
  assert.equal(layout.sheetWidth, 200); assert.equal(layout.sheetHeight, 196);
  assert.deepEqual(layout.positions[4], { x: 68, y: 100, w: 64, h: 96 });
  assert.equal(sheetLayout(2, 31, 19, 6, .5, 0).width, 16);
  assert.equal(sheetLayout(2, 31, 19, 6, .5, 0).columns, 2);
  assert.throws(() => sheetLayout(300, 1024, 1024, 10, 4, 0), /för stort/);
  assert.equal(sequenceLayout(300, 1024, 1024, 4).positions.length, 300);
  assert.throws(() => sheetLayout(2, 64, 64, NaN, 1, 0));
});

function rgba(width, height, rgb = [255, 255, 255]) { return new Uint8ClampedArray(Array.from({ length: width * height }, () => [...rgb, 255]).flat()); }
const opts = { enabled: true, color: [255, 255, 255], tolerance: 10, softness: 10, passes: 0, connectedOnly: true };

test('edge flood removes background and preserves enclosed white details', () => {
  const pixels = rgba(5, 5);
  for (let y = 1; y < 4; y++) for (let x = 1; x < 4; x++) pixels.set([20, 30, 40, 255], (y * 5 + x) * 4);
  pixels.set([255, 255, 255, 255], 12 * 4);
  const result = cleanRgba(pixels, 5, 5, opts);
  assert.equal(result[3], 0); assert.equal(result[12 * 4 + 3], 255); assert.equal(result[6 * 4 + 3], 255);
  assert.equal(cleanRgba(pixels, 5, 5, { ...opts, connectedOnly: false })[12 * 4 + 3], 0);
  assert.equal(pixels[3], 255, 'source pixels remain unchanged');
});

test('disabled cleanup preserves every channel and existing transparency', () => {
  const pixels = new Uint8ClampedArray([18, 30, 40, 50, 255, 255, 255, 0]);
  assert.deepEqual(cleanRgba(pixels, 2, 1, { enabled: false }), pixels);
  assert.equal(cleanRgba(pixels, 2, 1, opts)[3], 50);
  assert.equal(cleanRgba(pixels, 2, 1, opts)[7], 0);
});

test('auto color, softness and erosion work on real pixel arrays', () => {
  const pixels = rgba(3, 3, [0, 255, 0]); pixels.set([200, 0, 0, 255], 4 * 4);
  assert.deepEqual(detectBackground(pixels, 3, 3), [0, 255, 0]);
  const result = cleanRgba(pixels, 3, 3, { ...opts, color: null });
  assert.equal(result[3], 0); assert.equal(result[19], 255);
  assert.equal(cleanRgba(pixels, 3, 3, { ...opts, color: null, passes: 1 })[19], 0);
  const edge = cleanRgba(new Uint8ClampedArray([240, 255, 255, 255]), 1, 1, opts);
  assert.equal(edge[3], 128);
});

test('natural order, safe filenames and metadata preserve sequence order and timing', () => {
  assert.deepEqual(naturalSort([{ name: 'frame10.png' }, { name: 'frame2.png' }, { name: 'frame1.png' }]).map(f => f.name), ['frame1.png', 'frame2.png', 'frame10.png']);
  assert.equal(safeName('../../a b.mp4'), 'a-b');
  const layout = sheetLayout(2, 64, 32, 2, 1, 2);
  const result = metadata('gång', layout, 20, [{ label: 'a', time: 1 }, { label: 'b', time: 1.05 }]);
  assert.equal(result.frames[1].duration, 50); assert.equal(result.frames[1].sourceTime, 1.05); assert.equal(result.frames[1].frame.x, 66);
  assert.equal(result.meta.image, 'gång.png');
});

test('ZIP contains valid central directory, UTF-8 names, CRCs and unmodified payload', async () => {
  const bytes = new TextEncoder().encode('123456789'); assert.equal(crc32(bytes), 0xcbf43926);
  const blob = zipStore([{ name: 'gång.json', bytes }]);
  const buffer = await blob.arrayBuffer(), data = new DataView(buffer);
  assert.equal(data.getUint32(0, true), 0x04034b50); assert.equal(data.getUint16(6, true), 0x800);
  const length = data.getUint16(26, true); assert.equal(new TextDecoder().decode(new Uint8Array(buffer, 30 + length, bytes.length)), '123456789');
  assert.equal(data.getUint32(buffer.byteLength - 22, true), 0x06054b50);
  assert.equal(data.getUint16(buffer.byteLength - 12, true), 1);
  assert.equal(data.getUint32(data.getUint32(buffer.byteLength - 6, true), true), 0x02014b50);
});
