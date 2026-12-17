# Plano de geração de imagens — Mukuro Yami (para o Muse)

## Objetivo
Gerar no Gemini (sprites e cenários) e no ChatGPT imagem (UI) todas as artes que faltam para o jogo 2D **Mukuro Yami**, e salvar tudo numa pasta do Google Drive com nomes padronizados. O Claude depois recorta e integra tudo automaticamente, por isso seguir as regras de formato é mais importante que a velocidade.

Pasta de destino: https://drive.google.com/drive/folders/1UbgRTsccQfFz6XjUFEl5xPjLZFLotDI5
Os prompts completos estão nestes arquivos, que devem estar anexados ou abertos:
- `Mukuro Yami - prompts de tudo que falta.md`: sprites (Parte 1) e cenários (Parte 2)
- `Mukuro Yami - prompts UI peca por peca.md`: interface

---

## Regras gerais (valem para tudo)

1. **Um arquivo por item.** Use o nome exato da lista de tarefas, sempre em minúsculas e sem espaços.
2. **Sprites**
   - Antes de cada prompt, cole o bloco "Regras de todas as folhas".
   - Anexe sempre uma sprite já aprovada do mesmo personagem como referência. Elas já estão na pasta do Drive, com nomes começando por `mk_`, `ho_`, `ini_` e `vil_`.
3. **Cenários:** antes de cada prompt, cole o bloco "Regras de todas as camadas" e depois o modelo da camada, com `[CENA]` e `[DETALHES]` preenchidos pela tabela do cenário.
4. **UI:** cada prompt já é completo; é só colar como está.
5. Não escreva textos dentro das imagens.
6. Se o resultado reprovar no controle de qualidade, gere de novo até **2 vezes**. Se ainda falhar, salve a melhor versão com o sufixo `_revisar` (ex.: `vil_ninja_ataque_revisar.jpg`) e siga em frente.

## Controle de qualidade (conferir em cada imagem)

**Sprites**
- [ ] Fundo magenta liso (#FF00FF), sem degradê, sem chão desenhado e sem sombra no fundo.
- [ ] Todos os quadros numa linha só, sem sobreposição e com a mesma escala.
- [ ] O personagem olha para a **direita**.
- [ ] O personagem é o mesmo da referência: roupa, cabelo, cores e armas.
- [ ] O número de quadros está certo (±1 é aceitável).
- [ ] Nada cortado nas bordas (chapéu, arma, pés).

**Camadas de cenário**
- [ ] Formato bem largo (21:9).
- [ ] As bordas esquerda e direita combinam, para a imagem repetir sem emenda.
- [ ] Fundo transparente nas camadas 2 a 5; a camada 1 (céu) é cheia.
- [ ] Camada 4 (chão): a superfície onde o personagem anda é uma linha reta a 85% da altura.
- [ ] Sem personagens, pessoas ou texto.
- [ ] A luz e a hora do dia batem com as outras camadas do mesmo cenário.

**UI**
- [ ] Fundo transparente.
- [ ] Sem texto e sem letras.
- [ ] Peças de botão e de painel com o meio liso, para poderem ser esticadas.

---

## Lista de tarefas (nesta ordem)

Marque [x] a cada arquivo salvo no Drive.

### Etapa 1 — Teste de parallax: Osaka
- [ ] px_osaka_1ceu.png
- [ ] px_osaka_2fundo.png
- [ ] px_osaka_3meio.png
- [ ] px_osaka_4chao.png
- [ ] px_osaka_5frente.png

### Etapa 2 — Golpes dos chefes e do brutamontes
- [ ] ini_brutamontes_ataque.jpg
- [ ] ini_brutamontes_morte.jpg
- [ ] vil_ninja_ataque.jpg
- [ ] vil_ninja_fumaca.jpg
- [ ] vil_ninja_mergulho.jpg
- [ ] vil_ninja_morte.jpg
- [ ] vil_rival_ataque.jpg
- [ ] vil_rival_onda.jpg
- [ ] vil_rival_morte.jpg
- [ ] vil_sumo_cabecada.jpg
- [ ] vil_sumo_morte.jpg
- [ ] vil_assassino_morte.jpg
- [ ] vil_feiticeiro_raio.jpg
- [ ] vil_feiticeiro_orbes.jpg
- [ ] vil_feiticeiro_morte.jpg

### Etapa 3 — Mukuro e Hotaru
- [ ] mk_parado.jpg
- [ ] mk_cha.jpg
- [ ] mk_abaixar.jpg
- [ ] ho_correr.jpg
- [ ] ho_medo.jpg
- [ ] ho_aceno.jpg

### Etapa 4 — Inimigos comuns
- [ ] ini_lanceiro_andar.jpg
- [ ] ini_lanceiro_ataque.jpg
- [ ] ini_lanceiro_morte.jpg
- [ ] ini_arqueiro_parado.jpg
- [ ] ini_arqueiro_atirar.jpg
- [ ] ini_arqueiro_morte.jpg
- [ ] ini_samurai_andar.jpg
- [ ] ini_samurai_ataque.jpg
- [ ] ini_samurai_morte.jpg
- [ ] ini_fantasma_ataque.jpg
- [ ] ini_fantasma_morte.jpg

### Etapa 5 — Cenários do prólogo (5 camadas cada)
- [ ] px_kyoto_1ceu.png · px_kyoto_2fundo.png · px_kyoto_3meio.png · px_kyoto_4chao.png · px_kyoto_5frente.png
- [ ] px_bambu_1ceu.png · px_bambu_2fundo.png · px_bambu_3meio.png · px_bambu_4chao.png · px_bambu_5frente.png
- [ ] px_vila_1ceu.png · px_vila_2fundo.png · px_vila_3meio.png · px_vila_4chao.png · px_vila_5frente.png
- [ ] px_ponte_1ceu.png · px_ponte_2fundo.png · px_ponte_3meio.png · px_ponte_4chao.png · px_ponte_5frente.png
- [ ] px_cha_1fundo.png · px_cha_2frente.png

### Etapa 6 — Cenários das regiões (5 camadas cada)
- [ ] px_kobe_1ceu.png · px_kobe_2fundo.png · px_kobe_3meio.png · px_kobe_4chao.png · px_kobe_5frente.png
- [ ] px_onomichi_1ceu.png · px_onomichi_2fundo.png · px_onomichi_3meio.png · px_onomichi_4chao.png · px_onomichi_5frente.png
- [ ] px_iwakuni_1ceu.png · px_iwakuni_2fundo.png · px_iwakuni_3meio.png · px_iwakuni_4chao.png · px_iwakuni_5frente.png
- [ ] px_miyajima_1ceu.png · px_miyajima_2fundo.png · px_miyajima_3meio.png · px_miyajima_4chao.png · px_miyajima_5frente.png
- [ ] px_fukuoka_1ceu.png · px_fukuoka_2fundo.png · px_fukuoka_3meio.png · px_fukuoka_4chao.png · px_fukuoka_5frente.png

### Etapa 7 — Arenas dos chefes
- [ ] arena_sumo.png
- [ ] arena_ninja.png
- [ ] arena_assassino.png
- [ ] arena_rival.png
- [ ] arena_feiticeiro.png

### Etapa 8 — Interface (ChatGPT imagem, prompts do arquivo de UI)
> Botões, painéis e faixas estão sendo feitos em código (HTML/CSS). Gere as peças abaixo marcadas como OPCIONAL só se sobrar cota: elas servem de referência visual.
- [ ] OPCIONAL: btn_normal.png · btn_selected.png · btn_pressed.png · btn_big_red.png
- [ ] OPCIONAL: panel.png · tip_banner.png · chapter_banner.png
- [ ] scroll_frame.png · map_paper.png
- [ ] hud_portrait_ring.png · hud_bar_frame.png · cursor_tsuba.png
- [ ] ic_pause.png · ic_map.png · ic_bag.png · ic_sound.png · ic_fullscreen.png · ic_controller.png · ic_onigiri.png · ic_katana.png · ic_amulet.png · ic_firefly.png
- [ ] map_lantern.png · map_chest.png · map_player.png · map_torii.png · map_boss.png · map_lock.png · map_dojo.png · map_tea.png · map_bridge.png · map_unknown.png
- [ ] map_japan.png

---

### Etapa 9 — Arte para as salas do mapa interligado
As salas novas do mapa (interiores, poços verticais, porões, castelos por dentro) precisam de fundos de interior e de um kit de peças para montar paredes, teto e chão. Use as **Regras de todas as camadas** do arquivo de prompts.

**9a. Fundos de interior (1 imagem cheia cada, 16:9, chão a 85% da altura)**
```
Interior background for a 2D side-scrolling game room, 16:9, straight side view, flat floor line at 85% of the height, hand-painted anime, Edo Japan dark fantasy, no characters, no text: [INTERIOR]
```
| Arquivo | [INTERIOR] |
|---|---|
| int_cha_salao.png | tea house main hall, tatami, low tables, shoji glowing warm, hanging lanterns |
| int_cha_cozinha.png | tea house kitchen, clay stove with fire, hanging pots, firewood, steam |
| int_cha_andar.png | tea house upper floor, sliding doors, futons, wooden beams close to the ceiling |
| int_cha_porao.png | secret stone cellar under the tea house, sake barrels, candles, purple curse marks |
| int_armazem.png | Osaka harbor warehouse, stacked rice bales, ropes, beams, dim light through slats |
| int_castelo_himeji.png | inside Himeji castle, dark wooden corridors, armor stands, steep stairs |
| int_templo.png | Onomichi temple interior, golden buddha in shadow, incense smoke, candles |
| int_caverna.png | sea cave under Miyajima, wet rocks, tide pools, glowing moss |
| int_castelo_feiticeiro.png | sorcerer castle corridor, purple flames, talismans, cracked lacquer walls |
| int_poco_vertical.png | tall vertical well shaft, stone walls, hanging chains, light from above, 9:16 vertical image |

**9b. Kit de peças (tileset) por região, fundo transparente**
```
2D game tileset sheet on transparent background PNG, side view, hand-painted anime, Edo Japan dark fantasy, consistent lighting from the top-left, pieces evenly spaced in a grid, no text.
Pieces: 1 flat floor block (seamless left-right), 2 wall block (seamless top-bottom), 3 ceiling block, 4 floor corner left, 5 floor corner right, 6 floating one-way platform, 7 breakable wall (cracked, clearly breakable), 8 sliding door closed, 9 sliding door open, 10 small decoration (lantern or vase).
Material: [MATERIAL]
```
| Arquivo | [MATERIAL] |
|---|---|
| tiles_madeira.png | dark polished wood and tatami (tea house, houses, castles) |
| tiles_pedra.png | old mossy stone blocks (shrines, cellars, wells) |
| tiles_bambu.png | bamboo poles and woven straw (bamboo forest, huts) |
| tiles_porto.png | wet dock planks, ropes and crates (Osaka, bridges) |
| tiles_caverna.png | wet sea rock and coral (Miyajima caves) |
| tiles_maldito.png | black lacquer and purple glowing cursed stone (sorcerer castle) |

**9c. Obstáculos que trancam caminhos (fundo transparente, 1:1)**
| Arquivo | Prompt (depois do estilo dos tilesets) |
|---|---|
| bar_maldicao.png | `A vertical barrier of swirling purple curse energy with floating paper talismans, tall 1:3.` |
| bar_agua.png | `A wide strip of dark deep water surface with ripples, seamless left-right, 4:1.` |
| bar_parede_escalar.png | `A tall climbable wall with wooden handholds and vines, seamless top-bottom, 1:3.` |
| bar_portao_chave.png | `A heavy wooden gate with an iron lock and a clan crest, closed, 1:1.` |
| porta_transicao.png | `A dark doorway / cave mouth used as a room exit, with soft light coming through, 1:2.` |

### Etapa 10 — Animações dos poderes novos do Mukuro
**Gerar só depois que o plano do mapa (plano-mapa.md) definir os poderes.** Use as **Regras de todas as folhas** e anexe a referência do Mukuro. Gere apenas os poderes escolhidos:
| Arquivo | Prompt |
|---|---|
| mk_parede.jpg | `Wall cling and wall jump, 6 frames: grabs a wall on the right side, slides down slowly, kicks off the wall jumping up and to the left.` |
| mk_esquiva_ar.jpg | `Air dash, 6 frames: in mid-air, dashes horizontally forward leaving a dark ghostly afterimage trail, then recovers in the air.` |
| mk_nadar.jpg | `Swimming, 6 frames: swimming on the water surface, hat still on, sword on the back.` |
| mk_andar_agua.jpg | `Walking on water, 6 frames: walks on the water surface with small glowing green firefly ripples under his feet.` |
| mk_maldicao.jpg | `Passing through a curse barrier, 6 frames: covers himself with the ghost aura, body turns semi-transparent purple, steps through.` |
| mk_poder_obtido.jpg | `Gaining a new power, 6 frames: kneels, Hotaru's green firefly light swirls around him, he rises glowing.` |

---

## Dicas para manter a consistência
- Gere todas as camadas de um mesmo cenário na **mesma conversa**, uma depois da outra, para manter a luz e as cores.
- Gere todas as folhas de um mesmo personagem na mesma conversa, anexando a referência na primeira mensagem.
- Se o Gemini começar a mudar o personagem (roupa, idade, cabelo), abra uma conversa nova e anexe a referência de novo.
- Se o fundo magenta vier com degradê ou chão desenhado, responda: "same sprite sheet, completely flat solid magenta #FF00FF background, no floor, no shadow".
- Se uma camada vier sem transparência, responda: "same image, transparent background PNG, keep only the elements".

## Ao terminar cada etapa
Escreva um resumo curto, com:
- quantos arquivos foram salvos;
- quais ficaram com `_revisar` e o motivo em uma linha.

Ao terminar tudo, avise o Jorge.
