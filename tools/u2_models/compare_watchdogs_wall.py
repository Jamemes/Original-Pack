"""Verify the two user-supplied WD2 wall assets and the isolated old unit.
Usage: python tools/u2_models/compare_watchdogs_wall.py <old folder> <new folder>
"""
from pathlib import Path
from convert_assets import convert_model,read_model
import xml.etree.ElementTree as ET
import sys,struct
old,new=map(Path,sys.argv[1:3])
stem="ind_ext_dock_bld_4x1_indoor_wall"
base="units/payday2/architecture/ind/ind_ext_dock_bld/"
alias=base+"op_u2_"+stem
bundle=Path("assets/watchdogs_wall_u2")/alias
def read(suffix,root):return (root/(stem+"."+suffix)).read_bytes()
a,b=convert_model(read("model",old)),read("model",new)
assert len(a)==len(b)==3199
rows_a,rows_b=read_model(a),read_model(b)
assert len(rows_a)==len(rows_b)==31
changed=[]
for (t,i,x),(t2,i2,y) in zip(rows_a,rows_b):
    assert (t,i,len(x))==(t2,i2,len(y))
    if x!=y:
        assert t==0x7ab072d3 and i==16
        vertices,n=struct.unpack_from("<II",x,0)
        assert vertices==28 and n==5
        # Position and all packed vector bytes match. The only four
        # differences are signed-zero encodings in the half-float UVs.
        offset=8+8*n
        uv_start=offset+vertices*12
        uv_end=uv_start+vertices*4
        assert x[:uv_start]==y[:uv_start] and x[uv_end:]==y[uv_end:]
        assert list(struct.iter_unpack("<e",x[uv_start:uv_end]))==list(struct.iter_unpack("<e",y[uv_start:uv_end]))
        changed.extend(j for j,(p,q) in enumerate(zip(x,y)) if p!=q)
assert changed==[451,459,491,495]
assert read("unit",old)==read("unit",new)
assert read("cooked_physics",old)==read("cooked_physics",new)==b""
o,n=ET.fromstring(read("object",old)),ET.fromstring(read("object",new))
assert o.find("diesel").get("materials")=="units/payday2/architecture/ind/ind"
assert n.find("diesel").get("materials")=="units/payday2/architecture/ind/ind_instanced"
assert len(n.findall(".//graphics/object[@instance_struct='world_tm']"))==2
assert not o.findall(".//graphics/object[@instance_struct]")
# Aside from the material config and instance flags, objects are identical.
n.find("diesel").set("materials",o.find("diesel").get("materials"))
for g in n.findall(".//graphics/object"):g.attrib.pop("instance_struct",None)
assert ET.tostring(o)==ET.tostring(n)
assert bundle.with_suffix(".model").read_bytes()==a
assert bundle.with_suffix(".object").read_bytes()==read("object",old)
assert ET.fromstring(bundle.with_suffix(".unit").read_bytes()).find("object").get("file")==alias
print("PASS: geometry and collision structure unchanged; four signed-zero UV bytes differ; two renderer instancing attributes and material path changed; exact historical non-instanced alias")
