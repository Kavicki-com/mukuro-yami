// Fukuoka
const {espinho,nova,enxerta,mais,poeNo,tira,liga,C,sobe,agua,soma,cofre}=require('../motor.js');const E=-.5;const mar=(n,x,w,e=1)=>agua(n,x,w,11.6,[`esforco = ${e}.0`]);
const CAS={fundo:'fucas',fundos:[['fu_castelo',10,1.15,.86]]},INT={fundo:'fuint',fundos:[['fu_interior',10,1.15,.765]]};
enxerta('FU1',43,{w:36,chao:[[36,10]],plats:[['tabua',3,7],['grade',10,4],['tabua',22,6]],enf:[['jizoq',8,10,1],['morta',19,10,.8]],
 inimigos:[['sombra',10,10],['samurai',20,10],['monge',29,7],['arqueiro',14,4]]});
enxerta('FU3',65,{w:30,chao:[[9,10],[4,99],[8,10],[4,99],[5,10]],plats:[['laje',4,7],['laje',12,5]],objs:[mar('FossoN1',9,4),mar('FossoN2',21,4)],inimigos:[['fantasma',17,10],['sombra',27,10],['monge',14.5,5]]});
mais('FU4',{inimigos:[['sombra',12,37]]});
liga('FU4','SaidaLeste','fu12','Oeste');liga('FU6','SaidaOeste','fu12','Leste');
nova({id:'FU12',aberta:1,nome:'Adarve do castelo',w:72,h:14,...CAS,chao:[[17,8],[14,10],[18,8],[12,10],[11,8]],inicio:[2,8],
 plats:[['laje',12,4],['grade',19,5],['laje',36,4],['grade',49,5]],enf:[['braseiro',5,8,1],['armaduras',40,8,1],['braseiro',68,8,1]],
 inimigos:[['samurai',13,8],['sombra',24,10],['brutamontes',40,8],['sombra',55,10],['monge',38.5,4],['lanceiroT',53,5]],
 falas:[[4,'Já dá para sentir a sombra dele daqui.',3]],
 entradas:[['Oeste',2,8],['Leste',70,8]],portas:[C('SaidaOeste',.2,'fu4','Leste'),C('SaidaLeste',71.8,'fu6','Oeste')]});
mais('FU6',{inimigos:[['sombra',12,10,2],['sombra',24,10,2]]});mais('FU7',{inimigos:[['monge',12,19]]});
tira('FU9','BauPrata');
mais('FU9',{alto:3,plats:[['tabua',56,2]],inimigos:[['sombra',38,10],['veterano',52,10],['arqueiro',49,5]],entradas:[['Sotao',58.5,2]],portas:[sobe('SaidaSotao',58.5,2,'fu11','Buraco',7)]});
nova(soma({id:'FU11',aberta:1,nome:'Sótão dos guardas',w:61,h:14,...INT,chao:[[7,10],[5,99],[14,10],[6,99],[29,10]],inicio:[13.5,10],
 plats:[['tabua',35,7],['tabua',55,7]],enf:[['armaduras',4,10,1],['jaula',23,10,1]],inimigos:[['samurai',20,10],['sombra',36,10]],
 falas:[[14,'As coisas que eles tomaram dos presos ficam aqui.',3]],
 entradas:[['Buraco',13.5,10]],muros:[['ParedeEsquerda',E,-40,20],['ParedeDireita',61.5,-40,20]],
 portas:[{n:'Queda',x:20,y:16,w:40,h:3,d:'fu9',e:'Sotao'}]},cofre(41,10,'feitico','ParedeFeiticeiro','BauSotao',['fragmento = "vida"'],['telhado',0])));
// espinhos (coordenadas da sala pronta)
mais('FU1',{objs:[espinho(57,10,3,'madeira')]});
mais('FU12',{objs:[espinho(20,10,3,'madeira')]});
mais('FU12',{objs:[espinho(50,10,3,'madeira')]});
mais('FU9',{objs:[espinho(45,10,3,'madeira')]});
