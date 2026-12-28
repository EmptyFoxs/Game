"""Add narrow Android 11+ speech service visibility to Godot 4.8's binary manifest.
Run on the unsigned export, before zipalign and signing. No broad app visibility.
"""
from pathlib import Path
import re
import struct
import sys
import zipfile


def visibility(raw):
    def word(at):
        return struct.unpack_from("<I", raw, at)[0]

    kind, header, size, pool, h, length, count, styles, flags, start, style_start = struct.unpack_from("<HHIHHIIIIII", raw)
    if (kind, header, size, pool, h, styles, flags, start, style_start) != (3, 8, len(raw), 1, 28, 0, 0, 28+4*count, 0):
        raise ValueError("Unexpected XML layout. Check the Android export template.")
    offsets = list(struct.unpack_from("<%dI" % count, raw, 36))
    body = bytearray(raw[8+start:8+length])
    names = []
    for off in offsets:
        n, = struct.unpack_from("<H", body, off)
        names.append(body[off+2:off+2+2*n].decode("utf-16-le"))
    service = "android.intent.action.TTS_SERVICE"
    if service in names and "queries" in names:
        return raw
    if "queries" in names:
        raise ValueError("Unexpected queries block")
    for s in ("queries", "intent", service):
        if s in names:
            continue
        names.append(s)
        offsets.append(len(body))
        body.extend(struct.pack("<H", len(s))+s.encode("utf-16-le")+b"\0\0")
    body.extend(bytes(-len(body) % 4))
    start = 28 + len(offsets)*4
    pool = struct.pack("<HHIIIIII", 1, 28, start+len(body), len(names), 0, 0, start, 0)
    pool += struct.pack("<%dI" % len(offsets), *offsets)+body
    p = 8 + length
    while p < len(raw):
        if word(p) & 65535 == 0x102 and names[word(p+20)] == "application":
            break
        if word(p+4) < 8:
            raise ValueError("Truncated XML")
        p += word(p+4)
    if p >= len(raw):
        raise ValueError("Missing application")
    line = word(p+8)
    null = 0xffffffff

    def start_tag(key, attr=b""):
        return struct.pack("<HHIIIIIHHHHHH", 0x102, 16, 36+len(attr), line, null, null,
                           names.index(key), 20, 20, len(attr)//20, 0, 0, 0)+attr

    def end_tag(key):
        return struct.pack("<HHIIIII", 0x103, 16, 24, line, null, null, names.index(key))

    ns = names.index("http://schemas.android.com/apk/res/android")
    value = names.index(service)
    attr = struct.pack("<IIIHBBI", ns, names.index("name"), value, 8, 0, 3, value)
    block = start_tag("queries")+start_tag("intent")+start_tag("action", attr)
    block += end_tag("action")+end_tag("intent")+end_tag("queries")
    payload = pool+raw[8+length:p]+block+raw[p:]
    return struct.pack("<HHI", 3, 8, 8+len(payload))+payload


def validate_manifest(data):
    for item in ("android.intent.action.TTS_SERVICE", "io.github.emptyfoxs.drumir"):
        if item.encode("utf-16-le") not in data:
            raise ValueError("Missing offline Drumir package or text-to-speech service")
    if "android.permission.INTERNET".encode("utf-16-le") in data:
        raise ValueError("Unexpected Internet permission")


if __name__ == "__main__":
    if len(sys.argv) not in (3, 4):
        raise SystemExit("usage: tts23.py BASE.apk OUTPUT.apk [EXPORT_VERSION]")
    project = Path(__file__).resolve().parents[2] / "drumir-src" / "project.godot"
    version = sys.argv[3] if len(sys.argv) == 4 else re.search(
        r'^config/version="([^"]+)"$', project.read_text(encoding="utf-8"), re.M
    )[1]
    if not version:
        raise ValueError("Missing Drumir version")
    with zipfile.ZipFile(sys.argv[1]) as source:
        manifest = "AndroidManifest.xml"
        if source.namelist().count(manifest) != 1:
            raise ValueError("Expected exactly one Android manifest")
        patched = visibility(source.read(manifest))
        validate_manifest(patched)
        if version.encode("utf-16-le") not in patched:
            raise ValueError(f"Expected Drumir {version} manifest")
        with zipfile.ZipFile(sys.argv[2], "x") as dest:
            for info in source.infolist():
                dest.writestr(info, patched if info.filename == manifest else source.read(info))
