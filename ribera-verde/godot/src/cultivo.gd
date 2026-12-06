# Ribera Verde (Godot) — el cultivo de 09-cultivo.js: plazas, factores de la carpa, crecimiento hora a hora, fenotipo al
# plantar, gramos y THC de cosecha. S es el estado de la partida (como el S del HTML: carpas, macetas, pots…)
extends RefCounted

const Datos = preload("res://src/datos.gd")
const I18n = preload("res://src/i18n.gd")

# azar: el de Godot o, para las pruebas, el Park-Miller del oráculo (tools/godot.js), que sustituye a Math.random
static var pm := -1
static var fijo := -1.0      # ≥ 0: azar() da siempre ese número (la prueba de las semillas al cosechar fija Math.random)
static func azar() -> float:
	if fijo >= 0:
		return fijo
	if pm < 0:
		return randf()
	pm = pm * 48271 % 2147483647
	return float(pm) / 2147483647.0

static func nuevo_estado() -> Dictionary:
	return {"day": 1, "min": 8 * 60, "money": 150, "carpas": [{"t": "m100", "foco": "sodio400"}], "macetas": ["plastico7", "plastico7", "plastico7", "plastico7"],
		"pots": [null, null, null, null], "seeds": {"ria": 2, "limon": 1, "txoko": 1, "niebla": 1}, "items": {"fert": 2, "insect": 3},
		"buds": {}, "custom": {}, "gen": {}, "fenos": {}, "fenoN": 0, "flags": {}, "banco": float(Datos.carga().CUENTA.inicial)}

# plazas de todas las carpas, en orden: S.pots[i] y S.macetas[i] son las de la plaza i
# R51 (0.78): se llamaba una vez por planta dentro de los bucles (factores, avanza) y creaba hasta 27 diccionarios cada vez.
# Las plazas solo cambian si cambian las carpas, así que se guarda la lista por los tipos de carpa. Nadie la modifica: se lee
static var _hu_k := ""
static var _hu: Array = []
static func huecos(S: Dictionary) -> Array:
	var k := "%s|%s|" % [Datos.CAL, Datos.PLAY]   # las plazas pueden cambiar con CAL o con PLAY: van en la clave
	for c in S.carpas:
		k += ("-" if c == null else String(c.t)) + ","
	if k == _hu_k:
		return _hu
	var D := Datos.carga()
	var o := []
	for ci in S.carpas.size():
		var c = S.carpas[ci]
		if c == null:
			continue
		for j in int(D.CARPAS[c.t].plazas):
			o.append({"c": ci, "j": j})
	_hu_k = k
	_hu = o
	return o

static func factores(S: Dictionary, i: int) -> Dictionary:
	var D := Datos.carga()
	var h: Dictionary = huecos(S)[i]
	var c: Dictionary = S.carpas[h.c]
	var C: Dictionary = D.CARPAS[c.t]
	var F: Dictionary = D.FOCOS[c.foco]
	var M: Dictionary = D.MACETAS.get(S.macetas[i], D.MACETAS.plastico7)
	var dens := minf(1, F.w / (C.cm[0] * C.cm[2] / 1e4 * D.W_M2))
	var cl := clima_carpa(S, h.c, es_noche(S))   # (1.10) crec lleva el clima (1.11: el de la carpa) y hr, su humedad (el moho de plant_step; con ventilador, ×0,5)
	return {"g": F.w * F.gpw / C.plazas * M.rend, "cap": M.cap, "crec": F.crec * (.85 + .15 * dens) * M.crec * f_clima(cl) * (float(D.VENT.crec) if c.get("vent") else 1.0), "thc": F.thc * dens,
		"agua": F.agua * M.agua, "plaga": M.plaga * (float(D.VENT.plaga) if c.get("vent") else 1.0), "dens": dens, "hr": cl.hr, "moho": float(D.VENT.moho) if c.get("vent") else 1.0, "ciclo": ciclo_de(c)}

# ---------- extracción y clima de cada carpa (1.11, 09-cultivo: KITS, climaCarpa) ----------
static func kit_de(c) -> String:
	if not (c is Dictionary):
		return ""
	for k in Datos.carga().KITS:
		if c.get(k):
			return k
	return ""

static func caudal_pide(S: Dictionary, ci: int) -> int:
	var D := Datos.carga()
	var c: Dictionary = S.carpas[ci]
	var cm: Array = D.CARPAS[c.t].cm
	var F: Dictionary = D.FOCOS[c.foco]
	return Datos.jsround(cm[0] * cm[1] * cm[2] / 1e6 * D.RENUEVA * D.FILTRO_X + F.w * D.EXT_W[F.tipo])

static func ext_carpa(S: Dictionary, ci: int) -> float:
	var c: Dictionary = S.carpas[ci]
	var k := kit_de(c)
	if k == "":
		return 0.0
	return minf(1, Datos.carga().EXTRAS[k].m3 / float(caudal_pide(S, ci))) * (1.0 if c.get("intra") else Datos.carga().INTRA)

static func ext_txt(S: Dictionary, ci: int) -> String:
	var c: Dictionary = S.carpas[ci]
	var k := kit_de(c)
	var E: Dictionary = Datos.carga().EXTRAS
	var pide := int(caudal_pide(S, ci))
	if k == "":
		return I18n.T("Sin extractor: 0 de {p} m³/h", {"p": pide})
	var a := {"c": E[k].c, "m": int(E[k].m3), "p": pide}
	return I18n.T("{c}: {m} de {p} m³/h · sin intractor", a) if not c.get("intra") else I18n.T("{c}: {m} de {p} m³/h", a)

static func clima_carpa(S: Dictionary, ci: int, noche: bool) -> Dictionary:
	var D := Datos.carga()
	var cl := clima_sala(S, noche)
	var c: Dictionary = S.carpas[ci]
	var H := huecos(S)
	var n := 0
	for i in H.size():
		if H[i].c == ci and i < S.pots.size() and S.pots[i] != null and not S.pots[i].get("dead"):
			n += 1
	if not n:
		return cl
	var e := ext_carpa(S, ci)
	var F: Dictionary = D.FOCOS[c.foco]
	return {"t": Datos.jsround((cl.t + (0.0 if noche else F.w * D.KT[F.tipo] * (1 - .75 * e))) * 10) / 10.0, "hr": Datos.jsround(cl.hr + D.HR_CARPA * n * (1 - .8 * e)), "uso": cl.uso, "n": cl.n, "e": e}

# abono (1.11, 09-cultivo): lo que aprovecha la dosis de floración (sin p.fq, partida vieja: entera)
static func fq(p: Dictionary) -> float:
	if not p.get("fert"):
		return 0.0
	var q = p.get("fq")
	return 1.0 if q == null else float(q)

# las marcas (1.23, 09-cultivo): MEATZA, mineral (ABONO), u ORTUA BIO, orgánico (ABONO_BIO); sustrato vivo: orgánico y nada mineral
static func abo_de(o) -> Dictionary:
	return Datos.carga().ABONO_BIO if o else Datos.carga().ABONO

static func sustrato_vivo(p: Dictionary) -> bool:
	return (true if p.get("org") else false) and not p.get("min")

# el temporizador de la carpa (1.10, 09-cultivo: CICLOS): c.ciclo; sin él, automático
static func ciclo_de(c) -> String:
	var k = c.get("ciclo") if c is Dictionary else null
	return k if k is String and Datos.carga().CICLOS.has(k) else "auto"

# ---------- la sala del piso (1.10, 09c-sala): clima, aparatos y goteo ----------
static func es_noche(S: Dictionary) -> bool:
	return S.min >= 21 * 60 or S.min < 6 * 60

static func mes_de(d: int) -> int:
	if Datos.CAL:
		return int(Datos.fecha(d).m) - 1
	return (int(Datos.carga().MES0) + d - 1) % 12

static func fuera(v: float, r: Array) -> float:
	return r[0] - v if v < r[0] else (v - r[1] if v > r[1] else 0.0)

# t (°C, al décimo), hr (%), uso (los aparatos que trabajan) y n (plantas vivas)
static func clima_sala(S: Dictionary, noche: bool) -> Dictionary:
	var D := Datos.carga()
	var m := mes_de(int(S.day))
	var sa: Dictionary = S.get("sala", {})
	var nn := 0
	var calor := 0.0
	var filtros := 0
	for p in S.pots:
		if p and not p.get("dead"):
			nn += 1
	for ci in S.carpas.size():
		var c = S.carpas[ci]
		if not c or not plantas_vivas(S, ci):
			continue
		var F: Dictionary = D.FOCOS[c.foco]
		if not noche:
			calor += F.w * D.CALOR_W[F.tipo]
		if kit_de(c) != "":
			filtros += 1
	var t: float = D.T_MES[m][1 if noche else 0] + calor - D.T_FILTRO * filtros
	var hr: float = D.HR_MES[m] + D.HR_PLANTA * nn + (D.HR_NOCHE if noche else 0.0) - D.HR_FILTRO * filtros - calor
	var uso := {}
	if nn:
		for k in D.APARATOS:
			var A: Dictionary = D.APARATOS[k]
			if not sa.get(k) or not (A.get("t") or A.get("hr")):
				continue
			if A.get("t"):
				if (t < A.obj) if A.t > 0 else (t > A.obj):
					t = minf(A.obj, t + A.t) if A.t > 0 else maxf(A.obj, t + A.t)
					uso[k] = 1
			elif (hr < A.obj) if A.hr > 0 else (hr > A.obj):
				hr = minf(A.obj, hr + A.hr) if A.hr > 0 else maxf(A.obj, hr + A.hr)
				uso[k] = 1
	return {"t": Datos.jsround(t * 10) / 10.0, "hr": Datos.jsround(hr), "uso": uso, "n": nn}

static func f_clima(cl: Dictionary) -> float:
	var D := Datos.carga()
	return clampf(1 - .06 * fuera(cl.t, D.T_OK), .4, 1) * clampf(1 - .015 * fuera(cl.hr, D.HR_OK), .7, 1)

# € al día de los aparatos que trabajan (de día H_DIA del tiempo, de noche el resto; un termostato, la mitad de ese tiempo)
static func factura_sala(S: Dictionary) -> int:
	var D := Datos.carga()
	var d := clima_sala(S, false)
	var nc := clima_sala(S, true)
	if not d.n:
		return 0
	var kwh := 0.0
	for k in D.APARATOS:
		if d.uso.get(k) or nc.uso.get(k):
			kwh += D.APARATOS[k].w * D.H_24 * (D.H_DIA * d.uso.get(k, 0) + (1 - D.H_DIA) * nc.uso.get(k, 0)) * .5 / 1000
	return Datos.jsround(kwh * kwh_eur())

# riego automático en dos niveles: las garrafas (c.gar[j] litros por plaza, media cosecha; sin el valor, llena) y el goteo
# (c.dep litros, unas cinco cosechas con la carpa llena; sin el campo, lleno; con él, las garrafas no se usan)
static func goteo_l(S: Dictionary, ci: int) -> int:
	var D := Datos.carga()
	var C: Dictionary = D.CARPAS[S.carpas[ci].t]
	if C.has("dl"):   # las de KAIA (kc_def): su depósito, de 25 L por salida
		return int(C.dl)
	var cm: Array = C.cm
	return Datos.jsround(D.GOTEO_X * Datos.jsround(cm[0] * cm[2] / 1e4 * D.LITROS_M2))

static func garrafa_l(S: Dictionary, i: int) -> int:
	var D := Datos.carga()
	return Datos.jsround(D.GARRAFA_X * D.MACETAS.get(S.macetas[i], D.MACETAS.plastico7).l)

static func garrafa(S: Dictionary, i: int) -> float:
	var h: Dictionary = huecos(S)[i]
	var g: Array = S.carpas[h.c].get("gar", [])
	var cap := garrafa_l(S, i)
	return minf(cap, g[h.j] if h.j < g.size() and g[h.j] != null else cap)

# litros que quedan y que caben en las garrafas de la carpa
static func garrafas_carpa(S: Dictionary, ci: int) -> Array:
	var a := [0.0, 0]
	var hu := huecos(S)
	for i in hu.size():
		if hu[i].c == ci:
			a = [a[0] + garrafa(S, i), a[1] + garrafa_l(S, i)]
	return a

# la planta que baja del 50 % de agua vuelve al 100 % gastando la mitad de los litros de su maceta por cada 100 %
static func regar_goteo(S: Dictionary, p: Dictionary, i: int) -> void:
	var D := Datos.carga()
	var h: Dictionary = huecos(S)[i]
	var c: Dictionary = S.carpas[h.c]
	if not (c.get("goteo") or c.get("garrafas")) or p.get("dead") or p.water >= 50:
		return
	var l: float = D.MACETAS.get(S.macetas[i], D.MACETAS.plastico7).l * .5 * (100 - p.water) / 100
	var d: float = (c.dep if c.get("dep") != null else float(goteo_l(S, h.c))) if c.get("goteo") else garrafa(S, i)
	if d <= 0:
		return
	var q := 0.0
	if d >= l:
		p.water = 100
		q = Datos.jsround((d - l) * 100) / 100.0
	else:
		p.water += d / l * (100 - p.water)
	if c.get("goteo"):
		c.dep = q
	else:
		if c.get("gar") == null:
			c.gar = []
		if c.gar.size() <= h.j:
			c.gar.resize(h.j + 1)
		c.gar[h.j] = q

static func plant_stage(p: Dictionary) -> int:
	return 4 if p.prog >= 1 else (0 if p.prog < .12 else (1 if p.prog < .35 else (2 if p.prog < .65 else 3)))

static func stage_name(p: Dictionary) -> String:
	return I18n.K("Germinando") if p.prog < .12 else (I18n.K("Plántula") if p.prog < .35 else (I18n.K("Vegetativo") if p.prog < .65 else I18n.K("Floración")))

static func plant_step(S: Dictionary, p: Dictionary, h: float, f: Dictionary) -> void:
	if p.get("dead"):
		return
	var s = Datos.strain(S, p.sid)
	p.water = maxf(0, p.water - 3.5 * h * f.agua)
	if not p.pest and p.prog < 1 and azar() < .006 * h * (100 - s.r) / 40 * f.plaga * (Datos.carga().ABONO_BIO.plaga if sustrato_vivo(p) else 1.0):
		p.pest = true
	var g: float = h / (s.d * 24) * f.crec
	if p.water < 20:
		g *= .4
	if p.water <= 0:
		g = 0
	g *= 1 + abo_de(p.get("fo")).crec * fq(p)
	if float(p.get("fv", 0) if p.get("fv") != null else 0) > 0 and p.prog < .65:
		g *= 1 + abo_de(p.get("fvo")).veg * float(p.fv)
	var auto: bool = Datos.CAL and s.get("auto")
	if auto and f.get("ciclo") == "flor":   # 1.52: la auto florece por la edad; a 12/12 tiene menos luz y crece menos
		g *= float(Datos.carga().AUTO.rinde_1212)
	if ra_tiene(p, "enana"):   # ESTUDIO, tanda 2: la enana, más deprisa
		g *= 1 + float(Datos.carga().RAREZAS.r.enana.crec)
	if p.prog >= .65:   # MAESTRO [5]: el IV de floración
		g *= 1 + float(Datos.carga().IVS.flor) * iv_f(p.get("f"), 2)
		g *= 1 + fam(S, "flor")
	if p.prog < 1:
		if auto:
			p.prog = minf(1, p.prog + g)
		elif f.get("ciclo") == "veg" and p.prog < .65:   # madre: no pasa de vegetativo (si ya florece, sigue)
			g = maxf(0, minf(g, Datos.carga().VEG_TOPE - p.prog))
		elif f.get("ciclo") == "flor" and p.prog >= .35 and p.prog < .65:   # 12/12 en vegetativo: crece al doble y lo que se salta la acorta
			var e := minf(g, (.65 - p.prog) / 2)
			if not (Datos.CAL and p.get("rb")):   # la que rebrota (doble cosecha) vuelve en una carpa a 12/12: no se acorta otra vez
				p.corta = minf(1, float(p.get("corta", 0)) + e / .15)
			g += e
		p.prog = minf(1, p.prog + g)
	if p.water <= 0:
		p.health -= 4 * h
	if p.pest:
		p.health -= 2.5 * h
	if p.water > 30 and not p.pest:
		p.health += h
	var D := Datos.carga()
	if f.get("hr", 0) > D.HR_OK[1] and p.prog >= .65 and p.prog < 1:   # moho: humedad alta en floración (1.10)
		p.health -= h * (f.hr - D.HR_OK[1]) * D.MOHO * float(f.get("moho", 1.0)) * (1 - float(D.IVS.res) * iv_f(p.get("f"), 3)) * (1 - fam(S, "res")) * (1 - rev_bono(S, "moho"))   # MAESTRO [5]: resistencia a hongos; EL ESQUEJE: el defoliado y la limpieza
	p.health = clampf(p.health, 0, 100)
	if p.health <= 0:
		p.dead = true

static func plants_advance(S: Dictionary, minutos: int) -> void:
	for i in S.pots.size():
		if S.pots[i] != null:
			plant_step(S, S.pots[i], minutos / 60.0, factores(S, i))
			regar_goteo(S, S.pots[i], i)

# ---------- fenotipo: cada planta de semilla tira el suyo al plantar (THC, gramos y % índica) ----------
static func gauss() -> float:
	var u := 0.0
	var v := 0.0
	while u == 0:
		u = azar()
	while v == 0:
		v = azar()
	return sqrt(-2 * log(u)) * cos(2 * PI * v)

static func gen_de(S: Dictionary, sid: String) -> int:
	return int(S.get("gen", {}).get(sid, Datos.carga().GEN_ESTABLE))

static func tipo_gen(S: Dictionary, sid: String) -> String:
	var D := Datos.carga()
	var g := gen_de(S, sid)
	if g < D.GEN_ESTABLE:
		return "F%d" % g
	# descendencias: la línea fijada a conciencia (IBL, src/descend.gd) deja de variar de planta a planta (GENETICA.ibl).
	# Se lee aquí a mano, sin preload, porque descend.gd ya depende de este archivo
	if Datos.CAL and D.has("DESC") and D.GENETICA.has("ibl") and int(S.get("ibl", {}).get(sid, 0)) >= int(D.DESC.ibl.sel):   # i18n-no
		return "ibl"
	if D.STRAINS.has(sid):
		return D.STRAINS[sid].tipo
	return "estable"

static func roll_feno(S: Dictionary, sid: String) -> Dictionary:
	S.fenoN += 1
	var G: Dictionary = Datos.carga().GENETICA[tipo_gen(S, sid)]
	var m := func() -> float: return Datos.jsround(clampf(1 + G.sigma * gauss(), .6, 1.5) * 100) / 100.0
	var t: float = m.call()
	var y: float = m.call()
	var o := {"id": S.fenoN, "t": t, "y": y, "i": Datos.jsround(clampf(Datos.ind_de(S, sid) + G.si * gauss(), 0, 100))}
	if Datos.CAL:
		genes(S, sid, o)
	return o

# MAESTRO [5]: los 4 valores ocultos (IVS.n, de 1 a 31) de cada línea (S.iv[sid]) y de cada planta (f.iv, los de su línea ± IVS.var),
# y la rara (SHINY: 1 de cada 1/SHINY.p, f.sh = su color). Sin tirar del azar (hash del fenotipo): no cambia lo demás
static func iv_linea(S: Dictionary, sid: String) -> Array:
	if not S.has("iv"):
		S.iv = {}
	if not S.iv.has(sid):
		# (repaso 0.76, «5 · Genética»): con CAL, IVS.basec. IVS.base era [6, 18], media 12, por debajo del punto
		# neutro de iv_f (16): cualquier línea nueva nacía con menos cosecha y menos THC que su propia ficha, y solo
		# criándola volvía a lo normal. [10, 22] tiene media 16: la línea sale en su ficha y de ahí se mejora
		var IV: Dictionary = Datos.carga().IVS
		var B: Array = IV.basec if Datos.CAL and IV.has("basec") else IV.base
		var l := []
		for i in 4:
			l.append(int(B[0]) + Datos.hash_str("iv%d|%s" % [i, sid]) % (int(B[1]) - int(B[0]) + 1))
		S.iv[sid] = l
	return S.iv[sid]

static func genes(S: Dictionary, sid: String, f: Dictionary) -> void:
	var D := Datos.carga()
	var L := iv_linea(S, sid)
	var v := int(D.IVS.var)
	var iv := []
	for i in 4:
		iv.append(clampi(int(L[i]) + Datos.hash_str("ivp%d|%d|%s|%d" % [i, int(f.id), sid, int(S.day)]) % (2 * v + 1) - v, 1, 31))
	f.iv = iv
	if Datos.hash_str("sh|%d|%s|%d|%d" % [int(f.id), sid, int(S.day), int(S.get("min", 0))]) % 100000 < float(D.SHINY.p) * 100000:
		var cs: Array = D.SHINY.c.keys()
		f.sh = cs[Datos.hash_str("shc|%d" % int(f.id)) % cs.size()]
	rarezas_de(S, sid, f)

# ESTUDIO, tanda 2: las rarezas heredables (RAREZAS, tools/rarezas.py). Cada línea guarda las suyas con su nivel de fijación
# (S.ra[sid][k], de 1 a RAREZAS.fija); una planta saca cada una con la probabilidad de su nivel (RAREZAS.niv) y, sin tenerla su
# línea, 1 de cada 1/RAREZAS.p sale con una al azar. f.ra = [rasgos]. Por hash, como los IVs: no mueve el azar de lo demás
static func rarezas_de(S: Dictionary, sid: String, f: Dictionary) -> void:
	var D := Datos.carga()
	if not D.has("RAREZAS"):
		return
	var R: Dictionary = D.RAREZAS
	var L: Dictionary = S.get("ra", {}).get(sid, {})
	var o := []
	var nl := {}   # el nivel de su línea al nacer (0: le salió sola): sus semillas serán la generación siguiente (hereda_ra)
	for k in R.orden:
		# la tetraploide no se expresa a medias: la línea tratada en el laboratorio lo es entera, y por eso no cruza con una
		# normal (triploide). Las demás rarezas salen con la probabilidad de su nivel, que sube al fijarlas hasta la F4
		var seg: bool = k == "tetra"
		if L.has(k) and (seg or Datos.hash_str("ra|%s|%d|%s|%d" % [k, int(f.id), sid, int(S.day)]) % 100000 < float(R.niv[clampi(int(L[k]), 0, int(R.fija))]) * 100000):
			o.append(k)
			nl[k] = int(L[k])
	# la que sale sola, de entre las que pueden salir solas: la tetraploide no está (solo sale del laboratorio)
	var esp: Array = R.get("espontaneo", R.orden)
	if esp.size() and Datos.hash_str("ra0|%d|%s|%d" % [int(f.id), sid, int(S.day)]) % 100000 < float(R.p) * 100000:
		var k: String = esp[Datos.hash_str("rak|%d" % int(f.id)) % esp.size()]
		if not o.has(k):
			o.append(k)
			nl[k] = 0
	if o.size():
		f.ra = o
		f.ral = nl

static func ra_tiene(p, k: String) -> bool:
	return p is Dictionary and ra_f(p.get("f"), k)

static func ra_f(fe, k: String) -> bool:
	return Datos.CAL and fe is Dictionary and fe.get("ra") is Array and fe.ra.has(k)

# en las mesas de la nave y de KAIA, los clones son la planta: la enana rinde menos, la resinosa da más THC y el aroma va al lote
static func ra_g_mesa(fe, rb := false) -> float:
	var x := 1.0
	if ra_f(fe, "enana"):
		x *= 1 + float(Datos.carga().RAREZAS.r.enana.g)
	if ra_f(fe, "tetra"):
		x *= 1 + float(Datos.carga().RAREZAS.r.tetra.g)
	if rb:   # la segunda cosecha de la doble, en una mesa de la nave o de KAIA: su parte, como en casa (ra_g)
		x *= float(Datos.carga().RAREZAS.r.doble.g2)
	return x

static func ra_crec(fe) -> float:
	var x := 1.0
	if ra_f(fe, "enana"):
		x *= 1 + float(Datos.carga().RAREZAS.r.enana.crec)
	if ra_f(fe, "tetra"):   # la tetraploide va más despacio
		x *= 1 + float(Datos.carga().RAREZAS.r.tetra.crec)
	return x

static func ra_thc(fe) -> float:
	var x := 0.0
	if ra_f(fe, "resina"):
		x += float(Datos.carga().RAREZAS.r.resina.thc)
	if ra_f(fe, "tetra"):
		x += float(Datos.carga().RAREZAS.r.tetra.thc)
	return x

# el cruce de una tetraploide con una normal da triploide: no cuaja semilla (lo pidió el usuario con la tetraploidia). Dos
# tetraploides entre sí, sí: la línea sigue
static func tetra_linea(S: Dictionary, sid: String) -> bool:
	return Datos.CAL and S.get("ra") is Dictionary and int(S.ra.get(sid, {}).get("tetra", 0)) > 0

static func triploide(S: Dictionary, a: String, b: String) -> bool:
	if not Datos.CAL:
		return false
	return tetra_linea(S, a) != tetra_linea(S, b)

static func ra_ar(fe) -> float:
	return 1.0 if ra_f(fe, "aroma") else 0.0

# (repaso 0.76, «5 · Genética»): una línea feminizada (D.FEM, las de la tienda) solo da semillas si sale una flor
# hermafrodita (SEMILLA_HERMA, 12 %), así que sus rarezas se fijaban unas ocho veces más despacio que las de una
# regular. Un rasgo del fenotipo no se guarda con semillas, se guarda con esquejes de la madre: con CAL, la línea
# feminizada aprende la rareza al cosechar la planta, aunque no haya dejado semilla (los IV, que son cría de
# verdad, siguen pidiendo semillas: es el precio de la feminizada)
static func ra_sin_semilla(sid: String) -> bool:
	return Datos.CAL and sid in Datos.carga().FEM

# la línea aprende las rarezas de la planta de la que salen sus semillas, que son la generación siguiente a la suya: un nivel
# más que el que tenía su línea cuando nació (f.ral; 1 si le salió sola), hasta fijarlo. Sus hermanas, sus esquejes o la segunda
# cosecha de la doble son la misma generación: no suben más. Devuelve [[rasgo, nivel]…] con lo que ha cambiado
static func hereda_ra(S: Dictionary, sid: String, fe) -> Array:
	var ch := []
	if not Datos.CAL or not (fe is Dictionary) or not (fe.get("ra") is Array):
		return ch
	if not (S.get("ra") is Dictionary):
		S.ra = {}
	if not S.ra.has(sid):
		S.ra[sid] = {}
	var tope := int(Datos.carga().RAREZAS.fija)
	var nl: Dictionary = fe.get("ral", {}) if fe.get("ral") is Dictionary else {}
	for k in fe.ra:
		var a := int(S.ra[sid].get(k, 0))
		var n := mini(tope, int(nl.get(k, 0)) + 1)
		if n > a:
			S.ra[sid][k] = n
			ch.append([k, n])
	return ch

# estabilizar la línea (granja.gd) también es una generación: sus rarezas suben un nivel y, estable, quedan fijadas
static func estabiliza_ra(S: Dictionary, k: String, estable: bool) -> Array:
	var ch := []
	if not Datos.CAL or not (S.get("ra") is Dictionary) or not (S.ra.get(k) is Dictionary):
		return ch
	var tope := int(Datos.carga().RAREZAS.fija)
	for r in S.ra[k]:
		var n := tope if estable else mini(tope, int(S.ra[k][r]) + 1)
		if n > int(S.ra[k][r]):
			S.ra[k][r] = n
			ch.append([r, n])
	return ch

# el cruce se lleva las rarezas de las dos líneas, un nivel por debajo (al menos 1): hay que volver a fijarlas
static func cruza_ra(S: Dictionary, a: String, b: String, r: String) -> void:
	if not Datos.CAL or not (S.get("ra") is Dictionary):
		return
	var o: Dictionary = S.ra.get(r, {}).duplicate()
	for x in [a, b]:
		for k in S.ra.get(x, {}):
			o[k] = maxi(int(o.get(k, 0)), maxi(1, int(S.ra[x][k]) - 1))
	if o.size():
		S.ra[r] = o

# de -1 (IV 1) a 1 (IV 31); 0 sin IVs
static func iv_f(fe, i: int) -> float:
	if fe is Dictionary and fe.get("iv") is Array:
		return (float(fe.iv[i]) - 16.0) / 15.0
	return 0.0

# MAESTRO [5]: el bono de las familias completas de la CannaDex (FAMILIAS; S.cult = las variedades cosechadas): la suma de los
# de tipo b («g», «thc», «flor», «res»); 0 sin CAL o sin ninguna completa (×1: lo de antes no cambia)
static func fam(S: Dictionary, b: String) -> float:
	if not Datos.CAL or not (S.get("cult") is Dictionary) or S.cult.is_empty():
		return 0.0
	var t := 0.0
	var F: Dictionary = Datos.carga().FAMILIAS
	for k in F:
		if String(F[k].b) == b and fam_llena(S, k):
			t += float(F[k].v)
	return t

# EL ESQUEJE (revista.gd): lo que suman las técnicas aprendidas (S.rev.tec) de ese efecto, con su tope
static func rev_bono(S: Dictionary, e: String) -> float:
	if not Datos.CAL or not (S.get("rev") is Dictionary) or not (S.rev.get("tec") is Array) or S.rev.tec.is_empty():
		return 0.0
	var R = Datos.carga().get("REVISTA")
	if R == null:
		return 0.0
	var t := 0.0
	for tc in R.tec:
		if String(tc.e) == e and S.rev.tec.has(String(tc.k)):
			t += float(tc.v)
	return minf(t, float(R.tope.get(e, 1.0)))

static func fam_llena(S: Dictionary, k: String) -> bool:
	if not (S.get("cult") is Dictionary):
		return false
	for sid in Datos.carga().FAMILIAS[k].s:
		if not S.cult.has(sid):
			return false
	return true

# las semillas de una planta llevan lo mejor de ella a su línea; las de un cruce, lo mejor de las dos y un poco más (IVS.mejora)
static func hereda_iv(S: Dictionary, sid: String, iv: Array) -> void:
	var L := iv_linea(S, sid)
	for i in 4:
		L[i] = maxi(int(L[i]), int(iv[i]))

static func cruza_iv(S: Dictionary, a: String, b: String, r: String) -> void:
	var A := iv_linea(S, a)
	var B := iv_linea(S, b)
	var m := int(Datos.carga().IVS.mejora)
	var o := []
	for i in 4:
		o.append(mini(31, maxi(int(A[i]), int(B[i])) + Datos.hash_str("ivx%d|%s|%s" % [i, a, b]) % (m + 1)))
	if S.iv.has(r):
		for i in 4:
			o[i] = maxi(o[i], int(S.iv[r][i]))
	S.iv[r] = o

static func nueva_planta(S: Dictionary, sid: String) -> Dictionary:
	return {"sid": sid, "prog": 0.0, "water": 70.0, "health": 100.0, "fert": false, "pest": false, "f": roll_feno(S, sid)}

# ---------- cosecha ----------
static func clase_feno(f) -> String:
	if not f is Dictionary:
		return "normal"
	var D := Datos.carga()
	return "estrella" if f.t * f.y >= D.FENO_ESTRELLA else ("floja" if f.t * f.y <= D.FENO_FLOJO else "normal")

# ri de 00-nucleo: entero de a a b
static func ri(a: int, b: int) -> int:
	return a + int(floor(azar() * (b - a + 1)))

# harvest sin los diálogos: gramos y THC con el fenotipo; la estrella va a su lote (sid + "*"), con el THC medio ponderado (addBuds).
# Semillas: una línea sin fijar se poliniza entre ella (2-5); las regulares (no son de tienda), 1-3; las feminizadas (de tienda),
# solo si sale una hermafrodita (SEMILLA_HERMA), 1-3. Tira del azar en el mismo orden que el HTML
static func cosecha(S: Dictionary, i: int) -> Dictionary:
	var D := Datos.carga()
	var p: Dictionary = S.pots[i]
	var f := factores(S, i)
	var cl := clase_feno(p.get("f"))
	var g := gramos_planta(S, p, f)
	var thc := thc_cosecha(S, p, f)
	var cria: bool = gen_de(S, p.sid) < D.GEN_ESTABLE
	var fem: bool = p.sid in D.FEM
	var n := 0
	if cria:
		n = ri(2, 5)
	elif not fem or azar() < D.SEMILLA_HERMA:
		n = ri(1, 3)
	var k: String = p.sid + ("*" if cl == "estrella" else "") + ("!" if Datos.CAL and p.get("f") is Dictionary and p.f.get("sh") else "")
	if S.buds.has(k):   # como juntaLote (1.29): THC, curado y día por gramos
		var b: Dictionary = S.buds[k]
		var nn: float = b.g + g
		var c: float = float(b.get("cu", 0)) * b.g / nn
		b.thc = (b.thc * b.g + thc * g) / nn
		if c:
			b.cu = c
		else:
			b.erase("cu")
		b.dia = Datos.jsround((float(b.get("dia", S.day)) * b.g + float(S.day) * g) / nn)
		b.g = nn
		b.erase("cata")
		b.erase("ana")
	else:
		S.buds[k] = {"g": g, "thc": thc, "dia": S.day}
		if k.ends_with("!"):
			S.buds[k].sh = 1
	if n:
		S.seeds[p.sid] = int(S.seeds.get(p.sid, 0)) + n
		if Datos.CAL and p.get("f") is Dictionary and p.f.get("iv"):
			hereda_iv(S, p.sid, p.f.iv)
	if p.get("f") is Dictionary and p.f.get("id"):
		S.fenos[str(int(p.f.id))] = cl
	S.pots[i] = null
	return {"k": k, "g": g, "thc": thc, "n": n, "cl": cl, "cria": cria, "fem": fem}
static func gramos_planta(S: Dictionary, p: Dictionary, f: Dictionary) -> int:
	var s = Datos.strain(S, p.sid)
	var fe: Dictionary = p.f if p.get("f") is Dictionary else {"y": 1}
	return maxi(1, Datos.jsround(minf(f.cap, f.g * s.y / Datos.carga().Y_MEDIA * (.4 + .6 * p.health / 100) * (1 + abo_de(p.get("fo")).rend * fq(p)) * fe.y) * (1 - Datos.carga().CORTA_REND * float(p.get("corta", 0))) * (1 + float(Datos.carga().IVS.prod) * iv_f(fe, 1)) * (1 + fam(S, "g")) * (1 + rev_bono(S, "rend")) * ra_g(p)))

# ESTUDIO, tanda 2: la enana rinde menos y la segunda cosecha de la doble, su parte
static func ra_g(p: Dictionary) -> float:
	var x := 1.0
	if ra_tiene(p, "enana"):
		x *= 1 + float(Datos.carga().RAREZAS.r.enana.g)
	if Datos.CAL and p.get("rb"):
		x *= float(Datos.carga().RAREZAS.r.doble.g2)
	return x

# la destreza del gesto (GESTO_PULSO en trama.gd): lo que suma o resta hacerlo bien. 1 acierto, .5 sin pulsar, 0 fallo
const PULSO := [.96, 1.0, 1.08]

static func pulso_mult(n: float) -> float:
	return float(PULSO[0]) if n < .25 else (float(PULSO[2]) if n > .75 else float(PULSO[1]))

# el techo del THC de una cosecha, el mismo en casa, en la nave y en KAIA (antes solo lo miraba la casa, y una mesa de
# Jack Herer podía salir al 45 %)
const THC_TOPE := 35.0

static func thc_cosecha(S: Dictionary, p: Dictionary, f: Dictionary) -> float:
	var s = Datos.strain(S, p.sid)
	var fe: Dictionary = p.f if p.get("f") is Dictionary else {"t": 1}
	return minf(THC_TOPE, Datos.jsround((s.thc * fe.t * (.85 + .15 * p.health / 100) * (1 + float(Datos.carga().IVS.pot) * iv_f(fe, 0)) * (1 + fam(S, "thc")) * (1 + rev_bono(S, "thc")) + f.thc + abo_de(p.get("fo")).thc * fq(p) + (float(Datos.carga().RAREZAS.r.resina.thc) if ra_tiene(p, "resina") else 0.0)) * 10) / 10.0)

static func plantas_vivas(S: Dictionary, ci: int) -> bool:
	var H := huecos(S)
	for i in H.size():
		if H[i].c == ci and i < S.pots.size() and S.pots[i] != null and not S.pots[i].get("dead"):   # (como en JS, una plaza sin entrada en S.pots está vacía)
			return true
	return false

# el foco encendido (con CAL, por el temporizador): con plantas vivas y dentro de sus horas de luz, desde las 6:00: 18/6 hasta las
# 24:00 y 12/12 hasta las 18:00; en automático, 18/6 mientras ninguna florece y 12/12 en cuanto una pasa a floración. Sin CAL, como
# el HTML: encendido siempre que haya plantas vivas
const LUZ_DESDE := 6 * 60
static func foco_on(S: Dictionary, ci: int) -> bool:
	if not plantas_vivas(S, ci):
		return false
	if not Datos.CAL:
		return true
	return posmod(int(S.min) - LUZ_DESDE, 24 * 60) < horas_luz(S, ci) * 60

static func horas_luz(S: Dictionary, ci: int) -> int:
	var k := ciclo_de(S.carpas[ci])
	if k == "auto":
		var H := huecos(S)
		for i in H.size():
			if H[i].c == ci and i < S.pots.size() and S.pots[i] != null and not S.pots[i].get("dead") and plant_stage(S.pots[i]) >= 3:
				return 12
		return 18
	return 12 if k == "flor" else 18

# € de luz al día de la carpa ci con plantas (foco H_LUZ horas; extras, día y noche)
# 0.77: con CAL, la tarifa de potencia: lo que se tiene enchufado a la vez por encima de POTENCIA.gratis se paga al día, aunque
# no esté encendido, así que poner un LED de 720 W donde cabe uno de 400 cuesta dinero todos los días
static func kwh_eur() -> float:
	return float(Datos.carga().KWH)

static func potencia_w(S: Dictionary) -> int:
	var D := Datos.carga()
	var w := 0.0
	for c in S.carpas:
		if c:
			w += float(D.FOCOS[c.foco].w)
			for k in D.EXTRAS:
				if c.get(k):
					w += float(D.EXTRAS[k].w)
	for k in D.APARATOS:
		if S.get("sala") is Dictionary and S.sala.get(k):
			w += float(D.APARATOS[k].w)
	if S.get("bandejas") is Array and S.bandejas.size():
		w += float(D.CARRO.w)
	return int(w)

static func factura_potencia(S: Dictionary) -> int:
	var D := Datos.carga()
	if not Datos.CAL or not D.has("POTENCIA"):
		return 0
	var P: Dictionary = D.POTENCIA
	var sobra: float = maxf(0, potencia_w(S) - float(P.gratis))
	return Datos.jsround(ceilf(sobra / float(P.paso)) * float(P.eur))

static func luz_carpa(S: Dictionary, ci: int) -> int:
	var D := Datos.carga()
	var c: Dictionary = S.carpas[ci]
	var x := 0.0
	for k in D.EXTRAS:
		if c.get(k):
			x += D.EXTRAS[k].w
	return Datos.jsround((D.FOCOS[c.foco].w * D.CICLOS[ciclo_de(c)].h + x * D.H_24) / 1000 * kwh_eur())

# lo que se duerme en la cama (bedAction): 0, hasta las 7 (si ya son las 7, un día entero); 1, siesta de 3 h
static func minutos_cama(S: Dictionary, c: int) -> int:
	if c == 1:
		return 180
	var m := (7 * 60 - int(S.min) + 1440) % 1440
	return m if m else 1440

# el tiempo: de 60 en 60 min, como advanceTime; al pasar de las 24 h, un día nuevo con su factura de la luz
static func avanza(S: Dictionary, minutos: int) -> int:
	var luz := 0
	while minutos > 0:
		var st := mini(60, minutos)
		minutos -= st
		S.min += st
		plants_advance(S, st)
		if S.min >= 1440:
			S.min -= 1440
			S.day += 1
			var e := 0
			for ci in S.carpas.size():
				if S.carpas[ci] and plantas_vivas(S, ci):
					e += luz_carpa(S, ci)
			e += factura_sala(S) + factura_potencia(S)   # 0.77: la tarifa de potencia, todos los días
			var b: float = minf(float(S.get("banco", 0)), e)   # 1.35: domiciliada, de la cuenta y, si no llega, del efectivo
			if b > 0:
				S.banco -= b
			var nm := maxf(0.0, float(S.money) - (e - b))   # E12 (fase 3): sin perder los céntimos (entero si lo es, como antes)
			S.money = int(nm) if nm == floorf(nm) else nm
			luz += e
	return luz
