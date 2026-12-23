// Vila dos arrozais
const {espinho,nova,enxerta,mais,poeNo,liga,C,sobe,agua,soma,cofre}=require('../motor.js');const E=-.5;
enxerta('VI1',64,{w:36,chao:[[9,10],[5,99],[8,9],[5,99],[9,10]],plats:[['tabua',4,7],['tabua',11,4],['tabua',20,5],['tabua',28,7]],
 enf:[['arroz',18,9,.8]],objs:[agua('AguaN1',9,5,10.45),agua('AguaN2',22,5,10.45)],inimigos:[['capanga',17,9],['lanceiro',30,10],['arqueiro',22.5,5]]});
mais('VI3',{inimigos:[['lanceiro',32,12],['capanga',62,10]]});poeNo('VI3','BauCeleiro',{prata:null,fragmento:'"vida"'});
liga('VI3','SaidaLeste','vi9','Oeste');liga('VI4','SaidaOeste','vi9','Leste');
nova({id:'VI9',aberta:1,nome:'Várzea do arroz',w:71,h:14,alto:3,fundo:'arrozal',chao:[[13,10],[6,99],[10,9],[6,99],[12,8],[5,99],[19,10]],inicio:[2,10],
 plats:[['tabua',14,7],['tabua',20,4],['tabua',27,1],['tabua',36,4],['tabua',46,6]],
 enf:[['cerca',5,10,1],['arroz',24,9,.8],['varal',57,10,.85],['fardos',67,10,.9]],
 objs:[agua('Agua1',13,6,10.45),agua('Agua2',29,6,10.45),agua('Agua3',47,5,10.45)],
 inimigos:[['capanga',24,9],['lanceiro',41,8],['capanga',60,10],['carregador',64,10],['arqueiro',39,4]],
 falas:[[5,'A água cobriu a estrada. Tem um telhado lá em cima.',3.5]],
 entradas:[['Oeste',2,10],['Leste',69,10],['Alto',28.5,1]],
 portas:[C('SaidaOeste',.2,'vi3','Leste'),C('SaidaLeste',70.8,'vi4','Oeste'),sobe('SaidaAlto',29.5,1,'vi10','Buraco',7)]});
nova(soma({id:'VI10',aberta:1,nome:'Depósito de arroz',w:49,h:14,fundo:'aldeia',chao:[[7,10],[5,99],[37,10]],inicio:[13.5,10],
 plats:[['tabua',22,7],['tabua',43,7]],enf:[['fardos',4,10,1],['fardos',19,10,1]],inimigos:[['lanceiro',18,10],['capanga',24,10]],
 falas:[[14,'Guardaram o arroz bem longe dos soldados.',3]],
 entradas:[['Buraco',13.5,10]],muros:[['ParedeEsquerda',E,-40,20],['ParedeDireita',49.5,-40,20]],
 portas:[{n:'Queda',x:9.5,y:16,w:5,h:3,d:'vi9',e:'Alto'}]},cofre(29,10,'tabuas','ParedeTabuas','BauDeposito',['amuleto = "vagalume"'],['palha',0])));
enxerta('VI5',12,{w:30,solto:1,chao:[[30,10]],plats:[['telha',3,6],['telha',12,3],['telha',21,6]],enf:[['cerca',1.5,10,1]],inimigos:[['capanga',8,10],['capanga',19,10],['arqueiro',16,3]]});
mais('VI6',{inimigos:[['capanga',58,10],['lanceiro',64,10]]});
poeNo('VI7','BauKitsune',{prata:null,position:[4.6,10]});mais('VI7',{enf:[['fardos',4.8,10,1,0,1]]});
// espinhos (coordenadas da sala pronta)
mais('VI5',{objs:[espinho(25,10,3,'madeira')]});
mais('VI9',{objs:[espinho(54,10,3,'madeira')]});
