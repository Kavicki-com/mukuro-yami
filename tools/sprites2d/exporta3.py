"""Lote 3 no jogo: Mukuro e Hotaru com 8 desenhos por movimento, no tamanho e lugar dos sprites antigos.
python exporta3.py <folha> <pasta>  -> at_<folha>.webp, linhas do gd (l3_<folha>.json) e prova3_<folha>.png
Os antigos são lidos da pasta tools/sprites2d/lote3_antigos (cópia feita na primeira vez), nunca dos novos."""
import sys,re,os,json,shutil,numpy as np
sys.argv,A=[sys.argv[0],'nada'],sys.argv[1:]
exec(open(os.path.dirname(os.path.abspath(__file__))+'/exporta.py',encoding='utf8').read().split("\np=sys.argv[1]\n")[0])
p=A[0]; quem='hotaru' if p[:2]=='NH' else 'mukuro'; C2=C+'lote2/'; V=R+'tools/sprites2d/lote3_antigos/'; os.makedirs(V,exist_ok=True)
for f,o in((f'at_{p}.webp',G+f'assets/{quem}/at_{p}.webp'),(f'{quem}.gd.txt',G+f'personagens/{quem}.gd')):
    if not os.path.exists(V+f): shutil.copyfile(o,V+f)
QV={k:(float(x),float(w),float(h),float(a)) for k,x,w,h,a in re.findall(r'"(\w+?\d+)": \[([\d.]+), ([\d.]+), ([\d.]+), ([-\d.]+)',open(V+f'{quem}.gd.txt',encoding='utf8').read())}
at=le(V+f'at_{p}.webp')
def ant(i): x,w,h,a=QV[f'{p}{i}']; return at[:int(h),int(x):int(x+w)],a
# desenho novo -> antigo mais parecido (posição); quais servem para o tamanho; no ar = segue a altura do antigo; parede = encosta pela direita
CFG={'NMb':([0,1,2,3,3,4,5,0],[0,1,2,7]),'NMa':([0,1,1,2,3,3,4,5],[0,5,6,7]),'Mc':([0,1,2,3,4,5,6,7],[0,1,2,7]),
'NMj':([0,1,2,3,3,4,5,0],[0,1,2,5]),'NMd':([0,1,2,2,2,3,4,5],[0,6,7]),'NMair':([0,1,1,2,3,4,4,5],[0,6,7]),
'NMpar':([2,2,3,3,4,4,5,5],[1,3,5]),'NMcro':([0,1,1,2,3,3,4,5],[0,3,4,7]),'NMh':([0,1,2,2,2,2,2,3],[0,1]),'NMp':([0,1,1,1,2,3,3,0],[0,2,4,5]),
'NHf':([0,1,2,2,3,4,5,5],range(8)),'NHvan':([0,1,2,2,2,2,3,3],[0]),'NHscr':([0,1,1,2,2,2,3,3],[0,2,5,7]),'NHhit':([0,1,1,2,2,3,3,3],[0,1,7]),'NHhap':([0,1,2,2,2,3,4,5],[0,1,3,6,7])}
mp,js=CFG[p]; v=[np.array(le(C2+f'{p}_{i}.png')) for i in range(8)]; b=[int(l.split()[3]) for l in open(C2+f'{p}.txt')]
for i,q in enumerate(v):
    r,g,bb=q[...,0],q[...,1],q[...,2]
    if quem=='hotaru': g[:]=np.minimum(g,np.maximum(r,bb)); g[:]=np.where((r<.8)&(i>3),np.minimum(g,(r+bb)/2),g) if p=='NHvan' else g
    else: x=np.maximum(0,np.minimum(r,bb)-g); r-=x; bb-=x
o=[ant(k) for k in mp]
def caixa(q): ys=np.flatnonzero((q[...,3]>.4).sum(1)>2); return ys[0],ys[-1]+1
def cy(q): return float((q[...,3].sum(1)*np.arange(q.shape[0])).sum()/q[...,3].sum())
e=float(np.median([(area(o[j][0])/area(v[j]))**.5 for j in js]))*{'NMh':1.045,'NMp':1.03,'NHf':1.085,'NHscr':1.03}.get(p,1); chao=[max(b[i//4*4:i//4*4+4]) for i in range(8)]
an=[];up=[]
for i,(q,(w,a)) in enumerate(zip(v,o)):
    if p=='NMpar' and i<6: xs=np.flatnonzero((w[...,3]>.4).sum(0)>2); xn=np.flatnonzero((q[...,3]>.4).sum(0)>2); an.append(xn[-1]*e-(xs[-1]-a))
    else: an.append(cent(q)*e+a-cent(w))
    noar=p in('NMair','NMpar') or (p=='NMj' and 0<i<6) or (p=='NHhap' and i in(2,3,4))
    if noar: up.append(max(0.,(w.shape[0]-cy(w))-(q.shape[0]-cy(q))*e))
    elif p=='NHvan': up.append((chao[0]-b[i] if i<4 else 0)*e if i else 0.)
    else: up.append((chao[i]-b[i])*e if chao[i]-b[i]>12 else 0.)
if p=='NHvan':  # as flores ficam na altura em que estavam na folha
    top=lambda q:caixa(q)[0]
    up=[0]+[max(0.,((v[0].shape[0]-top(v[0]))-(q.shape[0]-top(q)))*e) for q in v[1:6]]+[max(0.,(w.shape[0]-cy(w))-(q.shape[0]-cy(q))*e) for q,(w,_) in zip(v[6:],o[6:])]
qs=[esc(q,e) for q in v]; up=[int(round(u)) for u in up]; H=max(q.shape[0]+u for q,u in zip(qs,up))
qq=[]
for q,u in zip(qs,up): z=np.zeros((H,q.shape[1],4),np.float32); z[H-u-q.shape[0]:H-u]=q; qq.append(z)
xs,HH=folha(qq,G+f'assets/{quem}/at_{p}.webp')
json.dump({f'{p}{i}':[xs[i],q.shape[1],HH,round(an[i],1)] for i,q in enumerate(qq)},open(A[1]+f'/l3_{p}.json','w'))
print(p,'escala',round(e,3),'alturas',[caixa(q)[1]-caixa(q)[0] for q in qq],'antigas',[int(caixa(w)[1]-caixa(w)[0]) for w,_ in o],'ar',up)
cw,ch=640,max(HH,int(max(w.shape[0] for w,_ in o)))+30; im=np.full((ch*2,cw*8,3),.55,np.float32)
for r,l in enumerate(([(q,x) for q,x in zip(qq,an)],o)):
    im[r*ch+ch-12:r*ch+ch-10]=.2
    for i,(q,x) in enumerate(l):
        X=int(cw*i+cw/2-x); Y=r*ch+ch-12-q.shape[0]; x0=max(X,0); x1=min(X+q.shape[1],im.shape[1]); s=q[:,x0-X:x1-X]; im[Y:Y+q.shape[0],x0:x1]=im[Y:Y+q.shape[0],x0:x1]*(1-s[...,3:])+s[...,:3]*s[...,3:]; im[r*ch:r*ch+ch,int(cw*i+cw/2)]=(.9,.2,.2)
subprocess.run(['ffmpeg','-v','error','-y','-f','rawvideo','-pix_fmt','rgb24','-s',f'{im.shape[1]}x{im.shape[0]}','-i','-','-vf','scale=1600:-1','-frames:v','1','-update','1',A[1]+f'/prova3_{p}.png'],input=(im*255).clip(0,255).astype(np.uint8).tobytes())
