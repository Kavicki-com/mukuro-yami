import cv2,numpy as np,json,os
from PIL import Image
SRC='/home/claude/new/';OUT='/home/claude/p2/assets/'
def mask(im):
  b,g,r=[im[...,i].astype(int) for i in range(3)]
  mag=(r>140)&(b>120)&(g<130)&(r-g>60)&(b-g>50)
  m=(~mag).astype(np.uint8)*255
  m=cv2.morphologyEx(m,cv2.MORPH_OPEN,np.ones((3,3),np.uint8))
  return m
def rowbands(m,n):
  p=(m>0).sum(1).astype(float);H=len(p)
  # split into n bands at the lowest-density valleys
  if n==1:
    ys=np.where(p>2)[0];return [(ys[0],ys[-1])]
  sm=np.convolve(p,np.ones(15)/15,'same');cuts=[]
  for k in range(1,n):
    c=int(H*k/n);w=int(H/n*.35);seg=sm[c-w:c+w];cuts.append(c-w+int(np.argmin(seg)))
  edges=[0]+cuts+[H];out=[]
  for a,b in zip(edges[:-1],edges[1:]):
    ys=np.where(p[a:b]>2)[0];out.append((a+ys[0],a+ys[-1]))
  return out
def cells(m,band,n):
  y0,y1=band;sub=m[y0:y1+1]
  num,lab,st,cen=cv2.connectedComponentsWithStats(sub,8)
  big=[i for i in range(1,num) if st[i,4]>sub.size*0.002]
  xs=np.array([cen[i][0] for i in big]);ws=np.array([st[i,4] for i in big])
  # column centers via weighted kmeans 1D
  lo,hi=np.percentile(np.where(sub.any(0))[0],[0,100])
  cs=np.linspace(lo,hi,2*n+1)[1::2]
  for _ in range(30):
    a=np.argmin(np.abs(xs[:,None]-cs[None]),1)
    for k in range(n):
      if (a==k).any():cs[k]=np.average(xs[a==k],weights=ws[a==k])
  res=[np.zeros_like(sub) for _ in range(n)]
  for i in range(1,num):
    if st[i,4]<25:continue
    k=int(np.argmin(np.abs(cen[i][0]-cs)));res[k][lab==i]=255
  return res,y0
def hatw(im,fm):
  b,g,r=[im[...,i].astype(int) for i in range(3)]
  hat=(fm>0)&(r>130)&(g>95)&(b<110)&(r-b>45)&(r>g)
  ys,xs=np.where(hat)
  if len(xs)<200:return None
  return np.percentile(xs,98)-np.percentile(xs,2)
def body(fm):
  ys,xs=np.where(fm>0);top,bot=ys.min(),ys.max();h=bot-top
  band=(ys>top+h*.25)&(ys<top+h*.6)
  ax=np.median(xs[band]) if band.any() else np.median(xs)
  return top,bot,ax
META=json.load(open(OUT+'meta.json'))
def emit(name,rgb,fm,bbox,ground,ax,s):
  x0,y0,x1,y1=bbox
  crop=rgb[y0:y1+1,x0:x1+1].copy();a=fm[y0:y1+1,x0:x1+1]
  # despill magenta on edges
  r,g,b=crop[...,2].astype(int),crop[...,1].astype(int),crop[...,0].astype(int)
  sp=np.minimum(r,b)-g;fix=(sp>30)
  crop[...,2]=np.where(fix,np.minimum(r,g+30),r);crop[...,0]=np.where(fix,np.minimum(b,g+30),b)
  a=cv2.GaussianBlur(a,(3,3),0)
  rgba=np.dstack([crop[...,2],crop[...,1],crop[...,0],a]).astype(np.uint8)
  # store downscaled to s_store
  store=min(1.0,0.8/s) if s<0.8 else 1.0
  im=Image.fromarray(rgba)
  k=max(0.2,min(1.0,s/0.75));im=im.resize((max(1,int(im.width*k)),max(1,int(im.height*k))),Image.LANCZOS)
  im.save(OUT+name+'.webp',quality=88)
  META[name]={'w':im.width,'h':im.height,'ax':round((ax-x0)*k,1),'dy':round((y1-ground)*k,1),'s':round(s/k,5)}
def cut(fn,rows,cols,pre,H,ref=(0,1.0),hat=False,names=None,minarea=.002,ground_mode='row'):
  im=cv2.imread(SRC+fn);m=mask(im);bands=rowbands(m,rows);frames=[]
  for bi,bd in enumerate(bands):
    cs,y0=cells(m,bd,cols)
    for fmsub in cs:
      fm=np.zeros_like(m);fm[y0:y0+fmsub.shape[0]]=fmsub
      if fm.sum()==0:frames.append(None);continue
      ys,xs=np.where(fm>0);frames.append(dict(fm=fm,bb=(xs.min(),ys.min(),xs.max(),ys.max()),row=bi))
  # ground per row = median of bottoms
  gr={}
  for f in frames:
    if f:gr.setdefault(f['row'],[]).append(f['bb'][3])
  gr={k:int(np.median(v)) for k,v in gr.items()}
  # scale
  if hat:
    hw=[hatw(im,f['fm']) for f in frames if f];hw=[h for h in hw if h];s=H*HATR/np.median(hw)
  else:
    f=frames[ref[0]];t,b,_=body(f['fm']);s=H*ref[1]/(b-t)
  out=[]
  for i,f in enumerate(frames):
    if not f:continue
    t,b,ax=body(f['fm']);g=max(gr[f['row']],f['bb'][3]) if ground_mode=='row' else f['bb'][3]
    nm=(names[i] if names else pre+str(i))
    emit(nm,im,f['fm'],f['bb'],min(g,f['bb'][3]),ax,s);out.append(nm)
  return out,s
# Mukuro hat ratio from mk_andar frame 0
im=cv2.imread(SRC+'mk_andar.jpg');m=mask(im);cs,y0=cells(m,rowbands(m,2)[0],4)
fm=np.zeros_like(m);fm[y0:y0+cs[0].shape[0]]=cs[0];t,b,_=body(fm);HATR=hatw(im,fm)/(b-t)
print('hat ratio',HATR)
R={}
R['Mw']=cut('mk_andar.jpg',2,4,'Mw',300,ref=(0,1.0))
R['Mr']=cut('mk_correr.jpg',2,4,'Mr',300,ref=(0,0.86))
R['Mj']=cut('mk_pulo.jpg',1,6,'Mj',300,ref=(4,1.0))
R['Md']=cut('mk_esquiva.jpg',1,6,'Md',300,ref=(5,1.0))
R['Ma']=cut('mk_corte1.jpg',1,6,'Ma',300,ref=(0,0.95))
R['Mb']=cut('mk_corte2.jpg',1,6,'Mb',300,ref=(5,0.97))
R['Mc']=cut('mk_corte3.jpg',2,4,'Mc',300,ref=(0,0.97))
R['Mt']=cut('mk_estocada.jpg',1,6,'Mt',300,ref=(0,1.0))
R['Mp']=cut('mk_aparar.jpg',1,4,'Mp',300,ref=(0,0.97))
R['Mh']=cut('mk_dano.jpg',1,4,'Mh',300,ref=(3,0.97))
R['Ms']=cut('mk_especial.jpg',2,4,'Ms',300,ref=(0,1.0))
R['Mz']=cut('mk_descanso.jpg',1,6,'Mz',300,ref=(0,1.0))
R['Mx']=cut('mk_morte.jpg',1,6,'Mx',300,ref=(0,.97),ground_mode='frame')
R['Hi']=cut('ho_parada.jpg',1,6,'Hi',165)
R['Hs']=cut('ho_sentada.jpg',1,4,'Hs',165,ref=(0,.62))
R['C']=cut('ini_capanga_A.jpg',2,6,'C',256,names=['Ci%d'%i for i in range(6)]+['Cr%d'%i for i in range(6)])
R['C2']=cut('ini_capanga_B.jpg',2,6,'C',256,ref=(0,.93),names=['Ca%d'%i for i in range(6)]+['Cd%d'%i for i in range(6)],ground_mode='frame')
R['B']=cut('ini_brutamontes_A.jpg',2,6,'B',330,ref=(0,1.0),names=['Bi%d'%i for i in range(6)]+['Bw%d'%i for i in range(6)])
R['V']=cut('ini_veterano_A.jpg',2,6,'V',289,names=['Vw%d'%i for i in range(6)]+['Vs%d'%i for i in range(6)])
R['V2']=cut('ini_veterano_B.jpg',2,6,'V',289,ref=(0,.9),names=['Va%d'%i for i in range(6)]+['Vd%d'%i for i in range(6)],ground_mode='frame')
R['F']=cut('ini_fantasma_A.jpg',2,6,'F',300,names=['Gi%d'%i for i in range(6)]+['Gw%d'%i for i in range(6)])
R['S']=cut('vil_sumo_A.jpg',2,6,'S',360,names=['Si%d'%i for i in range(6)]+['Sw%d'%i for i in range(6)])
R['N']=cut('vil_ninja_A.jpg',2,6,'N',290,ref=(0,.95),names=['Ni%d'%i for i in range(6)]+['Nr%d'%i for i in range(6)])
R['A']=cut('vil_assassino_A.jpg',2,6,'A',265,names=['Ai%d'%i for i in range(6)]+['Ar%d'%i for i in range(6)])
R['A2']=cut('vil_assassino_B.jpg',4,4,'A',265,ref=(0,1.0),names=['Aa%d'%i for i in range(4)]+['Ad%d'%i for i in range(4)]+['Ag%d'%i for i in range(4)]+['Ah%d'%i for i in range(4)])
R['R']=cut('vil_rival_A.jpg',2,6,'R',311,names=['Ri%d'%i for i in range(6)]+['Rw%d'%i for i in range(6)])
R['Y']=cut('vil_feiticeiro_A.jpg',2,6,'Y',330,names=['Yi%d'%i for i in range(6)]+['Yc%d'%i for i in range(6)])
R['Ol']=cut('obj_lanterna.jpg',1,6,'Ol',150)
R['Ob']=cut('obj_bau.jpg',1,4,'Ob',90)
R['Oc']=cut('obj_moedas.jpg',2,6,'Oc',30,names=['Os%d'%i for i in range(6)]+['Og%d'%i for i in range(6)])
json.dump(META,open(OUT+'meta.json','w'))
for k,(v,s) in R.items():print(k,len(v),round(s,3))
