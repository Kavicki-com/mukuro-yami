import cv2,numpy as np,sys,glob,os,json
def mask(im):
  b,g,r=[im[...,i].astype(int) for i in range(3)]
  m=~((r>150)&(b>130)&(g<120)&(r-g>70)&(b-g>60))
  m=m.astype(np.uint8)*255
  m=cv2.morphologyEx(m,cv2.MORPH_OPEN,np.ones((3,3),np.uint8))
  return m
def bands(p,thr,gap):
  on=p>thr;res=[];s=None;last=-999
  for i,v in enumerate(on):
    if v:
      if s is None:s=i
      last=i
    elif s is not None and i-last>gap:res.append((s,last));s=None
  if s is not None:res.append((s,last))
  return res
def segment(path):
  im=cv2.imread(path);m=mask(im);H,W=m.shape
  rows=[b for b in bands((m>0).sum(1),3,int(H*.02)) if b[1]-b[0]>H*.08]
  out=[]
  for (y0,y1) in rows:
    sub=m[y0:y1+1]
    cols=[b for b in bands((sub>0).sum(0),2,int(W*.012)) if b[1]-b[0]>W*.02]
    out.append([(x0,y0,x1,y1) for x0,x1 in cols])
  return im,m,out
if __name__=='__main__':
  for p in sorted(glob.glob('/home/claude/new/*.jpg')):
    im,m,rows=segment(p);print(os.path.basename(p),[len(r) for r in rows])
