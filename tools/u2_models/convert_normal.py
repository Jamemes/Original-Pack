"""Legacy R8/A8 DDS normal maps -> D3D11 BC5/ATI2, all source mips.
The source stores X in red and Y in alpha; BC5 stores X/Y in R/G.
No renormalization, filtering, or channel inversion. Fixed-block compression
chooses best candidate endpoints by squared reconstruction error.
"""
from pathlib import Path
import struct
import numpy as np

def bc4(blocks):
    blocks=blocks.astype(np.int32)
    lo=blocks.min(axis=1); hi=blocks.max(axis=1)
    n=len(blocks);best_err=np.full(n,2**31-1,dtype=np.int64)
    best_bytes=np.zeros((n,8),np.uint8);best_recon=np.zeros_like(blocks)
    idxs=np.arange(16,dtype=np.uint64)*3
    for mode in (0,1):
      for delta0,delta1 in ((0,0),(-2,0),(0,2),(-2,2),(2,-2),(-5,0),(0,5),(-5,5),(5,-5)):
        if mode==0:
          e0=np.clip(hi+delta1,0,255);e1=np.clip(lo+delta0,0,255)
          e0=np.maximum(e0,e1)
        else:
          e0=np.clip(lo+delta0,0,255);e1=np.clip(hi+delta1,0,255)
          e0=np.minimum(e0,e1)
        p=np.stack([e0,e1]+[np.where(e0>e1,((7-k)*e0+k*e1)//7,((5-k)*e0+k*e1)//5) for k in range(1,5)]+[np.where(e0>e1,(2*e0+5*e1)//7,0),np.where(e0>e1,(e0+6*e1)//7,255)],axis=1)
        diff=(blocks[:,:,None]-p[:,None,:])**2
        idx=diff.argmin(axis=2)
        recon=np.take_along_axis(p,idx,axis=1)
        err=((blocks-recon)**2).sum(axis=1)
        choice=err<best_err
        best_err[choice]=err[choice];best_recon[choice]=recon[choice]
        bitfields=np.bitwise_or.reduce(idx.astype(np.uint64)<<idxs,axis=1)
        for k,arr in enumerate((e0,e1,*[(bitfields>>(8*j))&255 for j in range(6)])):best_bytes[choice,k]=arr[choice]
    return best_bytes,best_recon

def convert(b):
    assert b[:4]==b'DDS '
    h=list(struct.unpack_from('<31I',b,4))
    assert h[0]==124 and h[18]==32 and h[19]==65 and h[20]==0 and h[21:26]==[16,255,0,0,65280],h
    height,width,mips=h[2],h[3],h[6]
    assert width>0 and height>0 and mips>0
    offset=128;output=[];err=0;num=0;maxerr=0
    for j in range(mips):
        w=max(1,width>>j);y=max(1,height>>j);size=w*y*2
        raw=np.frombuffer(b[offset:offset+size],np.uint8).reshape(y,w,2)
        offset+=size
        padded=np.pad(raw,((0,(-y)%4),(0,(-w)%4),(0,0)),mode='edge')
        blocks=padded.reshape(padded.shape[0]//4,4,padded.shape[1]//4,4,2).transpose(0,2,1,3,4).reshape(-1,16,2)
        parts=[];recons=[]
        for k in range(2):
            p,r=bc4(blocks[:,:,k]);parts.append(p);recons.append(r)
        reconstructed=np.stack(recons,axis=2).reshape(padded.shape[0]//4,padded.shape[1]//4,4,4,2).transpose(0,2,1,3,4).reshape(padded.shape)[:y,:w]
        d=raw.astype(np.int32)-reconstructed
        err+=int((d*d).sum());num+=d.size;maxerr=max(maxerr,int(np.abs(d).max()))
        output.append(np.concatenate(parts,axis=1).tobytes())
    assert len(b)-offset in (0,2),(len(b),offset)
    h[1]=(h[1]&~8)|0x80000;h[4]=len(output[0])
    h[19]=4;h[20]=int.from_bytes(b'ATI2','little');h[21:26]=[0]*5
    result=b'DDS '+struct.pack('<31I',*h)+b''.join(output)
    assert len(result)==128+sum(16*((max(1,width>>i)+3)//4)*((max(1,height>>i)+3)//4) for i in range(mips))
    print(f'{width}x{height}, mips={mips}, BC5 RMSE={np.sqrt(err/num):.3f}/255, max={maxerr}/255')
    return result
if __name__=='__main__':
    import sys
    p,q=map(Path,sys.argv[1:3]);q.parent.mkdir(parents=True,exist_ok=True);q.write_bytes(convert(p.read_bytes()))
