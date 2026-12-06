# Landrace Hunters — la vida en la calle y en los locales (lo pidió el usuario: «que la gente tenga rutina por hora,
# que el panadero abra y baje la persiana, que el del taller coma en la taberna, que los socios del club se sienten,
# se fumen uno y se vayan, corrillos que hablen entre ellos y más gente a las horas punta»).
#
# La tabla la escribe tools/rutina.py en D.RUTINA, con las casillas ya comprobadas:
#   npc:      "<mapa>|<id>" → tramos {de, a, x, y, dir, map?}; fuera de todo tramo, el muñeco no está
#   neg:      por negocio {abre, cierra, map, nom}
#   corrillo: grupos de dos o tres que se paran a hablar en una franja
#   punta:    gente de más a primera hora y a la salida
extends "res://src/ciudad.gd"

# ───────────────────────── la hora y los tramos ─────────────────────────
func rutina_hay() -> bool:
	return Datos.CAL and D.has("RUTINA") and S != null

func rutina_min() -> int:
	return int(S.min) % 1440

func _tramo_de(ls: Array) -> Dictionary:
	var t := rutina_min()
	for e in ls:
		if t >= int(e.de) and t < int(e.a):
			return e
	return {}

# el tramo de ahora de un muñeco de NPCDEF, o {} si a esta hora no está
func rutina_pos(d: Dictionary) -> Dictionary:
	if not rutina_hay():
		return {}
	var ls = D.RUTINA.npc.get(String(d.get("map", "")) + "|" + String(d.id))
	if not (ls is Array):
		return {}
	return _tramo_de(ls)

# ¿sale este muñeco a esta hora? (los que no llevan rutina, siempre)
func rutina_ok(d: Dictionary) -> bool:
	if not rutina_hay():
		return true
	var ls = D.RUTINA.npc.get(String(d.get("map", "")) + "|" + String(d.id))
	if not (ls is Array):
		return true
	var e := _tramo_de(ls)
	return not e.is_empty() and not e.has("map")   # con map, está en otro sitio (comiendo)

func npc_cond(d: Dictionary) -> bool:
	return super(d) and rutina_ok(d)

# ¿está este muñeco sentado fumándose uno a esta hora? (los socios del club, en el sofá)
func rutina_fuma(mapa: String, id: String) -> bool:
	if not rutina_hay():
		return false
	var ls = D.RUTINA.npc.get(mapa + "|" + id)
	if not (ls is Array):
		return false
	var e := _tramo_de(ls)
	return not e.is_empty() and int(e.get("fuma", 0)) == 1

# ───────────────────────── los negocios ─────────────────────────
func rutina_neg(k: String) -> Dictionary:
	if not rutina_hay():
		return {}
	var n = D.RUTINA.neg.get(k)
	return n if n is Dictionary else {}

# abierto = su empleado está dentro: el horario sale de sus tramos (tools/rutina.py), con la hora de comer aparte
func rutina_neg_abierto(k: String) -> bool:
	var n := rutina_neg(k)
	if n.is_empty():
		return true
	var t := rutina_min()
	if n.has("pausa") and t >= int(n.pausa[0]) and t < int(n.pausa[1]):
		return false
	return t >= int(n.abre) and t < int(n.cierra)

func _hhmm(m: int) -> String:
	return "%02d:%02d" % [(m / 60) % 24, m % 60]

# el aviso de la persiana bajada
func rutina_neg_txt(k: String) -> String:
	var n := rutina_neg(k)
	if n.is_empty():
		return ""
	if rutina_neg_abierto(k):
		return ""
	var t := rutina_min()
	if n.has("pausa") and t >= int(n.pausa[0]) and t < int(n.pausa[1]):
		return K("Cerrado hasta las %s. Es la hora de comer.") % _hhmm(int(n.pausa[1]))
	return K("%s cerrada. Abre a las %s y cierra a las %s.") % [K(String(n.get("nom", ""))).capitalize(),
		_hhmm(int(n.abre)), _hhmm(int(n.cierra))]

# ───────────────────────── los de fuera: corrillos y horas punta ─────────────────────────
func rutina_npcs(mapa: String) -> Array:
	var o := []
	if not rutina_hay():
		return o
	# 1 · quien a esta hora está en otro mapa (el del taller comiendo en el club)
	for clave in D.RUTINA.npc:
		var p: PackedStringArray = clave.split("|")
		if p.size() != 2:
			continue
		var e := _tramo_de(D.RUTINA.npc[clave])
		if e.is_empty() or String(e.get("map", "")) != mapa:
			continue
		var base = null
		for d in D.NPCDEF:
			if String(d.map) == p[0] and String(d.id) == p[1]:
				base = d
		if base == null:
			continue
		var dd: Dictionary = base.duplicate()
		dd.map = mapa
		dd.x = int(e.x); dd.y = int(e.y); dd.dir = String(e.dir)
		dd.wander = 0
		dd.rut = e            # su tramo: lo coloca _pon_rut (sentado en el sofá del club, si va a comer)
		o.append(dd)
	# 2 · los corrillos
	for C in D.RUTINA.corrillo:
		if String(C.map) != mapa or not _en(C):
			continue
		for g in C.gente:
			o.append({"id": String(g.id), "map": mapa, "x": int(g.x), "y": int(g.y), "look": String(g.look),
				"dir": String(g.dir), "wander": 0})
	# 3 · la gente de la hora punta
	for P in D.RUTINA.punta:
		if String(P.map) != mapa or not _en(P):
			continue
		for g in P.gente:
			o.append({"id": String(g.id), "map": mapa, "x": int(g.x), "y": int(g.y), "look": String(g.look),
				"dir": "down", "wander": int(g.wander)})
	return o

# ───────────────────────── el reloj: la gente se mueve sin salir del mapa ─────────────────────────
# El reloj del juego corre mientras estás dentro (un día son ocho minutos de verdad), así que la rutina no puede
# aplicarse solo al entrar: cuando cambia el conjunto de tramos de este mapa, se rehace la gente en el sitio.
var _rut_f := ""

func rutina_firma() -> String:
	if not rutina_hay():
		return ""
	var mapa := String(S.map)
	var o := PackedStringArray()
	for clave in D.RUTINA.npc:
		var p: PackedStringArray = clave.split("|")
		if p.size() != 2:
			continue
		var e := _tramo_de(D.RUTINA.npc[clave])
		var don := String(e.get("map", p[0])) if not e.is_empty() else ""
		if p[0] != mapa and don != mapa:
			continue
		o.append("%s=%s,%s" % [clave, don, "" if e.is_empty() else "%d,%d,%s" % [int(e.x), int(e.y), String(e.dir)]])
	for C in D.RUTINA.corrillo:
		if String(C.map) == mapa and _en(C):
			o.append("co%d" % int(C.de))
	for P in D.RUTINA.punta:
		if String(P.map) == mapa and _en(P):
			o.append("pu%d" % int(P.de))
	return "|".join(o)

func tick_minute() -> void:
	super()
	if mode != "world" or not rutina_hay():
		return
	var f := rutina_firma()
	if f != _rut_f:
		build_ents()   # deja _rut_f al día

func _en(C: Dictionary) -> bool:
	var t := rutina_min()
	return t >= int(C.de) and t < int(C.a)

# lo que dice uno del corrillo o de la calle
func rutina_talk(id: String) -> void:
	if rutina_hay() and id.begins_with("co_"):
		for C in D.RUTINA.corrillo:
			for i in C.gente.size():
				if String(C.gente[i].id) == id:
					await say(K(String(C.charla[i % C.charla.size()])), K("VECINO"))
					return
	if rutina_hay() and id.begins_with("pu_"):   # la gente de la hora punta: lo que se dice a esa hora en ese sitio
		for P in D.RUTINA.punta:
			for i in P.gente.size():
				if String(P.gente[i].id) == id:
					await say(K(String(P.charla[i % P.charla.size()])), K("VECINO"))
					return
	await say(pick([K("—Voy con prisa, perdona."), K("—Buenas."), K("—Hoy hay más gente que de costumbre.")]), K("VECINO"))

# ───────────────────────── el montaje ─────────────────────────
# La casilla de la tabla, o la más cercana que valga: un mapa se monta al entrar (hitos, plazas, muebles del
# estilo del club) y lo que en los datos estaba libre puede dejar de estarlo.
# de dónde se anda un mapa: la parada, sus salidas (y la casilla de delante del felpudo), sus puertas y donde está el jugador
func _sem_mapa(mapa: String, m: Dictionary) -> Array:
	var q := [[int(P.x), int(P.y)]]
	if D.PARADAS.has(mapa):
		q.append([int(D.PARADAS[mapa].a[0]), int(D.PARADAS[mapa].a[1])])
	for k in m.get("exits", {}):
		var p: PackedStringArray = String(k).split(",")
		q.append([int(p[0]), int(p[1])])
		q.append([int(p[0]), int(p[1]) - 1])
	for k in m.get("doors", {}):
		var p2: PackedStringArray = String(k).split(",")
		q.append([int(p2[0]), int(p2[1]) + 1])
	return q

# a cuántas casillas se llega andando desde esas semillas, con `bloq` ocupado (la gente de pie)
func _alcance_pj(m: Dictionary, bloq: Dictionary, sem: Array) -> int:
	var q := sem.duplicate()
	var v := {}
	var i := 0
	while i < q.size():
		var c: Array = q[i]
		i += 1
		var k := "%d,%d" % [c[0], c[1]]
		if v.has(k) or bloq.has(k) or c[0] < 0 or c[1] < 0 or c[0] >= int(m.w) or c[1] >= int(m.h):
			continue
		if not pisable(m, c[0], c[1]) or m.o[c[1]][c[0]] != null:
			continue
		v[k] = true
		for d in [[0, -1], [-1, 0], [1, 0], [0, 1]]:
			q.append([c[0] + d[0], c[1] + d[1]])
	return v.size()

func _casilla(mapa: String, x: int, y: int, yo = null) -> Array:
	var m: Dictionary = MAPS.get(mapa, {})
	if m.is_empty():
		return [x, y]
	var ocu := {}   # la gente de pie que ya está puesta (los sentados van encima de su mueble y no estorban)
	for e in ents:
		if e != yo and String(e.get("sent", "")) == "":
			ocu["%d,%d" % [int(e.x), int(e.y)]] = true
	var sem := _sem_mapa(mapa, m)
	var n0 := _alcance_pj(m, ocu, sem)
	var tiros := 0
	var libre := func(a: int, b: int) -> bool:
		if a < 0 or b < 0 or a >= int(m.w) or b >= int(m.h):
			return false
		if not pisable(m, a, b) or m.o[b][a] != null:
			return false
		return not ocu.has("%d,%d" % [a, b])
	# nadie se para en un paso de una casilla: el mapa en vivo lleva el atrezo del montaje, que los datos no tienen,
	# así que la casilla se comprueba aquí (hasta `tiros` veces, para no barrer el mapa entero por cada muñeco)
	var vale := func(a: int, b: int) -> bool:
		if not libre.call(a, b):
			return false
		if tiros >= 16:
			return true
		tiros += 1
		var bl := ocu.duplicate()
		bl["%d,%d" % [a, b]] = true
		return _alcance_pj(m, bl, sem) == n0 - 1
	if vale.call(x, y):
		return [x, y]
	for r in range(1, 6):
		for dy in range(-r, r + 1):
			for dx in range(-r, r + 1):
				if absi(dx) != r and absi(dy) != r:
					continue
				if vale.call(x + dx, y + dy):
					return [x + dx, y + dy]
	for r2 in range(1, 6):   # sin nada mejor, la primera libre (antes que dejarlo encima de otro)
		for dy in range(-r2, r2 + 1):
			for dx in range(-r2, r2 + 1):
				if (absi(dx) == r2 or absi(dy) == r2) and libre.call(x + dx, y + dy):
					return [x + dx, y + dy]
	return [x, y]
# La casilla del asiento, buscada en el mapa ya montado: así el socio sigue al sofá cuando se ordena el local
# (ORDENAR EL LOCAL mueve las piezas) en vez de quedarse en la casilla que tenían los datos.
func _asiento(mapa: String, anc: String, x: int, y: int) -> Array:
	var m: Dictionary = MAPS.get(mapa, {})
	if m.is_empty() or anc == "":
		return [x, y]
	var mejor := []
	for b in int(m.h):
		for a in int(m.w):
			if String(m.o[b][a] if m.o[b][a] != null else "") != anc:
				continue
			var d := absi(a - x) + absi(b - y)
			if mejor.is_empty() or d < int(mejor[2]):
				mejor = [a, b, d]
	return [int(mejor[0]), int(mejor[1])] if not mejor.is_empty() else [x, y]

# deja una entidad donde le toca a esta hora: sentada en su mueble (sin quitar paso) o de pie en una casilla libre
func _pon_rut(e: Dictionary, p: Dictionary) -> void:
	var c: Array
	if int(p.get("sent", 0)) == 1:
		c = _asiento(String(S.map), String(p.get("anc", "")), int(p.x), int(p.y))
		e["sent"] = String(p.get("sd", "sur"))
		e["sk"] = String(p.get("anc", ""))
	else:
		c = _casilla(String(S.map), int(p.x), int(p.y), e)
		e["sent"] = ""
		e["sk"] = ""
	e.x = c[0]; e.y = c[1]; e.px = e.x * 16.0; e.py = e.y * 16.0
	e.hx = e.x; e.hy = e.y; e.fx = e.x; e.fy = e.y
	e.dir = String(p.dir); e.moving = false

func build_ents() -> void:
	super()
	if not rutina_hay():
		return
	for dd in rutina_npcs(String(S.map)):
		var ya := false
		for e in ents:
			if e.id == dd.id:
				ya = true
		if not ya:
			if dd.has("rut"):
				var en := mk_ent(dd)
				ents.append(en)
				_pon_rut(en, dd.rut)
			else:
				var q := _casilla(String(S.map), int(dd.x), int(dd.y))
				dd.x = q[0]; dd.y = q[1]
				ents.append(mk_ent(dd))
	for e in ents:   # quien sí está, en el sitio que le toca a esta hora (después de coloca_gente)
		if not (e.def is Dictionary):
			continue
		var p := rutina_pos(e.def)
		if p.is_empty() or p.has("map"):
			continue
		_pon_rut(e, p)
	_rut_f = rutina_firma()
