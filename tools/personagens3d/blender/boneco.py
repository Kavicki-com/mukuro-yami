"""Personagens do jogo no Blender: corpo CC0 do Blender Studio (corpo.blend), esqueleto, roupa simulada e movimento do Mixamo.
Uso: blender --background corpo.blend --python boneco.py -- <pasta> <altura> <ficha> [acao] [a:b:passo] [seco]
ficha = arquivo em fichas/ com as peças, a pose e as ações do personagem. Sem ação (ou "pose") fotografa a pose da arte.
Eixos: x = direita da tela, z = cima, a câmera olha de -y. No repouso o corpo olha para a câmera."""
import bpy,sys,math,time,random,addon_utils
import numpy as np
from mathutils import Vector as V,Matrix as M,Quaternion as Q
from mathutils.kdtree import KDTree
A=sys.argv[sys.argv.index('--')+1:]; SAI=A[0]; ALT=int(A[1]) if len(A)>1 else 1000
FICHA=A[2]; ACAO=A[3] if len(A)>3 and A[3]!='pose' else ''; FAIXA=[int(i) for i in A[4].split(':')] if len(A)>4 and ':' in A[4] else None; SECO='seco' in A
import os; AQUI=os.path.dirname(os.path.abspath(__file__)); MIXAMO='C:/Users/aluga.com/Documents/mixamo/'
g=math.radians; SOLTA='solta'; DUAS='duas'; UMA='uma'
T0=time.time()
def log(*a): print('LOG',round(time.time()-T0,1),*a,flush=True)
sc=bpy.context.scene
for o in list(sc.objects):
    if o.name!='realistic': bpy.data.objects.remove(o)
corpo=sc.objects['realistic']; corpo.name='pele'
IDS=['pele','roupa','calca','faixa_perna','faixa_braco','vermelho','cabelo','mascara','palha','lamina','bainha','ouro','cabo','camisa','cachecol','olho']
MAT={}
def material(n):
    m=bpy.data.materials.new(n); m.use_nodes=True; t=m.node_tree; t.nodes.clear(); N=t.nodes.new
    s=N('ShaderNodeOutputMaterial'); d=N('ShaderNodeBsdfDiffuse'); d.inputs[0].default_value=(.8,.8,.8,1)
    at=N('ShaderNodeAttribute'); at.attribute_name='rep'; ao=N('ShaderNodeOutputAOV'); ao.aov_name='rep'; 
    ai=N('ShaderNodeOutputAOV'); ai.aov_name='mid'; 
    c=N('ShaderNodeAttribute'); c.attribute_name='corte'; g=N('ShaderNodeMath'); g.operation='GREATER_THAN'; g.inputs[1].default_value=0; t.links.new(c.outputs['Fac'],g.inputs[0])
    tr=N('ShaderNodeBsdfTransparent'); mx=N('ShaderNodeMixShader'); t.links.new(g.outputs[0],mx.inputs[0]); t.links.new(d.outputs[0],mx.inputs[1]); t.links.new(tr.outputs[0],mx.inputs[2]); t.links.new(mx.outputs[0],s.inputs[0])
    # parte rasgada não pode somar nos passes
    op=N('ShaderNodeMath'); op.operation='SUBTRACT'; op.inputs[0].default_value=1; t.links.new(g.outputs[0],op.inputs[1])
    mi=N('ShaderNodeMath'); mi.operation='MULTIPLY'; mi.inputs[1].default_value=IDS.index(n)+1; t.links.new(op.outputs[0],mi.inputs[0]); t.links.new(mi.outputs[0],ai.inputs[1])
    sv=N('ShaderNodeVectorMath'); sv.operation='SCALE'; t.links.new(at.outputs['Vector'],sv.inputs[0]); t.links.new(op.outputs[0],sv.inputs['Scale']); t.links.new(sv.outputs[0],ao.inputs[0])
    MAT[n]=m
for n in IDS: material(n)
def pts(me):
    v=np.empty(len(me.vertices)*3); me.vertices.foreach_get('co',v); return v.reshape(-1,3)
def nor(me):
    v=np.empty(len(me.vertices)*3); me.vertices.foreach_get('normal',v); return v.reshape(-1,3)
def attr(me,nome,val):
    a=me.attributes.new(nome,'FLOAT_VECTOR' if val.ndim==2 else 'FLOAT','POINT'); a.data.foreach_set('vector' if val.ndim==2 else 'value',val.astype(np.float32).ravel())
def objeto(n,vs,fs,mat,rep=None,corte=None,liso=True):
    me=bpy.data.meshes.new(n); me.from_pydata([tuple(map(float,p)) for p in vs],[],[tuple(map(int,f)) for f in fs]); me.update()
    attr(me,'rep',np.array(vs if rep is None else rep,float)); attr(me,'corte',np.full(len(vs),-1.) if corte is None else corte)
    for p in me.polygons: p.use_smooth=liso
    o=bpy.data.objects.new(n,me); sc.collection.objects.link(o); me.materials.append(MAT[mat]); return o
def suaviza(vs,fs,n,fixo=None,f=.5):
    e=np.array([(q[i],q[(i+1)%len(q)]) for q in fs for i in range(len(q))]); e=np.vstack([e,e[:,::-1]])
    g=np.bincount(e[:,0],minlength=len(vs)).clip(1)[:,None]
    for _ in range(n):
        s=np.zeros_like(vs); np.add.at(s,e[:,0],vs[e[:,1]]); w=vs+(s/g-vs)*f
        if fixo is not None: w[fixo]=vs[fixo]
        vs=w
    return vs
def recorte(ok):
    """faces do corpo com todos os vértices em ok"""
    fs=[list(p.vertices) for p in corpo.data.polygons if all(ok[i] for i in p.vertices)]
    ids=sorted({i for f in fs for i in f}); mp={i:k for k,i in enumerate(ids)}
    return np.array(ids),[[mp[i] for i in f] for f in fs]
B0=pts(corpo.data); N0=nor(corpo.data)
# ---------- esqueleto (sem pais: cada osso recebe a deformação já no mundo) ----------
J={'q':V((0,-.01,.93)),'c1':V((0,-.005,1.06)),'c2':V((0,0,1.2)),'pe':V((0,.02,1.42)),'cb':V((0,-.03,1.50)),'tp':V((0,-.04,1.68))}
OS={'quadril':(V((0,-.01,.84)),J['c1']),'barriga':(J['c1'],J['c2']),'peito':(J['c2'],J['pe']),'pescoco':(J['pe'],J['cb']),'cabeca':(J['cb'],J['tp'])}
DED={'ind':((.411,-.132,.811),(.420,-.165,.743)),'med':((.413,-.109,.806),(.427,-.142,.719)),'ane':((.411,-.085,.801),(.425,-.107,.716)),'min':((.407,-.065,.797),(.419,-.063,.724))}
for l,s in (('E',1),('D',-1)):
    k=lambda x,y,z:V((s*x,y,z))
    OS['clav'+l]=(k(.03,.01,1.39),k(.165,.015,1.36)); OS['braco'+l]=(k(.175,.015,1.35),k(.283,.012,1.10)); OS['ante'+l]=(k(.283,.012,1.10),k(.372,-.065,.875)); OS['mao'+l]=(k(.372,-.065,.875),k(.411,-.098,.806))
    for n,(a,b) in DED.items():
        a,b=k(*a),k(*b); m=[a+(b-a)*t for t in (0,.42,.72,1)]
        for i in range(3): OS[f'{n}{i}{l}']=(m[i],m[i+1])
    m=[k(.366,-.095,.862),k(.360,-.128,.848),k(.364,-.152,.826),k(.368,-.176,.803)]
    for i in range(3): OS[f'pol{i}{l}']=(m[i],m[i+1])
    OS['coxa'+l]=(k(.09,-.005,.89),k(.132,.0,.485)); OS['canela'+l]=(k(.132,.0,.485),k(.172,.05,.085)); OS['pe'+l]=(k(.172,.03,.06),k(.185,-.12,.02))
OS['rabo']=(V((0,.085,1.675)),V((0,.25,1.70)))
ad=bpy.data.armatures.new('ossos'); arm=bpy.data.objects.new('ossos',ad); sc.collection.objects.link(arm)
bpy.context.view_layer.objects.active=arm; bpy.ops.object.mode_set(mode='EDIT')
for n,(a,b) in OS.items(): e=ad.edit_bones.new(n); e.head=a; e.tail=b
bpy.ops.object.mode_set(mode='OBJECT')
for o in sc.objects: o.select_set(False)
ad.bones['rabo'].use_deform=False
corpo.select_set(True); arm.select_set(True); bpy.context.view_layer.objects.active=arm
bpy.ops.object.parent_set(type='ARMATURE_AUTO'); corpo.modifiers[-1].use_deform_preserve_volume=True; ad.bones['rabo'].use_deform=True
W=np.zeros((len(B0),len(OS))); nomes=list(OS); gi={g.index:nomes.index(g.name) for g in corpo.vertex_groups}
for v in corpo.data.vertices:
    for g in v.groups: W[v.index,gi[g.group]]=g.weight
log('pesos; sem peso:',int((W.sum(1)<.01).sum()))
# a cabeça e as mãos não podem puxar o resto
W/=W.sum(1,keepdims=True).clip(1e-6)
attr(corpo.data,'rep',B0); attr(corpo.data,'corte',np.full(len(B0),-1.)); corpo.data.materials.clear(); corpo.data.materials.append(MAT['pele'])
for p in corpo.data.polygons: p.use_smooth=True
def veste(o,w,suave=0):
    """prende a peça nos ossos com a tabela w (vértice x osso)"""
    for j,n in enumerate(nomes):
        q=np.nonzero(w[:,j]>.003)[0]
        if len(q):
            g=o.vertex_groups.new(name=n)
            for i in q: g.add([int(i)],float(w[i,j]),'REPLACE')
    m=o.modifiers.new('ossos','ARMATURE'); m.object=arm; m.use_deform_preserve_volume=True
def rigido(o,osso):
    w=np.zeros((len(o.data.vertices),len(nomes))); w[:,nomes.index(osso)]=1; veste(o,w)
def rampa(x,a,b): t=np.clip((x-a)/(b-a),0,1); return t*t*(3-2*t)
rng=np.random.default_rng(4)
def rasgo(ang,sem,n=9):
    r=np.random.default_rng(sem); x=(ang/(2*math.pi)%1)*n; i=x.astype(int); h=r.random(n+1); h[-1]=h[0]; f=x-i
    return h[i%n]*(1-f)+h[(i+1)%(n+1)]*f+.35*np.abs(((ang*7)%1.)-.5)
ax=np.abs(B0[:,0]); sg=np.sign(B0[:,0]); z=B0[:,2]
def seg(p,a,b):
    d=b-a; t=((p-a)@d)/(d@d); return t,a+np.clip(t,0,1.0)[:,None]*d
BR=[np.array(OS['bracoE'][0]),np.array(OS['bracoE'][1]),np.array(OS['anteE'][1])]
Pm=np.c_[ax,B0[:,1],B0[:,2]]
t1,c1=seg(Pm,BR[0],BR[1]); t2,c2=seg(Pm,BR[1],BR[2])
no_braco=W[:,[nomes.index(n) for n in nomes if n[:4] in('brac','ante') or n[:3] in('mao','ind','med','ane','min','pol')]].sum(1)
comp=np.where(t2>0,1+t2,t1)             # 0 ombro, 1 cotovelo, 2 punho
cen=np.where((t2>0)[:,None],c2,c1); cen=np.c_[cen[:,0]*sg,cen[:,1:]]
# ---------- calça: folgada, presa na cintura e na canela ----------
PE=[np.array(OS['coxaE'][0]),np.array(OS['coxaE'][1]),np.array(OS['canelaE'][1])]
u1,p1=seg(Pm,PE[0],PE[1]); u2,p2=seg(Pm,PE[1],PE[2]); pc=np.where((u2>0)[:,None],p2,p1); pc=np.c_[pc[:,0]*sg,pc[:,1:]]
def calca(larg=.078,fim=.29,presa=True,sem=3,cima=.012):
    """presa = junta na canela; solta = hakama aberta e rasgada na barra"""
    ids,fs=recorte((z>fim)&(z<1.05)&(no_braco<.2))
    p=B0[ids].copy(); zz=p[:,2]; c=pc[ids]; r=p-c; r[:,2]=0; L=np.linalg.norm(r,axis=1).clip(.02); dd=r/L[:,None]
    f=larg*rampa(zz,.31,.44)*(1-.55*rampa(zz,.62,.86))+.006 if presa else larg*(1-rampa(zz,fim,.90))+.012
    perna=1-rampa(zz,.76,.88)
    q=p+dd*(f*perna)[:,None]+N0[ids]*(cima+.02*(1-perna))[:,None]
    lado=np.sign(c[:,0]); m=zz<.80; q[m,0]=np.where(lado[m]*q[m,0]<.006,lado[m]*.006,q[m,0])
    q=suaviza(q,fs,6 if presa else 14,(zz>1.0)|(zz<fim+.03))
    an_=np.arctan2(r[:,1],r[:,0]); cr=None if presa else (fim+.02+.075*rasgo(an_+lado*1.3,sem,11))-zz
    o=objeto('calca',q,fs,'calca',rep=np.c_[an_*.11+c[:,0]*2,p[:,1],zz] if not presa else None,corte=cr); w=W[ids].copy()
    veste(o,w)
    pin=np.clip(rampa(zz,.86,.96)+(1-rampa(zz,.315,.345) if presa else 0),0,1)
    return o,pin
def saia(topo=1.03,barra=.115,rx=(.150,.262),ry=(.115,.205),pregas=13,fundo=.035,dentes=.085,sem=6,mat='calca'):
    """hakama ou barra de quimono: um pano só em volta das duas pernas, com pregas e barra rasgada"""
    n,k=46,132; vs=[];fs=[];rep=[];co=[];wt=np.zeros(((n+1)*k,len(nomes))); ix=nomes.index
    rs=rasgo(np.linspace(0,2*math.pi,k,endpoint=False),sem,17)
    for i in range(n+1):
        t=i/n; zz=topo-(topo-barra)*t
        for j in range(k):      # costura atrás, fechada
            a=2*math.pi*j/k+math.pi/2; e=t**.8; pr=1+fundo*e*(2*abs((a*pregas/(2*math.pi))%1-.5)*2-1)
            x_=math.cos(a)*(rx[0]+(rx[1]-rx[0])*e)*pr; y_=-.012+math.sin(a)*(ry[0]+(ry[1]-ry[0])*e)*pr+.03*e; q=i*k+j
            vs.append((x_,y_,zz)); rep.append((j/k*.7,.5,zz)); co.append((barra+dentes*rs[j%k])-zz)
            pe_=rampa(np.array([-zz]),-.92,-.60)[0]; jo=rampa(np.array([-zz]),-.56,-.38)[0]; s_=rampa(np.array([x_]),-.10,.10)[0]
            wt[q,ix('quadril')]=1-pe_
            for l_,v_ in(('E',s_),('D',1-s_)): wt[q,ix('coxa'+l_)]=pe_*v_*(1-jo); wt[q,ix('canela'+l_)]=pe_*v_*jo
    for i in range(n):
        for j in range(k): fs.append((i*k+j,i*k+(j+1)%k,(i+1)*k+(j+1)%k,(i+1)*k+j))
    o=objeto('saia',vs,fs,mat,rep=np.array(rep),corte=np.array(co)); veste(o,wt); zz=np.array(vs)[:,2]
    return o,rampa(zz,.84,.95)
def faixa_cintura(z0,z1,rx,ry,mat,osso='quadril',voltas=3):
    """obi: faixa oval em volta da cintura, com as voltas do pano marcadas"""
    n,k=voltas*4,64; vs=[];fs=[];rep=[]
    for i in range(n+1):
        t=i/n; b=.006*abs(math.sin(t*math.pi*voltas))
        for j in range(k): q=2*math.pi*j/k; vs.append((math.cos(q)*(rx+b),-.012+math.sin(q)*(ry+b),z0+(z1-z0)*t+.006*math.sin(q*2+t*3))); rep.append((j/k,t*.5,6))
    for i in range(n):
        for j in range(k): fs.append((i*k+j,i*k+(j+1)%k,(i+1)*k+(j+1)%k,(i+1)*k+j))
    o=objeto('obi',vs,fs,mat,rep=np.array(rep,float)); rigido(o,osso); return o
# ---------- casaco: gola cruzada, manga larga rasgada, aba rasgada ----------
def gola(p,larg=.0):
    """>0 dentro do decote. Linhas: a de cima vai do lado esquerdo do pescoço (x+) à cintura direita."""
    x,zz=p[:,0],p[:,2]
    a=(1.43-zz)/.42; l1=.080-a*.170; l2=-.080+(1.43-zz)/.25*.085
    d=np.minimum(l1-x,x-l2)*.9-larg
    return np.where(p[:,1]<.02,d,np.where(zz>1.425,.02,-1.))
DENTE=.30
def tronco(nome,mat,base,manga,fim_manga,barra,larg,sem):
    ids,fs=recorte((z>barra-.06)&(z<1.47)&(W[:,nomes.index('cabeca')]<.4)&((no_braco<.5)|(comp<fim_manga+.12)))
    p=B0[ids].copy(); zz=p[:,2]; b=rampa(no_braco[ids],.35,.75); s=comp[ids]
    r=p-cen[ids]; L=np.linalg.norm(r,axis=1).clip(.015); dm=manga*rampa(s,.05,1.35)
    q=p+N0[ids]*(base*(1-b))[:,None]+(r/L[:,None])*((base+dm)*b)[:,None]
    ab=rampa(-zz,-.99,-.72)*(1-b); c=np.array([0,-.01]); rr=q[:,:2]-c; q[:,:2]+=rr/np.linalg.norm(rr,axis=1)[:,None]*(ab*.075)[:,None]
    q[:,1]-=.018*np.exp(-((zz-1.1)/.09)**2)*(q[:,1]<0)*(1-b)
    q=suaviza(q,fs,5)
    ang=np.arctan2(p[:,1],p[:,0]); am=np.arctan2(r[:,1],r[:,0]*np.sign(p[:,0]))
    cb=(barra+.11*rasgo(ang,sem))-zz; cm=s-(fim_manga-DENTE*rasgo(am+p[:,0].clip(-.1,.1)*9,sem+1,15))
    corte=np.where(b>.5,cm*.25,np.maximum(cb,gola(p,larg)))
    o=objeto(nome,q,fs,mat,rep=np.c_[p[:,0],p[:,1],zz],corte=corte); veste(o,W[ids])
    # tronco inteiro preso (golpe rápido não arranca o casaco); soltas só a boca da manga e a aba
    pin=np.clip(rampa(zz,.93,1.0)*(1-b)+b*(1-.93*rampa(s,.55,1.15)),0,1)
    return o,pin
def tecido(o,pin,massa,dobra,folga,colide=False):
    if SECO: return
    g=o.vertex_groups.new(name='preso')
    for i,x in enumerate(pin): 
        if x>.01: g.add([i],float(x),'REPLACE')
    m=o.modifiers.new('fino','SUBSURF'); m.levels=m.render_levels=1; m=o.modifiers.new('pano','CLOTH'); s=m.settings; s.vertex_group_mass='preso'; s.mass=massa; s.quality=7; s.pin_stiffness=8
    s.tension_stiffness=s.compression_stiffness=18; s.shear_stiffness=6; s.bending_stiffness=dobra; s.air_damping=2; s.shrink_min=-folga
    m.collision_settings.distance_min=.004; m.collision_settings.collision_quality=3; m.collision_settings.use_self_collision=False
    m.point_cache.frame_start=1; m.point_cache.frame_end=FIM
    if colide: c=o.modifiers.new('bate','COLLISION'); o.collision.thickness_outer=.008
FIM=43   # refeito quando a linha do tempo fica pronta
# ---------- faixas de braço e perna ----------
def faixa(nome,mat,ok,of):
    ids,fs=recorte(ok); q=suaviza(B0[ids]+N0[ids]*of,fs,3); o=objeto(nome,q,fs,mat,rep=np.c_[comp[ids] if 'braco' in mat else B0[ids][:,0],B0[ids][:,1:]]); veste(o,W[ids]); return o
# ---------- cinto ----------
def tubo(cam_,raio,n=8,fecha=False):
    vs=[];fs=[];k=len(cam_);ant=None
    for i,p in enumerate(cam_):
        p=V(p); d=(V(cam_[min(i+1,k-1)])-V(cam_[max(i-1,0)])).normalized() if not fecha else (V(cam_[(i+1)%k])-V(cam_[i-1])).normalized()
        a=d.cross(V((0,0,1)) if abs(d.z)<.9 else V((1,0,0))).normalized() if ant is None else (ant-d*ant.dot(d)).normalized(); ant=a; b=d.cross(a)
        r=raio(i/(k-1)) if callable(raio) else raio
        r=r if isinstance(r,tuple) else (r,r)
        vs+=[p+a*math.cos(t)*r[0]+b*math.sin(t)*r[1] for t in [2*math.pi*j/n for j in range(n)]]
    for i in range(k if fecha else k-1):
        for j in range(n): fs.append((i*n+j,i*n+(j+1)%n,((i+1)%k)*n+(j+1)%n,((i+1)%k)*n+j))
    if not fecha: fs+=[tuple(range(n))[::-1],tuple((k-1)*n+j for j in range(n))]
    return vs,fs
# ---------- cabeça: cabelo, rabo, cordão, máscara ----------
cb=W[:,nomes.index('cabeca')]; y=B0[:,1]; x=B0[:,0]
def mecha(p,cam_,larg,nome='mecha',osso='cabeca'):
    vs,fs=tubo(cam_,lambda t:(larg*(math.sin(math.pi*min(1,.25+t*.75))**.8*.98+.02)*(1-t)**.35+.0006,larg*.45*(1-t)+.0006),6)
    k=len(cam_); rep=[(random.Random(p).random()*3+math.cos(j%6)*larg*9,i/k,2.) for i in range(k) for j in range(6)]
    o=objeto(nome,vs,fs,'cabelo',rep=np.array(rep,float)); rigido(o,osso); return o
FIM=43
def colisao(of=.006):
    corpo.modifiers.new('bate','COLLISION'); corpo.collision.thickness_outer=of; corpo.collision.cloth_friction=8
def sandalias():
    from mathutils.geometry import convex_hull_2d
    for l,s in (('E',1),('D',-1)):
        p=B0[(B0[:,2]<.035)&(sg==s)][:,:2]; h=[p[i] for i in convex_hull_2d([V(a) for a in p])]; c=np.mean(h,0); h=[c+(a-c)*1.10 for a in h]; n=len(h)
        vs=[(a[0],a[1],zz) for zz in (-.014,.003) for a in h]; fs=[tuple(range(n))[::-1],tuple(range(n,2*n))]+[(i,(i+1)%n,n+(i+1)%n,n+i) for i in range(n)]
        rigido(objeto('sola',vs,fs,'palha',liso=False),'pe'+l)
        kd=KDTree(len(B0)); [kd.insert(V(b),i) for i,b in enumerate(B0)]; kd.balance()
        def cola(ps,of=.006):
            r=[]
            for a in ps: _,i,_=kd.find(V(a)); r.append(V(B0[i])+V(N0[i])*of)
            for _ in range(2): r=[r[0]]+[(r[i-1]+r[i]*2+r[i+1])/4 for i in range(1,len(r)-1)]+[r[-1]]
            return r
        lin=lambda a,b,n=9:[V(a)+(V(b)-V(a))*i/(n-1) for i in range(n)]
        dedo=(s*.168,-.105,.03)
        for a in ((s*.135,-.01,.045),(s*.225,-.02,.035)):
            vs,fs=tubo(cola(lin(dedo,(a[0],a[1],.06))+lin((a[0],a[1],.05),(s*.172+(a[0]-s*.172)*.8,.07,.095),7)),.0055,6); rigido(objeto('tira',vs,fs,'palha'),'pe'+l)
        vs,fs=tubo(cola([V((s*.172+.045*math.cos(t),.052+.05*math.sin(t),.105)) for t in an[::2]],.012),.006,6,True); rigido(objeto('tornoz',vs,fs,'palha'),'pe'+l)
an=[2*math.pi*i/40 for i in range(40)]
# ---------- pose ----------
def base(d,l):
    d=V(d).normalized(); l=V(l); l=(l-d*l.dot(d)).normalized(); return M((d,l,d.cross(l))).transposed()
def gira(d0,l0,d1,l1): return (base(d1,l1)@base(d0,l0).transposed()).to_quaternion()
def eul(yaw,incl,lado=0): return Q((0,0,1),yaw)@Q((1,0,0),incl)@Q((0,1,0),lado)   # yaw + = vira para a direita da tela; incl + = curva para a frente
def ik(a,b,l1,l2,polo):
    d=b-a; L=min(d.length,(l1+l2)*.997); n=d.normalized(); x_=(l1*l1-l2*l2+L*L)/(2*L); h=math.sqrt(max(0,l1*l1-x_*x_)); return a+n*x_+(polo-n*polo.dot(n)).normalized()*h,a+n*L
def esconde(ok):
    """some com a pele que fica debaixo da roupa (continua servindo de colisão)"""
    a=corpo.data.attributes['corte'].data
    for i in np.nonzero(ok)[0]: a[int(i)].value=1.
def coberto(canela=.30):
    w=lambda *n:sum(W[:,nomes.index(k)] for k in n); ax_=np.abs(B0[:,0]); gola_=(B0[:,2]>1.18)&(ax_<.085)&(B0[:,1]<.02)
    return ((w('quadril','barriga','coxaE','coxaD','bracoE','bracoD','clavE','clavD')>.55)|(w('peito','clavE','clavD','barriga')>.6)&(B0[:,2]<1.40)|(w('canelaE','canelaD')>.5)&(B0[:,2]>canela))&~gola_
ENQ=(1.76,.80); LISAS=[]; g=math.radians
exec(compile(open(AQUI+'/fichas/'+FICHA+'.py',encoding='utf8').read(),FICHA,'exec'))
pecas()
log('peças prontas')
def solta_dedos(R_,l,q_,quanto=1.):
    s=1 if l=='E' else -1; w0,m0=OS['mao'+l]; eixo=(q_@(OS['min0'+l][0]-OS['ind0'+l][0])).normalized(); pw=q_@V((-s,0,0)); sinal=1 if eixo.cross(q_@(m0-w0)).dot(pw)>0 else -1
    for n in('ind','med','ane','min'):
        for i,a_ in enumerate((14,40,58)): R_[f'{n}{i}{l}']=Q(eixo,sinal*g(a_*quanto))@q_
    for i in range(3): R_[f'pol{i}{l}']=q_
def rotacoes(P):
    R={}; pos={}
    R['quadril']=P['q'];R['barriga']=P['b'];R['peito']=P['p'];R['pescoco']=P['pc'];R['cabeca']=R['rabo']=P['cb']
    ho=V((0,-.01,.89)); mv=lambda q_,o,h,p:h+q_@(p-o)
    p1=mv(R['quadril'],ho,P['quadril'],J['c1']); p2=mv(R['barriga'],J['c1'],p1,J['c2']); 
    for l,s in (('E',1),('D',-1)):
        a=mv(R['quadril'],ho,P['quadril'],OS['coxa'+l][0]); tn,polo,dp=P['pe'][l]; l1=(OS['coxa'+l][1]-OS['coxa'+l][0]).length; l2=(OS['canela'+l][1]-OS['canela'+l][0]).length
        k,t=ik(a,tn,l1,l2,polo); fr=V((0,-1,0)); jd=(polo-(t-a).normalized()*polo.dot((t-a).normalized()))
        R['coxa'+l]=gira(OS['coxa'+l][1]-OS['coxa'+l][0],fr,k-a,jd); R['canela'+l]=gira(OS['canela'+l][1]-OS['canela'+l][0],fr,t-k,(jd.normalized()*.5+dp.normalized()*.5)); R['pe'+l]=gira(V((s*.12,-1,0)),V((0,0,1)),dp,V((0,0,1)))
        R['clav'+l]=Q((0,0,1),s*g(-14))@R['peito'] if l=='E' else Q((0,0,1),g(6))@R['peito']
        c0=mv(R['peito'],J['c2'],p2,OS['clav'+l][0]); om=mv(R['clav'+l],OS['clav'+l][0],c0,OS['braco'+l][0])
        if 'solto' in P and l in P['solto']:      # braço livre: (alvo do punho, cotovelo, direção da mão, lado do indicador)
            tn,co_,hd,ix=P['solto'][l]; L1=(OS['braco'+l][1]-OS['braco'+l][0]).length; L2=(OS['ante'+l][1]-OS['ante'+l][0]).length; k,t=ik(om,tn,L1,L2,co_)
            nb=(k-om).cross(t-k); n0=(OS['braco'+l][1]-OS['braco'+l][0]).cross(OS['ante'+l][1]-OS['ante'+l][0]); w0,m0=OS['mao'+l]
            R['braco'+l]=gira(OS['braco'+l][1]-OS['braco'+l][0],n0,k-om,nb); R['mao'+l]=gira(m0-w0,V((0,-1,.12)),hd,ix)
            fa=gira(OS['ante'+l][1]-OS['ante'+l][0],n0,t-k,nb); R['ante'+l]=fa.slerp(gira(OS['ante'+l][1]-OS['ante'+l][0],V((0,-1,.12)),t-k,ix),.5)
            solta_dedos(R,l,R['mao'+l],P.get('fecha',{}).get(l,1.)); continue
        d,alvo=P['pega'][l] if l in P.get('pega',{}) else (P['fio'],P['mao']-P['fio']*(0 if l=='D' else .092)); w0,m0=OS['mao'+l]; idx=V((0,-1,.12)); h0=(m0-w0).normalized()
        palma=(base(h0,idx).col[2])*1; palma=palma if palma.x*s<0 else -palma; pega=m0+palma*.030+h0*.012
        L1=(OS['braco'+l][1]-OS['braco'+l][0]).length; L2=(OS['ante'+l][1]-OS['ante'+l][0]).length; pul=alvo
        for _ in range(6):
            k,t=ik(om,pul,L1,L2,P['cot'][l]); f=(t-k).normalized(); h=(f-d*f.dot(d)*.85); R['mao'+l]=gira(h0,idx,h,d) if abs(h.normalized().dot(d))<.9 else R['mao'+l]
            pul=alvo-R['mao'+l]@(pega-w0)
        k,t=ik(om,pul,L1,L2,P['cot'][l]); nb=(k-om).cross(t-k); n0=(OS['braco'+l][1]-OS['braco'+l][0]).cross(OS['ante'+l][1]-OS['ante'+l][0])
        R['braco'+l]=gira(OS['braco'+l][1]-OS['braco'+l][0],n0,k-om,nb); fa=gira(OS['ante'+l][1]-OS['ante'+l][0],n0,t-k,nb)
        fm=gira(OS['ante'+l][1]-OS['ante'+l][0],idx,t-k,R['mao'+l]@idx); R['ante'+l]=fa.slerp(fm,.55)
        eixo=(R['mao'+l]@(OS['min0'+l][0]-OS['ind0'+l][0])).normalized(); pw=R['mao'+l]@palma
        sinal=1 if eixo.cross(R['mao'+l]@h0).dot(pw)>0 else -1
        for n in ('ind','med','ane','min'):
            for i,a_ in enumerate((62,138,185)): R[f'{n}{i}{l}']=Q(eixo,sinal*g(a_))@R['mao'+l]
        for i,a_ in enumerate((25,60,95)): R[f'pol{i}{l}']=Q((R['mao'+l]@h0),-sinal*g(a_)*s*(1 if s>0 else 1)*(1 if l=='E' else -1))@R['mao'+l]
    return R
PAI={'rabo':'cabeca','barriga':'quadril','peito':'barriga','pescoco':'peito','cabeca':'pescoco'}
for l in 'ED':
    PAI.update({'clav'+l:'peito','braco'+l:'clav'+l,'ante'+l:'braco'+l,'mao'+l:'ante'+l,'coxa'+l:'quadril','canela'+l:'coxa'+l,'pe'+l:'canela'+l})
    for n in('ind','med','ane','min','pol'):
        for i in range(3): PAI[f'{n}{i}{l}']=f'{n}{i-1}{l}' if i else 'mao'+l
def deforma(R,quad):
    D={}
    for n in OS:
        r=R[n].to_matrix().to_4x4(); o=OS[n][0]
        if n=='quadril': o=V((0,-.01,.89)); h=quad
        else: h=D[PAI[n]]@o
        D[n]=M.Translation(h)@r@(M.Scale(1.10,4) if n in('cabeca','rabo') else M.Identity(4))@M.Translation(-o)
    return D
R=rotacoes(P); SENTA=26
DF=deforma(R,P['quadril']); CICLO=bool(ACAO) and ACOES[ACAO][3]
RG,DG,PG=(R,DF,P) if 'fio' in P else (lambda r_:(r_,deforma(r_,GUARDA['quadril']),GUARDA))(rotacoes(GUARDA)) if 'GUARDA' in globals() else (R,DF,P)
def mixamo(nome):
    """lê o FBX e devolve, por quadro, (rotações, quadril) no nosso esqueleto, virado para a direita da tela"""
    arq,yaw,_,_=ACOES[nome]; antes=set(bpy.data.objects); bpy.ops.import_scene.fbx(filepath=MIXAMO+arq+'.fbx')
    novos=[o for o in bpy.data.objects if o not in antes]; a=next(o for o in novos if o.type=='ARMATURE'); ac=a.animation_data.action
    X={'quadril':'Hips','barriga':'Spine','peito':'Spine2','pescoco':'Neck','cabeca':'Head'}
    for l,L in (('E','Left'),('D','Right')): X.update({'clav'+l:L+'Shoulder','braco'+l:L+'Arm','ante'+l:L+'ForeArm','mao'+l:L+'Hand','coxa'+l:L+'UpLeg','canela'+l:L+'Leg','pe'+l:L+'Foot'})
    FI={'braco':'ante','ante':'mao','coxa':'canela','canela':'pe'}; mw=a.matrix_world; rr={}; al={}
    cab_=lambda n:mw@a.data.bones['mixamorig:'+X[n]].head_local
    for n in X:
        rr[n]=(mw@a.data.bones['mixamorig:'+X[n]].matrix_local).to_quaternion(); al[n]=Q()
        if n[:-1] in FI: al[n]=(OS[n][1]-OS[n][0]).rotation_difference(cab_(FI[n[:-1]]+n[-1])-cab_(n))
    for l in 'ED': al['mao'+l]=al['ante'+l]
    vira=Q((0,0,1),g(yaw)); saida=[]; i,f=map(int,ac.frame_range); esc=.93/1.0
    q0=None
    for k in range(i,f+1):
        sc.frame_set(k); D_={}
        for n in X: D_[n]=vira@(mw@a.pose.bones['mixamorig:'+X[n]].matrix).to_quaternion()@rr[n].inverted()@al[n]
        h=mw@a.pose.bones['mixamorig:Hips'].head; saida.append([D_,h])
    n=len(saida)-1; h0=saida[0][1].copy(); d=(saida[-1][1]-h0)
    for k,s in enumerate(saida):
        h=s[1]-h0; 
        if CICLO: h=h-V((d.x,d.y,0))*k/n        # anda sem sair do lugar: quem desloca é o jogo
        h=vira@h; s[1]=V((h.x*esc,h.y*esc,(s[1].z)*esc-.04))
    for o in novos: bpy.data.objects.remove(o)
    return saida[:-1] if CICLO else saida
def completa(D_,quad):
    """dedos fechados no cabo e a mão esquerda levada até a espada, que é presa na direita"""
    R_=dict(D_); R_['rabo']=R_['cabeca']
    modo=ACOES[ACAO][2]
    for l in 'ED':
        if modo==SOLTA or (modo==UMA and l=='E'): solta_dedos(R_,l,R_['mao'+l]); continue
        for n in('ind','med','ane','min','pol'):
            for i in range(3): R_[f'{n}{i}{l}']=R_['mao'+l]@RG['mao'+l].inverted()@RG[f'{n}{i}{l}']
    if modo!=DUAS: return R_
    D=deforma(R_,quad); T=D['maoD']@DG['maoD'].inverted(); d=(T.to_quaternion()@PG['fio']).normalized()
    pul=T@(DG['maoE']@OS['maoE'][0]); om=D['bracoE']@OS['bracoE'][0]; cot=D['anteE']@OS['anteE'][0]; L1=(OS['bracoE'][1]-OS['bracoE'][0]).length; L2=(OS['anteE'][1]-OS['anteE'][0]).length
    m_=(om+pul)/2; k,t=ik(om,pul,L1,L2,(cot-m_) if (cot-m_).length>.02 else V((0,0,-1)))
    R_['bracoE']=(D['bracoE'].to_quaternion()@(OS['bracoE'][1]-OS['bracoE'][0])).rotation_difference(k-om)@R_['bracoE']; R_['anteE']=(R_['anteE']@(OS['anteE'][1]-OS['anteE'][0])).rotation_difference(t-k)@R_['anteE']
    if (pul-om).length<(L1+L2)*1.12:      # solta o cabo só quando o braço não alcança
        q_=T.to_quaternion()@RG['maoE']; R_['maoE']=q_
        for n in('ind','med','ane','min','pol'):
            for i in range(3): R_[f'{n}{i}E']=q_@RG['maoE'].inverted()@RG[f'{n}{i}E']
    return R_
QUADROS=[]      # (rotações, quadril) de cada quadro da linha do tempo
if ACAO:
    if ACOES[ACAO][0]=='pose':      # movimento feito por conta própria: a ficha devolve a pose de cada quadro
        mv_=[(lambda p_:[rotacoes(p_),p_['quadril']])(viva(ACAO,k/ACOES[ACAO][1])) for k in range(ACOES[ACAO][1])]
    else: mv_=[[completa(r_,q_),q_] for r_,q_ in mixamo(ACAO)]
    NQ=len(mv_)
    alvo=mv_ if not CICLO else (mv_+mv_ if NQ>30 and ACOES[ACAO][0]!='pose' else (mv_*3 if NQ<=30 else mv_[-12:]+mv_))
else: alvo=[[R,P['quadril']]]*18
INI=alvo[0]
for f in range(SENTA):
    t=f/(SENTA-1); t=t*t*(3-2*t); QUADROS.append([{n:Q().slerp(INI[0][n],t) for n in INI[0]},V((0,-.01,.89)).lerp(INI[1],t)])
QUADROS+=([INI]*6 if ACAO else [])+alvo
FIM=len(QUADROS); PRIM=FIM-(NQ if ACAO else 1)+1     # quadro da linha do tempo em que a ação que vale começa
inv={n:ad.bones[n].matrix_local.inverted() for n in OS}; loc={n:ad.bones[n].matrix_local for n in OS}; rb=None; vel=V((0,0,0)); ant=None
for f,(R_,h) in enumerate(QUADROS,1):
    R_=dict(R_); D=deforma(R_,h)
    if ACAO and f>SENTA:       # o pé mais baixo encosta no chão
        zs=min((D['pe'+l]@V((s*x_,y_,-.014))).z for l,s in(('E',1),('D',-1)) for x_,y_ in((.17,.10),(.19,-.15),(.16,-.15))); h=h-V((0,0,zs)) if zs<0 or ACAO!='morre' else h
    # rabo de cavalo: mola atrás da cabeça
    p_=D['cabeca']@OS['rabo'][0]; alv=R_['cabeca']@V((0,1,.1)); ac_=V((0,0,0)) if ant is None else (p_-ant); ant=p_
    if rb is None: rb=alv.copy()
    vel=vel*.80+(alv-rb)*.16-ac_*2.2+V((-.02 if ACAO in('anda','corre') else 0,0,-.012)); rb=(rb+vel).normalized(); R_['rabo']=alv.rotation_difference(rb)@R_['cabeca']
    D=deforma(R_,h)
    for n in OS:
        b=arm.pose.bones[n]; b.rotation_mode='QUATERNION'; b.matrix_basis=inv[n]@D[n]@loc[n]; b.keyframe_insert('scale',frame=f); b.keyframe_insert('location',frame=f); b.keyframe_insert('rotation_quaternion',frame=f)
for o in sc.objects:
    for m_ in o.modifiers:
        if m_.type=='CLOTH': m_.point_cache.frame_end=FIM
POSTOS=[]
def prende(o,osso,D_=None):
    """peça desenhada na guarda da arte: volta ao repouso e passa a seguir o osso"""
    o.data.transform((D_ or DF)[osso].inverted()); rigido(o,osso); return o
# ---------- espada, bainha e pontas do cinto (já na pose) ----------
def barra_(a,b,r,mat,nome,n=12,k=14,curva=0,rep=None,cima=V((0,0,1))):
    cam_=[a.lerp(b,i/(k-1))+cima*curva*4*(i/(k-1))*(1-i/(k-1)) for i in range(k)]; vs,fs=tubo(cam_,r,n); return objeto(nome,vs,fs,mat,rep=np.array([(i//n/(k-1),(i%n)/n,0) for i in range(k*n)]))
def espada(pm,d,osso,D_=None,comp=.70,cabo='cabo',metal='ouro',lamina=True,ponta=True):
    """espada com a mão da frente em pm e a lâmina para d, presa no osso"""
    cima=(V((0,0,1))-d*d.z).normalized(); antes=set(sc.objects); B=lambda a,b,r,m,n,*k:barra_(a,b,r,m,n,*k,cima=cima)
    B(pm-d*.155,pm+d*.055,(.013,.016),cabo,'cabo'); B(pm+d*.055,pm+d*.064,(.040,.040),metal,'guarda',20,2); B(pm-d*.168,pm-d*.152,(.015,.018),metal,'ponta',10,3)
    if lamina:
        B(pm+d*.064,pm+d*.085,(.010,.018),metal,'habaki',8,2); vs=[];fs=[];rep=[];K=30;lad=d.cross(cima).normalized()
        for i in range(K+1):
            t=i/K; c=pm+d*(.08+comp*t)+cima*(.050*t*t); w=.0165*(1-.18*t); pt=max(0,(t-.93)/.07); fio_=-w+2*w*pt**1.5
            for a,b in ((w,0),(w*.3,.0035),(fio_,0),(w*.3 if fio_<w*.3 else fio_,-.0035)): vs.append(c+cima*a+lad*b*(1-pt)); rep.append((t,(a/w+1)/2,0))
        for i in range(K):
            for j in range(4): fs.append((i*4+j,i*4+(j+1)%4,i*4+4+(j+1)%4,i*4+4+j))
        objeto('lamina',vs,fs,'lamina',rep=np.array(rep),liso=False)
    for o in set(sc.objects)-antes: prende(o,osso,D_)
def tira(fr,dx,comp_,sem,y0,mat,osso='quadril',larg=.026,abre=.016,D_=None,desce=None):
    """tira de pano rasgada na ponta, presa por cima; balança com o movimento"""
    n,k=18,7; vs=[];fs=[];rep=[];co=[]; desce=desce or (lambda t:V((0,-.10*math.sin(min(1,t*1.4)*1.5),-comp_*t)))
    for i in range(n+1):
        t=i/n; w=larg+abre*t; c=fr+desce(t)+V((dx*t+.012*math.sin(t*5+sem),y0+.012*math.sin(t*7+sem),.005))
        for j in range(k): u=2*j/(k-1)-1; vs.append(c+V((u*w,.010*math.cos(u*4+t*3+sem),0))); rep.append((u*.05,t*.4,5+sem)); co.append((t-(.86+.13*((j*37+sem*13)%5)/5))*.3)
    for i in range(n):
        for j in range(k-1): a=i*k+j; fs.append((a,a+1,a+k+1,a+k))
    o=prende(objeto('tira',vs,fs,mat,rep=np.array(rep,float),corte=np.array(co)),osso,D_)
    if ACAO: tecido(o,np.array([max(0,1-i/2) for i in range(n+1) for _ in range(k)]),.25,.4,0)
    return o
adornos()
# ---------- simula ----------
sc.frame_start=1; sc.frame_end=FIM

for o in [corpo]+LISAS:
    m=o.modifiers.new('liso','SUBSURF'); m.levels=m.render_levels=1
# ---------- câmera, luz e passes ----------
cd=bpy.data.cameras.new('c'); cd.type='ORTHO'; co=bpy.data.objects.new('c',cd); sc.collection.objects.link(co); sc.camera=co
LARG=int(ALT*.80); cd.ortho_scale=ENQ[0]; cd.sensor_fit='VERTICAL'; inc=g(7); co.location=V((0,0,ENQ[1]))+V((0,-math.cos(inc),math.sin(inc)))*5; co.rotation_euler=(math.pi/2-inc,0,0)
l=bpy.data.lights.new('sol','SUN'); l.energy=2.6; l.angle=.12; lo=bpy.data.objects.new('sol',l); sc.collection.objects.link(lo); lo.rotation_euler=V((-.45,-.8,1.05)).to_track_quat('Z','Y').to_euler()
w=bpy.data.worlds.new('w'); sc.world=w; w.use_nodes=True
bg=[n for n in w.node_tree.nodes if n.type=='BACKGROUND']; 
if bg: bg[0].inputs[0].default_value=(1,1,1,1); bg[0].inputs[1].default_value=.42
addon_utils.enable('cycles'); r=sc.render; r.engine='CYCLES'; c=sc.cycles; c.samples=24; c.use_denoising=False; c.max_bounces=1; c.diffuse_bounces=1; c.transparent_max_bounces=12; r.film_transparent=True
r.threads_mode='FIXED'; r.threads=5; r.resolution_x=LARG; r.resolution_y=ALT
vl=sc.view_layers[0]; vl.use_pass_normal=vl.use_pass_z=True; vl.pass_alpha_threshold=.5
for n,t in (('rep','COLOR'),('mid','VALUE')): a=vl.aovs.add(); a.name=n; a.type=t
s=r.image_settings
if hasattr(s,'media_type'): s.media_type='MULTI_LAYER_IMAGE'
s.file_format='OPEN_EXR_MULTILAYER'; s.color_depth='32'; 
if hasattr(r,'use_compositing'): r.use_compositing=False
quer={FIM:'cru'} if not ACAO else {PRIM+k:f'{ACAO}_{k:03d}' for k in (range(*FAIXA) if FAIXA else range(0,NQ,2)) if k<NQ}
if ACAO: cd.ortho_scale=2.5; co.location=V((0,0,.98))+V((0,-math.cos(inc),math.sin(inc)))*5; r.resolution_x=int(ALT*1.25); c.samples=10
log('linha do tempo',FIM,'quadros; a fotografar',len(quer))
for f in range(1,FIM+1):
    if SECO and f not in quer: continue
    sc.frame_set(f)
    if f in quer: r.filepath=SAI+'/'+quer[f]+'.exr'; bpy.ops.render.render(write_still=True)
log('pronto')
