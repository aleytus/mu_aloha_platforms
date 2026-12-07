import os
import struct


def rva_to_offset(data: bytes, rva: int) -> int:
    pe_off = struct.unpack_from("<I", data, 0x3C)[0]
    assert data[pe_off:pe_off + 4] == b"PE\x00\x00"
    num_sec = struct.unpack_from("<H", data, pe_off + 6)[0]
    opt_size = struct.unpack_from("<H", data, pe_off + 20)[0]
    sec_tbl = pe_off + 24 + opt_size
    for i in range(num_sec):
        vsize, vaddr, rsize, roff = struct.unpack_from("<4I", data, sec_tbl + i * 40 + 8)
        if vaddr <= rva < vaddr + max(vsize, rsize):
            return roff + (rva - vaddr)
    raise ValueError(f"RVA 0x{rva:X} not found in PE sections")


PATCHES = [
    (
        r"Device\oneplus-aston\Binaries\QcomPkg\Drivers\ClockDxe\ClockDxe.efi",
        r"Device\oneplus-aston\PatchedBinaries\ClockDxe.efi",
        [
            (0xF12C, bytes.fromhex("10 db ff 97"), bytes.fromhex("00 00 80 52")),
            (0xF194, bytes.fromhex("08 db ff 97"), bytes.fromhex("00 00 80 52")),
        ],
        False,
    ),
    (
        r"Device\oneplus-aston\Binaries\QcomPkg\Drivers\SPMIDxe\SPMIDxe.efi",
        r"Device\oneplus-aston\PatchedBinaries\SPMIDxe.efi",
        [
            (0x2EAC, bytes.fromhex("fd 7b bd a9 f6 57 01 a9"), bytes.fromhex("00 00 80 52 c0 03 5f d6")),
        ],
        False,
    ),
    (
        r"Device\oneplus-aston\Binaries\QcomPkg\Drivers\PmicDxe\PmicDxeLa.efi",
        r"Device\oneplus-aston\PatchedBinaries\PmicDxeLa.efi",
        [
            (0x42DC,  bytes.fromhex("ec 55 00 94 13 00 13 2a 55 4e 00 94"), bytes.fromhex("1f 20 03 d5 13 00 13 2a 1f 20 03 d5")),
            (0x18F54, bytes.fromhex("fd 7b be a9 f4 4f 01 a9"),             bytes.fromhex("00 00 80 52 c0 03 5f d6")),
            (0x1902C, bytes.fromhex("ff c3 01 d1 fd 7b 03 a9"),             bytes.fromhex("00 00 80 52 c0 03 5f d6")),
        ],
        False,
    ),
    (
        r"Device\oneplus-aston\Binaries\QcomPkg\Drivers\RNGDxe\RngDxe.efi",
        r"Device\oneplus-aston\PatchedBinaries\RngDxe.efi",
        [
            (0x14E4, bytes.fromhex("82 02 00 b4"), bytes.fromhex("1f 20 03 d5")),
        ],
        True,
    ),
]

os.makedirs(r"Device\oneplus-aston\PatchedBinaries", exist_ok=True)

for src, dst, hunks, use_rva in PATCHES:
    with open(src, "rb") as f:
        data = bytearray(f.read())
    for addr, orig, new in hunks:
        assert len(orig) == len(new)
        off = rva_to_offset(data, addr) if use_rva else addr
        actual = bytes(data[off : off + len(orig)])
        if actual != orig:
            raise ValueError(f"{src} @ 0x{off:X}: expected {orig.hex(' ')}, got {actual.hex(' ')}")
        data[off : off + len(new)] = new
    with open(dst, "wb") as f:
        f.write(data)
    print(f"OK -> {dst} ({len(hunks)} patch(es) applied)")