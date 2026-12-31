"""Generate an offline test fixture from the supplied extracted modern stage.
Usage: python tools/u2_maps/bank_native_fixture.py STAGE_DIRECTORY ASSET_INDEX OUTPUT
Fixture is test-only; never installed in PAYDAY 2 or bundled in the mod.
"""
from pathlib import Path
import argparse
import build
from compare_banks import load_stage
p=argparse.ArgumentParser()
p.add_argument("stage",type=Path)
p.add_argument("index",type=Path)
p.add_argument("output",type=Path)
a=p.parse_args()
names={int(x[:16],16):x[17:].rstrip("\r\n") for x in a.index.open(errors="replace")}
m=load_stage(a.stage,names)
m["path"]="narratives/h_firestarter/stage_3"
# Test fixture decoder is U2D1; the original native nav graph is not used
# by the fixture, because the mission selects its matching historical graph.
m["nav_manager_data.nav_data"]={"version":5}
a.output.write_bytes(build.encode(m))
