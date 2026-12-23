"""Prints what a Google Play bundle declares and fails when it does not match the project.
Usage: python3 tools/check_bundle.py <file.aab>"""
import os
import re
import struct
import sys
import zipfile

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
PACKAGE = "com.redbrickdev.luckyrolls"
TARGET_SDK = "36"
ALLOWED = {"android.permission.VIBRATE"}
PAGE_16K = 16384


def varint(b, i):
    value = shift = 0
    while True:
        byte = b[i]
        i += 1
        value |= (byte & 127) << shift
        shift += 7
        if byte < 128:
            return value, i


def fields(b):
    """Protobuf message as (field number, value) pairs."""
    i, out = 0, []
    while i < len(b):
        tag, i = varint(b, i)
        wire = tag & 7
        if wire == 0:
            value, i = varint(b, i)
        elif wire == 2:
            size, i = varint(b, i)
            value, i = b[i:i + size], i + size
        elif wire in (1, 5):
            size = 8 if wire == 1 else 4
            value, i = b[i:i + size], i + size
        else:
            raise ValueError("unexpected wire type %d" % wire)
        out.append((tag >> 3, value))
    return out


def get(message, number, default=b""):
    return next((v for k, v in message if k == number), default)


def elements(node):
    """Every element of the compiled manifest as (name, attributes)."""
    raw = get(fields(node), 1, None)
    if raw is None:
        return
    element = fields(raw)
    attrs = {}
    for number, value in element:
        if number == 4:
            a = fields(value)
            attrs[get(a, 2).decode()] = get(a, 3).decode()
    yield get(element, 3).decode(), attrs
    for number, value in element:
        if number == 5:
            yield from elements(value)


def load_alignments(lib):
    offset = struct.unpack_from("<Q", lib, 32)[0]
    size, count = struct.unpack_from("<HH", lib, 54)
    headers = [offset + i * size for i in range(count)]
    return [struct.unpack_from("<Q", lib, h + 48)[0] for h in headers if struct.unpack_from("<I", lib, h)[0] == 1]


def main(path):
    project = open(os.path.join(ROOT, "project.godot")).read()
    version = re.search(r'^config/version="(.*)"$', project, re.M).group(1)
    major, minor, patch = (int(p) for p in version.split("-")[0].split("."))
    bundle = zipfile.ZipFile(path)
    tree = list(elements(bundle.read("base/manifest/AndroidManifest.xml")))
    manifest = dict(tree[0][1])
    sdk = next(a for n, a in tree if n == "uses-sdk")
    app = next(a for n, a in tree if n == "application")
    asked = {a["name"] for n, a in tree if n.startswith("uses-permission")}
    own = {a["name"] for n, a in tree if n == "permission"}
    checks = [
        ("package", manifest.get("package"), PACKAGE),
        ("version name", manifest.get("versionName"), version),
        ("version code", manifest.get("versionCode"), str(major * 10000 + minor * 100 + patch)),
        ("target SDK", sdk.get("targetSdkVersion"), TARGET_SDK),
        ("backup allowed", app.get("allowBackup"), "false"),
        ("debuggable", app.get("debuggable", "false"), "false"),
        ("permissions beyond " + ", ".join(sorted(ALLOWED)), sorted(asked - own - ALLOWED), []),
    ]
    for name in bundle.namelist():
        if re.search(r"/lib/(arm64-v8a|x86_64)/.*\.so$", "/" + name):
            smallest = min(load_alignments(bundle.read(name)))
            checks.append((name + " 16 KB aligned", smallest % PAGE_16K == 0, True))
    # BundleConfig.optimizations.uncompress_native_libraries.alignment: 2 is 16 KB.
    libs = fields(get(fields(get(fields(bundle.read("BundleConfig.pb")), 2)), 2))
    checks.append(("16 KB alignment in APKs made by Play", get(libs, 2, 0), 2))
    print("min SDK: %s" % sdk.get("minSdkVersion"))
    print("permissions asked: %s" % ", ".join(sorted(asked)))
    failed = False
    for label, found, wanted in checks:
        good = found == wanted
        failed = failed or not good
        print("%s %s: %s%s" % ("ok  " if good else "FAIL", label, found, "" if good else " (expected %s)" % wanted))
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1]))
