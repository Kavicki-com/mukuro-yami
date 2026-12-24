extends SceneTree
func _init():
	var i := Image.load_from_file("game/assets/cena_ponte.webp"); i.convert(Image.FORMAT_RGB8); i.resize(2592, 864, Image.INTERPOLATE_LANCZOS)
	# longe, na bruma: a ponte pintada não pode parecer chão
	for y in i.get_height():
		for x in i.get_width():
			var c := i.get_pixel(x, y); var l := c.get_luminance()
			i.set_pixel(x, y, c.lerp(Color(l * 0.8, l * 0.95, l * 1.08), 0.65).lerp(Color(0.2, 0.27, 0.33), 0.58))
	i.get_region(Rect2i(528, 0, 1536, 864)).save_webp("godot/assets/cenario/po_fundo.webp", false); quit()
