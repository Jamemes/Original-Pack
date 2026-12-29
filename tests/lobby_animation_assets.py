"""Verify the four exact Update 2 files and early asset-loader entry point."""
from pathlib import Path
from hashlib import sha256
import re
import struct
import xml.etree.ElementTree as ET
import zlib

ROOT = Path(__file__).resolve().parents[1]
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
print("PASS: all four original animation streams and early SuperBLT entry point")
