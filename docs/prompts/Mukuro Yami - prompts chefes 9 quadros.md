# Mukuro Yami — chefes refeitos com 9 quadros (Gemini)

Os chefes usam as folhas do HTML: 6 quadros por folha, e os golpes especiais (cabeçada, pisão, fumaça, agarrão, onda, corte que sobe, orbes, raios) emprestam quadros do ataque comum.
Aqui cada chefe ganha 3 folhas básicas com 9 quadros e mais uma folha para cada golpe especial.
São 23 folhas no total. Comece pelo Ōiwa: eu monto ele no jogo e, se ficar bom, você faz os outros.

## Como gerar
1. Use uma conversa do Gemini por chefe: todas as folhas do mesmo chefe saem na mesma conversa.
2. Na 1ª folha, anexe a folha atual do chefe como referência. Ela está em `game/assets`: Ōiwa `at_NOw.webp`, Kagerō `at_NNw.webp`, Mukade `at_NAw.webp`, Ryūga `at_NRw.webp`, Yomikage `at_NYw.webp`.
3. Da 2ª folha em diante, anexe a 1ª folha que saiu.
4. Cole as REGRAS, depois o PERSONAGEM e depois o prompt da folha.
5. Salve em Downloads com o nome indicado.

## REGRAS (cole antes de cada prompt)
```
2D game sprite sheet for a side-scrolling action game, boss character. Side view, character facing RIGHT, full body.
EXACTLY 9 frames in ONE single horizontal row, same scale in every frame, same ground line (feet on the same line unless the frame is in the air), evenly spaced, frames do not overlap, nothing cropped (weapons, hair, cloth fully visible).
Smooth animation: each frame is a small step from the previous one, so the 9 frames play as a fluid motion.
Solid flat magenta background (#FF00FF) everywhere, no ground shadow, no text, no numbers, no frame borders, no grid.
NO glow, NO halo, NO aura and NO soft light around the character: the edge of the character goes straight into the flat magenta. Keep effects small and attached to the body; the game draws big effects itself.
Hand-painted dark-fantasy art, Edo-period Japan, soft dark ink outline, muted desaturated colors, painterly shading, same character design as the attached reference. The character keeps the same face, clothes, colors and proportions in every frame.
```

## Folhas básicas (iguais para os 5; cole depois do PERSONAGEM)
- **andar** `chefe_<nome>_andar.png` · `Walk cycle, 9 frames, seamless loop: frame 9 leads back into frame 1.`
- **ataque** `chefe_<nome>_ataque.png` · `Basic attack, 9 frames: frames 1-4 wind-up (clear, readable anticipation), frames 5-6 the strike at full extension with a small motion smear, frames 7-9 recovery back to guard.` E acrescente a frase de ataque do chefe.
- **morte** `chefe_<nome>_morte.png` · `Damage and death, 9 frames: frame 1 hit recoil; frames 2-3 stunned and wobbling; frames 4-9 the death.` E acrescente a frase de morte do chefe.

---

## Ōiwa (sumô) — `oiwa`
```
CHARACTER — Ōiwa, the cursed sumo wrestler: enormous, much wider and a bit taller than a tall ronin; topknot (chonmage); white kabuki face paint with bold red lines; thick iron arm guards; a thick braided white rope belt (shimenawa) with paper zigzag streamers; a white fox mask hanging at the belt; purple curse marks painted over his skin (flat paint, not glowing).
```
- **ataque:** `The attack is a heavy open-palm slap (harite) forward.`
- **morte:** `Frames 4-9: falls to his knees, the curse marks fade, he falls forward and lies still.`
- **cabeçada** `chefe_oiwa_cabecada.png` · `Flying headbutt, 9 frames: frames 1-3 crouches very low, gathering strength; frames 4-6 launched forward horizontally in the air like a torpedo, head first, body straight, legs behind; frame 7 hitting a wall with his head, body compressed; frames 8-9 sitting on the ground, dazed, shaking his head.`
- **pisão** `chefe_oiwa_pisao.png` · `Shiko stomp, 9 frames: frames 1-4 lifts one leg very high to the side, balancing on the other; frame 5 slams the foot down, a small crack under the foot; frames 6-9 back to the low sumo stance.`

## Kagerō (ninja) — `kagero`
```
CHARACTER — Kagerō, the shadow ninja of Himeji: agile young woman, long black hair in a very high ponytail, a dark mask over the lower half of her face, a sleeveless purple and black ninja outfit, purple cloth wraps on forearms and shins, a short ninjato sword in a reverse grip, a pouch of smoke bombs at the hip. Slightly shorter than a tall ronin.
```
- **andar:** `Fast low sprint instead of a walk.`
- **ataque:** `The attack is a fast reverse-grip slash.`
- **morte:** `Frames 4-9: drops the sword and falls; in the last frames only a small puff of grey smoke and the mask remain on the ground.`
- **fumaça** `chefe_kagero_fumaca.png` · `Smoke bomb and diving slash, 9 frames: frames 1-2 throws a smoke bomb at her feet; frames 3-4 a small grey smoke puff covers her as she vanishes (frame 4 is only a small smoke puff); frames 5-6 high in the air, sword pointing down, ready to dive; frame 7 diving straight down, sword first; frames 8-9 landing in a crouch with the sword stuck down, then rising.`

## Mukade (assassino) — `mukade`
```
CHARACTER — Mukade, the alley assassin: lean, hunched, moves low; black hood and black cloth mask with only the eyes showing; a huge shaggy brown fur mantle over the shoulders; bandaged arms and hands; twin curved daggers with a sickly green tint on the blades; small chains and hooks hanging from the belt. Always crouched.
```
- **andar:** `Creeping fast run, very low to the ground.`
- **ataque:** `The attack is a fast double dagger slash.`
- **morte:** `Frames 4-9: staggers, drops the daggers and collapses under the fur mantle, which ends flat on the ground.`
- **agarrão** `chefe_mukade_agarrao.png` · `Dash and grab, 9 frames: frames 1-2 crouches, ready to spring; frames 3-4 a very fast low dash forward, body stretched; frames 5-6 lunges with one arm wide open, grabbing at someone in front of him; frames 7-8 holding a captured victim in front of him with one arm, dagger raised (draw only Mukade, the victim is NOT drawn, his arm holds empty space); frame 9 the finishing dagger cut.`

## Ryūga (samurai rival) — `ryuga`
```
CHARACTER — Ryūga, the rival samurai: proud and tall, as tall as a tall ronin; long black hair in a high ponytail; white kimono and haori with black wave patterns; black hakama; a very long nodachi sword; calm, cold expression.
```
- **andar:** `Confident walk, nodachi resting on the shoulder.`
- **ataque:** `The attack is a wide horizontal nodachi cut.`
- **morte:** `Frames 4-9: kneels, plants the sword in the ground, bows his head and stays kneeling.`
- **onda** `chefe_ryuga_onda.png` · `Energy wave slash, 9 frames: frames 1-4 draws the nodachi far back and up behind him, blade held high, body coiled; frames 5-6 a huge vertical downward slash, blade ending near the ground in front of him; frames 7-9 holding the low finish, then returning to guard. No energy effect drawn: the game draws the wave.`
- **corte que sobe** `chefe_ryuga_sobe.png` · `Rising arc slash, 9 frames: frames 1-2 crouches low with the nodachi held down and back; frames 3-6 leaps upward and forward while slashing in a rising arc, body in the air, blade sweeping from low to high above the head; frames 7-8 falling back down; frame 9 landing in a low guard.`

## Yomikage (feiticeiro) — `yomikage`
```
CHARACTER — Yomikage, the sorcerer: tall and thin, a pale skull-like face with hollow dark eyes, long straight black hair falling to his waist, a very tall black court hat (eboshi), layered robes in deep purple and black with faded silver patterns, long sleeves that hide his hands, small purple flames at his fingertips (small, solid shapes, no glow around them). Floats slightly above the ground. Taller than a tall ronin.
```
- **andar:** `Gliding forward without walking, robes and hair trailing.`
- **ataque:** `The attack: pushes one open hand forward, casting a curse.`
- **morte:** `Frames 4-9: screams silently, the robes burn away into purple ash and the hat falls last.`
- **orbes** `chefe_yomikage_orbes.png` · `Casting energy orbs, 9 frames: frames 1-4 raises both hands, a small purple orb grows between his palms; frames 5-6 thrusts the hands forward releasing it; frames 7-9 lowering the hands. Keep the orb small; the game draws the projectiles.`
- **raios** `chefe_yomikage_raios.png` · `Calling lightning, 9 frames: frames 1-4 both arms rising slowly to the sky, sleeves falling back; frames 5-7 arms fully raised, small crackles between the fingers, body tense; frames 8-9 arms coming down. The game draws the lightning bolts.`
