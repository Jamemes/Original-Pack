"""Targeted legacy model conversion for supplied old and new Diesel assets.
No raw process pointers survive. Channel layout verified against paired DODB
containers; unrecognized channels or reference layouts fail closed.
"""
from pathlib import Path
import struct, math, sys
U=lambda b,o=0:struct.unpack_from('<I',b,o)[0]
def read_model(b):
    old=b[:4]==b'\xff'*4
    assert old or b[:8]==b'DODB\x01\x00\x00\x00'
    off=12 if old else 16
    assert U(b,4 if old else 8)==len(b)
    count=U(b,8 if old else 12); rows=[]
    for _ in range(count):
        t,i,n=struct.unpack_from('<III',b,off);off+=12
        assert off+n<=len(b)
        rows.append((t,i,b[off:off+n]));off+=n
    assert off==len(b) and len({i for t,i,d in rows})==count
    return rows

def geometry(d):
    v,n=struct.unpack_from('<II',d)
    source_size={2:8,3:12,4:16,5:4,6:4,7:8,8:12}
    channels=[]; off=8+n*8
    for j in range(n):
        typ,sem=struct.unpack_from('<II',d,8+8*j)
        s=source_size[typ]*v;raw=d[off:off+s];off+=s
        assert len(raw)==s
        orig=(typ,sem)
        if 7<=sem<=14:
            assert typ==2,orig
            raw=b''.join(struct.pack('<2e',x,y) for x,y in struct.iter_unpack('<2f',raw))
            typ=9
        elif sem in (2,4,20,21):
            assert typ==3,orig
            def q(x):
                assert math.isfinite(x)
                return max(0,min(255,int((x+1)*127.5)))
            raw=b''.join(bytes((q(z),q(y),q(x),0)) for x,y,z in struct.iter_unpack('<3f',raw))
            typ=8
            if sem>=20:sem+=2
        elif sem in (15,16,17,18,19):
            # Skin indices/weights maintain original representation.
            sem+=2
        elif sem not in (1,3,5,6):
            raise ValueError(f'unsupported {orig}')
        channels.append((typ,sem,raw))
    assert off+8==len(d)
    return struct.pack('<II',v,n)+b''.join(struct.pack('<II',t,s) for t,s,_ in channels)+b''.join(raw for _,_,raw in channels)+d[off:]

def convert_model(b):
    rows=read_model(b);ids={i:idx+1 for idx,(t,i,d) in enumerate(rows)};types={i:t for t,i,d in rows}
    output=[]
    def ref(d,o,expected):
        i=U(d,o)
        if i==0:return
        assert i in ids and types[i] in expected,(o,hex(i),expected,hex(types.get(i,0)))
        struct.pack_into('<I',d,o,ids[i])
    node=(0xffcd100,0x62212d88)
    for t,i,raw in rows:
        d=bytearray(raw)
        if t==0x7ab072d3:
            d=geometry(raw)
        elif t==0x4c507a13:
            num=U(d,4);assert 8+num*2+12==len(d)
            struct.pack_into('<I',d,0,3)
        elif t==0x29276b1d:
            n=U(d);assert len(d)==4+4*n
            for o in range(4,len(d),4):ref(d,o,(0x3c54609c,))
        elif t==0x3b634bd:
            assert len(d)==4;ref(d,0,(0x4c507a13,))
        elif t==0xe3a3b1ca:
            assert len(d)==8;ref(d,0,(0x7ab072d3,));ref(d,4,(0x4c507a13,))
        elif t==0xffcd100:
            assert len(d) in (92,116),len(d)
            if len(d)==116:
                # Animation links are stored before the object transform.
                ref(d,12,(0x648a206c,0x26a5128c))
                ref(d,24,(0x648a206c,0x26a5128c))
            ref(d,len(d)-4,node)
        elif t==0x62212d88:
            assert len(d) in (128,176,196,216,236),len(d)
            ref(d,88,node)
            if len(d)!=128:
                atom_count=U(d,104)
                assert atom_count in (1,2,3,4) and len(d)==156+20*atom_count,(len(d),atom_count)
                mat=108+20*atom_count
                ref(d,96,(0xe3a3b1ca,));ref(d,100,(0x3b634bd,))
                ref(d,mat,(0x29276b1d,));ref(d,mat+44,(0x65cc1825,))
        elif t==0xffa13b80:
            # Native dia_vehicle_van_player_anim_qdia contains both exact
            # Mallcrasher lo_omni light nodes: all 133 bytes match except
            # the parent ref at offset 88 (Diesel 2 address -> DODB ID).
            assert len(d)==133
            ref(d,88,node)
        elif t==0x65cc1825:
            n=U(d,4)
            if len(d)==808 and U(d,0)==3 and n==9:
                # Mallcrasher van: three identical 9-bone palettes in
                # both original and native qdia van. Only 10 nodes differ.
                for p in (4,44,84):
                    assert U(d,p)==9 and [U(d,p+4+4*j) for j in range(9)]==list(range(9))
                assert U(d,128)==9
                ref(d,124,node)
                for j in range(9):ref(d,132+4*j,node)
            else:
                assert len(d)==84+76*n,(len(d),n)
                o=8+8*n
                assert U(d,o)==n-1 and U(d,o+8)==n
                ref(d,o+4,node)
                for j in range(n):ref(d,o+12+4*j,node)
        elif t in (0x5dc011b8,0x7623c465,0x3c54609c,0x648a206c,0x26a5128c):
            pass
        else:raise ValueError(f'unknown section 0x{t:x}')
        # All known source ids must have been removed from reference-bearing fields.
        # Large numeric IDs don't occur in scalar-only sections for these inputs.
        if t not in (0x7ab072d3,0x4c507a13):
            for o in range(0,len(d)-3,4):
                assert U(d,o) not in ids,(hex(t),o,hex(U(d,o)))
        output.append(struct.pack('<III',t,ids[i],len(d))+d)
    data=b''.join(output)
    result=b'DODB'+struct.pack('<III',1,len(data)+16,len(rows))+data
    assert len(read_model(result))==len(rows)
    return result

def convert_scriptdata(b):
    # This is a direct pointer-width translation: all underlying tagged
    # values, metadata and key/value arrays remain unchanged.
    assert len(b)>104
    heads=[struct.unpack_from('<IIII',b,4+16*i) for i in range(6)]
    root=U(b,100);out=bytearray(208)
    struct.pack_into('<I',out,200,root)
    def align(n=8):
        out.extend(b'\0'*((-len(out))%n))
    def append(data):
        align();pos=len(out);out.extend(data);return pos
    sizes={0:4,2:12,3:16,4:8}
    for j,(n,cap,p,_) in enumerate(heads):
        assert n==cap
        if not n:continue
        if j in sizes:
            s=sizes[j]*n;assert p+s<=len(b);target=append(b[p:p+s])
        elif j==1:
            target=append(bytes(n*16))
            for i in range(n):
                at=U(b,p+i*8+4);end=b.index(b'\0',at)
                s=append(b[at:end+1]);struct.pack_into('<Q',out,target+i*16+8,s)
        else:
            assert j==5
            target=append(bytes(n*40))
            for i in range(n):
                meta,nn,cc,at,_=struct.unpack_from('<IIIII',b,p+20*i)
                assert nn==cc and (not nn or 0<at<=len(b)-nn*8)
                offset=append(b[at:at+nn*8]) if nn else 0
                struct.pack_into('<QQQQQ',out,target+i*40,meta if meta!=0xffffffff else 0xffffffffffffffff,nn,nn,offset,0)
        struct.pack_into('<QQQQ',out,8+j*32,n,n,target,0)
    return bytes(out)
if __name__=='__main__':
    import argparse
    p=argparse.ArgumentParser();p.add_argument('input',type=Path);p.add_argument('output',type=Path);a=p.parse_args()
    b=a.input.read_bytes();result=convert_model(b) if a.input.suffix=='.model' else convert_scriptdata(b)
    a.output.parent.mkdir(parents=True,exist_ok=True);a.output.write_bytes(result)
    print(a.input.name,len(b),'->',len(result))
