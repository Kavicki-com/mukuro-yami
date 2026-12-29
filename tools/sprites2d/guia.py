"""Boneco guia: lê um FBX do Mixamo e fotografa N poses de lado (olhando para a direita).
blender -b --python guia.py -- anim.fbx saida_prefixo N"""
import bpy,sys,math
from mathutils import Vector as V
fbx,saida,N=sys.argv[sys.argv.index('--')+1:][:3]; N=int(N)
bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.fbx(filepath=fbx)
arm=next(o for o in bpy.data.objects if o.type=='ARMATURE'); sc=bpy.context.scene
for o in list(bpy.data.objects):
    if o.type=='MESH': bpy.data.objects.remove(o)
a,b=arm.animation_data.action.frame_range; print('LOG quadros',a,b)
def mat(n,c):
    m=bpy.data.materials.new(n); m.use_nodes=True; t=m.node_tree; t.nodes.clear(); e=t.nodes.new('ShaderNodeEmission'); g=t.nodes.new('ShaderNodeLayerWeight'); r=t.nodes.new('ShaderNodeMapRange')
    g.inputs[0].default_value=.35; r.inputs[3].default_value=1; r.inputs[4].default_value=.35; x=t.nodes.new('ShaderNodeMixRGB'); x.blend_type='MULTIPLY'; x.inputs[0].default_value=1; x.inputs[1].default_value=(*c,1)
    t.links.new(g.outputs['Facing'],r.inputs[0]); t.links.new(r.outputs[0],x.inputs[2]); t.links.new(x.outputs[0],e.inputs[0]); t.links.new(e.outputs[0],t.nodes.new('ShaderNodeOutputMaterial').inputs[0]); return m
C={'R':mat('R',(.8,.12,.08)),'L':mat('L',(.08,.2,.8)),'M':mat('M',(.5,.5,.5))}
P=[('Hips','Spine1',.15,'M'),('Spine1','Neck',.17,'M'),('Neck','Head',.06,'M'),('Head','HeadTop_End',.11,'M')]
for s,k in(('Right','R'),('Left','L')): P+=[(s+'Arm',s+'ForeArm',.055,k),(s+'ForeArm',s+'Hand',.045,k),(s+'Hand',s+'HandMiddle1',.05,k),(s+'UpLeg',s+'Leg',.085,k),(s+'Leg',s+'Foot',.06,k),(s+'Foot',s+'ToeBase',.045,k)]
pb={x.name.split(':')[-1]:x for x in arm.pose.bones}; M=arm.matrix_world; H=lambda n:M@pb[n].head
def peca(p,q,r,m):
    d=q-p; bpy.ops.mesh.primitive_uv_sphere_add(segments=20,ring_count=12,location=(p+q)/2); o=bpy.context.object; o.scale=(r*E,r*E,d.length/2+r*E*.7); o.rotation_euler=d.to_track_quat('Z','Y').to_euler(); o.data.materials.append(m); return o
sc.frame_set(int(a)); bpy.context.view_layer.update(); E=1; alt=(H('Head')-H('LeftFoot')).length
E=alt/1.45
sc.render.engine='CYCLES'; sc.cycles.samples=6; sc.cycles.use_denoising=False; sc.render.resolution_x=sc.render.resolution_y=420; sc.view_settings.view_transform='Standard'
w=bpy.data.worlds.new('w'); sc.world=w; w.use_nodes=True; next(n for n in w.node_tree.nodes if n.type=='BACKGROUND').inputs[0].default_value=(1,1,1,1)
cam=bpy.data.objects.new('c',bpy.data.cameras.new('c')); sc.collection.objects.link(cam); sc.camera=cam; cam.data.type='ORTHO'; cam.data.ortho_scale=2.15*E; cam.rotation_euler=(math.radians(90),0,math.radians(-90)); cam.data.clip_end=9999
chao=1e9
for i in range(N):
    sc.frame_set(round(a+(b-a)*i/N)); chao=min(chao,*[H(n).z for n in('LeftToeBase','RightToeBase')])
for i in range(N):
    sc.frame_set(round(a+(b-a)*i/N)); bpy.context.view_layer.update(); o=[peca(H(p),H(q),r,C[k]) for p,q,r,k in P if p in pb and q in pb]
    h=H('Hips'); cam.location=V((h.x-20*E,h.y,chao+.93*E)); sc.render.filepath=f'{saida}{i+1:02d}.png'; bpy.ops.render.render(write_still=True)
    for x in o: bpy.data.objects.remove(x)
