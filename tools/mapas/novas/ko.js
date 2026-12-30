// Himeji: do fosso ao terraço, cada etapa mais alta e com menos chão.
const {junta,macico:M,pisos,cumes,abismo,refaz,espinho,C,sobe,funda}=require('../remonta.js');
const piso=pisos('caiado'),cume=cumes('telhado');
// estacas que saem da parede esquerda, apontadas para o vão
const deLado=(x,r,h)=>{const e=espinho(x,r,h,'madeira');return[...e.slice(0,4),[...e[4],'rotation = 1.5708']]};
// degraus com vãos que só a esquiva no ar cruza; embaixo é água
refaz('KO1',{w:72,h:27,base:23,fundo:'bambuzal',chao:[[12,23],[14,99],[10,20],[15,99],[9,17],[12,14]],inicio:[2,23],
 plats:[['andaime',30,15],['andaime',55,12]],
 enf:[['lampiao',5,23,1],['lancas',9.6,23,.9],['bandeira',28.2,20,.8],['escudo',34.4,20,1],['lampiao',52.6,17,1],['bandeira',68,14,.8]],
 objs:[funda('Riacho1',12,14,23.6,300),funda('Riacho2',36,15,23.6,300)],
 inimigos:[['genin',32,20],['samurai',56,17],['lanceiro',66,14],['arqueiro',57.5,12],['arqueiro',32.5,15]],
 entradas:[['Oeste',2,23],['Leste',70,14]],portas:[C('SaidaOeste',.2,'os12','Leste'),C('SaidaLeste',71.8,'ko2','Oeste')]});
// a lanterna embaixo, o castelo no alto; os telhados da vila são a escada
refaz('KO2',{w:48,h:41,base:37,fundo:'ko',chao:[[48,37]],inicio:[2,37],
 ...junta(piso(0,10,8),piso(38,10,10),{tabuas:[[11,33,9,4],[23,28,12,9]],plats:[['laje',4,34],['telhado',10,31,11],['telhado',22,26,14],['caiado',12,22],['ameia',23,18],['laje',30,14],['laje',15,14]]}),
 enf:[['pinheiro',6,37,1],['lampiao',21.5,37,.8],['bandeira',37.5,37,.8],['escudo',44,37,.9],['pinheiro',46,10-0,.001]].slice(0,4),
 onde:{Lanterna:[38.5,37],Cartografo:[27,37],PortaoTelhados:[45,10],PortaoPoco:[3.4,10]},
 inimigos:[['genin',31,26],['kunoichi',16,22],['arqueiro',25.5,18]],
 entradas:[['Oeste',2,37],['Leste',46,37],['Alto',42.6,10],['Poco',5.8,10]],muros:[['ParedeEsquerda',-.5,12,27],['ParedeDireita',48.5,12,27]],
 portas:[C('SaidaOeste',.2,'ko1','Leste',33,12),C('SaidaLeste',47.8,'ko3','Oeste',33,12),C('SaidaAlto',47.8,'ko5','Oeste',-9,39),C('SaidaPoco',.2,'ko10','Leste',-9,39)]});
// estacas no fundo, arqueiros nas passarelas
refaz('KO3',{w:72,h:27,base:23,fundo:'ko',chao:[[10,14],[52,23],[10,14]],inicio:[2,14],
 plats:[['passarela',14,13],['passarela',24,11],['passarela',34,13],['passarela',44,11],['passarela',54,13],['laje',11,18],['laje',56,18],['laje',30,19]],
 enf:[['bandeira',6,14,.8],['lancas',23,23,.8],['escudo',37,23,.9],['lancas',50,23,.8],['bandeira',67,14,.8]],
 objs:[espinho(15.5,23,5,'madeira'),espinho(25,23,4,'madeira'),espinho(41,23,5,'madeira')],
 onde:{Jizo:[60.5,23]},
 inimigos:[['naginata',34,23],['samurai',49,23],['genin',28,11],['arqueiro',37,13],['arqueiro',47,11],['lanceiroT',57,13],['capanga',22.5,23]].filter(i=>i[0]!='capanga'),
 entradas:[['Oeste',2,14],['Leste',70,14],['Telhado',32.5,19]],portas:[C('SaidaOeste',.2,'ko2','Leste'),C('SaidaLeste',71.8,'ko11','Oeste')]});
// por fora, com vãos; por dentro, lanceiros num corredor baixo
refaz('KO11',{w:72,h:27,base:23,fundo:'ko',chao:[[72,23]],inicio:[2,23],
 ...junta(piso(14,13,12,3),piso(31,13,10,3),piso(46,13,12,3),{tabuas:[[14,14,44,9]],plats:[['ameia',7,18],['ameia',60,18]]}),
 enf:[['bandeira',4,23,.8],['lancas',22,13,.7],['lampiao',36,13,.8],['escudo',54,13,.8],['bandeira',68,23,.8]],
 objs:[espinho(26.5,23,4,'madeira'),espinho(41.5,23,4,'madeira')],
 inimigos:[['lanceiro',21,23],['lanceiro',36,23],['lanceiro',52,23],['arqueiro',18,13],['genin',36,13],['kunoichi',52,13],['samurai',64,23]],
 entradas:[['Oeste',2,23],['Leste',70,23]],portas:[C('SaidaOeste',.2,'ko3','Leste'),C('SaidaLeste',71.8,'ko4','Baixo')]});
// cinco telas de muralha sob flechas: o patamar de cima protege quem está embaixo dele
refaz('KO4',{w:24,h:68,base:63,fundo:'ko',chao:[[24,63]],inicio:[2,63],
 ...junta(piso(16,53,8),piso(0,43,8),piso(16,33,8),piso(0,23,8),piso(16,10,8),{plats:['58','48','38','28','18','14'].map((r,i)=>[i%2?'laje':'ameia',9.5|0,+r])}),
 enf:[['escudo',6,63,.9],['bandeira',21,63,.8],['escudo',18,53,.8],['escudo',6,43,.8],['escudo',18,33,.8],['escudo',6,23,.8]],
 inimigos:[['samurai',14,63],['arqueiro',21.5,53],['genin',5,43],['arqueiro',21.5,33],['arqueiro',2.5,23],['kunoichi',11.5,28]],
 entradas:[['Baixo',2,63],['Meio',2,43],['Leste',21.8,10]],muros:[['ParedeEsquerda',-.5,-40,37],['ParedeEsquerda2',-.5,45,57],['ParedeDireita',24.5,11,68]],
 portas:[C('SaidaBaixo',.2,'ko11','Leste',60,12),C('SaidaMeio',.2,'ko5','Leste',39,10),C('SaidaLeste',23.8,'ko6','Oeste',-10,40)]});
// dois níveis de telhado: os ninjas sobem e descem junto
const vao=(n,x)=>({n,x,y:29.3,w:5,h:3,d:'ko3',e:'Telhado'});
refaz('KO5',{w:144,h:27,base:26,fundo:'kotel',chao:[[144,99]],inicio:[5.8,19],
 ...junta(...[[0,19,18],[23,17,20],[48,15,16],[69,18,22],[96,15,18],[119,17,25]].map(([x,r,w])=>cume(x,r,w,27)),{plats:[['cumeeira',8,14],['cumeeira',28,12],['cumeeira',52,10],['cumeeira',71,13],['cumeeira',80,9],['cumeeira',101,10],['cumeeira',124,12]]}),
 enf:[['bandeira',36,17,.7],['lampiao',58,15,.8],['bandeira',84,18,.7],['lampiao',110,15,.8],['bandeira',136,17,.7]],
 onde:{Alavanca:[8,19],PortaoVila:[3.6,19]},
 inimigos:[['genin',36,17],['kunoichi',32,12],['genin',56,15],['arqueiro',57,10],['kunoichi',75,13],['genin',84,18],['kunoichi',105,10],['samurai',106,15],['genin',128,12],['kunoichi',133,17]],
 entradas:[['Oeste',5.8,19],['Leste',141.8,17]],
 portas:[C('SaidaOeste',.2,'ko2','Alto'),C('SaidaLeste',143.8,'ko4','Meio'),vao('Queda1',20.5),vao('Queda2',45.5),vao('Queda3',66.5),vao('Queda4',93.5),vao('Queda5',116.5)]});
// a emboscada desce dos telhados; a maldição no chão tapa o caminho do jardim
refaz('KO6',{w:72,h:27,base:23,fundo:'ko',chao:[[48,23],[5,99],[19,23]],inicio:[2,23],
 plats:[['telhado',9,18],['telhado',26,16],['laje',21,20],['telhado',55,18]],
 enf:[['tambor',6,23,.9],['bandeira',24.5,23,.8],['lampiao',44,23,.9],['lancas',60,23,.8]],
 luta:{gatilho:1536},onde:{Veu:[50.5,23],PortaoDaTorre:[68.4,23]},
 inimigos:[['genin',14,18],['kunoichi',31,16],['genin',60,18],['kunoichi',17,18,2],['samurai',40,23,2],['samurai',34,16,2]],
 entradas:[['Oeste',2,23],['Leste',66.4,23],['Baixo',45,23]],portas:[C('SaidaOeste',.2,'ko4','Leste'),C('SaidaLeste',71.8,'ko7','Baixo'),{n:'Queda',x:50.5,y:29.3,w:5,h:3,d:'ko9',e:'Cima'}]});
// na ida, vigas até o terraço; na volta, a parede lisa, só com a garra
refaz('KO7',{w:24,h:68,base:63,fundo:'kotor',chao:[[24,63]],inicio:[2,63],
 ...junta(piso(0,27,8),piso(18,8,6,21),{plats:[...[[13,59],[4,55],[13,51],[4,47],[13,43],[4,39],[13,35],[7,31]].map(([x,r])=>['passarela',x,r]),['assoalho',11,27]]}),
 enf:[['lampiao',7,63,.9],['lancas',19,63,.8],['tambor',5.5,27,.8],['bandeira',20,8,.7]],
 objs:[['bau','BauTanto',5.5,39,['arma = "tanto"']]],
 inimigos:[['samurai',13,63],['genin',16,51],['kunoichi',7,47],['arqueiro',16,43],['genin',7,39],['arqueiro',17,35]],
 entradas:[['Baixo',2,63],['Terraco',2,27],['Leste',21.8,8]],muros:[['ParedeEsquerda',-.5,-40,21],['ParedeEsquerda2',-.5,29,57],['ParedeDireita',24.5,9,68]],
 portas:[C('SaidaBaixo',.2,'ko6','Leste',60,12),C('SaidaTerraco',.2,'ko12','Leste',23,10),C('SaidaLeste',23.8,'on1','Oeste',-12,40)]});
// depois da Kagerō o chão se abre até o Buda; só se sai com o que ele ensina
refaz('KO12',{w:48,h:27,base:23,fundo:'kotel',chao:[[48,23]],inicio:[2.5,8],
 ...junta(piso(0,8,16,14),piso(32,8,16,14)),
 enf:[['lampiao',12,8,.8],['lampiao',36,8,.8],['bandeira',7,8,.7],['bandeira',41,8,.7],['lampiao',18.5,23,.9],['lampiao',29.5,23,.9]],
 objs:[0,1,2,3].map(i=>['tampa','Tampa'+(i+1),16+i*4,8,['largura = 256.0','chave = "chefe_kagero"']]),
 onde:{Buda:[24,23]},
 entradas:[['Oeste',2.5,8],['Leste',45.5,8]],portas:[C('SaidaOeste',.2,'ko8','Leste',-10,40),C('SaidaLeste',47.8,'ko7','Terraco',-10,40)]});
// três telhados sem chão entre eles; a Kagerō salta de um para outro
refaz('KO8',{w:72,h:27,base:26,fundo:'kotel',chao:[[72,99]],inicio:[67,19],
 ...junta(cume(0,19,22,27),cume(27,19,18,27),cume(50,19,22,27)),
 enf:[['bandeira',5,19,.8],['tambor',36,19,.8],['bandeira',61,19,.8]],
 objs:[abismo('Abismo',-2,76,24.6)],
 onde:{PortaoEntrada:[69.6,19],Kagero:[36,19],CenaAntes:[0,15.25,0],CenaDepois:[0,15.25,0]},
 entradas:[['Leste',67,19]],muros:[['ParedeEsquerda',-.5,-40,28]],portas:[C('SaidaLeste',71.8,'ko12','Oeste')]});
// calmo: os riscos da areia apontam a lanterna certa
const L=[25,34,43,52,61],certa=3;
refaz('KO9',{w:72,h:27,base:23,fundo:'ko',chao:[[72,23]],inicio:[13.5,7],
 plats:[['laje',4,19],['laje',11,15],['laje',17,11],['laje',11,7]],
 enf:[['pinheiro',21,23,.9],['pinheiro',38.5,23,1],['pinheiro',67,23,1.1]],
 objs:[['areia','Areia',18,23,['largura = 3456.0',`pedras = PackedFloat32Array(${L.map(x=>(x-18)*64).join(', ')})`,`certa = ${certa}`]],...L.map((x,i)=>['lampiao_areia','Lanterna'+(i+1),x,23,i==certa?['certa = true','tesouro = NodePath("../BauCabaca")']:[]])],
 onde:{BauCabaca:[L[certa],23]},
 entradas:[['Cima',13.5,7]],muros:[['ParedeEsquerda',-.5,-40,28],['ParedeDireita',72.5,-40,28]],portas:[sobe('SaidaCima',13.5,7,'ko6','Baixo',7)]});
// quatro telas só de parede: a aljava no meio, a tantō no alto, depois das estacas
refaz('KO10',{w:24,h:54,base:49,fundo:'bambuzal',chao:[[24,49]],inicio:[21.8,49],
 ...junta(M([[0,2,5,47],[16,20,8,1].slice(0,0)].filter(b=>b.length)),piso(16,4,8,15),piso(16,26,8,18),{tabuas:[[16,20,8,6]]}),
 enf:[['bambuzinho',10,49,.9],['samambaia',19,49,1],['samambaia',19.5,4,1.1]],
 objs:[deLado(5,31.5,3),deLado(5,13.5,3),espinho(16.5,4,2,'madeira')],
 onde:{ParedeCastelo:[17,26],BauAljava:[22,26],Esconderijo:[16,20,0]},tira:['BauTanto'],
 inimigos:[['genin',12,49]],
 entradas:[['Leste',21.8,49],['Fundo',10,49]],muros:[['ParedeEsquerda',-.5,-40,54],['ParedeDireita',24.5,-40,44]],portas:[C('SaidaLeste',23.8,'ko2','Poco',46,12)]});
