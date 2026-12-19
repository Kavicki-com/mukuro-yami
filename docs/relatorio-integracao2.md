# Integração 2 — artes geradas (sprites, poderes, interiores, tilesets, obstáculos, amuletos)

Local, sem push/upload. Tecnologia e mecânicas intactas.
Scripts: `work/recortar2.py` (recorte/conversão), `work/integrate2.py` (ligação no código),
`work/pw_integracao2.py` + `work/pw_cha2.py` (testes). Conferência do recorte:
`work/integracao2/conferencia2.jpg`.

## Recorte

14 folhas → 14 atlases `at_N*.webp`, 84 quadros, magenta removido com despill,
pés na base, `s=0.75`. Segmentação por componentes (os 6 corpos maiores são os
quadros; rastro/flecha/faíscas vão para o corpo mais próximo) — o rastro da
esquiva aérea e a ponta da lança que vazam da célula ficam com o quadro dono.
Só `mk_andar_agua` usou corte nos vales de massa (faixa de água funde os quadros).
META embutido 915 → 1007 chaves (+92, incl. 8 amuletos); `game/assets/meta.json`
regenerado do META embutido (1007 chaves, idêntico).

## O que ligou

- **Arqueiro** NQw/NQa/NQd (andar/mira-tiro/morte), sem o tint verde sobre o
  lanceiro antigo. **Lanceiro** ataque NLa e morte NLd novos (andar NLw já era).
  Morte com sprite próprio não gira mais o corpo (o quadro já cai/deita) —
  vale para todos os tipos com `d`.
- **Hotaru**: medo NHmed quando inimigo mira nela ou ela leva dano (antes era
  NHi3 parado); aceno NHace por 2,2 s nas falas alegres/surpresas dela e ao
  ganhar poder. Sentada continua NHs.
- **Mukuro**: agachar NMcro (transição + respiro, antes Mz1); Garra do corvo
  NMpar deslizando na parede e no pulo de parede; esquiva aérea NMair (no ar
  com o poder; no chão segue NMd); Passo da garça NMwat andando/parado sobre a
  água; Corte do véu NMveu ao cortar; poder obtido NMpow por 1,4 s em
  `mvGivePower`; chá NMcha na cena sentada da casa de chá (fases de beber),
  mesma posição/escala da correção do tatame — alerta/levantar seguem ms4–ms7.
- **Interiores** `int_*` como fundo das salas: CH06 salão, CH03/CH10 cozinha,
  CH09 andar, CH11 porão, OS05/OS07/OS11 armazém, KO02/KO06/KO08 castelo de
  Himeji, ON02/ON03 templo, MI03/MI04/MI08 caverna, FU01/FU04/FU06/FU07/FU09/
  FU10 castelo do feiticeiro; salas com "Poço" no nome usam `int_poco_vertical`.
  Carregamento preguiçoso por sala (`mvRoomAssets`), placeholder em código
  enquanto a imagem não chega.
- **Tilesets** `tiles_*` por região (pedra/bambu/madeira/porto/caverna/maldito):
  peça plataforma nas plataformas e no elevador, peça quebrável na parede
  rachada (com as rachaduras por golpe por cima), peça parede nas bordas da sala.
  Retângulos das 10 peças detectados e embutidos (`MVRECT`).
- **Obstáculos/portas**: maldição roxa `bar_maldicao`, água `bar_agua` animada,
  parede escalável `bar_parede_escalar`, portão trancado `bar_portao_chave`
  (com o 鍵 por cima), porta aberta `porta_transicao`. Todos com fallback para
  o desenho em código se a imagem faltar.
- **Amuletos novos** gerados em 2 folhas de 4 no estilo dos existentes e
  recortados 128×128: tanuki (folha), wagasa, daruma de um olho, inari, chifre
  de oni, sakura, casco de tartaruga, lua de prata. Ligados no inventário
  (a grade já lia `AMU`; faltava só o ícone) e no HUD ao equipar.

## O que ficou placeholder / ressalvas

- NPCs do mapa (dojo/cartógrafo/ferreiro) seguem placeholder em código — não
  havia arte de NPC nas 34 imagens.
- Peças de tileset são slabs com perspectiva; nas plataformas leem como
  tábuas/pedras flutuantes (aceitável, conferido em screenshot). Cantos/teto/
  porta fechada-aberta/decor dos tilesets não foram usados (portas usam
  `porta_transicao`/`bar_portao_chave`).
- Interior repete a cada 1536 px em salas largas (mesmo esquema dos fundos de
  região); salas verticais sem "Poço" no nome mantêm o fundo da região.
- Lanceiro novo tem o mesmo desenho do NLw (máscara/chapéu) — consistente.

## Arquivos para upload (lista exata)

Texto (2): `game/index.html` (416.349 bytes), `game/assets/meta.json` (107.315).
Binários novos (43 `.webp`, 6,19 MB, todos em `game/assets/`):
am_daruma, am_inari, am_kame, am_moon, am_oni, am_sakura, am_tanuki, am_wagasa,
at_NHace, at_NHmed, at_NLa, at_NLd, at_NMair, at_NMcha, at_NMcro, at_NMpar,
at_NMpow, at_NMveu, at_NMwat, at_NQa, at_NQd, at_NQw,
bar_agua, bar_maldicao, bar_parede_escalar, bar_portao_chave,
int_armazem, int_castelo_feiticeiro, int_castelo_himeji, int_caverna,
int_cha_andar, int_cha_cozinha, int_cha_porao, int_cha_salao, int_poco_vertical,
int_templo, porta_transicao,
tiles_bambu, tiles_caverna, tiles_madeira, tiles_maldito, tiles_pedra, tiles_porto
(todos `.webp`). Nenhum arquivo antigo apagado/sobrescrito além dos 2 de texto.

## Testes

Playwright real (cópia completa `repo-test` sincronizada com index + 43 assets):
título, prólogo, agachar, arqueiro mirando + lanceiro atacando, mortes,
interiores salão/porão/armazém, poço, maldição + Corte do véu (abriu a
barreira de FU02), andar sobre a água, parede escalável + deslize/pulo de
parede (`wallSide=1`), esquiva aérea, poder obtido, inventário com os 8
ícones, mapa, pausa e cena do chá sentada. **Zero pageerror, zero HTTP ≥400.**
`node --check` OK. Screenshots em `previews-depois/integracao2-*.png` (20).
