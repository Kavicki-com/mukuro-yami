# Mukuro Yami — regras do projeto

O jogo está sendo refeito no Godot 4.8, na pasta `godot/`. O jogo em HTML (`game/index.html`) e os assets (`game/assets/`) ficam como referência: números, sprites e comportamento saem de lá.

## Regras

- Nada de mapa ou sala gerada por script. Cada sala é montada à mão no TileMap, a partir das peças.
- Uma etapa por vez. Só começar a próxima depois que o Jorge aprovar.
- Mapas: a etapa é a região inteira. Depois que o desenho do mapa for aprovado, montar todas as salas e só então entregar para o Jorge revisar.
- Nunca dizer que algo está pronto se depende de ver, ouvir ou jogar. Mostrar e esperar aprovação.
- Se o material não serve (arte, som), avisar e parar, sem improvisar.
- Antes de mostrar, rodar o projeto em modo headless e confirmar que não tem erro.

### Exceção da remontagem dos mapas (aprovada pelo Jorge em 29/12/2026)

Só nesta rodada, descrita em `docs/fila-mapas.md`, as 11 regiões são montadas de uma vez, sem parar entre elas para aprovação, e falta de arte não para o trabalho: usar as peças que existem, não improvisar arte nova e anotar em `docs/pendencias-mapas.md`. As outras regras continuam valendo, inclusive montar cada sala à mão. A exceção acaba quando a rodada for entregue.

## Godot

- Executável: `C:\Users\aluga.com\Documents\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64.exe` (o `_console.exe` na mesma pasta serve para rodar no terminal).
- Checagem headless: `Godot_v4.8-stable_win64_console.exe --headless --path godot --quit-after 120` (não pode aparecer `ERROR` nem `SCRIPT ERROR`). O projeto agora abre na tela de título: para checar o jogo em si, rodar também uma sala, pondo `res://salas/ky1.tscn` antes do `--quit-after`.
- Se o editor do Godot estiver aberto enquanto os arquivos mudam, ele não relê o `project.godot` (comandos, autoloads) e pode salvar versões antigas por cima. Ao entregar, lembrar o Jorge de usar Projeto → Recarregar Projeto Atual (sem salvar).
- Responder sempre em português.
