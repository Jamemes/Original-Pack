"""Compare user-provided U2/modern gallery interior extracts, read-only.
Pass directories containing com_int_gallery_wall_painting_4m.{model,unit,object}.
"""
from collections import Counter
from pathlib import Path
import argparse, struct
from convert_assets import convert_model, read_model

STEM="com_int_gallery_wall_painting_4m"
def u32(d,o): return struct.unpack_from("<I",d,o)[0]

def mesh_signatures(rows):
    lookup={i:(t,d) for t,i,d in rows}
    signatures={}
    for t,i,d in rows:
        if t!=0x62212d88 or len(d)==128:continue
        pg=lookup[u32(d,96)][1]
        geo=lookup[u32(pg,0)][1]
        topo=lookup[u32(pg,4)][1]
        n,k=struct.unpack_from("<II",geo)
        offset=8+8*k
        verts=list(struct.iter_unpack("<3f",geo[offset:offset+n*12]))
        inds=struct.unpack_from("<"+"H"*u32(topo,4),topo,8)
        triangles=Counter(tuple(sorted(verts[j] for j in inds[k:k+3])) for k in range(0,len(inds),3))
        signatures[i]=(d[:96],triangles)
    return signatures

def compare(old, new):
    for suffix in ["unit","object","cooked_physics"]:
        fn=STEM+"."+suffix
        assert (old/fn).read_bytes()==(new/fn).read_bytes(),suffix
    assert not (old/(STEM+".sequence_manager")).exists()
    assert not (new/(STEM+".sequence_manager")).exists()
    a=read_model(convert_model((old/(STEM+".model")).read_bytes()))
    b=read_model((new/(STEM+".model")).read_bytes())
    assert [t for t,i,d in a]==[t for t,i,d in b]
    x,y=mesh_signatures(a),mesh_signatures(b)
    assert x==y,"mesh position, triangle geometry or transforms differ"
    assert sum(sum(t.values()) for _,t in x.values())==896
    print("PASS: identical 896 triangles, transforms, collision object and unit; neither source has an open sequence")
if __name__=="__main__":
    p=argparse.ArgumentParser();p.add_argument("old",type=Path);p.add_argument("new",type=Path);a=p.parse_args();compare(a.old,a.new)
