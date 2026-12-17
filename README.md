# 骸闇 Mukuro Yami

Metroidvania/soulslike 2D de samurai no Japão Edo. O ronin amaldiçoado Mukuro Yami protege Hotaru, uma menina yokai que ninguém vê, na estrada de Kyoto até Fukuoka.

Protótipo jogável em HTML5 Canvas, num único arquivo e sem build.

## Rodar

Abra `game/index.html` num servidor local:

```bash
cd game
python3 -m http.server 8000
# abra http://localhost:8000
```

Abrir o arquivo direto (`file://`) também funciona no Chrome, mas o vídeo da intro pode não carregar.

Versão publicada: https://claude.ai/artifact/R9H2QHKvR5gbdvU64Krn92

## Estrutura

```
game/
  index.html        jogo inteiro (motor, fases, IA, UI, mapa, controle)
  assets/           sprites (.webp), atlases at_*.webp, cenários bg_*/rg_*, intro.mp4, logo
docs/
  prompts/          prompts de geração de sprites, cenários e UI (Gemini / ChatGPT)
  previews/         prints de referência da UI
tools/
  sprites/          scripts que cortam as folhas de sprites (fundo magenta → frames → atlas)
  tests/            testes automatizados com Playwright (regressão do prólogo, controle, mapa)
```

## Principais sistemas (em `game/index.html`)

- **META**: tabela de sprites `{w,h,ax,dy,s,src,sx}`. As entradas com `src:'at_X'` vêm de atlases e são recortadas por `sliceAtlas`.
- **Jogador**: `playerFrame`, combo `CMB` com 3 cortes, aparar, esquiva, especial do fantasma, pulo duplo (`tryDoubleJump`) e cura com onigiri.
- **Inimigos**: `TYPES`, `updEnemy` e `enemyFrame`. Os inimigos caem nos buracos e se ferem nos espinhos.
- **Mundo**: prólogo com `ROAD`, `PLATS`, `HIPL` (áreas altas), `CHESTS` e `OBS` (buracos e espinhos). Regiões geradas em `REG`.
- **Mapa**: `drawMap` com a visão local de salas (`MCELL`) e a visão geral do Japão (`MAPP`).
- **Controle**: Gamepad API com calibração, layout Switch/PowerA, navegação nos menus e configurador de botões na tela "Testar controle".
- **Save**: `saveGame` e `loadSave` em localStorage.

## Próximos passos

1. Mapa interconectado estilo Hollow Knight/Metroid: refazer o level design em grade de salas.
2. Cenários em camadas (parallax), com prompts em `docs/prompts/`.
3. Sprites que faltam: golpes dos chefes, brutamontes, lanceiro, arqueiro, samurai, Hotaru correndo e Mukuro tomando chá.
4. Ícones e mapa no estilo da UI.
