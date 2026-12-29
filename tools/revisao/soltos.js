// blocos maciços que não tocam o chão da sala (grupos de células ligadas), com o fundo da sala
const fs=require('fs');process.chdir('C:/Users/aluga.com/Documents/mukuro-yami');
let v=fs.readFileSync('tools/mapas/verifica.js','utf8').replace(/\r\n/g,'\n');v=v.slice(0,v.indexOf('// ---------- física'));
const m={exports:{}};new Function('require','module','process','__dirname',v+';module.exports=S')(require('module').createRequire('C:/Users/aluga.com/Documents/mukuro-yami/tools/mapas/verifica.js'),m,{...process,env:{},argv:['','']},'C:/Users/aluga.com/Documents/mukuro-yami/tools/mapas');
const S=m.exports;for(const id of Object.keys(S).sort((a,b)=>a.slice(0,2).localeCompare(b.slice(0,2))||a.slice(2)-b.slice(2))){if(!/^(ky|bb|vi|ch|po|os|ko|on)/.test(id))continue;const s=S[id],vis=new Set(),o=[];
 for(const k of s.sol.keys()){if(vis.has(k))continue;const f=[k];vis.add(k);let a=1e9,b=-1e9,c=1e9,d=-1e9;while(f.length){const[x,y]=f.pop().split(',').map(Number);a=Math.min(a,x);b=Math.max(b,x);c=Math.min(c,y);d=Math.max(d,y);for(const[i,j]of[[1,0],[-1,0],[0,1],[0,-1]]){const q=(x+i)+','+(y+j);if(s.sol.has(q)&&!vis.has(q)){vis.add(q);f.push(q)}}}
  if(d<s.h-1)o.push(`${a}-${b}@${c}-${d}${a<=0||b>=s.w-1?' (borda)':''}`)}
 if(!o.length)continue;const fu=(fs.readFileSync('godot/salas/'+id+'.tscn','utf8').match(/cenario\/([a-z_0-9]+)\.(webp|png|jpg)/)||[])[1];console.log(id,s.w+'x'+s.h,'['+fu+']',o.join('  '))}
