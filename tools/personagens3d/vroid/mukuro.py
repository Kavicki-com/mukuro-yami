"""Mukuro, 28 anos: chapéu de palha, cabelo branco sem franja, barba rala, cachecol, quimono azul rasgado, hakama e katana."""
LUZ=(.45,.75,.95); QUADRO=(1.02,2.32)
def pecas():
    boneco_de_choque()
    tira_faces(corpo,lambda v,m:'Shoes' in m); waraji()
    refina(corpo,lambda v,m:'Tops' in m and abs(v.x)>.52)
    n=len(corpo.data.vertices); p=np.empty(n*3); corpo.data.vertices.foreach_get('co',p); p=p.reshape(-1,3); q=p.copy()
    qm=np.zeros(n,bool); nm=[m.name for m in corpo.data.materials]
    for f in corpo.data.polygons:
        if 'Tops' in nm[f.material_index]: qm[list(f.vertices)]=True
    ax=np.abs(p[:,0]); t=rampa(ax,.26,.74)*qm; cy,cz=.033,1.621; an=np.arctan2(p[:,2]-cz,p[:,1]-cy)
    for k,c in((1,cy),(2,cz)): q[:,k]=c+(p[:,k]-c)*(1+.45*t)      # manga mais larga na boca
    corpo.data.vertices.foreach_set('co',q.ravel()); co=np.where(qm&(ax>.3),ax-(.742-.17*rasgo(an+np.sign(p[:,0]),12,13)),-1.); corta(corpo,co>0)
    tira_faces(corpo,lambda v,m:('Tops' in m and v.z<1.12 and abs(v.x)<.24) or ('SKIN' in m and .55<v.z<1.36 and abs(v.x)<.3) or ('SKIN' in m and .25<abs(v.x)<.62 and v.z>1.4))
    cal,pin=saia(1.24,.17,(.176,.38),(.138,.31),cy=.0,pregas=12,fundo=.09,dentes=.17); tecido(cal,np.maximum(pin,.05),.30,1.2,.0,queda=.6)
    cinta(1.125,1.262,.208,.172,'obi',cy=0)
    # chapéu
    n_,k=18,84; vs=[];rep=[];co=[]
    for i in range(n_+1):
        t=i/n_; R=.012+.345*t; z=2.165-.180*t**.95-.012*t*t
        for j in range(k): a=2*math.pi*j/k; vs.append((math.cos(a)*R,.02+math.sin(a)*R,z+math.sin(a)*R*.16)); rep.append((j/k,t,0)); co.append((t-(.99-.34*max(0,float(rasgo(np.array([a]),33,19)[0])-.55)))*.3)
    o=objeto('chapeu',vs,grade(n_,k),'palha',rep=np.array(rep),corte=np.array(co)); m=o.modifiers.new('esp','SOLIDIFY'); m.thickness=.009; m.offset=-1; veste(o,'C_Head')
    # cachecol: três voltas e duas pontas
    an=[2*math.pi*i/40 for i in range(40)]
    for v,(ra,rb,gr,h,inc) in enumerate([(.128,.114,.042,.0,.10),(.116,.106,.036,.040,-.10),(.146,.126,.036,-.040,.22)]):
        vs,fs=tubo([V((math.cos(a)*ra,.028+math.sin(a)*rb,1.632+h+math.sin(a)*inc*.12+.008*math.sin(3*a+v))) for a in an],(gr*.72,gr),10,True)
        o=objeto('cachecol',vs,fs,'cachecol'); u=np.ones(len(vs)); veste(o,{'C_UpperChest':u*.6,'C_Neck':u*.4})
    fita('ponta1',lambda t:frente(-.105-.012*t,1.625-.34*t,.030),(1,.1,0),lambda t:.045+.012*t,'cachecol',3,'C_UpperChest')
    fita('ponta2',lambda t:(-.05-.20*t,.13+.46*t,1.66+.035*math.sin(t*6)-.30*t*t),(.2,.1,1),lambda t:.045+.035*t,'cachecol',4,'C_UpperChest',onda=.025)
    # gola cruzada: a da esquerda dele por cima
    fita('gola2',lambda t:frente(-.060+.058*t,1.61-.145*t,.004),(1,0,.45),lambda t:.021,'camisa',5,'C_UpperChest',dente=0,onda=0)
    fita('gola1',lambda t:frente(.075-.185*t,1.62-.385*t,.009),(1,0,-.45),lambda t:.024,'camisa',6,'C_UpperChest',dente=0,onda=0)
    # mechas soltas ao vento, por cima do cabelo do VRoid
    r=random.Random(5)
    for i in range(15):
        a=-1.2+2.4*i/14; ro=V((math.sin(a)*.085,.045+math.cos(a)*.075,1.90+r.uniform(-.07,.03))); c=r.uniform(.24,.46); ab=r.uniform(.22,.42); la=r.uniform(-.05,.05); lg=r.uniform(.026,.042); k=13
        cam=[ro+V((math.sin(a)*.05*t+la*t,ab*math.sin(t*1.5)+.014*math.sin(t*7+i),-c*t**1.15+.02*math.sin(t*5+i))) for t in [j/k for j in range(k+1)]]
        vs,fs=tubo(cam,lambda t:(lg*(math.sin(math.pi*min(1,.3+t*.7))**.8+.02)*(1-t)**.4+.0008,lg*.4*(1-t)+.0008),6); veste(objeto('mecha',vs,fs,'cabelo',rep=np.full((len(vs),3),.86)),'C_Head')
    # nó e pontas do obi
    for s,l,e in((-.028,.27,3),(.034,.31,4)): fita('obi_ponta',lambda t,s=s,l=l:(-.03+s*(1+1.1*t),-.176-.075*t-.02*math.sin(t*3),1.185-l*t),(1,0,0),lambda t:.021+.012*t,'obi',e,'C_Hips',onda=.006)
    bloco((-.066,-.172,1.19),(.006,-.172,1.19),lambda t:(.026*(.7+.5*math.sin(t*3.14)),.030*(.7+.5*math.sin(t*3.14))),'obi','C_Hips')
    # katana na cintura, à esquerda dele
    global BOCA,DIR; DIR=V((.30,-.80,.46)).normalized(); BOCA=V((.198,-.13,1.215)); b,d=BOCA,DIR
    bloco(b-d*.80,b,(.017,.026),'bainha','C_Hips',curva=-.015); bloco(b-d*.83,b-d*.785,(.019,.028),'ouro','C_Hips'); bloco(b-d*.01,b+d*.025,(.020,.029),'ouro','C_Hips')
    bloco(b+d*.030,b+d*.040,(.046,.050),'ouro','C_Hips',n=20); bloco(b+d*.040,b+d*.31,(.015,.021),'cabo','C_Hips'); bloco(b+d*.305,b+d*.33,(.017,.023),'ouro','C_Hips')
def pose():
    PB[B('C_Hips')].location=PB[B('C_Hips')].bone.matrix_local.to_quaternion().inverted()@V((0,0,-.022)); bpy.context.view_layer.update()
    gira('C_Spine',(1,0,0),3); gira('C_Neck',(1,0,0),5); gira('C_Head',(1,0,0),1); gira('C_Head',(0,0,1),-6)
    membro('L_UpperLeg','L_LowerLeg','L_Foot',(.15,-.13,.186),(.35,-1,0)); membro('R_UpperLeg','R_LowerLeg','R_Foot',(-.14,.09,.186),(-.45,-1,0))
    aponta('L_Foot','L_ToeBase',(.10,-.16,-.089)); aponta('R_Foot','R_ToeBase',(-.09,-.15,-.089))
    dedos('L',62,-45); dedos('R',20,-28); gira('L_Shoulder',(0,1,0),6); gira('R_Shoulder',(0,1,0),-6)
    membro('L_UpperArm','L_LowerArm','L_Hand',BOCA+V((.055,-.015,.06)),(.8,.8,-.35)); aponta('L_Hand','L_Middle1',(-.35,-.62,-.45))
    membro('R_UpperArm','R_LowerArm','R_Hand',(-.335,-.045,1.10),(-.6,.8,-.2)); aponta('R_Hand','R_Middle1',(.05,-.10,-1))
    for b in PB:
        if b.name.startswith('J_Sec_Hair1_') : gira(b.name,(1,0,0),17)
        elif b.name.startswith('J_Sec_Hair') and not b.name.endswith('end'): gira(b.name,(1,0,0),9)
