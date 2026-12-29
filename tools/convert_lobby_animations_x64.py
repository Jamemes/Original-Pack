"""Convert original Diesel 2.x animation streams to raw Diesel 3.0 x64.

Animation layout and format IDs adapted from Perry's MIT-licensed
pd2-x64-converter, commit 7e65b26a8dba917c34281fb066f192d19190d1ea:
https://github.com/perry519/pd2-x64-converter/blob/7e65b26a8dba917c34281fb066f192d19190d1ea/crates/pd2-x64-converter-core/src/assets/animation.rs
See third_party/pd2-x64-converter-LICENSE.txt.
Only the container/pointer layout changes; original names, durations, events
and opaque motion keyframe records remain byte-identical.
"""
from pathlib import Path
import struct
import zlib

MAGIC = 0x0883CC85
POSITION_STRIDES = {0x1DC686E0: 12, 0x1196CFB2: 20, 0x9D3DE40D: 16}
ROTATION_STRIDES = {0x9DFB92B6: 20, 0x96ECB85C: 8, 0xE91A69BA: 24}


def checked(raw, offset, size):
    if offset < 0 or size < 0 or offset + size > len(raw):
        raise ValueError(f"Out-of-range section at {offset} size {size}")
    return raw[offset:offset + size]


def unpack(raw, offset, fmt):
    return struct.unpack("<" + fmt, checked(raw, offset, struct.calcsize("<" + fmt)))


def cstr(raw, offset):
    checked(raw, offset, 1)
    end = raw.find(b"\0", offset)
    if end == -1:
        raise ValueError("Unterminated object/event name")
    return raw[offset:end + 1]


def legacy_raw(data):
    if len(data) < 4:
        raise ValueError("Missing compressed animation envelope")
    decoder = zlib.decompressobj()
    raw = decoder.decompress(data[:-4]) + decoder.flush()
    if not decoder.eof or decoder.unused_data or decoder.unconsumed_tail:
        raise ValueError("Invalid zlib stream")
    if len(raw) != unpack(data, len(data) - 4, "I")[0]:
        raise ValueError("Incorrect legacy decompression trailer size")
    return raw


def parse(raw, bits):
    """Parse all relevant records with bounds checks in either layout."""
    if unpack(raw, 0, "I")[0] != MAGIC:
        raise ValueError("Invalid animation magic")
    if bits == 32:
        checked(raw, 0, 60)
        if unpack(raw, 12, "I")[0] not in (0, len(raw)):
            raise ValueError("Invalid x32 header size")
        duration = checked(raw, 16, 4)
        sections = [unpack(raw, 20 + i * 8, "II") for i in range(5)]
        width, pointer, stride = 4, "I", 8
    elif bits == 64:
        checked(raw, 0, 120)
        if unpack(raw, 12, "IQQ")[0:3] != (0, len(raw), 0) or unpack(raw, 36, "I")[0] != 0:
            raise ValueError("Invalid x64 header size/padding")
        duration = checked(raw, 32, 4)
        sections = [unpack(raw, 40 + i * 16, "QQ") for i in range(5)]
        width, pointer, stride = 8, "Q", 16
    else:
        raise ValueError("Unsupported architecture")
    (nc, no), (uc, uo), (ec, eo), (pc, po), (rc, ro) = sections
    if uc:
        raise ValueError("Unsupported unknown table")
    checked(raw, uo, 0)
    checked(raw, no, nc * width)
    names = [cstr(raw, unpack(raw, no + i * width, pointer)[0]) for i in range(nc)]
    checked(raw, eo, ec * stride)
    events = [(checked(raw, eo + i * stride, 4),
               cstr(raw, unpack(raw, eo + i * stride + width, pointer)[0]))
              for i in range(ec)]

    def motions(count, offset, strides):
        checked(raw, offset, count * stride)
        result = []
        for i in range(count):
            entry = offset + i * stride
            fmt = unpack(raw, entry, "I")[0]
            if fmt not in strides:
                raise ValueError(f"Unsupported keyframe format {fmt:#x}")
            block = unpack(raw, entry + width, pointer)[0]
            unknown, count_keys, data_offset = unpack(raw, block, pointer * 3)
            payload = checked(raw, data_offset, count_keys * strides[fmt])
            result.append((fmt, unknown, count_keys, payload))
        return result

    return (checked(raw, 4, 8), duration, names, events,
            motions(pc, po, POSITION_STRIDES), motions(rc, ro, ROTATION_STRIDES))


def convert(data):
    decoded = legacy_raw(data)
    unknown, duration, names, events, positions, rotations = source = parse(decoded, 32)
    result = bytearray(120)

    def reserve(count, width):
        offset = len(result)
        result.extend(bytes(count * width))
        return offset

    def put(offset, fmt, *values):
        struct.pack_into("<" + fmt, result, offset, *values)

    def align():
        result.extend(bytes((-len(result)) % 8))

    def motion_table(motions):
        offset = reserve(len(motions), 16)
        for i, (fmt, flags, count, payload) in enumerate(motions):
            block = len(result)
            put(offset + i * 16, "IIQ", fmt, 0, block)
            result.extend(struct.pack("<QQQ", flags, count, block + 24))
            result.extend(payload)
            align()
        return offset

    no = reserve(len(names), 8)
    for i, name in enumerate(names):
        put(no + i * 8, "Q", len(result))
        result.extend(name)
    align()
    uo = eo = reserve(len(events), 16)
    for i, (time, name) in enumerate(events):
        entry = eo + i * 16
        result[entry:entry + 4] = time
        put(entry + 4, "IQ", 0, len(result))
        result.extend(name)
    align()
    po = motion_table(positions)
    ro = motion_table(rotations)

    put(0, "I", MAGIC)
    result[4:12] = unknown
    put(12, "IQQ", 0, len(result), 0)
    result[32:36] = duration
    put(36, "I", 0)
    for i, (count, offset) in enumerate(
        [(len(names), no), (0, uo), (len(events), eo),
         (len(positions), po), (len(rotations), ro)]
    ):
        put(40 + i * 16, "QQ", count, offset)

    raw_x64 = bytes(result)
    if parse(raw_x64, 64) != source:
        raise ValueError("Conversion did not preserve animation records")
    return raw_x64


def main():
    root = Path(__file__).resolve().parents[1]
    original = root / "assets/anims/shared/special"
    target = root / "assets/x64/anims/shared/special"
    target.mkdir(parents=True, exist_ok=True)
    for i in range(1, 5):
        name = f"criminal_idle_{i}.animation"
        data = (original / name).read_bytes()
        converted = convert(data)
        (target / name).write_bytes(converted)
        print(f"{name}: {len(data)} byte legacy stream -> {len(converted)} byte raw x64")


if __name__ == "__main__":
    main()
