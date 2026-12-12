#!/usr/bin/env python3
"""Ordena las fuentes del arte: una carpeta por categoría, con su nombre.

  python3 tools/ordena_arte.py --mover       mueve art/procesado/<grupo> a art/procesado/<categoría>/<grupo>
  python3 tools/ordena_arte.py --comprobar   dice si algo quedó fuera de su categoría o suelto
  python3 tools/ordena_arte.py --lista       imprime el reparto, sin tocar nada

La categoría de cada grupo es la misma que usa `tools/catalogo_assets.py` para el atlas. Deja el mapa en
`art/procesado/categorias.json`, que leen las herramientas (`tools/sprites/procesado.py` y
`tools/sprites/procesar.js`) para encontrar el grupo sin saber de qué categoría es.
"""
import json
import subprocess
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from catalogo_assets import CATS, categoria  # noqa: E402

RAIZ = Path(__file__).resolve().parent.parent
PROC = RAIZ / "art" / "procesado"
MAPA = PROC / "categorias.json"


def grupos() -> list:
    return sorted(p.name for p in PROC.iterdir() if p.is_dir() and p.name not in {c for c, _ in CATS})


def reparto() -> dict:
    return {g: categoria(g) for g in grupos()}


def escribe_mapa(m: dict) -> None:
    MAPA.write_text(json.dumps(dict(sorted(m.items())), ensure_ascii=False, indent=1) + "\n", encoding="utf-8")


def main() -> int:
    modo = sys.argv[1] if len(sys.argv) > 1 else "--lista"
    if modo == "--mover":
        m = reparto()
        for g, cat in m.items():
            src, dst = PROC / g, PROC / cat / g
            if dst.exists():
                print("ya está:", g)
                continue
            dst.parent.mkdir(parents=True, exist_ok=True)
            r = subprocess.run(["git", "mv", str(src), str(dst)], cwd=RAIZ, capture_output=True, text=True)
            if r.returncode != 0:
                print("FALLO", g, r.stderr.strip())
                return 1
        escribe_mapa(m)
        print("movidos %d grupos a %d categorías" % (len(m), len(set(m.values()))))
        return 0
    m = json.loads(MAPA.read_text(encoding="utf-8")) if MAPA.exists() else reparto()
    if modo == "--comprobar":
        malos, fuera = [], []
        for g, cat in m.items():
            if not (PROC / cat / g).is_dir():
                malos.append(g)
        for p in sorted(PROC.iterdir()):
            if p.is_dir() and p.name not in {c for c, _ in CATS} and p.name not in m:
                fuera.append(p.name)
        print("grupos en el mapa: %d · sin su carpeta: %d · sueltos: %d" % (len(m), len(malos), len(fuera)))
        for x in malos[:10]:
            print("  falta %s (%s)" % (x, m[x]))
        for x in fuera[:10]:
            print("  suelto %s" % x)
        return 1 if malos or fuera else 0
    for cat, nombre in CATS:
        gs = sorted(g for g, c in m.items() if c == cat)
        print("%-12s %3d  %s" % (cat, len(gs), ", ".join(gs[:6]) + ("…" if len(gs) > 6 else "")))
    return 0


if __name__ == "__main__":
    sys.exit(main())
