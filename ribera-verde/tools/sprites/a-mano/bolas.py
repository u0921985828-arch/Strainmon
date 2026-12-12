# Las bolas de la bola 8, a mano (lo pidió el usuario: «Las bolas también tienen que tener sprites, cuando se mueven y demás»;
# y después, «mejorar la calidad y la resolución del juego de billar»).
# Cada bola se pinta como una esfera de verdad, a 6× y bajada con LANCZOS a la celda de 5 × 5 (billar8.gd: R = 2,5): así el borde
# queda redondo y con medios tonos en vez de los tres tonos duros de antes. Por cada punto de la esfera se mira qué toca de su
# dibujo: lisa (el color con el círculo del número en los dos polos), rayada (blanca con la franja de color y el círculo encima),
# la negra y la blanca. La luz, de arriba a la izquierda, con un brillo especular apretado.
# Rodar: 8 direcciones × 8 fases (una vuelta entera de la bola = 2πR de camino); caer en la tronera: 3 fotogramas cada vez más
# pequeños y oscuros.
# Salida: godot/arte/billar_bolas.png (16 filas, una por bola; columnas: dirección × 8 + fase, y 64-66 la caída; celdas de 7 × 7)
# + billar_bolas.json.
import os, json, math
from PIL import Image

R = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..')
OUT = os.path.join(R, 'godot', 'arte')
C = 7   # la celda: la bola de 5 px y 1 px de aire por lado, para el borde suave y su sombra
ND, NF, NC = 8, 8, 3


COL = ["#f8f8f0", "#e8c040", "#3a62c8", "#e04040", "#7a4aa8", "#f08a30", "#2e9a5a", "#8a3030", "#26262e"]


def hexrgb(h):
    h = h.lstrip('#')
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


def mezcla(a, b, t):
    return tuple(round(a[i] + (b[i] - a[i]) * t) for i in range(3))


def tonos(base):   # oscuro, medio, claro
    if base == hexrgb(COL[0]):
        return [(168, 164, 152), (224, 220, 204), (252, 252, 246)]
    if base == hexrgb(COL[8]):
        return [(22, 22, 28), (44, 44, 54), (92, 92, 108)]
    return [mezcla(base, (0, 0, 0), .42), base, mezcla(base, (255, 255, 255), .30)]


CREMA = [(198, 190, 168), (234, 228, 208), (250, 246, 232)]   # el círculo del número

LUZ = (-0.45, -0.55, 0.70)   # x a la derecha, y hacia abajo de la pantalla, z hacia quien mira
ln = math.sqrt(sum(c * c for c in LUZ))
LUZ = tuple(c / ln for c in LUZ)


def rot(eje, a):   # matriz de giro (Rodrigues)
    x, y, z = eje
    n = math.sqrt(x * x + y * y + z * z) or 1
    x, y, z = x / n, y / n, z / n
    c, s, t = math.cos(a), math.sin(a), 1 - math.cos(a)
    return [[t * x * x + c, t * x * y - s * z, t * x * z + s * y],
            [t * x * y + s * z, t * y * y + c, t * y * z - s * x],
            [t * x * z - s * y, t * y * z + s * x, t * z * z + c]]


def mm(A, B):
    return [[sum(A[i][k] * B[k][j] for k in range(3)) for j in range(3)] for i in range(3)]


def mv(A, v):
    return tuple(sum(A[i][k] * v[k] for k in range(3)) for i in range(3))


def tr(A):
    return [[A[j][i] for j in range(3)] for i in range(3)]


# rodar hacia u (en la mesa): el giro es alrededor de z × u (z hacia quien mira), y lo que se ve arriba avanza hacia u
def rodar(u, th):
    eje = (-u[1], u[0], 0.0)
    return rot(eje, th)


def base(n):   # cada bola, con su polo inclinado distinto para que no salgan iguales
    a = 0.55 + 0.37 * n
    return mm(rot((math.cos(a), math.sin(a), 0.0), 0.75 + 0.11 * (n % 5)), rot((0, 0, 1), 0.9 * n))


def material(n, x, y):   # lo que toca en la bola, en píxeles de la celda (x a la derecha, y hacia abajo)
    # (lo pidió el usuario: «se deben de diferenciar las rayadas de las lisas»): la lisa va entera de su color; la rayada, blanca
    # con una franja de color en medio, siempre horizontal (así se lee a 5 px); la negra lleva su punto blanco y la blanca va lisa
    if n == 0:
        return 'blanca'
    if n == 8:
        return 'crema' if (x * x + y * y) < 0.12 else 'color'
    if n <= 7:
        return 'color'
    return 'color' if abs(y) < 0.42 else 'blanca'


def pinta(n, O, radio=2.5, osc=0.0):
    """La celda de 7 × 7 de una bola, a píxel limpio (sin suavizado: a 4× se ve borroso): la bola de 5 px y 1 px de aire."""
    im = Image.new('RGBA', (C, C), (0, 0, 0, 0))
    col = tonos(hexrgb(COL[n if n <= 8 else n - 8]))
    blanca = tonos(hexrgb(COL[0]))
    Ot = tr(O)
    # la franja de la rayada sube y baja con el rodar (el polo de la bola, en la pantalla), así se ve que rueda
    off = mv(Ot, (0.0, 0.0, 1.0))[1] * 0.55
    for j in range(C):
        for i in range(C):
            x = (i + .5 - C / 2.0) / radio
            y = (j + .5 - C / 2.0) / radio
            q = x * x + y * y
            if q > 1.0:
                continue
            z = math.sqrt(1 - q)
            lam = max(0.0, x * LUZ[0] + y * LUZ[1] + z * LUZ[2])
            m = material(n, x, y - off)
            t = 0 if lam < 0.42 else 1 if lam < 0.92 else 2
            c = {'color': col, 'blanca': blanca, 'crema': CREMA}[m][t]
            sp = lam ** 26   # el brillo especular, apretado, arriba a la izquierda
            if sp > 0:
                c = mezcla(c, (255, 255, 255), min(1.0, sp * 1.2))
            if osc:
                c = mezcla(c, (8, 10, 14), osc)
            im.putpixel((i, j), (*c, 255))
    return im


def main():
    hoja = Image.new('RGBA', (C * (ND * NF + NC), C * 16), (0, 0, 0, 0))
    for n in range(16):
        B = base(n)
        for di in range(ND):
            a = di * 2 * math.pi / ND
            u = (math.cos(a), math.sin(a))
            for fi in range(NF):
                O = mm(rodar(u, fi * 2 * math.pi / NF), B)
                hoja.paste(pinta(n, O), ((di * NF + fi) * C, n * C))
        for k, (rad, o) in enumerate([(1.8, 0.25), (1.3, 0.45), (0.9, 0.62)]):   # la caída: cada vez más pequeña y oscura
            hoja.paste(pinta(n, B, rad, o), ((ND * NF + k) * C, n * C))
    os.makedirs(OUT, exist_ok=True)
    hoja.save(os.path.join(OUT, 'billar_bolas.png'))
    with open(os.path.join(OUT, 'billar_bolas.json'), 'w') as f:
        json.dump({"c": C, "dirs": ND, "fases": NF, "caida": NC}, f)
    hoja.resize((hoja.width * 8, hoja.height * 8), Image.NEAREST).save('/tmp/billar_bolas_x8.png')
    print('billar_bolas.png', hoja.size)


if __name__ == '__main__':
    main()
