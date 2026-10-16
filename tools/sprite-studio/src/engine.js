export const LIMITS = Object.freeze({ frames: 300, sourcePixels: 48_000_000, sheetPixels: 48_000_000, sheetSide: 8192 });

export function extractionTimes(start, end, fps, duration) {
  if (![start, end, fps, duration].every(Number.isFinite) || duration <= 0 || start < 0 || end > duration + 0.001 || end <= start || fps < 1 || fps > 60) {
    throw new Error('Ange ett giltigt tidsintervall inom filmen och 1–60 rutor per sekund.');
  }
  const count = Math.ceil((end - start) * fps - 1e-8);
  if (count > LIMITS.frames) throw new Error(`Klippet ger ${count} rutor. Välj ett kortare intervall eller lägre bildfrekvens (max ${LIMITS.frames}).`);
  return Array.from({ length: count }, (_, i) => Math.min(start + i / fps, duration - 0.000001));
}

export function fitDimensions(width, height, maxSide = 0) {
  const scale = maxSide > 0 ? Math.min(1, maxSide / Math.max(width, height)) : 1;
  return { width: Math.max(1, Math.round(width * scale)), height: Math.max(1, Math.round(height * scale)) };
}

export function sheetLayout(count, frameWidth, frameHeight, columns, scale, padding) {
  if (![count, frameWidth, frameHeight, columns, scale, padding].every(Number.isFinite) || count < 1 || count > LIMITS.frames || frameWidth < 1 || frameHeight < 1 || columns < 1 || columns > 64 || scale <= 0 || scale > 4 || padding < 0 || padding > 32) throw new Error('Kontrollera bildstorlek, kolumner och mellanrum.');
  columns = Math.min(count, Math.floor(columns));
  padding = Math.floor(padding);
  const width = Math.max(1, Math.round(frameWidth * scale));
  const height = Math.max(1, Math.round(frameHeight * scale));
  const rows = Math.ceil(count / columns);
  const sheetWidth = columns * width + (columns - 1) * padding;
  const sheetHeight = rows * height + (rows - 1) * padding;
  if (sheetWidth > LIMITS.sheetSide || sheetHeight > LIMITS.sheetSide || sheetWidth * sheetHeight > LIMITS.sheetPixels) throw new Error('Spritearket blir för stort. Minska bildstorleken, ändra kolumner eller välj PNG-sekvens.');
  return { columns, rows, width, height, sheetWidth, sheetHeight, padding, count, positions: Array.from({ length: count }, (_, i) => ({ x: (i % columns) * (width + padding), y: Math.floor(i / columns) * (height + padding), w: width, h: height })) };
}

export function sequenceLayout(count, width, height, scale) {
  const layout = sheetLayout(1, width, height, 1, scale, 0);
  return { ...layout, count, positions: Array.from({ length: count }, () => ({ x: 0, y: 0, w: layout.width, h: layout.height })) };
}

export function safeName(name) {
  return name.trim().replace(/\.[^.]+$/, '').replace(/[^\p{L}\p{N}_-]+/gu, '-').replace(/^-+|-+$/g, '').slice(0, 64) || 'animation';
}

export function metadata(name, layout, fps, frames, mode = 'sheet') {
  return {
    frames: frames.map((f, i) => ({ filename: `${name}_${String(i + 1).padStart(4, '0')}.png`, frame: layout.positions[i], rotated: false, trimmed: false, spriteSourceSize: { x: 0, y: 0, w: layout.width, h: layout.height }, sourceSize: { w: layout.width, h: layout.height }, duration: 1000 / fps, source: f.label, sourceTime: f.time ?? null })),
    meta: { app: 'Spriteverkstan', version: '1.0', image: mode === 'sheet' ? `${name}.png` : null, format: 'RGBA8888', size: { w: layout.sheetWidth, h: layout.sheetHeight }, frameSize: { w: layout.width, h: layout.height }, columns: layout.columns, rows: layout.rows, padding: layout.padding, fps, loop: true, mode }
  };
}

export function detectBackground(data, width, height) {
  const buckets = new Map();
  const sample = (x, y) => {
    const p = (y * width + x) * 4;
    if (data[p + 3] < 128) return;
    const rgb = [data[p], data[p + 1], data[p + 2]];
    const key = rgb.map(v => Math.round(v / 16)).join(',');
    const b = buckets.get(key) || { count: 0, sum: [0, 0, 0] };
    b.count++; rgb.forEach((v, i) => b.sum[i] += v); buckets.set(key, b);
  };
  for (let i = 0; i < 64; i++) {
    const x = Math.round(i * (width - 1) / 63), y = Math.round(i * (height - 1) / 63);
    sample(x, 0); sample(x, height - 1); sample(0, y); sample(width - 1, y);
  }
  const best = [...buckets.values()].sort((a, b) => b.count - a.count)[0];
  return best ? best.sum.map(v => Math.round(v / best.count)) : [255, 255, 255];
}

export function cleanRgba(original, width, height, options) {
  const data = new Uint8ClampedArray(original);
  if (!options.enabled) return data;
  const bg = options.color || detectBackground(original, width, height);
  const tolerance = Math.max(0, options.tolerance), softness = Math.max(0, options.softness);
  const outer = tolerance + softness, total = width * height;
  const visited = new Uint8Array(total);
  const queue = new Uint32Array(total);
  let head = 0, tail = 0;
  const distance = p => Math.hypot(original[p] - bg[0], original[p + 1] - bg[1], original[p + 2] - bg[2]);
  const add = index => {
    if (visited[index]) return;
    visited[index] = 1;
    const p = index * 4;
    if (original[p + 3] === 0 || distance(p) <= outer) queue[tail++] = index;
  };
  if (options.connectedOnly) {
    for (let x = 0; x < width; x++) { add(x); add((height - 1) * width + x); }
    for (let y = 1; y < height - 1; y++) { add(y * width); add(y * width + width - 1); }
  } else {
    for (let i = 0; i < total; i++) add(i);
  }
  while (head < tail) {
    const index = queue[head++], p = index * 4, d = distance(p);
    const alpha = softness > 0 ? Math.max(0, Math.min(1, (d - tolerance) / softness)) : 0;
    data[p + 3] = Math.round(original[p + 3] * alpha);
    if (alpha > 0 && alpha < 1) {
      for (let c = 0; c < 3; c++) data[p + c] = Math.max(0, Math.min(255, (original[p + c] - bg[c] * (1 - alpha)) / alpha));
    } else if (alpha === 0) { data[p] = data[p + 1] = data[p + 2] = 0; }
    if (options.connectedOnly) {
      if (index % width > 0) add(index - 1);
      if (index % width < width - 1) add(index + 1);
      if (index >= width) add(index - width);
      if (index < total - width) add(index + width);
    }
  }
  for (let pass = 0; pass < (options.passes || 0); pass++) {
    const previous = new Uint8ClampedArray(data);
    for (let y = 0; y < height; y++) for (let x = 0; x < width; x++) {
      const p = (y * width + x) * 4;
      let a = previous[p + 3];
      for (const [dx, dy] of [[-1, 0], [1, 0], [0, -1], [0, 1]]) {
        const nx = x + dx, ny = y + dy;
        if (nx >= 0 && nx < width && ny >= 0 && ny < height) a = Math.min(a, previous[(ny * width + nx) * 4 + 3]);
      }
      data[p + 3] = a;
    }
  }
  return data;
}

export function naturalSort(files) { return [...files].sort((a, b) => a.name.localeCompare(b.name, 'sv', { numeric: true, sensitivity: 'base' })); }

// ZIP's STORE method preserves PNG bytes and needs no network library or worker.
const crcTable = Uint32Array.from({ length: 256 }, (_, n) => {
  for (let k = 0; k < 8; k++) n = n & 1 ? 0xedb88320 ^ (n >>> 1) : n >>> 1;
  return n >>> 0;
});
export function crc32(bytes) { let crc = 0xffffffff; for (const v of bytes) crc = crcTable[(crc ^ v) & 255] ^ (crc >>> 8); return (crc ^ 0xffffffff) >>> 0; }

export function zipStore(entries) {
  const parts = [], central = []; let offset = 0, centralSize = 0;
  for (const entry of entries) {
    const name = new TextEncoder().encode(entry.name), bytes = entry.bytes;
    const header = new Uint8Array(30 + name.length), view = new DataView(header.buffer), crc = crc32(bytes);
    view.setUint32(0, 0x04034b50, true); view.setUint16(4, 20, true); view.setUint16(6, 0x800, true); view.setUint16(12, 33, true);
    view.setUint32(14, crc, true); view.setUint32(18, bytes.length, true); view.setUint32(22, bytes.length, true); view.setUint16(26, name.length, true); header.set(name, 30);
    parts.push(header, bytes);
    const record = new Uint8Array(46 + name.length), cv = new DataView(record.buffer);
    cv.setUint32(0, 0x02014b50, true); cv.setUint16(4, 20, true); cv.setUint16(6, 20, true); cv.setUint16(8, 0x800, true); cv.setUint16(14, 33, true);
    cv.setUint32(16, crc, true); cv.setUint32(20, bytes.length, true); cv.setUint32(24, bytes.length, true); cv.setUint16(28, name.length, true); cv.setUint32(42, offset, true); record.set(name, 46);
    central.push(record); centralSize += record.length; offset += header.length + bytes.length;
  }
  const end = new Uint8Array(22), ev = new DataView(end.buffer);
  ev.setUint32(0, 0x06054b50, true); ev.setUint16(8, entries.length, true); ev.setUint16(10, entries.length, true); ev.setUint32(12, centralSize, true); ev.setUint32(16, offset, true);
  return new Blob([...parts, ...central, end], { type: 'application/zip' });
}
