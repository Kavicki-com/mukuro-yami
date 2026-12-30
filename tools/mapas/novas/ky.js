// Estrada de Kyoto: aprender que o caminho também sobe e desce. KY1 e KY10 ficam como estavam.
const {sob,refaz,espinho,C,sobe,queda,cai}=require('../remonta.js');
// os galhos viram uma travessia só, da esquerda para a direita; caiu, recomeça
refaz('KY2',{w:96,h:27,base:23,fundo:'estrada',chao:[[20,23],[12,21],[13,23],[4,25],[13,23],[12,21],[22,23]],inicio:[2,23],
 plats:[['raiz',24,17],['raiz',32,14],['raiz',41,13],['raiz',50,11],['raiz',60,9],['raiz',70,8],['raiz',80,10],['raiz',89,6]],
 enf:[['pinheiro',6,23,1.7],['moita',12,23,.8],['bordo',29,21,1.4],['pinheiro',56,23,1.6,1],['pinheiro',65.5,21,1.5],['moita',85,23,.7],['placa',93,23,.5],['moita',91,6,.7,0,1]],
 objs:[espinho(35,23,3),espinho(69,21,3)],
 onde:{CenaMascarado:[10,6.25,0]},tira:['BauGalho'],
 inimigos:[['capanga',27,21],['capanga',53.5,23],['capanga',58,23],['capanga',81,23],['capanga',87,23],['capanga',72,8]],
 entradas:[['Oeste',2,23],['Leste',94,23]],portas:[C('SaidaOeste',.2,'ky1','Leste',5,44),C('SaidaLeste',95.8,'ky3','Oeste',5,44)]});
// a lanterna no meio, o Omamori no alto, as criptas embaixo; a gruta sai por dentro do chão ao lado da lanterna
refaz('KY3',{w:48,h:41,base:23,gruta:[[0,26,48,15]],fundo:'cemiterio',chao:[[7,37],[5,99],[36,37]],inicio:[2,23],
 blocos:[[0,23,15,5,0,1],[20,23,14,3,1,1],[39,23,9,3,1,0],[23,26,6,11,1,1],[35,10,13,3,1,0]],
 plats:[['pedra',1,8],['raiz',11,11],['raiz',30,11],['raiz',24,12],['raiz',17,15],['raiz',11,19],
  ['quebrada',13,33],['quebrada',15,30],['quebrada',15,27],['quebrada',34,27],['quebrada',34,30],['quebrada',30,33],['quebrada',40,33]],
 enf:[['seca',2.6,23,1.3],['ema',28.5,23,.45],['seca',45,23,1.1,1],['ema',44,37,.4],['moita',20.6,37,.6],['moita',3.5,8,.75,0,1],['seca',31.5,37,.9]],
 objs:[['tampa','TampaDaGruta',15,23,['largura = 320.0','chave = "alavanca_ky8"']],espinho(35,37,3)],
 onde:{Lanterna:[22.5,23],Cartografo:[42,23],BauOmamori:[3.5,8],PortaoCemiterio:[45,10]},
 inimigos:[['fantasma',42,31]],
 entradas:[['Oeste',2,23],['Leste',46,37],['Alto',42.6,10],['Gruta',4,37]],
 muros:[['ParedeEsquerda',-.5,-30,10],['ParedeCripta',-.5,24,42],['ParedeDireita',48.5,13,28]],
 portas:[C('SaidaOeste',.2,'ky2','Leste',17,13),C('SaidaLeste',47.8,'ky4','Oeste',33,10),C('SaidaAlto',47.8,'ky6','Oeste',4,14),{n:'Queda',x:9.5,y:43,w:5,h:3,d:'ky8',e:'Cima'}]});
// em cima, tábuas podres entre as pontes; embaixo, o riacho e os fantasmas no caminho da volta
refaz('KY4',{w:73,h:27,base:23,fundo:'ponte',chao:[[24,23],[5,99],[17,23],[4,21],[8,23],[15,10]],inicio:[2,10],
 blocos:[[0,10,13,6,0,1],[30,10,12,5,1,1]],
 plats:[['quebrada',16,9],['quebrada',52,8],['quebrada',18,19],['quebrada',24,15],['quebrada',17,13],['quebrada',50,17],['quebrada',43,14],['quebrada',51,12]],
 enf:[['pinheiro',5,10,1.4],['moita',33,10,.7],['pinheiro',69,10,1.5,1],['moita',10,23,.8],['moita',41,23,.8,1],['seca',15,23,1.2]],
 objs:[sob('Escora1',31.5,15,23,'poste'),sob('Escora2',40.5,15,23,'poste'),cai('Tabua1',24,9,'ky'),cai('Tabua2',45,9,'ky'),['agua','Riacho',24,23.5,['largura = 320.0']],espinho(38,23,2)],onde:{Jizo:[33,23]},
 inimigos:[['fantasma',21,17],['fantasma',50,16],['capanga',36,10],['capanga',62,10],['samurai',67,10],['capanga',12,23]],
 entradas:[['Oeste',2,10],['Leste',71,10],['Gruta',2,23]],
 portas:[C('SaidaOeste',.2,'ky3','Leste',-10,42),C('SaidaLeste',72.8,'ky9','Oeste',-10,42),C('SaidaGruta',.2,'ky8','Leste',19.8,8)]});
// a segunda leva chega pelos telhados
refaz('KY5',{w:72,h:27,base:23,fundo:'vila',chao:[[34,23],[7,21],[31,23]],inicio:[2,23],
 plats:[['telhado',5,18],['telhado',12,14],['telhado',5,10],['telhado',12,6],['telhado',21,17],['telhado',28,13],['telhado',44,17],['telhado',51,13]],
 enf:[['bordo',19.5,23,1.5],['bordo',60.5,23,1.4,1],['moita',38,21,.7]],
 onde:{Alavanca:[64,23],PortaoDeKyoto:[68.5,23]},
 inimigos:[['capanga',24,23],['capanga',43,23],['capanga',58,23],['capanga',30.5,13,2],['samurai',37.5,21,2],['capanga',53.5,13,2]],
 entradas:[['Leste',70,23],['Oeste',2,23],['Alto',14.5,6]],muros:[['ParedeDireita',72.5,-40,20]],
 portas:[C('SaidaOeste',.2,'ky9','Leste'),sobe('SaidaAlto',14.5,6,'ky6','Buraco',7),C('SaidaLeste',71.3,'bb1','Oeste')]});
// três morros: por cima os capangas, por baixo o túnel dos fantasmas; o pente fica no fim do túnel
refaz('KY6',{tira:['Barranco'],w:144,h:27,base:23,gruta:[[15,16,22,9],[54,16,26,9],[97,16,24,9]],fundo:'cemiterio',chao:[[44,23],[6,25],[32,23],[5,25],[40,23],[4,99],[8,24],[3,17],[2,16]],inicio:[5.8,23],
 blocos:[[14,14,24,3,1,1],[20,10,12,4,1,1],[53,13,28,4,1,1],[60,9,14,4,1,1],[96,12,26,5,1,1],[134,17,5,2,0,0]],
 plats:[['raiz',8,19],['raiz',9,16],['raiz',43,15],['raiz',47,19],['raiz',64,5],['raiz',86,15],['raiz',81,19]],
 enf:[['seca',9,23,1.3],['ema',17,14,.45],['seca',34,14,1.1,1],['moita',52,23,.8],['seca',56,13,1.2],['moita',71,9,.7],['ema',78,13,.4],['seca',93,23,1.3,1],['seca',100,12,1.4],['moita',109,12,.8],['ema',118,12,.45],['moita',123,23,.7]],
 objs:[espinho(28,23,2),espinho(45,25,4),espinho(63,23,3),espinho(82,25,3),espinho(105,23,3)],
 onde:{Barranco:[134,17,0],ParedeRachada:[134.9,24],BauGruta:[137.9,24],Esconderijo:[134,17,0],PortaoTrilha:[3.6,23],PortaoSelado:[141,17]},
 inimigos:[['fantasma',24,22],['capanga',26,10],['capanga',57,13],['samurai',67,9],['fantasma',71,22],['capanga',103,12],['capanga',115,12],['fantasma',112,22]],
 entradas:[['Buraco',124,23],['Oeste',5.8,23],['Leste',138.5,17],['Clareira',66.5,5]],
 portas:[C('SaidaOeste',.2,'ky3','Alto'),{n:'Queda',x:129,y:28.8,w:4,h:3,d:'ky5',e:'Alto'},C('SaidaLeste',143.8,'ky7','Oeste',8,18),sobe('SaidaClareira',66.5,5,'ky10','Buraco',7)]});
// subida de torii em torii, já com o pulo duplo
refaz('KY7',{w:48,h:27,base:23,gruta:[[14,23,12,4]],fundo:'santuario',chao:[[14,23],[12,25],[22,23]],inicio:[2,23],
 blocos:[[34,8,14,4,1,0]],
 plats:[['tabua',9,16],['tabua',17,19],['tabua',18,10],['tabua',28,14],['tabua',27,5]],
 enf:[['torii',12,23,.62],['torii',21,25,.9],['torii',31,23,.75],['santuario',42.5,8,.8],['seca',44,23,1.3,1],['moita',4,23,.8],['moita',39,8,.7,0,1],['raposa',45.7,8,.8,1]],
 objs:[espinho(16,25,3),espinho(22,25,3)],tira:['BauMagatama'],
 inimigos:[['fantasma',31,13],['fantasma',38,22]],
 entradas:[['Oeste',2,23],['Leste',46,8]],muros:[['ParedeDireita',48.5,12,28]],portas:[C('SaidaOeste',.2,'ky6','Leste'),C('SaidaLeste',47.8,'bb7','Oeste',-5,27)]});
// descida entre estalagmites; a volta é por dentro da rocha, até o chão do cemitério
refaz('KY8',{w:48,h:27,base:23,alto:3,fundo:'cemiterio',gruta:[[9,22,28,5]],chao:[[9,23],[5,25],[6,22],[6,25],[6,20],[5,25],[11,10]],inicio:[46,10],
 blocos:[[0,-3,13,4,0,1],[21,-3,27,4,1,0]],
 plats:[['raiz',32,16],['raiz',31,13],['raiz',8,18],['raiz',14,14],['raiz',7,10],['raiz',15,6]],
 enf:[['ema',40.5,10,.45],['moita',28,20,.6],['seca',17,22,.8]],
 objs:[espinho(33,25,3),espinho(21,25,4),['alavanca','AlavancaGruta',8.7,10,['chave = "alavanca_ky8"','recado = "O chão do cemitério se abriu, ao lado da lanterna."']]],
 tira:['ParedeRachada','BauGrutaRiacho','Esconderijo'],
 inimigos:[['fantasma',42,9],['fantasma',29,19],['fantasma',16.5,21]],
 entradas:[['Leste',46,10],['Cima',17.5,6]],muros:[['ParedeEsquerda',-.5,-10,28]],
 portas:[C('SaidaLeste',47.8,'ky4','Gruta',5,12),sobe('SaidaCima',17.5,6,'ky3','Gruta',7)]});
// a rua embaixo, os telhados em cima, e quem mira a rua são os arqueiros dos telhados
refaz('KY9',{w:48,h:27,base:23,fundo:'vila',chao:[[16,23],[7,21],[12,23],[13,22]],inicio:[2,23],
 plats:[['telhado',4,18],['telhado',11,14],['telhado',18,10],['telhado',24,15],['telhado',31,11],['telhado',38,16]],
 enf:[['bordo',10,23,1.4],['bordo',30,23,1.4,1],['moita',45,22,.7],['moita',19.5,21,.6]],
 inimigos:[['capanga',13,23],['capanga',28,23],['capanga',37,22],['arqueiro',20.5,10],['arqueiro',40.5,16],['capanga',26.5,15]],
 entradas:[['Oeste',2,23],['Leste',46,22]],portas:[C('SaidaOeste',.2,'ky4','Leste'),C('SaidaLeste',47.8,'ky5','Oeste')]});
