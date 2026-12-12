# Landrace Hunters (Godot) — 1.61 (lo pidió el usuario): el autoguardado al cambiar de día y la partida que se recupera.
#  · new_day() guarda sola (fuera de las pruebas): si se cierra la app, no se pierde la tarde de cultivo.
#  · load_save() dice qué pasó (aviso_carga): la .bak si la principal está dañada, lo arreglado si venía de otra versión,
#    y la copia en partida.rota.json si no hay nada que leer (antes, un JSON cortado se saltaba sin copia).
#   $GODOT --headless --path godot --script res://tests/autoguardado.gd   → «autoguardado: N comprobaciones, 0 fallos»
extends SceneTree

const Datos = preload("res://src/datos.gd")
const Juego = preload("res://src/juego.gd")

var J
var M
var D
var n := 0
var fallos := []

func _initialize() -> void:
	Datos.PLAY = false
	_corre.call_deferred()

func chk(c: bool, txt: String) -> void:
	n += 1
	if not c:
		fallos.append(txt)

func borra() -> void:
	for x in ["", ".bak", ".tmp"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Juego.GUARDADO + x))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Juego.GUARDADO.get_basename() + ".rota.json"))

func escribe(t: String, r := "") -> void:
	var f := FileAccess.open(Juego.GUARDADO + r, FileAccess.WRITE)
	f.store_string(t)
	f.close()

func _corre() -> void:
	Juego.GUARDADO = "user://prueba-auto.json"
	Juego.AJUSTES = "user://prueba-auto-ajustes.json"
	Datos.CAL = true
	borra()
	var O = JSON.parse_string(FileAccess.get_file_as_string("res://tests/pantallas.json"))
	var e: Dictionary = {}
	for x in O:
		if x.k == "caja-dentro":
			e = Datos.enteros(x)
	J = Juego.new()
	root.add_child(J)
	M = J.M
	D = J.D
	J.S = e.S
	J.enter_map(J.S.map, int(e.P.x), int(e.P.y), e.P.dir)
	J.mode = "world"
	J.oraculo = true
	J.S.name = "PRUEBA"
	J.S.min = 0
	var d0: int = int(J.S.day)

	# 1 · al cambiar de día se guarda sola
	chk(not FileAccess.file_exists(Juego.GUARDADO), "sin partida al empezar")
	J.oraculo = false
	J.advance_time(1440)
	J.oraculo = true
	chk(int(J.S.day) == d0 + 1, "ha pasado un día (%s → %s)" % [d0, J.S.day])
	chk(FileAccess.file_exists(Juego.GUARDADO), "el día nuevo queda guardado")
	var g = JSON.parse_string(FileAccess.get_file_as_string(Juego.GUARDADO))
	chk(g is Dictionary and int(g.day) == d0 + 1, "la guardada es la del día nuevo (%s)" % [g.get("day") if g is Dictionary else null])
	chk(g is Dictionary and g.name == "PRUEBA", "con la partida de verdad")
	chk(g is Dictionary and int(g.get("min", -1)) == int(J.S.min), "y la hora (%s)" % [g.get("min") if g is Dictionary else null])

	# 2 · en las pruebas (oraculo) no escribe
	borra()
	J.new_day()
	chk(not FileAccess.file_exists(Juego.GUARDADO), "con oraculo, el día no escribe")

	# 3 · la principal dañada: se recupera la .bak y se dice
	var buena: Dictionary = J.S.duplicate(true)
	escribe("{esto no es json")
	escribe(JSON.stringify(buena), ".bak")
	var c = J.load_save()
	chk(c is Dictionary and c.name == "PRUEBA", "la .bak, si la principal está dañada")
	chk(J.aviso_carga == "bak", "y se dice que se ha recuperado la copia (%s)" % J.aviso_carga)
	chk(J.aviso_carga_txt().contains("copia"), "con su texto: %s" % J.aviso_carga_txt())
	chk(FileAccess.file_exists(Juego.GUARDADO.get_basename() + ".rota.json"), "la dañada queda copiada en .rota.json")

	# 4 · la de otra versión: se arregla y se dice
	borra()
	var b := buena.duplicate(true)
	b.money = "x"
	b.map = "mapa-que-ya-no-existe"
	escribe(JSON.stringify(b))
	var r = J.load_save()
	chk(r is Dictionary and J.aviso_carga == "arreglada", "la de otra versión se arregla y se dice (%s)" % J.aviso_carga)
	chk(r is Dictionary and (r.money is int or r.money is float) and r.map == "home", "arreglada: %s %s" % [r.get("money"), r.get("map")])

	# 5 · sin nada que leer: ni partida ni pérdida silenciosa
	borra()
	escribe("{}")
	chk(J.load_save() == null, "sin nada que leer, no hay partida")
	chk(J.aviso_carga == "rota", "y se dice (%s)" % J.aviso_carga)
	chk(FileAccess.file_exists(Juego.GUARDADO.get_basename() + ".rota.json"), "la copia queda")

	# 6 · la buena, sin aviso
	borra()
	escribe(JSON.stringify(buena))
	var k = J.load_save()
	chk(k is Dictionary and J.aviso_carga == "", "la buena se carga sin aviso (%s)" % J.aviso_carga)

	borra()
	print("autoguardado: %d comprobaciones, %d fallos" % [n, fallos.size()])
	for x in fallos:
		print("  ✗ " + x)
	quit(1 if fallos.size() else 0)
