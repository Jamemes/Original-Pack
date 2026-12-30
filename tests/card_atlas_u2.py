"""Verify the actual merged texture and its early native registration."""
from pathlib import Path
import hashlib
import sys

sys.dont_write_bytecode = True
ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from merge_classic_card_back import check_dds, nonback, regions

folder = ROOT / "assets/guis/textures/pd2/lootscreen"
old = (folder / "originalpack_u2_card_back.texture").read_bytes()
merged = (folder / "loot_cards.texture").read_bytes()
check_dds(old, 512, 512)
check_dds(merged, 1024, 512)
for src, dst, size in regions():
    assert merged[dst:dst+size] == old[src:src+size]
assert hashlib.sha256(merged).hexdigest() == "90ae31addca513657f5ff18f5f27c473b1cd5e6322369948d72a0b3c8e83f4d4"
# Original user-supplied modern atlas with ONLY the card-back blocks zeroed.
# This proves all remaining bytes, including the skin face, are unchanged.
assert hashlib.sha256(nonback(merged)).hexdigest() == "33c18853c5cda8312f5b34ed1a67ed8032a76b4cf66d84fe174bb693cfa74a0d"
wren = (ROOT / "wren/lobby_animations_u2.wren").read_text()
assert 'DBManager.register_asset_hook(cardAtlas, "texture")' in wren
assert 'guis/textures/pd2/lootscreen/loot_cards"' in wren
assert 'disable_classic_cardback.txt' in wren
assert 'enable_classic_cardback.txt' in wren
assert 'IO.info(cardFile) == "file"' in wren
assert 'DB:create_entry' not in (ROOT / "hooks/hud_u2/hudlootscreen.lua").read_text()
print("PASS: byte-identical old back and untouched modern atlas including cosmetic face; native early hook")
