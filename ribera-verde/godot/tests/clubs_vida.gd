# Landrace Hunters (Godot) — la vida de los clubs (lo pidió el usuario): el armario de parafernalia en la pared de los seis
# clubs, la pizarra con la prensa y la agenda de la semana, el taller de un día (la cuota, la confianza del encargado y el
# calor), el reservado pequeño y con lo bueno, y el ascensor entero dentro del mapa (la cabecera no se corta).
#   $GODOT --headless --path godot --script res://tests/clubs_vida.gd   → «clubs_vida: N comprobaciones, 0 fallos»
extends SceneTree

const Datos = preload("res://src/datos.gd")
const Juego = preload("res://src/juego.gd")
const Atlas = preload("res://src/atlas.gd")

var J
var M
var MENUS := []
var LOG := []
var QUIERO := []
var n := 0
var fallos := []

const CLUBS := ["rv", "ibar", "puerto", "valde", "muelle", "ens"]

func _initialize() -> void:
	Datos.PLAY = false
	_corre.call_deferred()

func chk(c: bool, txt: String) -> void:
	n += 1
	if not c:
		fallos.append(txt)

func _menu(items: Array, o: Dictionary) -> Dictionary:
	var labels := []
	for it in items:
		labels.append(it if it is String else str(it.get("label", "")))
	MENUS.append(labels)
	var k := labels.size() - 1
	var q: String = QUIERO.pop_front() if QUIERO.size() else ""
	for i in labels.size():
		if q != "" and labels[i].begins_with(q):
			k = i
			break
	o = o.duplicate()
	o.initial = k
	return o

func corre(f: Callable) -> bool:
	var st := {"fin": false}
	var co := func():
		await J.run(f)
		st.fin = true
	co.call()
	var t0: float = M.reloj
	while not st.fin or not J.is_free() or not J.pending.is_empty():
		if M.reloj - t0 > 60000 or not M.paso():
			return false
	return true

func _corre() -> void:
	Juego.GUARDADO = "user://prueba-clubs-vida.json"
	Juego.AJUSTES = "user://prueba-clubs-vida-ajustes.json"
	Datos.CAL = true
	var O = JSON.parse_string(FileAccess.get_file_as_string("res://tests/pantallas.json"))
	var e: Dictionary = {}
	for x in O:
		if x.k == "nave2":
			e = Datos.enteros(x)
	J = Juego.new()
	root.add_child(J)
	M = J.M
	J.S = e.S
	var S = J.S
	S.ch = 8
	S.min = 12 * 60
	S.loc = {}
	S.money = 500.0
	S.heat = 10.0
	S.act = {}
	J.oraculo = true
	J.gancho_menu = _menu
	J.gancho_texto = func(t, _nm): LOG.append(t)
	J.gancho_toast = func(_h, _ms): pass
	M.intervalo(func():
		if J.handlers.size():
			J.press("A"), 12)
	M.intervalo(func(): J.update(1000 / 60.0), 1000 / 60.0)
	# 1 · el armario de parafernalia, en la pared de los seis clubs (lo pidió el usuario)
	for k in CLUBS:
		var mk: Dictionary = J.MAPS["club-" + k]
		var cu := 0
		for y in int(mk.h):
			for x in int(mk.w):
				if mk.o[y][x] in ["vitrinaP", "vitrinaP2"]:
					cu += 1
		chk(cu == 1, "club-%s: el armario de parafernalia en la pared (%d)" % [k, cu])
		chk(J.has_method("armario_club") and Datos.carga().PARAFERNALIA.size() == 4, "club-%s: la parafernalia a la venta" % k)
	# 2 · la pizarra y el taller de la semana: la cuota, la confianza y el calor
	for k in CLUBS:
		var A: Dictionary = J.CLUB_ACT[k]
		var hoy: int = int(Datos.fecha(int(S.day)).s)
		var dia_act: int = int(S.day) + posmod(int(A.d) - hoy, 7)   # el día de esta semana en que toca
		S.day = dia_act
		S.act = {}
		S.heat = 10.0
		var r0: int = J.rel(k)
		var m0: float = float(S.money)
		J.enter_map("club-" + k, 2, 2, "down")
		J.mode = "world"
		MENUS = []
		QUIERO = ["Apuntarme"]
		chk(corre(func(): J.tablon_club(k)) and m0 - float(S.money) == float(A.p), "club-%s: la cuota del taller (%s €)" % [k, A.p])
		chk(J.rel(k) == r0 + 1 and is_equal_approx(float(S.heat), 9.0), "club-%s: el taller deja confianza y calor %s" % [k, S.heat])
		chk(int(S.act.get(k, -1)) == dia_act, "club-%s: apuntado el día %d" % [k, dia_act])
		MENUS = []
		QUIERO = ["Nada"]
		corre(func(): J.tablon_club(k))
		chk(MENUS.size() >= 1 and MENUS[0].has("Hoy ya me he apuntado"), "club-%s: una vez al día %s" % [k, MENUS.slice(0, 1)])
		MENUS = []
		QUIERO = ["La agenda de la semana"]
		corre(func(): J.tablon_club(k))
		chk(LOG.size() >= 1 and LOG[-1].contains("LA AGENDA DE LOS CLUBS") and LOG[-1].contains(J.CLUB_ACT["rv"].n), "club-%s: la agenda de los seis" % k)
		MENUS = []
		QUIERO = ["La prensa del club"]
		corre(func(): J.tablon_club(k))
		chk(LOG.size() >= 1 and LOG[-1] != "", "club-%s: la prensa del club" % k)
	# 3 · el reservado: más pequeño y con lo bueno (lo pidió el usuario)
	var vip: Dictionary = J.MAPS["club-ens-2"]
	chk(int(vip.w) == 10 and int(vip.h) == 7, "el reservado, 10 × 7 (%d × %d)" % [vip.w, vip.h])
	var ob := {}
	for y in int(vip.h):
		for x in int(vip.w):
			if vip.o[y][x] != null:
				ob[vip.o[y][x]] = int(ob.get(vip.o[y][x], 0)) + 1
	chk(ob.get("vitrina", 0) == 3 and ob.get("copas", 0) == 1 and ob.get("neonH", 0) == 1, "el reservado: la vitrina, las copas y el neón (%s)" % [ob])
	chk(not ob.has("jukebox") and not ob.has("billar") and not ob.has("billar2") and not ob.has("tacos"), "el reservado, sin lo del club de abajo")
	chk(int(vip.w) * int(vip.h) < 14 * 10, "el reservado, más pequeño que antes")
	# 4 · el ascensor entero dentro del mapa: las 16 filas de arriba del lienzo, vacías
	var aj = JSON.parse_string(FileAccess.get_file_as_string("res://arte/atlas.json"))
	var fr: Dictionary = aj.frames.get("ocio-alto/ascensorP/unica/00", {})
	chk(int(fr.get("w", 0)) == 32 and int(fr.get("h", 0)) == 48, "el ascensor, 32 × 48 en el atlas")
	var im := Image.new()
	im.load_png_from_buffer(FileAccess.get_file_as_bytes("res://arte/atlas.png"))
	var vac := true
	var pinta := 0
	for y in 32:
		for x in 32:
			if im.get_pixel(int(fr.x) + x, int(fr.y) + y).a8 > 0:
				pinta += 1
				if y < 15:   # el contorno sube una fila: la cabecera empieza en la 15
					vac = false
	chk(vac, "el ascensor: las 15 filas de arriba vacías, la cabecera dentro del mapa")
	chk(pinta > 500, "el ascensor, pintado (%d píxeles)" % pinta)
	chk(J.MAPS["club-ens"].o[1][20] == "ascensorP" and J.MAPS["club-ens-2"].o[1][2] == "ascensorP", "los dos ascensores en su pared")
	print("clubs_vida: %d comprobaciones, %d fallos" % [n, fallos.size()])
	for f2 in fallos:
		print("  FALLO: " + f2)
	quit(1 if fallos.size() else 0)
