# Mukuro Yami — prompts de tudo que falta

Este arquivo tem tudo o que ainda falta. Não repete as sprites que você já gerou nem os prompts de UI que eu já mandei.
Suba tudo na mesma pasta do Drive, com o nome indicado em cada item.

---

# PARTE 1 — SPRITES QUE FALTAM

## Regras de todas as folhas (cole antes de cada prompt)
```
2D game sprite sheet, side view, character facing RIGHT, full body, same character design as the attached reference image.
All frames in ONE horizontal row, same scale, same ground line, evenly spaced, no overlapping between frames.
Solid flat magenta background (#FF00FF) everywhere, no shadows on the background, no text, no frame borders.
Hand-painted anime style, clean dark outline, Edo-period Japan, dark fantasy, consistent with the reference.
```
Anexe sempre uma sprite já aprovada do mesmo personagem como referência.

## Mukuro
| Arquivo | Prompt (depois das regras) |
|---|---|
| mk_parado.jpg | `Idle breathing loop, 6 frames: standing calm, hand resting on the katana hilt, straw hat, scarf and long white hair gently moving in the wind.` |
| mk_cha.jpg | `Sitting seiza on the floor drinking tea, 6 frames: lifts the cup with both hands, sips, lowers the cup, rests. Hat on, sword laid beside him.` |
| mk_abaixar.jpg | `Crouch, 4 frames: from standing to a low crouch with hand on the sword, then holding the crouch.` |

## Hotaru
| Arquivo | Prompt |
|---|---|
| ho_correr.jpg | `Little 5-year-old yokai girl running, 8 frames full run cycle, kimono sleeves and hair bouncing, faint green firefly glow around her.` |
| ho_medo.jpg | `Scared, 4 frames: flinches, covers her head with her arms, trembling.` |
| ho_aceno.jpg | `Waving, 4 frames: happy wave with one hand, small hop.` |

## Brutamontes
| Arquivo | Prompt |
|---|---|
| ini_brutamontes_ataque.jpg | `Huge bandit with a wooden club, attack, 6 frames: raises the club high over the head, heavy overhead smash to the ground, recovery.` |
| ini_brutamontes_morte.jpg | `Death, 6 frames: staggers, drops to knees, falls face down, club rolling away.` |

## Lanceiro (capanga com lança)
| Arquivo | Prompt |
|---|---|
| ini_lanceiro_andar.jpg | `Masked bandit with a yari spear, walk cycle, 6 frames, spear held low and forward.` |
| ini_lanceiro_ataque.jpg | `Spear attack, 6 frames: pulls back, long forward thrust, spear fully extended, recovery.` |
| ini_lanceiro_morte.jpg | `Death, 6 frames: hit, drops the spear, collapses.` |

## Arqueiro
| Arquivo | Prompt |
|---|---|
| ini_arqueiro_parado.jpg | `Masked bandit archer with a long yumi bow, idle on guard, 4 frames.` |
| ini_arqueiro_atirar.jpg | `Shooting, 6 frames: draws an arrow, pulls the bowstring fully, releases, recovers.` |
| ini_arqueiro_morte.jpg | `Death, 6 frames: hit, drops the bow, falls backwards.` |

## Samurai da casa de chá (guarda do feiticeiro)
| Arquivo | Prompt |
|---|---|
| ini_samurai_andar.jpg | `Armored samurai guard in dark lacquered armor with a purple cursed glow, walk cycle, 6 frames, katana drawn.` |
| ini_samurai_ataque.jpg | `Katana attack, 6 frames: high guard, diagonal downward slash, follow-through, recovery.` |
| ini_samurai_morte.jpg | `Death, 6 frames: hit, purple curse smoke leaves his body, falls to his knees, collapses.` |

## Fantasma ronin
| Arquivo | Prompt |
|---|---|
| ini_fantasma_ataque.jpg | `Translucent ghost ronin, pale blue glow, attack, 6 frames: floats back, fast horizontal ghost-blade slash with a blue trail.` |
| ini_fantasma_morte.jpg | `Death, 6 frames: the ghost dissolves upward into blue wisps.` |

## Chefes
| Arquivo | Prompt |
|---|---|
| vil_ninja_ataque.jpg | `Kagero the female ninja boss, attack, 6 frames: fast double kunai slash combo.` |
| vil_ninja_fumaca.jpg | `Smoke bomb vanish, 6 frames: throws a smoke bomb at her feet, grey smoke burst, she disappears into the smoke.` |
| vil_ninja_mergulho.jpg | `Dive attack from above, 6 frames: falling downward from the sky with blade pointed down, impact on the ground, crouched landing.` |
| vil_ninja_morte.jpg | `Death, 6 frames: hit, drops to one knee, falls.` |
| vil_rival_ataque.jpg | `Ryuga the rival samurai, attack, 6 frames: two-handed katana combo, horizontal then rising slash.` |
| vil_rival_onda.jpg | `Energy wave slash, 6 frames: charges the katana with blue-white energy, huge horizontal slash releasing a crescent energy wave.` |
| vil_rival_morte.jpg | `Death, 6 frames: sword breaks, falls to his knees, collapses.` |
| vil_sumo_cabecada.jpg | `Oiwa the cursed sumo wrestler, flying headbutt, 6 frames: crouches, launches forward horizontally head first like a missile, lands sliding.` |
| vil_sumo_morte.jpg | `Death, 6 frames: curse smoke leaves him, falls on his back shaking the ground.` |
| vil_assassino_morte.jpg | `Mukade the assassin, death, 6 frames: hit, blades fall, collapses.` |
| vil_feiticeiro_raio.jpg | `Yomikage the sorcerer, summoning lightning, 6 frames: raises both arms, purple lightning gathers above, slams arms down.` |
| vil_feiticeiro_orbes.jpg | `Casting energy orbs, 6 frames: three glowing purple orbs form around his hands and are thrown forward.` |
| vil_feiticeiro_morte.jpg | `Death, 8 frames: the curse tears him apart into purple smoke and paper talismans.` |

---

# PARTE 2 — CENÁRIOS EM CAMADAS (parallax)

Cada cenário tem 5 camadas.
```
1 ceu      → só céu (lua, nuvens, estrelas). Imagem cheia, sem transparência.
2 fundo    → silhueta mais distante (montanhas, castelo). Fundo transparente acima.
3 meio     → cidade, casas, água, barcos, árvores. Fundo transparente acima.
4 chao     → a faixa onde o Mukuro anda. Fundo transparente acima.
5 frente   → capim, galhos, lanternas desfocadas na frente da câmera. Transparente no resto.
```

## Regras de todas as camadas (cole antes de cada prompt)
```
Background layer for a 2D side-scrolling game, ultra wide 21:9, straight side view, no perspective tilt.
The LEFT and RIGHT edges must match perfectly so the image tiles horizontally without seams.
Hand-painted anime background art, Edo-period Japan, dark fantasy, rich atmosphere, consistent lighting with the other layers of the same scene.
No characters, no people, no text, no logos.
```

Depois das regras, use o modelo da camada e troque `[CENA]` e `[DETALHES]` pelos textos da tabela do cenário:

| Camada | Modelo |
|---|---|
| 1 ceu | `Layer 1 — SKY ONLY for [CENA]: [DETALHES]. Fill the whole image, nothing on the ground.` |
| 2 fundo | `Layer 2 — FAR BACKGROUND silhouettes for [CENA]: [DETALHES]. Everything sits in the lower half, slightly hazy and desaturated by distance. Transparent background PNG above the silhouettes.` |
| 3 meio | `Layer 3 — MIDGROUND for [CENA]: [DETALHES]. Placed in the lower 60% of the image. Transparent background PNG above.` |
| 4 chao | `Layer 4 — WALKABLE GROUND STRIP for [CENA]: [DETALHES]. The flat walking surface is a perfectly horizontal line at 85% of the image height; the area below it is the side of the ground. Only the bottom 35% of the image has content, transparent background PNG above.` |
| 5 frente | `Layer 5 — FOREGROUND elements very close to the camera for [CENA]: [DETALHES]. Dark, slightly blurred, only at the bottom edge and a few at the top corners, transparent background PNG everywhere else.` |

Nomes dos arquivos: `px_<cenario>_1ceu.png`, `px_<cenario>_2fundo.png`, `px_<cenario>_3meio.png`, `px_<cenario>_4chao.png`, `px_<cenario>_5frente.png`

## Cenários

### kyoto — Estrada de Kyoto (prólogo)
| Camada | [CENA] e [DETALHES] |
|---|---|
| 1 ceu | night road outside Kyoto · deep indigo night sky, big full moon, thin silver clouds, stars |
| 2 fundo | night road outside Kyoto · forested mountains and a distant pagoda silhouette |
| 3 meio | night road outside Kyoto · pine trees, a red torii, stone lanterns, a small shrine |
| 4 chao | night road outside Kyoto · packed dirt road with small stones and grass at the edges |
| 5 frente | night road outside Kyoto · tall pampas grass and fireflies |

### bambu — Bambuzal (prólogo)
| Camada | [CENA] e [DETALHES] |
|---|---|
| 1 ceu | dense bamboo forest at night · dark blue night sky with moonlight beams |
| 2 fundo | dense bamboo forest at night · far bamboo stalks fading into fog |
| 3 meio | dense bamboo forest at night · tall green bamboo trunks, a small fox shrine |
| 4 chao | dense bamboo forest at night · forest floor path with fallen bamboo leaves |
| 5 frente | dense bamboo forest at night · thick bamboo stalks and leaves very close to camera |

### vila — Vila e arrozais com vaga-lumes (prólogo)
| Camada | [CENA] e [DETALHES] |
|---|---|
| 1 ceu | farming village by the rice fields at night · night sky with moon and soft clouds |
| 2 fundo | farming village by the rice fields at night · mountains and a distant pagoda |
| 3 meio | farming village by the rice fields at night · flooded rice paddies reflecting the moon, thatched farmhouses, a scarecrow, fireflies |
| 4 chao | farming village by the rice fields at night · raised dirt path between paddies |
| 5 frente | farming village by the rice fields at night · rice stalks and reeds |

### ponte — Ponte da névoa (prólogo)
| Camada | [CENA] e [DETALHES] |
|---|---|
| 1 ceu | misty river crossing at night · night sky veiled by purple cursed mist |
| 2 fundo | misty river crossing at night · far hills lost in purple fog |
| 3 meio | misty river crossing at night · river with reflections, wooden piers, a small boat |
| 4 chao | misty river crossing at night · long wooden bridge deck with railing posts |
| 5 frente | misty river crossing at night · reeds and drifting purple mist |

### osaka — Arrozais e porto de Osaka (cap. 5)
| Camada | [CENA] e [DETALHES] |
|---|---|
| 1 ceu | Osaka harbor at sunset · orange and purple sunset sky, seagulls far away |
| 2 fundo | Osaka harbor at sunset · Osaka castle on a hill, far city rooftops |
| 3 meio | Osaka harbor at sunset · harbor water with big sailing ships and small boats, white storehouses, lanterns |
| 4 chao | Osaka harbor at sunset · wooden dock planks with ropes, crates and barrels at the edges |
| 5 frente | Osaka harbor at sunset · dock posts, hanging ropes, a paper lantern |

### kobe — Bambuzal de Kobe e Himeji (cap. 7)
| Camada | [CENA] e [DETALHES] |
|---|---|
| 1 ceu | windy bamboo hills near Himeji at dusk · pale dusk sky with long clouds |
| 2 fundo | windy bamboo hills near Himeji at dusk · white Himeji castle far away on the hills |
| 3 meio | windy bamboo hills near Himeji at dusk · bamboo groves bending in the wind |
| 4 chao | windy bamboo hills near Himeji at dusk · stone steps path through bamboo |
| 5 frente | windy bamboo hills near Himeji at dusk · bamboo leaves flying in the wind |

### onomichi — Okayama e Onomichi (cap. 9)
| Camada | [CENA] e [DETALHES] |
|---|---|
| 1 ceu | hillside temple town by the sea at night · starry sky over the Inland Sea |
| 2 fundo | hillside temple town by the sea at night · islands and a far bridge on the sea |
| 3 meio | hillside temple town by the sea at night · narrow slopes with temples, cats on roofs, lanterns |
| 4 chao | hillside temple town by the sea at night · stone alley street |
| 5 frente | hillside temple town by the sea at night · hanging laundry, wooden signs |

### iwakuni — Pontes de Iwakuni (cap. 11)
| Camada | [CENA] e [DETALHES] |
|---|---|
| 1 ceu | Kintai arched bridges in the rain · grey rainy sky with lightning far away |
| 2 fundo | Kintai arched bridges in the rain · mountain with Iwakuni castle on top |
| 3 meio | Kintai arched bridges in the rain · wide river and the wooden arches of the Kintai bridge |
| 4 chao | Kintai arched bridges in the rain · wet wooden bridge deck with puddles |
| 5 frente | Kintai arched bridges in the rain · rain streaks and willow branches |

### miyajima — O torii no mar (cap. 13)
| Camada | [CENA] e [DETALHES] |
|---|---|
| 1 ceu | Miyajima shrine on the sea at sunrise · pink and gold sunrise sky |
| 2 fundo | Miyajima shrine on the sea at sunrise · Mount Misen with mist |
| 3 meio | Miyajima shrine on the sea at sunrise · the giant red floating torii in the sea, the shrine on stilts |
| 4 chao | Miyajima shrine on the sea at sunrise · red lacquered shrine walkway over water |
| 5 frente | Miyajima shrine on the sea at sunrise · deer silhouette at the edge, stone lantern |

### fukuoka — Castelo do feiticeiro (cap. 15)
| Camada | [CENA] e [DETALHES] |
|---|---|
| 1 ceu | cursed castle of the sorcerer · blood red moon, swirling purple storm clouds, lightning |
| 2 fundo | cursed castle of the sorcerer · huge dark castle with glowing purple windows |
| 3 meio | cursed castle of the sorcerer · burned town, dead trees, floating paper talismans |
| 4 chao | cursed castle of the sorcerer · cracked stone courtyard with purple glowing cracks |
| 5 frente | cursed castle of the sorcerer · broken spears, chains and purple smoke |

## Arenas dos chefes (1 imagem cheia cada, sem camadas)
```
Boss arena background for a 2D side-scrolling game, 16:9, straight side view, flat ground line at 85% of the height, hand-painted anime, Edo Japan dark fantasy, no characters, no text.
```
| Arquivo | Complemento |
|---|---|
| arena_sumo.png | `a sumo dohyo ring inside an old Osaka warehouse, ropes and salt, lanterns` |
| arena_ninja.png | `the roof of Himeji castle at night, white walls, full moon` |
| arena_assassino.png | `a dead-end alley in Onomichi at night, wet stones, hanging lanterns` |
| arena_rival.png | `the top of the Kintai bridge arch in a storm` |
| arena_feiticeiro.png | `the sorcerer's throne room, purple flames, giant talismans` |

## Interior da casa de chá (2 camadas)
| Arquivo | Prompt (depois das regras das camadas) |
|---|---|
| px_cha_1fundo.png | `Interior of a cozy Edo tea house at night: tatami floor, shoji screens glowing warm, tea kettle on a hearth, hanging scroll. Flat floor line at 85% of the height. Full image.` |
| px_cha_2frente.png | `Foreground of the tea house interior: a noren curtain edge and a paper lantern close to the camera, transparent background PNG elsewhere.` |

---

## Ordem para gerar
1. Osaka, as 5 camadas, para eu testar o sistema de camadas.
2. As sprites dos golpes dos chefes e do brutamontes.
3. Os cenários do prólogo: kyoto, bambu, vila e ponte.
4. Os outros cenários, as arenas e o interior da casa de chá.
5. Os inimigos que faltam e a Hotaru.
