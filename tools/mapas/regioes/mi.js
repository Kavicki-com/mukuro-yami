// Miyajima
const {espinho,nova,enxerta,mais,poeNo,tira,liga,C,sobe,agua,soma,cofre}=require('../motor.js');const E=-.5;const mar=(n,x,w,e=1)=>agua(n,x,w,11.6,[`esforco = ${e}.0`]);
enxerta('MI1',40,{w:36,chao:[[9,10],[6,99],[8,9],[6,99],[7,10]],plats:[['pier',4,7],['pier',11,5],['pier',20,6]],objs:[mar('MarN1',9,6),mar('MarN2',23,6)],
 inimigos:[['lanceiro',18,9],['sombra',32,10],['capanga',5,10],['lanceiroT',22,6]]});
enxerta('MI3',67,{w:36,chao:[[36,10]],plats:[['telhado',4,6],['telhado',15,3],['telhado',26,6]],enf:[['mitoro',13.5,10,1],['micorrimao',24.5,10,1]],
 inimigos:[['naginata',9,10],['sombra',20,10],['lanceiro',31,10],['monge',19,3]]});
liga('MI4','SaidaLeste','mi10','Oeste');liga('MI5','SaidaOeste','mi10','Leste');
nova({id:'MI10',aberta:1,nome:'Praia dos lampiões',w:71,h:14,fundo:'mitor',chao:[[13,10],[6,99],[12,9],[5,99],[10,8],[6,99],[19,10]],inicio:[2,10],
 plats:[['pier',13,8],['recife',22,5],['pier',30,4],['pier',38,4],['pier',47,7]],enf:[['mitoro',6,10,1],['mitoro',28,9,1],['mitoro',56,10,1],['mirocha',66,10,1]],
 objs:[mar('Mar1',13,6),mar('Mar2',31,5),mar('Mar3',46,6)],
 inimigos:[['sombra',25,9],['lanceiro',41,8],['naginata',59,10],['sombra',64,10],['fantasma',30,8],['monge',40.5,4]],
 falas:[[5,'Os lampiões ainda estão acesos. Alguém passou por aqui.',3.5]],
 entradas:[['Oeste',2,10],['Leste',69,10]],portas:[C('SaidaOeste',.2,'mi4','Leste'),C('SaidaLeste',70.8,'mi5','Oeste')]});
enxerta('MI5',65,{w:30,chao:[[9,10],[4,99],[8,9],[4,99],[5,10]],plats:[['pier',4,7],['pier',11,5]],objs:[mar('MarN1',9,4),mar('MarN2',21,4)],inimigos:[['fantasma',17,9],['monge',13.5,5],['sombra',5,10]]});
mais('MI6',{inimigos:[['sombra',15,10,2],['naginata',24,10,2]]});
tira('MI7','BauPrata');
mais('MI7',{alto:3,plats:[['pier',66,2]],inimigos:[['sombra',52,10],['monge',29,8],['lanceiro',72,10]],entradas:[['Copa',68.5,2]],portas:[sobe('SaidaCopa',68.5,2,'mi9','Buraco',7)]});
nova(soma({id:'MI9',aberta:1,nome:'Altar do bosque',w:61,h:14,fundo:'mibos',chao:[[7,10],[5,99],[14,10],[6,99],[29,10]],inicio:[13.5,10],
 plats:[['pier',35,7],['pier',55,7]],enf:[['miplacas',4,10,1],['mitoro',24,10,1]],inimigos:[['sombra',20,10],['monge',36,7]],
 falas:[[14,'Um altar no alto do bosque. Os veados não chegam aqui.',3]],
 entradas:[['Buraco',13.5,10]],muros:[['ParedeEsquerda',E,-40,20],['ParedeDireita',61.5,-40,20]],
 portas:[{n:'Queda',x:20,y:16,w:40,h:3,d:'mi7',e:'Copa'}]},cofre(41,10,'tabuas','ParedeTabuas','BauAltar',['fragmento = "folego"'],['telhado',0],['telhado',8,3])));
poeNo('MI8','BauVida',{prata:null,position:[2.6,10]});mais('MI8',{enf:[['micorrimao',2.8,10,1,0,1]]});
// espinhos (coordenadas da sala pronta)
mais('MI3',{objs:[espinho(80,10,3,'madeira')]});
mais('MI7',{objs:[espinho(43,10,3,'madeira')]});
