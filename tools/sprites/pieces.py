import sys;sys.path.insert(0,__import__('os').path.dirname(__file__))
from cut import *
meta={}
# icones: 9 caixas em grade 3x3, ordem por linha
A=rgba('icones_armas');bx=comps(A,4000,5);bx=sorted(bx,key=lambda b:(round((b[1]+b[3]/2)/120),b[0]))
names=['yari','kusarigama','nodachi','naginata','tessen','kanabo','tanto','yumi','misterio']
print('icones',len(bx))
for n,b in zip(names,bx):
  im=Image.fromarray(crop(A,b,0),'RGBA');im=im.resize((128,128),Image.LANCZOS);im.save(OUT+'w_'+n+'.webp','WEBP',quality=90)
# espinhas: 4 pecas, base no chao
A=rgba('espinhas_osaka');bx=sorted(comps(A,4000,11),key=lambda b:b[0]);print('espinhas',len(bx))
outs=[]
for b in bx[:4]:
  c=Image.fromarray(crop(A,b,2),'RGBA');sc=200/c.height;c=c.resize((round(c.width*sc),200),Image.LANCZOS);outs.append(c)
W=sum(o.width+2 for o in outs);at=Image.new('RGBA',(W,200));x=0
for i,o in enumerate(outs):
  at.alpha_composite(o,(x,0));meta['NFish'+str(i)]={"w":o.width,"h":200,"ax":o.width/2,"s":0.55,"dy":0,"src":"at_fish","sx":x,"sy":0};x+=o.width+2
at.save(OUT+'at_fish.webp','WEBP',quality=88)
# pecas de cenario: cada componente vira um arquivo (pc_<regiao>_<n>.webp), ordem leitura
os.makedirs(OUT+'pecas',exist_ok=True);rep={}
for reg in ['kyoto','bambuzal','vila','casacha','ponte','osaka','himeji','onomichi','iwakuni','miyajima','fukuoka']:
  A=rgba('pecas_'+reg);bx=sorted(comps(A,2500,7),key=lambda b:(b[1]//150,b[0]));rep[reg]=len(bx)
  for i,b in enumerate(bx):save(crop(A,b),OUT+'pecas/'+reg+'_'+str(i)+'.webp')
print('pecas',rep)
json.dump(meta,open('/home/claude/proc/meta_pieces.json','w'))
