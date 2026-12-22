# Mukuro Yami — mobs novos por chefe (Gemini)

São dois mobs para cada chefe, dez ao todo. Cada mob fica na região do chefe dele e combina com ele.
Cada um tem uma mecânica própria, diferente da dos mobs que já existem.

Cada mob tem **3 folhas de 9 quadros**, todas numa linha só:
- **andar:** um ciclo completo de passos, em loop.
- **ataque:** quadros 1–4 preparam o golpe, 5–6 são o golpe e 7–9 a volta à guarda.
- **morte:** quadro 1 é o dano, 2–3 o atordoado e 4–9 a queda até ficar caído.

Alguns mobs têm uma 4ª folha para o projétil ou o efeito.

## Como gerar
1. Abra uma conversa nova no Gemini para cada mob e gere as 3 folhas dele nessa conversa. Assim o personagem sai igual nas três.
2. Cole as **REGRAS** abaixo e depois o **PERSONAGEM** do mob.
3. Na 1ª folha, anexe como referência de estilo uma sprite já aprovada: o capanga ou o chefe da região. Na 2ª e na 3ª folha, anexe a 1ª folha que saiu.
4. Confira: 9 quadros, uma linha só, fundo magenta liso, sem texto. Se o personagem mudar de um quadro para o outro, peça para refazer.
5. Salve em Downloads com o nome indicado, por exemplo `mob_rikishi_andar`.

## REGRAS (cole antes de cada prompt)
```
2D game sprite sheet for a side-scrolling action game. Side view, character facing RIGHT, full body.
EXACTLY 9 frames in ONE single horizontal row, same scale in every frame, same ground line (feet on the same line), evenly spaced, frames do not overlap, nothing cropped (weapons, hair, cloth fully visible).
Smooth animation: each frame is a small step from the previous one, so the 9 frames play as a fluid motion.
Solid flat magenta background (#FF00FF) everywhere, no ground shadow, no text, no numbers, no frame borders, no grid.
NO glow, NO halo, NO aura and NO soft light around the character: the edge of the character goes straight into the flat magenta.
Hand-painted dark-fantasy art, Edo-period Japan, soft dark ink outline, muted desaturated colors, painterly shading, same style as the attached reference. The character keeps the same face, clothes, colors and proportions in every frame.
```

## Prompts das folhas (iguais para todos; cole depois do PERSONAGEM)
- **andar** · `Walk/run cycle, 9 frames, seamless loop: frame 9 leads back into frame 1.`
- **ataque** · `Attack, 9 frames: frames 1-4 wind-up (clear, readable anticipation, the body coils back), frames 5-6 the strike at full extension with a motion smear, frames 7-9 recovery back to guard.` E acrescente a frase de **ataque** do mob.
- **morte** · `Damage and death, 9 frames: frame 1 hit recoil; frames 2-3 stunned and wobbling; frames 4-9 falling down until lying still on the ground.` E acrescente a frase de **morte** do mob, se tiver.

---

## ŌIWA · Osaka (sumô)

### 1. Rikishi aprendiz — `mob_rikishi`
**Jogo:** lutador de sumô jovem. Ele avança com o ombro e não para quando apanha. Se o empurrão acertar, joga o Mukuro longe. Pule por cima dele ou apare.
```
CHARACTER — young apprentice sumo wrestler of Ōiwa's stable: big and round, a bit shorter than the hero but twice as wide, small topknot, plain dark grey mawashi belt, white tape on the wrists, the same purple curse marks as Ōiwa but faint, small red kabuki line under the eyes.
```
- **ataque:** `The attack is a low shoulder charge: he crouches low and stamps (wind-up), then rams forward with the shoulder, dust bursting at the feet.`

### 2. Carregador do porto — `mob_carregador`
**Jogo:** fica longe e rola barris pelo chão. Pule o barril. O corte quebra o barril.
```
CHARACTER — burly Osaka harbor porter working for the sumo clan: muscular, bare arms, a headband (hachimaki), short brown work happi coat with a big white circle crest, loincloth and straw sandals, the same white fox mask as the clan pushed up on the forehead.
```
- **andar:** `Walking while carrying a wooden sake barrel on one shoulder.`
- **ataque:** `The attack: lifts the wooden barrel above his head with both hands and throws it down hard so it rolls forward on the ground.`
- **4ª folha** `obj_barril` · `Wooden sake barrel with rope bands, rolling, 9 frames rotating a full turn, side view, same scale.` (só as REGRAS, sem personagem)

---

## KAGERŌ · Himeji (ninja)

### 3. Genin da sombra — `mob_genin`
**Jogo:** ninja ligeiro. Joga 3 shuriken em leque e pula para trás quando você chega perto. A shuriken já tem desenho, do HTML.
```
CHARACTER — low-rank shadow ninja (genin) of Kagerō's clan: slim, shorter than the hero, black hood and mask showing only the eyes, short dark purple outfit, purple wraps on forearms and shins like Kagerō, a short sword on the back, quick light pose.
```
- **ataque:** `The attack: leans back and throws three shuriken in a fan with a fast arm snap; the stars themselves are not drawn.`
- **morte:** `In frames 4-9 he falls and vanishes in a puff of grey smoke, leaving only the empty hood on the ground.`

### 4. Kunoichi da corrente — `mob_kusari`
**Jogo:** de média distância, lança a corrente com peso. Se acertar, puxa o Mukuro para perto dela e já corta. Agache, apare ou corte a corrente.
```
CHARACTER — kunoichi of Kagerō's clan armed with a kusarigama: young woman, half mask over the lower face, dark grey and purple outfit, hair in a tight bun with two long needles, a sickle in one hand and a long chain with an iron weight in the other.
```
- **ataque:** `The attack: spins the weighted chain over her head (wind-up), then whips it straight forward, the chain fully extended in a long horizontal line, then pulls it back.`

---

## MUKADE · becos (assassino)

### 5. Rato dos becos — `mob_rato`
**Jogo:** escondido agachado no chão, parece um monte de trapos. Salta quando o Mukuro passa. A faca envenenada tira vida aos poucos por alguns segundos.
```
CHARACTER — alley cutthroat of Mukade's gang: small, thin and hunched, ragged brown cloak with a hood, dirty bandages on the arms, bare feet, a short dagger dripping sickly green poison, a small brown fur collar like Mukade's mantle.
```
- **andar:** `Frames 1-3: crouched and hidden under the cloak like a pile of rags; frames 4-9: creeping fast run, very low.`
- **ataque:** `The attack is a leaping stab: crouches deep (wind-up), jumps forward with the poison dagger first, green trail, lands.`

### 6. Ladrão do gancho — `mob_gancho`
**Jogo:** joga uma corda com gancho que agarra o Mukuro e o arrasta. É preciso apertar golpe repetido para se soltar. Para evitar, esquive ou pule.
```
CHARACTER — hook thief of Mukade's gang: tall and lanky, black hood and cloth mask, patched dark clothes, many small chains and hooks hanging from the belt like Mukade, a long rope with a big iron grappling hook coiled on the shoulder.
```
- **ataque:** `The attack: swings the grappling hook in a circle at his side (wind-up), throws it straight forward with the rope stretched, then hauls the rope back with both hands.`

---

## RYŪGA · Iwakuni (samurai rival)

### 7. Discípulo de Ryūga — `mob_discipulo`
**Jogo:** samurai de nodachi que defende. De vez em quando ele levanta a guarda e bloqueia o corte do Mukuro. Para quebrar a guarda: golpe pesado (Battōjutsu), contornar por trás ou a Hotaru.
```
CHARACTER — young disciple of Ryūga: as tall as the hero, black hair in a high ponytail, white haori with a small black wave pattern like Ryūga, black hakama, a long nodachi held in a two-hand guard, serious face.
```
- **ataque:** `The attack: raises the nodachi high above the head (wind-up), a huge wide horizontal cut with a pale blue smear, follow-through.`
- **4ª folha** `mob_discipulo_guarda` · `Guard and block, 9 frames: frames 1-3 raising the nodachi into a high horizontal block; frames 4-6 holding the block, a spark of impact on the blade; frames 7-9 pushing forward and lowering the blade.` (com REGRAS e PERSONAGEM)

### 8. Guarda da ponte — `mob_naginata`
**Jogo:** guarda de naginata. Dá um giro de 360° que acerta dos dois lados e tem alcance longo. Não adianta ir para trás dele.
```
CHARACTER — bridge guard of Iwakuni: tall woman warrior in light armor (dark red lacquered chest plate, white sleeves), a white headband, long hair tied back, a long naginata polearm.
```
- **ataque:** `The attack is a full spinning sweep: plants the feet and pulls the naginata back (wind-up), spins a full 360 turn with the blade sweeping low around her, a white circular smear, returns to guard.`

---

## YOMIKAGE · Fukuoka (feiticeiro)

### 9. Monge amaldiçoado — `mob_monge`
**Jogo:** fica longe, flutuando um pouco, e solta orbes roxos que seguem o Mukuro por um tempo. O corte desfaz o orbe.
```
CHARACTER — cursed monk serving Yomikage: tall and gaunt, shaved head with purple curse marks, tattered dark purple and black monk robes, a large string of prayer beads in one hand, purple flames flickering at the fingertips, hollow glowing eyes. Floats slightly above the ground.
```
- **andar:** `Gliding forward without walking, robes and beads swaying.`
- **ataque:** `The attack: lifts the prayer beads, a purple orb grows between his hands (wind-up), pushes it forward and releases it, the hands glow and fade.`
- **4ª folha** `obj_orbe` · `Purple curse energy orb, 9 frames pulsing and crackling in a loop, glowing core with dark smoke trail to the left. Black background (#000000) instead of magenta.` (só as REGRAS, sem personagem)

### 10. Sombra viva — `mob_sombra`
**Jogo:** feita de sombra, como os clones do Yomikage. Some no chão e reaparece atrás do Mukuro. Só toma dano depois de atacar.
```
CHARACTER — living shadow of Yomikage: a humanoid figure made of black smoke and ink, the silhouette of a samurai with a tattered straw hat, two glowing purple eyes, purple sparks at the edges, wisps of black smoke trailing from the body, a blade made of shadow.
```
- **andar:** `Frames 1-3: rising up from a black puddle on the ground; frames 4-9: drifting walk, smoke trailing.`
- **ataque:** `The attack: melts down into the floor puddle (wind-up), bursts up and slashes with the shadow blade, purple smear.`
- **morte:** `In frames 4-9 the body breaks apart into black smoke and purple sparks that rise and vanish.`

---

## Andamento
- Rikishi aprendiz: no jogo (andar, ataque, morte). O ataque veio com brilho rosa e a pele ficou levemente rosada no recorte.
- No jogo com andar, ataque e morte: discípulo, naginata, monge.
- Faltam folhas: ataque do carregador, do genin, da kunoichi e do rato; morte do gancho e da sombra. Enquanto não vierem, o jogo mostra o andar no lugar.
- Ainda com brilho rosa em volta: andar do genin, do discípulo e da sombra.
- Com brilho em volta (refazer se o recorte ficar rosa): genin, discípulo. Monge e sombra têm brilho roxo de propósito.
- O discípulo veio com katana; o pedido era uma nodachi bem comprida.

## Ordem sugerida
Comece pelo **Rikishi aprendiz** (3 folhas). Eu monto esse no jogo para conferir se 9 quadros encaixam bem. Depois disso, gere os outros.
