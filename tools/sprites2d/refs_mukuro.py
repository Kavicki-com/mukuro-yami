"""Referências do Mukuro e da Hotaru: os quadros atuais de cada movimento, em ordem, sobre cinza.
python refs_mukuro.py <pasta de saída>"""
import sys,re,numpy as np,OpenImageIO as oi
O=sys.argv[1]; G='C:/Users/aluga.com/Documents/mukuro-yami/godot/'
for quem,pre in (('mukuro',['NMb','NMa','Mc','NMj','NMd','NMair','NMpar','NMcro','NMh','NMp']),('hotaru',['NHf','NHvan','NHscr','NHhit','NHhap'])):
    src=open(G+f'personagens/{quem}.gd',encoding='utf8').read()
    Q={k:(float(x),float(w),float(h)) for k,x,w,h in re.findall(r'"(\w+?\d+)": \[([\d.]+), ([\d.]+), ([\d.]+), [-\d.]+',src)}
    for p in pre:
        ks=[p+str(i) for i in range(12) if p+str(i) in Q]
        if not ks: print('SEM',p); continue
        a=oi.ImageBuf(G+f'assets/{quem}/at_{p}.webp').get_pixels(oi.FLOAT)
        qs=[a[:int(Q[k][2]),int(Q[k][0]):int(Q[k][0]+Q[k][1])] for k in ks]; c=3 if len(qs)%3==0 else 4 if len(qs)>3 else len(qs)
        W=max(q.shape[1] for q in qs)+70; H=max(q.shape[0] for q in qs)+70; n=-(-len(qs)//c); im=np.full((H*n,W*c,3),.62,np.float32)
        for i,q in enumerate(qs):
            h,w=q.shape[:2]; y=(i//c+1)*H-35-h; x=i%c*W+(W-w)//2; al=q[...,3:]; im[y:y+h,x:x+w]=im[y:y+h,x:x+w]*(1-al)+q[...,:3]*al
        b=oi.ImageBuf(im); s=1500/im.shape[1]; b=oi.ImageBufAlgo.resize(b,roi=oi.ROI(0,1500,0,round(im.shape[0]*s),0,1,0,3)); b.write(f'{O}/{p}.png',oi.UINT8); print(p,len(ks),end=' | ')
