// Confere as salas gravadas: portas com destino e volta, baús e saídas alcançáveis com o pulo simples, inimigos com chão.
// node tools/mapas/confere.js [regiões]
const fs=require('fs'),M=require('./motor.js');const D=(process.env.RAIZ||'')+'godot/salas/';const rs=process.argv.slice(2);
const ids=fs.readdirSync(D).filter(f=>/^[a-z]{2}\d+\.tscn$/.test(f)).map(f=>f.slice(0,-5)).filter(i=>!rs.length||rs.includes(i.slice(0,2)));
const abre=id=>fs.readFileSync(D+id+'.tscn','utf8').replace(/\r/g,'').split(/\n(?=\[)/);const pr=(x,k)=>(x.match(new RegExp('^'+k+' = "?([^"\\n]*)','m'))||[])[1];
const lista=fs.readFileSync('godot/sistema/mapa.gd','utf8');let ruins=0;const R=(...a)=>{ruins++;console.log('RUIM',...a)};
for(const id of ids){const b=abre(id);const P=M.cel(b.find(x=>M.cab(x).n=='Pecas'));const {w,h,t}=M.larg(P);if(!lista.includes(`"${id}"`))R(id,'fora de Mapa.SALAS');
 const so=(x,y)=>{if(x<0||x>=w)return false;const c=P.get(x+','+y);if(!c)return false;if(c[0]==2)return true;return c[0]==0&&!(c[2]==0||(c[2]==6&&c[1]<=10)||(c[2]==8&&c[1]>=12&&c[1]<=13&&0))};
 const no=[];const I=new Map();const add=(x,y)=>{const k=x+','+y;if(!I.has(k)){I.set(k,no.length);no.push([x,y])}};
 for(let x=0;x<w;x++)for(let y=t;y<h;y++){const c=P.get(x+','+y);if(so(x,y)&&!so(x,y-1))add(x,y);if(c&&c[0]==1&&[1,4,8].includes(c[2]%12)&&!(y==t&&x==0)&&!(x==w-1&&y==h-1&&c[1]==1&&c[2]==2))add(x,y)}
 for(const x of b)if(/ExtResource\("cai"\)/.test(x)){const p=M.pos(x);const r=Math.round((p[1]-10)/64);for(let i=-3;i<3;i++)add(Math.floor(p[0]/64)+i,r)}
 const col={};no.forEach(([x,y],i)=>(col[x]??=[]).push([y,i]));const livre=(x,a,z)=>{for(let y=a;y<z;y++)if(so(x,y))return false;return true};
 const viz=(i)=>{const[x,y]=no[i],r=[];for(let x2=x-7;x2<=x+7;x2++)for(const[y2,j]of col[x2]||[]){if(i==j)continue;const s=y-y2,d=Math.abs(x2-x);if(s>5||(s==5&&d>4)||(s==4&&d>6)||d>(s>0?6:7))continue;const a=Math.min(y,y2);if(!livre(x,a-4,y)||!livre(x2,a-4,y2))continue;let ok=1;for(let q=Math.min(x,x2);q<=Math.max(x,x2);q++)if(!livre(q,a-4,a)){ok=0;break}if(ok)r.push(j)}return r};
 const acha=(px,py)=>{const x=Math.floor(px/64),r=(py-10)/64;let m=-1,q=9;for(let k=x-1;k<=x+1;k++)for(const[y,i]of col[k]||[])if(Math.abs(y-r)+Math.abs(k-x)*.3<q){q=Math.abs(y-r)+Math.abs(k-x)*.3;m=i}return q<=1.4?m:-1};
 const pts=[],E={};for(const x of b){const c=M.cab(x),p=M.pos(x);if(!c.n||!p)continue;if(c.p=='Entradas'){const i=acha(...p);E[c.n]=1;if(i<0)R(id,'entrada no ar',c.n);else pts.push(['E',c.n,i])}
  else if(/ExtResource\("bau"\)/.test(x)||/ExtResource\("alavanca"\)/.test(x)||/ExtResource\("lanterna"\)/.test(x)){const i=acha(...p);if(i<0)R(id,'sem chão',c.n);else pts.push(['B',c.n,i]);if(/^prata = /m.test(x))R(id,'baú com prata',c.n)}
  else if(/ExtResource\("espinho"\)/.test(x)){const l=+pr(x,'largura');for(let q=20;q<l;q+=40)if(acha(p[0]+q,p[1])<0||Math.abs(no[acha(p[0]+q,p[1])][1]-(p[1]-10)/64)>.1){R(id,'espinho fora do chão',c.n,q/64);break}
   for(const y of b){const e=M.cab(y),z=M.pos(y);if(z&&e.n&&(e.p=='Entradas'||/ExtResource\("(inimigo|bau|alavanca|lanterna|jizo)"\)/.test(y))&&Math.abs(z[1]-p[1])<70&&z[0]>p[0]-(e.p=='Entradas'?300:60)&&z[0]<p[0]+l+(e.p=='Entradas'?300:60))R(id,c.n,'perto demais de',e.n)}}
  else if(/ExtResource\("inimigo"\)/.test(c.l)){const tp=pr(x,'tipo');if(acha(...p)<0&&!['fantasma','monge'].includes(tp))R(id,'inimigo no ar',c.n,(p[0]/64).toFixed(1),((p[1]-10)/64).toFixed(1))}
  else if(/^destino = /m.test(x)){const d=pr(x,'destino'),e=pr(x,'entrada');if(!fs.existsSync(D+d+'.tscn')){R(id,'destino não existe',d);continue}const o=abre(d);if(!o.some(y=>M.cab(y).p=='Entradas'&&M.cab(y).n==e))R(id,c.n,'entrada não existe',d,e);
   if(!o.some(y=>pr(y,'destino')==id)&&!/^Queda/.test(c.n))console.log('sem volta direta:',id,'→',d)}}
 const com=new Map();for(const[t0,n,i]of pts)if(t0=='E'){const v=new Set([i]),f=[i];while(f.length){for(const j of viz(f.pop()))if(!v.has(j)){v.add(j);f.push(j)}}com.set(n,v)}
 const f=[];for(const[n,v]of com)for(const[t1,m,j]of pts)if(m!=n&&!v.has(j))f.push(n+'✗'+m);if(f.length)console.log(id,'não alcança:',f.join(' '));
}
console.log(ids.length,'salas,',ruins,'ruins');
