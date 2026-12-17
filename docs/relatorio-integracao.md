# Frente B — Integração das sprites novas + UI (17/12/2026)

Local, sem push/upload. Tecnologia intacta: `game/index.html` único (Canvas, sem
build) + assets `.webp` + `meta.json`. Arquivos finais prontos em
`workspace/mukuro-yami-dev/repo/` para upload pelo navegador logado no GitHub.

## O que entrou

Recorte: 53 atlases novos `at_N*.webp` (314 quadros), magenta removido com
despill, pés na base, escala `s=0.75`, alturas exibidas nos alvos do jogo
(Mukuro andar 303, Ōiwa 360, Hotaru idle 165 etc.). META embutido: 601 → 915
chaves. Detalhe folha a folha em `work/recorte-relatorio.md`; conferência
visual em `work/atlases/conferencia-*.jpg`.

- **Mukuro (13 animações / 80 quadros)** ligadas em `playerFrame`/CMB: andar
  NMw (8), correr NMr (8), pulo NMj (6), esquiva NMd (6, rastro idem), combo
  NMa→NMb→NMc (horizontal → descendente → arco, ordem pela pose), parry NMp
  (4), dano NMh (4), especial fantasma NMs (8), morte NMx (6), descanso na
  lanterna NMz (6). Estocada NMt recortada e no META, ainda sem gatilho no
  código (fica para a Parte 2/mecânicas). Idle/sentar/agachar continuam os
  antigos (Mz) — não há folha de idle no Drive, como Jorge avisou.
- **Hotaru (4 / 22)**: idle NHi, correr NHr (ao acompanhar), sentada NHs,
  flutuar NHf recortado (uso futuro); susto/dano usa NHi3.
- **Chefes (5 × w/a/d, 90 quadros)** em `TYPES` mantendo `p` (bossPose
  intacto): Ōiwa NOw/NOa/NOd (chute alto + impacto), Kagerō NNw/NNa/NNd
  (mergulho aéreo), Mukade NAw/NAa/NAd (dash de lâminas verdes), Ryūga
  NRw/NRa/NRd (onda de energia; morte ajoelhado), Yomikage NYw/NYa/NYd
  (raio → orbe; dissipa em cinzas). Dano/stagger/morte usam `T.d` de verdade
  no `enemyFrame`.
- **Inimigos**: brutamontes NBw/NBa/NBd, capanga NCw/NCa/NCd, samurai
  NSw/NSa/NSd, veterano NVw/NVa/NVd, fantasma NGw/NGa/NGd (punho gigante +
  dissipação), lanceiro só andar novo NLw (ataque/morte antigos). w0 = parado,
  w1–w5 = andar, para o idle não ser pose de passo.
- **Elementos**: baú NChest (4), lanterna NLant (6, acesa = 1–5), moedas
  NCoinS/NCoinG (6+6) — ligados em `drawChests/drawLanterns/drawCoins`.
- **Aldeões** NVil0–3 parados na zona da vila do prólogo (x 3720–4960, respiro
  leve, sem colisão/diálogo — NPC de cenário por enquanto).
- **Cenários do prólogo**: `BGS` troca bg_rice→`nbg_vila` e bg_tea→
  `nbg_tea_out`; interior da casa de chá usa `nbg_tea_in` (fallback
  `bg_inside`). Camadas novas com parallax leve via `drawNewLayers`:
  meio `npx_cem_mid` (0–1800), `npx_vila_mid` (3400–5300), `npx_tea_mid`
  (5300–6100); frente semitransparente `npx_front1` (vila) e `npx_front2`
  (6100–7190). `nbg_cemiterio` e `npx_tea_in_mid` carregados, ainda sem zona
  própria (cemitério não tem trecho mapeado no prólogo atual).

## UI (assets atuais, sem arte nova)

Bloco CSS cirúrgico no fim do `<head>` (não reescreve o existente): painel
translúcido atrás do HUD, barras de vida/Hotaru maiores e legíveis, alerta
visual de vida baixa (≤30%, classe `.lowhp`) e Hotaru em risco (`.hotlow`,
ligadas em `updHud()`), barra de chefe segmentada, foco visível em botões,
responsivo e `prefers-reduced-motion`. Controle/gamepad/save intocados.

## O que ficou de fora e por quê

- Idle do Mukuro, `mk_cha`, `mk_abaixar`, `ho_medo`, `ho_aceno`, arqueiro,
  NPCs além dos aldeões, 10/13 elementos, arenas e camadas de Osaka/Kyoto/
  Kobe/Himeji/Fukuoka: não existem nas 74 imagens (59 únicas; 15 duplicatas
  exatas descartadas). Arqueiro segue reusando o lanceiro antigo com tint.
- #2 (variante Kagerō) e #30 (variante de moldura) descartadas; quadros
  "pronto" repetidos do NMb e bomba de fumaça do NNa fora da sequência.
- Ressalva visual: folhagem das camadas `npx_*` tinha pintura translúcida
  sobre o magenta; o key forte deixou silhueta escura com leve resíduo roxo
  nas bordas (visível na montagem da vila). Aceitável sobre fundo escuro;
  regerar as camadas resolveria.
- NCd5 (capanga) é quase só fumaça — é a dissipação da folha-fonte.

## Arquivos para upload (lista exata)

### Texto (2)
- `game/index.html` — alterado (327.146 bytes; era 297.403)
- `game/assets/meta.json` — regenerado a partir do META embutido + 314 chaves
  novas (915 chaves, 67.110 bytes). Atenção: o `meta.json` original do repo
  não pôde ser baixado (429, ver abaixo), então o formato é o do META
  embutido; o jogo não carrega esse arquivo (é artefato das tools).

### Binários novos (63 arquivos .webp, 10,5 MB, todos em `game/assets/`)
Atlases (53): at_NAa, at_NAd, at_NAw, at_NBa, at_NBd, at_NBw, at_NCa, at_NCd,
at_NChest, at_NCoinG, at_NCoinS, at_NCw, at_NGa, at_NGd, at_NGw, at_NHf,
at_NHi, at_NHr, at_NHs, at_NLant, at_NLw, at_NMa, at_NMb, at_NMc, at_NMd,
at_NMh, at_NMj, at_NMp, at_NMr, at_NMs, at_NMt, at_NMw, at_NMx, at_NMz,
at_NNa, at_NNd, at_NNw, at_NOa, at_NOd, at_NOw, at_NRa, at_NRd, at_NRw,
at_NSa, at_NSd, at_NSw, at_NVa, at_NVd, at_NVw, at_NVil, at_NYa, at_NYd,
at_NYw (todos `.webp`).
Cenários/camadas (10): nbg_cemiterio, nbg_tea_in, nbg_tea_out, nbg_vila,
npx_cem_mid, npx_front1, npx_front2, npx_tea_in_mid, npx_tea_mid,
npx_vila_mid (todos `.webp`).

Nenhum arquivo antigo foi apagado ou sobrescrito além dos 2 de texto acima;
assets antigos continuam referenciados (idle, arqueiro, fundos restantes).

## Cópia local parcial (limitação)

O download do repo via conector GitHub bateu **HTTP 429 após 56 arquivos**
(parada dura, sem repetir chamadas). `repo/` tem: `.gitignore`, README,
`docs/` (planos, previews, prompts), `game/index.html` completo e 44 assets
antigos + os 63 novos. **Não baixados**: `tools/` inteiro (incl. testes
Playwright), `game/assets/meta.json` original, a maioria dos 523 assets
antigos e `intro.mp4`. Para o upload isso não importa (só sobem os arquivos
da lista acima), mas a cópia local não é o repo inteiro.

## Testes

- `node --check` no script extraído: sintaxe OK.
- Harness Node com stubs de DOM/Canvas (`work/harness.mjs`): script carrega
  sem exceção; META=915; `enemyFrame` de todos os 12 tipos em
  idle/chase/windup/strike/recover/hurt/stagger/dead/wait devolve quadros
  novos corretos (ex.: sumo dead=NOd5, ninja windup=NNa2); `playerFrame`
  idle=Mz0 (antigo), andar/correr=NMr0; `updHud` e `drawNewLayers` sem erro.
- Validação automática do recorte: 314 células dentro dos atlases, `ax`
  dentro do quadro; todos os quadros referenciados existem no META e todos
  os 63 arquivos existem em `repo/game/assets/`.
- Conferência visual: `work/atlases/conferencia-*.jpg` (Mukuro e chefes em
  detalhe) + montagens de cena em `previews-depois/` (vila, casa de chá,
  cemitério, interior) compostas com os assets reais na escala do jogo.
- **Não rodado**: testes Playwright de `tools/tests/` (não baixados, 429) e
  screenshots reais de HUD/menu/mapa — o Chromium local exige policy do
  ambiente e a instalação do Playwright foi negada. Recomendado: abrir
  `game/index.html` no navegador do Jorge após o upload (ou servir `repo/`)
  e conferir HUD/mapa/pausa e o prólogo jogando; o harness cobre a lógica,
  não o visual da UI nova.

## Dúvidas reais (não bloqueantes)

1. `nbg_cemiterio`: em qual trecho/região ele entra? Hoje está carregado e
   sem uso; a camada `npx_cem_mid` já aparece no início do prólogo.
2. Aldeões NVil0–3: só cenário ou viram NPC com diálogo/interação?
3. Estocada NMt e flutuar NHf: ligar a qual mecânica (Parte 2)?

## Playwright (17/12, após autorização do Jorge)

Teste real headless (script `work/pw_test.py`, screenshots
`previews-depois/playwright-{titulo,prologo,pulo,ataque-hud,mapa,pausa}.png`):
título abre, start habilita, intro pula, diálogo inicial avança por clique,
andar 180→1020, pulo, ataque com dano 20 no capanga, mapa abre/fecha (M/Esc),
pausa abre/fecha (Esc), HP caiu a 74 por dano de inimigo — combate vivo.
**Zero pageerror** na rodada final.

Erro real encontrado e corrigido (mínimo, sem mudar tecnologia): `drawImage`
de imagem quebrada lançava exceção a cada frame e travava o loop quando um
asset faltava (na cópia parcial, fundos antigos bg_shrine/road/bamboo/mist).
Guardas `naturalWidth/width` em `ready()`, `spr()`, intro, fundo do prólogo,
`drawRegion` e itens — asset ausente vira fundo escuro em vez de derrubar o
jogo. No repo completo (assets presentes) não muda nada visualmente.

404 esperados da cópia parcial: 373 assets antigos ausentes (incl. intro.mp4
e logo.webp — o logo do título aparece quebrado localmente). Único erro de
console fora isso: fonte do Google Fonts sem rede no ambiente
(ERR_TUNNEL_CONNECTION_FAILED), não é do jogo.
