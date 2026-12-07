# Ribera Verde (Godot) — la destreza del gesto (lo pidió el usuario: «cómo podríamos mejorar la experiencia de juego»; con
# Datos.CAL): en regar, abonar, esquejar y cosechar, el plano de detalle trae una barra con su ventana; A marca el momento y
# de ahí sale la nota (1 acierto, .5 sin pulsar, 0 fallo), que Cultivo.pulso_mult convierte en más o menos cosecha, salud,
# abono aprovechado y herida en la madre. Con el oráculo del HTML, sin destreza: las cifras de siempre.
#   $GODOT --headless --path godot --script res://tests/pulso.gd   → «pulso: N comprobaciones, 0 fallos»
extends SceneTree

const Datos = preload("res://src/datos.gd")
const Juego = preload("res://src/juego.gd")
const Cultivo = preload("res://src/cultivo.gd")

var J
var M
var S
var D
var MENUS := []
var QUIERO := []
var n := 0
var fallos := []
var marca := -2.0   # qué se pone en V.ma cuando sale el gesto (-2, no se pulsa)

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
		if M.reloj - t0 > 120000 or not M.paso():
			return false
	return true

func planta(prog: float) -> Dictionary:
	return {"sid": "ria", "prog": prog, "water": 40.0, "health": 80.0, "pest": false, "fert": false, "fv": null,
		"f": {"id": 7, "t": 18.0, "y": 1.0, "i": .5}}

# cuida la plaza 0 con la nota que pida `m` (-2 sin pulsar, o la fracción del gesto donde cae A)
func cuida(p: Dictionary, q: Array, m: float) -> void:
	S.pots[0] = p
	MENUS.clear()
	QUIERO = q
	marca = m
	chk(corre(func(): await J.pot_action(0)), "pot_action %s" % [q])

func _corre() -> void:
	Juego.GUARDADO = "user://prueba-pulso.json"
	Juego.AJUSTES = "user://prueba-pulso-ajustes.json"
	Datos.CAL = true
	Cultivo.pm = 4242   # los gramos salen del azar: con la semilla fija, cosechar bien/sin pulsar/mal se compara siempre igual
	var O = JSON.parse_string(FileAccess.get_file_as_string("res://tests/pantallas.json"))
	var e: Dictionary = {}
	for x in O:
		if x.k == "casa-extr":
			e = Datos.enteros(x)
	J = Juego.new()
	root.add_child(J)
	M = J.M
	J.S = e.S
	S = J.S
	D = J.D
	J.enter_map("home", 5, 5, "up")
	J.mode = "world"
	J.oraculo = false
	J.gancho_menu = _menu
	J.gancho_texto = func(_t, _nm): pass
	J.gancho_toast = func(_h, _ms): pass
	M.intervalo(func():
		if J.ACCESO_V != null and float(J.ACCESO_V.get("pu", -1.0)) >= 0.0:
			if marca > -2.0:
				J.ACCESO_V.ma = marca
			J.press("B")
		elif J.handlers.size():
			J.press("A"), 12)
	M.intervalo(func(): J.update(1000 / 60.0), 1000 / 60.0)

	# 1 · pulso_mult: el fallo resta, sin pulsar no cambia nada y el acierto suma
	chk(Cultivo.pulso_mult(0.0) < 1.0, "fallo: resta")
	chk(Cultivo.pulso_mult(.5) == 1.0, "sin pulsar: neutro")
	chk(Cultivo.pulso_mult(1.0) > 1.0, "acierto: suma")
	chk(Cultivo.pulso_mult(.5) == 1.0 and Cultivo.pulso_mult(.4) == 1.0, "la franja del medio es neutra")

	# 2 · la ventana de cada gesto cae entera dentro del gesto, y solo esos cuatro la tienen
	var V := float(J.GESTO_VENT)
	chk(V > 0.0 and V < .25, "ventana razonable (%f)" % V)
	for k in J.GESTO_PULSO:
		var c := float(J.GESTO_PULSO[k])
		chk(J.GESTOS.has(k), "%s es un gesto" % k)
		chk(c - V > 0.0 and c + V < 1.0, "%s: la ventana cabe (%f)" % [k, c])
	for k in ["regar", "abonar", "esqueje", "cosechar"]:
		chk(J.GESTO_PULSO.has(k), "%s lleva pulso" % k)
	for k in ["dormir", "pagar", "vender", "revista"]:
		chk(not J.GESTO_PULSO.has(k), "%s, sin pulso" % k)

	# 3 · la nota: sin pulsar, en la ventana y fuera de ella
	var p := planta(.5)
	cuida(p, ["Regar"], -2.0)
	chk(J.gesto_nota == .5, "sin pulsar: nota .5 (%f)" % J.gesto_nota)
	var pr := float(J.GESTO_PULSO.regar)
	p = planta(.5)
	cuida(p, ["Regar"], pr)
	chk(J.gesto_nota == 1.0, "en la ventana: nota 1 (%f)" % J.gesto_nota)
	p = planta(.5)
	cuida(p, ["Regar"], maxf(0.0, pr - 2.0 * V))
	chk(J.gesto_nota == 0.0, "fuera de la ventana: nota 0 (%f)" % J.gesto_nota)

	# 4 · la barra del pulso, en los rectángulos del plano
	p = planta(.5)
	S.pots[0] = p
	MENUS.clear()
	QUIERO = ["Regar"]
	marca = -3.0   # no se cierra: queremos ver el plano abierto
	var st := {"fin": false}
	var co := func():
		await J.run(func(): await J.pot_action(0))
		st.fin = true
	co.call()
	var rb := []
	var t0: float = M.reloj
	while not st.fin and M.reloj - t0 < 60000:
		if J.ACCESO_V != null and float(J.ACCESO_V.get("pu", -1.0)) >= 0.0:
			rb = J.rects_acceso(J.ACCESO_V, M.reloj)
			break
		if not M.paso():
			break
	chk(rb.size() > 0, "el plano del gesto pinta")
	var verde := 0
	var cursor := 0
	for r in rb:
		if r.size() >= 5 and r[4] is String:
			if String(r[4]) == "#2e6a40":
				verde += 1
			elif String(r[4]) == "#58d080" or String(r[4]) == "#d05858":
				cursor += 1
	chk(verde == 1, "una ventana verde en la barra (%d)" % verde)
	chk(cursor >= 1, "el cursor de la barra (%d)" % cursor)
	marca = -2.0
	J.press("B")
	while not st.fin or not J.is_free() or not J.pending.is_empty():
		if not M.paso():
			break

	# 5 · regar: el acierto cuida la planta, el fallo la estresa
	var sal := {}
	for m in [-2.0, pr, 0.0]:
		var q := planta(.5)
		cuida(q, ["Regar"], m)
		sal[m] = float(q.health)
	chk(sal[pr] > sal[-2.0], "regar bien: más salud (%s)" % [sal])
	chk(sal[0.0] < sal[-2.0], "regar a destiempo: menos salud (%s)" % [sal])

	# 6 · abonar: la dosis bien echada se aprovecha más
	var ab := {}
	for m in [-2.0, float(J.GESTO_PULSO.abonar), 0.0]:
		var q := planta(.5)
		S.items.fertv = 2
		S.items.ofertv = 0
		S.items.ph = 0
		S.items.oph = 0
		cuida(q, ["Abonar", "MEATZA"], m)
		ab[m] = float(q.fv) if q.get("fv") != null else -1.0
	chk(ab[float(J.GESTO_PULSO.abonar)] > ab[-2.0], "abonar bien: más aprovechado (%s)" % [ab])
	chk(ab[0.0] < ab[-2.0], "abonar mal: menos aprovechado (%s)" % [ab])

	# 7 · esquejar: el corte limpio deja menos herida en la madre
	var he := {}
	for m in [-2.0, float(J.GESTO_PULSO.esqueje), 0.0]:
		var q := planta(.5)
		S.esquejes = []
		cuida(q, ["Sacar esqueje"], m)
		he[m] = float(q.health)
	chk(he[float(J.GESTO_PULSO.esqueje)] > he[-2.0], "esqueje limpio: menos herida (%s)" % [he])
	chk(he[0.0] < he[-2.0], "esqueje torpe: más herida (%s)" % [he])

	# 8 · cosechar: cortar en su punto da más peso
	var gr := {}
	for m in [-2.0, float(J.GESTO_PULSO.cosechar), 0.0]:
		var q := planta(1.0)
		S.buds = {}
		S.esquejes = []
		cuida(q, ["Cosechar"], m)
		var g := 0.0
		for k in S.buds:
			g += float(S.buds[k].g)
		gr[m] = g
	chk(gr[-2.0] > 0.0, "cosecha algo (%s)" % [gr])
	chk(gr[float(J.GESTO_PULSO.cosechar)] > gr[-2.0], "cosechar bien: más gramos (%s)" % [gr])
	chk(gr[0.0] < gr[-2.0], "cosechar mal: menos gramos (%s)" % [gr])

	# 9 · caso reservado: con el oráculo del HTML (y sin CAL) no hay pulso ni cambios
	J.oraculo = true
	var q2 := planta(.5)
	cuida(q2, ["Regar"], 0.0)
	chk(J.gesto_nota == .5, "con oráculo, sin destreza (%f)" % J.gesto_nota)
	chk(float(q2.health) == 80.0, "con oráculo, la salud de siempre (%f)" % q2.health)
	J.oraculo = false
	Datos.CAL = false
	var q3 := planta(.5)
	cuida(q3, ["Regar"], 0.0)
	chk(float(q3.health) == 80.0, "sin CAL, la salud de siempre (%f)" % q3.health)
	Datos.CAL = true

	print("pulso: %d comprobaciones, %d fallos" % [n, fallos.size()])
	for f in fallos:
		print("  FALLO: " + f)
	quit(1 if fallos.size() else 0)
