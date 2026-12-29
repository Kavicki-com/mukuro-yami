// Cada cena: [id, nome, quando toca, [[rótulo, receita], ...]]
// Receita: camadas separadas por |, cada uma "som volume tom atraso_ms grave_ate_Hz". Vários sons com vírgula = sorteio.
const CENAS = [
["Golpes da katana", [
 ["kat1","1º corte do combo","Toda vez que o Mukuro começa o combo",[
  ["Atual: um sopro só","swMed .7"],
  ["Lâmina e pano","swMed,swSoft .6 1|kCloth3 .22 1.3"],
  ["Lâmina, pano e corpo grave","swMed .5 1|kCloth3 .2 1.2|impDeep .22 1.5 20 300"],
  ["Rápido e seco","swipeFast .6 1.05|swSoft .3 1.3"],
  ["Aço saindo no começo","kSlice2 .16 1.6|swMed .6 1 15|kCloth1 .15 1.3"],
  ["Grave e largo","swSoft .75 .8|swipeFast .25 .8 15"]]],
 ["kat2","2º corte do combo","O corte de volta",[
  ["Atual: um sopro só","swHard .7"],
  ["Lâmina e pano","swHard,swMed .55 1.06|kCloth1 .2 1.4"],
  ["Lâmina, pano e corpo grave","swHard .5 1.05|kCloth3 .2 1.3|impDeep .25 1.35 20 300"],
  ["Rápido e seco","swipeFast .65 .95|swMed .25 1.25"],
  ["Aço raspando","kSlice .16 1.5|swHard .55 1.05 15|kCloth3 .15 1.4"],
  ["Grave e largo","swSoft .8 .72|swipeFast .28 .75 15"]]],
 ["kat3","3º corte, o pesado","Fecha o combo de três",[
  ["Atual: um sopro só","swHard .85 .88"],
  ["Lâmina longa e pano","swHard .7 .82|swSoft .45 .75 30|kCloth3 .3 .95"],
  ["Três camadas com peso","swHard .65 .8|kCloth3 .28 .9|impDeep .45 1 40 260"],
  ["Sopro duplo","swipeFast .5 .85|swHard .7 .8 70|kCloth1 .2 1"],
  ["Aço e baque","kSlice .22 1.1|swHard .7 .82 25|drumBig .22 1.3 45 220"],
  ["Bem grave","swSoft .95 .58|kCloth3 .3 .8|impDeep .3 .8 30 220"]]],
 ["katar","Corte no ar","Atacando durante o pulo",[
  ["Atual: um sopro só","swMed .7"],
  ["Leve, com pano solto","swSoft .6 1.15|kCloth1 .28 1.25"],
  ["Rápido e seco","swipeFast .6 1.15|kCloth3 .15 1.5"],
  ["Sopro e aço","swMed .55 1.1|kSlice2 .12 1.8 10"]]],
 ["batto","Golpe carregado","Segurar o ataque e soltar",[
  ["Atual: saque da espada","kDraw,kDraw1,kDraw2 .9 .92"],
  ["Saque e sopro forte","kDraw1 .7 1.05|swHard .75 .8 60|kCloth3 .3 .9 60"],
  ["Saque, sopro e baque","kDraw2 .65 1|swHard .7 .78 70|impDeep .5 1 90 260"],
  ["Estalo seco","kLatch .5 1.2|kDraw1 .5 1.3 25|swipeFast .7 .8 70"],
  ["Pesado de cinema","kDraw .6 .9|swSoft .9 .6 60|drumBig .35 1.1 95 260"]]],
 ["carga","Carregando o golpe","Enquanto segura o ataque",[
  ["Atual: pano","kCloth1 .35 .8"],
  ["Mão no cabo","kLatch .3 .9|kBelt .3 .9 40"],
  ["Couro e respiro","kBeltH .4 .85|kCloth1 .2 .7 60"],
  ["Lâmina destravando","kLatch .4 1.4|kDraw1 .14 .7 50"]]],
 ["mergulho","Golpe caindo do céu","Kabuto-wari batendo no chão",[
  ["Atual: baque macio","impSoft .9 .7"],
  ["Baque e pedra","impHeavy .8 .85|fStone1 .6 .8 15|impDeep .5 1 0 300"],
  ["Terra rachando","slamBig .6 1.05|iWoodH0 .25 .6 20"],
  ["Lâmina cravando","iMetH1 .3 .7|impHeavy .75 .8|impDeep .4 .9 0 260"]]],
 ["fim1","Finalizador: preparar","Tempo lento antes do golpe final",[
  ["Atual: trava e pano","kLatch .55 .9|kCloth3 .3 1.1"],
  ["Saque lento","kDraw .6 .7|kCloth3 .25 .8"],
  ["Tambor distante","drumBig .4 .8 0 400|kLatch .4 1 60"]]],
 ["fim2","Finalizador: o golpe","O corte que mata o inimigo atordoado",[
  ["Atual: impacto e estrondo","impMed .9 .7|slamBig .4 1.3"],
  ["Corte, carne e baque","kSlice .75 .9|iPunch2 .5 .8 25|impDeep .6 .9 30 300"],
  ["Lâmina seca e silêncio","kSlice2 .8 1|swHard .5 .7"],
  ["Tambor de guerra","kSlice .6 .9|drumBig .7 .9 25|iSoftH0 .5 .8 20"]]],
 ["contra","Contra-golpe","Kaeshi-waza, depois de aparar",[
  ["Atual: sopro e trava","swipeFast .5|kLatch .5 1.2"],
  ["Aço e sopro","kDraw2 .4 1.4|swHard .6 1 40"],
  ["Relâmpago","swipeFast .7 1.3|kSlice2 .3 1.4 30|impMed .35 1.2 45"]]]
]],
["Acertos e defesa", [
 ["ac_carne","Corte acertando","Katana num inimigo comum",[
  ["Atual: corte e baque","kSlice,kSlice2 .5 1.15|impSoft .72"],
  ["Corte molhado","kSlice .55 1.05|iSoftM1 .6 .9 10|iPunch3 .3 1.1 10"],
  ["Seco e pesado","kChop .6 1|impHeavy .5 1.05|iSoftM0 .4 .9"],
  ["Três camadas","kSlice2 .5 1.1|iPunch1 .45 1 8|impDeep .3 1.3 15 300"],
  ["Curto","kChop .55 1.25|iSoftM2 .6 1"]]],
 ["ac_pesado","Golpe pesado acertando","3º corte e golpes especiais",[
  ["Atual: corte e baque mais alto","kSlice,kSlice2 .5 1.15|impSoft .85"],
  ["Corte, soco e grave","kSlice .6 .9|iPunch2 .6 .85 10|impDeep .55 1 15 300"],
  ["Osso","kChop .7 .8|iWoodH1 .3 1.3 10|iSoftH0 .6 .85"],
  ["Tambor por baixo","kSlice2 .6 .9|impHeavy .7 .9|drumBig .35 1.2 15 260"]]],
 ["ac_arma","Acertar armadura","Hoje toca o mesmo som da carne",[
  ["Atual: igual ao da carne","kSlice,kSlice2 .5 1.15|impSoft .72"],
  ["Placa de ferro","iPlate0,iPlate1,iPlate2 .5 1|impMed .5 1"],
  ["Metal curto","iMetM0,iMetM3 .55 1|iSoftM1 .4 .9"],
  ["Lâmina raspando","clash6 .3 .9 0 4000|iPlate1 .4 1.1 10"]]],
 ["ac_mad","Acertar madeira","Boneco de treino, bambu, caixas",[
  ["Atual: igual ao da carne","kSlice,kSlice2 .5 1.15|impSoft .72"],
  ["Madeira média","iWoodM0,iWoodM1,iWoodM2 .65 1|kChop .3 1.1"],
  ["Madeira pesada","iWoodH0,iWoodH1 .65 .95|impWood .4 .9"],
  ["Machadada","kChop .7 .9|impWood .5 1 8"]]],
 ["aparar","Aparar na hora certa","A defesa perfeita",[
  ["Atual: metal e tinido","iMetH0,iMetH1,iMetH2 .7|kPot .55 1.25"],
  ["Espada com espada","clash1 .55 1 0 5000|iMetH1 .4 .9"],
  ["Choque com corpo","clash10 .5 .95 0 5000|impHeavy .5 1.1|iMetM0 .35 1"],
  ["Sino curto","iMetH2 .6 1|iBell1 .3 1.6"],
  ["Grave e nobre","metalBig .5 1.15|iMetM3 .5 .85"]]],
 ["rebate","Rebater flecha ou orbe","Cortar o projétil no ar",[
  ["Atual: metal agudo","iMetH0,iMetH1,iMetH2 .6"],
  ["Madeira e metal","impWood .45 1.3|iMetM4 .5 1.2"],
  ["Tinido e sopro","iMetH0 .5 1.2|swipeFast .35 1.4"]]],
 ["flechac","Flecha cravando","No chão ou na parede",[
  ["Atual: baque macio","impSoft .3 1.4"],
  ["Madeira seca","iWoodM0,iWoodM2 .4 1.3|woodTouch .4 .8"],
  ["Cravada curta","woodTouch .6 .9|impLight .35 1.2"]]]
]],
["Outras armas", [
 ["w_kanabo","Kanabō no ar","A clava de madeira e ferro",[
  ["Atual","swSoft .8 .7"],["Grave e lenta","swSoft .9 .55|kCloth3 .3 .8 20"],["Peso com baque de ar","swHard .6 .6|impDeep .35 .8 20 220"]]],
 ["wa_kanabo","Kanabō acertando","",[
  ["Atual","iWoodH0 .75 .8|impHeavy .7 .9"],["Esmagando","iPunch0 .7 .75|iWoodH1 .5 .7|impDeep .6 .8 0 300"],["Madeira e osso","iWoodH0 .7 .7|kChop .4 .7 12|iSoftH1 .6 .8"]]],
 ["w_yari","Yari no ar","A estocada da lança",[
  ["Atual","zipMed .6 1.1"],["Curta e seca","zipIn .65 1.15|kCloth3 .2 1.4"],["Com haste de madeira","zipMed .5 1.2|woodTouch .4 .8 40"]]],
 ["wa_yari","Yari acertando","",[
  ["Atual","kSlice2 .45 1.35|impMed .6"],["Perfurando","kChop .5 1.5|iSoftM1 .6 .9 10"],["Ponta e haste","kSlice2 .4 1.5|iWoodM1 .4 1.1 10|iSoftM0 .4 .9"]]],
 ["w_kusa","Kusarigama no ar","A foice com corrente",[
  ["Atual","kCoins .45 .75|swipeFast .5"],["Elos de couro e metal","kBelt .5 1|iMetM4 .25 1.4 60|zipIn .4 1"],["Corrente pesada","kCoins .5 .55|swSoft .5 .9|iMetM2 .25 1.1 90"]]],
 ["wa_kusa","Kusarigama acertando","",[
  ["Atual","iMetM0 .55|kSlice .4 1.2"],["Metal e carne","iMetM3 .5 1|iSoftM1 .6 1 10|kCoins .2 .8 30"],["Foice","kSlice .6 1.3|iMetM1 .35 1"]]],
 ["w_nodachi","Nodachi no ar","A espada enorme",[
  ["Atual","swHard .8 .78"],["Larga e grave","swSoft .8 .6|swHard .5 .65 40|kCloth3 .25 .8"],["Sopro longo","swHard .7 .6|swipeFast .4 .6 60|impDeep .3 .7 30 220"]]],
 ["wa_nodachi","Nodachi acertando","",[
  ["Atual","kSlice2 .55 .85|impHeavy .65"],["Partindo ao meio","kSlice .65 .75|iPunch4 .55 .8 12|impDeep .55 .8 15 300"],["Lâmina pesada","kChop .6 .65|kSlice2 .5 .8|iSoftH2 .5 .8"]]],
 ["w_nagi","Naginata no ar","A varrida longa",[
  ["Atual","swipeFast .6 .85|swSoft .5 .9"],["Varrida dupla","swSoft .6 .9|swMed .5 .95 80"],["Com pano","swHard .6 .9|kCloth1 .3 1"]]],
 ["wa_nagi","Naginata acertando","",[
  ["Atual","kSlice .5 1.05|impMed .6"],["Corte longo","kSlice2 .6 .95|iSoftM1 .5 .9 15"],["Corte e haste","kSlice .5 1|iWoodM2 .4 1 15"]]],
 ["w_tessen","Tessen no ar","O leque de ferro",[
  ["Atual","kFlip .55 1.2|swipeFast .45 1.3"],["Leque abrindo","kFlip .65 1.4|kLatch .3 1.6 30"],["Metal leve","swipeFast .5 1.4|iMetM2 .2 1.6 20"]]],
 ["wa_tessen","Tessen acertando","",[
  ["Atual","iMetM1 .6 1.1|impLight .6"],["Tapa de ferro","iPlate2 .4 1.4|iSoftM0 .5 1.1"],["Seco","iMetM4 .55 1.1|impMed .4 1.2"]]],
 ["w_tanto","Tantō no ar","Adagas rápidas",[
  ["Atual","swipeFast .55 1.3"],["Duas lâminas","swipeFast .45 1.4|swMed .35 1.5 55"],["Curtinho","swSoft .55 1.6|kCloth3 .12 1.7"]]],
 ["wa_tanto","Tantō acertando","",[
  ["Atual","kChop .55 1.25|impLight .6"],["Furo rápido","kChop .5 1.6|iSoftM2 .5 1.2"],["Corte fino","kSlice2 .45 1.6|iSoftM0 .4 1.2"]]],
 ["w_yumi","Yumi: disparar","Soltar a corda do arco",[
  ["Atual","zipIn .7"],["Corda e madeira","woodTouch .6 .7|zipIn .55 1.1 10"],["Range e solta","kCreak .35 1.4|zipMed .6 1.2 120|woodTouch .4 .8 120"]]],
 ["wa_yumi","Yumi: flecha acertando","",[
  ["Atual","impMed .65 1.1|kSlice2 .35 1.4"],["Carne e madeira","iSoftM1 .7 1.1|woodTouch .45 .9|impLight .5 1"],["Seca","kChop .5 1.4|impLight .5 1"]]],
 ["w_kekkai","Kekkai no ar","A espada enrolada em pano",[
  ["Atual","swMed .6 .85|kCloth1 .35"],["Bem abafada","swSoft .7 .8 0 1800|kCloth3 .4 .9"],["Pano pesado","kCloth1 .5 .8|swSoft .5 .7"]]],
 ["wa_kekkai","Kekkai acertando","",[
  ["Atual","iSoftH0 .6|impMed .6 .9"],["Pancada surda","iPunch3 .6 .8 0 1500|kCloth3 .3 .9"],["Grave","iSoftH2 .65 .8|impDeep .4 1 0 300"]]],
 ["troca","Trocar de arma","F3 ou pela bolsa",[
  ["Atual: pano","kCloth3 .35 .9"],["Cinto e trava","kBelt .4 1.1|kLatch .35 1 180"],["Lâmina guardando","kDraw .35 1.3|kLatch .35 1.1 160"]]]
]],
["Movimento do Mukuro", [
 ["pulo","Pular","",[["Atual","jump .35"],["Só pano","kCloth3 .35 1.2"],["Pé e pano","fStone1 .5 1|kCloth1 .25 1.3 15"],["Impulso macio","iGenL0 .4 .9|kCloth3 .25 1.3"]]],
 ["pulo2","Pulo duplo","Pulo do vaga-lume",[["Atual: pulo com sino leve","jump .35|iBell1 .12"],["Sopro e sino","swSoft .3 1.4|iBell0 .15 1.5"],["Só sino","iBell1 .22 1.4|kCloth3 .15 1.5"]]],
 ["pouso","Pouso leve","",[["Atual","land .38"],["Pé na pedra","fStone2 .6 .9|kCloth3 .15 1.2"],["Macio","iSoftM2 .4 .8|kCloth1 .15 1.2"]]],
 ["pousof","Pouso forte","Queda de lugar alto",[["Atual","land .58 .92|impSoft .25 .8"],["Pesado","iSoftH1 .5 .8|fStone3 .6 .7|kCloth3 .25 .9"],["Baque grave","impDeep .5 1.1 0 400|land .4 .9"]]],
 ["p_pedra","Passos na pedra","Hoje este som toca em qualquer chão",[["Atual","fStone0,fStone1,fStone2,fStone3,fStone4 .6"],["Mais grave","fStone0,fStone1,fStone2,fStone3,fStone4 .7 .8"],["Sandália e pano","fStone0,fStone1,fStone2,fStone3,fStone4 .5 1|kCloth3 .1 1.4 20"]]],
 ["p_mad","Passos na madeira","Ponte, telhado, dojo",[["Atual: igual ao da pedra","fStone0,fStone1,fStone2,fStone3,fStone4 .6"],["Madeira","fWood0,fWood1,fWood2,fWood3,fWood4 .55"],["Madeira oca","fWood0,fWood1,fWood2,fWood3,fWood4 .6 .8"],["Tábua leve","kStep0,kStep2,kStep5,kStep6 .5 1"]]],
 ["p_mato","Passos na terra e no mato","Bambuzal, estrada, jardim",[["Atual: igual ao da pedra","fStone0,fStone1,fStone2,fStone3,fStone4 .6"],["Mato","fGrass0,fGrass1,fGrass2,fGrass3,fGrass4 .5"],["Mato mais grave","fGrass0,fGrass1,fGrass2,fGrass3,fGrass4 .55 .8"],["Terra batida","iGenL0,iGenL1,iGenL2 .4 .7"]]],
 ["esq","Esquiva","Rolamento no chão",[["Atual: pano e sopro","kCloth3 .45 1.15|swipeFast .4"],["Só pano","kCloth1 .5 1.2|kCloth3 .3 .9 80"],["Pano e chão","kCloth3 .4 1|fGrass2 .3 1.2 60"],["Sopro discreto","swSoft .35 1.2|kCloth3 .3 1.2"]]],
 ["parede","Pular da parede","Garra do corvo",[["Atual","kCloth3 .4 1.2|swipeFast .3 .9"],["Mão na madeira","iWoodM1 .35 1.2|kCloth3 .3 1.2"],["Pé na pedra","fStone4 .7 .8|kCloth1 .25 1.3 20"]]],
 ["apanha","Levar dano","",[["Atual","iSoftM0,iSoftM1,iSoftM2 .75|impMed .7 .85"],["Soco pesado","iPunch0,iPunch1,iPunch3 .6 .9|impDeep .35 1.1 0 300"],["Corte e baque","kSlice2 .35 1.1|iSoftH0 .6 .9"]]],
 ["agarrado","Ser agarrado","",[["Atual","iSoftM0,iSoftM1,iSoftM2 .75"],["Pano torcendo","kBelt .5 .8|iSoftM1 .5 .8"],["Corda e couro","kBeltH .55 .8|kCreak .25 1.2 60"]]],
 ["morre","Mukuro morre","",[["Atual: sino","iBell1 .6"],["Corpo no chão e sino","iSoftH1 .6 .7|kCloth1 .4 .7 60|iBell0 .4 .6 350"],["Tambor lento","drumBig .6 .7|kCloth1 .4 .8 80"]]],
 ["onigiri","Comer onigiri","",[["Atual: pano","kCloth1 .4 .9"],["Papel e mordida","kFlip .3 1.2|kChop .2 1.6 250"],["Discreto","kCloth3 .3 1.3|impLight .2 1.4 220"]]],
 ["cura","Vida recuperada","",[["Atual","impSoft .35 1.5"],["Sino claro","iBell1 .25 1.3"],["Sino baixo","iBell0 .28 .9"]]],
 ["agacha","Agachar","",[["Atual","kCloth1 .3 1.1"],["Pano curto","kCloth3 .25 1.4"],["Couro","kBeltH .25 1.1"]]]
]],
["Hotaru e especial", [
 ["chama","Acender uma chama","A cada combo de três certeiros",[["Atual","impSoft .5 .75"],["Sino subindo","iBell1 .3 1.2"],["Fogo curto","swSoft .3 .7|iBell0 .2 1.4 30"]]],
 ["transf","Chamar a Hotaru gigante","Especial com as três chamas",[["Atual","impSoft .8 .5|kCloth1 .5 .6"],["Tambor e sino","drumBig .6 .8|iBell0 .4 .5 40"],["Vento e sino grave","swSoft .8 .4|iBell0 .5 .45 80|kCloth1 .4 .5"]]],
 ["garra","Garrada da Hotaru","",[["Atual","slamBig .75"],["Rasgo e estrondo","kSlice .6 .6|slamBig .6 .9 30"],["Garra larga","swHard .7 .5|impHeavy .6 .7 60|impDeep .5 .8 60 300"]]],
 ["ho_dor","Hotaru atingida","",[["Atual","impSoft .45 1.6"],["Sino abafado","iBell1 .3 1.8 0 2500|iSoftM2 .3 1.3"],["Leve","iGenL2 .4 1.3|iBell1 .15 2"]]],
 ["ho_prot","Escudo da Hotaru","O anel dourado segura o golpe",[["Atual: sino","iBell1 .6"],["Sino e metal","iBell1 .45 1.1|iMetH1 .25 1.2"],["Gongo pequeno","iBell0 .5 .75"]]]
]],
["Inimigos e chefes", [
 ["en_aviso","Inimigo prepara o golpe","O aviso antes de atacar",[["Atual: pano","kCloth1 .3 1.3"],["Lâmina destravando","kLatch .35 1.3|kDraw1 .18 1.4 30"],["Couro","kBelt .35 1.1"]]],
 ["en_golpe","Golpe do inimigo","",[["Atual","swMed .5 1.05"],["Sopro e pano","swSoft .5 1|kCloth3 .2 1.1"],["Lâmina","swHard .45 1.1|kSlice2 .1 1.7"]]],
 ["en_forte","Golpe pesado no chão","Brutamontes e veterano",[["Atual","slamBig .5 1.2"],["Clava na terra","impHeavy .7 .8|iWoodH0 .4 .7|impDeep .5 .9 0 300"],["Chão tremendo","slamBig .5 .85|fStone2 .5 .6 40"]]],
 ["en_invest","Investida","Inimigo correndo para cima",[["Atual","swipeFast .5 .8"],["Pano e pés","kCloth3 .4 1|fStone0 .5 .8|fStone3 .5 .8 110"],["Sopro grave","swSoft .5 .7"]]],
 ["en_arco","Arqueiro puxa a corda","",[["Atual: pano","kCloth1 .35 .8"],["Madeira rangendo","kCreak .4 1.2"],["Couro e madeira","kBeltH .3 .9|kCreak .25 1.4 100"]]],
 ["en_flecha","Arqueiro dispara","",[["Atual","swipeFast .45 1.3"],["Corda e sopro","woodTouch .5 .8|zipIn .5 1.2 10"],["Zunido","zipMed .5 1.3"]]],
 ["en_shuri","Shuriken","",[["Atual","swipeFast .45 1.4"],["Metal girando","swipeFast .4 1.5|iMetM4 .15 1.8"],["Fina","zipIn .45 1.6"]]],
 ["en_cai","Inimigo morre","Corpo caindo",[["Atual","impMed .6 .8"],["Corpo e pano","iSoftH1 .55 .8|kCloth1 .35 .8 60"],["Joelho e queda","iSoftM1 .5 .8|iSoftH0 .5 .7 220|kCloth3 .3 .8 200"]]],
 ["en_embosc","Emboscada","Inimigo cai do teto ou sai do mato",[["Atual: pano","kCloth3 .7 .8"],["Mato e pano","fGrass1 .5 1|kCloth3 .5 .9 40"],["Susto grave","drumBig .4 1.2|kCloth3 .5 .9"]]],
 ["lutaini","Começo de uma luta fechada","As saídas trancam",[["Atual","kCloth3 .7 .8|impSoft .5"],["Tambor","drumBig .7 1"],["Portão e tambor","kCreak .4 .7|impDeep .5 .9 200|drumBig .5 .9 260"]]],
 ["lutafim","Fim de uma luta fechada","",[["Atual: sino","iBell1 .6"],["Gongo","iBell0 .6 .52|drumBig .3 .8"],["Sino duplo","iBell1 .4 1|iBell0 .4 .8 260"]]],
 ["ch_dash","Chefe avança","",[["Atual","swipeFast .6 .9"],["Lâmina e pano","swHard .6 .8|kCloth3 .4 .8"],["Vento grave","swSoft .8 .55|swipeFast .3 .7 20"]]],
 ["ch_onda","Onda pelo chão","Ōiwa e Ryūga",[["Atual","slamBig .6 1.1"],["Terra e pedra","slamBig .6 .8|fStone1 .5 .6 60|fStone4 .5 .6 130"],["Tambor de terra","drumBig .7 .7|impHeavy .5 .7"]]],
 ["ch_some","Desaparecer em sombra","",[["Atual","swipeFast .5 .7"],["Pano e vento","kCloth1 .5 .6|swSoft .5 .5 30"],["Sino invertido em tom","iBell0 .25 .45|swSoft .4 .5"]]],
 ["ch_orbe","Lançar orbe","",[["Atual","swipeFast .4 .6"],["Sino escuro","iBell0 .3 .6|swSoft .4 .7"],["Metal grave","metalBig .3 .6"]]],
 ["ch_raio","Raio","",[["Atual","slamBig .5 1.4"],["Estalo e trovão","kChop .6 1.4|slamBig .6 .7 30"],["Tambor seco","drumBig .6 1.4|impHeavy .5 1.3"]]]
]],
["Objetos e cenário", [
 ["bau","Abrir baú","",[["Atual","kCreak .6|iBell1 .45"],["Trava, rangido e sino","kLatch .5 1|kCreak .5 1 120|iBell1 .3 1.1 380"],["Só madeira","kDoor .5 1.1|kLatch .4 .9"]]],
 ["alav","Alavanca","",[["Atual","kLatch .7|impWood .6 .7"],["Madeira pesada","kCreak .5 .8|iWoodH0 .6 .8 200"],["Metal","iMetM0 .5 .7|kLatch .5 .8 90"]]],
 ["portao","Portão abrindo","",[["Atual","kCreak .7 .7|impDeep .5"],["Rangido longo e baque","kCreak .6 .55|kDoor .4 .6 250|impDeep .6 .8 650"],["Ferro","iPlate0 .4 .6|kCreak .5 .6 60|impHeavy .5 .7 500"]]],
 ["porta","Porta de casa","",[["Atual","kCreak .5 .9"],["Porta de madeira","kDoor .6 1"],["Porta de correr","kFlip .4 .6|woodTouch .5 .8 260"]]],
 ["tabua1","Tábua estalando","Ponte da névoa, ao pisar",[["Atual","kCreak .5 1.3"],["Estalo curto","kChop .35 1.4|kCreak .3 1.5 30"],["Rangido grave","kCreak .55 .9"]]],
 ["tabua2","Tábua quebrando","",[["Atual","impSoft .6 .8|kChop .5 .8"],["Madeira partindo","iWoodH0 .6 1|kChop .6 .9 30|iWoodM2 .4 1.2 90"],["Quebra e queda","kChop .7 .7|iWoodM0 .5 .9 50|fWood2 .4 .8 220|fWood4 .3 .9 320"]]],
 ["barril","Barril quebrando","O atual foi gerado por IA",[["Atual, gerado por IA","barril_quebra_0,barril_quebra_1,barril_quebra_2 .55"],["Madeira gravada","iWoodH0 .7 .8|kChop .6 .8 25|iWoodM1 .5 1 70|iWoodM2 .4 1.1 140|fWood3 .3 .9 230"],["Pancada e tábuas","impHeavy .6 .9|kChop .6 .7 20|fWood0 .5 .8 110|fWood1 .4 .9 200|fWood4 .4 1 300"],["Curto","iWoodH1 .7 .8|impWood .6 .8 25"]]],
 ["bambu","Bambu cortado","",[["Atual","kSlice,kSlice2 .5 1.15|impSoft .72"],["Bambu oco","iWoodM1 .6 1.4|kChop .5 1.3"],["Corte e queda","kChop .6 1.2|iWoodM0 .4 1.5 30|fWood1 .35 1.3 260"]]],
 ["paredeq","Parede secreta quebrando","",[["Atual","impDeep .6"],["Pedra desabando","slamBig .5 .9|fStone0 .6 .6 80|fStone2 .6 .6 160|fStone4 .5 .6 260"],["Reboco","impHeavy .6 .8|iGenL1 .5 .7 60|iGenL2 .5 .7 150"]]],
 ["moedac","Moeda caindo","",[["Atual","kLatch .18 1.7"],["Tinido","iMetH2 .2 1.6"],["Moeda gravada","coin1 .3"]]],
 ["moeda","Pegar moeda","",[["Atual","kCoins .4 1.2"],["Moeda 1","coin1 .5"],["Moeda 2","coin2 .5"],["Moeda 3","coin3 .5"],["Moeda 4","coin4 .5"]]],
 ["flechap","Pegar flecha","",[["Atual: pano","kCloth3 .4 1.5"],["Madeira leve","woodTouch .5 1.2"],["Aljava","woodTouch .4 1|kBeltH .25 1.3 40"]]],
 ["descanso","Descansar na lanterna","",[["Atual: sino","iBell0 .5"],["Sino e pano","iBell0 .4 .85|kCloth1 .3 .9 120"],["Gongo baixo","iBell0 .5 .55|iBell1 .15 1 200"]]],
 ["rezar","Rezar para o Jizō","",[["Atual: sino","iBell0 .45"],["Dois sinos","iBell1 .35 1|iBell0 .35 1 400"],["Madeira de templo","impWood .5 .8|impWood .5 .8 350|iBell0 .3 .8 700"]]],
 ["buda","Bênção do Buda","Ganhar um poder",[["Atual","impDeep .8 .6|iBell1 .65 .8 400"],["Gongo de templo","iBell0 .8 .5|drumBig .4 .7"],["Tambor e gongo","drumBig .7 .7|iBell0 .6 .52 300|iBell1 .25 1 700"]]],
 ["veu","Véu roxo rasgando","",[["Atual","kSlice .7 1.2"],["Tecido e sino","kCloth1 .6 .7|kSlice .5 1|iBell1 .25 .7 60"],["Rasgo longo","kSlice .5 .7|kSlice2 .5 .9 90|swSoft .5 .6"]]],
 ["amuleto","Ganhar amuleto ou fragmento","",[["Atual","iBell1 .6|kLatch .45 .9"],["Sino e papel","iBell1 .45 1.1|kFlip .3 1.2"],["Dois sinos","iBell1 .4 1|iBell1 .4 1.33 160"]]],
 ["ferreiro","Ferreiro afia a lâmina","",[["Atual","iMetH0,iMetH1,iMetH2 .6"],["Martelo três vezes","iMetH0 .6 .8|iMetH1 .6 .8 320|iMetH2 .6 .8 640"],["Martelo pesado","metalBig .5 1|iMetM0 .5 .8 350"]]]
]],
["Água", [
 ["ag_cai","Cair na água","O atual foi gerado por IA; as opções reais entram depois do download",[["Atual, gerado por IA","agua_cai_0,agua_cai_1 .6"]]],
 ["ag_af","Afundar","O atual foi gerado por IA; as opções reais entram depois do download",[["Atual, gerado por IA","agua_afunda_0 .5"]]],
 ["ag_passo","Correr sobre a água","O atual foi gerado por IA; as opções reais entram depois do download",[["Atual, gerado por IA","agua_passo_0,agua_passo_1,agua_passo_2,agua_passo_3,agua_passo_4 .3"]]]
]],
["Menus", [
 ["ui_move","Mover a seleção","",[["Atual: pano","kCloth1 .2 1.4"],["Clique leve","kClick .2 1.3"],["Madeira","woodTouch .25 1.3"],["Papel","kFlip .2 1.5"]]],
 ["ui_abre","Abrir bolsa, mapa ou pausa","",[["Atual: pano","kCloth1 .35 1.1"],["Papel abrindo","kFlip .45 .9|kCloth3 .15 1.2"],["Rolo de pergaminho","kFlip .4 .7|woodTouch .3 .9 200"]]],
 ["ui_fecha","Fechar","",[["Atual: pano","kCloth3 .3"],["Papel fechando","kFlip .4 1.1|impLight .2 1 120"],["Madeira","woodTouch .4 .9"]]],
 ["ui_ok","Confirmar ou equipar","",[["Atual: trava","kLatch .45 1.2"],["Carimbo","iWoodM0 .4 .8|impLight .4 .8"],["Clique","kClick .4 1"]]],
 ["ui_nao","Não pode","Sem dinheiro ou trancado",[["Atual","impSoft .45 1.2"],["Madeira dupla","woodTouch .5 .7|woodTouch .5 .6 110"],["Baque curto","iGenL1 .5 .6"]]],
 ["ui_compra","Comprar","",[["Atual","kCoins .5"],["Moedas gravadas","coin3 .5|coin1 .3 1 90"],["Bolsa de moedas","kCoins .5 .85|kCloth3 .2 1.1 100"]]],
 ["ui_vira","Virar página ou trocar aba","",[["Atual","kFlip .4"],["Papel rápido","kFlip .35 1.4"],["Pano","kCloth3 .3 1.2"]]],
 ["ui_fala","Passar a fala","",[["Atual","kCloth1 .12 1.5"],["Pincel","kFlip .15 1.7"],["Madeira baixinha","woodTouch .15 1.4"]]]
]]
];
// Sem material ainda: o jogo não tem estes sons
const FALTAM = [["amb_chuva","Chuva","Fundo contínuo; hoje a chuva é muda"],["amb_rio","Rio e mar","Fundo contínuo perto da água"],["amb_vento","Vento e bambuzal","Fundo contínuo"],["amb_noite","Grilos e noite","Vila, bambuzal e jardins"],["amb_fogo","Fogo das lanternas","Perto das lanternas acesas"],["ag_sai","Sair da água","Pingos ao voltar ao chão"]];
const VOZES = {"Mukuro":["mukuro",{ataque:1,forte:1,dor:3,morte:1}],"Hotaru":["hotaru",{mukuro:1,cuidado:1,riso:2,susto:1,consegui:1,choro:4}],"Inimigo comum":["inimigo",{ataque:3,dor:2,morte:1}],"Inimigo grande":["grande",{ataque:3,dor:2,morte:1}],"Kunoichi":["kunoichi",{ataque:3,dor:2,morte:1}],"Fantasma":["fantasma",{ataque:2,dor:2,morte:1}],"Ōiwa":["sumo",{entrada:1,ataque:2,dor:1,morte:1}],"Kagerō":["assassino",{entrada:1,ataque:2,dor:1,morte:1}],"Ryūga":["rival",{entrada:1,ataque:2,dor:1,morte:1}],"Yomikage":["feiticeiro",{entrada:1,ataque:2,dor:1,morte:1}],"Mukade":["ninja",{entrada:1,ataque:2,dor:1,morte:1}]};
const MUSICAS = {titulo:"Título",abertura:"Abertura",ky:"Kyoto",bb:"Bambuzal",ch:"Casa de chá",vi:"Vila",po:"Ponte da névoa",os:"Osaka",ko:"Himeji",on:"Onomichi",iw:"Iwakuni",mi:"Miyajima",fu:"Fukuoka",batalha_ky:"Batalha: Kyoto",batalha_bb:"Batalha: Bambuzal",batalha_vi:"Batalha: Vila",batalha_po:"Batalha: Ponte da névoa",batalha_os:"Batalha: Osaka",batalha_on:"Batalha: Onomichi",batalha_mi:"Batalha: Miyajima",batalha_fu:"Batalha: Fukuoka",chefe_os:"Chefe: Osaka",chefe_ko:"Chefe: Himeji",chefe_on:"Chefe: Onomichi",chefe_iw:"Chefe: Iwakuni",final:"Final",drone:"Fundo grave",drone_sombrio:"Fundo grave sombrio"};
