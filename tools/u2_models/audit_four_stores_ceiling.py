"""Native Four Stores ceiling intersections; read-only model audit.
Run from mod root: python tools/u2_models/audit_four_stores_ceiling.py MODERN_LEVEL_DIR MODEL_DIR OUTPUT_JSON
The g_g geometry is transformed from its DODB matrix to exact source map positions.
A vertical intersection grid at each vent shows openings; compares only the rendered mesh.
"""
from pathlib import Path
import sys,struct,math,json
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'u2_maps'))
from convert_assets import read_model,U
from compare_rats import decode
from compare_banks import by_id,load_stage
old,_=by_id(decode(Path('assets/maps_u2/vlad_four_stores.u2d').read_bytes()))
modern,_=by_id(load_stage(Path(sys.argv[1]),{}))
root=Path(sys.argv[2])
def model(i):
 rows=read_model((root/f'lcm_store_{i}.model').read_bytes())
 lookup={j:(t,d) for t,j,d in rows}
 m=[d for t,j,d in rows if t==0x62212d88 and d[:8].hex()=='b5cd43441c2f6d7e'][0] # g_g
 mat=struct.unpack_from('<16f',m,12)
 pg=lookup[U(m,96)][1];geo=lookup[U(pg,0)][1];topo=lookup[U(pg,4)][1]
 n,k=struct.unpack_from('<II',geo);h=8+8*k;vs=list(struct.iter_unpack('<fff',geo[h:h+12*n]))
 u=next(x[2] for x in old.values() if x[2]['name'].endswith('/lcm_store_'+str(i)))
 p=u['position'][1:];z,w=u['rotation'][3:5]
 # DODB stores the graph's object transform in row-major order.
 def trans(v):
  v=tuple(sum(v[j]*mat[4*j+l] for j in range(3))+mat[12+l] for l in range(3))
  c=1-2*z*z;s=2*z*w
  return (v[0]*c-v[1]*s+p[0],v[0]*s+v[1]*c+p[1],v[2]+p[2])
 vs=[trans(v) for v in vs]
 inds=struct.unpack_from('<'+'H'*U(topo,4),topo,8)
 return [tuple(vs[i] for i in inds[j:j+3]) for j in range(0,len(inds),3)]
def intersect(tris,x,y,z):
 hits=[]
 for a,b,c in tris:
  if max(abs(a[2]-b[2]),abs(a[2]-c[2]))>3:continue
  if abs(a[2]-z)>25:continue
  v=(b[0]-a[0],b[1]-a[1]);w=(c[0]-a[0],c[1]-a[1]);p=(x-a[0],y-a[1])
  det=v[0]*w[1]-v[1]*w[0]
  if abs(det)<1e-6:continue
  s=(p[0]*w[1]-p[1]*w[0])/det;t=(v[0]*p[1]-v[1]*p[0])/det
  if s>=-1e-5 and t>=-1e-5 and s+t<=1.00001:hits.append(round(a[2]+s*(b[2]-a[2])+t*(c[2]-a[2]),2))
 return sorted(set(hits))
report={}
for id,store in [(103504,4),(103505,5),(103506,2),(103507,3)]:
 p=modern[id][2]['position'][1:];tris=model(store)
 print('vent',id,'store',store,'center',intersect(tris,*p))
 probes=[]
 for dy in range(-100,101,25):
  row=[]
  for dx in range(-100,101,25):
   hit=intersect(tris,p[0]+dx,p[1]+dy,p[2]);row.append('#' if hit else '.')
  probes.append(''.join(row))
 print('\n'.join(probes))
 report[str(id)]={'candidate_store':store,'vent_position':p,'center_intersections':intersect(tris,*p),'grid_sample_25cm':probes}
Path(sys.argv[3]).write_text(json.dumps(report,indent=2)+'\n')
