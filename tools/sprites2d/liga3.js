// põe os números de lote3_dados/l3_*.json em mukuro.gd e hotaru.gd: node liga3.js mukuro|hotaru
const fs=require('fs'),R=__dirname+'/../../',q=process.argv[2],f=R+`godot/personagens/${q}.gd`;let s=fs.readFileSync(f,'utf8');
for(const j of fs.readdirSync(__dirname+'/lote3_dados').filter(j=>j.endsWith('.json')&&(j.startsWith('l3_NH')==(q=='hotaru')))){
 const D=JSON.parse(fs.readFileSync(__dirname+'/lote3_dados/'+j)),p=j.slice(3,-5),ks=Object.keys(D);
 const l=a=>'\t'+a.map(k=>`"${k}": [${D[k].join(', ')}]`).join(', ')+',\n';
 const novo=l(ks.slice(0,4))+l(ks.slice(4));
 const re=new RegExp(`"${p}\\d": \\[[^\\]]*\\],? ?`,'g');let i=s.search(re);if(i<0)throw p;
 i=s.lastIndexOf('\n',i)+1; let ini=s.slice(0,i),fim=s.slice(i).replace(re,'').replace(/^\t+\n/gm,''); s=ini+novo+fim;
}
fs.writeFileSync(f,s);
