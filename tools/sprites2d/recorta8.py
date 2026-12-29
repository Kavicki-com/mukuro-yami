"""Recorta uma folha 2x4 do Gemini (fundo magenta ou verde) em 8 PNGs: python recorta8.py folha saida_prefixo [semverde]
Cada pedaço solto (espada no chão, chama) vai para a casa da grade onde está. Imprime: i largura altura base da linha."""
import sys,numpy as np,OpenImageIO as oi
f,out=sys.argv[1:3]
im=oi.ImageBuf(f).get_pixels(oi.FLOAT)[:,:,:3]; H,W=im.shape[:2]
bg=np.median(np.concatenate([im[:12].reshape(-1,3),im[-12:].reshape(-1,3)]),0); verde=bg[1]>max(bg[0],bg[2])
cr=(lambda q:q[...,1]-np.maximum(q[...,0],q[...,2])) if verde else (lambda q:np.minimum(q[...,0],q[...,2])-q[...,1])
a=1-np.clip((cr(im)/cr(bg)-.22)/(.86-.22),0,1); a[a<.06]=0; a[a>.94]=1
fg=np.clip(np.where(a[...,None]>0,(im-(1-a[...,None])*bg)/np.maximum(a[...,None],.05),0),0,1)
sp=np.maximum(cr(fg)-(.02 if verde else .06),0)
for k in((1,) if verde else (0,2)): fg[...,k]-=np.where(a<1,sp,sp*.6)
if 'semverde' in sys.argv: fg[...,1]=np.minimum(fg[...,1],np.maximum(fg[...,0],fg[...,2])*1.0)
s=a>.3; par=[]
def ach(x):
    while par[x]!=x: par[x]=par[par[x]]; x=par[x]
    return x
rot=np.full((H,W),-1); ant=[]
for y in range(H):
    d=np.flatnonzero(np.diff(np.r_[0,s[y].astype(int),0])); at=[]
    for i,j in zip(d[::2],d[1::2]):
        k=len(par); par.append(k); rot[y,i:j]=k; at.append((i,j,k))
        for p,q,r in ant:
            if p<=j and q>=i: par[ach(r)]=ach(k)
    ant=at
R=np.array([ach(i) for i in range(len(par))]); L=np.where(rot>=0,R[rot],-1)
yy,xx=np.nonzero(L>=0); lab=L[yy,xx]; ids,inv,n=np.unique(lab,return_inverse=True,return_counts=True)
cx=np.bincount(inv,xx)/n; cy=np.bincount(inv,yy)/n; x0=np.full(len(ids),W); x1=np.zeros(len(ids),int); np.minimum.at(x0,inv,xx); np.maximum.at(x1,inv,xx)
# casa: os 8 corpos mandam; pedaço solto vai para o corpo da mesma linha mais perto, senão para a casa da grade
C=(np.minimum(cy//(H/2),1)*4+np.minimum(cx//(W/4),3)).astype(int); gr=np.flatnonzero(n>2500)
for k in range(len(ids)):
    if n[k]<=2500:
        v=[(max(x0[g]-cx[k],cx[k]-x1[g],0),g) for g in gr if cy[g]//(H/2)==cy[k]//(H/2)]
        if v and min(v)[0]<W/16: C[k]=C[min(v)[1]]
M=np.full((H,W),-1); ok=n>40; M[yy,xx]=np.where(ok[inv],C[inv],-1)
# halo de 3 px: mantém a borda suave
for _ in range(3):
    for ax,dd in((0,1),(0,-1),(1,1),(1,-1)): r=np.roll(M,dd,ax); M=np.where((M<0)&(r>=0),r,M)
q=[]
for i in range(8):
    A=a*(M==i); ys=np.flatnonzero((A>.3).sum(1)>1); xs=np.flatnonzero((A>.3).sum(0)>1); q.append((A,max(ys[0]-2,0),ys[-1]+3,max(xs[0]-2,0),xs[-1]+3))
for i,(A,y0,y1,xa,xb) in enumerate(q):
    p=np.dstack([fg,A])[y0:y1,xa:xb].astype(np.float32); o=oi.ImageBuf(oi.ImageSpec(p.shape[1],p.shape[0],4,oi.UINT8)); o.set_pixels(oi.ROI(),np.ascontiguousarray(p)); o.write(f'{out}{i}.png')
    print(i,xb-xa,y1-y0,y1,'largo!' if xb-xa>W*.27 else '')
