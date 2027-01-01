"""Merge exact user-supplied U2 cooking recordings into the native Wwise 145 bank.
Inputs: native modern bank, prior converted graph template, old Wwise 88 bank,
and original archive containing job_h_rat_stage1/<id>.english.stream.
No audio is synthesized, transcoded, or borrowed from unrelated events.
"""
import argparse
import struct as s
import zipfile
from pathlib import Path
from collections import OrderedDict

def u32(b, i=0): return s.unpack_from('<I', b, i)[0]
def p32(x): return s.pack('<I', x)
def patch(b, i, n): b[i:i+4] = p32(n)
def fnv(name):
    h=2166136261
    for x in name.lower().encode('ascii'): h=((h*16777619)^x)&0xffffffff
    return h

def chunks(b):
    i=0
    while i<len(b):
        tag,n=s.unpack_from('<4sI',b,i); i+=8
        assert i+n<=len(b)
        yield tag,b[i:i+n]
        i+=n
    assert i==len(b)

def read_bank(path, version):
    c=OrderedDict(chunks(Path(path).read_bytes()))
    assert u32(c[b'BKHD'])==version
    h=c[b'HIRC']; i=4; o=OrderedDict()
    for _ in range(u32(h)):
        t,n=s.unpack_from('<BI',h,i); v=h[i+5:i+5+n]; i+=n+5
        assert len(v)==n and u32(v) not in o
        o[u32(v)]=(t,v)
    assert i==len(h)
    return c,o

def write_bank(c,o):
    c[b'HIRC']=p32(len(o))+b''.join(s.pack('<BI',t,len(v))+bytes(v) for t,v in o.values())
    return b''.join(s.pack('<4sI',tag,len(v))+v for tag,v in c.items())

# Exact original U2 groups, from the 88 bank's random-container child lists.
GROUPS={
    20:(156588127,567806244),
    22:(448847869,356744451),
    24:(702180377,593378305),
}

def riff(z, mid, ingredient):
    b=z.read(f'job_h_rat_stage1/{mid}.english.stream')
    assert b[:4]==b'RIFF' and b[8:12]==b'WAVE' and u32(b,4)+8==len(b)
    i=12; sections={}
    while i<len(b):
        t,n=s.unpack_from('<4sI',b,i); i+=8
        assert i+n<=len(b)
        sections[t]=b[i:i+n]; i+=n+(n&1)
    assert i==len(b)
    assert sections[b'fmt '][:2]==b'\x02\x00'
    assert u32(sections[b'fmt '],4)==44100 and len(sections[b'data'])>0
    assert b'cue ' in sections and b'LIST' in sections
    assert (f'pln_rt1_{ingredient}_any_'.encode() in sections[b'LIST'] or
            f'pln_rats_stage1_{ingredient}_any_'.encode() in sections[b'LIST'])
    return b

def build(native, template, historical, archive, output):
    c,o=read_bank(native,145)
    _,t=read_bank(template,145)
    _,old=read_bank(historical,88)
    assert set(c)=={b'BKHD',b'HIRC'}
    bankid=u32(c[b'BKHD'],4); root=180053917
    assert t[root][0]==o[root][0]==7
    # Preserve every native object and append only three extra children to its actor mixer.
    root_obj=bytearray(o[root][1])
    count=u32(root_obj,55)
    assert len(root_obj)==59+4*count
    children=list(s.unpack_from('<'+'I'*count,root_obj,59))
    # Custom names and unique IDs avoid Wwise global collisions with historical IDs.
    custom={}
    def new_id(name):
        i=fnv('originalpack_u2_rats_'+name)
        assert i not in o and i not in custom.values() and i!=0
        custom[name]=i
        return i
    data=bytearray(); didx=bytearray(); new=OrderedDict()
    z=zipfile.ZipFile(archive)
    map_events={}
    for ingredient,(gid,direct) in GROUPS.items():
        # Verify source graph and converted graph have precisely the same child playlist.
        gt,gv=t[gid]; ot,ov=old[gid]; assert gt==ot==5
        n=u32(gv,65); assert n==(10 if ingredient==24 else 9)
        ids=list(s.unpack_from('<'+'I'*n,gv,69))
        assert ids==list(s.unpack_from('<'+'I'*n,ov,74))
        assert direct in ids
        gnew=new_id(f'group_{ingredient}')
        children.append(gnew)
        renames={}
        for sid in ids:
            st,sv=t[sid]; ost,osv=old[sid]
            assert st==ost==2 and len(sv)==55 and u32(sv,27)==gid
            mid=u32(sv,9)
            # Old Wwise 88 sourceID follows the 32-bit stream type.
            assert u32(osv,12)==mid
            w=riff(z,mid,ingredient)
            ns=new_id(f'sound_{sid}'); nm=new_id(f'media_{mid}')
            renames[sid]=ns
            # Wwise 145 embedded source: type=0, unique media ID, full in-memory
            # size, language-specific + has-source bits. Preserve codec and mixer settings.
            sv=bytearray(sv); patch(sv,0,ns); sv[8]=0
            patch(sv,9,nm); patch(sv,13,len(w)); sv[17]=0x81; patch(sv,27,gnew)
            data.extend(b'\0'*(-len(data)%16))
            didx.extend(s.pack('<III',nm,len(data),len(w))); data.extend(w)
            new[ns]=(2,sv)
        gv=bytearray(gv); patch(gv,0,gnew);patch(gv,13,root)
        for i,sid in enumerate(ids):patch(gv,69+4*i,renames[sid])
        playlist=69+4*n
        assert s.unpack_from('<H',gv,playlist)[0]==n and len(gv)==playlist+2+8*n
        for i in range(n):
            off=playlist+2+8*i; patch(gv,off,renames[u32(gv,off)])
        new[gnew]=(5,gv)
        for event,target in [(f'play_pln_rt1_{ingredient}',gnew),(f'play_pln_rat_stage1_{ingredient}',renames[direct])]:
            native_event=fnv(event)
            assert o[native_event][0]==4
            aid=u32(o[native_event][1],5); at,av=o[aid]
            assert at==3 and len(av)==22 and u32(av,14)==bankid
            event_name='originalpack_u2_rats_'+event
            ne=new_id(event); na=new_id('action_'+event)
            assert fnv(event_name)==ne
            av=bytearray(av);patch(av,0,na);patch(av,6,target)
            ev=bytearray(o[native_event][1]);patch(ev,0,ne);patch(ev,5,na)
            new[na]=(3,av);new[ne]=(4,ev);map_events[event]=event_name
    patch(root_obj,55,len(children));root_obj[59:]=b''.join(p32(x) for x in children)
    original=o.copy();o[root]=(7,root_obj)
    assert not set(o)&set(new)
    o.update(new)
    # DIDX and aligned DATA precede HIRC, the native BKHD is unchanged.
    c=OrderedDict([(b'BKHD',c[b'BKHD']),(b'DIDX',bytes(didx)),(b'DATA',bytes(data)),(b'HIRC',b'')])
    output=Path(output);output.parent.mkdir(parents=True,exist_ok=True);output.write_bytes(write_bank(c,o))
    nc,no=read_bank(output,145)
    assert all(no[k]==v for k,v in original.items() if k!=root)
    assert len(nc[b'DIDX'])==28*12 and len(new)==43
    for i in range(0,len(didx),12):
        mid,off,n=s.unpack_from('<III',nc[b'DIDX'],i)
        assert off%16==0 and nc[b'DATA'][off:off+4]==b'RIFF' and u32(nc[b'DATA'],off+4)+8==n
    print('Verified: 28 original English streams, 3 random containers, 6 custom actions and 6 events;',len(original),'native objects preserved except appended actor children;',output.stat().st_size,'bytes.')
    for src,dst in map_events.items():print(src,dst)
if __name__=='__main__':
    p=argparse.ArgumentParser()
    p.add_argument('native');p.add_argument('template');p.add_argument('historical');p.add_argument('archive');p.add_argument('output')
    a=p.parse_args(); build(a.native,a.template,a.historical,a.archive,a.output)
