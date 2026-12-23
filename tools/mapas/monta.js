// Monta as salas ampliadas e grava em godot/salas. Uso, na raiz do projeto: node tools/mapas/monta.js
const M=require('./motor.js'),fs=require('fs');const rs=process.argv.slice(2);
for(const r of rs.length?rs:['ky','bb','vi','ch','po','os','ko','on','iw','mi','fu'])require('./regioes/'+r+'.js');
const g=M.grava();console.log(g.salas,'salas gravadas; novas:',g.novas.map(n=>n[0]).join(' '));
if(!rs.length){let m=fs.readFileSync('godot/sistema/mapa.gd','utf8'),a=fs.readFileSync('godot/interface/menu_areas.gd','utf8');
 for(const[id,nome]of g.novas){if(!m.includes(`"${id}"`))m=m.replace(/^(const SALAS := \[.*)\]/m,`$1, "${id}"]`);if(!a.includes(`"${id}"`))a=a.replace(/("(\w\w)\d+": "[^"]*",?)(?=\s*(?:"(?!\2)|\}))/g,(t,l,r)=>r==id.slice(0,2)?l.replace(/,?$/,`, "${id}": "${nome}",`):t)}
 fs.writeFileSync('godot/sistema/mapa.gd',m);fs.writeFileSync('godot/interface/menu_areas.gd',a)}
