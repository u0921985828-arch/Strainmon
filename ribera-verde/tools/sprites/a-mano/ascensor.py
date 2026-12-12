# python3 -I tools/sprites/a-mano/ascensor.py  (Python 3 + Pillow; no va en los scripts de npm)
# El ascensor del club premium (lo pidió el usuario: «el ascensor del Ensanche es la puerta metálica del taller… un sprite de
# ascensor en condiciones»): de frente a 3/4, como los demás muebles de pared, nunca isométrico. Genérico, sin marcas ni letras.
#  · ocio-alto (mueble_escala, 32 × 48, base en (16, 47)): ascensorP, la cabina con las dos hojas de acero cepillado, la junta
#    del medio, el umbral, el visor del piso (la flecha de subir encendida y la de bajar apagada) y la placa del botón.
# Sale a art/crudo/ocio-alto/ascensorP/unica/00.png y, si el atlas (godot/arte/atlas.png + atlas.json) no lo tiene ya, se pega
# al final del atlas sin mover nada de lo que había (no hay que reempaquetar). Después, para verlo en el juego no hace falta nada
# más: Atlas.cubre("obj:ascensorP") → ocio-alto.
import os, sys, json
from PIL import Image
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lienzo import Lienzo, P

K = '#20222a'
AC = ('#565c66', '#88909c', '#b4bcc8', '#dfe6ee')   # el acero cepillado
CU = '#3a3e48'                                       # el cobre oscuro de la cabecera
GO = '#c8a24a'                                       # el latón del remate
VE, VE0 = '#5ee08a', '#1c4430'                       # la flecha encendida y la apagada
NE = '#0e1016'                                       # el visor
BL = '#f2f6fa'


def ascensorP():
    """la cabina del ascensor: dos hojas, el visor del piso y el botón"""
    # El sprite mide 32 × 48 y va en la fila de la pared (y = 1): el juego lo pega con el pie en el suelo, así que las 16
    # primeras filas del lienzo quedan por encima del mapa y se perdían (lo vio el usuario: «la cabecera del ascensor no sale»).
    # La cabina va entera en las 32 filas de abajo: así el visor del piso y el botón se ven, y el rectángulo del atlas no cambia.
    L = Lienzo(32, 48)
    y0 = 16
    # el marco de la cabina, más claro para que se lea sobre una pared gris
    L.r(0, y0, 32, 32, AC[2])
    L.r(1, y0, 30, 31, AC[1])
    L.vl(1, y0 + 1, 46, AC[2]); L.vl(30, y0 + 1, 46, AC[0])
    # la cabecera: el visor del piso y la placa del botón
    L.r(2, y0 + 1, 28, 9, CU)
    L.hl(2, 29, y0 + 1, AC[3]); L.hl(2, 29, y0 + 9, NE)
    L.r(4, y0 + 2, 14, 6, NE)                             # el visor
    # la flecha de subir, encendida
    for x in (10, 11, 12):
        L.p(x, y0 + 3, VE)
    for x in (9, 10, 11, 12, 13):
        L.p(x, y0 + 4, VE)
    L.p(11, y0 + 5, VE); L.p(11, y0 + 6, VE)
    # la de bajar, apagada
    L.p(15, y0 + 3, VE0); L.p(15, y0 + 4, VE0)
    for x in (14, 15, 16): L.p(x, y0 + 5, VE0)
    for x in (13, 14, 15, 16, 17): L.p(x, y0 + 6, VE0)
    # la placa del botón, a la derecha
    L.r(21, y0 + 2, 7, 6, AC[2]); L.hl(21, 27, y0 + 2, AC[3]); L.hl(21, 27, y0 + 7, AC[0])
    L.r(23, y0 + 3, 3, 4, BL); L.p(24, y0 + 4, AC[1])     # el botón, con su sombra
    L.hl(4, 27, y0 + 10, GO)                              # el remate de latón
    # el dintel y las dos hojas
    L.hl(2, 29, y0 + 11, NE)
    for x0 in (3, 16):
        L.r(x0, y0 + 12, 13, 17, AC[1])
        L.vl(x0, y0 + 12, 44, AC[2] if x0 == 3 else AC[0])   # el canto claro de la izquierda, el oscuro de la derecha
        for x in (x0 + 2, x0 + 7, x0 + 11):                  # el cepillado
            L.vl(x, y0 + 13, 43, AC[2] if x < 16 else AC[0])
        L.hl(x0, x0 + 12, y0 + 12, AC[2])
        L.hl(x0, x0 + 12, 44, AC[0])
    L.vl(15, y0 + 12, 44, NE); L.vl(16, y0 + 12, 44, NE)  # la junta del medio
    # el umbral
    L.r(2, 45, 28, 2, AC[0]); L.hl(2, 29, 45, AC[2])
    L.contorno(K)
    return L


def crudo(L, grupo='ocio-alto', nombre='ascensorP'):
    d = P('art', 'crudo', grupo, nombre, 'unica')
    os.makedirs(d, exist_ok=True)
    L.im.save(os.path.join(d, '00.png'))


def atlas(L, grupo='ocio-alto', nombre='ascensorP'):
    """pega el sprite al final del atlas, sin mover los fotogramas que ya hay"""
    aj = P('godot', 'arte', 'atlas.json')
    ap = P('godot', 'arte', 'atlas.png')
    j = json.load(open(aj, encoding='utf-8'))
    clave = '%s/%s/unica/00' % (grupo, nombre)
    im = Image.open(ap).convert('RGBA')
    if clave in j['frames']:
        f = j['frames'][clave]
        if (int(f['w']), int(f['h'])) != L.im.size:
            print('  aviso: %s ya estaba en el atlas con otro tamaño' % clave)
            return
        im.paste(L.im, (int(f['x']), int(f['y'])))
    else:
        W, H = im.size
        nuevo = Image.new('RGBA', (W, H + L.im.height), (0, 0, 0, 0))
        nuevo.paste(im, (0, 0))
        nuevo.paste(L.im, (0, H))
        im = nuevo
        j['frames'][clave] = {'x': 0, 'y': H, 'w': L.im.width, 'h': L.im.height}
        j['tamano'] = [W, H + L.im.height]
        j['anims'].setdefault(grupo, {})[nombre] = {'fps': 0, 'bucle': False, 'dirs': {'unica': [clave]}}
        j['cubre']['obj:' + nombre] = grupo
        print('  atlas: %s en (0, %d), %d×%d' % (clave, H, L.im.width, L.im.height))
    im.save(ap)
    with open(aj, 'w', encoding='utf-8') as fh:
        json.dump(j, fh, ensure_ascii=False, indent=1)
        fh.write('\n')


if __name__ == '__main__':
    L = ascensorP()
    crudo(L)
    atlas(L)
    print('ascensorP', L.im.size, sorted(L.colores()))
