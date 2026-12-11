#!/usr/bin/env python3
"""Unpack the InstallShield 3 archives (.Z) inside a file, without setup.

    python3 is3.py list FILE
    python3 is3.py x FILE OUTDIR

FILE is an InstallShield 3 archive itself, or anything that holds some: an
InstallShield Launcher SE self-extractor (ICC98012.EXE, the Intel C/C++ 2.4
update, keeps its _SETUP.LIB and DATA archive that way), a setup directory's
DATA.Z. Every archive found is unpacked into OUTDIR/<n>/ (n from 0, in the
order they occur), each file at the path the archive gives it, '\\' made
'/'. `list` prints, for each file: archive number, size, date, path.

An archive starts with the signature 13 5D 65 8C; its header gives its own
size (0x12), the offset of its directory (0x29), its file count (0x0C) and
its folder count (0x31). Each file is one stream of PKWARE's Data
Compression Library "implode" (the decoder below follows Mark Adler's
blast.c, zlib contrib/blast). Every unpacked file's size is checked against
the directory; the archives carry no checksum.
"""
import os
import struct
import sys

SIG = b'\x13\x5d\x65\x8c'
MAXBITS = 13


# --- PKWARE DCL implode (blast) ------------------------------------------
class _Huff:
    def __init__(self, rep):
        lengths = []
        for b in rep:
            lengths += [b & 15] * ((b >> 4) + 1)
        self.count = [0] * (MAXBITS + 1)
        for n in lengths:
            self.count[n] += 1
        offs = [0] * (MAXBITS + 1)
        for n in range(1, MAXBITS):
            offs[n + 1] = offs[n] + self.count[n]
        self.symbol = [0] * len(lengths)
        for sym, n in enumerate(lengths):
            if n:
                self.symbol[offs[n]] = sym
                offs[n] += 1


_LITLEN = bytes([
    11, 124, 8, 7, 28, 7, 188, 13, 76, 4, 10, 8, 12, 10, 12, 10, 8, 23, 8,
    9, 7, 6, 7, 8, 7, 6, 55, 8, 23, 24, 12, 11, 7, 9, 11, 12, 6, 7, 22, 5,
    7, 24, 6, 11, 9, 6, 7, 22, 7, 11, 38, 7, 9, 8, 25, 11, 8, 11, 9, 12,
    8, 12, 5, 38, 5, 38, 5, 11, 7, 5, 6, 21, 6, 10, 53, 8, 7, 24, 10, 27,
    44, 253, 253, 253, 252, 252, 252, 13, 12, 45, 12, 45, 12, 61, 12, 45,
    44, 173])
_LENLEN = bytes([2, 35, 36, 53, 38, 23])
_DISTLEN = bytes([2, 20, 53, 230, 247, 151, 248])
_BASE = [3, 2, 4, 5, 6, 7, 8, 9, 10, 12, 16, 24, 40, 72, 136, 264]
_EXTRA = [0, 0, 0, 0, 0, 0, 0, 0, 1, 2, 3, 4, 5, 6, 7, 8]
_LIT, _LEN, _DIST = _Huff(_LITLEN), _Huff(_LENLEN), _Huff(_DISTLEN)


class _Bits:
    def __init__(self, data):
        self.data, self.pos, self.buf, self.cnt = data, 0, 0, 0

    def bits(self, need):
        val = self.buf
        while self.cnt < need:
            if self.pos >= len(self.data):
                raise ValueError('implode stream ends early')
            val |= self.data[self.pos] << self.cnt
            self.pos += 1
            self.cnt += 8
        self.buf = val >> need
        self.cnt -= need
        return val & ((1 << need) - 1)

    def decode(self, h):
        # codes are stored bit-inverted, first bit lowest
        code = first = index = 0
        for n in range(1, MAXBITS + 1):
            code |= self.bits(1) ^ 1
            count = h.count[n]
            if code < first + count:
                return h.symbol[index + (code - first)]
            index += count
            first = (first + count) << 1
            code <<= 1
        raise ValueError('bad implode code')


def blast(data):
    s = _Bits(data)
    out = bytearray()
    lit, dictbits = s.bits(8), s.bits(8)
    if lit > 1 or not 4 <= dictbits <= 6:
        raise ValueError('not an implode stream')
    while True:
        if s.bits(1):
            sym = s.decode(_LEN)
            length = _BASE[sym] + s.bits(_EXTRA[sym])
            if length == 519:
                return bytes(out)
            low = 2 if length == 2 else dictbits
            dist = (s.decode(_DIST) << low) + s.bits(low) + 1
            if dist > len(out):
                raise ValueError('implode distance too far back')
            for _ in range(length):
                out.append(out[-dist])
        else:
            out.append(s.decode(_LIT) if lit else s.bits(8))


# --- the archives ----------------------------------------------------------
def archives(d):
    """Yield (offset, bytes) of every InstallShield 3 archive in d."""
    at = 0
    while True:
        at = d.find(SIG, at)
        if at < 0:
            return
        size = struct.unpack_from('<I', d, at + 0x12)[0]
        if 0x100 <= size <= len(d) - at:
            yield at, d[at:at + size]
            at += size
        else:
            at += 4


def files(z):
    """Yield (path, size, dos date/time, data) of one archive."""
    nfiles = struct.unpack_from('<H', z, 0x0C)[0]
    toc = struct.unpack_from('<I', z, 0x29)[0]
    nfolders = struct.unpack_from('<H', z, 0x31)[0]
    folders, p = [], toc
    for _ in range(nfolders):
        _, chunk, n = struct.unpack_from('<HHH', z, p)
        folders.append(z[p + 6:p + 6 + n].decode('latin-1'))
        p += chunk
    for _ in range(nfiles):
        folder, size, csize, off, dostime, _, chunk = \
            struct.unpack_from('<HIIIIIH', z, p + 1)
        n = z[p + 0x1D]
        name = z[p + 0x1E:p + 0x1E + n].decode('latin-1')
        p += chunk
        path = '/'.join(x for x in folders[folder].split('\\') + [name] if x)
        yield path, size, dostime, z[off:off + csize]


def main():
    if len(sys.argv) < 3 or sys.argv[1] not in ('list', 'x'):
        sys.exit(__doc__)
    with open(sys.argv[2], 'rb') as f:
        d = f.read()
    found = 0
    for n, (_, z) in enumerate(archives(d)):
        found += 1
        for path, size, dostime, data in files(z):
            if sys.argv[1] == 'list':
                day = dostime & 0xFFFF
                print(f'{n} {size:>9} {(day >> 9) + 1980:04d}-{day >> 5 & 15:02d}-'
                      f'{day & 31:02d} {path}')
                continue
            raw = blast(data)
            if len(raw) != size:
                sys.exit(f'{path}: {len(raw)} bytes unpacked, {size} expected')
            dst = os.path.join(sys.argv[3], str(n), *path.split('/'))
            os.makedirs(os.path.dirname(dst), exist_ok=True)
            with open(dst, 'wb') as f:
                f.write(raw)
    if not found:
        sys.exit(f'{sys.argv[2]}: no InstallShield 3 archive in it')


if __name__ == '__main__':
    main()
