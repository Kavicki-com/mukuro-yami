"""Hotaru, 7 anos: chanel preto com franja reta, quimono lilás de flores, obi roxo com laço atrás, descalça."""
LUZ=(.45,.75,.95); QUADRO=(.59,1.34)
def pecas():
    tira_faces(corpo,lambda v,m:'Shoes' in m)
    n=len(corpo.data.vertices); p=np.empty(n*3); corpo.data.vertices.foreach_get('co',p); p=p.reshape(-1,3); qm=np.zeros(n,bool); nm=[m.name for m in corpo.data.materials]
    for f in corpo.data.polygons:
        if 'Tops' in nm[f.material_index]: qm[list(f.vertices)]=True
    ax=np.abs(p[:,0]); t=rampa(ax,.12,.33)*qm; c=qm*(1-rampa(ax,.10,.15))*(1-rampa(p[:,2],.70,.80)); z0=p[:,2].copy()
    for k,o_ in((1,.016),(2,.805)): p[:,k]=o_+(p[:,k]-o_)*(1+.55*t)          # manga larga
    p[:,0]*=1+c*(.16+.10*rampa(-z0,-.5,-.1)); p[:,1]=-.01+(p[:,1]+.01)*(1+c*(.22+.12*rampa(-z0,-.5,-.1))); corpo.data.vertices.foreach_set('co',p.ravel())      # corpinho de criança
    cinta(.535,.655,.120,.116,'obi',cy=-.012,voltas=2)
    # laço atrás
    for s in(1,-1):
        vs,fs=tubo([V((s*(.008+.095*math.sin(t*math.pi*.5)),.122+.030*math.sin(t*math.pi),.605+.018*t)) for t in [i/12 for i in range(13)]],lambda t:(.018+.040*t**.7,.012+.022*math.sin(t*math.pi)),12); veste(objeto('laco',vs,fs,'obi'),'C_Hips')
        fita('laco_ponta',lambda t,s=s:(s*(.012+.045*t),.118+.030*math.sin(t*2.5),.590-.17*t),(1,0,0),lambda t:.022+.012*t,'obi',3+s,'C_Hips',dente=.03,onda=.006)
    bloco((-.022,.128,.605),(.022,.128,.605),(.026,.022),'obi','C_Hips')
    # flores na barra e nas mangas
    r=random.Random(7)
    for i in range(16):
        a=-2.6+5.2*i/15; z=.13+r.uniform(0,.15); d=V((math.sin(a),-math.cos(a),0)); ok,p,nr,_=corpo.ray_cast(V((0,0,z))+d*.6,-d)
        if not ok: continue
        u=nr.cross(V((0,0,1))).normalized(); w=nr.cross(u); R=r.uniform(.011,.016); vs=[p+nr*.002]+[p+nr*.002+(u*math.cos(t)+w*math.sin(t))*R*(1 if j%2 else .5) for j,t in enumerate([j*math.pi/5 for j in range(10)])]
        o=objeto('flor',vs,[(0,1+j,1+(j+1)%10) for j in range(10)],'camisa'); s=.5+.5*math.tanh(p.x*18); u_=np.ones(11); veste(o,{'L_LowerLeg':u_*s,'R_LowerLeg':u_*(1-s)})
def pose():
    gira('C_Neck',(1,0,0),3); gira('C_Head',(1,0,0),2); expressao(MTH_Fun=.35)
    membro('L_UpperLeg','L_LowerLeg','L_Foot',(.056,-.012,.056),(.1,-1,0)); membro('R_UpperLeg','R_LowerLeg','R_Foot',(-.054,.012,.056),(-.1,-1,0))
    dedos('L',22,-20); dedos('R',22,-20)
    membro('L_UpperArm','L_LowerArm','L_Hand',(.040,-.150,.515),(.9,.5,-.3)); aponta('L_Hand','L_Middle1',(-.55,-.35,-.75))
    membro('R_UpperArm','R_LowerArm','R_Hand',(-.040,-.165,.515),(-.9,.5,-.3)); aponta('R_Hand','R_Middle1',(.55,-.35,-.75))
