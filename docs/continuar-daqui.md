# Continuar daqui (29/12/2026, 23h)

Ordem dos mapas: `docs/fila-mapas.md`. O que falta validar jogando: `docs/pendencias-mapas.md`.

## Mapas

Feito e enviado ao branch `godot`: mecânicas novas, verificador e as 11 regiões, de Kyoto a Fukuoka. O verificador não acusa nada nas 12 salas de Fukuoka; na Miyajima só acusa a passagem que falta (MI8 para OS8).

Falta a etapa 4:

1. As 4 passagens, nenhuma começada: KY7-BB7 (pulo duplo), VI4-PO8, OS8-MI8 e ON9-IW9 (garça). Em cada sala, abrir a parede do lado que hoje é fechado, criar entrada e porta e pôr o que pede o poder. As ligações já estão no verificador. A BB7 não passou pela remontagem: a cena dela é editada direto. As outras estão em `tools/mapas/novas/<região>.js`. O portão que pede poder é o `godot/objetos/portao.gd` (campo `poder`).
2. Lutar com cada chefe e mini chefe na arena nova. Nenhuma luta completa foi feita. Só há testes parciais: o Ryūga atravessa o arco da IW7, e na FU8 os véus sobem e somem na hora certa. Se o chefe travar no relevo, o relevo cede.
3. Entregar a lista do que falta e do que só dá para validar jogando, e tirar a exceção do CLAUDE.md.

## Sprites (Gemini)

Em 29/12, 23h, acabaram as folhas pedidas: andar, golpe e queda de todos os inimigos, chefes e mini chefes; 10 movimentos do Mukuro e 5 da Hotaru, todos com 8 desenhos. Estão no jogo (commit 1200ace) e **falta o Jorge jogar e aprovar**. A queda do Yomikage e o susto e o sumiço da Hotaru ainda não foram vistos dentro do jogo.

- Pedidos usados: `tools/sprites2d/pedidos_lote2.js` (inimigos) e `pedidos_lote3.js` (Mukuro e Hotaru). Referências em `docs/gemini/para_gerar_animacoes/lote2/num` e `lote3`.
- Mukuro e Hotaru: `exporta3.py <folha> tools/sprites2d/lote3_dados`, conferir `prova3_<folha>.png`, depois `node tools/sprites2d/liga3.js mukuro` (ou `hotaru`). Os sprites de antes estão em `tools/sprites2d/lote3_antigos`.
- Teste jogando sozinho, com fotos: `tools/revisao/heroi.gd` (sai em `build/revisao/heroi`).
- A esquiva no ar perdeu a sombra roxa que era desenhada junto do corpo; ficou só o rastro do jogo.

Para trocar uma folha:

1. `bash tools/revisao/pega.sh nome1 nome2` guarda os últimos downloads em `docs/gemini/animacoes/lote2`.
2. `recorta8.py <folha.jpeg> docs/gemini/animacoes/recortes/lote2/<nome>_<parte>_ > docs/gemini/animacoes/recortes/lote2/<nome>_<parte>.txt`
3. `exporta2.py mob <nome> tools/sprites2d/lote2_dados` e conferir a `prova_<nome>.png`.
4. `exporta2.py junta tools/sprites2d/lote2_dados`, importar no Godot e testar com `todos.gd` e `minis.gd`.

O Python é o do Blender: `C:/Program Files/Blender Foundation/Blender 5.3/5.3/python/bin/python.exe`.

## Sons que faltam

pulo2, cura, amuleto, ferreiro, veu, w_yari, morte do inimigo comum, ambientes, sair da água, vento, água enchendo e esvaziando, lampião apagando.

## Ferramentas (`tools/revisao/`, fotos saem em `build/revisao/`)

- `f.sh ids...` fotografa salas inteiras (até 5 por vez); `folha.sh k1.png ids...` junta as fotos.
- `camera.gd -- iw3:2,22` fotografa pela câmera do jogo (sala:x,linha).
- `abre.sh salas...` abre cada sala e conta erros. `fecha.sh <região> "mensagem"` confere, faz o commit de tudo e envia.
- `testa_*.gd`, `ryu.gd`, `agua_iw.gd`, `mare_mi.gd`, `barris.gd`: testes de cada mecânica. No Godot, passar o caminho completo do script (`--script C:/...`).
- `node tools/mapas/remonta.js <região>` monta as salas; `node tools/mapas/verifica.js <ids>` confere.

## O que o Jorge disse nesta rodada

- A céu aberto, obstáculo é casa, portal ou muro que nasce do chão. Parede vinda de cima só em lugar fechado.
- Contorno fino nos blocos (2,5 px), sem faixa preta.
- Não inventar falas nem dicas.
- Perigo precisa de origem visível: o barril vem de um carregador.
- Fundo no tamanho natural, nunca esticado (`_fundo_natural` em `godot/salas/sala.gd`).
