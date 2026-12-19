#!/usr/bin/env python3
"""Gera Partes 2 (mecânicas) e 3 (itens) sobre o mapa aprovado.
Não altera mecânicas/itens existentes: só detalha o novo sobre a base."""
import csv, os
D = os.path.dirname(os.path.abspath(__file__))

def write(name, fields, rows):
    with open(os.path.join(D, name), 'w', newline='', encoding='utf-8') as f:
        w = csv.DictWriter(f, fieldnames=fields); w.writeheader()
        for r in rows: w.writerow(r)
    print(name, len(rows))

# ---------- Parte 2: poderes ----------
PF = ['id','nome','nome_jp','onde_obtem','sala_id','descricao','botao','distancia_px',
      'altura_px','duracao_s','custo_folego','recarga','obstaculos_que_vence','uso_em_combate']
poderes = [
 dict(id='pulo_duplo', nome='Pulo do vaga-lume', nome_jp='蛍跳び Hotaru-tobi',
   onde_obtem='Hotaru ensina após o mini-chefe guardas do feiticeiro', sala_id='CH06',
   descricao='Segundo pulo no ar, com um clarão de vaga-lumes sob os pés. Alcança plataformas altas e corrige quedas.',
   botao='pulo (no ar)', distancia_px=180, altura_px=220, duracao_s=0.45, custo_folego=0,
   recarga='ao pousar ou agarrar parede',
   obstaculos_que_vence='plataformas altas; secretas de Kyoto/Bambuzal/Vila/Casa de chá (KY11 BB11 VI11 CH11); descida para a Ponte da névoa',
   uso_em_combate='pular por cima de investidas e cair com kabuto-wari ou golpe descendente'),
 dict(id='esquiva_aerea', nome='Esquiva aérea (Casca da cigarra)', nome_jp='空蝉 Utsusemi',
   onde_obtem='Recompensa de Ōiwa, chefe de Osaka', sala_id='OS10',
   descricao='Rolamento no ar na direção apertada, deixando uma casca espectral para trás. Atravessa buracos largos sem pousar.',
   botao='esquiva (no ar)', distancia_px=420, altura_px=60, duracao_s=0.35, custo_folego=25,
   recarga='1 uso por voo; recarrega ao pousar',
   obstaculos_que_vence='buracos largos de Kobe em diante; sala opcional de Osaka OS05; névoa densa PO10',
   uso_em_combate='invencível por 0,25 s no ar: atravessa projéteis e o especial de chefes, reposicionando atrás do inimigo'),
 dict(id='garra_do_corvo', nome='Garra do corvo', nome_jp='鴉爪 Karasu-zume',
   onde_obtem='Recompensa de Kagerō, chefe de Kobe/Himeji', sala_id='KO10',
   descricao='Agarra paredes de bambu e pedra e pula de uma para outra, subindo poços estreitos. Deslizar pela parede é lento e controlado.',
   botao='direção contra a parede + pulo', distancia_px=260, altura_px=300, duracao_s=0,
   custo_folego=10, recarga='custo por pulo; sem recarga entre paredes opostas',
   obstaculos_que_vence='poços verticais altos; secretas PO11 e OS11 (backtracking); fosso seco KO04; atalho Osaka→PO11',
   uso_em_combate='subir pela parede da arena para escapar de ataques de área e cair com golpe descendente'),
 dict(id='corte_do_veu', nome='Corte do véu', nome_jp='帳斬り Tobari-giri',
   onde_obtem='Recompensa de Mukade, chefe de Okayama/Onomichi', sala_id='ON07',
   descricao='Corte carregado de luz de vaga-lume que rasga barreiras de maldição roxa. A barreira cortada não volta.',
   botao='↑ + ataque (segurar 0,4 s)', distancia_px=160, altura_px=140, duracao_s=0.4,
   custo_folego=20, recarga='2 s',
   obstaculos_que_vence='barreiras de maldição roxa; secreta KO11; muralha roxa FU02 e atalhos roxos de Iwakuni/Miyajima/Fukuoka',
   uso_em_combate='quebra escudos e destrói orbes do feiticeiro num golpe; dano 35 em inimigos amaldiçoados'),
 dict(id='passo_da_garca', nome='Passo da garça', nome_jp='鷺歩き Sagi-aruki',
   onde_obtem='Recompensa de Ryūga, chefe de Iwakuni', sala_id='IW07',
   descricao='Anda e corre sobre a superfície da água enquanto houver fôlego, deixando círculos de luz a cada passo. Sem fôlego, afunda e volta à margem com dano.',
   botao='automático ao correr sobre a água (↓ desativa e mergulha)', distancia_px=0,
   altura_px=0, duracao_s=0, custo_folego='12/s correndo; 6/s andando',
   recarga='fôlego volta sozinho em terra firme',
   obstaculos_que_vence='rios e mar: secretas ON11 IW11 MI11 FU11; torii no mar MI05; fosso de névoa FU05; píer IW09',
   uso_em_combate='atravessa arenas alagadas sem perder ritmo e permite combo correndo sobre a água'),
]
write('mecanicas_poderes.csv', PF, poderes)

# ---------- Parte 2: exploração ----------
EF = ['id','tema','nome','descricao','como_percebe_ou_abre','numeros','salas','requisito']
exploracao = [
 dict(id='parede_quebravel', tema='parede quebrável', nome='Parede rachada',
   descricao='Trecho de parede de pedra/bambu que desmorona e abre passagem, geralmente para baú ou atalho.',
   como_percebe_ou_abre='rachaduras claras, poeira caindo ao passar perto, som oco ao bater; Hotaru olha para ela',
   numeros='3 golpes de combo (ou 1 corte do véu); não gasta fio da espada',
   salas='KY04 BB06 VI07 CH10 PO08 OS07 KO07 ON10 IW10 MI10 FU04', requisito=''),
 dict(id='parede_falsa', tema='parede quebrável', nome='Parede falsa de santuário',
   descricao='Parede sem rachadura que esconde sala secreta; só existe nas entradas das secretas xx11.',
   como_percebe_ou_abre='vaga-lumes pousados nela e corrente de ar com pétalas; sem marca visual direta',
   numeros='1 golpe; abre para sempre', salas='KY11 BB11 VI11 CH11 PO11 OS11 KO11 ON11 IW11 MI11 FU11',
   requisito='poder da secreta (ver mapa_salas.csv)'),
 dict(id='alavanca', tema='atalho', nome='Alavanca de portão',
   descricao='Alavanca que abre portão de madeira/pedra e cria atalho permanente para a lanterna da região.',
   como_percebe_ou_abre='interagir; animação do portão abrindo e som de madeira',
   numeros='uso único; portão fica aberto no save', salas='KY09 BB09 VI10 CH07 PO06 OS01 KO09 ON08 IW02 MI09 FU08',
   requisito=''),
 dict(id='atalho_bb02_ky11', tema='atalho mão única', nome='Porta de pedra do bambuzal',
   descricao='Atalho Bambuzal→secreta de Kyoto: porta de pedra empurrada só pelo lado do Bambuzal.',
   como_percebe_ou_abre='interagir em BB02 empurrando; do lado de KY11 é parede lisa',
   numeros='abre para sempre após o primeiro uso', salas='BB02 KY11', requisito='chegar a BB02'),
 dict(id='atalho_os01_po11', tema='atalho mão única', nome='Corda da torre de vigia',
   descricao='Atalho Osaka→secreta da Ponte: corda jogada do alto de OS01 que desce até PO11.',
   como_percebe_ou_abre='interagir em OS01 para soltar a corda; subir exige garra do corvo',
   numeros='descida livre; subida só com garra do corvo', salas='OS01 PO11', requisito='garra do corvo para voltar'),
 dict(id='atalho_mi04_iw11', tema='atalho mão única', nome='Barco da maré baixa',
   descricao='Atalho Miyajima→secreta de Iwakuni: barco que só sai com a maré baixa, de MI04 para IW11.',
   como_percebe_ou_abre='interagir em MI04; não há barco de volta',
   numeros='viagem única por uso; volta pelo caminho normal', salas='MI04 IW11', requisito='passo da garça para alcançar MI04'),
 dict(id='elevador', tema='atalho', nome='Elevador de corda e contrapeso',
   descricao='Plataforma de madeira que liga o fundo e o topo de poços verticais, encurtando o backtracking.',
   como_percebe_ou_abre='interagir na alavanca de qualquer ponta; a primeira descida/subida é a pé',
   numeros='velocidade 220 px/s; para nos dois extremos', salas='OS08 CH08 KO09 FU04',
   requisito='alcançar uma das pontas a pé primeiro'),
 dict(id='mapa_cartografo', tema='mapa do jogador', nome='Cartógrafo por região',
   descricao='NPC que vende o contorno da região: salas não visitadas aparecem como silhueta, sem conteúdo.',
   como_percebe_ou_abre='comprar com prata; nas regiões com dojo fica na loja, nas outras junto à lanterna',
   numeros='preço em mecanicas_mapa.md (50 a 200 de prata por região)',
   salas='KY06 BB03 VI02 CH03 PO04 OS02 KO02 ON06 IW03 MI02 FU03', requisito=''),
 dict(id='marcadores', tema='mapa do jogador', nome='Marcadores automáticos e comprados',
   descricao='Ícones no mapa: alguns aparecem sozinhos, outros são pacotes vendidos pelo cartógrafo.',
   como_percebe_ou_abre='automáticos ao descobrir; comprados valem para todas as regiões já mapeadas',
   numeros='preços em mecanicas_mapa.md (50 a 150 de prata por pacote)',
   salas='VI02 OS02 KO02 IW03 MI02', requisito='ter o mapa da região'),
]
write('mecanicas_exploracao.csv', EF, exploracao)

# ---------- Parte 3: formato comum ----------
IF = ['id','nome','nome_jp','tipo','efeito','numeros','custo','preco_prata','onde','requisito','obrigatorio']
def item(id,nome,jp,tipo,efeito,numeros,custo,preco,onde,req=''):
    return dict(id=id,nome=nome,nome_jp=jp,tipo=tipo,efeito=efeito,numeros=numeros,
                custo=custo,preco_prata=preco,onde=onde,requisito=req,obrigatorio='nao')

amuletos = [
 # existentes (efeito intocado; só custo/sala registrados)
 item('am_omamori','Omamori vermelho','赤いお守り','amuleto existente','+25 de vida máxima','vida máxima 100→125',2,0,'KY06'),
 item('am_tsuru','Tsuru dourado','金の鶴','amuleto existente','ao levar dano, perde só 1 segmento da barra especial','perde 1 segmento em vez de zerar',2,0,'CH03'),
 item('am_firefly','Lanterna de vaga-lume','蛍提灯','amuleto existente','Hotaru aguenta 1 golpe a mais','corações da Hotaru 3→4',1,0,'VI06'),
 # os 9 das secretas
 item('am_magatama','Magatama de jade','勾玉','amuleto','dano maior com o fio da espada em bom estado','+15% de dano com fio acima de 50%',2,0,'KY11','pulo duplo'),
 item('am_wave','Onda de Hokusai','波','amuleto','esquiva mais longa e barata','distância da esquiva +20%; custo de fôlego da esquiva -25%',1,0,'BB11','pulo duplo'),
 item('am_kitsune','Máscara de kitsune','狐面','amuleto','inimigos demoram a notar o Mukuro; primeiro golpe furtivo dói mais','detecção +0,8 s; primeiro golpe em inimigo distraído +50%',2,0,'VI11','pulo duplo'),
 item('am_bell','Sino do santuário','鈴','amuleto','sino toca quando Hotaru vai ser atingida e ela fica intocável por instantes','invencibilidade da Hotaru por 1 s; recarga 20 s',1,0,'CH11','pulo duplo'),
 item('am_ema','Ema da fortuna','絵馬','amuleto','inimigos derrubam mais moedas','prata +20% (arredonda para cima)',1,0,'PO11','garra do corvo'),
 item('am_beads','Contas de oração','数珠','amuleto','fôlego volta mais rápido e correr cansa menos','regeneração de fôlego +40%; custo de correr -50%',2,0,'OS11','garra do corvo'),
 item('am_gourd','Cabaça do monge','瓢箪','amuleto','onigiri cura mais','cura do onigiri +50%',2,0,'KO11','corte do véu'),
 item('am_koi','Carpa koi dourada','鯉','amuleto','ao morrer, Hotaru puxa o Mukuro de volta uma vez','revive com 30% da vida; 1 vez por descanso na lanterna',3,0,'ON11','passo da garça'),
 item('am_comb','Pente de tartaruga','櫛','amuleto','fio da espada desgasta mais devagar','desgaste do fio -30%',1,0,'IW11','passo da garça'),
 # 8 novos
 item('am_tanuki','Folha de tanuki','狸','amuleto novo','espinhos e quedas machucam menos','dano de espinhos/queda -50%',2,300,'VI02','comprar no dojo da Vila'),
 item('am_wagasa','Guarda-chuva de papel','和傘','amuleto novo','segurar pulo no ar abre o guarda-chuva e cai devagar','velocidade de queda máxima 120 px/s',1,400,'OS02','comprar no dojo de Osaka'),
 item('am_daruma','Daruma de um olho','達磨','amuleto novo','depois de aparar, o próximo golpe é mais forte','próximo golpe após aparar +35% de dano',2,600,'KO02','comprar no dojo de Himeji'),
 item('am_inari','Raposa de Inari','稲荷','amuleto novo','especial do fantasma mais forte e barra enche mais rápido','dano do especial +30%; ganho de barra +20%',3,900,'IW03','comprar no dojo de Iwakuni'),
 item('am_oni','Chifre de oni','鬼','amuleto novo','troca vida por dano bruto','dano +25%; vida máxima -25',3,1200,'MI02','comprar no dojo da ilha'),
 item('am_sakura','Pétala de sakura','桜','amuleto novo','Hotaru se recupera sozinha e acompanha melhor','1 coração da Hotaru a cada 3 min sem dano; velocidade dela +15%',1,0,'PO10','esquiva aérea (baú opcional)'),
 item('am_kame','Casco de tartaruga','亀','amuleto novo','aguenta mais dano, mas anda mais devagar','dano recebido -20%; velocidade de andar/correr -10%',2,0,'ON04','corte do véu (baú opcional)'),
 item('am_moon','Lua cheia de prata','満月','amuleto novo','janela do aparar mais generosa','janela de aparar +40 ms',2,0,'FU02','passo da garça (baú opcional)'),
 # sinergias (não ocupam entalhe nem peça)
 item('sin_correnteza','Sinergia: Correnteza (am_wave + am_beads)','流れ','sinergia','esquiva não gasta fôlego e deixa rastro de água que atordoa','custo da esquiva 0; rastro atordoa 0,5 s',0,0,'BB11','equipar am_wave e am_beads'),
 item('sin_fio_perfeito','Sinergia: Fio perfeito (am_magatama + am_comb)','完璧な刃','sinergia','com o fio quase intacto ele não desgasta e o dano sobe mais','fio acima de 80%: desgaste 0 e dano +10% extra',0,0,'KY11','equipar am_magatama e am_comb'),
]
write('itens_amuletos.csv', IF, amuletos)

progresso = [
 item('frag_vida_1','Fragmento de vaso de vida 1','命の欠片','fragmento de vida','4 fragmentos = +1 vaso (+25 de vida máxima)','fragmento 1 de 8',0,0,'KY02','pulo duplo (baú opcional)'),
 item('frag_vida_2','Fragmento de vaso de vida 2','命の欠片','fragmento de vida','4 fragmentos = +1 vaso (+25 de vida máxima)','fragmento 2 de 8',0,0,'VI09','pulo duplo (baú opcional)'),
 item('frag_vida_3','Fragmento de vaso de vida 3','命の欠片','fragmento de vida','4 fragmentos = +1 vaso (+25 de vida máxima)','fragmento 3 de 8',0,0,'OS05','esquiva aérea (baú opcional)'),
 item('frag_vida_4','Fragmento de vaso de vida 4','命の欠片','fragmento de vida','4 fragmentos = +1 vaso (+25 de vida máxima)','fragmento 4 de 8: completa o 1º vaso',0,0,'KO04','garra do corvo (baú opcional)'),
 item('frag_vida_5','Fragmento de vaso de vida 5','命の欠片','fragmento de vida','4 fragmentos = +1 vaso (+25 de vida máxima)','fragmento 5 de 8',0,0,'ON04','corte do véu (baú opcional)'),
 item('frag_vida_6','Fragmento de vaso de vida 6','命の欠片','fragmento de vida','4 fragmentos = +1 vaso (+25 de vida máxima)','fragmento 6 de 8',0,0,'IW09','passo da garça (baú opcional)'),
 item('frag_vida_7','Fragmento de vaso de vida 7','命の欠片','fragmento de vida','4 fragmentos = +1 vaso (+25 de vida máxima)','fragmento 7 de 8',0,0,'MI11','passo da garça + corte do véu (secreta)'),
 item('frag_vida_8','Fragmento de vaso de vida 8','命の欠片','fragmento de vida','4 fragmentos = +1 vaso (+25 de vida máxima)','fragmento 8 de 8: completa o 2º vaso',0,0,'FU11','passo da garça + corte do véu (secreta)'),
 item('frag_folego_1','Fragmento de fôlego 1','息の欠片','fragmento de fôlego','4 fragmentos = +25 de fôlego máximo','fragmento 1 de 4',0,0,'CH02','pulo duplo (baú opcional)'),
 item('frag_folego_2','Fragmento de fôlego 2','息の欠片','fragmento de fôlego','4 fragmentos = +25 de fôlego máximo','fragmento 2 de 4',0,0,'PO10','esquiva aérea (baú opcional)'),
 item('frag_folego_3','Fragmento de fôlego 3','息の欠片','fragmento de fôlego','4 fragmentos = +25 de fôlego máximo','fragmento 3 de 4',0,0,'ON10','parede quebrável'),
 item('frag_folego_4','Fragmento de fôlego 4','息の欠片','fragmento de fôlego','4 fragmentos = +25 de fôlego máximo','fragmento 4 de 4: fôlego máximo +25',0,0,'MI04','passo da garça (baú opcional)'),
 item('onigiri_extra_1','Bolsa de onigiri maior 1','おにぎり袋','onigiri máximo','+1 onigiri máximo (começa com 3, teto 6)','máximo 3→4',0,500,'OS02','comprar no dojo de Osaka'),
 item('onigiri_extra_2','Bolsa de onigiri maior 2','おにぎり袋','onigiri máximo','+1 onigiri máximo','máximo 4→5',0,800,'KO02','comprar no dojo de Himeji'),
 item('onigiri_extra_3','Bolsa de onigiri maior 3','おにぎり袋','onigiri máximo','+1 onigiri máximo','máximo 5→6',0,1200,'MI02','comprar no dojo da ilha'),
 item('entalhe_1','Entalhe extra 1','刻み','entalhe','+1 entalhe para amuletos (começa com 3)','entalhes 3→4',0,0,'OS10','derrotar Ōiwa'),
 item('entalhe_2','Entalhe extra 2','刻み','entalhe','+1 entalhe para amuletos','entalhes 4→5',0,0,'ON07','derrotar Mukade'),
 item('entalhe_3','Entalhe extra 3','刻み','entalhe','+1 entalhe para amuletos (teto 6, fora colecionável)','entalhes 5→6',0,0,'IW07','derrotar Ryūga'),
 item('espada_nv1','Espada reforçada nível 1','刀・改一','melhoria de espada','ferreiro do porto de Osaka (OS06) refaz o fio','dano +15%; fio dura +25%',0,800,'OS06','pagar o ferreiro'),
 item('espada_nv2','Espada reforçada nível 2','刀・改二','melhoria de espada','ferreiro do porto de Osaka (OS06), com aço de Himeji','dano +30% no total; fio dura +50%',0,1600,'OS06','nível 1 e pagar o ferreiro'),
 item('espada_nv3','Espada reforçada nível 3','刀・改三','melhoria de espada','ferreiro prisioneiro libertado em Fukuoka (FU09) tempera a lâmina final','dano +50% no total; fio nunca cai abaixo de 20%',0,2500,'FU09','libertar o ferreiro e pagar'),
]
write('itens_progresso.csv', IF, progresso)

tecnicas = [
 item('tsubame','Tsubame-gaeshi','燕返し','técnica existente','ataque depois do 3º corte','dano 24',0,150,'VI02','dojo da Vila'),
 item('senko','Senkō','閃光','técnica existente','ataque durante a esquiva','dano 20',0,250,'OS02','dojo de Osaka'),
 item('kabuto','Kabuto-wari','兜割り','técnica existente','ataque no ar bem alto','dano 28',0,300,'KO02','dojo de Himeji'),
 item('kaeshi','Kaeshi-waza','返し技','técnica existente','ataque logo após aparar','dano 26',0,400,'IW03','dojo de Iwakuni'),
 item('kaiten','Kaiten-giri','回転斬り','técnica existente','segurar o ataque e soltar','dano 34',0,600,'MI02','dojo da ilha'),
 item('nagare','Nagare (correnteza)','流れ','técnica nova','ataque ao pousar do pulo vira corte rasteiro que avança','dano 18; avança 200 px',0,100,'KY09','sensei viajante no Portão de Kyoto'),
 item('takewari','Take-wari (corta-bambu)','竹割り','técnica nova','↑ + ataque corta projéteis no ar','dano 16; destrói projéteis',0,200,'BB10','lenhador ex-samurai na Cabana do lenhador'),
 item('chasen','Chasen (batedor de chá)','茶筅','técnica nova','↓ + ataque no ar: giro descendente que acerta em volta','dano 22 em área de 180 px',0,350,'CH10','mestra do chá no Depósito de chá'),
 item('namigaeshi','Nami-gaeshi (devolve a onda)','波返し','técnica nova','aparar projétil devolve o projétil ao dono','dano do projétil +10',0,450,'PO09','pescador no Píer dos pescadores'),
 item('kagenui','Kage-nui (costura a sombra)','影縫い','técnica nova','especial com meia barra: some e reaparece atrás do inimigo cortando','dano 30; custa metade da barra especial',0,700,'ON03','dojo de Onomichi reaberto'),
 item('honoogaeshi','Honoo-gaeshi (devolve a chama)','炎返し','técnica nova','com a barra especial cheia, ataque vira corte de chama sem gastar a barra','dano 40; recarga 5 s',0,1000,'FU09','ferreiro prisioneiro libertado'),
]
write('itens_tecnicas.csv', IF, tecnicas)

chaves = [
 item('chave_cha','Chave do portão da casa de chá','茶屋の鍵','chave','abre o portão da descida para a Ponte da névoa (CH07→PO01)','uso único',0,0,'CH06','derrotar os guardas do feiticeiro (mini-chefe)'),
 item('chave_porto','Chave da arena do porto','港の鍵','chave','abre a arena de Ōiwa (OS10)','uso único',0,0,'OS08','derrotar o brutamontes do Poço do cais (mini-chefe)'),
 item('chave_castelo','Chave do terraço do castelo','城の鍵','chave','abre o terraço de Kagerō (KO10)','uso único',0,0,'KO08','derrotar o samurai veterano da Torre do castelo (mini-chefe)'),
 item('chave_templo','Chave do telhado do templo','寺の鍵','chave','abre o telhado de Mukade (ON07)','uso único',0,0,'ON02','derrotar o assassino aprendiz do Templo da encosta (mini-chefe)'),
 item('chave_ponte','Chave do duelo da ponte','橋の鍵','chave','abre o duelo com Ryūga (IW07)','uso único',0,0,'IW08','derrotar o samurai veterano das Pedras do rio (mini-chefe)'),
 item('chave_santuario','Chave do barco de Miyajima','社の鍵','chave','libera o barco para Fukuoka (MI09)','uso único',0,0,'MI08','derrotar o fantasma ronin do Santuário sobre palafitas (mini-chefe)'),
 item('chave_trono','Chave do trono do feiticeiro','玉座の鍵','chave','abre o trono de Yomikage (FU10)','uso único',0,0,'FU06','derrotar o brutamontes da Torre do castelo (mini-chefe)'),
 item('selo_maldicao','Selo de maldição roxa','呪いの封印','item de história','barreiras roxas que só o corte do véu rompe (não é chave de inventário)','barreira some para sempre ao cortar',0,0,'FU02','corte do véu'),
]
write('itens_chaves.csv', IF, chaves)

jizo_rooms = ['KY04','KY10','BB04','VI04','CH05','PO07','OS07','KO05','ON09','IW08','MI07','FU04']
ema_rooms = ['BB07','VI08','CH01','PO08','OS09','KO11','MI10','FU11']
colecionaveis = []
for i, sala in enumerate(jizo_rooms, 1):
    colecionaveis.append(item(f'jizo_{i:02d}', f'Jizō escondido {i} de 12', '地蔵', 'colecionável',
        'estátua de pedra com babador vermelho; rezar (interagir) registra a coleção',
        'completar os 12: +1 entalhe permanente e cena da Hotaru', 0, 0, sala, 'exploração'))
for i, sala in enumerate(ema_rooms, 1):
    colecionaveis.append(item(f'ema_{i:02d}', f'Ema de oração {i} de 8', '絵馬', 'colecionável',
        'plaquinha de madeira com um desejo escrito; cada uma conta um pedaço da história da estrada',
        'completar as 8: mapa de todas as regiões revelado e 5 ouros', 0, 0, sala, 'exploração'))
write('itens_colecionaveis.csv', IF, colecionaveis)
print('ok')
