"""Dónde vive cada grupo de arte: `art/procesado/<categoría>/<grupo>`.

Las 258 fuentes están ordenadas por categoría (personajes, cultivo, edificios, interiores, tiles, objetos,
fondos, ui y vfx) y el mapa está en `art/procesado/categorias.json`, que escribe `tools/ordena_arte.py`.
Las herramientas piden la carpeta por el nombre del grupo y no tienen que saber su categoría.
"""
import json
import os

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.abspath(os.path.join(AQUI, "..", "..", "art", "procesado"))


def categorias(raiz: str = None) -> dict:
    f = os.path.join(raiz or RAIZ, "categorias.json")
    if not os.path.exists(f):
        return {}
    with open(f, encoding="utf-8") as fh:
        return json.load(fh)


def carpeta(g: str, raiz: str = None) -> str:
    """La carpeta de un grupo, con subruta si la trae («edificio-bar/puerta»)."""
    raiz = raiz or RAIZ
    partes = str(g).replace("\\", "/").split("/")
    base = partes[0]
    suelto = os.path.join(raiz, base)
    if os.path.isdir(suelto):   # una carpeta antigua, sin categoría
        p = suelto
    else:
        c = categorias(raiz).get(base)
        p = os.path.join(raiz, c, base) if c else suelto
    return os.path.join(p, *partes[1:])
