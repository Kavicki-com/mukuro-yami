// Mapa geral: junta docs/mapa_novo/*.json (posições) com as portas e os objetos que estão de verdade nas salas do jogo.
// Uso: node tools/mapa_geral.js  -> docs/mapa_novo/mapa_geral.html (o .png é a foto dessa página)
const fs=require('fs');const D='docs/mapa_novo/',S='godot/salas/';
const R=[['kyoto','Estrada de Kyoto','#7a8f4d'],['bambuzal','Bambuzal','#4f8f5b'],['vila','Vila dos arrozais','#a08a45'],['casa_de_cha','Casa de chá','#a8684a'],['ponte','Ponte da névoa','#5f8494'],['osaka','Osaka','#4c7f9f'],['himeji','Himeji','#8a8fa3'],['onomichi','Onomichi','#9c6b8a'],['iwakuni','Iwakuni','#4d8f8c'],['miyajima','Miyajima','#b5533f'],['fukuoka','Fukuoka','#7a52a8']];
const LINHAS=[[0,1,2],[3,4,5],[6,7,8],[9,10]];const CW=104,CH=74,VAO=1.1,MX=60;
const poder={pulo_duplo:'Pulo duplo',ar:'Esquiva no ar',parede:'Garra do corvo',veu:'Corte do véu',garca:'Passo da garça'};
const chefes={oiwa:'Ōiwa',kagero:'Kagerō',mukade:'Mukade',ryuga:'Ryūga',yomikage:'Yomikage'};
const sala=id=>{const t=fs.readFileSync(S+id.toLowerCase()+'.tscn','utf8');const m=[];
 const c=(t.match(/^chave = "chefe_(\w+)"/m)||[])[1];if(c)m.push(['c','Chefe: '+(chefes[c]||c)]);
 const p=(t.match(/^ensina = "(\w+)"/m)||[])[1];if(p)m.push(['p',poder[p]]);
 if(t.includes('lanterna.tscn'))m.push(['l','Lanterna']);if(t.includes('jizo.gd')||t.includes('jizo_quebrado.gd'))m.push(['j','Jizō']);
 if(/bau\.gd/.test(t))m.push(['b','Baú']);return{dest:[...t.matchAll(/^destino = "(\w+)"/gm)].map(x=>x[1].toUpperCase()),m}};
const cor={c:'#ff6a55',p:'#c8ff8a',l:'#ffd36b',j:'#d8d8d8',b:'#d99a5b'};
let W=0,y0=150,svg='',ligs=0;const pos={},ext=[];const falta=[];
for(const L of LINHAS){let x=MX,ys=[],alt=0,off=0,min=0,max=0;const it=[];
 for(const r of L){const j=JSON.parse(fs.readFileSync(D+R[r][0]+'.json'));const ids=new Set(j.salas.map(s=>s.id));const fora=j.portas.filter(p=>!ids.has(p.para)||!ids.has(p.de));
  const ent=fora.find(p=>p.x==0),sai=fora.find(p=>p.x>0);if(it.length)off=it.at(-1).sy-ent.y;const h=Math.max(...j.salas.map(s=>s.y+s.h));const o={r,j,ids,off,ent,sai,h,sy:off+(sai?sai.y:0)};it.push(o);min=Math.min(min,off);max=Math.max(max,off+h);}
 for(const o of it){const{r,j,ids}=o;const w=Math.max(...j.salas.map(s=>s.x+s.w));const Y=y0+70+(o.off-min)*CH;
  svg+=`<text x="${x}" y="${Y-18}" class="reg" fill="${R[r][2]}">${r+1}. ${R[r][1]}</text>`;
  for(const s of j.salas){const g=sala(s.id);const X=x+s.x*CW,YY=Y+s.y*CH,sw=s.w*CW-8,sh=s.h*CH-8;const sec=s.tipo=='secreta';
   svg+=`<rect x="${X}" y="${YY}" width="${sw}" height="${sh}" rx="7" fill="${R[r][2]}" fill-opacity="${sec?.12:.32}" stroke="${R[r][2]}" stroke-width="2.5" ${sec?'stroke-dasharray="8 6"':''}/>`;
   const pal=s.nome.split(' '),ln=[''];for(const q of pal){if((ln.at(-1)+' '+q).trim().length*7.6>sw-12&&ln.at(-1))ln.push(q);else ln[ln.length-1]=(ln.at(-1)+' '+q).trim()}
   svg+=`<text x="${X+7}" y="${YY+16}" class="id">${s.id}</text>`;ln.forEach((l,i)=>svg+=`<text x="${X+7}" y="${YY+32+i*15}" class="nm">${l}</text>`);
   let ix=X+sw-11;for(const[k]of[...g.m].reverse()){svg+=`<circle cx="${ix}" cy="${YY+11}" r="6" fill="${cor[k]}" stroke="#111"/>`;ix-=15}
   const ex=g.m.filter(a=>a[0]=='c'||a[0]=='p').map(a=>a[1]);ex.forEach((e,i)=>svg+=`<text x="${X+7}" y="${YY+sh-7-(ex.length-1-i)*14}" class="ex" fill="${e.startsWith('Chefe')?cor.c:cor.p}">${e}</text>`);
   pos[s.id]={g,r};}
  for(const p of j.portas){const de=ids.has(p.de)?p.de:null,pa=ids.has(p.para)?p.para:null;const px=x+p.x*CW-4,py=Y+p.y*CH-4;ligs++;
   if(de&&pa&&!(pos[de]?.g.dest.includes(pa)||pos[pa]?.g.dest.includes(de)))falta.push(de+'-'+pa);
   const c=p.nota?'#ffb14a':'#f4ead2';const ax=p.lado=='v'?px:x+(p.x+.5)*CW-4,ay=p.lado=='v'?Y+(p.y+.5)*CH-4:py;
   svg+=p.lado=='v'?`<rect x="${ax-10}" y="${ay-7}" width="20" height="14" rx="4" fill="${c}"/>`:`<rect x="${ax-7}" y="${ay-10}" width="14" height="20" rx="4" fill="${c}"/>`;}
  const ey=o.ent?Y+(o.ent.y+.5)*CH-4:0,sy=o.sai?Y+(o.sai.y+.5)*CH-4:0;
  if(o.sai&&r!=L.at(-1))svg+=`<path d="M${x+o.sai.x*CW+6} ${sy}h${(w-o.sai.x+VAO)*CW-22}" class="lig" marker-end="url(#s)"/>`;
  else if(o.sai)svg+=`<path d="M${x+w*CW+6} ${sy}h40" class="lig" marker-end="url(#s)"/><text x="${x+w*CW+58}" y="${sy+5}" class="vai">${R[r+1][1]}</text>`;
  if(o.ent&&r==L[0])svg+=`<path d="M8 ${ey}h${MX-26}" class="lig" marker-end="url(#s)"/>`;
  x+=(w+VAO)*CW;W=Math.max(W,x+110);}
 y0+=(max-min)*CH+110;}
// toda porta do jogo tem volta?
const so=[];for(const[id,p]of Object.entries(pos))for(const d of new Set(p.g.dest))if(!pos[d])so.push(id+'->'+d+' fora do mapa');
console.log('salas',Object.keys(pos).length,'portas desenhadas',ligs,'no mapa e não no jogo:',falta.join(' ')||'nenhuma',so.join(' '),'tamanho',Math.round(W),Math.round(y0));
const leg=[['l','lanterna'],['j','Jizō'],['b','baú'],['c','chefe'],['p','poder novo']].map(([k,t],i)=>`<circle cx="${70+i*125}" cy="112" r="8" fill="${cor[k]}"/><text x="${84+i*125}" y="118" class="nm">${t}</text>`).join('')+`<rect x="700" y="105" width="20" height="14" rx="4" fill="#f4ead2"/><text x="728" y="118" class="nm">passagem</text><rect x="830" y="105" width="20" height="14" rx="4" fill="#ffb14a"/><text x="858" y="118" class="nm">passagem que pede poder, alavanca ou chave</text><rect x="1190" y="101" width="34" height="20" rx="4" fill="none" stroke="#ccc" stroke-dasharray="6 5"/><text x="1234" y="118" class="nm">sala secreta</text>`;
fs.writeFileSync(D+'mapa_geral.html',`<!DOCTYPE html><html lang="pt-BR"><meta charset="utf-8"><title>Mukuro Yami: mapa geral</title><style>body{margin:0;overflow:hidden;background:#14161c}text{font-family:'Segoe UI',sans-serif;fill:#eee}.t{font-size:38px;font-weight:700}.reg{font-size:24px;font-weight:700}.id{font-size:11px;fill:#cfcfcf}.nm{font-size:13.5px;font-weight:600}.ex{font-size:12px;font-weight:700}.vai{font-size:15px;font-weight:600}.lig{stroke:#f4ead2;stroke-width:5;fill:none}</style><svg xmlns="http://www.w3.org/2000/svg" width="${W}" height="${y0}"><defs><marker id="s" markerWidth="4" markerHeight="4" refX="2" refY="2" orient="auto"><path d="M0 0L4 2L0 4z" fill="#f4ead2"/></marker></defs><text x="60" y="62" class="t">Mukuro Yami: mapa geral</text>${leg}${svg}</svg></html>`);
fs.writeFileSync(process.argv[2]||'/dev/null',`${Math.ceil(W)},${Math.ceil(y0)}`);
