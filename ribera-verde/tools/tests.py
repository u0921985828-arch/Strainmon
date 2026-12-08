#!/usr/bin/env python3
"""Todas las suites de godot/tests, con veredicto propio.

  G=/ruta/godot tools/tests.sh [salida] [suite...]
  PY=/ruta/python3   intérprete de las dos comprobaciones de Python; sin PY, el que lanza la batería,
                     con -I o -P según haga falta para ver Pillow (png_opt lo necesita)
  TOPE=900           segundos por suite
  EXIGIR_TODO=1      cuenta como rojo las que se saltan por no haber Xvfb

Cada suite deja su log entero en <salida>/<suite>.log. La tabla final dice estado, suite, segundos y
la línea con la que la suite cierra, y el código de salida es 1 si alguna falla, se agota su tope, no
imprime esa línea o su log trae un ERROR: que no sea el ruido conocido al cerrar (RUIDO); un ERROR:
callado era un verde falso como el de ciclo y extracciones, que no guardaban ni un PNG. Antes de lanzar
cada fila se crea la carpeta que pide con --salida/--pintar. Con Xvfb van solo las XVFB: con --headless
se quedan esperando el primer fotograma dibujado y no cierran nunca; sin xvfb-run se saltan con SKIP.
"""
import os
import re
import shutil
import signal
import subprocess
import sys
import time
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent
GODOT = RAIZ / "godot"
G = os.environ.get("G", "/home/user/godot-bin/Godot_v4.7-stable_linux.x86_64")
TOPE = int(os.environ.get("TOPE", "900"))
EXIGIR = os.environ.get("EXIGIR_TODO") == "1"
GRAFICA = ["--rendering-driver", "opengl3", "--audio-driver", "Dummy"]
SIN_PANTALLA = ["--headless", "--audio-driver", "Dummy"]
ANCHO = 26   # de la columna de la suite

# Las 15 que no acaban con --headless (2026-12-07, una a una con tope de 100 s). Las otras 6 que antes
# iban con Xvfb —pixel, prueba, capas, mandos_geo, raton y ftue— dan su veredicto sin pantalla.
XVFB = ("capturas capturas_ui ciclo dialogo_lineas extracciones luz_carpa lluvia_lote negro_render "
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
    args = {
        "extracciones": ["--", "--sin-arranque", "--salida", str(salida / "ex")],
        "pantallas": ["--", "--sin-arranque", "--pintar", str(salida / "pp")],
        "ciclo": ["--fixed-fps", "60", "--", "--salida", str(salida / "ciclo")],
        "capturas": ["--", "--sin-arranque", "--salida", str(salida / "capturas")],
        "dialogo_lineas": ["--resolution", "2400x1080"],
        "perf": ["--", "--sin-arranque", "--salida", str(salida / "perf.md")],
        "ftue": ["--fixed-fps", "60"],
    }.get(t)
    if args is None and t in ("luz_carpa", "suelo_cache", "lluvia_lote", "obj_cache", "negro_render",
                              "retratos", "mandos_geo", "raton"):
        args = ["--", "--sin-arranque"]
    return [(t, args or [])]


def corre(salida, t, nombre, args, grafica):
    """Corre una fila. Devuelve (estado, segundos, su línea final, el log entero, sus ERROR:)."""
    crea_salidas(args)
    log = salida / f"{nombre}.log"
    cmd = [G, "--path", ".", *(GRAFICA if grafica else SIN_PANTALLA),
           "--script", f"res://tests/{t}.gd", *args]
    if grafica:
        cmd = ["xvfb-run", "-a", "-s", "-screen 0 2600x1700x24", *cmd]
    t0 = time.monotonic()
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
    if rc == 124:
        estado = "TIMEOUT"
    elif not ver:
        estado = "SIN VEREDICTO"
    elif rc != 0 or (fallos and int(fallos.group(1))) or erres:
        estado = "FALLO"
    else:
        estado = "OK"
    return estado, segs, ver, texto, erres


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
    filas, rojo, ini = [], 0, time.monotonic()

    def anota(estado, nombre, segs, ver, pesa=None):
        nonlocal rojo
        filas.append((estado, nombre, segs, ver))
        if (estado != "OK") if pesa is None else pesa:
            rojo += 1
        print(fila(filas[-1]), flush=True)

    for t in suites:
        if solo and t not in solo:
            continue
        grafica = t in XVFB
        for nombre, args in corridas(t, salida):
            if grafica and not hay_x:
                print(f"SKIP   {nombre} · pide pantalla y no hay xvfb-run")
                anota("SKIP", nombre, 0, "sin xvfb-run", pesa=EXIGIR)
                continue
            if t == "pantallas":
                (salida / "pp").mkdir(exist_ok=True)
                for png in (RAIZ / "tools/ref/pantallas").glob("html-p-*.png"):
                    shutil.copy(png, salida / "pp")
            estado, segs, ver, texto, erres = corre(salida, t, nombre, args, grafica)
            if estado != "OK":
                avisos = erres or [l for l in texto.splitlines() if l.startswith(("FALLO", "SCRIPT ERROR", "Parse Error"))]
                for l in (avisos[:3] or [l for l in texto.splitlines() if l.strip()][-2:]):
                    print("       " + l)
            anota(estado, nombre, segs, ver)

    py, hay_pil = interprete_py()
    print(f"python de png_opt y virtuales: {' '.join(py)}{'' if hay_pil else ' · sin Pillow'}", flush=True)
    for nombre, script, args in (("png_opt", "tools/png-opt.py", ["--check", "godot/arte"]),
                                 ("virtuales", "tools/virtuales.py", ["--check"])):
        if solo and nombre not in solo:
            continue
        t0 = time.monotonic()
        p = subprocess.run([*py, script, *args], cwd=RAIZ, capture_output=True, text=True)
        (salida / f"{nombre}.log").write_text(p.stdout + p.stderr)
        lineas = (p.stdout + p.stderr).strip().splitlines()
        anota("OK" if p.returncode == 0 else "FALLO", nombre, round(time.monotonic() - t0),
              lineas[-1] if lineas else "")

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
