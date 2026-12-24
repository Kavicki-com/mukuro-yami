extends SceneTree
## Miyajima: fundos do torii, dos corredores, do píer e do bosque. Rodar depois do recortar_regiao.gd.
func _init():
	for f in [["dbg_miyajima-torii", "mi_torii", 0.9], ["dbg_miyajima-corredores", "mi_corredores", 0.75], ["dbg_miyajima-arena", "mi_palco", 0.85], ["cena_miyajima", "mi_bosque", 0.72]]:
		var c := Image.load_from_file("game/assets/%s.webp" % f[0]); c.convert(Image.FORMAT_RGB8)
		if f[1] == "mi_bosque": c = c.get_region(Rect2i(1408, 0, 2048, 1152)); c.resize(1536, 864, Image.INTERPOLATE_LANCZOS)
		c.adjust_bcs(f[2], 1.0, 0.92); c.save_webp("godot/assets/cenario/%s.webp" % f[1], false)
	quit()
