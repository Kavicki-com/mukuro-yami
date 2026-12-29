// Gera godot/sistema/cenas_de_som.gd a partir das opções da página (docs/sons/escolha) e das marcações do Jorge (29/12/2026).
// Regra dele: "esse" = só aquele; "remover" = todos menos aquele; sem marca = ficam todos, alternando.
const fs=require('fs'),path=require('path'),R=path.join(__dirname,'..');
const {CENAS}=new Function(fs.readFileSync(R+'/docs/sons/escolha/banco.js','utf8')+'\n'+fs.readFileSync(R+'/docs/sons/escolha/cenas.js','utf8')+'\nreturn {CENAS}')();
const SO={bambu:'B',barril:'A',buda:'A',ch_dash:'C',ch_onda:'B',ch_raio:'B',ch_some:'C',chama:'A',en_cai:'B',esq:'C',garra:'B',moeda:'B',moedac:'C',onigiri:'C',paredeq:'B',porta:'C',portao:'B',rezar:'C',tabua1:'C',tabua2:'C',transf:'B',ui_abre:'B',ui_compra:'B',ui_fala:'B',ui_nao:'B',ui_ok:'B',ui_vira:'B',wa_yari:'A'};
const MENOS={ac_mad:'A',agarrado:'C',alav:'C',apanha:'A',aparar:'A',en_flecha:'A',en_forte:'B',morre:'C',w_yumi:'C',wa_yumi:'A'};
const MUDO=['agacha'];
const FALTA=['amuleto','cura','ferreiro','pulo2','veu','w_yari'];   // "nenhum serve": fica o atual até ter som novo
const MAIS={bambu:'|kSlice,kSlice2 .5 1.15'};                        // recado dele: "esse + corte"
const L='ABCDEFGHIJ',num=x=>String(+x).includes('.')?String(+x):(+x)+'.0';
let out='extends RefCounted\n## Sons de cada momento do jogo, escolhidos pelo Jorge. Gerado por tools/sons_escolhidos.js: não editar aqui.\n## cena: [opções]; opção: [camadas]; camada: [[sons sorteados], volume, afinação, atraso em s, corte de agudos em Hz (0 = sem)]\n\nconst CENAS := {\n';
let n=0;
for(const [g,l] of CENAS){out+='\t# '+g+'\n';for(const [id,nome,,ops] of l){
  let v=ops.map((o,i)=>[L[i],o[1]+(MAIS[id]&&SO[id]===L[i]?MAIS[id]:'')]);
  if(SO[id])v=v.filter(o=>o[0]===SO[id]);else if(MENOS[id])v=v.filter(o=>o[0]!==MENOS[id]);else if(MUDO.includes(id))v=[];else if(FALTA.includes(id))v=v.slice(0,1);
  if(!v.length&&!MUDO.includes(id))throw Error(id);
  out+='\t"'+id+'": ['+v.map(o=>'['+o[1].split('|').map(c=>{const [s,vol,af,at,lp]=c.split(' ');return '['+JSON.stringify(s.split(','))+', '+[num(vol),num(af||1),num((at||0)/1000),num(lp||0)].join(', ')+']'}).join(', ')+']').join(', ')+'],   # '+nome+'\n';n++;}}
fs.writeFileSync(R+'/godot/sistema/cenas_de_som.gd',out+'}\n');console.log(n+' cenas');
