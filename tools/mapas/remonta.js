// Remontagem de 29/12/2026. Cada sala é descrita à mão em tools/mapas/novas/<regiao>.js (relevo, plataformas, objetos
// e inimigos, bloco a bloco) e montada com as peças da região. O que já existia de único na sala (baús, alavancas,
// lanterna, cenas, chefes, portões com aviso) vem da sala atual (tag antes-remontagem) e só muda de lugar: "onde".
// Uso, na raiz do projeto: node tools/mapas/remonta.js ky [ky3 ky4 ...]
const fs=require('fs'),path=require('path'),cp=require('child_process'),crypto=require('crypto');const M=require('./motor.js');const{cab,cel,T}=M;
const BASE='antes-remontagem',DIR='godot/salas/';
const NOVE=new Set(['Ceu','Tras','TerraDeTras','Pecas','Escuro','Mukuro','Hotaru','HUD','Arvore','Invocar','Comandos','Efeitos','Luta','Enfeites','Entradas','Apoios','Fundo','Meio']);
const REFEITOS=['porta','espinho','fala','moeda','agua','tabua_cai','barco','orbe_ronda','nevoa'];     // descritos de novo em cada sala
const NOTIPO={conves:'AnimatableBody2D',jangada:'AnimatableBody2D',toldo:'StaticBody2D',atravessa:'Node',tampa:'StaticBody2D',ponte_bambu:'StaticBody2D',biombo:'StaticBody2D',veu:'StaticBody2D',plataforma_corda:'AnimatableBody2D',barco:'AnimatableBody2D',tabua_cai:'StaticBody2D',roda:'Sprite2D'};
const atual=id=>M.blocos(cp.execSync(`git show ${BASE}:${DIR}${id}.tscn`,{maxBuffer:1e8}).toString());
const res=b=>new Map(b.filter(x=>x.startsWith('[ext_resource')).map(x=>[x.match(/ id="([^"]+)"/)[1],x]));
const val=v=>typeof v=='string'&&!/^(Vector|NodePath|Rect|Color|Array|"|true|false)/.test(v)?`"${v}"`:v;
const poe=(x,o)=>{for(const[k,v]of Object.entries(o)){const re=new RegExp('\\n'+k+' = .*');if(v===null)x=x.replace(re,'');else{const l=`\n${k} = ${val(v)}`;x=re.test(x)?x.replace(re,()=>l):x+l}}return x};
const PECA={bb:'1, 16'};   // galho seco do Bambuzal
const feitas=new Map();
function refaz(id,s){id=id.toLowerCase();const A=atual(id),r=id.slice(0,2),RA=res(A);const av=(...a)=>console.log('AVISO',id,...a);
 const nome=A.find(x=>/^nome = /m.test(x)).match(/nome = "([^"]*)"/)[1];const lutaA=A.find(x=>cab(x).n=='Luta'&&cab(x).p=='.');
 const spec={aberta:1,enf:[],plats:[],...s,id:id.toUpperCase(),nome};if(lutaA&&!s.semLuta)spec.luta='x';spec.recado='';
 for(const[k,v]of Object.entries(spec.objs||[])){}
 let B=M.monta(r,spec);
 // tipos de nó dos objetos novos
 const RB=res(B);const cam=x=>{const i=(x.match(/^script = ExtResource\("([^"]+)"\)/m)||[])[1];return i&&(RB.get(i)||'').match(/objetos\/(\w+)\.gd/)?.[1]};
 B=B.map(x=>{const t=NOTIPO[cam(x)];return t?x.replace('type="Node2D"',`type="${t}"`):x});
 // sai a peça de cenário "sala": a raiz mantém nome e script
 const ids=new Set(RB.keys()),porCaminho=new Map([...RB].map(([i,x])=>[x.match(/path="([^"]+)"/)[1],i]));
 const traz=x=>x.replace(/ExtResource\("([^"]+)"\)/g,(_,i)=>{const l=RA.get(i),p=l.match(/path="([^"]+)"/)[1];if(porCaminho.has(p))return `ExtResource("${porCaminho.get(p)}")`;let j=i;while(ids.has(j))j+='_n';ids.add(j);porCaminho.set(p,j);const e=B.findLastIndex(y=>y.startsWith('[ext_resource'));B.splice(e+1,0,l.replace(` id="${i}"`,` id="${j}"`));return `ExtResource("${j}")`});
 const camA=x=>{const i=(x.match(/^script = ExtResource\("([^"]+)"\)/m)||x.match(/instance=ExtResource\("([^"]+)"\)/)||[])[1];return i&&(RA.get(i)||'').match(/\/(\w+)\.(gd|tscn)/)?.[1]};
 // sub-recursos das peças trazidas
 const subs=new Map(A.filter(x=>x.startsWith('[sub_resource')).map(x=>[x.match(/ id="([^"]+)"/)[1],x]));let ns=0;
 const trazSub=x=>x.replace(/SubResource\("([^"]+)"\)/g,(_,i)=>{const j='t'+(++ns)+'_'+i;B.splice(B.findIndex(y=>y.startsWith('[node')),0,traz(subs.get(i)).replace(` id="${i}"`,` id="${j}"`));return `SubResource("${j}")`});
 const onde=s.onde||{},tira=new Set(s.tira||[]),usados=new Set();
 // a luta da sala: mesma chave, recado e ensino
 if(spec.luta){const novo=poe(traz(lutaA),s.luta||{});B[B.findIndex(x=>cab(x).n=='Luta'&&cab(x).p=='.')]=novo}
 const fica=[];for(const x of A){const c=cab(x);if(!c.n||c.p===undefined)continue;const raiz=c.p=='.'?c.n:c.p.split('/')[0]=='Luta'?c.p+'/'+c.n:c.p.split('/')[0];
  if(c.p=='.'){if(NOVE.has(c.n)||/^Parede(Esquerda|Direita|Cima|Topo)|^(Contorno|Fundo|Meio)\d|^Borda/.test(c.n)||camA(x)=='inimigo'||(REFEITOS.includes(camA(x))&&!onde[c.n]))continue;if(tira.has(c.n)){usados.add(c.n);continue}fica.push(x)}
  else if(c.p=='Luta'){if(camA(x)=='inimigo'||tira.has(c.n))continue;if(lutaA&&!s.semLuta)fica.push(x)}
  else if(fica.some(y=>cab(y).n==raiz&&cab(y).p=='.')||fica.some(y=>cab(y).p=='Luta'&&c.p.startsWith('Luta/'+cab(y).n)))fica.push(x)}
 const nomesB=new Set(B.map(x=>cab(x).p+'/'+cab(x).n));
 for(let x of fica){const c=cab(x);const o=(c.p=='.'||c.p=='Luta')?onde[c.n]:null;if((c.p=='.'||c.p=='Luta')){if(!o&&M.pos(x)&&camA(x)!='chuva')av('sem lugar novo:',c.n,'estava em',M.pos(x).map(v=>+(v/64).toFixed(1)).join(','));if(o){usados.add(c.n);const p=o.slice(0,2),pr=o.find((v,i)=>i>1&&typeof v=='object')||{},dy=typeof o[2]=='number'?o[2]:10;if(/^position = /m.test(x))x=x.replace(/^position = .*$/m,`position = Vector2(${+(p[0]*T).toFixed(1)}, ${+(p[1]*T+dy).toFixed(1)})`);else x+=`\nposition = Vector2(${p[0]*T}, ${p[1]*T+dy})`;x=poe(x,pr)}
   if(nomesB.has(c.p+'/'+c.n))av('nome repetido',c.n)}
  x=trazSub(traz(x));const pai=c.p=='Luta'?B.findLastIndex(y=>cab(y).p=='Luta'||cab(y).n=='Luta')+1:c.p=='.'?B.findIndex(y=>cab(y).n=='Mukuro'&&cab(y).p=='.'):B.findLastIndex(y=>cab(y).p==c.p||(c.p==(cab(y).p=='.'?cab(y).n:cab(y).p+'/'+cab(y).n)))+1;B.splice(pai,0,x)}
 for(const k of[...Object.keys(onde),...tira])if(!usados.has(k))av('não existe na sala atual:',k);
 if(s.escuroForca!==undefined);
 if(s.pecas)B=B.map(x=>x.replace(/res:\/\/salas\/pecas_\w+\.tres/,'res://salas/'+s.pecas+'.tres'));
 if(s.capa){const[x,y,w,h]=s.capa,k=B.findLastIndex(q=>/^Esconderijo/.test(cab(q).p||'')),e=B.find(q=>cab(q).n=='Esconderijo'),o=M.pos(e);B.splice(k+1,0,`[node name="Casa" type="Node2D" parent="Esconderijo"]\nposition = Vector2(${(x+w/2)*T-o[0]}, ${(y-1)*T+2-o[1]})\nscript = ExtResource("fachada_gd")\nlargura = ${w*T}.0\naltura = ${(h+1)*T}.0\ntelhado = true`)}
 feitas.set(id,B);return B}
const hs=t=>crypto.createHash('md5').update(t.replace(/\r/g,'')).digest('hex');
function grava(so){const MAN=path.join(__dirname,'remontadas.json'),man=fs.existsSync(MAN)?JSON.parse(fs.readFileSync(MAN)):{};const ok=[];
 for(const[k,b0]of feitas){if(so.length&&!so.includes(k))continue;let b=M.tampaCanto(M.abreValas(M.assentaMeio(M.assentaMeio(b0,k),k,'Fundo'),k));
  const soltos=b.filter(x=>/ExtResource\("inimigo"\)\]/.test(cab(x).l)&&cab(x).p=='.').length;const i=b.findIndex(x=>cab(x).n&&cab(x).p===undefined);b[i]=b[i].replace(/\nsorteio = .*/,'');if(soltos>3)b[i]+=`\nsorteio = Vector2i(${Math.ceil(soltos*.75)}, ${soltos})`;
  const f=DIR+k+'.tscn',h=hs(fs.readFileSync(f,'utf8')),velha=hs(cp.execSync(`git show ${BASE}:${f}`,{maxBuffer:1e8}).toString());
  if(h!=man[k]&&h!=velha){console.log('PULEI',k,'(mexida à mão depois da montagem)');continue}
  // 92.8 com ".0" no fim vira 92.8.0: o Godot não acusa erro e mistura este nó com os seguintes
  const t=M.junta(b).replace(/^(\w+ = -?\d+\.\d+)\.0(?=\r?$)/gm,"$1");if(/^\w+ = -?[\d.]*\.\d*\./m.test(t))throw Error(k+": número inválido");fs.writeFileSync(f,t);man[k]=hs(t);ok.push(k)}
 fs.writeFileSync(MAN,JSON.stringify(man));console.log(ok.length,'salas gravadas:',ok.join(' '))}
const funda=(n,x,w,y,px)=>{const o=M.agua(n,x,w,y);return[...o.slice(0,4),[...o[4],`fundura = ${px}.0`]]};
// casa maciça da largura do desenho: parede embaixo do beiral, telhado em cima
const casaCheia=peca=>(x,r,w,b)=>({madeira:[[x,r+1,w,2],[x-1,r+3,w+2,b-r-3]],plats:[[peca,x,r,w]],linhas:[forro(x,r,w)]});
const frente=(n,x,r,w,b)=>['casa',n,x+w/2,r,[`largura = ${w*64}.0`,`altura = ${(b-r)*64}.0`]];
const sob=(n,x,r,ate,tipo)=>['apoio',n,x,r,['z_index = -3','modulate = Color(0.72, 0.74, 0.8, 1)',`tipo = "${tipo}"`,`altura = ${Math.round((ate-r)*64)}.0`]];
const forro=(x,r,w)=>Object.assign([x+.05,r+.8,x+w-.05,r+.8],{larg:30});
const abismo=(n,x,w,y)=>{const o=M.agua(n,x,w,y);return[...o.slice(0,4),[...o[4],'abismo = true']]};
// ajudantes de toda região: junta pedaços de sala, bloco de madeira/pedra com contorno, piso com a peça de pisar em cima, casa com telhado
const junta=(...a)=>a.reduce((o,p)=>{for(const k in p)o[k]=[...(o[k]||[]),...p[k]];return o},{});
const maciço=l=>({madeira:l,linhas:l.flatMap(([x,y,w,h])=>[[x,y,x+w,y],[x,y+h,x+w,y+h],[x,y,x,y+h],[x+w,y,x+w,y+h]])});
const pisos=peca=>(x,r,w,h=2,p=peca)=>({madeira:[[x,r+1,w,h]],plats:[[p,x,r,w]],linhas:[forro(x,r,w),[x,r+1,x,r+1+h,x+w,r+1+h,x+w,r+1]]});
const cumes=peca=>(x,r,w,b)=>({madeira:[[x,r+1,w,b-r-1]],plats:[[peca,x,r,w]],linhas:[forro(x,r,w),[x,r+1,x,b],[x+w,r+1,x+w,b]]});
module.exports={casaCheia,frente,sob,...M,forro,abismo,junta,macico:maciço,pisos,cumes,refaz,funda,
 // tábua que cai apoiada em estacas até a linha 'ate'
 estaca:(n,x,r,reg,ate,l=[])=>['tabua_cai',n,x,r,[`regiao = "${reg}"`,`pe = ${Math.round((ate-r)*64)}.0`,...l]],espinho:(x,r,w,tipo='madeira')=>['espinho','Espinhos'+String(x).replace('.','_')+'_'+r,x,r,[`largura = ${w*64}.0`,`tipo = "${tipo}"`]],
 E:(x,t=-10,b=40)=>['ParedeEsquerda',x??-.5,t,b],cai:(n,x,r,reg,l=[])=>['tabua_cai',n,x,r,[`regiao = "${reg}"`,...(PECA[reg]?[`peca = Vector2i(${PECA[reg]})`]:[]),...(l.includes('solta')?[]:[`pendura = ${(r+3)*64}.0`,...(['ky','bb'].includes(reg)?['pendura_tipo = "raiz"']:[])]),...l.filter(v=>v!='solta')]],
 corda:(n,x,r,ate,l=[])=>['plataforma_corda',n,x,r,[`ate = ${ate*64}.0`,...l]],barril:(n,x,r,lado,l=[])=>['solta_barris',n,x,r,[`lado = ${lado}`,...l]],
 vento:(n,x,y,w,h,f,l=[])=>['vento',n,x,y,[`tamanho = Vector2(${w*64}, ${h*64})`,`forca = ${f}.0`,...l]],mare:(n,x,w,baixa,sobe,l=[])=>['agua',n,x,baixa,[`largura = ${w*64}.0`,`sobe = ${Math.round(sobe*64)}.0`,...l]]};
if(require.main===module){const a=process.argv.slice(2);const rs=[...new Set(a.map(x=>x.slice(0,2)))];require.cache[require.resolve('./remonta.js')]=module;for(const r of rs)require('./novas/'+r+'.js');grava(a.filter(x=>x.length>2))}
