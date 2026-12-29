"""Monta, para cada mob, a referência que vai para o Gemini: andar 0, guarda/ataque 0, ataque 1, lado a lado no magenta, em 1100 px de altura"""
import re,sys,os,numpy as np,OpenImageIO as oi
R='C:/Users/aluga.com/Documents/mukuro-yami/'; G=R+'godot/'; O=R+'docs/gemini/para_gerar_animacoes/quadros_que_faltam/'
src=open(G+'inimigos/quadros_inimigos.gd',encoding='utf8').read(); Q={k:(int(x),int(y),int(w),int(h),f) for k,x,y,w,h,f in re.findall(r'"(\w+)": \[(\d+), (\d+), (\d+), (\d+), [\d.]+, "(\w+)"\]',src)}
def pega(k):
    x,y,w,h,f=Q[k]; q=oi.ImageBuf(G+f'assets/inimigos/{f}.webp').get_pixels(oi.FLOAT); return q[y:y+h,x:x+w]
def sobe(q,s):
    p=q.copy(); p[...,:3]*=p[...,3:]; b=oi.ImageBuf(np.ascontiguousarray(p.astype(np.float32))); w,h=round(q.shape[1]*s),round(q.shape[0]*s); return oi.ImageBufAlgo.resize(b,roi=oi.ROI(0,w,0,h,0,1,0,4)).get_pixels(oi.FLOAT).clip(0,1)
def folha(nome,ks):
    ks=[k for k in ks if k in Q]; q=[pega(k) for k in ks]; H=max(i.shape[0] for i in q); s=700/H; q=[sobe(i,s) for i in q]; W=sum(i.shape[1] for i in q)+90*(len(q)+1); im=np.empty((800,W,3),np.float32); im[:]=(1,0,1); x=90
    for i in q: h,w=i.shape[:2]; r=im[750-h:750,x:x+w]; r[:]=r*(1-i[...,3:])+i[...,:3]; x+=w+90
    b=oi.ImageBuf(oi.ImageSpec(W,800,3,oi.UINT8)); b.set_pixels(oi.ROI(),np.ascontiguousarray(im)); b.write(O+f'ref_{nome}.png'); return W
M={'lanceiro':('NL','0'),'samurai':('NS','5'),'veterano':('NV',''),'arqueiro':('NQ','5'),'brutamontes':('NB',''),'rikishi':('NK',''),'carregador':('Mcar',''),'genin':('Mgen','8'),'kunoichi':('Mkun','8'),'rato':('Mrat','0'),'gancho':('Mgan','1'),'discipulo':('Mdis','8'),'naginata':('Mnag',''),'monge':('Mmon',''),'sombra':('Msom','7'),'fantasma':('NG',''),
'mini_vila':('Mkus',''),'mini_ponte':('Msoh',''),'mini_osaka':('Mbru',''),'mini_iwakuni':('Mvet',''),'mini_miyajima':('Mfan',''),'oiwa':('NO',''),'kagero':('NN',''),'mukade':('NA',''),'ryuga':('NR',''),'yomikage':('NY','')}
for n,(p,g) in M.items():
    ks=[]
    for k in [p+'w0',p+'a'+(g or '0'),p+'a0',p+'a1']:
        if k not in ks: ks.append(k)
    try: print(n,folha(n,ks[:3]),ks[:3])
    except Exception as e: print('FALHOU',n,e,[k for k in Q if k.startswith(p)][:4])
