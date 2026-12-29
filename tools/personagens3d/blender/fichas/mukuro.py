"""Mukuro: chapéu de palha, cabelo branco comprido, cachecol, quimono azul rasgado, hakama e katana na cintura."""
MX='pacotes/'
# nome: (arquivo do Mixamo, giro, mãos, é ciclo)
ACOES={'parado':('pose',48,SOLTA,True),'corre':(MX+'aventura/running',74,SOLTA,True),'anda':(MX+'aventura/walking',70,SOLTA,True),
 'corte1':(MX+'espada_grande/great sword slash (3)',62,DUAS,False),'corte2':(MX+'espada_grande/great sword slash (2)',62,DUAS,False),'corte3':(MX+'espada_grande/great sword slash (5)',62,DUAS,False)}
DESEMBAINHADA=ACAO.startswith('corte')
def pecas():
    global cal,cas
    esconde(coberto()); cal,p1=saia(1.02,.115,(.172,.300),(.136,.235),22,.05); cas,p2=tronco('quimono','roupa',.022,.080,1.98,.95,0,21); tronco('camisa','camisa',.010,0,.6,1.13,.026,5)
    LISAS.extend([cal,cas]); colisao(); tecido(cal,p1,.35,.12,0,True); tecido(cas,p2,.3,.06,.06)
    faixa_cintura(.955,1.062,.184,.150,'vermelho')
    sandalias(); cabeca_mukuro(); cachecol()
def cabeca_mukuro():
    ids,fs=recorte((cb>.5)&(z>1.49)&((y>-.045)|(z>1.635))&~((ax>.064)&(z<1.60)&(y<.0))); q=suaviza(B0[ids]+N0[ids]*.014,fs,6); rigido(objeto('cabelo',q,fs,'cabelo'),'cabeca')
    r=random.Random(3)
    for i in range(17):      # cabelo comprido em mechas grandes, solto atrás
        a=-1.35+2.7*i/16+r.uniform(-.06,.06); ro=V((math.sin(a)*.078,-.045+math.cos(a)*.095,1.60+r.uniform(-.05,.05))); c=r.uniform(.26,.46); ab=r.uniform(.10,.30); la=r.uniform(-.03,.03)
        mecha(i,[ro+V((math.sin(a)*.03*t+la*t,ab*math.sin(t*1.6)+.012*math.sin(t*7+i),-c*t)) for t in [k/11 for k in range(12)]],r.uniform(.042,.062),osso='rabo')
    for s in (1,-1):      # mechas ao lado do rosto
        for k,(yy,c,l,x0) in enumerate([(-.074,.20,.017,.080),(-.040,.27,.026,.086)]):
            mecha(60+k,[V((s*(x0+.010*math.sin(t*3+k)),yy-.016*math.sin(t*2.4),1.625-c*t)) for t in [j/9 for j in range(10)]],l)
    # chapéu: cone largo, levemente curvo, barra lascada
    n,k=16,72; vs=[];fs=[];rep=[];co=[]
    for i in range(n+1):
        t=i/n; R_=.012+.300*t; zz=1.812-.176*t**.94-.010*t*t
        for j in range(k): q=2*math.pi*j/k; vs.append((math.cos(q)*R_,-.035+math.sin(q)*R_,zz)); rep.append((q/6.283,t,4.)); co.append((t-(.99-.34*max(0,rasgo(np.array([q]),33,19)[0]-.62)))*.3)
    for i in range(n):
        for j in range(k): fs.append((i*k+j,i*k+(j+1)%k,(i+1)*k+(j+1)%k,(i+1)*k+j))
    o=objeto('chapeu',vs,fs,'palha',rep=np.array(rep),corte=np.array(co)); m=o.modifiers.new('esp','SOLIDIFY'); m.thickness=.007; m.offset=-1; rigido(o,'cabeca')
    for s in(1,-1):
        vs,fs=tubo([V((s*(.10-.055*t*t),-.055-.045*t,1.655-.185*t)) for t in [i/8 for i in range(9)]],.0035,5); rigido(objeto('fita',vs,fs,'cachecol'),'cabeca')
def cachecol():
    c=V((0,-.008,1.435))
    for v,(ra,rb,gr,h,inc_) in enumerate([(.108,.098,.036,.0,.10),(.098,.092,.033,.040,-.10),(.118,.104,.030,-.034,.22)]):
        cam_=[c+V((math.cos(t)*ra,math.sin(t)*rb,h+math.sin(t)*inc_*.12+.006*math.sin(3*t+v))) for t in an]; vs,fs=tubo(cam_,(gr*.72,gr),10,True)
        o=objeto('cachecol',vs,fs,'cachecol',rep=np.array([(i//10/40*3,(i%10)/10*2,8+v) for i in range(400)],float)); w=np.zeros((len(vs),len(nomes))); w[:,nomes.index('peito')]=.65; w[:,nomes.index('pescoco')]=.35; veste(o,w)
P=dict(quadril=V((-.01,0,.872)),q=eul(g(38),g(1)),b=eul(g(40),g(2)),p=eul(g(42),g(5)),pc=eul(g(46),g(6)),cb=eul(g(50),g(4)),
  pe={'D':(V((-.13,-.07,.095)),V((-.1,-1,.1)),V((-.18,-1,0))),'E':(V((.15,.03,.095)),V((1,-.7,.2)),V((.93,-.42,0)))},
  pega={},solto={'D':(V((-.255,-.13,.85)),V((-.5,.8,-.1)),V((.10,-.12,-1)),V((.75,-.6,0)))},cot={'E':V((.30,.55,-1))},fecha={'D':.55})
def bainha_de(quad):
    """boca e direção da bainha, na cintura, à esquerda dele"""
    d=(quad.to_quaternion()@V((.43,-.745,.50))).normalized(); return quad@V((.165,-.190,1.045)),d
def quadril_de(p): return M.Translation(p['quadril'])@p['q'].to_matrix().to_4x4()@M.Translation(-V((0,-.01,.89)))
def segura(p): bo,d=bainha_de(quadril_de(p)); p['pega']={'E':(d,bo-d*.035)}; return p
segura(P); ENQ=(2.0,.93)
GUARDA=dict(quadril=V((.015,0,.745)),q=eul(g(18),g(8)),b=eul(g(17),g(14),g(4)),p=eul(g(17),g(21),g(6)),pc=eul(g(34),g(26),g(8)),cb=eul(g(48),g(15),g(6)),
  pe={'D':(V((-.38,-.10,.103)),V((-.75,-1,.25)),V((-.45,-.9,0))),'E':(V((.36,.08,.103)),V((1,-.75,.3)),V((.93,-.38,0)))},
  mao=V((-.05,-.34,.955)),fio=V((.87,-.10,.47)).normalized(),cot={'D':V((-1,.25,-.45)),'E':V((.9,-.1,-.75))})
def viva(acao,f):
    """parado: respira devagar, o peso balança e a cabeça acompanha"""
    w=2*math.pi*f; s=math.sin; p=dict(P)
    p.update(quadril=P['quadril']+V((.008*s(w),0,-.004*(1-math.cos(2*w)))),b=P['b']@Q((1,0,0),.010*s(2*w-.3)),p=P['p']@Q((1,0,0),.022*s(2*w-.7))@Q((0,0,1),.012*s(w)),pc=P['pc']@Q((1,0,0),-.014*s(2*w-1)),cb=P['cb']@Q((1,0,0),-.02*s(2*w-1.4))@Q((0,0,1),.03*s(w-.8)))
    return segura(p)
ACOES['parado']=('pose',60,SOLTA,True)
def adornos():
    D0=DF; quad=D0['quadril']
    # bainha do lado esquerdo da cintura: cabo para a frente, ponta para trás e para baixo
    fr_,d=bainha_de(quad); barra_(fr_-d*.78,fr_,(.015,.023),'bainha','bainha',12,16,-.015); barra_(fr_-d*.80,fr_-d*.77,(.017,.025),'ouro','ponteira',10,3)
    for o in [o for o in sc.objects if o.name.startswith(('bainha','ponteira'))]: prende(o,'quadril')
    if DESEMBAINHADA: espada(PG['mao'],PG['fio'],'maoD',DG,.72)
    else: espada(fr_+d*.07,-d,'quadril',lamina=False)
    fr=quad@V((-.02,-.195,1.02)); tira(fr,-.035,.27,1,-.012,'vermelho',larg=.020,abre=.010); tira(fr,.040,.31,2,-.008,'vermelho',larg=.020,abre=.010)
    vs,fs=tubo([fr+V((-.034,-.005,.0)),fr+V((0,-.022,.004)),fr+V((.034,-.005,.0))],lambda t:.024*(.7+.5*math.sin(t*3.14)),10); prende(objeto('no',vs,fs,'vermelho'),'quadril')
    # pontas do cachecol: uma cai na frente, outra voa atrás
    pe_=D0['peito']; f1=pe_@V((-.065,-.135,1.395)); tira(f1,-.01,.30,3,-.02,'cachecol','peito',.030,.012,desce=lambda t:V((0,-.030*math.sin(t*2),-.27*t)))
    f2=pe_@V((-.02,.115,1.43)); tira(f2,0,.5,4,.0,'cachecol','peito',.042,.020,desce=lambda t:V((-.40*t,.04*t,.03*math.sin(t*6)-.26*t*t)))
