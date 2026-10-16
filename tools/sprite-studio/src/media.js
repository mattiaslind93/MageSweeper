import { LIMITS, fitDimensions } from './engine.js';

export const pauseForUI = () => new Promise(resolve => setTimeout(resolve, 0));
export function canvas(width, height) { const result = document.createElement('canvas'); result.width = width; result.height = height; return result; }
export function abortCheck(signal) { if (signal?.aborted) throw new DOMException('Avbruten', 'AbortError'); }

function mediaEvent(element, event, signal, action) {
  return new Promise((resolve, reject) => {
    let timeout;
    const finish = error => {
      clearTimeout(timeout); element.removeEventListener(event, success); element.removeEventListener('error', failure); signal?.removeEventListener('abort', aborted);
      error ? reject(error) : resolve();
    };
    const success = () => finish();
    const failure = () => finish(new Error('Filmen kunde inte läsas. Prova MP4 med H.264 eller WebM.'));
    const aborted = () => finish(new DOMException('Avbruten', 'AbortError'));
    element.addEventListener(event, success, { once: true }); element.addEventListener('error', failure, { once: true }); signal?.addEventListener('abort', aborted, { once: true });
    timeout = setTimeout(() => finish(new Error('Det tog för lång tid att läsa filmen. Prova ett annat format.')), 20000);
    if (signal?.aborted) { aborted(); return; }
    try { action(); } catch (error) { finish(error); }
  });
}

export async function openVideo(file, signal) {
  const url = URL.createObjectURL(file), video = document.createElement('video');
  video.muted = true; video.playsInline = true; video.preload = 'auto';
  try {
    await mediaEvent(video, 'loadeddata', signal, () => { video.src = url; video.load(); });
    if (!Number.isFinite(video.duration) || video.duration <= 0 || !video.videoWidth) throw new Error('Filmen saknar läsbar längd eller bildstorlek. Prova en MP4 med H.264.');
    return { video, url, file, duration: video.duration, width: video.videoWidth, height: video.videoHeight };
  } catch (error) { video.removeAttribute('src'); video.load(); URL.revokeObjectURL(url); throw error; }
}

export function closeVideo(source) { if (!source) return; source.video.pause(); source.video.removeAttribute('src'); source.video.load(); URL.revokeObjectURL(source.url); }

export async function extractVideo(source, times, maxSide, signal, progress = () => {}) {
  const size = fitDimensions(source.width, source.height, maxSide);
  if (size.width * size.height * times.length > LIMITS.sourcePixels || Math.max(size.width, size.height) > 4096) throw new Error('För mycket bilddata. Välj lägre upplösning, färre rutor eller ett kortare klipp.');
  const result = [];
  for (let i = 0; i < times.length; i++) {
    abortCheck(signal);
    if (Math.abs(source.video.currentTime - times[i]) > 0.00001 || source.video.readyState < 2) await mediaEvent(source.video, 'seeked', signal, () => { source.video.currentTime = times[i]; });
    abortCheck(signal);
    const image = canvas(size.width, size.height);
    image.getContext('2d').drawImage(source.video, 0, 0, size.width, size.height);
    result.push({ image, label: `${source.file.name} · ${times[i].toFixed(3)} s`, time: times[i] });
    progress((i + 1) / times.length);
    await pauseForUI();
  }
  return result;
}

export async function readImage(file, remainingPixels, signal) {
  abortCheck(signal);
  let bitmap;
  try { bitmap = await createImageBitmap(file); } catch { throw new Error(`Bilden ”${file.name}” kunde inte läsas.`); }
  try {
    abortCheck(signal);
    if (bitmap.width * bitmap.height > remainingPixels || Math.max(bitmap.width, bitmap.height) > 4096) throw new Error('Bilderna är för stora. Högst 4 096 px per sida och 48 miljoner källpixlar totalt.');
    const image = canvas(bitmap.width, bitmap.height); image.getContext('2d').drawImage(bitmap, 0, 0);
    return { image, label: file.name, time: null };
  } finally { bitmap.close(); }
}

export function pngBlob(image) { return new Promise((resolve, reject) => image.toBlob(blob => blob ? resolve(blob) : reject(new Error('PNG-exporten misslyckades. Minska bildstorleken och försök igen.')), 'image/png')); }
