"""Read and compare extracted Diesel map data (x86 or x64).
No game file modification. Outputs exact ID correspondence and counts.
ScriptData layouts verified against user-supplied U2 map parser and
diesel-modding / perry519 pd2-x64-converter's scriptdata.rs structures.
"""
from pathlib import Path
from collections import Counter, defaultdict
import argparse, hashlib, json, math, struct

def parse(path, names):
 b=path.read_bytes()
 def unpack(fmt, off):
  if off<0 or off+struct.calcsize('<'+fmt)>len(b): raise ValueError(f'{path}: bounds {fmt} at {off}')
  return struct.unpack_from('<'+fmt,b,off)
 def take(off,count,stride):
  if count<0 or off<0 or count>len(b)//stride or off+stride*count>len(b):
   raise ValueError(f'{path}: out-of-range vector')
  return range(off,off+count*stride,stride)
 def read_layout(ptr, cnt):
  word='I' if ptr==4 else 'Q'; cw='I' if cnt==4 else 'Q'
  stride={ (4,4):16,(8,4):24,(8,8):32 }[ptr,cnt]
  heads=[]
  for j in range(6):
   o=ptr+j*stride; n,cap,offset=unpack(cw*2+word,o)
   if n>cap:raise ValueError('capacity')
   heads.append((n,offset))
  root=unpack('I',ptr+6*stride)[0]
  def items(j,stride):return take(heads[j][1],heads[j][0],stride)
  strings=[]
  for i in items(1,ptr*2):
   offset=unpack(word,i+ptr)[0]
   if offset>=len(b):raise ValueError('string offset')
   strings.append(b[offset:b.index(b'\0',offset)].decode('utf-8','surrogateescape'))
  table_stride={ (4,4):20,(8,4):32,(8,8):40 }[ptr,cnt]
  table_records=items(5,table_stride)
  tables=[{} for _ in table_records]
  l=[ [None], [False], [True], [unpack('f',i)[0] for i in items(0,4)], strings,
    [('v',*unpack('fff',i)) for i in items(2,12)], [('q',*unpack('ffff',i)) for i in items(3,16)],
    [('id',names.get(unpack('Q',i)[0],f"@{unpack('Q',i)[0]:016x}")) for i in items(4,8)], tables ]
  def val(x):
   tag,i=x>>24,x&0xffffff
   if tag>=len(l) or i>=len(l[tag]):raise ValueError('reference')
   return l[tag][i]
  for d,i in zip(tables,table_records):
   meta,n,cap,offset=unpack(word+cw*2+word,i)
   if n>cap:raise ValueError('table capacity')
   if meta not in (0xffffffff,0xffffffffffffffff):d['_meta']=strings[meta]
   if n:
    for j in take(offset,n,8):
     k,v=unpack('II',j);d[val(k)]=val(v)
  parsed=val(root)
  if not isinstance(parsed,dict):raise ValueError('root not table')
  return parsed
 errors=[]
 for ptr,cnt in [(8,8),(8,4),(4,4)]:
  try:return read_layout(ptr,cnt)
  except (ValueError,IndexError,TypeError,struct.error) as e:errors.append(f'{ptr}/{cnt}: {e}')
 raise ValueError(f'{path}: {errors}')

def ordered(v):
 if not isinstance(v,dict):return []
 return [v[k] for k in sorted((k for k in v if isinstance(k,(int,float))),key=lambda k:k)]

def load_stage(root,names):
 all_data={}
 for file in sorted(root.rglob('*')):
  if file.is_file() and file.suffix in {'.world','.continents','.continent','.mission','.nav_data','.cover_data','.world_cameras','.world_sounds'}:
   all_data[file.relative_to(root).as_posix()]=parse(file,names)
 return all_data
def by_id(stage):
 records={}
 instances=[]
 index=stage['continents.continents']
 for layer,meta in index.items():
  if layer=='_meta' or meta.get('editor_only'):continue
  cont=stage.get(f'{layer}/{layer}.continent')
  if not cont:raise ValueError(f'missing active continent {layer}')
  for kind in ('statics','dynamics','wires'):
   for r in ordered(cont.get(kind)):
    data=r.get('unit_data',{})
    id=data.get('unit_id')
    if id is None:continue
    id=int(id)
    if id in records:raise ValueError(f'duplicate unit id {id}')
    records[id]=(layer,kind,data)
  instances.extend((layer,r) for r in ordered(cont.get('instances')))
 return records,instances
def mission_ids(stage):
 result={}
 for file,tab in stage.items():
  if not file.endswith('.mission') or '/' not in file:continue
  for script,data in tab.items():
   if not isinstance(data,dict):continue
   for e in ordered(data.get('elements')):
    id=int(e['id'])
    if id in result:raise ValueError(f'duplicate mission id {id}')
    result[id]=(file,script,e)
 return result
def normalize_quat(q):
 if not q or q[0]!='q':return q
 # q and -q describe identical rotation.
 a=q[1:]
 if next((x for x in reversed(a) if abs(x)>1e-7),1)<0:a=tuple(-x for x in a)
 return tuple(round(x,5) for x in a)
def placement(r):
 layer,kind,d=r
 p=d.get('position')
 return (kind,d.get('name'),tuple(round(x,2) for x in p[1:]) if p and p[0]=='v' else p,normalize_quat(d.get('rotation')))
def label(r):
 layer,kind,d=r
 return {'layer':layer,'kind':kind,'name':d.get('name'),'position':d.get('position'),'rotation':d.get('rotation'),'name_id':d.get('name_id')}
def diff(old,new):
 a,ai=by_id(old);b,bi=by_id(new)
 eq=[];changed=[];removed=[];added=[]
 for i,r in a.items():
  if i in b and placement(r)==placement(b[i]):eq.append(i)
  elif i in b:changed.append({'id':i,'old':label(r),'new':label(b[i])})
  else:removed.append({'id':i,**label(r)})
 for i,r in b.items():
  if i not in a:added.append({'id':i,**label(r)})
 lookup=defaultdict(list)
 for i,r in b.items():lookup[placement(r)].append(i)
 same_transform_other_id=[]
 for i,r in a.items():
  if i not in eq:
   matches=lookup[placement(r)]
   if len(matches)==1 and matches[0]!=i:same_transform_other_id.append((i,matches[0]))
 am,bm=mission_ids(old),mission_ids(new)
 same_mission_id_class=[i for i,v in am.items() if i in bm and v[2]['class']==bm[i][2]['class']]
 def layer_counts(d):return dict(Counter(f'{v[0]}:{v[1]}' for v in d.values()))
 def portal(stage):
  p=stage['world.world'].get('portal',{})
  return {'polygons':len(ordered(p.get('portals'))),'groups':{k:len(v.get('ids',{})) for k,v in p.get('unit_groups',{}).items() if isinstance(v,dict)}}
 return {'summary':{'old_units':len(a),'new_units':len(b),'matching_id_and_transform':len(eq),'reused_or_changed_ids':len(changed),'old_only_ids':len(removed),'new_only_ids':len(added),'exact_transform_different_id':len(same_transform_other_id),'old_instances':len(ai),'new_instances':len(bi),'old_mission_elements':len(am),'new_mission_elements':len(bm),'same_mission_id_and_class':len(same_mission_id_class)},'old_layers':layer_counts(a),'new_layers':layer_counts(b),'old_portals':portal(old),'new_portals':portal(new),'old_environment':old['world.world'].get('environment',{}).get('environment_values',{}),'new_environment':new['world.world'].get('environment',{}).get('environment_values',{}),'changed':changed,'removed':removed,'added':added,'matched_different_ids':same_transform_other_id,'mission_class_counts_old':dict(Counter(v[2]['class'] for v in am.values())),'mission_class_counts_new':dict(Counter(v[2]['class'] for v in bm.values()))}
if __name__=='__main__':
 ap=argparse.ArgumentParser();ap.add_argument('old',type=Path);ap.add_argument('new',type=Path);ap.add_argument('index',type=Path);ap.add_argument('output',type=Path);args=ap.parse_args()
 names={int(x[:16],16):x[17:].rstrip('\r\n') for x in args.index.open(errors='replace')}
 a,b=load_stage(args.old,names),load_stage(args.new,names)
 result=diff(a,b)
 args.output.write_text(json.dumps(result,ensure_ascii=True,indent=2)+'\n')
 print(json.dumps(result['summary'],indent=2))
