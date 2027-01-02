#!/usr/bin/env python3
"""Packs the programs that Blood's ui package gives to the graphics card. Only for Mac and Windows.

Usage: pack-shaders.py FOLDER [intel]. Prints the path of a file for clang's -ivfsoverlay.

The ui package has them as arrays in C headers, 166 KB on a Mac. This makes headers that hold them
packed, and unpack them with what the system has the first time they are used. The file for clang
puts these headers in the place of the first ones, so the package itself stays as it is.
Each array keeps its name and its sizeof.

With "intel", it leaves out the programs that are ready to use, and the Mac compiles them from their source when
the app opens. On real Intel Macs the ready ones draw no text, without an error (anomalyco/blood#13371).
"""
import ctypes, json, lzma, os, re, sys

MAC = """#include <compression.h>
#include <dispatch/dispatch.h>
#include <stdlib.h>
static const unsigned char *small_all(void) {
    static unsigned char *all;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        all = malloc(sizeof(small_t));
        if (!all || compression_decode_buffer(all, sizeof(small_t), small_packed, sizeof(small_packed), NULL, COMPRESSION_LZMA) != sizeof(small_t)) abort();
    });
    return all;
}
"""

WINDOWS = """#include <windows.h>
#include <compressapi.h>
#include <stdlib.h>
static BOOL CALLBACK small_unpack(PINIT_ONCE once, PVOID with, PVOID *out) {
    static unsigned char all[sizeof(small_t)];
    DECOMPRESSOR_HANDLE h;
    SIZE_T n = 0;
    if (!CreateDecompressor(COMPRESS_ALGORITHM_LZMS, NULL, &h)) abort();
    if (!Decompress(h, small_packed, sizeof(small_packed), all, sizeof(all), &n) || n != sizeof(all)) abort();
    CloseDecompressor(h);
    *out = all;
    return TRUE;
}
static const unsigned char *small_all(void) {
    static INIT_ONCE once = INIT_ONCE_STATIC_INIT;
    void *all;
    InitOnceExecuteOnce(&once, small_unpack, NULL, &all);
    return all;
}
"""


def lzms(data):
    cab = ctypes.WinDLL("cabinet", use_last_error=True)
    h, n = ctypes.c_void_p(), ctypes.c_size_t()
    out = ctypes.create_string_buffer(len(data) + 65536)
    if not cab.CreateCompressor(5, None, ctypes.byref(h)):
        raise ctypes.WinError(ctypes.get_last_error())
    if not cab.Compress(h, data, ctypes.c_size_t(len(data)), out, ctypes.c_size_t(len(out)), ctypes.byref(n)):
        raise ctypes.WinError(ctypes.get_last_error())
    return out.raw[: n.value]


def content(body, folder):
    """The bytes between the braces of an array."""
    out = b""
    for line in body.splitlines():
        line = line.split("//")[0].strip()
        if embed := re.match(r'#embed "(.+?)"', line):
            out += open(os.path.join(folder, embed[1]), "rb").read()
        else:
            out += bytes(int(n, 0) for n in line.split(",") if n.strip())
    return out


ARRAY = re.compile(r"static const (char|unsigned char|uint8_t) (\w+)\[\] = \{\n(.*?)\};\n", re.S)
windows = os.name == "nt"
intel = sys.argv[2:] == ["intel"]
into = os.path.abspath(sys.argv[1])
os.makedirs(into, exist_ok=True)
lock = open("package.lock").read()
ui = re.search(r'name: "ui"\n.*?hash: "blake3:(\w+)"', lock, re.S)[1]
if windows:
    cache = os.path.join(os.environ.get("LOCALAPPDATA", ""), "blood", "cache", "v1", "pkgs")
else:
    cache = os.path.expanduser("~/.cache/blood/v1/pkgs")
folder = os.path.join(os.environ.get("BLOOD_PKG_CACHE") or cache, ui, "win" if windows else "mac")
names = ["shaders_dxil.inc"] if windows else ["shaders_msl.h", "shaders_metallib.inc"]

all_bytes, fields, macros, files = b"", "", "", []
for name in names:
    text = open(os.path.join(folder, name), encoding="utf-8").read()
    if intel and name == "shaders_metallib.inc":
        # The ui package only uses the ready ones if this is the hash of the source.
        text, hashes = re.subn(r'(ui_metallib_source_hash\[\] = )"(\\x\w\w){32}"', lambda m: m[1] + '"' + "\\x00" * 32 + '"', text)
        text, libraries = re.subn(r'#embed "shaders.metallib"', "0", text)
        if (hashes, libraries) != (1, 1):
            sys.exit("pack-shaders.py: can't leave out the ready programs, because the ui package has changed")
    for kind, array, body in ARRAY.findall(text):
        data = content(body, folder)
        fields += f"    {kind} {array}[{len(data)}];\n"
        macros += f"#define {array} (((const small_t *)small_all())->{array})\n"
        all_bytes += data
    files.append(ARRAY.sub("", text))
if not all_bytes:
    sys.exit("pack-shaders.py: the ui package has no arrays like the ones this knows")
packed = lzms(all_bytes) if windows else lzma.compress(all_bytes, preset=9 | lzma.PRESET_EXTREME)
print(f"Shaders: {len(all_bytes)} bytes, packed {len(packed)}", file=sys.stderr)

files[0] += "typedef struct {\n" + fields + "} small_t;\n"
files[0] += "static const unsigned char small_packed[] = {" + ",".join(map(str, packed)) + "};\n"
files[0] += (WINDOWS if windows else MAC) + macros
roots = []
for name, text in zip(names, files):
    ours = os.path.join(into, name)
    with open(ours, "w", encoding="utf-8", newline="\n") as f:
        f.write(text)
    roots.append({"name": os.path.join(folder, name), "type": "file", "external-contents": ours})
# Blood asks clang which files it read, and only allows those of the package. So clang names the first ones.
overlay = os.path.join(into, "overlay.json")
with open(overlay, "w", encoding="utf-8") as f:
    json.dump({"version": 0, "use-external-names": False, "case-sensitive": not windows, "roots": roots}, f)
print(overlay)
