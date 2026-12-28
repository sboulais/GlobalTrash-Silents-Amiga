#!/usr/bin/env python3
"""Boot a disk image in the emulator of amiga.py.

amiga.py knows nothing about disks.  This wrapper adds just enough hardware
for a demo with its own MFM trackloader: drive 0 (head position, side, ready
and track 0 signals), DSKPT/DSKLEN reads with sync on $4489, both mouse
buttons, the blitter interrupt and the TRAP instruction.  Nothing is ever written to the image.

usage: rundisk.py <disk.adf> [options]
  --frames N        run until this 50 Hz frame
  --shot DIR        write PNG screenshots to DIR
  --every N         one screenshot every N frames (default 50)
  --at A,B,C        screenshots of these frames only
  --speed N         duration of one track read, in raster lines (default 60;
                    a real drive needs about 3700)
  --first N         every track read starts at sector N (default: anywhere)
  --click A,B       left mouse button held during frames A to B (repeatable)
  --rclick A,B      right mouse button held during frames A to B (repeatable)
  --dump F:FILE     write the 512 KB of memory after frame F (repeatable)
  --save F:FILE     save the state of the machine after frame F (repeatable)
  --load FILE       start from a saved state instead of booting; frame numbers
                    go on from there
  --trace FILE      write the address of every instruction executed
  --tracks          log every track read, with the frame and the address
"""
import argparse
import os
import pickle
import struct

import amiga
import cpu68k
import m68k

m68k.STRICT_BYTES = False
TRACK = 11 * 512
EVEN = 0x55555555


def mfm(data):
    """Odd/even encode longwords, without the clock bits."""
    n = int.from_bytes(data, "big")
    mask = int.from_bytes(b"\x55" * len(data), "big")
    return (n >> 1 & mask).to_bytes(len(data), "big") + (n & mask).to_bytes(len(data), "big")


def clocked(raw):
    """Add the MFM clock bits to a string of data bits."""
    n, bits = int.from_bytes(raw, "big"), len(raw) * 8
    mask = int.from_bytes(b"\xAA" * len(raw), "big")
    return (n | ~(n << 1 | n >> 1) & mask).to_bytes(len(raw), "big")


def encode_track(data, track, first=0):
    """Two revolutions of a standard AmigaDOS track, read from the sync word of
    sector `first` on: the head can be anywhere when the read starts."""
    out = []
    for s in range(11):
        sector = data[s * 512:s * 512 + 512]
        head = mfm(bytes((0xFF, track, s, 11 - s))) + bytes(32)
        chk = 0
        for (v,) in struct.iter_unpack(">I", head):
            chk ^= v
        body = mfm(sector)
        dchk = 0
        for (v,) in struct.iter_unpack(">I", body):
            dchk ^= v
        raw = head + mfm(struct.pack(">I", chk & EVEN)) + mfm(struct.pack(">I", dchk & EVEN)) + body
        out.append(b"\x44\x89\x44\x89" + clocked(raw) + b"\xAA\xAA\xAA\xAA")
    out[10] += b"\xAA" * 700                            # the track gap
    return b"".join(out[first:] + out + out[:first])[2:]


class Translator(cpu68k.Translator):
    """Adds TRAP, and operands patched by the very block that contains them:
    this demo loves to write into the displacements a few lines further on."""

    def block(self, pc):
        ins = super().block(pc)
        patched = {i.ops[-1][1] for i in ins if i.ops and i.ops[-1][0] in ("absl", "absw")}
        for i in ins:
            for o, at in zip(i.ops, i.extpos):
                if at is not None and o[0] in ("imm", "disp") and (
                        at in patched or i.size == "l" and at + 2 in patched):
                    self.cpu.dynamic.add(at)
        return ins

    def addr(self, o, size, at):
        if o[0] == "disp" and at in self.cpu.dynamic:
            return "%s+((r16(%d)^0x8000)-0x8000)" % (self.rd(o[1] + 8), at)
        return super().addr(o, size, at)

    def branch(self, i, start, end):
        if i.op == "trap":
            self.emit("@WB")
            self.emit("return trap(%d,%d),cyc" % (i.ops[0][1], end))
            return False
        return super().branch(i, start, end)


class DiskAmiga(amiga.Amiga):
    def __init__(self, image, speed=60, log=False, first=None):
        self._intreq, self.blit_irq = 0, False
        super().__init__()
        self.image, self.speed, self.log, self.first = image, speed, log, first
        self.cyl, self.prb = 0, 0xFF               # the ROM left the head on track 0
        self.armed, self.disk_end = False, None
        self.right = False
        self.cpu.tr = Translator(self.cpu)
        self.cpu.env["trap"] = self.trap
        self.reads = []

    STATE = ("reg", "pc", "cyc", "frame", "line", "line_start", "blit_end", "dmacon", "intena",
             "intreq", "cop_pc", "cop_state", "spr", "cia", "blits", "cyl", "prb", "armed",
             "disk_end", "blit_irq")

    def save(self, path):
        c = self.cpu
        state = {k: getattr(self, k) for k in self.STATE}
        state.update(MEM=bytes(self.mem), CPU=(list(c.R), list(c.F), c.S[0], c.sr, c.other_sp))
        with open(path, "wb") as f:
            pickle.dump(state, f)

    def load(self, path):
        with open(path, "rb") as f:
            state = pickle.load(f)
        c = self.cpu
        self.mem[:] = state.pop("MEM")
        c.R[:], c.F[:], c.S[0], c.sr, c.other_sp = state.pop("CPU")
        for k, v in state.items():
            setattr(self, k, v)

    # The blitter interrupt: amiga.py only has the busy flag.
    @property
    def intreq(self):
        if self.blit_irq and self.cpu.S[0] >= self.blit_end:
            self.blit_irq = False
            self._intreq |= 0x40
        return self._intreq

    @intreq.setter
    def intreq(self, v):
        self._intreq = v

    def draw_line(self, line, palette, spr_before):
        """Six bitplanes: hold and modify, extra half-brite, dual playfield."""
        if len(palette) == 32:
            palette += [bytes(c >> 1 for c in x) for x in palette]
        return super().draw_line(line, palette, spr_before)

    def bitplanes(self, line, draw):
        px = super().bitplanes(line, draw)
        con0 = self.reg[amiga.BPLCON0 >> 1]
        if px and con0 & 0x0400:                        # dual playfield
            front2 = self.reg[amiga.BPLCON2 >> 1] & 0x40
            for x, c in enumerate(px):
                if c:
                    one = c & 1 | c >> 1 & 2 | c >> 2 & 4
                    two = c >> 1 & 1 | c >> 2 & 2 | c >> 3 & 4
                    two = two and two + 8
                    px[x] = (two or one) if front2 else (one or two)
        return px

    def trap(self, n, pc):
        old = self.cpu.getsr()
        self.cpu.setsr(old | 0x2000)
        self.cpu.R[15] -= 6
        self.cpu.w32(self.cpu.R[15] + 2, pc)
        self.cpu.w16(self.cpu.R[15], old)
        return self.cpu.r32(0x80 + 4 * n)

    def hw_read(self, a, size):
        if a == 0xBFE001:
            v = self.cia & 0xC0 | 0x1F                  # drive ready (bit 5 low)
            if self.cyl == 0:
                v &= ~0x10
            return v & (0xBF if self.button else 0xFF)
        if a == 0xBFDD00:
            return 1                                    # timer A has always expired
        if a == 0xBFD100:
            return self.prb
        return super().hw_read(a, size)

    def hw_write(self, a, size, v):
        if a == 0xBFD100:
            if self.prb & 1 and not v & 1 and not v & 8:    # step pulse, drive selected
                self.cyl = min(max(self.cyl + (-1 if v & 2 else 1), 0), 81)
            self.prb = v
            return
        super().hw_write(a, size, v)

    def read_reg(self, r):
        if r == 0x016:                                  # POTGOR
            return 0xFBFF if self.right else 0xFFFF
        if r == amiga.INTREQR:
            if self.disk_end is not None and self.cpu.S[0] >= self.disk_end:
                self.disk_end = None
                self.intreq |= 0x0002
            return self.intreq | 0x1000                 # sync words always go by
        return super().read_reg(r)

    def write_reg(self, r, v):
        if r == 0x024:
            if v & 0x8000 and self.armed and self.reg[r >> 1] & 0x8000:
                self.read_track(v & 0x3FFF)
            self.armed = bool(v & 0x8000)
        super().write_reg(r, v)
        if r == 0x058:
            self.blit_irq = True

    def read_track(self, words):
        side = 0 if self.prb & 4 else 1                 # /SIDE low = upper head
        t = self.cyl * 2 + side
        raw = encode_track(self.image[t * TRACK:(t + 1) * TRACK].ljust(TRACK, b"\0"), t,
                           self.first if self.first is not None else self.cpu.S[0] // 37 % 11)
        at = self.ptr(0x020)
        raw = raw[:words * 2]
        self.mem[at:at + len(raw)] = raw
        self.disk_end = self.cpu.S[0] + self.speed * amiga.LINE
        self.reads.append((self.frame, t))
        if self.log:
            print("frame %d: track %d.%d, a1=$%x, pc block $%x" % (
                self.frame, self.cyl, side, self.cpu.R[9], self.pc), flush=True)


def boot(path, speed=60, log=False, first=None):
    image = open(path, "rb").read()
    a = DiskAmiga(image, speed, log, first)
    base = 0x7C000                                      # where the ROM put the boot block
    a.mem[base:base + 1024] = image[:1024]
    a.pc = base + 12
    a.cpu.R[15] = 0x7BF00
    a.cpu.other_sp = 0x7B800
    a.cpu.R[14] = 0x7A000                               # execbase, with a fake jump table
    a.cpu.w32(4, 0x7A000)
    a.cpu.w32(0x7A000 - 0x1C, 0xFC08CC)                 # exec Supervisor()
    a.dmacon, a.intena = 0x03F0, 0x4000
    a.reg[0x22] = a.reg[0x23] = 0xFFFF
    return a


def main():
    p = argparse.ArgumentParser(usage=__doc__)
    pair = lambda s: tuple(int(x) for x in s.split(","))
    p.add_argument("disk")
    p.add_argument("--frames", type=int, default=500)
    p.add_argument("--shot")
    p.add_argument("--every", type=int, default=50)
    p.add_argument("--at")
    p.add_argument("--speed", type=int, default=60)
    p.add_argument("--first", type=int)
    p.add_argument("--click", type=pair, action="append", default=[])
    p.add_argument("--rclick", type=pair, action="append", default=[])
    p.add_argument("--dump", action="append", default=[])
    p.add_argument("--save", action="append", default=[])
    p.add_argument("--load")
    p.add_argument("--trace")
    p.add_argument("--tracks", action="store_true")
    o = p.parse_args()
    m = boot(o.disk, o.speed, o.tracks, o.first)
    at = {int(x) for x in o.at.split(",")} if o.at else None
    if o.load:
        m.load(o.load)
    saves = {int(d.split(":", 1)[0]): d.split(":", 1)[1] for d in o.save}
    dumps = {int(d.split(":", 1)[0]): d.split(":", 1)[1] for d in o.dump}
    if o.shot:
        os.makedirs(o.shot, exist_ok=True)
    try:
        for f in range(m.frame, o.frames):
            m.button = any(a <= f <= b for a, b in o.click)
            m.right = any(a <= f <= b for a, b in o.rclick)
            want = o.shot and (f in at if at else f % o.every == 0)
            rgb = m.run_frame(want)
            if rgb:
                amiga.png("%s/%06d.png" % (o.shot, f), amiga.WIDTH,
                          amiga.VISIBLE[1] - amiga.VISIBLE[0], rgb)
            if f in saves:
                m.save(saves[f])
            if f in dumps:
                open(dumps[f], "wb").write(m.mem)
    finally:
        print("frame %d, pc=$%x, %d blits, %d track reads" % (
            m.frame, m.pc, m.blits, len(m.reads)))
        if m.unknown:
            print("unmapped accesses:", {hex(k): v for k, v in list(m.unknown.items())[:20]})
        print("self modified code:", " ".join("%x" % x for x in sorted(m.cpu.smc)))
        if o.trace:
            with open(o.trace, "w") as t:
                for x in sorted(m.cpu.insns):
                    print("%x" % x, file=t)


if __name__ == "__main__":
    main()
