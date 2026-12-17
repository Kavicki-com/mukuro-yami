import json,sys
from PIL import Image,ImageDraw
M=json.load(open('assets/meta.json'))
ks=sys.argv[2:];out=sys.argv[1]
W=sum(int(M[k]['w']*M[k]['s'])+20 for k in ks)+40;H=460;GY=420
c=Image.new('RGB',(W,H),(60,60,70));d=ImageDraw.Draw(c);d.line((0,GY,W,GY),fill=(255,255,0));d.line((0,GY-300,W,GY-300),fill=(0,255,255))
x=20
for k in ks:
  m=M[k];im=Image.open(f'assets/{k}.webp').convert('RGBA');s=m['s'];im=im.resize((max(1,int(im.width*s)),max(1,int(im.height*s))))
  c.paste(im,(int(x),int(GY+m['dy']*s-im.height)),im);d.text((x,5),k,fill='white');x+=im.width+20
c.save(out)
