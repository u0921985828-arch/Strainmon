# Ribera Verde (Godot) — la redada, a la vista (calle.gd: escenas dirigidas; lo pidió el usuario: «escenas en el propio mapa
# programadas como historia»): dos agentes entran por la puerta del piso y cruzan el salón hasta las carpas mientras se cuenta.
#   $GODOT --headless --path godot --script res://tests/escena_redada.gd   → «escena_redada: N comprobaciones, 0 fallos»
extends SceneTree

const Datos = preload("res://src/datos.gd")
const Juego = preload("res://src/juego.gd")

var J
var M
var LOG := []
var n := 0
var fallos := []
var visto := 0        # cuántos de los dos agentes se vieron en el mapa
var cam_ok := false   # la cámara en el primero, mientras andan
var y_min := 99       # hasta dónde llega el primero (fila 4: el fondo del salón)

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
	Juego.GUARDADO = "user://prueba-escena-redada.json"
	Juego.AJUSTES = "user://prueba-escena-redada-ajustes.json"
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
	# 1 · sin nada antes de la redada
	chk(ent("escena_poli1").is_empty() and ent("escena_poli2").is_empty(), "antes: no hay agentes en el piso")
	chk(J.CAM_FOCO == null, "antes: la cámara sigue al jugador")
	var plantas0 := 0
	for p in J.S.pots:
		if p and not p.get("dead"):
			plantas0 += 1
	# 2 · la redada entera, mirando el mapa mientras corre
	var st := {"fin": false}
	var co := func():
		await J.run(func(): await J.raid_event())
		st.fin = true
	co.call()
	var t0: float = M.reloj
	while not st.fin or not J.is_free() or not J.pending.is_empty():
		if M.reloj - t0 > 60000 or not M.paso():
			print("  bloqueo: fin %s libre %s log %s" % [st.fin, J.is_free(), LOG])
			break
		var a := ent("escena_poli1")
		if not a.is_empty():
			visto = maxi(visto, 1)
			if J.CAM_FOCO == a:
				cam_ok = true
			y_min = mini(y_min, int(a.y))
		if not ent("escena_poli2").is_empty():
			visto = maxi(visto, 2)
	chk(st.fin, "la redada se ejecuta sin bloquearse")
	# 3 · los dos agentes, andando de verdad por el salón y con la cámara en ellos
	chk(visto == 2, "durante: están los dos agentes en el mapa (%d)" % visto)
	chk(cam_ok, "durante: la cámara va con ellos")
	chk(y_min == 4, "durante: llegan al fondo del salón (fila 4), no se quedan en la puerta: %d" % y_min)
	# 4 · el mapa queda como estaba: sin agentes y la cámara en el jugador
	chk(ent("escena_poli1").is_empty() and ent("escena_poli2").is_empty(), "después: los agentes ya no están")
	chk(J.CAM_FOCO == null, "después: la cámara vuelve al jugador")
	# 5 · la redada hizo su trabajo y lo cuenta
	var hay_redada := false
	for t in LOG:
		if String(t).find("REDADA") >= 0:
			hay_redada = true
	chk(plantas0 > 0 and J.S.pots.all(func(p): return p == null), "se llevan las plantas (%d había)" % plantas0)
	chk(hay_redada, "el texto de la redada salió")
	# 6 · fuera del piso (la calle, el camarote) no se monta la escena
	for mapa in ["town", "camarote"]:
		J.S.map = mapa
		var fuera: Array = await J.escena_redada()
		chk(fuera.is_empty() and ent("escena_poli1").is_empty(), "en %s no hay escena" % mapa)
	print("escena_redada: %d comprobaciones, %d fallos" % [n, fallos.size()])
	for f in fallos:
		print("  FALLO: ", f)
	quit(1 if fallos.size() else 0)
