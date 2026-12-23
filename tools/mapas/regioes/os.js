// Osaka
const {espinho,nova,enxerta,mais,poeNo,liga,C,agua,soma,cofre}=require('../motor.js');
enxerta('OS1',41,{w:36,chao:[[13,10],[6,99],[17,10]],plats:[['bambu',4,7],['bambu',11,4],['bambu',19,4],['bambu',27,7]],enf:[['barris',2,10,1],['amarra',34,10,1]],
 objs:[agua('CanalN',13,6)],inimigos:[['capanga',8,10],['rikishi',29,10],['lanceiroT',21.5,4],['capanga',24,10]]});
liga('OS2','SaidaLeste','os11','Oeste');liga('OS3','SaidaOeste','os11','Leste');
nova({id:'OS11',aberta:1,nome:'Rua dos armazéns',w:72,h:14,fundo:'os',chao:[[72,10]],inicio:[2,10],
 plats:[['telhado',4,6],['telhado',18,3],['telhado',33,6],['telhado',47,3],['bambu',61,6]],enf:[['barraca',17,10,1],['barris',31,10,1],['barraca',46,10,1,1],['pilha',69,10,1]],
 inimigos:[['capanga',10,10],['capanga',16,10],['carregador',28,10],['capanga',42,10],['rikishi',55,10],['arqueiro',24,3],['lanceiroT',53,3]],
 falas:[[5,'O caminho dos telhados deve ser mais calmo.',3]],
 entradas:[['Oeste',2,10],['Leste',70,10]],portas:[C('SaidaOeste',.2,'os2','Leste'),C('SaidaLeste',71.8,'os3','Oeste')]});
enxerta('OS3',66,{w:30,chao:[[30,7]],plats:[['bambu',3,4],['doca',11,3],['bambu',22,4]],enf:[['pilha',9,7,1]],inimigos:[['capanga',7,7],['capanga',20,7],['arqueiro',15,3],['rikishi',26,7]]});
mais('OS4',{inimigos:[['capanga',11,23]]});
enxerta('OS5',63,{w:24,chao:[[24,10]],plats:[['doca',3,7],['bambu',14,4]],enf:[['barris',12,10,1]],inimigos:[['rikishi',10,10],['capanga',18,10]]});
enxerta('OS6',30,soma({w:30,chao:[[30,10]],plats:[['bambu',2,7],['bambu',22,7]],inimigos:[['capanga',4,10],['capanga',25,10],['carregador',28,10]]},cofre(8,10,'tabuas','ParedeTabuas','BauDocas',['fragmento = "vida"'],['telhado',0])));
mais('OS7',{inimigos:[['arqueiro',71,9],['capanga',86,8],['rikishi',114,10]]});
poeNo('OS5','BauChave',{prata:null});poeNo('OS8','BauContas',{prata:null,position:[2.4,-1]});mais('OS8',{enf:[['pilha',2.4,-1,1,0,1]]});
poeNo('OS10','BauAljava',{prata:null,position:[43.4,10]});mais('OS10',{enf:[['pilha',43.2,10,1,0,1]],inimigos:[['capanga',34,10]]});
// espinhos (coordenadas da sala pronta)
mais('OS11',{objs:[espinho(35,10,4,'peixe')]});
mais('OS3',{objs:[espinho(78,7,4,'peixe')]});
