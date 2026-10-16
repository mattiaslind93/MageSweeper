import { extractionTimes, cleanRgba, zipStore, crc32 } from '../src/engine.js';
import { openVideo, closeVideo, extractVideo, pngBlob, readImage } from '../src/media.js';

const output = document.getElementById('results');
function assert(value, message) { if (!value) throw new Error(message); output.textContent += `PASS ${message}\n`; }
document.getElementById('run').onclick = async () => {
  output.textContent = ''; document.getElementById('samples').replaceChildren();
  let source;
  try {
    const blob = await (await fetch('../qa/testclip.mp4')).blob();
    source = await openVideo(new File([blob], 'testclip.mp4', { type: 'video/mp4' }));
    assert(source.width === 96 && source.height === 64 && source.duration === 2, 'H.264-film avkodas med rätt storlek och längd');
    const frames = await extractVideo(source, extractionTimes(.5, 1.5, 4, 2), 0);
    assert(frames.length === 4 && frames[0].time === .5 && frames[3].time === 1.25, 'Trimning ger fyra rutor vid 0.50, 0.75, 1.00, 1.25 sekunder');
    const pixels = frames.map(frame => frame.image.getContext('2d').getImageData(0, 0, 96, 64).data);
    assert(new Set(pixels.map(crc32)).size === 4, 'Samtliga extraherade filmrutor har olika verkligt bildinnehåll');
    const atZero = await extractVideo(source, [0], 48);
    assert(atZero[0].image.width === 48 && atZero[0].image.height === 32, 'Återsökning till filmstart och nedskalning fungerar');
    const cancel = new AbortController();
    let aborted = false;
    try { await extractVideo(source, [0, .2, .4], 0, cancel.signal, () => cancel.abort()); } catch (error) { aborted = error.name === 'AbortError'; }
    assert(aborted, 'Pågående extraktion kan avbrytas');
    const recovered = await extractVideo(source, [.75], 0);
    assert(recovered.length === 1, 'Ny extraktion fungerar efter avbrott');
    const imageFile = new File([await (await fetch('../qa/frame1.png')).blob()], 'frame1.png', { type: 'image/png' });
    const asset = await readImage(imageFile, 48000000);
    const ctx = asset.image.getContext('2d'); const data = ctx.getImageData(0, 0, 96, 64);
    data.data.set(cleanRgba(data.data, 96, 64, { enabled: true, tolerance: 24, softness: 12, passes: 0, connectedOnly: true })); ctx.putImageData(data, 0, 0);
    const png = await pngBlob(asset.image); const bitmap = await createImageBitmap(png); ctx.clearRect(0, 0, 96, 64); ctx.drawImage(bitmap, 0, 0); bitmap.close();
    assert(ctx.getImageData(0, 0, 1, 1).data[3] === 0, 'Exporterad PNG bevarar transparent bakgrund efter återavkodning');
    assert(ctx.getImageData(25, 25, 1, 1).data[3] === 255, 'Figuren är fortfarande opak efter friläggning och PNG-export');
    const zipped = await zipStore([{ name: 'test.png', bytes: new Uint8Array(await png.arrayBuffer()) }]).arrayBuffer();
    assert(new DataView(zipped).getUint32(0, true) === 0x04034b50, 'ZIP-export innehåller en verklig PNG');
    const zipLength = new DataView(zipped).getUint32(18, true);
    const pngFromZip = new Blob([zipped.slice(38, 38 + zipLength)], { type: 'image/png' });
    const zipBitmap = await createImageBitmap(pngFromZip);
    assert(zipBitmap.width === 96 && zipBitmap.height === 64, 'PNG går att läsa direkt ur ZIP-filens innehåll'); zipBitmap.close();
    for (const frame of frames) document.getElementById('samples').append(frame.image);
    document.getElementById('samples').append(asset.image);
    output.textContent += '\nALLA 10 MEDIETESTER GODKÄNDA';
  } catch (error) { output.textContent += `FAIL ${error.stack || error.message}`; }
  finally { closeVideo(source); }
};
