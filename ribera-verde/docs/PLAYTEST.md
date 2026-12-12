# Playtest · quién juega, qué se apunta y cómo se lee la partida

Lo pidió el usuario: «qué tester hace qué, qué se registra de cada sesión y cómo se lee la partida exportada para saber
dónde se atascó». Vale para la prueba cerrada de Google Play (12 personas, 14 días seguidos: `docs/PLAY.md` § 5.1) y para
cualquier tanda de pruebas antes de ella.

## 0 · Qué se mide y qué no

| Se mide | No se mide aquí |
|---|---|
| Si el jugador entiende qué hacer en cada momento | El balance de la economía (ya está simulado: `docs/ANALISIS.md`, `tests/repaso_eco_gen.gd`) |
| Dónde se para, cuánto tarda y por qué | Fallos técnicos (los cubre la batería: `tools/tests.sh`) |
| Si vuelve al día siguiente y por qué | Si el arte gusta (se pregunta aparte, con capturas) |

Una sesión sin atasco también es un dato: dice qué tramo ya funciona y no se toca.

## 1 · Quién juega qué

Doce personas, cada una con un perfil y un tramo. El perfil manda la sesión: al de simulación no se le enseña nada; al que
nunca jugó, tampoco.

| # | Perfil | Quién | Tramo asignado | Qué se busca |
|---|---|---|---|---|
| 1–4 | Nunca jugó a un juego de gestión | Gente del barrio, 25–45 | Del título al día 5 (tutorial y primera cosecha) | Si el tutorial se entiende sin ayuda |
| 5–6 | Jugó a un juego de granja o de gestión | Amigos, 20–35 | Del día 1 al primer plazo pagado (día 10–12) | Si las misiones guiadas bastan para no atascarse |
| 7–8 | Juega a diario en el móvil, 50+ | Familia, 50+ | Del día 1 al capítulo 4 | Si el texto se lee y los mandos no estorban |
| 9–10 | Cultiva o ha cultivado | Gente del gremio | Capítulos 4–6 (cruces, Copa) | Si las reglas de cultivo y genética cuadran |
| 11–12 | Móvil de gama baja (2–3 GB de RAM) | Cualquiera con ese móvil | Partida libre, 2 h | Si va fluido y si la batería y el calor aguantan |

Reglas para todos:

- Juegan solos. Nadie les dice qué tocar ni dónde está nada.
- Se les pide el alias, no el nombre real.
- Al final de cada sesión, exportan la partida (§ 4) y la mandan.
- Si se atascan, no se les ayuda: se apunta el minuto y el sitio, y se les deja 5 minutos más.

## 2 · Guion de las sesiones

Tres sesiones de 30–40 minutos por tester, en días distintos. La primera se juega en la primera media hora después de
instalar: es la que decide si sigue.

| Sesión | Cuándo | Qué se le pide | Qué se apunta además de la hoja |
|---|---|---|---|
| 1 · Primeros 10 minutos | Día 0 | Jugar desde el título hasta la primera cosecha | Minuto en el que entiende el primer objetivo; si salta el tutorial |
| 2 · Un plazo | Día 2–4 | Jugar hasta pagar 3.000 € o hasta 2 h | Día de juego al llegar al plazo; si le sobra o le falta dinero |
| 3 · La Copa o el libre | Día 6–8 | Seguir hasta el capítulo 6 o jugar libre 40 min | Qué hace cuando no hay objetivo; si repite o deja |

## 3 · Qué se registra de cada sesión

Una hoja por sesión (una fila por tester y sesión), en una hoja de cálculo o en un texto, con estos campos:

| Campo | Cómo se saca | Para qué |
|---|---|---|
| `alias`, `perfil`, `móvil` | A mano | Agrupar por perfil y por potencia del móvil |
| `versión` | CRÉDITOS, o el nombre del APK | Separar fallos de versiones distintas |
| `fecha`, `minutos` | A mano (inicio y fin) | Ritmo real, no el del reloj del juego |
| `día` y `capítulo` al empezar y al acabar | De la partida exportada (§ 4) | Cuánto avanza por hora |
| `dónde se atascó` | A mano: pantalla, mapa, personaje | El dato principal |
| `minutos atascado` | A mano | Si es un tropiezo o un muro |
| `qué esperaba que pasara` | Sus palabras | Distingue fallo de diseño de fallo de texto |
| `3 citas` | Sus palabras, literales | Para el guion y los textos |
| `errores vistos` | Captura o frase | Van aparte, a la lista de fallos |
| `vuelve mañana` (sí/no) | Al día siguiente | Retención real |

La hoja no pide correo, teléfono ni ningún dato personal. El alias es suficiente.

## 4 · Cómo se lee la partida exportada

### 4.1 · Cómo la exporta el tester

Juego → START → OPCIONES → COPIA DE SEGURIDAD → EXPORTAR PARTIDA → GUARDAR EN UN ARCHIVO. El archivo se llama
`landrace-<alias>-d<día>.txt` y ocupa unos 14 KB. También vale MANDARLA A OTRA APP. Es el mismo formato que la copia de
seguridad, no una partida distinta.

### 4.2 · Qué hay dentro

El archivo es `LH1.` + base64(XOR(gzip(JSON de la partida))) + `.` + los 8 primeros caracteres del md5 del base64. La clave
del XOR está en `src/menus.gd` (`PARTIDA_CLAVE`). El JSON tiene 129 claves; las que sirven para leer una sesión son estas:

| Clave | Qué es | Cómo se lee |
|---|---|---|
| `day`, `min` | Día y minuto del juego (1 día = 1.440 min) | `day` alto con `ch` bajo = el jugador da vueltas |
| `ch` | Capítulo (0 a 8) | El avance de la historia |
| `name`, `map`, `x`, `y` | Alias del personaje y dónde estaba al guardar | Confirma el sitio del atasco |
| `money`, `banco`, `sales` | Efectivo, cuenta y facturado total | Si el atasco es de dinero, se ve aquí |
| `debt`, `due`, `deadline`, `vencidos` | Deuda, plazo vivo, día límite y plazos vencidos | Un `vencidos` mayor que 0 explica el abandono |
| `itin` | `{paso: día}` del itinerario de Julen | El último paso con día dice lo último que aprendió |
| `misiones` | `{misión: día}` de las 12 guiadas; `0` = cerrada sin premio | El objetivo vivo es la primera de `MISIONES` (con su `ch` ≤ `ch` de la partida) que no tiene clave |
| `logros` | `{logro: día}` de los 27 | Marca los hitos que ya pasó (cosecha, venta, receta, Copa) |
| `flags` | `{letter, kiko1, harvest1, …}` a 1 | Los hitos del prólogo |
| `heat`, `rep`, `disc`, `seeds`, `buds` | Calor, reputación, variedades descubiertas, semillas y cogollos | Si el atasco es de calor o de no tener nada que plantar |
| `carpas`, `pots`, `macetas` | Carpas, plantas y macetas | Si el atasco es de sitio o de tierra |
| `ts` | Hora real al guardar (solo en la versión de Play; el APK de la beta no la trae) | Para cruzar la partida con la hoja de la sesión |

### 4.3 · El lector (10 líneas, probado con `descargas/partida-llena.txt`)

```python
import base64, gzip, json, hashlib
t = open(ARCHIVO, encoding="utf-8").read()
c = "".join(ch for ch in t[t.find("LH1.") + 4:] if ch in "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/=.")
b, s = c.split(".", 1)
assert hashlib.md5(b.encode()).hexdigest()[:8] == s[:8], "cortada o cambiada"
raw = base64.b64decode(b)
k = b"RiberaVerde-Maite98"
d = json.loads(gzip.decompress(bytes(x ^ k[i % len(k)] for i, x in enumerate(raw))))
```

Si el archivo llega cortado, `b.split(".")` no da dos trozos o el md5 no cuadra: se le pide otra exportación, no se
adivina.

### 4.4 · La lectura, en tres preguntas

1. **¿Dónde se paró?** La primera entrada de `MISIONES` (con `ch` ≤ `ch` de la partida) que no tiene clave en `misiones`:
   es la que `mision_sig()` le estaba enseñando. Su `t` y su `d` (en `datos.json`) dicen qué se le pedía. Se apunta su id y el
   `day` de la partida. Una misión con `0` se cerró sin premio (pasa con las de la Copa al ganarla).
2. **¿Por qué?** Se cruza con `money`, `seeds`, `buds`, `carpas`, `heat` y `deadline`. Si tenía dinero y semillas, el muro
   era de comprensión, no de recursos; si no tenía ninguno de los dos, es un muro de economía y se mira el día anterior.
3. **¿Daba vueltas?** `day` menos el día del último paso de `itin` o del último logro. Más de 5 días sin un hito nuevo con
   el juego abierto es un atasco, no una partida lenta.

## 5 · De los datos a las decisiones

| Patrón | Lectura | Qué se hace |
|---|---|---|
| 3 de 6 se paran en la misma misión | Es el juego, no el tester | Se arregla el texto o la pista de esa misión, no el balance |
| Cada uno se para en un sitio distinto | Falta una señal general | Se refuerza OBJETIVO y el aviso de la misión siguiente |
| Llegan al plazo con dinero de sobra | El ritmo es lento, no difícil | Se acorta el tutorial o se adelanta una compra |
| Llegan justos o no llegan | El ritmo es duro | Se revisa el primer plazo con `docs/ECONOMIA.md` |
| `vencidos` > 0 en 2 de 12 | El plazo se esconde | Se adelanta el aviso de Toño o se sube el plazo |
| Vuelven menos de la mitad | El problema no es un atasco | Se mira la sesión 1, no la 3 |

Regla de corte: un cambio se hace si lo piden 3 testers del mismo perfil o si 2 de 12 lo viven igual. Lo que pide uno
solo se apunta y se espera a la tanda siguiente.

## 6 · Calendario

| Día | Qué |
|---|---|
| −1 | Repartir el APK firmado con la clave nueva y el aviso de `docs/MIGRACION-BETA.md` § 4 |
| 0 | Sesión 1 y hoja 1 |
| 2–4 | Sesión 2 y hoja 2 |
| 6–8 | Sesión 3 y hoja 3 |
| 9–10 | Leer las 36 partidas, llenar la tabla de § 5 y decidir los cambios |
| 11–14 | Hacer los cambios, pasar la batería y repartir la versión nueva a los mismos 12 |

Con eso se cumplen los 14 días de la prueba cerrada de Play y se llega a la revisión con datos, no con impresiones.

## 7 · Qué se le manda al tester

Un mensaje corto, sin explicar el juego: el enlace o el APK, que juegue solo, que exporte la partida al acabar cada sesión
(§ 4.1) y que apunte la hora de inicio y de fin. Nada más: cada frase de más es una pista y estropea el dato.
