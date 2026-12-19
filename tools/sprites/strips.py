import sys;sys.path.insert(0,__import__('os').path.dirname(__file__))
from cut import *
def bbox_h(path,sx=0,w=None):
  a=np.array(Image.open(path).convert('RGBA'))[...,3]
  if w:a=a[:,sx:sx+w]
  ys=np.where(a.max(1)>40)[0];return ys[-1]-ys[0]+1
meta={}
def strip(name,atlas,prefix,boxh,target):
  A=rgba(name);segs=cols(A,6);frames=[]
  for (x0,x1) in segs:
    sub=A[:,x0:x1+1];ys=np.where((sub[...,3]>40).sum(1)>0)[0];frames.append(sub[ys[0]:ys[-1]+1])
  sc=target/max(f.shape[0] for f in frames)
  outs=[];
  for f in frames:
    im=Image.fromarray(f,'RGBA');im=im.resize((max(1,round(im.width*sc)),max(1,round(im.height*sc))),Image.LANCZOS)
    c=Image.new('RGBA',(im.width+6,boxh),(0,0,0,0));c.alpha_composite(im,(3,boxh-im.height));outs.append(c)
  W=sum(o.width for o in outs)+2*len(outs);at=Image.new('RGBA',(W,boxh),(0,0,0,0));x=0
  for i,o in enumerate(outs):
    at.alpha_composite(o,(x,0));a=np.array(o)[...,3];foot=a[int(boxh*.9):];xs=np.where(foot.max(0)>40)[0]
    ax=float((xs[0]+xs[-1])/2) if len(xs) else o.width/2
    meta[prefix+str(i)]={"w":o.width,"h":boxh,"ax":round(ax,1),"s":0.75,"dy":0,"src":atlas,"sx":x,"sy":0};x+=o.width+2
  at.save(OUT+atlas+'.webp','WEBP',quality=88,method=4);print(name,len(segs),'frames sc',round(sc,3),at.size)
assets='/home/claude/mukuro-yami/game/assets/'
# alturas de conteudo dos atlas antigos (quadro 0)
tN={k:bbox_h(assets+'at_'+k+'.webp',0,120) for k in ['NDojo','NCart','NFerr']}
tM=bbox_h(assets+'at_NMid.webp',0,186)
print('alvos',tN,tM)
strip('npc_mestre_dojo','at_NDojo','NDojo',360,tN['NDojo'])
strip('npc_cartografo','at_NCart','NCart',360,tN['NCart'])
strip('npc_ferreiro','at_NFerr','NFerr',360,tN['NFerr'])
strip('mk_ajoelhado','at_NMk','NMk',387,tM)
json.dump(meta,open('/home/claude/proc/meta_strips.json','w'))
