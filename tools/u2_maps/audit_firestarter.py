"""Rebuild Firestarter only from the supplied U2 extracted levels.
Usage: python tools/u2_maps/audit_firestarter.py EXTRACTED_ROOT ASSET_INDEX
The index is built with names.c and the pinned b3323d56 hashlist.
No asset is fetched by this script. It compares the exact committed U2D1
streams, not the visual appearance of installed modern game units.
"""
from collections import Counter
from pathlib import Path
import hashlib
import json
import sys
import tempfile
import zipfile
import build

root, index = map(Path,sys.argv[1:3])
mod=Path(__file__).resolve().parents[2]
build.names={int(x[:16],16):x[17:].rstrip('\r\n') for x in index.open(errors='replace')}
build.known=set(build.names.values())
report={}
with tempfile.TemporaryDirectory() as t:
    for i in range(1,4):
        p=root/f'levels/narratives/h_firestarter/stage_{i}'
        row=build.compile_stage(p,root,Path(t))
        built=Path(t)/f'h_firestarter_stage_{i}.u2d'
        checked=mod/'assets/maps_u2'/built.name
        assert built.read_bytes()==checked.read_bytes(),f'day {i}: differs from original source compiler'
        meta=build.parse(p/'continents.continents')
        world=build.parse(p/'world.world')
        placed={}
        elements=[]
        layer_counts={}
        for name,layer in meta.items():
            data=build.parse(p/f'{name}/{name}.continent')
            units=[r['unit_data'] for typ in ('statics','dynamics','wires') for r in data.get(typ,{}).values()]
            layer_counts[name]={'records':len(units),'excluded_by_source':bool(layer.get('editor_only'))}
            if not layer.get('editor_only'):
                for u in units: placed[u['unit_id']]=u
                mission=build.parse(p/(build.parse(p/'mission.mission')[name]['file']+'.mission'))
                elements += [e for s in mission.values() for e in s['elements'].values()]
        weights=Counter(e['class'] for e in elements)
        wires=len(world.get('wires',{}));assert wires==[16,0,0][i-1]
        links=[(e['id'],l['id']) for e in elements for l in e['values']['on_executed'].values()]
        ids={e['id'] for e in elements}
        assert all(b in ids for _,b in links)
        art=p/'art/art.continent'
        art_info=None
        if art.exists() and 'art' not in meta:
            artrows=build.parse(art).get('statics',{})
            a_ids={x['unit_data']['unit_id'] for x in artrows.values()}
            art_info={'records':len(artrows),'duplicate_active_ids':len(a_ids & placed.keys()),'not_in_source_index':True}
        cover=build.parse(p/'cover_data.cover_data')
        nav=build.parse(p/'nav_manager_data.nav_data')
        rec={
            'encoded_sha256':hashlib.sha256(checked.read_bytes()).hexdigest(),
            'active_placed_records':len(placed),'world_wires':wires,
            'mission_elements':len(elements),'links':len(links),
            'random_elements':weights['ElementRandom'],'unit_sequence_elements':weights['ElementUnitSequence'],
            'enemy_spawn_points':weights['ElementSpawnEnemyDummy'],'enemy_spawn_groups':weights['ElementSpawnEnemyGroup'],
            'brush_instances':row[5],'cover_positions':len(cover['positions']),
            'nav_version':nav['version'],'sky_rotation':world['environment']['environment_values']['sky_rot'],
            'environment':world['environment']['environment_values']['environment'],
            'layers':layer_counts,'unindexed_art':art_info,
            'texture_count':len(list((p/'cube_lights').glob('*.texture')))
        }
        if i==1:
            rec['weapon_case_records']=sum(v['name'].endswith('/gen_interactable_weapon_case_2x1') for v in placed.values())
            rec['original_env_units']=[v['name'] for v in placed.values() if v.get('continent')=='env']
        report[str(i)]=rec
manifest=json.loads((mod/'assets/firestarter_lighting/manifest.json').read_text())
pack=b''.join((mod/'assets/firestarter_lighting'/p).read_bytes() for p in manifest['parts'])
assert hashlib.sha256(pack).hexdigest()==manifest['archive_sha256']
from io import BytesIO
with zipfile.ZipFile(BytesIO(pack)) as z:
    assert z.testzip() is None and len(z.namelist())==446
    for row in manifest['files']:
        b=z.read(row['path']);assert b==(root/row['path']).read_bytes()
        assert hashlib.sha256(b).hexdigest()==row['sha256']
print(json.dumps(report,indent=2,ensure_ascii=False))
