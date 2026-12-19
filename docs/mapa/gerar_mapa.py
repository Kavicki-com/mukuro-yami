#!/usr/bin/env python3
"""Gera e valida o mapa interligado do Mukuro Yami (Parte 1 do plano-mapa__1.md).

Saidas: mapa_salas.csv, mapa_grade.txt, mapa_progressao.md, mapa_rascunho.png
Grade: 1 celula = 1 tela (1536x864). Regioes 12x8 celulas em serpente 4 colunas.
Portas: "L@y2>KY02" = direcao, celula da borda (offset 1-based ao longo da
borda, a partir do canto superior/esquerdo da sala), sala destino.
"""
import csv, json, os
from collections import deque

OUT = os.path.dirname(os.path.abspath(__file__))
RW, RH = 12, 8  # tamanho de cada regiao em celulas

# --- templates de particao (11 salas retangulares que ladrilham 12x8) ---
TEMPLATES = [
    # A B C D / E F G H / I J K
    [(0,0,3,2),(3,0,3,2),(6,0,3,2),(9,0,3,2),
     (0,2,2,3),(2,2,4,3),(6,2,3,3),(9,2,3,3),
     (0,5,4,3),(4,5,4,3),(8,5,4,3)],
    [(0,0,4,3),(4,0,4,3),(8,0,4,3),
     (0,3,3,2),(3,3,3,2),(6,3,3,2),(9,3,3,2),
     (0,5,2,3),(2,5,4,3),(6,5,3,3),(9,5,3,3)],
    [(0,0,6,2),(6,0,3,2),(9,0,3,2),
     (0,2,2,4),(2,2,3,4),(5,2,4,4),(9,2,3,4),
     (0,6,3,2),(3,6,3,2),(6,6,3,2),(9,6,3,2),
     (0,0,0,0)][:11],
]
# template 3 tem 10 salas; completa com divisao do salao central
TEMPLATES[2] = [(0,0,6,2),(6,0,3,2),(9,0,3,2),
                (0,2,2,4),(2,2,3,4),(5,2,4,2),(9,2,3,4),
                (5,4,4,2),
                (0,6,3,2),(3,6,3,2),(6,6,3,2)]
# (ultima faixa: I,J,K + canto inferior direito vira parte de K? nao: ajusta)
TEMPLATES[2] = [(0,0,6,2),(6,0,3,2),(9,0,3,2),
                (0,2,2,4),(2,2,3,4),(5,2,4,2),(9,2,3,4),
                (5,4,4,2),
                (0,6,4,2),(4,6,4,2),(8,6,4,2)]

PULO   = "pulo duplo (Pulo do vaga-lume)"
ESQUIVA= "esquiva aérea"
GARRA  = "garra do corvo (pular de parede)"
VEU    = "corte do véu (romper maldição roxa)"
GARCA  = "passo da garça (andar sobre a água)"
POWERS = [PULO, ESQUIVA, GARRA, VEU, GARCA]
# poderes disponiveis ao ENTRAR em cada regiao (ordem da historia)
AVAILABLE = [[], [], [], [], [PULO], [PULO],
             [PULO, ESQUIVA], [PULO, ESQUIVA, GARRA],
             [PULO, ESQUIVA, GARRA, VEU],
             [PULO, ESQUIVA, GARRA, VEU, GARCA],
             [PULO, ESQUIVA, GARRA, VEU, GARCA]]

REGIONS = [
 dict(prefix="KY", name="Estrada de Kyoto", char="K", col=0, row=0, entry="O", exit="L",
      boss=None, enemies="capangas e fantasma ronin",
      names=["Torii da estrada","Estrada de pinheiros","Marco de pedra","Santuário esquecido",
             "Poço das lanternas","Clareira dos vaga-lumes","Cemitério de raízes","Lápides tortas",
             "Margem do riacho","Ponte de madeira","Portão de Kyoto"]),
 dict(prefix="BB", name="Bambuzal", char="B", col=1, row=0, entry="O", exit="L",
      boss=None, enemies="capangas e lanceiro",
      names=["Entrada do bambuzal","Trilha estreita","Bambu cortado","Santuário da raposa",
             "Poço de bambu","Clareira da raposa","Bambuzal denso","Pedras com musgo",
             "Riacho escondido","Cabana do lenhador","Saída do bambuzal"]),
 dict(prefix="VI", name="Vila dos arrozais", char="V", col=2, row=0, entry="O", exit="L",
      boss=None, enemies="capangas e samurai",
      names=["Estrada da vila","Arrozal alagado","Espantalhos","Casa de fazenda",
             "Poço da vila","Praça dos aldeões","Roda d'água","Celeiro",
             "Margem dos arrozais","Casas dos aldeões","Saída para a casa de chá"]),
 dict(prefix="CH", name="Casa de chá", char="C", col=3, row=0, entry="O", exit="S",
      boss=None, miniboss="guardas do feiticeiro", enemies="samurai e samurai veterano",
      names=["Jardim da casa de chá","Varanda","Telhado de palha","Fundos da casa",
             "Escada de serviço","Salão de chá","Cozinha","Quarto dos guardas",
             "Pátio de pedra","Depósito de chá","Descida para a ponte"]),
 dict(prefix="PO", name="Ponte da névoa", char="P", col=3, row=1, entry="N", exit="O",
      boss=None, enemies="fantasma ronin e lanceiro",
      names=["Cabeceira da ponte","Névoa roxa","Píer quebrado","Torre de vigia",
             "Poço do rio","Tabuleiro da ponte","Barcos encalhados","Margem de pedras",
             "Píer dos pescadores","Névoa densa","Estrada para Osaka"]),
 dict(prefix="OS", name="Osaka", char="O", col=2, row=1, entry="L", exit="O",
      boss="Ōiwa (sumô)", reward=ESQUIVA, enemies="brutamontes e capangas",
      names=["Portão do porto","Armazéns","Docas","Barco de carga",
             "Poço do cais","Mercado do porto","Dojo de Osaka","Beco dos barris",
             "Margem do canal","Armazém de arroz","Arena do porto"]),
 dict(prefix="KO", name="Kobe / Himeji", char="H", col=1, row=1, entry="L", exit="O",
      boss="Kagerō (ninja)", reward=GARRA, enemies="samurai e lanceiro",
      names=["Colina de bambu","Muralha externa","Torre do castelo","Jardim de pedras",
             "Poço da colina","Pátio do castelo branco","Dojo de Himeji","Telhados",
             "Escadaria de pedra","Fosso seco","Terraço do castelo"]),
 dict(prefix="ON", name="Okayama / Onomichi", char="N", col=0, row=1, entry="L", exit="S",
      boss="Mukade (assassino)", reward=VEU, enemies="samurai veterano e fantasma ronin",
      names=["Ladeira dos templos","Beco estreito","Templo da encosta","Casas geminadas",
             "Poço da ladeira","Praça do templo","Dojo de Onomichi","Beco sem saída",
             "Escadaria dos gatos","Mercado da ladeira","Telhado do templo"]),
 dict(prefix="IW", name="Iwakuni", char="I", col=0, row=2, entry="N", exit="L",
      boss="Ryūga (rival)", reward=GARCA, enemies="samurai e samurai veterano",
      names=["Margem do rio Nishiki","Pontes Kintai","Chuva sobre o rio","Torre da margem",
             "Poço da chuva","Tabuleiro das pontes","Dojo de Iwakuni","Pedras do rio",
             "Píer de Iwakuni","Bambuzal da margem","Duelo sobre a ponte"]),
 dict(prefix="MI", name="Miyajima", char="M", col=1, row=2, entry="O", exit="L",
      boss=None, enemies="fantasma ronin e lanceiro",
      names=["Praia de Miyajima","Torii no mar","Santuário sobre palafitas","Passarela de madeira",
             "Poço da maré","Pátio do santuário","Dojo da ilha","Rochas da maré baixa",
             "Margem das ostras","Bosque sagrado","Barco para Fukuoka"]),
 dict(prefix="FU", name="Fukuoka", char="F", col=2, row=2, entry="O", exit=None,
      boss="Yomikage (feiticeiro)", reward="libertação de Hotaru (fim do jogo)",
      enemies="brutamontes, samurai veterano e fantasma ronin",
      names=["Portão amaldiçoado","Muralha roxa","Torre do castelo","Jardim morto",
             "Poço da maldição","Salão dos orbes","Ferreiro prisioneiro","Celas",
             "Fosso de névoa","Escadaria final","Trono do feiticeiro"]),
]

AMULETS = ["am_magatama","am_wave","am_kitsune","am_bell","am_ema",
           "am_beads","am_gourd","am_koi","am_comb"]
SCENERY = {  # artes novas do Drive ja identificadas (inventario-sprites.md)
 "CH": "cenário novo: casa de chá exterior/interior (#13/#19/#24/#28)",
 "VI": "cenário novo: vila dos arrozais (#22/#29)",
 "KY": "cenário novo: cemitério/santuário (#35/#38) na sala do cemitério",
}

def rects_overlap(a, b):
    return a[0] < b[0]+b[2] and b[0] < a[0]+a[2] and a[1] < b[1]+b[3] and b[1] < a[1]+a[3]

def shared_border(a, b):
    """Retorna (direcao de a p/ b, celulas absolutas da borda compartilhada)."""
    ax, ay, aw, ah = a; bx, by, bw, bh = b
    if ax+aw == bx or bx+bw == ax:
        lo, hi = max(ay, by), min(ay+ah, by+bh)
        if lo < hi:
            return ("L" if ax+aw == bx else "O"), [(max(ax+aw, bx), y) for y in range(lo, hi)]
    if ay+ah == by or by+bh == ay:
        lo, hi = max(ax, bx), min(ax+aw, bx+bw)
        if lo < hi:
            return ("S" if ay+ah == by else "N"), [(x, max(ay+ah, by)) for x in range(lo, hi)]
    return None

def door_offset(room, direction, cell):
    x, y, w, h = room
    if direction in "LO":
        return cell[1] - y + 1
    return cell[0] - x + 1

OPP = {"L": "O", "O": "L", "N": "S", "S": "N"}

def build():
    rooms = []          # dicts
    by_region = []
    for ri, reg in enumerate(REGIONS):
        ox, oy = reg["col"]*RW, reg["row"]*RH
        tpl = TEMPLATES[ri % len(TEMPLATES)]
        assert len(tpl) == 11 and sum(w*h for _,_,w,h in tpl) == RW*RH, (reg["name"], tpl)
        rrooms = []
        for i, (x, y, w, h) in enumerate(tpl):
            r = dict(region=ri, slot=i, rect=(ox+x, oy+y, w, h), local=(x, y, w, h),
                     name=reg["names"][i], tipo=None, requisito="", conteudo="",
                     edges={})   # destino id temporario -> (direcao, celula, mao_unica)
            rrooms.append(r); rooms.append(r)
        by_region.append(rrooms)

    def touches(r, side):
        x, y, w, h = r["local"]
        return {"O": x == 0, "L": x+w == RW, "N": y == 0, "S": y+h == RH}[side]

    def center_dist(r):
        x, y, w, h = r["local"]
        return abs(x+w/2-RW/2) + abs(y+h/2-RH/2)

    for ri, reg in enumerate(REGIONS):
        rr = by_region[ri]
        entry = min((r for r in rr if touches(r, reg["entry"])), key=center_dist)
        entry["role"] = "entry"
        if reg["exit"]:
            exit_ = min((r for r in rr if touches(r, reg["exit"]) and r is not entry),
                        key=center_dist)
            exit_["role"] = "exit"
        else:
            exit_ = None
        # chefe: sala da saida (ou a mais longe da entrada, no fim do jogo)
        boss = None
        if reg.get("boss"):
            boss = exit_ if exit_ else max(rr, key=lambda r: center_dist(r) + r["local"][0])
            boss["role"] = "boss"
        if reg.get("miniboss"):
            arena = min((r for r in rr if r.get("role") is None), key=center_dist)
            arena["role"] = "arena"
        # secreta: canto longe da entrada, fora dos papeis acima;
        # em KY/PO/IW forca lado da saida p/ virar atalho inter-regiao
        cands = [r for r in rr if r.get("role") is None]
        if ri in (0, 4, 8) and reg["exit"]:
            side_cands = [r for r in cands if touches(r, reg["exit"])]
            if side_cands:
                cands = side_cands
        secret = max(cands, key=lambda r: abs(r["local"][0]-entry["local"][0]) +
                                         abs(r["local"][1]-entry["local"][1]))
        secret["role"] = "secret"
        # lanterna: sala central livre
        lantern = min((r for r in rr if r.get("role") is None), key=center_dist)
        lantern["role"] = "lantern"
        # loja/dojo em algumas regioes
        if ri in (2, 5, 6, 8, 9):
            shop = min((r for r in rr if r.get("role") is None),
                       key=lambda r: abs(r["local"][0]-entry["local"][0]) +
                                     abs(r["local"][1]-entry["local"][1]))
            shop["role"] = "shop"
        reg["_entry"], reg["_exit"], reg["_boss"], reg["_secret"] = entry, exit_, boss, secret
        # nomes acompanham a funcao da sala (entrada=1o nome, secreta=4o, chefe/saida=ultimo)
        desired = {id(entry): 0, id(secret): 3}
        if boss:
            desired[id(boss)] = 10
        elif exit_:
            desired[id(exit_)] = 10
        arena = next((r for r in rr if r.get("role") == "arena"), None)
        if arena:
            desired[id(arena)] = 5
        shop = next((r for r in rr if r.get("role") == "shop"), None)
        if shop:
            desired[id(shop)] = 5 if ri == 2 else 6
        used = set(desired.values())
        rest_names = [reg["names"][i] for i in range(11) if i not in used]
        for r in rr:
            if id(r) in desired:
                r["name"] = reg["names"][desired[id(r)]]
            else:
                r["name"] = rest_names.pop(0)

    # --- arestas internas (adjacencia do ladrilhamento, com curadoria) ---
    def add_edge(a, b, one_way=False):
        sb = shared_border(a["rect"], b["rect"])
        if not sb:
            # passagem entre regioes: celula da borda escolhida depois
            return False
        direction, cells = sb
        cell = cells[len(cells)//2]
        a["edges"][id(b)] = (direction, cell, one_way, b)
        if not one_way:
            b["edges"][id(a)] = (OPP[direction], cell, False, a)
        return True

    for ri, reg in enumerate(REGIONS):
        rr = by_region[ri]
        for i, a in enumerate(rr):
            for b in rr[i+1:]:
                if not shared_border(a["rect"], b["rect"]):
                    continue
                # secreta: uma unica entrada interna
                if a.get("role") == "secret" or b.get("role") == "secret":
                    continue
                add_edge(a, b)
        # entrada da secreta: vizinho mais proximo do centro
        secret = reg["_secret"]
        neigh = [r for r in rr if r is not secret and shared_border(secret["rect"], r["rect"])]
        add_edge(min(neigh, key=center_dist), secret)

    # --- passagens entre regioes ---
    for ri in range(len(REGIONS)-1):
        reg, nxt = REGIONS[ri], REGIONS[ri+1]
        a, b = reg["_exit"], nxt["_entry"]
        direction = reg["exit"]
        # celula da borda: sobreposicao dos segmentos, senao meio de cada sala
        ax, ay, aw, ah = a["rect"]; bx, by, bw, bh = b["rect"]
        if direction in "LO":
            lo, hi = max(ay, by), min(ay+ah, by+bh)
            ya = (lo+hi-1)//2 if lo < hi else ay+ah//2
            yb = ya if lo < hi else by+bh//2
            a["edges"][id(b)] = (direction, (ax+aw if direction == "L" else ax, ya), False, b)
            b["edges"][id(a)] = (OPP[direction], (bx if direction == "L" else bx+bw, yb), False, a)
        else:
            lo, hi = max(ax, bx), min(ax+aw, bx+bw)
            xa = (lo+hi-1)//2 if lo < hi else ax+aw//2
            xb = xa if lo < hi else bx+bw//2
            a["edges"][id(b)] = (direction, (xa, ay+ah if direction == "S" else ay), False, b)
            b["edges"][id(a)] = (OPP[direction], (xb, by if direction == "S" else by+bh), False, a)

    # atalhos de mao unica: da regiao seguinte para a secreta da anterior
    # (so abre pelo outro lado; KY/PO/IW tem secreta no lado da saida)
    for ri in (0, 4, 8):
        reg, nxt = REGIONS[ri], REGIONS[ri+1]
        secret = reg["_secret"]
        # sala da regiao seguinte encostada na fronteira, vizinha da secreta
        cands = [r for r in by_region[ri+1] if shared_border(secret["rect"], r["rect"])]
        if not cands:
            continue
        src = cands[0]
        direction, cells = shared_border(src["rect"], secret["rect"])
        cell = cells[len(cells)//2]
        src["edges"][id(secret)] = (direction, cell, True, secret)
        secret.setdefault("shortcut_from", []).append(src)

    # --- tipos, requisitos, conteudo ---
    for ri, reg in enumerate(REGIONS):
        rr = by_region[ri]
        avail = AVAILABLE[ri]
        later = [p for p in POWERS if p not in avail]
        for r in rr:
            x, y, w, h = r["local"]
            role = r.get("role")
            if role == "boss":   r["tipo"] = "chefe"
            elif role == "arena": r["tipo"] = "arena"
            elif role == "secret": r["tipo"] = "secreta"
            elif role == "lantern": r["tipo"] = "descanso"
            elif role == "shop": r["tipo"] = "loja"
            elif h > w and h >= 3: r["tipo"] = "vertical"
            elif w >= 4 or h == 2 and w >= 3: r["tipo"] = "corredor"
            else: r["tipo"] = "salao"
        # garante >=1 vertical tipada
        if not any(r["tipo"] == "vertical" for r in rr):
            cand = max((r for r in rr if r.get("role") is None),
                       key=lambda r: r["local"][3]-r["local"][2])
            cand["tipo"] = "vertical"
        # requisito da secreta: poder futuro (backtracking) ou atual avancado
        secret = reg["_secret"]
        if ri <= 3:   secret["requisito"] = PULO
        elif ri <= 5: secret["requisito"] = GARRA
        elif ri <= 7: secret["requisito"] = VEU if ri == 6 else GARCA
        elif ri == 8: secret["requisito"] = GARCA
        else:         secret["requisito"] = f"{GARCA} + {VEU}"
        # sala opcional trancada (loot), sem bloquear caminho principal
        opt = [r for r in rr if r.get("role") is None and r["tipo"] in ("salao", "corredor")]
        if opt:
            gated = max(opt, key=center_dist)
            gated["requisito"] = later[0] if later else GARCA
            gated["role"] = "gated"
        # conteudo
        for r in rr:
            parts = []
            role = r.get("role")
            if role == "entry" and ri == 0:
                parts.append("início do jogo; Hotaru apresenta a estrada")
            if role == "boss":
                parts.append(f"chefe {reg['boss']}; recompensa: {reg['reward']}; 5 ouros")
            if role == "arena":
                parts.append(f"mini-chefe: {reg['miniboss']}; recompensa: {PULO} "
                             "(Hotaru ensina após a luta); chave do portão")
            if role == "secret":
                amu = AMULETS[ri] if ri < len(AMULETS) else None
                parts.append("baú" + (f" com amuleto {amu} (efeito na Parte 3)" if amu
                                      else " com fragmento de vida"))
                if r.get("shortcut_from"):
                    parts.append("atalho de mão única vindo da região seguinte "
                                 "(só abre pelo outro lado)")
            if role == "lantern":
                parts.append("lanterna de pedra (descanso/save)")
            if role == "shop":
                parts.append("dojo (técnicas) e cartógrafo da região")
            if role == "gated":
                parts.append("baú com moedas de ouro")
            if r["tipo"] == "vertical":
                parts.append("poço vertical com plataformas")
            if role not in ("boss", "arena", "lantern", "shop", "secret"):
                parts.append(f"inimigos: {reg['enemies']}")
            if reg["prefix"] in SCENERY and role in ("entry", "lantern", "arena"):
                parts.append(SCENERY[reg["prefix"]])
            r["conteudo"] = "; ".join(parts)

    # --- ids por BFS a partir da entrada de cada regiao (secreta por ultimo) ---
    for ri, reg in enumerate(REGIONS):
        rr = by_region[ri]
        order, seen, dq = [], set(), deque([reg["_entry"]])
        while dq:
            r = dq.popleft()
            if id(r) in seen or r["region"] != ri:
                continue
            seen.add(id(r)); order.append(r)
            for _, _, _, dest in sorted(r["edges"].values(), key=lambda e: e[3]["slot"]):
                if dest["region"] == ri and id(dest) not in seen:
                    dq.append(dest)
        for r in rr:  # qualquer resto (secreta pode ficar fora do BFS gated)
            if id(r) not in seen:
                order.append(r)
        # secreta sempre com o maior numero
        order.sort(key=lambda r: r.get("role") == "secret")
        for n, r in enumerate(order, 1):
            r["id"] = f"{reg['prefix']}{n:02d}"
    assert by_region[0][0] is not None
    ky_entry = REGIONS[0]["_entry"]
    assert ky_entry["id"] == "KY01", ky_entry["id"]
    return rooms, by_region

def saidas_str(r):
    out = []
    for direction, cell, one_way, dest in sorted(
            r["edges"].values(), key=lambda e: (e[3]["region"], e[3]["id"])):
        axis = "y" if direction in "LO" else "x"
        off = door_offset(r["rect"], direction, cell)
        s = f"{direction}@{axis}{off}>{dest['id']}"
        if one_way:
            s += " (mão única)"
        out.append(s)
    return "; ".join(out)

def validate(rooms, by_region):
    errs = []
    ids = {r["id"]: r for r in rooms}
    if len(ids) != len(rooms):
        errs.append("ids duplicados")
    for i, a in enumerate(rooms):
        for b in rooms[i+1:]:
            if rects_overlap(a["rect"], b["rect"]):
                errs.append(f"sobreposição {a['id']} x {b['id']}")
    for r in rooms:
        for direction, cell, one_way, dest in r["edges"].values():
            if dest["id"] not in ids:
                errs.append(f"{r['id']} -> destino inexistente")
            if not one_way and id(r) not in dest["edges"]:
                errs.append(f"saída sem volta {r['id']}->{dest['id']}")
            off = door_offset(r["rect"], direction, cell)
            lim = r["rect"][3] if direction in "LO" else r["rect"][2]
            if not (1 <= off <= lim):
                errs.append(f"porta fora da borda {r['id']} {direction}@{off}")
    for ri, reg in enumerate(REGIONS):
        rr = by_region[ri]
        if not (8 <= len(rr) <= 15):
            errs.append(f"{reg['name']}: {len(rr)} salas")
        if not any(r["tipo"] == "vertical" for r in rr):
            errs.append(f"{reg['name']}: sem sala vertical")
        if not any(r["tipo"] == "secreta" for r in rr):
            errs.append(f"{reg['name']}: sem secreta")
        if not any("lanterna de pedra" in r["conteudo"] for r in rr):
            errs.append(f"{reg['name']}: sem lanterna")
        if not any("baú" in r["conteudo"] for r in rr):
            errs.append(f"{reg['name']}: sem baú")
        if reg.get("boss"):
            b = reg["_boss"]
            if b["tipo"] != "chefe" or "recompensa" not in b["conteudo"]:
                errs.append(f"{reg['name']}: chefe sem sala/recompensa")
    # alcançabilidade por etapa da história
    def reachable(powers, max_region):
        start = REGIONS[0]["_entry"]
        seen, dq = {id(start)}, deque([start])
        while dq:
            r = dq.popleft()
            for _, _, _, dest in r["edges"].values():
                if id(dest) in seen or dest["region"] > max_region:
                    continue
                req = [p.strip() for p in dest["requisito"].split("+")] if dest["requisito"] else []
                if all(any(p in pw or pw in p for pw in powers) for p in req):
                    seen.add(id(dest)); dq.append(dest)
        return seen
    for ri, reg in enumerate(REGIONS):
        seen = reachable(AVAILABLE[ri], ri)
        for role in ("entry", "exit", "boss", "arena", "lantern"):
            r = reg.get("_" + role) if role != "arena" else \
                next((x for x in by_region[ri] if x.get("role") == "arena"), None)
            if r is not None and id(r) not in seen:
                errs.append(f"etapa {reg['name']}: {role} {r['id']} inalcançável "
                            f"com poderes {AVAILABLE[ri]}")
    seen_all = reachable(POWERS, len(REGIONS)-1)
    missing = [r["id"] for r in rooms if id(r) not in seen_all]
    if missing:
        errs.append(f"inalcançáveis com todos os poderes: {missing}")
    return errs

def main():
    rooms, by_region = build()
    errs = validate(rooms, by_region)
    if errs:
        print("VALIDAÇÃO FALHOU:")
        for e in errs:
            print(" -", e)
        raise SystemExit(1)

    # CSV
    with open(os.path.join(OUT, "mapa_salas.csv"), "w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow(["id","regiao","nome","x","y","largura","altura","tipo",
                    "saidas","requisito","conteudo"])
        for ri, reg in enumerate(REGIONS):
            for r in sorted(by_region[ri], key=lambda r: r["id"]):
                x, y, wd, ht = r["rect"]
                w.writerow([r["id"], reg["name"], r["name"], x, y, wd, ht,
                            r["tipo"], saidas_str(r), r["requisito"], r["conteudo"]])

    # ASCII
    W, H = 4*RW, 3*RH
    grid = [["."]*W for _ in range(H)]
    marks = [["."]*W for _ in range(H)]
    for ri, reg in enumerate(REGIONS):
        for r in by_region[ri]:
            x, y, wd, ht = r["rect"]
            for yy in range(y, y+ht):
                for xx in range(x, x+wd):
                    grid[yy][xx] = reg["char"]
                    marks[yy][xx] = reg["char"].lower()
            cx, cy = x+wd//2, y+ht//2
            sym = {"boss": "★", "arena": "☆", "secret": "?", "lantern": "†",
                   "shop": "$", "entry": ">", "exit": "<"}.get(r.get("role"))
            if sym:
                marks[cy][cx] = sym
    with open(os.path.join(OUT, "mapa_grade.txt"), "w", encoding="utf-8") as f:
        f.write("Mukuro Yami — grade do mundo (1 caractere = 1 célula = 1 tela 1536x864)\n")
        f.write("x cresce para a direita, y para baixo. Origem (0,0) no canto superior esquerdo.\n\n")
        for row in grid:
            f.write("".join(row) + "\n")
        f.write("\nLegenda (letra = região):\n")
        for reg in REGIONS:
            f.write(f"  {reg['char']} = {reg['name']}"
                    + (f" (chefe: {reg['boss']})" if reg.get("boss") else "") + "\n")
        f.write("  . = vazio (fora do mundo)\n")
        f.write("\nMesma grade com marcadores no centro de cada sala especial:\n")
        f.write("★ chefe · ☆ mini-chefe · ? secreta · † lanterna · $ dojo/cartógrafo · "
                "> entrada da região · < saída para a próxima região\n\n")
        for row in marks:
            f.write("".join(row) + "\n")

    # progressão + segredos
    def rid(reg, role):
        r = reg.get("_"+role)
        return r["id"] if r else "—"
    lines = []
    lines.append("# Mukuro Yami — progressão de poderes e segredos (Blocos 3 e 4)\n")
    lines.append("Mapa: `mapa_salas.csv` + `mapa_grade.txt`. Portas no formato "
                 "`L@y2>KY02`: direção (N/S/L/O), célula da borda (offset 1-based "
                 "ao longo da borda, do canto superior/esquerdo da sala) e destino. "
                 "`(mão única)` marca atalho que só abre pelo outro lado.\n")
    lines.append("## Bloco 3 — Progressão\n")
    lines.append(f"1. **{PULO}** — ganho após o mini-chefe da Casa de chá "
                 f"({next(r['id'] for r in by_region[3] if r.get('role')=='arena')}, "
                 "guardas do feiticeiro; Hotaru ensina). Destrava: a descida para a "
                 "Ponte da névoa, as secretas de Kyoto/Bambuzal/Vila/Casa de chá e "
                 "salas altas opcionais do prólogo.")
    lines.append(f"2. **{ESQUIVA}** — recompensa de Ōiwa em Osaka ({rid(REGIONS[5],'boss')}). "
                 "Destrava: buracos largos em Kobe/Himeji em diante e a sala "
                 "opcional trancada de Osaka.")
    lines.append(f"3. **{GARRA}** *(novo)* — recompensa de Kagerō em Kobe/Himeji "
                 f"({rid(REGIONS[6],'boss')}). Pular de parede em superfícies de "
                 "bambu/pedra. Destrava: secretas de Ponte da névoa e Osaka "
                 "(backtracking), poços verticais altos e o atalho de mão única "
                 "Osaka→secreta da Ponte.")
    lines.append(f"4. **{VEU}** *(novo)* — recompensa de Mukade em Okayama/Onomichi "
                 f"({rid(REGIONS[7],'boss')}). Corta barreiras de maldição roxa. "
                 "Destrava: secreta de Kobe/Himeji, atalhos roxos de Iwakuni/"
                 "Miyajima/Fukuoka e a muralha roxa do castelo.")
    lines.append(f"5. **{GARCA}** *(novo)* — recompensa de Ryūga em Iwakuni "
                 f"({rid(REGIONS[8],'boss')}). Andar sobre a água enquanto houver "
                 "fôlego. Destrava: secreta de Okayama/Onomichi e Iwakuni, o "
                 "torii no mar de Miyajima e o fosso de névoa de Fukuoka.")
    lines.append(f"6. **Libertação de Hotaru** — recompensa final de Yomikage em "
                 f"Fukuoka ({rid(REGIONS[10],'boss')}); fim do jogo.")
    lines.append("\nOrdem das regiões: " + " → ".join(r["name"] for r in REGIONS) + ".")
    lines.append("Atalhos de mão única (só abrem pelo outro lado): Bambuzal→secreta de "
                 "Kyoto, Osaka→secreta da Ponte da névoa e Miyajima→secreta de "
                 "Iwakuni (ver `saidas` no CSV).")
    lines.append("\n## Bloco 4 — Segredos e recompensas\n")
    lines.append("| Sala | Região | Requisito | Recompensa |")
    lines.append("|---|---|---|---|")
    for ri, reg in enumerate(REGIONS):
        s = reg["_secret"]
        amu = AMULETS[ri] if ri < len(AMULETS) else "fragmento de vida"
        lines.append(f"| {s['id']} ({s['name']}) | {reg['name']} | {s['requisito']} | "
                     f"baú: {amu} |")
    lines.append("\nBaús extras: uma sala opcional trancada por região (requisito no CSV, "
                 "conteúdo 'baú com moedas de ouro'), além do baú de cada secreta.")
    lines.append("Amuletos: as secretas guardam os 9 amuletos ainda sem efeito "
                 "(am_magatama, am_wave, am_kitsune, am_bell, am_ema, am_beads, "
                 "am_gourd, am_koi, am_comb) — efeitos definidos na Parte 3; "
                 "Miyajima/Fukuoka guardam fragmentos de vida.")
    lines.append("Lanternas de descanso: uma por região (tipo `descanso` no CSV). "
                 "Dojos/cartógrafos: Vila dos arrozais, Osaka, Kobe/Himeji, "
                 "Iwakuni e Miyajima (tipo `loja`).")
    lines.append("\n## Conferência (script `gerar_mapa.py`)\n")
    lines.append(f"- {len(rooms)} salas, {len(REGIONS)} regiões de 11 salas.")
    lines.append("- Saídas recíprocas (exceto mão única marcada), sem sobreposição, "
                 "portas dentro da borda.")
    lines.append("- Alcançabilidade simulada por etapa da história a partir de KY01; "
                 "todas as salas alcançáveis com todos os poderes.")
    lines.append("- ASCII gerado dos mesmos retângulos do CSV.")
    with open(os.path.join(OUT, "mapa_progressao.md"), "w", encoding="utf-8") as f:
        f.write("\n".join(lines) + "\n")

    # PNG
    try:
        from PIL import Image, ImageDraw
        cell = 26
        img = Image.new("RGB", (W*cell+1, H*cell+21), (14, 15, 17))
        d = ImageDraw.Draw(img)
        palette = [(90,70,140),(60,120,70),(70,110,160),(170,90,60),(110,80,170),
                   (180,140,50),(200,200,210),(150,90,120),(80,140,180),(60,170,160),
                   (130,40,90)]
        for ri, reg in enumerate(REGIONS):
            for r in by_region[ri]:
                x, y, wd, ht = r["rect"]
                col = palette[ri]
                if r.get("role") == "secret":
                    col = tuple(int(c*0.45) for c in col)
                d.rectangle([x*cell, y*cell, (x+wd)*cell-1, (y+ht)*cell-1],
                            fill=col, outline=(20,20,25), width=2)
                sym = {"boss":"B","arena":"A","secret":"?","lantern":"L",
                       "shop":"$","entry":">","exit":"<"}.get(r.get("role"))
                if sym:
                    d.text(((x+wd/2)*cell-4, (y+ht/2)*cell-6), sym, fill=(255,255,255))
            ox, oy = reg["col"]*RW*cell, reg["row"]*RH*cell
            d.rectangle([ox, oy, ox+RW*cell-1, oy+RH*cell-1], outline=(240,240,240), width=3)
            d.text((ox+6, oy+4), reg["name"], fill=(255,255,255))
        d.text((6, H*cell+4), "B chefe  A mini-chefe  ? secreta  L lanterna  $ dojo  "
                              "> entrada  < saida", fill=(220,220,220))
        img.save(os.path.join(OUT, "mapa_rascunho.png"))
    except Exception as e:
        print("PNG nao gerado:", e)

    print(f"OK: {len(rooms)} salas, {len(REGIONS)} regioes, validacao passou")
    for ri, reg in enumerate(REGIONS):
        print(reg["prefix"], reg["name"], "entrada", reg["_entry"]["id"],
              "saida", reg["_exit"]["id"] if reg["_exit"] else "-",
              "secreta", reg["_secret"]["id"], f"({reg['_secret']['requisito']})")

if __name__ == "__main__":
    main()
