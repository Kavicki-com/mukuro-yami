// Bambuzal
const {espinho,nova,enxerta,mais,poeNo,tira,liga,C,sobe}=require('../motor.js');const E=-.5;
enxerta('BB1',54,{w:36,chao:[[11,10],[12,12],[13,10]],plats:[['bambu',3,7],['passarela',8,4],['passarela',17,4],['bambu',26,6]],
 enf:[['bambuzinho',6,10,1],['samambaia',31,10,.9]],inimigos:[['capanga',15,12],['lanceiro',20,12],['capanga',29,10],['arqueiro',20,4]]});
liga('BB1','SaidaLeste','bb9','Oeste');liga('BB2','SaidaOeste','bb9','Leste');
nova({id:'BB9',nome:'Passo dos bambus',w:72,h:14,fundo:'bambuzal',chao:[[17,10],[14,12],[14,9],[12,11],[15,9]],inicio:[2,10],
 plats:[['bambu',13,7],['passarela',19,5],['quebrada',28,5],['passarela',45,6]],
 enf:[['bambuzao',5,10,1],['samambaia',35,9,.9],['bambuzinho',61,9,1],['bambuzao',68,9,1]],
 inimigos:[['capanga',22,12],['capanga',27,12],['lanceiro',38,9],['capanga',50,11],['arqueiro',22,5]],
 falas:[[5,'O caminho afunda aqui. Por cima parece mais seguro.',3.5]],
 entradas:[['Oeste',2,10],['Leste',70,9]],portas:[C('SaidaOeste',.2,'bb1','Leste'),C('SaidaLeste',71.8,'bb2','Oeste')]});
tira('BB3','BauPoco');mais('BB3',{inimigos:[['capanga',11,23]]});
enxerta('BB4',46,{w:30,chao:[[9,10],[14,12],[7,10]],plats:[['passarela',12,8],['bambu',21,6]],enf:[['samambaia',4,10,.9]],inimigos:[['fantasma',15,12],['lanceiro',19,12],['capanga',27,10]]});
mais('BB5',{inimigos:[['capanga',20,10,2],['lanceiro',28,10,2]]});
enxerta('BB6',52,{w:48,alto:3,chao:[[9,10],[30,12],[9,10]],plats:[['tabua',4,7],['passarela',9,4],['passarela',18,1],['quebrada',27,4],['bambu',36,7]],
 enf:[['bambuzao',14,12,1],['bambuzinho',33,12,1]],inimigos:[['capanga',14,12],['capanga',22,12],['fantasma',32,12],['arqueiro',29.5,4]],
 entradas:[['Copas',20,1]],portas:[sobe('SaidaCopas',21,1,'bb8','Buraco')]});
nova({id:'BB8',nome:'Copas altas',w:71,h:14,fundo:'bambuzal',chao:[[7,10],[5,99],[14,10],[8,99],[12,9],[8,99],[17,10]],inicio:[13.5,10],
 plats:[['quebrada',28,9],['quebrada',48,8]],enf:[['bambuzinho',20,10,1],['bambuzinho',4,10,1],['bambuzao',66.5,10,1],['samambaia',66.5,10,1,0,1]],
 objs:[['bau','BauCopas',66.5,10,['fragmento = "vida"']]],inimigos:[['arqueiro',22,10],['samurai',40,9],['capanga',58,10]],
 falas:[[14,'Dá para ver o bambuzal inteiro daqui!',3]],
 entradas:[['Buraco',13.5,10]],muros:[['ParedeEsquerda',E,-40,20],['ParedeDireita',71.5,-40,20]],
 portas:[{n:'Queda',x:35,y:16,w:70,h:3,d:'bb6',e:'Copas'}]});
poeNo('BB7','BauOnda',{prata:null,position:[3,10]});mais('BB7',{enf:[['samambaia',3,10,1,0,1]]});
// espinhos (coordenadas da sala pronta)
mais('BB1',{objs:[espinho(37,12,3,'bambu')]});
mais('BB6',{objs:[espinho(30,12,4,'bambu')]});
mais('BB6',{objs:[espinho(77,12,3,'bambu')]});
mais('BB9',{objs:[espinho(53,11,3,'bambu')]});
