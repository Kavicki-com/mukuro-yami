# Mukuro Yami — prompts das armas do Mukuro

Cada arma nova ganha as próprias folhas de golpe: os 3 golpes do combo e o golpe no ar.
A katana continua com as folhas que já estão no jogo.

As técnicas dos dojos e os golpes tirados dos chefes continuam saindo com a katana amaldiçoada, porque são técnicas dela.
Fora do ataque, o Mukuro anda com a katana na cintura, como hoje. A arma equipada só aparece no golpe.

São 9 armas × 4 folhas = **36 folhas**. No fim deste arquivo estão também as **6 folhas de mob** que faltaram.

## Como gerar

1. Abra **uma conversa nova no Gemini para cada arma** e gere as 4 folhas dela nessa conversa. Assim a arma sai igual nas quatro.
2. Na 1ª folha, anexe **duas referências**:
   - `game/assets/at_NMa.webp`, para o Mukuro sair igual;
   - o ícone da arma, `game/assets/w_<arma>.webp`, para a arma sair igual.
3. Nas folhas seguintes, anexe a 1ª folha que saiu.
4. Cole as **Regras**, depois a **ARMA** e por fim o prompt da folha.
5. Confira: 9 quadros numa linha só, fundo magenta liso, sem texto, e o Mukuro igual em todos (chapéu de palha, cabelo branco, cachecol verde-azulado, quimono azul, hakama cinza-escuro). Se um quadro sair diferente, peça para refazer.
6. Salve em Downloads com o nome indicado, por exemplo `arma_kanabo_golpe1`.

Se o fundo vier com degradê ou com chão desenhado, responda:
`same sprite sheet, completely flat solid magenta #FF00FF background, no floor, no shadow`

## Regras (cole antes de cada prompt)
```
2D game sprite sheet for a side-scrolling action game. Side view, character facing RIGHT, full body, same character design as the attached reference image.
EXACTLY 9 frames in ONE single horizontal row, same scale in every frame, same ground line (feet on the same line), evenly spaced, frames do not overlap and keep a clear gap between them, nothing cropped (weapon, hair, scarf fully visible).
Smooth animation: each frame is a small step from the previous one.
Solid flat magenta background (#FF00FF) everywhere, no ground shadow, no text, no numbers, no frame borders, no grid.
NO glow, NO halo, NO aura and NO soft light around the character: the edge goes straight into the flat magenta.
Hand-painted anime style, clean dark outline, Edo-period Japan, dark fantasy, consistent with the reference.
CHARACTER — Mukuro, a tall young ronin: long white hair, wide conical straw hat, teal scarf, dark blue kimono, dark grey hakama, straw sandals, a sheathed katana at the hip. Same size as in the reference.
Keep motion effects small: the game draws the big slash trails itself.
```

## Formato de cada folha
- **golpe1, golpe2 e golpe3:** quadros 1–4 preparam o golpe, 5–6 são o golpe com a arma toda estendida e 7–9 a volta à guarda. O golpe3 fecha o combo e é o mais forte.
- **ar:** o Mukuro no ar o tempo todo, sem tocar o chão. Quadros 1–3 preparam, 4–6 o golpe e 7–9 a volta, ainda no ar.

---

## 1. Yari (lança) — `arma_yari`
Ganha de: guardião do templo de Onomichi. Efeito: estocada longa.
**ARMA:** `He wields a YARI: a long straight Japanese spear, dark wooden shaft twice his height, short straight double-edged steel head, held with both hands.`
| Arquivo | Prompt |
|---|---|
| arma_yari_golpe1 | `Fast straight thrust: pulls the spear back at waist height, then stabs straight forward at full reach.` |
| arma_yari_golpe2 | `Rising sweep: swings the spear from low behind up and forward in a wide arc, the shaft leading.` |
| arma_yari_golpe3 | `Finishing lunge: deep step forward, body low and stretched, the spear thrust at maximum reach.` |
| arma_yari_ar | `In mid-air, thrusts the spear diagonally down and forward.` |

## 2. Kusarigama (foice com corrente) — `arma_kusarigama`
Ganha de: Kagerō. Efeito: o golpe puxa o inimigo.
**ARMA:** `He wields a KUSARIGAMA: a short sickle with a wooden handle in the right hand, a long iron chain with a weight at the end in the left hand.`
| Arquivo | Prompt |
|---|---|
| arma_kusarigama_golpe1 | `Close sickle slash: a quick diagonal cut with the sickle, the chain hanging loose.` |
| arma_kusarigama_golpe2 | `Throws the weighted chain straight forward at full length, then starts pulling it back.` |
| arma_kusarigama_golpe3 | `Throws the sickle forward on the chain at full length, then yanks the chain back hard toward himself.` |
| arma_kusarigama_ar | `In mid-air, spins the weighted chain in a circle around himself.` |

## 3. Nodachi (espada enorme) — `arma_nodachi`
Ganha de: Ryūga. Efeito: golpe pesado que empurra longe.
**ARMA:** `He wields a NODACHI: a huge two-handed curved sword, the blade as long as his body, held with both hands.`
| Arquivo | Prompt |
|---|---|
| arma_nodachi_golpe1 | `Heavy horizontal cut: winds the huge sword back over the shoulder, then a slow powerful horizontal swing.` |
| arma_nodachi_golpe2 | `Rising cut: from low behind, swings the huge sword up and forward over his head.` |
| arma_nodachi_golpe3 | `Overhead smash: raises the huge sword high above with both hands, then brings it down in front of him to the ground.` |
| arma_nodachi_ar | `In mid-air, a heavy downward diagonal cut with the huge sword.` |

## 4. Naginata — `arma_naginata`
Ganha de: guarda da naginata (área do Ryūga), chance baixa. Efeito: arco largo, que acerta na frente e atrás.
**ARMA:** `He wields a NAGINATA: a long wooden pole with a long curved single-edged blade at the end, held with both hands.`
| Arquivo | Prompt |
|---|---|
| arma_naginata_golpe1 | `Wide forward sweep: swings the curved blade in a broad horizontal arc in front of him.` |
| arma_naginata_golpe2 | `Reverse sweep: swings the blade back in a broad arc behind him, then returns to the front.` |
| arma_naginata_golpe3 | `Full spinning sweep: turns a full circle with the naginata extended, the blade passing behind him and in front of him.` |
| arma_naginata_ar | `In mid-air, spins the naginata around himself in a full circle.` |

## 5. Leque de ferro (tessen) — `arma_tessen`
Ganha de: kunoichi da corrente (área do Kagerō), chance baixa. Efeito: aparar fica mais fácil.
**ARMA:** `He wields a TESSEN: a Japanese iron war fan with dark iron ribs and a gold-painted surface, held in the right hand.`
| Arquivo | Prompt |
|---|---|
| arma_tessen_golpe1 | `Quick strike with the closed fan, short and fast.` |
| arma_tessen_golpe2 | `Backhand strike: snaps the fan open and slashes back across with the open edge.` |
| arma_tessen_golpe3 | `Opens the fan fully and sweeps it forward in a wide fast slash.` |
| arma_tessen_ar | `In mid-air, a spinning slash with the open fan.` |

## 6. Kanabō (clava de ferro) — `arma_kanabo`
Ganha de: Ōiwa. Efeito: quase não perde o fio, e o golpe pesado atordoa.
**ARMA:** `He wields a KANABO: a heavy iron-studded war club as long as his leg, dark wood with rows of iron studs, held with both hands.`
| Arquivo | Prompt |
|---|---|
| arma_kanabo_golpe1 | `Heavy side swing: drags the club back, then a slow powerful horizontal swing.` |
| arma_kanabo_golpe2 | `Backswing: swings the club back across the other way, body twisting.` |
| arma_kanabo_golpe3 | `Ground smash: lifts the club high above his head and slams it into the ground in front of him.` |
| arma_kanabo_ar | `In mid-air, raises the club and swings it straight down.` |

## 7. Tantō duplas — `arma_tanto`
Ganha de: Mukade. Efeito: muito rápidas, gastam pouco fio.
**ARMA:** `He wields TWO TANTO: two short straight daggers, one in each hand.`
| Arquivo | Prompt |
|---|---|
| arma_tanto_golpe1 | `Fast slash with the right dagger.` |
| arma_tanto_golpe2 | `Fast slash with the left dagger, stepping in.` |
| arma_tanto_golpe3 | `Spinning double slash: turns once with both daggers extended.` |
| arma_tanto_ar | `In mid-air, twirls forward slashing with both daggers.` |

## 8. Yumi (arco) — `arma_yumi`
Ganha de: genin do shuriken (área do Kagerō), chance baixa. Efeito: o 3º golpe dispara uma flecha, que voa até o inimigo.
**ARMA:** `He wields a YUMI: a tall Japanese longbow, taller than him, with a quiver of arrows on his back.`
| Arquivo | Prompt |
|---|---|
| arma_yumi_golpe1 | `Strikes forward with the end of the bow, a short close jab.` |
| arma_yumi_golpe2 | `Swings the bow across in a short backhand strike.` |
| arma_yumi_golpe3 | `Shoots an arrow: takes an arrow from the quiver, draws the bow fully, releases (the arrow leaves the frame), then lowers the bow.` |
| arma_yumi_ar | `In mid-air, draws and shoots an arrow diagonally down and forward.` |

## 9. Kekkai-maru (a arma do Yomikage) — `arma_kekkai`
Ganha de: Yomikage. Efeito: aura de energia que deixa o Mukuro imune a projéteis. O jogo desenha a aura; a folha vem sem brilho.
Nome sugerido: *Kekkai-maru* 結界丸, "a lâmina da barreira".
Referência da arma: `game/assets/w_misterio.webp` (a espada enrolada em panos).
**ARMA:** `He wields KEKKAI-MARU: a straight sword completely wrapped in pale cloth bandages, tied with purple cord, with a paper talisman (ofuda) with purple ink hanging from it, held with both hands.`
| Arquivo | Prompt |
|---|---|
| arma_kekkai_golpe1 | `Precise straight cut from high to low.` |
| arma_kekkai_golpe2 | `Rising diagonal cut, the paper talisman and loose bandage ends fluttering.` |
| arma_kekkai_golpe3 | `Plants the sword point down in front of him with both hands on the hilt, bandage ends and the talisman fluttering around him, then pulls it out.` |
| arma_kekkai_ar | `In mid-air, a straight downward cut.` |

---

## Mobs: as 6 folhas que faltaram
Os prompts estão em `Mukuro Yami - prompts mobs por chefe.md`, no PERSONAGEM de cada mob.
Anexe a folha de **andar** dele que já foi gerada (está em `docs/gemini/mobs/`).

| Arquivo | Mob | Folha |
|---|---|---|
| mob_carregador_ataque | Carregador de barril | ataque |
| mob_genin_ataque | Genin do shuriken | ataque |
| mob_kunoichi_ataque | Kunoichi da corrente | ataque |
| mob_rato_ataque | Rato dos becos | ataque |
| mob_gancho_morte | Ladrão do gancho | morte |
| mob_sombra_morte | Sombra viva | morte |

## Ordem sugerida
1. As 6 folhas de mob.
2. As 4 folhas do **Kanabō**. Eu monto essa arma no jogo para conferir se o golpe encaixa.
3. Depois, as outras armas.
