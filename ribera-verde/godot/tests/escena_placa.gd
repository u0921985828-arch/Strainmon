# Ribera Verde (Godot) — tercera escena dirigida: Delroy cuelga la placa de la tía en la pared del cuarto de atrás del banco
# (antes solo se contaba en el texto). Mismas primitivas que el robo de Darko (calle.gd: escena_npc/escena_ruta/escena_camara).
#   $GODOT --headless --path godot --script res://tests/escena_placa.gd   → «escena_placa: N comprobaciones, 0 fallos»
extends SceneTree

const Datos = preload("res://src/datos.gd")
const Juego = preload("res://src/juego.gd")

var J
var M
var LOG := []
var n := 0
var fallos := []

func _initialize() -> void:
	Datos.PLAY = false
	_corre.call_deferred()

func chk(c: bool, txt: String) -> void:
	n += 1
	if not c:
		fallos.append(txt)

func corre(f: Callable) -> bool:
	var st := {"fin": false}
	var co := func():
		await J.run(f)
		st.fin = true
	co.call()
	var t0: float = M.reloj
	while not st.fin or not J.is_free() or not J.pending.is_empty():
		if M.reloj - t0 > 60000 or not M.paso():
			print("  bloqueo: fin %s libre %s log %s" % [st.fin, J.is_free(), LOG])
			return false
	return true

func ent(id: String) -> Dictionary:
	for e in J.ents:
		if e.id == id:
			return e
	return {}

func _corre() -> void:
	Juego.GUARDADO = "user://prueba-escena-placa.json"
	Juego.AJUSTES = "user://prueba-escena-placa-ajustes.json"
	Datos.CAL = true
	var O = JSON.parse_string(FileAccess.get_file_as_string("res://tests/pantallas.json"))
	var e: Dictionary = {}
	for x in O:
		if x.k == "asociacion2":
			e = Datos.enteros(x)
	J = Juego.new()
	root.add_child(J)
	M = J.M
	J.S = e.S
	J.S.day = maxi(int(J.S.day), 5)
	J.S.bt = {"c": {"haze": int(J.S.day)}, "v": int(J.S.day)}   # todas las colecciones: la placa es lo último que queda
	J.oraculo = true
	J.gancho_menu = func(_it, _o): return 1
	J.gancho_texto = func(t, _nm): LOG.append(t)
	J.gancho_toast = func(_h, _ms): pass
	M.intervalo(func():
		if J.handlers.size():
			J.press("A"), 12)
	M.intervalo(func(): J.update(1000 / 60.0), 1000 / 60.0)
	J.enter_map("banco-rv", 6, 4, "up")
	J.mode = "world"
	var m: Dictionary = J.MAPS["banco-rv"]
	var z: Dictionary = J.D.BANCO_TIA.zonas.placa
	var px: int = int(z.x)
	var py: int = int(z.y)
	# 1 · de entrada, la placa ya está y Delroy no está en el cuarto
	chk(String(m.o[py][px]) == "btPlaca", "la placa, en la pared antes de la escena: %s" % m.o[py][px])
	chk(ent("escena_delroy").is_empty(), "antes: Delroy no está en el cuarto")
	chk(J.CAM_FOCO == null, "antes: la cámara sigue al jugador")
	var rep0: float = J.S.rep
	var prest0: int = int(J.S.get("prest", 0))
	# 2 · la escena entera (bt_fin, como cuando se entrega la última colección)
	var visto := {"camara": false, "cuelga": false, "anda": false}
	var st := {"fin": false}
	var co := func():
		await J.run(func(): await J.bt_fin())
		st.fin = true
	co.call()
	var t0: float = M.reloj
	while not st.fin or not J.is_free() or not J.pending.is_empty():
		if M.reloj - t0 > 60000 or not M.paso():
			chk(false, "la escena de la placa se queda bloqueada")
			break
		var d := ent("escena_delroy")
		if not d.is_empty():
			if J.CAM_FOCO == d:
				visto.camara = true
			if int(d.y) < 7 and int(d.y) > py:   # por el camino, no de golpe en la pared
				visto.anda = true
			if m.o[py][px] == null:   # la pared vacía: la placa la pone él
				visto.cuelga = true
	chk(st.fin, "bt_fin se ejecuta sin bloquearse")
	chk(visto.camara, "la cámara se fija en Delroy mientras cruza el cuarto")
	chk(visto.anda, "Delroy cruza el cuarto andando (se le vio por el camino)")
	chk(visto.cuelga, "la placa no está hasta que la cuelga")
	# 3 · al acabar: la placa puesta, sin Delroy, la cámara otra vez en el jugador
	chk(String(m.o[py][px]) == "btPlaca" and String(m.o[py][px + 1]) == "btPlaca2", "la placa queda colgada: %s y %s" % [m.o[py][px], m.o[py][px + 1]])
	chk(ent("escena_delroy").is_empty(), "después: Delroy ya no está en el cuarto")
	chk(J.CAM_FOCO == null, "después: la cámara vuelve al jugador")
	chk(is_equal_approx(J.S.rep, rep0 + float(J.D.BANCO_TIA.rep)), "la reputación sube lo que dice BANCO_TIA.rep: %s" % J.S.rep)
	chk(int(J.S.get("prest", 0)) == prest0 + int(J.D.BANCO_TIA.prest), "el prestigio sube lo que dice BANCO_TIA.prest: %s" % J.S.get("prest", 0))
	# 4 · el texto del cierre sale, y el de Delroy, después de la escena
	var hay_placa := false
	var hay_delroy := false
	for t in LOG:
		if String(t).find("placa") >= 0:
			hay_placa = true
		if String(t).find("Treinta años") >= 0:
			hay_delroy = true
	chk(hay_placa, "el texto de la placa salió")
	chk(hay_delroy, "la frase de Delroy salió")
	# 5 · la escena, aislada, en otro mapa no toca nada (no monta a Delroy donde no va)
	J.enter_map("club-rv", 11, 6, "up")
	chk(corre(func(): await J.escena_placa()), "escena_placa se ejecuta sin bloquearse")
	chk(ent("escena_delroy").is_empty(), "fuera del cuarto, escena_placa no monta a nadie")
	chk(J.CAM_FOCO == null, "fuera del cuarto, la cámara sigue al jugador")
	print("escena_placa: %d comprobaciones, %d fallos" % [n, fallos.size()])
	for f in fallos:
		print("  FALLO: ", f)
	quit(1 if fallos.size() else 0)
