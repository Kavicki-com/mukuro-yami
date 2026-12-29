"""Mukuro só com peças do VRoid: chapéu, quimono e sandália de lá. Aqui só entram a pose, a luz e a cor."""
LUZ=(.45,.75,.95); QUADRO=(1.02,2.25)
def pecas():
    """só acerta as peças do VRoid: pé no chão com sola rasteira e chapéu um pouco mais alto"""
    n=len(corpo.data.vertices); p=np.empty(n*3); corpo.data.vertices.foreach_get('co',p); p=p.reshape(-1,3); nm=[m.name for m in corpo.data.materials]; g_={k:np.zeros(n,bool) for k in('SKIN','Shoes','Hat')}
    for f in corpo.data.polygons:
        for k in g_:
            if k in nm[f.material_index]: g_[k][list(f.vertices)]=True
    pe=g_['SKIN']&(p[:,2]<.16); y=p[:,1]; frente_=pe&(y<np.quantile(y[pe],.25)); tras=pe&(y>np.quantile(y[pe],.75)); zf,zt=p[frente_,2].min(),p[tras,2].min(); yf,yt=p[frente_,1].mean(),p[tras,1].mean()
    baixo=(g_['SKIN']|g_['Shoes'])&(p[:,2]<.34); d=.030*np.clip((y-yf)/(yt-yf),0,1.15)*(1-rampa(p[:,2],.14,.34)); p[baixo,2]-=d[baixo]
    s=g_['Shoes']; p[s,2]=np.maximum(p[s,2],.004)
    h=g_['Hat']; c=p[h].mean(0); a=g(9); q=p[h]-c; y2=q[:,1]*math.cos(a)+q[:,2]*math.sin(a); z2=-q[:,1]*math.sin(a)+q[:,2]*math.cos(a); p[h,1]=c[1]+y2+.012; p[h,2]=c[2]+z2*.82+.050
    corpo.data.vertices.foreach_set('co',p.ravel()); corpo.data.update()
def pose():
    PB[B('C_Hips')].location=PB[B('C_Hips')].bone.matrix_local.to_quaternion().inverted()@V((0,0,-.022)); bpy.context.view_layer.update()
    gira('C_Spine',(1,0,0),3); gira('C_Neck',(1,0,0),5); gira('C_Head',(1,0,0),1); gira('C_Head',(0,0,1),-6)
    membro('L_UpperLeg','L_LowerLeg','L_Foot',(.15,-.13,.186),(.35,-1,0)); membro('R_UpperLeg','R_LowerLeg','R_Foot',(-.14,.09,.186),(-.45,-1,0))
    aponta('L_Foot','L_ToeBase',(.10,-.16,-.089)); aponta('R_Foot','R_ToeBase',(-.09,-.15,-.089))
    dedos('L',20,-28); dedos('R',20,-28); gira('L_Shoulder',(0,1,0),6); gira('R_Shoulder',(0,1,0),-6)
    membro('L_UpperArm','L_LowerArm','L_Hand',(.34,-.05,1.10),(.6,.8,-.2)); aponta('L_Hand','L_Middle1',(-.05,-.10,-1))
    membro('R_UpperArm','R_LowerArm','R_Hand',(-.335,-.045,1.10),(-.6,.8,-.2)); aponta('R_Hand','R_Middle1',(.05,-.10,-1))
    for b in PB:
        if b.name.startswith('J_Sec_Hair1_') : gira(b.name,(1,0,0),17)
        elif b.name.startswith('J_Sec_Hair') and not b.name.endswith('end'): gira(b.name,(1,0,0),9)
