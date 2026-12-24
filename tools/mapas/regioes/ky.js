// Estrada de Kyoto: desenho aprovado em docs/mapa_novo/kyoto_ampliada_plataformas.png
const {tapa,espinho,nova,enxerta,mais,poeNo,liga,C,sobe}=require('../motor.js');const E=-.5;
nova({id:'KY2',refaz:1,nome:'Estrada de pinheiros',w:96,h:27,base:23,fundo:'estrada',chao:[[20,23],[12,21],[13,23],[4,25],[13,23],[12,21],[22,23]],inicio:[2,23],
 plats:[['raiz',24,17],['raiz',32,14],['raiz',40,13],['raiz',50,11],['raiz',59,13],['raiz',66,17],['raiz',69,10],['raiz',79,14],['raiz',88,18],['raiz',43,8],['raiz',35,5]],
 enf:[['pinheiro',6,23,1.7],['moita',12,23,.8],['bordo',29,21,1.4],['pinheiro',56,23,1.6,1],['pinheiro',74,21,1.5],['moita',85,23,.7],['placa',93,23,.5],['moita',36.6,5,.75,0,1]],
 objs:[['bau','BauGalho',36.6,5,['fragmento = "vida"']]],
 inimigos:[['capanga',27,21],['capanga',53.5,23],['capanga',58,23],['capanga',81,23],['capanga',87,23],['capanga',81.5,14]],
 falas:[[10,'Um mascarado! Ele consegue me ver…',3.5],[22,'Dá para ir pelos galhos também.',3]],
 entradas:[['Oeste',2,23],['Leste',94,23]],portas:[C('SaidaOeste',.2,'ky1','Leste',5,44),C('SaidaLeste',95.8,'ky3','Oeste',5,44)]});
nova({id:'KY4',refaz:1,nome:'Ponte do riacho',w:73,h:27,base:23,fundo:'ponte',chao:[[58,23],[15,10]],inicio:[2,10],
 blocos:[[0,10,13,6,0,1],[30,10,12,5,1,1]],
 plats:[['quebrada',16,9],['quebrada',24,9],['quebrada',45,9],['quebrada',52,8],['quebrada',18,19],['quebrada',24,15],['quebrada',17,13],['quebrada',50,19],['quebrada',44,15],['quebrada',51,12]],
 enf:[['pinheiro',5,10,1.4],['moita',33,10,.7],['pinheiro',69,10,1.5,1],['moita',10,23,.8],['moita',47,23,.8,1]],
 objs:[['jizo','Jizo',36,23,['escrito = "Para os pequenos da estrada de Kyoto."']]],
 inimigos:[['fantasma',22.5,8],['fantasma',50.5,7],['capanga',36,10],['capanga',63,10],['capanga',67,10]],
 falas:[[7,'A ponte quebrou no meio…',3]],
 entradas:[['Oeste',2,10],['Leste',71,10],['Gruta',2,23]],
 portas:[C('SaidaOeste',.2,'ky3','Leste',-10,42),C('SaidaLeste',72.8,'ky9','Oeste',-10,42),C('SaidaGruta',.2,'ky8','Leste',19.8,8)]});
nova({id:'KY8',nome:'Gruta do riacho',w:48,h:14,fundo:'cemiterio',chao:[[9,8],[12,12],[8,10],[8,12],[11,10]],inicio:[46,10],
 blocos:[[0,-3,8,6,0,0],[8,-3,40,4,0,0]],
 plats:[['raiz',14,8],['raiz',30,8]],enf:[['ema',40,10,.45]],
 objs:[['parede','ParedeRachada',7,8],['bau','BauGrutaRiacho',3.6,8,['fragmento = "vida"']]],
 inimigos:[['fantasma',33,12],['fantasma',25,10],['fantasma',13,12]],
 falas:[[43,'Está frio aqui. Tem alguém chorando lá no fundo?',3.5]],
 entradas:[['Leste',46,10]],muros:[['ParedeEsquerda',E,-10,20]],portas:[C('SaidaLeste',47.8,'ky4','Gruta')]});
nova({id:'KY9',nome:'Rua das casas',w:48,h:14,alto:3,fundo:'vila',chao:[[48,10]],inicio:[2,10],
 plats:[['telhado',5,6],['telhado',13,3],['telhado',22,6],['telhado',30,3],['telhado',38,6]],enf:[['bordo',19.5,10,1.3],['moita',45,10,.7]],
 inimigos:[['capanga',11.5,10],['capanga',24,10],['capanga',36,10],['capanga',15.5,3],['capanga',32.5,3]],
 falas:[[4,'As casas estão fechadas. Tem gente nos telhados…',3.5]],
 entradas:[['Oeste',2,10],['Leste',46,10]],portas:[C('SaidaOeste',.2,'ky4','Leste'),C('SaidaLeste',47.8,'ky5','Oeste')]});
nova({id:'KY10',nome:'Clareira dos condenados',w:48,h:14,fundo:'cemiterio',chao:[[13,10],[5,99],[19,10],[11,8]],inicio:[20,10],
 plats:[['raiz',20,6],['raiz',29,6]],enf:[['seca',5,10,1.4],['seca',27.5,10,1.5,1],['moita',44.6,8,.7]],
 luta:'luta_ky10',recado:'A clareira ficou em silêncio.',inimigos:[['samurai',30.5,10],['fantasma',34,10],['samurai',40.5,8]],
 objs:[['bau','BauClareira',45.5,8,['vida = 25','recado = "Água da clareira\\nVida máxima +25"']]],
 falas:[[20.5,'Eles estavam esperando… São fortes!',3]],
 entradas:[['Buraco',20,10]],muros:[['ParedeEsquerda',E,-40,20],['ParedeDireita',48.5,-40,20]],
 portas:[{n:'Queda',x:15.5,y:16,w:5,h:3,d:'ky6',e:'Clareira'}]});
enxerta('KY5',31,{w:24,chao:[[24,10]],plats:[['telhado',3,6],['telhado',12,6]],inimigos:[['capanga',6,10],['capanga',10,10,2],['capanga',20,10,2]]});
poeNo('KY5','Samurai3',{leva:2});liga('KY5','SaidaOeste','ky9','Leste');
enxerta('KY6',30,{w:72,alto:3,chao:[[11,10],[12,12],[13,10],[12,7],[24,10]],
 plats:[['raiz',14,8],['raiz',40,3]],enf:[['seca',28,10,1.3],['moita',56,10,.8],['seca',62,10,1.4,1]],
 inimigos:[['fantasma',17,12],['capanga',30,10],['fantasma',54,10],['capanga',64,10]],
 entradas:[['Clareira',42.5,3]],portas:[sobe('SaidaClareira',42.5,3,'ky10','Buraco',7)]});
poeNo('KY6','BauGruta',{prata:null,fragmento:'"folego"'});
poeNo('KY3','BauOmamori',{prata:null});mais('KY3',{enf:[['moita',3.5,8,.75,0,1]]});
poeNo('KY7','BauMagatama',{prata:null,position:[45,10]});mais('KY7',{enf:[['moita',45,10,.85,0,1]]});
// espinhos (coordenadas da sala pronta)
mais('KY2',{objs:[espinho(35,23,3,'madeira')]});
mais('KY2',{objs:[espinho(69,21,3,'madeira')]});
mais('KY6',{objs:[espinho(49,12,3,'madeira')]});
mais('KY6',{objs:[espinho(88,10,3,'madeira')]});
mais('KY8',{objs:[espinho(30,12,2,'madeira')]});
// a terra tapa o canto do baú até a parede rachada quebrar
tapa('KY8',0,3,8,5,'ParedeRachada','BauGrutaRiacho');
