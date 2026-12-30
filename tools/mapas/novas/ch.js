// Casa de chá: uma casa inteira empilhada, da adega ao telhado.
const {forro,refaz,espinho,C,sobe,cai,agua}=require('../remonta.js');
// bloco de madeira com contorno; piso = madeira com o assoalho em cima; cumeeira = o mesmo com telha
const M=l=>({madeira:l,linhas:l.flatMap(([x,y,w,h])=>[[x,y,x+w,y],[x,y+h,x+w,y+h],[x,y,x,y+h],[x+w,y,x+w,y+h]])});
const junta=(...a)=>a.reduce((o,p)=>{for(const k in p)o[k]=[...(o[k]||[]),...p[k]];return o},{});
const piso=(x,r,w,h=2)=>({madeira:[[x,r+1,w,h]],plats:[['galeria',x,r,w]],linhas:[forro(x,r,w),[x,r+1,x,r+1+h,x+w,r+1+h,x+w,r+1]]});
const cume=(x,r,w,b)=>({madeira:[[x,r+1,w,b-r-1]],plats:[['telha',x,r,w]],linhas:[forro(x,r,w),[x,r+1,x,b],[x+w,r+1,x+w,b]]});
// lago com pedras embaixo; em cima a varanda evita a luta, mas tem tábuas que cedem
refaz('CH1',{w:72,h:27,base:23,fundo:'ch',chao:[[12,23],[22,99],[8,23],[6,22],[24,23]],inicio:[2,23],
 plats:[['pedra',15,23],['pedra',23,22],['sotao',6,19],['galeria',12,16],['galeria',23,16],['galeria',34,15],['galeria',45,15]],
 enf:[['bonsai',4,23,1],['toro',9.5,23,1],['bonsai',38,23,1],['toro',44.5,22,1],['toro',58,23,1],['bonsai',66,23,1.1]],
 objs:[agua('Agua',12,22,23.45),cai('Varanda1',18,16,'ch',['solta']),cai('Varanda2',29,16,'ch',['solta']),cai('Varanda3',40,15,'ch',['solta']),espinho(50,23,3)],
 inimigos:[['samurai',38,23],['lanceiro',45,22],['capanga',56,23],['naginata',62,23],['arqueiro',48.5,15],['capanga',26,16]],
 entradas:[['Oeste',2,23],['Leste',70,23]],portas:[C('SaidaOeste',.2,'vi5','Leste'),C('SaidaLeste',71.8,'ch2','Oeste')]});
// dois mezaninos sobre a lanterna; fundos e telhado à vista, só com o pulo duplo
refaz('CH2',{w:48,h:41,base:38,fundo:'ch',fundos:[['ch_salao',37,1.35,.865],['ch_andar',20,1.35,.865]],chao:[[48,38]],inicio:[2,37],
 ...junta(M([[0,0,20,2],[28,0,20,2]]),piso(0,10,12),piso(36,10,12),{plats:[['galeria',0,37,48],['prateleira',28,33],['galeria',6,29,18],['sotao',14,24],['galeria',24,20,18],['prateleira',29,15],['sotao',18,16],['sotao',13,13],['tatami',21,11],['sotao',21,4]]}),
 enf:[['armario',41,37,1.1],['biombo',8.5,37,1],['caixotes',44,20-0,.001]].slice(0,2),
 onde:{Lanterna:[16.5,37],Cartografo:[11,37],Velhinha:[22,37],PortaoGuardas:[45,10],PortaoFundos:[3.4,10]},
 entradas:[['Oeste',2,37],['Leste',46,37],['Alto',42.6,10],['Fundos',5.8,10],['Telhado',23.5,4]],muros:[['ParedeEsquerda',-.5,12,27],['ParedeDireita',48.5,12,27]],
 portas:[C('SaidaOeste',.2,'ch1','Leste',33,12),C('SaidaLeste',47.8,'ch3','Oeste',33,12),C('SaidaAlto',47.8,'ch6','Oeste',-9,39),C('SaidaFundos',.2,'ch7','Leste',-9,39),sobe('SaidaTelhado',24,4,'ch9','Buraco',8)]});
// luta entre prateleiras: vai por cima, volta por baixo, e o alçapão engole quem for empurrado
refaz('CH3',{w:72,h:27,base:24,fundo:'ch',fundos:[['ch_cozinha',23,1.02,.865],['ch_cozinha',10,1.02,.865]],chao:[[8,24],[6,99],[58,24]],inicio:[2,10],
 ...junta(M([[0,0,72,1],[70,1,2,22],[0,15,2,8]]),piso(0,10,56),{plats:[['galeria',0,23,8],['galeria',14,23,58],['prateleira',9,6],['prateleira',26,6],['prateleira',43,6],['caixas',57,15],['prateleira',61,19],['prateleira',26,19],['prateleira',42,18]]}),
 enf:[['armario',5,10,1],['fogao',21,10,1],['caixotes',38,10,.9],['armario',53.5,10,1],['fogao',36.5,23,1.1],['caixotes',67,23,1],['armario',54,23,1],['caixotes',4,23,.9]],
 objs:[espinho(48,23,2),['bau','BauLeque',59.5,15,['arma = "tessen"']]],
 inimigos:[['samurai',16,10],['naginata',31,10],['capanga',47,10],['naginata',56,23],['samurai',38,23],['capanga',22,23],['arqueiro',30,19]],
 entradas:[['Oeste',2,10],['Alcapao',17,23]],
 portas:[C('SaidaOeste',.2,'ch2','Leste',4,18),{n:'Queda',x:11,y:29.3,w:6,h:3,d:'ch4',e:'Alcapao'}]});
// caixas empilhadas: passa por baixo de uma, por cima da outra; o fragmento atrás da parede falsa do alto
refaz('CH4',{w:72,h:27,base:23,fundo:'ch',fundos:[['ch_porao',23,1.3,.865],['ch_porao',10,1.02,.865]],chao:[[72,23]],inicio:[11,5],
 ...junta(M([[0,0,8,2],[14,0,58,2],[0,2,2,21],[18,2,3,14],[29,10,4,13],[45,6,16,2],[59,8,2,7],[45,14,14,1],[54,20,4,3]]),
 {plats:[['sotao',8,5],['caixas',3,11],['sotao',8,8],['caixas',8,15],['caixas',3,19],['caixas',22,19],['caixas',24,15],['sotao',22,12],['caixas',34,20],['caixas',37,16],['sotao',38,13],['galeria',45,13,14],['caixas',48,20],['caixas',64,19]]}),
 enf:[['armario',14.5,23,1],['caixotes',26.3,23,.9],['caixotes',42,23,1],['armario',62.5,23,1],['caixotes',31,10,.8],['caixotes',68,23,.9]],
 objs:[espinho(58,23,2)],
 onde:{ParedeAdega:[46,13],BauAdega:[54,13],Esconderijo:[45,8,0]},
 inimigos:[['capanga',11,23],['rato',24,23],['lanceiro',39,23],['naginata',49,23],['capanga',65,23],['rato',36,23]],
 entradas:[['Alcapao',10.5,5],['Leste',70,23]],portas:[sobe('SaidaAlto',11,5,'ch3','Alcapao',6),C('SaidaLeste',71.8,'ch8','Oeste')]});
// sem luz: a Hotaru clareia, e as estacas só aparecem perto dela
refaz('CH8',{w:72,h:27,base:23,fundo:'ch',fundos:[['ch_porao',25,1.3,.865],['ch_porao',10,1.02,.865]],chao:[[12,23],[10,25],[12,23],[8,21],[10,25],[20,23]],inicio:[2,23],
 ...junta(M([[0,0,72,2]]),{plats:[['caixas',8,19],['galeria',15,16],['prateleira',25,14],['sotao',37,14],['galeria',46,17],['caixas',56,19]]}),
 enf:[['toro',4.5,23,1],['armario',24.5,23,1],['toro',38.5,21,1],['caixotes',33,23,.8],['armario',60,23,1],['toro',68,23,1]],
 objs:[espinho(14,25,5),espinho(28,23,3),espinho(43.5,25,6),espinho(63,23,2),['escuro','Breu',0,0,['tamanho = Vector2(4608, 1728)','luzes = Array[Vector3]([Vector3(288, 1330, 170), Vector3(2464, 1200, 170), Vector3(4352, 1330, 170)])']]],
 inimigos:[['capanga',26,23],['naginata',37,21],['lanceiro',58,23],['capanga',66,23],['rato',19,16]],
 entradas:[['Oeste',2,23],['Leste',70,23]],portas:[C('SaidaOeste',.2,'ch4','Leste'),C('SaidaLeste',71.8,'ch5','Oeste')]});
// seis telas de subida, com um guarda em cada patamar; o Jizō fica no fundo, fora do caminho
refaz('CH5',{w:24,h:81,base:73,fundo:'ch',fundos:[['ch_porao',78,1.2,.865],['ch_porao',63,1.03,.865],['ch_andar',50,1.03,.865],['ch_andar',38,1.03,.865],['ch_andar',26,1.03,.865],['ch_andar',13,1.03,.865]],chao:[[16,73],[8,78]],inicio:[2,73],
 ...junta(piso(12,61,12),piso(0,49,12),piso(12,37,12),piso(0,25,12),piso(0,12,9),piso(17,7,7),{plats:[['caixas',2,69],['sotao',7,65],['sotao',18,57],['caixas',1,45],['sotao',18,33],['sotao',14,21],['caixas',11,17],['sotao',11,9],['caixas',16,76]]}),
 enf:[['caixotes',11,73,.9],['armario',22,61,1],['caixotes',2.5,49,.9],['armario',21.5,37,1],['caixotes',2.5,25,.8],['caixotes',18.5,78,.7]],
 objs:[cai('Degrau1',13,53,'ch'),cai('Degrau2',6,41,'ch'),cai('Degrau3',13,29,'ch'),espinho(17,61,2),espinho(5,25,2)],
 onde:{Jizo:[21.5,78],PortaoDaPonte:[21.3,7]},
 inimigos:[['capanga',10,73],['lanceiro',20.5,61],['lanceiro',7,49],['naginata',17,37],['lanceiro',9,25],['arqueiro',20.5,33],['rato',18.5,78]],
 entradas:[['Oeste',2,73],['Alto',2.4,12],['Leste',19.2,7]],muros:[['ParedeEsquerda',-.5,14,61],['ParedeDireita',24.5,9,82]],
 portas:[C('SaidaOeste',.2,'ch8','Leste',68,13),C('SaidaAlto',.2,'ch10','Leste',-8,40),C('SaidaLeste',23.8,'po1','Oeste',-12,38)]});
// a ponte cruza por cima, o Buda fica no fundo do pátio; a saída curta pede o poder, a escada longa não
refaz('CH10',{w:72,h:27,base:24,fundo:'ch',chao:[[12,12],[38,24],[5,20],[5,16],[12,12]],inicio:[69.5,12],
 plats:[['galeria',17,12],['pedra',17,16],['pedra',13,20],['galeria',49,12],['sotao',45,16]],
 enf:[['bonsai',6,12,1],['toro',10.5,12,1],['toro',28,24,1],['toro',44,24,1],['bonsai',25,24,1.1],['bonsai',66,12,1],['toro',61.5,12,1]],
 onde:{Buda:[36,24]},
 entradas:[['Oeste',2.5,12],['Leste',69.5,12]],portas:[C('SaidaOeste',.2,'ch6','Leste'),C('SaidaLeste',71.8,'ch5','Alto')]});
// duas levas: os biombos seguram flecha e gente, até alguém rasgar
refaz('CH6',{w:72,h:27,base:24,fundo:'ch',fundos:[['ch_andar',12.6,1.2,.865]],chao:[[72,24]],inicio:[69.5,12],
 ...junta(M([[0,0,72,1],[0,13,12,11],[60,15,12,9]]),piso(0,10,12),piso(60,12,12),{plats:[['galeria',12,23,48],['tatami',17,19],['tatami',13,15],['tatami',50,19],['tatami',54,16],['galeria',28,17,15]]}),
 enf:[['armario',9.5,10,1],['caixotes',63,12,.9],['armario',35.5,23,1.1]],
 objs:[['fachada','ParedeDoSalao',36,12.4,['z_index = -9','modulate = Color(0.62, 0.6, 0.66, 1)','largura = 4608.0','altura = 720.0']],['biombo','Biombo1',24,23,[]],['biombo','Biombo2',36,17,[]],['biombo','Biombo3',46,23,[]]],
 onde:{PortaoSalao:[3.6,10]},
 inimigos:[['veterano',28,23],['veterano',41,23],['lanceiro',20,23,2],['naginata',48.5,23,2],['arqueiro',32,17,2],['lanceiro',40,17,2]],
 entradas:[['Leste',69.5,12],['Oeste',5.8,10]],portas:[C('SaidaOeste',.2,'ch2','Alto'),C('SaidaLeste',71.8,'ch10','Oeste')]});
// saltos longos sobre o lago: o leque na ilha, o sino em cima dela, o telhado pelo alto
refaz('CH7',{w:48,h:14,base:10,fundo:'ch',chao:[[12,10],[22,99],[14,10]],inicio:[45.5,10],
 plats:[['galeria',2,3],['pedra',21,9],['sotao',36,4]],
 enf:[['toro',9.5,10,1],['bonsai',43,10,1],['biombo',5,3,.8,0,1],['toro',35.5,10,1]],
 objs:[agua('Agua',12,22,10.45)],onde:{BauSino:[5,3]},tira:['BauLeque'],
 inimigos:[['fantasma',28,6]],
 entradas:[['Leste',45.5,10],['Telhado',38.5,4]],muros:[['ParedeEsquerda',-.5,-30,16]],portas:[C('SaidaLeste',47.8,'ch2','Fundos'),sobe('SaidaTelhado',38.5,4,'ch9','Fundos',6)]});
// cumeeiras com arqueiros; do vão se cai de volta no salão ou nos fundos
refaz('CH9',{w:96,h:14,base:13,fundo:'ch',chao:[[96,99]],inicio:[74,6],
 ...junta(cume(0,9,20,14),cume(26,7,16,14),cume(48,10,14,14),cume(68,6,12,14),cume(86,8,10,14)),
 enf:[['caixotes',2.5,9,.8],['caixotes',91.8,8,.8,0,1]],
 tira:['ParedeAdega','Esconderijo'],onde:{BauTsuru:[92,8]},
 inimigos:[['arqueiro',31,7],['arqueiro',78,6],['naginata',56,10],['capanga',10,9],['samurai',89,8]],
 entradas:[['Buraco',73,6],['Fundos',38,7]],muros:[['ParedeEsquerda',-.5,-40,20],['ParedeDireita',96.5,-40,20]],
 portas:[{n:'QuedaFundos',x:23,y:16,w:50,h:3,d:'ch7',e:'Telhado'},{n:'Queda',x:73,y:16,w:50,h:3,d:'ch2',e:'Telhado'}]});
