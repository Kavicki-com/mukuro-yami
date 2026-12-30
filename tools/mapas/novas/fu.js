// Fukuoka: cada ala do castelo cobra um poder; no fim, os cinco numa sala só.
const {junta,macico:M,pisos,refaz,espinho,C,sobe,funda,abismo}=require('../remonta.js');
const piso=pisos('piso'),pedra=pisos('laje');
const bloco=(l,...linhas)=>({madeira:l,linhas});
const agitada=(n,x,w,y,e,px=900)=>{const o=funda(n,x,w,y,px);o[4].push(`esforco = ${e}`);return o};
const veu=(n,x,r,volta,l=[])=>['veu',n,x,r,[`volta = ${volta}`,...l]];
const orbe=(n,x,r,dx,dy,tempo,comeco=0)=>['orbe_ronda',n,x,r,[`ate = Vector2(${dx*64}, ${dy*64})`,`tempo = ${tempo}`,`comeco = ${comeco}`]];
// véus que voltam a fechar: cortar e passar antes, com gente dos dois lados
refaz('FU1',{w:72,h:27,base:23,fundo:'fucas',chao:[[14,23],[14,22],[10,20],[6,99],[16,22],[12,23]],inicio:[2,23],
 plats:[['laje',20,17],['grade',46,17]],
 enf:[['braseiro',5,23,.9],['morta',11,23,.8],['armaduras',25,22,.9],['altar',36,20,.8],['morta',56,22,.8,1],['braseiro',68,23,.9]],
 objs:[veu('VeuA',17,22,3.2),veu('VeuB',32,20,3.0),veu('VeuC',52,22,2.8),abismo('Vao',38,6,25)],tira:['Veu1','Veu2'],
 inimigos:[['sombra',11,23],['brutamontes',23,22],['samurai',35,20],['arqueiro',50,17],['sombra',48,22],['monge',57,22],['sombra',66,23]],
 entradas:[['Oeste',2,23],['Leste',70,23]],portas:[C('SaidaOeste',.2,'mi6','Leste'),C('SaidaLeste',71.8,'fu2','Baixo')]});
// a lanterna no alto do monte, com as três alas do castelo à vista
refaz('FU2',{w:48,h:41,base:36,fundo:'fucas',chao:[[10,36],[8,33],[12,30],[8,33],[10,36]],inicio:[2,36],
 ...junta(pedra(0,9,9,2),pedra(39,9,9,2),{plats:[['laje',31,26],['laje',37,21],['laje',30,17],['laje',22,14],['laje',13,12],['laje',34,13]]}),
 enf:[['jizoq',21,30,1],['morta',6,36,.9],['altar',14,33,.8],['armaduras',34,33,.8],['braseiro',43,36,.9],['braseiro',5.5,9,.8],['braseiro',41,9,.8]],
 onde:{Lanterna:[25,30],Cartografo:[28.3,30],Jizo:[21,30],PortaoGuardas:[43.6,9]},
 entradas:[['Baixo',2,36],['Leste',46,36],['Jardim',2.6,9],['Alto',46.2,9]],muros:[['ParedeEsquerda',-.5,10,32],['ParedeDireita',48.5,10,32]],
 portas:[C('SaidaBaixo',.2,'fu1','Leste',32,9),C('SaidaLeste',47.8,'fu3','Oeste',32,9),C('SaidaJardim',.2,'fu10','Leste',-11,40),C('SaidaAlto',47.8,'fu9','Oeste',-11,40)]});
// névoa, correnteza e um véu no meio do salto
refaz('FU3',{w:96,h:27,base:23,fundo:'fupas',chao:[[8,23],[16,99],[6,22],[20,99],[6,22],[14,99],[6,21],[20,23]],inicio:[2,23],
 enf:[['braseiro',5.5,23,.9],['braseiro',27,22,.8],['braseiro',53,22,.8],['armaduras',73,21,.8],['morta',87,23,.9],['altar',80,23,.8]],
 objs:[agitada('Fosso1',8,16,24.6,3),agitada('Fosso2',30,20,24.6,2.6),agitada('Fosso3',56,14,24.6,6),
  ['jangada','Jangada1',30.4,24.1,[`ate = ${44.6*64}`,'velocidade = 120.0','comeco = 0.1']],['jangada','Jangada2',30.4,24.1,[`ate = ${44.6*64}`,'velocidade = 120.0','comeco = 0.6']],
  veu('VeuA',40,24.6,4.0),veu('VeuB',60.5,24.6,3.6)],tira:['Veu1','Veu2'],
 onde:{Nevoa:[-3,10,0,{tamanho:'Vector2(6528, 1096)'}]},
 inimigos:[['fantasma',17,20],['sombra',27,22],['fantasma',46,19],['monge',53,22],['fantasma',66,18],['lanceiro',81,23],['samurai',90,23]],
 entradas:[['Oeste',2,23],['Leste',94,23]],portas:[C('SaidaOeste',.2,'fu2','Leste'),C('SaidaLeste',95.8,'fu4','Baixo')]});
// cinco telas de parede: dois poços para subir com a garra, com orbes no caminho
refaz('FU4',{w:24,h:68,base:64,fundo:'fuint',chao:[[24,64]],inicio:[2,64],
 ...junta(M([[9,42,1,16],[17,46,7,18],[15,16,1,18],[23,14,1,32]]),piso(0,37,8,2),piso(18,10,6,3),{tabuas:[[0,0,24,68]],plats:[['corrente',16,37],['corrente',9,13]]}),
 enf:[['jaula',5.5,64,1],['jaula',12.6,64,.9],['jaula',5.6,37,.9],['braseiro',20.5,46,.8]],
 objs:[orbe('Orbe1',11.6,57,0,-10,3.0),orbe('Orbe2',15.4,47,0,9,3.4,1.2),orbe('Orbe3',18,33,0,-11,3.0),orbe('Orbe4',21.4,20,0,10,3.2,1.5)],
 onde:{Veu:[19.4,10]},
 inimigos:[['sombra',7,64],['monge',20,46],['arqueiro',11.5,13]],
 entradas:[['Baixo',2,64],['Meio',2,37],['Leste',21.8,10]],muros:[['ParedeEsquerda',-.5,-40,27],['ParedeEsquerda2',-.5,39,55],['ParedeDireita',24.5,11,68]],
 portas:[C('SaidaBaixo',.2,'fu3','Leste',59.5,9),C('SaidaMeio',.2,'fu9','Leste',32.5,9),C('SaidaLeste',23.8,'fu12','Oeste',-10,40)]});
// calma: o ferreiro preso; a alavanca da cela fica num vão da parede
refaz('FU5',{w:48,h:27,base:23,fundo:'fuint',chao:[[48,23]],inicio:[13,6],
 ...junta(bloco([[29,0,19,3],[37,3,11,7],[29,10,19,8]],[29,0,29,3,37,3,37,10,29,10,29,18,48,18]),{tabuas:[[29,3,8,7],[29,18,19,5]],plats:[['grade',9,6],['corrente',20,9],['corrente',11,14],['corrente',4,18],['piso',29,10,8]]}),
 enf:[['armaduras',18.5,23,.9],['braseiro',23.5,23,.9],['jaula',45.6,23,.9],['altar',9,23,.8]],
 objs:[['portao','PortaoCela',28.2,23,['barra = 600.0','chave = "fu5_cela"','aviso = "A cela está trancada. A alavanca não deve estar longe."']],['alavanca','AlavancaCela',34.5,10,['chave = "fu5_cela"','recado = "A cela do ferreiro se abriu."']]],
 onde:{Ferreiro:[42.5,23]},
 entradas:[['Cima',12,6]],muros:[['ParedeEsquerda',-.5,-40,28],['ParedeDireita',48.5,-40,28]],portas:[sobe('SaidaCima',13,6,'fu6','Baixo',8)]});
// dois andares e um véu no meio do campo
refaz('FU6',{w:72,h:27,base:23,fundo:'fuint',chao:[[50,23],[5,99],[17,23]],inicio:[5,23],
 plats:[['grade',9,18],['piso',18,14],['piso',29,14],['grade',36,18]],
 enf:[['braseiro',7.5,23,.9],['armaduras',19,23,.9],['altar',33,23,.8],['braseiro',45,23,.9],['jaula',60,23,.9],['braseiro',66,23,.9]],
 objs:[veu('VeuCampo',26.5,23,5.0)],
 onde:{Queda:[52.5,29.3,0],PortaoEntrada:[2.4,23],PortaoSaida:[48.4,23]},
 inimigos:[['veterano',18,23],['brutamontes',36,23],['monge',40,18],['arqueiro',32,14],['sombra',13,18,2],['sombra',42,23,2],['samurai',32,23,2]],
 entradas:[['Oeste',5,23],['Leste',69.8,23],['Baixo',58,23]],portas:[C('SaidaOeste',.2,'fu12','Leste'),C('SaidaLeste',71.8,'fu7','Baixo')]});
// a subida final: garra, garça, corte do véu, pulo duplo e esquiva, um depois do outro
refaz('FU7',{nu:[[6,56]],w:24,h:68,base:64,fundo:'fuint',chao:[[24,64]],inicio:[2,64],
 ...junta(bloco([[0,53,6,5],[6,56,11,2],[17,53,2,6]],[0,53,6,53,6,56,17,56,17,53,19,53,19,59,17,59,17,58,0,58]),piso(6,44,18,2),piso(0,23,8,3),{tabuas:[[0,0,24,68]],
  plats:[['corrente',0,48],['laje',18,39],['corrente',9,35],['corrente',18,31],['corrente',10,27]]}),
 enf:[['braseiro',10.5,64,.9],['altar',14.5,64,.8],['braseiro',21,44,.8],['armaduras',4.5,23,.8]],
 objs:[agitada('Tanque',6,11,53.7,4.5,140),orbe('Orbe1',21.5,61,0,-7,2.6),orbe('Orbe2',11.5,49,0,3.4,2.4),orbe('Orbe3',8,41,9,0,3.0),orbe('Orbe4',21,36,-13,0,3.2,.8),orbe('Orbe5',4,30,15,0,3.0,1.6),
  ['veu','VeuPiso',3,44,['deitado = true','comprimento = 384.0','volta = 4.0']]],
 onde:{Lanterna:[5.4,64]},
 inimigos:[['sombra',17,64],['monge',17,44]],
 entradas:[['Baixo',2,64],['Trono',2.4,23]],muros:[['ParedeEsquerda',-.5,24,55],['ParedeDireita',24.5,-40,68]],
 portas:[C('SaidaBaixo',.2,'fu6','Leste',59.5,9),C('SaidaTrono',.2,'fu8','Leste',3,40)]});
// plano no começo; ferido, o feiticeiro divide o salão com véus
refaz('FU8',{w:72,h:27,base:23,fundo:'futro',chao:[[72,23]],inicio:[67,23],
 enf:[['altar',7,23,1],['braseiro',14,23,1],['braseiro',36,23,1],['braseiro',58,23,1]],
 objs:[veu('VeuTrono1',25,23,5.0,['chefe = NodePath("../Luta/Yomikage")','fracao = 0.6']),veu('VeuTrono2',47,23,5.0,['chefe = NodePath("../Luta/Yomikage")','fracao = 0.35'])],
 onde:{Yomikage:[24,23],PortaoEntrada:[69.4,23],CenaAntes:[0,19.25,0]},
 entradas:[['Leste',66,23]],muros:[['ParedeEsquerda',-.5,-40,28]],portas:[C('SaidaLeste',71.8,'fu7','Trono')]});
// por baixo, os lanceiros de frente; por trás da parede, um corredor que desce às costas deles
refaz('FU9',{w:96,h:27,base:23,fundo:'fuint',chao:[[96,23]],inicio:[2,23],
 ...junta(M([[18,0,38,8],[62,0,14,8]]),piso(18,14,26,2),piso(48,14,28,2),{tabuas:[[18,8,58,7]],plats:[['laje',12,19],['laje',77,19],['corrente',56,9],['corrente',57,4]]}),
 enf:[['braseiro',8,23,.9],['armaduras',24,23,.8],['jaula',36,23,.8],['armaduras',62,23,.8],['braseiro',72,23,.8],['braseiro',90,23,.9],['altar',30,14,.7]],
 objs:[espinho(50,23,2,'madeira'),['bau','BauContas',74,14,['amuleto = "contas"']]],
 onde:{PortaoPatio:[4.4,23],Alavanca:[9.5,23],SaidaSotao:[59,-2.9,0]},
 inimigos:[['lanceiro',30,23],['lanceiroT',41,23],['samurai',38,14],['lanceiro',57,23],['lanceiroT',68,23],['arqueiro',72,14],['veterano',86,23]],
 entradas:[['Oeste',2,23],['Leste',94,23],['Sotao',58.5,4]],portas:[C('SaidaOeste',.2,'fu2','Alto'),C('SaidaLeste',95.8,'fu4','Meio')]});
// lago parado: a garça cansa mais depressa
refaz('FU10',{w:48,h:14,base:10,fundo:'fucas',chao:[[13,10],[26,99],[9,10]],inicio:[45.8,10],
 madeira:[[0,3,11,1]],linhas:[[0,3,11,3,11,4,0,4]],tabuas:[[0,4,10,6]],esconde:[0,4,10,6,2,'ParedeFeiticeiro','BauVida',1],
 enf:[['morta',42,10,.7]],
 objs:[agitada('Lago',13,26,10.6,2.3)],onde:{ParedeFeiticeiro:[9.4,10],BauVida:[4,10]},tira:['Esconderijo'],
 inimigos:[['fantasma',27,7]],
 entradas:[['Leste',45.8,10]],muros:[['ParedeEsquerda',-.5,-40,15]],portas:[C('SaidaLeste',47.8,'fu2','Jardim')]});
// no escuro, entre orbes que patrulham; por cima das vigas dá para passar sem lutar
refaz('FU11',{w:72,h:27,base:23,fundo:'fuint',chao:[[16,19],[10,23],[10,21],[16,23],[6,99],[14,23]],inicio:[62,23],
 madeira:[[0,12,12,1],[0,13,1,6]],linhas:[[0,12,12,12,12,13,1,13]],tabuas:[[1,13,10,6]],esconde:[1,13,10,6,2,'ParedeFeiticeiro','BauSotao',1],
 plats:[['grade',41,18],['grade',30,16],['grade',19,15]],
 enf:[['braseiro',67,23,.9],['armaduras',47,23,.8],['altar',31,21,.7],['braseiro',14,19,.8]],
 objs:[orbe('Orbe1',50,20.5,-13,0,3.4),orbe('Orbe2',46,14.5,-12,0,3.6,1.1),orbe('Orbe3',34,18.4,-14,0,3.8,.6),orbe('Orbe4',17.5,20,0,-8,2.8),
  ['escuro','Breu',0,0,['tamanho = Vector2(4608, 1728)','luzes = Array[Vector3]([Vector3(4288, 1330, 190), Vector3(896, 1080, 190)])']]],
 onde:{Queda:[55,29.3,0,{tamanho:'Vector2(384, 192)'}],ParedeFeiticeiro:[10.4,19],BauSotao:[4.5,19]},tira:['Esconderijo'],
 inimigos:[['samurai',43,23],['sombra',31,21],['sombra',21,23]],
 entradas:[['Buraco',61,23]],muros:[['ParedeEsquerda',-.5,-40,28],['ParedeDireita',72.5,-40,28]]});
// muralha quebrada em três alturas; os vãos do meio pedem pulo duplo com esquiva
refaz('FU12',{w:72,h:41,base:37,fundo:'fucas',chao:[[10,23],[14,37],[8,23],[15,37],[9,22],[6,37],[10,23]],inicio:[2,23],
 plats:[['laje',11,32],['laje',18,28],['laje',33,32],['laje',41,27],['laje',56.5|0,32],['laje',57,27],['telhinha',5,18],['telhinha',14,14],['telhinha',25,13],['telhinha',38,14],['telhinha',50,17]],
 enf:[['braseiro',7,23,.9],['armaduras',26,23,.8],['braseiro',50,22,.9],['morta',67,23,.8],['armaduras',21,37,.8],['altar',44,37,.8]],
 objs:[espinho(13.5,37,3),espinho(37,37,4)],
 inimigos:[['samurai',29,23],['sombra',21,37],['sombra',34,37],['brutamontes',52,22],['monge',27.5,13],['arqueiro',40.5,14],['lanceiro',66,23]],
 entradas:[['Oeste',2,23],['Leste',70,23]],muros:[['ParedeEsquerda',-.5,24,41],['ParedeDireita',72.5,24,41]],
 portas:[C('SaidaOeste',.2,'fu4','Leste'),C('SaidaLeste',71.8,'fu6','Oeste')]});
