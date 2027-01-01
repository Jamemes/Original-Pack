"""Extend the supplied classic DINEngschrift bitmap atlases with Russian glyphs.
Usage: python build_cyrillic.py PATH_TO_FONTS OUTPUT_DIR [--preview image.png]
Requires Pillow, numpy, scipy. Original DXT5 blocks and glyph records remain exact.
No external typeface, no replacement of the Latin shapes.
"""
from pathlib import Path
import argparse, struct, io
from collections import defaultdict
import numpy as np
from PIL import Image
from scipy.optimize import nnls
from scipy.signal import correlate2d

LETTERS="АБВГДЕЁЖЗИЙКЛМНОПРСТУФХЦЧШЩЪЫЬЭЮЯабвгдеёжзийклмнопрстуфхцчшщъыьэюя"
ALIASES=dict(zip("АВЕЁЗКМНОРСТХаеёорсух","ABEË3KMHOPCTXaeëopcyx"))
assert len(ALIASES)==21
F='font_small_noshadow'
S='font_small_shadow'
def parse_font(raw):
    head=list(struct.unpack_from('<23I',raw))
    n,_,off=head[:3]
    assert off==92 and head[5]==n and head[6]==n and head[19:21]==[256,256]
    records=[struct.unpack_from('<BBBBbbHH',raw,off+i*10) for i in range(n)]
    mapping=dict(struct.iter_unpack('<II',raw[head[7]:head[7]+8*n]))
    assert len(mapping)==n and set(mapping.values())==set(range(n))
    kern=list(struct.iter_unpack('<III',raw[head[13]:head[13]+12*head[11]]))
    assert head[17]==head[13]+12*head[11]
    return head,records,mapping,kern,raw[head[17]:]
def font_bytes(h,records,mapping,kern,tail):
    n=len(records); data=bytearray(92)
    for r in records: data.extend(struct.pack('<BBBBbbHH',*r))
    while len(data)%4:data.append(0)
    offmap=len(data)
    for c,i in sorted(mapping.items()):data.extend(struct.pack('<II',c,i))
    offkern=len(data)
    for r in sorted(kern):data.extend(struct.pack('<III',*r))
    offname=len(data);data.extend(tail)
    h=h.copy()
    h[0]=h[1]=h[5]=h[6]=n;h[7]=offmap
    h[11]=h[12]=len(kern);h[13]=offkern;h[17]=offname
    struct.pack_into('<23I',data,0,*h)
    return bytes(data)

def font_x64(raw):
    # Confirmed Diesel 3 layout described in the open-source
    # perry519/pd2-x64-converter font.rs: 168-byte header, 12-byte
    # glyphs (two padding bytes), native 64-bit section offsets.
    h,records,mapping,kern,tail=parse_font(raw)
    n=len(records);glyphs=bytearray()
    for page,w,hh,advance,ox,oy,x,y in records:
        glyphs.extend(struct.pack('<BBBBBbbBHH',page,0x0f,w,hh,advance,ox,oy,0xcc,x,y))
    assert len(glyphs)==n*12
    codes=b''.join(struct.pack('<II',c,i) for c,i in sorted(mapping.items()))
    kbytes=b''.join(struct.pack('<III',*r) for r in kern)
    glyph_off=168;code_off=glyph_off+len(glyphs);kern_off=code_off+len(codes);tail_off=kern_off+len(kbytes)
    native_header=struct.pack('<18Q',n,n,glyph_off,0,0,n,n,code_off,0,1,0,len(kern),len(kern),kern_off if kern else 0,0,1,0,tail_off)
    out=native_header+raw[72:92]+bytes(4)+glyphs+codes+kbytes+tail
    assert len(native_header)==144 and len(out)==tail_off+len(tail)
    # Independent unpack of all native sections: exact glyph metrics and
    # Unicode mapping from the legacy representation must survive.
    nh=struct.unpack_from('<18Q',out)
    assert nh[2]==168 and nh[7]==168+n*12 and nh[17]==tail_off and out.endswith(b'zS07')
    actual=[]
    for i in range(n):
        page,pad,w,hh,adv,ox,oy,pad2,x,y=struct.unpack_from('<BBBBBbbBHH',out,168+12*i)
        assert pad==0x0f and pad2==0xcc
        actual.append((page,w,hh,adv,ox,oy,x,y))
    assert actual==records
    assert dict(struct.iter_unpack('<II',out[code_off:kern_off]))==mapping
    assert list(struct.iter_unpack('<III',out[kern_off:tail_off]))==kern
    return out

def main():
    ap=argparse.ArgumentParser(__doc__);ap.add_argument('fonts',type=Path)
    ap.add_argument('out',type=Path);ap.add_argument('--preview',type=Path)
    args=ap.parse_args();args.out.mkdir(parents=True,exist_ok=True)
    raw=(args.fonts/(F+'.font')).read_bytes()
    assert raw==(args.fonts/(S+'.font')).read_bytes()
    h,records,mapping,kern,tail=parse_font(raw)
    orig_count=len(records);old_records=records[:];old_mapping=mapping.copy()
    source={n:Image.open(args.fonts/(n+'.texture')).convert('RGBA') for n in (F,S)}
    alpha=np.array(source[F])[:,:,3]
    shadow=np.array(source[S])[:,:,3]
    def mask(c):
        _,w,hh,_,_,_,x,y=old_records[old_mapping[ord(c)]]
        a=alpha[y:y+hh,x:x+w].copy()
        a[a<18]=0
        ys,xs=np.where(a>0)
        return a[ys.min():ys.max()+1,xs.min():xs.max()+1]
    def resize(a,w,hh):
        if (a.shape[1],a.shape[0])==(w,hh):return a.copy()
        return np.array(Image.fromarray(a).resize((w,hh),Image.Resampling.BILINEAR))
    def paste(dst,a,x,y):
        assert x>=0 and y>=0 and y+a.shape[0]<=dst.shape[0] and x+a.shape[1]<=dst.shape[1],(dst.shape,a.shape,x,y)
        dst[y:y+a.shape[0],x:x+a.shape[1]]=np.maximum(dst[y:y+a.shape[0],x:x+a.shape[1]],a)
    def canvas(w,hh):return np.zeros((hh,w),dtype=np.uint8)
    # Re-use DIN's original H/I/E stem and bar pixel profiles throughout.
    base=mask('H')
    stem_src=base[:5,:2]
    right_src=base[:5,-2:]
    bar_src=base[5:7,2:4]
    def stem(hh,right=False):
        src=right_src if right else stem_src
        return np.tile(src[2:3,:],(hh,1))
    def bar(w):
        return np.tile(bar_src[:,0:1],(1,w))
    def straight(w,hh,stems,top=False,bottom=False,mid=False):
        a=canvas(w,hh)
        for x in stems:paste(a,stem(hh,x==w-2),x,0)
        for flag,y in [(top,0),(bottom,hh-2),(mid,(hh-2)//2)]:
            if flag:paste(a,bar(w),0,y)
        return a
    caps={}
    def put(c,a,top=4):
        caps[c]=(a,top)
    # Whole Latin glyphs are used as exact aliases, or as transformed
    # building blocks rather than vector-redrawing unrelated outlines.
    # A reversed P is the soft/lower bowl; use its original stem/curve.
    soft=np.flipud(resize(mask('P'),6,13))
    # flipping P's vertical image retains its left stem and bottom bowl.
    put('Ь',soft)
    a=canvas(7,13);paste(a,soft,1,0);paste(a,bar(7)[:,:3],0,0);put('Ъ',a)
    a=canvas(10,13);paste(a,soft,0,0);paste(a,stem(13,True),8,0);put('Ы',a)
    a=soft.copy();paste(a,bar(6),0,0);put('Б',a)
    put('Г',straight(5,13,[0],top=True))
    put('П',straight(6,13,[0,4],top=True))
    # DIN lower bowl stems and original A diagonal, cut from its left arm.
    A=resize(mask('A'),8,13)
    leg=A[:,:5].copy()
    # Remove the A crossbar and the right arm; preserve its antialiased left edge.
    for y in range(13):
        nz=np.flatnonzero(leg[y]>=18)
        if len(nz):
            first=nz[0];leg[y,first+3:]=0
    a=canvas(7,13);paste(a,leg,0,0);paste(a,stem(13,True),5,0);paste(a,bar(4),3,0);put('Л',a)
    a=canvas(9,15);paste(a,caps['Л'][0],1,0);paste(a,bar(9),0,11);paste(a,stem(2),0,13);paste(a,stem(2,True),7,13);put('Д',a)
    put('И',np.fliplr(resize(mask('N'),6,13)).copy())
    # Breve: actual curved bottom from Latin U reduced to a narrow accent.
    breve=resize(mask('U')[-4:,:],4,3)
    a=canvas(6,17);paste(a,caps['И'][0],0,4);paste(a,breve,1,0);put('Й',a,0)
    K=resize(mask('K'),8,13)
    arm=K[:,2:].copy()
    a=canvas(12,13);paste(a,np.fliplr(arm),0,0);paste(a,arm,6,0);paste(a,stem(13),5,0);put('Ж',a)
    # Distinctive У: stretch source y along height; its diagonal tail
    # comes from the Latin lowercase, not a simplistic capital Y alias.
    put('У',resize(mask('y'),7,13))
    a=canvas(8,13);paste(a,resize(mask('O'),8,10),0,1);paste(a,stem(13),3,0);put('Ф',a)
    a=straight(6,13,[0,4],bottom=True);b=canvas(7,15);paste(b,a,0,0);paste(b,stem(3,True),5,12);put('Ц',b)
    a=canvas(6,13);paste(a,stem(13,True),4,0);paste(a,stem(6),0,0);paste(a,bar(6),0,5);put('Ч',a)
    put('Ш',straight(10,13,[0,4,8],bottom=True))
    a=canvas(11,15);paste(a,caps['Ш'][0],0,0);paste(a,stem(3,True),9,12);put('Щ',a)
    a=np.fliplr(resize(mask('C'),6,13)).copy();paste(a,bar(4),2,5);put('Э',a)
    a=canvas(11,13);paste(a,stem(13),0,0);paste(a,resize(mask('O'),6,13),5,0);paste(a,bar(5),0,5);put('Ю',a)
    put('Я',np.fliplr(resize(mask('R'),7,13)).copy())
    # Lowercase Cyrillic is x-height, with original ascender/descender
    # proportions. Keep actual Latin lowercase bowls when available.
    lowers={}
    def low(c,a,top=8):lowers[c]=(a,top)
    for c in 'вгжзиклмнптчшъыьэюя':
        if c.upper() in caps:a=caps[c.upper()][0]
        else:
            alias=ALIASES.get(c.upper())
            a=mask(alias) if alias else mask('3')
        low(c,resize(a,max(3,round(a.shape[1]*.84)),9))
    low('б',resize(mask('6'),5,13),4)
    lo_d=canvas(8,11);paste(lo_d,resize(caps['Л'][0],6,9),1,0);paste(lo_d,bar(8),0,7);paste(lo_d,stem(2),0,9);paste(lo_d,stem(2,True),6,9);low('д',lo_d)
    lo_i=lowers['и'][0];a=canvas(lo_i.shape[1],13);paste(a,lo_i,0,4);paste(a,resize(breve,3,3),(a.shape[1]-3)//2,0);low('й',a,4)
    a=canvas(7,17);paste(a,resize(mask('o'),7,9),0,4);paste(a,stem(17),3,0);low('ф',a,4)
    a=canvas(6,11);paste(a,straight(5,9,[0,3],bottom=True),0,0);paste(a,stem(3,True),4,8);low('ц',a)
    a=canvas(9,11);paste(a,straight(8,9,[0,3,6],bottom=True),0,0);paste(a,stem(3,True),7,8);low('щ',a)
    # The simple native-like squared stems of lower п/н/ш.
    low('п',straight(5,9,[0,3],top=True))
    low('н',straight(5,9,[0,3],mid=True))
    low('ш',straight(8,9,[0,3,6],bottom=True))
    # Lower letters with bowl/vertical strokes from the corresponding cap.
    custom={**caps,**lowers}
    assert set(LETTERS)==set(ALIASES)|set(custom),(set(LETTERS)-set(ALIASES)-set(custom))
    # Fit the original shadow by solving a non-negative sampled kernel
    # from the two real DXT5 atlases, versus making a generic outline.
    X=[];Y=[]
    offsets=[(dy,dx) for dy in range(-3,4) for dx in range(-3,4)]
    for c in 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789':
        _,w,hh,_,_,_,x,y=old_records[old_mapping[ord(c)]]
        a=alpha[y:y+hh,x:x+w]/255.0; s=shadow[y:y+hh,x:x+w]/255.0
        pad=np.pad(a,3)
        # Exclude opaque pixels; shadow behind those cannot be measured.
        valid=a<.8
        X.append(np.stack([pad[3-dy:3-dy+hh,3-dx:3-dx+w][valid] for dy,dx in offsets],axis=-1))
        Y.append(np.maximum(0,(s-a)/(1-a+1e-6))[valid])
    kernel=nnls(np.concatenate(X),np.concatenate(Y))[0].reshape(7,7)
    print('source shadow kernel',kernel.round(3),'sum',kernel.sum())
    def shadow_render(a):
        a=a.astype(float)/255
        # Correlation with flipped kernel reproduces directional shadow.
        behind=np.clip(correlate2d(a,kernel[::-1,::-1],mode='same'),0,1)
        combined=a+(1-a)*behind
        rgb=np.divide(a,combined,out=np.zeros_like(a),where=combined>1e-7)
        return Image.fromarray(np.round(np.stack((rgb,rgb,rgb,combined),axis=-1)*255).astype(np.uint8))
    # The supplied Latin atlas ends at y=172. Leave a complete DXT5
    # block row of padding and modify only unused lower rows.
    start_y=176
    assert max(y+hh for _,w,hh,adv,ox,oy,x,y in old_records)<=start_y
    atlases={n:im.copy() for n,im in source.items()}
    placements={}
    # Pack custom rectangles by height; original glyphs are byte exact.
    x,y,row_h=0,start_y,0
    for c,(a,top) in sorted(custom.items(),key=lambda item:(-item[1][0].shape[0],item[0])):
        if c in ALIASES:continue
        hh,w=a.shape
        pad=3;ww=w+2*pad;hhh=hh+2*pad
        if x+ww>256:x=0;y+=row_h;row_h=0
        assert y+hhh<=256,('atlas full',c,x,y,ww,hhh)
        cell=canvas(ww,hhh);paste(cell,a,pad,pad)
        white=np.full((hhh,ww,4),255,dtype=np.uint8);white[:,:,3]=cell
        atlases[F].paste(Image.fromarray(white),(x,y))
        atlases[S].paste(shadow_render(cell),(x,y))
        placements[c]=(0,ww,hhh,w+2,-2,top-3,x,y)
        x+=ww;row_h=max(row_h,hhh)
    print('custom glyphs',len(placements),'last pixel row',y+row_h)
    for c in LETTERS:
        assert ord(c) not in mapping
        mapping[ord(c)]=len(records)
        records.append(old_records[old_mapping[ord(ALIASES[c])]] if c in ALIASES else placements[c])
    assert len(records)==orig_count+66
    # Exact visual homographs get the Latin kerning pairs, including
    # mixed-script pairs. Preserve original tuples byte for byte.
    alias_unicode=defaultdict(list)
    for c,s in ALIASES.items():alias_unicode[ord(s)].append(ord(c))
    extra=set()
    for left,right,value in kern:
        for l in [left]+alias_unicode[left]:
            for r in [right]+alias_unicode[right]:
                extra.add((l,r,value))
    kern_new=list(set(kern)|extra)
    new_font=font_bytes(h,records,mapping,kern_new,tail)
    header_check,r_check,m_check,k_check,tail_check=parse_font(new_font)
    assert r_check[:orig_count]==old_records and all(m_check[k]==v for k,v in old_mapping.items()) and tail_check==tail
    assert all(ord(c) in m_check for c in LETTERS)
    native_font=font_x64(new_font)
    print('verified Diesel 3 x64 font',len(native_font),'bytes')
    for original,out in [(F,'op_u2_chat_noshadow'),(S,'op_u2_chat_shadow')]:
        (args.out/(out+'.font')).write_bytes(native_font)
        buf=io.BytesIO();atlases[original].save(buf,format='DDS',pixel_format='DXT5')
        encoded=buf.getvalue();old=(args.fonts/(original+'.texture')).read_bytes()
        assert len(encoded)==len(old)==128+256*256 and encoded[84:88]==old[84:88]==b'DXT5'
        cutoff=128+start_y//4*64*16
        merged=old[:cutoff]+encoded[cutoff:]
        p=args.out/(out+'.texture');p.write_bytes(merged)
        # On disk the original DXT5 blocks are bit-identical.
        decoded=Image.open(p).convert('RGBA')
        assert np.array_equal(np.array(decoded)[:start_y],np.array(source[original])[:start_y])
        for c in LETTERS:
            _,w,hh,_,_,_,x,y=records[mapping[ord(c)]]
            assert x+w<=256 and y+hh<=256
            assert decoded.crop((x,y,x+w,y+hh)).getchannel('A').getbbox()
        (args.out/(out+'_mf.merged_font')).write_text(
            '<merged_font>\n      <font name="fonts/'+out+'"/>\n      <font name="fonts/font_small_buttons_old_ps3" color="ffffff"/>\n</merged_font>\n')
    if args.preview:
        a=Image.open(args.out/'op_u2_chat_shadow.texture').convert('RGBA')
        def render(text,bg,y,color):
            x=10
            for ch in text:
                _,w,hh,advance,ox,oy,gx,gy=records[mapping[ord(ch)]]
                glyph=np.array(a.crop((gx,gy,gx+w,gy+hh))).copy()
                glyph[:,:,:3]=(glyph[:,:,:3].astype(float)*np.array(color)/255).astype(np.uint8)
                bg.alpha_composite(Image.fromarray(glyph),(x+ox,y+oy))
                x+=advance
        sample=Image.new('RGBA',(470,166),(79,77,64,255))
        render('ABCDEFGHIJKLMNOPQRSTUVWXYZ',sample,5,(255,255,255))
        render('АБВГДЕЁЖЗИЙКЛМНОПРСТУФХЦЧШЩЪЫЬЭЮЯ',sample,28,(255,255,255))
        render('abcdefghijklmnopqrstuvwxyz',sample,51,(255,255,255))
        render('абвгдеёжзийклмнопрстуфхцчшщъыьэюя',sample,74,(255,255,255))
        render('Дед динамо: po mete / Бежим, ребята!',sample,103,(170,255,112))
        render('James: Всё ещё здесь? READY',sample,126,(255,255,255))
        args.preview.parent.mkdir(parents=True,exist_ok=True)
        sample.resize((1410,498),Image.Resampling.NEAREST).convert('RGB').save(args.preview)
    print('verified original glyph records',orig_count,'Russian',len(LETTERS),'aliases',len(ALIASES),'kerning',len(kern_new))
if __name__=='__main__':main()
