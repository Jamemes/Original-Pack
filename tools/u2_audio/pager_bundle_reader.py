import struct,zipfile
from pathlib import Path
M=(1<<64)-1
def mix(a,b,c):
 a=((a-b-c)&M)^(c>>43)
 b=((b-c-a)&M)^((a<<9)&M)
 c=((c-a-b)&M)^(b>>8)
 a=((a-b-c)&M)^(c>>38)
 b=((b-c-a)&M)^((a<<23)&M)
 c=((c-a-b)&M)^(b>>5)
 a=((a-b-c)&M)^(c>>35)
 b=((b-c-a)&M)^((a<<49)&M)
 c=((c-a-b)&M)^(b>>11)
 a=((a-b-c)&M)^(c>>12)
 b=((b-c-a)&M)^((a<<18)&M)
 c=((c-a-b)&M)^(b>>22)
 return a,b,c
def h(s):
 k=s.encode();a=b=0;c=0x9e3779b97f4a7c13
 i=0
 while len(k)-i>=24:
  x,y,z=struct.unpack_from('<QQQ',k,i)
  a,b,c=mix((a+x)&M,(b+y)&M,(c+z)&M)
  i+=24
 tail=k[i:]
 a=(a+int.from_bytes(tail[:8],'little'))&M
 b=(b+int.from_bytes(tail[8:16],'little'))&M
 c=(c+len(k)+(int.from_bytes(tail[16:],'little')<<8))&M
 return mix(a,b,c)[2]

class PackedGame:
    """Read local Update 2 ZIP or unpacked game, no network."""
    def __init__(self,root):
        self.root=Path(root)
        self.z=zipfile.ZipFile(root) if self.root.is_file() else None
        self.names=set(n for n in self.z.namelist() if not n.endswith('/')) if self.z else {p.relative_to(self.root).as_posix() for p in self.root.rglob('*') if p.is_file()}
        db=[n for n in self.names if n.lower().endswith('/assets/all.blb') or n.lower() in ('assets/all.blb','all.blb')]
        if len(db)!=1:raise ValueError('Expected assets/all.blb in Update 2 folder/ZIP')
        self.base=db[0][:-7]; b=self.read(db[0]); n,cap,off=struct.unpack_from('<III',b,28)
        if not 0<n<=cap or off+32*n>len(b):raise ValueError('invalid all.blb')
        self.db={}
        for ext,path,lang,_,i,_ in struct.iter_unpack('<QQIIII',b[off:off+32*n]):
            self.db.setdefault((ext,path,lang),set()).add(i)
        self.headers=sorted(n for n in self.names if n.startswith(self.base) and n.endswith('_h.bundle'))
        self.headers.sort(key=lambda n:(not n[len(self.base):].startswith('all_'),n))
        self.index=None
    def open(self,n):
        return self.z.open(n) if self.z else (self.root/n).open('rb')
    def read(self,n):
        with self.open(n) as f:return f.read()
    def id(self,ext,path):
        matches=self.db.get((h(ext),h(path),1),set())
        if len(matches)!=1:raise ValueError(f'English DB entry not unique: {path}.{ext}')
        return next(iter(matches))
    def index_headers(self):
        if self.index is not None:return
        self.index={}
        for name in self.headers:
            raw=self.read(name)
            if len(raw)<20:continue
            all_header=name[len(self.base):].startswith('all_')
            n=struct.unpack_from('<I',raw,8 if all_header else 4)[0]
            off=struct.unpack_from('<I',raw,16 if all_header else 12)[0]+4
            stride=12 if all_header else 8
            if n>100000 or off+stride*n>len(raw):continue
            payload=name[:-len('_h.bundle')]+'.bundle'
            if payload not in self.names:continue
            size=self.z.getinfo(payload).file_size if self.z else (self.root/payload).stat().st_size
            rows=list(struct.iter_unpack('<III' if all_header else '<II',raw[off:off+stride*n]))
            if not all_header:
                offsets=sorted({r[1] for r in rows}|{size})
                end=dict(zip(offsets,offsets[1:]))
                rows=[(id,o,end.get(o,o)-o) for id,o in rows]
            for id,o,l in rows:
                if 0<l<=size-o and 0<=o<size:self.index.setdefault(id,[]).append((payload,o,l))
    def asset(self,ext,path):
        id=self.id(ext,path); self.index_headers()
        choices=self.index.get(id,[])
        # Prefer the all_N record (exact size).
        for n,o,l in sorted(choices,key=lambda x:(not x[0][len(self.base):].startswith('all_'),x[2])):
            if l>64*1024*1024:continue
            with self.open(n) as f:
                f.seek(o);b=f.read(l)
            if ext=='bnk' and b[:4]==b'BKHD':
                pos=0
                while pos+8<=len(b):
                    tag,length=struct.unpack_from('<4sI',b,pos)
                    if tag not in (b'BKHD',b'HIRC',b'DIDX',b'DATA',b'STID',b'ENVS',b'INIT',b'STMG',b'PLAT',b'FXPR'):break
                    if pos+8+length>len(b):break
                    pos+=8+length
                if pos:return b[:pos]
            elif ext=='stream' and b[:4]==b'RIFF' and b[8:12]==b'WAVE':
                n=struct.unpack_from('<I',b,4)[0]+8
                if n<=len(b):return b[:n]
        raise ValueError(f'No valid {ext} bundle record for {path} (DB {id})')
