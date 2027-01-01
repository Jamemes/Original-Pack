"""Compare original and native cooked meshes and verify the bundled aliases.

Usage: python tools/u2_models/verify_four_stores_ceiling_assets.py <U2 model directory> <250.1 model directory>
Checks the original PhysX MESH v9 format, original cooked vertex coordinates
against source collision mesh transformed to meters, exact conversion and
native material/name compatibility. Native runtime still requires testing.
"""
from pathlib import Path
import sys,struct,math,xml.etree.ElementTree as E
from convert_assets import read_model,convert_model,U
old,new=map(Path,sys.argv[1:3])
root=Path("assets/four_stores_ceiling_u2")
base="units/payday2/architecture/lcm_int_stores/"
def cooked(p):
    d=p.read_bytes();at=d.index(b"NXS")
    assert d[:at-4]==b"c_meshmopp\0"
    assert U(d,at-4)==len(d)-at
    assert d[at:at+12]==b"NXS\x01MESH\x09\0\0\0"
    flags=U(d,at+12)
    nv,nt=struct.unpack_from("<II",d,at+20)
    assert 0<nv<10000 and 0<nt<100000
    vertices=list(struct.iter_unpack("<fff",d[at+28:at+28+12*nv]))
    assert len(vertices)==nv
    return d,flags,vertices,nt
def collision(p):
    rows=read_model(p.read_bytes());lookup={j:(t,d) for t,j,d in rows}
    # Diesel Idstring hash 0xf1650481b5f8d454 = c_meshmopp.
    m=next(d for t,j,d in rows if t==0x62212d88 and d[:8].hex()=="54d4f8b5810465f1")
    mat=struct.unpack_from("<16f",m,12)
    pg=lookup[U(m,96)][1];geo=lookup[U(pg,0)][1];topo=lookup[U(pg,4)][1]
    n,k=struct.unpack_from("<II",geo);h=8+8*k
    v=list(struct.iter_unpack("<fff",geo[h:h+12*n]))
    return [tuple((sum(p[j]*mat[4*j+l] for j in range(3))+mat[12+l])/100 for l in range(3)) for p in v],U(topo,4)//3
oldmat={x.get("name") for x in E.parse(old/"lcm_int_stores.material_config").getroot().findall("material")}
newmat={x.get("name") for x in E.parse(new/"lcm_int_stores.material_config").getroot().findall("material")}
assert oldmat<=newmat
for i in range(2,6):
    stem=f"lcm_store_{i}";alias=base+"op_u2_"+stem
    bundle=root/alias
    a,flags,v,nt=cooked(old/(stem+".cooked_physics"))
    b,newflags,vn,ntn=cooked(new/(stem+".cooked_physics"))
    assert flags==newflags
    for source,cverts,ctris in [(old,v,nt),(new,vn,ntn)]:
        verts,tris=collision(source/(stem+".model"))
        assert ctris<=tris
        err=max(min(sum((x-y)**2 for x,y in zip(p,q)) for p in verts)**0.5 for q in cverts)
        assert err<0.00002,err
    assert bundle.with_suffix(".cooked_physics").read_bytes()==a
    assert bundle.with_suffix(".model").read_bytes()==convert_model((old/(stem+".model")).read_bytes())
    assert bundle.with_suffix(".object").read_bytes()==(old/(stem+".object")).read_bytes()==(new/(stem+".object")).read_bytes()
    native_unit=(new/(stem+".unit")).read_bytes().replace((base+stem).encode(),alias.encode())
    assert bundle.with_suffix(".unit").read_bytes()==native_unit
    print("PASS",stem,"NXS v9 / flags",flags,"old/new cooked vertices",len(v),len(vn),"triangles",nt,ntn,"exact original model/physics")
