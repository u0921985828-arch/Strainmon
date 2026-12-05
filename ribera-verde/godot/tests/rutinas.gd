# Ribera Verde (Godot) — la vida en la calle y en los locales (lo pidió el usuario: «que la gente tenga rutina por hora,
# que el panadero abra y baje la persiana, que el del taller coma en la taberna, que los socios del club se sienten,
# se fumen uno y se vayan, corrillos que hablen entre ellos y más gente a las horas punta»): D.RUTINA, con CAL.
#   $GODOT --headless --path godot --script res://tests/rutinas.gd   → «rutinas: N comprobaciones, 0 fallos»
extends SceneTree

const Datos = preload("res://src/datos.gd")
const Juego = preload("res://src/juego.gd")

var J
var M
var n := 0
var fallos := []

func _initialize() -> void:
	Datos.PLAY = false
	_corre.call_deferred()

func chk(c: bool, txt: String) -> void:
	n += 1
	if not c:
		fallos.append(txt)

# desde la parada del autobús y las salidas del mapa, andando (como tests/recados.gd)
func alcance(mapa: String) -> Dictionary:
	var m: Dictionary = J.MAPS[mapa]
	var q := []
	if J.D.PARADAS.has(mapa):
		q.append([int(J.D.PARADAS[mapa].a[0]), int(J.D.PARADAS[mapa].a[1])])
	for k in m.exits:   # en un interior se entra por la puerta: su propia salida a la calle vale de semilla
		var p: PackedStringArray = String(k).split(",")
		q.append([int(p[0]), int(p[1])])
		q.append([int(p[0]), int(p[1]) - 1])   # la casilla de dentro, delante del felpudo
	for k in m.get("doors", {}):
		var p2: PackedStringArray = String(k).split(",")
		q.append([int(p2[0]), int(p2[1]) + 1])
	for mk in J.MAPS:
		for k in J.MAPS[mk].exits:
			var ex: Dictionary = J.MAPS[mk].exits[k]
			if ex.to == mapa:
				q.append([int(ex.x), int(ex.y)])
	var v := {}
	var i := 0
	while i < q.size():
		var c: Array = q[i]
		i += 1
		var kk := "%d,%d" % [c[0], c[1]]
		if v.has(kk) or not J.pisable(m, c[0], c[1]) or m.o[c[1]][c[0]]:
			continue
		v[kk] = true
		for d in [[0, -1], [-1, 0], [1, 0], [0, 1]]:
			q.append([c[0] + d[0], c[1] + d[1]])
	return v

func pon_hora(mn: int) -> void:
	J.S.min = float(mn)

func ids_en(mapa: String, mn: int) -> Dictionary:
	pon_hora(mn)
	J.enter_map(mapa, int(J.S.x), int(J.S.y), "down")
	J.build_ents()
	J.mode = "world"
	var o := {}
	for e in J.ents:
		o[String(e.id)] = [int(e.x), int(e.y)]
	return o

func _corre() -> void:
	Juego.GUARDADO = "user://prueba-rutinas.json"
	Juego.AJUSTES = "user://prueba-rutinas-ajustes.json"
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
	J.oraculo = true
	J.gancho_menu = func(_it, o): return o
	J.gancho_texto = func(_t, _nm): pass
	J.gancho_toast = func(_h, _ms): pass
	S.ch = 9
	if not (S.loc is Dictionary):
		S.loc = {}
	for k in J.D.RUTINA.neg:   # los seis, alquilados: así está su empleado dentro
		if not S.loc.has(k):
			S.loc[k] = {"g": 0.0, "caja": 0.0, "lim": 100.0, "mej": {}, "d": int(S.day)}
	var R: Dictionary = J.D.RUTINA
	# 1 · la tabla
	chk(R.npc.size() >= 20, "al menos veinte muñecos con rutina: %d" % R.npc.size())
	chk(R.neg.size() == 6, "los seis negocios: %d" % R.neg.size())
	chk(R.corrillo.size() >= 3, "al menos tres corrillos: %d" % R.corrillo.size())
	chk(R.punta.size() >= 5, "al menos cinco horas punta: %d" % R.punta.size())
	# 2 · cada tramo: a su hora, el muñeco en una casilla libre, alcanzable y sin nadie encima
	var alc := {}
	var mira := func(mapa: String, mn: int, quien: String) -> void:
		var ids := ids_en(mapa, mn)
		var m: Dictionary = J.MAPS[mapa]
		if not alc.has(mapa):
			alc[mapa] = alcance(mapa)
		chk(ids.has(quien), "%s: está a las %02d:%02d en %s" % [quien, mn / 60, mn % 60, mapa])
		if not ids.has(quien):
			return
		var c: Array = ids[quien]
		chk(J.pisable(m, c[0], c[1]) and m.o[c[1]][c[0]] == null, "%s: casilla libre en %s (%d, %d): %s %s" % [quien, mapa, c[0], c[1], m.g[c[1]][c[0]], m.o[c[1]][c[0]]])
		chk(alc[mapa].has("%d,%d" % [c[0], c[1]]), "%s: se llega andando a %s (%d, %d)" % [quien, mapa, c[0], c[1]])
		var veces := 0
		for k in ids:
			if ids[k][0] == c[0] and ids[k][1] == c[1]:
				veces += 1
		chk(veces == 1, "%s: nadie más en %s (%d, %d), hay %d" % [quien, mapa, c[0], c[1], veces])
	for clave in R.npc:
		var p: PackedStringArray = clave.split("|")
		chk(p.size() == 2 and J.MAPS.has(p[0]), "%s: su mapa existe" % clave)
		if p.size() != 2 or not J.MAPS.has(p[0]):
			continue
		var hay := false
		for d in J.D.NPCDEF:
			if String(d.map) == p[0] and String(d.id) == p[1]:
				hay = true
		chk(hay, "%s: está en NPCDEF" % clave)
		var ult := -1
		for t in R.npc[clave]:
			chk(int(t.de) >= ult and int(t.a) > int(t.de) and int(t.a) <= 1440, "%s: tramo %d-%d en orden" % [clave, t.de, t.a])
			ult = int(t.a)
			mira.call(String(t.get("map", p[0])), (int(t.de) + int(t.a)) / 2, p[1])
	# 3 · los corrillos y la gente de la punta, a su hora
	for C in R.corrillo:
		chk(C.gente.size() >= 2 and C.charla.size() >= C.gente.size(), "corrillo de %s: dos o más y una frase por cabeza" % C.map)
		for g in C.gente:
			chk(J.D.LOOKS.has(String(g.look)), "corrillo de %s: el muñeco %s" % [C.map, g.look])
			mira.call(String(C.map), (int(C.de) + int(C.a)) / 2, String(g.id))
	for P in R.punta:
		for g in P.gente:
			chk(J.D.LOOKS.has(String(g.look)), "punta de %s: el muñeco %s" % [P.map, g.look])
			mira.call(String(P.map), (int(P.de) + int(P.a)) / 2, String(g.id))
	# 4 · los negocios: abren de día, cierran de noche y el horario da al menos cinco horas
	for k in R.neg:
		var N: Dictionary = R.neg[k]
		chk(J.MAPS.has(String(N.map)), "negocio %s: su local %s" % [k, N.map])
		chk(int(N.cierra) - int(N.abre) >= 300, "negocio %s: al menos cinco horas abierto" % k)
		pon_hora(int(N.abre) + 30)
		chk(J.rutina_neg_abierto(k) and J.rutina_neg_txt(k) == "", "negocio %s: abierto a media mañana" % k)
		pon_hora(int(N.cierra) + 30 if int(N.cierra) + 30 < 1440 else 60)
		chk(not J.rutina_neg_abierto(k) and J.rutina_neg_txt(k) != "", "negocio %s: cerrado y con el aviso" % k)
		pon_hora(180)
		chk(not J.rutina_neg_abierto(k), "negocio %s: cerrado a las 3:00" % k)
	# 5 · el panadero: a las 8:00 está, de noche no
	var ids := ids_en("loc-erro", 8 * 60)
	chk(ids.has("neg_erro"), "la panadera, a las 8:00 en su local")
	ids = ids_en("loc-erro", 22 * 60)
	chk(not ids.has("neg_erro"), "a las 22:00, el local sin nadie")
	# 6 · el del taller come en el club de su pueblo
	ids = ids_en("loc-valde", 10 * 60)
	chk(ids.has("neg_valde"), "el del taller, a las 10:00 en el taller")
	ids = ids_en("loc-valde", 14 * 60 + 30)
	chk(not ids.has("neg_valde"), "a las 14:30 no está en el taller")
	ids = ids_en("club-valde", 14 * 60 + 30)
	chk(ids.has("neg_valde"), "a las 14:30, comiendo en el club")
	ids = ids_en("loc-valde", 17 * 60)
	chk(ids.has("neg_valde"), "a las 17:00, de vuelta en el foso")
	# 7 · los socios del club: sentados, de pie y fuera
	ids = ids_en("club-puerto", 13 * 60)
	chk(ids.has("cg1"), "el socio, a las 13:00 en el club")
	chk(J.rutina_fuma("club-puerto", "cg1"), "a las 13:00, sentado fumándose uno")
	ids = ids_en("club-puerto", 18 * 60)
	chk(ids.has("cg1") and not J.rutina_fuma("club-puerto", "cg1"), "a las 18:00, de pie en la vitrina")
	ids = ids_en("club-puerto", 4 * 60)
	chk(not ids.has("cg1") and not ids.has("cg2"), "a las 4:00, el club sin socios")
	# 8 · los corrillos y la hora punta, solo en su franja
	for C in R.corrillo:
		var g0: String = String(C.gente[0].id)
		ids = ids_en(String(C.map), int(C.de) + 10)
		chk(ids.has(g0), "corrillo de %s, en su hora" % C.map)
		var fu: int = (int(C.a) + 60) % 1440
		ids = ids_en(String(C.map), fu)
		chk(not ids.has(g0), "corrillo de %s, fuera de su hora no" % C.map)
	for P in R.punta:
		var p0: String = String(P.gente[0].id)
		ids = ids_en(String(P.map), int(P.de) + 10)
		chk(ids.has(p0), "la gente de la punta de %s a las %d" % [P.map, P.de])
		ids = ids_en(String(P.map), (int(P.a) + 120) % 1440)
		chk(not ids.has(p0), "fuera de la punta de %s, no" % P.map)
	# 9 · los muñecos sin rutina siguen saliendo siempre
	var dia := ids_en("town", 12 * 60)
	var noche := ids_en("town", 3 * 60)
	var sin_r := 0
	var vivos := 0
	for d in J.D.NPCDEF:
		if String(d.map) != "town" or R.npc.has("town|" + String(d.id)) or not dia.has(String(d.id)):
			continue
		sin_r += 1
		if noche.has(String(d.id)):
			vivos += 1
	chk(sin_r > 0 and vivos == sin_r, "los de siempre, a cualquier hora: %d de %d" % [vivos, sin_r])
	print("rutinas: %d comprobaciones, %d fallos" % [n, fallos.size()])
	for f in fallos:
		print("  FALLO: ", f)
	quit(1 if fallos.size() else 0)
