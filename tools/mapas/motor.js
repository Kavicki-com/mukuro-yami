// Amplia as salas do jogo a partir de trechos desenhados à mão (tools/mapas/regioes/*.js).
//  nova(sala)            sala inteira, no formato dos montadores de cada região
//  enxerta(id, X, trecho) abre a sala na coluna X e encaixa o trecho; tudo que estava à direita anda para lá
//  mais(id, trecho)      só acrescenta coisas, em coordenadas da sala
// Parte sempre das salas do commit BASE: rodar de novo dá o mesmo resultado.
const fs=require('fs'),path=require('path'),cp=require('child_process');const T=64,DIR='godot/salas/';
const BASE='92db6e7';const NOME={ky:'kyoto',bb:'bambuzal',vi:'vila',ch:'casa_de_cha',po:'ponte',os:'osaka',ko:'himeji',on:'onomichi',iw:'iwakuni',mi:'miyajima',fu:'fukuoka'};
const TIPO={ky:{'1,0':'poste','9,0':'poste','15,7':'poste','1,3':'pedra','8,7':'raiz','11,3':'pier','1,7':'casa'},bb:{'1,0':'bambu','5,0':'bambu','7,3':'bambu','12,0':'pedra','11,3':'','1,3':'bambu','15,3':'bambu'},
vi:{'1,0':'poste','9,0':'palha','1,3':'casa','11,3':'pier','1,7':'xis','2,7':'xis','8,7':'poste','15,7':'poste'},ch:{'1,0':'poste','9,0':'casa','1,3':'poste','11,3':'poste','1,7':'xis','8,7':'pedra','15,7':'poste'},
po:{'1,0':'pier','9,0':'pier','1,3':'pier','11,3':'pier','1,7':'pier','8,7':'','15,7':'pedra'},os:{'1,0':'poste','9,0':'casa','1,3':'poste','11,3':'','1,7':'poste','8,7':'poste','15,7':'andaime'},
ko:{'1,0':'poste','9,0':'casa','10,0':'casa','1,3':'poste','11,3':'pedra','1,7':'poste','8,7':'bambu','15,7':'pedra'},on:{'1,0':'poste','9,0':'casa','10,0':'casa','1,3':'poste','11,3':'bambu','1,7':'pedra','8,7':'pedra','15,7':'poste'},
iw:{'1,0':'poste','9,0':'poste','1,3':'pedra','11,3':'poste','1,7':'pedra','8,7':'poste','15,7':'bambu'},mi:{'1,0':'pier','9,0':'pier','1,3':'pier','11,3':'pier','1,7':'pedra','8,7':'','15,7':'pier'},
fu:{'1,0':'poste','9,0':'casa','1,3':'poste','11,3':'corda','1,7':'pedra','8,7':'poste','15,7':'casa'}};
// plataforma que é caixa ou fardo: o apoio é uma pilha da própria peça (região:peça -> linha da folha, altura do desenho)
const PILHA={vi:{'1,7':[512,40]},ch:{'1,7':[512,86]},os:{}};
const CONSTRUCAO=new Set(['casa','dojo','santuario','carroca','barraca','iwtenda']);   // prédio que se atravessa por dentro fica atrás; o resto do cenário, na frente
// barraca, tenda e quadro de placas tinham o tamanho de um brinquedo perto dos personagens (Mukuro = 238 px)
const CRESCE={carroca:1.45,barraca:1.4,iwtenda:1.5,miplacas:1.45};
// quanto a beira direita da peça a difere da beira esquerda da peça b: o meio do piso usa a sequência que menos aparece
const folhas={};function folha(r){if(folhas[r])return folhas[r];const f=`godot/assets/pecas/${r}_plataformas.png`,B=fs.readFileSync(f),w=B.readUInt32BE(16);return folhas[r]={w,px:cp.execFileSync('ffmpeg',['-v','error','-i',f,'-f','rawvideo','-pix_fmt','rgba','-'],{maxBuffer:1e9})}}
const custos={};function custo(r,a,la,b,lb){const k=[r,a,la,b,lb].join();if(k in custos)return custos[k];const{w,px}=folha(r);let s=0;for(let y=0;y<192;y++){const p=((la-1)*64+y)*w*4+(a*64+63)*4,q=((lb-1)*64+y)*w*4+b*64*4,A=px[p+3],Z=px[q+3];for(let i=0;i<3;i++)s+=Math.abs(px[p+i]*A-px[q+i]*Z)/255;s+=Math.abs(A-Z)}return custos[k]=s}
function sequencia(r,a,w,pe,pd){const[c0,l,n]=a,F=l+12,meio=[...Array(n-2)].map((_,i)=>c0+1+i),op=[...Array(w)].map((_,i)=>i==0&&pe?[[c0,F]]:i==w-1&&pd?[[c0+n-1,F]]:meio.map(c=>[c,l]));
 let t=op[0].map(o=>({s:0,v:[o[0]]})),u=op[0];for(let i=1;i<w;i++){t=op[i].map(o=>{let m=null;t.forEach((q,j)=>{const rep=q.v.slice(-2).includes(o[0])?400:0,s=q.s+custo(r,u[j][0],u[j][1],o[0],o[1])+rep;if(!m||s<m.s)m={s,v:q.v,}});return{s:m.s,v:[...m.v,o[0]]}});u=op[i]}return t.reduce((x,y)=>y.s<x.s?y:x).v}
const mots={};let saida=null;
function motor(r){if(mots[r])return mots[r];const cod=fs.readFileSync(path.join(__dirname,'motores',r+'.js'),'utf8').replace(/^const fs=require\('fs'\);/,'');
 const f={...fs,writeFileSync:(n,t)=>{saida=t}};
 const m=new Function('fs','process','console',cod+'\n;SCR.espinho="objetos/espinho.gd";for(const o of["ponte_bambu","jangada","conves","lampiao_mare","apoio","casa","toldo","atravessa","lampiao_areia","areia","carga","biombo","escuro","acorda","agua","tabua_cai","barco","plataforma_corda","solta_barris","vento","escuro","veu","orbe_ronda","nevoa","chuva","roda","jizo","portao","alavanca","tampa","cartografo","bau","fachada"])if(!Object.values(SCR).includes("objetos/"+o+".gd"))SCR[o]="objetos/"+o+".gd";else if(!SCR[o])SCR[o]="objetos/"+o+".gd";return {PL,ENF,FUN,C:(typeof C!="undefined"?C:null),sala}')(f,process,{log:(...a)=>{if(/largura/.test(a.join(' '))||/soma/.test(a.join(' '))&&!/\b2 blocos/.test(a.join(' ')))console.log('AVISO',...a)}});
 const t=fs.readFileSync(`godot/salas/pecas_${NOME[r]}.tres`,'utf8').match(/id="plat"\][\s\S]*?(?=\n\[)/)[0];m.def=new Set([...t.matchAll(/^(\d+:\d+)\/0 = 0/gm)].map(x=>x[1]));return mots[r]=m;}
const blocos=t=>t.replace(/\r/g,'').split(/\n(?=\[)/).map(b=>b.trimEnd());const junta=b=>b.join('\n\n').replace(/(\[ext_resource[^\n]*)\n\n(?=\[ext_resource)/g,'$1\n')+'\n';
const cab=b=>{const l=b.split('\n')[0];return{n:(l.match(/^\[node name="([^"]+)"/)||[])[1],p:(l.match(/ parent="([^"]*)"/)||[])[1],l}};
const cel=b=>{const m=b.match(/PackedByteArray\("([^"]*)"\)/);const B=Buffer.from(m[1],'base64');const C=new Map();for(let i=2;i+12<=B.length;i+=12)C.set(B.readInt16LE(i)+','+B.readInt16LE(i+2),[2,4,6,8].slice(0,4).map(k=>B.readUInt16LE(i+2+k)));return C};
const poe=(b,C)=>{const B=Buffer.alloc(2+12*C.size);let i=2;for(const[k,v]of C){const[x,y]=k.split(',').map(Number);B.writeInt16LE(x,i);B.writeInt16LE(y,i+2);v.forEach((q,j)=>B.writeUInt16LE(q,i+4+j*2));i+=12}return b.replace(/PackedByteArray\("[^"]*"\)/,()=>`PackedByteArray("${B.toString('base64')}")`)};
const pos=b=>{const m=b.match(/^position = Vector2\(([-\d.]+), ([-\d.]+)\)/m);return m?[+m[1],+m[2]]:null};const n2=v=>+v.toFixed(2);
const move=(b,dx,dy=0)=>b.replace(/^position = Vector2\(([-\d.]+), ([-\d.]+)\)/m,(_,x,y)=>`position = Vector2(${n2(+x+dx)}, ${n2(+y+dy)})`);
const larg=C=>{let w=0,h=0,t=0;for(const k of C.keys()){const[x,y]=k.split(',').map(Number);w=Math.max(w,x+1);h=Math.max(h,y+1);t=Math.min(t,y)}return{w,h,t}};
// ---- acabamento igual ao da revisão 1: pontas, apoios, enfeites recuados
function acaba(r,txt,s){const m=motor(r);let b=blocos(txt);const iP=b.findIndex(x=>cab(x).n=='Pecas');const C=cel(b[iP]);const {h}=larg(C);
 const conta={};let nomeE={};(s.enf||[]).forEach(([t,x,y,e,f,fr])=>{conta[t]=(conta[t]||0)+1;nomeE[t[0].toUpperCase()+t.slice(1)+conta[t]]=fr});
 b=b.map(x=>{const c=cab(x);if(c.p!='Enfeites')return x;const bz=/^Bambuzao/.test(c.n);const tras=CONSTRUCAO.has(c.n.replace(/\d+$/,'').toLowerCase());const z=tras?-1:bz?6:4;return move(x.replace(/^z_index = .*$/m,'z_index = '+z),0,tras?-12:12)});
 const nos=[];const col=[];let n=0,uc=0,ua=0,up=0;const ps=(s.plats||[]).map(([t,x,y,q])=>({a:m.PL[t],x,y,w:q||m.PL[t][2]})).sort((a,c)=>a.y-c.y);
 for(const p of ps){const x2=p.x+p.w-1;const viz=x=>C.has(x+','+p.y)||(s.emenda||[]).some(([a,q,z])=>q==p.y&&x>=a&&x<z);if(r=='iw'&&p.a[0]==1&&p.a[1]==1&&p.w>6)for(let i=6;i<p.w-1;i++)for(const q of[-1,0,1]){const c=C.get((p.x+i)+','+(p.y+q));if(c&&c[0]==1)c[1]=2+(i-1)%4}else if(r=='iw'&&p.a[0]==1&&p.a[1]==1&&p.w==6);
  for(const[x,v]of[[p.x,p.x-1],[x2,x2+1]]){if(viz(v))continue;for(const q of[-1,0,1]){const c=C.get(x+','+(p.y+q));if(c&&c[0]==1&&c[2]<12&&m.def.has(c[1]+':'+(c[2]+12)))c[2]+=12}}
  if(p.a[2]>3&&p.w>3&&!(r=='iw'&&p.a[0]==1&&p.a[1]==1)&&m.def.has(p.a[0]+':'+(p.a[1]+12))){const pe=!viz(p.x-1),pd=!viz(x2+1);if(p.w!=p.a[2]||!pe||!pd)sequencia(r,p.a,p.w,pe,pd).forEach((k,i)=>{for(const q of[-1,0,1]){const c=C.get((p.x+i)+','+(p.y+q));if(c&&c[0]==1&&m.def.has(k+':'+c[2]))c[1]=k}})}}
 const so=(x,y)=>{for(let q=y;q<h;q++){const c=C.get(x+','+q);if(c&&c[0]!=1)return q}return h};
 const agua=(s.objs||[]).filter(o=>o[0]=='agua').map(o=>({x:o[2],w:+((o[4]||[]).join('\n').match(/largura = ([\d.]+)/)||[0,0])[1]/T,y:o[3]}));const molha=(x,y)=>agua.some(a=>x>=a.x*T-8&&x<=(a.x+a.w)*T+8&&a.y>=y-1);
 const piso2=(x,y)=>ps.filter(q=>q.y>y&&x>=q.x*T+4&&x<=(q.x+q.w)*T-4).reduce((a,q)=>Math.min(a,q.y),999);
 for(const p of ps){const x2=p.x+p.w-1;let tp=TIPO[r][p.a[0]+','+(p.a[1]-1)];if(tp===undefined){console.log('SEM TIPO',s.id,p);continue}if(!tp)continue;
  const ab=C.get(p.x+','+(p.y+1));if(ab&&ab[0]!=1)continue;const pe=p.y*T+10,cx=(p.x+x2+1)*32;
  if(tp=='casa'&&molha(cx,p.y)&&so(Math.floor(cx/T),p.y+1)>=h){   // casa de palafita: a parede acaba acima da água e desce em estacas
   const ya=agua.find(a=>cx>=a.x*T&&cx<=(a.x+a.w)*T).y,pe2=Math.round((ya-2)*T);nos.push(...[p.x*T+30,cx,(x2+1)*T-30].map(x=>`[node name="ApoioN${++n}" type="Node2D" parent="Apoios"]\nposition = Vector2(${Math.round(x)}, ${pe2-20})\nscript = ExtResource("apoio_gd")\ntipo = "pier"\naltura = ${h*T-pe2}.0`));nos.push(`[node name="CasaN${++n}" type="Node2D" parent="Apoios"]\nposition = Vector2(${cx}, ${pe-4})\nscript = ExtResource("casa_gd")\nlargura = ${p.w*T}.0\naltura = ${pe2-pe}.0`);uc=1;ua=1;continue}
  if(tp=='casa'||tp=='palha'){const alt=(so(Math.floor((p.x+x2)/2),p.y+1)+1)*T+40-pe;if(so(p.x+1,p.y+1)>=h||so(x2-1,p.y+1)>=h)console.log('AVISO casa no vazio',s.id,p.x,p.y);nos.push(`[node name="CasaN${++n}" type="Node2D" parent="Apoios"]\nposition = Vector2(${cx}, ${pe-4})\nscript = ExtResource("casa_gd")\nlargura = ${p.w*T}.0\naltura = ${alt}.0${tp=='palha'?'\npalha = true':''}`);uc=1;continue}
  const e=p.x*T+44,d=(x2+1)*T-44;let xs;if(['xis','andaime','corda','raiz'].includes(tp))xs=p.w<=7?[cx]:[e+50,d-50];else if(tp=='pedra'){const alto=Math.min(so(Math.floor(cx/T),p.y+1),piso2(cx,p.y))-p.y;if(alto>5)tp='poste';xs=[e+(tp=='pedra'?12:0),d-(tp=='pedra'?12:0)]}else{const k=Math.max(1,Math.round((d-e)/420));xs=[...Array(k+1)].map((_,i)=>e+(d-e)*i/k)}
  const pil=PILHA[r]&&PILHA[r][p.a[0]+','+(p.a[1]-1)];if(pil){const qs=so(Math.floor(cx/T),p.y+1),qp=piso2(cx,p.y),q0=qp<qs?qp:qs+1;if(q0-p.y<=5&&q0<h){nos.push(`[node name="ApoioN${++n}" type="Node2D" parent="Apoios"]\nposition = Vector2(${cx}, ${p.y*T+pil[1]})\nscript = ExtResource("apoio_gd")\ntipo = "pilha"\naltura = ${Math.max(20,(q0-p.y)*T+10-pil[1])}.0\ntextura = ExtResource("folha_plat")\npedaco = Rect2(${p.a[0]*T}, ${pil[0]}, ${p.a[2]*T}, ${pil[1]})`);ua=1;up=1;continue}tp='poste';xs=[e,d]}
  if(tp=='pier'||tp=='poste')if(!xs.every(x=>molha(x,p.y)))tp='poste';else tp='pier';
  for(const x of xs){const sobe=tp=='corda'||tp=='raiz';if(!sobe&&col.some(c=>c[1]==p.y&&Math.abs(c[0]-x)<84))continue;let alt;if(sobe){let teto=null;for(let k=p.y-2;k>=-20;k--){const c=C.get(Math.floor(x/T)+','+k);if(c&&c[0]!=1){teto=k;break}}alt=teto!==null?pe-(teto+1)*T+30:pe+900}else{const q=so(Math.floor(x/T),p.y+1),q2=piso2(x,p.y);alt=(q2<q?q2*T+14:q>=h?h*T:(q+1)*T+40)-pe-14;if(alt<30)continue;col.push([x,p.y])}
   nos.push(`[node name="ApoioN${++n}" type="Node2D" parent="Apoios"]\nposition = Vector2(${Math.round(x)}, ${sobe?pe+22:pe+14})\nscript = ExtResource("apoio_gd")\ntipo = "${tp}"\naltura = ${Math.round(alt)}.0`);ua=1}}
 // terra: a peça de cada bloco segue a distância até o ar, não a conta de cada degrau (acaba o quadro escuro embaixo do degrau)
 {const ar=(x,y)=>{const c=C.get(x+','+y);return y<h&&(!c||c[0]==1||(c[0]==0&&(c[2]==0||c[2]==6)))};for(const[k,c]of C){if(c[0]!=0||c[1]<1||c[1]>8||c[2]<2||c[2]>4)continue;const[x,y]=k.split(',').map(Number);if(ar(x,y-1))continue;const topo=C.get(x+','+(y-1));if(topo&&topo[0]==0&&topo[2]==1&&ar(x,y-2))continue;c[2]=3;c[3]=0}}
 funde(C,h);
 b[iP]=poe(b[iP],C);
 b=veste(b,s,r,h);
 b=limpaLinhas(b,s);
 if(nos.length){const i=b.findIndex(x=>cab(x).n=='Enfeites');b.splice(i,0,'[node name="Apoios" type="Node2D" parent="."]\nz_index = -3\nmodulate = Color(0.72, 0.74, 0.8, 1)',...nos);const e=b.findLastIndex(x=>x.startsWith('[ext_resource'));if(ua)b.splice(e+1,0,'[ext_resource type="Script" path="res://objetos/apoio.gd" id="apoio_gd"]');if(up)b.splice(e+1,0,`[ext_resource type="Texture2D" path="res://assets/pecas/${r}_plataformas.png" id="folha_plat"]`);if(uc)b.splice(e+1,0,'[ext_resource type="Script" path="res://objetos/casa.gd" id="casa_gd"]')}
 // leva da luta
 let i=0;const lev={};for(const[t,,,l]of s.inimigos||[]){i++;if(l>1)lev[t[0].toUpperCase()+t.slice(1)+i]=l}b=b.map(x=>{const c=cab(x);return lev[c.n]&&/inimigo"\)\]/.test(c.l)?x+`\nleva = ${lev[c.n]}`:x});
 b=b.map(x=>cab(x).p=='Esconderijo/Frente'?x.replace('width = 7.0','width = 2.5'):x);
 return b;}
// dois blocos de terra encostados são uma massa só: sai a grama, a pedra de baixo e a pedra do lado que ficavam no meio
// da terra, e o canto de dentro usa a peça de laje que vira pilar (jorge, 29/12: "na junção em T é uma coisa só")
function funde(C,h){const g=(x,y)=>C.get(x+','+y),terra=c=>c&&c[0]==0&&c[2]!=0&&c[2]!=6&&!(c[2]==2&&c[1]>=13&&c[1]<=16);
 const S=(x,y)=>terra(g(x,y)),topo=c=>c[2]==1||c[2]==7||(c[2]==3&&c[1]>=13&&c[1]<=16),pe=c=>c[2]==8&&c[1]>=3&&c[1]<=8,dir=c=>c[1]==12||(c[1]==3&&c[2]>8),esq=c=>c[1]==17||(c[1]==8&&c[2]>8);
 const LG=1+Math.max(...[...C.keys()].map(k=>+k.split(',')[0]));const N=[];const meio=x=>[0,1+((x%8)+8)%8,3,0];
 // dois chãos na mesma altura encostados: nada de quina de pedra no meio do gramado
 for(const[k,c]of C){if(c[0]!=0||c[2]>1||(c[1]!=17&&c[1]!=12))continue;const[x,y]=k.split(',').map(Number),v=g(x+(c[1]==17?-1:1),y);if(v&&v[0]==0&&v[2]==c[2])N.push([k,[0,1+x%8,c[2],0]])}
 for(const[k,n]of N)C.set(k,n);N.length=0;
 for(const[k,c]of C){if(!terra(c))continue;const[x,y]=k.split(',').map(Number);const cima=S(x,y-1),baixo=S(x,y+1)||y+1>=h,e=S(x-1,y),d=S(x+1,y);let n=null;
  if(topo(c)&&cima){const ar=(q)=>!S(q,y-1);if(!e)n=[0,8,9,0];else if(!d)n=[0,3,9,0];else if(ar(x-1)&&topo(g(x-1,y)))n=[0,17,3,0];else if(ar(x+1)&&topo(g(x+1,y)))n=[0,12,3,0];else n=meio(x)}
  else if(pe(c)&&baixo&&y+1<h){const la=q=>S(q,y)&&!S(q,y+1);if(la(x-1))n=[0,8,8,0];else if(la(x+1))n=[0,3,8,0];else if(!e)n=[0,8,9,0];else if(!d)n=[0,3,9,0];else n=meio(x)}
  else if(!topo(c)&&!pe(c)&&((dir(c)&&d)||(esq(c)&&e))&&!(c[2]==3&&(c[1]==12||c[1]==17)))n=meio(x);
  else if([10,11,18,19].includes(c[1])&&c[2]>=3&&c[2]<=4&&cima)n=[0,c[1],3,0];
  // laje que acaba no ar sem pedra do lado
  const ar=q=>q>=0&&q<LG&&!S(q,y)&&!(g(q,y)&&g(q,y)[0]==2);const lisa=n||c;if(lisa[1]>=1&&lisa[1]<=11&&lisa[1]!=3&&lisa[1]!=8||[18,19].includes(lisa[1])||(lisa[2]<8&&[3,8].includes(lisa[1]))){const l=lisa[2];if(l<=4||l==7){if(ar(x+1)&&S(x-1,y))n=[0,12,l==1||l==7?1:l==2?2:cima&&S(x+1,y+1)?3:2,0];else if(ar(x-1)&&S(x+1,y))n=[0,17,l==1||l==7?1:l==2?2:cima&&S(x-1,y+1)?3:2,0]}}
  if(n&&n.join()!=c.join())N.push([k,n])}
 for(const[k,n]of N)C.set(k,n);return N.length}
// piso ou telhado apoiado em bloco de parede: por fora vira construção de madeira (objetos/fachada.gd); a colisão é a mesma
const TELHAS=new Set(['telhado','telha','cumeeira','telhinha']);
function veste(b,s,r,h){if(s.nu===true)return b;const F=(s.vestir||[]).map(([x,y,w,a])=>({x,y,w,a,te:false}));for(const[x,y,w,a]of s.madeira||[]){if((s.nu||[]).some(q=>q[0]==x&&q[1]==y))continue;const p=(s.plats||[]).find(q=>q[1]==x&&q[2]==y-1&&(q[3]||motor(r).PL[q[0]][2])==w);if(!p){if(a<=3&&w>a)F.push({x,y,w,a,te:false});continue}const te=TELHAS.has(p[0]);if(!te&&['ko','fu'].includes(r)&&a>5)continue;F.push({x,y,w,a,te,sobe:te?0:42})}
 if(!F.length)return b;const na=(l,f)=>l.every((v,i)=>i%2?v>=f.y&&v<=f.y+f.a+1:v>=f.x&&v<=f.x+f.w);
 b=b.filter(x=>{if(!/^\[node name="Contorno\d+" type="Line2D" parent="\."/.test(x))return 1;const l=x.match(/PackedVector2Array\(([^)]*)\)/)[1].split(',').map(v=>v/T);return !F.some(f=>na(l,f)||(f.sobe&&l.length==4&&l[1]==l[3]&&Math.abs(l[1]-f.y+.2)<.05&&Math.abs(l[0]-f.x-.05)<.02&&Math.abs(l[2]-f.x-f.w+.05)<.02))});
 const i=b.findIndex(x=>cab(x).n=='Enfeites');b.splice(i,0,...F.map((f,k)=>`[node name="Fachada${k+1}" type="Node2D" parent="."]\nz_index = -2\nposition = Vector2(${(f.x+f.w/2)*T}, ${f.te?(f.y-1)*T+2:f.y*T})\nscript = ExtResource("fachada_gd")\nlargura = ${f.w*T}.0\naltura = ${(f.a+(f.te?1:0))*T}.0${f.te?'\ntelhado = true':''}${f.sobe?`\nsobe = ${f.sobe}.0`:''}`));
 b.splice(b.findLastIndex(x=>x.startsWith('[ext_resource'))+1,0,'[ext_resource type="Script" path="res://objetos/fachada.gd" id="fachada_gd"]');return b}
// contorno entre dois blocos que se encostam some, e o que fica na boca de um esconderijo entra para debaixo da tampa: nenhum risco entrega a parede falsa
function limpaLinhas(b,s){const B=s.madeira||[],E=s.cobre;if(!B.length)return b;const ch=(x,y)=>B.some(q=>x>=q[0]&&x<q[0]+q[2]&&y>=q[1]&&y<q[1]+q[3]),cv=(x,y)=>E&&x>=E[0]&&x<E[0]+E[2]&&y>=E[1]&&y<E[1]+E[3];const sai=[];let n=0;
 for(const x of b){const m=/^\[node name="Contorno\d+" type="Line2D" parent="\."/.test(x)&&x.match(/PackedVector2Array\(([^)]*)\)/);const l=m&&m[1].split(',').map(v=>v/T);if(!m||l.some(v=>v!=Math.round(v))){sai.push(x);continue}
  const S=[];let mudou=false;for(let i=0;i+3<l.length;i+=2){const[x0,y0,x1,y1]=l.slice(i,i+4),vert=x0==x1,k=vert?Math.abs(y1-y0):Math.abs(x1-x0),sg=Math.sign(vert?y1-y0:x1-x0);let a=null;const fecha=()=>{if(a){S.push(a);a=null}};
   for(let j=0;j<k;j++){const ux=vert?x0:x0+sg*j+(sg<0?-1:0),uy=vert?y0+sg*j+(sg<0?-1:0):y0;const A=vert?[ux-1,uy]:[ux,uy-1],Z=[ux,uy],h=[ch(...A),ch(...Z)],c=[cv(...A),cv(...Z)];let d=0;
    if(h[0]&&h[1]){fecha();mudou=true;continue}if(h[0]&&c[1])d=3;else if(h[1]&&c[0])d=-3;if(d)mudou=true;const p=vert?[x0*T+d,(y0+sg*j)*T,x0*T+d,(y0+sg*(j+1))*T]:[(x0+sg*j)*T,y0*T+d,(x0+sg*(j+1))*T,y0*T+d];
    if(a&&(vert?a[2]==p[0]:a[3]==p[1])){a[2]=p[2];a[3]=p[3]}else{fecha();a=p}}fecha()}
  if(!mudou){sai.push(x);continue}for(const p of S)sai.push(x.replace(/name="Contorno\d+"/,`name="Contorno9${String(++n).padStart(2,'0')}"`).replace(m[0],`PackedVector2Array(${p.join(', ')})`))}return sai}
function monta(r,s){if(s.enf)s={...s,enf:s.enf.map(e=>CRESCE[e[0]]?[e[0],e[1],e[2],+((e[3]||1)*CRESCE[e[0]]).toFixed(3),...e.slice(4)]:e)};if(s.esconde)s={...s,cobre:s.cobre||s.esconde};const m=motor(r);saida=null;m.sala({aberta:1,fundo:Object.keys(m.FUN)[0],moedas:[],entradas:[],portas:[],inicio:[2,10],...s});return acaba(r,saida,s);}
const arq=new Map();const le=id=>{const k=id.toLowerCase();if(!arq.has(k))arq.set(k,blocos(cp.execSync(`git show ${BASE}:${DIR}${k}.tscn`,{maxBuffer:1e8}).toString()));return arq.get(k)};
const novas=[];
function nova(s){const r=s.id.slice(0,2).toLowerCase();arq.set(s.id.toLowerCase(),monta(r,s));if(!s.refaz)novas.push([s.id.toLowerCase(),s.nome]);return s.id}
const FICAM=new Set(['Ceu','Tras','TerraDeTras','Pecas','Escuro','Mukuro','Hotaru','HUD','Arvore','Invocar','Comandos','Efeitos','Luta','Enfeites','Entradas','Apoios','Fundo','Meio']);
function mais(id,s){enxerta(id,0,{w:0,...s})}
function enxerta(id,X,s){const r=id.slice(0,2).toLowerCase(),k=id.toLowerCase();let b=le(id);const W=s.w;const iP=b.findIndex(x=>cab(x).n=='Pecas');let P=cel(b[iP]);const {w,h,t}=larg(P);const dx=W*T,lim=X*T;
 const lutaB=b.find(x=>cab(x).n=='Luta'&&cab(x).p=='.');const terra=b.findIndex(x=>cab(x).n=='TerraDeTras');
 // trecho montado como uma salinha com as mesmas peças
 const chao=s.chao||[[W||w,99]];const mini=monta(r,{id,nome:'',w:W||w,h,base:s.base,aberta:s.aberta??1,...s,chao,luta:lutaB&&!s.solto?'x':undefined});
 const mP=cel(mini.find(x=>cab(x).n=='Pecas'));mP.delete('0,0');mP.delete('0,'+-(s.alto||0));{const q=((W||w)-1)+','+(h-1);const c=mP.get(q);if(c&&c[0]==1&&c[1]==1&&c[2]==2)mP.delete(q)}
 const abre=C=>{const N=new Map();for(const[q,v]of C){const[x,y]=q.split(',').map(Number);N.set((x>=X&&!(x==0&&y==t)?x+W:x)+','+y,v)}return N};
 if(W){P=abre(P)}
 // junta a textura da terra: a primeira e a última faixa plana seguem o desenho dos vizinhos
 if(W&&s.chao){const R=s.chao[0][1];const L=P.get((X-1)+','+(R+1)),D=P.get((X+W)+','+(R+1));const plano=(x,q)=>{const c=mP.get(x+','+(q+1));return c&&c[0]==0&&c[1]>=1&&c[1]<=8&&c[2]>=1&&c[2]<=4};
  const tinge=(x,q,v)=>{for(let y=q-1;y<h;y++){const c=mP.get(x+','+y);if(c&&c[0]==0&&c[1]>=1&&c[1]<=8&&c[2]<=4)c[1]=v}};
  if(L&&L[0]==0&&L[1]<=8)for(let x=0;x<s.chao[0][0]&&plano(x,R);x++)tinge(x,R,1+(L[1]+x)%8);
  const u=s.chao.at(-1);if(s.chao.length>1&&D&&D[0]==0&&D[1]<=8)for(let i=1;i<=u[0]&&plano(W-i,u[1]);i++)tinge(W-i,u[1],1+((D[1]-1-i)%8+8)%8);
  if(u[1]!=R)console.log('AVISO',id,'trecho termina em',u[1],'e começou em',R);const f=(x)=>{for(let y=t;y<h;y++){const c=P.get(x+','+y);if(c&&c[0]!=1&&y>=R)return y}return 99};if(f(X-1)!=R||f(X+W)!=R)console.log('AVISO corte',id,'X='+X,'chão',f(X-1),f(X+W),'trecho',R)}
 for(const[q,v]of mP){const[x,y]=q.split(',').map(Number);const kq=(x+X)+','+y;if(W||!P.has(kq)||v[0]==1)P.set(kq,v)}
 const alto=Math.max(-t,s.alto||0);if(alto>-t){const c=P.get('0,'+t);if(c&&c[0]==1&&c[1]==1&&c[2]==2)P.delete('0,'+t);P.set('0,'+-alto,[1,1,2,0])}
 b[iP]=poe(b[iP],P);const nw=w+W;
 if(terra>=0&&W){const N=abre(cel(b[terra]));const mt=mini.find(x=>cab(x).n=='TerraDeTras');if(mt)for(const[q,v]of cel(mt)){const[x,y]=q.split(',').map(Number);N.set((x+X)+','+y,v)}b[terra]=poe(b[terra],N)}
 else if(terra<0){const mt=mini.find(x=>cab(x).n=='TerraDeTras');if(mt){const N=new Map();for(const[q,v]of cel(mt)){const[x,y]=q.split(',').map(Number);N.set((x+X)+','+y,v)}b.splice(b.findIndex(x=>cab(x).n=='Pecas'),0,'[node name="Tras" type="Node2D" parent="."]\nz_index = -10',poe(mt,N))}}
 // o que estava à direita anda
 const pais=new Set(['.','Apoios','Enfeites','Entradas','Luta']);const fixo=new Set(['Ceu','Escuro','Fundo','Meio','Luta']);
 if(W)b=b.map(x=>{const c=cab(x);if(!c.n||c.p===undefined)return x;if(c.n=='Ceu'||c.n=='Escuro')return x.replace(/PackedVector2Array\(([^)]*)\)/,(_,v)=>{const a=v.split(',').map(Number);for(let i=0;i<a.length;i+=2)if(a[i]>=lim)a[i]+=dx;return `PackedVector2Array(${a.join(', ')})`});
  if(!pais.has(c.p)||fixo.has(c.n)&&c.p=='.'){if(c.n=='Luta')return x.replace(/gatilho = ([\d.]+)/,(_,g)=>`gatilho = ${+g>=lim?+g+dx:g}`);return x}
  if(/type="Line2D"/.test(c.l))return x.replace(/PackedVector2Array\(([^)]*)\)/,(_,v)=>{const a=v.split(',').map(Number);for(let i=0;i<a.length;i+=2)if(a[i]>=lim)a[i]+=dx;return `PackedVector2Array(${a.join(', ')})`});
  const p=pos(x);if(/ExtResource\("nevoa"\)/.test(x))return x.replace(/tamanho = Vector2\(([\d.]+)/,(_,v)=>`tamanho = Vector2(${+v+dx}`);
  const tam=x.match(/^tamanho = Vector2\(([\d.]+), /m);if(p&&tam&&+tam[1]>1500&&p[0]-tam[1]/2<lim&&p[0]+tam[1]/2>lim)return move(x.replace(tam[0],`tamanho = Vector2(${+tam[1]+dx}, `),dx/2);
  const la=x.match(/^largura = ([\d.]+)/m);if(p&&la&&c.p=='.'&&p[0]<lim&&p[0]+ +la[1]>lim)return x.replace(la[0],`largura = ${+la[1]+dx}.0`);
  return p&&p[0]>=lim?move(x,dx):x});
 // fundo: mais partes e, se a sala cresceu para cima, ele sobe mais devagar
 for(const f of b.filter(x=>/type="Parallax2D"/.test(x)).map(x=>cab(x).n)){let ii=b.map((x,i)=>cab(x).p==f?i:-1).filter(i=>i>=0);const a=pos(b[ii[0]]),c=pos(b[ii[1]]);const pit=c[0]-a[0];const ip=b.findIndex(x=>cab(x).n==f&&cab(x).p=='.');const sc=b[ip].match(/scroll_scale = Vector2\(([\d.]+), ([\d.]+)\)/);
  const q=Math.ceil(((nw*T-1536)*sc[1]+1836)/pit)+1;let fim=ii.at(-1);for(let i=ii.length;i<q;i++){let x=b[ii[i%2]].replace(/name="Parte\d+"/,`name="Parte${i+1}"`).replace(/^position = .*$/m,`position = Vector2(${Math.round(a[0]+pit*i)}, ${a[1]})`);b.splice(++fim,0,x)}
  if(alto>-t&&f.startsWith('Fundo')&&+sc[2]==1){const sy=Math.max(0,Math.min(.25,Math.floor((-a[1]-4)/(alto*T)*100)/100));b[ip]=b[ip].replace(sc[0],`scroll_scale = Vector2(${sc[1]}, ${sy})`)}}
 // traz as peças do trecho, com os recursos que faltam
 const res=new Map(b.filter(x=>x.startsWith('[ext_resource')).map(x=>[x.match(/path="([^"]+)"/)[1],x.match(/ id="([^"]+)"/)[1]]));const ids=new Set(res.values()),troca={};let e=b.findLastIndex(x=>x.startsWith('[ext_resource'));
 const usa=mini.filter(x=>{const c=cab(x);return c.n&&c.p!==undefined&&!(FICAM.has(c.n)&&(c.p=='.'||c.p=='Tras'))&&!/^(Fundo|Meio)/.test(c.p)&&!/type="Parallax2D"/.test(c.l)});const txt=usa.join('\n');
 for(const x of mini.filter(x=>x.startsWith('[ext_resource'))){const pa=x.match(/path="([^"]+)"/)[1];let i=x.match(/ id="([^"]+)"/)[1];if(!txt.includes(`ExtResource("${i}")`))continue;if(res.has(pa)){troca[i]=res.get(pa);continue}let j=i;while(ids.has(j))j+='_n';ids.add(j);troca[i]=j;b.splice(++e,0,x.replace(` id="${i}"`,` id="${j}"`))}
 const tem=new Set(b.map(x=>{const c=cab(x);return c.p+'/'+c.n}));if(usa.some(x=>cab(x).p=='Apoios')&&!tem.has('./Apoios')){b.splice(b.findIndex(x=>cab(x).n=='Enfeites'),0,'[node name="Apoios" type="Node2D" parent="."]\nz_index = -3\nmodulate = Color(0.72, 0.74, 0.8, 1)')}
 for(let x of usa){const c=cab(x);let nn=c.n;if(!/^Esconderijo\//.test(c.p)&&c.p!='Esconderijo'){let q=2;while(tem.has(c.p+'/'+nn))nn=c.n+'_'+q++;tem.add(c.p+'/'+nn)}
  x=x.replace(`name="${c.n}"`,`name="${nn}"`).replace(/ExtResource\("([^"]+)"\)/g,(_,i)=>`ExtResource("${troca[i]||i}")`);if(pais.has(c.p))x=move(x,X*T);
  if(/type="Line2D"/.test(c.l)&&c.p=='.')x=x.replace(/PackedVector2Array\(([^)]*)\)/,(_,v)=>{const a=v.split(',').map(Number);for(let i=0;i<a.length;i+=2)a[i]+=X*T;return `PackedVector2Array(${a.join(', ')})`});
  let i;if(['Enfeites','Entradas','Apoios','Luta'].includes(c.p)){i=b.findLastIndex(y=>cab(y).p==c.p);if(i<0)i=b.findIndex(y=>cab(y).n==c.p&&cab(y).p=='.');i++}else i=b.findIndex(y=>cab(y).n=='Mukuro'&&cab(y).p=='.');b.splice(i,0,x)}
 arq.set(k,b);}
// muda propriedades de um nó: põe('ky7','BauMagatama',{prata:null, position:[x,r]})
function poeNo(id,n,o){const b=le(id);const i=b.findIndex(x=>cab(x).n==n);if(i<0)return console.log('FALTA NÓ',id,n);for(const[k,v]of Object.entries(o)){const re=new RegExp('\\n'+k+' = .*');if(v===null){b[i]=b[i].replace(re,'');continue}const l=`\n${k} = ${k=='position'?`Vector2(${v[0]*T}, ${v[1]*T+10})`:v}`;b[i]=re.test(b[i])?b[i].replace(re,()=>l):b[i]+l}arq.set(id.toLowerCase(),b)}
function tira(id,n){const b=le(id);arq.set(id.toLowerCase(),b.filter(x=>cab(x).n!=n))}
// a arte do meio acaba num corte reto (linha CORTE, de 864): o corte desce até o chão mais fundo e o topo cobre a sala inteira
const CORTE={bb_meio:729,ky_meio:647,meio_cemiterio:743,meio_ponte:751,meio_vila:663,meio_santuario:751,vi_meio:718};
function assentaMeio(b,k,no='Meio'){const tx=b.map(x=>/^\[ext_resource.*cenario\/(\w+)\.webp" id="(\w+)"/.exec(x)).find(q=>q&&q[2]==no.toLowerCase()),ip=b.findIndex(x=>cab(x).n==no&&cab(x).p=='.');if(!tx||ip<0||(no=='Meio'&&!CORTE[tx[1]]))return b;
 const sc=/scroll_scale = Vector2\([-\d.]+, ([-\d.]+)\)/.exec(b[ip]);if(!sc||+sc[1]!=1)return b;const c0=no=='Meio'?CORTE[tx[1]]:864;
 const C=cel(b.find(x=>cab(x).n=='Pecas'));const{t}=larg(C);let fundo=0;for(const[q,v]of C){if(v[0]==1)continue;const[x,y]=q.split(',').map(Number);const a=C.get(x+','+(y-1));if((!a||a[0]==1)&&y>fundo)fundo=y}
 const topo=t*T-20;return b.map(x=>{if(cab(x).p!=no)return x;const p=pos(x),e=+/^scale = Vector2\(([-\d.]+)/m.exec(x)[1];const corte=Math.max(p[1]+c0*e,(fundo+1)*T+18),e2=+Math.max(e,(corte-topo)/c0).toFixed(3);if(e2==e&&corte==p[1]+c0*e)return x;
  const i=Math.round(p[0]/(1536*e-1));return x.replace(/^position = .*$/m,`position = Vector2(${Math.round(i*(1536*e2-1))}, ${Math.round(corte-c0*e2)})`).replace(/^scale = .*$/m,`scale = Vector2(${e2}, ${e2})`)})}
// vala a céu aberto: sai a parede escura de trás (o fundo pintado aparece); em buraco sem chão ela fica
function abreValas(b,k){if(k=='ko3'||k=='ko9')return b;   // ali é muro de verdade
 const it=b.findIndex(x=>cab(x).n=='TerraDeTras');if(it<0||!/PackedByteArray\("[^"]+"\)/.test(b[it]))return b;const C=cel(b.find(x=>cab(x).n=='Pecas')),R=cel(b[it]);const col={};
 for(const[q,v]of C){if(v[0]==1)continue;const[x,y]=q.split(',').map(Number);if(x==0&&y<0)continue;(col[x]??=[]).push(y)}
 const R0=new Set(R.keys());let n=0;for(const q of[...R.keys()]){const[x,y]=q.split(',').map(Number);const c=col[x]||[];const cima=Math.max(-99,...c.filter(a=>a<y)),baixo=Math.min(99,...c.filter(a=>a>y));let a=y,z=y;while(R0.has(x+','+(a-1)))a--;while(R0.has(x+','+(z+1)))z++;const faixa=[...Array(z-a+1)].filter((_,i)=>a+i<baixo).length;if(baixo<99&&baixo-cima>9&&faixa<=4){R.delete(q);n++}}
 if(n){console.log('abre',k,n);b=b.slice();b[it]=poe(b[it],R)}return b}
// a peça que marca o canto da sala não pode abrir um furo na terra
function tampaCanto(b){const i=b.findIndex(x=>cab(x).n=='Pecas'),C=cel(b[i]),c=C.get('0,0'),d=C.get('0,1');if(!c||c[0]!=1||!d||d[0]==1||!C.get('1,0')||C.get('1,0')[0]==1)return b;C.set('0,0',[...C.get('1,0')]);b=b.slice();b[i]=poe(b[i],C);return b}
function grava(){const MAN=path.join(__dirname,'gravadas.json'),man=fs.existsSync(MAN)?JSON.parse(fs.readFileSync(MAN)):{};const hs=t=>require('crypto').createHash('md5').update(t.replace(/\r/g,'')).digest('hex');
 for(const[k,b0]of arq){let b=tampaCanto(abreValas(assentaMeio(assentaMeio(b0,k),k,'Fundo'),k));const soltos=b.filter(x=>/ExtResource\("inimigo"\)\]/.test(cab(x).l)&&cab(x).p=='.').length;const i=b.findIndex(x=>cab(x).n&&cab(x).p===undefined);if(soltos>1)b[i]=b[i].replace(/\nsorteio = .*/,'')+`\nsorteio = Vector2i(${Math.max(1,Math.ceil(soltos*.6))}, ${soltos})`;const txt=junta(b),arqv=DIR+k+'.tscn';
  // sala mexida por outra pessoa depois da última montagem: não grava por cima
  if(fs.existsSync(arqv)){const h=hs(fs.readFileSync(arqv,'utf8'));let base='';try{base=hs(cp.execSync(`git show ${BASE}:${arqv}`,{maxBuffer:1e8,stdio:['ignore','pipe','ignore']}).toString())}catch(e){}if(h!=man[k]&&h!=base){console.log('PULEI',k,'(mexida à mão)');continue}}
  fs.writeFileSync(arqv,txt);man[k]=hs(txt)}
 fs.writeFileSync(MAN,JSON.stringify(man,null,0));
 return{salas:arq.size,novas}}
// porta que já existe passa a levar para outra sala
const liga=(id,n,d,e)=>poeNo(id,n,{destino:`"${d}"`,entrada:`"${e}"`});
// soma trechos: listas se juntam, o resto o último manda
const soma=(...os)=>{const r={};for(const o of os)for(const[k,v]of Object.entries(o))r[k]=Array.isArray(v)&&k!='esconde'&&k!='inicio'&&k!='chao'?[...(r[k]||[]),...v]:v;return r};
// depósito fechado por parede falsa: 12 de largura, chão na linha g; o teto fica 7 acima (sobe-se por uma plataforma a 3 do chão)
const cofre=(x,g,tipo,parede,bau,props,...telha)=>({madeira:[[x,g-7,11,1],[x+10,g-6,1,6]],tabuas:[[x,g-6,10,6]],plats:telha.map(([t,dx,q])=>[t,x+dx,g-7,q]),esconde:[x,g-6,10,6,2,parede,bau],objs:[[tipo,parede,x+1,g],['bau',bau,x+7,g,props]]});
// estacas: x da ponta esquerda, linha do chão, largura em blocos
const espinho=(x,r,w,tipo='madeira')=>['espinho','Espinhos'+x,x,r,[`largura = ${w*64}.0`,`tipo = "${tipo}"`]];
// gruta fechada com a parede no lado direito: mesma terra do esconderijo da KY6, espelhada
function tapa(id,x,y,w,h,pa,te){const b=le(id).slice();const sp=(n,a,l,rx)=>`[node name="${n}" type="Sprite2D" parent="Esconderijo"]\nposition = Vector2(${a*T}, 0)\ntexture = ExtResource("barranco")\ncentered = false\nflip_h = true\nregion_enabled = true\nregion_rect = Rect2(${rx}, 128, ${l*T}, ${h*T})`;
 const e=b.findLastIndex(q=>q.startsWith('[ext_resource'));b.splice(e+1,0,'[ext_resource type="Script" path="res://objetos/esconderijo.gd" id="esconderijo"]','[ext_resource type="Texture2D" path="res://assets/cenario/ky_barranco.webp" id="barranco"]');
 const i=b.findIndex(q=>cab(q).n=='Mukuro');b.splice(i,0,`[node name="Esconderijo" type="Node2D" parent="."]\nposition = Vector2(${x*T}, ${y*T})\nscript = ExtResource("esconderijo")\nparede = NodePath("../${pa}")\ntesouro = NodePath("../${te}")`,sp('Fundo2',0,w-6,256),sp('Resto',w-6,4,128),sp('Frente',w-2,2,0));arq.set(id.toLowerCase(),b)}
module.exports={monta,motor,blocos,junta,assentaMeio,abreValas,tampaCanto,tapa,espinho,liga,soma,cofre,nova,enxerta,mais,poeNo,tira,grava,le,cel,cab,pos,larg,C:(n,x,d,e,y=6,h=40)=>({n,x,y,w:1,h,d,e}),agua:(n,x,w,r=10.6,l=[])=>['agua',n,x,r,[`largura = ${w*64}.0`,...l]],queda:(n,x,d,e)=>({n,x,y:16,w:5,h:3,d,e}),sobe:(n,x,t,d,e,w=9)=>({n,x,y:t-6.7,w,h:5,d,e}),T};
