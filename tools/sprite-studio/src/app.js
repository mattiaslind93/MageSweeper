import { LIMITS, extractionTimes, fitDimensions, sheetLayout, sequenceLayout, safeName, metadata, cleanRgba, naturalSort, zipStore } from './engine.js';
import { canvas, pauseForUI, abortCheck, openVideo, closeVideo, extractVideo, readImage, pngBlob } from './media.js';

const $ = id => document.getElementById(id);
let frames = [], history = [], source = null, nextId = 1, current = 0, playing = false, playbackTimer, busy = false, controller = null, lastAnchor = 0, paintValue = null, paintChanged = false, cleanupRevision = 0, thumbRevision = 0, cleaned = new WeakMap(), downloadURL = null;
const selected = () => frames.filter(frame => frame.selected);
const cellSize = () => frames.reduce((size, frame) => ({ width: Math.max(size.width, frame.asset.image.width), height: Math.max(size.height, frame.asset.image.height) }), { width: 1, height: 1 });
const pixelUsage = () => [...new Set(frames.map(f => f.asset))].reduce((total, asset) => total + asset.image.width * asset.image.height, 0);
const number = id => Number($(id).value);
const setNotice = (message = '', error = false) => { $('notice').hidden = !message; $('notice').textContent = message; $('notice').classList.toggle('error', error); };
const invalidateDownload = () => { if (downloadURL) URL.revokeObjectURL(downloadURL); downloadURL = null; $('download-link').hidden = true; $('download-link').removeAttribute('href'); };
const checkpoint = () => { history.push(frames.map(f => ({ ...f }))); if (history.length > 16) history.shift(); };
const makeFrame = asset => ({ id: nextId++, asset, selected: true });

function cleanupOptions() {
  const colors = { white: [255, 255, 255], black: [0, 0, 0], green: [0, 255, 0], magenta: [255, 0, 255] };
  const hex = $('bg-color').value;
  return { enabled: $('cleanup-enabled').checked, color: $('bg-mode').value === 'custom' ? [1, 3, 5].map(i => parseInt(hex.slice(i, i + 2), 16)) : colors[$('bg-mode').value], tolerance: number('tolerance'), softness: number('softness'), passes: number('edge-passes'), connectedOnly: $('connected-only').checked };
}

function processed(asset) {
  if (!$('cleanup-enabled').checked) return asset.image;
  const hit = cleaned.get(asset);
  if (hit?.revision === cleanupRevision) return hit.image;
  const { width, height } = asset.image, context = asset.image.getContext('2d', { willReadFrequently: true });
  const pixels = context.getImageData(0, 0, width, height);
  const image = canvas(width, height);
  image.getContext('2d').putImageData(new ImageData(cleanRgba(pixels.data, width, height, cleanupOptions()), width, height), 0, 0);
  cleaned.set(asset, { revision: cleanupRevision, image });
  return image;
}

function drawFitted(context, image, targetWidth, targetHeight, size = cellSize()) {
  const scale = Math.min(targetWidth / size.width, targetHeight / size.height);
  context.imageSmoothingEnabled = !$('pixelated').checked;
  const w = image.width * scale, h = image.height * scale;
  context.drawImage(image, (targetWidth - w) / 2, (targetHeight - h) / 2, w, h);
}

function exportLayout(active = selected()) {
  const size = cellSize();
  return $('export-format').value === 'frames'
    ? sequenceLayout(active.length, size.width, size.height, number('export-scale'))
    : sheetLayout(active.length, size.width, size.height, number('columns'), number('export-scale'), number('padding'));
}

function updateExport() {
  const count = selected().length;
  $('export-settings').disabled = busy || !count;
  $('export-summary').classList.remove('error');
  $('export-button').disabled = !count || busy;
  if (!count) { $('export-summary').textContent = 'Välj bildrutor för att exportera.'; return; }
  try {
    const layout = exportLayout();
    $('export-summary').textContent = $('export-format').value === 'frames'
      ? `${count} PNG-bilder · ${layout.width} × ${layout.height} px\n${(count / number('preview-fps')).toFixed(2)} s vid ${number('preview-fps')} fps`
      : `${layout.sheetWidth} × ${layout.sheetHeight} px · ${layout.columns} kolumner × ${layout.rows} rader\n${count} rutor à ${layout.width} × ${layout.height} px`;
  } catch (error) { $('export-summary').textContent = error.message; $('export-summary').classList.add('error'); $('export-button').disabled = true; }
}

function refreshControls() {
  const active = selected();
  $('sequence-tools').disabled = busy || (!frames.length && !history.length);
  for (const id of ['duplicate', 'pingpong', 'reverse', 'remove']) $(id).disabled = !active.length;
  $('undo').disabled = !history.length;
  $('playback-controls').disabled = busy || !active.length;
  $('cleanup-settings').disabled = busy || !$('cleanup-enabled').checked;
  $('cleanup-settings').hidden = !$('cleanup-enabled').checked;
  $('cleanup-enabled').disabled = busy;
  $('source-settings').disabled = busy;
  $('open-button').disabled = $('choose-button').disabled = busy;
  $('preview-bg').disabled = $('pixelated').disabled = busy;
  $('source-settings').hidden = !source;
  $('frame-count').textContent = `${frames.length} rutor`;
  $('selection-summary').textContent = frames.length ? `${active.length} av ${frames.length} rutor valda` : 'Inga bildrutor ännu';
  $('empty-frames').hidden = frames.length > 0;
  $('preview-placeholder').hidden = active.length > 0;
  $('preview-status').textContent = active.length ? ($('cleanup-enabled').checked ? 'Frilagd' : 'Original') : 'Ingen sekvens';
  $('dropzone').classList.toggle('compact', frames.length > 0 || !!source);
  $('preview-stage').className = `preview-stage ${$('preview-bg').value}`;
  $('preview-canvas').style.imageRendering = $('pixelated').checked ? 'pixelated' : 'auto';
  $('fps-value').textContent = `${number('preview-fps')} fps`;
  if (!active.length) stopPlayback();
  updateExport();
}

function drawPreview() {
  const active = selected(), preview = $('preview-canvas'), context = preview.getContext('2d');
  context.clearRect(0, 0, preview.width, preview.height);
  current = active.length ? ((current % active.length) + active.length) % active.length : 0;
  if (active.length) drawFitted(context, processed(active[current].asset), preview.width, preview.height);
  $('current-frame').textContent = active.length ? `Ruta ${current + 1} / ${active.length}` : '—';
  $('loop-duration').textContent = active.length ? `${(active.length / number('preview-fps')).toFixed(2)} sek loop` : '—';
  for (const card of $('frame-grid').children) card.classList.toggle('playing', card.dataset.id === String(active[current]?.id));
}

async function drawThumbnails() {
  const revision = ++thumbRevision, size = cellSize();
  const cards = [...$('frame-grid').children];
  for (let i = 0; i < frames.length; i++) {
    if (revision !== thumbRevision) return;
    const thumb = cards[i]?.querySelector('canvas');
    if (!thumb) continue;
    const ctx = thumb.getContext('2d'); ctx.clearRect(0, 0, 176, 176);
    drawFitted(ctx, processed(frames[i].asset), 176, 176, size);
    if (i % 4 === 0) await pauseForUI();
  }
}

function syncSelection() {
  frames.forEach((frame, i) => {
    const card = $('frame-grid').children[i];
    if (!card) return;
    card.setAttribute('aria-checked', String(frame.selected));
    card.querySelector('.selected-mark').textContent = frame.selected ? 'VALD' : '—';
  });
  invalidateDownload(); refreshControls(); drawPreview();
}

function renderFrames() {
  ++thumbRevision;
  const fragment = document.createDocumentFragment();
  frames.forEach((frame, i) => {
    const card = document.createElement('button'); card.className = 'frame-card'; card.dataset.index = i; card.dataset.id = frame.id; card.type = 'button'; card.setAttribute('role', 'checkbox'); card.setAttribute('aria-checked', String(frame.selected)); card.setAttribute('aria-label', `Bildruta ${i + 1}: ${frame.asset.label}`); card.title = frame.asset.label;
    const thumb = canvas(176, 176); thumb.setAttribute('aria-hidden', 'true');
    const caption = document.createElement('span'); caption.className = 'frame-label';
    const num = document.createElement('span'); num.textContent = String(i + 1).padStart(3, '0');
    const mark = document.createElement('span'); mark.className = 'selected-mark'; mark.textContent = frame.selected ? 'VALD' : '—';
    caption.append(num, mark); card.append(thumb, caption); fragment.append(card);
  });
  $('frame-grid').replaceChildren(fragment); refreshControls(); drawPreview(); void drawThumbnails();
}

function stopPlayback() { playing = false; clearTimeout(playbackTimer); $('play').textContent = 'Spela'; }
function schedulePlayback() {
  clearTimeout(playbackTimer);
  if (!playing) return;
  playbackTimer = setTimeout(() => { current++; drawPreview(); schedulePlayback(); }, 1000 / number('preview-fps'));
}
function togglePlayback() { if (busy || !selected().length) return; if (playing) stopPlayback(); else { playing = true; $('play').textContent = 'Pausa'; schedulePlayback(); } }
function step(delta) { if (busy || !selected().length) return; stopPlayback(); current += delta; drawPreview(); }

async function task(label, work) {
  if (busy) return;
  busy = true; controller = new AbortController(); stopPlayback(); setNotice(); $('progress-wrap').hidden = false; $('progress-label').textContent = label; $('progress').value = 0; refreshControls();
  try { await work(controller.signal, progress => { $('progress').value = progress; }); }
  catch (error) { setNotice(error.name === 'AbortError' ? 'Avbrutet. Din tidigare sekvens är kvar.' : error.message, error.name !== 'AbortError'); }
  finally { busy = false; controller = null; $('progress-wrap').hidden = true; refreshControls(); }
}

function updateEstimate() {
  if (!source) return;
  try {
    const times = extractionTimes(number('clip-start'), number('clip-end'), number('source-fps'), source.duration);
    const size = fitDimensions(source.width, source.height, number('source-size'));
    $('estimate').textContent = `${times.length} rutor · ${size.width} × ${size.height} px per ruta. Hämtning ersätter den nuvarande sekvensen.`;
  } catch (error) { $('estimate').textContent = error.message; }
}

async function extractCurrent(signal, progress) {
  const times = extractionTimes(number('clip-start'), number('clip-end'), number('source-fps'), source.duration);
  const assets = await extractVideo(source, times, number('source-size'), signal, progress);
  abortCheck(signal);
  frames = assets.map(makeFrame); history = []; current = 0; cleaned = new WeakMap(); invalidateDownload(); renderFrames();
  setNotice(`${frames.length} bildrutor hämtade. Välj vilka som ska ingå i loopen.`);
}

async function importFiles(fileList) {
  if (busy || !fileList.length) return;
  const files = [...fileList];
  const videos = files.filter(file => file.type.startsWith('video/') || /\.(mp4|webm|mov|m4v)$/i.test(file.name));
  const images = files.filter(file => /\.(png|jpe?g|webp)$/i.test(file.name));
  if (videos.length > 1 || (videos.length && images.length)) { setNotice('Öppna ett filmklipp i taget, eller välj enbart bilder.', true); return; }
  if (!videos.length && images.length !== files.length) { setNotice('Välj en film eller bilder i PNG, WebP eller JPG.', true); return; }
  await task(videos.length ? 'Läser film…' : 'Läser bilder…', async (signal, progress) => {
    if (videos.length) {
      const replacement = await openVideo(videos[0], signal);
      abortCheck(signal);
      closeVideo(source); source = replacement;
      $('clip-start').value = 0; $('clip-end').value = Math.min(source.duration, 5).toFixed(3); $('clip-end').max = source.duration; $('clip-start').max = source.duration;
      if (number('clip-end') > source.duration) $('clip-end').value = source.duration;
      $('source-name').textContent = source.file.name; $('source-meta').textContent = `${source.width} × ${source.height} px · ${source.duration.toFixed(2)} s`;
      $('export-name').value = safeName(source.file.name); updateEstimate();
      $('progress-label').textContent = 'Hämtar bildrutor…';
      await extractCurrent(signal, progress);
    } else {
      if (frames.length + images.length > LIMITS.frames) throw new Error(`Högst ${LIMITS.frames} rutor åt gången. Ta bort några rutor eller öppna färre bilder.`);
      let remaining = LIMITS.sourcePixels - pixelUsage();
      const assets = [];
      for (const [index, file] of naturalSort(images).entries()) {
        const asset = await readImage(file, remaining, signal); remaining -= asset.image.width * asset.image.height; assets.push(asset); progress((index + 1) / images.length); await pauseForUI();
      }
      abortCheck(signal);
      frames.push(...assets.map(makeFrame)); history = []; current = 0; invalidateDownload(); renderFrames();
      if (frames.length === assets.length) $('export-name').value = safeName(images[0].name).replace(/[-_]?\d+$/, '') || 'animation';
      setNotice(`${assets.length} bilder tillagda i filnamnsordning.`);
    }
  });
}

function mutate(action) {
  if (busy) return;
  stopPlayback(); checkpoint(); action(); current = 0; lastAnchor = 0; invalidateDownload(); renderFrames();
}

function duplicate(reverse = false) {
  const active = selected();
  if (frames.length + active.length > LIMITS.frames) { setNotice(`Sekvensen får innehålla högst ${LIMITS.frames} rutor.`, true); return; }
  mutate(() => { frames.push(...(reverse ? [...active].reverse() : active).map(f => makeFrame(f.asset))); });
}

async function exportAnimation() {
  await task('Skapar export…', async (signal, progress) => {
    const active = selected(), layout = exportLayout(active), name = safeName($('export-name').value), mode = $('export-format').value;
    const size = cellSize(), entries = [], sheet = mode === 'frames' ? null : canvas(layout.sheetWidth, layout.sheetHeight);
    const ctx = sheet?.getContext('2d');
    for (let i = 0; i < active.length; i++) {
      abortCheck(signal);
      const image = processed(active[i].asset);
      const frameCanvas = canvas(layout.width, layout.height);
      drawFitted(frameCanvas.getContext('2d'), image, layout.width, layout.height, size);
      if (mode === 'frames') entries.push({ name: `${name}_${String(i + 1).padStart(4, '0')}.png`, bytes: new Uint8Array(await (await pngBlob(frameCanvas)).arrayBuffer()) });
      else ctx.drawImage(frameCanvas, layout.positions[i].x, layout.positions[i].y);
      progress((i + 1) / active.length * .9); await pauseForUI();
    }
    abortCheck(signal);
    let blob, filename;
    if (mode === 'sheet') { blob = await pngBlob(sheet); filename = `${name}.png`; }
    else {
      if (sheet) entries.push({ name: `${name}.png`, bytes: new Uint8Array(await (await pngBlob(sheet)).arrayBuffer()) });
      const json = metadata(name, layout, number('preview-fps'), active.map(f => f.asset), mode === 'frames' ? 'frames' : 'sheet');
      entries.push({ name: `${name}.json`, bytes: new TextEncoder().encode(JSON.stringify(json, null, 2)) });
      blob = zipStore(entries); filename = `${name}-${mode === 'frames' ? 'frames' : 'spritesheet'}.zip`;
    }
    abortCheck(signal); invalidateDownload(); downloadURL = URL.createObjectURL(blob);
    const link = $('download-link'); link.href = downloadURL; link.download = filename; link.textContent = `Ladda ner ${filename} igen`; link.hidden = false; link.click(); progress(1);
    setNotice(`${filename} är klar (${(blob.size / 1024 / 1024).toFixed(2)} MB). Använd länken under export om nedladdningen inte startade.`);
  });
}

$('open-button').onclick = $('choose-button').onclick = () => { $('file-input').value = ''; $('file-input').click(); };
$('file-input').onchange = event => void importFiles(event.target.files);
for (const type of ['dragenter', 'dragover']) document.addEventListener(type, event => { event.preventDefault(); if (!busy) $('dropzone').classList.add('drag-over'); });
document.addEventListener('dragleave', event => { if (!event.relatedTarget) $('dropzone').classList.remove('drag-over'); });
document.addEventListener('drop', event => { event.preventDefault(); $('dropzone').classList.remove('drag-over'); void importFiles(event.dataTransfer.files); });
$('cancel-button').onclick = () => controller?.abort();
$('extract-button').onclick = () => task('Hämtar bildrutor…', extractCurrent);
for (const id of ['clip-start', 'clip-end', 'source-fps', 'source-size']) $(id).addEventListener('input', updateEstimate);
$('select-all').onclick = () => mutate(() => frames.forEach(f => f.selected = true));
$('select-none').onclick = () => mutate(() => frames.forEach(f => f.selected = false));
$('invert').onclick = () => mutate(() => frames.forEach(f => f.selected = !f.selected));
$('duplicate').onclick = () => duplicate(); $('pingpong').onclick = () => duplicate(true);
$('reverse').onclick = () => mutate(() => { const reversed = selected().map(f => f.asset).reverse(); let i = 0; frames.forEach(f => { if (f.selected) f.asset = reversed[i++]; }); });
$('remove').onclick = () => mutate(() => { frames = frames.filter(f => !f.selected); });
$('undo').onclick = () => { if (busy || !history.length) return; stopPlayback(); frames = history.pop(); current = 0; invalidateDownload(); renderFrames(); };

function toggleCard(index, shift) {
  if (busy || !frames[index]) return;
  stopPlayback(); const value = !frames[index].selected;
  if (shift) { for (let i = Math.max(0, Math.min(lastAnchor, index)); i <= Math.max(lastAnchor, index) && i < frames.length; i++) frames[i].selected = value; }
  else frames[index].selected = value;
  lastAnchor = index; paintValue = value; syncSelection();
}
$('frame-grid').addEventListener('pointerdown', event => {
  const card = event.target.closest('.frame-card');
  paintChanged = false;
  if (!card || busy || event.button !== 0 || event.pointerType !== 'mouse') return;
  checkpoint(); paintChanged = true; toggleCard(Number(card.dataset.index), event.shiftKey);
});
$('frame-grid').addEventListener('pointerover', event => {
  const card = event.target.closest('.frame-card');
  if (!card || busy || event.buttons !== 1 || paintValue === null) return;
  frames[Number(card.dataset.index)].selected = paintValue; syncSelection();
});
document.addEventListener('pointerup', () => { paintValue = null; });
document.addEventListener('pointercancel', () => { paintValue = null; paintChanged = false; });
$('frame-grid').addEventListener('click', event => {
  const card = event.target.closest('.frame-card'); if (!card || busy) return;
  if (paintChanged && event.detail > 0) { paintChanged = false; return; }
  paintChanged = false;
  checkpoint(); toggleCard(Number(card.dataset.index), event.shiftKey); paintValue = null;
});
$('thumb-size').oninput = () => document.documentElement.style.setProperty('--thumb', `${number('thumb-size')}px`);
$('play').onclick = togglePlayback; $('step-back').onclick = () => step(-1); $('step-next').onclick = () => step(1);
$('preview-fps').oninput = () => { invalidateDownload(); refreshControls(); drawPreview(); schedulePlayback(); };
$('preview-bg').onchange = () => refreshControls();
$('pixelated').onchange = () => { invalidateDownload(); refreshControls(); drawPreview(); void drawThumbnails(); };

let cleanupTimeout;
for (const id of ['cleanup-enabled', 'bg-mode', 'bg-color', 'tolerance', 'softness', 'edge-passes', 'connected-only']) $(id).addEventListener('input', () => {
  $('tolerance-value').textContent = number('tolerance'); $('softness-value').textContent = number('softness'); $('custom-color-label').hidden = $('bg-mode').value !== 'custom';
  cleanupRevision++; cleaned = new WeakMap(); ++thumbRevision; invalidateDownload(); refreshControls();
  clearTimeout(cleanupTimeout); cleanupTimeout = setTimeout(() => { drawPreview(); void drawThumbnails(); }, 90);
});
for (const id of ['columns', 'padding', 'export-scale', 'export-name', 'export-format']) $(id).addEventListener('input', () => { invalidateDownload(); updateExport(); });
$('export-button').onclick = exportAnimation;
$('help-button').onclick = () => $('help-dialog').showModal(); $('close-help').onclick = () => $('help-dialog').close();
document.addEventListener('keydown', event => {
  if (event.target.matches('input, select, textarea, button, [contenteditable]') || $('help-dialog').open) return;
  if (event.code === 'Space') { event.preventDefault(); togglePlayback(); }
  if (event.key === 'ArrowLeft') { event.preventDefault(); step(-1); }
  if (event.key === 'ArrowRight') { event.preventDefault(); step(1); }
  if ((event.ctrlKey || event.metaKey) && event.key.toLowerCase() === 'z') { event.preventDefault(); $('undo').click(); }
});
document.addEventListener('visibilitychange', () => { if (document.hidden) stopPlayback(); });
window.addEventListener('beforeunload', event => { if (frames.length || busy) { event.preventDefault(); event.returnValue = ''; } });
refreshControls(); drawPreview();
