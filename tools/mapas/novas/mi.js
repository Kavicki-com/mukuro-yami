// Miyajima: a maré decide por onde se passa. Na baixa, anda-se no fundo; na alta, corre-se por cima com a garça.
const {junta,macico:M,pisos,refaz,espinho,C,sobe,funda,cai,vento,mare,abismo,sob}=require('../remonta.js');
const piso=pisos('corredor'),tabuado=pisos('assoalho');
const agitada=(n,x,w,y,e)=>{const o=funda(n,x,w,y,900);o[4].push(`esforco = ${e}`);return o};
const luz=(n,x,r,a)=>['lampiao_mare',n,x,r,[`agua = NodePath("../${a}")`]];
// a maré primeiro molha os pés, depois cobre a areia: a mesma água, antes e depois de ser perigosa
refaz('MI1',{w:72,h:27,base:23,fundo:'mitor',chao:[[12,23],[14,25],[10,22],[12,99],[8,22],[6,25],[10,23]],inicio:[2,23],
 plats:[['corredor',13,18]],
 enf:[['mirocha',5,23,1],['mitoro',9.5,23,.9],['mitorii',31,22,.95],['mitoro',51,22,.9],['mirocha',68,23,1],['miplacas',64.5,23,.85]],
 objs:[mare('Mare1',12,14,25.7,1.55,['raso = true','leva = 2.4','espera = 2.5']),mare('Mare2',36,12,25.2,2,['leva = 2.4','espera = 2.5','esforco = 1.5']),mare('Mare3',56,6,25.7,3.1,['raso = true','leva = 1.8','espera = 2.8'])],
 inimigos:[['lanceiroT',19,18],['naginata',20,25],['sombra',31,22],['lanceiro',52.5,22],['sombra',67,23]],
 entradas:[['Oeste',2,23],['Leste',69.8,23]],portas:[C('SaidaOeste',.2,'iw11','Leste'),C('SaidaLeste',71.8,'mi2','Baixo')]});
// o palco no meio: lanterna e Jizō no alto, a maré só no andar de baixo
refaz('MI2',{w:48,h:41,base:36,fundo:'mipal',chao:[[13,36],[22,39],[13,36]],inicio:[2,36],
 ...junta(tabuado(14,28,20,2),tabuado(0,9,9,2),tabuado(39,9,9,2),{plats:[['pier',8,32],['pier',35,32],['pier',9,23],['pier',34,23],['pier',5,18],['pier',38,18],['pier',9,14],['pier',34,14]]}),
 enf:[['mitoro',3.5,36,.9],['mirocha',44.5,36,.9],['miplacas',17,28,.8],['micorrimao',31.5,28,.85],['mitoro',7.8,9,.8],['mitoro',41,9,.8]],
 objs:[mare('Mare',13,22,39.7,3.2,['raso = true','leva = 2.6','espera = 4.0','esforco = 2.0']),...[15.5,24,32.5].map((x,i)=>sob('Estaca'+(i+1),x,31,39,'poste'))],
 onde:{Lanterna:[24,28],Cartografo:[28,28],Jizo:[20,28],Veu:[4.4,9],PortaoBosque:[43.6,9],CenaJizo:[22,25,0]},
 entradas:[['Baixo',2,36],['Leste',46,36],['Veu',6.6,9],['Alto',46.2,9]],muros:[['ParedeEsquerda',-.5,10,32],['ParedeDireita',48.5,10,32]],
 portas:[C('SaidaBaixo',.2,'mi1','Leste',32,9),C('SaidaLeste',47.8,'mi3','Oeste',32,9),C('SaidaVeu',.2,'mi8','Leste',-11,40),C('SaidaAlto',47.8,'mi7','Oeste',-11,40)]});
// tábuas que caem em cima, mar bravo embaixo, o mini chefe no fim do corredor
refaz('MI3',{w:96,h:27,base:23,fundo:'micor',chao:[[8,23],[50,99],[38,23]],inicio:[2,23],
 plats:[['corredor',10,20],['corredor',34,18],['telhado',37,13],['pier',54,20],['telhado',63,18],['telhado',83,18]],
 enf:[['mitoro',4.5,23,.9],['micorrimao',15.5,20,.85],['micorrimao',39.5,18,.85],['mitoro',61,23,.9],['miplacas',77,23,.9],['mitoro',92,23,.9]],
 objs:[agitada('Mar',8,50,24.6,2.4),...[[22.5,20,.5],[28.2,19,.4],[46.5,18,.45]].map(([x,r,a],i)=>cai('Tabua'+(i+1),x,r,'mi',['solta',`aguenta = ${a}`,`pe = ${(29-r)*64}.0`]))],
 onde:{MiniChefe:[79,23]},
 inimigos:[['naginata',16,20],['fantasma',30.5,15],['naginata',39,18],['monge',41,13],['fantasma',51.5,15],['lanceiroT',67,18]],
 entradas:[['Oeste',2,23],['Leste',94,23]],portas:[C('SaidaOeste',.2,'mi2','Leste'),C('SaidaLeste',95.8,'mi4','Topo')]});
// o poço: a água sobe até a boca do corredor e desce até a porta do fundo
refaz('MI4',{w:24,h:54,base:50,fundo:'micor',chao:[[24,50]],inicio:[2,23],
 ...junta(tabuado(0,23,7,2),{madeira:[[0,0,10,15],[10,0,4,20]],linhas:[[0,15,10,15,10,20,14,20,14,0]],tabuas:[[0,0,24,54]],
  plats:[['pier',19,20],['pier',14,16],['pier',19,12],['pier',14,8],['recife',2,29],['recife',15,33],['recife',4,38],['recife',14,42],['recife',3,46]]}),
 enf:[['mitoro',5,23,.8],['mirocha',11,50,.9],['mitoro',20,50,.8]],
 objs:[mare('Mare',0,24,51.6,27.2,['raso = true','leva = 8.0','espera = 5.0'])],
 inimigos:[['fantasma',11,34],['fantasma',16,45]],
 entradas:[['Topo',2,23],['Leste',21.8,50],['Cima',16.5,8]],muros:[['ParedeEsquerda',-.5,26,54],['ParedeDireita',24.5,-40,45]],
 portas:[C('SaidaTopo',.2,'mi3','Leste',18.5,9),C('SaidaLeste',23.8,'mi10','Oeste',46,9),sobe('SaidaCima',18.5,8,'mi7','Baixo',7)]});
// a maior travessia: correr na água, subir no torii, atravessar pelo ar
refaz('MI5',{w:96,h:41,base:37,fundo:'mitor',chao:[[10,37],[26,99],[6,36],[24,99],[6,36],[14,99],[10,37]],inicio:[2,37],
 plats:[['telhado',46,28],['pier',42,32],['recife',57,33]],
 enf:[['mitorii',50,38.9,1.75],['mitoro',5,37,1],['mitoro',39,36,.9],['mirocha',69.5,36,.8],['mibarco',90,37,.9]],
 objs:[['bau','BauCabaca',49,28,['amuleto = "cabaca"']],agitada('Mar1',10,26,38.3,2.3),agitada('Mar2',42,24,38.3,5),agitada('Mar3',72,14,38.3,6)],
 inimigos:[['fantasma',23,34],['monge',51,28],['fantasma',63,29],['sombra',69,36],['fantasma',79,33]],
 entradas:[['Oeste',2,37],['Leste',93.8,37]],portas:[C('SaidaOeste',.2,'mi10','Leste',17,40),C('SaidaLeste',95.8,'mi6','Oeste',17,40)]});
// a luta no convés: o piso inclina e o mar empurra
refaz('MI6',{w:72,h:27,base:23,fundo:'mitor',chao:[[12,23],[48,99],[12,23]],inicio:[5,23],
 enf:[['mitoro',8,23,.95],['mibarco',68.5,23,1],['mitoro',61.8,23,.95]],
 objs:[funda('Mar',12,48,25,300),['conves','Conves',36,23,['largura = 2944.0','graus = 2.4','ciclo = 7.0','escorrega = 150.0']]],
 onde:{PortaoEntrada:[2.4,23],PortaoDoBarco:[64,23],CenaCansada:[65,19,0]},
 inimigos:[['lanceiro',26,23],['sombra',38,23],['monge',47,23],['sombra',30,23,2],['naginata',42,23,2]],
 entradas:[['Oeste',5,23],['Leste',67,23]],portas:[C('SaidaOeste',.2,'mi5','Leste'),C('SaidaLeste',71.8,'fu1','Oeste')]});
// pilares altos para subir com a garra; os arqueiros obrigam a sair da parede
refaz('MI7',{w:120,h:27,base:23,fundo:'mibos',chao:[[20,23],[4,14],[8,23],[4,10],[24,23],[4,15],[12,22],[4,11],[18,23],[6,99],[16,23]],inicio:[2,23],
 plats:[['assoalho',38,7],['telhado',47,4],['pier',42,17],['pier',52,14],['pier',84,18],['pier',26,18]],
 enf:[['bordo',7,23,1],['mitoro',16.5,23,.95],['bordo',40.5,23,1],['mirocha',56,23,.9],['bordo',70,22,.9],['miplacas',92,23,.9],['mitoro',107,23,.95],['bordo',114,23,1]],
 objs:[espinho(27.3,23,2,'madeira'),espinho(83,23,3,'madeira')],
 onde:{Queda:[101,29.3,0],Alavanca:[11.5,23],SaidaCopa:[51,-2.9,0]},
 inimigos:[['lanceiro',111,23],['arqueiro',86.5,18],['sombra',90.5,23],['monge',69,22],['arqueiro',54.5,14],['sombra',46,23],['arqueiro',28.5,18]],
 entradas:[['Oeste',2,23],['Baixo',106.5,23],['Copa',51,4]],muros:[['ParedeDireita',120.5,-40,28]],portas:[C('SaidaOeste',.2,'mi2','Alto')]});
// corrida sobre a água contra a maré
refaz('MI8',{w:48,h:14,base:10,fundo:'micor',chao:[[8,10],[30,99],[10,10]],inicio:[45.8,10],
 enf:[['mitoro',5.8,10,.9],['mirocha',42,10,.8]],
 objs:[agitada('Mar',8,30,10.6,1.6),vento('Vento',8,0,30,14,110,['sopra = 60.0','para = 0.1'])],
 onde:{BauVida:[4,10]},
 entradas:[['Leste',45.8,10],['Oeste',1.8,10]],portas:[C('SaidaOeste',.2,'os8','Oeste'),C('SaidaLeste',47.8,'mi2','Veu')]});
// pilares espaçados sobre estacas, cada um mais alto, com arqueiros; o altar fica atrás da parede de tábuas
refaz('MI9',{w:72,h:27,base:23,fundo:'mibos',chao:[[20,23],[6,99],[4,25],[3,20],[5,25],[3,18],[5,25],[3,16],[5,25],[18,17]],inicio:[17,23],
 ...junta(M([[60,10,11,1],[70,11,1,6]]),{tabuas:[[60,11,10,6]],plats:[['corredor',60,10],['pier',6,18]],esconde:[60,11,10,6,2,'ParedeTabuas','BauAltar']}),
 enf:[['bordo',4,23,1],['mitoro',13,23,.95],['mirocha',56.5,17,.8]],
 objs:[espinho(36.27,25,1.45,'madeira'),espinho(44.27,25,1.45,'madeira'),espinho(52.27,25,1.45,'madeira')],
 onde:{Queda:[23,29.3,0,{tamanho:'Vector2(384, 192)'}],ParedeTabuas:[61,17],BauAltar:[67,17]},tira:['Esconderijo'],
 inimigos:[['monge',8.5,18],['arqueiro',39.5,18],['sombra',28,25],['arqueiro',65,10],['sombra',56.5,17]],
 entradas:[['Buraco',17,23]],muros:[['ParedeEsquerda',-.5,-40,28],['ParedeDireita',72.5,-40,28]]});
// os lampiões acesos mostram a areia firme; quando apagam, a água vem
refaz('MI10',{w:72,h:27,base:23,fundo:'mitor',chao:[[8,23],[24,25],[5,22],[24,25],[11,23]],inicio:[2,23],
 plats:[['pier',18,21],['pier',46,21]],
 enf:[['mirocha',4.5,23,.9],['mirocha',34.5,22,.8],['miplacas',66,23,.9]],
 objs:[mare('Mare1',8,24,25.7,3.1,['raso = true','leva = 1.7','espera = 4.6','esforco = 4.5']),mare('Mare2',37,24,25.7,3.1,['raso = true','leva = 1.7','espera = 3.8','esforco = 4.5']),
  luz('Lampiao1',11,25,'Mare1'),luz('Lampiao2',26.5,25,'Mare1'),luz('Lampiao3',40.5,25,'Mare2'),luz('Lampiao4',55,25,'Mare2')],
 inimigos:[['lanceiroT',21,21],['fantasma',27,21],['naginata',35,22],['fantasma',42,21],['monge',49,21],['sombra',65,23]],
 entradas:[['Oeste',2,23],['Leste',70,23]],portas:[C('SaidaOeste',.2,'mi4','Leste'),C('SaidaLeste',71.8,'mi5','Oeste')]});
