# La mesa y el taco de la bola 8 (lo pidió el usuario: «mejorar la calidad y la resolución del juego de billar», y después
# «todavía es mejorable»). Todo se dibuja por código a 4× y se baja con LANCZOS a su medida de juego, así los cantos, las
# cantoneras de latón, los diamantes, las troneras y el paño salen con medios tonos y bordes suaves (billar8.gd pinta las
# imágenes con alfa): la madera con su filo, su luz y su veta; el cojín con su cara de arriba, su canto y la sombra que da al
# paño; las troneras con su canto de cuero y su brillo; el paño con la luz del foco y su pelusa; y el taco, con su punta, su
# virola, su flecha, su envoltura y su culata, en 64 ángulos.
# Salida: godot/arte/billar.png + billar.json ({r: nombre → [x, y, w, h], v: {taco-i: [px, py]}}, la punta del taco i).
import os, json, math
from PIL import Image, ImageDraw

R = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')
W, H, B = 168, 84, 11          # el tapete y la banda (madera 7 + cojín 4)
NT = 64                        # ángulos del taco
SS = 1                         # a píxel limpio: sin suavizado, que a 4× se ve borroso (lo pidió el usuario: «mayor detalle y nitidez»)

# la madera del marco: filo, luz, nogal, sombra y filo de dentro
W_D = (44, 24, 13)
W_H = (162, 110, 64)
W_M = (120, 78, 45)
W_S = (86, 52, 29)
# el cojín: la cara de arriba, el verde, el canto y la sombra que da al paño
C_H = (44, 126, 74)
C_M = (24, 92, 54)
C_S = (13, 62, 37)
# el paño: dos verdes muy juntos (la pelusa)
P_M = (16, 118, 68)
P_S = (14, 111, 64)
P_B = (10, 90, 52)
# el latón de las cantoneras
L_H = (246, 214, 146)
L_M = (206, 160, 84)
L_S = (146, 104, 48)
L_D = (92, 62, 28)
# el agujero de la tronera y su canto de cuero
A_M = (13, 15, 19)
A_S = (5, 6, 8)
A_R = (34, 26, 20)
# el diamante de marfil
D_M = (242, 234, 208)
D_S = (146, 124, 92)

PXO, PYO = B, B                 # el paño, dentro de la banda


def hs(x, y, s=0):
    h = (x * 374761393 + y * 668265263 + s * 2246822519) & 0xffffffff
    h = ((h ^ (h >> 13)) * 1274126177) & 0xffffffff
    return (h ^ (h >> 16)) / 4294967295.0


def mezcla(a, b, t):
    return tuple(round(a[i] + (b[i] - a[i]) * t) for i in range(3))


def mesa():
    TW, TH = W + 2 * B, H + 2 * B
    o = Image.new('RGBA', (TW * SS, TH * SS), (0, 0, 0, 0))
    d = ImageDraw.Draw(o)

    def rr(x0, y0, x1, y1, c):
        # a píxel limpio (SS = 1) las franjas de menos de 1 px se redondean a 1, que si no el rectángulo sale al revés
        X0, Y0 = int(round(x0 * SS)), int(round(y0 * SS))
        X1, Y1 = int(round(x1 * SS)), int(round(y1 * SS))
        X1 = max(X1, X0 + 1)
        Y1 = max(Y1, Y0 + 1)
        d.rectangle([X0, Y0, X1 - 1, Y1 - 1], fill=tuple(c) + (255,))

    # el paño: la pelusa de dos verdes y la luz del foco, que cae en el centro y se apaga hacia los cantos
    cx, cy = W / 2.0, H / 2.0
    for y in range(H):
        for x in range(W):
            borde = min(x, y, W - 1 - x, H - 1 - y)
            t = hs(x, y)
            c = P_S if t < .30 else P_M
            if borde < 6:   # la sombra del cojín
                c = mezcla(c, P_B, (6 - borde) / 9.0)
            # la luz: más clara en el centro (hasta un 9 %) y un poco más oscura en las esquinas
            dx, dy = (x - cx) / cx, (y - cy) / cy
            luz = 1.0 - 0.09 * min(1.0, (dx * dx + dy * dy) / 2.0)
            c = tuple(max(0, min(255, round(v * luz))) for v in c)
            rr(PXO + x, PYO + y, PXO + x + 1, PYO + y + 1, c)
    # el filo del paño, contra el cojín
    rr(PXO, PYO, PXO + W, PYO + .5, P_B)
    rr(PXO, PYO + H - .5, PXO + W, PYO + H, P_B)
    rr(PXO, PYO, PXO + .5, PYO + H, P_B)
    rr(PXO + W - .5, PYO, PXO + W, PYO + H, P_B)

    # las cuatro bandas, de fuera adentro: filo, luz, nogal, sombra, filo de dentro, y el cojín (cara, verde, canto, sombra)
    CAPAS = [(0, .8, W_D), (.8, 1.8, W_H), (1.8, 5.2, W_M), (5.2, 6.4, W_S), (6.4, 7, W_D),
             (7, 7.9, C_H), (7.9, 9.4, C_M), (9.4, 10.3, mezcla(C_M, C_S, .55)), (10.3, 11, C_S)]
    for a, b, c in CAPAS:   # arriba y abajo
        rr(0, a, TW, b, c)
        rr(0, TH - b, TW, TH - a, c)
    for a, b, c in CAPAS:   # los lados
        rr(a, 0, b, TH, c)
        rr(TW - b, 0, TW - a, TH, c)
    # la luz del canto del cojín, que corre por dentro de la madera
    rr(0, 7.9, TW, 8.15, mezcla(C_H, (255, 255, 255), .18))
    rr(0, TH - 8.15, TW, TH - 7.9, mezcla(C_H, (255, 255, 255), .18))
    rr(7.9, 0, 8.15, TH, mezcla(C_H, (255, 255, 255), .18))
    rr(TW - 8.15, 0, TW - 7.9, TH, mezcla(C_H, (255, 255, 255), .18))
    # la veta de la madera: una raya más oscura cada 9 px, corrida en cada banda
    for i in range(6, TW - 5, 9):
        if hs(i, 1, 7) < .5:
            continue
        rr(i, 2.2, i + 1, 4.6, mezcla(W_M, W_S, .45))
        rr(i, TH - 4.6, i + 1, TH - 2.2, mezcla(W_M, W_S, .45))
    for i in range(6, TH - 5, 9):
        if hs(1, i, 7) < .5:
            continue
        rr(2.2, i, 4.6, i + 1, mezcla(W_M, W_S, .45))
        rr(TW - 4.6, i, TW - 2.2, i + 1, mezcla(W_M, W_S, .45))

    # los diamantes: uno de marfil con su sombra, cada W/8 y cada H/4
    def diamante(cx_, cy_):
        d.polygon([(cx_ * SS, (cy_ - 1.35) * SS), ((cx_ + 1.35) * SS, cy_ * SS), (cx_ * SS, (cy_ + 1.35) * SS), ((cx_ - 1.35) * SS, cy_ * SS)], fill=D_S + (255,))
        d.polygon([(cx_ * SS, (cy_ - .8) * SS), ((cx_ + .8) * SS, cy_ * SS), (cx_ * SS, (cy_ + .8) * SS), ((cx_ - .8) * SS, cy_ * SS)], fill=D_M + (255,))

    for i in (1, 2, 3, 5, 6, 7):
        diamante(B + W * i / 8.0, 3.5)
        diamante(B + W * i / 8.0, TH - 3.5)
    for i in (1, 2, 3):
        diamante(3.5, B + H * i / 4.0)
        diamante(TW - 3.5, B + H * i / 4.0)

    # las cantoneras de latón: una placa en cada esquina, con luz arriba y a la izquierda y sombra abajo
    def placa(x0, y0, x1, y1):
        rr(x0, y0, x1, y1, L_M)
        rr(x0, y0, x1, y0 + .9, L_H)
        rr(x0, y0, x0 + .9, y1, L_H)
        rr(x0, y1 - 1, x1, y1, L_S)
        rr(x1 - 1, y0, x1, y1, L_S)
        rr(x0 + .9, y1 - 1.9, x1 - 1, y1 - 1, L_D)

    placa(0, 0, 12, 12)
    placa(TW - 12, 0, TW, 12)
    placa(0, TH - 12, 12, TH)
    placa(TW - 12, TH - 12, TW, TH)

    # las troneras: el canto de cuero, el agujero y su brillo arriba a la izquierda
    def tronera(cx_, cy_, rx, ry, sombra=True):
        if sombra:   # la sombra que echa en el paño, hacia abajo y a la derecha
            d.ellipse([(cx_ - rx + .9) * SS, (cy_ - ry + 1.3) * SS, (cx_ + rx + .9) * SS, (cy_ + ry + 1.3) * SS], fill=(6, 40, 24, 120))
        d.ellipse([(cx_ - rx - .6) * SS, (cy_ - ry - .6) * SS, (cx_ + rx + .6) * SS, (cy_ + ry + .6) * SS], fill=A_R + (255,))
        d.ellipse([(cx_ - rx) * SS, (cy_ - ry) * SS, (cx_ + rx) * SS, (cy_ + ry) * SS], fill=A_M + (255,))
        d.ellipse([(cx_ - rx + 1.1) * SS, (cy_ - ry + 1.1) * SS, (cx_ + rx - 1.1) * SS, (cy_ + ry - 1.1) * SS], fill=A_S + (255,))
        d.arc([(cx_ - rx - .6) * SS, (cy_ - ry - .6) * SS, (cx_ + rx + .6) * SS, (cy_ + ry + .6) * SS], 165, 265, fill=(96, 78, 58, 255), width=SS)

    E = 4.8
    tronera(B, B, E, E, False)
    tronera(TW - B, B, E, E, False)
    tronera(B, TH - B, E, E, False)
    tronera(TW - B, TH - B, E, E, False)
    # las del medio: el agujero en el cojín, con su canto y su sombra en el paño
    for cy_ in (B - 1.5, TH - B + 1.5):
        d.ellipse([(TW / 2.0 - 5.4) * SS, (cy_ - 4.4) * SS, (TW / 2.0 + 5.4) * SS, (cy_ + 4.4) * SS], fill=C_S + (255,))
        d.ellipse([(TW / 2.0 - 5.0) * SS, (cy_ - 4.0) * SS, (TW / 2.0 + 5.0) * SS, (cy_ + 4.0) * SS], fill=A_R + (255,))
        d.ellipse([(TW / 2.0 - 4.4) * SS, (cy_ - 3.4) * SS, (TW / 2.0 + 4.4) * SS, (cy_ + 3.4) * SS], fill=A_M + (255,))
        d.ellipse([(TW / 2.0 - 3.2) * SS, (cy_ - 2.4) * SS, (TW / 2.0 + 3.2) * SS, (cy_ + 2.4) * SS], fill=A_S + (255,))

    return o if SS == 1 else o.resize((TW, TH), Image.LANCZOS)


# ---------- el taco ----------
# de la punta a la culata, por tramos: (desde, hasta, ancho en la punta, ancho en el final, color)
CUE = [(0, 1.1, .55, .6, (74, 104, 172)),        # la suela
       (1.1, 3.2, .6, .72, (240, 238, 230)),      # la virola
       (3.2, 40, .72, 1.15, (224, 198, 154)),     # la flecha
       (40, 42, 1.15, 1.2, (198, 168, 108)),      # el anillo
       (42, 54, 1.2, 1.32, (140, 44, 40)),        # la envoltura
       (54, 56, 1.32, 1.36, (198, 168, 108)),     # el otro anillo
       (56, 70, 1.36, 1.72, (76, 46, 30))]        # la culata
LARGO = 70.0


def taco(a):
    """El taco con la punta en el origen y la culata hacia atrás, girado a (cos a, sin a), a SS por píxel y bajado."""
    u = (math.cos(a), math.sin(a))
    n = (-u[1], u[0])
    S = 160
    im = Image.new('RGBA', (S * SS, S * SS), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    ox, oy = S / 2.0, S / 2.0

    def pt(t, w):
        x = ox - u[0] * t + n[0] * w
        y = oy - u[1] * t + n[1] * w
        return (x * SS, y * SS)

    for t0, t1, w0, w1, c in CUE:
        d.polygon([pt(t0, w0), pt(t1, w1), pt(t1, -w1), pt(t0, -w0)], fill=tuple(c) + (255,))
    # la luz del canto de arriba, de la virola a la culata
    for t0, t1, w0, w1, c in CUE[2:]:
        cl = mezcla(c, (255, 255, 255), .35)
        d.line([pt(t0, w0 * .55), pt(t1, w1 * .55)], fill=tuple(cl) + (255,), width=max(1, SS // 2))
    # la sombra del canto de abajo
    for t0, t1, w0, w1, c in CUE[2:]:
        cs = mezcla(c, (0, 0, 0), .35)
        d.line([pt(t0, -w0 * .8), pt(t1, -w1 * .8)], fill=tuple(cs) + (255,), width=max(1, SS // 2))
    if SS > 1:
        im = im.resize((S, S), Image.LANCZOS)
    bb = im.getbbox()
    im = im.crop(bb)
    return im, [round(ox - bb[0], 1), round(oy - bb[1], 1)]


def tacos():
    return [taco(2 * math.pi * i / NT) for i in range(NT)]


if __name__ == '__main__':
    me = mesa()
    tc = tacos()
    # el atlas: la mesa arriba y los tacos en filas debajo
    AW = max(me.width, 256)
    x, y, fila = 0, me.height + 1, 0
    pos = []
    for im, _ in tc:
        if x + im.width > AW:
            x, y, fila = 0, y + fila + 1, 0
        pos.append((x, y))
        x += im.width + 1
        fila = max(fila, im.height)
    A = Image.new('RGBA', (AW, y + fila), (0, 0, 0, 0))
    A.paste(me, (0, 0))
    r = {'mesa': [0, 0, me.width, me.height]}
    v = {}
    for i, ((im, p), q) in enumerate(zip(tc, pos)):
        A.paste(im, q)
        r['taco-%d' % i] = [q[0], q[1], im.width, im.height]
        v['taco-%d' % i] = p
    dest = os.path.join(R, 'godot', 'arte')
    A.save(os.path.join(dest, 'billar.png'))
    json.dump({'r': r, 'v': v, 'banda': B, 'nt': NT}, open(os.path.join(dest, 'billar.json'), 'w'))
    me.resize((me.width * 4, me.height * 4), Image.NEAREST).save('/tmp/mesa-x4.png')
    print('billar.png', A.size, len(tc), 'tacos')
