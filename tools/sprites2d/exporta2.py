"""Lote 2 no jogo: andar, golpe e queda de 8 desenhos por mob, na escala dos sprites antigos.
python exporta2.py mob <nome> <pasta>  -> folha at_<w>_{a,g,d}.webp, linhas do gd e prova.png
python exporta2.py junta <pasta>       -> godot/inimigos/quadros_lote2.gd
Só exporta o que tem recorte em docs/gemini/animacoes/recortes/lote2 (recorta8.py)."""
import sys,re,os,glob,json,numpy as np
sys.argv,A=[sys.argv[0],'nada'],sys.argv[1:]
fonte=open(os.path.dirname(os.path.abspath(__file__))+'/exporta.py',encoding='utf8').read().split("\np=sys.argv[1]\n")[0]; exec(fonte)
C2=C+'lote2/'
QP={k:(int(x),int(y),int(w),int(h),float(a),f,float(u)) for k,x,y,w,h,a,f,u in re.findall(r'"(\w+)": \[(\d+), (\d+), (\d+), (\d+), ([-\d.]+), "(\w+)", ([-\d.]+)\]',open(G+'inimigos/quadros_passagem.gd',encoding='utf8').read())}
def pq(k):
    x,y,w,h,a,f,u=QP[k]
    if f not in FO: FO[f]=le(G+f'assets/inimigos/{f}.webp')
    return FO[f][y:y+h,x:x+w],a,u
# as mortes têm um sétimo número: o quanto o jogo aumentava aquele desenho
AU={}
for k,x,y,w,h,a,f,u in re.findall(r'"(\w+)": \[(\d+), (\d+), (\d+), (\d+), ([\d.]+), "(\w+)", ([\d.]+)\]',src): Q[k]=(int(x),int(y),int(w),int(h),float(a),f); AU[k]=float(u)
# desenho novo -> desenho antigo mais parecido (para tamanho e posição)
GOL={'':[0,1,2,3,4,5,6,8],'fantasma':[0,0,1,2,3,4,5,5],'capanga':[0,0,1,1,2,3,4,5],'lanceiro':[0,1,1,2,2,3,4,5],'samurai':[0,1,2,2,2,3,4,5],'veterano':[0,0,1,1,2,4,5,5],'arqueiro':[0,0,1,1,2,3,4,5],'brutamontes':[0,1,1,2,3,4,5,5]}
QUE={'':[0,1,2,3,3,3,4,5],'capanga':[0,1,2,3,3,3,4,5],'lanceiro':[0,1,1,2,3,4,4,5],'samurai':[0,1,2,3,3,3,4,5],'veterano':[0,1,2,3,3,3,4,5],'arqueiro':[0,0,1,2,2,3,4,5],'brutamontes':[0,1,2,3,3,4,5,5],'fantasma':[0,0,1,1,2,3,3,5],'genin':[0,1,2,3,4,5,7,8],'kagero':[0,1,2,3,4,5,6,7],'sombra':[0,1,2,3,4,5,7,8],'yomikage':[0,1,3,4,4,5,6,8],'ryuga':[0,1,2,3,4,5,7,8],'oiwa':[0,1,2,3,4,6,7,8],'monge':[0,1,2,4,4,5,6,8],**{'mini_'+k:[0,1,2,3,4,5,7,8] for k in ('vila','ponte','osaka','iwakuni','miyajima')}}
# correção de tamanho quando os sprites antigos mudavam de altura entre um movimento e outro
TAM={('oiwa','andar'):.9,('oiwa','queda'):1.13}
ANDA={'rikishi':[4,1,2,3,4,5,6,7]}
# resto da cor do fundo na fumaça (verde) e nas correntes e lâminas (magenta)
def limpa(q,n,parte):
    r,g,b=q[...,0],q[...,1],q[...,2]
    if n in ('genin','kagero') and parte=='queda': g[:]=np.minimum(g,(r+b)/2)
    if n.startswith('mini_'): x=np.maximum(0,np.minimum(r,b)-g); r-=x; b-=x
    return q
def corpo(q):
    # sem o rastro claro da lâmina: cinza quase branco não conta para achar o meio do corpo
    c=q[...,:3]; branco=(c.min(-1)>.72)&(c.max(-1)-c.min(-1)<.07); r=q.copy(); r[...,3]*=~branco; return r
def bases(n,parte):
    L=[l.split() for l in open(C2+f'{n}_{parte}.txt')]; return [int(l[3]) for l in L]
def mob2(n):
    t=[t for t in M if t[1]==n][0]; w,a=t[2],t[3]; cic=t[11] if len(t)>11 else (0,t[4]); flu=len(t)>12; d=w[:-1]+'d'; out=[]; prova=[]
    dl=[]
    for i in range(cic[1]): q,x=velho(w+str(cic[0]+i)); dl.append(x-cent(q))
    dd=float(np.mean(dl)); p4,p4a,p4u=pq(w+('_p0' if flu else '_p4'))
    for parte,letra in(('andar','a'),('golpe','g'),('queda','d')):
        if not os.path.exists(C2+f'{n}_{parte}.txt'): continue
        v=[limpa(np.array(le(C2+f'{n}_{parte}_{i}.png')),n,parte) for i in range(8)]; b=bases(n,parte)
        chao=[max(b[i//4*4:i//4*4+4]) for i in range(8)]
        if parte=='andar':
            od=ANDA.get(n,range(8)); v=[v[i] for i in od]
            e=(area(p4)/np.median([area(q) for q in v]))**.5*TAM.get((n,parte),1); an=[cent(q)*e+dd for q in v]
            up=[(sorted(b[i//4*4:i//4*4+4])[1]-b[i])*e if flu else (max(b[i//4*4:i//4*4+4])-b[i])*e*(1 if max(b[i//4*4:i//4*4+4])-b[i]>9 else 0) for i in od]
        else:
            mp=(GOL if parte=='golpe' else QUE); mp=mp.get(n,mp['']); base=a if parte=='golpe' else d; vv=[velho(base+str(k)) for k in mp]
            js=[0,7] if parte=='golpe' else [0,1]
            e=float(np.median([(area(corpo(vv[j][0]))/area(corpo(v[j])))**.5 for j in js]))*TAM.get((n,parte),1); an=[]
            for q,(o,oa),k in zip(v,vv,mp): an.append(cent(corpo(q))*e+(oa-cent(corpo(o)))*AU.get(base+str(k),1))
            up=[(c-x)*e if c-x>12 else 0 for c,x in zip(chao,b)]
            if n=='fantasma' and parte=='queda': up=[0,0,0,0,30*e]+up[5:]
        qs=[esc(q,e) for q in v]; xs,H=folha(qs,G+f'assets/inimigos/at_{w}_{letra}.webp')
        out+=[f'\t"{w}_{letra}{i}": [{xs[i]}, {H-q.shape[0]}, {q.shape[1]}, {q.shape[0]}, {an[i]:.1f}, "at_{w}_{letra}", {up[i]:.1f}],' for i,q in enumerate(qs)]
        prova.append([(q,x,u) for q,x,u in zip(qs,an,up)])
        prova.append([(p4,p4a,p4u)]+[(*velho(w+str(cic[0]+i%cic[1])),0) for i in range(7)] if parte=='andar' else [(o,oa,0) for o,oa in vv])
        print(n,parte,'escala',round(e,3))
    # prova: linha nova em cima, antiga embaixo; risco vertical = âncora
    cw,ch=470,430; im=np.full((ch*len(prova),cw*8,3),.55,np.float32)
    for r,l in enumerate(prova):
        im[r*ch+ch-20]=.2
        for i,(q,x,u) in enumerate(l):
            X=int(cw*i+cw/2-x); Y=int(r*ch+ch-20-u-q.shape[0]); y0,x0=max(Y,r*ch,0),max(X,0); y1,x1=min(Y+q.shape[0],im.shape[0]),min(X+q.shape[1],im.shape[1]); s=q[y0-Y:y1-Y,x0-X:x1-X]; im[y0:y1,x0:x1]=im[y0:y1,x0:x1]*(1-s[...,3:])+s[...,:3]*s[...,3:]; im[r*ch:r*ch+ch,int(cw*i+cw/2)]=(.9,.2,.2)
    p=subprocess.run(['ffmpeg','-v','error','-y','-f','rawvideo','-pix_fmt','rgb24','-s',f'{im.shape[1]}x{im.shape[0]}','-i','-','-vf','scale=1500:-1','-frames:v','1','-update','1',A[2]+f'/prova_{n}.png'],input=(im*255).astype(np.uint8).tobytes())
    json.dump(out,open(A[2]+f'/l2_{n}.json','w'))
if A[0]=='mob': mob2(A[1])
else:
    t='extends RefCounted\n## Lote 2: 8 desenhos por movimento, feitos por cima dos sprites antigos (tools/sprites2d/exporta2.py).\n## <w>_a0-a7 andar, <w>_g0-g7 golpe (0-3 preparo, 4-5 golpe, 6-7 volta), <w>_d0-d7 dano e queda.\n## [x, y, largura, altura, âncora x, atlas, altura do chão].\n\nconst QUADROS := {\n'
    for m in M:
        f=A[1]+f'/l2_{m[1]}.json'
        if os.path.exists(f): t+=''.join(l+'\n' for l in json.load(open(f)))
    open(G+'inimigos/quadros_lote2.gd','w',encoding='utf8',newline='\n').write(t+'}\n'); print(t.count('": ['),'quadros')
