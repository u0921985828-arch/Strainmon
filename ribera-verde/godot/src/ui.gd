# Ribera Verde (Godot) — la pantalla, los mandos y la interfaz del HTML (06-controles, 06b-pantalla, 07-interfaz, styles.css):
# el juego se pinta en un SubViewport de SW × SH (SH = 180; SW de 240 a SW_MAX, como ajustarPantalla) y encima, a la resolución del móvil,
# van el HUD, la escena de 240 (título, cajas del combate y ficha de la carpa), los diálogos, los menús y los avisos (el
# escenario .ui, que encoge para caber entre los mandos), la carta final, el fundido, la cortinilla y los mandos flotantes.
# Los guiones son corrutinas: say/ask/menu esperan a una promesa (Motor.Prom) que resuelve el manejador de la pila (push/pop),
# como en el HTML. El reloj (M) es el bucle de eventos del navegador: setTimeout/setInterval y las esperas.
# Base de la cadena ui → mundo → granja → trama → juego: lo que se define más abajo se declara aquí vacío (virtual).
extends Control

const Datos = preload("res://src/datos.gd")
const I18n = preload("res://src/i18n.gd")
const Cultivo = preload("res://src/cultivo.gd")
const Motor = preload("res://src/motor.gd")
const SH := 180   # 1.12: alto del juego; el ancho, de 240 a SW_MAX
const SW_MAX := 450
const Atlas = preload("res://src/atlas.gd")
const Sonido = preload("res://src/sonido.gd")
const VistaC = preload("res://src/vista.gd")
const Retrato = preload("res://src/retrato.gd")

const BOX := Color("#f8f8f0")
const INK := Color("#2c2c36")
const SOMBRA := Color("#e2dbd0")
const LINEA := Color("#46749a")
const LINEA2 := Color("#a9d2ec")
const ROJO := Color("#e04040")
const GRIS := Color("#6a6a78")
const DIS := Color("#a6a6ae")

var M := Motor.new()
var D: Dictionary
var S = null
var mode := "boot"
var SW := 240
var oraculo := false            # pruebas sin pantalla: no se pinta ni suena nada
var gancho_menu := Callable()    # (items, o) → o · el piloto de las pruebas elige la opción
var gancho_texto := Callable()   # (texto, nombre) · transcripción
var gancho_toast := Callable()   # (html, ms)
var gancho_pedir := Callable()    # (texto, inicial, máx, cancela) → texto o null · las pruebas escriben en la caja de texto
var gancho_combate := Callable() # (tipo) · las pruebas cambian el combate por una función (window.battle en el HTML)
var gancho_billar8 := Callable()  # (mesa) → {ang, f[, p]} o null (lo dejas) · las pruebas tiran en la bola 8 (1.58, billar8.gd)
var gancho_billar := Callable()  # (texto) → de 0 a 1 · las pruebas cambian el tiro del billar (window.tiroBillar, 1.30)
var gancho_almacen := Callable() # (caja | nevera) → el elegido o null · las pruebas eligen en la vista de la caja y la nevera (1.36, window.elegirAlmacen)
var gancho_carro := Callable()   # () → el taco elegido o null · las pruebas eligen en la vista del carro de esquejes (1.40)
var gancho_mesak := Callable()  # (i) → la mesa elegida o null · las pruebas eligen en el visor de las mesas de KAIA
var gancho_madres := Callable()  # (i) → el sitio elegido o null · las pruebas eligen en el armario de las madres por dentro
var gancho_bajo := Callable()    # (i) → la bandeja elegida o null · las pruebas eligen en las baldas del bajo de las setas (1.43.9)

var handlers: Array = []
var held := {"up": false, "down": false, "left": false, "right": false, "A": false, "B": false}
var dir_order: Array = []
var sonido = null

# ---------- nodos ----------
var letra: FontFile
var negrita: FontFile
var display: FontFile
var sv := SubViewport.new()
var lienzo := Node2D.new()       # el canvas del juego (lo pinta juego.gd)
var pantalla := TextureRect.new()
var hud := PanelContainer.new()
var hud_txt := RichTextLabel.new()
var hud_bar := Control.new()
var escena := Control.new()
var titulo := Control.new()
var bE := PanelContainer.new()
var bP := PanelContainer.new()
var vc_info := PanelContainer.new()
var vc_info_col := VBoxContainer.new()
var toast_box := PanelContainer.new()
var toast_txt := RichTextLabel.new()
var dlg := PanelContainer.new()
var dlg_txt := Label.new()
var dlg_nm := PanelContainer.new()
var dlg_nm_txt := Label.new()
var retrato := TextureRect.new()   # MAESTRO [8]: el retrato de quien habla (PortraitRect), dentro de la caja, a la izquierda
var retrato_marco := Panel.new()   # su cuadro: el fondo y el canto de la caja de diálogo
var dlg_sal := Panel.new()         # el saliente por el que el contorno del cuadro sube a rodear el busto que asoma
var retrato_l = null               # [look, mujer] de quien habla ahora
var retrato_e := 0                 # su gesto (Retrato.expresion)
var retrato_hab := false           # escribiéndose (la boca se mueve; no parpadea)
var retrato_ojo := 0               # 1 con los ojos cerrados (el parpadeo, en tiempo real)
var habla_look = null              # el look de la persona con la que hablas en vivo (hablar_con)
var dlg_more := Control.new()
var menu_box := PanelContainer.new()
var menu_col := VBoxContainer.new()
var name_box := PanelContainer.new()
var name_in := LineEdit.new()
var name_lbl := Label.new()
var name_small := Label.new()
# E9 (fase 3): la caja de importar la partida, de varias líneas y con PEGAR (el portapapeles, solo al tocarlo)
var import_box := PanelContainer.new()
var import_te := TextEdit.new()
var import_pegar := Button.new()
var import_small := Label.new()
var name_mayus := false
var lector := PanelContainer.new()   # textos largos con scroll (créditos, licencias, privacidad): leer()
var lector_ttl := Label.new()
var lector_pie := Label.new()
var lector_sc := ScrollContainer.new()
var lector_txt := Label.new()
var lector_pags: Array[String] = []   # el texto entero, en páginas de ~3.500 letras (◀ ▶)
var lector_i := 0
# EL ESQUEJE a la vista (0.82, lo pidió el usuario: «que los números se vean como revista, con portada y páginas dibujadas»): con
# la revista abierta, el lector va sin caja y en tinta sobre la plana que dibuja pinta.gd. Lo pone revista.gd al llamar a leer()
var lector_rev := {}
var lector_vis := {}   # las planas que se han llegado a ver en esta lectura (el sobre del mes solo se despega si se ve su plana)
var lector_h := Callable()   # el manejador de teclas del lector, para reponerlo si otro flujo hace pop() del de arriba
var lector_par := VBoxContainer.new()   # la columna de texto: un Label por párrafo
var lector_ps: Array[Label] = []   # los párrafos de la plana de revista
const REV_TINTA := Color("#2b2a26")   # i18n-no (la tinta de la revista; revista.py)
const REV_VERDE := Color("#27551a")   # i18n-no
var endcard := ColorRect.new()
var endcard_col := VBoxContainer.new()
var fade_el := ColorRect.new()
var wipe := Control.new()
var botones := {}

# medidas (06b-pantalla): u px de pantalla por píxel de juego; la pantalla en (sx, sy) de cw × ch; el escenario .ui de uiw
# a us por píxel, desde ut por debajo del borde de arriba
var u := 1.0
var us := 1.0
var uiw := 240.0
var ut := 0.0
var tt := 0.0
var bp_r := 0.0   # de la caja de vida del jugador al borde derecho de la escena (--bpr)
var be_r := 0.0   # con CAL: de las dos cajas de vida (arriba a la derecha) al borde derecho de la escena
var scr := Rect2(0, 0, 240, SH)
const MANDO_ALFA := .82    # 0.72: lo opaco del relleno de A, B, START, MÓVIL y SONIDO (antes 0,55: sobre la pared no se leían)
const MANDO_CANTO := .45   # y su canto
# 0.74: lo que hay que bajar y correr el texto de un botón para que quede centrado de verdad en su pastilla,
# en partes del cuerpo de la letra (medido en pantalla con tests/capturas_ui.gd), y el margen de serie del tema
const BOTON_DY := .0965
const BOTON_DX := .045
const BOTON_M := 4.0
const CRUZ_HUECO := .16   # el hueco entre cada flecha y el cuadrado del medio, en brazos de la cruz (1.40)
var zona_cruz := Rect2()   # zonas de toque de la cruceta y de A/B, y la cruz que se ve
var zona_ab := Rect2()
var cruz := Rect2()

func _ready() -> void:
	D = Datos.carga()
	Atlas.carga()
	if oraculo:
		return
	# Ribera Pixel, la letra propia del juego (dibujada a mano, sin deuda de licencia): sin suavizado, que cada
	# píxel de la rejilla caiga entero. Sin CAL (las pruebas contra el HTML) siguen las de antes, que es contra
	# las que están hechos los oráculos de píxel.
	if Datos.CAL:
		letra = _fuente("RiberaPixel.ttf", false)   # i18n-no: nombres de archivo
		negrita = _fuente("RiberaPixel-Bold.ttf", false)   # i18n-no
		display = _fuente("RiberaPixel.ttf", false)   # i18n-no
	else:
		letra = _fuente("atkinson-hyperlegible-latin-400-normal.woff2")
		negrita = _fuente("atkinson-hyperlegible-latin-700-normal.woff2")
		display = _fuente("press-start-2p-latin-400-normal.woff2", false)
	set_anchors_preset(PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fondo := ColorRect.new()
	fondo.color = Color("#121519")
	fondo.set_anchors_preset(PRESET_FULL_RECT)
	fondo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fondo)
	sv.transparent_bg = false
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	sv.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	sv.size = Vector2i(SW, SH)
	sv.add_child(lienzo)
	add_child(sv)
	pantalla.texture = sv.get_texture()
	pantalla.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	pantalla.stretch_mode = TextureRect.STRETCH_SCALE
	pantalla.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pantalla.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(pantalla)
	# HUD: el texto y, debajo, CALOR con su barra
	var hud_col := VBoxContainer.new()
	hud_col.add_theme_constant_override("separation", 0)
	hud_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(hud_col)
	hud_col.add_child(hud_txt)
	hud_tab.mouse_filter = Control.MOUSE_FILTER_IGNORE   # 1.50: el recuadro del dinero y lo que llevas encima
	hud_tab.draw.connect(_pinta_hud_tab)
	hud_col.add_child(hud_tab)
	hud_txt.bbcode_enabled = true
	hud_txt.fit_content = true
	hud_txt.autowrap_mode = TextServer.AUTOWRAP_OFF
	hud_txt.scroll_active = false
	hud_txt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_col.add_child(hud_bar)
	hud_bar.draw.connect(_pinta_hud_bar)
	add_child(hud)
	# escena de 240
	escena.mouse_filter = Control.MOUSE_FILTER_IGNORE
	escena.clip_contents = false
	add_child(escena)
	titulo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	titulo.draw.connect(_pinta_titulo)
	escena.add_child(titulo)
	for b in [bE, bP, vc_info]:
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		escena.add_child(b)
	vc_info.add_child(vc_info_col)
	vc_info_col.add_theme_constant_override("separation", 0)
	# avisos, diálogo, menú y nombre
	toast_txt.bbcode_enabled = true
	toast_txt.fit_content = true
	toast_txt.scroll_active = false
	toast_txt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	toast_txt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	toast_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	toast_box.add_child(toast_txt)
	# con autowrap, el alto del texto se sabe un fotograma después: entonces se vuelve a colocar
	toast_txt.minimum_size_changed.connect(func(): coloca_toast.call_deferred())
	dlg_txt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dlg_txt.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	dlg.add_child(dlg_txt)
	dlg.mouse_filter = Control.MOUSE_FILTER_STOP
	dlg.gui_input.connect(func(e):
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			press("A"))
	add_child(dlg)
	dlg_nm.add_child(dlg_nm_txt)
	dlg_nm.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dlg_nm)
	retrato.name = "PortraitRect"   # i18n-no
	retrato.mouse_filter = Control.MOUSE_FILTER_IGNORE
	retrato.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	retrato.stretch_mode = TextureRect.STRETCH_SCALE
	retrato.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	dlg_sal.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dlg_sal.hide()
	add_child(dlg_sal)   # después del cuadro (le tapa la línea de arriba) y antes de la ficha (el busto, delante)
	retrato_marco.mouse_filter = Control.MOUSE_FILTER_IGNORE
	retrato_marco.hide()
	add_child(retrato_marco)
	add_child(retrato)
	move_child(dlg_nm, retrato.get_index())   # la pestaña del nombre, encima del hombro del busto
	retrato.visibility_changed.connect(func():
		retrato_marco.visible = retrato.visible
		if not retrato.visible:
			dlg_sal.hide())
	dlg_nm.visibility_changed.connect(func():
		if not dlg_nm.visible:
			retrato.hide())
	dlg.visibility_changed.connect(func():
		if not dlg.visible:
			retrato.hide())
	dlg_more.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dlg_more.draw.connect(func():
		var y := (2 * us if int(M.reloj / 300) % 2 else 0.0)
		dlg_more.draw_colored_polygon(PackedVector2Array([Vector2(0, y), Vector2(8 * us, y), Vector2(4 * us, y + 5 * us)]), ROJO))
	add_child(dlg_more)
	add_child(toast_box)   # después del diálogo y antes del menú, como los z-index del HTML (diálogo 20, aviso 25, menú 30)
	menu_box.add_child(menu_col)
	menu_col.add_theme_constant_override("separation", 0)
	menu_box.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(menu_box)
	var nc := VBoxContainer.new()
	name_box.add_child(nc)
	name_lbl.text = I18n.v("¿Cómo te llamas?")
	nc.add_child(name_lbl)
	name_in.max_length = 8
	nc.add_child(name_in)
	name_in.text_changed.connect(func(t: String):   # en mayúsculas (el nombre del jugador), como text-transform en el HTML
		if name_mayus and t != t.to_upper():
			var cc := name_in.caret_column
			name_in.text = t.to_upper()
			name_in.caret_column = cc)
	name_small.text = I18n.v("Pulsa A para aceptar")
	nc.add_child(name_small)
	name_in.focus_exited.connect(func():   # con la caja abierta, el foco se queda en ella (las teclas no vuelven al juego)
		if name_box.visible:
			name_in.grab_focus.call_deferred())
	add_child(name_box)
	var ic := VBoxContainer.new()
	import_box.add_child(ic)
	var it := Label.new()
	it.text = I18n.v("Pega aquí la partida exportada")
	ic.add_child(it)
	import_te.wrap_mode = TextEdit.LINE_WRAPPING_NONE
	ic.add_child(import_te)
	var ih := HBoxContainer.new()
	ic.add_child(ih)
	import_pegar.text = I18n.v("PEGAR")
	import_pegar.focus_mode = Control.FOCUS_NONE
	import_pegar.pressed.connect(pegar_partida)
	ih.add_child(import_pegar)
	import_small.text = I18n.v("A: cargar · B: cancelar")
	ih.add_child(import_small)
	import_box.hide()
	add_child(import_box)
	var lc := VBoxContainer.new()
	var lt := HBoxContainer.new()
	lector.add_child(lc)
	lc.add_child(lt)
	lt.add_child(lector_ttl)
	lector_ttl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lt.add_child(lector_pie)
	lector_pie.text = I18n.v("▲▼ · B VOLVER")
	lc.add_child(lector_sc)
	lector_sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lector_sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	# 0.82: el texto va en una columna de párrafos. Fuera de la revista la columna lleva un solo Label (lector_txt) y se comporta
	# como antes; en la revista, uno por párrafo, para que el aire entre párrafos sea media línea y no una línea entera en blanco
	lector_sc.add_child(lector_par)
	lector_par.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# a su alto, no al del hueco: con EXPAND, la columna de párrafos estiraba el lector corto hasta llenar la pantalla
	# (tests/pixel.gd, «el lector corto, sin aire»). Para centrar una plana de revista ya está custom_minimum_size.y
	lector_par.size_flags_vertical = Control.SIZE_FILL
	lector_par.add_child(lector_txt)
	lector_txt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lector_txt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lector.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(lector)
	endcard.color = Color("#0b1a12")
	endcard.add_child(endcard_col)
	endcard_col.alignment = BoxContainer.ALIGNMENT_CENTER
	endcard.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(endcard)
	fade_el.color = Color(0, 0, 0, 0)
	fade_el.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fade_el)
	wipe.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wipe.draw.connect(_pinta_wipe)
	add_child(wipe)
	for n in [hud, titulo, bE, bP, vc_info, toast_box, dlg, dlg_nm, retrato, dlg_more, menu_box, name_box, lector, endcard, wipe]:
		n.hide()
	_mandos()
	sonido = Sonido.new()
	add_child(sonido)
	ajustes_carga()
	get_viewport().size_changed.connect(ajusta)
	ajusta()

func _fuente(f: String, suave := true) -> FontFile:
	return _fuente_de(f, suave)

static func _fuente_de(f: String, suave := true) -> FontFile:
	var o := FontFile.new()
	o.data = FileAccess.get_file_as_bytes("res://fuentes/" + f)
	o.antialiasing = TextServer.FONT_ANTIALIASING_GRAY if suave else TextServer.FONT_ANTIALIASING_NONE
	var sf := SystemFont.new()
	sf.font_names = PackedStringArray(["sans-serif"])
	# MAESTRO [10]: flechas, ▲▼◀▶, ★, ≈ y − de una letra de reserva propia (DejaVu, subconjunto), no de la del móvil
	var sim := FontFile.new()
	sim.data = FileAccess.get_file_as_bytes("res://fuentes/dejavu-sans-simbolos.woff2")
	sim.antialiasing = o.antialiasing
	o.fallbacks = [sim, sf]
	return o

# ---------- pantalla y mandos (06b-pantalla.js) ----------
# Para las pruebas de los mandos por móvil (tests/mandos_geo.gd): los ppp y la zona segura de un móvil de verdad
static var DPI_PRUEBA := 0.0
static var ZONA_PRUEBA := []
static func es_movil() -> bool:
	return DPI_PRUEBA > 0 or OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios")

# (lo pidió el usuario: «cuando se entra desde el ordenador a la web»): sin pantalla táctil, en el navegador del ordenador, se juega
# con W A S D y el ratón (clic izquierdo A, derecho B): la cruceta y A/B no se pintan ni ocupan sitio; START, MÓVIL y SONIDO, sí
static var RATON_PRUEBA := false
static func solo_raton() -> bool:
	return RATON_PRUEBA or OS.has_feature("web") and not es_movil() and not DisplayServer.is_touchscreen_available()

const MANDOS_TACTILES := ["up", "down", "left", "right", "mid", "A", "B"]
func mandos_raton() -> void:
	if not solo_raton():
		return
	for k in MANDOS_TACTILES:
		if botones.has(k):
			botones[k].visible = false

# (lo pidió el usuario: «quitaría los controles, que sea táctil… cuando entras al juego que haya controles»): en el título no hay
# cruceta ni A/B, y START y SONIDO van centrados, bajo el lema y encima del aviso; entrando al juego, cada mando a su sitio
var en_titulo := false
var tit_fila := Rect2()   # la fila de START y SONIDO en el título: el menú no se le sube encima
func mandos_titulo(on: bool) -> void:
	if en_titulo == on or oraculo:
		return
	en_titulo = on
	if not on:
		for kt in MANDOS_TACTILES:
			if botones.has(kt):
				botones[kt].visible = not solo_raton()
	ajusta()

func _zona_segura() -> Array:
	if ZONA_PRUEBA.size() == 4:
		return ZONA_PRUEBA
	if not OS.has_feature("mobile"):
		return [0.0, 0.0, 0.0, 0.0]
	var r := Rect2(DisplayServer.get_display_safe_area())
	var v := Rect2(Vector2(DisplayServer.window_get_position()), get_viewport_rect().size)
	return [maxf(0, r.position.x - v.position.x), maxf(0, v.end.x - r.end.x), maxf(0, r.position.y - v.position.y), maxf(0, v.end.y - r.end.y)]

# px de pantalla por px CSS: por los ppp del móvil y, si el sistema no los da bien (escritorio, Xvfb), como un móvil en
# horizontal, que mide 360-430 px CSS de alto
func _dp(antes := false) -> float:
	if Datos.CAL and es_movil() and not antes:   # 1.57: en el móvil (y la tableta), por los ppp de verdad: los mandos, en mm, del tamaño del pulgar
		var dpi: float = DPI_PRUEBA if DPI_PRUEBA > 0 else float(DisplayServer.screen_get_dpi())
		var hh: float = get_viewport_rect().size.y
		if dpi >= 100:
			return clampf(dpi / 160.0, hh / 1000.0, hh / 280.0)
	return maxf(1.0, maxf(DisplayServer.screen_get_dpi() / 160.0, get_viewport_rect().size.y / 430.0))

func ajusta() -> void:
	if oraculo:
		return
	var V := get_viewport_rect().size
	var dp := _dp()
	var z := _zona_segura()
	var zl: float = z[0]
	var zr: float = z[1]
	var zt: float = z[2]
	var zb: float = z[3]
	var rim := roundf(clampf(minf(V.x, V.y) * .008, 2 * dp, 5 * dp))
	var w := V.x - zl - zr - 2 * rim
	var h := V.y - zt - zb - 2 * rim
	var s := h / SH
	var k := floorf(s)
	if k >= 2 and (k >= s * .94 or Datos.CAL):   # R11: con CAL, siempre entera (a 720p, 3 y no 3,93: los píxeles no bailan), con borde
		s = k
	elif Datos.CAL and k >= 1:   # 0.52 (lo pidió el usuario: «cuadrados todos los píxeles»): también en una ventana pequeña
		s = k
	var nsw := clampi(int(floor(w / s / 2)) * 2, 240, SW_MAX)
	if nsw * s > w:
		s = w / nsw
		if Datos.CAL and floorf(s) >= 1:   # 0.52: estrecha (más alta que ancha), entera y con borde
			s = floorf(s)
	u = s
	if nsw != SW:
		SW = nsw
		sv.size = Vector2i(SW, SH)
	var cw := floorf(SW * s)
	var ch := floorf(SH * s)
	var x := roundf(zl + rim + (w - cw) / 2)
	var y := roundf(zt + rim + (h - ch) / 2)
	scr = Rect2(x, y, cw, ch)
	pantalla.position = Vector2(x, y)
	pantalla.size = Vector2(cw, ch)
	# mandos en mm (geo_mandos): se calculan en px CSS, como el HTML, y se pasan a px de pantalla
	var us_min := minf(s, maxf(s * .5, 1.3 * dp))
	var G: Dictionary = geo_mandos(V.x / dp, V.y / dp, zl / dp, zr / dp, zt / dp, zb / dp, 120 * us_min / dp)
	if Datos.CAL and es_movil():   # 1.57: en el móvil y la tableta (táctiles), por los pulgares, y nunca más pequeños que los de antes
		var da := _dp(true)
		var Ga: Dictionary = G if da == dp else geo_mandos(V.x / da, V.y / da, zl / da, zr / da, zt / da, zb / da, 120 * minf(s, maxf(s * .5, 1.3 * da)) / da)
		var fmin := maxf(Ga.A.size.x / (PUL.ab * MM), Ga.cruz.size.x / (PUL.cruz * MM)) * da / dp
		G = geo_pulgar(V.x / dp, V.y / dp, zl / dp, zr / dp, zt / dp, zb / dp, 120 * us_min / dp, fmin)
	pulgar_f = G.get("f", 1.0)
	for n in ["dpad", "cruz", "ab", "A", "B", "start", "movil", "sonido"]:
		G[n] = Rect2(G[n].position * dp, G[n].size * dp)
	if Datos.PLAY and aj.get("zurdo", false):   # U5: ZURDO, la cruceta a la derecha y A/B a la izquierda (en espejo)
		for n in ["dpad", "cruz", "ab", "A", "B", "start", "movil"]:
			var r: Rect2 = G[n]
			G[n] = Rect2(V.x - r.end.x, r.position.y, r.size.x, r.size.y)
	var kp: float = G.k * dp
	us = clampf(G.med * dp / 120, us_min, s)
	if Datos.CAL and us >= 1:   # 0.52 (lo pidió el usuario: «cuadrados todos los píxeles»): la UI (cajas, retratos, iconos), a un número entero de píxeles por punto
		us = clampf(floorf(us), 1, maxf(1, floorf(s)))   # hacia abajo: el escenario de 240 us cabe entre los mandos
	if solo_raton():   # sin cruceta ni A/B a los lados, el escenario de diálogos y menús, a la escala de la pantalla
		us = maxf(1, floorf(s)) if Datos.CAL else s
	uiw = minf(cw, roundf(240 * us))
	zona_cruz = Rect2() if solo_raton() else G.dpad
	zona_ab = Rect2() if solo_raton() else G.ab
	cruz = G.cruz
	var a: float = cruz.size.x / 3
	# (lo pidió el usuario: «más ergonómicos, más espaciadas las flechas del cuadrado del medio»): cada flecha, una tecla suelta
	# con sus cuatro esquinas redondas, separada del cuadrado del medio por CRUZ_HUECO del brazo; el toque sigue siendo por ángulo
	var g: float = roundf(a * CRUZ_HUECO)
	for b in ["up", "down", "left", "right"]:
		_estilo(botones[b], Color(24 / 255.0, 28 / 255.0, 34 / 255.0, .5), Color(70 / 255.0, 80 / 255.0, 96 / 255.0, .75), Color(1, 1, 1, .22), kp * 1.6, kp * 2.4, "")
	var st := StyleBoxFlat.new()
	st.bg_color = Color(24 / 255.0, 28 / 255.0, 34 / 255.0, .35)
	st.border_color = Color(1, 1, 1, .14)
	st.set_border_width_all(maxi(1, roundi(1.5 * _dp())))
	st.set_corner_radius_all(roundi(kp * 1.2))
	botones.mid.add_theme_stylebox_override("panel", st)
	# 0.72: los mandos se leían según lo que tuvieran detrás (la B sobre la pared del piso daba 3,3:1 y sobre el negro 12:1): el
	# relleno, más opaco, y el canto blanco, más marcado, para que el glifo se lea también sobre un fondo claro
	var ma: float = MANDO_ALFA if Datos.CAL else .55
	var mc: float = MANDO_CANTO if Datos.CAL else .22
	for b in ["A", "B"]:
		_estilo(botones[b], Color(109 / 255.0, 44 / 255.0, 75 / 255.0, ma), Color(154 / 255.0, 74 / 255.0, 114 / 255.0, .9), Color(1, 210 / 255.0, 230 / 255.0, maxf(.4, mc)), G.A.size.x / 2, kp * 3.8, "")
	# 1.61.1 (lo pidió el usuario: «subí el contraste de START y SONIDO»): el relleno, casi negro y opaco, y el canto
	# blanco, más marcado: el botón se separa del asfalto y de la pared clara, y el texto blanco queda a 15:1
	for b in ["START", "MOVIL", "SONIDO"]:   # i18n-no
		_estilo(botones[b], Color(10 / 255.0, 14 / 255.0, 20 / 255.0, maxf(ma, .9)), Color(70 / 255.0, 80 / 255.0, 96 / 255.0, .75), Color(1, 1, 1, maxf(mc, .8)), kp * 3.5, kp * 2.6, "")
	# después de la letra: un botón no encoge por debajo de lo que pide la letra que tenía (de una ventana más grande)
	_pon(botones.up, cruz.position + Vector2(a, 0), Vector2(a, a - g))
	_pon(botones.left, cruz.position + Vector2(0, a), Vector2(a - g, a))
	_pon(botones.right, cruz.position + Vector2(a * 2 + g, a), Vector2(a - g, a))
	_pon(botones.down, cruz.position + Vector2(a, a * 2 + g), Vector2(a, a - g))
	_pon(botones.mid, cruz.position + Vector2(a + g, a + g), Vector2(a - 2 * g, a - 2 * g))
	_pon(botones.A, G.A.position, G.A.size)
	_pon(botones.B, G.B.position, G.B.size)
	_pon(botones.START, G.start.position, G.start.size)
	_pon(botones.MOVIL, G.movil.position, G.movil.size)
	_pon(botones.SONIDO, G.sonido.position, G.sonido.size)
	# escenario de diálogos: 240 us centrado, debajo de SONIDO si le cae encima
	var ux := x + cw / 2 - uiw / 2
	ut = 0.0
	var so: Rect2 = G.sonido
	if so.position.x < ux + uiw and so.end.y > y:
		ut = roundf(so.end.y - y + kp * 1.5)
	# el rótulo del título (LANDRACE HUNTERS en dos líneas, el sprite de 164 u con su sombra; al doble, 328) baja si SONIDO le
	# pisa la esquina (--tt en el HTML), desde ye: la escena de 240 × 160, abajo. El medio ancho sale del rótulo de verdad, con
	# su escala: con 73 u, SONIDO se le metía en la esquina
	var ye := y + ch - 160 * s
	var lw := 82.0
	var lg := _tit_logo()
	if lg[0] != null:
		lw = (lg[0] as Texture2D).get_width() * int(lg[1]) * .5
	tt = maxf(4 * s, roundf(so.end.y - ye + kp * 1.5)) if so.position.x < x + cw / 2 + lw * s and so.end.y > ye + 4 * s and not en_titulo else 4 * s
	# caja de vida del jugador en el combate (bP, abajo a la derecha de la escena, ~46 u de alto): a la izquierda de A, B y START
	# si le caen encima (--bpr en el HTML)
	var er := x + cw / 2 + 120 * s
	var bb := y + ch - 49 * s
	bp_r = 6 * s
	for n in ["A", "B", "start", "cruz"]:
		var r: Rect2 = G[n]
		if r.position.y < bb + kp and r.end.y > bb - 46 * s - kp:
			bp_r = maxf(bp_r, er - r.position.x + kp)
	bp_r = roundf(minf(bp_r, 130 * s))
	# con CAL (el combate en su lado: el enemigo arriba a la izquierda y el protagonista abajo a la derecha), las dos cajas de vida,
	# una encima de otra, arriba a la derecha (de 4 a 84 u): a la izquierda de SONIDO, START, MÓVIL, A o B si les caen encima
	be_r = 6 * s
	# 0.72: el botón MÓVIL solo se ve andando por el mapa (en el combate está oculto), así que las cajas ya no se apartan de él
	for n in (["sonido", "start", "A", "B"] if Datos.CAL else ["sonido", "start", "movil", "A", "B"]):
		var r: Rect2 = G[n]
		if r.position.y < ye + 84 * s + kp and r.end.y > ye + 4 * s - kp and r.end.x > er - 110 * s and r.position.x < er:
			be_r = maxf(be_r, er - r.position.x + kp)
	be_r = roundf(minf(be_r, 130 * s))
	for n in [fade_el, wipe, endcard]:
		_pon(n, scr.position, scr.size)
	_pon(escena, Vector2(x + cw / 2 - 120 * u, ye), Vector2(240 * u, 160 * u))
	_pon(titulo, Vector2.ZERO, escena.size)
	tit_fila = Rect2()
	if en_titulo:   # 1.62: START y SONIDO, uno al lado del otro y centrados, bajo el lema
		_tit_fila_pon()
		if _tit_cabe(m_items.size()):   # 1.61.1: si el menú no cabe, el bloque sube y la fila se recoloca
			_tit_fila_pon()
		for kt in MANDOS_TACTILES:
			if botones.has(kt):
				botones[kt].visible = false
	mandos_raton()
	_estilos()
	if menu_redraw.is_valid():
		menu_redraw.call()
	_coloca()

# mandos en mm para el pulgar en reposo (geoMandos en 06b-pantalla, mismos números): en px CSS, con los rectángulos redondeados igual
const MM := 160 / 25.4
func geo_mandos(W: float, H: float, il: float, ir: float, it: float, ib: float, med: float) -> Dictionary:
	var c := (W + il - ir) / 2
	var ocupa := func(f: float) -> Array:
		var s := f * MM
		var m := f * f * f * MM
		return [il + 4 * m + 25 * s + 2, ir + 6.75 * m + 23.86 * s + 2, ib + 35.25 * s + it + 10 * s + MM]
	var cabe := func(o: Array) -> bool: return o[0] + med <= c and o[1] + med <= W - c and o[2] <= H
	var f := 1.0
	while f > .3 and not cabe.call(ocupa.call(f)):
		f -= .005
	var o: Array = ocupa.call(f)
	var s := f * MM
	var m := f * f * f * MM
	var R := func(x: float, y: float, w: float, h: float) -> Rect2: return Rect2(Datos.jsround(x), Datos.jsround(y), Datos.jsround(w), Datos.jsround(h))
	var cx := il + 4 * m + 12 * s
	var cy := H - ib - 18 * s
	var dx := maxf(il, cx - 15 * s)
	var dy := cy - 15 * s
	var ax := W - ir - 6.75 * m - 5.25 * s
	var ay := H - ib - 19 * s
	var bx := ax - 12.361 * s
	var by := ay + 6.573 * s
	var abx := bx - 6.25 * s
	var aby := ay - 7.75 * s
	var abr := minf(W - ir, ax + 7.75 * s)
	var abb := minf(H - ib, by + 7.75 * s)
	var stx := minf(ax, W - ir - 8 * s)
	return {"f": f, "k": s, "med": minf(c - o[0], W - o[1] - c),
		"dpad": R.call(dx, dy, cx + 13 * s - dx, minf(H - ib, cy + 15 * s) - dy), "cruz": R.call(cx - 12 * s, cy - 12 * s, 24 * s, 24 * s),
		"ab": R.call(abx, aby, abr - abx, abb - aby), "A": R.call(ax - 5.25 * s, ay - 5.25 * s, 10.5 * s, 10.5 * s), "B": R.call(bx - 5.25 * s, by - 5.25 * s, 10.5 * s, 10.5 * s),
		"start": R.call(stx - 7.5 * s, ay - 16.25 * s, 15 * s, 7 * s), "movil": R.call(cx - 7.5 * s, cy - 23 * s, 15 * s, 7 * s), "sonido": R.call(W - ir - 4.5 * m - 15 * s, it + 3 * s, 15 * s, 7 * s)}

# (lo pidió el usuario: «que sean lo mejor para jugar con el móvil en horizontal, estudiando en qué zonas caen los dedos»): los
# mandos donde descansan los pulgares con el móvil cogido con las dos manos, en mm desde el canto de verdad del móvil (el pulgar no sabe
# de muescas) y sin salirse de la zona segura (muesca, isla, esquinas redondas, la barra de inicio de iOS):
#   - el pulgar apoya a unos 25 mm del canto y 20-30 mm del borde de abajo; gira desde la base (la esquina de abajo), así que A y B van
#     en diagonal, siguiendo su arco: B más abajo y hacia dentro, A más arriba y hacia fuera
#   - nada a menos de PUL.canto mm del canto de los lados (el gesto de Atrás de Android nace ahí) ni de PUL.abajo del de abajo (la barra
#     de inicio de iOS y los gestos de Android)
#   - teclas de 10 mm en la cruz (30 mm entera) y de 14 mm en A y B (Android pide 48 dp ≈ 7,6 mm e iOS 44 pt ≈ 7 mm; en un juego,
#     más), separadas para no pisar dos; y el toque, en una zona mayor que el dibujo (ZONA)
#   - START y MÓVIL, menos usados, juntos encima de A y B (MÓVIL al lado de START o, en una pantalla más cuadrada, encima), fuera del arco de descanso (a la izquierda, arriba, va el recuadro del HUD);
#     SONIDO, arriba a la derecha
# Si no cabe al lado de la escena de diálogos (un móvil pequeño), primero se arriman al canto (hasta su margen) y después encogen,
# hasta PUL.min (nunca por debajo de los de antes, geo_mandos: en la tableta salen más grandes, fmin); si ni así, se quedan en PUL.min y la caja del texto queda un poco por debajo de ellos
const PUL := {"cruz": 30.0, "cx": 25.0, "cy": 24.0, "ab": 14.0, "ax": 18.0, "ay": 28.0, "bdx": -17.5, "bdy": 8.5, "canto": 9.0, "abajo": 8.0,
	"tecla": [17.0, 9.0], "zona": 7.0, "min": 0.8}
var pulgar_f := 1.0   # el tamaño de los mandos por los pulgares (1: el de PUL)
func geo_pulgar(W: float, H: float, il: float, ir: float, it: float, ib: float, med: float, fmin := 0.0) -> Dictionary:
	var c := (W + il - ir) / 2
	var mide := func(f: float, fp: float, pila := false) -> Dictionary:   # f, el tamaño; fp, lo lejos del canto (1: donde descansa el pulgar; 0: al margen)
		var s := f * MM
		var hc: float = PUL.cruz * s / 2
		var ha: float = PUL.ab * s / 2
		var tw: float = PUL.tecla[0] * s
		var th: float = PUL.tecla[1] * s
		# la cruz: a cx del canto, sin pasar del margen del canto ni de la zona segura
		var mi := maxf(PUL.canto * MM, il + 2 * MM) + hc
		var cx := maxf(lerpf(mi, PUL.cx * MM, fp), mi)
		var ab := minf(H - PUL.abajo * MM, H - ib - 2 * MM) - hc
		var cy := minf(lerpf(ab, H - PUL.cy * MM, fp), ab)
		var md := minf(W - PUL.canto * MM, W - ir - 2 * MM) - ha
		var ax := minf(lerpf(md, W - PUL.ax * MM, fp), md)
		var aa := minf(H - PUL.abajo * MM, H - ib - 2 * MM) - ha - PUL.bdy * s
		var ay := minf(lerpf(aa, H - PUL.ay * MM, fp), aa)
		var bx: float = ax + PUL.bdx * s
		var by: float = ay + PUL.bdy * s
		var st := Vector2(ax - 2 * s, ay - ha - 4 * s - th / 2)
		var mv := Vector2(st.x, st.y - th - 3 * s) if pila else Vector2(st.x - tw - 3 * s, st.y)   # al lado de START o, si no cabe, encima
		var so := Rect2(W - ir - 3 * s - tw, it + 3 * s, tw, th)
		return {"s": s, "hc": hc, "ha": ha, "tw": tw, "th": th, "cx": cx, "cy": cy, "ax": ax, "ay": ay, "bx": bx, "by": by, "mv": mv, "st": st, "so": so,
			"izq": cx + hc + 2 * s, "der": W - minf(bx - ha, mv.x - tw / 2) + 2 * s, "arriba": mv.y - th / 2}
	var cabe := func(g: Dictionary) -> bool:
		return g.izq + med <= c and g.der + med <= W - c and g.arriba >= it + 1 * MM and g.arriba >= g.so.end.y + 2.5 * MM
	var f := maxf(1.0, fmin)
	var fp := 1.0
	var prueba := func(f: float, fp: float) -> Dictionary:   # MÓVIL al lado de START y, si así no cabe, encima
		var g1: Dictionary = mide.call(f, fp)
		return g1 if cabe.call(g1) else mide.call(f, fp, true)
	var g: Dictionary = prueba.call(f, fp)
	while fp > 0 and not cabe.call(g):
		fp = maxf(0, fp - .05)
		g = prueba.call(f, fp)
	while f > maxf(PUL.min, fmin) + .001 and not cabe.call(g):
		f -= .01
		g = prueba.call(f, fp)
	var s: float = g.s
	var R := func(x: float, y: float, w: float, h: float) -> Rect2: return Rect2(Datos.jsround(x), Datos.jsround(y), Datos.jsround(w), Datos.jsround(h))
	var z: float = PUL.zona * s
	var hc: float = g.hc
	var ha: float = g.ha
	var ab := Rect2(minf(g.ax, g.bx) - ha - z, g.ay - ha - z, absf(g.ax - g.bx) + 2 * ha + 2 * z, g.by - g.ay + 2 * ha + 2 * z)
	var m: float = minf(c - g.izq, W - g.der - c)
	var lim := maxf(0, minf(med, m))   # las zonas, sin entrar en el escenario de diálogos
	ab = ab.intersection(Rect2(c + lim, g.st.y + g.th / 2 + 1 * s, W - c - lim, H))   # y por debajo de START y MÓVIL (la zona manda al tocar)
	var dp := Rect2(g.cx - hc - z, g.cy - hc - z, 2 * hc + 2 * z, 2 * hc + 2 * z).intersection(Rect2(0, 0, c - lim, H))
	return {"f": f, "k": s, "med": m,
		"dpad": R.call(dp.position.x, dp.position.y, dp.size.x, dp.size.y), "cruz": R.call(g.cx - hc, g.cy - hc, 2 * hc, 2 * hc),
		"ab": R.call(ab.position.x, ab.position.y, ab.size.x, ab.size.y), "A": R.call(g.ax - ha, g.ay - ha, 2 * ha, 2 * ha), "B": R.call(g.bx - ha, g.by - ha, 2 * ha, 2 * ha),
		"start": R.call(g.st.x - g.tw / 2, g.st.y - g.th / 2, g.tw, g.th), "movil": R.call(g.mv.x - g.tw / 2, g.mv.y - g.th / 2, g.tw, g.th),
		"sonido": R.call(g.so.position.x, g.so.position.y, g.so.size.x, g.so.size.y)}

# rectángulo del escenario .ui (en px de pantalla)
# Lo que queda libre del lienzo (en píxeles del juego) por encima del cuadro del texto, para centrar ahí el calendario y el mapa
func alto_libre() -> int:
	if oraculo or not dlg.visible or u <= 0:
		return SH - 47
	var arriba: float = dlg_nm.position.y if dlg_nm.visible else dlg.position.y
	if retrato.visible:
		arriba = minf(arriba, retrato_marco.position.y)
	if dlg_sal.visible:
		arriba = minf(arriba, dlg_sal.position.y)
	return clampi(int(floor((arriba - scr.position.y) / u)) - 1, 40, SH)

func ui_rect() -> Rect2:
	return Rect2(scr.position.x + scr.size.x / 2 - uiw / 2, scr.position.y + ut, uiw, scr.size.y - ut)

func _pon(c: Control, p: Vector2, s: Vector2) -> void:
	c.position = p
	c.size = s

# la caja del HTML (.box): borde #46749a de 2 u, filete interior #a9d2ec de 1,5 u y fondo #f8f8f0, esquinas de 4 u
class Caja extends StyleBox:
	var capas := []
	func _init(k: float) -> void:
		for c in [[LINEA, 0.0, 4.0], [LINEA2, 2.0, 2.0], [BOX, 3.5, 1.0]]:
			var b := StyleBoxFlat.new()
			b.bg_color = c[0]
			b.set_corner_radius_all(roundi(c[2] * k))
			b.anti_aliasing = false
			capas.append([b, c[1] * k, roundi(c[2] * k)])
	# la esquina de arriba a la izquierda, cuadrada: solo esa, y solo donde el saliente del busto empalma con
	# el cuadro (lo dijo el usuario: «únicamente esa esquina… el reborde del Sprite no lo quites»). El redondeo
	# de las otras tres, y el de todas las demás cajas, se queda como estaba. Sin el suavizado de serie, que
	# corría medio píxel el canto del redondeo y metía medios tonos: de ahí la muesca de la unión
	func esq_recta(si: bool) -> void:
		for c in capas:
			c[0].set_corner_radius(CORNER_TOP_LEFT, 0 if si else int(c[2]))
	func _draw(to_canvas_item: RID, rect: Rect2) -> void:
		for c in capas:
			c[0].draw(to_canvas_item, rect.grow(-c[1]))

# Lo pidió el usuario («que haga como el contorno por encima y por el lado izquierdo y derecho de la
# foto, del sprite de la persona también»): el saliente por el que el contorno sube a rodear el busto que
# asoma del cuadro. Las tres capas de la caja, sin canto de abajo, y cada una acaba donde empieza su igual
# del canto de arriba del cuadro, que sigue de largo: la línea y el filete, a 2 u del pie (ahí doblan a la
# derecha por el canto del cuadro); el fondo, al pie del rect (3,5 u), que es lo que tapa ese canto por
# dentro del hueco. Así cada vertical se junta con su horizontal y el ángulo sale de 90°, sin muesca ni
# entrante (lo dijo el usuario: «la esquina y el ángulo tiene que ser de 90 grados… no como la mini entrada esa»).
class Saliente extends StyleBox:
	var capas := []
	func _init(k: float) -> void:
		# esquinas de 90° y sin suavizado: el redondeo y el antialias dejaban medios tonos y una muesca en
		# la unión con el cuadro (lo dijo el usuario: «la esquina y el ángulo tiene que ser de 90 grados»).
		# Cada capa acaba en la fila de su igual del canto de arriba del cuadro, que sigue de largo: la línea
		# a 2 u del pie (donde empieza el filete), el filete y el fondo al pie del rect. Así cada vertical
		# empalma con su horizontal y el ángulo sale de 90°, sin muesca ni entrante
		for c in [[LINEA, 0.0, SAL_PIE - 2.0], [LINEA2, 2.0, 0.0], [BOX, 3.5, 0.0]]:
			var b := StyleBoxFlat.new()
			b.bg_color = c[0]
			b.anti_aliasing = false
			capas.append([b, c[1] * k, c[2] * k])
	func _draw(to_canvas_item: RID, rect: Rect2) -> void:
		for c in capas:
			var g: float = c[1]
			c[0].draw(to_canvas_item, Rect2(rect.position + Vector2(g, g), Vector2(rect.size.x - 2 * g, rect.size.y - g - c[2])))

func caja(k: float, py: float, px: float) -> StyleBox:
	var b := Caja.new(k)
	b.content_margin_left = (px + 2) * k
	b.content_margin_right = (px + 2) * k
	b.content_margin_top = (py + 2) * k
	b.content_margin_bottom = (py + 2) * k
	return b

func plana(c: Color, r: float, py := 0.0, px := 0.0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = c
	s.set_corner_radius_all(roundi(r))
	s.content_margin_left = px
	s.content_margin_right = px
	s.content_margin_top = py
	s.content_margin_bottom = py
	return s

func pon_letra(l: Control, f: Font, px: float, c: Color, alto := 0.0, sombra := true) -> void:
	l.add_theme_font_override("font" if l is Label or l is LineEdit else "normal_font", f)
	l.add_theme_font_size_override("font_size" if l is Label or l is LineEdit else "normal_font_size", maxi(5, roundi(px)))
	l.add_theme_color_override("font_color" if l is Label or l is LineEdit else "default_color", c)
	if sombra:
		l.add_theme_color_override("font_shadow_color", SOMBRA)
		l.add_theme_constant_override("shadow_offset_x", maxi(1, roundi(px * .08)))
		l.add_theme_constant_override("shadow_offset_y", maxi(1, roundi(px * .08)))
	if alto and l is Label:
		l.add_theme_constant_override("line_spacing", roundi(alto - f.get_height(maxi(5, roundi(px)))))

func _estilos() -> void:
	# con Ribera Pixel, el texto del diálogo pide aire: más margen en la caja, el cuerpo medio punto menor
	# y el interlineado un poco mayor, para que no se coma el recuadro (lo pidió el usuario)
	dlg.add_theme_stylebox_override("panel", caja(us, 11, 12) if Datos.CAL else caja(us, 6, 10))
	var ft := fs_txt((9.5 if Datos.CAL else 10.0) * us)
	pon_letra(dlg_txt, letra, ft, INK, (14.5 if Datos.CAL else 13.5) * us * ft / (10 * us))
	# 0.74: el texto, centrado en la caja (su alto lo manda el busto, y se apoyaba arriba)
	dlg_txt.vertical_alignment = VERTICAL_ALIGNMENT_CENTER if Datos.CAL else VERTICAL_ALIGNMENT_TOP
	dlg_txt.size_flags_vertical = Control.SIZE_EXPAND_FILL if Datos.CAL else Control.SIZE_FILL
	dlg_sal.add_theme_stylebox_override("panel", Saliente.new(us))
	dlg_nm.add_theme_stylebox_override("panel", plana(LINEA, 3 * us, 2.5 * us, 5 * us))
	pon_letra(dlg_nm_txt, negrita, 8 * us, Color.WHITE, 0, false)
	caja_menu = caja(us, 5, 7)
	menu_box.add_theme_stylebox_override("panel", StyleBoxEmpty.new() if menu_box.get_meta("cls", "") == "titulo" else caja_menu)
	toast_box.add_theme_stylebox_override("panel", caja(us, 2, 4) if Datos.CAL else caja(us, 4, 10))   # 0.52: sin aire de más
	var fo := fs_txt(9 * us)
	pon_letra(toast_txt, letra, fo, INK)
	toast_txt.add_theme_font_override("bold_font", negrita)
	toast_txt.add_theme_constant_override("line_separation", roundi(12 * us * fo / (9 * us) - letra.get_height(roundi(fo))))
	hud.add_theme_stylebox_override("panel", plana(Color(16 / 255.0, 28 / 255.0, 22 / 255.0, .78), HUD_R * u, HUD_PV * u, HUD_PH * u))
	hud_txt.add_theme_font_override("normal_font", negrita)
	hud_txt.add_theme_font_size_override("normal_font_size", maxi(5, roundi(HUD_FS * u)))
	hud_txt.add_theme_color_override("default_color", Color("#eef8f0"))
	hud_txt.add_theme_constant_override("line_separation", roundi(HUD_LH * u - negrita.get_height(roundi(HUD_FS * u))))
	hud_bar.custom_minimum_size = Vector2(0, HUD_LH * u)
	vc_info.add_theme_stylebox_override("panel", caja(u, 3, 4))
	for b in [bE, bP]:
		b.add_theme_stylebox_override("panel", caja(u, 3, 6))
	name_box.add_theme_stylebox_override("panel", caja(us, 8, 10))
	var nc: VBoxContainer = name_box.get_child(0)
	nc.add_theme_constant_override("separation", roundi(5 * us))
	pon_letra(nc.get_child(0), letra, 9 * us, INK)
	pon_letra(name_in, letra, 12 * us, INK, 0, false)
	name_in.custom_minimum_size = Vector2(110 * us, 0)
	pon_letra(nc.get_child(2), letra, 7 * us, GRIS, 0, false)
	import_box.add_theme_stylebox_override("panel", caja(us, 8, 10))
	var ic: VBoxContainer = import_box.get_child(0)
	ic.add_theme_constant_override("separation", roundi(5 * us))
	pon_letra(ic.get_child(0), letra, 9 * us, INK)
	pon_letra(import_te, letra, 7 * us, INK, 0, false)
	import_te.custom_minimum_size = Vector2(160 * us, 40 * us)
	pon_letra(import_pegar, letra, 8 * us, INK, 0, false)
	import_pegar.custom_minimum_size = Vector2(48 * us, 16 * us)
	pon_letra(import_small, letra, 7 * us, GRIS, 0, false)
	_lector_estilo()
	if endcard.visible:
		_pinta_endcard()
	if vc_info.visible:
		vc_info_pinta()
	if bE.visible:
		bhud()

func _mandos() -> void:
	for b in [["up", ""], ["down", ""], ["left", ""], ["right", ""], ["A", "A"], ["B", "B"], ["START", "START"], ["MOVIL", K("MÓVIL")], ["SONIDO", K("SONIDO")]]:   # START: igual en los dos idiomas · i18n-no
		var n := Button.new()
		n.text = I18n.v(b[1])
		if b[1] == "":
			var dir: String = b[0]
			n.draw.connect(func():
				var c := n.size / 2
				var r := n.size.x * .16
				var v: Vector2 = {"up": Vector2(0, -1), "down": Vector2(0, 1), "left": Vector2(-1, 0), "right": Vector2(1, 0)}[dir]
				var t := Vector2(-v.y, v.x)
				n.draw_colored_polygon(PackedVector2Array([c + v * r, c - v * r * .7 + t * r, c - v * r * .7 - t * r]), Color(1, 1, 1, .88)))
		n.focus_mode = Control.FOCUS_NONE
		n.add_theme_font_override("font", negrita)
		n.add_theme_color_override("font_color", Color(1, 1, 1, .88))
		n.add_theme_color_override("font_pressed_color", Color(1, 1, 1, .95))
		n.add_theme_color_override("font_hover_color", Color(1, 1, 1, .88))
		n.add_theme_color_override("font_hover_pressed_color", Color(1, 1, 1, .95))
		n.toggle_mode = true
		n.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(n)
		botones[b[0]] = n
	var mid := Panel.new()
	mid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(mid)
	botones.mid = mid

func _estilo(n: Button, bg: Color, on: Color, borde: Color, r: float, px: float, lado: String) -> void:
	for e in [["normal", bg], ["hover", bg], ["pressed", on], ["hover_pressed", on], ["disabled", bg]]:
		var s := StyleBoxFlat.new()
		s.bg_color = e[1]
		s.border_color = borde
		s.set_border_width_all(maxi(1, roundi(1.5 * _dp())))
		s.set_corner_radius_all(roundi(r))
		match lado:
			"up":
				s.corner_radius_bottom_left = 0
				s.corner_radius_bottom_right = 0
			"down":
				s.corner_radius_top_left = 0
				s.corner_radius_top_right = 0
			"left":
				s.corner_radius_top_right = 0
				s.corner_radius_bottom_right = 0
			"right":
				s.corner_radius_top_left = 0
				s.corner_radius_bottom_left = 0
		if Datos.CAL:
			# 0.74 (lo pidió el usuario: «todos los textos, centrados»): Ribera Pixel dibuja la mayúscula
			# arriba de la caja de línea (no tiene minúsculas con descendente en estos rótulos) y el píxel de
			# separación cuelga a la derecha, así que el texto quedaba ~1 px de rejilla alto y medio a la
			# izquierda; se compensa con el margen de la caja, que es lo que Godot usa para centrarlo
			s.content_margin_top = BOTON_M + 2.0 * BOTON_DY * px
			s.content_margin_bottom = BOTON_M
			s.content_margin_left = BOTON_M + 2.0 * BOTON_DX * px
			s.content_margin_right = BOTON_M
		n.add_theme_stylebox_override(e[0], s)
	n.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	n.add_theme_font_size_override("font_size", maxi(8, roundi(px)))

# ---------- entrada (06-controles) ----------
const TECLAS := {KEY_UP: "up", KEY_DOWN: "down", KEY_LEFT: "left", KEY_RIGHT: "right", KEY_W: "up", KEY_S: "down", KEY_A: "left", KEY_D: "right",
	KEY_Z: "A", KEY_SPACE: "A", KEY_ENTER: "A", KEY_KP_ENTER: "A", KEY_J: "A", KEY_X: "B", KEY_ESCAPE: "B", KEY_BACKSPACE: "B", KEY_K: "B", KEY_SHIFT: "B",
	KEY_M: "START", KEY_TAB: "START", KEY_P: "MOVIL"}   # i18n-no
const DIRS := ["up", "down", "left", "right"]
# en el ordenador (lo pidió el usuario: «los botones A y B, el clic izquierdo y el derecho»): el izquierdo que no cae en un mando,
# un menú ni el diálogo (esos lo atienden antes) es A; el derecho es B en cualquier sitio (_input, antes que los menús); el ratón
# que Godot imita con un dedo, no
const RATON := {MOUSE_BUTTON_LEFT: "A", MOUSE_BUTTON_RIGHT: "B"}
func _raton(e: InputEventMouseButton) -> void:
	var b: String = RATON[e.button_index]
	get_viewport().set_input_as_handled()
	set_held(b, e.pressed)
	if e.pressed:
		press(b)

func set_held(b: String, v: bool) -> void:
	if held.has(b):
		held[b] = v
		if b in DIRS:
			dir_order.erase(b)
			if v:
				dir_order.append(b)

# R14: el mando de juego (la cruceta o el stick izquierdo, A/B, START y Y = MÓVIL)
const BOTONES_JOY := {JOY_BUTTON_DPAD_UP: "up", JOY_BUTTON_DPAD_DOWN: "down", JOY_BUTTON_DPAD_LEFT: "left", JOY_BUTTON_DPAD_RIGHT: "right",
	JOY_BUTTON_A: "A", JOY_BUTTON_B: "B", JOY_BUTTON_START: "START", JOY_BUTTON_BACK: "B", JOY_BUTTON_Y: "MOVIL"}   # i18n-no
var stick := ""
func _joy(e: InputEvent) -> void:
	if (name_box.visible and name_in.has_focus()) or (import_box.visible and import_te.has_focus()):
		return
	if e is InputEventJoypadButton and BOTONES_JOY.has(e.button_index):
		var b: String = BOTONES_JOY[e.button_index]
		get_viewport().set_input_as_handled()
		set_held(b, e.pressed)
		if e.pressed:
			press(b)
	elif e is InputEventJoypadMotion and (e.axis == JOY_AXIS_LEFT_X or e.axis == JOY_AXIS_LEFT_Y):
		var v := Vector2(Input.get_joy_axis(e.device, JOY_AXIS_LEFT_X), Input.get_joy_axis(e.device, JOY_AXIS_LEFT_Y))
		var d := ""
		if v.length() > .5:
			d = ("right" if v.x > 0 else "left") if absf(v.x) > absf(v.y) else ("down" if v.y > 0 else "up")
		if d != stick:
			if stick != "":
				set_held(stick, false)
			stick = d
			if d != "":
				set_held(d, true)
				press(d)

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventJoypadButton or e is InputEventJoypadMotion:
		_joy(e)
		return
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and e.device != InputEvent.DEVICE_ID_EMULATION:
		_raton(e)
		return
	if not (e is InputEventKey) or not TECLAS.has(e.keycode):
		return
	if (name_box.visible and name_in.has_focus()) or (import_box.visible and import_te.has_focus()):
		return
	var b: String = TECLAS[e.keycode]
	get_viewport().set_input_as_handled()
	if e.pressed:
		set_held(b, true)
		if e.echo and not b in DIRS:
			return
		press(b)
	else:
		set_held(b, false)

# los mandos con varios dedos a la vez, como los pointerdown del HTML: cada toque aprieta el mando que pisa hasta que se levanta.
# La cruceta, con un dedo: manda la flecha del ángulo desde el centro de la cruz (fuera de una zona muerta de 0,42 brazos) y, al
# deslizar sin levantarlo, pasa a la otra; A y B: el más cercano dentro de su zona. El ratón de verdad cuenta como un dedo más;
# el que Godot imita con el primer toque se descarta encima de los mandos
var dedos := {}
var dedos_cruz := {}   # dedo en la cruceta → flecha que aprieta ("" en la zona muerta)
var rep := {}     # mando → [id del retardo, id del intervalo]

func _input(e: InputEvent) -> void:
	if (name_box.visible or import_box.visible) and e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_ESCAPE:   # Esc = B en la caja de texto
		get_viewport().set_input_as_handled()
		press("B")
		return
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_RIGHT and e.device != InputEvent.DEVICE_ID_EMULATION:
		_raton(e)
		return
	var dedo = null
	if e is InputEventScreenTouch:
		dedo = e.index
	elif e is InputEventScreenDrag or (e is InputEventMouseMotion and e.device != InputEvent.DEVICE_ID_EMULATION):
		var d = e.index if e is InputEventScreenDrag else "raton"
		if dedos_cruz.has(d):
			get_viewport().set_input_as_handled()
			_cruz_a(d, e.position)
		return
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.device == InputEvent.DEVICE_ID_EMULATION:
			if zona_cruz.has_point(e.position) or mando_en(e.position) != "":
				get_viewport().set_input_as_handled()
			return
		dedo = "raton"
	else:
		return
	if e.pressed:
		if zona_cruz.has_point(e.position):
			get_viewport().set_input_as_handled()
			if Datos.CAL:   # 1.57: un dedo nuevo en la cruceta manda; el que se quedó colgado (sin soltar) se suelta
				for d0 in dedos_cruz.keys():
					if dedos_cruz[d0] != "":
						aprieta(dedos_cruz[d0], false)
				dedos_cruz.clear()
			if dedos_cruz.is_empty():
				dedos_cruz[dedo] = ""
				_cruz_a(dedo, e.position)
			return
		var k := mando_en(e.position)
		if k != "":
			get_viewport().set_input_as_handled()
			if Datos.CAL:   # 1.57: el mismo dedo (Android repite los números) o el mismo mando colgados, fuera
				if dedos.has(dedo) and dedos[dedo] != k:
					var k0: String = dedos[dedo]
					dedos.erase(dedo)
					if not dedos.values().has(k0):
						aprieta(k0, false)
				for d0 in dedos.keys():
					if dedos[d0] == k:
						dedos.erase(d0)
			dedos[dedo] = k
			aprieta(k, true)
	elif dedos_cruz.has(dedo):
		get_viewport().set_input_as_handled()
		var k: String = dedos_cruz[dedo]
		dedos_cruz.erase(dedo)
		if k != "":
			aprieta(k, false)
	elif dedos.has(dedo):
		get_viewport().set_input_as_handled()
		var k: String = dedos[dedo]
		dedos.erase(dedo)
		if not dedos.values().has(k):
			aprieta(k, false)

# Al deslizar de una flecha a la de al lado, la nueva tiene que ganar por CRUZ_HISTERESIS (unos 11° pasada la diagonal):
# el pulgar sobre la diagonal ya no hace zigzag
const CRUZ_HISTERESIS := 1.4
func dir_cruz(p: Vector2, actual: String) -> String:
	var v := p - cruz.get_center()
	if v.length() < cruz.size.x / 3 * .42:
		return actual
	var h := absf(v.x) > absf(v.y)
	if Datos.CAL and actual != "":
		var ah: bool = actual == "left" or actual == "right"
		if ah and not h and absf(v.y) < absf(v.x) * CRUZ_HISTERESIS:
			h = true
		elif not ah and h and absf(v.x) < absf(v.y) * CRUZ_HISTERESIS:
			h = false
	if h:
		return "left" if v.x < 0 else "right"
	return "up" if v.y < 0 else "down"

func _cruz_a(dedo, p: Vector2) -> void:
	var k: String = dedos_cruz[dedo]
	var n := dir_cruz(p, k)
	if n == k:
		return
	if k != "":
		aprieta(k, false)
	dedos_cruz[dedo] = n
	if n != "":
		aprieta(n, true)

func mando_en(p: Vector2) -> String:
	if zona_ab.has_point(p):
		return "A" if p.distance_to(botones.A.get_global_rect().get_center()) < p.distance_to(botones.B.get_global_rect().get_center()) else "B"
	# START, MÓVIL y SONIDO se tocan en 48 × 48 dp como poco (el mínimo de Android), aunque se vean más pequeños
	var m := 48 * _dp()
	for k in ["START", "MOVIL", "SONIDO"]:   # i18n-no
		var r: Rect2 = botones[k].get_global_rect()
		var gx := maxf(0, (m - r.size.x) / 2)
		var gy := maxf(0, (m - r.size.y) / 2)
		if botones[k].visible and (r.has_point(p) or r.grow_individual(gx, gy, gx, gy).has_point(p) and not tapa(p)):
			return k
	return ""

# lo que hay abierto en el escenario (menú, diálogo o lector) manda sobre el margen de 48 dp de los mandos
func tapa(p: Vector2) -> bool:
	for c in [menu_box, dlg, lector]:
		if c.visible and c.get_global_rect().has_point(p):
			return true
	return false

# apretar o soltar un mando; las flechas se repiten (320 ms y luego cada 110, con algo abierto), como en 06-controles
func aprieta(k: String, on: bool) -> void:
	botones[k].set_pressed_no_signal(on)
	if k == "SONIDO":
		if on:
			audio_init()
			set_sound(not sonido_on())
		return
	set_held(k, on)
	if on:
		vibra()
		press(k)
		if k in DIRS:
			var r := [0, 0]
			r[0] = M.timeout(func():
				r[1] = M.intervalo(func():
					if handlers.size():
						press(k), 110), 320)
			rep[k] = r
	elif rep.has(k):
		M.quita(rep[k][0])
		M.quita(rep[k][1])
		rep.erase(k)

# Un toque corto del vibrador al apretar un mando (OPCIONES → VIBRACIÓN), en el móvil
func vibra() -> void:
	if Datos.CAL and aj.get("vibra", true) and not oraculo and OS.has_feature("mobile"):
		Input.vibrate_handheld(12)

func suelta_todo() -> void:
	for d in dedos:
		aprieta(dedos[d], false)
	dedos.clear()
	for d in dedos_cruz:
		if dedos_cruz[d] != "":
			aprieta(dedos_cruz[d], false)
	dedos_cruz.clear()
	for b in held:
		held[b] = false
	dir_order.clear()

# texto a mano (1.11, pedirTexto de 07-interfaz): el nombre del jugador, de una planta o de una variedad propia. A (o Intro) acepta;
# B (o Esc) cancela y da null. Solo letras, números, espacio y # ' . - (limpiaTexto)
static func limpia_texto(s: String, mx: int) -> String:
	return RegEx.create_from_string("[^\\p{L}\\p{N} #'.\\-]").sub(s, "", true).strip_edges().substr(0, mx)

func pedir_texto(txt: String, ini := "", mx := 12, mayus := false, cancela := true, crudo := false):   # crudo (1.22): el texto tal cual (la partida importada)
	if gancho_pedir.is_valid():
		return gancho_pedir.call(txt, ini, mx, cancela)
	var pr := Motor.Prom.new()
	name_lbl.text = I18n.v(txt)
	name_small.text = I18n.v("Pulsa A para aceptar y B para cancelar") if cancela else I18n.v("Pulsa A para aceptar")
	name_mayus = mayus
	name_in.max_length = mx
	name_in.text = ini
	name_box.show()
	_coloca()
	name_in.grab_focus.call_deferred()
	push(func(b: String):
		if b == "A" or (b == "B" and cancela):
			var v = (name_in.text.strip_edges() if crudo else limpia_texto(name_in.text, mx)) if b == "A" else null
			name_box.hide()
			name_in.release_focus()
			pop()
			pr.res(v))
	return await Motor.espera(pr)

const IMPORTA_MAX := 1000000   # E9: una partida guardada no llega a 1 MB

# E9: el texto de la partida que se importa, en una caja de varias líneas; A carga, B cancela (null)
func pedir_partida(txt: String):
	if gancho_pedir.is_valid():
		return gancho_pedir.call(txt, "", IMPORTA_MAX, true)
	var pr := Motor.Prom.new()
	import_te.text = ""
	import_small.text = I18n.v("A: cargar · B: cancelar")
	import_box.show()
	_coloca()
	import_te.grab_focus.call_deferred()
	push(func(b: String):
		if b == "A" or b == "B":
			var v = import_te.text.strip_edges() if b == "A" else null
			if v != null and v.length() > IMPORTA_MAX:
				import_small.text = I18n.v("Demasiado largo para ser una partida.")
				return
			import_box.hide()
			import_te.release_focus()
			import_te.text = ""
			pop()
			pr.res(v))
	return await Motor.espera(pr)

# PEGAR: el portapapeles, solo al tocarlo (Android 12+ avisa de cada lectura)
func pegar_partida() -> void:
	if not DisplayServer.has_feature(DisplayServer.FEATURE_CLIPBOARD):
		return
	var t := DisplayServer.clipboard_get().strip_edges()
	if t.length() > IMPORTA_MAX:
		import_small.text = I18n.v("Demasiado largo para ser una partida.")
		return
	import_te.text = t

func push(fn: Callable) -> void:
	handlers.append(fn)

# pop(fn): quita ese manejador aunque otro se haya puesto encima (E13); sin fn, el de arriba
func pop(fn := Callable()) -> void:
	if fn.is_valid() and handlers.has(fn):
		handlers.erase(fn)
	else:
		handlers.pop_back()

func press(b: String) -> void:
	audio_init()
	# si un flujo de fuera hizo pop() mientras el lector estaba abierto, se llevó por delante su manejador y ni B lo cerraría: se
	# repone antes de repartir la tecla (con la revista abierta, que se dibuja encima de todo, el juego se quedaría sin salida)
	if lector.visible and lector_h.is_valid() and not handlers.has(lector_h):
		handlers.append(lector_h)
	if handlers.size():
		handlers[-1].call(b)
		return
	world_press(b)

# ---------- sonido (05-audio, sonido.gd) ----------
func audio_init() -> void:
	if sonido and not oraculo:
		sonido.init()

func sfx(k: String) -> void:
	if sonido and not oraculo:
		sonido.sfx(k)

func music(n: String) -> void:
	if sonido and not oraculo:
		sonido.music(n)

func sonido_on() -> bool:
	return sonido.on if sonido else true

func set_sound(on: bool, guarda := true) -> void:
	if sonido:
		sonido.set_on(on)
		botones.SONIDO.text = I18n.v("SONIDO") if on else I18n.v("SILENCIO")
		botones.SONIDO.set_pressed_no_signal(not on)
	aj.sonido = on
	if guarda:
		ajustes_guarda()

# ---------- ajustes de la app (solo Godot): el aviso de edad aceptado, el volumen de la música y de los efectos (de 0 a 4,
# de 25 en 25 %), la velocidad del texto y SONIDO; en un archivo aparte de la partida, que no los borra ----------
static var AJUSTES := "user://ajustes.json"   # las pruebas usan otro
var TEXTO_VEL := [I18n.K("NORMAL"), I18n.K("RÁPIDO"), I18n.K("AL MOMENTO")]   # F7: var, por K()
var aj := {"aviso": false, "musica": 4, "efectos": 4, "texto": 0, "sonido": true, "vibra": true, "ahorro": false, "tam": 1, "zurdo": false, "dalt": false, "calma": false, "avisos": false, "errores": false, "completo": false, "idioma": 0, "reloj": 1}
# U5 (fase 5, con Datos.PLAY): TAMAÑO DE TEXTO S/M/L, nunca por debajo de TXT_MIN sp
const TAM_TXT := [0.85, 1.0, 1.25]
const TAM_NOM := ["S", "M", "L"]
const TXT_MIN := 14.0
func fs_txt(px: float) -> float:
	if not Datos.PLAY:
		return px
	return maxf(px * TAM_TXT[clampi(int(aj.get("tam", 1)), 0, 2)], TXT_MIN * _dp())

func ajustes_carga() -> void:
	if oraculo:
		return
	var j = JSON.parse_string(FileAccess.get_file_as_string(AJUSTES)) if FileAccess.file_exists(AJUSTES) else null
	if j is Dictionary:
		for k in aj:
			if j.has(k) and (typeof(j[k]) == TYPE_BOOL) == (aj[k] is bool):
				aj[k] = j[k] if aj[k] is bool else clampi(int(j[k]), 0, 2 if k == "texto" else 4)
	ajustes_aplica()

func ajustes_aplica() -> void:
	if sonido:
		sonido.niveles(aj.musica / 4.0, aj.efectos / 4.0)
	VistaC.DALTONICO = Datos.PLAY and aj.get("dalt", false)
	VistaC.CALMA = Datos.PLAY and aj.get("calma", false)
	I18n.LANG = ["", "es", "en"][clampi(int(aj.get("idioma", 0)), 0, 2)]   # F7
	Datos.SOLO_NOMBRES = I18n.en()
	set_sound(aj.sonido, false)   # el botón SONIDO, ya en su idioma
	if botones.has("MOVIL"):   # F7: los botones, en el idioma elegido
		botones.MOVIL.text = I18n.v("MÓVIL")
	import_pegar.text = I18n.v("PEGAR")
	if Datos.PLAY and is_inside_tree() and not oraculo:   # el tamaño del texto y ZURDO cambian el sitio de todo
		ajusta()
	if is_inside_tree() and get_tree().current_scene == self:   # en el juego (no en las pruebas, que van a toda prisa)
		Engine.max_fps = 30 if aj.ahorro else 60   # R3: a 60 como mucho (a 120 Hz era el doble de trabajo) y 30 con AHORRO

func ajustes_guarda() -> void:
	if oraculo:
		return
	var f := FileAccess.open(AJUSTES + ".tmp", FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(aj))
	f.close()
	DirAccess.rename_absolute(AJUSTES + ".tmp", AJUSTES)

# OPCIONES (título y menú START): la define juego.gd
func opciones(_desde_titulo := false) -> void:   # → juego.gd
	pass

# un texto largo a toda altura, con scroll (▲ ▼ de línea en línea, el dedo) y en páginas (◀ ▶) hasta A, B o START
# fase 6: el embudo del FTUE (retencion.gd)
func evento(_k: String) -> void:   # → retencion.gd
	pass

# el lector con su caja de siempre o, con la revista abierta, sin caja y en tinta sobre el papel de la plana
func _lector_estilo() -> void:
	var rev := not lector_rev.is_empty()
	var lc: VBoxContainer = lector.get_child(0)
	var lt: HBoxContainer = lc.get_child(0)
	# con la revista, el pie («◀▶ · B CERRAR») baja al pie de la plana: en la fila del título le robaría el ancho a la plana y la caja
	# se saldría del papel. Los dos, con reparto de líneas: así el título de la sección no fuerza el ancho
	if rev and lector_pie.get_parent() == lt:
		lt.remove_child(lector_pie)
		lc.add_child(lector_pie)
	elif not rev and lector_pie.get_parent() != lt:
		lector_pie.get_parent().remove_child(lector_pie)
		lt.add_child(lector_pie)
	lector_ttl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if rev else TextServer.AUTOWRAP_OFF
	lector_pie.autowrap_mode = lector_ttl.autowrap_mode
	var uu := u if rev else us   # la revista va dibujada en el lienzo: su letra se mide en sus píxeles (u), no en los de la interfaz (us), que en el móvil son más pequeños
	lector.add_theme_stylebox_override("panel", StyleBoxEmpty.new() if rev else (caja(us, 1, 2) if Datos.CAL else caja(us, 5, 7)))   # 0.52 (medido en píxeles: 6 u de aire): el margen justo
	lc.add_theme_constant_override("separation", roundi((1 if rev else (2 if Datos.CAL else 4)) * uu))
	pon_letra(lector_ttl, negrita, (7 if rev else 9) * uu, REV_VERDE if rev else LINEA, 0, false)
	pon_letra(lector_pie, letra, (6 if rev else 7) * uu, REV_TINTA if rev else GRIS, 0, false)
	_rev_fit = []   # la letra base: en modo revista _rev_cuerpo la vuelve a ajustar al hueco de la plana (al pie de esta funcion)
	var fl: float = fs_rev(REV_CUERPO) if rev else fs_txt(9.0 * uu)
	lector_txt.visible = not rev
	lector_par.alignment = BoxContainer.ALIGNMENT_BEGIN
	if rev:
		_rev_letra(fl)
	else:
		lector_par.add_theme_constant_override("separation", 0)
		pon_letra(lector_txt, letra, fl, INK, (11.0 if Datos.CAL else 12.5) * uu * fl / (9 * uu), false)   # 0.52: interlineado de 11 (4-9 u de hueco)
	if rev and lector.visible:   # con la plana ya en pantalla, el cuerpo se vuelve a ajustar a su hueco
		_coloca()

# el cuerpo de la letra de una plana de revista: 7 u si el texto cabe en el hueco de la plana y, si no, el mayor que quepa (hasta
# REV_CUERPO_MIN). Una plana de revista se lee de un vistazo, no deslizando, asi que es el texto el que se ajusta al hueco
const REV_CUERPO := 7.0
const REV_CUERPO_MIN := 4.5
# el cuerpo de la revista NO pasa por el suelo de la interfaz (TXT_MIN · _dp de fs_txt): la plana es una página impresa y su
# letra se mide en píxeles del lienzo. Con el suelo, en el móvil fs_txt devolvía lo mismo para 7 u que para 4,5 u, la escalera
# no hacía nada y la plana se quedaba con ▲▼. Se respeta el TAMAÑO DE TEXTO del jugador y el suelo propio, REV_CUERPO_MIN
func fs_rev(cuerpo: float) -> float:
	var m: float = TAM_TXT[clampi(int(aj.get("tam", 1)), 0, 2)] if Datos.PLAY else 1.0
	return maxf(cuerpo * m, REV_CUERPO_MIN) * u

const REV_LINEA := 1.30     # el interlineado de la revista, en cuerpos (se redondea a un entero de píxeles del lienzo)
const REV_PARR := 0.5       # el aire entre párrafos, en líneas (media línea; una entera en blanco deja la plana desarmada)

var rev_av := 0.0   # el avance de linea aplicado de verdad en la plana (lo lee la prueba del maquetado)
var rev_fl := 0.0   # y el cuerpo con el que se calculo, sin redondear al tamano de letra

# el avance de línea de la revista: entero en píxeles del lienzo, para que todas las líneas caigan en la misma rejilla
func _rev_av(fl: float) -> float:
	return maxf(1.0, roundf(fl * REV_LINEA / u)) * u

# la letra de los párrafos de una plana: el mismo cuerpo y el mismo avance en todos, justificados a los dos lados (la última línea
# de cada párrafo, no), y el aire entre párrafos en el contenedor
func _rev_letra(fl: float) -> void:
	var av := _rev_av(fl)
	# el cuerpo que se pide (fl) no es el tamaño de letra que acaba puesto (maxi(5, roundi(fl))): el avance sale del primero, así
	# que la prueba del maquetado tiene que leerlo de aquí y no deducirlo del tamaño redondeado (con 6,5 u a escala 3 salían 24 y 27)
	rev_av = av
	rev_fl = fl
	pon_letra(lector_txt, letra, fl, REV_TINTA, av, false)
	for l in lector_ps:
		pon_letra(l, letra, fl, REV_TINTA, av, false)
		# en bandera, no justificado: la columna de la plana es de unos treinta caracteres y justificarla abre calles de espacios
		# entre las palabras (y un bloque con saltos propios se estiraría hasta el canto en cada salto)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	lector_par.add_theme_constant_override("separation", maxi(1, roundi(av * REV_PARR)))

# lo que mide la columna de párrafos a ese ancho. Se suma a mano: dentro del contenedor, un Label con autowrap no sabe su alto
# hasta que el reparto le da el ancho, y aquí hace falta la medida ya, para ajustar el cuerpo
func _rev_alto(w: float) -> float:
	var alto := 0.0
	var n := 0
	for l in lector_ps:
		if not l.visible:
			continue
		l.size = Vector2(w, 0)
		alto += l.get_combined_minimum_size().y
		n += 1
	return alto + maxf(0.0, n - 1.0) * lector_par.get_theme_constant("separation")

# los espacios que no se parten: entre la cifra y su unidad (10 %, 720 W, 25 L), antes del punto medio y detrás de las palabras de
# una o dos sílabas que no deben quedar colgando al final de una línea (de, el, la, con, por…). Es lo primero que se ve mal en una
# columna estrecha: el símbolo o el artículo empezando la línea de abajo
static var _RE_UD: RegEx
static var _RE_PR: RegEx
static func _rev_nbsp(t: String) -> String:
	if _RE_UD == null:
		_RE_UD = RegEx.new()
		_RE_UD.compile("(\\d)\\s(%|€|W|kg|g|L|ml|cm|mm|m|h|d)(?![\\wáéíóúñÁÉÍÓÚÑ])")   # i18n-no
	t = _RE_UD.sub(t, "$1\u00A0$2", true).replace(" ·", "\u00A0·")
	if _RE_PR == null:
		_RE_PR = RegEx.new()
		_RE_PR.compile("(?i)(^|\\s|«)(de|del|en|el|la|lo|los|las|un|una|al|su|sus|y|o|a|con|por|que)\\s")   # i18n-no
	# dos pasadas: sub() no solapa y el espacio que consume el patrón deja la palabra siguiente sin su «^|\s|«» delante
	# («de la casa» protegía «de» y dejaba «la» suelta)
	return _RE_PR.sub(_RE_PR.sub(t, "$1$2\u00A0", true), "$1$2\u00A0", true)

# el texto de una plana, repartido en párrafos (los bloques separados por una línea en blanco)
func _rev_pon(t: String) -> void:
	var ps := []
	for b in t.split("\n\n", false):
		var x := b.strip_edges()
		if x != "":
			ps.append(x)
	while lector_ps.size() < ps.size():
		var l := Label.new()
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lector_par.add_child(l)
		lector_ps.append(l)
	for i in lector_ps.size():
		lector_ps[i].visible = i < ps.size()
		if i < ps.size():
			lector_ps[i].text = _rev_nbsp(String(ps[i]))
var _rev_fit := []   # [plana, hueco, tamano de texto, u] de lo ultimo medido, para no volver a medirlo en cada fotograma
var rev_hueco := 0.0   # el hueco de la plana de la ultima medida (lo lee la prueba del maquetado)
var _rev_fn := 0     # medidas seguidas con el mismo resultado: las primeras no valen (el reparto aun no ha dado su ancho a los parrafos)
var _rev_cu := 0.0   # el cuerpo de la ultima medida, para saber cuando ha convergido
const REV_FIT_N := 3
func _rev_cuerpo(z: Rect2i) -> void:
	var sello := [lector_i, z, int(aj.get("tam", 1)), roundi(u * 100), lector_txt.text.length(), Datos.PLAY]
	if sello != _rev_fit:
		_rev_fit = sello
		_rev_fn = 0
		_rev_cu = 0.0
	elif _rev_fn >= REV_FIT_N:
		return
	var lc: VBoxContainer = lector.get_child(0)
	var sep: float = lc.get_theme_constant("separation")
	var resto: float = (lc.get_child(0) as Control).get_combined_minimum_size().y + lector_pie.get_combined_minimum_size().y + 2.0 * sep
	# el hueco sale de la zona de la plana, no de lector.size: el contenedor crece con su contenido y, con un texto largo, mide
	# mas que la plana (midiendo sobre el, el cuerpo salia mal y la plana se quedaba con la letra minima y el pie con ▲▼)
	var hueco: float = z.size.y * u - resto
	rev_hueco = hueco
	var cuerpo := REV_CUERPO
	while true:
		var fl := fs_rev(cuerpo)
		# el interlineado baja con el cuerpo, siempre entero en píxeles del lienzo (_rev_av)
		_rev_letra(fl)
		var cabe: bool = _rev_alto(z.size.x * u) <= hueco - u
		if cabe or cuerpo <= REV_CUERPO_MIN:
			# si cabe, sin barra de deslizar: la barra le quitaria ancho al texto y le sumaria lineas (y la plana no se desliza)
			lector_sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED if cabe else ScrollContainer.SCROLL_MODE_AUTO
			# el anuncio y el póster llevan poco texto en una plana entera: su bloque, centrado en el hueco
			var vgs: Array = lector_rev.get("vg", [])
			var vk: String = String(vgs[lector_i]) if lector_i >= 0 and lector_i < vgs.size() else ""
			var centra: bool = cabe and vk in ["anu", "pst"]
			lector_par.alignment = BoxContainer.ALIGNMENT_CENTER if centra else BoxContainer.ALIGNMENT_BEGIN
			# para centrarlo, la columna tiene que ocupar el hueco entero (si no, el contenedor se queda a su alto mínimo)
			lector_par.custom_minimum_size.y = maxf(0.0, hueco - u) if centra else 0.0
			# el pie de la plana solo anuncia ▲▼ si de verdad hay que deslizar
			if lector_pags.size() > 1:
				lector_pie.text = I18n.v("◀▶ PÁGINA · B CERRAR") if cabe else I18n.v("◀▶ PÁGINA · ▲▼ · B CERRAR")
			# ha convergido cuando dos medidas seguidas dan el mismo cuerpo (si no, se vuelve a medir al fotograma siguiente,
			# cuando el reparto ya le ha dado su ancho a los párrafos)
			_rev_fn = _rev_fn + 1 if is_equal_approx(cuerpo, _rev_cu) else 0
			_rev_cu = cuerpo
			return
		cuerpo -= .5

func leer(t: String, texto: String, rev := {}) -> void:
	if oraculo:
		return
	t = I18n.v(t)
	lector_rev = rev if (Datos.CAL and rev is Dictionary and not rev.is_empty()) else {}
	lector_vis = {}
	var tits: Array = lector_rev.get("tit", [])
	if lector_rev.is_empty():
		lector_pags = paginas(I18n.v(texto))
	else:
		lector_pags = []
		for q in lector_rev.pags:
			lector_pags.append(String(q))
	_lector_estilo()
	var ver := func(i: int):
		lector_i = clampi(i, 0, lector_pags.size() - 1)
		lector_vis[lector_i] = true
		if not lector_rev.is_empty():   # la revista: su cabecera es la de la sección y el folio va dibujado
			lector_ttl.text = String(tits[lector_i]) if lector_i < tits.size() else ""
			lector_ttl.visible = lector_ttl.text != ""
			lector_pie.text = I18n.v("◀▶ PÁGINA · ▲▼ · B CERRAR") if lector_pags.size() > 1 else I18n.v("B CERRAR")
		else:
			lector_ttl.visible = true
			lector_ttl.text = t if lector_pags.size() == 1 else "%s · %d/%d" % [t, lector_i + 1, lector_pags.size()]
			lector_pie.text = I18n.v("▲▼ · B VOLVER") if lector_pags.size() == 1 else I18n.v("▲▼ ◀▶ · B VOLVER")
		lector_txt.text = lector_pags[lector_i]
		if not lector_rev.is_empty():
			_rev_pon(lector_txt.text)
		lector_sc.scroll_vertical = 0
		if lector.visible:
			_coloca()
	ver.call(0)
	lector.show()
	hud.hide()
	_coloca()
	_coloca.call_deferred()   # 0.52: otra vez, con el texto ya a su ancho
	if not get_tree().process_frame.is_connected(_coloca):
		# el lector esconde el HUD, así que detrás no viene ningún otro _coloca: mientras está abierto se coloca en cada
		# fotograma. Con la revista, porque el cuerpo de la letra se mide en varios (y así el aviso tampoco se queda encima de
		# la plana); sin ella, porque el alto de un texto con corte de línea no se sabe hasta que el reparto le da su ancho al
		# Label: la primera medida salía mayor y la caja quedaba con aire (tests/pixel.gd, «el corto otra vez, igual»)
		get_tree().process_frame.connect(_coloca)
	var p := Motor.Prom.new()
	var mio := [Callable()]   # el manejador se quita a sí mismo (pop() sin él se llevaría el de otro si se abriera encima)
	lector_h = func(b: String):
		if b == "up" or b == "down":
			lector_sc.scroll_vertical += roundi(25 * (u if not lector_rev.is_empty() else us)) * (-1 if b == "up" else 1)
		elif b == "left" or b == "right":
			var i := lector_i + (-1 if b == "left" else 1)
			if i >= 0 and i < lector_pags.size():
				sfx("sel")
				ver.call(i)
		elif b == "A" or b == "B" or b == "START":
			sfx("back")
			pop(mio[0])
			lector.hide()
			lector_txt.text = ""
			for l in lector_ps:
				l.visible = false
				l.text = ""
			lector_par.custom_minimum_size.y = 0.0
			lector_pags = []
			lector_ttl.visible = true
			if get_tree().process_frame.is_connected(_coloca):
				get_tree().process_frame.disconnect(_coloca)
			if not lector_rev.is_empty():
				lector_rev = {}
				_lector_estilo()
			update_hud()
			p.res()
	mio[0] = lector_h
	push(lector_h)
	await Motor.espera(p)
	lector_h = Callable()

# parte un texto en páginas por los párrafos (y por las líneas si un párrafo no cabe)
static func paginas(texto: String, tope := 3500) -> Array[String]:
	var out: Array[String] = []
	var pag := ""
	for par in texto.split("\n\n"):
		var trozos: Array[String] = [par]
		if par.length() > tope:
			trozos = []
			var t := ""
			var lineas: Array[String] = []
			for l0 in par.split("\n"):
				# una línea sola más larga que la página (las licencias de Godot 4.7) se corta por el último espacio
				var l: String = l0
				while l.length() > tope:
					var c := l.rfind(" ", tope)
					c = c if c > 0 else tope
					lineas.append(l.substr(0, c))
					l = l.substr(c).strip_edges(true, false)
				lineas.append(l)
			for l in lineas:
				if t != "" and t.length() + l.length() + 1 > tope:
					trozos.append(t)
					t = ""
				t += ("\n" if t != "" else "") + l
			trozos.append(t)
		for tr in trozos:
			if pag != "" and pag.length() + tr.length() + 2 > tope:
				out.append(pag)
				pag = ""
			pag += ("\n\n" if pag != "" else "") + tr
	out.append(pag)
	return out

# ---------- virtuales (las definen mundo, granja, trama y juego) ----------
func world_press(_b: String) -> void:   # → calle.gd
	pass

func rev_zona() -> Rect2i:   # → revista.gd
	return Rect2i()

func update_hud() -> void:   # → juego.gd
	pass

# ---------- interfaz (07-interfaz) ----------
func wait(ms: float) -> void:
	await M.wait(ms)

# F7: una frase con huecos con nombre y un literal que se ve (i18n.gd)
func T(s: String, a := {}) -> String:
	return I18n.T(s, a)

func K(s: String) -> String:
	return s

func nm(t: String) -> String:
	if I18n.en():   # F7: el idioma, con la clave aún con {N}
		t = I18n.v(t)
		return t.replace("{N}", S.name) if S else t
	return Datos.tp(t.replace("{N}", S.name) if S else t)

# U4 (fase 5, con Datos.PLAY): el registro de diálogo (las últimas REGISTRO_MAX cajas, START → REGISTRO), mantener A para
# avanzar rápido (el texto sale entero y la caja pasa sola tras RAPIDO_MS) y las líneas que sobran en los cap. 1-3 (RECORTE)
const REGISTRO_MAX := 80
const RAPIDO_MS := 300
var registro: Array = []

func recortada(text: String) -> bool:
	return Datos.PLAY and S != null and D.has("RECORTE") and int(S.get("ch", 1)) <= int(D.RECORTE.ch) and D.RECORTE.quita.has(text)

# 0.74 (lo pidió el usuario: «que el cuadro de texto únicamente pueda tener máximo 4 líneas… igual bajarle
# un poco el tamaño de la letra»): el cuadro siempre mide DLG_LINEAS líneas y, si el texto da más, el cuerpo
# baja de DLG_FS en DLG_FS hasta que quepa (nunca por debajo de DLG_FS_MIN).
const DLG_LINEAS := 4
const DLG_FS := 9.5     # el cuerpo de serie, en u
const DLG_FS_MIN := 7.5
const DLG_FS_PASO := .5
# (lo dijo el usuario: «los cuadros de texto no se adaptan al texto cuando es menor del máximo no?»): el
# cuadro reserva las líneas que ocupa de verdad el texto de la página, de 1 a DLG_LINEAS, en vez de las
# cuatro siempre; con el busto, la ficha sigue mandando su alto mínimo (no se encoge el retrato).
func _cuerpo_dlg(full: String, con_nombre: bool) -> void:
	_dlg_px = DLG_FS
	_dlg_full = full
	var n: int = DLG_LINEAS
	if Datos.CAL:
		var w: float = _dlg_w if con_nombre else _dlg_w0
		var ancho: float = w if w > 2 else _ancho_dlg(con_nombre) * .83
		if ancho > 2:
			n = clampi(_lineas_ts(full, ancho, DLG_FS), 1, DLG_LINEAS)
	_pon_dlg_txt(_dlg_px, n)

var _dlg_px := DLG_FS
var _dlg_n := DLG_LINEAS   # las líneas que tiene reservadas ahora el cuerpo (0 = sin tope, el texto manda)
var _dlg_full := ""        # el texto entero de la página (el Label va enseñándolo letra a letra)
var _dlg_w := 0.0   # el ancho del texto del cuadro con la ficha del retrato, medido al colocarlo
var _dlg_w0 := 0.0  # y el ancho sin ella (el margen de la izquierda no es el mismo)
func _pon_dlg_txt(px: float, lineas: int) -> void:
	var ft := fs_txt(px * us)
	pon_letra(dlg_txt, letra, ft, INK, (14.5 if Datos.CAL else 13.5) * us * ft / (10 * us))
	dlg_txt.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	dlg_txt.size_flags_vertical = Control.SIZE_EXPAND_FILL
	# el alto, el de las líneas que pide el texto (hasta DLG_LINEAS). Si ni al cuerpo más pequeño cabe, se
	# quita el tope (lineas = 0) y la caja crece, que es mejor que cortar el texto.
	# el alto se redondea a un múltiplo de 4 u para que la caja mida un número par de u y la ficha caiga
	# centrada al píxel (con 406 px de caja quedaban 40 arriba y 36 abajo; con 410, 40 y 40)
	_dlg_n = lineas
	var h: float = ceilf(lineas * _alto_linea(ft) / (4.0 * us)) * 4.0 * us if lineas > 0 else 0.0
	dlg_txt.custom_minimum_size = Vector2(0, h)

# el ancho que le queda al texto en el cuadro (lo mismo que reparte _coloca)
func _ancho_dlg(con_nombre: bool) -> float:
	var rw := retrato_w()
	var con: bool = con_nombre and rw > 0
	var bt: bool = menu_box.visible and menu_box.get_meta("cls", "right") == "battle"
	return ui_rect().size.x - 6 * us - ((126 if bt else 10) + 2) * us \
		- ((RETRATO_M + rw + 2 + 7) if con else (10 + 2)) * us

# 0.74 (lo pidió el usuario: «que el cuadro de texto únicamente pueda tener máximo 4 líneas»): el texto se
# parte en páginas de DLG_LINEAS líneas como mucho, por frases y, si una no cabe, por palabras. Cada página
# se lee y se pasa con A, como siempre.
func paginas_dlg(txt: String, con_nombre: bool) -> Array:
	# el ancho de verdad es el del Label una vez colocado (_dlg_w); mientras no se sepa, la cuenta de _coloca
	# con un margen de sobra, que es mejor pasarse de corto que cortar una línea
	var ancho: float = _dlg_w if _dlg_w > 2 else _ancho_dlg(con_nombre) * .83
	if ancho <= 2 or txt.strip_edges() == "":
		return [txt]
	var palabras: PackedStringArray = txt.replace("\n", " \n ").split(" ", false)
	var out: Array = []
	var cur := ""
	for w in palabras:
		var pal: String = "\n" if w == "\n" else w
		var pru: String = pal if cur == "" else (cur + ("" if pal == "\n" else " ") + pal)
		if cur != "" and _lineas_dlg(pru, ancho, DLG_FS) > DLG_LINEAS:
			out.append(cur)
			cur = "" if pal == "\n" else pal   # una página no empieza por un salto de línea
		else:
			cur = pru
	if cur != "":
		out.append(cur)
	return out if out.size() > 0 else [txt]

func _alto_linea(ft: float) -> float:
	var fsz: int = maxi(5, roundi(ft))
	return maxf(letra.get_height(fsz), roundf(14.5 * us * ft / (10 * us)))

# las líneas que parte el Label, contadas con el mismo servidor de texto y el mismo ancho (no depende del
# layout, así que vale ya en el fotograma en que se pone el texto)
func _lineas_ts(txt: String, ancho: float, px: float) -> int:
	if ancho <= 1:
		return 1
	var fsz: int = maxi(5, roundi(fs_txt(px * us)))
	var lh: float = maxf(1.0, letra.get_height(fsz))
	# las mismas banderas de corte que usa el Label con AUTOWRAP_WORD_SMART
	const BRK := TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE | TextServer.BREAK_TRIM_EDGE_SPACES
	# los saltos escritos se cuentan aparte: cada uno ocupa su línea aunque vaya vacío
	var n := 0
	for linea in txt.split("\n"):
		var t: String = linea
		if t.strip_edges() == "":
			n += 1
			continue
		n += maxi(1, roundi(letra.get_multiline_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, ancho, fsz, -1, BRK).y / lh))
	return maxi(1, n)

func _lineas_dlg(txt: String, ancho: float, px: float) -> int:
	# se cuentan las líneas como las parte el Label (por palabras): medir el alto del bloque no vale, porque
	# el interlineado y el redondeo bailan
	if ancho <= 1:
		return 1
	var fsz: int = maxi(5, roundi(fs_txt(px * us)))
	var esp: float = letra.get_string_size(" ", HORIZONTAL_ALIGNMENT_LEFT, -1, fsz).x
	var n := 0
	for linea in txt.split("\n"):
		n += 1   # cada línea escrita ocupa una, aunque esté vacía
		var w := 0.0
		for pal in (linea as String).split(" ", false):
			var aw: float = letra.get_string_size(pal, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz).x
			if w > 0 and w + esp + aw > ancho:
				n += 1
				w = aw
			else:
				w += (esp if w > 0 else 0.0) + aw
	return maxi(1, n)

# con el ancho del cuadro ya puesto (desde _coloca): si el texto da más de DLG_LINEAS líneas, el cuerpo baja
# de paso en paso hasta que quepa (lo pidió el usuario: «máximo 4 líneas… o bajarle el tamaño de la letra»)
func _mide_dlg() -> void:
	# el Label ya tiene su ancho: él dice cuántas líneas salen de verdad. Si pasan de DLG_LINEAS, el cuerpo
	# baja un paso y se vuelve a colocar (esto se repite hasta que quepa o se llegue al cuerpo más pequeño)
	if oraculo or not Datos.CAL or not dlg.visible or String(dlg_txt.text) == "":
		return
	var ancho: float = dlg_txt.size.x
	if ancho <= 2:
		return
	if retrato.visible:
		_dlg_w = ancho
	else:
		_dlg_w0 = ancho
	# las líneas se cuentan sobre el texto entero de la página, no sobre lo que lleva escrito: así el cuadro
	# no cambia de alto mientras el texto va saliendo letra a letra
	var txt: String = _dlg_full if _dlg_full != "" else String(dlg_txt.text)
	var px: float = _dlg_px
	var n: int = _lineas_ts(txt, ancho, px)
	while n > DLG_LINEAS and px > DLG_FS_MIN + .01:
		px = maxf(DLG_FS_MIN, px - DLG_FS_PASO)
		n = _lineas_ts(txt, ancho, px)
	var res: int = 0 if n > DLG_LINEAS else clampi(n, 1, DLG_LINEAS)
	if absf(px - _dlg_px) > .01 or res != _dlg_n:
		_dlg_px = px
		_pon_dlg_txt(px, res)
		_coloca.call_deferred()


func type_text(text: String, name_ := "") -> void:
	if gancho_texto.is_valid():
		gancho_texto.call(text, name_)
	var p := Motor.Prom.new()
	var full := nm(text)
	if Datos.PLAY and not oraculo:
		registro.append((name_ + ": " if name_ != "" else "") + full)
		if registro.size() > REGISTRO_MAX:
			registro.pop_front()
	var st := {"i": 0, "n": 0, "done": false, "iv": 0, "h": Callable()}
	var paso: int = [1, 3, 100000][aj.texto]   # OPCIONES · TEXTO: normal, rápido (3 letras cada vez) o al momento
	if Datos.PLAY and held.get("A"):
		paso = 100000
	if not oraculo:
		dlg.show()
		dlg_nm.visible = name_ != ""
		dlg_nm_txt.text = I18n.v(name_)
		_pon_retrato(name_, full, 0)
		dlg_more.hide()
		if Datos.CAL:   # 0.74: el texto entero desde el principio y visible letra a letra (visible_characters),
			_cuerpo_dlg(full, name_ != "")   # el cuerpo que hace que quepa en DLG_LINEAS
			dlg_txt.text = full   # para que el bloque no suba mientras se escribe y pueda ir centrado en la caja
			dlg_txt.visible_characters = 0
		else:
			dlg_txt.text = ""
		_coloca.call_deferred()
	var fin := func():
		M.quita(st.iv)
		if not oraculo:
			dlg_txt.text = full
			dlg_txt.visible_characters = -1
			retrato_hab = false
			if retrato.visible and retrato_l != null:
				retrato.texture = Retrato.textura(retrato_l[0], retrato_l[1], retrato_e, 0)
		st.done = true
		pop(st.h)
		p.res()
	st.iv = M.intervalo(func():
		st.i = mini(st.i + paso, full.length())
		if not oraculo:
			if Datos.CAL:
				dlg_txt.visible_characters = st.i
			else:
				dlg_txt.text = full.substr(0, st.i)
		st.n += 1
		if st.n % 3 == 0:
			sfx("blip")
			if retrato.visible and retrato_l != null:   # la boca, al ritmo del texto
				retrato.texture = Retrato.textura(retrato_l[0], retrato_l[1], retrato_e, (st.n / 3) % 2 if st.i < full.length() else 0)
		if st.i >= full.length():
			fin.call(), 20)
	st.h = func(b):
		if (b == "A" or b == "B") and not st.done:
			fin.call()
	push(st.h)
	await Motor.espera(p)

# MAESTRO [8]: el retrato (con Datos.CAL, fuera de las pruebas contra el HTML): quien habla por su nombre o con quien hablas en
# vivo (retrato_de, en mundo.gd), con el gesto por el tono de lo que dice (Retrato.expresion)
const RETRATO_W := 32
# El canto de la caja (2 u de línea y 1,5 de filete) y el aire que deja al marco de la ficha: de los dos
# sale el margen de la ficha al borde del cuadro, el mismo por la izquierda, por arriba y por abajo, y así
# el lado izquierdo del saliente cae justo en el lado izquierdo del cuadro y el contorno queda de una pieza.
const SAL_CANTO := 3.5
const SAL_AIRE := 2.0
# lo que el saliente se mete en el cuadro: justo el canto de arriba (2 u de línea y 1,5 de filete), para
# que cada capa del saliente acabe en la fila de su igual del cuadro y la unión quede de 90°, sin escalón
const SAL_PIE := 3.5
const SAL_SUBE := 12.0   # lo que el cuadro se estira para que el busto quepa entero, en vez de asomar en un escalón
# (12 desde la 0.85: con 8, una página a medias que dejaba el cuadro 11 u por debajo de la ficha lo hacía asomar
# 5 u por arriba, justo el aire que el usuario no quería; la ficha mide 78 u, así que 12 sigue siendo «poco»)
const RETRATO_M := SAL_CANTO + SAL_AIRE

# el ancho del retrato en u: el del busto (64) o RETRATO_W el dibujado
func retrato_w() -> int:
	return retrato.texture.get_width() if retrato.texture else RETRATO_W

# y su alto (el busto es cuadrado, pero el saliente y el anclaje al pie van por el alto de verdad)
func retrato_h() -> int:
	return retrato.texture.get_height() if retrato.texture else RETRATO_W

func retrato_de(_n: String):   # → mundo.gd
	return null

func _pon_retrato(name_: String, full: String, boca: int) -> void:
	retrato_l = retrato_de(name_) if Datos.CAL and name_ != "" else null
	if retrato_l == null:
		retrato.hide()
		return
	retrato_e = Retrato.expresion(full)
	retrato_hab = true
	retrato_ojo = 0
	retrato.texture = Retrato.textura(retrato_l[0], retrato_l[1], retrato_e, boca)
	retrato.show()

# con CAL, callado y tranquilo, parpadea 130 ms cada 3,6 s (tiempo real: no toca el reloj del juego)
const PARPADEO := [3600, 130]
func _parpadeo() -> void:
	if not Datos.CAL or retrato_hab or retrato_l == null or not retrato.visible or retrato_e != Retrato.NEUTRO:
		return
	var o := 1 if Time.get_ticks_msec() % PARPADEO[0] < PARPADEO[1] else 0
	if o != retrato_ojo:
		retrato_ojo = o
		retrato.texture = Retrato.textura(retrato_l[0], retrato_l[1], retrato_e, 0, o)

func say(text: String, name_ := "", keep := false) -> void:
	if recortada(text):
		return
	if Datos.CAL and not oraculo:
		var pg: Array = paginas_dlg(nm(text), name_ != "")
		if pg.size() > 1:
			for i in pg.size() - 1:
				await _say1(pg[i], name_, true)
			await _say1(pg[pg.size() - 1], name_, keep)
			return
	await _say1(text, name_, keep)

func _say1(text: String, name_ := "", keep := false) -> void:
	await type_text(text, name_)
	if not oraculo:
		dlg_more.show()
		_coloca.call_deferred()
	var p := Motor.Prom.new()
	var st := {"t": 0, "iv": 0, "h": Callable(), "done": false}
	st.h = func(b):
		if (b == "A" or b == "B") and not st.done:
			st.done = true
			pop(st.h)
			p.res()
	push(st.h)
	if Datos.PLAY and not oraculo:   # A mantenida: la caja pasa sola
		st.iv = M.intervalo(func():
			st.t = st.t + 50 if held.get("A") else 0
			if st.t >= RAPIDO_MS and handlers.size() and handlers[-1] == st.h:
				st.h.call("A"), 50)
	await Motor.espera(p)
	if st.iv:
		M.quita(st.iv)
	if not oraculo:
		dlg_more.hide()
		if not keep:
			dlg.hide()
			dlg_nm.hide()

# los SMS (1.10) se quedan en el móvil: S.sms, del último al primero, hasta SMS_MAX
func talk(name_: String, lines: Array) -> void:
	if S and S.get("sms") is Array and name_.begins_with("SMS · "):
		var t := []
		for l in lines:
			t.append(nm(l))
		S.sms.push_front({"d": S.day, "n": name_.substr(6), "t": "\n".join(t)})
		if S.sms.size() > D.SMS_MAX:
			S.sms.resize(int(D.SMS_MAX))
	for l in lines:
		await say(l, name_)

func ask(text: String, opts: Array, name_ := "") -> int:
	await type_text(text, name_)
	var i: int = await menu(opts, {"cls": "right", "cancel": true})
	if not oraculo:
		dlg.hide()
		dlg_nm.hide()
	return opts.size() - 1 if i < 0 else i

var menu_redraw := Callable()
var m_items: Array = []
var m_o := {}
var m_i := 0
var m_top := 0

func menu(items_: Array, o := {}) -> int:
	if gancho_menu.is_valid():
		o = gancho_menu.call(items_, o)
	var items := []
	for it in items_:
		items.append({"label": it} if it is String else it)
	if Datos.PLAY or I18n.en():   # la versión de Google Play: los textos que se ven, con sus cambios (Datos.tp); F7: y en su idioma
		var tr_ := func(s: String) -> String: return I18n.vt(s)
		for i in items.size():
			var it: Dictionary = items[i].duplicate()
			for k in ["label", "desc", "right"]:
				if it.get(k) is String:
					it[k] = tr_.call(it[k])
			items[i] = it
		o = o.duplicate()
		for k in ["title", "title2"]:
			if o.get(k) is String:
				o[k] = tr_.call(o[k])
	var p := Motor.Prom.new()
	var st := {"i": clampi(int(o.get("initial", 0)), 0, items.size() - 1)}
	var rows: int = o.get("rows", (5 if o.get("desc") else 8) if o.get("cls") == "full" else items.size())
	var draw := func():
		if oraculo:
			return
		m_items = items
		m_o = o
		m_i = st.i
		_pinta_menu(rows)
	if not oraculo:
		m_top = 0
		menu_box.show()
		# 0.72: con el menú START, el HUD también se esconde: su cabecera ya dice la fecha, la hora y el dinero
		if o.get("cls") == "full" or (Datos.CAL and o.get("cls") == "start"):
			hud_tapado = true
			hud.hide()
		draw.call()
		menu_redraw = draw
	var done := func(v: int):
		pop()
		menu_redraw = Callable()
		if not oraculo:
			menu_box.hide()
			hud_tapado = false
			update_hud()
			coloca_toast.call_deferred()
		p.res(v)
	var handler := func(b: String):
		var g: bool = o.get("cls") == "battle"
		var n := items.size()
		var nc: int = int(o.get("cols", 0)) if Datos.CAL else 0   # 0.52: en rejilla (el cumpleaños), las cuatro flechas
		if nc > 0 and b in ["up", "down", "left", "right"]:
			var j: int = st.i + {"up": -nc, "down": nc, "left": -1, "right": 1}[b]
			if j >= 0 and j < n and (b in ["up", "down"] or j / nc == st.i / nc):
				st.i = j
				sfx("tick")
				draw.call()
		elif b == "up":
			st.i = (st.i - 2 if st.i >= 2 else st.i) if g else posmod(st.i - 1, n)
			sfx("tick")
			draw.call()
		elif b == "down":
			st.i = (st.i + 2 if st.i + 2 < n else st.i) if g else (st.i + 1) % n
			sfx("tick")
			draw.call()
		elif g and b == "left":
			if st.i % 2:
				st.i -= 1
			draw.call()
		elif g and b == "right":
			if st.i % 2 == 0 and st.i + 1 < n:
				st.i += 1
			draw.call()
		elif b == "A":
			if items[st.i].get("disabled"):
				sfx("bump")
				return
			sfx("sel")
			done.call(st.i)
		elif b == "B" and o.get("cancel", true) != false:
			sfx("back")
			done.call(-1)
		elif b == "START" and o.get("startCloses"):
			done.call(-1)
	if not oraculo:
		menu_box.set_meta("clic", func(n: int):
			if n == st.i:
				handler.call("A")
			else:
				st.i = n
				draw.call())
		menu_box.set_meta("flecha", func(b: String): handler.call(b))   # 1.31: tocar ▲ o ▼
	push(handler)
	return await Motor.espera(p)

# los menús que no van a toda altura (1.31, filasMenu de 07-interfaz): si no caben entre el borde de arriba y el diálogo (o el de abajo,
# el de START), las filas que quepan, con las flechas ▲▼. En u, como en el HTML: fila 14,5; caja 14; título 19,5; flechas 10
func filas_menu(n: int, o: Dictionary) -> int:
	var d: float = ui_rect().size.y / us - (6 if o.get("cls") == "start" else 52) - 14 - (19.5 if o.get("title") else 0.0)
	return n if n * 14.5 <= d + .01 else maxi(1, floori((d - 10) / 14.5 + .01))

# la caja de la tinta de la H, en píxeles desde la línea base (arriba, abajo): para centrar el texto por lo que se ve y no
# por ascent y descent, que en Ribera Pixel dejan la letra alta dentro de su pastilla (lo vio el usuario: «el texto de los
# botones no está centrado… tiene más aire de un lado»). La misma para todos los botones, así las líneas base coinciden.
static var CAP_T := {}
func _tinta_cap(f: Font, fs: int) -> Vector2:
	var k := "%d|%d" % [f.get_instance_id(), fs]
	if CAP_T.has(k):
		return CAP_T[k]
	var ts := TextServerManager.get_primary_interface()
	var r := Vector2(-fs * .75, 0)
	for rid in f.get_rids():
		var g: int = ts.font_get_glyph_index(rid, fs, "H".unicode_at(0), 0)
		if g == 0:
			continue
		var o: Vector2 = ts.font_get_glyph_offset(rid, Vector2i(fs, 0), g)
		var z: Vector2 = ts.font_get_glyph_size(rid, Vector2i(fs, 0), g)
		r = Vector2(o.y, o.y + z.y)
		break
	CAP_T[k] = r
	return r

# El texto de una fila de menú: reserva su hueco y pinta la letra con la línea base en el centro de la tinta de la H
# (lo pidió el usuario: «el texto no está centrado en los botones»). Antes era un Label con la letra transparente y el
# texto dibujado encima; ahora un solo nodo hace las dos cosas, y sigue recortando con puntos lo que no cabe.
class TxtFila extends Control:
	var txt := ""
	var f: Font
	var fs := 16
	var col := Color.WHITE
	var sombra := Color(0, 0, 0, 0)
	var cp := Vector2.ZERO
	var clip := false
	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		resized.connect(queue_redraw)
	func _draw() -> void:
		if txt == "" or f == null:
			return
		var s := txt
		if clip:
			while s.length() > 1 and f.get_string_size(s + "…", HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > size.x:
				s = s.substr(0, s.length() - 1)
			if s != txt:
				s += "…"
		var y := roundf((size.y - (cp.y - cp.x)) / 2 - cp.x)
		var som := maxi(1, roundi(fs * .08))
		draw_string(f, Vector2(som, y + som), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, sombra)
		draw_string(f, Vector2(0, y), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)

# el menú del título (1.35): un botón por fila, centrados; el elegido, en amarillo con su sombra verde y ◀ ▶. Se tocan como las filas
func _menu_titulo() -> void:
	var n := m_items.size()
	if _tit_cabe(n):   # 1.61.1: si el menú no cabe, el bloque sube antes de medir el hueco
		_tit_fila_pon()
	var tope: float = maxf(_tit_fin() + 4 * us, tit_fila.end.y + 4 * us)
	var hueco: float = ui_rect().end.y - 6 * us - tope
	# 1.61.1 (lo pidió el usuario: «CRÉDITOS se sale de la pantalla»): con CAL el aire va dentro del botón, así que la
	# separación es 0 y la fila se reparte el hueco de verdad; si no cabe, baja de TIT_H y la pastilla con ella
	var sep: float = 0.0 if Datos.CAL else roundf(TIT_SEP * us)
	var h := floorf(minf(48 * _dp(), maxf((hueco - (n - 1) * sep) / n, 0.0)))   # entera: n filas caben o no caben
	var lista := VBoxContainer.new()
	lista.add_theme_constant_override("separation", roundi(sep))
	var fs := roundi(9.5 * us)
	var cal: bool = Datos.CAL   # 1.57.1 (lo pidió el usuario: «los botones de la UI principal más pequeños, más limpio»): la pastilla
	# se dibuja más pequeña (TIT_WV × TIT_HV) en el centro de su botón, que se sigue tocando en 48 dp de alto
	var hv := minf(TIT_HV * us, maxf(2 * us, h - 2 * us)) if cal else h
	var wv := roundf((TIT_WV if cal else TIT_W) * us)
	if cal:
		fs = roundi(7 * us)
	for k in n:
		var b := Control.new()
		b.custom_minimum_size = Vector2(wv, roundf(h))
		var sel := k == m_i
		var txt: String = m_items[k].label
		b.draw.connect(func():
			var r := Rect2(Vector2(0, roundf((b.custom_minimum_size.y - hv) / 2)), Vector2(b.custom_minimum_size.x, roundf(hv)))
			var rad := roundi(minf(r.size.y, 12 * us) / 2)
			var st := StyleBoxFlat.new()
			st.set_corner_radius_all(rad)
			if sel:
				var sh := StyleBoxFlat.new()
				sh.bg_color = Color("#10301c")
				sh.set_corner_radius_all(rad)
				sh.draw(b.get_canvas_item(), Rect2(r.position + Vector2(2, 2) * us, r.size))
				st.bg_color = Color("#ffe680")
				st.border_color = Color("#2a7a40")
				st.set_border_width_all(roundi(maxf(1, 1.5 * us)))
			else:
				st.bg_color = Color(16 / 255.0, 48 / 255.0, 28 / 255.0, .86)
				st.border_color = Color(156 / 255.0, 240 / 255.0, 168 / 255.0, .6)
				st.set_border_width_all(roundi(maxf(1, us)))
			st.draw(b.get_canvas_item(), r)
			# (lo dijo el usuario: «los textos no están centrados»): el texto va centrado al píxel en el hueco
			# que dejan las flechas de los lados, y si no cabe se le baja el cuerpo hasta que entre
			var a := (2.5 if cal else 3.5) * us
			var hx: float = r.size.x - 2 * (8 * us + a + 3 * us)
			var fs2 := fs
			var tw := negrita.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs2).x
			while tw > hx and fs2 > maxi(5, roundi(5 * us)):
				fs2 -= 1
				tw = negrita.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs2).x
			var cp := _tinta_cap(negrita, fs2)
			var y := roundf(r.position.y + (r.size.y - (cp.y - cp.x)) / 2 - cp.x)
			var col := Color("#10301c") if sel else Color("#e8f8ec")
			b.draw_string(negrita, Vector2(roundf((r.size.x - tw) / 2), y), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs2, col)
			if sel:
				var cy := roundf(r.get_center().y)
				b.draw_colored_polygon(PackedVector2Array([Vector2(8 * us, cy - a), Vector2(8 * us + a, cy), Vector2(8 * us, cy + a)]), col)
				b.draw_colored_polygon(PackedVector2Array([Vector2(r.size.x - 8 * us, cy - a), Vector2(r.size.x - 8 * us - a, cy), Vector2(r.size.x - 8 * us, cy + a)]), col))
		var idx := k
		b.mouse_filter = Control.MOUSE_FILTER_STOP
		b.gui_input.connect(func(e):
			if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and menu_box.has_meta("clic"):
				menu_box.get_meta("clic").call(idx))
		lista.add_child(b)
	menu_col.add_child(lista)

# el menú en nodos: título, flechas y filas (las de un menú a toda altura caben con la descripción debajo), descripción
func _pinta_menu(rows: int) -> void:
	for c in menu_col.get_children():
		menu_col.remove_child(c)
		c.queue_free()
	var o := m_o
	var cls: String = o.get("cls", "right")
	menu_box.add_theme_stylebox_override("panel", StyleBoxEmpty.new() if cls == "titulo" else caja_menu)
	if cls == "titulo":   # 1.35: los botones del título
		_menu_titulo()
		menu_box.set_meta("cls", cls)
		_coloca.call_deferred()
		return
	var full := cls == "full"
	var g := cls == "battle"
	var fs := (9.5 if g else 10.0) * us
	var lh := 14.5 * us
	var vis := rows
	if full:
		# alto de la lista: lo que deja la descripción (como draw(vis) del HTML, que quita filas mientras no quepa)
		var R := ui_rect()
		var alto := R.size.y - 6 * us - 14 * us - 10 * us
		if o.get("title"):
			alto -= 8.5 * us * 1.3 + 5 * us
		if o.get("desc") or (Datos.CAL and _desc_sel(fs) != ""):   # 1.50: sin descripción, el nombre que no cabe
			var dsc: String = _desc_sel(fs)
			var dw := R.size.x - 6 * us - 18 * us
			var nl := letra.get_multiline_string_size(dsc, HORIZONTAL_ALIGNMENT_LEFT, dw, roundi(8.5 * us)).y
			var lineas := maxf(1, roundf(nl / letra.get_height(roundi(8.5 * us))))
			alto -= maxf(desc_min() * us, lineas * 11.5 * us) + 7 * us
		if Datos.CAL and not o.has("rows"):   # las 5 filas eran las de la pantalla de 160 px: en una más alta, todas las que caben (sin hueco debajo)
			vis = m_items.size()
		while vis > 1 and vis * lh > alto:
			vis -= 1
	elif not g:
		vis = filas_menu(m_items.size(), o)
		if Datos.CAL and cls == "right" and not o.get("desc") and _desc_sel(fs) != "":   # 1.50: el nombre entero debajo ocupa unas dos filas
			var d: float = ui_rect().size.y / us - 52 - 14 - (19.5 if o.get("title") else 0.0) - 31
			if vis * 14.5 > d + .01:
				vis = maxi(1, floori((d - 10) / 14.5 + .01))
	else:
		vis = m_items.size()
	var nc: int = int(o.get("cols", 0)) if Datos.CAL else 0   # 0.52 (lo pidió el usuario: «más ordenado»): en rejilla, todas y la caja de su tamaño
	if nc > 0:
		vis = m_items.size()
		lh = 12 * us   # 0.52 (medido en píxeles: 7,5 u entre filas): la rejilla, más prieta
		menu_box.add_theme_stylebox_override("panel", caja(us, 2, 3))
	menu_box.set_meta("cabe", full and Datos.CAL and not o.has("rows") and vis >= m_items.size())
	var fl: bool = (full and not menu_box.get_meta("cabe")) or vis < m_items.size()
	if m_i < m_top:
		m_top = m_i
	if m_i >= m_top + vis:
		m_top = m_i - vis + 1
	if Datos.CAL:   # 1.50: si caben más filas (la descripción de ahora es más corta), sin hueco debajo de la última
		m_top = clampi(m_top, 0, maxi(0, m_items.size() - vis))
	# 0.72: si alguna fila de la lista lleva icono, las que no lo llevan reservan su hueco: el borde izquierdo de las etiquetas, recto
	var ic_w := 0.0
	if Datos.CAL:
		for it2 in m_items:
			if it2.get("ic"):
				ic_w = maxf(ic_w, Atlas.ic_px(it2.ic.get_width(), us) + 2 * us)
			elif it2.get("sw"):
				ic_w = maxf(ic_w, 10 * us)
	_pm_titulo(o, ic_w)   # R57 (0.78): _pinta_menu eran 204 líneas; el título, cada fila y la descripción, en su función
	if fl:
		menu_col.add_child(_flecha("▲" if m_top > 0 else "", "up"))
	var lista: Container = GridContainer.new() if g or nc > 0 else VBoxContainer.new()
	if g or nc > 0:
		lista.columns = 2 if g else nc
	var celda := 0.0
	if nc > 0:
		for it in m_items:
			celda = maxf(celda, letra.get_string_size(it.label, HORIZONTAL_ALIGNMENT_LEFT, -1, roundi(fs)).x)
		celda = ceilf(celda + 10 * us)
		lista.add_theme_constant_override("h_separation", roundi(3 * us))   # entre columnas, no después de la última
	lista.add_theme_constant_override("separation", 0)
	lista.add_theme_constant_override("h_separation", 0)
	lista.add_theme_constant_override("v_separation", 0)
	if full and not menu_box.get_meta("cabe"):
		lista.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var maxw := (170 - 14 - 4) * us if cls == "right" else 1e9
	if Datos.CAL and cls == "right":   # 1.50: el menú de la derecha se ensancha hasta casi toda la pantalla antes de cortar
		maxw = maxf(maxw, ui_rect().size.x * .9 - 18 * us)
	elif Datos.CAL and full:   # 1.50: a toda pantalla, la fila no la ensancha (el nombre entero va abajo, en la descripción)
		maxw = ui_rect().size.x - 6 * us - 18 * us
	for k in range(m_top, mini(m_items.size(), m_top + vis)):
		lista.add_child(_pm_fila(m_items[k], k, lh, fs, ic_w, nc, celda, full, maxw, g))
	menu_col.add_child(lista)
	if fl:
		menu_col.add_child(_flecha("▼" if m_top + vis < m_items.size() else "", "down"))
	_pm_desc(o, fs, full, cls)
	menu_box.set_meta("cls", cls)
	_coloca.call_deferred()

# el título del menú con su raya (R57)
func _pm_titulo(o: Dictionary, ic_w: float) -> void:
	if o.get("title"):
		var t := HBoxContainer.new()
		if Datos.CAL:   # 0.74: el título arranca en la misma columna que las etiquetas de la lista
			t.add_theme_constant_override("separation", 0)   # el hueco lo ponen los espaciadores, no el tema
			var sang := Control.new()
			sang.custom_minimum_size = Vector2(10 * us + ic_w, 0)
			t.add_child(sang)
		var a := Label.new()
		a.text = o.title
		pon_letra(a, negrita, 8.5 * us, LINEA, 0, false)
		a.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		t.add_child(a)
		if o.get("title2"):
			if Datos.CAL:   # con Ribera Pixel la fecha y el dinero se tocaban: un hueco fijo entre los dos
				var hueco2 := Control.new()
				hueco2.custom_minimum_size = Vector2(4 * us, 0)
				t.add_child(hueco2)
			var b := Label.new()
			b.text = o.title2
			pon_letra(b, negrita, 8.5 * us, LINEA, 0, false)
			t.add_child(b)
		menu_col.add_child(t)
		var raya := ColorRect.new()
		raya.color = LINEA2
		raya.custom_minimum_size = Vector2(0, maxf(1, us))
		menu_col.add_child(raya)
		var hueco := Control.new()
		hueco.custom_minimum_size = Vector2(0, 3 * us)
		menu_col.add_child(hueco)

# una fila de la lista: la marca, el icono o el color, la etiqueta y lo de la derecha (R57)
func _pm_fila(it: Dictionary, k: int, lh: float, fs: float, ic_w: float, nc: int, celda: float, full: bool, maxw: float, g: bool) -> Control:
	var f := HBoxContainer.new()
	f.add_theme_constant_override("separation", 0)
	f.custom_minimum_size = Vector2(0, lh)
	var mk := Control.new()
	mk.custom_minimum_size = Vector2(10 * us, lh)
	if k == m_i:
		mk.draw.connect(func():
			mk.draw_colored_polygon(PackedVector2Array([Vector2(0, 3.5 * us), Vector2(5 * us, 7.5 * us), Vector2(0, 11.5 * us)]), Color("#404048")))
	f.add_child(mk)
	var ic = it.get("ic")
	if ic:
		var tr := TextureRect.new()
		tr.texture = ic
		tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		var lado := Atlas.ic_px(ic.get_width(), us)
		tr.custom_minimum_size = Vector2(lado, lado)
		tr.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		f.add_child(tr)
		var e := Control.new()
		e.custom_minimum_size = Vector2(2 * us, 0)
		f.add_child(e)
	elif it.get("sw"):
		var swc: String = it.sw
		var sw_ := Control.new()
		sw_.custom_minimum_size = Vector2(10 * us, lh)
		sw_.draw.connect(func():
			var y0 := (lh - 6 * us) / 2
			sw_.draw_rect(Rect2(-.8 * us, y0 - .8 * us, 7.6 * us, 7.6 * us), Color("#404048"))
			sw_.draw_rect(Rect2(0, y0, 6 * us, 6 * us), Color(swc)))
		f.add_child(sw_)
	elif ic_w > 0:
		# la fila de una sección («▶ Semillas»): su flecha va en la columna del icono, no delante del texto
		var e2 := Label.new()
		e2.custom_minimum_size = Vector2(ic_w, lh)
		e2.text = "▸" if String(it.label).begins_with("▸ ") else ""
		e2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		e2.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		pon_letra(e2, letra, fs * .8, GRIS)
		f.add_child(e2)
	var fs2 := roundi(fs)
	var cp := _tinta_cap(letra, fs2)
	var l := TxtFila.new()
	l.txt = String(it.label).substr(2) if Datos.CAL and ic_w > 0 and String(it.label).begins_with("▸ ") else it.label
	l.f = letra
	l.fs = fs2
	l.cp = cp
	l.col = DIS if it.get("disabled") else INK
	l.sombra = SOMBRA
	l.set_meta("fila_txt", true)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var lw := letra.get_string_size(it.label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs2).x + 2
	var rw := 0.0
	var r: TxtFila = null
	if it.get("right") != null:
		r = TxtFila.new()
		r.txt = str(it.right)
		r.f = letra
		r.fs = fs2
		r.cp = cp
		r.col = GRIS
		r.sombra = SOMBRA
		r.set_meta("fila_txt", true)
		r.custom_minimum_size.x = roundf(letra.get_string_size(r.txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs2).x) + 2
		rw = r.custom_minimum_size.x + 10 * us
	if nc > 0:
		f.custom_minimum_size.x = celda
		l.custom_minimum_size.x = lw
	elif full or lw + rw + 22 * us > maxw:
		l.clip = true
		l.custom_minimum_size.x = minf(lw, maxf(20 * us, maxw - rw - 22 * us - (12 * us if it.get("ic") or it.get("sw") else 0.0)))
	else:
		l.custom_minimum_size.x = lw
	f.add_child(l)
	if r:
		var e := Control.new()
		e.custom_minimum_size = Vector2(10 * us, 0)
		f.add_child(e)
		f.add_child(r)
	if g:
		f.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var idx := k
	f.mouse_filter = Control.MOUSE_FILTER_STOP
	f.gui_input.connect(func(e):
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and menu_box.has_meta("clic"):
			menu_box.get_meta("clic").call(idx))
	return f

# la descripción de la fila elegida, debajo de la lista (R57)
func _pm_desc(o: Dictionary, fs: float, full: bool, cls: String) -> void:
	if o.get("desc") or ((full or cls == "right") and Datos.CAL and _desc_sel(fs) != ""):
		var raya := ColorRect.new()
		raya.color = LINEA2
		raya.custom_minimum_size = Vector2(0, maxf(1, us))
		menu_col.add_child(raya)
		var hueco := Control.new()
		hueco.custom_minimum_size = Vector2(0, 3 * us)
		menu_col.add_child(hueco)
		var dl := Label.new()
		dl.text = _desc_sel(fs)
		dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		dl.custom_minimum_size = Vector2(0, desc_min() * us)
		pon_letra(dl, letra, 8.5 * us, INK, 11.5 * us)
		menu_col.add_child(dl)

# la descripción de la fila elegida; 1.50: si su nombre no cabe en la fila, entero delante
func _desc_sel(fs: float) -> String:
	var it: Dictionary = m_items[m_i]
	var dsc: String = it.get("desc", "")
	var cls: String = m_o.get("cls", "right")
	if not Datos.CAL or not cls in ["full", "right"]:
		return dsc
	var lab := str(it.get("label", ""))
	var rt := str(it.right) if it.get("right") != null else ""
	var w := letra.get_string_size(lab, HORIZONTAL_ALIGNMENT_LEFT, -1, roundi(fs)).x + 2 + (letra.get_string_size(rt, HORIZONTAL_ALIGNMENT_LEFT, -1, roundi(fs)).x + 12 * us if rt != "" else 0.0)
	var hay: float = (ui_rect().size.x - 6 * us - 18 * us if cls == "full" else maxf((170 - 14 - 4) * us, ui_rect().size.x * .9 - 18 * us)) - 10 * us - (12 * us if it.get("ic") or it.get("sw") else 0.0)
	if w <= hay:
		return dsc
	return lab + ("\n" + dsc if dsc != "" else "")

# 0.72: el pie de los menús reservaba siempre dos líneas (24 u) para una descripción que casi siempre ocupa una: quedaba un hueco
# en blanco debajo y una fila menos en la lista (en una función: Datos.CAL cambia después de cargar el script)
func desc_min() -> float:
	return 11.5 if Datos.CAL else 24.0
const FLECHA_H := 8.5    # alto de la fila de la flecha ▲▼ de los menús (0.72; antes 5 u, 15 px en el móvil: no se veía ni se tocaba)
const FLECHA_FS := 8.0   # su letra
func _flecha(t: String, b := "") -> Label:
	var a := Label.new()
	a.text = t
	if t != "" and b != "":   # 1.31: se toca como la cruceta
		a.mouse_filter = Control.MOUSE_FILTER_STOP
		a.gui_input.connect(func(e):
			if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and menu_box.has_meta("flecha"):
				menu_box.get_meta("flecha").call(b))
	a.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	a.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	# 0.72: la marca de «sigue la lista» era de 4 u en una caja de 140: se ve y se toca (8,5 u de alto, el triángulo más grande)
	a.custom_minimum_size = Vector2(0, (FLECHA_H if Datos.CAL else 5.0) * us)
	a.clip_text = true
	pon_letra(a, letra, (FLECHA_FS if Datos.CAL else 6.0) * us, ROJO, 0, false)
	return a

# coloca diálogo, menú y aviso en el escenario .ui (en el HTML, el CSS)
# la esquina de arriba a la izquierda del cuadro, recta solo mientras el saliente del busto empalma ahí
# (lo dijo el usuario: «únicamente esa esquina… el reborde del Sprite no lo quites»)
func _esq_dlg(si: bool) -> void:
	var sb := dlg.get_theme_stylebox("panel")
	if sb is Caja:
		(sb as Caja).esq_recta(si)

func _coloca() -> void:
	if oraculo:
		return
	var R := ui_rect()
	if dlg.visible:
		# con el busto, la ficha va dentro de la caja, a la izquierda: el retrato en su marco, a RETRATO_M u del canto, y el nombre
		# en una cinta del ancho del marco pegada a su pie; el texto, a su derecha. La caja crece hasta el alto de la ficha.
		var rw := retrato_w()
		var con := retrato.visible
		# el cuadro mide lo que pide el texto, con busto o sin él (lo dijo el usuario: «me da la sensación que
		# el cuadro de texto es siempre igual y que se adapta el texto al cuadro. Pero tiene que ser quid pro quo»)
		dlg.custom_minimum_size = Vector2(R.size.x - 6 * us, (24 if Datos.CAL else 44) * us)
		dlg.size = Vector2(R.size.x - 6 * us, 0)
		# en el combate, el texto no pasa por debajo del menú de la derecha (118 de ancho): .dlg con padding-right 126 en el CSS
		var bt: bool = menu_box.visible and menu_box.get_meta("cls", "right") == "battle"
		dlg.get_theme_stylebox("panel").content_margin_right = ((126 if bt else 10) + 2) * us
		dlg.get_theme_stylebox("panel").content_margin_left = ((RETRATO_M + rw + 2 + 7) if con else (10 + 2)) * us
		dlg.reset_size()
		dlg.size.x = R.size.x - 6 * us
		# si al busto le falta poco para caber, el cuadro da esos pocos u en vez de dejarlo asomar en un escalón de
		# dos píxeles: el saliente se reserva para cuando el busto asoma de verdad (lo dijo el usuario, con el aire)
		if con:
			# el hueco por encima y por debajo de la ficha, par, para que al centrarla salga el mismo aire arriba
			# y abajo y no asome el escalón de medio u (RETRATO_M es 5,5)
			var h_f: float = (retrato_h() + 2 + 2 * ceilf(RETRATO_M)) * us
			if dlg.size.y < h_f and h_f - dlg.size.y <= SAL_SUBE * us:
				dlg.size.y = h_f
		dlg.position = Vector2(R.position.x + 3 * us, R.end.y - 3 * us - dlg.size.y)
		dlg_nm_txt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if con else HORIZONTAL_ALIGNMENT_LEFT
		dlg_nm.add_theme_stylebox_override("panel", plana(LINEA, 0, 0, 5 * us) if con else plana(LINEA, 3 * us, 2.5 * us, 5 * us))
		dlg_nm.custom_minimum_size = Vector2((rw + 2) * us if con else 0.0, 0)
		dlg_nm.reset_size()
		dlg_nm.position = dlg.position + Vector2(6 * us, -12 * us)
		if con:
			var rh := retrato_h()
			retrato.size = Vector2(rw, rh) * us
			# la ficha se ancla al pie del cuadro, a RETRATO_M del canto por la izquierda y por abajo; si el
			# busto no cabe en lo que mide el cuadro, asoma por arriba y el saliente sube a rodearlo.
			# Y cuando el cuadro da de sí más que la ficha, la ficha se centra en vez de quedarse abajo
			# (lo dijo el usuario: «ese aire encima del Sprite del personaje queda mal»): el aire sobrante se
			# reparte arriba y abajo en lugar de amontonarse encima del busto. Las dos reglas empalman: en el
			# límite el centro cae en el pie, así que el min() pasa de una a otra sin salto
			var y_pie: float = dlg.position.y + dlg.size.y - (RETRATO_M + 1 + rh) * us
			var y_cen: float = dlg.position.y + (dlg.size.y - (rh + 2) * us) * 0.5 + us   # el marco, no el busto: un u más
			# anclada al pie, redondeando como siempre; centrada, con floorf, para que el u que sobra de un hueco
			# impar caiga debajo del busto y no encima (lo dijo el usuario: el aire de encima es lo que queda mal)
			var y_r: float = (y_pie - dlg.position.y) / us
			# (0.85: centrada, al píxel más cercano; con floorf el medio u de un hueco impar caía entero debajo y en
			# inglés, con una línea más, la ficha quedaba 1,7 u baja: el aire de arriba y el de abajo, a la par)
			y_r = roundf(y_r) if y_pie <= y_cen else roundf((y_cen - dlg.position.y) / us)
			retrato.position = Vector2(dlg.position.x + (RETRATO_M + 1) * us, dlg.position.y + y_r * us)
			var sm := StyleBoxFlat.new()
			sm.bg_color = Retrato.FONDO
			sm.border_color = LINEA
			sm.set_border_width_all(maxi(1, int(us)))
			retrato_marco.add_theme_stylebox_override("panel", sm)
			retrato_marco.position = retrato.position - Vector2(us, us)
			retrato_marco.size = retrato.size + Vector2(2 * us, 2 * us)
			dlg_nm.size.x = retrato_marco.size.x
			dlg_nm.position = retrato_marco.position + Vector2(0, retrato_marco.size.y - dlg_nm.size.y)
			# el saliente: por arriba y por los dos lados de la ficha, con el lado izquierdo en el del cuadro y
			# el pie justo donde acaba el canto de arriba del cuadro, para que cada capa se junte con la suya
			var y0: float = retrato_marco.position.y - (SAL_AIRE + SAL_CANTO) * us
			if y0 < dlg.position.y - 0.5:
				dlg_sal.position = Vector2(dlg.position.x, y0)
				dlg_sal.size = Vector2(retrato_marco.size.x + 2 * (SAL_AIRE + SAL_CANTO) * us, dlg.position.y + SAL_PIE * us - y0)
				dlg_sal.show()
				_esq_dlg(true)
			else:
				dlg_sal.hide()
				_esq_dlg(false)
		else:
			dlg_sal.hide()
			_esq_dlg(false)
		dlg_more.position = dlg.position + dlg.size - Vector2(8 * us + 8 * us, 4 * us + 5 * us)
		_mide_dlg()
		dlg_more.size = Vector2(8 * us, 7 * us)
		# La primera vez, el texto aún no sabe su ancho y el cuadro sale de toda la pantalla; se recoloca al fotograma siguiente
		if dlg.size.y > R.size.y * 0.6 and not get_tree().process_frame.is_connected(_coloca):
			get_tree().process_frame.connect(_coloca, CONNECT_ONE_SHOT)
	if menu_box.visible:
		var cls: String = menu_box.get_meta("cls", "right")
		menu_box.custom_minimum_size = Vector2(60 * us, 0)
		if cls == "full":
			menu_box.custom_minimum_size = R.size - Vector2(6 * us, 6 * us)
			if menu_box.get_meta("cabe", false):   # caben todas las filas: la caja, del alto de lo que lleva (sin aire debajo)
				menu_box.custom_minimum_size.y = 0
				menu_box.reset_size()
				menu_box.size.x = R.size.x - 6 * us
			else:
				menu_box.size = menu_box.custom_minimum_size
			menu_box.position = R.position + Vector2(3 * us, 3 * us)
		elif cls == "battle":
			# 1.60 (lo dijo el usuario: el aire de más que quedaba abajo): la caja, del alto de sus filas y su margen, no de 44 u fijas
			menu_box.custom_minimum_size = Vector2(118 * us, 0)
			menu_box.reset_size()
			menu_box.position = Vector2(R.end.x - 3 * us - menu_box.size.x, R.end.y - 3 * us - menu_box.size.y)
		else:
			menu_box.reset_size()
			if cls == "start":
				menu_box.position = Vector2(R.end.x - 3 * us - menu_box.size.x, R.position.y + 3 * us)
			elif cls == "centro":   # 0.52: la rejilla (el cumpleaños), en el centro
				menu_box.position = (R.get_center() - menu_box.size / 2).round()
			elif cls == "titulo":   # 1.35: centrados, abajo, sin subir del lema
				var tope: float = maxf(_tit_fin() + 4 * us, tit_fila.end.y + 4 * us)
				menu_box.position = Vector2(roundf(R.get_center().x - menu_box.size.x / 2), maxf(tope, R.end.y - 6 * us - menu_box.size.y))
			else:
				# 0.72: el menú de una pregunta, justo encima del diálogo, no a 49 u fijas del suelo: con el busto la caja mide unas
				# 70 u y el menú le caía encima, tapando lo que se pregunta
				var tope: float = R.end.y - 49 * us
				if Datos.CAL and dlg.visible:
					tope = minf(tope, dlg.position.y - 3 * us)
				menu_box.position = Vector2(R.end.x - 3 * us - menu_box.size.x, maxf(R.position.y + 3 * us, tope - menu_box.size.y))
	if lector.visible and not lector_rev.is_empty():   # la revista: el texto, en el hueco que le deja la plana dibujada
		toast_box.hide()   # con la revista abierta, nada encima de la plana (el HUD ya se esconde en update_hud)
		var z: Rect2i = rev_zona()
		lector.custom_minimum_size = Vector2.ZERO
		lector.size = Vector2(z.size.x * u, z.size.y * u)
		lector.position = (scr.position + Vector2(z.position.x * u, z.position.y * u)).round()
		_rev_cuerpo(z)
	elif lector.visible:   # como un menú a toda altura
		lector.custom_minimum_size = R.size - Vector2(6 * us, 6 * us)
		lector.size = lector.custom_minimum_size
		lector.position = R.position + Vector2(3 * us, 3 * us)
		if Datos.CAL:   # 0.52 (lo pidió el usuario: «lo que ocupe el texto y un extra por cada lado, pero no más»): si cabe, la caja, del ancho de su
			# línea más larga y del alto de sus líneas, con el margen de la caja alrededor, en el centro
			if lector_pags.size() == 1:   # sin scroll, sin ▲▼ (se vuelve a poner si no cabe)
				lector_pie.text = I18n.v("B VOLVER")
			var sb := lector.get_theme_stylebox("panel")
			var lc: VBoxContainer = lector.get_child(0)
			var mx: float = sb.get_margin(SIDE_LEFT) + sb.get_margin(SIDE_RIGHT)
			var fnt := lector_txt.get_theme_font("font")
			var fsz := lector_txt.get_theme_font_size("font_size")
			var ancho: float = (lc.get_child(0) as Control).get_combined_minimum_size().x
			for l in lector_txt.text.split("\n"):
				ancho = maxf(ancho, fnt.get_string_size(l, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz).x)
			var w: float = minf(lector.size.x, ceilf(ancho + mx + 2 * us))
			var resto: float = sb.get_margin(SIDE_TOP) + sb.get_margin(SIDE_BOTTOM) + (lc.get_child(0) as Control).get_combined_minimum_size().y + lc.get_theme_constant("separation")
			lector_txt.size = Vector2(w - mx, 0)   # el ancho que tendrá: el alto de sus líneas
			var txt_h: float = lector_txt.get_combined_minimum_size().y
			var cabe := resto + txt_h < lector.size.y
			# si cabe, sin barra de scroll (que le quitaría ancho al texto y otra línea)
			lector_sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED if cabe else ScrollContainer.SCROLL_MODE_AUTO
			if cabe:
				lector.custom_minimum_size = Vector2.ZERO
				lector.size = Vector2(w, ceilf(resto + txt_h))
				lector.position = (R.get_center() - lector.size / 2).round()
			elif lector_pags.size() == 1:
				lector_pie.text = I18n.v("▲▼ · B VOLVER")
	if name_box.visible:
		name_box.reset_size()
		name_box.position = R.get_center() - name_box.size / 2
	if import_box.visible:
		import_box.reset_size()
		import_box.position = R.get_center() - import_box.size / 2
	if hud.visible:
		hud.reset_size()
		hud.position = scr.position + Vector2(HUD_M * u, HUD_M * u)
	if vc_info.visible:
		# con Ribera Pixel el nombre de la carpa pide un poco más de sitio (antes se cortaba con puntos suspensivos)
		var vcw: float = (74.0 if Datos.CAL else 66.0) * u
		vc_info.position = Vector2(3 * u, 3 * u)
		vc_info.size = Vector2(vcw, 0)
		vc_info.reset_size()
		vc_info.size.x = vcw
	if bE.visible and Datos.CAL:   # el enemigo arriba a la izquierda: su caja y, debajo, la del jugador, arriba a la derecha
		bE.reset_size()
		bP.reset_size()
		var w := maxf(bE.size.x, bP.size.x)
		bE.position = Vector2(escena.size.x - be_r - w, 4 * u)
		bP.position = Vector2(bE.position.x, bE.position.y + bE.size.y + 3 * u)   # acaba en la fila 82: la gorra del protagonista, en la 86
		bE.size.x = w
		bP.size.x = w
	elif bE.visible:
		bE.reset_size()
		bE.position = Vector2(6 * u, 8 * u)
		bP.reset_size()
		bP.position = Vector2(escena.size.x - bp_r - bP.size.x, escena.size.y - 49 * u - bP.size.y)
		if Datos.PLAY and bP.position.x < escena.size.x / 2:   # 1.58 (lo pidió el usuario): si A, B o START la echan encima del jugador, debajo de la del enemigo
			bP.position = Vector2(bE.position.x, bE.position.y + bE.size.y + 4 * u)
	coloca_toast()

# el aviso, sin pisar la ficha, el HUD ni SONIDO: de ancho, lo que quepa a la derecha de la ficha (el texto pasa a dos líneas);
# si choca con el HUD, a su derecha si cabe y, si no, debajo; con un menú a pantalla completa, encima de él y abajo (sobre la descripción)
func coloca_toast() -> void:
	if not toast_box.visible:
		return
	var R := ui_rect()
	var lo := R.position.x
	if vc_info.visible:
		lo = maxf(lo, escena.position.x + vc_info.position.x + vc_info.size.x + 3 * us)
	var hi := R.end.x
	var cajax := 2 * ((4 if Datos.CAL else 10) + 2) * us
	var plano := toast_txt.get_parsed_text()
	var wl := 0.0
	# 0.52: con la letra y el tamaño de verdad (TAMAÑO DE TEXTO) y en negrita, la más ancha: antes, «la tía» saltaba de línea
	var fsz: int = toast_txt.get_theme_font_size("normal_font_size") if Datos.CAL else roundi(9 * us)
	for linea in plano.split("\n"):
		wl = maxf(wl, (negrita if Datos.CAL else letra).get_string_size(linea, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz).x + 2)
	wl = minf(wl, minf(210 * us - cajax, hi - lo - cajax))
	toast_txt.custom_minimum_size = Vector2(wl, 0)
	toast_txt.size = Vector2(wl, 0)
	toast_box.size = Vector2(wl + cajax, 0)
	toast_box.reset_size()
	toast_box.position.x = clampf(R.get_center().x - toast_box.size.x / 2, lo, maxf(lo, hi - toast_box.size.x))
	toast_box.position.y = R.position.y + 24 * us
	var full: bool = menu_box.visible and menu_box.get_meta("cls", "right") == "full"
	if full != (toast_box.get_index() > menu_box.get_index()):
		move_child(toast_box, menu_box.get_index())
	if full:
		toast_box.position.y = menu_box.position.y + menu_box.size.y - 6 * us - toast_box.size.y
		return
	if hud.visible:
		var H := Rect2(hud.position, hud.size)
		if H.intersects(Rect2(toast_box.position, toast_box.size)):
			if H.end.x + 3 * us + toast_box.size.x <= hi:
				toast_box.position.x = maxf(toast_box.position.x, H.end.x + 3 * us)
			else:
				toast_box.position.y = H.end.y + 2 * us
	var so := Rect2(botones.SONIDO.position, botones.SONIDO.size)
	if so.intersects(Rect2(toast_box.position, toast_box.size)):
		toast_box.position.y = maxf(toast_box.position.y, so.end.y + 2 * us)

# <small>…</small> (rótulo de arriba, en una línea aparte), <br>, <em> y las entidades de esc()
func html_bb(h: String) -> String:
	var t := h.replace("[", "[lb]")
	var re := RegEx.create_from_string("<small>(.*?)</small>")
	t = re.sub(t, "[font_size=%d][color=#46749a][b]$1[/b][/color][/font_size]\n" % roundi(7 * us), true)
	t = t.replace("<br>", "\n").replace("<em>", "[b][color=#e04040]").replace("</em>", "[/color][/b]")
	return t.replace("&lt;", "<").replace("&gt;", ">").replace("&quot;", "\"").replace("&amp;", "&")

var toast_t := 0
func toast(html: String, ms := 2400.0) -> void:
	if gancho_toast.is_valid():
		gancho_toast.call(html, ms)
	if not oraculo:
		toast_txt.text = "[center]" + html_bb(I18n.vt(html)) + "[/center]"
		toast_box.show()
		coloca_toast.call_deferred()
	M.quita(toast_t)
	toast_t = M.timeout(func():
		if not oraculo:
			toast_box.hide(), ms)

static func esc(s) -> String:
	return str(s).replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;")

# el fundido de 07-interfaz (.fade, transición de 0,22 s) y su espera de 240 ms
var fade_tw: Tween
var fade_blanco := false
func fade_pon(to: float, white: bool, inmediato := false) -> void:
	if oraculo:
		return
	fade_blanco = white
	var c := Color.WHITE if white else Color.BLACK
	if fade_tw:
		fade_tw.kill()
	if inmediato:
		fade_el.color = Color(c, to)
		return
	fade_el.color = Color(c, fade_el.color.a)
	fade_tw = create_tween()
	fade_tw.tween_property(fade_el, "color:a", to, .22)

func fade(to: float, white := false) -> void:
	fade_pon(to, white)
	await wait(240)

# la cortinilla del combate (.wipe.go: de la raya del medio a toda la pantalla en 8 pasos, 0,45 s)
var wipe_t0 := -1.0
func wipe_go() -> void:
	wipe_t0 = M.reloj
	if not oraculo:
		wipe.show()

func wipe_fuera() -> void:
	wipe_t0 = -1.0
	if not oraculo:
		wipe.hide()

func _pinta_wipe() -> void:
	if wipe_t0 < 0:
		return
	var k := minf(8, floorf((M.reloj - wipe_t0) / 450.0 * 8)) / 8.0
	var h := wipe.size.y
	if Datos.PLAY:   # fase 2 del plan (C6): la de la tienda, en persiana de 8 lamas verticales que se cierran a la vez
		var w := wipe.size.x / 8.0
		for i in 8:
			wipe.draw_rect(Rect2(i * w, 0, ceilf(w * k), h), Color.BLACK)
		return
	wipe.draw_rect(Rect2(0, h / 2 * (1 - k), wipe.size.x, h * k), Color.BLACK)

# ---------- HUD (14-render updateHUD) ----------
var hud_heat := 0
var hud_sosp := -1   # la barra de sospecha (1.10): -1 sin patrullas en el mapa
var hud_alarma := false
var hud_orden := false   # (1.11) con la orden de registro, la barra dice ORDEN
var hud_tab := Control.new()
var hud_filas := []   # 1.50: [[etiqueta, valor, color]] del recuadro; vacío, sin recuadro (sin Datos.CAL)
var hud_tapado := false   # 0.72: un menú a pantalla completa o el START lo esconde hasta que se cierra
var hud_ultimo := []   # R15: lo último que se puso; si no cambia, nada
func hud_pon(t: String, heat: int, sosp := -1, alarma := false, orden := false, filas := []) -> void:
	if oraculo:
		return
	var a := [t, heat, sosp, alarma, orden, filas]
	if hud.visible and a == hud_ultimo:
		return
	hud_ultimo = a.duplicate(true)
	hud_txt.text = t
	hud_filas = filas
	hud_tab.visible = not filas.is_empty()
	hud_tab.queue_redraw()
	hud_heat = heat
	hud_orden = orden
	hud_sosp = sosp
	hud_alarma = alarma
	if hud_tapado:   # 0.72: con un menú que tapa la pantalla, el HUD no vuelve solo (el bucle llama a update_hud)
		hud.hide()
	else:
		hud.show()
	hud_bar.queue_redraw()
	_coloca.call_deferred()

# el HUD (1.22, más pequeño): los mismos números que .hud en el CSS
const HUD_FS := 6.5   # letra
const HUD_LH := 7.5   # alto de línea
const HUD_M := 2.0    # margen a la pantalla
const HUD_PV := 1.5
const HUD_PH := 3.0
const HUD_R := 2.0
const HUD_BW := 28.0  # barra
const HUD_BH := 2.5
const HUD_GAP := 2.5

# El recuadro, etiqueta a la izquierda y cifra a la derecha, con una raya arriba y abajo
const HUD_TAB_SEP := 6.0   # entre la etiqueta más larga y la cifra más larga
func _pinta_hud_tab() -> void:
	var f := negrita
	var fs := roundi(HUD_FS * u)
	var lh := HUD_LH * u
	var we := 0.0
	var wv := 0.0
	for r in hud_filas:
		we = maxf(we, f.get_string_size(r[0], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x)
		wv = maxf(wv, f.get_string_size(r[1], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x)
	var w := maxf(we + HUD_TAB_SEP * u + wv, HUD_BW * u + 40 * u)
	var pad := 1.5 * u
	var raya := Color(1, 1, 1, .22)
	hud_tab.draw_rect(Rect2(0, pad * .5, w, maxf(1, roundf(.5 * u))), raya)
	var y := pad
	for r in hud_filas:
		var by := y + f.get_ascent(fs) + (lh - f.get_height(fs)) / 2
		hud_tab.draw_string(f, Vector2(0, by), r[0], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color("#9fc0ac"))
		var vw := f.get_string_size(r[1], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		hud_tab.draw_string(f, Vector2(w - vw, by), r[1], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, r[2])
		y += lh
	hud_tab.draw_rect(Rect2(0, y + pad * .5 - maxf(1, roundf(.5 * u)), w, maxf(1, roundf(.5 * u))), raya)
	hud_tab.custom_minimum_size = Vector2(w, y + pad)

func _pinta_hud_bar() -> void:
	var f := negrita
	var fs := roundi(HUD_FS * u)
	var lh := HUD_LH * u
	var eti := I18n.v("ORDEN") if hud_orden else I18n.v("CALOR")
	hud_bar.draw_string(f, Vector2(0, f.get_ascent(fs) + (lh - f.get_height(fs)) / 2), eti, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color("#eef8f0"))
	var x := f.get_string_size(eti, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + HUD_GAP * u
	var y := (lh - HUD_BH * u) / 2
	hud_bar.draw_rect(Rect2(x, y, HUD_BW * u, HUD_BH * u), Color("#2e3a34"))
	hud_bar.draw_rect(Rect2(x, y, HUD_BW * u * hud_heat / 100.0, HUD_BH * u), Color("#f04040") if hud_heat >= 70 else Color("#f0a030"))
	var w := x + HUD_BW * u
	if hud_sosp >= 0:
		var et := "¡ALARMA!" if hud_alarma else "SOSPECHA"
		hud_bar.draw_string(f, Vector2(0, lh + f.get_ascent(fs) + (lh - f.get_height(fs)) / 2), et, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color("#eef8f0"))
		var x2 := f.get_string_size(et, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + HUD_GAP * u
		hud_bar.draw_rect(Rect2(x2, lh + y, HUD_BW * u, HUD_BH * u), Color("#2e3a34"))
		hud_bar.draw_rect(Rect2(x2, lh + y, HUD_BW * u * (100 if hud_alarma else hud_sosp) / 100.0, HUD_BH * u), Color("#f04040") if hud_alarma else Color("#e8d040"))
		w = maxf(w, x2 + HUD_BW * u)
	hud_bar.custom_minimum_size = Vector2(w, lh * 2 if hud_sosp >= 0 else lh)

# ---------- ficha de la carpa (vcInfo): [título, [líneas]] · una línea que empieza por «!» va en rojo ----------
var vc_lineas := []
func vc_info_pon(lineas) -> void:
	if oraculo:
		return
	if lineas == null:
		vc_info.hide()
		_coloca.call_deferred()
		return
	vc_lineas = lineas
	vc_info.show()
	vc_info_pinta()

func vc_info_pinta() -> void:
	for c in vc_info_col.get_children():
		vc_info_col.remove_child(c)
		c.queue_free()
	var t := Label.new()
	t.text = vc_lineas[0]
	pon_letra(t, negrita, 7 * u, LINEA)
	t.clip_text = true
	t.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	vc_info_col.add_child(t)
	var raya := ColorRect.new()
	raya.color = LINEA2
	raya.custom_minimum_size = Vector2(0, maxf(1, u))
	vc_info_col.add_child(raya)
	var h := Control.new()
	h.custom_minimum_size = Vector2(0, 1.5 * u)
	vc_info_col.add_child(h)
	for l in vc_lineas[1]:
		var n := Label.new()
		var rojo: bool = l.begins_with("!")
		n.text = l.substr(1) if rojo else l
		pon_letra(n, negrita if rojo else letra, 6.5 * u, ROJO if rojo else INK, 8.5 * u)
		n.clip_text = true
		n.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		vc_info_col.add_child(n)
	_coloca.call_deferred()

# ---------- cajas del combate (13-combate bhudBuild/bhud): {e: [nombre, etiqueta, fracción, color], p: [nombre, g, fracción, color, num]} ----------
var bh := {}
func bhud_pon(datos) -> void:
	if oraculo:
		return
	if datos == null:
		bE.hide()
		bP.hide()
		return
	bh = datos
	bE.show()
	bP.show()
	bhud()

func bhud() -> void:
	if bh.is_empty():
		return
	for par in [[bE, bh.e, false], [bP, bh.p, true]]:
		var box: PanelContainer = par[0]
		var v: Array = par[1]
		for c in box.get_children():
			box.remove_child(c)
			c.queue_free()
		var col := VBoxContainer.new()
		col.add_theme_constant_override("separation", 0)
		col.custom_minimum_size = Vector2((104 - 16) * u, 0)
		var fila := HBoxContainer.new()
		var a := Label.new()
		a.text = v[0]
		pon_letra(a, letra, 8.5 * u, INK, 11 * u)
		a.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		fila.add_child(a)
		if par[2]:
			var g := Label.new()
			g.text = v[1]
			pon_letra(g, letra, 8.5 * u, INK, 11 * u)
			fila.add_child(g)
		col.add_child(fila)
		var hp := Control.new()
		hp.custom_minimum_size = Vector2(0, 11 * u)
		var etq: String = I18n.v("VIDA") if par[2] else v[1]
		var fr: float = v[2]
		var cc: Color = v[3]
		hp.draw.connect(func():
			var fs := roundi(7.5 * u)
			hp.draw_string(negrita, Vector2(0, negrita.get_ascent(fs) + (11 * u - negrita.get_height(fs)) / 2), etq, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color("#d08a20"))
			var x := negrita.get_string_size(etq, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + 3 * u
			var y := (11 * u - 3.5 * u) / 2
			var w := hp.size.x - x
			var sb := plana(Color("#3a3a44"), 2 * u)
			sb.draw(hp.get_canvas_item(), Rect2(x, y, w, 3.5 * u))
			if fr > 0:
				var sb2 := plana(cc, 2 * u)
				sb2.draw(hp.get_canvas_item(), Rect2(x + .6 * u, y + .6 * u, (w - 1.2 * u) * minf(1, fr), 2.3 * u)))
		col.add_child(hp)
		if par[2]:
			var n := Label.new()
			n.text = v[4]
			n.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			pon_letra(n, letra, 8.5 * u, INK, 11 * u)
			col.add_child(n)
		box.add_child(col)
	_coloca.call_deferred()

# ---------- título (.title) ----------
# (lo pidió el usuario): el rótulo, el lema y, debajo, los botones (el menú «titulo»); detrás, la partida de fondo (pinta.gd)
const LEMA := "Caza genéticas. Salda la deuda. Que no te pillen."
const TIT_W := 132.0   # los botones: de ancho, en u; de alto, 48 dp si caben (TIT_H como poco), con TIT_SEP entre ellos
const TIT_H := 17.0
const TIT_SEP := 4.0
const TIT_WV := 84.0   # 1.57.1: la pastilla, más pequeña
const TIT_HV := 12.0
var caja_menu: StyleBox = null

# el logotipo del juego (arte/titulo.png, de tools/sprites/a-mano/titulo.py; lo pidió el usuario: «molaría hacer un sprite del
# título del juego… Tiene que ser un título visual»): la pieza y la escala entera a la que cabe. Sin el arte, [null, 1] y el
# nombre se escribe con la letra de siempre.
static var TIT_ART := {}

static func tit_art(k: String) -> Texture2D:
	if TIT_ART.is_empty():
		TIT_ART["."] = true
		var im := Image.new()
		if im.load_png_from_buffer(FileAccess.get_file_as_bytes("res://arte/titulo.png")) != OK:
			return null
		var j = JSON.parse_string(FileAccess.get_file_as_string("res://arte/titulo.json"))
		if typeof(j) != TYPE_DICTIONARY or not (j.get("r") is Dictionary):
			return null
		for n in j.r:
			var q: Array = j.r[n]
			TIT_ART[String(n)] = ImageTexture.create_from_image(im.get_region(Rect2i(int(q[0]), int(q[1]), int(q[2]), int(q[3]))))
	return TIT_ART.get(k)

func _tit_logo() -> Array:
	var t := tit_art("logo")
	if t == null:
		return [null, 1]
	return [t, 2 if titulo.size.x >= (t.get_width() * 2 + 16) * u else 1]

# lo que ocupa el nombre del juego por debajo de tt, en píxeles de pantalla
func _tit_alto() -> float:
	var lo := _tit_logo()
	if lo[0] != null:
		return (lo[0] as Texture2D).get_height() * int(lo[1]) * u
	var s1 := roundi(17 * u)
	return display.get_ascent(s1) + 17 * u * 1.05 + 17 * u * .05

# dónde acaba el lema, en la pantalla (los botones no suben de ahí)
func _tit_fin() -> float:
	var s2 := roundi(8.5 * u)
	return titulo.get_global_rect().position.y + tt + _tit_alto() + 6 * u + negrita.get_height(s2) + 2 * u

# 1.61.1 (lo pidió el usuario: «CRÉDITOS se sale de la pantalla»): el bloque del título —rótulo, lema, la fila de START
# y SONIDO y las n filas del menú— cabe en la escena. Si no, el rótulo sube sobre el cielo: la escena mide 180 u y el
# lienzo del título 160, así que hay 20 u de arriba. Devuelve true si lo ha movido
func _tit_cabe(n: int) -> bool:
	if not en_titulo or n <= 0:
		return false
	var hf: float = minf(48 * _dp(), TIT_H * us)
	var abajo: float = _tit_fin() + 10 * us + tit_fila.size.y + 4 * us + n * hf + 6 * us
	if abajo <= scr.end.y:
		return false
	var antes := tt
	tt = maxf(scr.position.y + 2 * us - titulo.get_global_rect().position.y, tt - (abajo - scr.end.y))
	if tt == antes:
		return false
	titulo.queue_redraw()
	return true

# la fila de START y SONIDO, centrada bajo el lema (1.62); la usan ajusta() y _menu_titulo()
func _tit_fila_pon() -> void:
	if not en_titulo:
		return
	var sw: Vector2 = botones.START.size
	var so2: Vector2 = botones.SONIDO.size
	var gap: float = roundf(6 * us)
	var tot: float = sw.x + gap + so2.x
	var bx: float = roundf(scr.position.x + scr.size.x / 2 - tot / 2)
	var by: float = maxf(_tit_fin() + 10 * us, scr.position.y + 4 * us)
	_pon(botones.START, Vector2(bx, by), sw)
	_pon(botones.SONIDO, Vector2(bx + sw.x + gap, by), so2)
	tit_fila = Rect2(bx, by, tot, sw.y)

func _pinta_titulo() -> void:
	var c := titulo
	var w := c.size.x
	# (lo dijo el usuario: «la pantalla de inicio deja que desear»): un velo sobre la calle del fondo, más
	# cerrado en la mitad de abajo, que es donde van las pastillas, para que todo se lea
	if Datos.CAL:
		var R: Rect2 = pantalla.get_global_rect()   # la pantalla del juego, en coordenadas de este nodo
		var rl := Rect2(R.position - c.global_position, R.size)
		c.draw_rect(rl, Color(0, 0, 0, .26))
		var y0: float = rl.position.y + roundf(rl.size.y * .44)
		c.draw_rect(Rect2(Vector2(rl.position.x, y0), Vector2(rl.size.x, rl.end.y - y0)), Color(0, 0, 0, .18))
	var f := display
	var s1 := roundi(17 * u)
	var x := 0.0
	var lo := _tit_logo()
	if lo[0] != null:   # el logotipo dibujado, centrado y a escala entera
		var lt: Texture2D = lo[0]
		var e: int = lo[1]
		var tw := lt.get_width() * e * u
		var th := lt.get_height() * e * u
		c.draw_texture_rect(lt, Rect2(roundf((w - tw) / 2), roundf(tt), tw, th), false)
	else:
		var y0 := tt + f.get_ascent(s1) - 17 * u * 1.05
		for t1 in ["LANDRACE", "HUNTERS"]:   # dos líneas (<br> en el HTML); el nombre del juego, igual en inglés · i18n-no
			y0 += 17 * u * 1.05
			x = (w - f.get_string_size(t1, HORIZONTAL_ALIGNMENT_LEFT, -1, s1).x) / 2
			c.draw_string(f, Vector2(x + 3 * u, y0 + 3 * u), t1, HORIZONTAL_ALIGNMENT_LEFT, -1, s1, Color("#10301c"))
			c.draw_string(f, Vector2(x + 1.5 * u, y0 + 1.5 * u), t1, HORIZONTAL_ALIGNMENT_LEFT, -1, s1, Color("#2a7a40"))
			c.draw_string(f, Vector2(x, y0), t1, HORIZONTAL_ALIGNMENT_LEFT, -1, s1, Color("#ffe680"))
	var s2 := roundi(8.5 * u)
	var y := tt + _tit_alto() + 6 * u + negrita.get_ascent(s2)
	x = (w - negrita.get_string_size(LEMA, HORIZONTAL_ALIGNMENT_LEFT, -1, s2).x) / 2
	# 1.61.1 (lo pidió el usuario: «subí el contraste… del lema»): el lema, más claro y con contorno oscuro, que
	# lo separa de la hierba clara del fondo (3,3:1 sin él) y del cielo. 1.61.2: una sola pasada, centrada en el glifo
	# (la segunda, desplazada 1 u, dejaba el borde más gordo abajo y a la derecha); el grosor sube un poco para pesar igual
	var co := maxi(2, roundi(1.5 * u))
	c.draw_string_outline(negrita, Vector2(x, y), LEMA, HORIZONTAL_ALIGNMENT_LEFT, -1, s2, co, Color("#10301c"))
	c.draw_string(negrita, Vector2(x, y), LEMA, HORIZONTAL_ALIGNMENT_LEFT, -1, s2, Color("#eaffee"))

# ---------- carta final (.endcard): [título, línea, …] ----------
var endcard_t := []
func endcard_pon(t) -> void:
	if oraculo:
		return
	if t == null:
		endcard.hide()
		return
	endcard_t = t
	endcard.show()
	_pinta_endcard()

func _pinta_endcard() -> void:
	for c in endcard_col.get_children():
		endcard_col.remove_child(c)
		c.queue_free()
	endcard_col.position = Vector2(12 * u, 12 * u)
	endcard_col.size = endcard.size - Vector2(24 * u, 24 * u)
	endcard_col.add_theme_constant_override("separation", roundi(6 * u))
	for k in endcard_t.size():
		var l := Label.new()
		l.text = endcard_t[k]
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size = Vector2(endcard_col.size.x, 0)
		if k == 0:
			pon_letra(l, display, 14 * u, Color("#ffe680"), 0, false)
		else:
			pon_letra(l, letra, 9 * u, Color("#e8f8ec") if k < endcard_t.size() - 1 else Color(.91, .97, .93, .7), 13 * u, false)
		endcard_col.add_child(l)

func _process_ui() -> void:
	if oraculo:
		return
	# el botón MÓVIL solo sirve andando por el mapa (verMovil en el HTML)
	botones.MOVIL.visible = mode == "world"
	if dlg_more.visible:
		dlg_more.queue_redraw()
	_parpadeo()
	if titulo.visible:
		titulo.queue_redraw()
	if wipe.visible:
		wipe.queue_redraw()
