# Ribera Verde (Godot) — segunda escena dirigida: Delroy, junto a la foto de la tía, viene a tu encuentro la primera vez que
# puede revelarse (en vez de quedarse quieto esperando a que vayas tú). Mismas primitivas que el robo de Darko (calle.gd).
#   $GODOT --headless --path godot --script res://tests/escena_delroy.gd   → «escena_delroy: N comprobaciones, 0 fallos»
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
	Juego.GUARDADO = "user://prueba-escena-delroy.json"
	Juego.AJUSTES = "user://prueba-escena-delroy-ajustes.json"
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
	J.S.ch = maxi(int(J.S.ch), int(J.D.ASO.ch) if J.D.ASO.has("ch") else int(J.S.ch))
	J.S.clubs["rv"] = true
	J.S.aso = {"v": int(J.D.ASO.visitas), "d": J.S.day - 1, "tio": false, "asam": 0, "otra": 0, "pres": false, "votos": 0, "lote": null}
	J.oraculo = true
	J.gancho_menu = func(_it, o): return o
	J.gancho_texto = func(t, _nm): LOG.append(t)
	J.gancho_toast = func(_h, _ms): pass
	M.intervalo(func():
		if J.handlers.size():
			J.press("A"), 12)
	M.intervalo(func(): J.update(1000 / 60.0), 1000 / 60.0)
	J.enter_map("club-rv", 8, 8, "up")
	J.mode = "world"
	var delroy0 := ent("delroy")
	chk(not delroy0.is_empty(), "Delroy está en el mapa, junto a la foto")
	chk(int(delroy0.x) == 8 and int(delroy0.y) == 2, "de entrada, en su sitio de siempre (8, 2): (%d, %d)" % [delroy0.x, delroy0.y])
	# la escena entera, con warp() incluido (como desde la puerta de la calle)
	chk(corre(func(): await J.entra_aso({"to": "club-rv", "x": 8, "y": 8, "dir": "up", "gate": "club:rv"})), "entra_aso se ejecuta sin bloquearse")
	var delroy1 := ent("delroy")
	chk(not delroy1.is_empty(), "Delroy sigue en el mapa (es su NPC de siempre, no se quitó)")
	chk(int(delroy1.x) == 8 and int(delroy1.y) == 6, "se ha acercado hasta (8, 6): (%d, %d)" % [delroy1.x, delroy1.y])
	chk(J.CAM_FOCO == null, "la cámara vuelve al jugador al acabar")
	chk(J.S.aso.tio, "la revelación ya se hizo (A.tio)")
	var hay_rastas := false
	var hay_revela := false
	for t in LOG:
		if String(t).find("rastas") >= 0:
			hay_rastas = true
		if String(t).find(String(J.D.DELROY.revela[0])) >= 0:
			hay_revela = true
	chk(hay_rastas, "el aviso de 'un hombre mayor con las rastas' salió")
	chk(hay_revela, "la revelación de Delroy (D.DELROY.revela) salió, en la misma escena")
	print("escena_delroy: %d comprobaciones, %d fallos" % [n, fallos.size()])
	for f in fallos:
		print("  FALLO: ", f)
	quit(1 if fallos.size() else 0)
