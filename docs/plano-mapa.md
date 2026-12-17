# Plano do mapa interligado — Mukuro Yami (para o Muse)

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
