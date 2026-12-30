// Verificador das salas: SÓ LÊ os .tscn, não grava nada.
//  1. as portas batem com as ligações da proposta (docs/mapa_novo/proposta_geral/dados.js) e a entrada existe
//  2. joga a partir da KY1 com o pulo de verdade do Mukuro (mesmas contas de personagens/mukuro.gd): o que se alcança
//     com os poderes e as chaves daquele ponto; no fim, toda sala, entrada, baú, alavanca, lanterna e Buda
//  3. com o pulo simples, nada obrigatório passa de 5 blocos para cima ou 6 de vão
//  4. de toda entrada alcançada dá para chegar a uma lanterna com o que se tem naquele momento
// node tools/mapas/verifica.js [regiões...]  (com regiões: só o que é delas aparece)   DET=ky3 mostra os trechos da sala
const fs=require('fs'),path=require('path');const D='godot/salas/',T=64;const so=process.argv.slice(2);const meu=id=>!so.length||so.includes(id.slice(0,2));
const {REGIOES,HISTORIA,PONTES}=require('../../docs/mapa_novo/proposta_geral/dados.js');
let ruins=0;const R=(...a)=>{ruins++;console.log('RUIM',...a)},N=(...a)=>console.log('nota',...a);
// ---------- leitura ----------
const TS={};function pecas(f){if(TS[f])return TS[f];const t=fs.readFileSync('godot/salas/'+f,'utf8').replace(/\r/g,'');const src={};for(const m of t.matchAll(/^sources\/(\d+) = SubResource\("([^"]+)"\)/gm))src[m[2]]=+m[1];const P=new Map();
 for(const b of t.split(/\n(?=\[)/)){const id=(b.match(/^\[sub_resource [^\]]*id="([^"]+)"/)||[])[1];if(!(id in src))continue;for(const m of b.matchAll(/^(\d+):(\d+)\/0\/physics_layer_0\/polygon_0\/points = PackedVector2Array\(([^)]*)\)/gm)){const v=m[3].split(',').map(Number),ys=v.filter((_,i)=>i%2);P.set(src[id]+':'+m[1]+':'+m[2],{t:Math.min(...ys)+32,b:Math.max(...ys)+32,um:b.includes(`${m[1]}:${m[2]}/0/physics_layer_0/polygon_0/one_way = true`)})}}
 return TS[f]=P}
const S={};for(const f of fs.readdirSync(D)){const id=f.slice(0,-5);if(!/^[a-z]{2}\d+$/.test(id)||!f.endsWith('.tscn'))continue;const b=fs.readFileSync(D+f,'utf8').replace(/\r/g,'').split(/\n(?=\[)/);const ext={};
 for(const x of b){const m=x.match(/^\[ext_resource .*path="([^"]+)".* id="([^"]+)"/);if(m)ext[m[2]]=m[1]}
 const s=S[id]={id,sol:new Map(),um:[],E:{},portas:[],obj:[],agua:[],esp:[],trava:[],fixo:[],luta:null,w:0,h:0,t:0};
 {const tam={},ps={};for(const x of b){const r=x.match(/^\[sub_resource type="RectangleShape2D" id="([^"]+)"\]\nsize = Vector2\(([\d.]+), ([\d.]+)\)/);if(r)tam[r[1]]=[+r[2],+r[3]];
   const q=x.match(/^\[node name="([^"]+)" type="StaticBody2D" parent="\."\]/);if(q&&!/^script = /m.test(x)){const m=x.match(/^position = Vector2\(([-\d.e]+), ([-\d.e]+)\)/m);ps[q[1]]=m?[+m[1],+m[2]]:[0,0]}
   const c=x.match(/^\[node name="[^"]+" type="CollisionShape2D" parent="([^"]+)"\]/),h=(x.match(/^shape = SubResource\("([^"]+)"\)/m)||[])[1];if(c&&ps[c[1]]&&tam[h]){const m=x.match(/^position = Vector2\(([-\d.e]+), ([-\d.e]+)\)/m),X=ps[c[1]][0]+(m?+m[1]:0),Y=ps[c[1]][1]+(m?+m[2]:0),[w,a]=tam[h];s.fixo.push({n:c[1],x0:X-w/2,x1:X+w/2,y0:Y-a/2,y1:Y+a/2})}}}
 for(const x of b){const l=x.split('\n')[0],n=(l.match(/^\[node name="([^"]+)"/)||[])[1],p=(l.match(/ parent="([^"]*)"/)||[])[1];if(!n)continue;const pr=k=>(x.match(new RegExp('^'+k+' = "?([^"\\n]*)','m'))||[])[1];
  const m=x.match(/^position = Vector2\(([-\d.e]+), ([-\d.e]+)\)/m),X=m?+m[1]:0,Y=m?+m[2]:0;const i=(l.match(/instance=ExtResource\("([^"]+)"\)/)||x.match(/^script = ExtResource\("([^"]+)"\)/m)||[])[1];const tp=(ext[i]||'').split('/').pop().split('.')[0];
  if(n=='Pecas'){const P=pecas(ext[x.match(/^tile_set = ExtResource\("([^"]+)"\)/m)[1]].split('/').pop());const B=Buffer.from(x.match(/PackedByteArray\("([^"]*)"\)/)[1],'base64');for(let o=2;o+12<=B.length;o+=12){const cx=B.readInt16LE(o),cy=B.readInt16LE(o+2),k=B.readUInt16LE(o+4)+':'+B.readUInt16LE(o+6)+':'+B.readUInt16LE(o+8);s.w=Math.max(s.w,cx+1);s.h=Math.max(s.h,cy+1);s.t=Math.min(s.t,cy);const q=P.get(k);if(!q)continue;if(q.um)s.um.push({x0:cx*T,x1:cx*T+T,y:cy*T+q.t,k:'p'});else s.sol.set(cx+','+cy,q.t)}continue}
  if(p=='Entradas'){s.E[n]=[X,Y];continue}
  if(p!='.'&&p!='Luta')continue;const C={n,x:X,y:Y,tp,pr};
  if(tp=='porta'){const t=x.match(/^tamanho = Vector2\(([\d.]+), ([\d.]+)\)/m)||[0,60,700];if(pr('destino'))s.portas.push({n,d:pr('destino'),e:pr('entrada'),x0:X-t[1]/2,x1:X+t[1]/2,y0:Y-t[2]/2,y1:Y+t[2]/2})}
  else if(tp=='entrada')s.portas.push({n,d:pr('destino'),e:pr('entrada'),x0:X-90,x1:X+90,y0:Y-90,y1:Y+20});
  else if(tp=='portao')s.trava.push({n,chave:pr('chave'),poder:pr('poder'),x0:X-45,x1:X+45,y0:Y-+(pr('barra')||1600),y1:Y});
  else if(tp=='tampa')s.trava.push({n,chave:pr('chave'),x0:X,x1:X+ +(pr('largura')||256),y0:Y,y1:Y+40,piso:1});
  else if(tp=='veu'){const d=pr('deitado')=='true',c=+(pr('comprimento')||384);s.trava.push(d?{n,poder:'veu',x0:X-c/2,x1:X+c/2,y0:Y-10,y1:Y+40,piso:1}:{n,poder:'veu',x0:X-45,x1:X+45,y0:Y-1600,y1:Y,veu:1})}
  else if(tp=='agua'){const sb=+(pr('sobe')||0);s.agua.push({n,x0:X,x1:X+ +(pr('largura')||640),y:Y,sobe:sb,chave:pr('chave')||'',cheia:pr('cheia')=='true'})}
  else if(tp=='espinho')s.esp.push({x0:X-30,x1:X+ +(pr('largura')||128)+30,y:Y});
  else if(tp=='ponte_bambu')s.um.push({x0:X,x1:X+ +(pr('largura')||896),y:Y,k:n});
  else if(tp=='tabua_cai')s.um.push({x0:X,x1:X+320,y:Y,k:n});
  else if(tp=='conves'){const l=+(pr('largura')||2816)/2;for(let q=X-l;q<X+l-319;q+=64)s.um.push({x0:q,x1:q+320,y:Y,k:n})}
  else if(tp=='barco'||tp=='jangada'){const a=+(pr('ate')||X);if(/^agua = /m.test(x))s.boia=[...(s.boia||[]),{x0:Math.min(X,a),x1:Math.max(X,a)+320,y:Y,k:n,de:(x.match(/^agua = NodePath\("\.\.\/([^"]+)/m)||[])[1]}];else for(let q=Math.min(X,a);q<=Math.max(X,a)+1;q+=64)s.um.push({x0:q,x1:q+320,y:Y,k:n,mov:1})}
  else if(tp=='roda'&&+pr('pas'))for(let q=0;q<24;q++){const a=q*Math.PI/12;s.um.push({x0:X+Math.cos(a)*440-160,x1:X+Math.cos(a)*440+160,y:Y+Math.sin(a)*440,k:n,mov:1})}
  else if(tp=='plataforma_corda'){const a=+(pr('ate')||-384);for(let q=0;q<=Math.abs(a);q+=64)s.um.push({x0:X,x1:X+320,y:Y+Math.sign(a)*q,k:n,mov:1})}
  else if(['bau','alavanca','lanterna','buda','jizo','ferreiro','cartografo','jizo_quebrado','sensei','velhinha'].includes(tp))s.obj.push({n,tp,x:X,y:Y,chave:pr('chave'),luta:pr('luta'),ensina:pr('ensina'),dep:pr('depois_de')});
  if(n=='Luta')s.luta={chave:pr('chave'),ensina:pr('buda')=='true'?'':pr('ensina')};
 }}
// ---------- física ----------
const VAZ=[];const RUN=560,JV=1500,GUP=3000,GDN=4700,MAXF=1850,DV=1380,DT=.2,P2=1150,PP=1380,PE=640,PQ=260,dt=1/60,MX=34,ALT=238;
function mundo(s,K,P){const tr=s.trava.filter(t=>!(t.poder?P.has(t.poder):K.has(t.chave)));const parede=[...tr,...s.fixo];
 const ag=s.agua.map(a=>a.chave?{...a,y:a.y-(a.cheia!=K.has(a.chave)?a.sobe:0),sobe:0}:a).map(a=>({...a,baixa:a.y,alta:a.y-a.sobe}));
 const um=[...s.um];for(const b of s.boia||[]){const a0=s.agua.find(a=>a.n==b.de),a1=ag.find(a=>a.n==b.de);um.push({x0:b.x0,x1:b.x1,y:b.y+a1.y-a0.y,k:b.k,mov:1})}if(P.has('garca'))for(const a of ag)for(const y of a.sobe?[a.baixa,a.alta]:[a.baixa])um.push({x0:a.x0,x1:a.x1,y:y+12,k:'agua'+a.x0+y,ag:1,mov:a.sobe?1:0});
 const por=new Map();for(const u of um)for(let c=Math.floor(u.x0/T);c<=Math.floor((u.x1-1)/T);c++)(por.get(c)||por.set(c,[]).get(c)).push(u);
 if(!s.G){const W=s.w+8,H=s.h-s.t+30;s.G=new Float32Array(W*H).fill(-1);s.GW=W;s.GH=H;for(const[k,v]of s.sol){const[a,b]=k.split(',').map(Number);if(a+4>=0&&a+4<W)s.G[(b-s.t+4)*W+a+4]=v}}
 const G=s.G,GW=s.GW,GH=s.GH,st=s.t-4;const porA=[];for(const[c,l]of por)if(c>=0)porA[c]=l;const esp=s.esp,ne=esp.length,np=parede.length;
 const bate=(x,y)=>{const x0=x-MX,x1=x+MX,y0=y-ALT;for(let cx=Math.floor(x0/T);cx<=Math.floor((x1-.01)/T);cx++)for(let cy=Math.floor(y0/T);cy<=Math.floor((y-.01)/T);cy++){if(cx<-4||cx>=GW-4||cy<st||cy>=st+GH)continue;const t=G[(cy-st)*GW+cx+4];if(t>=0&&cy*T+t<y-.01&&(cy+1)*T>y0)return true}
  for(let i=0;i<np;i++){const t=parede[i];if(x1>t.x0&&x0<t.x1&&y>t.y0+.5&&y0<t.y1)return true}return false};
 const chao=(x,ya,yb)=>{let m=1e9,q=null;for(let cx=Math.floor((x-MX)/T);cx<=Math.floor((x+MX-.01)/T);cx++)for(const u of porA[cx]||VAZ)if(u.y>=ya-.5&&u.y<=yb&&u.x1>x-MX&&u.x0<x+MX&&u.y<m){m=u.y;q=u}return q};
 const morre=(x,y)=>{for(const a of ag)if(x>a.x0&&x<a.x1&&y>(a.sobe?a.baixa:a.y)+95)return true;return y>s.h*T+300};
 const fura=(x,y)=>{for(let i=0;i<ne;i++){const e=esp[i];if(x>e.x0&&x<e.x1&&y>e.y-70&&y<e.y+20)return true}return false};
 return{s,bate,chao,morre,fura,por,um}}
// trechos onde se pode ficar de pé
function trechos(w){const s=w.s,L=[];const por={};const add=(x,y,k,u)=>{if(w.bate(x,y)||w.fura(x,y)||(w.morre(x,y)))return;const c=por[x]??=[];if(c.some(q=>Math.abs(q.y-y)<1&&(q.k==k||!u?.mov)))return;c.push({x,y,k,u})};
 for(const[k,t]of s.sol){const[cx,cy]=k.split(',').map(Number);if(s.sol.has(cx+','+(cy-1)))continue;for(const d of[16,48])add(cx*T+d,cy*T+t,'')}
 for(const t of s.trava)if(t.piso)for(let x=Math.ceil(t.x0/32)*32+16;x<t.x1;x+=32)if(w.bate(x,t.y0+6))add(x,t.y0,'');
 for(const u of w.um)for(let x=Math.floor(u.x0/32)*32+16;x<u.x1;x+=32)add(x,u.y,u.mov?u.k:'',u);
 const xs=Object.keys(por).map(Number).sort((a,b)=>a-b);let id=0;const mov={};
 for(const x of xs)for(const c of por[x]){const v=(por[x-32]||[]).find(q=>Math.abs(q.y-c.y)<1&&q.k==c.k);c.i=v?v.i:c.k?(mov[c.k]??=id++):id++;(L[c.i]??=[]).push(c)}
 // chão quebrado por degrau de menos de 12 px continua igual; o resto é pulo
 const acha=(x,y)=>{const q=Math.round((x-16)/32)*32+16;let m=null,d=1e9;for(const a of[q,q-32,q+32])for(const c of por[a]||[]){const z=Math.abs(c.y-y)*3+Math.abs(a-x);if(Math.abs(c.y-y)<14&&z<d){d=z;m=c}}return m};
 return{L,por,acha}}
function busca(id,K,P,inicio){const s=S[id],w=mundo(s,K,P),tr=trechos(w);const vis=new Map(),portas=new Set(),fila=[],par=new Set();const passa=(x,y)=>{for(const p of s.portas)if(x>=p.x0&&x<=p.x1&&y>=p.y0&&y<=p.y1)portas.add(p)};
 const pisa=(x,y,de)=>{const c=tr.acha(x,y);if(!c)return;if(vis.has(c.i))return;vis.set(c.i,de);fila.push(['t',c.i])};
 const simples=!P.size||P.simples;const pd=P.has('pulo_duplo'),ar=P.has('ar'),garra=P.has('parede');
 // um arco: v0, direção inicial, troca de direção, segundo pulo, esquiva
 function arco(x,y,o){let vx=o.vx||0,vy=o.vy||0,t=0,dir=o.d,x0=x,y0=y,ds=0,dd=0,p2=pd&&o.p2!==undefined,das=ar&&o.ar!==undefined,trava=o.trava||0,des=o.desce?.05:0;
  for(let i=0;i<150;i++){t+=dt;if(o.tt!==undefined&&t>=o.tt)dir=o.d2;if(trava>0)trava-=dt;else vx+=(dir*RUN-vx)*Math.min(1,dt*46);
   if(p2&&t>=o.p2){vy=-P2;p2=false}if(das&&t>=o.ar){das=false;ds=DT;dd=o.da||dir||1}
   let ax=vx,ay;if(ds>0){ds-=dt;ax=dd*DV;ay=0;vy=0}else{const g=vy<0?(o.curto&&t>.08&&!(pd&&o.p2!==undefined&&t>=o.p2)?GUP*2.6:GUP):GDN;const v1=Math.min(MAXF,vy+g*dt);ay=(vy+v1)/2;vy=v1}
   // de lado
   let nx=x+ax*dt,parou=0;if(w.bate(nx,y-.6)){parou=Math.sign(ax);nx=x;vx=0;ds=0;if(!parou)return}x=nx;
   if(parou&&garra&&dir==parou&&t>.05){const k=parou+':'+Math.round(x/32)+':'+Math.round(y/64);if(!par.has(k)){par.add(k);fila.push(['p',x,y,parou])}}
   let ny=y+ay*dt;if(ay<0){if(w.bate(x,ny)){vy=0;ny=y}y=ny}
   else{const u=des>0?null:w.chao(x,y,ny);if(des>0)des-=dt;let py=null;if(u&&!w.bate(x,u.y))py=u.y;
    if(w.bate(x,ny)){let a=y,b=ny;for(let k=0;k<7;k++){const m=(a+b)/2;if(w.bate(x,m))b=m;else a=m}if(py===null||a<py)py=a}
    if(py!==null){passa(x,py);if(w.morre(x,py))return;if(w.fura(x,py))return;
     if(!o.livre){const sobe=(y0-py)/T,vao=Math.abs(x-x0)/T;if(sobe>5.2||(sobe>-3&&vao>7.05))return}
     pisa(x,py,{x:x0,y:y0});return}
    y=ny}
   passa(x,y);if(w.morre(x,y))return;if(w.fura(x,y)&&vy>0)return}}
 pisa(inicio[0],inicio[1]);if(!fila.length)for(let q=0;q<1500&&!fila.length;q+=8){if(w.bate(inicio[0],inicio[1]+q)){break}const u=w.chao(inicio[0],inicio[1]+q-8,inicio[1]+q);if(u)pisa(inicio[0],u.y);else pisa(inicio[0],inicio[1]+q)}
 passa(...inicio);const trocas=[[undefined,0],[.12,0],[.25,0],[.4,0],[.55,0],[.3,-1],[.5,-1]];
 const combos=[[],...(pd?[[.3]]:[]),...(ar?[[undefined,.4]]:[]),...(pd&&ar?[[.3,.6]]:[])];const NL=tr.L.length,NP=new Set(s.portas).size;
 while(fila.length){if(vis.size>=NL&&portas.size>=NP)break;const f=fila.shift();if(f[0]=='t'){const L=tr.L[f[1]];const movel=L[0].k;L.forEach((c,ci)=>{passa(c.x,c.y-4);const ponta=ci<3||ci>L.length-4||L.length<14;const passo=ponta||ci%2==0;if(!passo)return;
    const op=[];for(const d of[-1,1]){for(const[tt,m]of trocas){op.push({vy:-JV,vx:d*RUN,d,tt,d2:m*d});if(tt===undefined||tt==.25)op.push({vy:-JV,vx:d*RUN,d,tt,d2:m*d,curto:1})}op.push({vx:d*RUN,d},{vx:d*RUN,d,tt:.12,d2:-d},{vx:d*RUN,d,tt:.1,d2:0},{vy:-JV,vx:0,d:0,tt:.22,d2:d},{vy:-JV,vx:0,d:0,tt:.42,d2:d})}op.push({vy:-JV,d:0});
    if(c.u)op.push({desce:1,y:8,d:0},{desce:1,y:8,d:1},{desce:1,y:8,d:-1});
    for(const o of op)arco(c.x,c.y-.5+(o.y||0),o);
    if(pd||ar)for(const d of[-1,1])for(const tt of[undefined,.35,.7]){if(ci%4&&ci>2&&ci<L.length-3)continue;for(const p2 of pd?[.25,.45,.7]:[undefined])for(const a of ar?[undefined,.35,.65,1]:[undefined]){if(p2===undefined&&a===undefined)continue;arco(c.x,c.y-.5,{vy:-JV,vx:tt===undefined?d*RUN:0,d:tt===undefined?d:0,tt,d2:d,p2,ar:a,da:d,livre:1});if(a!==undefined)arco(c.x,c.y-.5,{vx:d*RUN,d,ar:.05,da:d,p2,livre:1})}}
   })}
  else{const[,x,y,l]=f;for(const o of[{d:l},{d:-l},{d:-l,tt:.3,d2:l},{d:0,tt:.25,d2:l},{d:0},{d:-l,tt:.5,d2:l}])for(const[p2,a]of combos)arco(x,y,{...o,vx:-l*PE,vy:-PP,trava:.18,p2,ar:a,da:o.d||-l,livre:1})}}
 const perto=[];for(const o of s.obj){let ok=false;for(const i of vis.keys())for(const c of tr.L[i])if(Math.abs(c.x-o.x)<100&&Math.abs(c.y-o.y)<90){ok=true;break}if(ok)perto.push(o)}
 return{portas,perto,vis,tr}}
function detalhe(){for(const id of process.env.DET.split(',')){const s=S[id];for(const e of Object.keys(s.E))for(const[nome,pp]of(process.env.PODER||'nada').split(',').map(q=>[q,new Set(q=='nada'?[]:q.split('+'))])){const b=busca(id,new Set(process.env.SEMCHAVE?[]:[...s.trava,...s.agua].map(t=>t.chave)),pp,s.E[e]);console.log(id,e,nome,'portas:',[...b.portas].map(p=>p.n).join(' ')||'-','| pega:',b.perto.map(o=>o.n).join(' ')||'-');const fora=b.tr.L.map((l,i)=>[i,l]).filter(([i])=>!b.vis.has(i)).map(([i,l])=>`${Math.floor(l[0].x/T)}-${Math.floor(l.at(-1).x/T)}@${((l[0].y-10)/T).toFixed(0)}`);console.log('   não pisa:',fora.join(' ')||'-')}}}

// ---------- 1. ligações ----------
const quer=new Map();const liga=(a,b,x)=>quer.set(a.toLowerCase()+'>'+b.toLowerCase(),x||'');
for(const r of REGIOES)for(const l of r.lig.split(',')){const[p,q]=l.split(' ');if(p.includes('>')){const[a,b]=p.split('>');liga(a,b,q)}else{const[a,b]=p.split('-');liga(a,b,q);liga(b,a,q)}}
for(const l of HISTORIA.split(',')){const[p,q]=l.split(' ');const[a,b]=p.split('-');liga(a,b,q);liga(b,a,q)}for(const p of PONTES){liga(p[0],p[1],p[2]);liga(p[1],p[0],p[2])}
const tem=new Set();for(const s of Object.values(S))for(const p of s.portas){tem.add(s.id+'>'+p.d);if(!S[p.d]){if(meu(s.id))R(s.id,'porta',p.n,'leva para sala que não existe',p.d);continue}if(!S[p.d].E[p.e]&&meu(s.id))R(s.id,p.n,'entrada não existe:',p.d,p.e);if(!quer.has(s.id+'>'+p.d)&&meu(s.id))R('ligação fora da proposta:',s.id,'→',p.d,p.n)}
for(const k of quer.keys())if(!tem.has(k)&&meu(k))R('falta a ligação',k.replace('>',' → '));
if(process.env.DET){detalhe();process.exit(0)}
// ---------- 2 a 4. jogo inteiro ----------
const cr=require('crypto'),os=require('os');const CF=path.join(os.tmpdir(),'mukuro_verifica');fs.mkdirSync(CF,{recursive:true});const EU=fs.readFileSync(__filename,'utf8').split('// ---------- 1.')[0];const hsala={};const hs=id=>hsala[id]??=cr.createHash('md5').update(EU+fs.readFileSync(D+id+'.tscn')).digest('hex');
function guardada(id,K,P,e){const k=cr.createHash('md5').update(hs(id)+e+relK[id].filter(x=>K.has(x))+[...P].sort()).digest('hex'),f=path.join(CF,k);const s=S[id];if(fs.existsSync(f)){const j=JSON.parse(fs.readFileSync(f));return{portas:new Set(j.p.map(n=>s.portas.find(q=>q.n==n))),perto:j.o.map(n=>s.obj.find(q=>q.n==n))}}
 const b=busca(id,K,P,s.E[e]);fs.writeFileSync(f,JSON.stringify({p:[...b.portas].map(p=>p.n),o:b.perto.map(o=>o.n)}));return b}
const cache=new Map();const relK={};for(const s of Object.values(S))relK[s.id]=[...new Set([...s.trava,...s.agua].map(t=>t.chave).filter(Boolean))];
// quem já alcança tudo com menos continua alcançando com mais
const cheias=new Map();const roda=(id,e,K,P)=>{if(process.env.PASSO)console.error(Date.now()%1e6,id,e,[...P].join("+"),K.size);const ch=cheias.get(id+'/'+e);if(ch)return ch;const k=id+'/'+e+'|'+relK[id].filter(x=>K.has(x))+'|'+[...P].sort();if(!cache.has(k))cache.set(k,guardada(id,K,P,e));const b=cache.get(k);if(b.portas.size>=S[id].portas.length&&b.perto.length>=S[id].obj.length)cheias.set(id+'/'+e,b);return b};
const K=new Set(),P=new Set();const ini=[Object.keys(S.ky1.E).find(e=>/Inicio|Oeste/.test(e))||Object.keys(S.ky1.E)[0]];const visto=new Set(['ky1/'+ini[0]]);const pegos=new Set();const log=[];
let mudou=true,rodada=0;while(mudou&&rodada++<60){mudou=false;const ar=new Map();
 // tudo que se alcança com o que se tem agora
 const f=[...visto];const poder=[];while(f.length){const v=f.pop();const[id,e]=v.split('/');const b=roda(id,e,K,P);ar.set(v,[...b.portas].filter(p=>S[p.d]?.E[p.e]).map(p=>p.d+'/'+p.e));
  for(const p of ar.get(v))if(!visto.has(p)){visto.add(p);f.push(p);log.push(p)}
  const L=S[id].luta;if(L?.chave&&!K.has(L.chave)){poder.push([L.chave,id,L.ensina])}
  for(const o of b.perto){pegos.add(id+'/'+o.n);if(o.chave&&!K.has(o.chave)&&(!o.luta||K.has(o.luta)))poder.push([o.chave,id]);if(o.ensina&&!P.has(o.ensina)&&(!o.dep||K.has(o.dep)))poder.push([null,id,o.ensina])}}
 // dá para voltar a uma lanterna daqui?
 const boa=new Set([...ar.keys()].filter(v=>{const[id,e]=v.split('/');return roda(id,e,K,P).perto.some(o=>o.tp=='lanterna')}));let m2=true;while(m2){m2=false;for(const[v,ds]of ar)if(!boa.has(v)&&ds.some(d=>boa.has(d))){boa.add(v);m2=true}}
 const lut=new Set(poder.map(p=>p[1]));for(const v of ar.keys())if(!boa.has(v)&&!lut.has(v.split('/')[0])&&meu(v)&&P.size+K.size>1&&!v.startsWith('fu8'))N('sem volta para lanterna:',v,'com',[...P].join('+')||'nada',[...K].slice(-1)[0]||'');
 for(const[c,id,e]of poder){if(c&&!K.has(c)){K.add(c);mudou=true;log.push('['+c+' em '+id+']')}if(e&&!P.has(e)){P.add(e);mudou=true;log.push('[[PODER '+e+' em '+id+']]')}}}
if(process.env.LOG)console.log(log.join(' '));
const salas=new Set([...visto].map(v=>v.split('/')[0]));
for(const s of Object.values(S)){if(!meu(s.id))continue;if(!salas.has(s.id)){R('sala nunca alcançada:',s.id);continue}
 for(const e of Object.keys(s.E))if(!visto.has(s.id+'/'+e)&&!/^(Teste|Inicio)/.test(e)&&Object.values(S).some(o=>o.portas.some(p=>p.d==s.id&&p.e==e)))R('entrada nunca usada:',s.id,e);
 for(const o of s.obj)if(!pegos.has(s.id+'/'+o.n))R('nunca alcançado:',s.id,o.n,(o.x/T).toFixed(1),((o.y-10)/T).toFixed(1));
 for(const p of s.portas)if(![...visto].some(v=>v.startsWith(s.id+'/')&&roda(s.id,v.split('/')[1],K,P).portas.has(p)))R('porta nunca alcançada:',s.id,p.n,'→',p.d)}
console.log(Object.keys(S).filter(meu).length,'salas,',ruins,'ruins; poderes:',[...P].join(' '));process.exitCode=ruins?1:0;
