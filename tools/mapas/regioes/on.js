// Onomichi
const {espinho,nova,enxerta,mais,poeNo,tira,liga,C,sobe,agua,soma,cofre}=require('../motor.js');const E=-.5;
enxerta('ON1',42,{w:36,chao:[[36,10]],plats:[['sacada',3,6],['sacada',14,4],['sacada',26,6]],enf:[['cestos',12.5,10,1],['roupas',24,10,1]],
 inimigos:[['rato',8,10],['rato',13,10],['gancho',24,10],['arqueiro',18,4]]});
enxerta('ON5',22,{w:36,chao:[[36,10]],plats:[['toldo',3,7],['sacada',10,4],['toldo',20,6],['sacada',27,3]],enf:[['carroca',19,10,1]],
 inimigos:[['gancho',9,10],['rato',18,10],['rato',23,10],['lanceiroT',14,4]]});
liga('ON5','SaidaLeste','on12','Oeste');liga('ON7','SaidaOeste','on12','Leste');
nova({id:'ON12',aberta:1,nome:'Escadas do mercado',w:72,h:14,fundo:'on',chao:[[12,10],[13,8],[14,6],[15,8],[18,10]],inicio:[2,10],
 plats:[['sacada',12,4],['sacada',41,4],['toldo',52,5]],enf:[['cestos',6,10,1],['sinao',32,6,.9],['carroca',63,10,1]],
 inimigos:[['rato',18,8],['gancho',20,8],['rato',33,6],['veterano',47,8],['rato',60,10],['lanceiroT',16,4]],
 falas:[[4,'Cuidado com os ratos. Eles puxam a bolsa e correm.',3.5]],
 entradas:[['Oeste',2,10],['Leste',70,10]],portas:[C('SaidaOeste',.2,'on5','Leste'),C('SaidaLeste',71.8,'on7','Oeste')]});
mais('ON3',{inimigos:[['rato',22,10]]});
tira('ON6','BauPrata');
mais('ON6',{alto:3,plats:[['pranchas',89,2]],inimigos:[['rato',30,10],['gancho',76,10],['rato',55,10]],entradas:[['Telhado',91.5,2]],portas:[sobe('SaidaTelhado',91.5,2,'on11','Buraco',7)]});
nova(soma({id:'ON11',aberta:1,nome:'Telhados da ladeira',w:61,h:14,fundo:'on',chao:[[7,10],[5,99],[14,10],[6,99],[29,10]],inicio:[13.5,10],
 plats:[['pranchas',35,7],['pranchas',55,7]],enf:[['gato',4,10,1],['roupas',22,10,1]],inimigos:[['rato',24,10],['gancho',36,10]],
 falas:[[14,'Os gatos vigiam alguma coisa ali…',3]],
 entradas:[['Buraco',13.5,10]],muros:[['ParedeEsquerda',E,-40,20],['ParedeDireita',61.5,-40,20]],
 portas:[{n:'Queda',x:20,y:16,w:40,h:3,d:'on6',e:'Telhado'}]},cofre(41,10,'tabuas','ParedeTabuas','BauTelhado',['fragmento = "vida"'],['telhado',0])));
enxerta('ON7',44,{w:30,chao:[[7,10],[5,99],[8,9],[5,99],[5,10]],plats:[['lapides',5,7],['lapides',13,5]],objs:[agua('LagoN1',7,5,11.6),agua('LagoN2',20,5,11.6)],
 inimigos:[['fantasma',16,9],['gancho',27,10]]});
poeNo('ON9','BauCarpa',{prata:null,position:[45.6,10]});mais('ON9',{enf:[['cestos',45.6,10,1,0,1]]});
poeNo('ON10','BauOuro',{prata:null,fragmento:'"folego"',position:[45.4,10]});mais('ON10',{enf:[['tumulos',45.2,10,1,0,1]],inimigos:[['fantasma',34,10]]});
// espinhos (coordenadas da sala pronta)
mais('ON1',{objs:[espinho(60,10,3,'madeira')]});
mais('ON5',{objs:[espinho(35,10,3,'madeira')]});
mais('ON12',{objs:[espinho(55,10,3,'madeira')]});
