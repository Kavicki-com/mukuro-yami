# Plano de design: mapa, mecânicas e itens — Mukuro Yami (para o Muse)

## Objetivo
Projetar o mundo do jogo no estilo Hollow Knight, Silksong e Metroid: salas ligadas em todas as direções, áreas trancadas por poderes, atalhos e segredos. O resultado deve sair num formato que o Claude consiga transformar direto em fases jogáveis.

Use o **Gemini em modo texto**, com as 3 imagens de referência de mapa anexadas (Metroid, Hollow Knight e Silksong). As imagens servem só de referência de estrutura; não é para gerar imagem do mapa.

---

## Contexto do jogo (cole no Gemini)
```
Mukuro Yami é um metroidvania/soulslike 2D de visão lateral no Japão Edo.
O ronin amaldiçoado Mukuro Yami protege Hotaru, uma menina yokai que só ele vê, viajando de Kyoto até Fukuoka para enfrentar o feiticeiro Yomikage.
Combate: combo de 3 cortes, estocada, aparar (parry), esquiva, especial do fantasma, cura com onigiri, fio da espada que se desgasta.
Movimento atual: andar, correr, pular, pulo duplo (Pulo do vaga-lume, ganho depois da casa de chá), abaixar, descer de plataforma.
Descanso: lanternas de pedra (salvam o jogo e reaparecem inimigos). Lojas: dojos vendem técnicas. Moedas: yen de prata e ouro.
```

## Regiões (na ordem da história)
| # | Região | Tema | Chefe |
|---|---|---|---|
| 0 | Estrada de Kyoto | estrada noturna, torii, santuário | — |
| 1 | Bambuzal | floresta densa, santuário da raposa | — |
| 2 | Vila dos arrozais | arrozais alagados, casas, vaga-lumes | — |
| 3 | Casa de chá | interior + arredores, primeiro confronto | guardas do feiticeiro |
| 4 | Ponte da névoa | rio, píeres, névoa roxa | — |
| 5 | Osaka | porto, armazéns, barcos | Ōiwa (sumô) |
| 6 | Kobe / Himeji | colinas de bambu, castelo branco | Kagerō (ninja) |
| 7 | Okayama / Onomichi | ladeiras, templos, becos | Mukade (assassino) |
| 8 | Iwakuni | pontes Kintai, rio, chuva | Ryūga (rival) |
| 9 | Miyajima | torii no mar, santuário sobre palafitas | — |
| 10 | Fukuoka | castelo amaldiçoado | Yomikage (feiticeiro) |

---

## Prompt para o Gemini
```
Usando as imagens anexas como referência de ESTRUTURA (não de visual), projete o mapa do mundo interconectado deste jogo.

Regras do mapa:
- O mundo é uma grade. 1 célula = 1 tela do jogo (1536 x 864 px).
- Cada sala ocupa um retângulo de células (ex.: 3x1 = corredor horizontal; 1x4 = poço vertical; 2x2 = salão).
- As salas se ligam por portas nas bordas: norte, sul, leste e oeste. Uma porta fica numa célula específica da borda.
- Cada região tem de 8 a 15 salas, com pelo menos 1 sala vertical, 1 sala secreta, 1 lanterna de descanso e 1 baú.
- As regiões se ligam entre si por 1 a 3 passagens; pelo menos uma ligação deve ser um atalho que só abre pelo outro lado.
- A ordem da história deve ser seguida, mas o jogador deve poder voltar a regiões antigas com poderes novos e achar coisas novas.

Poderes que trancam caminhos (use estes e proponha mais 3):
- PULO DUPLO (Pulo do vaga-lume): alcança plataformas altas.
- ESQUIVA AÉREA: atravessa buracos largos.
- (proponha) um poder para paredes (ex.: escalar ou pular de parede)
- (proponha) um poder para atravessar barreiras de maldição roxa
- (proponha) um poder para nadar ou andar sobre a água

Entregue EXATAMENTE nestes 4 blocos:

BLOCO 1 — Tabela de salas (CSV), com colunas:
id, regiao, nome, x, y, largura, altura, tipo, saidas, requisito, conteudo
- id: curto, sem espaço (ex.: KY01)
- x, y: posição da célula superior esquerda na grade do mundo (x cresce para a direita, y para baixo)
- tipo: corredor | vertical | salao | arena | descanso | loja | secreta | chefe
- saidas: lista no formato "L@y2>KY02; N@x1>BB03" (direção, célula da borda, sala destino)
- requisito: poder necessário para entrar (ou vazio)
- conteudo: inimigos, baú, lanterna, dojo, NPC, chefe, poder obtido

BLOCO 2 — Mapa ASCII da grade do mundo, com 1 caractere por célula, uma letra por região e "." para vazio. Inclua a legenda.

BLOCO 3 — Progressão: lista numerada, na ordem em que o jogador consegue cada poder, onde consegue e quais salas e atalhos ele destrava.

BLOCO 4 — Segredos e recompensas: lista de salas secretas, baús, amuletos e onde ficam.
```

---

## Controle de qualidade (o Muse confere antes de salvar)
- [ ] Toda sala citada em "saidas" existe na tabela, e a sala de destino tem a saída de volta, exceto nos atalhos de mão única marcados.
- [ ] Nenhuma sala se sobrepõe a outra na grade: os retângulos x, y, largura e altura não se cruzam.
- [ ] Toda sala é alcançável a partir da primeira (KY01) com os poderes disponíveis naquele ponto da história.
- [ ] Cada região tem lanterna, baú, sala vertical e sala secreta.
- [ ] Cada chefe está numa sala do tipo "chefe" e dá alguma recompensa ou poder.
- [ ] O ASCII bate com a tabela (mesmas posições).

Se algum item falhar, peça ao Gemini: "Corrija estes problemas mantendo o resto igual: [lista]".

## O que salvar no Drive
| Arquivo | Conteúdo |
|---|---|
| mapa_salas.csv | Bloco 1 |
| mapa_grade.txt | Bloco 2 |
| mapa_progressao.md | Blocos 3 e 4 |
| mapa_rascunho.png | (opcional) uma imagem gerada a partir do ASCII, só para o Jorge visualizar |

Ao terminar, avise o Jorge, com um resumo de 3 linhas: quantas salas, quais poderes novos foram propostos e quais pontos ficaram em dúvida.

---

# PARTE 2 — MECÂNICAS

## O que já existe no jogo (não mudar, só usar como base)
| Mecânica | Como funciona hoje |
|---|---|
| Vida | 100 de vida base. Sobe com amuletos e ao avançar de capítulo. |
| Fôlego | Esquiva, golpes especiais e correr gastam fôlego, que volta sozinho. |
| Fio da espada | Cai a cada golpe que acerta. Com o fio baixo, o dano cai. Recupera ao descansar na lanterna ou na casa de chá. |
| Barra especial (fantasma) | Enche quando você acerta golpes. Cheia, ativa o especial do fantasma. Ao levar dano, a barra zera (o amuleto Tsuru faz perder só um segmento). |
| Combo | 3 cortes (o último é pesado e avança). Estocada (finalizador). Golpe de chefe (↓ + ataque com o inimigo atordoado). |
| Aparar (parry) | No tempo certo, anula o golpe e atordoa o inimigo. |
| Esquiva | Rolamento com invencibilidade. |
| Pulo duplo | Pulo do vaga-lume, ganho depois da casa de chá. |
| Abaixar e descer | ↓ abaixa; ↓ + pulo desce da plataforma. |
| Cura | Onigiri (tecla O ou botão A); a quantidade é limitada e repõe ao descansar. |
| Hotaru | Segue o Mukuro, tem 3 corações e precisa ser protegida. Se ela cair, é derrota. |
| Lanterna de descanso | Salva o jogo, recupera tudo e faz os inimigos reaparecerem. |
| Morte | Volta para a última lanterna; a casa de chá reinicia se você não descansou em outro lugar. |
| Moedas | Prata por inimigo comum, ouro por inimigo grande (1 ouro = 100 de prata), 5 ouros por chefe. |
| Armadilhas | Buracos (morte, inclusive dos inimigos empurrados) e espinhos (dano, inclusive nos inimigos). |
| Chaves | Mini-chefes dão a chave do portão da região. |

## Prompt para o Gemini (mecânicas novas)
```
Com base no mapa que você projetou e nas mecânicas atuais do jogo (lista anexa), detalhe cada PODER NOVO e as mecânicas de exploração.

Para cada poder, entregue:
- nome em português e em japonês (kanji), quem ensina ou onde se obtém (id da sala)
- o que faz, em 2 frases
- botão (usar só botões que já existem: pulo, ataque, esquiva, especial, aparar, interagir, combinações com ↓ ou ↑)
- números para o programador: distância, altura, duração, custo de fôlego, tempo de recarga
- quais obstáculos do mapa ele vence
- 1 uso em combate, para não servir só para explorar

Também defina:
- Paredes quebráveis: como o jogador percebe que dá para quebrar e quantos golpes leva.
- Atalhos: alavancas, portas de mão única e elevadores (onde e como abrem).
- Mapa do jogador: como ele é comprado ou desbloqueado por região (ex.: um cartógrafo em cada região, estilo Cornifer do Hollow Knight).
- Marcadores do mapa: quais aparecem sozinhos e quais o jogador compra.

Formato: uma tabela CSV por tema, com cabeçalho.
```
Salvar como `mecanicas_poderes.csv`, `mecanicas_exploracao.csv` e `mecanicas_mapa.md`.

---

# PARTE 3 — ITENS

## O que já existe
**Amuletos** (no máximo 3 equipados):
| id | Nome | Efeito |
|---|---|---|
| am_omamori | Omamori vermelho | +25 de vida máxima |
| am_tsuru | Tsuru dourado | ao levar dano, perde só 1 segmento da barra especial |
| am_firefly | Lanterna de vaga-lume | Hotaru aguenta 1 golpe a mais |
| am_magatama, am_wave, am_kitsune, am_bell, am_ema, am_beads, am_gourd, am_koi, am_comb | ??? | **ainda sem efeito — definir** |

**Técnicas compradas nos dojos:**
| id | Nome | Comando | Preço |
|---|---|---|---|
| tsubame | 燕返し Tsubame-gaeshi | ataque depois do 3º corte | 150 |
| senko | 閃光 Senkō | ataque durante a esquiva | 250 |
| kabuto | 兜割り Kabuto-wari | ataque no ar bem alto | 300 |
| kaeshi | 返し技 Kaeshi-waza | ataque logo após aparar | 400 |
| kaiten | 回転斬り Kaiten-giri | segurar o ataque e soltar | 600 |

**Outros:** onigiri (cura), moedas de prata e ouro, chaves de portão dos mini-chefes.

## Prompt para o Gemini (itens)
```
Projete o catálogo de itens deste jogo, no espírito dos amuletos (charms) do Hollow Knight, mas com objetos japoneses do período Edo.
Mantenha os itens que já existem (lista anexa) e:

1. Defina o efeito dos 9 amuletos que estão como "???" (magatama, onda, kitsune, sino, ema, contas de oração, cabaça, carpa koi, pente). Cada amuleto tem: id, nome, custo em "entalhes" (1 a 3; o jogador começa com 3 entalhes), efeito com números exatos, e a sala onde se acha (id do mapa).
2. Proponha mais 8 amuletos, para chegar a 20 no total, com sinergias entre eles (2 combinações especiais).
3. Itens de progresso: fragmentos que aumentam a vida (4 fragmentos = +1 vaso de vida), fragmentos que aumentam o fôlego, aumento de onigiri máximos, melhorias da espada no ferreiro (3 níveis, com preço e onde fica o ferreiro).
4. Técnicas novas: 1 por dojo novo nas regiões que ainda não têm dojo, com comando (usando os botões existentes), efeito, dano e preço.
5. Chaves e itens de história: o que abre cada porta trancada do mapa.
6. Colecionáveis opcionais (ex.: 12 jizōs escondidos, 8 ema de oração) e a recompensa de completar cada coleção.
7. Preços em prata e ouro equilibrados com as moedas que o jogador ganha por região.

Formato: uma tabela CSV por tipo, com cabeçalho: id, nome, nome_jp, tipo, efeito, numeros, custo, onde (id da sala), requisito.
```
Salvar como `itens_amuletos.csv`, `itens_progresso.csv`, `itens_tecnicas.csv`, `itens_chaves.csv` e `itens_colecionaveis.csv`.

## Conferência de itens
- [ ] Todo item tem uma sala de origem que existe em `mapa_salas.csv`.
- [ ] Nenhum amuleto é obrigatório para terminar o jogo.
- [ ] Os preços são compráveis com as moedas daquela região mais as anteriores.
- [ ] Todo item novo que precisa de arte entra numa lista `itens_arte.md` (nome e descrição visual), para depois virar prompt de imagem.

---

## Ordem de trabalho
1. Parte 1, o mapa: aprovar com o Jorge antes de seguir.
2. Parte 2, as mecânicas, usando o mapa aprovado.
3. Parte 3, os itens, usando o mapa e as mecânicas.
4. Avisar o Jorge, com um resumo de 3 linhas por parte.
