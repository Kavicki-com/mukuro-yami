"""Pinta o cru.exr do Blender com cor chapada, manchas de pincel e traço de nanquim. Uso: python pinta.py <cru.exr> <saida.png>"""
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
def ruido(p,f,sem=0):
    q=p*f+sem*17.3; b=np.floor(q).astype(np.int64); t=q-b; t=t*t*(3-2*t); r=0
    for c in range(8):
        o=np.array([c&1,c>>1&1,c>>2&1]); m=b+o; h=(m[...,0]*73856093^m[...,1]*19349663^m[...,2]*83492791)&0xffffff; h=((h*1103515245+12345)>>8)&0xffff
        r=r+h/65535*np.prod(np.where(o,t,1-t),-1)
    return r
def pincel(p,f,s): return ruido(p*np.array([1,1,.45]),f,s)*.6+ruido(p*np.array([1,1,.6]),f*2.3,s+1)*.4
C={'pele':(206,160,122),'roupa':(82,72,66),'calca':(68,61,57),'faixa_perna':(176,163,140),'faixa_braco':(84,65,53),'vermelho':(132,52,56),'cabelo':(50,44,43),'mascara':(238,231,218),'palha':(134,98,66),'lamina':(196,197,208),'bainha':(118,42,50),'ouro':(160,134,76),'cabo':(66,46,44),'camisa':(150,138,104),'cachecol':(52,112,112),'olho':(236,232,226)}
import os,json
F={}
if len(sys.argv)>3 and sys.argv[3]!='-v':
    q=os.path.join(os.path.dirname(os.path.abspath(__file__)),'fichas',sys.argv[3]+'.json'); F=json.load(open(q,encoding='utf8')) if os.path.exists(q) else {}; C.update({k:tuple(v) for k,v in F.get('cores',{}).items()})
nm=['']+list(C); I={k:nm.index(k) for k in C}; cor=np.zeros((H,W,3)); 
for k,c in C.items(): cor[idd==I[k]]=c
tinta=np.zeros((H,W)); X,Y,Z=rep[...,0],rep[...,1],rep[...,2]
def linha(d,l): return np.clip(1.3-np.abs(d)/l,0,1)
# manchas
pano=np.isin(idd,[I['roupa'],I['calca']]); m=pincel(rep,16,3); cor[pano]*=(1+.26*np.clip((m-.52)*7,-.5,1))[pano][:,None]
cor[pano]+=(np.clip((pincel(rep,9,8)-.57)*9,0,1)*.5)[pano][:,None]*np.array([22,12,6])
o=(~pano)&(idd>0)&(idd!=I['lamina'])&(idd!=I['mascara']); cor[o]*=(1+.20*(pincel(rep,30,5)-.5)*2)[o][:,None]
# gola
g=idd==I['roupa']; a_=(1.43-Z)/.42; l1=.080-a_*.170; l2=-.080+(1.43-Z)/.25*.085; fr=g&(Y<.02)&(Z>1.0)&(np.abs(X)<.19)
d1=X-l1; d2=l2-X; em1=fr&(d1>-.004)&(d1<.036); em2=fr&(d1<-.004)&(d2>0)&(d2<.036); cor[em1|em2]*=.72
tinta=np.maximum(tinta,np.where(fr,linha(d1-.036,.0028)+linha(d1+.003,.003),0)); tinta=np.maximum(tinta,np.where(fr&(d1<-.004),linha(d2-.036,.0028),0))
# hakama com pregas; quimono e calça desbotados na barra; chapéu trançado; cachecol em voltas
if F.get('pregas'):
    g=idd==I['calca']; t=(X*F['pregas'])%1; cor[g]*=(.80+.34*t)[g][:,None]; tinta=np.maximum(tinta,np.where(g&(Z<.93),linha(np.minimum(t,1-t),.07)*.75,0))
    s=np.clip((.34-Z)/.22,0,1)*np.clip((pincel(rep,13,21)-.40)*5,0,1); cor[g]=cor[g]*(1-s[g][:,None]*.45)+np.array(F.get('barro',(104,84,62)))*s[g][:,None]*.45
if F.get('chapeu'):
    g=(idd==I['palha'])&(Z>3); an=X; rr=Y; f=(an*22+np.floor(rr*9)*.5)%1; tr=np.abs((rr*9)%1-.5); cor[g]*=(.84+.30*ruido(np.stack([an*60,rr*9,Z*0],-1),1,6))[g][:,None]
    tinta=np.maximum(tinta,np.where(g,np.maximum(linha(.5-tr,.05)*.8,linha(np.minimum(f,1-f),.035)*.35),0))
g=idd==I['cachecol']; s=ruido(np.stack([X*9,Y*3,Z*2],-1),2.2,4); cor[g]*=(.84+.34*s)[g][:,None]; tinta=np.maximum(tinta,np.where(g,np.clip((.20-s)*6,0,.6),0))
if F.get('rosto')=='mukuro':      # olhos semicerrados, sobrancelha, nariz e boca sobre a pele da cabeça
    g=(idd==I['pele'])&(Y<-.09)&(Z>1.45); s=np.abs(X)
    ol=g&(np.abs(s-.031)<.0155)&(np.abs(Z-(1.590+.10*(s-.031)))<.0042); cor[ol]=(232,226,216); cor[ol&(np.abs(s-.029)<.0055)]=(86,120,128)
    tinta=np.maximum(tinta,np.where(g&(np.abs(s-.032)<.019),linha(Z-(1.5955+.16*(s-.032)),.0028),0)); tinta=np.maximum(tinta,np.where(g&(np.abs(s-.033)<.020),linha(Z-(1.612+.32*(s-.033)),.0034),0)); tinta=np.maximum(tinta,np.where(g&(s<.019),linha(Z-(1.5215-.12*s),.0022)*.9,0))
# faixas enroladas
g=idd==I['faixa_perna']; t=(Z*30+.35*np.sin(X*28)+Y*3.2)%1; cor[g]*=(.84+.26*t)[g][:,None]; tinta=np.maximum(tinta,np.where(g,linha(np.minimum(t,1-t),.075)*.8,0))
g=idd==I['faixa_braco']; t=(X*7.5+Z*3+Y*5)%1; cor[g]*=(.78+.36*t)[g][:,None]; tinta=np.maximum(tinta,np.where(g,linha(np.minimum(t,1-t),.075)*.8,0))
# cabelo em fios
g=idd==I['cabelo']; f=np.where(Z>1.9,X*5,np.arctan2(X,Z-1.60)*6); s=ruido(np.stack([f*2.2,Y*4,Z*1.0*(Z<1.9)],-1),2.4,2); cor[g]*=((.90+.18*s) if F.get('claro') else (.74+.6*s))[g][:,None]; tinta=np.maximum(tinta,np.where(g,np.clip(((.17 if F.get('claro') else .30)-s)*7,0,.5 if F.get('claro') else .8),0))
# máscara: X = lado, Z = altura (0 queixo, 1 testa); Y=1 orelha
g=idd==I['mascara']; o=g&(Y>.5); r=g&~o; verm=np.array([176,52,46.]); s=np.abs(X)
def folha(cx,cz,cp,lg,ang):
    c,n_=np.cos(ang),np.sin(ang); u=((s-cx)*c+(Z-cz)*.232*n_)/cp; v=(-(s-cx)*n_+(Z-cz)*.232*c)/lg; return np.abs(v)-np.clip(1-u*u,0,None)**.8*(1-.35*u)
for q in ((.013,.80,.022,.0065,1.35),(.034,.76,.020,.006,1.1),(.062,.30,.020,.0065,.35),(.058,.215,.017,.0055,.15),(.040,.515,.035,.0165,.52)):
    cor[r&(folha(*q)<0)&(np.abs(folha(*q))<9)]=verm
e=folha(.040,.500,.026,.0105,.48)<0; cor[r&e]=(22,14,16)
cor[r&(s<.010)&(np.abs(Z-.275)<.022)]=verm*.8; b=np.abs(Z-(.185-.075*(s/.034)**1.6))<.011; tinta=np.maximum(tinta,np.where(r&b&(s<.034),.95,0)); cor[o&(np.abs(X)<1.0-.35*Z)&(Z<.86)]=verm*.85
g=idd==I['lamina']; h=Y; cor[g]*=np.where(h<.42,1.16,np.where(h<.50,1.0,.74))[g][:,None]
g=idd==I['cabo']; t=np.minimum(np.abs((X*7+Y*2)%1-.5),np.abs((X*7-Y*2)%1-.5)); cor[g&(t<.16)]=(112,82,72)
# luz em três tons, com a passagem irregular do pincel
luz=borra(luz*(alfa>.5),1.3*R)/borra((alfa>.5)*1.,1.3*R).clip(.05); l=luz/np.percentile(luz[alfa>.9],92)+(pincel(rep,22,9)-.5)*.13
def deg(x,c,w): return np.clip((x-c)/w+.5,0,1)
claro=(idd==I['cabelo'])&bool(F.get('claro')); l=np.where(claro,np.maximum(l,.62+.3*l),l); l=np.where((idd==I['pele'])&bool(F.get('claro')),np.maximum(l,.36+.45*l),l); tom=.50+.27*deg(l,.36,.12)+.23*deg(l,.66,.16)+.16*deg(l,.97,.12)
luzc=1+(tom-.9)[...,None]*np.array([.0,.0,-.0]); out=cor*(tom[...,None]**np.array([1.0,1.04,.98]))
# traço: contorno entre peças, saltos de profundidade e vincos
def salto(x):
    r=np.zeros((H,W))
    for ax in (0,1):
        d=np.abs(np.diff(x,axis=ax)); r=np.maximum(r,np.pad(d,[(0,1) if k==ax else (0,0) for k in (0,1)])) 
    return r
ids=(salto(idd.astype(float))>0)*1.; prof=np.clip((salto(z)-.022/R)/.02,0,1); lp=np.abs(4*z-np.roll(z,1,0)-np.roll(z,-1,0)-np.roll(z,1,1)-np.roll(z,-1,1)); prof=np.maximum(prof*.0,np.clip((lp-.018)/.02,0,1))
nb=np.stack([borra(np.where(alfa>.5,nr[...,k],0),1.2*R) for k in range(3)],-1); dn=sum(salto(nb[...,k])**2 for k in range(3))**.5; vinco=np.clip((dn*R-.10)/.15,0,1)*np.where(pano,1,.4)*(idd!=I['mascara'])
forte=np.clip(borra(np.maximum(ids,prof),np.maximum(.75*R,.6))*1.9,0,1)*np.where((idd==I['pele'])|claro,np.where(claro,.5,.75),1); fino=np.clip(borra(vinco,.7*R)*1.2,0,.8)
t=np.maximum.reduce([forte,fino,tinta*.85*(alfa>.5)])
def viz(a,f): return f([np.roll(a,(i,j),(0,1)) for i in(-1,0,1) for j in(-1,0,1)],axis=0)
t=viz(viz(t,np.max),np.min)      # fecha os furinhos do traço
if F.get('claro'): t=np.where(viz((idd==I['cabelo'])*1.,np.max)>0,t*.45,t)      # cabelo branco: traço leve
out=out*(1-t[...,None])+np.array([20,13,18])*t[...,None]
# contorno de fora, com o halo arroxeado da arte
f=np.clip(borra((alfa>.5)*1.,1.5*R)*3.2-.25,0,1); al=np.maximum(alfa,f); fora=np.clip(1-alfa,0,1)[...,None]; out=out*(1-fora)+np.array([34,10,38])*fora
r=np.concatenate([out.clip(0,255),al[...,None]*255],-1).astype(np.uint8)
w=oi.ImageOutput.create(sys.argv[2]); s=oi.ImageSpec(W,H,4,'uint8'); s.attribute('oiio:UnassociatedAlpha',1); w.open(sys.argv[2],s); w.write_image(r); w.close()
