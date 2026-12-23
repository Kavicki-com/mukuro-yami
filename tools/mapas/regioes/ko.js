// Himeji
const {espinho,nova,enxerta,mais,poeNo,liga,C}=require('../motor.js');
enxerta('KO1',44,{w:36,chao:[[9,8],[18,10],[9,8]],plats:[['andaime',5,5],['caiado',12,4],['andaime',23,5]],enf:[['pinheiro',20,10,1.2]],
 inimigos:[['genin',13,10],['samurai',20,10],['lanceiro',31,8],['arqueiro',16,4]]});
enxerta('KO3',27,{w:36,tabuas:[[0,5,36,5]],linhas:[[0,5,36,5]],chao:[[36,10]],plats:[['ameia',3,7],['caiado',10,4],['ameia',20,6],['caiado',27,3]],enf:[['lancas',18,10,.9]],
 inimigos:[['naginata',8,10],['samurai',18,10],['genin',30,10],['lanceiroT',14,4]]});
liga('KO3','SaidaLeste','ko11','Oeste');liga('KO4','SaidaBaixo','ko11','Leste');
nova({id:'KO11',aberta:1,nome:'Caminho das muralhas',w:72,h:14,fundo:'ko',chao:[[16,10],[15,8],[14,6],[15,8],[12,10]],inicio:[2,10],
 plats:[['ameia',9,6],['caiado',18,4],['caiado',46,4],['ameia',57,5]],enf:[['bandeira',5,10,.9],['lampiao',34,6,1],['bandeira',68,10,.9]],
 inimigos:[['samurai',23,8],['genin',37,6],['naginata',50,8],['samurai',63,10],['kunoichi',28,8],['lanceiroT',22,4]],
 falas:[[5,'A muralha está perto. Eles também sabem disso.',3.5]],
 entradas:[['Oeste',2,10],['Leste',70,10]],portas:[C('SaidaOeste',.2,'ko3','Leste'),C('SaidaLeste',71.8,'ko4','Baixo')]});
mais('KO4',{inimigos:[['samurai',12,37]]});mais('KO5',{inimigos:[['kunoichi',33,8],['genin',14,10]]});
mais('KO6',{inimigos:[['kunoichi',18,10,2],['samurai',25,10,2]]});mais('KO7',{inimigos:[['genin',18,23]]});
poeNo('KO9','BauCabaca',{prata:null,position:[45.4,10]});mais('KO9',{enf:[['escudo',45.4,10,1,0,1]]});poeNo('KO10','BauAljava',{prata:null});
// espinhos (coordenadas da sala pronta)
mais('KO3',{objs:[espinho(39,10,3,'madeira')]});
mais('KO11',{objs:[espinho(9,10,3,'madeira')]});
