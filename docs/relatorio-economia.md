# Economia — escassez (2026-12-17 noite)

Jorge jogando: "Tá dando muito dinheiro" → "Dinheiro tem que ser escasso" →
regra: **comum = 1 moeda de prata; difícil (chefe/mini/elite) = moeda de ouro.**

## Diagnóstico (antes)

Três torneiras abertas:
1. **Ouro em inimigo comum de pool**: `fantasma`, `veterano` e `brutamontes`
   tinham `gold:1` e derrubavam 1 ouro = 100 prata cada. Fantasma é o inimigo
   mais comum do mapa (45 spawns) — sala de Kyoto pagava 108 prata.
2. **Respawn pagando sempre**: `mvEnter` re-spawna os inimigos da sala a cada
   entrada, sem marcar sala limpa. Farm infinito: sair e voltar.
   Teste Playwright em PO01 (1 fantasma): 100 → 200 → 300 prata em 3 ciclos.
3. **Chefe 5 ouros (500)**, baú de ouro 2 ouros, ema completa 5 ouros.

Renda de 1 passada pelas 121 salas (antes): **9.904 prata** só de inimigos de
sala + 2.500 de chefes + 600 de mini-chefes + baú/ema = **~13.700**, contra
~17.000 de compras no jogo inteiro — e farm infinito por cima. O design
(`mapa/mecanicas_mapa.md`) previa 9.400 de renda total; a implementação
passou disso e ainda liberou farm.

| Região | Renda antes | Renda depois (regra nova) |
|---|---|---|
| Estrada de Kyoto | 1.072 | 19 |
| Bambuzal | 196 | 20 |
| Vila dos arrozais | 224 | 16 |
| Casa de chá | 1.076 | 910 |
| Ponte da névoa | 1.108 | 19 |
| Osaka | 756 | 707 |
| Kobe/Himeji | 236 | 15 |
| Okayama/Onomichi | 1.700 | 908 |
| Iwakuni | 840 | 707 |
| Miyajima | 996 | 17 |
| Fukuoka | 1.700 | 908 |
| **Total salas** | **9.904** | **4.246** |

Depois: + chefes 4×100 (Yomikage não paga, é o fim), mini-chefes 6×100,
baú 100, ema 200 → **renda total do jogo ≈ 5.500 prata**, finita (sem farm).
Compras somam ~17.000 → dá para comprar ~1/3 do que existe. Escolha de verdade.

Nota: a renda concentra onde há elite (veterano/brutamontes = `big`): Casa de
chá, Osaka, Onomichi, Iwakuni, Fukuoka. Regiões só de comuns rendem ~20 prata
— é a regra do Jorge levada a sério; o ouro dos elites é a conquista.

## Correção (pronta, NÃO aplicada no index.html)

A frente da música soturna estava editando `repo/game/index.html` ao mesmo
tempo (mtime mudando durante a análise), então a correção foi feita e testada
numa cópia e deixada como script aplicável:

- `work/aplicar-economia.py` — rodar da raiz `mukuro-yami-dev/` depois que a
  música fechar: `python3 work/aplicar-economia.py`
- `work/index-economia.html` — cópia com a correção aplicada (base de teste)
- `work/pw_economia.py` — teste Playwright (matar, sair, voltar, farmar)

O que o script faz:
1. `mvDropCoins`: comum derruba **1 moeda de prata** (valor 1); elite
   (`T.big`: veterano/brutamontes), mini-chefe e chefe derrubam **1 ouro**
   (100); Yomikage não paga. Amuleto ema vira 20% de chance de +1 prata.
2. Sala limpa não paga de novo: `G.mvS.cleared` persistido no save; inimigo
   re-spawnado em sala limpa nasce com `mvFarm` e não derruba moeda.
   (Inimigo volta para o desafio/backtracking, só não paga.)
3. Baú de ouro 2→1 ouro; ema completa 5→2 ouros; dica do jogo reescrita.

Teste na cópia (Playwright, PO01): matar fantasma = **+1 prata**; sair e
voltar 2× matando de novo = **+0** (farm morto). Zero pageerror,
`node --check` OK. Script de aplicação conferido contra o index atual.

## Conflito com preços — conta e proposta (não aplicado)

Com 1 prata por comum, os preços atuais ficam duros no começo:
acumulado até sair da Vila ≈ 55 prata (+ prólogo), mas Nagare custa 100 (KY09),
Take-wari 200 (BB10), Tsubame 150 + Tanuki 300 (VI02), cartógrafo 50/região.
Na prática o jogador só compra de verdade depois da Casa de chá (elites).
Isso combina com "escasso/conquista" e backtracking ao dojo, mas o começo
pode parecer que loja é enfeite.

**Proposta mínima (só itens novos, metade do preço)** — técnicas existentes
intocadas por regra do Jorge:
- Técnicas novas: Nagare 100→50, Take-wari 200→100, Chasen 350→175,
  Nami-gaeshi 450→225, Kage-nui 700→350, Honoo-gaeshi 1000→500
- Amuletos compráveis: Tanuki 300→150, Wagasa 400→200, Daruma 600→300,
  Inari 900→450, Oni 1200→600
- Espada: 800/1600/2500 → 400/800/1250; onigiri máx.: 500/800/1200 → 250/400/600
- Cartógrafo: 50–200 → 25–100; pacotes de marcadores: metade (25/25/40/50/75)

Com isso o total de compras cai para ~8.500 contra ~5.500 de renda: continua
escasso (compra ~60% se explorar tudo), mas cada região permite uma escolha
real. **Conflito sinalizado**: as 5 técnicas existentes (150/250/300/400/600)
ficam proporcionalmente caras — Tsubame (150) só vira comprável depois da
Casa de chá. Não mudei; é decisão do Jorge se isso é conquista ou exagero.

Sem push, como pedido.
