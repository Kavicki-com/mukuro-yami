# Mukuro Yami — prompts de menus, interface e mapas (ChatGPT imagem)

Como usar no ChatGPT grátis:

- Em cada conversa nova, cole primeiro o **ESTILO BASE** e logo depois o prompt da peça.
- Peça sempre **fundo transparente (PNG)**. Se vier com fundo, responda: "same image, transparent background".
- Gere uma peça por vez. Se gostar, baixe e suba na pasta do Drive com o nome indicado em cada item.
- Não deixe a IA escrever textos nas imagens: os textos o jogo coloca por cima.

---

## ESTILO BASE (colar antes de cada prompt)

```
Game UI asset for "Mukuro Yami", a 2D samurai soulslike set in Edo-period Japan.
Art direction: hand-painted Japanese aesthetic, black urushi lacquer, thin gold leaf trims, aged washi paper, sumi ink brush strokes, vermilion red accents (#b3261e), muted gold (#d9b25a), deep ink black (#120b08), paper cream (#e9dcbc).
Subtle wear and texture, elegant and premium like Ghost of Tsushima and Sekiro menus, but 2D painted.
Flat front view, centered, no perspective, no text, no letters, no logos, no watermark.
Transparent background PNG.
```

---

## 1. Painel de menu (pausa, inventário, dojo)
**Arquivo:** `ui_panel.png`

```
A large rectangular menu panel, landscape 3:2. Center area is aged cream washi paper with faint fibers, slightly darker vignette at the edges.
The border is a black lacquer frame about 4% of the width thick, with a thin inner gold line, and small gold kumiko-style ornaments in the four corners.
The corners must be clearly separated from the straight edges so the panel can be stretched (9-slice). Keep the long edges plain and uniform.
No text. Transparent background outside the frame.
```

## 2. Botão — 3 estados (normal, selecionado, apertado)
**Arquivo:** `ui_button.png`

```
A sprite sheet with 3 horizontal button plaques stacked vertically, same size each, wide ratio 5:1, evenly spaced on a transparent background.
Top: normal state — black lacquer plaque with thin gold border and slightly chamfered corners.
Middle: selected state — same plaque with a glowing gold border, a small vermilion lacquer accent on the left end and soft warm glow around it.
Bottom: pressed state — same plaque slightly darker, gold border dimmer, looks pushed in.
Left and right ends decorated, middle plain so it can be stretched. No text.
```

## 3. Cursor de seleção
**Arquivo:** `ui_cursor.png`

```
A small selection cursor icon, square 1:1: a katana tsuba (hand guard) in black iron with gold inlay, with a tiny glowing green-yellow firefly light in its center.
Clean silhouette readable at 32 pixels. Transparent background. No text.
```

## 4. HUD — retrato e barras
**Arquivo:** `ui_hud.png`

```
A game HUD frame element on transparent background, wide 4:1:
On the left, an empty circular portrait frame (round hole in the middle, transparent) made of a black lacquer ring with a thin gold ring and a small vermilion kamon-style crest at the bottom.
To the right of it, two empty horizontal bar frames stacked, shaped like a katana scabbard (saya): black lacquer with gold fittings at the ends, the inside of each bar empty and transparent so a color fill can go behind.
Below them, a thinner third bar frame divided into 3 segments.
No text, no fill colors inside the bars.
```

## 5. Ícones do menu (conjunto)
**Arquivo:** `ui_icons.png`

```
A set of 10 game UI icons in a 5x2 grid on a transparent background, each in a square cell with equal spacing.
Style: bold sumi ink brush icons in cream (#efe2c4) with small vermilion details, readable at 40 pixels, consistent stroke weight.
Icons in order: 1 pause (two vertical brush strokes), 2 folded map scroll, 3 cloth travel bag (inventory), 4 temple bell (sound), 5 four corner brackets (fullscreen), 6 game controller, 7 onigiri rice ball (healing), 8 katana (weapon), 9 omamori charm (amulet), 10 firefly (special).
No text.
```

## 6. Ícones do mapa
**Arquivo:** `map_icons.png`

```
A set of 10 small map icons in a 5x2 grid on transparent background, equal square cells.
Style: hand-drawn sumi ink stamps like on an old Japanese travel map, ink black with vermilion and gold accents, readable at 28 pixels.
Icons in order: 1 stone lantern (rest point), 2 wooden treasure chest, 3 red square hanko seal (player marker), 4 small red torii gate, 5 oni mask (boss), 6 locked wooden gate with padlock, 7 dojo building, 8 tea house with noren curtain, 9 broken bridge, 10 question mark brush circle (unexplored).
No text, no letters.
```

## 7. Papel de fundo do mapa (textura que repete)
**Arquivo:** `map_paper.png`

```
A seamless tileable texture, square 1:1: aged Japanese washi paper, warm cream with long visible kozo fibers, very subtle stains and ink speckles, soft and even lighting.
Must tile perfectly on all four edges with no visible seams. No objects, no drawings, no text.
```

## 8. Moldura do mapa (pergaminho makimono aberto)
**Arquivo:** `map_frame.png`

```
An open horizontal Japanese hand scroll (makimono) frame, wide 16:9, front view.
Wooden rollers with gold end caps on the left and right ends, a brocade silk border in deep indigo with a subtle gold seigaiha wave pattern around the edges.
The inner area is completely empty and transparent, so the map can be drawn inside. Transparent background outside. No text.
```

## 9. Mapa geral do Japão (Kyoto → Fukuoka)
**Arquivo:** `map_japan.png`

```
A hand-painted antique Japanese travel map in ukiyo-e and sumi-e style, wide 16:9, top-down view of western Japan: from Kyoto on the right, along the Seto Inland Sea, to Fukuoka on the far left in northern Kyushu.
Show the coastline of Honshu, Shikoku in the south and the Inland Sea islands, with painted mountains, pine forests, small castles near Osaka, Himeji and Hiroshima, the floating torii of Miyajima in the sea, wooden bridges near Iwakuni, and a dark ominous castle with purple mist near Fukuoka.
Sea painted with stylized seigaiha waves, a few sailing ships, a compass rose in a corner.
Muted palette: cream paper, indigo sea, green mountains, touches of vermilion. Do not draw any roads, paths, dots or text — the game draws the route on top.
```

## 10. Fundo do menu de pausa
**Arquivo:** `ui_pause_bg.png`

```
A full screen background for a pause menu, 16:9: a dark ink-wash night scene, a single samurai straw hat (kasa) resting on a katana planted in the ground under falling sakura petals, painted in sumi-e style with deep indigo and black tones, lots of empty dark space on the right half for the menu.
Moody, quiet, premium. No text.
```

## 11. Tela de controle (diagrama)
**Arquivo:** `ui_controller.png`

```
A clean illustration of a generic game controller seen from the front, Nintendo Switch Pro style layout, drawn in sumi ink lines on transparent background with a cream fill, buttons as plain empty circles and shapes (no letters on them), two analog sticks, d-pad, shoulder buttons visible on top.
Minimal, elegant, Japanese brush style, 16:9. No text.
```

---

## Ordem sugerida
1. `ui_button.png` e `ui_panel.png` — mudam todos os menus de uma vez.
2. `map_paper.png`, `map_icons.png` e `map_frame.png` — o mapa local.
3. `map_japan.png` — o mapa geral.
4. O resto quando der.
