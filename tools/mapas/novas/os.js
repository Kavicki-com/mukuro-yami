// Osaka: porto em movimento. Barris nas ladeiras, carga nas cordas, a chave lá embaixo no canal.
const {sob,forro,refaz,espinho,C,sobe,corda,barril,funda}=require('../remonta.js');
const junta=(...a)=>a.reduce((o,p)=>{for(const k in p)o[k]=[...(o[k]||[]),...p[k]];return o},{});
const M=l=>({madeira:l,linhas:l.flatMap(([x,y,w,h])=>[[x,y,x+w,y],[x,y+h,x+w,y+h],[x,y,x,y+h],[x+w,y,x+w,y+h]])});
const piso=(x,r,w,h=2,p='doca')=>({madeira:[[x,r+1,w,h]],plats:[[p,x,r,w]],linhas:[forro(x,r,w),[x,r+1,x,r+1+h,x+w,r+1+h,x+w,r+1]]});
const cume=(x,r,w,b)=>({madeira:[[x,r+1,w,b-r-1]],plats:[['telhado',x,r,w]],linhas:[forro(x,r,w),[x,r+1,x,b],[x+w,r+1,x+w,b]]});
const barco=(n,x,y,l=[])=>['barco',n,x,y,[`ate = ${x*64}.0`,...l]];
const furado=(n,x,y,s=1.5)=>barco(n,x,y,[`afunda = ${s}`]);
// barcos atracados viram degraus; o primeiro barril vem de longe, com espaço para aprender
refaz('OS1',{w:72,h:27,base:23,fundo:'os',chao:[[13,23],[19,99],[12,22],[8,99],[8,23],[5,21],[7,19]],inicio:[2,23],
 plats:[['doca',20,19],['bambu',28,15],['bambu',56,17]],
 enf:[['amarra',11.5,23,1],['barris',5,23,1],['guindaste',37,22,1],['amarra',42.5,22,.9],['pilha',55,23,1],['pilha',69,19,.9]],
 objs:[funda('Canal1',13,19,23.6,300),funda('Canal2',44,8,23.6,300),barco('Barco1',14,23),barco('Barco2',26,23),barco('Barco3',45.5,23),barril('Barris',66,19,-1,['intervalo = 4.2'])],
 inimigos:[['capanga',23,19],['capanga',35,22],['rikishi',40,22],['lanceiroT',30.5,15],['arqueiro',58.5,17]],
 entradas:[['Oeste',2,23],['Leste',70,19]],portas:[C('SaidaOeste',.2,'po5','Leste'),C('SaidaLeste',71.8,'os2','Oeste')]});
// barracas embaixo, armazéns em cima; ferreiro e lanterna no meio da rua
refaz('OS2',{w:48,h:41,base:37,fundo:'os',chao:[[48,37]],inicio:[2,37],
 ...junta(piso(26,24,22),piso(0,19,17),piso(36,10,12),{tabuas:[[28,15,20,9],[0,12,14,7]],plats:[['viga',12,33],['viga',18,14],['telhado',0,11,15],['telhado',27,14,21]]}),
 enf:[['barraca',7,37,1],['barraca',37,37,1],['barris',43.5,37,1],['pilha',33,24,1],['barris',45,24,1],['pilha',3,19,1],['amarra',18,37,.8]],
 objs:[corda('Elevador',19,33,-11,['corda = 2300.0'])],
 onde:{Lanterna:[24,37],Cartografo:[29.5,37],Ferreiro:[13.5,37],PortaoTelhados:[45,10]},
 inimigos:[['capanga',39,24],['rikishi',7,19],['arqueiro',42,24]],
 entradas:[['Oeste',2,37],['Leste',46,37],['Alto',42.6,10]],muros:[['ParedeEsquerda',-.5,-12,27],['ParedeDireita',48.5,12,27]],
 portas:[C('SaidaOeste',.2,'os1','Leste',33,12),C('SaidaLeste',47.8,'os11','Oeste',33,12),C('SaidaAlto',47.8,'os7','Oeste',-9,39)]});
// por dentro há emboscada; por cima, arqueiros
refaz('OS11',{w:72,h:27,base:23,fundo:'os',chao:[[72,23]],inicio:[2,23],
 ...junta(cume(10,13,22,16),cume(41,13,22,16),{madeira:[[10,16,1,3],[31,16,1,3],[41,16,1,3],[62,16,1,3]],tabuas:[[10,16,22,7],[41,16,22,7]],plats:[['caixote',1,19],['bambu',5,16],['bambu',34,16],['caixa',14,19],['caixa',49,19],['bambu',64,18]]}),
 enf:[['barraca',36.5,23,1],['pilha',13,23,1],['barris',27,23,1],['pilha',45,23,1],['barris',58.5,23,1],['barris',69,23,1]],
 objs:[espinho(18,23,4,'peixe'),['acorda','Emboscada1',26,23,['perto = 210.0','tipo = "capanga"','lugares = PackedVector2Array(-230, 0, 230, 0)']],['acorda','Emboscada2',55,23,['perto = 230.0','tipo = "capanga"','lugares = PackedVector2Array(210, 0)']]],
 inimigos:[['capanga',37,23],['carregador',50,23],['rikishi',66,23],['arqueiro',27,13],['lanceiroT',47,13],['arqueiro',58,13]],
 entradas:[['Oeste',2,23],['Leste',70,23]],portas:[C('SaidaOeste',.2,'os2','Leste'),C('SaidaLeste',71.8,'os3','Oeste')]});
// ladeira: os carregadores jogam barris de cima, e o barril também derruba inimigo
refaz('OS3',{w:96,h:27,base:23,fundo:'os',chao:[[14,23],[18,22],[16,20],[16,18],[16,16],[16,14]],inicio:[2,23],
 plats:[['bambu',18,18],['bambu',35,15],['doca',50,13],['bambu',68,11],['bambu',84,10]],
 enf:[['barris',6,23,1],['barraca',24,22,1],['pilha',46,20,.9],['guindaste',60,18,1],['barris',78,16,1],['pilha',92.5,14,1]],
 objs:[barril('Barris',88,14,-1,['intervalo = 3.6','dura = 12.0','alcance = 3200.0']),espinho(40,20,3,'peixe'),espinho(72,16,3,'peixe')],
 inimigos:[['capanga',22,22],['capanga',44,20],['carregador',58,18],['arqueiro',54,13],['rikishi',68,16],['carregador',82,14],['arqueiro',70.5,11]],
 entradas:[['Oeste',2,23],['Leste',94,14],['Telhado',28,22]],portas:[C('SaidaOeste',.2,'os11','Leste'),C('SaidaLeste',95.8,'os4','Alto')]});
// dois elevadores de carga: troca-se de um para o outro no meio do poço
refaz('OS4',{w:24,h:54,base:49,fundo:'os',chao:[[24,49]],inicio:[2,10],
 ...junta(piso(0,10,9),piso(20,10,4),piso(0,33,7),piso(20,24,4),{plats:[['bambu',0,6],['bambu',4,2]]}),
 enf:[['pilha',2.5,33,.9],['barris',5,49,1],['barris',7.8,10,.8],['amarra',12.5,49,.9]],
 objs:[corda('Elevador1',8,47,-15,['corda = 2200.0']),corda('Elevador2',14,34,-21,['corda = 900.0','comeco = 0.5'])],
 onde:{Jizo:[21,49]},
 inimigos:[['capanga',4.5,33],['arqueiro',22,24],['capanga',16,49]],
 entradas:[['Alto',2,10],['Leste',21.8,10],['Baixo',2,49],['Telhado',6.5,2]],muros:[['ParedeEsquerda',-.5,11,45],['ParedeDireita',24.5,11,54]],
 portas:[C('SaidaAlto',.2,'os3','Leste',-10,40),C('SaidaLeste',23.8,'os6','Oeste',-10,40),C('SaidaBaixo',.2,'os5','Leste',45,12),sobe('SaidaTelhado',6.5,2,'os7','Baixo',6)]});
// a chave do porto está do outro lado de cascos furados: quem para, afunda
refaz('OS5',{w:96,h:27,base:23,fundo:'os',chao:[[14,23],[26,99],[12,22],[28,99],[16,23]],inicio:[94,23],
 plats:[['doca',56,18],['bambu',26,18]],
 enf:[['barcao',9,23,.9],['amarra',12.5,23,1],['pilha',50,22,1],['amarra',41.5,22,.9],['barris',86,23,1],['amarra',81.5,23,1]],
 objs:[funda('Canal1',14,26,23.6,300),funda('Canal2',52,28,23.6,300),['barco','Barco1',14.4,23,[`ate = ${34.6*64}`,'velocidade = 130.0']],['barco','Barco2',52.4,23,[`ate = ${74.6*64}`,'velocidade = 130.0']]],
 onde:{BauChave:[7,23],PortaoDoBarco:[3,23]},
 inimigos:[['rikishi',45,22],['capanga',88,23],['arqueiro',60,18],['lanceiroT',28.5,18],['capanga',11,23]],
 entradas:[['Leste',93.8,23],['Oeste',5,23]],portas:[C('SaidaLeste',95.8,'os4','Baixo'),C('SaidaOeste',.2,'os8','Leste')]});
// o mini chefe vigia a porta da arena, com barris vindo dos dois lados
refaz('OS6',{w:72,h:27,base:23,fundo:'os',chao:[[37,23],[7,19],[28,23]],inicio:[2,23],
 ...junta(M([[18,17,11,1],[28,18,1,5]]),{tabuas:[[18,17,10,6]],plats:[['telhado',18,16],['caixa',12,19],['bambu',30,11]]}),
 enf:[['barraca',7,23,1],['barris',32,23,1],['guindaste',50,23,1],['pilha',39.5,19,.9]],
 objs:[barril('BarrisDireita',65,23,-1,['intervalo = 6.0','comeco = 3.0','alcance = 1500.0'])],
 capa:[18,17,11,6],onde:{ParedeTabuas:[19,23],BauDocas:[25,23],Esconderijo:[18,17,0],PortaoDaArena:[68.4,23],MiniChefe:[57,23]},
 inimigos:[['capanga',9,23],['arqueiro',25,16],['brutamontes',34,23]],
 entradas:[['Oeste',2,23],['Leste',66.4,23],['Cima',32.5,11]],portas:[C('SaidaOeste',.2,'os4','Leste'),C('SaidaLeste',71.8,'os9','Oeste')]});
// correr pelos telhados: cinco vãos, cada um cai numa sala diferente lá embaixo
const vao=(n,x,d,e)=>({n,x,y:29.3,w:5,h:3,d,e});
refaz('OS7',{w:192,h:27,base:26,fundo:'os',chao:[[192,99]],inicio:[5.8,19],
 ...junta(...[[0,19,20],[25,17,14],[39,14,11],[55,17,14],[69,14,13],[87,16,18],[105,13,11],[121,15,16],[137,11,10],[147,15,14],[166,18,12],[178,16,14]].map(([x,r,w])=>cume(x,r,w,27)),{plats:[['bambu',61,12],['bambu',92,11],['bambu',152,10]]}),
 enf:[['barris',16,19,.9],['pilha',36,17,.9],['pilha',58,17,.9],['guindaste',98,16,.9],['barris',124,15,.9],['pilha',158,15,.9],['barris',175,18,.9]],
 objs:[['bau','BauTelhados',154.5,10,['fragmento = "vida"']]],
 onde:{Alavanca:[8,19],PortaoMercado:[3.6,19]},
 inimigos:[['capanga',32,17],['arqueiro',45,14],['capanga',64,17],['arqueiro',76,14],['capanga',94,16],['carregador',110,13],['lanceiro',130,15],['arqueiro',142,11],['capanga',153,15],['rikishi',184,16]],
 entradas:[['Oeste',5.8,19],['Baixo',169,18],['Leste',189.8,16]],muros:[],
 portas:[C('SaidaOeste',.2,'os2','Alto'),C('SaidaLeste',191.8,'os10','Oeste'),vao('QuedaBeco2',22.5,'os3','Telhado'),vao('QuedaBeco1',52.5,'os3','Telhado'),vao('QuedaPoco2',84.5,'os4','Alto'),vao('QuedaPoco1',118.5,'os4','Leste'),vao('QuedaPoco3',163.5,'os4','Telhado')]});
// dentro do casco até o convés; do convés, o mastro
refaz('OS8',{w:48,h:27,base:23,fundo:'os',chao:[[5,23],[9,99],[34,23]],inicio:[45.8,23],
 vestir:[[0,7,4,6]],...junta(M([[0,7,4,6],[12,14,36,2]]),{tabuas:[[0,13,4,10],[4,14,44,9]],plats:[['doca',12,13,36],['caixa',22,20],['caixote',34,20]]}),
 enf:[['pilha',17,23,1],['barris',29,23,1],['pilha',42,23,.9],['barris',44,13,.9],['pilha',18,13,.9],['amarra',15,23,.9]],
 tira:['BauContas'],
 objs:[sob('Esteio1',.35,13,23,'poste'),sob('Esteio2',3.65,13,23,'poste'),funda('Agua',5,9,23.6,300),['portao','PortaoDoCais',3,23,['poder = "garca"','barra = 640.0']]],
 inimigos:[['capanga',32,23],['rikishi',20,23],['capanga',24,13],['arqueiro',40,13]],
 entradas:[['Leste',45.8,23],['Oeste',1.6,23]],muros:[['ParedeEsquerda',-.5,-40,13],['ParedeDireita',48.5,-40,14]],portas:[C('SaidaLeste',47.8,'os5','Oeste',17,10),C('SaidaOeste',.2,'mi8','Oeste',18.5,10)]});
// cais com água dos dois lados; o tremor derruba a carga pendurada
refaz('OS9',{w:72,h:27,base:23,fundo:'arena',chao:[[8,99],[56,23],[8,99]],inicio:[13,23],
 plats:[['doca',0,23],['doca',64,23],['caixa',14,19],['caixa',53,19]],
 enf:[['amarra',12.7,23,.9],['amarra',59.3,23,.9]],
 objs:[funda('Mar1',0,8,24,300),funda('Mar2',64,8,24,300),...[[21,.6],[29.5,.95],[42.5,.75],[51,1.1]].map(([x,a],i)=>['carga','Carga'+(i+1),x,14,[`atraso = ${a}`]])],
 onde:{PortaoEntrada:[10,23],PortaoDeHimeji:[62,23],Oiwa:[48,23],CenaAntes:[0,19.25,0],CenaDepois:[0,19.25,0]},
 entradas:[['Oeste',13,23],['Leste',66.4,23]],portas:[C('SaidaOeste',.2,'os6','Leste'),C('SaidaLeste',71.8,'os12','Oeste')]});
// pilhas de arroz longe demais para o pulo duplo sozinho
refaz('OS10',{w:48,h:27,base:26,fundo:'os',fundos:[['vi_celeiro',26,1.35,.9]],chao:[[48,99]],inicio:[2,16],
 ...junta(M([[0,0,48,2]]),piso(0,16,7,10,'caixa'),piso(23,16,6,10,'caixa'),piso(41,13,7,13,'caixa')),
 enf:[['barris',4.8,16,.9],['barris',26,16,.9],['pilha',45.6,13,1,0,1]],
 tira:['BauAljava'],objs:[['bau','BauYumi',45.5,13,['arma = "yumi"']]],
 inimigos:[['capanga',27,16],['arqueiro',42.5,13]],
 entradas:[['Oeste',2,16]],muros:[['ParedeDireita',48.5,-40,28]],portas:[C('SaidaOeste',.2,'os7','Leste'),{n:'Queda',x:24,y:29.3,w:50,h:3,d:'os6',e:'Cima'}]});
// o Buda vem antes do vão: a saída é usar o que ele ensina
refaz('OS12',{w:48,h:27,base:23,fundo:'os',chao:[[25,23],[17,99],[6,23]],inicio:[2.5,23],
 enf:[['amarra',23.5,23,1],['barris',4.5,23,.9],['toro',20,23,1],['toro',7.5,23,1],['amarra',43.4,23,1]],
 objs:[funda('Mar',25,17,23.6,300)],
 onde:{Buda:[13.5,23]},
 entradas:[['Oeste',2.5,23],['Leste',45.5,23]],portas:[C('SaidaOeste',.2,'os9','Leste'),C('SaidaLeste',47.8,'ko1','Oeste')]});
