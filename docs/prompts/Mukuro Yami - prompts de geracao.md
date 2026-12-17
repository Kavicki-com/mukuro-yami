# Mukuro Yami — prompts de geração (Gemini)

Mukuro, Hotaru e a dona do chá já estão nos documentos próprios. Este arquivo cobre o resto: vilões, inimigos, NPCs, elementos de cenário e backgrounds.

## Como montar cada prompt

1. **Bloco de estilo:** cada prompt começa indicando um bloco: [PERSONAGEM], [OBJETO] ou [CENÁRIO]. Cole o bloco indicado no começo do prompt.
2. **Uma conversa por prompt:** abra uma conversa nova no Gemini para cada prompt.
3. **Revisão:** confira se o personagem está igual em todos os quadros. Se um quadro sair diferente, peça para refazer só ele.
4. **Entrega:** mande as folhas no chat do jeito que saírem, sem recortar.

---

## BLOCOS DE ESTILO

### [PERSONAGEM]
```
STYLE — hand-painted 2D dark-fantasy game art set in Edo-period Japan, soft ink line art, muted desaturated colors, painterly shading, clean readable silhouette. The character keeps the same face, clothes, colors, proportions, size and line art in every frame.
SHEET RULES — side view, facing right. Each frame centered in its own cell, feet on the same ground line in every cell of a row, nothing cropped (weapons, hair, cloth fully visible). Plain flat solid magenta (#FF00FF) background, no shadows on the ground, no text, no numbers, no grid lines, no borders.
SCALE — the hero of the game is a tall ronin; describe sizes relative to him when asked.
```

### [OBJETO]
```
STYLE — hand-painted 2D dark-fantasy game art set in Edo-period Japan, soft ink line art, muted desaturated colors, painterly shading, clean readable shapes, side view (front-facing only where stated).
SHEET RULES — each item or frame centered in its own cell, all at the same scale, nothing cropped. Plain flat solid magenta (#FF00FF) background, no shadows, no text, no numbers, no grid lines, no borders.
```

### [CENÁRIO]
```
STYLE — hand-painted 2D dark-fantasy side-scrolling game background, Edo-period Japan, painterly, atmospheric depth, muted colors with warm lantern light and cold moonlight, in the spirit of Hollow Knight and Blasphemous but Japanese. Wide 16:9, 1920x1080.
RULES — pure side view, no characters, no people, no animals in the foreground, no text, no UI. The bottom 12% of the image is the walkable ground, a flat and clear horizontal floor line across the whole width. The left and right edges must match so the image can repeat side by side.
```

Os backgrounds são feitos em camadas:
- **Fundo:** a imagem inteira, sem fundo magenta.
- **Meio e frente:** fundo magenta, para eu recortar e montar a profundidade (paralaxe).

---

## 1. VILÕES

Cada vilão tem três folhas: **A** (parado e movimento), **B** (golpes) e **C** (dano, atordoado e morte).

### Yomikage, o feiticeiro
Descrição (cole depois do [PERSONAGEM]):
```
CHARACTER — Yomikage, the sorcerer: tall and thin, a pale skull-like face with hollow dark eyes, long straight black hair falling to his waist, a very tall black court hat (eboshi), layered robes in deep purple and black with faded silver patterns, long sleeves that hide his hands, purple curse flames that flicker around his fingers. Floats slightly above the ground. Taller than the hero.
```
- **A** · `Create a sprite sheet, 12 frames, 6x2. Row 1: idle, floating up and down slowly, robes and hair drifting, purple flames flickering (6 frames, loop). Row 2: gliding forward without walking, robes trailing (6 frames, loop).`
- **B** · `Create a sprite sheet, 16 frames, 4x4. Row 1: casting energy orbs — raises one hand, a purple orb grows in the palm, throws it forward. Row 2: calling lightning — both arms raised to the sky, purple-white lightning crackling between his hands. Row 3: teleport — dissolves into black smoke and purple sparks from the feet up (4 frames). Row 4: reappearing from smoke (4 frames).`
- **C** · `Create a sprite sheet, 12 frames, 6x2. Row 1: hit — recoils, the face cracking with purple light (3 frames); stunned — kneeling in the air, flames dim (3 frames, loop). Row 2: death — screams silently, the robes burn away into purple ash and the hat falls last (6 frames).`

### Ōiwa, o lutador de sumô
```
CHARACTER — Ōiwa, the cursed sumo wrestler: enormous, much wider and a bit taller than the hero; topknot (chonmage); white kabuki face paint with bold red lines; thick iron arm guards; a thick braided white rope belt (shimenawa) with paper zigzag streamers; a white fox mask hanging at the belt; glowing purple curse marks spreading over his skin.
```
- **A** · `Create a sprite sheet, 12 frames, 6x2. Row 1: idle in a low sumo stance, shifting his weight, breathing heavily (6 frames, loop). Row 2: heavy slow walk forward, the ground shaking (6 frames, loop).`
- **B** · `Create a sprite sheet, 16 frames, 4x4. Row 1: open-palm slap combo (harite), two fast slaps forward. Row 2: shiko stomp — lifts one leg very high and slams it down, cracking the ground with a shockwave of dust. Row 3: flying headbutt — crouches low (wind-up), then launches forward horizontally like a torpedo, head first (4 frames). Row 4: crashing into a wall, dazed with stars, shaking it off (4 frames).`
- **C** · `Create a sprite sheet, 12 frames, 6x2. Row 1: hit, body jiggling back (3 frames); stunned, sitting on the ground dizzy (3 frames, loop). Row 2: death — falls to his knees, the curse marks fade, he falls forward and a purple mist leaves his body (6 frames).`

### Kagerō, a ninja
```
CHARACTER — Kagerō, the shadow ninja of Himeji: agile young woman, long black hair in a very high ponytail, a dark mask over the lower half of her face, a sleeveless purple and black ninja outfit, purple cloth wraps on forearms and shins, a short ninjato sword in a reverse grip, a pouch of smoke bombs at the hip. Slightly shorter than the hero.
```
- **A** · `Create a sprite sheet, 12 frames, 6x2. Row 1: idle crouched in a ready stance, ponytail swaying (6 frames, loop). Row 2: fast low sprint (6 frames, loop).`
- **B** · `Create a sprite sheet, 16 frames, 4x4. Row 1: three-hit sword combo, slashing fast. Row 2: throws a smoke bomb at her feet and disappears in a burst of grey smoke (4 frames). Row 3: falling from above in a diving slash, sword pointing down, purple trail (4 frames). Row 4: landing slash and backflip away (4 frames).`
- **C** · `Create a sprite sheet, 12 frames, 6x2. Row 1: hit (3 frames); stunned on one knee, panting (3 frames, loop). Row 2: death — drops the sword, falls, and her body fades into a puff of smoke leaving only the mask (6 frames).`

### Mukade, o assassino
```
CHARACTER — Mukade, the alley assassin: lean, hunched, moves low; black hood and black cloth mask with only the eyes showing; a huge shaggy brown fur mantle over the shoulders; bandaged arms and hands; twin curved daggers with a sickly green poison glow; small chains and hooks hanging from the belt. About the hero's height when standing straight, but always crouched.
```
- **A** · `Create a sprite sheet, 12 frames, 6x2. Row 1: idle crouched, swaying like a predator, daggers ready (6 frames, loop). Row 2: creeping fast run, very low to the ground (6 frames, loop).`
- **B** · `Create a sprite sheet, 16 frames, 4x4. Row 1: three fast dagger slashes with green trails. Row 2: dodge — a blurred dash past the enemy, leaving a dark afterimage (4 frames). Row 3: grab — lunges with one arm wide open and catches someone in front of him (4 frames). Row 4: holding a captured victim from behind, dagger at the throat, then the finishing cut (4 frames; draw only his body and arms, the victim is not drawn).`
- **C** · `Create a sprite sheet, 12 frames, 6x2. Row 1: hit (3 frames); stunned, clutching his side (3 frames, loop). Row 2: death — staggers, drops the daggers, collapses under the fur mantle, which deflates flat on the ground (6 frames).`

### Ryūga, o samurai rival
```
CHARACTER — Ryūga, the rival samurai: proud and tall, as tall as the hero; long black hair in a high ponytail; white kimono and haori with black wave patterns; black hakama; a very long nodachi sword, usually rested on his shoulder; calm, cold expression.
```
- **A** · `Create a sprite sheet, 12 frames, 6x2. Row 1: idle, nodachi resting on the shoulder, hair and sleeves moving in the wind (6 frames, loop). Row 2: confident walk forward (6 frames, loop).`
- **B** · `Create a sprite sheet, 16 frames, 4x4. Row 1: two-hit nodachi combo, wide horizontal cuts. Row 2: energy wave — draws the sword back with the blade glowing pale blue, then a huge vertical slash that releases a crescent of blue energy forward (4 frames). Row 3: long dashing thrust (4 frames). Row 4: parry stance and counter-cut (4 frames).`
- **C** · `Create a sprite sheet, 12 frames, 6x2. Row 1: hit (3 frames); stunned, leaning on the planted nodachi (3 frames, loop). Row 2: death — kneels, plants the sword in the ground, bows his head and stays kneeling (6 frames).`

---

## 2. INIMIGOS COMUNS

Cada inimigo tem duas folhas: **A** (parado e andando) e **B** (ataque, dano e morte).

### Capanga mascarado
```
CHARACTER — masked bandit of the sorcerer's clan: lean man, white fox mask with red markings, dark brown worn clothes, a red sash, cloth-wrapped shins, a short sword. A bit shorter than the hero.
```
- **A** · `Create a sprite sheet, 12 frames, 6x2. Row 1: idle, nervous ready stance (6 frames, loop). Row 2: aggressive run forward (6 frames, loop).`
- **B** · `Create a sprite sheet, 12 frames, 6x2. Row 1: wind-up and forward slash (6 frames). Row 2: hit, stunned, falling, lying dead, fading into dark smoke (6 frames).`

### Brutamontes (capanga grande do mesmo clã)
```
CHARACTER — big bandit brute of the same clan: one third larger than the normal bandit, broad and heavy, the same white fox mask but cracked, the same dark brown clothes and red sash but with a rope tied across the chest, carries a heavy wooden club (kanabō) with iron studs.
```
- **A** · `Create a sprite sheet, 12 frames, 6x2. Row 1: idle, club on the shoulder (6 frames, loop). Row 2: heavy walk (6 frames, loop).`
- **B** · `Create a sprite sheet, 12 frames, 6x2. Row 1: raises the club high and smashes it down, dust burst (6 frames). Row 2: hit, stunned, falling, dead, fading into smoke (6 frames).`

### Samurai da casa de chá
```
CHARACTER — young samurai bodyguard: topknot, navy-blue haori with a small white family crest, grey striped hakama, katana. Same height as the hero.
```
- **A** · `Create a sprite sheet, 12 frames, 6x2. Row 1: walking with the katana still sheathed, hand on the hilt (6 frames, loop). Row 2: drawing the katana and taking a guard stance (6 frames).`
- **B** · `Create a sprite sheet, 12 frames, 6x2. Row 1: raises the katana and slashes down (6 frames). Row 2: hit, stunned, falling, dead (6 frames).`

### Samurai veterano
```
CHARACTER — old veteran samurai: grey hair in a topknot, short grey beard, scarred face, dark brown kimono with worn leather armor on the shoulders and chest, katana. Same height as the hero, broad shoulders.
```
- **A** · `Create a sprite sheet, 12 frames, 6x2. Row 1: slow confident walk, katana held low (6 frames, loop). Row 2: iaido stance — crouched, hand on the hilt, tense (6 frames).`
- **B** · `Create a sprite sheet, 12 frames, 6x2. Row 1: explosive horizontal draw-slash (iai) with a long follow-through (6 frames). Row 2: hit, stunned, falling, dead (6 frames).`

### Lanceiro mascarado
```
CHARACTER — masked spearman of the clan: white fox mask with red markings, small straw hat, dark olive clothes, red sash, wrapped shins, a long yari spear.
```
- **A** · `Create a sprite sheet, 12 frames, 6x2. Row 1: idle with the spear pointed forward (6 frames, loop). Row 2: walk with the spear forward (6 frames, loop).`
- **B** · `Create a sprite sheet, 12 frames, 6x2. Row 1: pulls the spear back and thrusts forward far (6 frames). Row 2: hit, stunned, falling, dead (6 frames).`

### Fantasma ronin (inimigo novo das áreas escondidas)
```
CHARACTER — a ghost ronin: translucent pale-blue spirit of a samurai with a straw hat, no legs, the lower body is a wisp of blue flame, glowing eyes, a ghostly katana.
```
- **A** · `Create a sprite sheet, 12 frames, 6x2. Row 1: floating idle (6 frames, loop). Row 2: drifting forward (6 frames, loop).`
- **B** · `Create a sprite sheet, 12 frames, 6x2. Row 1: rises up, raises a giant ghostly fist and slams it down (6 frames). Row 2: hit, flickering, dissolving into blue sparks (6 frames).`

---

## 3. NPCs

- **Médium do templo** · `[PERSONAGEM] CHARACTER — young shrine medium: tall black eboshi hat, white haori, purple hakama, holding a paper talisman (ofuda). Sprite sheet, 12 frames, 6x2. Row 1: idle reading the talisman (3), pointing and shouting in fear (3). Row 2: running away in panic (6 frames, loop).`
- **Monge de Onomichi** · `[PERSONAGEM] CHARACTER — old Buddhist monk: shaved head, long white eyebrows, grey robes with an orange kesa over one shoulder, prayer beads, a wooden staff. Sprite sheet, 8 frames, 4x2. Row 1: idle praying (4, loop). Row 2: offering a long spear with both hands (4).`
- **Sensei do dojo** · `[PERSONAGEM] CHARACTER — dojo master: middle-aged, strong, black hakama and white keikogi, a wooden bokken, calm face, short beard. Sprite sheet, 8 frames, 4x2. Row 1: idle arms crossed (4, loop). Row 2: demonstrating a slash with the bokken (4).`
- **Aldeões** · `[PERSONAGEM] Sprite sheet, 8 frames, 4x2, four different villagers: a farmer with a straw hat and hoe, a woman with a basket, a fisherman with a net, an old man with a cane. Row 1: each one standing idle. Row 2: each one walking.`

---

## 4. ELEMENTOS DE CENÁRIO (cole o [OBJETO] antes)

- **Lanterna de descanso** · `Sprite sheet, 6 frames, 6x1: a stone tōrō lantern, waist-high on the hero. Frame 1: unlit and cold. Frames 2-6: lit, a warm flame flickering, soft light (loop).`
- **Moedas** · `Sprite sheet, 12 frames, 6x2. Row 1: a silver mon coin with a square hole, spinning (6 frames). Row 2: a gold koban coin, oval, spinning (6 frames).`
- **Baú** · `Sprite sheet, 4 frames, 4x1: a small lacquered wooden chest with iron corners — closed, lid opening, open with a soft glow, empty.`
- **Plataformas** · `Sheet with 6 items, 3x2: wooden plank platforms on beams (short, medium, long), a rope bridge segment, a stone ledge, a roof-tile ledge. All seen from the side, thin and walkable on top.`
- **Escalada** · `Sheet with 4 items, 4x1: a wooden ladder, a hanging rope, a vine-covered wall segment, a bamboo pole.`
- **Parede quebrável** · `Sprite sheet, 4 frames, 4x1: a wooden and plaster wall section, intact, cracked, breaking apart, broken with debris.`
- **Portão selado** · `Sprite sheet, 6 frames, 6x1: a heavy wooden gate sealed with purple glowing paper talismans; the talismans burn away and the gate slides open.`
- **Armadilhas** · `Sheet with 4 items, 4x1: sharpened bamboo spikes, a spiked log trap, a pit with stakes, a swinging blade.`
- **Objetos de vila** · `Sheet with 8 items, 4x2: wooden barrels, crates, a hand cart, a well, a small torii, a jizō statue with a red bib, a shop sign, a bamboo fence.`
- **Placa do dojo** · `A wooden dojo entrance gate with a white noren curtain and the kanji 道場 in black ink, lanterns on each side.`
- **Passagem de névoa** · `Sprite sheet, 6 frames, 6x1: a vertical swirling wall of purple mist with paper talismans floating inside (loop).`
- **Ícones de amuletos** · `Sheet with 12 icons, 4x3, front view, each in a dark round frame: omamori charm, magatama jewel, wave charm, kitsune mask, paper crane, bell, ema plaque, prayer beads, firefly in a jar, gourd, koi, comb.`
- **Ícones de armas** · `Sheet with 6 icons, 3x2, front view: katana, kanabō club, kusarigama, yari spear, tantō dagger, nodachi.`

---

## 5. BACKGROUNDS (cole o [CENÁRIO] antes)

Cada área tem três camadas:
- **Fundo:** a imagem inteira.
- **Meio:** prédios, árvores e estruturas, em fundo magenta.
- **Frente:** silhuetas escuras de folhas, galhos, cordas e postes, em fundo magenta, para passar na frente dos personagens.

### Prólogo · arredores de Kyoto (mapa interligado)
1. **Estrada de Kyoto** · `A country road at night outside Kyoto, pampas grass, a stone lantern, distant mountains under a full moon.`
2. **Bambuzal vertical** · `A tall bamboo forest seen from the side, very tall image (1080x1920, vertical), wooden platforms and ropes between the stalks going up, fireflies, moonlight from above.`
3. **Santuário abandonado** · `An abandoned hilltop shrine, broken torii, moss-covered stone steps, red bibs on jizō statues, fog.`
4. **Vila** · `A small Edo village street at night, wooden houses with paper windows glowing warm, tiled rooftops you can walk on, laundry lines, a well.`
5. **Casa de chá · exterior** · `A two-story tea house with a noren curtain at the door, red lanterns, a stone path, rain.`
6. **Casa de chá · interior** · `Inside a cozy tea house, tatami floor, low tables with cushions, a hanging scroll, a kettle over a hearth, warm light.`
7. **Cemitério e caverna** · `An old cemetery of stone graves leading down into a dark cave with blue ghost lights, roots hanging from the ceiling.`
8. **Ponte quebrada · saída para Osaka** · `A broken wooden bridge over a gorge, a river far below, the road continuing on the other side toward a purple mist.`

### Osaka
- `Endless rice paddies at dusk with scarecrows and a farmhouse.`
- `Osaka merchant streets, warehouses by a canal, boats, banners.`
- `Osaka castle walls, huge stone base, white walls and green roofs at night.`
- `Boss arena: a sumo ring (dohyō) inside a ruined hall, a straw ring on the floor, hanging purple ropes.`

### Kobe e Himeji
- `Dense bamboo forest in wind, light rain.`
- `Himeji castle roofs at night, layered white walls, the camera at roof level.`
- `Boss arena: castle attic with wooden beams, shoji screens, moonlight through slats.`

### Okayama e Onomichi
- `Korakuen garden in autumn, red maples, a pond and a small bridge.`
- `Onomichi hillside temple town, stone stairs, cats, the sea below.`

### Iwakuni e Hiroshima
- `The Kintai arched wooden bridge over a river in thick mist.`
- `Narrow back alleys at night, hanging lanterns, dripping roofs.`
- `Boss arena: a dead-end alley courtyard surrounded by high walls and laundry.`

### Miyajima
- `The great floating torii in the sea at night, full moon, a red wooden boardwalk running along the bottom of the image as the ground.`
- `Itsukushima shrine corridors over the water, red pillars, lanterns.`
- `Boss arena: an open shrine stage (noh stage) over the water.`

### Fukuoka e o castelo do feiticeiro
- `A mountain pass in a storm, dead trees, a narrow cliff road.`
- `The sorcerer's floating dark castle, black stone, purple fire, paper talismans swirling, a red moon.`
- `Final boss arena: the castle throne room, a broken floor floating over the void, purple flames.`
