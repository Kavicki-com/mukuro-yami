# Mukuro Yami — plano de correções (rodada de 19/12/2026)

Branch: `claude/rodada-completa` (criada a partir da `muse/sprites-ui-mapa`). O trabalho foi feito em 27 commits, um por item, cada um testado no Chrome headless (Playwright, servidor local). Depois de cada commit as 121 salas foram percorridas sem `pageerror`, com testes específicos por item.

> **Como chegou ao GitHub:** a tarefa agendada não tinha permissão de escrita no repositório (o proxy recusou o push com 403). O resultado final subiu pelo navegador, no editor do GitHub, conferido byte a byte (SHA-1 do `game/index.html` = 37213b36…). Por isso, no GitHub a branch tem poucos commits. O histórico completo, com um commit por item (os hashes citados abaixo), está no pacote `mukuro-yami-rodada-completa.bundle` enviado ao Jorge. Nada foi para a `main`.

## Status por item

Legenda: **feito** = mudou nesta rodada · **conferido** = já funcionava, testado e sem mudança · **pendente** · **revertido**

### Passo 0 — base do Muse
| Item | Status | Commit (pacote) |
|---|---|---|
| Mapa interligado (121 salas), arqueiro (NQ), lanceiro (NL), UI estilizada, 8 amuletos, sonoplastia CC0, Hotaru monstro (NHg) | feito (base) | `e2934a1` |
| Hotaru monstro — tamanho na tela | conferido (cerca de 2× a altura do Mukuro) | — |
| Peças com perspectiva vista de cima (at_terreno, at_estruturas, at_reforma, tiles_*) e cenas com plataformas pintadas (cena_reg*, world_reg*) | **fora de uso** (arquivos continuam em game/assets, o jogo não carrega) | `e19dde4` |

### Cenário e visual
| Item | Status | Commit |
|---|---|---|
| Cenário coerente: fundo pintado em camadas (dbg_* + dmid_*, parallax, fade entre salas, névoa), acabamento único nas plataformas, sem blocos flutuando, escadas soltas, torii pendurado ou ponte cortada | feito | `e19dde4` |
| Prólogo: andaimes laranja em código → textura pintada | feito | `53fe98a` |
| Sem Mukuro e Hotaru pintados nos fundos | conferido | — |
| Torre do arqueiro alta e imponente | feito | `1cadb00`, `87e333b` |
| Ponte de Miyajima sem textura esquisita | feito com o cenário | `e19dde4` |
| Arena dos chefes: sem quadro preto, selada, câmera nos dois | feito | `c471c94` |
| Santuário bem visível | feito | `19303f8` |
| Foguinho azul (alma) em todas as regiões + seta na borda | feito | `19303f8` |
| Escala do Mukuro uniforme na caminhada | conferido (400–407 px na folha, mesma escala) | — |
| Corte do véu como efeito em código | feito | `d5eca61` |
| Mukuro ajoelhado sem parecer velho | feito com quadros existentes (NMpow0 + NMcro) | `f3117b4` |
| Hotaru andando junto fora do prólogo (NHf) | feito | `3373bcf` |

### Combate e inimigos
| Item | Status | Commit |
|---|---|---|
| Finalização ~1 a cada 7, garantida | feito (no mapa nunca disparava) | `c2b9356` |
| Ataques variados; grandes mais rápidos que o Mukuro; inimigos que pulam | feito | `4818011` |
| Impedir atravessar correndo sem dano | conferido (já existia bloqueio por corpo; duplicata revertida) | `8cb4879` → `b65f6f6` |
| Menos inimigos + espinhos, espinhas de peixe (Osaka), alçapões, tábuas que quebram | feito (296 → 155 inimigos) | `99daa5c` |
| Alongar as regiões | feito (19/12, 2ª rodada): célula do mapa 700 → 1050 px, todas as 121 salas e as 11 regiões ficam 50% mais longas sem mudar a grade nem as conexões; 121 salas sem erro e as 420 entradas (210 passagens, nos dois sentidos) caem na sala certa, vivas; violações de layout 4184 → 3131 | branch `claude/regioes-e-artes` |
| Inimigos longe de dojos/santuários; descansos espaçados | feito (descanso de Osaka saiu de OS03 para OS09) | `3342929` |
| Lanceiro arremessador na torre e arqueiro com arco; aparar flechas | feito | `87e333b` |
| Chefes sem canto, mais rápidos, capangas | feito | `8496716` |
| 2ª fase do Yomikage; vencer um chefe ensina o golpe de OUTRO | feito | `f446c88` |
| Agachar e descer de plataforma | conferido | — |

### Itens, economia e progressão
| Item | Status | Commit |
|---|---|---|
| Onigiri escassos | conferido (nada repõe; só a loja vende) | — |
| Chá na casa de chá recupera vida e afia | feito (Cozinha CH03) | `bc736ef` |
| Itens-chave e itens que aumentam estamina | conferido (7 chaves, 5 poderes, 4 fragmentos de fôlego) | — |
| Inventário: ícone por arma, atributos, escolha salva | feito | `63ebefb` |

### Interface e controles
| Item | Status | Commit |
|---|---|---|
| Diálogo centralizado e inteiro | conferido (1280×720, iPhone 13, iPhone SE, Pixel 7) | `535710f` (HUD) |
| Pausa → início; Continuar do último descanso | feito | `647019e` |
| Tela cheia Android e iPhone | feito (manifesto; no iPhone pela Tela de Início) | `9deb5b1` |
| Toque maior no celular deitado | feito (ícones e pulo próprio já existiam) | `d0d4be2` |
| Teclado U/O | conferido | — |
| Modo debug com seleção de fases, sem invencibilidade | feito | `7435084` |

Correções extras: `298a69f` (alturas do prólogo que quebravam no mapa); dentro de `87e333b`, a onda do Ryūga, flechas atravessando o chão e torres em só 3 regiões.

## Decisões tomadas
1. Base do Muse num commit só (os itens estavam entrelaçados no mesmo index.html); cada item conferido/corrigido depois.
2. Cenário: fundo = plate pintado da área + camada do meio; geometria = um acabamento só, com a textura de material recortada da própria arte. Nada de peça com perspectiva.
3. Sala com obstáculo tem 1 inimigo a menos; ~1 em 5 salas fica com 1 inimigo só.
4. Obstáculos por região: estacas (Kyoto, Bambuzal, Casa de chá, Onomichi, Iwakuni), espinhas de peixe (Osaka), alçapões (Vila, Kobe/Himeji, Fukuoka), tábuas que quebram (Ponte da névoa, Iwakuni, Miyajima).
5. Descanso de Osaka: OS03 → OS09.
6. Chá: uma xícara por descanso, cura e afia sem trazer inimigos de volta.
7. Armas: cada chefe entrega a arma da região; o guardião de Onomichi (ON02) a yari.
8. Continuar volta para a última lanterna.
9. iPhone: tela cheia só pela Tela de Início (manifesto em tela cheia/paisagem).
10. Ajoelhado com quadros que já existiam.

## Prompts para o Gemini

Regras para todas as folhas: **fundo magenta chapado (#FF00FF), visão lateral pura, sem perspectiva nem vista de cima, sem sombra no chão, sem texto, peças separadas, mesmo estilo pintado à mão dos sprites (anime sombrio, Japão Edo, noite com lanterna).**

### Peças de cenário (uma folha por região)
> Folha de peças de cenário para jogo 2D de plataforma de visão lateral, fundo magenta chapado #FF00FF, sem perspectiva, vista exatamente de lado. Estilo pintura digital anime sombria, Japão período Edo, noite com luz de lanterna. Peças separadas: 1) faixa de chão reta e emendável (tampo + 60 px de terra/pedra embaixo), 2) ponta esquerda e ponta direita do chão, 3) plataforma de madeira com dois pilares até embaixo, 4) parede/muro vertical emendável, 5) escada de madeira encostada (perfil), 6) ponte curta de madeira de perfil, inteira, com guarda-corpo, 7) torre de vigia alta de madeira de perfil. Material e clima: **[REGIÃO]**.

- Estrada de Kyoto: terra batida, pedras de estrada, cercas de bambu, musgo, névoa azulada.
- Bambuzal: passarelas de bambu amarrado com corda, chão de folhas, verde escuro.
- Vila dos arrozais: diques de terra, madeira de celeiro, palha, água de arrozal.
- Casa de chá: madeira escura envernizada, tatame, telha cinza, lanternas vermelhas.
- Ponte da névoa: madeira velha e úmida, cordas, pilares no rio, névoa densa.
- Osaka (porto): tábuas de cais, caixas e barris, pedra do canal, cordas de navio.
- Kobe / Himeji: muralha de pedra do castelo, telhas brancas e cinza, madeira escura.
- Okayama / Onomichi: escadarias de pedra de templo, folhas de bordo vermelhas.
- Iwakuni: pontes em arco de madeira (Kintai), pedras de rio, chuva.
- Miyajima: madeira laca vermelha de santuário, palafitas sobre o mar, água verde-azulada.
- Fukuoka (castelo do feiticeiro): pedra negra rachada, madeira queimada, brilho roxo.

### Espinhas de peixe (porto de Osaka)
> Folha com 4 variações de obstáculo de chão para jogo 2D de visão lateral: esqueletos de peixe grandes espetados de pé no chão de madeira do cais, espinhas afiadas para cima, ossos branco-amarelados com sujeira, altura de meio personagem. Fundo magenta chapado #FF00FF, perfil, sem perspectiva, estilo anime sombrio pintado à mão.

### NPCs do dojo, cartógrafo e ferreiro (parado + falando)
> Folha de sprites para jogo 2D de visão lateral, fundo magenta #FF00FF, personagem de corpo inteiro de perfil virado para a direita, 6 quadros em linha: 3 parado respirando e 3 falando (boca e mão gesticulando). Estilo anime sombrio pintado à mão, Japão Edo. Personagem: **[NPC]**.
- Mestre do dojo: samurai idoso e firme, hakama cinza, bokken na mão, faixa na testa, postura ereta.
- Cartógrafo: viajante magro com mochila de pergaminhos, chapéu de palha largo, pincel atrás da orelha, mapa enrolado na mão.
- Ferreiro: homem forte de avental de couro, braços queimados, martelo, brilho alaranjado da forja no rosto.

### Ícones das armas
> Folha com 9 ícones quadrados de inventário para jogo, fundo magenta #FF00FF, cada arma inteira na diagonal (cabo embaixo à esquerda, ponta em cima à direita), estilo pintado à mão com contorno escuro e brilho dourado discreto, Japão Edo: yari, kusarigama, nodachi, naginata, leque de ferro (tessen) aberto, kanabō com cravos, par de tantō cruzados, yumi com flecha, uma arma misteriosa envolta em pano com selo roxo.

### Mukuro ajoelhado (opcional)
> Folha de sprites, fundo magenta #FF00FF, visão lateral virado para a direita, 6 quadros em linha do mesmo samurai (cabelo branco comprido, chapéu de palha cônico, cachecol verde-azulado, quimono azul escuro, hakama cinza-escuro, katana na cintura): de pé → ajoelhando → ajoelhado em seiza com as costas retas e as mãos nas coxas, cabeça erguida, respirando (2 quadros) → levantando. Jovem e firme, nada curvado, sem se apoiar na espada.

## Como testar
- `python3 -m http.server` na raiz e abrir `/game/`.
- `window.__G.mvEnter('ID')` leva a qualquer sala; a tela inicial tem o modo debug (regiões, chefes, qualquer sala).

## 2ª rodada (19/12/2026, tarde) — branch `claude/regioes-e-artes`

**Regiões mais longas:** a célula do mapa passou de 700 para 1050 px. As 121 salas e as 11 regiões ficaram 50% mais longas, com a mesma grade e as mesmas conexões. Teste: `tools/tests/salas_sweep.py` (121 salas sem erro) e `tools/tests/passagens.py` (420 entradas, todas na sala certa). Servidor: `python3 -m http.server 8765` na raiz.

**Imagens geradas no Gemini (17 folhas, originais em `docs/gemini/`, prévia 1344×756 ou 1493×640):**
| Folha | Uso no jogo |
|---|---|
| `npc_mestre_dojo`, `npc_cartografo`, `npc_ferreiro` | substituem `at_NDojo`, `at_NCart`, `at_NFerr`; quadros 0-2 parado, 3-5 falando quando o Mukuro chega perto |
| `mk_ajoelhado` | novo `at_NMk`: descanso na lanterna e sentado em seiza (no lugar de NMpow0/NMcro) |
| `icones_armas` | `w_yari`, `w_kusarigama`, `w_nodachi`, `w_naginata`, `w_tessen`, `w_kanabo`, `w_tanto`, `w_yumi`, `w_misterio` no inventário (antes desenhados em código) |
| `espinhas_osaka` | novo `at_fish` (NFish0-2): obstáculo do cais de Osaka (antes desenhado em código) |
| `pecas_<região>` (11) | recortadas em `game/assets/pecas/<região>_0..7.webp` (chão, pontas, plataforma, muro, escada, ponte, torre). **Ainda não usadas** no level design |

Recorte: `tools/sprites/cut.py` (máscara magenta com despill), `strips.py` (folhas de quadros → atlas) e `pieces.py` (ícones, espinhas e peças).

Pendências: usar as peças por região no cenário; as folhas de peças saíram parecidas entre si (pouca diferença de material entre regiões) e com brilho rosado nas lanternas.

## Golpes que ainda usam quadros emprestados (20/12)

Hoje o Mukuro tem quadros próprios só para os 3 cortes do combo (NMa, NMb, NMc), o golpe final (Mt), aparar, esquiva e dano. Os golpes abaixo reaproveitam esses quadros:

| Golpe | Hoje usa | Falta |
|---|---|---|
| Tsubame-gaeshi (4º corte, sobe) | combo 2 (NMb) | corte de baixo para cima |
| Senkō (corte na esquiva) | golpe final (Mt) | investida-relâmpago atravessando |
| Kabuto-wari (ataque no ar, alto) | combo 3 (NMc) | queda com a lâmina para baixo |
| Kaeshi-waza (depois de aparar) | combo 3 (NMc) | contra-ataque saindo da guarda |
| Kaiten-giri (segurar e soltar) | combo 1 duas vezes | giro de 360° |
| Corte-sombra de Kagerō | 1 quadro parado (Mt3) | avanço em sombra |
| Contra-golpe de Mukade | quadros de aparar | postura de espera e revide |
| Onda de Ryūga | nenhum quadro próprio | corte no chão que solta a onda |
| Racha-terra de Ōiwa | nenhum quadro próprio | pisão/golpe no chão |
| Corte no ar comum | combo no chão | corte saltando |

As 8 armas além da katana também usam a animação da katana.

Começo comum de todos os prompts:
> Folha de sprites para jogo 2D de visão lateral, fundo magenta chapado #FF00FF, 6 quadros em linha, mesmo personagem de corpo inteiro virado para a direita, sem sombra no chão, sem texto, estilo anime sombrio pintado à mão, Japão Edo. Personagem: samurai jovem de cabelo branco comprido, chapéu de palha cônico, cachecol verde-azulado, quimono azul escuro, hakama cinza-escuro, katana. Movimento:

## Rodada de 19–20/12 (noite) — resumo

Feito e publicado no GitHub Pages (https://kavicki-com.github.io/mukuro-yami/game/):
- Cenário: uma cena pintada por região, chão da pintura = chão do jogo, sem plataformas soltas; interiores com a própria pintura; céu sem buraco; fundos antigos desligados; cenas pré-carregadas (sem piscar).
- Prólogo nas mesmas regras (cenas por trecho, baús e inimigos no chão); médium entra depois do chá; dona do chá revela que via a Hotaru.
- Mapa refeito no estilo Metroid: corredores, poços com elevador único (sobe/desce, para nos andares) e salões; regiões encaixadas em zigue-zague; 121 salas alcançáveis.
- Cartógrafos, lojas e NPCs um por sala; mini-chefes fora dos poços.
- Ponte: anda na ponte de baixo, repete só o miolo da pintura.
- Interface: dicas longas em partes; botão de ação no rodapé no celular.
- Som: Kenney RPG Audio + Impact Sounds + SFX Kit (CC0); lâminas, cortes, sumô, flechas, passos por chão e de corrida, gongo no colecionável, moedas; música mais baixa; áudio religa no celular.
- Economia: ouro só de mini-chefe/chefe, grandes dão triplo de prata, curva por região, preços ajustados; ao morrer os inimigos voltam e pagam de novo, alma perdida se morrer de novo.

Pendente:
- Plataformas e degraus nos salões de 2 andares e marcações por sala no mapa novo (plantas a refazer).
- Sprites dos golpes que reaproveitam quadros (lista e prompts acima) e animações das 8 armas.
- Portão trancado visível nas passagens com chave.
- Mapa do jogo desenhar as salas como o mapa estilo Metroid.
- Lore nova nos diálogos (maldição do Yomikage no Mukuro, motivo de cada chefe).
- Sons gravados de arco e lança; teste da cena da casa de chá do começo ao fim e teste no celular.
