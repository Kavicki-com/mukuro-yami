"""Pintura anime do cru.exr do monta.py: cor da peça, sombra de borda dura, traço fino. Sai na metade do tamanho.
Uso: python pinta.py <cru.exr> <saida.png> <cores.json>"""
import sys,json,numpy as np,OpenImageIO as oi
i=oi.ImageInput.open(sys.argv[1]); nomes=[];partes=[];k=0
while i.seek_subimage(k,0): sp=i.spec(); nomes+=list(sp.channelnames); partes.append(i.read_image(k,0,0,sp.nchannels,'float')); k+=1
i.close(); a=np.concatenate(partes,-1); C=json.load(open(sys.argv[3],encoding='utf8'))
def ch(n,cs): return np.stack([a[:,:,next(k for k,c in enumerate(nomes) if n in c and c.endswith('.'+x))] for x in cs],-1)
luz=ch('Combined','RGB').mean(-1); al=ch('Combined','A')[...,0]; nr=ch('Normal','XYZ'); z=next(a[:,:,k] for k,c in enumerate(nomes) if 'Depth' in c); cor=ch('cor','RGB'); mid=next(a[:,:,k] for k,c in enumerate(nomes) if '.mid.' in c or c.startswith('mid'))
cob=al.clip(1e-3); luz=luz/cob; cor=cor/cob[...,None]; idd=np.round(mid/cob).astype(int); M=al>=.5; idd[~M]=0; z=np.where(M,z,20); H,W=al.shape; R=H/1000
mist=(np.abs(mid/cob-np.round(mid/cob))>.03)&M
for _ in range(3):
    for s in((0,1),(0,-1),(1,0),(-1,0)):
        b=mist&~np.roll(mist,s,(0,1))&(np.roll(idd,s,(0,1))>0); idd=np.where(b,np.roll(idd,s,(0,1)),idd); cor=np.where(b[...,None],np.roll(cor,s,(0,1)),cor); mist=mist&~b
def borra(x,s):
    s=max(.6,s); k=int(s*3)|1; k=max(k,3); q=np.exp(-.5*((np.arange(k)-k//2)/s)**2); q/=q.sum()
    for ax in(0,1): x=np.apply_along_axis(lambda v:np.convolve(np.pad(v,k//2,'edge'),q,'valid'),ax,x)
    return x
def linha(d,l): return np.clip(1.5-np.abs(d)/l,0,1)
srgb=lambda x:np.where(x<=.0031308,12.92*x,1.055*np.clip(x,1e-9,None)**(1/2.4)-.055)*255
ID=dict(pele=1,rosto=2,traco=3,cabelo=4,quimono=5,obi=6,sapato=7,calca=8,vermelho=9,palha=10,cachecol=11,lamina=12,bainha=13,ouro=14,cabo=15,camisa=16,corda=17); TEX={1,2,3,4,5,7}|set(C.get('tex',[]))
out=np.zeros((H,W,3)); som=np.zeros((H,W,3)); c8=srgb(cor.clip(0,1)); U,T_=cor[...,0],cor[...,1]
for n,v in C['cores'].items():
    q=idd==ID[n]
    if not q.any(): continue
    base=np.array(v[0],float) if v[0] else None; sb=np.array(v[1],float)
    if ID[n] in TEX:
        if base is None: out[q]=c8[q]; som[q]=c8[q]*sb/255
        else: l=c8[q].mean(-1); f=((l/np.median(l))**(C.get('fio',1.7) if ID[n]==5 else 1)).clip(.5,1.15)[:,None]; out[q]=base*f; som[q]=sb*f
    else: out[q]=base; som[q]=sb
n=np.zeros((H,W,3))
for k in np.unique(idd[M]):
    q=(idd==k)&M; s={1:4,2:5,4:3,5:4,8:3.2}.get(int(k),2.5)*R; b=borra(q*1.,s).clip(1e-3); n[q]=np.stack([borra(np.where(q,nr[...,c],0),s)/b for c in range(3)],-1)[q]
n/=np.linalg.norm(n,axis=-1,keepdims=True).clip(1e-6)
lz=borra(np.where(M,luz,0),1.6*R)/borra(M*1.,1.6*R).clip(.05); lz/=np.percentile(lz[M],92); sh=np.clip((C.get('corte',.52)-lz)*11+.5,0,1); sh[idd==3]=np.clip((.40-lz[idd==3])*11+.5,0,1)
if 'rosto_luz' in C: q=idd==2; sh[q]=np.clip((C['rosto_luz']-lz[q])*11+.5,0,1)
O=out*(1-sh[...,None])+som*sh[...,None]; tinta=np.zeros((H,W))
if 'bochecha' in C:      # rosado embaixo de cada olho
    q=(idd==3)&(c8.mean(-1)<95); ys,xs=np.nonzero(q); m=np.median(ys); s=np.abs(ys-m)<.03*H; xs=xs[s]; g,c_=np.histogram(xs,bins=np.arange(xs.min(),xs.max()+2)); vao=np.nonzero(g==0)[0]; cortes=[xs.min()]+([int(c_[vao[len(vao)//2]])] if len(vao) else [])+[xs.max()+1]
    yy,xx=np.mgrid[:H,:W]
    for a_,b_ in zip(cortes[:-1],cortes[1:]):
        w_=max(b_-a_,.02*H); k=np.exp(-(((xx-(a_+b_)/2+.10*w_)/(.42*w_))**2+((yy-m-.050*H)/(.017*H))**2)**1.5)*.55*(idd==2); O=O*(1-k[...,None])+np.array(C['bochecha'])*k[...,None]
q=idd==ID['calca']; t=(U*12)%1; tinta=np.maximum(tinta,np.where(q&(T_>.10),linha(np.minimum(t,1-t),.05)*.75,0)); O[q&(t>.5)]*=.88
q=q&(T_>.62); O[q]=O[q]*(1-((T_[q]-.62)/.38*.40)[:,None])+np.array(C.get('barra',[70,82,104]))*((T_[q]-.62)/.38*.40)[:,None]
q=idd==ID['palha']; f=(T_*7)%1; t=(U*46+np.floor(T_*7)*.37)%1; tinta=np.maximum(tinta,np.where(q,np.maximum(linha(np.minimum(f,1-f),.035)*.7,linha(np.minimum(t,1-t),.07)*.28),0)); O[q&(f>.74)]*=.88
q=idd==ID['cabo']; t=np.minimum(np.abs((U*2+T_*6)%1-.5),np.abs((U*2-T_*6)%1-.5)); O[q&(t<.13)]=(205,200,190)
q=idd==ID['obi']; t=(T_*3+.05*np.sin(U*40))%1; tinta=np.maximum(tinta,np.where(q&(T_>0),linha(np.minimum(t,1-t),.05)*.5,0))
def salto(x):
    r=np.zeros((H,W))
    for ax in(0,1): d=np.abs(np.diff(x,axis=ax)); r=np.maximum(r,np.pad(d,[(0,1) if k==ax else(0,0) for k in(0,1)]))
    return r
grp=np.where(idd==3,2,idd); ids=(salto(np.where(M,grp,0).astype(float))>0)*1.; e=C.get('escala',1.)
lp=np.abs(4*z-np.roll(z,1,0)-np.roll(z,-1,0)-np.roll(z,1,1)-np.roll(z,-1,1)); prof=(lp>np.where(idd==4,.022,np.where(np.isin(idd,[2,3]),.05,.018))*e)*1.
nb=np.stack([borra(np.where(M,nr[...,k],0),1.4*R) for k in range(3)],-1); dn=sum(salto(nb[...,k])**2 for k in range(3))**.5; vinco=np.clip((dn*R-.11)/.10,0,1)*np.isin(idd,[5,8,11,6])
gr=C.get('traco',1.05)*R; t=np.maximum.reduce([np.clip(borra(np.maximum(ids,prof),gr)*2.6-.25,0,1),np.clip(borra(vinco,.6*R)*1.1,0,.75),tinta])*M
lc=O*.28+np.array([14,10,24])*.72; lc=np.where((idd==4)[...,None],O*.50,lc); O=O*(1-t[...,None])+lc*t[...,None]
f=np.clip(borra(M*1.,1.4*R)*3-.3,0,1); A_=np.maximum(M*1.,f); O=np.where(M[...,None],O,np.array([20,14,30]))
meia=lambda x:(lambda x:(x[0::2,0::2]+x[1::2,0::2]+x[0::2,1::2]+x[1::2,1::2])/4)(x[:H//2*2,:W//2*2]); am=meia(A_[...,None]); om=meia(O*A_[...,None])/am.clip(1e-3); r=np.concatenate([om.clip(0,255),am*255],-1).astype(np.uint8)
w=oi.ImageOutput.create(sys.argv[2]); s=oi.ImageSpec(r.shape[1],r.shape[0],4,'uint8'); s.attribute('oiio:UnassociatedAlpha',1); w.open(sys.argv[2],s); w.write_image(np.ascontiguousarray(r)); w.close()
