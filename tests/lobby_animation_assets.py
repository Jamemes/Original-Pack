"""Verify the four exact Update 2 files and early asset-loader entry point."""
from pathlib import Path
from hashlib import sha256
import re
import struct
import xml.etree.ElementTree as ET
import zlib
import sys

sys.dont_write_bytecode = True

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from convert_lobby_animations_x64 import convert, legacy_raw, parse
EXPECTED = {
    1: (2431, 5704, "8a95035f357920f89dc2d4c6582aaa651029870eeadf9bd3dd4dd7bb5968f75e"),
    2: (2025, 5112, "92f37bc5e22f826f751a6634096c90f69d7ef3dff2679fefcca3fd934042f9fc"),
    3: (2017, 5092, "f45fba08692dab10d1d3cf8bf763824c48222911d64a584d1700648b269680ae"),
    4: (1904, 4956, "0373bdaf5ba5ef2da0278051c92d6348127fa94aa4540c8a64815267d25270e0"),
}
root = ET.parse(ROOT / "supermod.xml").getroot()
module = root.find("./wren/init").attrib["file"]
source = (ROOT / "wren" / (module + ".wren")).read_text()
names = re.findall(r'"(anims/shared/special/criminal_idle_\d+)"', source)
assert names == [f"anims/shared/special/criminal_idle_{i}" for i in EXPECTED]
assert 'DBManager.register_asset_hook(name, "animation")' in source
assert 'hook.fallback = false' in source
assert 'assets/x64/%(name).animation' in source
assert 'disable_lobby_animations.txt' in source
assert 'enable_lobby_animations.txt' not in source
assert '/assets/%(name).animation' not in source
X64 = {
    1: (8640, 'c2a0f96023fcaaff41d84c49c1c042f0a3322d13d5d5c8200d02a846ef6f858e'),
    2: (8000, '7a898d18b036c7f369bccc2cbb3417017f401531d82a3f6152d8ce8e133f0d89'),
    3: (7984, '46d832e1837907a1c221887e5fe0a41e69a59139030e6d37527a6ce3f030d18a'),
    4: (7840, '4ebeac698b21b430d9eeedd9c5c25a06d6ec1b81b5741cacaf6b1af1cee4dff0'),
}
for i, name in enumerate(names, 1):
    path = ROOT / "assets" / (name + ".animation")
    data = path.read_bytes()
    size, decompressed_size, digest = EXPECTED[i]
    assert len(data) == size and sha256(data).hexdigest() == digest, path
    decoded = zlib.decompress(data)
    assert len(decoded) == decompressed_size, path
    # Original Diesel animation stream header and its declared size.
    assert decoded[:4] == bytes.fromhex("85cc8308"), path
    assert struct.unpack_from("<I", decoded, 12)[0] == len(decoded), path
    x64 = (ROOT / "assets/x64" / (name + ".animation")).read_bytes()
    expected_size, expected_digest = X64[i]
    assert len(x64) == expected_size and sha256(x64).hexdigest() == expected_digest
    assert x64[:4] == decoded[:4] and struct.unpack_from("<Q", x64, 16)[0] == len(x64)
    assert convert(data) == x64, "Conversion is not reproducible"
    assert parse(legacy_raw(data), 32) == parse(x64, 64), "Animation content differs"
    try:
        parse(decoded, 64)
    except ValueError:
        pass
    else:
        raise AssertionError("Legacy 32-bit data passed x64 validation")
print("PASS: all four original streams preserved; converted raw x64 assets and animation records verified")

# Inspect the first authored frame, from the input streams themselves.
# Smallest-three rotation packing and quantized position range are documented
# by Cpone's io_scene_dieselanim, revision 7514d1c92496ffd94bdb39d36d6476ae1a372fc2.
# This is a geometry check on the clip selection, not a rendered game test.
from math import sqrt

parents = {
    "root_point": None, "Hips": "root_point", "Spine": "Hips",
    "Spine1": "Spine", "Spine2": "Spine1", "Neck": "Spine2", "Head": "Neck",
}
for side in ("Left", "Right"):
    parents.update({side + "Shoulder": "Spine2",
                    side + "Arm": side + "Shoulder",
                    side + "ForeArm": side + "Arm",
                    side + "Hand": side + "ForeArm"})


def multiply(a, b):
    x,y,z,w = a
    X,Y,Z,W = b
    return (w*X+x*W+y*Z-z*Y, w*Y-x*Z+y*W+z*X,
            w*Z+x*Y-y*X+z*W, w*W-x*X-y*Y-z*Z)


def rotate(q, v):
    return multiply(multiply(q, (*v, 0)), (-q[0], -q[1], -q[2], q[3]))[:3]


def first_pose(i):
    raw = legacy_raw((ROOT / f"assets/anims/shared/special/criminal_idle_{i}.animation").read_bytes())
    _, _, names, _, positions, rotations = parse(raw, 32)
    tracks = dict(zip((n.rstrip(b"\0").decode() for n in names), zip(positions, rotations)))
    world, transforms = {}, {}
    for name, parent in parents.items():
        pos, rot = tracks[name]
        assert pos[0] == 0x1DC686E0 and rot[0] == 0x96ECB85C
        t, x, y, z = struct.unpack_from("<fHHH", pos[3])
        assert t == 0
        v = tuple(k*2000/65535-1000 for k in (x,y,z))
        t, packed = struct.unpack_from("<fI", rot[3])
        assert t == 0
        index = packed & 3
        values = [((packed >> shift) & 1023)*1.5/1023-.75 for shift in (2,12,22)]
        q = [0.0]*4
        q[index] = sqrt(max(0, 1-sum(k*k for k in values)))
        for offset, value in enumerate(values, 1):
            q[(index+offset)%4] = value
        if parent:
            displacement = rotate(transforms[parent], v)
            world[name] = tuple(a+b for a,b in zip(world[parent], displacement))
            transforms[name] = multiply(transforms[parent], q)
        else:
            world[name], transforms[name] = v, q
    return world


poses = [first_pose(i) for i in EXPECTED]
hip_height = lambda p, name: p[name][1]-p["Hips"][1]
hand_gap = lambda p: abs(p["LeftHand"][0]-p["RightHand"][0])
assert all(25 < hip_height(poses[0], n) < 43 for n in ("LeftHand", "RightHand"))
assert all(8 < hip_height(poses[1], n) < 20 for n in ("LeftHand", "RightHand"))
assert hand_gap(poses[1]) < 20
assert all(0 < hip_height(poses[2], n) < 8 for n in ("LeftHand", "RightHand"))
assert hand_gap(poses[2]) > 45
print("PASS: U2 clip 2 = low hands together; clip 1 = chest-height folded; clip 3 = arms lowered")
