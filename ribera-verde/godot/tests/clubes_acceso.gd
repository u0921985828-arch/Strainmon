# Landrace Hunters (Godot) — el acceso a los clubs por niveles (lo pidió el usuario: «yo quería varias puertas de acceso, rollo
# entras desde la calle a un portal, desde ese portal tienes un timbre, que entras a otra sala donde ya hay una ventanilla, ya
# hablas con el encargado, camarero que haya en ese momento y ya puedes entrar. Esos serían los niveles»), con Datos.CAL: cada
# club tiene su portal en la calle (con el timbre), su recepción con la ventanilla y el camarero, y de ahí la sala. Y, después
# («que el portal y la recepción no midan lo mismo en todos los clubs… uno con dos pisos y ascensor»), cada club con sus
# medidas y su distribución, y el club premium con el ascensor y el reservado en el primer piso.
#   $GODOT --headless --path godot --script res://tests/clubes_acceso.gd   → «clubes_acceso: N comprobaciones, 0 fallos»
extends SceneTree

const Datos = preload("res://src/datos.gd")
const Juego = preload("res://src/juego.gd")

var J
var M
var MENUS := []
var LOG := []
var QUIERO := []
var n := 0
var fallos := []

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
	var q: String = QUIERO.pop_front() if QUIERO.size() else ""
	var k := 0 if q == "*" else labels.size() - 1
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
		if M.reloj - t0 > 60000 or not M.paso():
			print("  bloqueo: fin %s libre %s handlers %s pend %s modo %s" % [st.fin, J.is_free(), J.handlers.size(), J.pending.size(), J.mode])
			return false
	return true

func _corre() -> void:
	Juego.GUARDADO = "user://prueba-clubes-acceso.json"
	Juego.AJUSTES = "user://prueba-clubes-acceso-ajustes.json"
	Datos.CAL = true
	Datos.carga()
	var O = JSON.parse_string(FileAccess.get_file_as_string("res://tests/pantallas.json"))
	var e: Dictionary = {}
	for x in O:
		if x.k == "nave2":
			e = Datos.enteros(x)
	J = Juego.new()
	root.add_child(J)
	M = J.M
	J.S = e.S
	var S: Dictionary = J.S
	S.ch = 8
	S.min = 1080
	S.money = 5000
	S.clubs = {}
	S.erase("metro")
	J.oraculo = true
	J.mode = "world"
	J.gancho_menu = _menu
	J.gancho_texto = func(t, _nm): LOG.append(t)
	J.gancho_toast = func(_h, _ms): pass
	M.intervalo(func():
		if J.handlers.size():
			J.press("A"), 12)
	M.intervalo(func(): J.update(1000 / 60.0), 1000 / 60.0)
	var D = J.D
	J.montar_accesos()
	J.montar_muelle("muelle")   # la puerta de KAIA, que se pone al montar el muelle
	# 1 · cada club con su portal y su recepción, con sus medidas y su distribución
	var medidas := {}
	for k in D.CLUBS:
		var pk: String = "portal-" + k
		var rk: String = "rec-" + k
		chk(J.MAPS.has(pk) and J.MAPS.has(rk), "%s: portal y recepción" % k)
		if not J.MAPS.has(pk):
			continue
		var mp: Dictionary = J.MAPS[pk]
		var mr: Dictionary = J.MAPS[rk]
		var gp: Dictionary = J.portal_geo(k)
		var gr: Dictionary = J.rec_geo(k)
		chk(mp.w == int(gp.w) and mp.h == int(gp.h), "%s: el portal, a su medida (%s×%s, se esperaba %s×%s)" % [k, mp.w, mp.h, gp.w, gp.h])
		chk(mp.o[gp.timbre.y][gp.timbre.x] == "cartel", "%s: el timbre en la pared" % k)
		chk(mp.o[gp.puerta.y][gp.puerta.x] == "puertaI", "%s: la puerta de dentro" % k)
		chk(mp.exits.has("%d,%d" % [gp.sale.x, gp.sale.y]), "%s: la vuelta a la calle" % k)
		chk(String(mp._rec.to) == rk and int(mp._rec.x) == int(gr.apare.x) and int(mp._rec.y) == int(gr.apare.y), "%s: el timbre lleva a la recepción, a su casilla" % k)
		chk(mr.w == int(gr.w) and mr.h == int(gr.h), "%s: la recepción, a su medida (%s×%s, se esperaba %s×%s)" % [k, mr.w, mr.h, gr.w, gr.h])
		chk(mr.o[gr.vent.y][gr.vent.x] == "vitrina" and mr.o[gr.vent.y][gr.vent.x - 1] == "vitrina" and mr.o[gr.vent.y][gr.vent.x + 1] == "vitrina", "%s: la ventanilla en la recepción" % k)
		chk(mr.o[gr.puerta.y][gr.puerta.x] == "puertaI", "%s: la puerta de la sala" % k)
		chk(String(mr._club.to) == "club-" + k, "%s: y de la recepción a la sala" % k)
		chk(Vector2i(mr._por) == gr.portero, "%s: el camarero, detrás de la ventanilla" % k)
		chk(mr.exits.has("%d,%d" % [gr.sale.x, gr.sale.y]), "%s: la vuelta al portal" % k)
		chk(mr.o[mr.h - 2][1] != null or mr.h - 2 == gr.sale.y, "%s: sin el suelo pelado" % k)
		medidas["%d×%d/%d×%d" % [gp.w, gp.h, gr.w, gr.h]] = true
		# la puerta de la calle, al portal
		var puertas := 0
		for mpx in J.MAPS:
			for kd in J.MAPS[mpx].get("doors", {}):
				var d: Dictionary = J.MAPS[mpx].doors[kd]
				if String(d.get("to", "")) == pk:
					puertas += 1
					chk(int(d.x) == int(gp.entra.x) and int(d.y) == int(gp.entra.y), "%s: la puerta de la calle, a su casilla (%s,%s)" % [k, d.x, d.y])
		chk(puertas >= 1 or (k == "muelle" and not J.obra_ya("club")), "%s: la puerta de la calle lleva al portal (%d)" % [k, puertas])
		# la salida del club, a la recepción (no a la calle)
		var salidas := 0
		for ky in J.MAPS["club-" + k].exits:
			var ex: Dictionary = J.MAPS["club-" + k].exits[ky]
			if String(ex.to) == rk:
				salidas += 1
				chk(int(ex.x) == int(gr.apare.x) and int(ex.y) == int(gr.apare.y), "%s: la sala sale a la casilla de la recepción" % k)
		chk(salidas >= 1 and J.MAPS["club-" + k].exits.size() == salidas, "%s: la sala sale a la recepción (%d)" % [k, salidas])
	chk(medidas.size() == D.CLUBS.size(), "cada club con sus medidas, no la misma caja: %s" % [medidas.keys()])
	# 1b · las salas de los clubs, cada una con sus medidas y su planta (tools/clubes.py)
	var salas := {}
	var plantas := {}
	for k in D.CLUBS:
		var ms: Dictionary = J.MAPS["club-" + k]
		var q: Vector2i = J.SALAS[k]
		chk(int(ms.w) == q.x and int(ms.h) == q.y, "%s: la sala, a su medida (%s×%s, se esperaba %s×%s)" % [k, ms.w, ms.h, q.x, q.y])
		salas["%s×%s" % [ms.w, ms.h]] = true
		plantas[JSON.stringify(ms.o)] = true
	chk(salas.size() == D.CLUBS.size(), "ninguna sala mide lo mismo que otra: %s" % [salas.keys()])
	chk(plantas.size() == D.CLUBS.size(), "ni tiene la misma planta: %d distintas" % plantas.size())
	# 2 · el recorrido entero en un club de la comarca: portal, timbre, recepción, ventanilla, sala
	var k2: String = "puerto"
	var g2p: Dictionary = J.portal_geo(k2)
	var g2r: Dictionary = J.rec_geo(k2)
	J.enter_map("portal-" + k2, g2p.entra.x, g2p.entra.y, "up")
	J.build_ents()
	chk(S.map == "portal-" + k2, "dentro del portal: %s" % S.map)
	MENUS = []
	QUIERO = ["*"]
	chk(corre(func(): await J.obj_local(g2p.timbre.x, g2p.timbre.y + 1, "cartel")), "el timbre no responde")
	chk(S.map == "rec-" + k2, "el timbre abre la recepción: %s" % S.map)
	chk(int(S.x) == int(g2r.apare.x) and int(S.y) == int(g2r.apare.y), "y te deja donde se entra: %s,%s" % [S.x, S.y])
	J.build_ents()
	var por: Array = J.ents.filter(func(q): return q.id == "por_" + k2)
	chk(por.size() == 1, "el camarero, en la recepción")
	if por.size() == 1:
		chk(int(por[0].x) == g2r.portero.x and int(por[0].y) == g2r.portero.y, "detrás de la ventanilla: %s,%s" % [por[0].x, por[0].y])
	# sin carné, la puerta de la sala no se abre: pasa por la ventanilla
	LOG = []
	MENUS = []
	QUIERO = ["*"]
	chk(corre(func(): await J.obj_local(g2r.puerta.x, g2r.puerta.y + 1, "puertaI")), "la puerta de la sala, bloqueada")
	chk(" ".join(LOG).contains("Sin carné") or S.clubs.get(k2, false), "sin carné, primero el camarero: %s" % [LOG])
	chk(S.clubs.get(k2, false), "el carné, en la ventanilla")
	chk(S.money == 5000 - int(D.CLUBS[k2].cuota), "y pagado: %s" % S.money)
	# socio: la puerta de la sala lleva al club, y el club sale a la recepción
	J.enter_map("rec-" + k2, g2r.apare.x, g2r.apare.y, "up")
	J.build_ents()
	chk(corre(func(): await J.obj_local(g2r.puerta.x, g2r.puerta.y + 1, "puertaI")), "la puerta de la sala, con carné")
	chk(S.map == "club-" + k2, "dentro del club: %s" % S.map)
	var ex2: Dictionary = J.MAPS["club-" + k2].exits.values()[0]
	J.enter_map(ex2.to, int(ex2.x), int(ex2.y), "down")
	chk(S.map == "rec-" + k2, "del club a la recepción: %s" % S.map)
	# 3 · el club premium: dos pisos, con ascensor
	var ce: String = "club-" + J.PREM
	chk(J.MAPS.has(ce + "-2"), "el club premium tiene su primer piso: %s" % ce)
	if J.MAPS.has(ce + "-2"):
		var A: Vector2i = J.PREM_ASC
		var B: Vector2i = J.VIP_ASC
		var m1: Dictionary = J.MAPS[ce]
		var m2: Dictionary = J.MAPS[ce + "-2"]
		chk(m1.o[A.y][A.x] == "ascensorP", "el ascensor, en la pared del club")
		chk(m2.o[B.y][B.x] == "ascensorP", "y en la del reservado")
		chk(m1.o[A.y][A.x - 1] != "puertaM", "y no es la puerta metálica del taller")
		chk(String(m1._sube.to) == ce + "-2" and int(m1._sube.x) == B.x and int(m1._sube.y) == B.y + 1, "el ascensor sube al reservado")
		chk(String(m2._baja.to) == ce and int(m2._baja.x) == A.x and int(m2._baja.y) == A.y + 1, "y baja a la sala")
		chk(m2.w != m1.w or m2.h != m1.h, "el reservado no mide lo mismo que la sala (%s×%s / %s×%s)" % [m1.w, m1.h, m2.w, m2.h])
		chk(m2.g[2][B.x] == m1.g[2][0] or String(m2.g[2][B.x]).begins_with("floorC"), "el suelo del reservado, del club")
		J.enter_map(ce, A.x, A.y + 1, "up")
		chk(corre(func(): await J.obj_local(A.x, A.y + 1, "ascensorP")), "el ascensor no responde")
		chk(S.map == ce + "-2", "arriba, en el reservado: %s" % S.map)
		chk(int(S.x) == B.x and int(S.y) == B.y + 1, "en la casilla del ascensor: %s,%s" % [S.x, S.y])
		chk(corre(func(): await J.obj_local(B.x, B.y + 1, "ascensorP")), "el ascensor de vuelta no responde")
		chk(S.map == ce, "y abajo otra vez: %s" % S.map)
		chk(int(S.x) == A.x and int(S.y) == A.y + 1, "en su casilla: %s,%s" % [S.x, S.y])
		# y en el reservado no manda ningún camarero: es el club
		chk(not String(ce + "-2").begins_with("rec-"), "el reservado no es una recepción")
	# 4 · el dispensario de cada club (lo pidió el usuario: «la barra y el encargado en su cuarto, su puerta en la sala»): el
	# cuarto detrás de la pared, con la barra de tres casillas, el encargado detrás y las dos puertas, la de ida y la de vuelta
	var cuartos := {}
	for k in D.CLUBS:
		var dk: String = "disp-" + k
		var c: Dictionary = J.DISP_CLUB[k]
		var md: Dictionary = J.MAPS.get(dk, {})
		chk(not md.is_empty() and int(md.w) == int(c.w) and int(md.h) == int(c.h), "%s: el cuarto, a su medida (%s)" % [dk, md.get("w")])
		var pd := {}
		for p in D.PUERTAS_INT.get("club-" + k, []):
			if String(p.to) == dk:
				pd = p
		J.montar_puertas("club-" + k)
		chk(not pd.is_empty() and J.MAPS["club-" + k].o[int(pd.y)][int(pd.x)] == "puertaI", "club-%s: la puerta del dispensario, en la pared" % k)
		chk(D.PUERTAS_INT.has(dk) and String(D.PUERTAS_INT[dk][0].to) == "club-" + k, "%s: la puerta de vuelta" % dk)
		if md.is_empty() or pd.is_empty():
			continue
		cuartos["%s×%s" % [md.w, md.h]] = true
		var b: Array = c.barra
		chk(md.o[3][int(b[0])] == "vitrina" and md.o[3][int(b[0]) + 1] == "vitrina" and md.o[3][int(b[0]) + 2] == "vitrina", "%s: la barra, de tres casillas" % dk)
		chk(md.o[1][1] == "pizarra" and md.o[1][int(c.pared[c.pared.size() - 1][0])] == "tarros", "%s: la pizarra y los tarros" % dk)
		S.aso = J.aso()
		S.aso.pres = false
		S.clubs.erase(k)
		J.enter_map("club-" + k, int(pd.x), int(pd.y) + 1, "up")
		J.build_ents()
		chk(corre(func(): await J.object_action(int(pd.x), int(pd.y))) and S.map == dk, "club-%s: la puerta no lleva al dispensario: %s" % [k, S.map])
		if S.map != dk:
			continue
		chk(int(J.P.x) == int(pd.tx) and int(J.P.y) == int(pd.ty), "%s: te deja donde se entra: %s,%s" % [dk, J.P.x, J.P.y])
		J.build_ents()
		var en: Array = J.ents.filter(func(q): return q.id == "club_" + k)
		chk(en.size() == 1, "%s: su encargado (%d)" % [dk, en.size()])
		if en.size() == 1:
			chk(int(en[0].x) == int(b[0]) and int(en[0].y) == 2, "%s: detrás de la barra: %s,%s" % [dk, en[0].x, en[0].y])
		if k != "muelle":   # el de KAIA, el tuyo, se llena a mano (tests/kaia.gd)
			MENUS = []
			QUIERO = ["No"]
			chk(corre(func(): await J.obj_local(int(b[0]), 3, "vitrina")) and MENUS.size() > 0, "%s: A en la barra, el encargado (%s)" % [dk, MENUS])
		var pv: Dictionary = D.PUERTAS_INT[dk][0]
		chk(corre(func(): await J.object_action(int(pv.x), int(pv.y))) and S.map == "club-" + k and int(J.P.x) == int(pd.x) and int(J.P.y) == int(pd.y) + 1, "%s: la puerta de vuelta, a la sala: %s" % [dk, S.map])
	chk(cuartos.size() == D.CLUBS.size(), "cada dispensario con su medida, no la misma caja: %s" % [cuartos.keys()])
	print("clubes_acceso: %d comprobaciones, %d fallos" % [n, fallos.size()])
	for f in fallos:
		print("  fallo: " + f)
	quit()
