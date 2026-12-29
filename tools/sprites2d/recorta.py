"""Recorta uma folha do Gemini de fundo magenta: python recorta.py folha saida_prefixo N -> PNGs sem fundo, na mesma linha de chão"""
import sys,numpy as np,OpenImageIO as oi
f,out,N=sys.argv[1],sys.argv[2],int(sys.argv[3])
im=oi.ImageBuf(f).get_pixels(oi.FLOAT)[:,:,:3]; H,W=im.shape[:2]
bg=np.median(np.concatenate([im[:12].reshape(-1,3),im[-12:].reshape(-1,3)]),0); verde=bg[1]>max(bg[0],bg[2]); cr=(lambda q:q[...,1]-np.maximum(q[...,0],q[...,2])) if verde else (lambda q:np.minimum(q[...,0],q[...,2])-q[...,1]); m=cr(im); mb=cr(bg)
a=1-np.clip((m/mb-.22)/(.86-.22),0,1); a[a<.06]=0; a[a>.94]=1
fg=np.where(a[...,None]>0,(im-(1-a[...,None])*bg)/np.maximum(a[...,None],.05),0); fg=np.clip(fg,0,1)
sp=np.maximum(cr(fg)-(.02 if verde else .06),0); borda=(a<1); 
for k in((1,) if verde else (0,2)): fg[...,k]-=np.where(borda,sp,sp*.6)
if len(sys.argv)>4:
    # 'costura': folha de N desenhos igualmente espaçados que se encostam; corta pelo caminho mais vazio entre vizinhos
    L=np.zeros((H,W),int); xs=np.flatnonzero((a>.5).sum(0)>4); X0,X1=xs[0],xs[-1]; p=(X1-X0)/N; ant=np.zeros(H,int)
    for i in range(1,N):
        c=X0+p*i; lo,hi=int(max(0,c-p*.42)),int(min(W,c+p*.42)); C=a[:,lo:hi]*50+np.abs(np.arange(lo,hi)-c)/p*.02+.001; D=C.copy(); V=np.zeros(C.shape,int); k=6
        for y in range(1,H):
            pad=np.pad(D[y-1],k,constant_values=1e9); w=np.stack([pad[j:j+C.shape[1]]+abs(j-k)*.002 for j in range(2*k+1)]); V[y]=w.argmin(0)-k; D[y]+=w.min(0)
        x=int(D[-1].argmin())
        for y in range(H-1,-1,-1): L[y,lo+x:]=i; x=min(max(x+V[y,x],0),C.shape[1]-1)
    gr=list(range(N)); print('costura',W,H)
else:
    # grupos ligados, por união de trechos de linha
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
    R=np.array([ach(i) for i in range(len(par))]); L=np.where(rot>=0,R[rot],-1); ids,n=np.unique(L[L>=0],return_counts=True)
    gr=ids[np.argsort(-n)[:N]]; cx={g:np.flatnonzero((L==g).any(0)).mean() for g in gr}; cy={g:np.flatnonzero((L==g).any(1)).max() for g in gr}; gr=sorted(gr,key=lambda g:(round(cy[g]/(H*.5)),cx[g]))
    print('grupos',sorted(n)[::-1][:N+3],'folha',W,H)
for i,g in enumerate(gr):
    M=L==g
    # pedacinhos soltos vão para o grupo mais perto; halo de 2 px mantém a borda suave
    for _ in range(0 if len(sys.argv)>4 else 3): M=M|np.roll(M,1,0)|np.roll(M,-1,0)|np.roll(M,1,1)|np.roll(M,-1,1)
    A=a*M; ys,xs=np.flatnonzero((A>.3).sum(1)>1),np.flatnonzero((A>.3).sum(0)>1); y0,y1,x0,x1=ys[0]-2,ys[-1]+3,xs[0]-2,xs[-1]+3; y0=max(y0,0);x0=max(x0,0)
    q=np.dstack([fg,A])[y0:y1,x0:x1].astype(np.float32); o=oi.ImageBuf(oi.ImageSpec(q.shape[1],q.shape[0],4,oi.UINT8)); o.set_pixels(oi.ROI(),np.ascontiguousarray(q)); o.write(f'{out}{i}.png'); print(i,'x',x0,x1,'y',y0,y1,'alt',y1-y0)
