# Ribera Verde (Godot) — C2 de las pantallas: cada escena de godot/tests/pantallas.json (la sacó tools/godot-pantallas.js del
# HTML: el piso, la calle de día, de tarde y la hierba pisada, la tienda, el bar, la vista B de la carpa, la vista C en el lienzo
# ancho, los combates, el título y la intro) pintada por el juego de verdad (juego.gd → pinta.gd en su SubViewport de SW × SH)
# y comparada píxel a píxel con ref-p-<escena>.png.
# La referencia era el HTML congelado en la 1.37 (html-p-*.png) y dejó de servir: el juego pasó de la 1.37 a la 1.60 y las
# escenas cambiaron a propósito (las puertas a la medida del protagonista, la placa del tubo encima de la ventana, las salas de
# los clubs rehechas, las escenas de extracción), así que 22 de 62 no podían salir igual nunca. Desde la 1.60 la referencia es
# una copia del propio juego: lo que pinta hoy, y la suite avisa si algo cambia sin que nadie lo toque. Para refrescarla, con
# la misma ventana y la misma tarjeta de vídeo, se corre una vez y sus godot-p-*.png pasan a ser ref-p-*.png:
#   xvfb-run … $GODOT --path godot --rendering-driver opengl3 --audio-driver Dummy --script res://tests/pantallas.gd --
#     --sin-arranque --pintar <dir>
#   y luego:  cp <dir>/godot-p-*.png tools/ref/pantallas/ref-p-<escena>.png
# Lo opaco (casillas, sprites, carpas, macetas, plantas, barras, bocadillos) tiene que salir igual. Lo que la GPU dibuja con
# mezcla (sombras, la fila de delante en transparencia, la tarde y la noche, el antialias de los trazos, del agua del título, de
# la elipse y del cono, y la suma de las farolas y del cono) puede moverse uno o dos: cada canal, como mucho a TOL (4; en la carpa,
# TOL_C, 5: la luz de la vista C, un «overlay», dobla la diferencia de 2 de la sombra de la maceta de delante, translúcida sobre
# la maceta translúcida, más 1 de su redondeo). Deja godot-p-*.png y dif-p-*.png (rojo: más de 1; amarillo: 1).
#   → «C2 pantallas: N escenas, 0 diferencias»
extends SceneTree

const Datos = preload("res://src/datos.gd")
const Juego = preload("res://src/juego.gd")

const TOL := 4
const TOL_C := 5
# 1.43.1 (lo pidió el usuario: ruedas gordas y con llanta en todos los vehículos): en estas escenas la bici y el patinete ya no
# son los del HTML congelado; lo de fuera de la celda del vehículo (32 × 32) sigue teniendo que salir igual
const RUEDAS := ["calle-bici", "calle-patinete"]
# las puertas a la medida del protagonista (tools/sprites/a-mano/puertas_altas.py, lo pidió el usuario: «la puerta es demasiado pequeña
# para el personaje»): la puerta, y la fachada entera de las que suben con su rótulo, no son ya las del HTML; lo demás, igual
const FACHADA_ALTA := ["bar", "club-ensanche", "disco"]
const PUERTA_DX := {"callejon": Rect2i(264, 0, 48, 24)}   # 0.69: la puerta del bajo de las setas, sobre su casilla (dx 8; en el HTML, 8 px a la izquierda)

var J
var fallos: Array = []

func puertas_altas() -> Array:
	var r := []
	var mk: String = J.D.DEMO.map if J.mode == "title" else (J.S.map if J.S else "")   # en el título, la partida de fondo (DEMO)
	if not J.MAPS.has(mk) or not (J.mode in ["world", "title"]):
		return r
	var cam: Vector2i = J.pintor.cam
	for b in J.MAPS[mk].get("blds", []):
		if b.get("doorX") == null:
			continue
		if b.get("fachada", b.id) in FACHADA_ALTA:
			r.append(Rect2i(int(b.x0) * 16 - cam.x, int(b.y0) * 16 - cam.y, int(b.w) * 16, int(b.h) * 16))
		var dy: int = int(b.y0) + int(b.h) - 1
		r.append(Rect2i(int(b.doorX) * 16 - 8 + int(b.get("dx", 0)) - cam.x, (dy + 1) * 16 - 32 - cam.y, 32, 32))
	return r

func _initialize() -> void:
	Datos.PLAY = false   # la versión entera (con PLAY, las de Google Play: tests/play.gd)
	Datos.CAL = false   # 1.42: contra el HTML congelado, «día N» y un mes por día
	_corre.call_deferred()

func arg(k: String, d := "") -> String:
	var a := OS.get_cmdline_user_args()
	var i := a.find(k)
	return a[i + 1] if i >= 0 and i + 1 < a.size() else d

func _corre() -> void:
	var dir := arg("--pintar")
	var f := arg("--pantallas", "res://tests/pantallas.json")
	var O = JSON.parse_string(FileAccess.get_file_as_string(f))
	if dir == "" or O == null:
		print("uso: … --script res://tests/pantallas.gd -- --sin-arranque --pintar <dir> [--pantallas f.json]")
		quit(2)
		return
	Juego.GUARDADO = "user://prueba-pantallas.json"
	Juego.AJUSTES = "user://prueba-pantallas-ajustes.json"   # los ajustes de serie, no los del que juega
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Juego.AJUSTES))
	J = Juego.new()
	root.add_child(J)
	await process_frame
	J.set_process(false)
	J.pintor.ambiente_on = false
	var tot := 0
	for e0 in O:
		var e = Datos.enteros(e0)
		monta(e)
		J.pintor.redibuja(float(e.now))
		for n in 3:
			await RenderingServer.frame_post_draw
		var im: Image = J.sv.get_texture().get_image()
		im.convert(Image.FORMAT_RGBA8)
		var k: String = e.k
		im.save_png(dir.path_join("godot-p-%s.png" % k))
		var ref := Image.load_from_file(dir.path_join("ref-p-%s.png" % k))
		ref.convert(Image.FORMAT_RGBA8)
		if ref.get_size() != im.get_size():
			fallos.append("%s: tamaño %s, referencia %s" % [k, im.get_size(), ref.get_size()])
			continue
		var dif := Image.create(im.get_width(), im.get_height(), false, Image.FORMAT_RGBA8)
		var n := 0
		var n2 := 0
		var mx := 0
		var tol := TOL_C if k.begins_with("carpa-c") else TOL
		var caja := Rect2i()
		var altas := puertas_altas()
		var mx_p := 0
		for y in im.get_height():
			for x in im.get_width():
				var a := im.get_pixel(x, y)
				var b := ref.get_pixel(x, y)
				var d := maxi(absi(a.r8 - b.r8), maxi(absi(a.g8 - b.g8), absi(a.b8 - b.b8)))
				if d and altas.any(func(r): return r.has_point(Vector2i(x, y))):
					mx_p = maxi(mx_p, d)
					dif.set_pixel(x, y, Color(0, 0, 1))
					continue
				if d:
					n += 1
					mx = maxi(mx, d)
					if d > 1:
						n2 += 1
					if d > tol:
						caja = Rect2i(x, y, 1, 1) if caja.size == Vector2i.ZERO else caja.expand(Vector2i(x, y)).expand(Vector2i(x + 1, y + 1))
					dif.set_pixel(x, y, Color(1, 0, 0) if d > 1 else Color(1, 1, 0))
				else:
					dif.set_pixel(x, y, Color(b.r, b.g, b.b).darkened(.7))
		dif.save_png(dir.path_join("dif-p-%s.png" % k))
		print("%-18s SW %d · píxeles distintos %5d (más de 1: %5d) · diferencia máxima %d" % [k, im.get_width(), n, n2, mx])
		if mx_p > tol:
			print("%-18s   las puertas a la medida del protagonista (diferencia %d): lo demás, igual" % [k, mx_p])
		if k in RUEDAS and mx > tol and caja.size.x <= 32 and caja.size.y <= 32:
			print("%-18s   el vehículo (1.43.1), en %s: lo demás, igual" % [k, caja])
			mx = 0
		if PUERTA_DX.has(k) and mx > tol and PUERTA_DX[k].encloses(caja):
			print("%-18s   la puerta del bajo, en %s: lo demás, igual" % [k, caja])
			mx = 0
		if mx > tol:
			fallos.append("%s: diferencia máxima %d (> %d)" % [k, mx, tol])
		tot += 1
	for x in fallos:
		print("  FALLO ", x)
	print("C2 pantallas: %d escenas, %d diferencias" % [tot, fallos.size()])
	J.queue_free()
	quit(1 if fallos.size() else 0)

# el estado de la escena tal como lo tenía el HTML justo antes de pintar
func monta(e: Dictionary) -> void:
	J.SW = int(e.sw)
	J.sv.size = Vector2i(J.SW, J.SH)
	J.S = e.S
	J.B = e.B
	J.VC = e.VC
	J.TIRO = e.get("TIRO")
	J.MESA_B = e.get("MESA_B")
	J.ALMACEN = e.get("ALMACEN")
	J.ORDEN = e.get("ORDEN")
	J.vfx = e.vfx
	J.ents = []
	if e.mode == "world" or e.mode == "carpa":
		J.enter_map(J.S.map, int(e.P.x), int(e.P.y), e.P.dir)
		for x in e.ents:
			for o in J.ents:
				if o.id == x.id:
					for c in x:
						o[c] = x[c]
		J.SOSP = e.SOSP
	for c in e.P:
		J.P[c] = e.P[c]
	J.mode = e.mode
