// Vila dos arrozais: a água sobe e desce, e o mapa muda com ela. VI7 (casa de fazenda) e VI8 (dojo) ficam como estavam.
const {refaz,espinho,C,sobe,cai,corda,mare,agua}=require('../remonta.js');
const funda=(n,x,w,y,px)=>{const o=agua(n,x,w,y);return[...o.slice(0,4),[...o[4],`fundura = ${px}.0`]]};
const casas=l=>({madeira:l.map(([x,r,w])=>[x,r+1,w,27-r]),linhas:l.flatMap(([x,r,w])=>[[x,r+1,x,28],[x+w,r+1,x+w,28]]),plats:l.map(([x,r,w])=>['telha',x,r,w])});
// a comporta num lugar seguro: puxa, vê a água baixar, passa por baixo do dique
refaz('VI1',{w:96,h:27,base:19,gruta:[[14,20,24,5]],fundo:'arrozal',chao:[[14,19],[4,22],[16,25],[4,22],[11,19],[5,99],[10,17],[8,99],[10,18],[14,19]],inicio:[2,19],
 blocos:[[22,11,8,10,1,1]],
 plats:[['tabua',65,16],['jirau',73,13]],
 enf:[['cerca',5,19,1],['arroz',44.5,19,.8],['fardos',26,11,.9],['arroz',62,17,.8],['fardos',90,19,.9],['cerca',85,19,.8]],
 objs:[['alavanca','Comporta',11,19,['chave = "vi1_comporta"','recado = "A comporta se abriu e a água baixou. Dá para passar por baixo do dique."']],
  mare('AguaDique',14,24,25.45,6,['raso = true','cheia = true','chave = "vi1_comporta"','leva = 3.0']),funda('Agua1',49,5,19.45,500),funda('Agua2',64,8,19.45,500)],
 onde:{Espantalho:[60,17]},
 inimigos:[['capanga',42,19],['lanceiro',57,17],['arqueiro',76,13],['capanga',78,18],['lanceiro',87,19]],
 falas:[[6,'O dique fechou a estrada. Aquela alavanca mexe na água.',3.5]],
 entradas:[['Oeste',2,19],['Leste',94,19]],portas:[C('SaidaOeste',.2,'bb5','Leste'),C('SaidaLeste',95.8,'vi2','Oeste')]});
// casas em três alturas em volta da lanterna; a fazenda e os telhados à vista, um de cada lado
refaz('VI2',{w:48,h:41,base:37,fundo:'aldeia',chao:[[48,37]],inicio:[2,37],
 blocos:[[0,9,8,5,0,1],[37,9,11,5,1,0]],
 plats:[['fardo',31,34],['tabua',38,31],['jirau',31,28],['telha',9,26,18],['tabua',2,22],['tabua',10,18],['tabua',16,14],['tabua',10,12],['jirau',26,12]],
 enf:[['dojo',18,37,1],['poco',44.5,37,1],['fardos',33.6,37,.9]],
 onde:{Lanterna:[30,37],Cartografo:[40,37],PortaoTelhados:[45,9],PortaoFazenda:[3.4,9],PortaDoDojo:[18,37],CenaVoz:[40.6,6.25,0]},
 entradas:[['Oeste',2,37],['Leste',46,37],['Alto',42.6,9],['Dojo',18,37],['Fazenda',5.6,9]],muros:[['ParedeEsquerda',-.5,11,26],['ParedeDireita',48.5,11,26]],
 portas:[C('SaidaOeste',.2,'vi1','Leste',32,12),C('SaidaLeste',47.8,'vi3','Oeste',32,12),C('SaidaAlto',47.8,'vi6','Oeste',-9,38),C('SaidaFazenda',.2,'vi7','Leste',-9,38)]});
// sobe-se por dentro: a parede do meio só se passa por cima; o fragmento fica atrás das tábuas do sótão
refaz('VI3',{w:72,h:27,base:23,fundo:'celeiro',chao:[[10,23],[12,25],[14,23],[16,25],[20,23]],inicio:[2.4,23],
 madeira:[[0,0,2,18],[70,0,2,18],[2,0,24,1],[31,0,39,1],[38,5,16,2],[52,7,2,8],[38,14,14,1],[30,11,2,14]],
 linhas:[[2,1,2,18,0,18],[70,1,70,18,72,18],[2,1,26,1,26,0],[31,0,31,1,38,1],[54,1,70,1],[38,5,38,7],[38,14,38,15,54,15,54,5],[30,25,30,11,32,11,32,25]],
 tabuas:[[2,1,68,9]],
 plats:[['jirau',32,13],['jirau',38,13],['jirau',44,13],['tabua',50,13,2],['fardo',11,21],['fardo',18,18],['tabua',23,14],['jirau',26,8],['fardo',33,21],['fardo',33,17],['fardo',55,17],['fardo',62,20]],
 enf:[['fardos',6.5,23,.9],['fardos',47,25,1.05],['fardos',66.5,23,.8]],
 objs:[espinho(24,23,3)],
 onde:{ParedeTabuas:[39,13],BauCeleiro:[47,13],Esconderijo:[38,7,0]},
 inimigos:[['lanceiro',16,25],['capanga',20,18],['samurai',43,25],['capanga',36,23],['capanga',60,23]],
 entradas:[['Oeste',2.4,23],['Leste',69.5,23],['Telhado',28.5,8]],portas:[C('SaidaOeste',.2,'vi2','Leste',19,12),C('SaidaLeste',71.8,'vi9','Oeste',19,12)]});
// a roda carrega: entra na pá pela margem, sai por cima; depois os cestos de corda
refaz('VI4',{w:24,h:68,base:63,fundo:'aldeia',chao:[[6,63],[18,99]],inicio:[2,63],
 blocos:[[0,34,7,5,0,1],[17,22,7,5,1,0],[0,14,6,4,0,1]],
 plats:[['tabua',18,47],['tabua',10,43],['tabua',17,39],['tabua',9,37],['tabua',10,18]],
 enf:[['fardos',3,63,.8],['fardos',21,22,.6]],
 objs:[['roda','Roda',14,57.2,['agua = 403.0','giro = 0.26','pas = 4']],agua('Agua',6,18,63.45),corda('Cesto',10,33,-7,['corda = 2100.0','regiao = "vi"'])],
 tira:['Roda'],onde:{Jizo:[2.5,14]},
 inimigos:[['arqueiro',19.5,39],['fantasma',5,45],['lanceiro',20,22]],
 entradas:[['Oeste',2,63],['Meio',2,34],['Leste',22,22]],muros:[['ParedeEsquerda',-.5,-14,24],['ParedeEsquerda2',-.5,36,48],['ParedeDireita',24.5,24,68]],
 portas:[C('SaidaOeste',.2,'vi9','Leste',57,16),C('SaidaMeio',.2,'vi6','Leste',30,10),C('SaidaLeste',23.8,'vi5','Oeste',5,40)]});
// luta entre as casas: o arqueiro do telhado só para se você subir
refaz('VI5',{w:72,h:27,base:23,fundo:'aldeia',chao:[[27,23],[17,22],[28,23]],inicio:[2,23],
 plats:[['telha',9,18],['tabua',19,15],['palha',26,13],['tabua',39,17],['telha',46,18],['tabua',55,14],['jirau',60,18]],
 enf:[['cerca',5,23,1],['varal',21.5,23,.9],['fardos',42,22,.8],['poco',58,23,.9]],
 onde:{PortaoDaCasaDeCha:[68.5,23]},
 inimigos:[['capanga',20,23],['arqueiro',31.5,13],['lanceiro',34,22],['capanga',14,18],['samurai',50,23,2],['samurai',29,22,2],['arqueiro',57.5,14,2]],
 entradas:[['Oeste',2,23],['Leste',70,23]],portas:[C('SaidaOeste',.2,'vi4','Leste'),C('SaidaLeste',71.8,'ch1','Oeste')]});
// volta por cima: telhas que cedem e saltos medidos; errou, cai dentro do celeiro
const T6=casas([[0,20,16],[21,18,11],[38,15,8],[52,19,16],[73,16,11],[90,20,16],[111,17,11],[128,20,16]]);
refaz('VI6',{w:144,h:27,base:26,fundo:'telhados',chao:[[144,99]],inicio:[141,20],madeira:T6.madeira,linhas:T6.linhas,
 plats:[...T6.plats,['telha',56,14],['telha',94,15],['jirau',22,13]],
 enf:[['cerca',12,20,.7],['fardos',64,19,.7],['cerca',81,16,.7],['fardos',103,20,.7],['fardos',137,20,.8]],
 objs:[cai('Telhas1',16,20,'vi',['solta']),cai('Telhas2',68,19,'vi',['solta']),cai('Telhas3',106,20,'vi',['solta'])],
 onde:{Alavanca:[9,20],PortaoPraca:[3.6,20]},
 inimigos:[['lanceiro',133,20],['capanga',116,17],['arqueiro',98,15],['capanga',95,20],['carregador',78,16],['arqueiro',60,14],['lanceiro',57,19],['capanga',27,18]],
 entradas:[['Leste',141.5,20],['Oeste',5.8,20]],
 portas:[C('SaidaOeste',.2,'vi2','Alto'),C('SaidaLeste',143.8,'vi4','Meio'),{n:'Queda',x:72,y:29.3,w:144,h:3,d:'vi3',e:'Telhado'}]});
// duas comportas: a de cima enche o tanque e ergue o barco, a de baixo abre a estrada; fora de ordem, os fantasmas vêm
refaz('VI9',{w:72,h:27,base:19,gruta:[[16,21,18,4],[42,15,6,12]],fundo:'arrozal',chao:[[8,19],[8,16],[18,25],[8,12],[6,99],[10,15],[14,19]],inicio:[2,19],
 plats:[['tabua',17,21],['tabua',9,11],['tabua',61,15]],
 enf:[['arroz',4.5,19,.7],['cerca',38,12,.8],['varal',55,15,.8],['fardos',68,19,.9]],
 objs:[['alavanca','ComportaDeCima',11.5,11,['chave = "vi9_cima"','recado = "O tanque está enchendo."']],['alavanca','ComportaDeBaixo',13,16,['chave = "vi9_baixo"','recado = "A cancela da estrada se abriu, lá do outro lado."']],
  mare('Tanque',16,18,25.45,8,['raso = true','chave = "vi9_cima"','leva = 6.0']),['barco','Barco',17.5,24.5,['ate = 1792.0','velocidade = 70.0','agua = NodePath("../Tanque")']],
  ['portao','CancelaDaEstrada',52,15,['chave = "vi9_baixo"','aviso = "Trancada. A comporta de baixo abre."']],
  ['acorda','FantasmasDaComporta',18,16,['quando = "vi9_baixo"','sem = "vi9_cima"','lugares = PackedVector2Array(-560, -90, 60, -230, 330, -60)']],espinho(60,19,3)],
 inimigos:[['capanga',37,12],['lanceiro',55,15],['arqueiro',63.5,15],['capanga',66,19],['carregador',68,19]],
 falas:[[3.5,'Está escrito na cerca: primeiro a comporta de cima. Senão, eles acordam.',4]],
 entradas:[['Oeste',2,19],['Leste',70,19],['Porao',37,12]],
 portas:[C('SaidaOeste',.2,'vi3','Leste'),C('SaidaLeste',71.8,'vi4','Oeste'),{n:'Queda',x:45,y:29.3,w:6,h:3,d:'vi10',e:'Buraco'}]});
// porão que alaga: pegar o vaga-lume solta a água, e a saída é por cima dos sacos
refaz('VI10',{w:48,h:14,base:12,fundo:'aldeia',gruta:[[0,1,48,12]],chao:[[48,12]],inicio:[41,5],
 madeira:[[0,0,38,2],[45,0,3,2]],linhas:[[0,2,38,2,38,0],[45,0,45,2,48,2]],
 plats:[['fardo',11,9],['fardo',18,7],['fardo',25,8],['jirau',32,6],['tabua',39,5]],
 enf:[['fardos',5,12,1,0,1],['fardos',20.5,12,1],['fardos',29,12,.8,1],['fardos',45,12,.8]],
 objs:[mare('Enchente',0,48,12.45,5.5,['raso = true','chave = "vi10_solta"','leva = 15.0'])],
 tira:['ParedeTabuas','Esconderijo'],onde:{BauDeposito:[5,12,{chave:'vi10_solta'}]},
 inimigos:[['lanceiro',24,12],['capanga',16,12]],
 falas:[[30,'Que cheiro de água parada. As paredes estão estufadas.',3.5]],
 entradas:[['Buraco',41,5]],muros:[['ParedeEsquerda',-.5,-10,16],['ParedeDireita',48.5,-10,16]],
 portas:[sobe('SaidaAlto',41.5,5,'vi9','Porao',6)]});
