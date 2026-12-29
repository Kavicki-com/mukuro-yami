"""Lote 1 no jogo: monta uma folha por mob (at_<w>_p.webp) com parado e passagens, na mesma escala dos desenhos antigos,
e escreve godot/inimigos/quadros_passagem.gd. python exporta.py <parte 0-3 | junta>
Recortes em docs/gemini/animacoes/recortes. As escalas são as do vídeo aprovado (lote1.py)."""
import sys,re,glob,json,subprocess,numpy as np,OpenImageIO as oi
R='C:/Users/aluga.com/Documents/mukuro-yami/'; G=R+'godot/'; C=R+'docs/gemini/animacoes/recortes/'
txt=open(R+'tools/sprites2d/lote1.py',encoding='utf8').read(); M=eval(re.search(r'^M=(\[.*?\])\nD=',txt,re.S|re.M).group(1))
src=open(G+'inimigos/quadros_inimigos.gd',encoding='utf8').read(); Q={k:(int(x),int(y),int(w),int(h),float(a),f) for k,x,y,w,h,a,f in re.findall(r'"(\w+)": \[(\d+), (\d+), (\d+), (\d+), ([\d.]+), "(\w+)"\]',src)}
FO={}
le=lambda p: oi.ImageBuf(p).get_pixels(oi.FLOAT)
def velho(k):
    x,y,w,h,a,f=Q[k]
    if f not in FO: FO[f]=le(G+f'assets/inimigos/{f}.webp')
    return FO[f][y:y+h,x:x+w],a
cent=lambda q:float((q[...,3].sum(0)*np.arange(q.shape[1])).sum()/q[...,3].sum()); area=lambda q:float(q[...,3].sum())
def pe(q):
    c=np.flatnonzero((q[-max(6,int(q.shape[0]*.06)):,:,3]>.4).any(0)); return (c[0]+c[-1])/2
def esc(q,s):
    p=q.copy(); p[...,:3]*=p[...,3:]; b=oi.ImageBuf(np.ascontiguousarray(p.astype(np.float32))); w,h=max(1,round(q.shape[1]*s)),max(1,round(q.shape[0]*s))
    r=oi.ImageBufAlgo.resize(b,roi=oi.ROI(0,w,0,h,0,1,0,4)).get_pixels(oi.FLOAT).clip(0,1); a=r[...,3:]; r[...,:3]=np.where(a>0,r[...,:3]/np.maximum(a,1e-4),0); return r.clip(0,1)
def folha(qs,arq):
    W=sum(q.shape[1]+2 for q in qs)-2; H=max(q.shape[0] for q in qs); im=np.zeros((H,W,4),np.float32); xs=[]; x=0
    for q in qs: im[H-q.shape[0]:,x:x+q.shape[1]]=q; xs.append(x); x+=q.shape[1]+2
    p=subprocess.run(['ffmpeg','-v','error','-y','-f','rawvideo','-pix_fmt','rgba','-s',f'{W}x{H}','-i','-','-c:v','libwebp','-lossless','1','-pix_fmt','bgra','-frames:v','1',arq],input=(im*255+.5).astype(np.uint8).tobytes()); assert p.returncode==0
    return xs,H
def mob(t):
    n,w,a,nq,g=t[1:6]; cic=t[11] if len(t)>11 else (0,nq); flu=len(t)>12; dl=[]; ar=[]
    for i in range(cic[1]): q,x=velho(w+str(cic[0]+i)); dl.append(x-cent(q)); ar.append(area(q))
    if g: ar+=[area(velho(a+g)[0])]*2
    if n=='capanga': nv=[(le(C+f'capanga_parado_{i}.png'),0) for i in(1,2,3,4)]+[(le(C+f'capanga_passagem_{i}.png'),0) for i in(1,1,2,3)]
    else: bs=[int(b) for b in re.findall(r'y \d+ (\d+) alt',open(C+n+'.txt').read())]; nv=[(le(C+f'{n}_{i}.png'),(sorted(bs[i//4*4:i//4*4+4])[1]-bs[i]) if flu else 0) for i in range(8)]
    alvo=np.mean(ar) if n in('arqueiro','rato') else area(velho(a+g if g else w+str(cic[0]))[0]); e=(alvo/np.mean([area(nv[i][0]) for i in(0,3)]))**.5*(.95 if n=='rato' else 1)
    if n=='capanga': e=.389
    e2=e if n=='carregador' else e*min(1.12,max(.6 if n=='capanga' else .9,(area(nv[0][0])/area(nv[7][0]))**.5)); dd=float(np.mean(dl)); p0=pe(nv[0][0]); c0=cent(nv[0][0]); qs=[]; an=[]; ups=[]
    for i,(q,up) in enumerate(nv): ee=e if i<4 else e2; qs.append(esc(q,ee)); an.append((cent(q) if flu or i>3 else pe(q)-p0+c0)*ee+dd); ups.append(up*ee)
    xs,H=folha(qs,G+f'assets/inimigos/at_{w}_p.webp')
    return [f'\t"{w}_p{i}": [{xs[i]}, {H-q.shape[0]}, {q.shape[1]}, {q.shape[0]}, {an[i]:.1f}, "at_{w}_p", {ups[i]:.1f}],' for i,q in enumerate(qs)]
def heroi(n):
    mk=n=='mukuro'
    if mk: gr={'NMid':[le(C+f'mk_parado_{i}.png') for i in range(8)],'NMr':[le(C+f'mk_corrida_{i}.png') for i in range(8)],'NMps':[le(C+f'mk_passagem_{i}.png') for i in range(6)]}; e={'NMid':387/np.median([q.shape[0] for q in gr['NMid']]),'NMr':375/np.median([q.shape[0] for q in gr['NMr']]),'NMps':387*.985/gr['NMps'][5].shape[0]}
    else: h=[le(C+f'hotaru_{i}.png') for i in range(8)]; gr={'NHi':[h[0],h[1],h[3]],'NHps':h[4:]}; e={'NHi':220/660,'NHps':220/639}
    o=[]
    for l,v in gr.items():
        p0=pe(v[0]); c0=cent(v[0]); qs=[esc(q,e[l]) for q in v]; H=max(q.shape[0] for q in qs); xs,_=folha(qs,G+f'assets/{n}/at_{l}.webp')
        o.append('\t'+' '.join(f'"{l}{i}": [{xs[i]}, {q.shape[1]}, {H}, {(pe(v[i])-p0+c0 if l in("NMid","NHi") else cent(v[i]))*e[l]:.1f}],' for i,q in enumerate(qs)))
    return o
p=sys.argv[1]
if p=='junta':
    t='extends RefCounted\n## Parado e passagens dos mobs (lote 1), desenhados por cima dos sprites antigos: tools/sprites2d/exporta.py.\n## p0-p3 parado, p4 começa a andar, p5 para, p6 prepara o golpe, p7 volta do golpe (arqueiro: p4-p5 pega a flecha, p6-p7 baixa o arco).\n## [x, y, largura, altura, âncora x, atlas, altura do chão].\n\nconst QUADROS := {\n'
    for i in range(3): t+='\n'.join(json.load(open(sys.argv[2]+f'/exp{i}.json')))+'\n'
    open(G+'inimigos/quadros_passagem.gd','w',encoding='utf8',newline='\n').write(t+'}\n'); print('\n'.join(json.load(open(sys.argv[2]+'/exp3.json'))))
else:
    p=int(p); o=[]
    if p<3:
        for t in M[p::3]: o+=mob(t)
    else: o=heroi('mukuro')+heroi('hotaru')
    json.dump(o,open(sys.argv[2]+f'/exp{p}.json','w')); print(p,len(o))
