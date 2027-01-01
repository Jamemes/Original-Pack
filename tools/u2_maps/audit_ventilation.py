"""Pre-port ceiling/ventilation audit from supplied old and modern map data.

Usage:
    python tools/u2_maps/audit_ventilation.py assets/maps_u2/vlad_four_stores.u2d <extracted modern level dir> <report.json>

Placement anchors are only candidates, not proof of geometric intersection.
A model comparison with original .model/.object files is mandatory before
removing vent geometry if a modern ceiling may contain a cutout.
"""
import argparse,collections,json,math,re
from pathlib import Path
from compare_rats import decode
from compare_banks import by_id,load_stage,placement
def vent(name):
    stem=name.rsplit("/",1)[-1].lower()
    return ("vent" in stem and any(x in stem for x in ("ceiling","hatch","ventilation"))) or "manhole" in stem or (
        "hatch" in stem and "ceiling" in stem)
def shell(name):
    stem=name.rsplit("/",1)[-1].lower()
    return any(word in stem for word in ("ceiling","roof","floor")) or (
        "/architecture/" in name and (re.search(r"lcm_store_\d$",stem) or "interior" in stem or "int_room" in stem))
def describe(id,r):
    layer,kind,d=r
    return {"id":id,"layer":layer,"kind":kind,"name":d["name"],"position":d.get("position"),"rotation":d.get("rotation")}
def compare(old,new):
    a,_=by_id(old);b,_=by_id(new)
    old_vent=collections.Counter(placement(r) for r in a.values() if vent(r[2]["name"]))
    out=[]
    for i,row in b.items():
        d=row[2]
        if not vent(d["name"]):continue
        same=placement(row)
        if old_vent[same]:
            old_vent[same]-=1;continue
        p=d.get("position")
        candidates=[]
        if p and p[0]=="v":
            for oid,oldrow in a.items():
                u=oldrow[2];q=u.get("position")
                if not q or q[0]!="v" or not shell(u["name"]):continue
                dx,dy,dz=(q[1]-p[1],q[2]-p[2],q[3]-p[3])
                distance=math.hypot(dx,dy)
                if distance>3000 or abs(dz)>1200:continue
                match=b.get(oid)
                candidates.append({"anchor_distance_cm":round(distance,1),"anchor_dz_cm":round(dz,1),
                    "same_native_placement":bool(match and placement(match)==placement(oldrow)),
                    **describe(oid,oldrow)})
        candidates.sort(key=lambda x: (x["anchor_distance_cm"],abs(x["anchor_dz_cm"])))
        out.append({"new_vent":describe(i,row),"nearby_structural_anchor_candidates":candidates[:24]})
    names=sorted({row["name"] for case in out for row in case["nearby_structural_anchor_candidates"]})
    old_shell=[describe(i,r) for i,r in a.items() if shell(r[2]["name"]) and
        (i not in b or placement(r)!=placement(b[i]))]
    return {"path":old["path"],"new_vents":out,"possible_structural_resource_families":names,
        "changed_or_removed_old_shell_placements":old_shell,
        "limitation":"Placement anchors do not establish mesh extents, holes, occlusion or collision. Compare actual U2 and modern model/object/material geometry, then test the relevant spots in game."}
if __name__=="__main__":
    ap=argparse.ArgumentParser(__doc__)
    ap.add_argument("historical",type=Path);ap.add_argument("modern",type=Path);ap.add_argument("output",type=Path)
    args=ap.parse_args()
    m=compare(decode(args.historical.read_bytes()),load_stage(args.modern,{}))
    args.output.write_text(json.dumps(m,ensure_ascii=False,indent=2)+"\n")
    print(len(m["new_vents"]),"added or relocated vents / hatches / manholes;",len(m["possible_structural_resource_families"]),"possible model families (not mesh coverage)")
