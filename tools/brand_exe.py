#!/usr/bin/env python3
"""Gives the Windows program its icon, its name and its kind.

    brand_exe.py IN.exe OUT.exe --icon art/autopsy.ico --version 0.1.0 [--app]

--app marks it as a windowed app, so Windows opens no console for it. Without it the program
stays a command line program. Uses only Python's standard library.
"""
import argparse, struct

LANG = 0x0409


def pad(b, n=4):
    return b + b"\0" * (-len(b) % n)


def read_tree(sec, base, at=0, depth=0):
    """Reads the resource directory into {type: {id: {language: bytes}}}."""
    out = {}
    named, ids = struct.unpack_from("<HH", sec, at + 12)
    for k in range(named + ids):
        key, off = struct.unpack_from("<II", sec, at + 16 + 8 * k)
        if key & 0x80000000:
            p = key & 0x7FFFFFFF
            n = struct.unpack_from("<H", sec, p)[0]
            key = sec[p + 2:p + 2 + 2 * n].decode("utf-16le")
        if off & 0x80000000:
            out[key] = read_tree(sec, base, off & 0x7FFFFFFF, depth + 1)
        else:
            rva, size = struct.unpack_from("<II", sec, off)
            out[key] = bytes(sec[rva - base:rva - base + size])
    return out


def write_tree(tree, base):
    """The opposite of read_tree. Only numbered resources."""
    dirs, leaves = [], []

    def walk(node):
        me = len(dirs)
        dirs.append([])
        for key in sorted(node):
            v = node[key]
            if isinstance(v, dict):
                dirs[me].append((key, "dir", walk(v)))
            else:
                dirs[me].append((key, "leaf", len(leaves)))
                leaves.append(v)
        return me

    walk(tree)
    at, dir_at = 0, []
    for d in dirs:
        dir_at.append(at)
        at += 16 + 8 * len(d)
    leaf_at = at
    data_at = (leaf_at + 16 * len(leaves) + 7) & ~7
    head, rows, data = b"", b"", b""
    for d in dirs:
        head += struct.pack("<IIHHHH", 0, 0, 0, 0, 0, len(d))
        for key, kind, i in d:
            head += struct.pack("<II", key, dir_at[i] | 0x80000000 if kind == "dir" else leaf_at + 16 * i)
    for leaf in leaves:
        rows += struct.pack("<IIII", base + data_at + len(data), len(leaf), 0, 0)
        data += pad(leaf, 8)
    return (head + rows).ljust(data_at, b"\0") + data


def version_info(version, name, about, file):
    nums = [int(x) for x in version.split(".")] + [0, 0, 0, 0]

    def block(key, value=b"", kids=b"", text=0, count=None):
        body = pad(b"\0" * 6 + key.encode("utf-16le") + b"\0\0") + value
        if kids:
            body = pad(body) + kids
        return struct.pack("<HHH", len(body), len(value) if count is None else count, text) + body[6:]

    def words(k, v):
        return pad(block(k, v.encode("utf-16le") + b"\0\0", text=1, count=len(v) + 1))

    ms, ls = nums[0] << 16 | nums[1], nums[2] << 16 | nums[3]
    fixed = struct.pack("<13I", 0xFEEF04BD, 0x10000, ms, ls, ms, ls, 0x3F, 0, 0x40004, 1, 0, 0, 0)
    table = b"".join(words(k, v) for k, v in [
        ("FileDescription", about), ("FileVersion", version), ("InternalName", name), ("OriginalFilename", file),
        ("ProductName", name), ("ProductVersion", version)])
    strings = pad(block("StringFileInfo", kids=block("040904B0", kids=table, text=1), text=1))
    var = block("VarFileInfo", kids=block("Translation", struct.pack("<HH", LANG, 0x4B0)), text=1)
    return block("VS_VERSION_INFO", fixed, strings + var)


def main():
    p = argparse.ArgumentParser()
    p.add_argument("exe"), p.add_argument("out")
    p.add_argument("--icon", required=True), p.add_argument("--version", required=True)
    p.add_argument("--app", action="store_true")
    a = p.parse_args()
    pe = bytearray(open(a.exe, "rb").read())
    h = struct.unpack_from("<I", pe, 0x3C)[0]
    assert pe[h:h + 4] == b"PE\0\0" and struct.unpack_from("<H", pe, h + 24)[0] == 0x20B, "not a 64-bit Windows program"
    count, opt_size = struct.unpack_from("<H", pe, h + 6)[0], struct.unpack_from("<H", pe, h + 20)[0]
    opt = h + 24
    align, file_align = struct.unpack_from("<II", pe, opt + 32)
    sect = opt + opt_size
    secs = [list(struct.unpack_from("<8sIIII", pe, sect + 40 * i)) for i in range(count)]
    res_rva = struct.unpack_from("<I", pe, opt + 112 + 16)[0]
    tree = {}
    for name, vsize, va, rsize, raw in secs:
        if res_rva and va <= res_rva < va + max(vsize, rsize):
            tree = read_tree(pe[raw:raw + rsize], va, res_rva - va)

    ico = open(a.icon, "rb").read()
    n = struct.unpack_from("<H", ico, 4)[0]
    group, icons = struct.pack("<HHH", 0, 1, n), {}
    for k in range(n):
        w, hh, c, r, planes, bits, size, off = struct.unpack_from("<BBBBHHII", ico, 6 + 16 * k)
        icons[k + 1] = {LANG: ico[off:off + size]}
        group += struct.pack("<BBBBHHIH", w, hh, c, r, planes, bits, size, k + 1)
    file = "Autopsy.exe" if a.app else "autopsy-cli.exe"
    tree[3], tree[14] = icons, {1: {LANG: group}}
    tree[16] = {1: {LANG: version_info(a.version, "Autopsy", "Autopsy, your own search engine", file)}}

    # A new section at the end holds the resources; the old one stays where it is, unused.
    assert sect + 40 * (count + 1) <= struct.unpack_from("<I", pe, opt + 60)[0], "no room for another section"
    va = max((v + max(s, r) + align - 1) // align * align for _, s, v, r, _ in secs)
    data = write_tree(tree, va)
    while len(pe) % file_align:
        pe.append(0)
    raw = len(pe)
    pe += data.ljust((len(data) + file_align - 1) // file_align * file_align, b"\0")
    size = len(pe) - raw
    struct.pack_into("<8sIIIIIIHHI", pe, sect + 40 * count, b".icons\0\0", len(data), va, size, raw, 0, 0, 0, 0, 0x40000040)
    struct.pack_into("<H", pe, h + 6, count + 1)
    struct.pack_into("<II", pe, opt + 112 + 16, va, len(data))
    struct.pack_into("<I", pe, opt + 56, (va + len(data) + align - 1) // align * align)
    struct.pack_into("<H", pe, opt + 68, 2 if a.app else 3)
    # The checksum covers the whole file with its own field read as zero.
    struct.pack_into("<I", pe, opt + 64, 0)
    total = sum(struct.unpack("<%dH" % (len(pe) // 2), pe))
    while total >> 16:
        total = (total & 0xFFFF) + (total >> 16)
    struct.pack_into("<I", pe, opt + 64, total + len(pe))
    open(a.out, "wb").write(pe)


main()
