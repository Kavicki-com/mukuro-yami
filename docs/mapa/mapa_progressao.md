# Mukuro Yami — progressão de poderes e segredos (Blocos 3 e 4)

Mapa: `mapa_salas.csv` + `mapa_grade.txt`. Portas no formato `L@y2>KY02`: direção (N/S/L/O), célula da borda (offset 1-based ao longo da borda, do canto superior/esquerdo da sala) e destino. `(mão única)` marca atalho que só abre pelo outro lado.

## Bloco 3 — Progressão

1. **pulo duplo (Pulo do vaga-lume)** — ganho após o mini-chefe da Casa de chá (CH06, guardas do feiticeiro; Hotaru ensina). Destrava: a descida para a Ponte da névoa, as secretas de Kyoto/Bambuzal/Vila/Casa de chá e salas altas opcionais do prólogo.
2. **esquiva aérea** — recompensa de Ōiwa em Osaka (OS10). Destrava: buracos largos em Kobe/Himeji em diante e a sala opcional trancada de Osaka.
3. **garra do corvo (pular de parede)** *(novo)* — recompensa de Kagerō em Kobe/Himeji (KO10). Pular de parede em superfícies de bambu/pedra. Destrava: secretas de Ponte da névoa e Osaka (backtracking), poços verticais altos e o atalho de mão única Osaka→secreta da Ponte.
4. **corte do véu (romper maldição roxa)** *(novo)* — recompensa de Mukade em Okayama/Onomichi (ON07). Corta barreiras de maldição roxa. Destrava: secreta de Kobe/Himeji, atalhos roxos de Iwakuni/Miyajima/Fukuoka e a muralha roxa do castelo.
5. **passo da garça (andar sobre a água)** *(novo)* — recompensa de Ryūga em Iwakuni (IW07). Andar sobre a água enquanto houver fôlego. Destrava: secreta de Okayama/Onomichi e Iwakuni, o torii no mar de Miyajima e o fosso de névoa de Fukuoka.
6. **Libertação de Hotaru** — recompensa final de Yomikage em Fukuoka (FU10); fim do jogo.

Ordem das regiões: Estrada de Kyoto → Bambuzal → Vila dos arrozais → Casa de chá → Ponte da névoa → Osaka → Kobe / Himeji → Okayama / Onomichi → Iwakuni → Miyajima → Fukuoka.
Atalhos de mão única (só abrem pelo outro lado): Bambuzal→secreta de Kyoto, Osaka→secreta da Ponte da névoa e Miyajima→secreta de Iwakuni (ver `saidas` no CSV).

## Bloco 4 — Segredos e recompensas

| Sala | Região | Requisito | Recompensa |
|---|---|---|---|
| KY11 (Santuário esquecido) | Estrada de Kyoto | pulo duplo (Pulo do vaga-lume) | baú: am_magatama |
| BB11 (Santuário da raposa) | Bambuzal | pulo duplo (Pulo do vaga-lume) | baú: am_wave |
| VI11 (Casa de fazenda) | Vila dos arrozais | pulo duplo (Pulo do vaga-lume) | baú: am_kitsune |
| CH11 (Fundos da casa) | Casa de chá | pulo duplo (Pulo do vaga-lume) | baú: am_bell |
| PO11 (Torre de vigia) | Ponte da névoa | garra do corvo (pular de parede) | baú: am_ema |
| OS11 (Barco de carga) | Osaka | garra do corvo (pular de parede) | baú: am_beads |
| KO11 (Jardim de pedras) | Kobe / Himeji | corte do véu (romper maldição roxa) | baú: am_gourd |
| ON11 (Casas geminadas) | Okayama / Onomichi | passo da garça (andar sobre a água) | baú: am_koi |
| IW11 (Torre da margem) | Iwakuni | passo da garça (andar sobre a água) | baú: am_comb |
| MI11 (Passarela de madeira) | Miyajima | passo da garça (andar sobre a água) + corte do véu (romper maldição roxa) | baú: fragmento de vida |
| FU11 (Jardim morto) | Fukuoka | passo da garça (andar sobre a água) + corte do véu (romper maldição roxa) | baú: fragmento de vida |

Baús extras: uma sala opcional trancada por região (requisito no CSV, conteúdo 'baú com moedas de ouro'), além do baú de cada secreta.
Amuletos: as secretas guardam os 9 amuletos ainda sem efeito (am_magatama, am_wave, am_kitsune, am_bell, am_ema, am_beads, am_gourd, am_koi, am_comb) — efeitos definidos na Parte 3; Miyajima/Fukuoka guardam fragmentos de vida.
Lanternas de descanso: uma por região (tipo `descanso` no CSV). Dojos/cartógrafos: Vila dos arrozais, Osaka, Kobe/Himeji, Iwakuni e Miyajima (tipo `loja`).

## Conferência (script `gerar_mapa.py`)

- 121 salas, 11 regiões de 11 salas.
- Saídas recíprocas (exceto mão única marcada), sem sobreposição, portas dentro da borda.
- Alcançabilidade simulada por etapa da história a partir de KY01; todas as salas alcançáveis com todos os poderes.
- ASCII gerado dos mesmos retângulos do CSV.
