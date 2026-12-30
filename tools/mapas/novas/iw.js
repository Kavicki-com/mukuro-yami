// Iwakuni: os arcos da ponte por cima, o rio cheio por baixo. A correnteza leva as jangadas, e quem controla a altura controla a luta.
const {junta,macico:M,pisos,refaz,espinho,C,sobe,funda,cai,vento,mare,abismo,sob}=require('../remonta.js');
const piso=pisos('ponte');
const jang=(n,x,ate,r,c=0,v=130)=>['jangada',n,x,r,[`ate = ${ate*64}.0`,`velocidade = ${v}.0`,`comeco = ${c}`]];
const agitada=(n,x,w,y,e)=>{const o=funda(n,x,w,y,300);o[4].push(`esforco = ${e}`);return o};
const veuDeitado=(n,x,w,r)=>['veu',n,x+w/2,r,['deitado = true',`comprimento = ${w*64}.0`]];
// as jangadas descem com a correnteza e afundam no fim: pular antes
refaz('IW1',{w:72,h:27,base:23,fundo:'iw',chao:[[12,23],[16,99],[10,22],[18,99],[16,23]],inicio:[2,23],
 plats:[['torre',43,15],['pedra',29,18],['torre',33,14]],
 enf:[['iwposte',4,23,1],['iwjunco',9.5,23,1],['iwguarda',33,22,.9],['iwjunco',59,23,1],['iwposte',66,23,1]],
 objs:[funda('Rio',12,16,23.6,300),funda('RioN',38,18,23.6,300),jang('Jangada1',12.4,22.6,23.1,0),jang('Jangada2',12.4,22.6,23.1,.5),jang('Jangada3',38.4,50.6,23.1,.2,150),jang('Jangada4',38.4,50.6,23.1,.7,150)],
 inimigos:[['discipulo',31,22],['samurai',35,22],['arqueiro',45.5,15],['discipulo',61,23],['naginata',66,23]],
 entradas:[['Oeste',2,23],['Leste',70,23]],portas:[C('SaidaOeste',.2,'on13','Leste'),C('SaidaLeste',71.8,'iw2','Oeste')]});
// a lanterna entre dois caminhos: arcos em cima, pedras embaixo
refaz('IW2',{w:48,h:41,base:37,fundo:'iw',chao:[[48,37]],inicio:[2,17],
 ...junta(piso(0,17,12,3),piso(36,17,12,3),{plats:[['ponte',14,16],['ponte',21,15],['ponte',28,16],['pedra',11,33],['pedra',17,29],['pedra',10,25],['pedra',16,21],['pedra',33,33],['pedra',27,29],['pedra',34,25],['pedra',28,21]]}),
 enf:[['iwguarda',4,17,.9],['iwposte',44,17,1],['iwjunco',9,37,1],['iwposte',27,37,1],['iwguarda',41,37,.9]],
 onde:{Lanterna:[23,37],Cartografo:[31,37],Veu:[5.5,37]},
 inimigos:[['arqueiro',24,15]],
 entradas:[['Oeste',2,17],['Leste',46,17],['Baixo',46,37],['Pier',8.5,37]],muros:[['ParedeEsquerda',-.5,18,26],['ParedeDireita',48.5,18,26]],
 portas:[C('SaidaOeste',.2,'iw1','Leste',-3,40),C('SaidaLeste',47.8,'iw3','Oeste',-3,40),C('SaidaPier',.2,'iw9','Leste',32,12),C('SaidaBaixo',47.8,'iw4','Oeste',32,12)]});
// cinco arcos: subida e descida, alguém no topo de cada um; cair leva ao rio, que é outro caminho
const arco=x=>[['ponte',x,20],['ponte',x+6,18],['ponte',x+12,20]];
refaz('IW3',{w:120,h:27,base:26,fundo:'iwp',chao:[[5,22],[18,99],[5,22],[18,99],[5,22],[18,99],[5,22],[18,99],[5,22],[18,99],[5,22]],inicio:[2,22],
 plats:[...arco(5),['ponte',28,20],['ponte',40,20],['ponte',51,20],['ponte',63,20],['torre',57.0|0,14],['ponte',74,20],['ponte',86,20],...arco(97),['torre',71,16]],
 enf:[['iwposte',2.5,22,1],['iwposte',25.5,22,1],['iwposte',71.5,22,1],['iwposte',117.5,22,1]],
 objs:[cai('Tabua1',34.5,18,'iw',['solta','aguenta = 0.5','pe = 640.0']),cai('Tabua2',80.5,18,'iw',['solta','aguenta = 0.45','pe = 640.0'])],
 inimigos:[['discipulo',14,18],['samurai',48.5,22],['arqueiro',59.5,14],['naginata',66,20],['lanceiro',94.5,22],['discipulo',106,18],['arqueiro',73.5,16]],
 entradas:[['Oeste',2,22],['Leste',118,22]],
 portas:[C('SaidaOeste',.2,'iw2','Leste'),C('SaidaLeste',119.8,'iw5','Meio'),{n:'Queda1',x:25.5,y:29.3,w:43,h:3,d:'iw4',e:'Cima1'},{n:'Queda2',x:60,y:29.3,w:20,h:3,d:'iw4',e:'Cima2'},{n:'Queda3',x:94.5,y:29.3,w:43,h:3,d:'iw4',e:'Cima3'}]});
// por baixo dos arcos, contra a corrente: as jangadas vêm para cima de você
refaz('IW4',{w:120,h:27,base:23,fundo:'iwp',chao:[[10,23],[10,99],[6,23],[14,99],[8,22],[12,99],[6,23],[10,99],[44,23]],inicio:[2,23],
 plats:[['pedra',12,21],['pedra',51,19],['torre',78,18]],
 enf:[['iwpilar',7,23,1],['iwpilar',23,23,1],['iwjunco',41.5,22,.9],['iwpilar',62.8,23,1],['iwpilar',86,23,1],['iwjunco',95,23,1],['iwpilar',112,23,1]],
 objs:[funda('Rio1',10,10,23.6,300),funda('Rio2',26,14,23.6,300),funda('Rio3',48,12,23.6,300),funda('Rio4',66,10,23.6,300),jang('Jangada1',34.6,26.4,23.1,0,120),jang('Jangada3',70.6,66.4,23.1,.3,80),espinho(82.5,23,2,'madeira')],
 onde:{Jizo:[45,22],MiniChefe:[104,23]},
 inimigos:[['fantasma',31,20],['fantasma',55,17],['fantasma',71,19],['naginata',90,23],['arqueiro',80.5,18]],
 entradas:[['Oeste',2,23],['Leste',118,23],['Cima1',23,23],['Cima2',43,22],['Cima3',63,23]],
 portas:[C('SaidaOeste',.2,'iw2','Baixo'),C('SaidaLeste',119.8,'iw5','Baixo')]});
// seis telas por dentro da torre: véus deitados fecham a subida; as janelas levam para fora e de volta acima deles
const andar=(r,lado)=>[[lado>0?6:12,r,6,2]];
refaz('IW5',{nu:true,pecas:'pecas_iwakuni_torre',w:24,h:81,base:76,fundo:'iw',chao:[[24,76]],inicio:[2,76],
 ...junta(M([[5,14,1,29],[5,53,1,18],[18,12,1,17],[18,39,1,18],[18,67,1,9],...andar(62,1),...andar(48,-1),...andar(34,1),...andar(20,-1)]),piso(18,10,6),{tabuas:[[6,14,12,62]],
  plats:[['pedra',0,48],['pedra',0,53],['pedra',12,71],['pedra',12,67],['pedra',19,67],['pedra',19,62],['pedra',6,57],['pedra',6,53],['pedra',12,43],['pedra',12,39],['pedra',19,39],['pedra',19,34],['pedra',6,29],['pedra',6,25],['pedra',12,15]]}),
 enf:[['iwposte',2.5,76,.9],['iwtreino',15,76,.8],['iwposte',2,48,.8],['iwtreino',9,62,.7],['iwtreino',9,34,.7],['iwposte',22,10,.8]],
 objs:[['bau','BauMagatama',1.6,53,['amuleto = "magatama"']],veuDeitado('Veu1',12,6,62),veuDeitado('Veu2',6,6,48),veuDeitado('Veu3',12,6,34),veuDeitado('Veu4',6,6,20)],
 inimigos:[['discipulo',13,76],['arqueiro',21.5,62],['samurai',8,62],['discipulo',15,48],['fantasma',11,41],['samurai',8,34],['naginata',15,20]],
 entradas:[['Meio',2,48],['Baixo',2,76],['Topo',21.8,10]],muros:[['ParedeEsquerda',-.5,-40,38],['ParedeEsquerda2',-.5,49,66],['ParedeDireita',24.5,11,81]],
 portas:[C('SaidaMeio',.2,'iw3','Leste',43.5,9),C('SaidaBaixo',.2,'iw4','Leste',72,10),C('SaidaTopo',23.8,'iw10','Oeste',-10,40)]});
// pela frente há um tambor de alarme; por cima das tendas ninguém escuta
refaz('IW6',{w:72,h:27,base:23,fundo:'iw',chao:[[50,23],[5,99],[17,23]],inicio:[2,23],
 plats:[['torre',7,19],['cais',13,15],['tabuleiro',21,12],['ponte',35,13],['cais',44,17],['torre',60,19]],
 enf:[['iwtenda',15.6,23,1],['iwtenda',26,23,1],['tambor',30,23,.9],['iwtenda',36,23,1],['iwtreino',42.5,23,.9],['iwtenda',65,23,1],['iwtreino',47,23,.8]],
 objs:[['acorda','Alarme',30,23,['perto = 260.0','tipo = "discipulo"','lugares = PackedVector2Array(-560, 0, 520, 0, 760, 0)']],espinho(20,23,2,'madeira')],
 onde:{Veu:[52.5,23,{deitado:true,comprimento:'320.0'}]},
 inimigos:[['discipulo',14,23],['lanceiro',24,23],['discipulo',38,23],['arqueiro',26.5,12],['lanceiroT',38,13],['veterano',61,23]],
 entradas:[['Oeste',2,23],['Leste',70,23],['Baixo',58,23]],
 portas:[C('SaidaOeste',.2,'iw10','Leste'),C('SaidaLeste',71.8,'iw7','Oeste'),{n:'Queda',x:52.5,y:29.3,w:5,h:3,d:'iw8',e:'Cima'}]});
// um arco grande e nada mais
refaz('IW7',{w:72,h:27,base:23,fundo:'iwp',chao:[[12,23],[48,99],[12,23]],inicio:[5,23],
 ...junta(piso(12,22,12),piso(24,21,24),piso(48,22,12)),
 enf:[['iwposte',10,23,1],['iwposte',62,23,1]],
 objs:[funda('Rio',12,48,25.4,300),...[18,30,42,54].map((x,i)=>sob('Pilar'+(i+1),x,i%3?24:25,28,'pedra'))],
 onde:{PortaoEntrada:[2.4,23],PortaoSaida:[68.4,23],Ryuga:[44,21],CenaAntes:[0,19.25,0],CenaDepois:[0,19.25,0]},
 entradas:[['Oeste',5,23],['Leste',65,23]],portas:[C('SaidaOeste',.2,'iw6','Leste'),C('SaidaLeste',71.8,'iw11','Oeste')]});
// a água sobe e desce: na cheia a passagem some, na baixa dá para passar por baixo da parede
refaz('IW8',{w:72,h:27,base:26,fundo:'iw',chao:[[16,18],[44,99],[12,18]],inicio:[5.5,6],
 ...junta(M([[0,0,2,2],[9,0,63,2],[36,2,4,18]]),{tabuas:[[0,0,72,27]],plats:[['cais',9,14],['cais',2,10],['cais',3,6],['pedra',17,22],['pedra',28,20],['pedra',43,20],['pedra',54,22]]}),
 enf:[['iwposte',13,18,.8],['iwtreino',63,18,.8]],
 objs:[mare('Mare',16,44,24.6,6,['leva = 2.6','espera = 4.5'])],
 onde:{BauPente:[68.5,18]},inimigos:[['fantasma',48,17]],
 entradas:[['Cima',5.5,6]],muros:[['ParedeEsquerda',-.5,-40,28],['ParedeDireita',72.5,-40,28]],portas:[sobe('SaidaCima',5.5,6,'iw6','Baixo',7)]});
// corrida sobre a água, sem lugar para parar
refaz('IW9',{w:48,h:14,base:10,fundo:'iw',chao:[[6,10],[30,99],[12,10]],inicio:[45.8,10],
 enf:[['iwposte',1.3,10,.9],['iwjunco',5.1,10,.8],['iwjunco',38,10,1],['iwposte',42,10,.9]],
 objs:[agitada('Rio',6,30,10.6,2)],
 onde:{BauAljava:[2.9,10]},inimigos:[['fantasma',20,7]],
 entradas:[['Leste',45.8,10],['Oeste',1.8,10]],portas:[C('SaidaOeste',.2,'on9','Leste'),C('SaidaLeste',47.8,'iw2','Pier')]});
// beirada com vento contra: esperar a rajada passar para saltar
refaz('IW10',{w:72,h:27,base:23,fundo:'iwp',chao:[[10,16],[6,99],[9,17],[6,99],[10,15],[6,99],[10,17],[5,99],[10,16]],inicio:[2,16],
 plats:[['torre',19,12],['torre',50,12]],
 enf:[['pinheiro',5,16,.9],['iwjunco',17.5,17,.9],['iwguarda',35,15,.8],['iwjunco',55,17,.9],['pinheiro',68,16,.9,1]],
 objs:[abismo('Vao1',10,6,24),abismo('Vao2',25,6,24),abismo('Vao3',41,6,24),abismo('Vao4',57,5,24),vento('Vento1',8,2,20,17,-330),vento('Vento2',38,2,22,17,-330,['comeco = 1.6'])],
 inimigos:[['samurai',22,17],['arqueiro',21,12],['naginata',36,15],['discipulo',53,17],['lanceiroT',52.5,12],['discipulo',65,16]],
 entradas:[['Oeste',2,16],['Leste',70,16]],portas:[C('SaidaOeste',.2,'iw5','Topo',-4,40),C('SaidaLeste',71.8,'iw6','Oeste',-4,40)]});
// o Buda na margem; a saída é correr sobre a água
refaz('IW11',{w:48,h:27,base:23,fundo:'iw',chao:[[20,23],[18,99],[10,23]],inicio:[2.5,23],
 enf:[['iwposte',5.5,23,1],['iwposte',16,23,1],['iwjunco',18.8,23,.9],['iwjunco',39.5,23,.9],['pinheiro',43,23,.9]],
 objs:[agitada('Rio',20,18,23.6,3)],onde:{Buda:[11,23]},
 entradas:[['Oeste',2.5,23],['Leste',45.5,23]],portas:[C('SaidaOeste',.2,'iw7','Leste'),C('SaidaLeste',47.8,'mi1','Oeste')]});
