// Casa de chá
const {espinho,nova,enxerta,mais,poeNo,liga,C,sobe,soma,cofre}=require('../motor.js');const E=-.5;
enxerta('CH1',42,{w:36,alto:3,chao:[[36,10]],plats:[['prateleira',3,6],['prateleira',14,4],['sotao',24,1],['prateleira',27,6]],enf:[['bonsai',1.5,10,1],['toro',25,10,1]],
 inimigos:[['samurai',10,10],['lanceiro',20,10],['capanga',31,10],['arqueiro',18,4]],
 entradas:[['Telhado',25.5,1]],portas:[sobe('SaidaTelhado',26.5,1,'ch9','Buraco',7)]});
nova(soma({id:'CH9',aberta:1,nome:'Telhado da casa de chá',w:49,h:14,fundo:'ch',chao:[[7,10],[5,99],[37,10]],inicio:[13.5,10],
 plats:[['sotao',22,7],['sotao',43,7]],enf:[['bonsai',4,10,1],['toro',20,10,1]],inimigos:[['naginata',25,10],['capanga',27.5,10]],
 falas:[[14,'Um cantinho que os guardas esqueceram… ou quase.',3]],
 entradas:[['Buraco',13.5,10]],muros:[['ParedeEsquerda',E,-40,20],['ParedeDireita',49.5,-40,20]],
 portas:[{n:'Queda',x:9.5,y:16,w:5,h:3,d:'ch1',e:'Telhado'}]},cofre(29,10,'adega','ParedeAdega','BauTsuru',['amuleto = "tsuru"'],['telha',0])));
enxerta('CH3',24,{w:30,madeira:[[0,11,30,3]],tabuas:[[0,10,30,1]],fundo:'ch',chao:[[30,99]],plats:[...[0,6,12,18,24].map(x=>['galeria',x,10]),['prateleira',3,6],['prateleira',15,6]],
 enf:[['armario',13,10,1],['caixotes',26,10,.9]],inimigos:[['naginata',9,10],['capanga',18,10],['samurai',25,10]]});
poeNo('CH4','BauAdega',{prata:null,fragmento:'"folego"'});mais('CH4',{inimigos:[['lanceiro',30,12]]});
liga('CH4','SaidaLeste','ch8','Oeste');liga('CH5','SaidaOeste','ch8','Leste');
nova({id:'CH8',aberta:1,nome:'Porão das lanternas',w:71,h:14,fundo:'ch',fundos:[['ch_porao',12,1.3,.865]],chao:[[18,12],[14,10],[18,12],[21,11]],inicio:[2,12],
 madeira:[[0,-3,71,2]],plats:[['caixas',8,9],['sotao',14,6],['galeria',22,5],['sotao',34,8],['sotao',41,5],['caixas',57,8]],
 enf:[['armario',5,12,1],['caixotes',29,10,.9],['armario',47,12,1],['caixotes',65,11,1]],
 inimigos:[['capanga',13,12],['lanceiro',25,10],['capanga',40,12],['naginata',60,11],['arqueiro',43.5,5]],
 falas:[[5,'Os guardas usam este porão. Anda sem barulho.',3.5]],
 entradas:[['Oeste',2,12],['Leste',69,11]],portas:[C('SaidaOeste',.2,'ch4','Leste'),C('SaidaLeste',70.8,'ch5','Oeste')]});
mais('CH5',{inimigos:[['capanga',14,37],['rato',17,37]]});
mais('CH6',{inimigos:[['lanceiro',24,10,2],['lanceiro',46,10,2],['naginata',35,10,2]]});
poeNo('CH7','BauSino',{prata:null});mais('CH7',{enf:[['biombo',6,3,.8,0,1]]});
// espinhos (coordenadas da sala pronta)
mais('CH1',{objs:[espinho(56,10,3,'madeira')]});
mais('CH8',{objs:[espinho(44,12,4,'madeira')]});
