// Proposta geral dos mapas. Sala: "ID x,y,largura,altura|nome|proposta" (em telas de 24 x 13,5 blocos).
// Ligação: "A-B" ida e volta, "A>B" só queda; depois do espaço, o que pede. at = atalho que abre pelo lado de B.
const PODER = {pd: "Pulo duplo", ar: "Esquiva no ar", parede: "Garra do corvo", veu: "Corte do véu", garca: "Passo da garça", chave: "Chave do porto", at: "Atalho"};
const DA = {CH10: "pd", OS12: "ar", KO12: "parede", ON13: "veu", IW11: "garca", OS5: "chave"};
const REGIOES = [
{id: "KY", nome: "Estrada de Kyoto", cor: "#93a852", altas: 3, ideia: "Aprender que o caminho também sobe e desce.",
 texto: "A região mais fácil. Cair nunca mata: joga você no andar de baixo, com outro caminho para subir. O atalho da gruta para o cemitério mostra cedo que o mapa dá voltas.",
 salas: `KY1 0,4,3,1|Torii da estrada|Fica como está. É a abertura que você já aprovou.
KY2 3,3,4,2|Estrada de pinheiros|Mantém os dois caminhos: pelo chão, com os capangas, ou pela sequência de galhos, por cima da luta.
KY3 7,2,2,3|Cemitério de raízes|Ganha um andar de criptas embaixo da lanterna. O Omamori fica no alto, visível desde a entrada.
KY4 9,4,3,2|Ponte do riacho|Mantém as pontes quebradas. No leito, os fantasmas atacam durante a subida de volta.
KY5 14,3,3,2|Portão de Kyoto|A luta usa rua e telhados: a segunda leva chega por cima.
KY6 9,1,6,2|Trilha das lápides|Deixa de ser corredor: três morros com passagem por cima e túnel por baixo. O pente fica no túnel, atrás da parede rachada.
KY7 15,1,2,2|Santuário esquecido|Subida por torii quebrados com o pulo duplo. No topo, a Magatama e a passagem para o Bambuzal.
KY8 7,5,2,2|Gruta do riacho|Descida entre estalagmites até a cabaça. A saída sobe por dentro e abre o chão do cemitério, ao lado da lanterna.
KY9 12,3,2,2|Rua das casas|Os telhados viram um segundo caminho, com arqueiros mirando a rua.
KY10 11,0,2,1|Clareira dos condenados|Continua plana e opcional: é a luta mais dura da região. O prêmio é vida máxima.`,
 lig: "KY1-KY2,KY2-KY3,KY3-KY4,KY4-KY9,KY9-KY5,KY4-KY8,KY3-KY8 at,KY5-KY6,KY3-KY6 at,KY6-KY10,KY6-KY7 pd"},
{id: "BB", nome: "Bambuzal", cor: "#4fa06c", altas: 2, ideia: "Três andares de floresta: raízes, chão e copas.",
 texto: "Quem cai das copas perde o caminho bom, mas não morre. Cortar bambu abre e fecha passagens, e descer pela raiz é o único jeito de chegar à saída.",
 salas: `BB1 0,2,4,2|Entrada do bambuzal|Primeiro bambu que, cortado, cai e vira ponte. Quem não corta vai pelo fundo, com estacas.
BB9 4,2,3,3|Passo dos bambus|Três andares ligados por troncos. Lanceiros no chão, saída no andar de cima.
BB2 7,1,2,3|Clareira da raposa|A lanterna no meio de tudo: copas em cima, poço embaixo, santuário da raposa trancado à vista.
BB3 9,2,1,4|Poço de bambu|Descida longa com estacas nas paredes: escolher onde cair. Pelo topo abre um atalho para as copas.
BB4 10,4,4,2|Riacho escondido|Pedras no riacho com arqueiros na outra margem. O Jizō fica atrás da queda d'água.
BB5 12,2,3,2|Saída do bambuzal|Arena em dois andares: os guardas usam a passarela, e cair dela separa o grupo.
BB6 9,0,5,2|Trilha das copas|Travessia por galhos que balançam e quebram. Errar devolve ao poço.
BB7 5,1,2,1|Santuário da raposa|Uma sala calma, sem inimigo, com a Onda e a yari. Do fundo sai o caminho para Kyoto.
BB8 10,-2,3,2|Copas altas|Sala secreta só de plataforma: folhas que cedem em sequência até o fragmento de vida.`,
 lig: "BB1-BB9,BB9-BB2,BB2-BB3,BB3-BB4,BB4-BB5,BB5-BB6,BB2-BB6 at,BB3-BB6 at,BB6-BB8,BB2-BB7 pd"},
{id: "VI", nome: "Vila dos arrozais", cor: "#c9a63f", altas: 2, ideia: "A água sobe e desce, e o mapa muda com ela.",
 texto: "Comportas esvaziam ou enchem os arrozais. Seco, aparece o caminho por baixo; cheio, a água leva até os andaimes. É o primeiro quebra-cabeça do jogo.",
 salas: `VI1 0,2,4,2|Arrozal alagado|Apresenta a comporta num lugar seguro: puxar, ver a água baixar, passar por baixo.
VI2 4,1,2,3|Praça dos aldeões|Casas em três alturas em volta da lanterna. A fazenda e os telhados ficam à vista.
VI3 6,2,3,2|Celeiro|Sobe-se por dentro, entre fardos e vigas. O fragmento de fôlego fica atrás das tábuas do sótão.
VI4 12,-1,1,5|Roda d'água|A roda gira de verdade: as pás viram plataformas móveis. É a subida mais difícil até aqui.
VI5 13,-1,3,2|Saída para a casa de chá|Luta entre as casas, com arqueiro no telhado que só para se você subir.
VI6 6,0,6,2|Telhados da vila|Volta por cima até a lanterna, com telhas que quebram e saltos medidos.
VI7 2,1,2,1|Casa de fazenda|Mini chefe dentro da casa, com pouco espaço. Vale o amuleto da raposa.
VI8 4,0,1,1|Dojo|Fica como está.
VI9 9,2,3,2|Várzea do arroz|Duas comportas: a ordem certa abre a passagem, a errada chama fantasmas.
VI10 9,4,2,1|Depósito de arroz|Vira porão que alaga. Pegar o vaga-lume solta a água, e é preciso subir pelos sacos.`,
 lig: "VI1-VI2,VI2-VI8,VI2-VI7 pd,VI2-VI3,VI3-VI9,VI9-VI4,VI9-VI10,VI4-VI6,VI6>VI3,VI2-VI6 at,VI4-VI5"},
{id: "CH", nome: "Casa de chá", cor: "#c26a45", altas: 2, ideia: "Uma casa inteira empilhada, da adega ao telhado.",
 texto: "Desce-se pela cozinha, atravessa-se o porão no escuro e sobe-se por trás até os guardas. O pulo duplo chega no fim e abre de volta a casa toda.",
 salas: `CH1 0,2,3,2|Jardim da casa de chá|Lago com pedras embaixo e varanda em cima. A varanda evita a luta, mas tem tábuas que rangem e caem.
CH2 3,1,2,3|Salão de chá|Dois mezaninos sobre a lanterna. O telhado e os fundos aparecem, mas pedem o pulo duplo.
CH3 5,3,3,2|Cozinha|Luta entre prateleiras em dois andares. Derrubar o inimigo no alçapão conta como vitória.
CH4 5,5,3,2|Adega de chá|Caixas empilhadas formam um labirinto pequeno. O fragmento de vida fica atrás da parede falsa do alto.
CH5 11,1,1,6|Escada de serviço|Seis telas de subida, com lanceiros nos patamares. O Jizō fica no fundo, fora do caminho.
CH6 5,1,3,2|Salão dos guardas|Duas levas com biombos que quebram e mudam a cobertura.
CH7 1,1,2,1|Fundos da casa|Saltos sobre o lago com o pulo duplo. O sino em cima, o leque embaixo: dois caminhos.
CH8 8,5,3,2|Porão das lanternas|Sala escura. A luz é a Hotaru, e as estacas só aparecem perto dela.
CH9 1,0,4,1|Telhado da casa de chá|Cumeeiras com arqueiros e vãos entre elas. Passa a sair do salão, com o pulo duplo.
CH10 8,1,3,2|Pátio do Buda|A ponte cruza por cima, e o Buda fica no fundo do pátio. A saída curta pede o poder recém-ganho; a escada longa volta sem ele.`,
 lig: "CH1-CH2,CH2-CH3,CH3-CH4,CH4-CH8,CH8-CH5,CH5-CH10,CH10-CH6,CH2-CH6 at,CH2-CH7 pd,CH2-CH9 pd,CH7-CH9 pd"},
{id: "PO", nome: "Ponte da névoa", cor: "#6d93a8", altas: 1, ideia: "Tudo cai: o tabuleiro em cima, o rio embaixo.",
 texto: "Você quase nunca vê o próximo apoio inteiro. Cair leva ao rio, que é outro caminho, mais lento e com outros prêmios.",
 salas: `PO1 0,1,3,2|Cabeceira da ponte|O mini chefe luta numa ponte que perde tábuas enquanto a luta dura.
PO2 3,1,4,2|Tabuleiro quebrado|Duas linhas de tábuas. A de cima é rápida e frágil; a de baixo é firme e tem inimigos.
PO3 7,0,2,5|Torre do meio|Cinco telas de altura ligando tabuleiro, névoa e rio. A lanterna fica no meio.
PO4 9,3,4,2|Névoa densa|Barcos aparecem e somem na névoa. Os sinos dos inimigos avisam de onde eles vêm.
PO5 16,2,3,3|Estrada para Osaka|Arena sobre andaimes de três alturas, que caem quando um inimigo grande pisa.
PO6 3,3,4,2|Píer dos barcos|Barcos em sentidos opostos: trocar de barco no meio, com lanceiro no píer.
PO7 9,0,2,2|Torre de vigia|Torre lisa que pede a garra do corvo. A Ema fica no topo, com vista da ponte.
PO8 1,3,2,2|Andaimes da ponte|Sobe por andaimes podres até o fragmento de vida e abre um atalho para a cabeceira.
PO9 13,3,3,2|Vau dos juncos|Juncos escondem estacas e emboscadas. A pedra da Sakura pede um salto a partir do barco.`,
 lig: "PO1-PO2,PO2-PO3,PO2>PO6,PO6-PO3,PO6-PO8,PO1-PO8 at,PO3-PO4,PO3-PO7 parede,PO4-PO9,PO9-PO5"},
{id: "OS", nome: "Osaka", cor: "#3f86b8", altas: 2, ideia: "Porto em movimento: barris, cargas e guindastes.",
 texto: "Barris rolam nas ladeiras e carga sobe e desce nas cordas. A chave do porto fica no canal: é preciso descer antes de poder enfrentar o Ōiwa.",
 salas: `OS1 0,2,3,2|Portão do porto|Barcos atracados viram degraus. Primeiro barril rolando, com espaço para aprender.
OS2 3,1,2,3|Mercado do porto|Barracas embaixo, armazéns em cima. Ferreiro e lanterna no centro.
OS3 8,2,4,2|Beco dos barris|Ladeira com carregadores jogando barris de cima. O barril também acerta os inimigos.
OS4 12,2,1,4|Poço do cais|Elevador de carga por cordas. É preciso trocar de plataforma no meio, com inimigo em cada uma.
OS5 8,4,4,2|Margem do canal|A chave do porto fica do outro lado de barcos que afundam se você parar.
OS6 13,2,3,2|Docas|O mini chefe vigia a porta da arena, com barris dos dois lados.
OS7 5,0,8,2|Telhados dos armazéns|O melhor trecho de velocidade: telhados em alturas diferentes, com cinco pontos de queda. O fragmento de vida fica no alto do andaime de bambu.
OS8 6,4,2,2|Barco de carga|Dentro do casco, com a garra do corvo. As contas ficam no mastro, e o barco leva a Miyajima.
OS9 16,2,3,2|Arena do porto|Cais com água dos dois lados. O impacto do Ōiwa derruba as cargas penduradas.
OS10 13,0,2,2|Armazém de arroz|Vãos entre pilhas que só a esquiva no ar cruza. Prêmio: aljava maior.
OS11 5,2,3,2|Rua dos armazéns|Passagem por dentro dos armazéns ou pela rua. Por dentro há emboscada e mais prata.
OS12 19,2,2,2|Santuário do cais|O Buda fica antes de um vão que o pulo duplo sozinho não alcança. A saída é usar a esquiva no ar.`,
 lig: "OS1-OS2,OS2-OS11,OS11-OS3,OS3-OS4,OS4-OS5,OS4-OS6,OS4-OS7,OS7>OS3,OS2-OS7 at,OS5-OS8 parede,OS7-OS10 ar,OS10>OS6,OS6-OS9 chave,OS9-OS12"},
{id: "KO", nome: "Himeji", cor: "#a7adbd", altas: 3, ideia: "Invadir um castelo subindo, até o terraço.",
 texto: "Oito telas do fosso ao topo. Muralha, telhado, pátio e torre, cada etapa mais alta e com menos chão. A garra do corvo é a única saída.",
 salas: `KO1 0,5,3,2|Colina de bambu|Subida em degraus, com vãos que treinam a esquiva no ar sobre a água.
KO2 3,4,2,3|Vila do castelo|A lanterna fica embaixo, e o castelo aparece no alto como destino.
KO3 5,5,3,2|Fosso seco|O fundo tem estacas, e as passarelas têm arqueiros. O Jizō fica no canto mais fundo.
KO4 11,2,1,5|Muralha externa|Cinco telas de subida sob flechas, com recuos na pedra para se proteger.
KO5 5,3,6,2|Telhados do castelo|Dois níveis de telhado com ninjas que trocam de nível junto com você.
KO6 12,2,3,2|Pátio do castelo|A emboscada vem dos telhados. Uma maldição no chão esconde o jardim de pedras.
KO7 15,-1,1,5|Torre do castelo|Na ida, sobe-se por vigas até o terraço. Na volta, a parte lisa pede a garra e leva a Onomichi.
KO8 10,-1,3,2|Terraço do castelo|Três telhados sem chão entre eles. A Kagerō salta de um para outro, e a queda custa vida.
KO9 12,4,3,2|Jardim de pedras|Quebra-cabeça calmo: ler o desenho na areia para achar o fragmento de vida.
KO10 2,1,1,4|Poço da colina|Poço de quatro telas só de parede. A aljava fica no meio, e a tantō no topo, depois das estacas.
KO11 8,5,3,2|Caminho das muralhas|Passagem dupla: por fora com vãos, por dentro com lanceiros em corredor estreito.
KO12 13,-1,2,2|Altar do terraço|Depois da Kagerō, o chão se abre até o Buda. Só se sai subindo entre duas paredes.`,
 lig: "KO1-KO2,KO2-KO3,KO3-KO11,KO11-KO4,KO4-KO5,KO4-KO6,KO5>KO3,KO2-KO5 at,KO2-KO10 parede,KO6-KO7,KO6-KO9 veu,KO7-KO12,KO12-KO8"},
{id: "ON", nome: "Onomichi", cor: "#b5678f", altas: 2, ideia: "Descer uma ladeira que se dobra sobre si mesma.",
 texto: "Becos estreitos, muros para subir e gatos que mostram o caminho certo. Aqui a garra do corvo passa a ser usada em luta, não só em subida.",
 salas: `ON1 0,1,3,2|Ladeira dos templos|Escadaria com muros laterais: pela garra dá para passar por cima da luta.
ON2 3,1,2,3|Praça do templo|A lanterna, a capela sob maldição e o poço que desce para os becos.
ON3 5,2,3,2|Beco estreito|Luta entre duas paredes: subir, saltar e cair atrás do inimigo.
ON4 8,2,1,6|Escadaria dos gatos|Seis telas de descida com várias saídas. O gato espera na que tem segredo.
ON5 9,6,3,2|Mercado da ladeira|Toldos que afundam com o peso e lançam para cima.
ON6 4,4,4,2|Becos de baixo|Labirinto curto com três portas e uma alavanca, que devolve à praça.
ON7 15,5,3,3|Cemitério da encosta|Três terraços alagados. Os fantasmas atravessam as paredes, você não.
ON8 18,5,3,2|Beco do assassino|Beco com paredes altas dos dois lados: subir é o jeito de fugir do veneno do Mukade.
ON9 9,4,3,2|Casas geminadas|Casas alagadas que pedem o passo da garça. Vale a carpa e abre a rota para Iwakuni.
ON10 5,1,2,1|Capela selada|Três véus e uma ordem para cortar. O yumi e o fragmento de fôlego ficam em lados opostos.
ON11 2,4,2,2|Telhados da ladeira|Subida em telhas que caem: parar é voltar ao começo.
ON12 12,5,3,3|Escadas do mercado|Escadas cruzadas em três andares, com barris descendo por elas.
ON13 21,5,2,2|Jardim do templo|O Buda fica cercado por véus. O primeiro corte abre a saída, o segundo abre um prêmio.`,
 lig: "ON1-ON2,ON2-ON3,ON3-ON4,ON4-ON6,ON4-ON5,ON2-ON6 at,ON2-ON10 veu,ON6-ON11,ON5-ON9 garca,ON5-ON12,ON12-ON7,ON7-ON8,ON8-ON13"},
{id: "IW", nome: "Iwakuni", cor: "#3f9a92", altas: 2, ideia: "Os arcos da ponte por cima, o rio cheio por baixo.",
 texto: "Chuva e correnteza empurram você. O corte do véu abre passagens no meio da luta, e quem controla a altura controla o combate.",
 salas: `IW1 0,2,3,2|Margem do rio|Troncos descendo a correnteza servem de apoio por pouco tempo.
IW2 3,2,2,3|Posto da ponte|A lanterna entre dois caminhos: arcos em cima, pedras embaixo.
IW3 5,2,5,2|Pontes Kintai|Cinco arcos de verdade, com subida e descida. Os inimigos ocupam o topo de cada um.
IW4 5,4,5,2|Pedras do rio|Por baixo dos arcos, contra a corrente. O mini chefe fecha o caminho e o Jizō fica no meio do rio.
IW5 10,0,1,6|Torre da margem|Seis telas, com véus que fecham a subida e janelas para passar por fora.
IW6 14,0,3,2|Acampamento|Dá para entrar pela frente ou por cima das tendas. O alarme chama mais uma leva.
IW7 17,0,3,2|Duelo sobre a ponte|Duelo limpo: um arco grande, sem plataformas. A forma do chão muda a distância dos golpes.
IW8 14,2,3,2|Torre alagada|Mergulho por dentro da torre: a água sobe em ciclos, e o prêmio fica no fundo.
IW9 1,4,2,1|Píer selado|Corrida sobre a água até a Lua, sem lugar para parar.
IW10 11,0,3,2|Trilha do mirante|Beirada com vento contra: esperar a rajada passar para saltar.
IW11 20,0,2,2|Altar da ponte|O Buda fica na margem. A saída é correr sobre a água, com o fôlego quase na conta.`,
 lig: "IW1-IW2,IW2-IW3,IW2-IW4,IW3>IW4,IW3-IW5,IW4-IW5,IW2-IW9 garca,IW5-IW10,IW10-IW6,IW6-IW7,IW6-IW8 veu,IW7-IW11"},
{id: "MI", nome: "Miyajima", cor: "#d9907a", altas: 2, ideia: "A maré decide por onde se passa.",
 texto: "A água sobe e desce sozinha. Na baixa, anda-se no fundo; na alta, corre-se por cima com a garça. Os cinco poderes já estão na mão e começam a se misturar.",
 salas: `MI1 0,2,3,2|Praia de Miyajima|Mostra a maré subindo e baixando antes de ela ser perigosa.
MI2 3,1,2,3|Pátio do santuário|Lanterna e Jizō juntos. A maré alcança só o andar de baixo.
MI3 5,2,4,2|Corredores sobre palafitas|Tábuas que caem em cima, mar embaixo e o mini chefe no fim do corredor.
MI4 9,2,1,4|Poço da maré|Só se sobe com a água alta, só se sai por baixo com a água baixa.
MI5 13,3,4,3|Torii no mar|A maior travessia do jogo: garça, esquiva no ar e pulo duplo na mesma sequência.
MI6 17,4,3,2|Barco para Fukuoka|Luta no convés que balança e muda a inclinação do piso.
MI7 5,0,5,2|Bosque sagrado|Troncos altos para subir com a garra, e arqueiros que forçam a sair da parede.
MI8 1,1,2,1|Passarela de madeira|Atrás do véu, uma corrida sobre a água contra a maré. Vale vida máxima.
MI9 6,-2,3,2|Altar do bosque|Troncos espaçados sobre estacas, com arqueiros. No fim, o fragmento de fôlego.
MI10 10,4,3,2|Praia dos lampiões|Os lampiões marcam onde a areia é firme. Apagou, a água vem.`,
 lig: "MI1-MI2,MI2-MI3,MI3-MI4,MI4-MI10,MI4-MI7,MI2-MI7 at,MI2-MI8 veu,MI7-MI9,MI10-MI5,MI5-MI6"},
{id: "FU", nome: "Fukuoka", cor: "#8a63c4", altas: 3, ideia: "A prova final: cada ala cobra um poder.",
 texto: "Um castelo que usa tudo o que as outras regiões ensinaram, com orbes de maldição no meio. É a região mais difícil, com lanterna logo antes do trono.",
 salas: `FU1 0,5,3,2|Portão amaldiçoado|Véus que voltam a fechar: cortar e passar antes, com inimigos dos dois lados.
FU2 3,4,2,3|Pátio morto|A lanterna, e as três alas do castelo à vista.
FU3 5,5,4,2|Fosso de névoa|Ala da água e da esquiva: névoa, correnteza e véus no meio do salto.
FU4 9,2,1,5|Celas|Ala da garra: cinco telas de paredes com orbes subindo e descendo.
FU5 13,3,2,2|Cela do ferreiro|Pausa sem inimigo. A última têmpera pede achar a alavanca da cela.
FU6 13,1,3,2|Muralha roxa|Última luta de levas, em dois andares, com um véu dividindo o campo.
FU7 16,-2,1,5|Salão dos orbes|Lanterna embaixo e a subida final entre orbes: os cinco poderes em uma sala.
FU8 13,-2,3,2|Trono do feiticeiro|O salão muda com a luta: plano no começo, depois os véus dividem o piso.
FU9 5,3,4,2|Passagem dos guardas|Corredor de lanceiros com passagem por trás das paredes para pegá-los de costas.
FU10 1,4,2,1|Jardim morto|Lago parado que gasta mais fôlego. Vale vida máxima.
FU11 5,1,3,2|Sótão dos guardas|No escuro, entre orbes que patrulham. Dá para passar sem lutar.
FU12 10,1,3,3|Adarve do castelo|Muralha quebrada em três alturas, com espinhos e vãos de esquiva.`,
 lig: "FU1-FU2 veu,FU2-FU3,FU3-FU4,FU4-FU9,FU4-FU12,FU2-FU9 at,FU2-FU10 garca,FU9-FU11,FU12-FU6,FU6-FU5,FU6-FU7,FU7-FU8"}];
// caminho da história entre as regiões
const HISTORIA = "KY5-BB1,BB5-VI1,VI5-CH1,CH5-PO1 pd,PO5-OS1,OS12-KO1 ar,KO7-ON1 parede,ON13-IW1 veu,IW11-MI1 garca,MI6-FU1";
// passagens novas entre regiões
const PONTES = [["KY7","BB7","pd","Kyoto","Bambuzal","Os dois santuários da raposa se ligam por trás."],["VI4","PO8","garca","Vila","Ponte","O canal da roda d'água deságua no rio da ponte."],["OS8","MI8","garca","Osaka","Miyajima","O barco de carga faz a rota do mar."],["ON9","IW9","garca","Onomichi","Iwakuni","As casas alagadas dão no píer selado."]];
// esboços: s maciço, p plataforma, t tábua que cai, e estaca, a água, v véu [x,y,altura], b inimigo, r orbe, o prêmio ou Buda, x tampa
const ESBOCOS = [
["Cinco salas do Buda", "Hoje: o mesmo piso reto de 36 blocos nas cinco. Proposta: cada uma só deixa sair fazendo uso do poder que deu.", [
 ["CH10","Pulo duplo: subir do pátio",72,27,{s:[[0,24,72,3],[0,12,12,12],[60,12,12,12],[55,20,5,4],[57,16,3,4]],p:[[17,12,8],[30,12,8],[43,12,8],[54,12,4],[14,17,5]],o:[[36,24]]}],
 ["OS12","Esquiva no ar: cruzar o vão",48,27,{s:[[0,16,17,11],[31,16,17,11]],a:[[17,21,14,6]],o:[[7,16]]}],
 ["KO12","Garra do corvo: sair pela chaminé",48,27,{s:[[0,24,48,3],[0,10,18,3],[30,10,18,3],[18,10,2,10],[28,10,2,10]],x:[[20,10,8]],o:[[38,24]]}],
 ["ON13","Corte do véu: abrir a saída",48,27,{s:[[0,20,48,7],[20,11,12,2]],v:[[34,0,20],[19,0,11]],o:[[10,20]]}],
 ["IW11","Passo da garça: correr na água",48,27,{s:[[0,19,14,8],[40,19,8,8]],a:[[14,20,26,7]],o:[[7,19]]}]]],
["Cinco baús secretos", "Hoje: três salas são iguais bloco a bloco, e as outras duas também são iguais entre si.", [
 ["ON11","Telhas que caem",48,27,{s:[[0,24,48,3],[0,8,15,2]],t:[[34,20,6],[24,16,6],[34,12,6],[22,9,6]],o:[[4,8]]}],
 ["MI9","Troncos sobre estacas",72,27,{s:[[0,24,10,3],[62,20,10,7]],p:[[15,21,6],[27,17,6],[39,21,6],[50,17,6]],e:[[10,27,52]],b:[[30,17],[53,17]],o:[[67,20]]}],
 ["FU11","Orbes no escuro",72,27,{s:[[0,24,72,3],[0,12,58,2]],p:[[63,18,6]],r:[[20,20],[42,20],[34,8]],o:[[4,12]]}],
 ["CH9","Cumeeiras com arqueiros",96,14,{s:[[0,9,20,5],[26,7,16,7],[48,10,14,4],[68,6,12,8],[86,8,10,6]],b:[[34,7],[74,6]],o:[[92,8]]}],
 ["VI10","Porão que alaga",48,14,{s:[[0,12,48,2]],p:[[34,9,6],[23,6,6],[11,4,7]],a:[[0,8,48,4]],o:[[14,4]]}]]],
["Cinco arenas de chefe", "Hoje: quatro têm o mesmo piso reto e a do Ryūga é parecida. Proposta: o chefe continua com piso firme para lutar, e cada arena ganha relevo e perigos próprios.", [
 ["OS9","Ōiwa: cais e cargas penduradas",72,27,{s:[[10,18,52,9]],a:[[0,21,10,6],[62,21,10,6]],p:[[18,10,9],[45,10,9]],b:[[48,18]]}],
 ["KO8","Kagerō: três telhados",72,27,{s:[[2,18,18,9],[26,14,20,13],[52,18,18,9]],b:[[36,14]]}],
 ["ON8","Mukade: beco com paredes",72,27,{s:[[0,22,72,5],[0,0,12,16],[60,0,12,16]],p:[[31,12,10]],b:[[46,22]]}],
 ["IW7","Ryūga: um arco só",72,27,{s:[[0,20,12,7],[12,18,10,3],[22,16,28,3],[50,18,10,3],[60,20,12,7]],a:[[12,23,48,4]],b:[[42,16]]}],
 ["FU8","Yomikage: véus dividem o salão",72,27,{s:[[0,21,72,6],[4,18,14,3]],v:[[28,0,21],[50,0,21]],b:[[11,18]]}]]]];
if (typeof module !== "undefined") module.exports = {REGIOES, HISTORIA, PONTES, DA, ESBOCOS};
