"""Personagem do VRoid + peças próprias + pano simulado -> cru.exr (pintado depois por pinta.py).
Uso: blender --background --python monta.py -- <modelo.vrm> <ficha.py> <pasta> <altura px> [ang da câmera] [seco]
No repouso ele olha para -y, esquerda dele = +x. A câmera gira em volta; o corpo não."""
import bpy,sys,math,os,random,time
import numpy as np
from mathutils import Vector as V,Matrix as M,Quaternion as Q
A=sys.argv[sys.argv.index('--')+1:]; VRM,FICHA,SAI=A[0],A[1],A[2]; ALT=int(A[3]); ANG=float(A[4]) if len(A)>4 else -48; SECO='seco' in A
T0=time.time(); log=lambda *a:print('LOG',round(time.time()-T0,1),*a,flush=True); g=math.radians
PRE=os.path.join(os.environ['TEMP'],os.path.basename(VRM)+'.blend')      # modelo já importado: a segunda vez abre em 1 s
if os.path.exists(PRE) and os.path.getmtime(PRE)>os.path.getmtime(VRM): bpy.ops.wm.open_mainfile(filepath=PRE)
else:
    for o in list(bpy.data.objects): bpy.data.objects.remove(o)
    bpy.ops.import_scene.vrm(filepath=VRM); bpy.ops.file.pack_all(); bpy.ops.wm.save_as_mainfile(filepath=PRE,copy=True)
sc=bpy.context.scene; log=lambda *a:print('LOG',round(time.time()-T0,1),*a,flush=True); log('modelo')
arm=next(o for o in sc.objects if o.type=='ARMATURE'); PB=arm.pose.bones; RB=arm.data.bones
for o in list(sc.objects):
    if o.type=='EMPTY': bpy.data.objects.remove(o)
for h in bpy.app.handlers.frame_change_pre[:]+bpy.app.handlers.frame_change_post[:]:
    for l in (bpy.app.handlers.frame_change_pre,bpy.app.handlers.frame_change_post):
        if h in l and 'vrm' in getattr(h,'__module__',''): l.remove(h)
ID=dict(pele=1,rosto=2,traco=3,cabelo=4,quimono=5,obi=6,sapato=7,calca=8,vermelho=9,palha=10,cachecol=11,lamina=12,bainha=13,ouro=14,cabo=15,camisa=16,corda=17)
def B(n): return ('J_Bip_'+n) if n[:2] in('L_','R_','C_') else n
def H(n): return RB[B(n)].head_local.copy()
def shader(m,ident,im=None):
    """difusa branca (luz) + passes com a cor chapada e o número da peça; o que é transparente não soma"""
    m.use_nodes=True; t=m.node_tree; t.nodes.clear(); N=t.nodes.new; k=t.links.new
    out=N('ShaderNodeOutputMaterial'); mix=N('ShaderNodeMixShader'); tr=N('ShaderNodeBsdfTransparent'); d=N('ShaderNodeBsdfDiffuse'); d.inputs[0].default_value=(.8,.8,.8,1)
    ac=N('ShaderNodeOutputAOV'); ac.aov_name='cor'; ai=N('ShaderNodeOutputAOV'); ai.aov_name='mid'
    at=N('ShaderNodeAttribute'); at.attribute_name='corte'; ct=N('ShaderNodeMath'); ct.operation='LESS_THAN'; ct.inputs[1].default_value=1e-6; k(at.outputs['Fac'],ct.inputs[0]); op=ct.outputs[0]
    if im:
        tx=N('ShaderNodeTexImage'); tx.image=im; gt=N('ShaderNodeMath'); gt.operation='GREATER_THAN'; gt.inputs[1].default_value=.45; k(tx.outputs[1],gt.inputs[0])
        mu=N('ShaderNodeMath'); mu.operation='MULTIPLY'; k(gt.outputs[0],mu.inputs[0]); k(op,mu.inputs[1]); op=mu.outputs[0]; src=tx.outputs[0]
    else: a2=N('ShaderNodeAttribute'); a2.attribute_name='rep'; src=a2.outputs['Vector']
    s=N('ShaderNodeVectorMath'); s.operation='SCALE'; k(src,s.inputs[0]); k(op,s.inputs['Scale']); k(s.outputs[0],ac.inputs[0])
    mi=N('ShaderNodeMath'); mi.operation='MULTIPLY'; mi.inputs[1].default_value=ident; k(op,mi.inputs[0]); k(mi.outputs[0],ai.inputs[1])
    k(op,mix.inputs[0]); k(tr.outputs[0],mix.inputs[1]); k(d.outputs[0],mix.inputs[2]); k(mix.outputs[0],out.inputs[0])
for o in [o for o in sc.objects if o.type=='MESH']:
    for md in list(o.modifiers):
        if md.type!='ARMATURE': o.modifiers.remove(md)
    for s in o.material_slots:
        m=s.material; im=next((n.image for n in m.node_tree.nodes if n.type=='TEX_IMAGE' and n.image and n.image.name.startswith('_')),None); n=m.name
        shader(m,ID['pele'] if 'Body' in n else ID['rosto'] if 'Face_00_SKIN' in n else ID['traco'] if 'Face' in n or 'Eye' in n else ID['cabelo'] if 'HAIR' in n else ID['sapato'] if 'Shoes' in n else ID['obi'] if 'CLOTH_02' in n or 'CLOTH_03' in n else ID['palha'] if 'Tops' not in n and 'Body' not in n and ('Accessor' in n or 'Hat' in n) else ID['quimono'],im)
corpo=bpy.data.objects['Body']; rosto=bpy.data.objects['Face']; cabelo=bpy.data.objects['Hair']
MAT={}
def mat(n):
    if n not in MAT: MAT[n]=bpy.data.materials.new('p_'+n); shader(MAT[n],ID[n])
    return MAT[n]
def attr(me,nome,val):
    val=np.asarray(val,np.float32); a=me.attributes.new(nome,'FLOAT_VECTOR' if val.ndim==2 else 'FLOAT','POINT'); a.data.foreach_set('vector' if val.ndim==2 else 'value',val.ravel())
def objeto(n,vs,fs,m,rep=None,corte=None,liso=True):
    me=bpy.data.meshes.new(n); me.from_pydata([tuple(map(float,p)) for p in vs],[],[tuple(map(int,f)) for f in fs]); me.update()
    attr(me,'rep',np.zeros((len(vs),3)) if rep is None else rep); attr(me,'corte',np.full(len(vs),-1.) if corte is None else corte)
    for p in me.polygons: p.use_smooth=liso
    o=bpy.data.objects.new(n,me); sc.collection.objects.link(o); me.materials.append(mat(m)); return o
def veste(o,pesos):
    """pesos: {osso: vetor por vértice} ou o nome de um osso só"""
    if isinstance(pesos,str): pesos={pesos:np.ones(len(o.data.vertices))}
    for n,w in pesos.items():
        gr=o.vertex_groups.new(name=B(n))
        for i in np.nonzero(w>.003)[0]: gr.add([int(i)],float(w[i]),'REPLACE')
    m=o.modifiers.new('ossos','ARMATURE'); m.object=arm; return o
def rampa(x,a,b): t=np.clip((np.asarray(x,float)-a)/(b-a),0,1); return t*t*(3-2*t)
def rasgo(ang,sem,n=9):
    r=np.random.default_rng(sem); x=(np.asarray(ang)/(2*math.pi)%1)*n; i=x.astype(int); h=r.random(n+1); h[-1]=h[0]; f=x-i
    return h[i%n]*(1-f)+h[(i+1)%(n+1)]*f+.35*np.abs(((np.asarray(ang)*7)%1.)-.5)
def grade(n,k,fecha=True): return [(i*k+j,i*k+(j+1)%k,(i+1)*k+(j+1)%k,(i+1)*k+j) for i in range(n) for j in range(k if fecha else k-1)]
def tubo(cam,raio,n=8,fecha=False):
    vs=[];fs=[];k=len(cam);ant=None; cam=[V(p) for p in cam]
    for i,p in enumerate(cam):
        d=(cam[(i+1)%k]-cam[i-1] if fecha else cam[min(i+1,k-1)]-cam[max(i-1,0)]).normalized()
        a=d.cross(V((0,0,1)) if abs(d.z)<.9 else V((1,0,0))).normalized() if ant is None else (ant-d*ant.dot(d)).normalized(); ant=a; b=d.cross(a)
        r=raio(i/(k-1)) if callable(raio) else raio; r=r if isinstance(r,tuple) else (r,r)
        vs+=[p+a*math.cos(t)*r[0]+b*math.sin(t)*r[1] for t in [2*math.pi*j/n for j in range(n)]]
    fs=[(i*n+j,i*n+(j+1)%n,((i+1)%k)*n+(j+1)%n,((i+1)%k)*n+j) for i in range(k if fecha else k-1) for j in range(n)]
    if not fecha: fs+=[tuple(range(n))[::-1],tuple((k-1)*n+j for j in range(n))]
    return vs,fs
def fita(nome,cam,lado,larg,m,sem=1,osso=None,dente=.12,onda=.012):
    """tira de pano pelos pontos cam(t), largura larg(t) no sentido lado, ponta rasgada"""
    n,k=26,9; vs=[];co=[];rep=[]; L=V(lado).normalized(); nn=None
    for i in range(n+1):
        t=i/n; p=V(cam(t)); d=(V(cam(min(1,t+.02)))-V(cam(max(0,t-.02)))).normalized(); l=(L-d*L.dot(d)).normalized(); nn=l.cross(d)
        for j in range(k): u=j/(k-1)*2-1; vs.append(p+l*u*larg(t)+nn*onda*math.sin(u*3+t*7+sem)*(.3+t)); co.append(t-(1-dente*float(rasgo(np.array([u*2.2+3]),sem,7)[0]))); rep.append((u,t,0))
    o=objeto(nome,vs,grade(n,k,False),m,rep=np.array(rep),corte=np.array(co)); md=o.modifiers.new('esp','SOLIDIFY'); md.thickness=.005; return veste(o,osso)
def bloco(a,b,r,m,osso,n=14,curva=0,nome='peca'):
    a,b=V(a),V(b); vs,fs=tubo([a+(b-a)*t+V((0,0,curva*math.sin(t*math.pi))) for t in [i/10 for i in range(11)]],r,n); return veste(objeto(nome,vs,fs,m,rep=np.array([((j%n)/n,(j//n)/10,0) for j in range(len(vs))])),osso)
def cinta(z0,z1,rx,ry,m,cy=0,voltas=3,osso='C_Hips'):
    n,k=voltas*4,64; vs=[];rep=[]
    for i in range(n+1):
        t=i/n; b=.007*abs(math.sin(t*math.pi*voltas))
        for j in range(k): q=2*math.pi*j/k; vs.append((math.cos(q)*(rx+b),cy+math.sin(q)*(ry+b),z0+(z1-z0)*t+.006*math.sin(q*2+t*3))); rep.append((j/k,t,0))
    return veste(objeto('cinta',vs,grade(n,k),m,rep=np.array(rep)),osso)
def saia(topo,barra,rx,ry,cy=0,pregas=22,fundo=.05,dentes=.09,sem=6,m='calca'):
    n,k=46,132; vs=[];rep=[];co=[]; rs=rasgo(np.linspace(0,2*math.pi,k,endpoint=False),sem,17); jz=H('L_LowerLeg').z; qz=H('L_UpperLeg').z
    for i in range(n+1):
        t=i/n; z=topo-(topo-barra)*t
        for j in range(k):
            a=2*math.pi*j/k+math.pi/2; e=t**.8; pr=1+fundo*e*(2*abs((a*pregas/(2*math.pi))%1-.5)*2-1)
            vs.append((math.cos(a)*(rx[0]+(rx[1]-rx[0])*e)*pr,cy+math.sin(a)*(ry[0]+(ry[1]-ry[0])*e)*pr,z)); rep.append((j/k,t,0)); co.append(barra+dentes*rs[j]-z)
    p=np.array(vs); pe=1-rampa(p[:,2],qz-.30*qz*.6,qz); jo=1-rampa(p[:,2],jz-.08,jz+.08); s=rampa(p[:,0],-.1,.1)
    o=objeto('saia',vs,grade(n,k),m,rep=np.array(rep),corte=np.array(co)); veste(o,{'C_Hips':1-pe,'L_UpperLeg':pe*s*(1-jo),'L_LowerLeg':pe*s*jo,'R_UpperLeg':pe*(1-s)*(1-jo),'R_LowerLeg':pe*(1-s)*jo})
    return o,rampa(p[:,2],topo-.16,topo-.05)
FIM=34; PRONTA=18
def tecido(o,pin,massa=.35,dobra=.12,folga=0,queda=1.):
    if SECO: return
    gr=o.vertex_groups.new(name='preso'); [gr.add([i],float(x),'REPLACE') for i,x in enumerate(pin) if x>.01]
    m=o.modifiers.new('pano','CLOTH'); s=m.settings; s.vertex_group_mass='preso'; s.mass=massa; m.settings.effector_weights.gravity=queda; s.quality=5; s.pin_stiffness=8
    s.tension_stiffness=s.compression_stiffness=18; s.shear_stiffness=6; s.bending_stiffness=dobra; s.air_damping=2; s.shrink_min=-folga; m.collision_settings.distance_min=.004; m.collision_settings.collision_quality=2; m.collision_settings.use_self_collision=False; m.point_cache.frame_start=1; m.point_cache.frame_end=FIM
    f=o.modifiers.new('fino','SUBSURF'); f.render_levels=1; f.levels=0
def tira_faces(o,cond):
    """apaga do desenho as faces em que cond(co, nome do material) é verdade para todos os vértices"""
    import bmesh; bm=bmesh.new(); bm.from_mesh(o.data); nm=[m.name for m in o.data.materials]
    f=[f for f in bm.faces if all(cond(v.co,nm[f.material_index]) for v in f.verts)]; bmesh.ops.delete(bm,geom=f,context='FACES'); bm.to_mesh(o.data); bm.free()
def refina(o,cond,cortes=3):
    """mais malha onde cond(co, material) vale, para a barra rasgada ter dente"""
    import bmesh; bm=bmesh.new(); bm.from_mesh(o.data); nm=[m.name for m in o.data.materials]
    es={e for f in bm.faces if all(cond(v.co,nm[f.material_index]) for v in f.verts) for e in f.edges}; bmesh.ops.subdivide_edges(bm,edges=list(es),cuts=cortes,use_grid_fill=True); bm.to_mesh(o.data); bm.free()
def corta(o,ruim):
    """apaga de verdade as faces com algum vértice marcado"""
    import bmesh; bm=bmesh.new(); bm.from_mesh(o.data); bm.verts.ensure_lookup_table(); f=[f for f in bm.faces if any(ruim[v.index] for v in f.verts)]; bmesh.ops.delete(bm,geom=f,context='FACES'); bm.to_mesh(o.data); bm.free()
def frente(x,z,of=.006):
    """ponto na frente da roupa, na altura z"""
    ok,p,_,_=corpo.ray_cast(V((x,-1,z)),V((0,1,0))); return V((x,(p.y if ok else -.12)-of,z))
def boneco_de_choque():
    c=corpo.copy(); c.data=corpo.data.copy(); c.name='choque'; sc.collection.objects.link(c); tira_faces(c,lambda p,n:'SKIN' not in n or p.z>H('C_Spine').z+.05 or abs(p.x)>H('L_UpperLeg').x*2.6); c.hide_render=True; c.modifiers.new('bate','COLLISION'); c.collision.thickness_outer=.012; c.collision.cloth_friction=8
def waraji():
    """sandália de palha rasteira: sola fina com o contorno do pé, tira entre os dedos e amarração no tornozelo"""
    from mathutils.geometry import convex_hull_2d
    from mathutils.kdtree import KDTree
    nm=[x.name for x in corpo.data.materials]; pele={v for f in corpo.data.polygons if 'SKIN' in nm[f.material_index] for v in f.vertices}
    for l,s in(('L',1),('R',-1)):
        tz=H(l+'_Foot'); td=H(l+'_ToeBase'); ps=[corpo.data.vertices[i] for i in pele if corpo.data.vertices[i].co.x*s>0 and corpo.data.vertices[i].co.z<tz.z+.14]
        ch=min(v.co.z for v in ps); h=[V((v.co.x,v.co.y)) for v in ps if v.co.z<ch+.035]; h=[h[i] for i in convex_hull_2d(h)]; c=sum(h,V((0,0)))/len(h); h=[c+(p-c)*1.09 for p in h]; n=len(h)
        vs=[(p.x,p.y,z) for z in(ch-.020,ch+.003) for p in h]; o=objeto('sola',vs,[tuple(range(n))[::-1],tuple(range(n,2*n))]+[(i,(i+1)%n,n+(i+1)%n,n+i) for i in range(n)],'corda',liso=False); veste(o,l+'_Foot')
        kd=KDTree(len(ps)); [kd.insert(v.co,i) for i,v in enumerate(ps)]; kd.balance()
        def cola(q,of=.007):
            r=[]
            for p in q: _,i,_=kd.find(V(p)); r.append(ps[i].co+ps[i].normal*of)
            for _ in range(3): r=[r[0]]+[(r[i-1]+r[i]*2+r[i+1])/4 for i in range(1,len(r)-1)]+[r[-1]]
            return r
        lin=lambda a,b,k=10:[V(a).lerp(V(b),i/(k-1)) for i in range(k)]
        ponta=(td.x-s*.012,td.y-.045,ch+.045); lados=[(tz.x+x_,tz.y-.035,ch+.05) for x_ in(-.05,.05)]
        for a_ in lados:
            vs,fs=tubo(cola(lin(ponta,a_)+lin(a_,(tz.x,tz.y+.055,tz.z+.0),8)[1:]),.0065,6); veste(objeto('tira',vs,fs,'corda'),l+'_Foot')
        for z_,inc in((tz.z+.012,.02),(tz.z+.045,-.022),(tz.z+.075,.014)):
            vs,fs=tubo(cola([V((tz.x+.06*math.cos(t),tz.y+.01+.06*math.sin(t),z_+inc*math.sin(t))) for t in [2*math.pi*i/22 for i in range(22)]]),.0062,6,True); veste(objeto('amarra',vs,fs,'corda'),l+'_LowerLeg')
# ---------- pose ----------
for b in PB: b.rotation_mode='QUATERNION'
def gira(n,eixo,ang):
    """soma um giro no próprio osso, com o eixo dado no repouso"""
    b=RB[B(n)].matrix_local.to_quaternion(); p=PB[B(n)]; p.rotation_quaternion=b.inverted()@Q(V(eixo),g(ang))@b@p.rotation_quaternion; bpy.context.view_layer.update()
def onde(n): return PB[B(n)].head.copy()
def aponta(n,filho,d):
    p=PB[B(n)]; h=p.head.copy(); r=(onde(filho)-h).rotation_difference(V(d)); p.matrix=M.Translation(h)@r.to_matrix().to_4x4()@M.Translation(-h)@p.matrix; bpy.context.view_layer.update()
def membro(a,b,c,alvo,polo):
    A_=onde(a); l1=(onde(b)-A_).length; l2=(onde(c)-onde(b)).length; d=V(alvo)-A_; L=min(d.length,(l1+l2)*.998); n=d.normalized(); x=(l1*l1-l2*l2+L*L)/(2*L); h=math.sqrt(max(0,l1*l1-x*x)); po=V(polo); po=(po-n*po.dot(n)).normalized()
    aponta(a,b,n*x+po*h); aponta(b,c,A_+n*L-onde(b))
def rola(n,filho,ang):
    """gira em volta do próprio comprimento (vira a palma)"""
    p=PB[B(n)]; h=p.head.copy(); r=Q((onde(filho)-h).normalized(),g(ang)); p.matrix=M.Translation(h)@r.to_matrix().to_4x4()@M.Translation(-h)@p.matrix; bpy.context.view_layer.update()
def dedos(l,ang,pol=20):
    s=1 if l=='L' else -1
    for f in('Index','Middle','Ring','Little'):
        for i in(1,2,3): gira(f'{l}_{f}{i}',(0,1,0),s*ang*(.7 if i==1 else 1))
    for i in(1,2,3): gira(f'{l}_Thumb{i}',(0,0,1),-s*pol*.6)
def expressao(**k):
    for n,v in k.items(): rosto.data.shape_keys.key_blocks['Fcl_'+n].value=v
exec(compile(open(FICHA,encoding='utf8').read(),FICHA,'exec'))
for o in (corpo,rosto,cabelo):
    if 'corte' not in o.data.attributes: attr(o.data,'corte',np.full(len(o.data.vertices),-1.))
pecas(); log('peças')
for b in PB: b.keyframe_insert('rotation_quaternion',frame=1); b.keyframe_insert('location',frame=1)
pose()
for b in PB: b.keyframe_insert('rotation_quaternion',frame=PRONTA); b.keyframe_insert('location',frame=PRONTA)
sc.frame_start=1; sc.frame_end=FIM
if not SECO:
    fora=[o for o in sc.objects if o.type=='MESH' and o.name!='choque' and not any(m.type=='CLOTH' for m in o.modifiers)]
    for o in fora: o.hide_viewport=True
    for f in range(1,FIM+1): sc.frame_set(f)
    for o in fora: o.hide_viewport=False
else: sc.frame_set(PRONTA)
log('pano')
# ---------- luz, câmera e foto ----------
a=g(ANG); dir_=V((math.sin(a),-math.cos(a),0)); dr=V((math.cos(a),math.sin(a),0))
def sol(d,f):
    l=bpy.data.objects.new('s',bpy.data.lights.new('s','SUN')); sc.collection.objects.link(l); l.data.energy=f; l.data.angle=g(2); v=dr*d[0]+dir_*d[1]+V((0,0,d[2])); l.rotation_euler=v.to_track_quat('Z','Y').to_euler()
sol(LUZ,3.2); w=bpy.data.worlds.new('w'); sc.world=w; w.use_nodes=True; w.node_tree.nodes.clear(); bg=w.node_tree.nodes.new('ShaderNodeBackground'); bg.inputs[1].default_value=.35; w.node_tree.links.new(bg.outputs[0],w.node_tree.nodes.new('ShaderNodeOutputWorld').inputs[0])
c=bpy.data.objects.new('c',bpy.data.cameras.new('c')); sc.collection.objects.link(c); sc.camera=c; c.data.type='ORTHO'; c.data.ortho_scale=QUADRO[1]; el=g(4)
c.location=V((0,0,QUADRO[0]))+(dir_*math.cos(el)+V((0,0,math.sin(el))))*5; c.rotation_euler=(math.radians(90)-el,0,a)
r=sc.render; r.engine='CYCLES'; r.resolution_y=ALT; r.resolution_x=int(ALT*.86); r.film_transparent=True; sc.cycles.samples=14; sc.cycles.use_adaptive_sampling=False; sc.cycles.use_denoising=False; sc.cycles.transparent_max_bounces=24; sc.cycles.max_bounces=1; sc.cycles.filter_width=.01 if hasattr(sc.cycles,'filter_width') else 0
vl=sc.view_layers[0]; vl.use_pass_normal=vl.use_pass_z=True
for n,t in(('cor','COLOR'),('mid','VALUE')): x=vl.aovs.add(); x.name=n; x.type=t
s=r.image_settings; s.media_type='MULTI_LAYER_IMAGE' if hasattr(s,'media_type') else s.media_type; s.file_format='OPEN_EXR_MULTILAYER'; s.color_depth='32'; r.filepath=os.path.join(SAI,'cru.exr'); os.makedirs(SAI,exist_ok=True); bpy.ops.render.render(write_still=True); log('foto')
