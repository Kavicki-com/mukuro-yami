import cv2,numpy as np,json,os,sys
from PIL import Image
SRC='/home/claude/mukuro-yami/docs/gemini/';OUT='/home/claude/mukuro-yami/game/assets/'
def rgba(name):
  im=np.array(Image.open(SRC+name+'.webp').convert('RGB')).astype(np.int32)
  r,g,b=im[...,0],im[...,1],im[...,2]
  # distancia ao magenta: quanto r e b dominam g
  mg=np.minimum(r,b)-g
  hard=(mg>90)&(r>150)&(b>130)
  soft=(mg>35)&~hard
  a=np.full(r.shape,255,np.uint8);a[hard]=0
  # borda: alfa parcial e tira o rosa (despill)
  k=np.clip((mg-35)/55.0,0,1);a[soft]=(255*(1-k[soft])).astype(np.uint8)
  out=im.copy();lim=np.maximum(g,np.minimum(r,b)-35)
  sp=mg>20
  out[...,0][sp]=np.minimum(r[sp],lim[sp]+(r[sp]-np.minimum(r[sp],b[sp])));out[...,2][sp]=np.minimum(b[sp],lim[sp]+(b[sp]-np.minimum(r[sp],b[sp])))
  m=(a>0).astype(np.uint8)
  m=cv2.morphologyEx(m,cv2.MORPH_OPEN,np.ones((3,3),np.uint8));a=a*m
  return np.dstack([np.clip(out,0,255).astype(np.uint8),a])
def comps(A,minarea=1500,dil=9):
  m=(A[...,3]>40).astype(np.uint8)
  md=cv2.dilate(m,np.ones((dil,dil),np.uint8))
  n,lab,st,_=cv2.connectedComponentsWithStats(md)
  bx=[tuple(st[i][:4]) for i in range(1,n) if st[i][4]>minarea]
  return bx
def crop(A,b,pad=2):
  x,y,w,h=b;H,W=A.shape[:2]
  return A[max(0,y-pad):min(H,y+h+pad),max(0,x-pad):min(W,x+w+pad)]
def save(arr,path):Image.fromarray(arr,'RGBA').save(path,'WEBP',quality=88,method=4)
def cols(A,n):
  m=(A[...,3]>40);p=m.sum(0);W=len(p)
  on=p>2;segs=[];s=None
  for i,v in enumerate(on):
    if v and s is None:s=i
    if not v and s is not None:segs.append((s,i-1));s=None
  if s is not None:segs.append((s,W-1))
  segs=[q for q in segs if q[1]-q[0]>15]
  while len(segs)>n: # junta os vizinhos mais proximos
    gaps=[segs[i+1][0]-segs[i][1] for i in range(len(segs)-1)];j=int(np.argmin(gaps));segs[j:j+2]=[(segs[j][0],segs[j+1][1])]
  while len(segs)<n: # divide o mais largo no vale de menor densidade perto do meio
    j=max(range(len(segs)),key=lambda i:segs[i][1]-segs[i][0]);a,b=segs[j];w=b-a
    sm=np.convolve(p[a:b+1].astype(float),np.ones(9)/9,'same');lo=int(w*.3);hi=int(w*.7)
    c=a+lo+int(np.argmin(sm[lo:hi]));segs[j:j+1]=[(a,c),(c+1,b)]
  return segs
