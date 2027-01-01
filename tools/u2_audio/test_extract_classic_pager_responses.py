"""Synthetic graph/layout regression, no copyrighted audio in test fixtures."""
from pathlib import Path
import tempfile, struct as s, zipfile, json
from extract_classic_pager_responses import fnv, audit, extract
from pager_bundle_reader import h
p32=lambda n:s.pack('<I',n)
def chunk(tag,b):return tag+p32(len(b))+b
def bank():
    objects=[]
    for cue in range(1,5):
        group=100+cue;action=200+cue;sound=300+cue;media=400+cue
        objects.extend([
            (4,p32(fnv(f'dsp_radio_fooled_{cue}'))+p32(1)+p32(action)),
            (3,p32(action)+s.pack('<H',0x0403)+p32(group)),
            (5,p32(group)+b'\0'*10+p32(1)+p32(sound)+s.pack('<HII',1,sound,1)),
            (2,s.pack('<IIIII',sound,0x20001,1,media,media)),
        ])
    return chunk(b'BKHD',p32(88)+p32(10))+chunk(b'HIRC',p32(len(objects))+b''.join(bytes([t])+p32(len(o))+o for t,o in objects))
def riff(i):
    return chunk(b'RIFF',b'WAVE'+chunk(b'fmt ',s.pack('<HHIIHH',1,1,8000,16000,2,16))+chunk(b'data',s.pack('<HH',i,0)))
def verify(path):
    with zipfile.ZipFile(path) as z:
        m=json.loads(z.read('manifest.json'));assert len(m['groups'])==4; assert len(m['sha256'])==4
        assert len(z.namelist())==6
        assert all(z.read(f'regular_vox/{i}.english.stream')==riff(i) for i in range(401,405))
with tempfile.TemporaryDirectory() as tmp:
    t=Path(tmp);b=bank()
    # Actual extracted loose folder.
    loose=t/'loose';(loose/'regular_vox').mkdir(parents=True)
    (loose/'regular_vox.english.bnk').write_bytes(b)
    for i in range(401,405):(loose/'regular_vox'/f'{i}.english.stream').write_bytes(riff(i))
    extract(loose,t/'loose-out.zip');verify(t/'loose-out.zip')
    # Raw bundle layout and archive.
    assets=t/'game'/'assets';assets.mkdir(parents=True)
    items=[('bnk','soundbanks/regular_vox',10,b)]+[('stream',f'soundbanks/streamed/regular_vox/{i}',i,riff(i)) for i in range(401,405)]
    header=bytearray(328);s.pack_into('<III',header,28,len(items),len(items),328)
    for ext,path,id,data in items:header.extend(s.pack('<QQIIII',h(ext),h(path),1,0,id,0))
    (assets/'all.blb').write_bytes(header)
    body=bytearray();idx=[]
    for ext,path,id,data in items:idx.append((id,len(body),len(data)));body.extend(data)
    header=s.pack('<7I',0,0,len(idx),len(idx),24,0,0)+b''.join(s.pack('<III',*r) for r in idx)
    (assets/'all_0_h.bundle').write_bytes(header);(assets/'all_0.bundle').write_bytes(body)
    extract(t/'game',t/'raw-out.zip');verify(t/'raw-out.zip')
    with zipfile.ZipFile(t/'game.zip','w',zipfile.ZIP_DEFLATED) as z:
        for p in assets.iterdir():z.write(p,p.relative_to(t))
    extract(t/'game.zip',t/'zip-out.zip');verify(t/'zip-out.zip')
    # Fails closed if missing event or its media.
    (loose/'regular_vox'/'404.english.stream').unlink()
    try: extract(loose,t/'bad-out.zip');raise AssertionError('unexpected success')
    except ValueError as e: assert '404' in str(e)
    assert not (t/'bad-out.zip').exists()
print('PASS 4 paths: loose, raw, compressed ZIP, missing media fails closed')
