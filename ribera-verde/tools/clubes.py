#!/usr/bin/env python3
"""Las salas de los clubs, cada una con sus medidas y su distribución (lo pidió el usuario: «El club de Ribera Verde y KAIA
siguen midiendo 16 × 10… Quiero medidas y distribución propias de verdad en cada club»).

Antes, las seis salas se copiaban la misma planta (16 × 10 con la barra arriba a la izquierda, las islas en el mismo sitio y el
billar en la misma esquina), así que solo cambiaban el suelo y la pared. Ahora cada club tiene su planta, con su tamaño, su
barra, sus islas (o sus mesas), su billar y sus adornos en otro sitio, y este script escribe la planta en godot/datos/datos.json
de una vez con todo lo que cuelga de ella: las salidas a la calle, las puertas de dentro (el almacén, el cuarto de atrás, la sala
de cultivo y el dispensario, que es un cuarto aparte con la barra y el encargado: `disp-<club>`), la gente del club y su rutina,
y las piezas de ORDENAR EL LOCAL.

  python3 -I tools/clubes.py            lo escribe y comprueba (dos pasadas dan lo mismo)

Medidas (una por club, ninguna repetida):
  club-ibar     15 × 8    el pequeño, de piedra y vigas (Casco Viejo)
  club-rv       14 × 9    la asociación de la tía: estrecha y larga, el billar al fondo
  club-puerto   17 × 11   el del puerto: la más alargada, la barra al centro y tres islas
  club-valde    19 × 10   la fundición: la barra a la derecha, los engranajes y la diana
  club-muelle   18 × 9    KAIA: la barra a la derecha, la gramola junto a la puerta de la sala de cultivo
  club-ens      22 × 12   el premium: la más grande, con el ascensor en la pared y el reservado arriba
"""
import json
import os
import sys

R = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DJ = os.path.join(R, 'godot', 'datos', 'datos.json')

# ---------------------------------------------------------------------------------------------------------- las piezas
# una isla son dos casillas de ancho y tres de alto: los dos sofás de delante, las mesitas y los dos de atrás
ISLA = (('sofaF', 'sofaF2'), ('mesita', 'mesita'), ('sofaB', 'sofaB2'))

CLUBES = {
    # k: (ancho, alto, estilo, columnas de la salida abajo, puertas de dentro, la planta)
    'ibar': dict(
        w=15, h=8, est='kalea', salida=(6, 7), puertas=[(13, 'disp-ibar')],
        pared=[(1, 'tarros'), (2, 'tarros'), (3, 'tarros'), (4, 'pizarra'), (5, 'fotoK'), (11, 'cartelC'), (14, 'tacos')],
        vitrina=None, islas=[(5, 3), (9, 4)], billar=(12, 4), jukebox=(14, 2), plantas=[(14, 6), (11, 2)], libreria=None, para=7,
        gente=[('socio', 7, 3, 'left'), ('billarista', 11, 4, 'left'), ('cg1', 8, 5, 'left'),
               ('pres_ibar', 11, 5, 'down')],
        rutina=[('cg1', (5, 3), (8, 3))]),
    # rv: la barra del dispensario y su encargado se van a su cuarto (disp-rv, lo pone montar_accesos), por la puerta de la
    # pared (10); los tarros se van con ellos y la pared que dejan libre es la del armario de parafernalia (11–13)
    'rv': dict(
        w=14, h=11, est='', salida=(6, 7), puertas=[(3, 'alm-rv'), (9, 'banco-rv'), (7, 'disp-rv')],
        pared=[(1, 'fotoMaite'), (3, 'puertaI'), (4, 'copas'), (5, 'pizarra'), (6, 'cartelC'), (7, 'puertaI'),
               (9, 'puertaI')],
        vitrina=None, islas=[(1, 3), (5, 3), (1, 7)], billar=(8, 6), jukebox=(12, 6), plantas=[(13, 3), (4, 6)],
        libreria=None, para=11,
        gente=[('socio', 3, 4, 'left'), ('billarista', 10, 6, 'left'), ('cg1', 4, 4, 'right'),
               ('cg2', 3, 9, 'left'), ('delroy', 8, 2, 'down')],
        rutina=[('cg1', (6, 3), (3, 3)), ('cg2', (1, 3), (7, 3))],
        orden=['salita', 'salita2', 'salita3', 'billar', 'jukebox', 'planta', 'planta2']),
    'puerto': dict(
        w=17, h=11, est='itsaso', salida=(8, 9), puertas=[(15, 'disp-puerto')],
        pared=[(1, 'tarros'), (2, 'tarros'), (3, 'tarros'), (4, 'pizarra'), (5, 'cartelC'), (6, 'ojoBuey'), (7, 'tacos'),
               (8, 'red'), (13, 'timon')],
        vitrina=None, islas=[(6, 3), (10, 3), (6, 7)], billar=(13, 8), jukebox=(16, 2), plantas=[(16, 3), (1, 9)],
        libreria=None, para=10,
        gente=[('socio', 8, 4, 'left'), ('billarista', 15, 8, 'left'),
               ('cg1', 12, 3, 'left'), ('cg2', 3, 7, 'left'), ('pres_puerto', 5, 5, 'down')],
        rutina=[('cg1', (6, 3), (4, 3)), ('cg2', (10, 3), (15, 3))]),
    'valde': dict(
        w=19, h=10, est='fundicion', salida=(8, 9), puertas=[(17, 'disp-valde')],
        pared=[(1, 'tarros'), (2, 'tarros'), (3, 'tarros'), (4, 'pizarra'), (6, 'diana'), (7, 'engranaje'),
               (12, 'engranaje'), (14, 'cartelC'), (15, 'tacos')],
        vitrina=None, islas=[(6, 3), (10, 3), (14, 3)], billar=(2, 7), jukebox=(18, 2), plantas=[(18, 3), (1, 9)],
        libreria=None, para=9,
        gente=[('socio', 3, 4, 'left'), ('billarista', 4, 7, 'left'),
               ('cg1', 12, 5, 'left'), ('cg2', 17, 3, 'left'), ('cg3', 1, 7, 'left'), ('pres_valde', 5, 5, 'down')],
        rutina=[('cg1', (10, 3), (5, 5)), ('cg2', (14, 3), (18, 4)), ('cg3', (6, 3), (3, 8))]),
    'muelle': dict(
        w=18, h=10, est='itsaso', salida=(7, 8), puertas=[(3, 'alm-muelle'), (15, 'cult-muelle'), (8, 'disp-muelle')],
        pared=[(1, 'ojoBuey'), (3, 'puertaI'), (10, 'tarros'), (11, 'tarros'), (12, 'tarros'), (13, 'pizarra'),
               (15, 'puertaI'), (17, 'cartelC')],
        vitrina=None, islas=[(4, 3), (8, 3), (1, 6)], billar=(12, 7), jukebox=(14, 2), plantas=[(17, 3), (17, 8)],
        libreria=None, para=5,
        gente=[('socio', 6, 2, 'left'), ('billarista', 14, 7, 'left'),
               ('cg1', 10, 4, 'left'), ('cg2', 3, 6, 'left')],
        rutina=[('cg1', (4, 3), (13, 3)), ('cg2', (8, 3), (6, 5))],
        orden=['salita', 'salita2', 'salita3', 'billar', 'jukebox', 'planta', 'planta2']),
    'ens': dict(
        w=22, h=12, est='ensanche', salida=(9, 10), puertas=[(9, 'disp-ens')],
        pared=[(1, 'tarros'), (2, 'tarros'), (3, 'tarros'), (4, 'pizarra'), (5, 'neonH'), (7, 'poster'), (11, 'neonH'),
               (13, 'cartelC'), (18, 'tacos')],
        vitrina=None, islas=[(6, 3), (10, 3), (14, 3)], billar=(10, 8), jukebox=(21, 2), plantas=[(21, 3), (1, 8)],
        libreria=None, ascensor=(20, 1), para=15,
        gente=[('socio', 8, 4, 'left'), ('billarista', 12, 8, 'left'),
               ('cg1', 12, 3, 'left'), ('cg2', 17, 3, 'left'), ('cg3', 3, 7, 'left'), ('pres_ens', 5, 5, 'down')],
        rutina=[('cg1', (10, 3), (5, 5)), ('cg2', (14, 3), (19, 3)), ('cg3', (6, 3), (3, 8))]),
}

# el reservado del primer piso del premium (club-ens-2): pequeño y con lo bueno (lo pidió el usuario: «los reservados deberían
# de ser como más pequeños y con cositas más premium»): 10 × 7, un solo juego de sofás, la vitrina del minibar, las copas, el
# neón y el ascensor, sin gramola, sin billar y sin taquero
VIP = dict(w=10, h=7, est='ensanche', islas=[(3, 3)], ascensor=(1, 1), vitrina=(6, 3),
           plantas=[(8, 5)], pared=[(4, 'neonH'), (6, 'copas'), (9, 'poster')])


def sala(w, h, est):
    p = '_' + est if est else ''
    g = [['iwT_club' + p] * w, ['iwB_club' + p] * w] + [['floorC' + p] * w for _ in range(2, h)]
    o = [[None] * w for _ in range(h)]
    assert len(g) == h and all(len(r) == w for r in g), 'la planta no cuadra'
    return g, o


def pon(o, x, y, v):
    if not (0 <= x < len(o[0]) and 0 <= y < len(o)):
        raise SystemExit('fuera del mapa: %s en (%d, %d)' % (v, x, y))
    if o[y][x] is not None:
        raise SystemExit('ocupado: (%d, %d) ya tiene %s, no cabe %s' % (x, y, o[y][x], v))
    o[y][x] = v


def isla(o, x, y):
    for j, fila in enumerate(ISLA):
        for i, v in enumerate(fila):
            pon(o, x + i, y + j, v)


def planta(k, c):
    w, h = c['w'], c['h']
    g, o = sala(w, h, c['est'])
    for x, v in c['pared']:
        pon(o, x, 1, v)
    if c.get('para') is not None:   # el armario de parafernalia (lo pidió el usuario), en la pared, junto a la barra
        # el sprite mide 48 px (tres casillas) y se pega desde su casilla hacia la derecha: un solo objeto, sin el marcador
        # de al lado, que no tiene dibujo propio y solo dejaba un hueco fantasma en el mapa
        pon(o, c['para'], 1, 'vitrinaP')
    if c['vitrina'] is not None:
        for i in range(3):
            pon(o, c['vitrina'] + i, 3, 'vitrina')
    for x, y in c['islas']:
        isla(o, x, y)
    if c['billar']:
        pon(o, c['billar'][0], c['billar'][1], 'billar')
        pon(o, c['billar'][0] + 1, c['billar'][1], 'billar2')
    if c['jukebox']:
        pon(o, c['jukebox'][0], c['jukebox'][1], 'jukebox')
    if c.get('libreria'):
        pon(o, c['libreria'][0], c['libreria'][1], 'libreria')
        pon(o, c['libreria'][0] + 1, c['libreria'][1], 'libreria')
    for x, y in c['plantas']:
        pon(o, x, y, 'plantDeco')
    if c.get('ascensor'):
        x, y = c['ascensor']                       # reservado: lo pone montar_accesos (ascensorP)
        assert o[y][x] is None and o[y + 1][x] is None, 'el ascensor no tiene la casilla de delante libre'
    # la salida, abajo: dos casillas libres y con la de delante libre
    x0, x1 = c['salida']
    for x in (x0, x1):
        if o[h - 1][x] is not None or o[h - 2][x] is not None:
            raise SystemExit('%s: la salida (%d) está tapada' % (k, x))
    # la gente, en su casilla y con paso
    for gid, x, y, _d in c['gente']:
        if o[y][x] is not None:
            raise SystemExit('%s: %s no cabe en (%d, %d): %s' % (k, gid, x, y, o[y][x]))
    for quien, asiento, pie in c.get('rutina', []):
        if o[asiento[1]][asiento[0]] is None or o[pie[1]][pie[0]] is not None:
            raise SystemExit('%s: la rutina de %s no cuadra' % (k, quien))
    _paso(k, o, w, h, c)
    return g, o


def _paso(k, o, w, h, c):
    """desde la salida se llega a todo: las puertas, la gente y el asiento de cada uno"""
    from collections import deque
    ini = (c['salida'][0], h - 1)
    vis = {ini}
    q = deque([ini])
    while q:
        x, y = q.popleft()
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            nx, ny = x + dx, y + dy
            if not (0 <= nx < w and 2 <= ny < h) or (nx, ny) in vis:
                continue
            if o[ny][nx] is not None and (nx, ny) != (c['salida'][1], h - 1):
                continue
            vis.add((nx, ny))
            q.append((nx, ny))
    faltan = []
    for x, _v in c['pared']:
        if o[1][x] == 'puertaI' and (x, 2) not in vis:
            faltan.append('la puerta de (%d, 1)' % x)
    for gid, x, y, _d in c['gente']:
        if (x, y) not in vis and not (x, y) == (c['salida'][0], h - 1):
            faltan.append('%s en (%d, %d)' % (gid, x, y))
    for quien, pie in [(q[0], q[2]) for q in c.get('rutina', [])]:
        if pie not in vis:
            faltan.append('el pie de %s en (%d, %d)' % (quien, pie[0], pie[1]))
    if faltan:
        raise SystemExit('%s: no se llega a %s' % (k, ', '.join(faltan)))


def mapa_club(k, c, viejo):
    g, o = planta(k, c)
    m = {'name': viejo.get('name', 'club-' + k), 'w': c['w'], 'h': c['h'], 'g': g, 'o': o, 'exits': {},
         'doors': {}, 'music': 'club', 'blds': [], 'est': (c['est'] or None)}
    # las salidas: las mismas de la calle, en las dos casillas de abajo
    ant = sorted(viejo['exits'].items(), key=lambda kv: int(kv[0].split(',')[0]))
    if len(ant) != 2:
        raise SystemExit('%s: se esperaban dos salidas' % k)
    for i, x in enumerate(c['salida']):
        d = dict(ant[i][1])
        d['dir'] = 'down'
        m['exits']['%d,%d' % (x, c['h'] - 1)] = d
    return m


def mapa_vip(k):
    c = dict(VIP)
    g, o = sala(c['w'], c['h'], c['est'])
    for x, v in c['pared']:
        pon(o, x, 1, v)
    for x, y in c['islas']:
        isla(o, x, y)
    x, y = c['vitrina']
    for i in range(3):
        pon(o, x + i, y, 'vitrina')
    if c.get('jukebox'):
        pon(o, *c['jukebox'], 'jukebox')
    for x, y in c['plantas']:
        pon(o, x, y, 'plantDeco')
    x, y = c['ascensor']
    assert o[y][x] is None and o[y + 1][x] is None, 'el ascensor del reservado no tiene paso'
    return {'name': 'club-' + k + '-2', 'w': c['w'], 'h': c['h'], 'g': g, 'o': o, 'exits': {}, 'doors': {},
            'music': 'club', 'blds': [], 'est': c['est']}


def main():
    D = json.load(open(DJ, encoding='utf-8'))
    for k, c in CLUBES.items():
        mp = 'club-' + k
        viejo = D['MAPS'][mp]
        D['MAPS'][mp] = mapa_club(k, c, viejo)
        # las puertas de dentro: su columna, en la pared de arriba
        if c['puertas'] and mp in D['PUERTAS_INT']:
            pu = D['PUERTAS_INT'][mp]
            if len(pu) != len(c['puertas']):
                raise SystemExit('%s: puertas de dentro descuadradas' % mp)
            for p, (x, _to) in zip(pu, c['puertas']):
                p['x'] = x
                p['y'] = 1
        # la gente del club, en su casilla
        for gid, x, y, d in c['gente']:
            hubo = False
            for n in D['NPCDEF']:
                if n.get('map') == mp and n.get('id') == gid:
                    n['x'], n['y'], n['dir'] = x, y, d
                    hubo = True
            if not hubo:
                raise SystemExit('%s: no está %s en NPCDEF' % (mp, gid))
        # su rutina: el asiento del sofá y el pie
        for quien, asiento, pie in c.get('rutina', []):
            clave = mp + '|' + quien
            if clave not in D['RUTINA']['npc']:
                raise SystemExit('falta la rutina de %s' % clave)
            for e in D['RUTINA']['npc'][clave]:
                if e.get('sent'):
                    e['x'], e['y'] = asiento
                else:
                    e['x'], e['y'] = pie
        # las piezas de ORDENAR EL LOCAL, cada una donde está
        if c.get('orden') and mp in D['ORDEN_P']:
            P_ = D['ORDEN_P'][mp]['piezas']
            fuera = [p for p in P_ if p['k'] not in c['orden']]
            if fuera:
                D['ORDEN_P'][mp]['piezas'] = [p for p in P_ if p['k'] in c['orden']]
                P_ = D['ORDEN_P'][mp]['piezas']
            sobra = [k for k in c['orden'] if k not in set(p['k'] for p in P_)]
            if sobra:
                raise SystemExit('%s: ORDEN_P no tiene %s' % (mp, sobra))
            sitio = {'salita': c['islas'][0], 'salita2': c['islas'][1], 'salita3': c['islas'][2],
                     'billar': c['billar'], 'jukebox': c['jukebox'], 'libreria': c['libreria'],
                     'planta': c['plantas'][0], 'planta2': c['plantas'][1]}
            sitio = {k: v for k, v in sitio.items() if k in c['orden']}
            for p in P_:
                p['def'] = list(sitio[p['k']])
            D['ORDEN_P'][mp]['filas'] = [2, c['h'] - 2]
            D['ORDEN_P'][mp]['pie'] = [[c['puertas'][1][0], 2]] if len(c['puertas']) > 1 else []
    # el reservado del premium
    D['MAPS']['club-ens-2'] = mapa_vip('ens')
    with open(DJ, 'w', encoding='utf-8') as fh:
        json.dump(D, fh, ensure_ascii=False, separators=(',', ':'))
    for k, c in CLUBES.items():
        print('%s %d × %d   salida %s   %d islas   billar %s' % ('club-' + k, c['w'], c['h'], c['salida'],
                                                               len(c['islas']), c['billar']))
    print('club-ens-2 %d × %d' % (VIP['w'], VIP['h']))
    print('ascensor del Ensanche: %s   reservado: %s' % (CLUBES['ens']['ascensor'], VIP['ascensor']))


if __name__ == '__main__':
    main()
