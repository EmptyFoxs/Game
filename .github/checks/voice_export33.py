"""Check the exact 0.33 voice resources and scripts in a Godot 4.8 export."""
from pathlib import Path
import re
from struct import unpack_from
import sys
import zipfile

src = Path('drumir-src')


def packed_files(data):
    magic, fmt, major, minor, _, flags, base, index = unpack_from('<4s5IQQ', data)
    if (magic, fmt, major, minor, flags) != (b'GDPC', 4, 4, 8, 2):
        raise ValueError('Expected a standalone unencrypted Godot 4.8 PCK')
    count, = unpack_from('<I', data, index)
    pos = index + 4
    files = {}
    for _ in range(count):
        length, = unpack_from('<I', data, pos)
        pos += 4
        path = data[pos:pos + length].rstrip(b'\0').decode()
        pos += length
        offset, size, _, mode = unpack_from('<QQ16sI', data, pos)
        pos += 36
        if mode or path in files or base + offset + size > index:
            raise ValueError('Invalid PCK entry ' + path)
        files[path] = memoryview(data)[base + offset:base + offset + size]
    return files


def verify(pck, apk=None):
    data = packed_files(pck.read_bytes())
    wanted = set()
    for folder, count in [('dub23', 45), ('listen33', 106)]:
        clips = sorted((src / folder).glob('*.ogg'))
        if len(clips) != count:
            raise ValueError('Unexpected recording count for ' + folder)
        for clip in clips:
            metadata = clip.relative_to(src).as_posix() + '.import'
            if metadata not in data:
                raise ValueError('Missing remap ' + metadata)
            rule = re.search(r'^path="res://([^"]+\.oggvorbisstr)"$', (src / metadata).read_text(), re.M)
            if not rule or rule[1].encode() not in bytes(data[metadata]):
                raise ValueError('Wrong remap ' + metadata)
            asset = rule[1]
            if asset in wanted or asset not in data or (src / asset).read_bytes() != data[asset]:
                raise ValueError('Missing, duplicate or stale recording ' + asset)
            wanted.update([metadata, asset])
        print(folder, count, 'distinct offline clips and remaps')
    scripts = {s.relative_to(src).as_posix() + 'c' for s in src.rglob('*.gd') if '.godot' not in s.parts}
    if not scripts or scripts - data.keys():
        raise ValueError('Missing scripts ' + str(sorted(scripts - data.keys())))
    if apk:
        with zipfile.ZipFile(apk) as z:
            names = z.namelist()
            for item in sorted(scripts | wanted):
                name = 'assets/' + item
                if names.count(name) != 1 or z.read(name) != data[item]:
                    raise ValueError('Android and Web differ at ' + name)
            print('APK and Web agree on all voice resources and', len(scripts), 'compiled scripts')


if __name__ == '__main__':
    verify(*map(Path, sys.argv[1:]))
