"""Extract ONLY the four successful-pager response groups from the user's old
English regular_vox bank (Wwise 88).  Also audit a modern English bank (145)
without extracting audio.  No downloads, third-party codecs, or game writes.
Run: python extract_classic_pager_responses.py PATH_TO_UNPACKED_U2 output.zip
     python extract_classic_pager_responses.py MODERN_REGULAR_VOX.BNK --audit-modern
"""
from pathlib import Path
import struct as s
import argparse, json, hashlib, zipfile

def u32(b, off=0): return s.unpack_from('<I', b, off)[0]
def u16(b, off=0): return s.unpack_from('<H', b, off)[0]
def fnv(name):
    h=2166136261
    for c in name.lower().encode('ascii'):
        h=((h*16777619)^c)&0xffffffff
    return h
def chunks(b):
    pos=0
    while pos<len(b):
        if pos+8>len(b): raise ValueError('truncated bank')
        tag,size=s.unpack_from('<4sI',b,pos)
        pos+=8
        if size>len(b)-pos: raise ValueError('truncated bank chunk')
        yield tag,b[pos:pos+size]
        pos+=size
def parse_bank(raw,version):
    c=dict(chunks(raw))
    if u32(c[b'BKHD'])!=version: raise ValueError(f'expected Wwise {version}')
    b=c[b'HIRC']; pos=4; objects={}
    for _ in range(u32(b)):
        t,n=s.unpack_from('<BI',b,pos); pos+=5
        o=b[pos:pos+n]; pos+=n
        if len(o)!=n or n<4: raise ValueError('bad HIRC entry')
        id=u32(o)
        if id in objects: raise ValueError('duplicate HIRC id')
        objects[id]=(t,o)
    if pos!=len(b): raise ValueError('bad HIRC size')
    return c,objects
def playlist(b,objects):
    # Wwise 88 and 145 both end random/sequence containers with u32 child count,
    # child IDs and u16 playlist count, then pairs (child ID, weight).
    # Require graph consistency, not a fuzzy search for arbitrary source IDs.
    matches=[]
    for n in range(1,min(256,(len(b)-6)//12)+1):
        off=len(b)-2-8*n
        if u16(b,off)!=n: continue
        childoff=off-4*n
        if childoff<4 or u32(b,childoff-4)!=n: continue
        children=[u32(b,childoff+4*i) for i in range(n)]
        order=[u32(b,off+2+8*i) for i in range(n)]
        if sorted(children)!=sorted(order) or len(set(children))!=n: continue
        if all(i in objects and objects[i][0] in (2,5) for i in children): matches.append(order)
    if len(matches)!=1: raise ValueError('unrecognized random/sequence playlist')
    return matches[0]
def audit(raw,version):
    c,objects=parse_bank(raw,version); groups={}; wanted={}
    def lookup(id,typ):
        t,b=objects[id]
        if t!=typ: raise ValueError(f'HIRC {id}: expected {typ}, found {t}')
        wanted[id]=(t,b)
        return b
    def traverse(id,seen=frozenset()):
        if id in seen: raise ValueError('cyclic event graph')
        t,b=objects[id]
        wanted[id]=(t,b)
        if t==2:
            plugin=u32(b,4)
            if plugin&15!=1: raise ValueError(f'unexpected non-codec plugin {plugin}')
            if version==88:
                stream_type=u32(b,8)
                source_id,file_id=u32(b,12),u32(b,16)
            else:
                stream_type=b[8]; source_id=file_id=u32(b,9)
            return [dict(sound_id=id,source_id=source_id,file_id=file_id,stream_type=stream_type)]
        if t!=5: raise ValueError(f'unsupported response node type {t}')
        return [a for child in playlist(b,objects) for a in traverse(child,seen|{id})]
    for cue in range(1,5):
        base=f'dsp_radio_fooled_{cue}'
        found=[i for i in (fnv(base),fnv('play_'+base)) if i in objects and objects[i][0]==4]
        if not found:
            if version==145 and cue in (2,3):continue
            raise ValueError(f'event {base} not found')
        if len(found)!=1: raise ValueError('ambiguous event name')
        event=found[0]; b=lookup(event,4)
        count=u32(b,4) if version==88 else b[4]
        offset=8 if version==88 else 5
        if count<1 or count>64 or len(b)!=offset+4*count: raise ValueError('unknown event format')
        audio=[]
        for i in range(count):
            action=u32(b,offset+4*i); ab=lookup(action,3)
            # Action type high byte 04 = Play; reject non-play graph modifications.
            if ab[5]!=4: raise ValueError(f'non-play action {action}')
            audio.extend(traverse(u32(ab,6)))
        if not audio: raise ValueError(f'no audio for {base}')
        groups[base]=dict(event=event,audio=audio)
    return c,wanted,groups
def read_clip(b):
    if b[:4]!=b'RIFF' or b[8:12]!=b'WAVE' or u32(b,4)+8!=len(b): raise ValueError('invalid complete Wwise RIFF')
    chunks={};pos=12
    while pos+8<=len(b):
        tag,n=s.unpack_from('<4sI',b,pos);pos+=8
        if n>len(b)-pos:raise ValueError('truncated RIFF')
        chunks[tag]=b[pos:pos+n];pos+=n+(n&1)
    if not chunks.get(b'fmt ') or not chunks.get(b'data'): raise ValueError('empty RIFF')
    return chunks
def bank_candidates(root):
    if root.is_file(): return [root]
    return [p for p in root.rglob('*') if p.is_file() and p.name.lower() in ('regular_vox.english.bnk','regular_vox.bnk','regular_vox.english.soundbank')]
def extract(root,output):
    packed=None
    if (root.is_file() and zipfile.is_zipfile(root)) or (root.is_dir() and not bank_candidates(root)):
        from pager_bundle_reader import PackedGame
        packed=PackedGame(root)
    candidates=bank_candidates(root) if not packed else []
    errors=[]
    if packed:
        raw=packed.asset('bnk','soundbanks/regular_vox')
        c,wanted,groups=audit(raw,88)
        bank=Path('regular_vox.english.bnk')
    for p in candidates:
        try:
            raw=p.read_bytes(); c,wanted,groups=audit(raw,88);bank=p;break
        except (KeyError,ValueError,s.error) as e: errors.append(f'{p.name}: {e}')
    else:
        if not packed: raise ValueError('No valid Wwise 88 English regular_vox bank. '+ '; '.join(errors))
    ids={r['file_id'] for g in groups.values() for r in g['audio']}
    embedded={}
    if b'DIDX' in c and b'DATA' in c:
        for i,offset,n in s.iter_unpack('<III',c[b'DIDX']):
            if i in ids:embedded[i]=c[b'DATA'][offset:offset+n]
    files={}
    data_root=root if root.is_dir() else root.parent
    for p in data_root.rglob('*') if not packed else []:
        if not p.is_file() or p.suffix.lower() not in ('.stream','.wem'):continue
        stem=p.name.split('.')[0]
        if not stem.isdigit() or int(stem) not in ids:continue
        i=int(stem)
        # English and native regular_vox paths only. Do not mix IDs from other banks.
        if 'regular_vox' not in str(p.parent).lower():continue
        if p.name.lower() not in (f'{i}.english.stream',f'{i}.stream',f'{i}.wem'):continue
        files.setdefault(i,[]).append(p)
    audio={}
    for i in sorted(ids):
        possibilities=files.get(i,[])
        full=[]
        for p in possibilities:
            b=p.read_bytes();read_clip(b);full.append(b)
        if full:
            if not all(b==full[0] for b in full):raise ValueError(f'ambiguous stream {i}')
            audio[i]=full[0]
        elif packed:
            try:b=packed.asset('stream',f'soundbanks/streamed/regular_vox/{i}')
            except ValueError:
                if i not in embedded:raise
                b=embedded[i]
            read_clip(b);audio[i]=b
        elif i in embedded:
            read_clip(embedded[i]);audio[i]=embedded[i]
    missing=ids-audio.keys()
    if missing: raise ValueError('Missing exact English streams; extract soundbanks/streamed/regular_vox/ following IDs: '+', '.join(map(str,sorted(missing))))
    manifest={'bank_name':bank.name,'bank_sha256':hashlib.sha256(raw).hexdigest(),'wwise_version':88,'groups':groups,
              'sha256':{str(i):hashlib.sha256(b).hexdigest() for i,b in audio.items()}}
    with zipfile.ZipFile(output,'w',zipfile.ZIP_DEFLATED) as z:
        z.writestr('manifest.json',json.dumps(manifest,indent=2))
        z.writestr('selected_hirc.json',json.dumps({str(i):{'type':t,'hex':b.hex()} for i,(t,b) in wanted.items()},indent=2))
        for i,b in audio.items():z.writestr(f'regular_vox/{i}.english.stream',b)
    print(f'{len(audio)} original successful-pager response streams; {len(groups)} event groups; {output}')
def main():
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('source',type=Path);p.add_argument('output',type=Path,nargs='?');p.add_argument('--audit-modern',action='store_true');a=p.parse_args()
    if a.audit_modern:
        _,_,groups=audit(a.source.read_bytes(),145); print(json.dumps(groups,indent=2))
    elif not a.output: p.error('output ZIP required')
    else: extract(a.source,a.output)
if __name__=='__main__': main()
