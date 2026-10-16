"""Create deterministic local QA inputs. Requires ffmpeg only for the video test."""
from pathlib import Path
import struct
import subprocess
import zlib

root = Path(__file__).resolve().parent.parent / 'qa'
root.mkdir(exist_ok=True)
video = root / 'testclip.mp4'
if not video.exists():
    subprocess.run(['ffmpeg', '-hide_banner', '-loglevel', 'error', '-f', 'lavfi', '-i', 'testsrc2=size=96x64:rate=12:duration=2', '-c:v', 'libx264', '-pix_fmt', 'yuv420p', str(video)], check=True)


def chunk(tag, blob):
    return struct.pack('!I', len(blob)) + tag + blob + struct.pack('!I', zlib.crc32(tag + blob) & 0xffffffff)


for number, width in [(1, 96), (2, 64), (10, 80)]:
    target = root / f'frame{number}.png'
    if target.exists():
        continue
    height = 64
    data = bytearray()
    for y in range(height):
        data.append(0)
        for x in range(width):
            data.extend((210, 40 + number * 4, 50, 255) if 20 <= x < 40 and 20 <= y < 44 else (255, 255, 255, 255))
    target.write_bytes(b'\x89PNG\r\n\x1a\n' + chunk(b'IHDR', struct.pack('!IIBBBBB', width, height, 8, 6, 0, 0, 0)) + chunk(b'IDAT', zlib.compress(bytes(data))) + chunk(b'IEND', b''))
print('QA-filerna finns i', root)
