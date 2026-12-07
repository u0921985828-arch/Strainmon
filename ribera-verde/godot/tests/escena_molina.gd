# Ribera Verde (Godot) — cuarta escena dirigida: la primera vez que el sargento Molina habla contigo en la plaza (cap. 5),
# cruza hasta ti andando con la cámara en él, y entonces habla; antes se quedaba plantado en su casilla. Mismas primitivas
# que el robo de Darko (calle.gd: escena_de/escena_ruta/escena_camara).
#   $GODOT --headless --path godot --script res://tests/escena_molina.gd   → «escena_molina: N comprobaciones, 0 fallos»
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
	Juego.GUARDADO = "user://prueba-escena-molina.json"
	Juego.AJUSTES = "user://prueba-escena-molina-ajustes.json"
	Datos.CAL = true
	var O = JSON.parse_string(FileAccess.get_file_as_string("res://tests/pantallas.json"))
	var e: Dictionary = {}
	for x in O:
		if x.k == "calle-plaza":
			e = Datos.enteros(x)
	J = Juego.new()
	root.add_child(J)
	M = J.M
	J.S = e.S
	J.S.ch = 5
	J.S.flags.molina1 = false
	J.S.money = 5000.0
	J.oraculo = true
	J.gancho_menu = func(_it, o):   # la opción marcada de entrada, «No» al trato, para cerrar la charla
		o["initial"] = 1
		return o
	J.gancho_texto = func(t, _nm): LOG.append(t)
	J.gancho_toast = func(_h, _ms): pass
	M.intervalo(func():
		if J.handlers.size():
			J.press("A"), 12)
	M.intervalo(func(): J.update(1000 / 60.0), 1000 / 60.0)
	J.enter_map("town", 20, 13, "up")
	J.mode = "world"
	var mo := ent("molina")
	chk(not mo.is_empty(), "Molina está en la plaza (cap. 5, sin conocerlo todavía)")
	if mo.is_empty():
		print("escena_molina: %d comprobaciones, %d fallos" % [n, fallos.size()])
		quit(1)
		return
	var x0: int = int(mo.x)
	var y0: int = int(mo.y)
	chk(x0 == 23 and y0 == 15, "de entrada, en su sitio de siempre (23, 15): (%d, %d)" % [x0, y0])
	chk(J.CAM_FOCO == null, "antes: la cámara sigue al jugador")
	var visto := {"camara": false, "anda": false}
	var st := {"fin": false}
	var co := func():
		await J.run(func(): await J.talk_molina())
		st.fin = true
	co.call()
	var t0: float = M.reloj
	while not st.fin or not J.is_free() or not J.pending.is_empty():
		if M.reloj - t0 > 60000 or not M.paso():
			chk(false, "la charla con Molina se queda bloqueada")
			break
		if J.CAM_FOCO == mo:
			visto.camara = true
		if int(mo.y) < y0 and int(mo.y) > int(J.P.y) - 1:   # por el camino, no de golpe al lado
			visto.anda = true
	chk(st.fin, "talk_molina se ejecuta sin bloquearse")
	chk(visto.camara, "la cámara se fija en Molina mientras se acerca")
	chk(visto.anda, "Molina cruza la plaza andando (se le vio por el camino)")
	chk(int(mo.y) == int(J.P.y) - 1, "se planta en la fila de delante del jugador: y %d de %d" % [mo.y, J.P.y])
	chk(int(mo.x) == int(J.P.x), "…y a su misma altura: x %d de %d" % [mo.x, J.P.x])
	chk(String(mo.dir) == "down", "mira al jugador al acabar: %s" % mo.dir)
	chk(J.CAM_FOCO == null, "la cámara vuelve al jugador al acabar")
	chk(J.S.flags.molina1, "la primera charla queda marcada (S.flags.molina1)")
	var hay_cita := false
	for t in LOG:
		if String(t).find("vende en la plaza") >= 0:
			hay_cita = true
	chk(hay_cita, "el texto de Molina salió, después de acercarse")
	# y solo pasa la primera vez: al llamarlo otra vez se queda donde está
	var y1: int = int(mo.y)
	var x1: int = int(mo.x)
	chk(corre(func(): await J.talk_molina()), "la segunda charla se ejecuta sin bloquearse")
	chk(int(mo.y) == y1 and int(mo.x) == x1, "la segunda vez ya no se mueve: (%d, %d)" % [mo.x, mo.y])
	chk(J.CAM_FOCO == null, "la segunda vez la cámara tampoco se va a él")
	print("escena_molina: %d comprobaciones, %d fallos" % [n, fallos.size()])
	for f in fallos:
		print("  FALLO: ", f)
	quit(1 if fallos.size() else 0)
