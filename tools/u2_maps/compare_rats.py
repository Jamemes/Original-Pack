"""Audit the supplied U2D1 Rats data and optionally extracted native stages.

Usage: python tools/u2_maps/compare_rats.py OUTPUT_DIRECTORY
       python tools/u2_maps/compare_rats.py OUTPUT_DIRECTORY --modern PATH_TO_h_alex_must_die --index assets.index
Read-only. The comparison is evidence for targeted merge rules, not a map installer.
"""
import argparse, collections, hashlib, json, struct
from pathlib import Path
from compare_banks import by_id, ordered, diff, load_stage, mission_ids

def decode(blob):
    if blob[:4] != b'U2D1':
        raise ValueError('expected U2D1')
    pos=4
    strings=[]
    tables=[]
    def read(fmt):
        nonlocal pos
        vals=struct.unpack_from('<'+fmt,blob,pos)
        pos+=struct.calcsize('<'+fmt)
        return vals[0] if len(vals)==1 else vals
    def value():
        nonlocal pos
        tag=read('B')
        if tag in (0,1): return bool(tag)
        if tag==2: return read('I')
        if tag==3: return read('f')
        if tag==4:
            n=read('I')
            if pos+n>len(blob): raise ValueError('truncated string')
            s=blob[pos:pos+n].decode('utf8','surrogateescape')
            pos+=n; strings.append(s); return s
        if tag==5: return strings[read('I')-1]
        if tag==6: return ('v',*read('fff'))
        if tag==7: return ('q',*read('ffff'))
        if tag==8: return ('id',value())
        if tag==11: return tables[read('I')-1]
        if tag not in (9,10): raise ValueError(f'unknown tag {tag}')
        n=read('I');d={};tables.append(d)
        for i in range(1,n+1):
            k=i if tag==9 else value()
            d[k]=value()
        return d
    data=value()
    if pos!=len(blob): raise ValueError('unconsumed binary data')
    return data

def audit(stage):
    units,instances=by_id(stage)
    mission=mission_ids(stage)
    links=[(i,int(l['id'])) for i,(_,_,e) in mission.items() for l in ordered(e['values'].get('on_executed'))]
    def label(i,row):
        layer,kind,u=row
        return dict(id=i,layer=layer,kind=kind,name=u['name'],position=u.get('position'),rotation=u.get('rotation'))
    def selected(word):
        return [label(i,row) for i,row in units.items() if any(w in row[2]['name'].lower() for w in word)]
    def clean(d):
        # ScriptData dictionaries with numeric keys serialize deterministically.
        if isinstance(d,dict): return {str(k):clean(v) for k,v in d.items()}
        if isinstance(d,(list,tuple)): return [clean(v) for v in d]
        return d
    report={
        'placement_count':len(units),
        'instance_count':len(instances),
        'layer_counts':dict(collections.Counter(f'{r[0]}:{r[1]}' for r in units.values())),
        'mission_elements':len(mission),
        'mission_links':len(links),
        'dangling_on_executed':[(a,b) for a,b in links if b not in mission],
        'mission_class_counts':dict(collections.Counter(e['class'] for _,_,e in mission.values())),
        'world_wire_count':len(ordered(stage['world.world'].get('wires'))),
        'brush_count':sum(len(v) for v in stage.get('brush',{}).values()),
        'nav_version':stage['nav_manager_data.nav_data']['version'],
        'native_render_sensitive_units': selected(('occluder','backdrop','mockup','sky','projection')),
        'vehicle_placements':selected(('van','truck','bus')),
        'portals':clean(stage['world.world'].get('portal',{})),
        'environment':clean(stage['world.world'].get('environment',{})),
        'mission_names':[
            {'id':i,'class':e['class'],'name':e.get('editor_name'),
             'link_ids':[l['id'] for l in ordered(e['values'].get('on_executed'))]}
            for i,(_,_,e) in mission.items()],
        'placement_resource_types':sorted(set(r[2]['name'] for r in units.values())),
        'dependencies':sorted(stage.get('dependencies',{})),
    }
    return report

def main():
    ap=argparse.ArgumentParser(__doc__)
    ap.add_argument('output',type=Path)
    ap.add_argument('--modern',type=Path)
    ap.add_argument('--index',type=Path)
    ap.add_argument('--fixtures',type=Path,help="Optional test-only native fixture output")
    args=ap.parse_args()
    names={}
    if args.index:
        names={int(x[:16],16):x[17:].rstrip('\r\n') for x in args.index.open(errors='replace')}
    args.output.mkdir(parents=True,exist_ok=True)
    if args.fixtures and not args.modern: ap.error('--fixtures requires --modern')
    if args.fixtures: args.fixtures.mkdir(parents=True,exist_ok=True)
    assets=Path(__file__).resolve().parents[2]/'assets/maps_u2'
    for n in range(1,4):
        original=(assets/f'h_alex_must_die_stage_{n}.u2d').read_bytes()
        old=decode(original)
        assert old['path']==f'narratives/h_alex_must_die/stage_{n}'
        result={'historical_sha256':hashlib.sha256(original).hexdigest(),'historical':audit(old)}
        r=result['historical']
        assert r['placement_count']==(2246,3442,748)[n-1]
        assert r['mission_elements']==(981,1276,776)[n-1]
        assert not r['dangling_on_executed'],r['dangling_on_executed']
        if args.modern:
            root=args.modern/f'stage_{n}'
            new=load_stage(root,names)
            for f in ('world.world','continents.continents','mission.mission','nav_manager_data.nav_data','cover_data.cover_data'):
                if f not in new: raise ValueError(f'{root}: missing {f}')
            result['native']=audit(new)
            result['comparison']=diff(old,new)
            print('native comparison',n,result['comparison']['summary'])
            if args.fixtures:
                from build import encode
                new['path']=old['path']
                # The original nav-data is selected at runtime; native
                # nav is only a placeholder in this test-only fixture.
                new['nav_manager_data.nav_data']={'version':5}
                (args.fixtures/f'native_day_{n}.u2d').write_bytes(encode(new))
        (args.output/f'rats_day_{n}.json').write_text(json.dumps(result,ensure_ascii=True,indent=2)+'\n')
        print('historical',n,r['placement_count'],r['mission_elements'],r['brush_count'],
              'render-sensitive',len(r['native_render_sensitive_units']),
              'van/truck/bus placements',len(r['vehicle_placements']))
if __name__=='__main__':
    main()
