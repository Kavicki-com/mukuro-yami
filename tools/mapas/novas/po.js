// Ponte da névoa: tabuleiro em cima, rio embaixo. Cair leva ao rio, que é outro caminho.
const {refaz,espinho,C,sobe,cai,estaca,funda}=require('../remonta.js');
const nev=(w,h,d,l=[])=>['nevoa','Nevoa',-3,-3,[`tamanho = Vector2(${(w+6)*64}, ${h*64+200})`,`densa = ${d}`,...l]];
const barco=(n,x,ate,y,l=[])=>['barco',n,x,y,[`ate = ${ate*64}.0`,...l]];
const seq=(n,x,r,ate,l)=>estaca(n,x,r,'po',ate,l);
// a ponte perde tábuas enquanto a luta com o mini chefe dura
refaz('PO1',{w:72,h:27,base:19,fundo:'po',chao:[[12,19],[60,99]],inicio:[2,19],
 plats:[['viga',12,19],['viga',28,19],['viga',44,19],['viga',61,19],['prancha',46,14],['prancha',54,11]],
 enf:[['poste',4,19,1],['guarda',8,19,1],['rede',30.5,19,1],['poste',69,19,1],['guarda',49,19,1]],
 objs:[funda('Rio',12,43,24,300),funda('Rio2',61,11,24,300),seq('Tabua1',23,19,27,['chefe = NodePath("../MiniChefe")','fracao = 0.7']),seq('Tabua2',39,19,27,['chefe = NodePath("../MiniChefe")','fracao = 0.4']),
  ['tampa','AlcapaoDaPonte',55,19,['largura = 384.0','chave = "atalho_po8"']],nev(72,27,.3)],
 onde:{MiniChefe:[34,19]},
 inimigos:[['lanceiro',17,19],['fantasma',50,18],['lanceiroT',57,11],['lanceiro',67,19]],
 entradas:[['Oeste',2,19],['Leste',70,19],['Andaime',63,19]],
 portas:[C('SaidaOeste',.2,'ch5','Leste'),C('SaidaLeste',71.8,'po2','Oeste'),{n:'Queda',x:58,y:23,w:5.6,h:2,d:'po8',e:'Cima'}]});
// duas linhas: a de cima é rápida e frágil, a de baixo é firme e tem inimigos; cair dá no rio
refaz('PO2',{w:96,h:27,base:26,fundo:'po',chao:[[96,99]],inicio:[2,19],
 plats:[['viga',0,19],['pier',13,16],['prancha',16,21],['viga',26,20],['prancha',42,21],['viga',52,20],['pier',61,13],['prancha',68,21],['pier',78,20],['viga',85,19]],
 enf:[['poste',3,19,1],['guarda',29,20,1],['rede',35,20,1],['guarda',56,20,1],['poste',93,19,1]],
 objs:[seq('Tabua1',21,13,27,['aguenta = 0.45']),seq('Tabua2',29,12,27,['aguenta = 0.45']),seq('Tabua3',37,13,27,['aguenta = 0.4']),seq('Tabua4',45,12,27,['aguenta = 0.4']),seq('Tabua5',53,13,27,['aguenta = 0.4']),seq('Tabua6',69,13,27,['aguenta = 0.4']),seq('Tabua7',77,14,27,['aguenta = 0.4']),nev(96,27,.35)],
 inimigos:[['lanceiro',32,20],['fantasma',44.5,18],['samurai',58,20],['arqueiro',63.5,13],['capanga',89,19],['lanceiro',71,21]],
 entradas:[['Oeste',2,19],['Leste',94,19]],
 portas:[C('SaidaOeste',.2,'po1','Leste'),C('SaidaLeste',95.8,'po3','Alto'),{n:'Queda',x:48,y:29.3,w:100,h:3,d:'po6',e:'Queda'}]});
// cinco telas: tabuleiro, torre de pedra com a lanterna, rio; no alto, o portão da vigia
refaz('PO3',{w:48,h:68,base:63,fundo:'po',chao:[[14,63],[4,99],[12,45],[5,99],[13,63]],inicio:[2,33],
 plats:[['viga',0,33],['viga',37,23],['pier',8,59],['pier',2,55],['pier',9,51],['pier',13,48],['pier',36,59],['pier',41,55],['pier',35,50],
  ['pedra',20,41],['pier',13,37],['pier',14,29],['prancha',22,26]],
 enf:[['poste',3,33,1],['rede',28.6,45,.9],['bote',5,63,1],['junco',11,63,.9],['junco',45,63,1],['poste',39.5,23,1],['guarda',21,45,.8]],
 objs:[funda('Rio1',14,4,63.45,300),funda('Rio2',30,5,63.45,300),seq('Tabua1',31,25,63),seq('Tabua2',30,41,63),nev(48,68,.3)],
 onde:{Lanterna:[24,45],Cartografo:[27,45],PortaoDaVigia:[45,23],CenaPonte:[10,30.25,0]},
 inimigos:[['lanceiroT',38,50],['fantasma',12,61]],
 entradas:[['Alto',2,33],['Rio',2,63],['Leste',46,63],['Vigia',42.6,23]],muros:[['ParedeEsquerda',-.5,35,54],['ParedeEsquerda2',-.5,-12,14],['ParedeDireita',48.5,25,54]],
 portas:[C('SaidaAlto',.2,'po2','Leste',24,20),C('SaidaRio',.2,'po6','Leste',60,12),C('SaidaLeste',47.8,'po4','Oeste',60,12),C('SaidaVigia',47.8,'po7','Oeste',5,40)]});
// a névoa esconde barco e gente; o guizo avisa de onde vêm
refaz('PO4',{w:96,h:27,base:23,fundo:'po',chao:[[12,23],[24,99],[10,22],[26,99],[10,22],[14,23]],inicio:[2,23],
 plats:[['pedra',23,19],['pedra',57,22],['pedra',62,18],['pier',76,18]],
 enf:[['bote',7,23,1],['junco',10.5,23,.9],['poste',38,22,1],['junco',44,22,.9],['rede',74,22,1],['junco',84,23,1],['poste',93,23,1]],
 objs:[funda('Rio1',12,24,23.6,300),funda('Rio2',46,26,23.6,300),barco('Barco1',13,30,23.1),barco('Barco2',47,51.5,23.1,['velocidade = 70.0']),barco('Barco3',66.5,62.5,23.1,['velocidade = 60.0','espera = 1.6']),espinho(80,22+0,2),nev(96,27,.82,['sinos = true'])],
 onde:{Jizo:[43.5,22]},
 inimigos:[['fantasma',26,20],['lanceiro',40,22],['fantasma',59.5,20],['lanceiro',77,22],['fantasma',88,23],['lanceiroT',78.5,18]],
 falas:[[8,'Escuta os guizos. Quem está escondido faz barulho.',3.5]],
 entradas:[['Oeste',2,23],['Leste',94,23]],portas:[C('SaidaOeste',.2,'po3','Leste'),C('SaidaLeste',95.8,'po9','Oeste')]});
// andaimes de três alturas, que cedem com o Mukuro e com inimigo grande
const P=['pesados = true','aguenta = 0.7','volta = 5.0'];
refaz('PO5',{w:72,h:41,base:36,fundo:'po',chao:[[13,36],[46,37],[13,36]],inicio:[2,36],
 plats:[['prancha',33,32],['viga',30,28],['prancha',33,23]],
 enf:[['poste',4,36,1],['guarda',9,36,1],['caixotes',30.5,37,1],['rede',42,37,1],['poste',62,36,1]],
 objs:[seq('Andaime1',17,33,37,P),seq('Andaime2',25,33,37,P),seq('Andaime3',42,33,37,P),seq('Andaime4',50,33,37,P),seq('Andaime5',21,28.5,37,P),seq('Andaime6',45,28.5,37,P),seq('Andaime7',26,24,37,P),seq('Andaime8',41,24,37,P),espinho(56,37,2)],
 onde:{PortaoDeOsaka:[68.5,36]},
 inimigos:[['veterano',27,37],['lanceiro',36,28],['arqueiro',36,23],['lanceiro',48,37],['brutamontes',44,37,2],['samurai',22,37,2],['lanceiro',36,32,2]],
 entradas:[['Oeste',2,36],['Leste',70,36]],portas:[C('SaidaOeste',.2,'po9','Leste',20,40),C('SaidaLeste',71.8,'os1','Oeste',20,40)]});
// barcos em sentidos opostos: troca-se de barco no meio, com lanceiro no píer
refaz('PO6',{w:96,h:27,base:23,fundo:'po',chao:[[12,23],[32,99],[10,22],[28,99],[14,23]],inicio:[47,22],
 plats:[['pier',65.5|0,19],['pier',70,16],['pedra',26,19]],
 enf:[['bote',6,23,1],['rede',9.8,23,.9],['poste',46,22,1],['guarda',51.5,22,.9],['bote',89,23,1],['junco',84,23,.9],['poste',93,23,1]],
 objs:[funda('Rio1',12,32,23.6,300),funda('Rio2',54,28,23.6,300),barco('Barco1',38.5,30,23.1),barco('Barco2',12.5,23.5,23.1),barco('Barco3',54.5,63,23.1),barco('Barco4',76.5,69,23.1),nev(96,27,.35)],
 inimigos:[['lanceiro',50,22],['fantasma',31,20],['fantasma',72,20],['lanceiro',87,23],['arqueiro',72.5,16]],
 entradas:[['Queda',47,22],['Leste',94,23],['Oeste',2,23]],
 portas:[C('SaidaOeste',.2,'po8','Leste'),C('SaidaLeste',95.8,'po3','Rio')]});
// a torre é lisa: só com a garra do corvo
refaz('PO7',{w:48,h:27,base:23,fundo:'po',chao:[[14,23],[7,13],[7,23],[20,4]],inicio:[2,23],
 enf:[['poste',4,23,1],['guarda',10,23,1],['vigia',34,4,1],['rede',45.4,4,1,0,1]],
 onde:{BauEma:[45.5,4]},
 inimigos:[['fantasma',8,21],['fantasma',24.5,18],['lanceiro',36,4]],
 entradas:[['Oeste',2,23]],muros:[['ParedeDireita',48.5,-30,28]],portas:[C('SaidaOeste',.2,'po3','Vigia')]});
// andaimes podres até o fragmento; a alavanca abre o alçapão da cabeceira
refaz('PO8',{w:48,h:27,base:23,fundo:'po',chao:[[34,99],[14,23]],inicio:[46,23],
 plats:[['pier',38,19],['pier',13,13],['viga',28,5]],
 enf:[['bote',42,23,1],['junco',36,23,.9],['rede',30.4,5,1,0,1],['poste',44.5,23,.9]],
 objs:[funda('Rio',0,34,23.6,300),seq('Tabua1',29,16,27),seq('Tabua2',21,14,27),seq('Tabua3',4,10,27),seq('Tabua4',11,8,27,['aguenta = 0.45']),seq('Tabua5',19,6,27,['aguenta = 0.45']),
  ['alavanca','AlavancaDoAlcapao',37.6,5,['chave = "atalho_po8"','recado = "O alçapão da cabeceira se abriu."']],nev(48,27,.4)],
 onde:{BauAndaime:[30.5,5]},
 inimigos:[['lanceiroT',15.5,13],['fantasma',24,18],['lanceiro',41,23]],
 falas:[[44,'Tábua podre. Não para em cima de nenhuma.',2.5]],
 entradas:[['Leste',46,23],['Cima',35.5,5]],muros:[['ParedeEsquerda',-.5,-40,28]],
 portas:[C('SaidaLeste',47.8,'po6','Oeste'),sobe('SaidaAlto',34,5,'po1','Andaime',5)]});
// juncos escondem estacas e emboscadas; a pedra da Sakura pede um salto a partir do barco
refaz('PO9',{w:72,h:27,base:23,fundo:'po',chao:[[12,23],[18,99],[10,22],[14,99],[18,23]],inicio:[2,23],
 plats:[['pedra',18,19],['pedra',24,15]],
 enf:[['junco',6,23,1.1],['junco',10,23,1],['junco',32,22,1.1],['junco',35,22,1],['junco',38,22,1.1],['junco',57,23,1.1],['junco',60.5,23,1.2,0,1],['junco',63,23,1.1,1,1],['bote',68,23,1]],
 objs:[funda('Rio1',12,18,23.6,300),funda('Rio2',40,14,23.6,300),barco('Barco1',12.5,24.5,23.1),barco('Barco2',40.5,48.5,23.1),espinho(60,23,3),
  ['acorda','Emboscada1',35,22,['perto = 230.0','tipo = "lanceiro"','lugares = PackedVector2Array(-190, 0, 190, 0)']],['acorda','Emboscada2',57,23,['perto = 240.0','tipo = "capanga"','lugares = PackedVector2Array(-90, 0)']],nev(72,27,.45)],
 onde:{BauPedra:[26.5,15]},
 inimigos:[['fantasma',22,21],['samurai',66,23],['fantasma',47,20]],
 falas:[[5,'Fica pertinho de mim. Não dá para ver a outra margem.',3.5]],
 entradas:[['Oeste',2,23],['Leste',70,23]],portas:[C('SaidaOeste',.2,'po4','Leste'),C('SaidaLeste',71.8,'po5','Oeste')]});
