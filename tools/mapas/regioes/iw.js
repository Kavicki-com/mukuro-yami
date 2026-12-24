// Iwakuni
const {espinho,nova,enxerta,mais,poeNo,liga,C,agua}=require('../motor.js');const chu=(f=.5)=>['chuva','Chuva',0,0,[`forca = ${f}`]];
enxerta('IW1',42,{w:36,chao:[[13,10],[6,99],[17,10]],plats:[['torre',4,7],['torre',11,4],['torre',19,4],['torre',27,7]],enf:[['iwjunco',2,10,1],['iwguarda',24,10,1]],
 objs:[agua('RioN',13,6,11.6)],inimigos:[['discipulo',7,10],['samurai',26,10],['discipulo',31,10],['arqueiro',21.5,4]]});
mais('IW3',{inimigos:[['discipulo',38,9],['samurai',59,9],['lanceiro',79,9]]});
enxerta('IW4',84,{w:36,chao:[[9,10],[6,99],[8,10],[6,99],[7,10]],plats:[['pedra',9,7],['pedra',22,7]],objs:[agua('RioN1',9,6,11.6),agua('RioN2',23,6,11.6)],
 inimigos:[['fantasma',18,10],['naginata',33,10],['fantasma',5,10]]});
liga('IW5','SaidaTopo','iw10','Oeste');liga('IW6','SaidaOeste','iw10','Leste');mais('IW5',{inimigos:[['discipulo',12,37]]});
nova({id:'IW10',aberta:1,nome:'Trilha do mirante',w:71,h:14,fundo:'iw',chao:[[17,8],[14,10],[14,7],[14,10],[12,8]],inicio:[2,8],
 plats:[['laje',18,6],['torre',28,4],['laje',46,6]],enf:[['iwposte',6,8,1],['iwguarda',38,7,1],['iwposte',66,8,1]],objs:[chu()],
 inimigos:[['samurai',12,8],['discipulo',24,10],['discipulo',38,7],['naginata',52,10],['arqueiro',22,6],['lanceiroT',50,6]],
 falas:[[4,'Dá para ver a ponte inteira daqui.',3]],
 entradas:[['Oeste',2,8],['Leste',69,8]],portas:[C('SaidaOeste',.2,'iw5','Topo'),C('SaidaLeste',70.8,'iw6','Oeste')]});
enxerta('IW6',10,{w:36,chao:[[36,10]],plats:[['laje',5,6],['torre',16,4],['laje',24,6]],enf:[['iwtenda',3,10,1],['iwtreino',22,10,1],['iwtenda',33,10,1]],
 inimigos:[['discipulo',9,10],['lanceiro',16,10],['discipulo',24,10],['lanceiroT',18.5,4]]});
poeNo('IW8','BauPente',{prata:null,position:[46.4,10]});mais('IW8',{enf:[['iwguarda',46,10,1,0,1]]});
poeNo('IW9','BauAljava',{prata:null,aljava:null,recado:null,amuleto:'"lua"',position:[2.6,10]});mais('IW9',{enf:[['iwjunco',2.6,10,1.1,0,1]]});
// espinhos (coordenadas da sala pronta)
mais('IW10',{objs:[espinho(27,10,3,'madeira')]});
mais('IW10',{objs:[espinho(47,10,3,'madeira')]});
mais('IW6',{objs:[espinho(30,10,3,'madeira')]});
