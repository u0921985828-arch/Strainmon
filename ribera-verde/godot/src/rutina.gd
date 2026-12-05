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

func rutina_neg_abierto(k: String) -> bool:
	var n := rutina_neg(k)
	if n.is_empty():
		return true
	var t := rutina_min()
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
	return K("Cerrado. Abre a las %s y cierra a las %s.") % [_hhmm(int(n.abre)), _hhmm(int(n.cierra))]

# el negocio de un mapa de local
func rutina_neg_de(mapa: String) -> String:
	if not rutina_hay():
		return ""
	for k in D.RUTINA.neg:
		if String(D.RUTINA.neg[k].map) == mapa:
			return k
	return ""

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

func _en(C: Dictionary) -> bool:
	var t := rutina_min()
	return t >= int(C.de) and t < int(C.a)

# lo que dice uno del corrillo o de la calle
func rutina_talk(id: String) -> void:
	if rutina_hay() and id.begins_with("co_"):
		for C in D.RUTINA.corrillo:
			for i in C.gente.size():
				if String(C.gente[i].id) == id:
					await say(String(C.charla[i % C.charla.size()]), K("VECINO"))
					return
	await say(pick([K("—Voy con prisa, perdona."), K("—Buenas."), K("—Hoy hay más gente que de costumbre.")]), K("VECINO"))

# ───────────────────────── el montaje ─────────────────────────
# La casilla de la tabla, o la más cercana que valga: un mapa se monta al entrar (hitos, plazas, muebles del
# estilo del club) y lo que en los datos estaba libre puede dejar de estarlo.
func _casilla(mapa: String, x: int, y: int, yo = null) -> Array:
	var m: Dictionary = MAPS.get(mapa, {})
	if m.is_empty():
		return [x, y]
	var vale := func(a: int, b: int) -> bool:
		if a < 0 or b < 0 or a >= int(m.w) or b >= int(m.h):
			return false
		if not pisable(m, a, b) or m.o[b][a] != null:
			return false
		for e in ents:
			if e != yo and int(e.x) == a and int(e.y) == b:   # a sí mismo no se estorba (build_ents corre más de una vez)
				return false
		return true
	if vale.call(x, y):
		return [x, y]
	for r in range(1, 6):
		for dy in range(-r, r + 1):
			for dx in range(-r, r + 1):
				if absi(dx) != r and absi(dy) != r:
					continue
				if vale.call(x + dx, y + dy):
					return [x + dx, y + dy]
	return [x, y]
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
			var q := _casilla(String(S.map), int(dd.x), int(dd.y))
			dd.x = q[0]; dd.y = q[1]
			ents.append(mk_ent(dd))
	for e in ents:   # quien sí está, en el sitio que le toca a esta hora (después de coloca_gente)
		if not (e.def is Dictionary):
			continue
		var p := rutina_pos(e.def)
		if p.is_empty() or p.has("map"):
			continue
		var c := _casilla(String(S.map), int(p.x), int(p.y), e)
		e.x = c[0]; e.y = c[1]; e.px = e.x * 16.0; e.py = e.y * 16.0
		e.hx = e.x; e.hy = e.y; e.fx = e.x; e.fy = e.y
		e.dir = String(p.dir); e.moving = false
