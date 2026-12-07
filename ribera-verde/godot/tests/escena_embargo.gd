# Ribera Verde (Godot) — el embargo de Toño, a la vista (calle.gd: escenas dirigidas): entra con su hombre por la puerta, va
# al fondo del salón y sale con lo que se lleva. El estado se cambia antes, como siempre; la escena solo lo cuenta.
#   $GODOT --headless --path godot --script res://tests/escena_embargo.gd   → «escena_embargo: N comprobaciones, 0 fallos»
extends SceneTree

const Datos = preload("res://src/datos.gd")
const Juego = preload("res://src/juego.gd")

var J
var M
var LOG := []
var n := 0
var fallos := []
var visto := false
var cam_ok := false
var y_min := 99
var vuelta_vista := false

func _initialize() -> void:
	Datos.PLAY = false
	_corre.call_deferred()

func chk(c: bool, txt: String) -> void:
	n += 1
	if not c:
		fallos.append(txt)

func ent(id: String) -> Dictionary:
	for e in J.ents:
		if e.id == id:
			return e
	return {}

func _corre() -> void:
	Juego.GUARDADO = "user://prueba-escena-embargo.json"
	Juego.AJUSTES = "user://prueba-escena-embargo-ajustes.json"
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
	J.S.money = 1000.0
	J.S.carpas = [{"t": "p80", "foco": "sodio250"}, {"t": "m100", "foco": "led480"}, {"t": "m120", "foco": "cfl"}]
	J.S.flags.embargo = false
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
	# 1 · sin nada antes del embargo
	chk(ent("escena_tono").is_empty() and ent("escena_gorila").is_empty(), "antes: no hay nadie de Toño en el piso")
	chk(J.CAM_FOCO == null, "antes: la cámara sigue al jugador")
	chk(J.S.carpas[2] != null and J.S.carpas[1] != null, "antes: están las dos carpas del fondo")
	# 2 · el embargo entero, mirando el mapa mientras corre
	var st := {"fin": false}
	var co := func():
		await J.run(func(): await J.embargo())
		st.fin = true
	co.call()
	var t0: float = M.reloj
	while not st.fin or not J.is_free() or not J.pending.is_empty():
		if M.reloj - t0 > 60000 or not M.paso():
			print("  bloqueo: fin %s libre %s log %s" % [st.fin, J.is_free(), LOG])
			break
		var t := ent("escena_tono")
		if not t.is_empty():
			visto = true
			if J.CAM_FOCO == t:
				cam_ok = true
			y_min = mini(y_min, int(t.y))
			if y_min <= 4 and int(t.y) == 7:
				vuelta_vista = true
	chk(st.fin, "el embargo se ejecuta sin bloquearse")
	# 3 · Toño y su hombre, andando de verdad: entran, llegan al fondo y salen por la puerta
	chk(visto, "durante: Toño está en el mapa")
	chk(cam_ok, "durante: la cámara va con él")
	chk(y_min == 4, "durante: llega al fondo del salón (fila 4): %d" % y_min)
	chk(vuelta_vista, "durante: vuelve a salir por la puerta")
	# 4 · el mapa queda como estaba
	chk(ent("escena_tono").is_empty() and ent("escena_gorila").is_empty(), "después: ya no están")
	chk(J.CAM_FOCO == null, "después: la cámara vuelve al jugador")
	# 5 · se llevó la carpa más grande del fondo y lo cuenta
	chk(J.S.carpas[2] == null, "se lleva la carpa del fondo (la de 120)")
	chk(J.S.carpas[0] != null and J.S.carpas[1] != null, "las otras dos se quedan")
	var hay_texto := false
	for s in LOG:
		if String(s).find("se cobra en especie") >= 0:
			hay_texto = true
	chk(hay_texto, "el texto del embargo salió")
	# 6 · fuera de casa no hay escena
	J.S.map = "town"
	await J.escena_embargo()
	chk(ent("escena_tono").is_empty(), "fuera de casa, no hay escena")
	print("escena_embargo: %d comprobaciones, %d fallos" % [n, fallos.size()])
	for f in fallos:
		print("  FALLO: ", f)
	quit(1 if fallos.size() else 0)
