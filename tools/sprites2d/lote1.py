"""Vídeo antes/depois do lote 1: python lote1.py <scratch> <grupo 0-9> [prova]. Em cima os quadros do jogo, embaixo com parado e passagens novos.
Os tempos de preparo, golpe e volta são os do jogo; os quadros novos entram dentro deles."""
import sys,re,subprocess,numpy as np,OpenImageIO as oi
S=sys.argv[1]; G='C:/Users/aluga.com/Documents/mukuro-yami/godot/'
# nome: folha nova, w, a, n, guarda, spd, stride, wind, rec, h, ciclo, flutua
M=[('Capanga','capanga','NCw','NCa',6,'5',240,34,.5,.6,250),('Lanceiro','lanceiro','NLw','NLa',6,'0',190,30,.65,.75,255),('Samurai','samurai','NSw','NSa',6,'5',250,32,.45,.6,255),
('Veterano','veterano','NVw','NVa',6,'',200,30,.6,.8,285),('Arqueiro','arqueiro','NQw','NQa',6,'5',0,30,.7,.8,255),('Brutamontes','brutamontes','NBw','NBa',6,'',170,44,.75,.85,330),
('Rikishi','rikishi','NKw','NKa',9,'',200,40,.7,.8,300),('Carregador','carregador','Mcarw','Mcara',9,'',170,36,.9,.9,300),('Genin','genin','Mgenw','Mgena',9,'8',360,28,.5,.35,255),
('Kunoichi','kunoichi','Mkunw','Mkuna',9,'8',380,28,.6,.5,255),('Rato','rato','Mratw','Mrata',9,'0',320,38,.4,.5,220,(3,5)),('Gancho','gancho','Mganw','Mgana',9,'1',210,32,.8,.8,255),
('Discípulo','discipulo','Mdisw','Mdisa',9,'8',250,34,.5,.6,260),('Naginata','naginata','Mnagw','Mnaga',9,'',210,34,.75,.75,260),('Monge','monge','Mmonw','Mmona',9,'',80,30,.9,.9,260,(0,9),1),
('Sombra','sombra','Msomw','Msoma',9,'7',260,38,.55,.65,265,(3,4)),('Fantasma','fantasma','NGw','NGa',6,'',220,40,.55,.7,300,(0,6),1),('Mini chefe da vila','mini_vila','Mkusw','Mkusa',9,'8',220,34,.6,.7,290,(0,8)),
('Mini chefe da ponte','mini_ponte','Msohw','Msoha',9,'8',220,34,.6,.7,290),('Mini chefe de Osaka','mini_osaka','Mbruw','Mbrua',9,'8',180,40,.75,.8,300,(0,8)),('Mini chefe de Iwakuni','mini_iwakuni','Mvetw','Mveta',9,'8',220,34,.6,.7,290,(0,8)),
('Mini chefe de Miyajima','mini_miyajima','Mfanw','Mfana',9,'8',220,36,.6,.7,290,(0,8),1),('Oiwa','oiwa','NOw','NOa',9,'',287,46,.574,.71,360),('Kagero','kagero','NNw','NNa',9,'',600,52,.279,.375,290),
('Mukade','mukade','NAw','NAa',9,'',525,40,.31,.41,290),('Ryuga','ryuga','NRw','NRa',9,'',412,40,.39,.45,310),('Yomikage','yomikage','NYw','NYa',9,'',300,60,.385,.41,330,(0,9),1)]
D=1.12; W,H=1920,1080; CH=[500,1030]; COL=640
src=open(G+'inimigos/quadros_inimigos.gd',encoding='utf8').read(); Q={k:(int(x),int(y),int(w),int(h),float(a),f) for k,x,y,w,h,a,f in re.findall(r'"(\w+)": \[(\d+), (\d+), (\d+), (\d+), ([\d.]+), "(\w+)"\]',src)}
FO={}
def le(p):
    q=oi.ImageBuf(p).get_pixels(oi.FLOAT); return q if q.shape[2]==4 else np.dstack([q,np.ones(q.shape[:2])])
def esc(q,s):
    p=q.copy(); p[...,:3]*=p[...,3:]; b=oi.ImageBuf(np.ascontiguousarray(p.astype(np.float32))); w,h=max(1,round(q.shape[1]*s)),max(1,round(q.shape[0]*s))
    return oi.ImageBufAlgo.resize(b,roi=oi.ROI(0,w,0,h,0,1,0,4)).get_pixels(oi.FLOAT).clip(0,1)
def velho(k):
    x,y,w,h,a,f=Q[k]
    if f not in FO: FO[f]=le(G+f'assets/inimigos/{f}.webp')
    return FO[f][y:y+h,x:x+w],a
cent=lambda q:float((q[...,3].sum(0)*np.arange(q.shape[1])).sum()/q[...,3].sum()); area=lambda q:float(q[...,3].sum())
def pe(q):
    c=np.flatnonzero((q[-max(6,int(q.shape[0]*.06)):,:,3]>.4).any(0)); return (c[0]+c[-1])/2
class Bicho:
    def __init__(s,t):
        s.nome,n,s.w,s.a,s.n,s.g,s.spd,s.stride,s.wind,s.rec,h=t[:11]; s.cic=t[11] if len(t)>11 else (0,s.n); s.flu=len(t)>12; s.id=n
        w0=velho(s.w+str(s.cic[0]))[0]; z=h*D/w0.shape[0]; s.F={}
        ks=[s.w+str(s.cic[0]+i) for i in range(s.cic[1])]; dl=[]; ar=[]
        for k in ks: q,a=velho(k); dl.append(a-cent(q)); ar.append(area(q))
        if s.g: ar=ar+[area(velho(s.a+s.g)[0])]*2
        for k in ks+[s.a+str(i) for i in range(s.n)]: q,a=velho(k); s.F[k]=(esc(q,z),a*z,0)
        nv=[]
        if n=='capanga': nv=[(le(f'{S}/t2/b{i}.png'),0) for i in (1,2,3,4)]+[(le(f'{S}/t2/g{i}.png'),0) for i in (1,1,2,3)]
        else:
            tx=open(f'{S}/q/{n}.txt').read(); bs=[int(b) for b in re.findall(r'y \d+ (\d+) alt',tx)]; nv=[(le(f'{S}/q/{n}_{i}.png'),(sorted(bs[i//4*4:i//4*4+4])[1]-bs[i]) if s.flu else 0) for i in range(8)]
        alvo=np.mean(ar) if n in('arqueiro','rato') else area(velho(s.par(0,0))[0]); e=(alvo/np.mean([area(nv[i][0]) for i in (0,3)]))**.5*(.95 if n=='rato' else 1)
        if n=='capanga': e=.389
        e2=e if n=='carregador' else e*min(1.12,max(.6 if n=='capanga' else .9,(area(nv[0][0])/area(nv[7][0]))**.5))
        dd=float(np.mean(dl)); p0=pe(nv[0][0]); c0=cent(nv[0][0])
        for i,(q,up) in enumerate(nv):
            ax=(cent(q) if s.flu or i>3 else pe(q)-p0+c0); ee=e if i<4 else e2
            s.F[f'n{i}']=(esc(q,ee*z),(ax*ee+dd)*z,up*ee*z)
        s.e=e; s.idle=[0,1,3] if n in('brutamontes','rikishi') else [0,1,2,3]
    def par(s,t,novo):
        if not novo: return s.a+s.g if s.g else s.w+str(s.cic[0])
        c=[.34,.26,.36,.26]; u=t%sum(c[i] for i in range(len(s.idle)))
        for i,k in enumerate(s.idle):
            if u<c[i]: return f'n{k}'
            u-=c[i]
        return 'n0'
    def quadro(s,t,novo):
        T0=1.35; T1=T0+(1.25 if s.spd else 0); T2=T1+.95; x=min(max(t-T0,0),T1-T0)*s.spd
        if t<T0: return s.par(t,novo),x
        if t<T1:
            if novo and t-T0<.11: return 'n4',x
            return s.w+str(s.cic[0]+int(x/s.stride)%s.cic[1]),x
        if t<T2:
            if novo and s.spd and t-T1<.17: return 'n5',x
            return s.par(t-T1,novo),x
        u=t-T2; n9=s.n==9; arq=s.id=='arqueiro'
        if u<s.wind:
            p=u/s.wind
            if novo and arq and p<.5: return ('n4' if p<.25 else 'n5'),x
            if novo and not arq and p<.2: return 'n6',x
            return s.a+str(min(3,int(p*4.2)) if n9 else min(2,int(p*3.2))),x
        u-=s.wind
        if u<.18: return s.a+(('4' if u<.09 else '5') if n9 else ('3' if u<.09 else '4')),x
        u-=.18
        if u<s.rec:
            p=u/s.rec
            if novo and arq: return ('n6' if p<.4 else 'n7' if p<.8 else s.par(0,1)),x
            if novo and p>.68: return 'n7',x
            if n9: return s.a+str(6+min(2,int(p*3))),x
            return (s.a+'5' if u<.15 or novo else s.par(0,novo)),x
        return s.par(u-s.rec,novo),x
class Heroi:
    """Mukuro e Hotaru: parado, corre, freia, parado (os golpes ficam para o lote 2)"""
    flu=False; wind=rec=0
    def __init__(s,n):
        s.id=n; s.F={}; mk=n=='mukuro'; s.nome='Mukuro' if mk else 'Hotaru'; s.spd=560 if mk else 330; s.stride=52 if mk else 60; H0=290 if mk else 175
        g=open(G+f'personagens/{n}.gd',encoding='utf8').read(); s.p,s.r=('NMid','NMr') if mk else ('NHi','NHf')
        for c in(s.p,s.r):
            f=le(G+f'assets/{n}/at_{c}.webp')
            for k,x,w,h,a in re.findall(rf'"({c}\d)": \[(\d+), (\d+), (\d+), ([\d.]+)\]',g):
                x,w,h=int(x),int(w),int(h); z=H0*D/(387 if mk else 220); s.F[k]=(esc(f[:h,x:x+w],z),float(a)*z,0)
        nn=(lambda l,m:[le(f'{S}/t2/{l}{i}.png') for i in range(m)]) if mk else None
        if mk: gr={'i':nn('i',8),'r':nn('r',8),'m':nn('m',6)}; alt={'i':387/np.median([q.shape[0] for q in gr['i']]),'r':375/np.median([q.shape[0] for q in gr['r']]),'m':387*.985/gr['m'][5].shape[0]}
        else: h=[le(f'{S}/q/hotaru_{i}.png') for i in range(8)]; gr={'i':[h[0],h[1],h[3]],'m':h[4:]}; alt={'i':220/660,'m':220/639}
        for l,v in gr.items():
            p0=pe(v[0]); c0=cent(v[0])
            for i,q in enumerate(v): s.F[l+str(i)]=(esc(q,alt[l]*z),(pe(q)-p0+c0 if l=='i' else cent(q))*alt[l]*z,0)
        s.mk=mk
    def par(s,t,novo):
        if novo: return f'i{int(t*5)%8}' if s.mk else 'i%d'%[0,1,1,2,0][int(t*2.6)%5]
        return s.p+(str([0,1,2,3,4,5,4,3,2,1][int(t*2.2)%10]) if s.mk else str([0,0,1,2,0,3,4,5,0][int(t*1.3)%9]))
    def quadro(s,t,novo):
        T0,T1=1.6,3.1; x=min(max(t-T0,0),T1-T0)*s.spd; d=t-T0
        if t<T0: return s.par(t,novo),x
        if t<T1:
            if novo and s.mk: return ('m0' if d<.05 else 'm1' if d<.11 else 'm2' if d<.17 else f'r{(1+int((x-.17*s.spd)/52))%8}'),x
            if novo and d<.12: return 'm0',x
            return s.r+str(int(x/s.stride)%(8 if s.mk else 6)),x
        d=t-T1
        if novo and s.mk and d<.36: return ('m3' if d<.10 else 'm4' if d<.23 else 'm5'),x
        if novo and not s.mk and d<.22: return 'm1',x
        return s.par(d,novo),x
def poe(im,q,ax,cx,ch,esq,dir):
    h,w=q.shape[:2]; x0=round(cx-ax); y0=round(ch-h); a,b=max(esq,x0),min(dir,x0+w); c=max(0,y0); d=min(H,y0+h)
    if b<=a or d<=c: return
    s=q[c-y0:d-y0,a-x0:b-x0]; im[c:d,a:b]=im[c:d,a:b]*(1-s[...,3:])+s[...,:3]
B=np.empty((H,W,3),np.float32); B[:]=(.50,.52,.60)
for c in CH: B[c:c+34]=(.27,.27,.33); B[c:c+3]=(.16,.16,.2)
for c in(COL,2*COL): B[:,c-1:c+1]=(.40,.42,.50)
def quadro(bs,t):
    im=B.copy()
    for j,b in enumerate(bs):
        for l in(0,1):
            k,x=b.quadro(t,l==1); q,ax,up=b.F[k]; e=j*COL
            for m in range(-1,9):
                p=int(m*90-(x*D)%90); a,z=max(0,p),min(COL,p+5)
                if z>a: im[CH[l]+3:CH[l]+34,e+a:e+z]=(.36,.36,.43)
            poe(im,q,ax,e+COL*.47,CH[l]+4-up-(18 if b.flu else 0),e+2,e+COL-2)
    return (im.clip(0,1)*255+.5).astype(np.uint8)
g=int(sys.argv[2]); bs=[Bicho(t) for t in M[g*3:g*3+3]] if g<9 else [Heroi('mukuro'),Heroi('hotaru')]
if len(sys.argv)>3:
    b=[]
    if g==9:
        for bb in bs:
            ks=list(bb.F); im=np.empty((430,len(ks)*230,3),np.float32); im[:]=(.5,.52,.6); H,W=im.shape[:2]
            for i,k in enumerate(ks): q,ax,up=bb.F[k]; poe(im,q,ax,i*230+115,420,0,W)
            b.append(im)
        L=max(i.shape[1] for i in b); b=[np.pad(i,((0,0),(0,L-i.shape[1]),(0,0))) for i in b]; bs=[]
    for bb in bs:
        ks=[bb.w+str(bb.cic[0]),bb.par(0,0),bb.a+'0']+[f'n{i}' for i in range(8)]; im=np.empty((430,len(ks)*300,3),np.float32); im[:]=(.5,.52,.6); H,W=im.shape[:2]
        for i,k in enumerate(ks): q,ax,up=bb.F[k]; poe(im,q,ax,i*300+150,420-up,0,W)
        b.append(im)
    b=np.concatenate(b); o=oi.ImageBuf(oi.ImageSpec(b.shape[1],b.shape[0],3,oi.UINT8)); o.set_pixels(oi.ROI(),np.ascontiguousarray(b)); o.write(f'{S}/lote1/prova{g}.png')
else:
    fo="fontfile='C\\:/Windows/Fonts/arialbd.ttf':fontcolor=white:borderw=3:bordercolor=0x20202a"; f=[f"drawtext={fo}:text='{b.nome}':fontsize=34:x={j*COL+COL//2}-tw/2:y=14" for j,b in enumerate(bs)]+[f"drawtext={fo}:text='ANTES':fontsize=28:x=16:y=60",f"drawtext={fo}:text='DEPOIS':fontsize=28:x=16:y=590"]
    dur=5.2 if g==9 else max((1.35+(1.25 if b.spd else 0)+.95+b.wind+.18+b.rec+.75) for b in bs)
    p=subprocess.Popen(['ffmpeg','-v','error','-y','-f','rawvideo','-pix_fmt','rgb24','-s',f'{W}x{H}','-r','30','-i','-','-vf',','.join(f),'-c:v','libx264','-crf','19','-pix_fmt','yuv420p',f'{S}/lote1/g{g}.mp4'],stdin=subprocess.PIPE)
    for i in range(int(dur*30)): p.stdin.write(quadro(bs,i/30).tobytes())
    p.stdin.close(); p.wait(); print('ok',g,round(dur,1))
