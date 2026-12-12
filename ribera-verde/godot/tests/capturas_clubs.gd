# Landrace Hunters (Godot) — las seis salas de los clubs y el ascensor del Ensanche, en PNG, para mirarlas.
#   LIBGL_ALWAYS_SOFTWARE=1 DISPLAY=:99 $GODOT --path godot --display-driver x11 --rendering-driver opengl3 \
#     --audio-driver Dummy --resolution 1560x720 --script res://tests/capturas_clubs.gd -- --sin-arranque --pintar <dir>
# Deja <dir>/sala-<mapa>.png (la sala entera, sin HUD) y <dir>/ascensor-<mapa>.png (el ascensor, 5×).
extends SceneTree

const Datos = preload("res://src/datos.gd")
const Juego = preload("res://src/juego.gd")

var J

const SALAS := ["club-rv", "club-ibar", "club-puerto", "club-valde", "club-muelle", "club-ens"]
const CUARTOS := ["disp-rv", "disp-ibar", "disp-puerto", "disp-valde", "disp-muelle", "disp-ens"]
const ASCENSOR := ["club-ens", "club-ens-2"]

func _initialize() -> void:
	Datos.PLAY = false
	_corre.call_deferred()

func arg(k: String, d := "") -> String:
	var a := OS.get_cmdline_user_args()
	var i := a.find(k)
	return a[i + 1] if i >= 0 and i + 1 < a.size() else d

# el mapa entero a una imagen, por trozos de pantalla (como tests/negro_render.gd)
func plano(k: String) -> Image:
	var m: Dictionary = J.MAPS[k]
	J.S.map = k
	J.mode = "world"
	for e in J.ents:   # la gente del club, quieta donde está (el encargado, detrás de la barra)
		e.moving = false
		e.wander = 0
	var mw: int = int(m.w) * 16
	var mh: int = int(m.h) * 16
	var big := Image.create(mw, mh, false, Image.FORMAT_RGBA8)
	var sw: int = J.SW
	var xs := []
	var x := 0
	while true:
		xs.append(maxi(0, mini(x, mw - sw)))
		if x + sw >= mw:
			break
		x += sw
	var ys := []
	var y := 0
	while true:
		ys.append(maxi(0, mini(y, mh - 180)))
		if y + 180 >= mh:
			break
		y += 180
	for cy in ys:
		for cx in xs:
			J.P.px = cx - 8 + sw / 2.0
			J.P.py = cy - 8 + 90.0
			for q in 2:
				await process_frame
				J.pintor.redibuja(0.0)
				await RenderingServer.frame_post_draw
			var im: Image = J.sv.get_texture().get_image()
			im.convert(Image.FORMAT_RGBA8)
			var c: Vector2i = J.pintor.cam
			var sx0: int = maxi(0, cx - c.x)
			var sy0: int = maxi(0, cy - c.y)
			var w0: int = mini(sw - sx0, mw - (sx0 + c.x))
			var h0: int = mini(180 - sy0, mh - (sy0 + c.y))
			if w0 > 0 and h0 > 0:
				big.blit_rect(im, Rect2i(sx0, sy0, w0, h0), Vector2i(sx0 + c.x, sy0 + c.y))
	return big

# el ascensor de la pared, ampliado y sin suavizado
func acerca(im: Image, cx: int, cy: int, z: int, w: int, h: int) -> Image:
	var r := Rect2i(clampi(cx * 16 - 24, 0, im.get_width() - w), clampi(cy * 16 - 24, 0, im.get_height() - h), w, h)
	var im2 := im.get_region(r)
	im2.resize(w * z, h * z, Image.INTERPOLATE_NEAREST)
	return im2

func _corre() -> void:
	Juego.GUARDADO = "user://prueba-capturas-clubs.json"
	Juego.AJUSTES = "user://prueba-capturas-clubs-ajustes.json"
	Datos.CAL = true
	var O = JSON.parse_string(FileAccess.get_file_as_string("res://tests/pantallas.json"))
	var e: Dictionary = {}
	for q in O:
		if q.k == "nave2":
			e = Datos.enteros(q)
	J = Juego.new()
	root.add_child(J)
	J.S = e.S
	J.S.ch = 8
	J.S.min = 12 * 60
	J.S.flags.conce = true
	J.oraculo = false
	J.set_process(false)
	var dir := arg("--pintar", "/tmp/cap")
	DirAccess.make_dir_recursive_absolute(dir)
	await process_frame
	for k in SALAS + CUARTOS + ["club-ens-2"]:
		J.enter_map(k, 1, 1, "right")
		var im: Image = await plano(k)
		im.save_png(dir.path_join("sala-%s.png" % k))
		print("%s: %d × %d px (%d × %d casillas)" % [k, im.get_width(), im.get_height(), int(im.get_width()) / 16, int(im.get_height()) / 16])
		var asc: Vector2i = J.PREM_ASC if k == "club-ens" else J.VIP_ASC
		if k in ASCENSOR and int(asc.y) < int(J.MAPS[k].h) and int(asc.x) < int(J.MAPS[k].w):
			var z: Image = acerca(im, int(asc.x), int(asc.y), 5, 64, 72)
			z.save_png(dir.path_join("ascensor-%s.png" % k))
			print("  ascensor %s en (%d, %d): %s" % [k, asc.x, asc.y, J.MAPS[k].o[asc.y][asc.x]])
	print("capturas_clubs: %d imágenes en %s" % [SALAS.size() + CUARTOS.size() + 4, dir])
	quit()
