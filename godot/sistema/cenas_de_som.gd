extends RefCounted
## Sons de cada momento do jogo, escolhidos pelo Jorge. Gerado por tools/sons_escolhidos.js: não editar aqui.
## cena: [opções]; opção: [camadas]; camada: [[sons sorteados], volume, afinação, atraso em s, corte de agudos em Hz (0 = sem)]

const CENAS := {
	# Golpes da katana
	"kat1": [[[["swMed"], 0.7, 1.0, 0.0, 0.0]], [[["swMed","swSoft"], 0.6, 1.0, 0.0, 0.0], [["kCloth3"], 0.22, 1.3, 0.0, 0.0]], [[["swMed"], 0.5, 1.0, 0.0, 0.0], [["kCloth3"], 0.2, 1.2, 0.0, 0.0], [["impDeep"], 0.22, 1.5, 0.02, 300.0]], [[["swipeFast"], 0.6, 1.05, 0.0, 0.0], [["swSoft"], 0.3, 1.3, 0.0, 0.0]], [[["kSlice2"], 0.16, 1.6, 0.0, 0.0], [["swMed"], 0.6, 1.0, 0.015, 0.0], [["kCloth1"], 0.15, 1.3, 0.0, 0.0]], [[["swSoft"], 0.75, 0.8, 0.0, 0.0], [["swipeFast"], 0.25, 0.8, 0.015, 0.0]]],   # 1º corte do combo
	"kat2": [[[["swHard"], 0.7, 1.0, 0.0, 0.0]], [[["swHard","swMed"], 0.55, 1.06, 0.0, 0.0], [["kCloth1"], 0.2, 1.4, 0.0, 0.0]], [[["swHard"], 0.5, 1.05, 0.0, 0.0], [["kCloth3"], 0.2, 1.3, 0.0, 0.0], [["impDeep"], 0.25, 1.35, 0.02, 300.0]], [[["swipeFast"], 0.65, 0.95, 0.0, 0.0], [["swMed"], 0.25, 1.25, 0.0, 0.0]], [[["kSlice"], 0.16, 1.5, 0.0, 0.0], [["swHard"], 0.55, 1.05, 0.015, 0.0], [["kCloth3"], 0.15, 1.4, 0.0, 0.0]], [[["swSoft"], 0.8, 0.72, 0.0, 0.0], [["swipeFast"], 0.28, 0.75, 0.015, 0.0]]],   # 2º corte do combo
	"kat3": [[[["swHard"], 0.85, 0.88, 0.0, 0.0]], [[["swHard"], 0.7, 0.82, 0.0, 0.0], [["swSoft"], 0.45, 0.75, 0.03, 0.0], [["kCloth3"], 0.3, 0.95, 0.0, 0.0]], [[["swHard"], 0.65, 0.8, 0.0, 0.0], [["kCloth3"], 0.28, 0.9, 0.0, 0.0], [["impDeep"], 0.45, 1.0, 0.04, 260.0]], [[["swipeFast"], 0.5, 0.85, 0.0, 0.0], [["swHard"], 0.7, 0.8, 0.07, 0.0], [["kCloth1"], 0.2, 1.0, 0.0, 0.0]], [[["kSlice"], 0.22, 1.1, 0.0, 0.0], [["swHard"], 0.7, 0.82, 0.025, 0.0], [["drumBig"], 0.22, 1.3, 0.045, 220.0]], [[["swSoft"], 0.95, 0.58, 0.0, 0.0], [["kCloth3"], 0.3, 0.8, 0.0, 0.0], [["impDeep"], 0.3, 0.8, 0.03, 220.0]]],   # 3º corte, o pesado
	"katar": [[[["swMed"], 0.7, 1.0, 0.0, 0.0]], [[["swSoft"], 0.6, 1.15, 0.0, 0.0], [["kCloth1"], 0.28, 1.25, 0.0, 0.0]], [[["swipeFast"], 0.6, 1.15, 0.0, 0.0], [["kCloth3"], 0.15, 1.5, 0.0, 0.0]], [[["swMed"], 0.55, 1.1, 0.0, 0.0], [["kSlice2"], 0.12, 1.8, 0.01, 0.0]]],   # Corte no ar
	"batto": [[[["kDraw","kDraw1","kDraw2"], 0.9, 0.92, 0.0, 0.0]], [[["kDraw1"], 0.7, 1.05, 0.0, 0.0], [["swHard"], 0.75, 0.8, 0.06, 0.0], [["kCloth3"], 0.3, 0.9, 0.06, 0.0]], [[["kDraw2"], 0.65, 1.0, 0.0, 0.0], [["swHard"], 0.7, 0.78, 0.07, 0.0], [["impDeep"], 0.5, 1.0, 0.09, 260.0]], [[["kLatch"], 0.5, 1.2, 0.0, 0.0], [["kDraw1"], 0.5, 1.3, 0.025, 0.0], [["swipeFast"], 0.7, 0.8, 0.07, 0.0]], [[["kDraw"], 0.6, 0.9, 0.0, 0.0], [["swSoft"], 0.9, 0.6, 0.06, 0.0], [["drumBig"], 0.35, 1.1, 0.095, 260.0]]],   # Golpe carregado
	"carga": [[[["kCloth1"], 0.35, 0.8, 0.0, 0.0]], [[["kLatch"], 0.3, 0.9, 0.0, 0.0], [["kBelt"], 0.3, 0.9, 0.04, 0.0]], [[["kBeltH"], 0.4, 0.85, 0.0, 0.0], [["kCloth1"], 0.2, 0.7, 0.06, 0.0]], [[["kLatch"], 0.4, 1.4, 0.0, 0.0], [["kDraw1"], 0.14, 0.7, 0.05, 0.0]]],   # Carregando o golpe
	"mergulho": [[[["impSoft"], 0.9, 0.7, 0.0, 0.0]], [[["impHeavy"], 0.8, 0.85, 0.0, 0.0], [["fStone1"], 0.6, 0.8, 0.015, 0.0], [["impDeep"], 0.5, 1.0, 0.0, 300.0]], [[["slamBig"], 0.6, 1.05, 0.0, 0.0], [["iWoodH0"], 0.25, 0.6, 0.02, 0.0]], [[["iMetH1"], 0.3, 0.7, 0.0, 0.0], [["impHeavy"], 0.75, 0.8, 0.0, 0.0], [["impDeep"], 0.4, 0.9, 0.0, 260.0]]],   # Golpe caindo do céu
	"fim1": [[[["kLatch"], 0.55, 0.9, 0.0, 0.0], [["kCloth3"], 0.3, 1.1, 0.0, 0.0]], [[["kDraw"], 0.6, 0.7, 0.0, 0.0], [["kCloth3"], 0.25, 0.8, 0.0, 0.0]], [[["drumBig"], 0.4, 0.8, 0.0, 400.0], [["kLatch"], 0.4, 1.0, 0.06, 0.0]]],   # Finalizador: preparar
	"fim2": [[[["impMed"], 0.9, 0.7, 0.0, 0.0], [["slamBig"], 0.4, 1.3, 0.0, 0.0]], [[["kSlice"], 0.75, 0.9, 0.0, 0.0], [["iPunch2"], 0.5, 0.8, 0.025, 0.0], [["impDeep"], 0.6, 0.9, 0.03, 300.0]], [[["kSlice2"], 0.8, 1.0, 0.0, 0.0], [["swHard"], 0.5, 0.7, 0.0, 0.0]], [[["kSlice"], 0.6, 0.9, 0.0, 0.0], [["drumBig"], 0.7, 0.9, 0.025, 0.0], [["iSoftH0"], 0.5, 0.8, 0.02, 0.0]]],   # Finalizador: o golpe
	"contra": [[[["swipeFast"], 0.5, 1.0, 0.0, 0.0], [["kLatch"], 0.5, 1.2, 0.0, 0.0]], [[["kDraw2"], 0.4, 1.4, 0.0, 0.0], [["swHard"], 0.6, 1.0, 0.04, 0.0]], [[["swipeFast"], 0.7, 1.3, 0.0, 0.0], [["kSlice2"], 0.3, 1.4, 0.03, 0.0], [["impMed"], 0.35, 1.2, 0.045, 0.0]]],   # Contra-golpe
	# Acertos e defesa
	"ac_carne": [[[["kSlice","kSlice2"], 0.5, 1.15, 0.0, 0.0], [["impSoft"], 0.72, 1.0, 0.0, 0.0]], [[["kSlice"], 0.55, 1.05, 0.0, 0.0], [["iSoftM1"], 0.6, 0.9, 0.01, 0.0], [["iPunch3"], 0.3, 1.1, 0.01, 0.0]], [[["kChop"], 0.6, 1.0, 0.0, 0.0], [["impHeavy"], 0.5, 1.05, 0.0, 0.0], [["iSoftM0"], 0.4, 0.9, 0.0, 0.0]], [[["kSlice2"], 0.5, 1.1, 0.0, 0.0], [["iPunch1"], 0.45, 1.0, 0.008, 0.0], [["impDeep"], 0.3, 1.3, 0.015, 300.0]], [[["kChop"], 0.55, 1.25, 0.0, 0.0], [["iSoftM2"], 0.6, 1.0, 0.0, 0.0]]],   # Corte acertando
	"ac_pesado": [[[["kSlice","kSlice2"], 0.5, 1.15, 0.0, 0.0], [["impSoft"], 0.85, 1.0, 0.0, 0.0]], [[["kSlice"], 0.6, 0.9, 0.0, 0.0], [["iPunch2"], 0.6, 0.85, 0.01, 0.0], [["impDeep"], 0.55, 1.0, 0.015, 300.0]], [[["kChop"], 0.7, 0.8, 0.0, 0.0], [["iWoodH1"], 0.3, 1.3, 0.01, 0.0], [["iSoftH0"], 0.6, 0.85, 0.0, 0.0]], [[["kSlice2"], 0.6, 0.9, 0.0, 0.0], [["impHeavy"], 0.7, 0.9, 0.0, 0.0], [["drumBig"], 0.35, 1.2, 0.015, 260.0]]],   # Golpe pesado acertando
	"ac_arma": [[[["kSlice","kSlice2"], 0.5, 1.15, 0.0, 0.0], [["impSoft"], 0.72, 1.0, 0.0, 0.0]], [[["iPlate0","iPlate1","iPlate2"], 0.5, 1.0, 0.0, 0.0], [["impMed"], 0.5, 1.0, 0.0, 0.0]], [[["iMetM0","iMetM3"], 0.55, 1.0, 0.0, 0.0], [["iSoftM1"], 0.4, 0.9, 0.0, 0.0]], [[["clash6"], 0.3, 0.9, 0.0, 4000.0], [["iPlate1"], 0.4, 1.1, 0.01, 0.0]]],   # Acertar armadura
	"ac_mad": [[[["iWoodM0","iWoodM1","iWoodM2"], 0.65, 1.0, 0.0, 0.0], [["kChop"], 0.3, 1.1, 0.0, 0.0]], [[["iWoodH0","iWoodH1"], 0.65, 0.95, 0.0, 0.0], [["impWood"], 0.4, 0.9, 0.0, 0.0]], [[["kChop"], 0.7, 0.9, 0.0, 0.0], [["impWood"], 0.5, 1.0, 0.008, 0.0]]],   # Acertar madeira
	"aparar": [[[["clash1"], 0.55, 1.0, 0.0, 5000.0], [["iMetH1"], 0.4, 0.9, 0.0, 0.0]], [[["clash10"], 0.5, 0.95, 0.0, 5000.0], [["impHeavy"], 0.5, 1.1, 0.0, 0.0], [["iMetM0"], 0.35, 1.0, 0.0, 0.0]], [[["iMetH2"], 0.6, 1.0, 0.0, 0.0], [["iBell1"], 0.3, 1.6, 0.0, 0.0]], [[["metalBig"], 0.5, 1.15, 0.0, 0.0], [["iMetM3"], 0.5, 0.85, 0.0, 0.0]]],   # Aparar na hora certa
	"rebate": [[[["iMetH0","iMetH1","iMetH2"], 0.6, 1.0, 0.0, 0.0]], [[["impWood"], 0.45, 1.3, 0.0, 0.0], [["iMetM4"], 0.5, 1.2, 0.0, 0.0]], [[["iMetH0"], 0.5, 1.2, 0.0, 0.0], [["swipeFast"], 0.35, 1.4, 0.0, 0.0]]],   # Rebater flecha ou orbe
	"flechac": [[[["impSoft"], 0.3, 1.4, 0.0, 0.0]], [[["iWoodM0","iWoodM2"], 0.4, 1.3, 0.0, 0.0], [["woodTouch"], 0.4, 0.8, 0.0, 0.0]], [[["woodTouch"], 0.6, 0.9, 0.0, 0.0], [["impLight"], 0.35, 1.2, 0.0, 0.0]]],   # Flecha cravando
	# Outras armas
	"w_kanabo": [[[["swSoft"], 0.8, 0.7, 0.0, 0.0]], [[["swSoft"], 0.9, 0.55, 0.0, 0.0], [["kCloth3"], 0.3, 0.8, 0.02, 0.0]], [[["swHard"], 0.6, 0.6, 0.0, 0.0], [["impDeep"], 0.35, 0.8, 0.02, 220.0]]],   # Kanabō no ar
	"wa_kanabo": [[[["iWoodH0"], 0.75, 0.8, 0.0, 0.0], [["impHeavy"], 0.7, 0.9, 0.0, 0.0]], [[["iPunch0"], 0.7, 0.75, 0.0, 0.0], [["iWoodH1"], 0.5, 0.7, 0.0, 0.0], [["impDeep"], 0.6, 0.8, 0.0, 300.0]], [[["iWoodH0"], 0.7, 0.7, 0.0, 0.0], [["kChop"], 0.4, 0.7, 0.012, 0.0], [["iSoftH1"], 0.6, 0.8, 0.0, 0.0]]],   # Kanabō acertando
	"w_yari": [[[["zipMed"], 0.6, 1.1, 0.0, 0.0]]],   # Yari no ar
	"wa_yari": [[[["kSlice2"], 0.45, 1.35, 0.0, 0.0], [["impMed"], 0.6, 1.0, 0.0, 0.0]]],   # Yari acertando
	"w_kusa": [[[["kCoins"], 0.45, 0.75, 0.0, 0.0], [["swipeFast"], 0.5, 1.0, 0.0, 0.0]], [[["kBelt"], 0.5, 1.0, 0.0, 0.0], [["iMetM4"], 0.25, 1.4, 0.06, 0.0], [["zipIn"], 0.4, 1.0, 0.0, 0.0]], [[["kCoins"], 0.5, 0.55, 0.0, 0.0], [["swSoft"], 0.5, 0.9, 0.0, 0.0], [["iMetM2"], 0.25, 1.1, 0.09, 0.0]]],   # Kusarigama no ar
	"wa_kusa": [[[["iMetM0"], 0.55, 1.0, 0.0, 0.0], [["kSlice"], 0.4, 1.2, 0.0, 0.0]], [[["iMetM3"], 0.5, 1.0, 0.0, 0.0], [["iSoftM1"], 0.6, 1.0, 0.01, 0.0], [["kCoins"], 0.2, 0.8, 0.03, 0.0]], [[["kSlice"], 0.6, 1.3, 0.0, 0.0], [["iMetM1"], 0.35, 1.0, 0.0, 0.0]]],   # Kusarigama acertando
	"w_nodachi": [[[["swHard"], 0.8, 0.78, 0.0, 0.0]], [[["swSoft"], 0.8, 0.6, 0.0, 0.0], [["swHard"], 0.5, 0.65, 0.04, 0.0], [["kCloth3"], 0.25, 0.8, 0.0, 0.0]], [[["swHard"], 0.7, 0.6, 0.0, 0.0], [["swipeFast"], 0.4, 0.6, 0.06, 0.0], [["impDeep"], 0.3, 0.7, 0.03, 220.0]]],   # Nodachi no ar
	"wa_nodachi": [[[["kSlice2"], 0.55, 0.85, 0.0, 0.0], [["impHeavy"], 0.65, 1.0, 0.0, 0.0]], [[["kSlice"], 0.65, 0.75, 0.0, 0.0], [["iPunch4"], 0.55, 0.8, 0.012, 0.0], [["impDeep"], 0.55, 0.8, 0.015, 300.0]], [[["kChop"], 0.6, 0.65, 0.0, 0.0], [["kSlice2"], 0.5, 0.8, 0.0, 0.0], [["iSoftH2"], 0.5, 0.8, 0.0, 0.0]]],   # Nodachi acertando
	"w_nagi": [[[["swipeFast"], 0.6, 0.85, 0.0, 0.0], [["swSoft"], 0.5, 0.9, 0.0, 0.0]], [[["swSoft"], 0.6, 0.9, 0.0, 0.0], [["swMed"], 0.5, 0.95, 0.08, 0.0]], [[["swHard"], 0.6, 0.9, 0.0, 0.0], [["kCloth1"], 0.3, 1.0, 0.0, 0.0]]],   # Naginata no ar
	"wa_nagi": [[[["kSlice"], 0.5, 1.05, 0.0, 0.0], [["impMed"], 0.6, 1.0, 0.0, 0.0]], [[["kSlice2"], 0.6, 0.95, 0.0, 0.0], [["iSoftM1"], 0.5, 0.9, 0.015, 0.0]], [[["kSlice"], 0.5, 1.0, 0.0, 0.0], [["iWoodM2"], 0.4, 1.0, 0.015, 0.0]]],   # Naginata acertando
	"w_tessen": [[[["kFlip"], 0.55, 1.2, 0.0, 0.0], [["swipeFast"], 0.45, 1.3, 0.0, 0.0]], [[["kFlip"], 0.65, 1.4, 0.0, 0.0], [["kLatch"], 0.3, 1.6, 0.03, 0.0]], [[["swipeFast"], 0.5, 1.4, 0.0, 0.0], [["iMetM2"], 0.2, 1.6, 0.02, 0.0]]],   # Tessen no ar
	"wa_tessen": [[[["iMetM1"], 0.6, 1.1, 0.0, 0.0], [["impLight"], 0.6, 1.0, 0.0, 0.0]], [[["iPlate2"], 0.4, 1.4, 0.0, 0.0], [["iSoftM0"], 0.5, 1.1, 0.0, 0.0]], [[["iMetM4"], 0.55, 1.1, 0.0, 0.0], [["impMed"], 0.4, 1.2, 0.0, 0.0]]],   # Tessen acertando
	"w_tanto": [[[["swipeFast"], 0.55, 1.3, 0.0, 0.0]], [[["swipeFast"], 0.45, 1.4, 0.0, 0.0], [["swMed"], 0.35, 1.5, 0.055, 0.0]], [[["swSoft"], 0.55, 1.6, 0.0, 0.0], [["kCloth3"], 0.12, 1.7, 0.0, 0.0]]],   # Tantō no ar
	"wa_tanto": [[[["kChop"], 0.55, 1.25, 0.0, 0.0], [["impLight"], 0.6, 1.0, 0.0, 0.0]], [[["kChop"], 0.5, 1.6, 0.0, 0.0], [["iSoftM2"], 0.5, 1.2, 0.0, 0.0]], [[["kSlice2"], 0.45, 1.6, 0.0, 0.0], [["iSoftM0"], 0.4, 1.2, 0.0, 0.0]]],   # Tantō acertando
	"w_yumi": [[[["zipIn"], 0.7, 1.0, 0.0, 0.0]], [[["woodTouch"], 0.6, 0.7, 0.0, 0.0], [["zipIn"], 0.55, 1.1, 0.01, 0.0]]],   # Yumi: disparar
	"wa_yumi": [[[["iSoftM1"], 0.7, 1.1, 0.0, 0.0], [["woodTouch"], 0.45, 0.9, 0.0, 0.0], [["impLight"], 0.5, 1.0, 0.0, 0.0]], [[["kChop"], 0.5, 1.4, 0.0, 0.0], [["impLight"], 0.5, 1.0, 0.0, 0.0]]],   # Yumi: flecha acertando
	"w_kekkai": [[[["swMed"], 0.6, 0.85, 0.0, 0.0], [["kCloth1"], 0.35, 1.0, 0.0, 0.0]], [[["swSoft"], 0.7, 0.8, 0.0, 1800.0], [["kCloth3"], 0.4, 0.9, 0.0, 0.0]], [[["kCloth1"], 0.5, 0.8, 0.0, 0.0], [["swSoft"], 0.5, 0.7, 0.0, 0.0]]],   # Kekkai no ar
	"wa_kekkai": [[[["iSoftH0"], 0.6, 1.0, 0.0, 0.0], [["impMed"], 0.6, 0.9, 0.0, 0.0]], [[["iPunch3"], 0.6, 0.8, 0.0, 1500.0], [["kCloth3"], 0.3, 0.9, 0.0, 0.0]], [[["iSoftH2"], 0.65, 0.8, 0.0, 0.0], [["impDeep"], 0.4, 1.0, 0.0, 300.0]]],   # Kekkai acertando
	"troca": [[[["kCloth3"], 0.35, 0.9, 0.0, 0.0]], [[["kBelt"], 0.4, 1.1, 0.0, 0.0], [["kLatch"], 0.35, 1.0, 0.18, 0.0]], [[["kDraw"], 0.35, 1.3, 0.0, 0.0], [["kLatch"], 0.35, 1.1, 0.16, 0.0]]],   # Trocar de arma
	# Movimento do Mukuro
	"pulo": [[[["jump"], 0.35, 1.0, 0.0, 0.0]], [[["kCloth3"], 0.35, 1.2, 0.0, 0.0]], [[["fStone1"], 0.5, 1.0, 0.0, 0.0], [["kCloth1"], 0.25, 1.3, 0.015, 0.0]], [[["iGenL0"], 0.4, 0.9, 0.0, 0.0], [["kCloth3"], 0.25, 1.3, 0.0, 0.0]]],   # Pular
	"pulo2": [[[["jump"], 0.35, 1.0, 0.0, 0.0], [["iBell1"], 0.12, 1.0, 0.0, 0.0]]],   # Pulo duplo
	"pouso": [[[["land"], 0.38, 1.0, 0.0, 0.0]], [[["fStone2"], 0.6, 0.9, 0.0, 0.0], [["kCloth3"], 0.15, 1.2, 0.0, 0.0]], [[["iSoftM2"], 0.4, 0.8, 0.0, 0.0], [["kCloth1"], 0.15, 1.2, 0.0, 0.0]]],   # Pouso leve
	"pousof": [[[["land"], 0.58, 0.92, 0.0, 0.0], [["impSoft"], 0.25, 0.8, 0.0, 0.0]], [[["iSoftH1"], 0.5, 0.8, 0.0, 0.0], [["fStone3"], 0.6, 0.7, 0.0, 0.0], [["kCloth3"], 0.25, 0.9, 0.0, 0.0]], [[["impDeep"], 0.5, 1.1, 0.0, 400.0], [["land"], 0.4, 0.9, 0.0, 0.0]]],   # Pouso forte
	"p_pedra": [[[["fStone0","fStone1","fStone2","fStone3","fStone4"], 0.6, 1.0, 0.0, 0.0]], [[["fStone0","fStone1","fStone2","fStone3","fStone4"], 0.7, 0.8, 0.0, 0.0]], [[["fStone0","fStone1","fStone2","fStone3","fStone4"], 0.5, 1.0, 0.0, 0.0], [["kCloth3"], 0.1, 1.4, 0.02, 0.0]]],   # Passos na pedra
	"p_mad": [[[["fStone0","fStone1","fStone2","fStone3","fStone4"], 0.6, 1.0, 0.0, 0.0]], [[["fWood0","fWood1","fWood2","fWood3","fWood4"], 0.55, 1.0, 0.0, 0.0]], [[["fWood0","fWood1","fWood2","fWood3","fWood4"], 0.6, 0.8, 0.0, 0.0]], [[["kStep0","kStep2","kStep5","kStep6"], 0.5, 1.0, 0.0, 0.0]]],   # Passos na madeira
	"p_mato": [[[["fStone0","fStone1","fStone2","fStone3","fStone4"], 0.6, 1.0, 0.0, 0.0]], [[["fGrass0","fGrass1","fGrass2","fGrass3","fGrass4"], 0.5, 1.0, 0.0, 0.0]], [[["fGrass0","fGrass1","fGrass2","fGrass3","fGrass4"], 0.55, 0.8, 0.0, 0.0]], [[["iGenL0","iGenL1","iGenL2"], 0.4, 0.7, 0.0, 0.0]]],   # Passos na terra e no mato
	"esq": [[[["kCloth3"], 0.4, 1.0, 0.0, 0.0], [["fGrass2"], 0.3, 1.2, 0.06, 0.0]]],   # Esquiva
	"parede": [[[["kCloth3"], 0.4, 1.2, 0.0, 0.0], [["swipeFast"], 0.3, 0.9, 0.0, 0.0]], [[["iWoodM1"], 0.35, 1.2, 0.0, 0.0], [["kCloth3"], 0.3, 1.2, 0.0, 0.0]], [[["fStone4"], 0.7, 0.8, 0.0, 0.0], [["kCloth1"], 0.25, 1.3, 0.02, 0.0]]],   # Pular da parede
	"apanha": [[[["iPunch0","iPunch1","iPunch3"], 0.6, 0.9, 0.0, 0.0], [["impDeep"], 0.35, 1.1, 0.0, 300.0]], [[["kSlice2"], 0.35, 1.1, 0.0, 0.0], [["iSoftH0"], 0.6, 0.9, 0.0, 0.0]]],   # Levar dano
	"agarrado": [[[["iSoftM0","iSoftM1","iSoftM2"], 0.75, 1.0, 0.0, 0.0]], [[["kBelt"], 0.5, 0.8, 0.0, 0.0], [["iSoftM1"], 0.5, 0.8, 0.0, 0.0]]],   # Ser agarrado
	"morre": [[[["iBell1"], 0.6, 1.0, 0.0, 0.0]], [[["iSoftH1"], 0.6, 0.7, 0.0, 0.0], [["kCloth1"], 0.4, 0.7, 0.06, 0.0], [["iBell0"], 0.4, 0.6, 0.35, 0.0]]],   # Mukuro morre
	"onigiri": [[[["kCloth3"], 0.3, 1.3, 0.0, 0.0], [["impLight"], 0.2, 1.4, 0.22, 0.0]]],   # Comer onigiri
	"cura": [[[["impSoft"], 0.35, 1.5, 0.0, 0.0]]],   # Vida recuperada
	"agacha": [],   # Agachar
	# Hotaru e especial
	"chama": [[[["impSoft"], 0.5, 0.75, 0.0, 0.0]]],   # Acender uma chama
	"transf": [[[["drumBig"], 0.6, 0.8, 0.0, 0.0], [["iBell0"], 0.4, 0.5, 0.04, 0.0]]],   # Chamar a Hotaru gigante
	"garra": [[[["kSlice"], 0.6, 0.6, 0.0, 0.0], [["slamBig"], 0.6, 0.9, 0.03, 0.0]]],   # Garrada da Hotaru
	"ho_dor": [[[["impSoft"], 0.45, 1.6, 0.0, 0.0]], [[["iBell1"], 0.3, 1.8, 0.0, 2500.0], [["iSoftM2"], 0.3, 1.3, 0.0, 0.0]], [[["iGenL2"], 0.4, 1.3, 0.0, 0.0], [["iBell1"], 0.15, 2.0, 0.0, 0.0]]],   # Hotaru atingida
	"ho_prot": [[[["iBell1"], 0.6, 1.0, 0.0, 0.0]], [[["iBell1"], 0.45, 1.1, 0.0, 0.0], [["iMetH1"], 0.25, 1.2, 0.0, 0.0]], [[["iBell0"], 0.5, 0.75, 0.0, 0.0]]],   # Escudo da Hotaru
	# Inimigos e chefes
	"en_aviso": [[[["kCloth1"], 0.3, 1.3, 0.0, 0.0]], [[["kLatch"], 0.35, 1.3, 0.0, 0.0], [["kDraw1"], 0.18, 1.4, 0.03, 0.0]], [[["kBelt"], 0.35, 1.1, 0.0, 0.0]]],   # Inimigo prepara o golpe
	"en_golpe": [[[["swMed"], 0.5, 1.05, 0.0, 0.0]], [[["swSoft"], 0.5, 1.0, 0.0, 0.0], [["kCloth3"], 0.2, 1.1, 0.0, 0.0]], [[["swHard"], 0.45, 1.1, 0.0, 0.0], [["kSlice2"], 0.1, 1.7, 0.0, 0.0]]],   # Golpe do inimigo
	"en_forte": [[[["slamBig"], 0.5, 1.2, 0.0, 0.0]], [[["slamBig"], 0.5, 0.85, 0.0, 0.0], [["fStone2"], 0.5, 0.6, 0.04, 0.0]]],   # Golpe pesado no chão
	"en_invest": [[[["swipeFast"], 0.5, 0.8, 0.0, 0.0]], [[["kCloth3"], 0.4, 1.0, 0.0, 0.0], [["fStone0"], 0.5, 0.8, 0.0, 0.0], [["fStone3"], 0.5, 0.8, 0.11, 0.0]], [[["swSoft"], 0.5, 0.7, 0.0, 0.0]]],   # Investida
	"en_arco": [[[["kCloth1"], 0.35, 0.8, 0.0, 0.0]], [[["kCreak"], 0.4, 1.2, 0.0, 0.0]], [[["kBeltH"], 0.3, 0.9, 0.0, 0.0], [["kCreak"], 0.25, 1.4, 0.1, 0.0]]],   # Arqueiro puxa a corda
	"en_flecha": [[[["woodTouch"], 0.5, 0.8, 0.0, 0.0], [["zipIn"], 0.5, 1.2, 0.01, 0.0]], [[["zipMed"], 0.5, 1.3, 0.0, 0.0]]],   # Arqueiro dispara
	"en_shuri": [[[["swipeFast"], 0.45, 1.4, 0.0, 0.0]], [[["swipeFast"], 0.4, 1.5, 0.0, 0.0], [["iMetM4"], 0.15, 1.8, 0.0, 0.0]], [[["zipIn"], 0.45, 1.6, 0.0, 0.0]]],   # Shuriken
	"en_cai": [[[["iSoftH1"], 0.55, 0.8, 0.0, 0.0], [["kCloth1"], 0.35, 0.8, 0.06, 0.0]]],   # Inimigo morre
	"en_embosc": [[[["kCloth3"], 0.7, 0.8, 0.0, 0.0]], [[["fGrass1"], 0.5, 1.0, 0.0, 0.0], [["kCloth3"], 0.5, 0.9, 0.04, 0.0]], [[["drumBig"], 0.4, 1.2, 0.0, 0.0], [["kCloth3"], 0.5, 0.9, 0.0, 0.0]]],   # Emboscada
	"lutaini": [[[["kCloth3"], 0.7, 0.8, 0.0, 0.0], [["impSoft"], 0.5, 1.0, 0.0, 0.0]], [[["drumBig"], 0.7, 1.0, 0.0, 0.0]], [[["kCreak"], 0.4, 0.7, 0.0, 0.0], [["impDeep"], 0.5, 0.9, 0.2, 0.0], [["drumBig"], 0.5, 0.9, 0.26, 0.0]]],   # Começo de uma luta fechada
	"lutafim": [[[["iBell1"], 0.6, 1.0, 0.0, 0.0]], [[["iBell0"], 0.6, 0.52, 0.0, 0.0], [["drumBig"], 0.3, 0.8, 0.0, 0.0]], [[["iBell1"], 0.4, 1.0, 0.0, 0.0], [["iBell0"], 0.4, 0.8, 0.26, 0.0]]],   # Fim de uma luta fechada
	"ch_dash": [[[["swSoft"], 0.8, 0.55, 0.0, 0.0], [["swipeFast"], 0.3, 0.7, 0.02, 0.0]]],   # Chefe avança
	"ch_onda": [[[["slamBig"], 0.6, 0.8, 0.0, 0.0], [["fStone1"], 0.5, 0.6, 0.06, 0.0], [["fStone4"], 0.5, 0.6, 0.13, 0.0]]],   # Onda pelo chão
	"ch_some": [[[["iBell0"], 0.25, 0.45, 0.0, 0.0], [["swSoft"], 0.4, 0.5, 0.0, 0.0]]],   # Desaparecer em sombra
	"ch_orbe": [[[["swipeFast"], 0.4, 0.6, 0.0, 0.0]], [[["iBell0"], 0.3, 0.6, 0.0, 0.0], [["swSoft"], 0.4, 0.7, 0.0, 0.0]], [[["metalBig"], 0.3, 0.6, 0.0, 0.0]]],   # Lançar orbe
	"ch_raio": [[[["kChop"], 0.6, 1.4, 0.0, 0.0], [["slamBig"], 0.6, 0.7, 0.03, 0.0]]],   # Raio
	# Objetos e cenário
	"bau": [[[["kCreak"], 0.6, 1.0, 0.0, 0.0], [["iBell1"], 0.45, 1.0, 0.0, 0.0]], [[["kLatch"], 0.5, 1.0, 0.0, 0.0], [["kCreak"], 0.5, 1.0, 0.12, 0.0], [["iBell1"], 0.3, 1.1, 0.38, 0.0]], [[["kDoor"], 0.5, 1.1, 0.0, 0.0], [["kLatch"], 0.4, 0.9, 0.0, 0.0]]],   # Abrir baú
	"alav": [[[["kLatch"], 0.7, 1.0, 0.0, 0.0], [["impWood"], 0.6, 0.7, 0.0, 0.0]], [[["kCreak"], 0.5, 0.8, 0.0, 0.0], [["iWoodH0"], 0.6, 0.8, 0.2, 0.0]]],   # Alavanca
	"portao": [[[["kCreak"], 0.6, 0.55, 0.0, 0.0], [["kDoor"], 0.4, 0.6, 0.25, 0.0], [["impDeep"], 0.6, 0.8, 0.65, 0.0]]],   # Portão abrindo
	"porta": [[[["kFlip"], 0.4, 0.6, 0.0, 0.0], [["woodTouch"], 0.5, 0.8, 0.26, 0.0]]],   # Porta de casa
	"tabua1": [[[["kCreak"], 0.55, 0.9, 0.0, 0.0]]],   # Tábua estalando
	"tabua2": [[[["kChop"], 0.7, 0.7, 0.0, 0.0], [["iWoodM0"], 0.5, 0.9, 0.05, 0.0], [["fWood2"], 0.4, 0.8, 0.22, 0.0], [["fWood4"], 0.3, 0.9, 0.32, 0.0]]],   # Tábua quebrando
	"barril": [[[["barril_quebra_0","barril_quebra_1","barril_quebra_2"], 0.55, 1.0, 0.0, 0.0]]],   # Barril quebrando
	"bambu": [[[["iWoodM1"], 0.6, 1.4, 0.0, 0.0], [["kChop"], 0.5, 1.3, 0.0, 0.0], [["kSlice","kSlice2"], 0.5, 1.15, 0.0, 0.0]]],   # Bambu cortado
	"paredeq": [[[["slamBig"], 0.5, 0.9, 0.0, 0.0], [["fStone0"], 0.6, 0.6, 0.08, 0.0], [["fStone2"], 0.6, 0.6, 0.16, 0.0], [["fStone4"], 0.5, 0.6, 0.26, 0.0]]],   # Parede secreta quebrando
	"moedac": [[[["coin1"], 0.3, 1.0, 0.0, 0.0]]],   # Moeda caindo
	"moeda": [[[["coin1"], 0.5, 1.0, 0.0, 0.0]]],   # Pegar moeda
	"flechap": [[[["kCloth3"], 0.4, 1.5, 0.0, 0.0]], [[["woodTouch"], 0.5, 1.2, 0.0, 0.0]], [[["woodTouch"], 0.4, 1.0, 0.0, 0.0], [["kBeltH"], 0.25, 1.3, 0.04, 0.0]]],   # Pegar flecha
	"descanso": [[[["iBell0"], 0.5, 1.0, 0.0, 0.0]], [[["iBell0"], 0.4, 0.85, 0.0, 0.0], [["kCloth1"], 0.3, 0.9, 0.12, 0.0]], [[["iBell0"], 0.5, 0.55, 0.0, 0.0], [["iBell1"], 0.15, 1.0, 0.2, 0.0]]],   # Descansar na lanterna
	"rezar": [[[["impWood"], 0.5, 0.8, 0.0, 0.0], [["impWood"], 0.5, 0.8, 0.35, 0.0], [["iBell0"], 0.3, 0.8, 0.7, 0.0]]],   # Rezar para o Jizō
	"buda": [[[["impDeep"], 0.8, 0.6, 0.0, 0.0], [["iBell1"], 0.65, 0.8, 0.4, 0.0]]],   # Bênção do Buda
	"veu": [[[["kSlice"], 0.7, 1.2, 0.0, 0.0]]],   # Véu roxo rasgando
	"amuleto": [[[["iBell1"], 0.6, 1.0, 0.0, 0.0], [["kLatch"], 0.45, 0.9, 0.0, 0.0]]],   # Ganhar amuleto ou fragmento
	"ferreiro": [[[["iMetH0","iMetH1","iMetH2"], 0.6, 1.0, 0.0, 0.0]]],   # Ferreiro afia a lâmina
	# Água
	"ag_cai": [[[["agua_cai_0","agua_cai_1"], 0.6, 1.0, 0.0, 0.0]]],   # Cair na água
	"ag_af": [[[["agua_afunda_0"], 0.5, 1.0, 0.0, 0.0]]],   # Afundar
	"ag_passo": [[[["agua_passo_0","agua_passo_1","agua_passo_2","agua_passo_3","agua_passo_4"], 0.3, 1.0, 0.0, 0.0]]],   # Correr sobre a água
	# Menus
	"ui_move": [[[["kCloth1"], 0.2, 1.4, 0.0, 0.0]], [[["kClick"], 0.2, 1.3, 0.0, 0.0]], [[["woodTouch"], 0.25, 1.3, 0.0, 0.0]], [[["kFlip"], 0.2, 1.5, 0.0, 0.0]]],   # Mover a seleção
	"ui_abre": [[[["kFlip"], 0.45, 0.9, 0.0, 0.0], [["kCloth3"], 0.15, 1.2, 0.0, 0.0]]],   # Abrir bolsa, mapa ou pausa
	"ui_fecha": [[[["kCloth3"], 0.3, 1.0, 0.0, 0.0]], [[["kFlip"], 0.4, 1.1, 0.0, 0.0], [["impLight"], 0.2, 1.0, 0.12, 0.0]], [[["woodTouch"], 0.4, 0.9, 0.0, 0.0]]],   # Fechar
	"ui_ok": [[[["iWoodM0"], 0.4, 0.8, 0.0, 0.0], [["impLight"], 0.4, 0.8, 0.0, 0.0]]],   # Confirmar ou equipar
	"ui_nao": [[[["woodTouch"], 0.5, 0.7, 0.0, 0.0], [["woodTouch"], 0.5, 0.6, 0.11, 0.0]]],   # Não pode
	"ui_compra": [[[["coin3"], 0.5, 1.0, 0.0, 0.0], [["coin1"], 0.3, 1.0, 0.09, 0.0]]],   # Comprar
	"ui_vira": [[[["kFlip"], 0.35, 1.4, 0.0, 0.0]]],   # Virar página ou trocar aba
	"ui_fala": [[[["kFlip"], 0.15, 1.7, 0.0, 0.0]]],   # Passar a fala
}
