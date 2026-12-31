"""Compile extracted U2 levels to pointer-free data for Original Pack.
Usage: python build.py PATH_TO_EXTRACTED_ROOT assets.index MOD_DIRECTORY
Generate assets.index with names.c on PAYDAY-2-Hashlist/hashlist, revision b3323d5.
"""
import csv, math, struct, sys
from pathlib import Path

def parse(path):
    b = path.read_bytes()
    def read(fmt, pos):
        return struct.unpack_from('<'+fmt, b, pos)
    def items(n, size):
        count, capacity, pos = read('III', n*16+4)
        assert count <= capacity and pos+size*count <= len(b), path
        return range(pos, pos+size*count, size)
    strings = []
    for i in items(1,8):
        a, = read('I',i+4)
        strings.append(b[a:b.index(b'\0',a)].decode('utf8','surrogateescape'))
    parts = items(5,20)
    tables = [{} for _ in parts]
    types = [[None],[False],[True],[read('f',i)[0] for i in items(0,4)],strings,
             [('v',*read('fff',i)) for i in items(2,12)],
             [('q',*read('ffff',i)) for i in items(3,16)],
             [('id',names[read('Q',i)[0]]) for i in items(4,8)],tables]
    def val(x):
        return types[x>>24][x&0xffffff]
    for d,i in zip(tables,parts):
        meta,n,cap,a = read('iIII',i)
        assert n <= cap and (not n or a+n*8 <= len(b)), path
        if meta != -1:
            d['_meta'] = strings[meta]
        for k,z in struct.iter_unpack('<II',b[a:a+n*8]):
            d[val(k)] = val(z)
    return val(read('I',100)[0])

def brush(path):
    b = path.read_bytes()
    count, _, start = struct.unpack_from('<III',b)
    result = {}
    for i in range(count):
        uid,n,_,_,p = struct.unpack_from('<QIIII',b,start+i*32)
        assert p + n*28 <= len(b)
        name = names[uid]
        assert name.startswith(('units/', 'core/units/'))
        instances = result.setdefault(name,{})
        for x,y,z,a,c,d,w in struct.iter_unpack('<7f',b[p:p+n*28]):
            instances[len(instances)+1] = {1:('v',x,y,z),2:('q',a,c,d,w)}
    return result

def encode(data):
    # Tags for false/true, uint, float, string, pooled ref, vec, rot,
    # Idstring, array, map, table ref. No asset is executable Lua.
    buf = bytearray(b'U2D1')
    strings, tables = {}, {}
    put = buf.extend
    def integer(x):
        put(struct.pack('<I',int(x)))
    def pack(d):
        if isinstance(d,bool):
            buf.append(int(d))
        elif isinstance(d,(int,float)):
            if 0<=d<2**32 and int(d)==d:
                buf.append(2)
                integer(d)
            else:
                assert math.isfinite(d)
                put(struct.pack('<Bf',3,d))
        elif isinstance(d,str):
            if d in strings:
                buf.append(5)
                integer(strings[d])
            else:
                strings[d] = len(strings)+1
                s=d.encode('utf8','surrogateescape')
                buf.append(4)
                integer(len(s))
                put(s)
        elif isinstance(d,tuple):
            if d[0]=='id':
                buf.append(8)
                pack(d[1])
            else:
                assert all(math.isfinite(x) for x in d[1:])
                put(struct.pack('<B3f' if d[0]=='v' else '<B4f',6 if d[0]=='v' else 7,*d[1:]))
        else:
            assert isinstance(d,dict),repr(d)
            if id(d) in tables:
                buf.append(11)
                integer(tables[id(d)])
                return
            tables[id(d)] = len(tables)+1
            array = all(i in d for i in range(1,len(d)+1))
            buf.append(9 if array else 10)
            integer(len(d))
            if array:
                for i in range(1,len(d)+1):
                    pack(d[i])
            else:
                for k,v in d.items():
                    pack(k)
                    pack(v)
    pack(data)
    return buf

def compile_stage(p, root, dest):
    world = p.relative_to(root/'levels').as_posix()
    key = world[11:].replace('/','_')
    data = {'path':world,'brush':brush(p/'massunit.massunit')}
    for file in sorted(p.rglob('*.*')):
        if file.suffix in ('.world','.mission','.continent','.continents','.nav_data',
                           '.cover_data','.world_sounds','.world_cameras'):
            data[file.relative_to(p).as_posix()] = parse(file)
    index = data['continents.continents']
    scripts,units = {},{}
    for name,desc in index.items():
        if desc.get('editor_only'):
            continue
        for layer in ('statics','dynamics','wires'):
            for record in data[name+'/'+name+'.continent'].get(layer,{}).values():
                u = record['unit_data']
                if u['name'].endswith(' ') and u['name'].rstrip() in known:
                    u['name']=u['name'].rstrip()
                # U2 Mallcrasher reused an unreferenced bathroom door ID
                # on the roof AC. Keep both transforms, disambiguate the AC.
                if world=='narratives/vlad/mallcrasher' and name=='ed3_world' and u['unit_id']==100076:
                    assert u['name'].endswith('/airconditioner_01')
                    u['unit_id']=990076
                assert u['unit_id'] not in units
                units[u['unit_id']] = u
        for script,values in data[data['mission.mission'][name]['file']+'.mission'].items():
            assert script not in scripts
            scripts[script]=values
    assert 'default' in scripts, world
    elements = [e for script in scripts.values() for e in script['elements'].values()]
    by_id = {e['id']:e for e in elements}
    assert len(by_id)==len(elements)
    assert data['nav_manager_data.nav_data']['version']==5
    for e in elements:
        v=e['values']
        if e['class']=='ElementSpawnEnemyGroup':
            v['spawn_type']='random' if v.get('random') else 'ordered'
        if e['class']=='ElementAIAttention' and v.get('preset') in ('pl_enemy_cbt','pl_enemy_sneak'):
            v['preset']='pl_mask_on_foe_combatant_whisper_mode_'+('stand' if v['preset']=='pl_enemy_cbt' else 'crouch')
            if v['override'] in ('pl_enemy_cbt','pl_enemy_sneak'):
                v['override']='none'
    # The old guard completion calls the alarm script directly. Also set
    # the native group AI state through the same completion-only branch.
    if world == 'narratives/e_framing_frame/stage_3':
        guard = by_id[101583]['values']
        assert guard['event']=='complete' and guard['on_executed'][1]['id']==101584
        alarm = by_id[101584]
        assert alarm['class']=='ElementDebug'
        alarm.pop('module',None)
        alarm['class']='ElementAiGlobalEvent'
        alarm['values'].update(AI_event='police_called',wave_mode='none',blame='cop',trigger_times=1)
        # GroupAI dispatches police_called to the original 100318 listener.
        assert guard['on_executed'][2]['id']==100318
        del guard['on_executed'][2]
    links = [(e['id'],x['id']) for e in elements for x in e['values']['on_executed'].values()]
    missing = [(a,b) for a,b in links if b not in by_id]
    if missing:
        assert world=='narratives/h_alex_must_die/stage_1' and len(missing)==7
        assert {b for a,b in missing}=={100783,101009,100778}
        for e in elements:
            v=e['values']
            kept=[x for x in v['on_executed'].values() if x['id'] in by_id]
            v['on_executed']=dict(enumerate(kept,1))
    data['dependencies']={s:True for s in sorted({u['name'] for u in units.values()} |
        {e['values']['enemy'] for e in elements if 'enemy' in e['values']})}
    packed=encode(data)
    (dest/(key+'.u2d')).write_bytes(packed)
    return [world,len(units),len(elements),len(links),len(missing),sum(map(len,data['brush'].values())),len(packed)]

if __name__=='__main__':
    root,asset_index,mod = map(Path,sys.argv[1:])
    dest=mod/'assets/maps_u2'
    dest.mkdir(parents=True,exist_ok=True)
    names={int(x[:16],16):x[17:].rstrip('\r\n') for x in asset_index.open(errors='replace')}
    known=set(names.values())
    rows = [compile_stage(f.parent,root,dest) for f in sorted((root/'levels/narratives').rglob('world.world'))]
    assert len(rows)==24
    with (mod/'tools/u2_maps/stages.csv').open('w',newline='') as f:
        w=csv.writer(f)
        w.writerow(['world','unique_placed_ids','elements','input_links_after_compat','skipped_dangling_links','brush_instances','bytes'])
        w.writerows(rows)
    print('Total',*[sum(col) for col in list(zip(*rows))[1:]])
