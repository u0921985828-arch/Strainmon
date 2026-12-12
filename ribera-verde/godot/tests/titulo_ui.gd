# Landrace Hunters (Godot) — (lo dijo el usuario: «La pantalla de inicio deja que desear además de que los
# textos no están centrados»): en la pantalla de título, el texto de cada botón queda centrado al píxel en su
# pastilla y no toca las flechas, y el velo deja leer el rótulo sobre la calle del fondo. Se mide en la
# imagen de verdad: los píxeles claros del texto dentro del rectángulo de cada botón.
# 1.61.1 (lo pidió el usuario: «CRÉDITOS se sale de la pantalla» a 2340×1080): además, el menú entero cabe en la escena
# y el contraste de START, SONIDO y el lema se mide en los píxeles. Se corre a 960×540, 1080p y 4K (tools/tests.py).
#   xvfb-run … $GODOT --path godot --rendering-driver opengl3 --resolution 2340x1080 --script res://tests/titulo_ui.gd -- [--salida <dir>]
extends SceneTree

const Datos = preload("res://src/datos.gd")

var J
var fallos := []

func _initialize() -> void:
	Datos.PLAY = true
	Datos.CAL = true
	_corre.call_deferred()

func espera(k: int) -> void:
	for i in k:
		await process_frame

func arg(k: String, d := "") -> String:
	var a := OS.get_cmdline_user_args()
	var i := a.find(k)
	return a[i + 1] if i >= 0 and i + 1 < a.size() else d

func check(que: String, ok: bool) -> void:
	print(("OK     " if ok else "FALLO  ") + que)
	if not ok:
		fallos.append(que)

func tecla(k: int, on: bool) -> void:
	var e := InputEventKey.new()
	e.keycode = k
	e.physical_keycode = k
	e.pressed = on
	Input.parse_input_event(e)

func _corre() -> void:
	var dir := arg("--salida")
	Datos.carga()
	var UI = load("res://src/ui.gd")
	var Juego = load("res://src/juego.gd")
	Juego.GUARDADO = "user://prueba-titui.json"
	UI.AJUSTES = "user://prueba-titui-ajustes.json"
	for f in [Juego.GUARDADO, UI.AJUSTES]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(f))
	J = load("res://juego.tscn").instantiate()
	root.add_child(J)
	await espera(10)
	for i in 900:
		await process_frame
		if J.mode == "title":
			break
	await espera(20)
	for j in 8:   # el aviso de edad y su pregunta
		if J.menu_box.visible and not J.dlg.visible:
			break
		tecla(KEY_Z, true)
		await espera(1)
		tecla(KEY_Z, false)
		await espera(20)
	await espera(10)
	check("el título abre su menú (%s)" % J.mode, J.mode == "title" and J.menu_box.visible)
	await RenderingServer.frame_post_draw
	var img: Image = root.get_texture().get_image()
	if dir != "":
		DirAccess.make_dir_recursive_absolute(dir)
		img.save_png(dir.path_join("titulo.png"))
	var lista: Node = J.menu_col.get_child(0)
	var n := 0
	for b in lista.get_children():
		var r: Rect2 = b.get_global_rect()
		n += 1
		# los píxeles del texto: los claros (el texto es #e8f8ec sobre verde, o #10301c sobre amarillo)
		# por dentro del borde de la pastilla, que también es claro
		# la pastilla, con la cuenta de _menu_titulo(): TIT_HV de alto, centrada en el botón, y su borde fuera
		var hv: float = minf(J.TIT_HV * J.us, maxf(2 * J.us, r.size.y - 2 * J.us))
		var pr := Rect2(r.position.x, r.position.y + roundf((r.size.y - hv) / 2), r.size.x, roundf(hv))
		var m := roundi(1.5 * J.us) + 1
		# el redondeo de la pastilla: por fuera de él, en las esquinas, se ve el fondo (claro) y se contaba como texto
		var rad := roundi(minf(hv, 12 * J.us) / 2) + 1
		var x0 := int(pr.position.x) + rad
		var x1 := int(pr.end.x) - rad
		var y0 := int(pr.position.y) + m
		var y1 := int(pr.end.y) - m
		# el texto del botón elegido es oscuro sobre amarillo; el de los demás, claro sobre verde oscuro
		var amarillo := 0
		var ax0 := x1
		var ax1 := x0
		var ay0 := y1
		var ay1 := y0
		for y in range(maxi(0, y0), mini(img.get_height(), y1)):
			for x in range(maxi(0, x0), mini(img.get_width(), x1)):
				var c: Color = img.get_pixel(x, y)
				if c.r > .8 and c.g > .7 and c.b < .7:
					amarillo += 1
					ax0 = mini(ax0, x)
					ax1 = maxi(ax1, x)
					ay0 = mini(ay0, y)
					ay1 = maxi(ay1, y)
		var sel: bool = amarillo > (x1 - x0) * (y1 - y0) / 8
		if sel:   # el relleno amarillo de la pastilla elegida, por dentro de su borde y su sombra
			x0 = ax0 + 2
			x1 = ax1 - 1
			y0 = ay0 + 2
			y1 = ay1 - 1
		var cols := {}	# columnas con texto
		var fils := {}	# filas con texto (para el centrado de arriba a abajo)
		var hay := 0
		for y in range(maxi(0, y0), mini(img.get_height(), y1)):
			for x in range(maxi(0, x0), mini(img.get_width(), x1)):
				var c: Color = img.get_pixel(x, y)
				var l: float = c.get_luminance()
				var es: bool = (l < .2) if sel else (l > .8 and c.b > .7 and c.r > .7)
				if es:
					hay += 1
					cols[x] = true
					fils[y] = true
		if hay < 10:
			check("botón %d: se le ve el texto (%d píxeles)" % [n, hay], false)
			continue
		# en bloques de columnas seguidas: en el botón elegido, las flechas de los lados son dos bloques
		# aparte y el texto es el del medio
		var xs: Array = cols.keys()
		xs.sort()
		var bloques: Array = []
		for x in xs:
			if bloques.is_empty() or x > int(bloques[-1][1]) + 2:
				bloques.append([x, x])
			else:
				bloques[-1][1] = x
		# fuera los bloques pegados a los cantos: son las flechas ◀ ▶ del botón elegido, no el texto
		var zf: float = (8 + 2.5 + 2) * J.us
		var zi: float = pr.position.x + zf
		var zd: float = pr.end.x - zf
		var txt_b: Array = bloques.filter(func(b): return float(b[1]) >= zi and float(b[0]) <= zd)
		check("botón %d: el texto, separado de las flechas (%d de %d bloques)" % [n, txt_b.size(), bloques.size()], txt_b.size() >= 1)
		bloques = txt_b
		var izq: int = int(bloques[0][0])
		var der: int = int(bloques[-1][1])
		var centro := (izq + der) / 2.0
		var cb := pr.get_center().x
		# la tolerancia va con el cuerpo de la letra: el texto se centra por el avance y la tinta acaba antes del último
		# glifo (a 4K, 3 px de 588)
		check("botón %d: el texto centrado en su pastilla (texto %.1f, pastilla %.1f)" % [n, centro, cb], absf(centro - cb) <= maxf(2.0, J.us * .5))
		var a: float = 2.5 * J.us + 8 * J.us
		check("botón %d: el texto no llega a las flechas (%d .. %d en %d .. %d)" % [n, izq, der, x0, x1], izq > pr.position.x + a - 1 and der < pr.end.x - a + 1)
		# de arriba abajo: el aire de encima y el de debajo, iguales (lo vio el usuario: «tiene más hueco de un lado»).
		# Se centra por la caja de las mayúsculas, así que una tilde sube por encima de ellas: ese botón lleva más margen
		var ys: Array = fils.keys()
		ys.sort()
		var ar: int = int(ys[0]) - y0
		var ab: int = y1 - int(ys[-1])
		var acento := false
		for i in String(J.m_items[n - 1].label).length():
			if String(J.m_items[n - 1].label).unicode_at(i) > 127:
				acento = true
		# y la tilde sube por encima de la caja de las mayúsculas: su alto va con el cuerpo (a 720p, 5 px)
		var tol := maxi(5, roundi(2.5 * J.us)) if acento else maxi(2, roundi(J.us * .4))
		check("botón %d: el texto centrado de arriba abajo (%d arriba, %d abajo)%s" % [n, ar, ab, " · con tilde" if acento else ""], absi(ar - ab) <= tol)
	check("el título tiene sus botones (%d)" % n, n >= 3)

	# 2 · el rótulo del juego, el sprite dibujado (lo pidió el usuario: «molaría hacer un sprite del título
	# del juego… Tiene que ser un título visual para poder utilizarlo en las fotos de publicidad»)
	var lg: Texture2D = J.tit_art("logo")
	var pl: Texture2D = J.tit_art("logo-placa")
	check("el rótulo del juego está dibujado", lg != null)
	check("y su variante con placa, para la publicidad", pl != null)
	if lg != null:
		var e: int = 2 if J.titulo.size.x >= (lg.get_width() * 2 + 16) * J.u else 1   # como _tit_logo(): en píxeles del lienzo
		# el oro de la cara del rótulo (#e8c24a) no sale en ningún otro sitio de la franja del rótulo (a 4K la pantalla
		# entera son 8 millones de píxeles: se mira solo su banda)
		var tr: Rect2 = J.titulo.get_global_rect()
		var b0: Rect2 = (J.menu_col.get_child(0).get_child(0) as Control).get_global_rect()
		var gx0 := int(img.get_width())
		var gx1 := -1
		var gy0 := int(img.get_height())
		var gy1 := -1
		var oro := 0
		var ly0 := maxi(0, int(tr.position.y + J.tt))
		var ly1 := mini(img.get_height(), int(tr.position.y + J.tt + J._tit_alto()) + 5)
		var lx0 := maxi(0, int(tr.position.x))
		var lx1 := mini(img.get_width(), int(tr.end.x))
		for y in range(ly0, ly1):
			for x in range(lx0, lx1):
				var c: Color = img.get_pixel(x, y)
				if absf(c.r - 232.0 / 255.0) < .02 and absf(c.g - 194.0 / 255.0) < .02 and absf(c.b - 74.0 / 255.0) < .02:
					oro += 1
					gx0 = mini(gx0, x)
					gx1 = maxi(gx1, x)
					gy0 = mini(gy0, y)
					gy1 = maxi(gy1, y)
		check("el rótulo se ve en la pantalla (%d píxeles de oro)" % oro, oro > 200)
		if oro > 200:
			var cx := (gx0 + gx1) / 2.0
			check("el rótulo, centrado (rótulo %.1f, pantalla %.1f)" % [cx, tr.get_center().x], absf(cx - tr.get_center().x) <= 2.0)
			var anc := float(gx1 - gx0 + 1)
			var esp: float = lg.get_width() * e * J.u
			check("el rótulo a escala entera ×%d (ancho %.0f de %.0f)" % [e, anc, esp], anc <= esp + 1 and anc >= esp * .6)
			check("el rótulo no pisa las pastillas (abajo %d, primera %.0f)" % [gy1, b0.position.y], float(gy1) < b0.position.y)
			check("el rótulo, dentro de la pantalla (%d, %d · escena %s)" % [gx0, gy0, str(J.scr.position)], float(gy0) >= J.scr.position.y - 1 and float(gx0) >= tr.position.x - 1)

	# 3 · el menú del título cabe en la escena (lo pidió el usuario: «CRÉDITOS se sale de la pantalla» a 2340×1080)
	var R: Rect2 = J.ui_rect()
	var arriba := 1e9
	var abajo := -1e9
	for b in lista.get_children():
		var r: Rect2 = b.get_global_rect()
		arriba = minf(arriba, r.position.y)
		abajo = maxf(abajo, r.end.y)
	check("el menú no se sale por abajo (%.1f · fondo %.1f)" % [abajo, R.end.y - 6 * J.us], abajo <= R.end.y - 6 * J.us + 1)
	check("el menú no se sube encima de START y SONIDO (%.1f · fila %.1f)" % [arriba, J.tit_fila.end.y], arriba >= J.tit_fila.end.y - 1)
	check("el menú, dentro de la escena (%.1f · %.1f)" % [arriba, J.scr.position.y], arriba >= J.scr.position.y - 1)
	var tr2: Rect2 = J.titulo.get_global_rect()
	check("el rótulo, dentro de la escena (%.1f · %.1f)" % [tr2.position.y + J.tt, J.scr.position.y], tr2.position.y + J.tt >= J.scr.position.y - 1)

	# 4 · el contraste, medido en los píxeles (lo pidió el usuario: «subí el contraste de START y SONIDO y del lema»)
	var lum := func(c: Color) -> float:
		var f := func(v: float) -> float:
			return v / 12.92 if v <= .03928 else pow((v + .055) / 1.055, 2.4)
		return .2126 * f.call(c.r) + .7152 * f.call(c.g) + .0722 * f.call(c.b)
	var ratio := func(a: float, b: float) -> float:
		return (maxf(a, b) + .05) / (minf(a, b) + .05)
	var sp: Rect2 = J.botones.START.get_global_rect()
	var yc := int(sp.get_center().y)
	var mb := roundi(2.5 * J._dp())
	var relleno := 1.0
	var canto := 0.0
	for y in range(yc - int(sp.size.y * .2), yc + int(sp.size.y * .2)):
		for x in range(int(sp.position.x), int(sp.position.x) + 4):
			canto = maxf(canto, lum.call(img.get_pixel(x, y)))
		for x in range(int(sp.position.x) + mb, int(sp.position.x) + mb + 4):
			relleno = minf(relleno, lum.call(img.get_pixel(x, y)))
	check("START: el canto se separa del relleno (%.2f:1)" % ratio.call(canto, relleno), ratio.call(canto, relleno) >= 4.5)
	var s2 := roundi(8.5 * J.u)
	var yb: float = tr2.position.y + J.tt + J._tit_alto() + 6 * J.u + J.negrita.get_ascent(s2)
	var claro := 0.0
	var oscuro := 1.0
	var ncl := 0
	for y in range(maxi(0, int(yb - J.negrita.get_ascent(s2))), mini(img.get_height(), int(yb + J.negrita.get_descent(s2)) + 1)):
		for x in range(maxi(0, int(tr2.position.x)), mini(img.get_width(), int(tr2.end.x))):
			var l: float = lum.call(img.get_pixel(x, y))
			if l > .55:
				claro = maxf(claro, l)
				ncl += 1
			elif l < .12:
				oscuro = minf(oscuro, l)
	check("el lema se lee sobre su contorno (%d píxeles, %.2f:1)" % [ncl, ratio.call(claro, oscuro)], ncl > 100 and ratio.call(claro, oscuro) >= 4.5)

	print("titulo_ui: %d botones, %d fallos" % [n, fallos.size()])
	quit(1 if fallos.size() > 0 else 0)
