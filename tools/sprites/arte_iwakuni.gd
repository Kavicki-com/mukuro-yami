extends SceneTree
## Iwakuni: fundos do rio com as pontes Kintai. Rodar depois do recortar_regiao.gd.
func _init():
	for f in [["rg_iwakuni", "iw_fundo", 1.05], ["dmid_iwakuni-ponte", "iw_pontes", 0.85]]:
		var c := Image.load_from_file("game/assets/%s.webp" % f[0]); c.convert(Image.FORMAT_RGB8); c.adjust_bcs(f[2], 1.0, 0.92); c.save_webp("godot/assets/cenario/%s.webp" % f[1], false)
	quit()
