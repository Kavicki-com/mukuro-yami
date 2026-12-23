extends SceneTree
## Onomichi: fundos da cidade na encosta, dos becos e do jardim. Rodar depois do recortar_regiao.gd.
func _init():
	for f in [["dbg_onomichi-templo", "on_fundo", 0.95], ["rg_onomichi", "on_becos", 0.95], ["dbg_okayama-jardim", "on_jardim", 0.8]]:
		var c := Image.load_from_file("game/assets/%s.webp" % f[0]); c.convert(Image.FORMAT_RGB8); c.adjust_bcs(f[2], 1.0, 0.92); c.save_webp("godot/assets/cenario/%s.webp" % f[1], false)
	quit()
