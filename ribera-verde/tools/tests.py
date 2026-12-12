#!/usr/bin/env python3
"""Todas las suites de godot/tests, con veredicto propio.

  G=/ruta/godot tools/tests.sh [salida] [suite...]
  PY=/ruta/python3   intérprete de las dos comprobaciones de Python; sin PY, el que lanza la batería,
                     con -I o -P según haga falta para ver Pillow (png_opt lo necesita)
  TOPE=900           segundos por suite
  PARALELO=4         filas a la vez (por defecto, los núcleos de la máquina); cada suite corre entera
                     y sus filas seguidas, que capui-es y capui-en comparten la partida de user://
  EXIGIR_TODO=1      cuenta como rojo las que se saltan por no haber Xvfb

Cada suite deja su log entero en <salida>/<suite>.log. La tabla final dice estado, suite, segundos y
la línea con la que la suite cierra, y el código de salida es 1 si alguna falla, se agota su tope, no
imprime esa línea o su log trae un ERROR: que no sea el ruido conocido al cerrar (RUIDO); un ERROR:
callado era un verde falso como el de ciclo y extracciones, que no guardaban ni un PNG. Tampoco pasa si
da menos comprobaciones que el mínimo de su fila (MINIMO, medido en la corrida del 2026-12-08): así una
suite que da 0 comprobaciones sale en rojo en vez de verde. ftue y ciclo, que no cuentan comprobaciones
en su veredicto, van por sus líneas «OK» y por sus capturas (MINIMO_OK, MINIMO_PNG). Antes de lanzar
cada fila se crea la carpeta que pide con --salida/--pintar. Con Xvfb van solo las XVFB: con --headless
se quedan esperando el primer fotograma dibujado y no cierran nunca; sin xvfb-run se saltan con SKIP.
En una máquina sin root, tools/xvfb-local.sh deja un xvfb-run con su Xvfb y su Mesa en un prefijo del
usuario (y lo repite tras un reinicio): sh tools/xvfb-local.sh python3 -I tools/tests.py <salida>.
"""
import os
import re
import shutil
import signal
import subprocess
import sys
import threading
import time
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent
GODOT = RAIZ / "godot"
G = os.environ.get("G", "/home/user/godot-bin/Godot_v4.7-stable_linux.x86_64")
TOPE = int(os.environ.get("TOPE", "900"))
# Filas a la vez. Las suites se reparten por tandas de PARALELO y cada tanda espera a la anterior, así el
# orden de la tabla es el de siempre. Una tanda son suites enteras: las dos filas de capturas_ui van
# seguidas porque escriben la misma partida de user://. PARALELO=1 es la corrida de una en una.
PARALELO = max(1, int(os.environ.get("PARALELO") or (os.cpu_count() or 1)))
EXIGIR = os.environ.get("EXIGIR_TODO") == "1"
GRAFICA = ["--rendering-driver", "opengl3", "--audio-driver", "Dummy"]
SIN_PANTALLA = ["--headless", "--audio-driver", "Dummy"]
ANCHO = 26   # de la columna de la suite

# Las 15 que no acaban con --headless (2026-12-07, una a una con tope de 100 s). Las otras 6 que antes
# iban con Xvfb —pixel, prueba, capas, mandos_geo, raton y ftue— dan su veredicto sin pantalla.
XVFB = ("capturas capturas_clubs capturas_ui ciclo dialogo_lineas extracciones luz_carpa lluvia_lote negro_render "
        "obj_cache pantallas perf retratos revista_vista suelo_cache titulo_ui").split()
# la línea final no siempre empieza por el nombre de la suite
ETIQUETA = {"prueba": "C1", "pantallas": "C2 pantallas"}
# los fallos van tras «fallos», «diferencias» o «cortes»; y las suites que salen con 0 también cuentan
CUENTA = re.compile(r"[ ,:](\d+) (fallos|diferencias|cortes)")
# Lo que no dice nada de la suite, medido en la corrida de 154 filas: 142 «ObjectDB instances were leaked
# at exit» y 7 de cada tipo de RID allocations, 90 «resources still in use at exit» y 365 «Unable to load
# fontconfig» (esta VM no lo trae y Godot se queda sin fuentes del sistema). Cualquier otro «ERROR:» es
# rojo, aunque la suite se dé por buena: así salían ciclo y extracciones sin guardar ni un PNG.
RUIDO = ("were leaked at exit", "still in use at exit", "Unable to load fontconfig")
ERROR = re.compile(r"^.*?\b(?:SCRIPT |USER |USER SCRIPT )?ERROR: ", re.M)
# El mínimo de comprobaciones por fila, medido en la corrida entera del 2026-12-08 (/tmp/todo1: 138 filas
# sin pantalla y 16 con Xvfb, todas en verde). Por debajo de su mínimo la fila es roja aunque no tenga
# fallos y no imprima ningún ERROR:: una suite que da 0 comprobaciones ya no pasa por verde. economia («en
# verde») y los dos de Python (png_opt y virtuales, que no se corren en las tandas) no dan esa cifra: no
# tienen tope. ftue y ciclo van aparte, por lo que sí dejan (MINIMO_OK y MINIMO_PNG, más abajo).
MINIMO = {
    "abono_fase": 17, "acceso": 111, "acto2": 31, "acto3": 44, "aparc_bilbao": 85, "arboles_edificios": 27,
    "atrezo": 54, "autoguardado": 17, "autos": 76, "bajo": 45, "bajo_pro": 24, "banco_tia": 104, "bilbao": 426, "billar8": 129,
    "billar8_ia": 69, "billar8_tiro": 23, "bodega": 12, "bugs": 29, "calendario": 56, "camarote": 70,
    "campo": 53, "cannadex": 56, "capas": 48184, "carpas_casa": 88, "carreteras": 381, "carro": 24, "caza": 38,
    "cepas": 68, "clima_vista": 23, "clubes_acceso": 146, "clubs": 81, "colocon": 16, "combate_colocon": 16, "combate_lado": 78,
    "combate_r": 458, "compra": 26, "concesionario": 95, "conexiones": 153, "copa_ot": 39, "copa_texto": 18,
    "copia": 9, "copia_comp": 20, "cortes": 33, "descendencia": 57, "despacho": 78, "detalle": 84,
    "escala": 103, "escaleras": 30, "escena_delroy": 9, "escena_embargo": 14, "escena_molina": 15,
    "escena_placa": 17, "escena_redada": 12, "escena_robo": 13, "estados": 47, "estanterias": 260,
    "extr_venta": 27, "familias": 282, "fuentes": 39, "garaje": 77, "generos": 419, "genetica": 34,
    "gestion": 56, "hilo": 31, "hojas": 236, "huerta": 192, "huerta_amp": 804, "huerta_mej": 107,
    "huerta_reveg": 52, "huerta_sitios": 340, "iconos": 143, "interiores_bilbao": 853, "kaia": 43,
    "kaia_cult": 342, "kaia_orden": 5, "kaia_vista": 272, "licencias": 27, "madres_vista": 19,
    "mandos_geo": 242, "manicura": 11, "maxima": 46, "metro": 265, "migracion": 32, "movil": 32, "muelle": 96,
    "nave": 32, "nave_puerta": 28, "nave_salas": 31, "negocios": 350, "nevera": 23, "obras": 56, "ocio": 67,
    "orden_sala": 40, "paleta": 55, "patrones": 50, "pelo": 4929, "pendientes": 32, "personaje": 24,
    "pixel": 180, "plantacion": 95, "play": 48, "prueba": 8712, "pueblos": 348, "puertas_alto": 67,
    "puertas_libres": 63, "puertas_rejilla": 69, "pulso": 56, "rarezas": 55, "rastro": 24, "raton": 12,
    "recados": 94, "reloj": 17, "repaso": 87, "repaso_eco_gen": 61, "retencion": 45, "revista": 169,
    "ruta_tia": 44, "rutinas": 622, "sala_fria": 55, "saltar": 25, "setas_sitio": 23, "setas_vista": 26,
    "solapes": 74, "sotano": 167, "suelo_negro": 91, "tallo_vista": 22, "tapa_mapas": 189091, "tetra": 38,
    "texturas": 19, "tiempo": 46, "tienda": 47, "tierra": 29, "translucido": 18, "vallas": 1111,
    "vehiculos": 163, "viaje": 151, "vida": 286, "volante": 31, "capturas": 9, "capui-en": 12, "capui-es": 12,
    "dialogo_lineas": 630, "extracciones": 55, "lluvia_lote": 45, "luz_carpa": 213, "negro_render": 27,
    "obj_cache": 184, "pantallas": 62, "perf": 8, "retratos": 488, "revista_vista": 651, "suelo_cache": 364,
    "titulo_ui": 4, "titulo_ui-540": 4, "titulo_ui-1080": 4, "titulo_ui-4k": 4,
}
# El recuento de la línea final: el primer número con lo que cuenta. «fallos», «diferencias», «cortes» y
# «s» (segundos, ftue) no son comprobaciones.
CIFRA = re.compile(r"^[^:]+: (\d+) ([A-Za-zÁÉÍÓÚáéíóúñ]+)")
SIN_CIFRA = ("fallos", "diferencias", "cortes", "s")
# Las filas que no dicen cuántas comprobaciones hacen en su línea final: ftue («68 s · 0 fallos», los s son
# de una persona) y ciclo («0 fallos»). Su tope va por las líneas «OK     …» del log (138 en ciclo y 14 en
# ftue, iguales en las tres corridas) y, ciclo además, por sus capturas: su verde falso era pasar los
# checks sin escribir ni un PNG (0 de 23).
MINIMO_OK = {"ciclo": 138, "ftue": 14}
MINIMO_PNG = {"ciclo": 23}


SONDA = ("from PIL import Image; import io; b = io.BytesIO(); "
         "Image.new('RGBA', (2, 2)).save(b, 'PNG'); Image.open(io.BytesIO(b.getvalue())).load()")


def ve_pillow(py):
    """Si ese intérprete sirve para png_opt: importa PIL y hace su ida y vuelta en PNG.

    `import PIL` pasa también con una instalación a medias o sin PNG; esto es el open/save/load que
    usa png-opt.py.
    """
    return subprocess.run([*py, "-c", SONDA], capture_output=True).returncode == 0


def interprete_py():
    """Con qué corre png_opt (y virtuales), y si sirve para Pillow: (comando, hay_pil).

    PY, si está, manda. Si no, el mismo intérprete que lanza la batería (el python3 de tools/tests.sh,
    o el del venv si está activado), con lo más aislado que vea Pillow: -I y, si el sistema no lo
    tiene instalado, -P (quita el directorio del script del sys.path, pero deja ver el site-packages
    del usuario, donde suele estar). Sin Pillow de ninguna forma, se queda en -I y el aviso lo dice.
    """
    if os.environ.get("PY"):
        py = [os.environ["PY"], "-I"]
        return py, ve_pillow(py)
    for modo in ("-I", "-P"):
        if ve_pillow([sys.executable, modo]):
            return [sys.executable, modo], True
    return [sys.executable, "-I"], False


def crea_salidas(args):
    """La carpeta que la suite pide con --salida o --pintar, antes de lanzarla.

    Las suites no la crean (ciclo y extracciones acababan con «ERROR: Can't save PNG at path» y cero
    PNG, y aún así en verde); perf.md es un archivo y se queda como está.
    """
    for clave in ("--salida", "--pintar"):
        if clave in args:
            p = Path(args[args.index(clave) + 1])
            if not p.suffix:
                p.mkdir(parents=True, exist_ok=True)


def errores(texto):
    """Las líneas con ERROR: del log que no son el ruido de la salida, sin repetir."""
    vistos = []
    for m in ERROR.finditer(texto):
        fin = texto.find("\n", m.start())
        linea = texto[m.start():fin if fin >= 0 else len(texto)].strip()
        if not any(r in linea for r in RUIDO) and linea not in vistos:
            vistos.append(linea)
    return vistos


def corridas(t, salida):
    """Las filas de una suite: [(nombre, argumentos que van tras el --script)]."""
    if t == "capturas_ui":   # en los dos idiomas, a la resolución que mira el maquetado
        return [(f"capui-{L}", ["--resolution", "2400x1080", "--", "--salida", str(salida / f"capui-{L}"),
                                "--idioma", L, "--dpi", "420"]) for L in ("es", "en")]
    if t == "titulo_ui":   # 1.61.1 (lo pidió el usuario): el menú del título cabe de 960×540 a 4K
        return [(f"titulo_ui-{n}", ["--resolution", r, "--", "--salida", str(salida / f"titulo_ui-{n}")])
                for n, r in (("540", "960x540"), ("1080", "2340x1080"), ("4k", "3840x2160"))]
    args = {
        "extracciones": ["--", "--sin-arranque", "--salida", str(salida / "ex")],
        "pantallas": ["--", "--sin-arranque", "--pintar", str(salida / "pp")],
        "ciclo": ["--fixed-fps", "60", "--", "--salida", str(salida / "ciclo")],
        "capturas": ["--", "--sin-arranque", "--salida", str(salida / "capturas")],
        "capturas_clubs": ["--", "--sin-arranque", "--pintar", str(salida / "capturas_clubs")],
        # (1560x720, no 2400x1080: con aquella ventana la escala de la interfaz sube y el cuadro se queda corto
        # en dos píxeles por página, 435 fallos de «se corta»)
        "dialogo_lineas": ["--resolution", "1560x720"],
        # la ventana de su cabecera: su alto manda la escala de la interfaz (us) y con otra el cuadro da 2 u
        # menos de los que pide la ficha del retrato
        "retratos": ["--resolution", "1560x720", "--", "--sin-arranque"],
        "perf": ["--", "--sin-arranque", "--salida", str(salida / "perf.md")],
        "ftue": ["--fixed-fps", "60"],
    }.get(t)
    if args is None and t in ("luz_carpa", "suelo_cache", "lluvia_lote", "obj_cache", "negro_render",
                              "mandos_geo", "raton"):
        args = ["--", "--sin-arranque"]
    return [(t, args or [])]


def salida_de(args):
    """La carpeta que la fila pide con --salida, si la pide (perf la pide como archivo: no cuenta)."""
    if "--salida" in args:
        p = Path(args[args.index("--salida") + 1])
        return p if not p.suffix else None
    return None


def merma(nombre, ver, texto, carpeta, desde):
    """Lo que le falta a la fila para llegar a su tope: "" si lo cumple.

    Tres medidas, las que deja cada fila: el recuento de su línea final (MINIMO), sus líneas «OK»
    (MINIMO_OK) y los PNG que acaba de escribir en su carpeta de --salida (MINIMO_PNG, con la fecha para
    no contar los de una corrida de antes). Por debajo de cualquiera, rojo. «Muchas menos» no se adivina:
    es el mínimo medido.
    """
    faltas = []
    minimo = MINIMO.get(nombre)
    if minimo is not None:
        cifra = CIFRA.match(ver)
        n = int(cifra.group(1)) if cifra and cifra.group(2) not in SIN_CIFRA else None
        if n is None:
            faltas.append(f"sin cifra de comprobaciones (mínimo {minimo})")
        elif n < minimo:
            faltas.append(f"mínimo {minimo} comprobaciones y dio {n}")
    if nombre in MINIMO_OK:
        hechas = sum(1 for l in texto.splitlines() if l.startswith("OK     "))
        if hechas < MINIMO_OK[nombre]:
            faltas.append(f"mínimo {MINIMO_OK[nombre]} comprobaciones OK y dio {hechas}")
    if nombre in MINIMO_PNG:
        pngs = [p for p in Path(carpeta).glob("*.png") if p.stat().st_mtime >= desde] if carpeta else []
        if len(pngs) < MINIMO_PNG[nombre]:
            faltas.append(f"mínimo {MINIMO_PNG[nombre]} PNG y escribió {len(pngs)}")
    return "; ".join(faltas)


def corre(salida, t, nombre, args, grafica, ranura=0):
    """Corre una fila: (estado, segundos, su línea final, el log entero, sus ERROR:, su merma).

    Con pantalla, cada ranura de la tanda pide su número de display (xvfb-run -a -n 130, 140…) para que
    dos filas a la vez no se cojan el mismo X y una mate el servidor de la otra, que era el fallo de
    ciclo, obj_cache, perf y suelo_cache con «X connection to :90 broken».
    """
    crea_salidas(args)
    log = salida / f"{nombre}.log"
    cmd = [G, "--path", ".", *(GRAFICA if grafica else SIN_PANTALLA),
           "--script", f"res://tests/{t}.gd", *args]
    if grafica:
        an, al = 2600, 1700   # la pantalla de Xvfb, al menos la ventana que pide la fila (titulo_ui va a 4K)
        if "--resolution" in args:
            w, h = args[args.index("--resolution") + 1].lower().split("x")
            an, al = max(an, int(w) + 40), max(al, int(h) + 40)
        cmd = ["xvfb-run", "-a", "-n", str(130 + 10 * ranura),
               "-s", f"-screen 0 {an}x{al}x24", *cmd]
    t0 = time.monotonic()
    desde = time.time()   # los PNG con esta fecha son los de esta corrida
    with open(log, "w") as f:
        p = subprocess.Popen(cmd, cwd=GODOT, stdout=f, stderr=subprocess.STDOUT, text=True,
                             start_new_session=True)
        try:
            rc = p.wait(TOPE)
        except subprocess.TimeoutExpired:
            os.killpg(p.pid, signal.SIGTERM)
            try:
                p.wait(5)
            except subprocess.TimeoutExpired:
                os.killpg(p.pid, signal.SIGKILL)
                p.wait()
            rc = 124
    segs = round(time.monotonic() - t0)
    texto = log.read_text(errors="replace")
    etq = ETIQUETA.get(t, t)
    ver = [l for l in texto.splitlines() if l.startswith(etq + ": ")]
    ver = ver[-1] if ver else ""
    fallos = CUENTA.search(ver)
    erres = errores(texto)
    nota = merma(nombre, ver, texto, salida_de(args), desde)
    if rc == 124:
        estado = "TIMEOUT"
    elif not ver:
        estado = "SIN VEREDICTO"
    elif rc != 0 or (fallos and int(fallos.group(1))) or erres or nota:
        estado = "FALLO"
    else:
        estado = "OK"
    return estado, segs, ver, texto, erres, nota


def fila(f, ancho=ANCHO):
    return f"{f[0]:<6} {f[1]:<{ancho}} {f[2]:>5}s  {f[3] or '—'}"


def main():
    salida = Path(sys.argv[1]) if len(sys.argv) > 1 else Path("/tmp/lh-tests")
    solo = set(sys.argv[2:])
    if not os.access(G, os.X_OK):
        sys.exit(f"no está el binario de Godot: {G} (pasa G=/ruta/Godot_v4.7-stable_linux.x86_64)")
    salida.mkdir(parents=True, exist_ok=True)
    suites = sorted(p.stem for p in (GODOT / "tests").glob("*.gd"))
    hay_x = shutil.which("xvfb-run") is not None
    ini = time.monotonic()
    cerrojo = threading.Lock()

    # Un trabajo por suite (sus filas, seguidas y en orden) y las suites de PARALELO en PARALELO. Cada
    # fila escribe su propio log y su propia carpeta de salida, así que no se pisan; el resultado va a su
    # hueco de la lista y la tabla y el resumen salen en el orden de siempre.
    trabajos = [(t, t in XVFB, corridas(t, salida)) for t in suites if not solo or t in solo]
    huecos, n = [], 0
    for _, _, cocina in trabajos:
        huecos.append(list(range(n, n + len(cocina))))
        n += len(cocina)
    hechas = [None] * n
    rojo = 0

    def anota(i, estado, nombre, segs, ver, pesa=None):
        nonlocal rojo
        hechas[i] = (estado, nombre, segs, ver)
        if (estado != "OK") if pesa is None else pesa:
            rojo += 1
        print(fila(hechas[i]), flush=True)

    def corre_fila(t, grafica, nombre, args, i, ranura):
        """Una fila, con el cerrojo solo para apuntarla y para escribir la consola."""
        if grafica and not hay_x:
            with cerrojo:
                print(f"SKIP   {nombre} · pide pantalla y no hay xvfb-run", flush=True)
                anota(i, "SKIP", nombre, 0, "sin xvfb-run", pesa=EXIGIR)
            return
        if t == "pantallas":
            (salida / "pp").mkdir(exist_ok=True)
            for png in (RAIZ / "tools/ref/pantallas").glob("ref-p-*.png"):
                shutil.copy(png, salida / "pp")
        estado, segs, ver, texto, erres, nota = corre(salida, t, nombre, args, grafica, ranura)
        with cerrojo:
            if estado != "OK":
                avisos = ([nota] if nota else erres) or [
                    l for l in texto.splitlines() if l.startswith(("FALLO", "SCRIPT ERROR", "Parse Error"))]
                for l in (avisos[:3] or [l for l in texto.splitlines() if l.strip()][-2:]):
                    print("       " + l, flush=True)
            anota(i, estado, nombre, segs, ver)

    def corre_trabajo(t, grafica, cocina, idxs, ranura):
        for (nombre, args), i in zip(cocina, idxs):
            corre_fila(t, grafica, nombre, args, i, ranura)

    tandas = (len(trabajos) + PARALELO - 1) // PARALELO
    for k in range(0, len(trabajos), PARALELO):
        tanda = trabajos[k:k + PARALELO]
        print(f"[tanda {k // PARALELO + 1} de {tandas}] " + ", ".join(t for t, _, _ in tanda), flush=True)
        hilos = [threading.Thread(target=corre_trabajo, args=(t, g, c, huecos[k + j], j), daemon=True)
                 for j, (t, g, c) in enumerate(tanda)]
        for h in hilos:
            h.start()
        for h in hilos:
            h.join()

    py, hay_pil = interprete_py()
    print(f"python de png_opt y virtuales: {' '.join(py)}{'' if hay_pil else ' · sin Pillow'}", flush=True)
    extra = []
    for nombre, script, args in (("png_opt", "tools/png-opt.py", ["--check", "godot/arte"]),
                                 ("virtuales", "tools/virtuales.py", ["--check"])):
        if solo and nombre not in solo:
            continue
        t0 = time.monotonic()
        p = subprocess.run([*py, script, *args], cwd=RAIZ, capture_output=True, text=True)
        (salida / f"{nombre}.log").write_text(p.stdout + p.stderr)
        lineas = (p.stdout + p.stderr).strip().splitlines()
        extra.append(("OK" if p.returncode == 0 else "FALLO", nombre, round(time.monotonic() - t0),
                      lineas[-1] if lineas else ""))
        if extra[-1][0] != "OK":
            rojo += 1
        print(fila(extra[-1]), flush=True)
    filas = hechas + extra

    if solo and not filas:
        print(f"no ha casado ninguna suite con «{' '.join(sorted(solo))}»")
        return 1
    ancho = max([ANCHO] + [len(f[1]) for f in filas])
    cuenta = {k: sum(1 for f in filas if f[0] == k) for k in ("OK", "FALLO", "TIMEOUT", "SIN VEREDICTO", "SKIP")}
    print(f"\n== RESUMEN · {round(time.monotonic() - ini)} s · logs en {salida}")
    for f in filas:
        print(fila(f, ancho))
    print("-" * 68)
    print(f"OK {cuenta['OK']} · fallos {cuenta['FALLO'] + cuenta['TIMEOUT'] + cuenta['SIN VEREDICTO']}"
          f" · saltadas {cuenta['SKIP']} · filas {len(filas)} ({len(suites)} suites;"
          f" capturas_ui va en es y en, más png_opt y virtuales)")
    if cuenta["SKIP"]:
        que = "ejecución" if cuenta["SKIP"] == 1 else "ejecuciones"
        print(f"sin correr (no hay xvfb-run): {cuenta['SKIP']} {que} — instala Xvfb para cubrirlas")
    print("BATERÍA EN VERDE" if rojo == 0 else f"BATERÍA EN ROJO ({rojo})")
    return 0 if rojo == 0 else 1


if __name__ == "__main__":
    sys.exit(main())
