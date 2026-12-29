"""Referências do lote 2: a folha atual de andar (w), golpe (a) e queda (d) de cada mob, em ordem, sobre cinza.
python refs_lote2.py <pasta de saída>"""
import sys,re,numpy as np,OpenImageIO as oi
O=sys.argv[1]; G='C:/Users/aluga.com/Documents/mukuro-yami/godot/'
M=dict(capanga=('NCw','NCa','NCd',6),lanceiro=('NLw','NLa','NLd',6),samurai=('NSw','NSa','NSd',6),veterano=('NVw','NVa','NVd',6),arqueiro=('NQw','NQa','NQd',6),brutamontes=('NBw','NBa','NBd',6),
rikishi=('NKw','NKa','NKd',9),carregador=('Mcarw','Mcara','Mcard',9),genin=('Mgenw','Mgena','Mgend',9),kunoichi=('Mkunw','Mkuna','Mkund',9),rato=('Mratw','Mrata','Mratd',9),gancho=('Mganw','Mgana','Mgand',9),
discipulo=('Mdisw','Mdisa','Mdisd',9),naginata=('Mnagw','Mnaga','Mnagd',9),monge=('Mmonw','Mmona','Mmond',9),sombra=('Msomw','Msoma','Msomd',9),fantasma=('NGw','NGa','NGd',6),
mini_vila=('Mkusw','Mkusa','Mkusd',9),mini_ponte=('Msohw','Msoha','Msohd',9),mini_osaka=('Mbruw','Mbrua','Mbrud',9),mini_iwakuni=('Mvetw','Mveta','Mvetd',9),mini_miyajima=('Mfanw','Mfana','Mfand',9),
oiwa=('NOw','NOa','NOd',9),kagero=('NNw','NNa','NNd',9),mukade=('NAw','NAa','NAd',9),ryuga=('NRw','NRa','NRd',9),yomikage=('NYw','NYa','NYd',9))
src=open(G+'inimigos/quadros_inimigos.gd',encoding='utf8').read()
Q={k:(int(x),int(y),int(w),int(h),f) for k,x,y,w,h,a,f in re.findall(r'"(\w+)": \[(\d+), (\d+), (\d+), (\d+), ([\d.]+), "(\w+)"',src)}
F={}
def folha(ks,cols,gap=70):
    qs=[]
    for k in ks:
        x,y,w,h,f=Q[k]
        if f not in F:
            p=oi.ImageBuf(G+f'assets/inimigos/{f}.webp').get_pixels(oi.FLOAT); F[f]=p
        qs.append(F[f][y:y+h,x:x+w])
    W=max(q.shape[1] for q in qs)+gap; H=max(q.shape[0] for q in qs)+gap; n=-(-len(qs)//cols)
    im=np.full((H*n,W*cols,3),.62,np.float32)
    for i,q in enumerate(qs):
        h,w=q.shape[:2]; y=(i//cols+1)*H-gap//2-h; x=i%cols*W+(W-w)//2; a=q[...,3:]; im[y:y+h,x:x+w]=im[y:y+h,x:x+w]*(1-a)+q[...,:3]*a
    return im
for n,(w,a,d,k) in M.items():
    for l,p in (('andar',w),('golpe',a),('queda',d)):
        ks=[p+str(i) for i in range(12) if p+str(i) in Q]
        if not ks: print('SEM',n,l); continue
        im=folha(ks,3 if len(ks) in(6,9) else 4); s=max(1,1500/im.shape[1]); b=oi.ImageBuf(im)
        b=oi.ImageBufAlgo.resize(b,roi=oi.ROI(0,round(im.shape[1]*s),0,round(im.shape[0]*s),0,1,0,3)); b.write(f"{O}/{n}_{l}.png",oi.UINT8); print(n,l,len(ks),end=" | ")
