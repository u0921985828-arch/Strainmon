# Ribera Verde (Godot) — las escenas dirigidas (lo pidió el usuario: «escenas en el propio mapa programadas como historia»,
# «RPG clásico con movimiento»): calle.gd añade escena_paso/escena_anda/escena_camara/escena_npc/escena_quita, reutilizando
# el mismo paso de 320 ms de update_ents. Primera escena: el robo de Darko (antes solo texto).
#   $GODOT --headless --path godot --script res://tests/escena_robo.gd   → «escena_robo: N comprobaciones, 0 fallos»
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
	Juego.GUARDADO = "user://prueba-escena-robo.json"
	Juego.AJUSTES = "user://prueba-escena-robo-ajustes.json"
	Datos.CAL = true
	var O = JSON.parse_string(FileAccess.get_file_as_string("res://tests/pantallas.json"))
	var e: Dictionary = {}
	for x in O:
		if x.k == "casa-noche":
			e = Datos.enteros(x)
	J = Juego.new()
	root.add_child(J)
	M = J.M
	J.S = e.S
	J.S.ch = 7
	J.S.money = 3000.0
	J.S.buds = {"ria": {"g": 40.0, "thc": 18.0, "dia": J.S.day}}
	J.S.rosin = {}
	J.S.flags.robo = false
	J.oraculo = true
	J.gancho_menu = func(_it, o): return o
	J.gancho_texto = func(t, _nm): LOG.append(t)
	J.gancho_toast = func(_h, _ms): pass
	M.intervalo(func():
		if J.handlers.size():
			J.press("A"), 12)
	M.intervalo(func(): J.update(1000 / 60.0), 1000 / 60.0)
	J.enter_map("home", 0, 2, "down")
	J.mode = "world"
	var dinero0: float = J.S.money
	var flor0: float = J.S.buds.ria.g
	# 1 · sin la escena montada antes de empezar
	chk(ent("escena_darko").is_empty(), "antes del robo: darko no está en el mapa")
	chk(J.CAM_FOCO == null, "antes del robo: la cámara sigue al jugador")
	# 2 · el robo, de principio a fin (la coroutine entera, con el reloj simulado avanzando por M.intervalo)
	chk(corre(func(): await J.robo_darko()), "el robo se ejecuta sin bloquearse")
	# 3 · lo que deja el robo: la mitad del dinero y de la flor, menos
	chk(J.S.flags.robo, "marcado S.flags.robo")
	chk(is_equal_approx(J.S.money, dinero0 - floor(dinero0 / 2.0)), "se lleva la mitad del dinero: %s de %s" % [J.S.money, dinero0])
	chk(J.S.buds.get("ria", {}).get("g", 0.0) < flor0, "se lleva flor: queda %s de %s" % [J.S.buds.get("ria", {}).get("g", flor0), flor0])
	# 4 · la escena deja el mapa como estaba: sin Darko, cámara otra vez en el jugador
	chk(ent("escena_darko").is_empty(), "después del robo: darko ya no está en el mapa")
	chk(J.CAM_FOCO == null, "después del robo: la cámara vuelve al jugador")
	# 5 · el texto cuenta lo robado y el SMS de Darko, en ese orden
	var hay_portazo := false
	var hay_sms := false
	for t in LOG:
		if String(t).find("portazo") >= 0:
			hay_portazo = true
		if String(t).find("no se acababa ahí") >= 0:
			hay_sms = true
	chk(hay_portazo, "el texto del portazo salió")
	chk(hay_sms, "el SMS de Darko salió")
	# 6 · escena_anda, aislada: de verdad anda casilla a casilla (no salta de golpe al final)
	var prueba := {"id": "escena_prueba", "x": 5, "y": 7, "px": 80.0, "py": 112.0, "dir": "up", "moving": false,
		"fx": 5, "fy": 7, "t": 0.0, "dur": 320.0, "parity": 0, "wander": 0, "wt": 0.0, "look": null, "def": {}, "act": null}
	J.ents.append(prueba)
	var medio := {"visto": false}
	var st2 := {"fin": false}
	var co2 := func():
		await J.run(func(): await J.escena_anda(prueba, 5, 4))
		st2.fin = true
	co2.call()
	var t0b: float = M.reloj
	while not st2.fin:
		if M.reloj - t0b > 60000 or not M.paso():
			break
		if not medio.visto and int(prueba.y) == 6:
			medio.visto = true
			chk(prueba.py > 64.0 and prueba.py < 112.0, "a mitad del primer paso, py entre las dos filas: %s" % prueba.py)
	chk(medio.visto, "se vio la casilla intermedia (6), no solo el salto al final")
	chk(int(prueba.x) == 5 and int(prueba.y) == 4, "escena_anda llega al destino: (%d, %d)" % [prueba.x, prueba.y])
	J.ents.erase(prueba)
	print("escena_robo: %d comprobaciones, %d fallos" % [n, fallos.size()])
	for f in fallos:
		print("  FALLO: ", f)
	quit(1 if fallos.size() else 0)
