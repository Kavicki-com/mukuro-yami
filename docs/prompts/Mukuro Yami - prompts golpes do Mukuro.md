# Mukuro Yami — prompts dos golpes do Mukuro

Folhas que faltam para o Mukuro no Godot: o fim do 3º corte, as 5 técnicas dos dojos, os 4 golpes tirados dos chefes e o corte no ar.
No jogo HTML, todos esses golpes usam quadros emprestados de outros golpes.

## Como gerar

1. Use o Gemini, ou o Claude in Chrome pedindo para ele usar o Gemini. Abra **uma conversa nova para cada folha**.
2. **Anexe a referência** indicada no item (está em `game/assets/`). Sem a referência, o Mukuro sai diferente.
3. Cole as **Regras** e depois o **prompt** do item.
4. Confira se o Mukuro ficou igual em todos os quadros: chapéu de palha, cabelo branco, cachecol verde-azulado, quimono azul, hakama cinza-escuro. Se um quadro sair diferente, peça para refazer só esse quadro.
5. Salve com o **nome do arquivo** indicado e mande a folha inteira, sem recortar. Eu recorto e monto no jogo.

Se o fundo vier com degradê ou com chão desenhado, responda:
`same sprite sheet, completely flat solid magenta #FF00FF background, no floor, no shadow`

## Regras (cole antes de cada prompt)
```
2D game sprite sheet, side view, character facing RIGHT, full body, same character design as the attached reference image.
All frames in ONE horizontal row, same scale, same ground line, evenly spaced, no overlapping between frames.
Solid flat magenta background (#FF00FF) everywhere, no shadows on the background, no text, no frame borders.
Hand-painted anime style, clean dark outline, Edo-period Japan, dark fantasy, consistent with the reference.
CHARACTER — Mukuro, a tall young ronin: long white hair, wide conical straw hat, teal scarf, dark blue kimono, dark grey hakama, straw sandals, katana. Same size as in the reference.
Keep visual effects small: the game draws the big slash trails, waves and dust itself.
```

---

## 1. Fim do 3º corte do combo (faltam os quadros 6 e 7)
Referência: `at_NMc.webp`
| Arquivo | Prompt |
|---|---|
| mk_corte3_fim.png | `Two frames that continue right after the LAST frame of the attached sheet: frame 1, finishing the follow-through, the sword lowering toward a low guard, scarf and hair still flowing; frame 2, settled back in a low guard, scarf and hair coming to rest. Same scale and the same feet line as the reference.` |

**Outra opção, sem gerar nada:** o atlas antigo `at_Mc.webp` já tem um corte pesado de cima para baixo em 8 quadros, no mesmo estilo. Ele pode virar o 3º corte inteiro. É só dizer qual dos dois você prefere.

---

## 2. Técnicas dos dojos
Referência: `at_NMa.webp` (e a folha do golpe indicado, quando houver).

| Dojo | Técnica | Como se usa no jogo |
|---|---|---|
| Os arrozais até Osaka | Tsubame-gaeshi 燕返し | depois do 3º corte, ataque de novo |
| O bambuzal de Kobe | Senkō 閃光 | ataque durante a esquiva |
| Okayama e Onomichi | Kabuto-wari 兜割り | ataque no ar, bem alto |
| As pontes de Iwakuni | Kaeshi-waza 返し技 | ataque logo depois de aparar |
| O torii no mar | Kaiten-giri 回転斬り | segure o ataque meio segundo e solte |

| Arquivo | Prompt |
|---|---|
| mk_tsubame.png | `Tsubame-gaeshi, rising swallow cut, 6 frames: from a low stance with the blade pointing down and back, he cuts upward from low to high in a fast rising arc, ends with the sword raised high above, then starts to recover.` |
| mk_senko.png | `Senko, lightning dash cut, 6 frames: crouches with the sword sheathed at the hip, explodes forward in a very long low lunge drawing the sword (iaido), body almost horizontal, blade fully extended forward, then stops and slowly sheathes the sword with his back straight.` |
| mk_kabuto.png | `Kabuto-wari, falling helmet-splitter, 8 frames: in mid-air raising the sword high with both hands, flipping forward, diving straight down with the blade pointing down, landing on one knee with the sword driven into the ground, cracks and dust at the point, then rising back up.` |
| mk_kaeshi.png | `Kaeshi-waza, counter-attack from the guard, 6 frames: starts in a firm guard with the sword held across the body, deflects to the side, steps in and delivers a heavy diagonal cut from high to low, ends in a deep follow-through.` |
| mk_kaiten.png | `Kaiten-giri, 360-degree spinning cut, 8 frames: charges with the sword held back and low, then spins a full turn with the arm and sword extended horizontally, showing his back in the middle frames, hair and scarf spinning around him, and ends facing right in a low stance.` |

---

## 3. Golpes aprendidos dos chefes
Referência: `at_NMa.webp`

| Chefe | Golpe | Como se usa no jogo |
|---|---|---|
| Kagerō (ninja) | Corte-sombra | baixo + ataque: avança como um relâmpago, cortando tudo no caminho |
| Mukade | Contra-golpe | baixo + ataque: postura de espera; se for atacado, aparece atrás e revida |
| Ryūga (rival) | Onda | baixo + ataque: corte no chão que solta uma onda de energia |
| Ōiwa (sumô) | Racha-terra | baixo + ataque: golpe que racha o chão em volta |

| Arquivo | Prompt |
|---|---|
| mk_sombra.png | `Shadow dash cut, 6 frames: bends forward, his body turns into a dark purple-black smear as he rushes forward with the sword held low behind him, reappears solid at the end with the blade extended forward.` |
| mk_contra.png | `Waiting counter stance and counter-strike, 6 frames: frames 1-2 a still, low waiting stance with eyes closed and hand on the hilt; frame 3 he vanishes in a wisp of dark smoke; frames 4-6 he reappears in a turning motion and cuts backward with a fast horizontal slash.` |
| mk_onda.png | `Ground wave slash, 6 frames: draws the sword far back with the blade glowing pale blue, then a powerful low horizontal slash skimming along the ground, sword ending forward and low, then recovery.` |
| mk_racha.png | `Earth-splitting strike, 6 frames: jumps slightly while raising the sword high with both hands, slams the sword point down into the ground in a low crouch, the ground cracking under the blade, then pulls the sword out and stands up.` |

---

## 4. Corte no ar
Referência: `at_NMj.webp` e `at_NMa.webp`

| Arquivo | Prompt |
|---|---|
| mk_corte_ar.png | `Jumping sword slash, 6 frames: in mid-air with the knees bent and the feet off the ground, raises the sword and cuts forward and down in a wide arc, follows through, hair and scarf floating upward.` |

---

## 5. Boneco de treino (sala de teste)
Referência: `at_NMa.webp`, só para o estilo e o tamanho. O boneco não é o Mukuro.
Nesta folha, use as regras abaixo **no lugar** das regras do Mukuro:
```
2D game sprite sheet, side view, same hand-painted anime style, clean dark outline and colors as the attached reference image (Edo-period Japan, dark fantasy).
All frames in ONE horizontal row, same scale, same ground line, evenly spaced, no overlapping between frames.
Solid flat magenta background (#FF00FF) everywhere, no shadows on the background, no text, no frame borders.
Keep visual effects small.
```
| Arquivo | Prompt |
|---|---|
| boneco_treino.png | `A samurai training dummy (wara-ningyo): a thick bundle of tied straw shaped like a torso with short straw arms, wrapped with rope bands, on a wooden post fixed in a small square wooden base. A bit shorter than the ronin of the reference (reaches his shoulder). 7 frames: frame 1 standing still; frames 2-4 struck from the left, wobbles back to the right and swings back to rest; frames 5-7 hit hard, bends far back with a few loose straw pieces flying, then springs back upright.` |

Depois do recorte, o boneco entra na sala de teste para mostrar o acerto: o boneco balança, o número do dano aparece, a tela treme um pouco e o golpe dá a pausa de impacto do HTML.

---

## O que já existe (não precisa gerar)
Estes já estão em `game/assets/` e entram no Godot quando chegar a vez de cada mecânica: aparar (`at_NMp`), tomar dano (`at_NMh`), morte (`at_NMx`), agachar (`at_NMcro`), golpe final no atordoado (`at_NMt`), corte do véu (`at_NMveu`), ganhar poder (`at_NMpow`), esquiva no ar (`at_NMair`), parede (`at_NMpar`), andar na água (`at_NMwat`), comer onigiri (`at_NMong`), chá (`at_NMcha`), descanso (`at_NMk`) e andar devagar (`at_NMw`).

## Ainda fora desta lista
As 8 armas além da katana (kanabō, kusarigama, naginata, nodachi, tantō, tessen, yari e yumi) também usam a animação da katana. Elas precisam de folhas próprias, que podem ficar para uma lista separada.

---

## 6. Corte que sobe (↑ + corte)
Golpe novo, que não existe no HTML: o Mukuro salta do chão subindo com a lâmina num arco de baixo para cima e depois cai.
Referência: `at_NMtsu.webp` (a folha do Tsubame-gaeshi recortada, em `godot/assets/mukuro/`) ou `at_NMa.webp`.
Use as **Regras** do começo do documento. Este golpe sai do chão: só os quadros 1, 2 e 8 ficam com os pés na linha do chão. Os outros ficam no ar, mais altos, como num pulo.

| Arquivo | Prompt |
|---|---|
| mk_sobe.png | `Rising dragon cut, 8 frames: frame 1, crouches low with the sword held down and back, knees deeply bent; frame 2, explodes upward off the ground, the blade starting to cut upward in front of the body; frames 3 and 4, rising into the air in a tight upward spin, the sword sweeping from low to high in a vertical arc, body stretched upward, one knee raised; frame 5, at the top of the jump, sword pointing straight up above the head, hair and scarf flying; frames 6 and 7, falling, sword lowering in front, legs preparing to land; frame 8, landing in a low crouch with the sword low. Frames 3 to 7 are in mid-air, drawn higher than the ground line; frames 1, 2 and 8 have the feet on the same ground line.` |

---

## 7. Onda de energia (Onda de Ryūga)
O desenho do HTML (`NWave`) é uma onda do mar e não serve. A onda tem que ser **energia de espada**: um corte que sai da lâmina e corre rente ao chão. O mesmo desenho serve para o golpe do Mukuro (↓ + J com a Onda de Ryūga equipada) e para o ataque do chefe Ryūga.
Referência: `at_NMa.webp`, só para o estilo e o tamanho. A onda não é o Mukuro.
Nesta folha, use as regras abaixo **no lugar** das regras do Mukuro:
```
2D game effect sprite sheet, side view, same hand-painted anime style and colors as the attached reference image (Edo-period Japan, dark fantasy).
All frames in ONE horizontal row, same scale, same ground line, evenly spaced, no overlapping between frames.
Solid flat black background (#000000) everywhere, no text, no frame borders, no character in the image.
The effect moves to the RIGHT.
```
| Arquivo | Prompt |
|---|---|
| onda_energia.png | `A sword energy wave skimming along the ground, moving to the right, 6 frames: a tall crescent-shaped slash of pale blue and white spiritual energy, curved like the edge of a katana cut, its bottom touching the ground line, about as tall as the waist of the ronin in the reference and twice as wide as tall; bright white core along the leading curved edge fading to transparent blue toward the back, thin trailing wisps and small sparks behind it, a little dust kicked up where it touches the ground. Frames 1 to 6 loop: the energy flickers and the wisps change shape, the crescent stays the same size.` |

Fundo preto (e não magenta) porque a onda é luz: no Godot ela é desenhada somando cor, e o preto some sozinho. Depois do recorte, a onda entra no lugar do desenho do mar.

---

## 8. Parede: agarrado e salto (refazer)
Na folha atual (`at_NMpar.webp`), uma coluna de pedra faz parte do desenho em 4 dos 6 quadros. No jogo, essa pedra aparece colada no pé do Mukuro, por cima da parede da sala. A sala já tem a parede dela, então a folha não pode trazer parede nenhuma.
Referência: `at_NMpar.webp`, só para as poses. Avise o Gemini que a coluna de pedra da referência **não** entra na folha nova.
Cole as Regras do Mukuro e depois:
| Arquivo | Prompt |
|---|---|
| mk_parede.png | `Wall cling and wall jump, 6 frames, same poses as the attached reference but with NO wall, NO stone pillar, NO bricks and NO dust: the wall is NOT drawn at all, there is only the character on the flat magenta background. The wall would be just to the RIGHT of the character, touching the right edge of his hands and his right foot. Frame 1: jumping toward the wall, arms reaching to the right. Frame 2: hands and one foot pressed against the invisible wall, body tucked. Frames 3 and 4: clinging and sliding down slowly, crouched, hands against the invisible wall, scarf and hair hanging (loop of 2). Frame 5: kicking off the invisible wall with one foot, body launching up and to the left. Frame 6: in the air after the kick, flying up and to the left, scarf and hair trailing.` |

Se vier parede, coluna ou poeira em algum quadro, responda:
`same sprite sheet, remove the wall, the stone pillar and the dust completely, only the character on flat solid magenta #FF00FF`
