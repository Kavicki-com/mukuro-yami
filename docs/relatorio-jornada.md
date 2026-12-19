# Mukuro Yami — teste automatizado da jornada inteira

Data: 2026-12-17/18 (America/Sao_Paulo). Playwright servindo `repo/game/`, vida/fôlego
inflados só para o teste não morrer no caminho; transições, portas, chefes e poderes
exercitados com tecla/estado reais do jogo. `index.html` não foi editado nesta frente
(a frente da música mexia nele em paralelo; tamanho variou durante o teste) e nada
foi pushado. 404 de asset antigo na cópia local parcial não conta como falha.

## Números

- **Salas testadas: 121/121** entraram e renderizaram sem `pageerror` (spawn de
  inimigos/mini-chefes/chefes registrado por sala).
- **Transições testadas: 417** (todas as saídas do mapa, com todos os poderes/chaves).
  **398 funcionaram** com tecla real; **19 portas sul falharam** (detalhe abaixo).
- **Física das plataformas:** cadeia chão→cada porta alcançável com pulo duplo em
  todas as salas; nenhum problema registrado (degraus de 240 px, pulo ~375 px).
- **Jornada na ordem da progressão: completa, 68 salas visitadas, 0 problemas,
  0 pageerrors** — desviando das 19 portas sul quebradas (todas têm rota alternativa;
  removendo as 16 impossíveis do grafo, as 121 salas continuam alcançáveis).

## Poderes em sequência: sim, todos

| Etapa | Resultado |
|---|---|
| Pulo duplo (prólogo/CH06) + chave do chá → PO01 | sim |
| Secreta KY11 (parede falsa + baú) | sim |
| Mini OS08 → chave do porto | sim |
| Ōiwa OS10 → esquiva aérea | sim |
| Sala PO10 (exige esquiva aérea) | sim |
| Mini KO08 → chave do castelo | sim |
| Kagerō KO10 → Garra do corvo | sim |
| Secreta PO11 (parede) + baú | sim |
| Mini ON02 → chave do templo | sim |
| Mukade ON07 → Corte do véu | sim |
| Secreta KO11 + baú | sim |
| Mini IW08 → chave da ponte | sim |
| Ryūga IW07 → Passo da garça | sim |
| Secreta ON11 + baú | sim |
| Mini MI08 → chave do santuário → FU01 | sim |
| FU02: Corte do véu rompe a muralha roxa | sim |
| Mini FU06 → chave do trono | sim |
| Yomikage FU10 → final disparou | sim |
| Secretas MI11 e FU11 + baús | sim |

Interações conferidas: baús de secreta abrem com E; alavanca KY09 puxa e o segundo E
usa o atalho para a lanterna KY06; parede rachada KY04 abre com 3 golpes; lanterna
PO04 descansa e restaura; água IW09 sem Passo da garça machuca e devolve à beirada
(sem softlock), com o poder anda sobre a água gastando fôlego; prompts de
dojo/cartógrafo/ferreiro aparecem certos (a loja não abre com diálogo aberto —
`mvShop()` retorna se `DQ`; comportamento do código, não sala quebrada).

## Bug do Jorge: "Dos arrozais fui direto pro boss"

**Não é saída errada no CSV nem atalho indevido no mapa.** As saídas da Vila estão
corretas: o caminho mais curto VI01→OS10 (Ōiwa) tem 13 transições passando por
Casa de chá e Ponte da névoa, e OS10 ainda exige a chave do porto do mini OS08.

**É o mapeamento de capítulo/save.** Reproduzido no navegador:

- O seletor de capítulos lista os nomes das regiões **antigas** (`REG`):
  "1. Os arrozais até Osaka", "2. O bambuzal de Kobe" etc.
- Clicar em "1. Os arrozais até Osaka" chama `startAt(0)` → `mvStartLegacy`,
  cuja tabela de entrada é `['OS01','KO01','ON01','IW01','MI01','FU01']`:
  o jogador nasce em **OS01 (Portão do porto, Osaka)**, já com pulo duplo e chave
  do chá — pulando Estrada, Bambuzal, Vila, Casa de chá e Ponte.
- De OS01 o boss Ōiwa está a 3 transições (OS01→OS03→OS07→OS10), com o mini
  OS08 do lado para a chave. Ou seja: "dos arrozais direto pro boss".
- O mesmo acontece com **save antigo** (pré-mapa, `region:0`, sem campo `mv`):
  Continuar cai em `mvStartLegacy` e nasce em OS01. Confirmado injetando esse
  save e clicando em Continuar.
- Save novo (com `mv`) restaura a sala certa; o problema é só capítulo/save legado.

Correção sugerida (não aplicada aqui): renomear/remapear os capítulos para as
regiões novas (capítulo 1 = KY01 ou VI01) ou mapear `region:0` para VI01/PO01
em vez de OS01. Screenshots: `previews-depois/jornada-arrozais-capitulo.png` e
`jornada-arrozais-save-antigo.png`.

## Problemas por gravidade

### Bloqueante (da saída, não do jogo — sempre há rota alternativa)

**16 portas sul impossíveis de usar.** Causa: em `mvAct()` o interagível
(lanterna/baú/NPC/alavanca) é testado antes da porta N/S, com tolerância igual ou
maior, e fica sobre a porta. Varredura de dx −165..+165 px (passo 5) confirmou que
em nenhum ponto o prompt vira "E · Ir para …":

- Lanterna (descanso, x=50%): KY06→KY07, BB03→BB05, PO04→PO08, KO03→KO07,
  ON06→ON09, MI06→MI07, FU03→FU05.
- Mestre/ferreiro (x=50%): KY09→KY10, OS06→OS03, ON03→ON07, FU09→FU10.
- Dojo+cartógrafo (loja w=3, x=42%/62%): OS02→OS01, KO02→KO01, IW03→IW07, MI02→MI01.
- Cartógrafo (VI02 w=6): VI02→VI03 (o prompt utilizável à esquerda é da outra
  porta, VI02→VI01).

Nenhuma trava a jornada: a rota completa acima passou desviando delas e o grafo
sem essas 16 arestas alcança 121/121 salas. Mas são saídas desenhadas no mapa que
o jogador nunca consegue usar — inclusive ON03→ON07 (atalho direto ao Mukade) e
FU09→FU10 (direto ao Yomikage). Correção sugerida: testar a porta antes dos
interagíveis, ou afastar interagível/porta, ou reduzir a tolerância do interagível.

Screenshots: `previews-depois/jornada-transicao-<origem>-<destino>.png` (19).

### Chato

- **3 portas sul só funcionam na beirinha extrema** (dx≈+161..+169 px, prompt só
  aparece colado no limite da tolerância): PO06→PO08, KO09→KO06, ON08→ON09
  (alavanca em x=84% cobre o centro da porta). Na posição natural da porta, o E
  puxa a alavanca.
- **Elevador OS08 não pega o jogador parado no chão** no centro (y ficou 0);
  só funciona caindo/pousando sobre ele, aí sobe até ~720. Plataformas permitem
  subir sem ele, então não bloqueia.
- **Diálogo aberto com inimigo atacando:** ao entrar em OS08 o diálogo abre com
  `DQ` ativo e `paused=false` em alguns fluxos; o mini-chefe continua atacando
  enquanto a caixa está na tela. Não travou o teste, mas é fluxo estranho.
- **Capítulos com nomes das regiões antigas** (ver bug dos arrozais): além de
  nascer em Osaka, o HUD mostra "Capítulo 6 · Osaka" para o capítulo "1".

### Visual

- Nada novo além do já conhecido (NPCs do mapa placeholder, plataformas como
  slabs, interior repetindo em sala larga) — fora do escopo deste teste.

## Scripts e dados brutos

- `work/pw_jornada.py` + `work/jornada-result.json` — 121 salas, 417 transições,
  física, interações.
- `work/pw_jornada2.py` + `work/jornada2-result.json` — jornada na ordem da
  progressão (68 salas, todos os poderes, final).
- `work/pw_arrozais.py` + `work/arrozais-result.json` — capítulo/save dos
  arrozais, varredura das 19 portas, prompt da loja VI02.
