// Bambuzal: três andares de floresta, raízes, chão e copas. BB7 (santuário da raposa) fica como estava.
const {sob,refaz,espinho,C,sobe,cai}=require('../remonta.js');const e=(x,r,w)=>espinho(x,r,w,'bambu');
// cortar o primeiro bambu faz a ponte; quem não corta vai pelo fundo, com estacas
refaz('BB1',{w:96,h:27,base:23,fundo:'bambuzal',chao:[[16,23],[12,21],[14,25],[14,21],[7,23],[15,19],[7,24],[11,22]],inicio:[2,23],
 plats:[['bambu',46,17],['passarela',51,14],['passarela',61,12],['passarela',71,10],['bambu',80,13]],
 enf:[['bambuzao',5,23,1],['samambaia',12,23,.9],['bambuzinho',20,21,1],['samambaia',44,21,.9,1],['bambuzao',54,21,1.1],['bambuzinho',67,19,1],['bambuzao',88,22,1],['feixe',59.5,23,.8]],
 objs:[['ponte_bambu','PonteDeBambu',28,21,['largura = 896.0','bambu = NodePath("../Bambu1")']],e(30,25,4),e(37,25,3),e(80,24,3)],
 onde:{Bambu1:[26,21],Bambu2:[90,22]},
 inimigos:[['capanga',20,21],['capanga',47,21],['lanceiro',52,21],['lanceiro',70,19],['capanga',75,19],['arqueiro',64,12],['capanga',87,22]],
 entradas:[['Oeste',2,23],['Leste',94,22]],portas:[C('SaidaOeste',.2,'ky5','Leste'),C('SaidaLeste',95.8,'bb9','Oeste')]});
// entra no andar do meio, sai no de cima; caiu, os lanceiros esperam nas raízes
refaz('BB9',{w:72,h:41,base:37,fundo:'bambuzal',chao:[[14,23],[20,37],[8,35],[30,37]],inicio:[2,23],
 blocos:[[20,23,18,5,1,1],[46,22,14,5,1,1],[56,9,16,5,1,0]],
 plats:[['bambu',15,34],['bambu',16,30],['bambu',15,26],['bambu',47,34],['bambu',40,31],['bambu',41,27],['bambu',41,18],['passarela',49,17],['bambu',51,13]],
 enf:[['bambuzao',5,23,1.1],['bambuzinho',26,23,1],['samambaia',34,23,.9],['bambuzao',52,22,1],['bambuzinho',66,9,1],['bambuzao',30,37,1],['samambaia',57,37,1],['bambuzao',67,37,1.1],['feixe',27,37,.8]],
 objs:[...[22,29,36].map((x,i)=>sob('Escora'+(i+1),x,28,i>1?35:37,'bambu')),...[47.5,58.5].map((x,i)=>sob('Escora'+(i+4),x,27,37,'bambu')),e(20,37,4),e(45,37,5)],
 inimigos:[['capanga',30,23],['arqueiro',53,22],['lanceiro',37,35],['lanceiro',56,37],['capanga',63,37],['lanceiro',64,9]],
 entradas:[['Oeste',2,23],['Leste',70,9]],muros:[['ParedeDireita',72.5,14,41]],
 portas:[C('SaidaOeste',.2,'bb1','Leste',11,26),C('SaidaLeste',71.8,'bb2','Oeste',-6,34)]});
// a lanterna no meio: copas em cima, poço embaixo, o santuário trancado à vista
refaz('BB2',{w:48,h:41,base:23,fundo:'bambuzal',gruta:[[22,28,26,9]],chao:[[22,23],[26,37]],inicio:[2,23],
 blocos:[[22,23,8,5,0,1],[36,23,12,5,1,0],[0,8,10,3,0,1],[35,10,13,3,1,0]],
 plats:[['bambu',30,10],['bambu',12,11],['passarela',23,12],['passarela',14,15],['passarela',6,19],['bambu',32,33],['bambu',31,30],['bambu',33,26]],
 enf:[['bambuzao',3,23,1],['raposa',4.8,8,.8],['bambuzinho',28,23,1],['samambaia',44,23,.9],['bambuzao',40.5,10,.9],['samambaia',37,37,.8]],
 objs:[e(25,37,3)],onde:{Lanterna:[17,23],Cartografo:[9.4,23],PortaoCopas:[45,10],PortaoRaposa:[3.4,8]},
 inimigos:[['lanceiro',41,37]],
 entradas:[['Oeste',2,23],['Leste',46,37],['Alto',42.6,10],['Raposa',5.8,8]],muros:[['ParedeEsquerda',-.5,8,12],['ParedeDireita',48.5,13,28]],
 portas:[C('SaidaOeste',.2,'bb9','Leste',17.5,12),C('SaidaLeste',47.8,'bb3','Oeste',33,10),C('SaidaAlto',47.8,'bb6','Oeste',-9,38),C('SaidaRaposa',.2,'bb7','Leste',-12,40)]});
// quatro telas de queda, com estacas nas beiradas: escolher onde cair
refaz('BB3',{w:24,h:54,base:50,fundo:'bambuzal',chao:[[24,50]],inicio:[2,10],
 blocos:[[0,10,7,6,0,1],[17,8,7,6,1,0],[0,22,9,4,0,1],[14,29,10,4,1,0],[0,37,10,4,0,1]],
 plats:[['bambu',12,14],['bambu',10,18],['bambu',11,26],['bambu',11,33],['bambu',12,41],['bambu',10,46]],
 enf:[['bambuzinho',3,10,.8],['samambaia',21.5,29,.8],['samambaia',1.5,37,.7],['bambuzinho',19.5,50,1],['feixe',4,50,.8]],
 objs:[e(3,22,3),e(17,29,3),e(4,37,3),e(6,50,3),['portao','PortaoDasCopas',21,8,['chave = "alavanca_bb6"','aviso = "Trancado. Abre pelas copas."']]],
 inimigos:[['arqueiro',21.7,29],['capanga',16,50],['fantasma',12,24]],
 entradas:[['Oeste',2,10],['Leste',22,50],['Copas',18.6,8]],muros:[['ParedeEsquerda',-.5,12,54],['ParedeDireita',24.5,12,44]],
 portas:[C('SaidaOeste',.2,'bb2','Leste',-9,40),C('SaidaCopas',23.8,'bb6','Poco',-9,34),C('SaidaLeste',23.8,'bb4','Oeste',47,7)]});
// pedras e troncos no riacho, com arqueiros na outra margem; o Jizō fica atrás da cortina de bambu
refaz('BB4',{w:96,h:27,base:23,fundo:'bambuzal',chao:[[12,23],[34,99],[10,23],[12,25],[12,21],[16,18]],inicio:[2,23],
 plats:[['pedra',16,23],['bambu',24,21],['pedra',31,23],['bambu',39,21],['bambu',48,18],['bambu',60,20],['passarela',69,16],['passarela',78,13],['passarela',86,10],['passarela',79,6]],
 enf:[['bambuzao',4,23,1.1],['samambaia',9,23,.9],['bambuzinho',52,23,1],['bambuzao',73,21,1],['samambaia',84,18,.9],['cortina',92.6,18,1.05],['bambuzao',89,18,1]],
 objs:[['agua','Agua',12,23.45,['largura = 2176.0']],e(61,25,3)],onde:{Jizo:[93,18]},
 inimigos:[['arqueiro',49.5,18],['arqueiro',72,16],['lanceiro',53,23],['fantasma',63,22],['capanga',75,21],['lanceiro',86,18],['fantasma',28,21]],
 entradas:[['Oeste',2,23],['Alto',82,6]],muros:[['ParedeDireita',96.5,-40,28]],
 portas:[C('SaidaOeste',.2,'bb3','Leste'),sobe('SaidaAlto',82,6,'bb5','Baixo',8)]});
// arena em dois andares: os guardas usam a passarela
refaz('BB5',{w:72,h:27,base:23,fundo:'bambuzal',chao:[[26,23],[10,22],[21,23],[4,99],[11,23]],inicio:[53,23],
 plats:[['passarela',8,19],['passarela',16,17],['passarela',24,17],['passarela',33,17],['passarela',42,18],['bambu',10,15],['passarela',15,12],['bambu',22,9],['passarela',23,6]],
 enf:[['bambuzao',4,23,1.1],['bambuzinho',21,23,1],['samambaia',38,23,.9],['bambuzao',49,23,1],['feixe',64,23,.8]],
 objs:[['bau','BauYari',11.5,15,['arma = "yari"']]],onde:{Tampa:[57,23],PortaoDaVila:[68.5,23]},
 inimigos:[['lanceiro',19,17],['arqueiro',36,17],['lanceiro',30,22],['capanga',27,17,2],['lanceiro',45,18,2],['capanga',22,23,2]],
 entradas:[['Baixo',53,23],['Alto',26,6],['Leste',70,23]],muros:[['ParedeEsquerda',-.5,-40,28],['ParedeDireita',72.5,-40,20]],
 portas:[sobe('SaidaAlto',26,6,'bb6','Buraco',8),{n:'Queda',x:59,y:28.8,w:4,h:3,d:'bb4',e:'Alto'},C('SaidaLeste',71.3,'vi1','Oeste')]});
// galhos que quebram; errar devolve ao poço
refaz('BB6',{w:120,h:27,base:23,fundo:'bambuzal',chao:[[14,23],[30,99],[14,21],[33,99],[14,23],[4,99],[11,23]],inicio:[103,23],
 plats:[['passarela',24,16],['passarela',73,17],['passarela',81,13],['bambu',75,9],['passarela',66,6]],
 enf:[['bambuzao',11,23,1],['samambaia',6,23,.8],['bambuzao',47,21,1],['bambuzinho',55,21,1],['bambuzao',95,23,1.1],['samambaia',100,23,.9],['bambuzao',114,23,1]],
 objs:[cai('Galho1',17,19,'bb'),cai('Galho2',34,19,'bb'),cai('Galho3',64,18,'bb'),cai('Galho4',83,20,'bb')],
 onde:{Alavanca:[8,23,{recado:'Os portões das copas se abriram: um para a lanterna, outro para o poço.'}],PortaoCopas:[3.6,23]},
 inimigos:[['arqueiro',77,17],['capanga',50,21],['lanceiro',54,21],['fantasma',27,15],['capanga',96,23]],
 entradas:[['Buraco',102.6,23],['Oeste',5.8,23],['Copas',69,6],['Poco',51,21]],muros:[['ParedeDireita',120.5,-40,28]],
 portas:[C('SaidaOeste',.2,'bb2','Alto'),{n:'QuedaPoco1',x:29,y:28.8,w:30,h:3,d:'bb3',e:'Copas'},{n:'QuedaPoco2',x:74.5,y:28.8,w:33,h:3,d:'bb3',e:'Copas'},{n:'Queda',x:107,y:28.8,w:4,h:3,d:'bb5',e:'Alto'},sobe('SaidaCopas',69,6,'bb8','Buraco',8)]});
// só plataforma: folhas que cedem uma depois da outra até o fragmento
refaz('BB8',{w:72,h:27,base:23,fundo:'bambuzal',chao:[[8,99],[10,23],[44,99],[10,10]],inicio:[13,23],
 enf:[['bambuzao',11,23,1],['samambaia',16,23,.8],['bambuzao',66,10,1],['samambaia',68.5,10,1,0,1]],
 objs:[cai('Folha1',23,21,'bb'),cai('Folha2',32,18,'bb'),cai('Folha3',41,15,'bb',['aguenta = 0.45']),cai('Folha4',48,19,'bb',['aguenta = 0.45']),cai('Folha5',54,14,'bb',['aguenta = 0.4'])],
 onde:{BauCopas:[68.5,10]},entradas:[['Buraco',13,23]],muros:[['ParedeEsquerda',-.5,-40,40],['ParedeDireita',72.5,-40,20]],
 portas:[{n:'Queda',x:36,y:29.5,w:72,h:3,d:'bb6',e:'Copas'}]});
