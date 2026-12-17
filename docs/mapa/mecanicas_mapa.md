# Mukuro Yami — mapa do jogador, cartógrafo e marcadores (Parte 2)

Base: mapa aprovado (`mapa_salas.csv`, 121 salas, 11 regiões). Nada aqui muda
mecânica existente: lanterna continua salvando/recuperando, dojo continua
vendendo técnica, moedas continuam prata (comum) e ouro (grande/chefe,
1 ouro = 100 de prata, chefe = 5 ouros).

## Como o mapa funciona

- Sem comprar nada, o mapa mostra **só as salas já visitadas** (retângulo na
  grade, porta por onde entrou) e a sala atual piscando.
- Comprar o mapa da região revela o **contorno de todas as salas da região**
  (silhueta, sem conteúdo) — o jogador sabe que há algo ali, não o quê.
- Sala secreta (`xx11`) **nunca** aparece no contorno comprado; só entra no
  mapa depois de visitada (ou com o pacote de dicas de secreta, abaixo).

## Cartógrafo por região

Um cartógrafo por região, estilo Cornifer: nas regiões com dojo ele fica na
loja; nas outras, junto à lanterna de descanso.

| Região | Sala | Onde fica | Preço do mapa (prata) |
|---|---|---|---|
| Estrada de Kyoto | KY06 | Cemitério de raízes (lanterna) | 50 |
| Bambuzal | BB03 | Poço de bambu (lanterna) | 50 |
| Vila dos arrozais | VI02 | Praça dos aldeões (dojo) | 50 |
| Casa de chá | CH03 | Cozinha (lanterna) | 50 |
| Ponte da névoa | PO04 | Poço do rio (lanterna) | 100 |
| Osaka | OS02 | Dojo de Osaka | 100 |
| Kobe / Himeji | KO02 | Dojo de Himeji | 100 |
| Okayama / Onomichi | ON06 | Praça do templo (lanterna) | 150 |
| Iwakuni | IW03 | Dojo de Iwakuni | 150 |
| Miyajima | MI02 | Dojo da ilha | 200 |
| Fukuoka | FU03 | Poço da maldição (lanterna) | 200 |

## Marcadores

**Automáticos** (aparecem sozinhos ao descobrir, sem custo):

- lanterna de descanso já usada;
- sala atual e salas visitadas;
- chefe derrotado (ícone riscado);
- portão trancado já visto (com o ícone da chave que falta).

**Comprados** (pacotes únicos no cartógrafo, valem para todas as regiões
cujo mapa já foi comprado):

| Pacote | Preço (prata) | O que marca |
|---|---|---|
| Dojos e ferreiro | 50 | lojas, dojos novos e o ferreiro |
| NPCs | 50 | cartógrafos, mestres de técnica, vendedores |
| Baús | 80 | baús ainda não abertos |
| Colecionáveis | 100 | jizōs e ema ainda não achados (sala, não o ponto exato) |
| Dicas de secreta | 150 | um "?" na sala vizinha à entrada de cada secreta não achada |

## Base de preços (conta usada na conferência da Parte 3)

Renda estimada de **primeira passagem** por região, sem farmar: inimigos
comuns derrubando prata (capanga 8, lanceiro 10, samurai 14, fantasma ronin
16, samurai veterano 20), inimigo grande 1 ouro, baú opcional 2 ouros,
chefe 5 ouros. Valores conservadores, arredondados para baixo:

| Região | Renda da região (prata equiv.) | Acumulado até sair dela |
|---|---|---|
| Estrada de Kyoto | 240 | 240 |
| Bambuzal | 300 | 540 |
| Vila dos arrozais | 360 | 900 |
| Casa de chá | 420 | 1.320 |
| Ponte da névoa | 480 | 1.800 |
| Osaka (+ chefe) | 1.100 | 2.900 |
| Kobe / Himeji (+ chefe) | 1.200 | 4.100 |
| Okayama / Onomichi (+ chefe) | 1.300 | 5.400 |
| Iwakuni (+ chefe) | 1.400 | 6.800 |
| Miyajima | 1.000 | 7.800 |
| Fukuoka (+ chefe) | 1.600 | 9.400 |

Regra de conferência: nenhum preço pode passar do acumulado **até o fim da
região onde o item é vendido** — ou seja, dá para comprar com o que o jogador
ganhou naquela região e nas anteriores, sem farmar. Como lanterna faz
inimigo reaparecer, farmar continua possível para quem quiser tudo.
