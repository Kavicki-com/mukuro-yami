// Ponte da névoa
const {espinho,nova,enxerta,mais,poeNo,tira,liga,C,sobe,agua,soma}=require('../motor.js');const E=-.5;
const nev=(w,h,d,y=-3)=>['nevoa','Nevoa',-3,y,[`tamanho = Vector2(${(w+6)*64}, ${h*64+200})`,`densa = ${d}`]];
enxerta('PO1',29,{w:30,chao:[[30,99]],plats:[['viga',0,9],['viga',11,9],['corda',22,9],['prancha',5,6],['prancha',14,4],['prancha',22,6]],
 inimigos:[['lanceiro',7,9],['fantasma',15,9],['lanceiroT',16.5,4],['lanceiro',26,9]]});
mais('PO2',{inimigos:[['lanceiro',57,9]]});
enxerta('PO4',56,{w:30,chao:[[9,10],[4,99],[8,9],[4,99],[5,10]],plats:[['pedra',4,7],['pedra',11,5],['pedra',19,6]],
 objs:[agua('RioN1',9,4),agua('RioN2',21,4)],inimigos:[['fantasma',17,9],['lanceiro',27,10],['fantasma',5,10]]});
liga('PO4','SaidaLeste','po9','Oeste');liga('PO5','SaidaOeste','po9','Leste');
nova({id:'PO9',aberta:1,nome:'Vau dos juncos',w:71,h:14,fundo:'po',chao:[[13,10],[6,99],[12,9],[5,99],[10,8],[6,99],[19,10]],inicio:[2,10],
 plats:[['pier',14,9],['pedra',21,5],['pedra',29,4],['pedra',38,4],['pier',47,8]],
 enf:[['junco',6,10,1],['bote',26,9,1],['junco',43,8,.9],['poste',56,10,1]],objs:[agua('Rio1',13,6),agua('Rio2',31,5),agua('Rio3',46,6),nev(71,14,.5)],
 inimigos:[['lanceiro',24,9],['fantasma',30,8],['lanceiro',41,8],['capanga',60,10],['samurai',65,10],['lanceiroT',31.5,4]],
 falas:[[5,'Fica pertinho de mim. Não dá para ver a outra margem.',3.5]],
 entradas:[['Oeste',2,10],['Leste',69,10]],portas:[C('SaidaOeste',.2,'po4','Leste'),C('SaidaLeste',70.8,'po5','Oeste')]});
mais('PO5',{inimigos:[['lanceiro',21,9,2],['lanceiro',31,9,2]]});
tira('PO6','BauPier');
mais('PO6',{alto:3,plats:[['solta',27,2]],inimigos:[['fantasma',63,10]],entradas:[['Andaime',29.5,2]],portas:[sobe('SaidaAndaime',29.5,2,'po8','Buraco',7)]});
nova({id:'PO8',aberta:1,nome:'Andaimes da ponte',w:56,h:14,fundo:'po',chao:[[56,99]],inicio:[13,9],
 plats:[['prancha',0,10],['prancha',11,9],['solta',20,8],['prancha',28,8],['solta',37,6],['prancha',45,7],['solta',51,7]],
 enf:[['rede',3,10,1],['rede',52.6,7,1,0,1]],objs:[nev(56,14,.4),['bau','BauAndaime',53,7,['fragmento = "vida"']]],
 inimigos:[['fantasma',24,7],['lanceiroT',32,8],['lanceiro',47.5,7]],falas:[[13.5,'Não olha para baixo…',2.5]],
 entradas:[['Buraco',13,9]],muros:[['ParedeEsquerda',E,-40,20],['ParedeDireita',56.5,-40,20]],
 portas:[{n:'Queda',x:28,y:16,w:60,h:3,d:'po6',e:'Andaime'}]});
poeNo('PO7','BauEma',{prata:null,position:[45.5,-1]});mais('PO7',{enf:[['rede',45.4,-1,1,0,1]]});
// espinhos (coordenadas da sala pronta)
mais('PO9',{objs:[espinho(54,10,3,'madeira')]});
// em cima da pedra alta, no meio da névoa
mais('PO9',{objs:[['bau','BauPedra',40,4,['amuleto = "sakura"']]]});
