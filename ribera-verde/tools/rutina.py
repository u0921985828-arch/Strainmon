# Landrace Hunters — la vida en la calle y en los locales (lo pidió el usuario: «que la gente tenga rutina por hora,
# que el panadero abra y baje la persiana, que los socios del club se sienten y se vayan, corrillos, más gente a las horas punta»).
# Escribe RUTINA en godot/datos/datos.json. Las casillas NO se escriben a mano: cada tramo lleva un ancla (un objeto del mapa
# o la casilla base de su muñeco) y aquí se busca la casilla libre más cercana que esté en el mismo trozo de mapa andable.
#   python3 -I tools/rutina.py            → reescribe datos.json
#   python3 -I tools/rutina.py --ver      → solo imprime la tabla
import json, os, re, sys
from collections import deque

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
RUTA = os.path.join(RAIZ, "godot", "datos", "datos.json")
VETO_OBJ = ("vitrina",)   # muebles cuyo acceso no se puede bloquear
SOLID = re.compile(r"^(water|roof|wall|win|iwT|iwB|void|hito_)")

# ───────────────────────── horas (minutos del día) ─────────────────────────
def h(hh, mm=0):
	return hh * 60 + mm

# Los seis negocios del usuario: qué hace el empleado y cuándo. `come` lo saca del local a comer.
NEG = {
	"erro": {"nom": "panadería", "abre": h(7), "cierra": h(14), "tramos": [
		[h(6, 30), h(7), "hornoN", "up"],          # enciende el horno antes de abrir
		[h(7), h(14), "mostrN", "down"]]},         # al mostrador
	"valde": {"nom": "taller", "abre": h(8, 30), "cierra": h(19), "tramos": [
		[h(8, 30), h(13, 30), "elevT", "up"],
		[h(15, 30), h(19), "fosoT", "down"]],
		"come": [h(13, 30), h(15, 30), "club-valde", "sofaF"]},
	"rv": {"nom": "lavadero", "abre": h(9), "cierra": h(20), "tramos": [
		[h(9), h(14), "boxL", "up"],
		[h(15), h(20), "cajaL", "down"]],
		"come": [h(14), h(15), "club-rv", "sofaF"]},
	"puerto": {"nom": "taberna", "abre": h(11), "cierra": h(23), "tramos": [
		[h(10), h(11), "cafeTb", "up"],
		[h(11), h(23), "barraTb", "down"]]},
	"mendi": {"nom": "quesería", "abre": h(8), "cierra": h(19), "tramos": [
		[h(8), h(14), "cubaQ", "up"],
		[h(16), h(19), "mostrQ", "down"]]},
	"ibar": {"nom": "lavandería", "abre": h(9), "cierra": h(21), "tramos": [
		[h(9), h(14), "lavaN", "up"],
		[h(15), h(21), "doblaN", "down"]]},
}
EMPLEADO = {"erro": "neg_erro", "valde": "neg_valde", "rv": "neg_rv", "puerto": "neg_puerto",
	"mendi": "neg_mendi", "ibar": "neg_ibar"}
LOCAL = {k: "loc-" + k for k in NEG}

# Los socios de cada club: un rato sentados en el sofá, un rato de pie en la vitrina y luego se van.
CLUBS = ["club-puerto", "club-valde", "club-ibar", "club-ens", "club-rv", "club-muelle"]
# El cuarto número de cada tramo dice si está sentado fumándose uno (sofá) o de pie (barra y vitrina).
SOCIOS = {
	"cg1": [[h(12), h(17), "sofaF", "up", 1], [h(17), h(20), "vitrina", "up", 0]],
	"cg2": [[h(17), h(22), "sofaF2", "up", 1], [h(22), h(24), "jukebox", "up", 0]],
	"cg3": [[h(10), h(13), "vitrina", "up", 0], [h(13), h(16), "sofaB", "down", 1]],
}

# La gente de la calle: por la mañana donde está, por la tarde en otra esquina del mismo mapa y de noche en casa.
CALLE = {
	"town|begona": [[h(8), h(14), None, "down"], [h(16), h(20), "lejos", "down"]],
	"town|unai": [[h(10), h(14), None, "down"], [h(17), h(22), "lejos", "down"]],
	"mendialde|vecina": [[h(8), h(13), None, "down"], [h(17), h(21), "lejos", "down"]],
	"errotabarri|excursionista": [[h(9), h(18), None, "down"]],
	"puerto|turista": [[h(10), h(20), None, "down"]],
	"valdehierro|obrero": [[h(7), h(15), None, "down"], [h(18), h(21), "lejos", "down"]],
	"ensanche|ibarbitarra": [[h(9), h(14), None, "down"], [h(16), h(22), "lejos", "down"]],
}

# Corrillos: dos o tres que se paran a hablar entre ellos a la caída de la tarde.
CORRILLOS = [
	{"map": "town", "de": h(19), "a": h(22), "ancla": "lejos", "gente": [["vecina", "right"], ["socio", "left"]],
		"charla": ["—¿Has visto el jaleo del portal de al lado?", "—Cada noche igual. Y luego dicen que no pasa nada.",
			"—Yo a las once echo la persiana y hasta mañana."]},
	{"map": "puerto", "de": h(18, 30), "a": h(21, 30), "ancla": "lejos", "gente": [["obrero", "right"], ["turista", "left"]],
		"charla": ["—Hoy la lonja ha pagado una miseria.", "—Pues el pesquero no sale gratis.",
			"—Mañana con la marea alta, ya veremos."]},
	{"map": "ensanche", "de": h(19), "a": h(22), "ancla": "lejos",
		"gente": [["ibarbitarra", "right"], ["socia", "left"], ["clubg1", "up"]],
		"charla": ["—Han abierto otro club en la Gran Vía.", "—Con lo que cobran de cuota, no me extraña.",
			"—A mí me llega el de siempre."]},
	{"map": "valdehierro", "de": h(18), "a": h(21), "ancla": "lejos", "gente": [["obrero", "right"], ["clubg2", "left"]],
		"charla": ["—En la nave buscan gente.", "—Pagan por día, no está mal.",
			"—Si aguantas el calor de los focos."]},
]

# Horas punta: a primera hora y a la salida, más gente por la calle.
PUNTA = [
	{"map": "town", "de": h(8), "a": h(9, 30), "gente": [["vecina", 2], ["obrero", 2]]},
	{"map": "town", "de": h(18), "a": h(20), "gente": [["socia", 2], ["clubg3", 2]]},
	{"map": "ensanche", "de": h(8), "a": h(9, 30), "gente": [["ibarbitarra", 3], ["socio", 2]]},
	{"map": "ensanche", "de": h(18), "a": h(20, 30), "gente": [["clubg1", 3], ["socia", 2]]},
	{"map": "puerto", "de": h(8), "a": h(9, 30), "gente": [["obrero", 2]]},
	{"map": "valdehierro", "de": h(7), "a": h(9), "gente": [["obrero", 3]]},
	{"map": "ibarbide", "de": h(18), "a": h(20, 30), "gente": [["ibarbitarra", 3], ["clubg4", 2]]},
]

# ───────────────────────── el mapa, para buscar casillas ─────────────────────────
class Mapa:
	def __init__(s, d, k):
		s.k = k
		m = d["MAPS"][k]
		s.m = m
		s.w = int(m["w"]); s.h = int(m["h"])
		s.ocu = set()
		for n in d["NPCDEF"]:
			if n["map"] == k:
				s.ocu.add((int(n["x"]), int(n["y"])))

	def libre(s, x, y):
		if x < 0 or y < 0 or x >= s.w or y >= s.h:
			return False
		g = s.m["g"][y][x]
		if not g or SOLID.search(str(g)):
			return False
		return s.m["o"][y][x] is None

	def trozo(s, x0, y0):
		"""Las casillas andables conectadas con (x0, y0)."""
		v = set()
		q = deque([(x0, y0)])
		while q:
			c = q.popleft()
			if c in v or not s.libre(*c):
				continue
			v.add(c)
			for dx, dy in ((0, -1), (-1, 0), (1, 0), (0, 1)):
				q.append((c[0] + dx, c[1] + dy))
		return v

	def veto(s):
		"""Las casillas por las que se usa un mueble: ahí no se para nadie (el dispensario de la vitrina)."""
		o = set()
		for y in range(s.h):
			for x in range(s.w):
				if str(s.m["o"][y][x] or "") in VETO_OBJ:
					o.add((x, y + 1))
					o.add((x, y + 2))
		return o

	def donde(s, obj):
		"""La primera casilla que lleva ese objeto."""
		for y in range(s.h):
			for x in range(s.w):
				if s.m["o"][y][x] == obj:
					return (x, y)
		return None

def cerca(mp, trozo, meta, usadas):
	"""La casilla libre del trozo más cercana a `meta`, sin repetir ni pisar a nadie, mirando primero por abajo."""
	mejor = None
	for c in sorted(trozo):
		if c in usadas or c in mp.ocu:
			continue
		d = abs(c[0] - meta[0]) + abs(c[1] - meta[1])
		pref = 0 if c[1] > meta[1] else 1   # delante del mueble antes que detrás
		p = (d, pref, c[1], c[0])
		if mejor is None or p < mejor[0]:
			mejor = (p, c)
	return mejor[1] if mejor else None

def lejos(mp, trozo, base, usadas):
	"""La casilla libre más alejada de la base dentro del trozo, hasta 10 casillas."""
	mejor = None
	for c in sorted(trozo):
		if c in usadas or c in mp.ocu:
			continue
		d = abs(c[0] - base[0]) + abs(c[1] - base[1])
		if d > 10:
			continue
		if mejor is None or d > mejor[0]:
			mejor = (d, c)
	return mejor[1] if mejor else None

def andable(d, mp):
	"""Todo lo que se anda en el mapa desde la parada y desde cada salida que lleva aquí."""
	sem = []
	if mp.k in d.get("PARADAS", {}):
		p = d["PARADAS"][mp.k]["a"]
		sem.append((int(p[0]), int(p[1])))
	for mk, m in d["MAPS"].items():
		for q, ex in (m.get("exits") or {}).items():
			if ex.get("to") == mp.k:
				sem.append((int(ex["x"]), int(ex["y"])))
	v = set()
	for c in sem:
		if c not in v and mp.libre(*c):
			v |= mp.trozo(*c)
	return v

def centro(tz):
	"""La casilla andable más próxima al centro de masas de la zona."""
	cx = sum(c[0] for c in tz) / float(len(tz))
	cy = sum(c[1] for c in tz) / float(len(tz))
	return min(sorted(tz), key=lambda c: (c[0] - cx) ** 2 + (c[1] - cy) ** 2)

def reparte(mp, tz, usadas):
	"""La casilla libre más lejos de lo ya repartido, para que la gente no salga en fila."""
	ce = centro(tz)
	libres = [c for c in sorted(tz) if c not in usadas and c not in mp.ocu
		and abs(c[0] - ce[0]) + abs(c[1] - ce[1]) <= 12]   # ni en las esquinas muertas del mapa
	if not libres:
		libres = [c for c in sorted(tz) if c not in usadas and c not in mp.ocu]
	if not libres:
		return None
	if not usadas:
		return ce
	return max(libres, key=lambda c: min(abs(c[0] - u[0]) + abs(c[1] - u[1]) for u in usadas))

# ───────────────────────── montaje ─────────────────────────
def construye(d):
	NPC = {}
	for n in d["NPCDEF"]:
		NPC[n["map"] + "|" + n["id"]] = n
	R = {"npc": {}, "neg": {}, "corrillo": [], "punta": []}

	tomadas = {}   # por mapa: ninguna casilla de la rutina se usa dos veces a la vez

	def usadas_de(mp):
		if mp.k not in tomadas:
			tomadas[mp.k] = mp.veto()
		return tomadas[mp.k]

	def tramos(clave, lista):
		n = NPC.get(clave)
		if n is None:
			return 0
		mp = Mapa(d, n["map"])
		base = (int(n["x"]), int(n["y"]))
		tz = mp.trozo(*base) if mp.libre(*base) else set()
		if not tz:                      # el muñeco está encima de un mueble: se anda desde al lado
			for dx, dy in ((0, 1), (0, -1), (-1, 0), (1, 0)):
				if mp.libre(base[0] + dx, base[1] + dy):
					tz = mp.trozo(base[0] + dx, base[1] + dy)
					break
		o = []
		for t in lista:
			de, a, ancla, dr = t[0], t[1], t[2], t[3]
			mpa, tza = mp, tz
			if len(t) > 4 and isinstance(t[4], str):   # un tramo en otro mapa (ir a comer)
				mpa = Mapa(d, t[4])
				ent = None
				for yy in range(mpa.h):
					for xx in range(mpa.w):
						if ("%d,%d" % (xx, yy)) in mpa.m.get("exits", {}):
							ent = (xx, yy)
				if ent is None:
					continue
				tza = mpa.trozo(*ent) if mpa.libre(*ent) else set()
				for dx, dy in ((0, -1), (0, 1), (-1, 0), (1, 0)):
					if not tza and mpa.libre(ent[0] + dx, ent[1] + dy):
						tza = mpa.trozo(ent[0] + dx, ent[1] + dy)
			usadas = usadas_de(mpa)
			c = None
			if ancla is None:
				c = base
			elif ancla == "lejos":
				c = lejos(mpa, tza, base, usadas)
			else:
				q = mpa.donde(ancla)
				if q is not None:
					c = cerca(mpa, tza, q, usadas)
			if c is None:
				continue
			usadas.add(c)
			e = {"de": de, "a": a, "x": c[0], "y": c[1], "dir": dr}
			if mpa is not mp:
				e["map"] = mpa.k
			if len(t) > 4 and isinstance(t[4], int):
				e["fuma"] = int(t[4])
			o.append(e)
		if o:
			R["npc"][clave] = o
		return len(o)

	# 1 · los seis negocios
	for k, N in NEG.items():
		lm = LOCAL[k]
		ls = []
		for t in N["tramos"]:
			ls.append([t[0], t[1], t[2], t[3]])
		if "come" in N:
			cm = N["come"]
			ls.append([cm[0], cm[1], cm[3], "up", cm[2]])
		ls.sort(key=lambda t: t[0])
		tramos(lm + "|" + EMPLEADO[k], ls)
		R["neg"][k] = {"abre": N["abre"], "cierra": N["cierra"], "map": lm, "nom": N["nom"]}
	# 2 · los socios de cada club
	for cl in CLUBS:
		for sid, ls in SOCIOS.items():
			tramos(cl + "|" + sid, [list(t) for t in ls])
	# 3 · la gente de la calle
	for clave, ls in CALLE.items():
		tramos(clave, [list(t) for t in ls])
	# 4 · los corrillos, en el centro de la zona andable
	for C in CORRILLOS:
		mp = Mapa(d, C["map"])
		tz = andable(d, mp)
		if not tz:
			continue
		foco = centro(tz)
		usadas = usadas_de(mp)
		G = []
		for i, (lk, dr) in enumerate(C["gente"]):
			c = cerca(mp, tz, foco, usadas)
			if c is None:
				continue
			usadas.add(c)
			G.append({"id": "co_%s_%d" % (C["map"], i), "look": lk, "x": c[0], "y": c[1], "dir": dr})
		if len(G) < 2:
			continue
		R["corrillo"].append({"map": C["map"], "de": C["de"], "a": C["a"], "gente": G, "charla": C["charla"]})
	# 5 · las horas punta, repartida por todo el mapa
	for P in PUNTA:
		if P["map"] not in d["MAPS"]:
			continue
		mp = Mapa(d, P["map"])
		tz = andable(d, mp)
		if not tz:
			continue
		usadas = usadas_de(mp)
		G = []
		i = 0
		for lk, wd in P["gente"]:
			c = reparte(mp, tz, usadas)
			if c is None:
				continue
			usadas.add(c)
			G.append({"id": "pu_%s_%d_%d" % (P["map"], P["de"], i), "look": lk, "x": c[0], "y": c[1], "wander": wd})
			i += 1
		if not G:
			continue
		R["punta"].append({"map": P["map"], "de": P["de"], "a": P["a"], "gente": G})
	return R

def main():
	d = json.load(open(RUTA, encoding="utf-8"))
	R = construye(d)
	print("npc con rutina: %d · negocios: %d · corrillos: %d · puntas: %d" % (
		len(R["npc"]), len(R["neg"]), len(R["corrillo"]), len(R["punta"])))
	for k in sorted(R["npc"]):
		print("  %-28s %s" % (k, " ".join("%02d:%02d-%02d:%02d@%s(%d,%d)" % (
			t["de"] // 60, t["de"] % 60, t["a"] // 60, t["a"] % 60, t.get("map", ""), t["x"], t["y"]) for t in R["npc"][k])))
	for c in R["corrillo"]:
		print("  corrillo %-12s %02d:00 %s" % (c["map"], c["de"] // 60, [(g["x"], g["y"]) for g in c["gente"]]))
	for p in R["punta"]:
		print("  punta %-12s %02d:%02d %s" % (p["map"], p["de"] // 60, p["de"] % 60, [(g["x"], g["y"]) for g in p["gente"]]))
	if "--ver" in sys.argv:
		return
	d["RUTINA"] = R
	with open(RUTA, "w", encoding="utf-8") as f:
		json.dump(d, f, ensure_ascii=False, separators=(",", ":"))
	print("RUTINA escrita en godot/datos/datos.json")

main()
