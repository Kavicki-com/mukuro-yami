"""Pintura anime: cor limpa, sombra de borda dura, traço fino. Fotografe no dobro do tamanho; a saída sai pela metade.
Uso: python pinta_anime.py <cru.exr> <saida.png> <ficha>"""
import sys,numpy as np,OpenImageIO as oi
i=oi.ImageInput.open(sys.argv[1]); nomes=[]; partes=[]; k=0
while i.seek_subimage(k,0): sp=i.spec(); nomes+=list(sp.channelnames); partes.append(i.read_image(k,0,0,sp.nchannels,'float')); k+=1
i.close(); a=np.concatenate(partes,-1)
if '-v' in sys.argv: print(nomes)
def ch(nome,cs): return np.stack([a[:,:,next(k for k,c in enumerate(nomes) if nome in c and c.endswith('.'+x))] for x in cs],-1)
luz=ch('Combined','RGB').mean(-1); alfa=ch('Combined','A')[...,0]; nr=ch('Normal','XYZ'); 
z=next(a[:,:,k] for k,c in enumerate(nomes) if 'Depth' in c); rep=ch('rep','RGB'); 
mid=next(a[:,:,k] for k,c in enumerate(nomes) if '.mid.' in c or c.startswith('mid'))
cob=alfa.clip(1e-3); luz=luz/cob; rep=rep/cob[...,None]; idd=np.round(mid/cob).astype(int); idd[alfa<.5]=0; z=np.where(alfa<.5,20,z)
# pixel de borda mistura dois materiais: copia o do vizinho inteiro
mist=(np.abs(mid/cob-np.round(mid/cob))>.03)&(alfa>=.5)
for _ in range(3):
    for d_,e_ in((0,1),(0,-1),(1,0),(-1,0)):
        bom=mist&~np.roll(mist,(d_,e_),(0,1))&(np.roll(idd,(d_,e_),(0,1))>0)
        idd=np.where(bom,np.roll(idd,(d_,e_),(0,1)),idd); rep=np.where(bom[...,None],np.roll(rep,(d_,e_),(0,1)),rep); mist=mist&~bom
H,W=alfa.shape; R=H/1000
def borra(x,s):
    s=max(1,s); k=int(s*3)|1; g=np.exp(-.5*((np.arange(k)-k//2)/s)**2); g/=g.sum()
    for ax in (0,1): x=np.apply_along_axis(lambda v:np.convolve(np.pad(v,k//2,'edge'),g,'valid'),ax,x)
    return x

import os,json
F=json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'fichas',sys.argv[3]+'.json'),encoding='utf8'))
ORD=['pele','roupa','calca','faixa_perna','faixa_braco','vermelho','cabelo','mascara','palha','lamina','bainha','ouro','cabo','camisa','cachecol','olho']
I={k:i+1 for i,k in enumerate(ORD)}; A=F['anime']; X,Y,Z=rep[...,0],rep[...,1],rep[...,2]; M=alfa>=.5
cor=np.zeros((H,W,3)); som=np.zeros((H,W,3))
for k,(c,s_) in A['cores'].items(): cor[idd==I[k]]=c; som[idd==I[k]]=s_
def linha(d,l): return np.clip(1.5-np.abs(d)/l,0,1)
# normal alisada dentro de cada peça: a sombra vira forma grande, sem granulado
n=np.zeros((H,W,3))
for k in np.unique(idd[M]):
    g=(idd==k)&M; s={'cabelo':5,'pele':5,'roupa':4.5,'calca':3.5}.get(ORD[k-1],2.5)*R; b=borra(g*1.,s).clip(1e-3)
    n[g]=np.stack([borra(np.where(g,nr[...,c],0),s)/b for c in range(3)],-1)[g]
n/=np.linalg.norm(n,axis=-1,keepdims=True).clip(1e-6); L=np.array(A.get('luz',[.50,-.62,.60])); L=L/np.linalg.norm(L); d=(n*L).sum(-1)
lz=borra(np.where(M,luz,0),2*R)/borra(M*1.,2*R).clip(.05); lz=lz/np.percentile(lz[M],92)      # sombra projetada do render
sombra=np.maximum(np.clip((.30-d)*14+.5,0,1),np.clip((.34-lz)*12+.5,0,1)); funda=np.clip((-.22-d)*12+.5,0,1)
tinta=np.zeros((H,W))
g=idd==I['pele']; rosto=g&(Z>1.44)&(Y<.0); sombra=np.where(rosto,np.clip(np.clip((Z-(A.get('sombra_testa',1.585)-.10*np.abs(X)))*400,0,1)+np.clip((.02-d)*14,0,1),0,1),sombra); funda=np.where(g,0,funda)
out=cor*(1-sombra[...,None])+som*sombra[...,None]; out*=1-.22*funda[...,None]
if F.get('rosto')=='mukuro':
    s=X; a_=np.abs(s); r_=rosto&(Y<-.075); ez=1.5835; u=(a_-.034)/.0195; cima=ez+.0072*(1-u*u)+.004*u; baixo=ez-.0062*(1-u*u)+.004*u
    ol=r_&(np.abs(u)<1)&(Z<cima)&(Z>baixo); iris=ol&(np.abs(a_-.033)<.0078); out[ol]=(236,240,244); out[iris]=(70,150,168); out[iris&(np.abs(a_-.033)<.0034)]=(16,30,40); out[iris&(Z>ez+.0022)]=(30,72,88)
    tinta=np.maximum(tinta,np.where(r_&(np.abs(u)<1.12),linha(Z-cima,.0026),0)); tinta=np.maximum(tinta,np.where(r_&(np.abs(u)<.6),linha(Z-baixo,.0010)*.55,0))
    v=(a_-.034)/.024; tinta=np.maximum(tinta,np.where(r_&(np.abs(v)<1),linha(Z-(1.6035+.007*v),.0024*(1.1-.5*np.abs(v))),0)); tinta=np.maximum(tinta,np.where(r_&(a_<.014),linha(Z-1.5195,.0013),0))
g=idd==I['calca']
if F.get('pregas'): t=(X*F['pregas'])%1; out[g&(t<.24)]*=.80; tinta=np.maximum(tinta,np.where(g&(Z<.93),linha(np.minimum(t,1-t),.045)*.8,0))
g=(idd==I['palha'])&(Z>3); f=(Y*7)%1; t=(X*30)%1; tinta=np.maximum(tinta,np.where(g,np.maximum(linha(np.minimum(f,1-f),.028)*.65,linha(np.minimum(t,1-t),.05)*.22),0)); out[g&(((Y*7)%1)>.72)]*=.90
g=idd==I['vermelho']; t=(Y*6)%1; tinta=np.maximum(tinta,np.where(g&(Z>5.9)&(Z<6.1),linha(np.minimum(t,1-t),.07)*.7,0))
# gola do quimono
g=idd==I['roupa']; q=(1.43-Z)/.42; l1=.080-q*.170; d1=X-l1; fr=g&(Y<.02)&(Z>1.0)&(np.abs(X)<.19); out[fr&(d1>-.002)&(d1<.034)]*=.72; tinta=np.maximum(tinta,np.where(fr,linha(d1-.034,.0022)+linha(d1+.002,.0022),0).clip(0,1))
g=idd==I['cabo']; t=np.minimum(np.abs((X*7+Y*2)%1-.5),np.abs((X*7-Y*2)%1-.5)); out[g&(t<.15)]=(212,208,200)
g=idd==I['lamina']; out[g&(Y<.45)]=(246,250,255)
# brilho do cabelo e luz de recorte atrás
g=idd==I['cabelo']; rim=np.clip((-n[...,0]-.62)*9,0,1)*np.clip((n[...,2]+.35)*6,0,1); out=out+(rim*(~g)*M*.30)[...,None]*np.array(A.get('recorte',[120,170,220]))
# traço
def salto(x):
    r=np.zeros((H,W))
    for ax in (0,1): dd=np.abs(np.diff(x,axis=ax)); r=np.maximum(r,np.pad(dd,[(0,1) if k==ax else (0,0) for k in (0,1)]))
    return r
ids=(salto(np.where(M,idd,0).astype(float))>0)*1.; lp=np.abs(4*z-np.roll(z,1,0)-np.roll(z,-1,0)-np.roll(z,1,1)-np.roll(z,-1,1)); prof=(lp>np.where(idd==I['cabelo'],.03,.022))*1.
nb=np.stack([borra(np.where(M,nr[...,k],0),1.6*R) for k in range(3)],-1); dn=sum(salto(nb[...,k])**2 for k in range(3))**.5; vinco=np.clip((dn*R-.13)/.10,0,1)*np.isin(idd,[I['roupa'],I['calca'],I['cachecol']])
grosso=A.get('traco',1.15)*R; forte=np.clip(borra(np.maximum(ids,prof),grosso)*2.6-.25,0,1); fino=np.clip(borra(vinco,.6*R)*1.1,0,.75); t=np.maximum.reduce([forte,fino,tinta])*M
lc=(out*.30+np.array([14,10,22])*.70)      # traço colorido, puxado da própria cor
lc=np.where((idd==I['cabelo'])[...,None],out*.55,lc); out=out*(1-t[...,None])+lc*t[...,None]
f=np.clip(borra(M*1.,1.5*R)*3-.3,0,1); al=np.maximum(M*1.,f); out=np.where(M[...,None],out,np.array([24,16,34]))
# metade do tamanho, com a borda suave
def meia(x): x=x[:H//2*2,:W//2*2]; return (x[0::2,0::2]+x[1::2,0::2]+x[0::2,1::2]+x[1::2,1::2])/4
am=meia(al[...,None]); om=meia(out*al[...,None])/am.clip(1e-3); r=np.concatenate([om.clip(0,255),am*255],-1).astype(np.uint8); H2,W2=r.shape[:2]
w=oi.ImageOutput.create(sys.argv[2]); s=oi.ImageSpec(W2,H2,4,'uint8'); s.attribute('oiio:UnassociatedAlpha',1); w.open(sys.argv[2],s); w.write_image(np.ascontiguousarray(r)); w.close()
