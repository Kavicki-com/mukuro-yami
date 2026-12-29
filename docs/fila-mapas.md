# Fila: remontagem dos mapas (aprovada pelo Jorge em 29/12/2026)

**Começou em 29/12/2026 à noite**, com o recado do Jorge: "enquanto esperamos os sprites, vamos pro mapa depois de terminar a inclusão do que tá pronto". Quando o Gemini voltar, os sprites que faltam seguem em paralelo.

Proposta aprovada: https://claude.ai/artifact/SnW2xKxiPXpsB3zivKHVWs — ler a versão atual, incluindo o `dados.js` (salas, tamanhos, ligações).

Decisões: difícil desde o começo; as 4 passagens entram; as 11 regiões são montadas DE UMA VEZ. Isso substitui, só nesta rodada, as regras "uma etapa por vez" e "faltou arte, parar" do CLAUDE.md (anotar a exceção lá ao começar).

Antes de mexer: enviar o que estiver pendente para o branch `godot` e criar a tag `antes-remontagem`.

1. Mecânicas novas, testadas na sala de teste: água que sobe e desce, sala escura com luz da Hotaru, barris, plataformas por corda, vento, véu que volta a fechar.
2. Um verificador que só LÊ as salas: portas batem com as ligações, toda sala é alcançável com os poderes daquele ponto, e nenhum salto obrigatório passa de 5 blocos para cima ou 6 na horizontal com o pulo simples.
3. Kyoto até Fukuoka, montadas à mão no TileMap. KY1, KY10 e o dojo não mudam de forma; KY2 muda pouco. Um commit e um push por região, com verificador e headless sem erros.
4. As 4 passagens e o teste de cada chefe na arena nova. Se ele travar no relevo, o relevo cede.

Não parar entre regiões para pedir aprovação. Se faltar arte, usar as peças existentes, não improvisar arte nova e anotar em `docs/pendencias-mapas.md`. Se os créditos acabarem, retomar da última região enviada. No fim, entregar a lista do que falta e do que só dá para validar jogando.
