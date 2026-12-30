// Onomichi: uma ladeira que se dobra. Becos estreitos, muros para subir e gatos nas saídas com segredo.
const {casaCheia,frente,estaca,junta,macico:M,pisos,cumes,refaz,espinho,C,sobe,funda,barril,cai}=require('../remonta.js');
const piso=pisos('sacada'),cume=cumes('telhado'),casa=casaCheia('cumeeira');
// sobrado com passagem embaixo: andar de cima maciço com telhado, térreo aberto entre esteios
const sobrado=(x,r,base,w=9)=>junta(casa(x,r,w,base-6),{tabuas:[[x-1,base-6,w+2,6]]});
const toldo=(n,x,r,ate)=>['toldo',n,x,r,[`pe = ${(ate-r)*64}.0`]];
// escadaria: a luta é embaixo; quem sobe o muro com a garra passa por cima
refaz('ON1',{w:72,h:27,base:23,fundo:'on',chao:[[10,15],[10,17],[14,19],[14,21],[24,23]],inicio:[2,15],
 ...junta(casa(22,11,9,19),{plats:[['sacada',34,9],['sacada',47,11],['varanda',58,15]]}),
 enf:[['lampiao',5,15,.8],['carroca',15,17,.8],['lampiao',44,21,.8],['cestos',53,23,1],['sinao',66,23,.9],['gato',50.5,11,.8]],
 objs:[frente('Casa1',22,11,9,19),espinho(61,23,3,'madeira')],
 inimigos:[['rato',16,17],['gancho',40,21],['rato',44,21],['veterano',55,23],['arqueiro',38,9]],
 entradas:[['Oeste',2,15],['Leste',70,23]],portas:[C('SaidaOeste',.2,'ko7','Leste'),C('SaidaLeste',71.8,'on2','Oeste')]});
// a lanterna embaixo, a capela selada no alto, o poço que desce para os becos
refaz('ON2',{w:48,h:41,base:37,fundo:'on',chao:[[10,17],[10,37],[4,99],[24,37]],inicio:[2,17],
 ...junta(piso(36,10,12),{plats:[['degrau',12,32],['degrau',18,28],['degrau',11,24],['degrau',13,20],['sacada',25,24],['varanda',33,20],['degrau',27,16],['varanda',29,12]]}),
 enf:[['pinheiro',5,17,1],['sinao',15,37,1],['lampiao',29,37,.9],['tumulos',42,37,1],['gato',39,10,.9],['cestos',30,24,.8]],
 onde:{Lanterna:[33.5,37],Cartografo:[38,37],Tampa:[20,37],Veu:[43.6,10]},
 inimigos:[['rato',30,24],['arqueiro',36,20]],
 entradas:[['Oeste',2,17],['Leste',46,37],['Alto',41,10],['Baixo',26.5,37]],muros:[['ParedeEsquerda',-.5,18,41],['ParedeDireita',48.5,12,27]],
 portas:[C('SaidaOeste',.2,'on1','Leste',-3,40),C('SaidaLeste',47.8,'on3','Oeste',33,12),C('SaidaAlto',47.8,'on10','Oeste',-9,39),{n:'Queda',x:22,y:43.3,w:5,h:3,d:'on6',e:'Cima'}]});
// quatro muros entre os inimigos: subir, saltar e cair atrás deles
refaz('ON3',{w:72,h:27,base:23,fundo:'onbeco',chao:[[72,23]],inicio:[2,23],
 ...junta(casa(12,14,9,23),casa(31,12,9,23),casa(50,14,9,23),{plats:[['degrau',6,19],['degrau',61,19]]}),
 enf:[['cestos',4,23,1],['roupas',30,23,1],['carroca',45,23,.8],['gato',18,14,.8],['lampiao',57,14,.7],['roupas',68,23,1]],
 tira:['TetoA','TetoB'],objs:[frente('Casa1',12,14,9,23),frente('Casa2',31,12,9,23),frente('Casa3',50,14,9,23),espinho(24.5,23,2,'madeira')],
 inimigos:[['rato',23,23],['gancho',27.5,23],['rato',43,23],['samurai',46.5,23],['gancho',54,14],['rato',65,23],['arqueiro',35.5,12]],
 entradas:[['Oeste',2,23],['Leste',70,23]],portas:[C('SaidaOeste',.2,'on2','Leste'),C('SaidaLeste',71.8,'on4','Topo')]});
// seis telas de escada; o gato espera na saída que tem segredo
refaz('ON4',{w:24,h:81,base:76,fundo:'onbeco',chao:[[24,76]],inicio:[2,10],
 ...junta(piso(0,10,8),piso(16,18,8),piso(0,27,8),piso(16,37,8),piso(0,47,8),piso(16,57,8),{plats:[14,22,32,42,52,61,66,71].map((r,i)=>[i%3==1?'pranchas':'degrau',9+i%3,r])}),
 enf:[['cestos',5,76,1],['roupas',19,57,.9],['gato',6.3,47,1],['cestos',18,37,.9],['lampiao',6,27,.8],['roupas',20,18,.9],['cestos',6.5,10,.8]],
 onde:{Jizo:[3.8,47]},
 inimigos:[['rato',14,76],['gancho',21,57],['fantasma',12,50],['arqueiro',21.5,37],['rato',4,27],['gancho',21,18],['rato',12,61]],
 entradas:[['Topo',2,10],['Meio',2,47],['Leste',21.8,76]],muros:[['ParedeEsquerda',-.5,12,41],['ParedeEsquerda2',-.5,49,81],['ParedeDireita',24.5,-40,70]],
 portas:[C('SaidaTopo',.2,'on3','Leste',-10,40),C('SaidaMeio',.2,'on6','Leste',43,10),C('SaidaLeste',23.8,'on5','Oeste',73,12)]});
// toldos afundam com o peso e lançam para cima: por eles se atravessa o mercado sem descer
refaz('ON5',{w:72,h:27,base:23,fundo:'on',chao:[[72,23]],inicio:[2,23],
 plats:[['degrau',7,19],['varanda',21,11],['sacada',36,9],['varanda',52,7],['degrau',63,18],['degrau',57,13]],
 enf:[['barraca',5,23,1],['carroca',22,23,1],['barraca',29,23,1],['cestos',37,23,1],['barraca',46,23,1,1],['carroca',60.5,23,1],['cestos',69,23,1]],
 objs:[toldo('Toldo1',14,18,23),toldo('Toldo2',29,16,23),toldo('Toldo3',45,16,23),espinho(39.5,23,3,'peixe'),['bau','BauAljava',59.6,13,['aljava = true','recado = "Aljava maior: cabe mais uma flecha."']]],
 inimigos:[['gancho',18,23],['rato',27,23],['lanceiroT',40,9],['rato',50,23],['veterano',58,23],['gancho',55,7]],
 entradas:[['Oeste',2,23],['Leste',70,23],['Cima',55,7]],portas:[C('SaidaOeste',.2,'on4','Leste'),C('SaidaLeste',71.8,'on12','Oeste'),sobe('SaidaCima',55,7,'on9','Baixo',7)]});
// labirinto curto: três portas e uma alavanca que devolve à praça
refaz('ON6',{w:96,h:27,base:23,fundo:'onbeco',chao:[[34,23],[7,99],[29,23],[8,99],[18,23]],inicio:[93.8,23],
 ...junta(M([[21,0,3,16],[0,0,10,2],[17,0,4,2]]),casa(47,14,9,23),{tabuas:[[0,2,21,21],[21,16,3,7]],plats:[['degrau',5,19],['degrau',11,15],['degrau',5,11],['degrau',11,7],['degrau',41,19],['degrau',58,19],['pranchas',79,19],['pranchas',85,15],['pranchas',79,11],['pranchas',85,7]]}),
 enf:[['tumulos',16,23,1],['cestos',30,23,1],['roupas',44,23,1],['gato',54,14,.9],['carroca',67,23,.9],['cestos',91,23,1]],
 objs:[frente('Casa1',47,14,9,23),funda('Canal1',34,7,23.6,300),funda('Canal2',63+7,8,23.6,300)],
 tira:['TetoB'],onde:{Alavanca:[27,23],PortaoTemplo:[22.5,23],TetoA:[22.5,-22,0]},
 inimigos:[['rato',31,23],['gancho',60,23],['rato',63.5,23],['fantasma',64,20],['gancho',82,23],['rato',88,23],['arqueiro',50.5,14]],
 entradas:[['Leste',93.8,23],['Cima',13.5,7],['Telhado',87.5,7]],muros:[['ParedeEsquerda',-.5,-40,28]],
 portas:[C('SaidaLeste',95.8,'on4','Meio'),sobe('SaidaCima',13.5,7,'on2','Baixo',7),sobe('SaidaTelhado',87.5,7,'on11','Buraco',7)]});
// três terraços alagados; os fantasmas passam pelos muros, você sobe por eles
refaz('ON7',{w:72,h:41,base:37,fundo:'onjar',chao:[[8,17],[6,99],[10,17],[8,27],[6,99],[10,27],[8,37],[6,99],[10,37]],inicio:[2,17],
 ...junta({madeira:[[17,10,2,7],[41,20,2,7],[65,30,2,7]],plats:[['telhado',17,9,2],['telhado',41,19,2],['telhado',65,29,2],['lapides',9,13],['lapides',33,23],['lapides',57,33]]}),
 enf:[['tumulos',4.5,17,1],['tumulos',21.5,17,.9],['tumulos',28,27,1],['lampiao',45.5,27,.8],['tumulos',52,37,1],['pinheiro',69.5,37,.9]],
 objs:[funda('Lago1',8,6,17.6,1560),funda('Lago2',32,6,27.6,900),funda('Lago3',56,6,37.6,300),['atravessa','Atravessa',0,0,[]]],
 inimigos:[['fantasma',21,16],['gancho',29,27],['fantasma',45,26],['rato',51,37],['fantasma',63,36],['fantasma',36,22]],
 entradas:[['Oeste',2,17],['Leste',70,37]],portas:[C('SaidaOeste',.2,'on12','Leste',-3,40),C('SaidaLeste',71.8,'on8','Oeste',21,40)]});
// beco com muros altos: subir é o jeito de fugir do veneno
refaz('ON8',{w:72,h:27,base:23,fundo:'onbeco',chao:[[72,23]],inicio:[5,23],
 ...junta(sobrado(16,12,23),sobrado(47,12,23)),
 enf:[['cestos',10,23,1],['roupas',35.5,23,1],['cestos',61,23,1]],
 objs:[frente('Sobrado1',16,12,9,17),frente('Sobrado2',47,12,9,17)],
 onde:{PortaoEntrada:[2.4,23],PortaoSaida:[68.4,23],Mukade:[44,23],CenaAntes:[0,19.25,0],CenaSaida:[69,19.25,0]},
 entradas:[['Oeste',5,23],['Leste',65,23]],portas:[C('SaidaOeste',.2,'on7','Leste'),C('SaidaLeste',71.8,'on13','Oeste')]});
// casas alagadas: só com o passo da garça
refaz('ON9',{w:72,h:27,base:23,fundo:'onbeco',chao:[[3,23],[4,99],[7,23],[45,99],[13,23]],inicio:[9,23],
 ...junta({tabuas:[[19,15,9,6],[44,17,9,4]],plats:[['telhado',18,14,11],['telhado',43,16,11],['pranchas',35,22]]}),
 enf:[['roupas',11,23,.9],['gato',37.5,22,.9],['cestos',62,23,1],['cestos',69.4,23,1,0,1]],
 objs:[funda('Canal',14,45,23.6,300)],tira:[],
 onde:{BauCarpa:[69.6,23]},
 inimigos:[['fantasma',30,21],['fantasma',50,21]],
 entradas:[['Baixo',9.5,23]],muros:[['ParedeEsquerda',-.5,-40,28],['ParedeDireita',72.5,-40,28]],portas:[{n:'Queda',x:5,y:29.3,w:4,h:3,d:'on5',e:'Cima'}]});
// três véus que voltam a fechar: corta um, corre para o outro
refaz('ON10',{w:48,h:14,base:10,fundo:'onjar',chao:[[48,10]],inicio:[2,10],
 plats:[['lapides',24,6]],
 enf:[['lampiao',6,10,.8],['tumulos',18,10,.9],['tumulos',38,10,.9],['sinao',46,10,.8,0,1]],
 objs:[['veu','Veu1',12.5,10,['volta = 5.0']],['veu','Veu2',22.5,10,['volta = 4.0']],['veu','Veu3',34,10,['volta = 3.0']],espinho(28.5,10,3,'madeira')],
 onde:{BauOuro:[45.4,10]},tira:['BauYumi'],
 inimigos:[['fantasma',30,8],['gancho',40,10]],
 entradas:[['Oeste',2,10]],muros:[['ParedeDireita',48.5,-40,15]],portas:[C('SaidaOeste',.2,'on2','Alto')]});
// telhas que cedem: quem para, volta aos becos
const telha=(n,x,r)=>cai(n,x,r,'on',['solta','aguenta = 0.45',`pe = ${(28-r)*64}.0`,'pe_tipo = "bambu"']);
refaz('ON11',{w:48,h:27,base:26,fundo:'on',chao:[[48,99]],inicio:[4,22],
 ...junta(cume(0,22,9,27),M([[31,19,17,8],[33,12,15,1],[44,13,4,6]]),{tabuas:[[33,13,11,6]],plats:[['telhado',33,11,15]]}),
 enf:[['cestos',2,22,.8],['gato',42,11,.8]],
 objs:[['fachada','CasaDeBaixo',39.5,19,['z_index = -2','largura = 1088.0','altura = 512.0']],telha('Telha1',11,19),telha('Telha2',18,17),telha('Telha3',12,13),telha('Telha4',19,10),telha('Telha5',26,8)],
 onde:{ParedeTabuas:[34,19],BauTelhado:[40,19],Esconderijo:[33,13,0]},
 inimigos:[['gancho',38,11],['rato',44,11]],
 entradas:[['Buraco',4,22]],muros:[['ParedeEsquerda',-.5,-40,28],['ParedeDireita',48.5,-40,28]],portas:[{n:'Queda',x:24,y:29.3,w:50,h:3,d:'on6',e:'Telhado'}]});
// três andares cruzados, com barris descendo por eles
refaz('ON12',{w:72,h:41,base:37,fundo:'on',chao:[[72,37]],inicio:[2,37],
 ...junta(piso(8,25,50),piso(8,13,64),{plats:[['degrau',61,33],['degrau',60,29],['degrau',1,21],['degrau',2,17]]}),
 enf:[['cestos',6,37,1],['carroca',30,37,1],['roupas',52,37,1],['lampiao',16,25,.8],['cestos',34,25,.9],['roupas',48,25,.9],['gato',20,13,.8],['carroca',46,13,.9],['lampiao',68.5,13,.7]],
 objs:[...[14,30,46].map((x,i)=>estaca('Pe'+(i+1),x,27.5,'on',37,['pe_tipo = "poste"'])),...[14,30,46].map((x,i)=>estaca('Pe'+(i+4),x,15.5,'on',25,['pe_tipo = "poste"'])),barril('Barris1',63,13,-1,['intervalo = 4.4']),barril('Barris2',12,25,1,['intervalo = 4.8','comeco = 2.0'])],
 inimigos:[['rato',20,37],['gancho',38,37],['rato',55,37],['veterano',40,25],['rato',24,25],['gancho',30,13],['arqueiro',52,13]],
 entradas:[['Oeste',2,37],['Leste',70,13]],muros:[['ParedeDireita',72.5,14,42],['ParedeEsquerda',-.5,-40,31]],portas:[C('SaidaOeste',.2,'on5','Leste',34,12),C('SaidaLeste',71.8,'on7','Oeste',-7,40)]});
// o Buda no meio; o véu fecha a saída até ele ensinar o corte
refaz('ON13',{w:48,h:27,base:23,fundo:'onjar',chao:[[48,23]],inicio:[2.5,23],
 enf:[['lampiao',12,23,.9],['lampiao',30,23,.9],['pinheiro',6.5,23,1],['pinheiro',37,23,1]],
 onde:{Buda:[21,23],Veu:[43.5,23]},
 entradas:[['Oeste',2.5,23],['Leste',40.8,23]],portas:[C('SaidaOeste',.2,'on8','Leste'),C('SaidaLeste',47.8,'iw1','Oeste')]});
