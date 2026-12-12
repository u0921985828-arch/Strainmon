#!/usr/bin/env python3
"""Catálogo del arte: ordena por categoría y nombre todo lo que hay en el atlas.

  python3 tools/catalogo_assets.py            escribe docs/ASSETS.md, art/catalogo/indice.json y una hoja PNG por categoría
  python3 tools/catalogo_assets.py --lista    solo imprime el resumen por categoría

Lee `godot/arte/atlas.json` y `atlas.png` y NO toca nada del juego: ni rutas, ni datos, ni arte. Cada celda del atlas
(un sprite o un grupo de ellos, con sus animaciones) va a una categoría por su nombre, y cada hoja junta el primer
fotograma de cada animación con su nombre debajo, para revisar el arte de un vistazo antes de mejorarlo.
"""
import json
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

RAIZ = Path(__file__).resolve().parent.parent
ARTE = RAIZ / "godot" / "arte"
FUENTE = RAIZ / "godot" / "fuentes" / "RiberaPixel.ttf"
SALIDA = RAIZ / "art" / "catalogo"
DOC = RAIZ / "docs" / "ASSETS.md"
ANCHO = 1800

# (clave, nombre para la hoja y el documento) en el orden en que salen
CATS = [
    ("personajes", "Personajes"),
    ("cultivo", "Cultivo"),
    ("edificios", "Edificios"),
    ("interiores", "Interiores"),
    ("tiles", "Suelos y tiles"),
    ("objetos", "Objetos y props"),
    ("fondos", "Fondos"),
    ("ui", "Interfaz e iconos"),
    ("vfx", "Efectos"),
    ("otros", "Otros"),
]

PERSONAJES = {
    "player", "player-f", "player-combate", "player-combate-r", "player-f-combate", "player-f-combate-r",
    "baltasar", "begona", "cop", "darko", "darko-combate", "darko-combate-r", "delroy", "gaviota",
    "inaki", "josune", "jurado", "julen", "kiko", "miren", "molina", "paloma", "patxi", "txaro", "unai",
}
for _n in range(1, 7):
    PERSONAJES.add("cliente%d" % _n)
for _n in range(1, 4):
    PERSONAJES.add("ladron%d-combate" % _n)
    PERSONAJES.add("ladron%d-combate-r" % _n)
PERSONAJES |= {"policia-combate", "policia-combate-r"}

FONDOS = {"carpa-c-fondo", "fondo-combate-ladron", "fondo-combate-policia"}
UI = {"movil", "titulo", "tono", "gestos"}
INTERIORES = {"almacen", "salon", "salon-pared", "cuarto-cultivo", "sotano-alto", "camarote-alto",
              "banco-tia", "conce-expo", "sala-fria", "bajo-alto", "casa-reforma"}
TILES = {"exterior-mosaico", "suelo-bilbao", "muelle-tiles", "tierra-detalles", "bajo-16",
         "sotano-tiles", "camarote-16", "camarote-tiles", "locales-16", "negocios-16", "ocio-16",
         "detalles-hierba", "props-16", "props-32", "tileset-transiciones"}
OBJETOS = {"vallas", "vehiculos"}


def categoria(c: str) -> str:
    if c.startswith("vfx-"):
        return "vfx"
    if c in FONDOS:
        return "fondos"
    if c in UI or c.startswith("iconos"):
        return "ui"
    if c in PERSONAJES or c.startswith("cliente") or c.startswith("ladron") or c.startswith("player"):
        return "personajes"
    if c.startswith("edificio-"):
        return "edificios"
    if c.startswith(("interior-", "locales-", "negocios-", "ocio-", "taberna-", "taller-", "garaje-",
                     "escala-", "despacho-", "lab-", "puerto-")) or c in INTERIORES:
        return "interiores"
    if c.startswith(("carpa-c-", "carpas-", "huerta-", "kaia-carpa", "kaia-riego")) or c in {
            "plantas-vista", "macetas-vista", "huerto-pl", "focos", "seto-huerta", "cogollos-genoteca",
            "extraccion-piso"}:
        return "cultivo"
    if c in TILES or c.startswith(("tiles-", "detalle-")):
        return "tiles"
    if c in OBJETOS or c.startswith(("prop-", "props-")):
        return "objetos"
    return "otros"


def frames_de(j: dict, c: str) -> list:
    """[(anim, dir, clave_del_fotograma)] con el primer fotograma de cada animación y dirección."""
    out = []
    an = j.get("anims", {}).get(c)
    if an:
        for nombre in sorted(an):
            dirs = (an[nombre] or {}).get("dirs") or {}
            for d in sorted(dirs):
                fr = dirs[d] or []
                if fr:
                    out.append((nombre, d, fr[0]))
    if not out:   # sin anims declaradas: lo que haya en frames con su prefijo
        for k in sorted(j.get("frames", {})):
            if k.startswith(c + "/"):
                out.append((k[len(c) + 1:], "", k))
    return out


def escala(w: int, h: int) -> int:
    return 3 if max(w, h) <= 24 else (2 if max(w, h) <= 96 else 1)


def hoja(cat: str, nombre: str, celdas: list, j: dict, im: Image.Image, fuente) -> tuple:
    items = []
    for c in celdas:
        for anim, d, fk in frames_de(j, c):
            fr = j["frames"].get(fk)
            if not fr:
                continue
            e = escala(fr["w"], fr["h"])
            et = c + "/" + anim + (("/" + d) if d else "")
            items.append((fr, e, et))
    pad, etiqueta = 6, 12
    medida = ImageDraw.Draw(Image.new("RGBA", (1, 1)))
    # el hueco de cada pieza es el mayor entre su dibujo y su nombre, para que no se pisen
    piezas = []
    for fr, e, et in items:
        w, h = fr["w"] * e, fr["h"] * e
        piezas.append((fr, e, et, max(w, min(int(medida.textlength(et, font=fuente)) + 4, 560))))
    # reparto en filas (estante): cada fila, la más alta que quepa en ANCHO
    filas, fila, x = [], [], 0
    for fr, e, et, w in piezas:
        if fila and x + w + pad > ANCHO:
            filas.append(fila)
            fila, x = [], 0
        fila.append((fr, e, et, x, w))
        x += w + pad
    if fila:
        filas.append(fila)
    alto = 26 + sum(max(fr["h"] * e + etiqueta + pad for fr, e, _, _, _ in fila) for fila in filas) + pad
    hoja_im = Image.new("RGBA", (ANCHO, max(alto, 60)), (28, 28, 34, 255))
    dr = ImageDraw.Draw(hoja_im)
    dr.text((8, 6), "%s · %d celdas · %d animaciones" % (nombre, len(celdas), len(items)), (235, 235, 235, 255), font=fuente)
    y = 26
    for fila in filas:
        alto_fila = max(fr["h"] * e + etiqueta + pad for fr, e, _, _, _ in fila)
        for fr, e, et, x, w in fila:
            rec = im.crop((fr["x"], fr["y"], fr["x"] + fr["w"], fr["y"] + fr["h"]))
            if e != 1:
                rec = rec.resize((fr["w"] * e, fr["h"] * e), Image.NEAREST)
            hoja_im.alpha_composite(rec, (x, y))
            dr.text((x, y + fr["h"] * e + 1), et, (200, 200, 205, 255), font=fuente)
        y += alto_fila
    SALIDA.mkdir(parents=True, exist_ok=True)
    dst = SALIDA / (cat + ".png")
    hoja_im.save(dst, optimize=True)
    return dst, len(items)


def main() -> int:
    j = json.loads((ARTE / "atlas.json").read_text(encoding="utf-8"))
    im = Image.open(ARTE / "atlas.png").convert("RGBA")
    fuente = ImageFont.truetype(str(FUENTE), 10)
    fuente_doc = None
    celdas = sorted(j["celdas"])
    por_cat = {}
    for c in celdas:
        por_cat.setdefault(categoria(c), []).append(c)
    alias = {}
    for k, c in j.get("cubre", {}).items():
        alias.setdefault(c, []).append(k)

    total_fr = len(j["frames"])
    print("== %d celdas · %d fotogramas · %d nombres de uso (cubre) · atlas %d × %d" % (
        len(celdas), total_fr, len(j.get("cubre", {})), j["tamano"][0], j["tamano"][1]))
    for cat, nombre in CATS:
        lista = por_cat.get(cat, [])
        nfr = sum(len(frames_de(j, c)) for c in lista)
        print("  %-12s %3d celdas · %4d animaciones" % (cat, len(lista), nfr))
    if "--lista" in sys.argv:
        return 0

    hechas = []
    for cat, nombre in CATS:
        lista = por_cat.get(cat, [])
        if not lista:
            continue
        dst, n = hoja(cat, nombre, lista, j, im, fuente)
        hechas.append((cat, nombre, dst, len(lista), n))

    # índice para herramientas y para el documento
    cats = json.loads((ARTE.parent.parent / "art" / "procesado" / "categorias.json").read_text(encoding="utf-8")) if (ARTE.parent.parent / "art" / "procesado" / "categorias.json").exists() else {}
    indice = {}
    for cat, nombre in CATS:
        filas = []
        for c in por_cat.get(cat, []):
            ce = j["celdas"][c]
            fr = frames_de(j, c)
            filas.append({"nombre": c, "w": ce.get("w"), "h": ce.get("h"),
                          "anims": sorted(j.get("anims", {}).get(c, {})),
                          "fotogramas": len(fr), "alias": sorted(alias.get(c, [])),
                          "fuente": str((RAIZ / "art" / "procesado" / cats.get(c, "") / c).relative_to(RAIZ))
                          if (RAIZ / "art" / "procesado" / cats.get(c, "") / c).exists() else None})
        indice[cat] = filas
    SALIDA.mkdir(parents=True, exist_ok=True)
    (SALIDA / "indice.json").write_text(json.dumps(indice, ensure_ascii=False, indent=1), encoding="utf-8")

    L = ["# Catálogo del arte", "",
         "Todo lo que hay en el atlas, ordenado por categoría y nombre. Lo genera `tools/catalogo_assets.py` desde",
         "`godot/arte/atlas.json`: no cambia ninguna ruta del juego. Cada categoría tiene su hoja en",
         "`art/catalogo/<categoría>.png`, con el primer fotograma de cada animación y su nombre debajo, para revisar",
         "y mejorar el arte. El detalle por nombre está en `art/catalogo/indice.json`.", "",
         "## Resumen", "",
         "| Categoría | Celdas | Animaciones | Hoja |", "|---|---:|---:|---|"]
    for cat, nombre, dst, nc, n in hechas:
        L.append("| %s | %d | %d | [%s](../%s) |" % (nombre, nc, n, dst.name, dst.relative_to(RAIZ).as_posix()))
    L += ["", "Total: %d celdas y %d fotogramas." % (len(celdas), total_fr), ""]
    for cat, nombre, dst, nc, n in hechas:
        L += ["## %s" % nombre, "",
              "| Nombre | px | Animaciones | Fotogramas | Nombres de uso | Fuente |", "|---|---:|---|---:|---:|---|"]
        for f in indice[cat]:
            L.append("| `%s` | %d × %d | %s | %d | %d | %s |" % (
                f["nombre"], f["w"], f["h"], ", ".join(f["anims"]) or "—", f["fotogramas"],
                len(f["alias"]), ("`" + f["fuente"] + "`") if f["fuente"] else "—"))
        L.append("")
    DOC.write_text("\n".join(L), encoding="utf-8")

    print("== hojas en %s y documento en %s" % (SALIDA.relative_to(RAIZ), DOC.relative_to(RAIZ)))
    for cat, nombre, dst, nc, n in hechas:
        print("  %-12s %-18s %d celdas · %d animaciones · %s" % (cat, nombre, nc, n, dst.name))
    return 0


if __name__ == "__main__":
    sys.exit(main())
