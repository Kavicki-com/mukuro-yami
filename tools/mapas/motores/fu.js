const fs=require('fs');const T=64,F=8192;
const has=(L,x,y)=>L.some(r=>x>=r[0]&&x<r[0]+r[2]&&y>=r[1]&&y<r[1]+r[3]);
const S=[[1,1,8,4],[10,1,3,4],[17,1,3,4],[13,3,4,2],[1,7,10,2],[1,9,3,2],[8,9,3,2],[12,7,2,4],[15,7,5,1]];
const okC=(x,y)=>x>0&&x<20&&y>=0&&y<11&&(has(S,x,y)||has(S,x,y+1));
const PL={piso:[1,1,6],telhado:[9,1,11],grade:[1,4,8],corrente:[11,4,5],laje:[1,8,5],tabua:[8,8,5],telhinha:[15,8,5]};
const plSet=new Set();for(const [a,b,w] of Object.values(PL))for(let x=a;x<a+w;x++)for(const y of[b-1,b,b+1])plSet.add(x+','+y);
function mapa(){const m=new Map();return{m,set(x,y,v){m.set(x+','+y,v)},has:(x,y)=>m.has(x+','+y)}}
// relevo desenhado à mão: [largura, linha do chão] da esquerda para a direita (linha 99 = buraco sem fundo)
function relevo(M,perfil,h,erros,id){let x=0;const col=[];for(const[w,r]of perfil)for(let i=0;i<w;i++)col.push(r);
 perfil.forEach(([w,r],i)=>{const x0=x;x+=w;if(r>=99)return;const e=i>0&&perfil[i-1][1]>r?perfil[i-1][1]:0,d=i<perfil.length-1&&perfil[i+1][1]>r?perfil[i+1][1]:0;
  bloco(M,x0,r,w,h-r,e,d,erros,id);});return col;}
// bloco de terra: e/d = linha onde começa o vizinho mais baixo (0 = encostado)
function bloco(M,x0,r,w,h,e,d,erros,id){let L=w-(e?3:0)-(d?3:0);const seg=[];if(e)seg.push([17,1,3,'e']);
  let c0=e?4:d?1+(8-L%8)%8:1;for(let i=0;i<L;i++)seg.push([1+(c0-1+i)%8,1,1]);if(d)seg.push([10,1,3,'d']);
  let x=x0;for(const[ax,ay,sw,lado]of seg){for(let i=0;i<sw;i++){const c=ax+i;
    if(!M.has(x+i,r-1)&&okC(c,ay-1))M.set(x+i,r-1,[0,c,ay-1,0]);
    for(let k=0;k<h;k++){const y=r+k;let v;
     const borda=(lado=='e'&&i==0)||(lado=='d'&&i==2);const lim=lado=='e'?e:d;
     if(ay==3){const n=1+(x+i)%4;v=k<2?[0,c,3+k,0]:[0,n,k%2==0?4:4,k%2==0?F:0];if(k==2&&h==4)v=[0,n,3,0];if(k==3&&h==4)v=[0,n,4,0];}
     else if(borda){v=k==0?[0,c,1,0]:y<lim?(k==1?[0,c,2,0]:[0,lado=='e'?15:16,9,0]):y==lim?[0,c,3,0]:[0,c,4,(y-lim)%2?0:F];}
     else v=k<4?[0,c,ay+k,0]:[0,c,ay+3,k%2==0?F:0];
     const borda2=(lado=='e'&&i==0)||(lado=='d'&&i==2),lim2=lado=='e'?e:d;if(ay!=3&&sw==3&&k>0&&(!borda2||y>=lim2)){const n=1+(x+i)%8;v=k<4?[0,n,1+k,0]:[0,n,4,k%2==0?F:0];}
     M.set(x+i,y,v);}}x+=sw;}}
function plat(M,t,x,y,q){const[a,b,w0]=PL[t],w=q||w0;for(let i=0;i<w;i++)for(const k of[-1,0,1])if(!M.has(x+i,y+k)||k==0)M.set(x+i,y+k,[1,a+i%w0,b+k,0]);}
function solido(M,x,y){const v=M.m.get(x+','+y);return v&&v[0]==0&&has(S,v[1],v[2]);}
// parede de terra escura atrás de valas e buracos: tudo que fica abaixo das duas bordas
function tras(M,w,h){const R=mapa();const topo=[];for(let x=0;x<w;x++){let y=0;while(y<h&&!solido(M,x,y))y++;topo.push(y)}
 for(let x=0;x<w;x++){let l=99,r=99;for(let k=x;k>=0;k--)l=Math.min(l,topo[k]);for(let k=x;k<w;k++)r=Math.min(r,topo[k]);
  let l2=99,r2=99;for(let k=1;k<=26&&x-k>=0;k++)if(topo[x-k]<topo[x]){l2=topo[x-k];break}for(let k=1;k<=26&&x+k<w;k++)if(topo[x+k]<topo[x]){r2=topo[x+k];break}
  const b=Math.max(l2,r2);if(b>=99||topo[x]<=b+1)continue;for(let y=b;y<Math.min(h,topo[x]+1);y++){const k=y-b;const c=1+x%8;R.set(x,y,k<4?[0,c,1+k,0]:[0,c,4,k%2==0?F:0]);}
  R.set(x,b-1,[0,1+x%8,0,0]);}
 return R;}
function dados(M){const B=Buffer.alloc(2+M.m.size*12);let o=2;for(const[k,v]of M.m){const[x,y]=k.split(',').map(Number);B.writeInt16LE(x,o);B.writeInt16LE(y,o+2);B.writeUInt16LE(v[0],o+4);B.writeUInt16LE(v[1],o+6);B.writeUInt16LE(v[2],o+8);B.writeUInt16LE(v[3]||0,o+10);o+=12}return B.toString('base64');}
const PE=r=>r*T+10;
const ENF={jaula:['fu',[0,0,257,292],-6],altar:['fu',[261,0,213,194],-5],morta:['fu',[478,0,479,585],-7],braseiro:['fu',[961,0,147,196],-5],jizoq:['fu',[1112,0,188,196],-5],armaduras:['fu',[1304,0,262,227],-5],mitorii:['mi',[0,0,442,415],-7],micorrimao:['mi',[446,0,271,149],-5],mitoro:['mi',[721,0,115,323],-5],miplacas:['mi',[840,0,220,239],-6],mibarco:['mi',[1064,0,308,299],-6],mirocha:['mi',[1376,0,176,173],-5],iwpilar:['iw',[0,0,160,334],-6],iwguarda:['iw',[164,0,293,140],-5],iwtenda:['iw',[461,0,304,198],-6],iwposte:['iw',[769,0,144,293],-6],iwtreino:['iw',[917,0,208,175],-5],iwjunco:['iw',[1129,0,214,124],-5],tumulos:['on',[0,0,239,179],-5],sinao:['on',[243,0,299,323],-6],roupas:['on',[546,0,275,197],-6],carroca:['on',[825,0,291,265],-6],cestos:['on',[1120,0,214,182],-5],gato:['on',[1338,0,110,184],-5],bandeira:['ko',[0,0,190,566],-6],lancas:['ko',[194,0,260,372],-6],lampiao:['ko',[458,0,135,344],-5],tambor:['ko',[597,0,226,323],-5],escudo:['ko',[827,0,179,272],-5],pinheiro:['ko',[1010,0,327,287],-6],guindaste:['os',[0,0,309,405],-6],barris:['os',[315,0,177,157],-5],barraca:['os',[498,0,309,257],-6],pilha:['os',[813,0,193,157],-5],barcao:['os',[1012,0,330,139],-5],amarra:['os',[1348,0,154,153],-5],poste:['po',[0,0,150,262],-5],bote:['po',[154,0,264,140],-5],vigia:['po',[422,0,218,441],-6],rede:['po',[644,0,219,198],-5],guarda:['po',[867,0,254,152],-5],junco:['po',[1125,0,196,146],-5],toro:['ch',[0,0,113,276],-5],fogao:['ch',[117,0,212,203],-5],armario:['ch',[333,0,190,342],-6],caixotes:['ch',[527,0,215,184],-5],biombo:['ch',[746,0,247,237],-6],bonsai:['ch',[997,0,205,193],-5],espantalho:['vi',[0,0,205,269],-5],varal:['vi',[209,0,423,497],-6],fardos:['vi',[636,0,249,203],-5],poco:['vi',[889,0,288,331],-5],cerca:['vi',[1181,0,230,152],-5],arroz:['vi',[1415,0,256,191],-5],arrozal:['vi',[1415,0,256,191],2],dojo:['vi_dojo',[0,0,1687,734],-7],bambuzao:['bb',[0,0,369,733],-7],bambuzinho:['bb',[373,0,234,409],-6],raposa:['bb',[611,0,139,235],-5],hokora:['bb',[754,0,263,317],-7],samambaia:['bb',[1021,0,248,153],-5],feixe:['bb',[1273,0,217,95],-5],cortina:['bb',[373,0,234,409],2],pinheiro:['estr',[1038,368,358,337],-6],bordo:['estr',[1400,368,363,330],-6],seca:['estr',[0,718,298,335],-6],moita:['estr',[303,716,368,185],-5],placa:['obj',[2414,0,365,419],-5],ema:['obj',[1332,61,425,359],-5],santuario:['estr',[918,0,423,344],-7],torii:['torii',[0,0,945,838],-4],casa:['estr',[429,0,486,363],-7]};
const FUN={fucas:['fu_castelo','x',null],futro:['fu_trono','x',null],fuint:['fu_interior','x',null],fupas:['fu_passo','x',null],mitor:['mi_torii','x',null],micor:['mi_corredores','x',null],mipal:['mi_palco','x',null],mibos:['mi_bosque','x',null],iw:['iw_fundo','x',null],iwp:['iw_pontes','x',null],on:['on_fundo','x',null],onbeco:['on_becos','x',null],onjar:['on_jardim','x',null],ko:['ko_fundo','x',null],kotel:['ko_telhados','x',null],kotor:['ko_torre','x',null],os:['os_fundo','x',null],arena:['os_arena','x',null],po:['po_fundo','x',null],ch:['ch_jardim','x',null],arrozal:['vi_arrozal','vi_meio',null],aldeia:['vi_fundo','vi_meio',-54],telhados:['vi_fundo','vi_meio',150],celeiro:['vi_celeiro','vi_meio',null],bambuzal:['bb_fundo','bb_meio',-70],estrada:['ky_fundo','ky_meio',14],cemiterio:['fundo_cemiterio','meio_cemiterio',-81],ponte:['fundo_ponte','meio_ponte',-89],vila:['fundo_vila','meio_vila',-7],santuario:['fundo_santuario','meio_santuario',-89]};
const RES={feitico:'objetos/parede_feiticeiro.tscn',castelo:'objetos/parede_castelo.tscn',chefe:'inimigos/chefe.tscn',adega:'objetos/parede_adega.tscn',tabuas:'objetos/parede_tabuas.tscn',mukuro:'personagens/mukuro.tscn',hotaru:'personagens/hotaru.tscn',hud:'interface/hud.tscn',arvore:'interface/arvore.tscn',invocar:'interface/invocar.tscn',comandos:'interface/comandos.tscn',bambu:'objetos/bambu.tscn',parede:'objetos/parede_rachada.tscn',lanterna:'objetos/lanterna.tscn',inimigo:'inimigos/inimigo.tscn'};
const SCR={ronda:'objetos/orbe_ronda.gd',ferreiro:'objetos/ferreiro.gd',fim:'objetos/fim.gd',chuva:'objetos/chuva.gd',veu:'objetos/veu.gd',emboscada:'objetos/emboscada.gd',cai:'objetos/tabua_cai.gd',nevoa:'objetos/nevoa.gd',velhinha:'objetos/velhinha.gd',roda:'objetos/roda.gd',espantalho:'objetos/espantalho.gd',esconderijo:'objetos/esconderijo.gd',tampa:'objetos/tampa.gd',agua:'objetos/agua.gd',sala:'salas/sala.gd',fala:'objetos/fala.gd',efeitos:'efeitos/efeitos.gd',porta:'objetos/porta.gd',bau:'objetos/bau.gd',moeda:'objetos/moeda.gd',portao:'objetos/portao.gd',alavanca:'objetos/alavanca.gd',jizo:'objetos/jizo.gd',cartografo:'objetos/cartografo.gd',luta:'objetos/luta.gd'};
function sala(s){const erros=[];const M=mapa();
 if(s.K){const plk=plSet;for(const[f,ax,ay,w,h,x,y,v]of s.K)for(let i=0;i<w;i++)for(let j=0;j<h;j++){const a=ax+i,b=ay+j;if(f?!plk.has(a+','+b):!okC(a,b))continue;M.set(x+i,y+j,[f,a,b,v?F:0])}}
 else relevo(M,s.chao,s.h,erros,s.id);
 for(const[x,y,w,h,e,d,pedras=w]of s.blocos||[]){bloco(M,x,y,w,h,e?y+h:0,d?y+h:0,erros,s.id);for(let i=(e?1:0);i<pedras;i++)M.set(x+i,y+h-1,[0,4+i%4,8,0]);}
 for(const[x,y,w,h]of s.madeira||[])for(let i=0;i<w;i++)for(let k=0;k<h;k++)M.set(x+i,y+k,[2,(x+i)%16,(y+k+16)%8,0]);
 for(const[t,x,y,q]of s.plats||[])plat(M,t,x,y,q);
 const R=s.aberta?mapa():tras(M,s.w,s.h);for(const[x,y,w,h]of s.gruta||[])for(let i=0;i<w;i++)for(let k=0;k<h;k++)R.set(x+i,y+k,[0,1+(x+i)%8,4,k%2?F:0]);for(const[x,y,w,h]of s.tabuas||[])for(let i=0;i<w;i++)for(let k=0;k<h;k++)R.set(x+i,y+k,[2,(x+i)%16,(y+k+16)%8,0]);M.set(0,-(s.alto||0),[1,1,2,0]);if(!M.has(s.w-1,s.h-1))M.set(s.w-1,s.h-1,[1,1,2,0]);
 const W=s.w*T,H=s.h*T,duas=H>1000;const used=new Set(['mukuro','hotaru','hud','arvore','invocar','comandos','sala','efeitos']);
 let b='';const no=(n,t,p,l)=>{b+=`[node name="${n}" type="${t}" parent="${p}"]\n${l.filter(Boolean).join('\n')}\n\n`};const inst=(n,r,p,l=[])=>{used.add(r);b+=`[node name="${n}" parent="${p}" instance=ExtResource("${r}")]\n${l.join('\n')}\n\n`};
 const scr=(n,r,x,y,l=[],p='.',t='Node2D')=>{used.add(r);no(n,t,p,[`position = Vector2(${x}, ${y})`,`script = ExtResource("${r}")`,...l])};
 no('Ceu','Polygon2D','.',['z_index = -25','color = Color(0.09, 0.12, 0.16, 1)',`polygon = PackedVector2Array(-1500, -1500, ${W+1500}, -1500, ${W+1500}, ${H}, -1500, ${H})`]);
 const[fu,me,my]=FUN[s.fundo];
 // fundo e meio andam mais devagar que a sala; nas salas de duas telas também na vertical
 const cam=(n,t,sx,sy,z,esc,y)=>{no(n,'Parallax2D','.',[`z_index = ${z}`,`scroll_scale = Vector2(${sx}, ${sy})`]);const larg=1536*esc-1,q=Math.ceil(((W-1536)*sx+1536+300)/larg);for(let i=-1;i<q;i++)no('Parte'+(i+2),'Sprite2D',n,[`position = Vector2(${Math.round(i*larg)}, ${y})`,`scale = Vector2(${esc}, ${esc})`,`texture = ExtResource("${t}")`,'centered = false',(i+2)%2?'flip_h = true':''].map((l,k)=>l))};
 const altas=Math.max(0,H-864),e1=(884+altas*.25)/864,base=me&&my!=null?662-my:0;
 if(s.fundos)s.fundos.forEach(([f,r,e,pe=.855],i)=>cam('Fundo'+(i+1),'f_'+f,.45,1,-20,e,Math.round(r*T+10-864*pe*e)));
 else if(s.fundo=='celeiro')cam('Fundo','fundo',.45,1,-20,1.02,s.alto?-200:-190);
 else if(duas){cam('Fundo','fundo',.15,.25,-20,+e1.toFixed(3),-10);if(base)cam('Meio','meio',.45,.6,-15,1.6,Math.round(s.base*T+22-altas*.4-base*1.6));}
 else if(s.alto){cam('Fundo','fundo',.15,0,-20,1.02,-10);const e=s.fundo=='cemiterio'||s.fundo=='bambuzal'?1.25:1;/*if(base)cam2*/if(base)cam('Meio','meio',.45,1,-15,e,Math.round(662-(662-my)*e));}
 else{cam('Fundo','fundo',.15,1,-20,1.03,-10);if(base)cam('Meio','meio',.45,1,-15,1,my);}
 if(R.m.size)no('TerraDeTras','TileMapLayer','Tras',['modulate = Color(0.42, 0.42, 0.5, 1)',`tile_map_data = PackedByteArray("${dados(R)}")`,'tile_set = ExtResource("pecas")','collision_enabled = false']);
 b=b.replace('[node name="TerraDeTras"','[node name="Tras" type="Node2D" parent="."]\nz_index = -10\n\n[node name="TerraDeTras"');
 no('Pecas','TileMapLayer','.',['z_index = -2',`tile_map_data = PackedByteArray("${dados(M)}")`,'tile_set = ExtResource("pecas")']);
 (s.linhas||[]).forEach((l,i)=>l.larg?(used.add('madeira'),no('Contorno'+(i+1),'Sprite2D','.',['z_index = -2','texture_repeat = 2',`position = Vector2(${Math.round(l[0])*T}, ${Math.floor(l[1])*T+30})`,'texture = ExtResource("madeira")','centered = false','region_enabled = true',`region_rect = Rect2(${(Math.round(l[0])%16+16)%16*T}, ${(Math.floor(l[1])+16)%8*T+30}, ${Math.round(l[2]-l[0]+.1)*T}, 34)`])):no('Contorno'+(i+1),'Line2D','.',['z_index = -2',`points = PackedVector2Array(${l.map(v=>v*T).join(', ')})`,`width = 2.5`,'default_color = Color(0.07, 0.055, 0.05, 1)']));
 no('Escuro','Polygon2D','.',['z_index = -2',`polygon = PackedVector2Array(-200, ${H-101}, ${W+200}, ${H-101}, ${W+200}, ${H+4}, -200, ${H+4})`,'vertex_colors = PackedColorArray(0.06, 0.05, 0.06, 0, 0.06, 0.05, 0.06, 0, 0.06, 0.05, 0.06, 0.85, 0.06, 0.05, 0.06, 0.85)']);
 no('Enfeites','Node2D','.',[]);const cont={};
 for(const[t,x,r,e,f]of s.enf||[]){const[tx,q,z]=ENF[t];cont[t]=(cont[t]||0)+1;used.add(tx);no(t[0].toUpperCase()+t.slice(1)+cont[t],'Sprite2D','Enfeites',[`z_index = ${z}`,`position = Vector2(${x*T}, ${PE(r)})`,`scale = Vector2(${e}, ${e})`,`texture = ExtResource("${tx}")`,'centered = false',tx=='fu'?'modulate = Color(0.78, 0.8, 0.9, 1)':tx=='mi'?'modulate = Color(0.8, 0.84, 0.94, 1)':tx=='iw'?'modulate = Color(0.84, 0.88, 0.95, 1)':tx=='on'?'modulate = Color(0.8, 0.84, 0.92, 1)':tx=='ko'?'modulate = Color(0.78, 0.82, 0.9, 1)':tx=='os'?'modulate = Color(0.8, 0.84, 0.9, 1)':tx=='po'?'modulate = Color(0.78, 0.84, 0.92, 1)':tx=='ch'?'modulate = Color(0.72, 0.75, 0.82, 1)':tx=='vi_dojo'?'modulate = Color(0.78, 0.82, 0.88, 1)':tx=='vi'?(z==-6?'modulate = Color(0.62, 0.68, 0.76, 1)':'modulate = Color(0.8, 0.83, 0.88, 1)'):'',`offset = Vector2(${-q[2]/2}, ${-q[3]+6})`,f?'flip_h = true':'','region_enabled = true',`region_rect = Rect2(${q.join(', ')})`])}
 no('Entradas','Node2D','.',[]);for(const[n,x,r]of s.entradas||[])no(n,'Marker2D','Entradas',[`position = Vector2(${x*T}, ${PE(r)})`]);
 // paredes invisíveis nas pontas que não têm saída (de y até y)
 for(const[n,x,y0,y1]of s.muros||[])no(n,'StaticBody2D','.',[`position = Vector2(${x*T}, ${(y0+y1)/2*T})`]),b+=`[node name="Forma" type="CollisionShape2D" parent="${n}"]\nshape = SubResource("m${s.muros.findIndex(m=>m[0]==n)}")\n\n`;
 for(const p of s.portas||[])scr(p.n,'porta',p.x*T,p.y*T,[p.d?`destino = "${p.d}"\nentrada = "${p.e}"`:`aviso = "${p.a}"`,`tamanho = Vector2(${p.w*T}, ${p.h*T})`]);
 for(const o of s.objs||[]){const[tp,n,x,r,l]=o;if(tp=='lanterna'||tp=='bambu'||tp=='parede'||tp=='tabuas'||tp=='adega'||tp=='castelo'||tp=='feitico')inst(n,tp,'.',[`position = Vector2(${x*T}, ${PE(r)})`]);else scr(n,tp,x*T,tp=='moeda'?r*T-60:PE(r),l||[],'.',['portao','tampa','cai','veu'].includes(tp)?'StaticBody2D':['agua','roda','espantalho'].includes(tp)?'Sprite2D':'Node2D')}
 if(s.esconde){const[x,y,w,h,f,pa,te,dir]=s.esconde;used.add('madeira');scr('Esconderijo','esconderijo',x*T,y*T,[`parede = NodePath("../${pa}")`,`tesouro = NodePath("../${te}")`]);const pd=(n,a,l)=>no(n,'Sprite2D','Esconderijo',[`position = Vector2(${a*T}, 0)`,'texture_repeat = 2','texture = ExtResource("madeira")','centered = false','region_enabled = true',`region_rect = Rect2(${(x+a)%16*T}, ${(y+16)%8*T}, ${l*T}, ${h*T})`]);pd('Resto',dir?0:f,w-f);pd('Frente',dir?w-f:0,f);no('Beira','Line2D','Esconderijo/Frente',[`points = PackedVector2Array(${dir?f*T:0}, 0, ${dir?f*T:0}, ${h*T})`,`width = 2.5`,'default_color = Color(0.07, 0.055, 0.05, 1)']);}
 let i=0;for(const[t,x,r]of s.moedas||[])scr('Moeda'+(++i),'moeda',x*T,r*T-60,t?['ouro = true']:[]);
 let pai='.';if(s.luta){scr('Luta',s.gatilho?'emboscada':'luta',0,0,[s.gatilho?`gatilho = ${s.gatilho*T}.0`:'',`chave = "${s.luta}"`,`recado = "${s.recado}"`,s.ensina?`ensina = "${s.ensina}"`:''].filter(Boolean));}
 inst('Mukuro','mukuro','.',[`position = Vector2(${s.inicio[0]*T}, ${PE(s.inicio[1])})`]);inst('Hotaru','hotaru','.',[`position = Vector2(${s.inicio[0]*T-110}, ${PE(s.inicio[1])-20})`]);
 i=0;for(const[t,x,r]of s.inimigos||[])inst(t[0].toUpperCase()+t.slice(1)+(++i),'inimigo',s.luta?'Luta':'.',[`position = Vector2(${x*T}, ${PE(r)})`,`tipo = "${t}"`]);
 if(s.chefe)inst(s.chefe[0],'chefe','Luta',[`position = Vector2(${s.chefe[2]*T}, ${PE(s.chefe[3])})`,`tipo = "${s.chefe[1]}"`]);
 i=0;for(const[x,t,q]of s.falas||[])scr('Fala'+(++i),'fala',x*T,400,[`texto = "${t}"`,`tempo = ${q}`]);
 for(const n of['hud','arvore','invocar','comandos'])inst({hud:'HUD',arvore:'Arvore',invocar:'Invocar',comandos:'Comandos'}[n],n,'.');
 if(s.fim){used.add('fim');no('Fim','CanvasLayer','.',['script = ExtResource("fim")',`chave = "${s.luta}"`,`texto = "${s.fim}"`]);}
 no('Efeitos','Node2D','.',['script = ExtResource("efeitos")']);
 let hd='[gd_scene format=4]\n\n[ext_resource type="TileSet" path="res://salas/pecas_fukuoka.tres" id="pecas"]\n';
 for(const u of used)hd+=RES[u]?`[ext_resource type="PackedScene" path="res://${RES[u]}" id="${u}"]\n`:SCR[u]?`[ext_resource type="Script" path="res://${SCR[u]}" id="${u}"]\n`:`[ext_resource type="Texture2D" path="res://assets/${u=='madeira'?'pecas/fu_parede.png':'cenario/'+(u=='fu'?'fu_objetos':u=='mi'?'mi_objetos':u=='iw'?'iw_objetos':u=='on'?'on_objetos':u=='ko'?'ko_objetos':u=='os'?'os_objetos':u=='po'?'po_objetos':u=='ch'?'ch_objetos':u=='vi'?'vi_objetos':u=='vi_dojo'?'vi_dojo':u=='bb'?'bb_objetos':u=='torii'?'ky_torii':u=='estr'?'at_estruturas':'at_obj1')+'.webp'}" id="${u}"]\n`;
 hd+=`[ext_resource type="Texture2D" path="res://assets/cenario/${fu}.webp" id="fundo"]\n${[...new Set((s.fundos||[]).map(f=>f[0]))].map(f=>`[ext_resource type="Texture2D" path="res://assets/cenario/${f}.webp" id="f_${f}"]
`).join('')}${base?`[ext_resource type="Texture2D" path="res://assets/cenario/${me}.webp" id="meio"]`:''}\n\n`;
 (s.muros||[]).forEach((m,k)=>hd+=`[sub_resource type="RectangleShape2D" id="m${k}"]\nsize = Vector2(64, ${(m[3]-m[2])*T})\n\n`);
 hd+=`[node name="${s.id}" type="Node2D"]\nscript = ExtResource("sala")\nnome = "${s.nome}"\n\n`;
 fs.writeFileSync('godot/salas/'+s.id.toLowerCase()+'.tscn',(hd+b).replace(/\n{3,}/g,'\n\n'));
 const tot=(s.chao||[]).reduce((a,c)=>a+c[0],0);if(s.chao&&tot!=s.w)erros.push(s.id+' soma '+tot);console.log(s.id,M.m.size,'blocos',R.m.size,'atrás',erros.join(' | '));}
const E=-.5,C=(n,x,d,e,y=6,h=40)=>({n,x,y,w:1,h,d,e});
const fila=(t,x,r,n)=>[...Array(n).keys()].map(i=>[t,x+i*PL[t][2],r]);
const nev=(w,h,d,y=-3)=>['nevoa','Nevoa',-3,y,[`tamanho = Vector2(${(w+6)*64}, ${h*64+200})`,`densa = ${d}`]];
const rio=(n,x,r,w)=>['agua',n,x,r,[`largura = ${w*64}.0`]];
const mar=(n,x,r,w,e=1)=>['agua',n,x,r,[`largura = ${w*64}.0`,`esforco = ${e}.0`]];
const cede=(n,x,r)=>['cai',n,x,r,['regiao = "mi"']];
const CAS={fundo:'fucas',fundos:[['fu_castelo',10,1.15,.86]]},INT={fundo:'fuint',fundos:[['fu_interior',10,1.15,.765]]};
const ronda=(n,x,r,dx,dy,t,c=0)=>['ronda',n,x,r,[`ate = Vector2(${dx*64}, ${dy*64})`,`tempo = ${t}`,`comeco = ${c}`]];
