extends SceneTree
## Encolhe pela metade o desenho dos blocos de parede (2 x 2 cópias na mesma folha) e escurece um pouco.
## Rodar só uma vez: se a folha já está reduzida, não faz nada.
func _init() -> void:
	for n: String in ["vi_madeira", "ch_parede", "ko_parede", "fu_parede"]:
		var f := ProjectSettings.globalize_path("res://assets/pecas/%s.png" % n)
		var a := Image.load_from_file(f); a.convert(Image.FORMAT_RGBA8)
		var w := a.get_width(); var h := a.get_height()
		if a.get_region(Rect2i(0, 0, w / 2, h / 2)).get_data() == a.get_region(Rect2i(w / 2, h / 2, w / 2, h / 2)).get_data():
			print(n, " já reduzida"); continue
		a.resize(w / 2, h / 2, Image.INTERPOLATE_LANCZOS)
		a.adjust_bcs(0.88 if n != "fu_parede" else 1.0, 0.9, 0.9)
		var o := Image.create(w, h, false, Image.FORMAT_RGBA8)
		for i in 4: o.blit_rect(a, Rect2i(0, 0, w / 2, h / 2), Vector2i(i % 2 * w / 2, i / 2 * h / 2))
		o.save_png(f); print(n, " ok")
	quit()
