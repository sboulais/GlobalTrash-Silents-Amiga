#!/usr/bin/env python3
"""Build the Global Trash disk from the sources and compare it with the
original disk image.

usage: build_globaltrash.py    assemble the 8 programs with vasmm68k_mot, write
                               build/Silents-GlobalTrash.adf and compare it
                               with Silents-GlobalTrash.adf
       --regenerate            FIRST extract data/ from the original disk and
                               rewrite src/ from tools/maps/ (this destroys
                               manual changes in these files; src/hardware.i
                               is written by hand and kept)
       --previews              also write PNG previews of the pictures in
                               build/preview/

The sources are always assembled with "vasmm68k_mot -Fbin -devpac": the
Devpac compatibility mode of vasm, which also turns all optimisations off, so
the size of every instruction is the one written in the source (like Devpac
with OPT O-).  vasmm68k_mot is looked for in the PATH, or given by the
environment variable VASM.

The disk is a normal 880 KB disk of 80 cylinders of $2c00 bytes (2 sides x 11
sectors of 512 bytes).  There is no file system: every program starts on its
own cylinder.
"""
import hashlib
import os
import shutil
import struct
import subprocess
import sys

TOOLS = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(TOOLS)
sys.path.insert(0, TOOLS)

ORIGINAL = "Silents-GlobalTrash.adf"
BUILD = "build"
OUTPUT = BUILD + "/Silents-GlobalTrash.adf"
CYLINDER = 0x2C00
CYLINDERS = 80

# name (src/NAME.s, tools/maps/NAME.map, build/NAME.bin), load address, offset
# on the disk, length.  The order matters: src/main.s includes cube and tsl.
PROGRAMS = [
    ("cube", 0x40000, 0x1B800 + 0x3B970 - 0x24E2E, 0x1B5A),
    ("tsl", 0x58000, 0x1B800 + 0x35754 - 0x24E2E, 0x1F26),
    ("intro", 0x00084, 0 * CYLINDER, 10 * CYLINDER),
    ("main", 0x24E2E, 10 * CYLINDER, 25 * CYLINDER),
    ("vectors", 0x38000, 35 * CYLINDER, 3 * CYLINDER),
    ("picture", 0x58000, 38 * CYLINDER, 6 * CYLINDER),
    ("ship", 0x40400, 44 * CYLINDER, 7 * CYLINDER),
    ("theend", 0x20000, 51 * CYLINDER, 21 * CYLINDER),
]

# first cylinder, number of cylinders, file (the rest of the last one is zero)
DISK = [
    (0, 10, "build/intro.bin"),
    (10, 25, "build/main.bin"),
    (35, 3, "build/vectors.bin"),
    (38, 6, "build/picture.bin"),
    (44, 7, "build/ship.bin"),
    (51, 21, "build/theend.bin"),
    (72, 8, "data/leftovers/old_balls_cyl72.bin"),      # never loaded: an older version
]
OLD_BALLS = 0x15B2C             # length of the last one

# previews: file, width, planes, interleaved, palette (program, address,
# step, number of colours, first colour) or None for grey
PREVIEWS = [
    ("intro_picture_320x256x5", 320, 5, True, None),
    ("intro_text_320x171x2", 320, 2, True, None),
    ("bobs", 0, 0, True, None),
    ("scrollfont_768x15x1", 768, 1, True, None),
    ("textfont_768x15x3", 768, 3, True, ("main", 0x338A6, 2, 7, 1)),
    ("panel_352x64x5_ni", 352, 5, False, None),
    ("logo1_176x92x3", 176, 3, True, ("main", 0x3B960, 2, 8, 0)),
    ("logo2_176x79x3", 176, 3, True, ("main", 0x3A19A, 2, 7, 1)),
    ("logo3_176x88x3", 176, 3, True, ("main", 0x38D2C, 2, 7, 1)),
    ("theend_96x96x3_ni", 96, 3, False, None),
    ("title_global_320x97x1", 320, 1, True, None),
    ("title_trash_320x97x1", 320, 1, True, None),
    ("title_by_320x194x1", 320, 1, True, None),
    ("title_silents_320x97x1", 320, 1, True, None),
    ("picture_368x290x5_ni", 368, 5, False, ("picture", 0x58214, 2, 32, 0)),
    ("andfinally_320x14x2", 320, 2, True, ("theend", 0x201A8, 2, 3, 1)),
    ("credfont_320x8x2", 320, 2, True, ("theend", 0x2129E, 2, 3, 1)),
]


def path(name):
    return os.path.join(ROOT, name)


def read(name):
    with open(path(name), "rb") as f:
        return f.read()


def write(name, data):
    os.makedirs(os.path.dirname(path(name)), exist_ok=True)
    with open(path(name), "wb") as f:
        f.write(data)


def boot_checksum(block):
    """The AmigaDOS boot block checksum: sum with carry, complemented."""
    s = 0
    for i in range(0, 1024, 4):
        if i != 4:
            s += struct.unpack_from(">I", block, i)[0]
            if s > 0xFFFFFFFF:
                s = (s & 0xFFFFFFFF) + 1
    return ~s & 0xFFFFFFFF


def regenerate():
    """Cut the programs out of the original disk and disassemble every one with
    its map, which also writes the files in data/."""
    adf = read(ORIGINAL)
    for name, org, offset, length in PROGRAMS:
        original = BUILD + "/original/%s.bin" % name
        write(original, adf[offset:offset + length])
        out = subprocess.run([sys.executable, os.path.join(TOOLS, "disasm.py"), original,
                              "%x" % org, "tools/maps/%s.map" % name, "."], cwd=ROOT,
                             check=True, stdout=subprocess.PIPE, text=True).stdout
        print(out.strip().splitlines()[-1])
    first, count, name = DISK[-1]
    write(name, adf[first * CYLINDER:first * CYLINDER + OLD_BALLS])


def find_vasm():
    vasm = os.environ.get("VASM") or shutil.which("vasmm68k_mot")
    if not vasm or not os.path.exists(vasm):
        raise SystemExit("vasmm68k_mot not found: put it in the PATH or set "
                         "VASM=/path/to/vasmm68k_mot")
    return vasm


def assemble(vasm):
    for name, _, _, length in PROGRAMS:
        src, out = "src/%s.s" % name, BUILD + "/%s.bin" % name
        result = subprocess.run([vasm, "-quiet", "-Fbin", "-devpac", "-o", out, src], cwd=ROOT,
                                stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
        # -devpac always prints "Total: 0 optimizations and 0 translations."
        messages = [l for l in result.stdout.splitlines() if l.strip() and
                    not l.startswith("Total: 0 optimizations and 0 translations")]
        if messages:
            print("\n".join(messages))
        if result.returncode:
            raise SystemExit("vasm failed on %s" % src)
        size = len(read(out))
        print("assembled %-16s %6d bytes" % (src, size))
        if name in ("cube", "tsl") and size != length:
            print("  note: %s was %d bytes, so everything after it moves" % (src, length))
    boot = read(BUILD + "/intro.bin")[:1024]
    stored = struct.unpack_from(">I", boot, 4)[0]
    if stored != boot_checksum(boot):
        raise SystemExit("wrong boot block checksum: $%08x, should be $%08x"
                         % (stored, boot_checksum(boot)))


def make_disk():
    adf = bytearray(CYLINDERS * CYLINDER)
    for first, count, name in DISK:
        data = read(name)
        if len(data) > count * CYLINDER:
            raise SystemExit("%s: %d bytes, more than %d cylinders" % (name, len(data), count))
        adf[first * CYLINDER:first * CYLINDER + len(data)] = data
    write(OUTPUT, bytes(adf))
    return bytes(adf)


def previews():
    import planar2png
    orgs = {name: org for name, org, _, _ in PROGRAMS}
    for name, width, planes, interleaved, pal in PREVIEWS:
        if not width:
            continue
        raw = read("data/gfx/%s.raw" % name)
        if not interleaved:                     # one plane after the other: interleave
            row, plane = width // 8, len(raw) // planes
            raw = b"".join(raw[p * plane + y * row:p * plane + (y + 1) * row]
                           for y in range(plane // row) for p in range(planes))
        palette = None
        if pal:
            prog, address, step, count, start = pal
            binary = read(BUILD + "/%s.bin" % prog)
            palette = [0] * start + [struct.unpack_from(">H", binary, address - orgs[prog] +
                                                        step * i)[0] for i in range(count)]
            palette += [0] * ((1 << planes) - len(palette))
        write(BUILD + "/preview/%s.png" % name, planar2png.convert(raw, width, planes, palette))
    # the balls from the last part: unpack them like UnpackAnim in src/theend/balls.s
    bits, packed = read("data/anim/balls_bits.bin"), iter(read("data/anim/balls_bytes.bin"))
    mem = bytes(next(packed) if b >> i & 1 else 0 for b in bits for i in range(8))
    palette = list(struct.unpack_from(">32H", read(BUILD + "/theend.bin"), 0x966))

    def screen(at, lines):
        size = 40 * lines
        return b"".join(mem[at + p * size + y * 40:at + p * size + y * 40 + 40]
                        for y in range(lines) for p in range(5))
    top, bottom = screen(0x40, 60), screen(0x2F20, 47)
    for i in range(9):
        middle = screen(0x53D8 + i * 0x7468, 149)
        write(BUILD + "/preview/balls_%d.png" % (i + 1),
              planar2png.convert(top + middle + bottom, 320, 5, palette))
    print("previews written in", BUILD + "/preview")


def main():
    if set(sys.argv[1:]) - {"--previews", "--regenerate"}:
        raise SystemExit(__doc__)
    vasm = find_vasm()
    os.makedirs(path(BUILD), exist_ok=True)
    if "--regenerate" in sys.argv:
        regenerate()
    print("assembler:", vasm)
    assemble(vasm)
    disk = make_disk()
    print("SHA-256 of %s:\n%s" % (OUTPUT, hashlib.sha256(disk).hexdigest()))
    if "--previews" in sys.argv:
        previews()
    if os.path.exists(path(ORIGINAL)):
        original = read(ORIGINAL)
        if disk != original:
            for c in range(CYLINDERS):
                if disk[c * CYLINDER:(c + 1) * CYLINDER] != original[c * CYLINDER:(c + 1) * CYLINDER]:
                    print("cylinder %d differs" % c)
            raise SystemExit("identical to %s: NO" % ORIGINAL)
        print("identical to %s: YES" % ORIGINAL)


if __name__ == "__main__":
    main()
