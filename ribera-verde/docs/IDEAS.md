# Ideas pendientes

Lo que se ha pedido para mejorar el juego y aún no está hecho, por tandas. Lo hecho pasa al `CHANGELOG.md`.

## Tandas 5 a 13 (hechas de la 1.15 a la 1.23)

Clubs cannábicos, cata y analizador, vendedores a comisión, confianza con la gente y trabajadores (1.15); el diario de la tía Maite, los rivales con su combate y personalizar la casa (1.16); el ajuste de cuentas con Darko y Miren, con la última página del diario (1.17); esquivar, amenazar y la experiencia de pelea (1.18); la plantilla del barrio con sus sobres, el gerente y la nave (1.19); el bajo de las setas de Txomin (1.20); ropa y pelo, Darko y Miren con sprite propio y los ojos de los personajes (1.21); el HUD más pequeño, importar la partida exportada y un repaso de errores (1.22); las marcas de abono y pH− (mineral u orgánico), Julen, el hijo de Kiko, en el primer cultivo, y el itinerario hasta el primer plazo (1.23); más genéticas reales y cazar las landraces de la tía (1.24 a 1.26); el suelo y las paredes del piso, el póster, la alfombra, DECORAR LA CASA y los logros (1.27): en el `CHANGELOG.md`.

## Lo que queda

1. **Cierre de la tanda 1.52–1.54** (cuando el usuario la dé por cerrada): APK 0.46.0, plugin de WordPress 1.5.1 y el zip del código.
2. ~~Siguiente tanda: las acciones con algo gráfico~~ hecho en la 1.54.

OmniRoute no es del juego: es un enrutador local de modelos de IA para gastar menos tokens en el el asistente de código de cada uno (con sus «mods»), y no se usa en las sesiones en la nube. Sin tarea en el juego.

## Para el futuro (sin hacer; lo pidió el usuario, «en un futuro»)

- **El casino.** Minijuegos de cartas y azar, con dinero de ficción (nunca real para el jugador, solo lo que ya es ficticio del juego: `S.money`, como en el billar; para que siga siendo legal en Play, nunca dinero real comprado con tarjeta): blackjack, póker, alguno más de cartas y una tragaperras («rollo casino»); más adelante, un edificio propio de casino con todo eso dentro. El billar a la bola 8 ya tiene apuestas (`BILLAR.cal`, `billar_apuesta`) y rival de verdad (`billar8.gd`): mismo patrón para las cartas (reglas, rival con su pulso, apuesta en `S.money` o semillas). Sin empezar hasta que el usuario lo pida como tarea.
- **El acceso de la asociación, por fases.** Lo dijo el usuario: entrar a un club cannábico real no es cruzar una
  puerta y ya estar dentro, sino un portal, una sala con timbre y una puerta, otra sala con ventanilla y otra
  puerta, y solo entonces el club. Habría que partir `club-rv` (y quizá los demás clubes) en esas salas
  intermedias en vez de un único mapa de llegada, con su propio candado/timbre/ventanilla en cada tramo
  (reutilizando `acceso()`/`ACCESO_V` de `src/trama.gd`, ya hecho para llaves y candados). Afecta al mapa, no solo
  al guion: tarea de diseño aparte, con riesgo (`opus`/`high` si se delega). Sin empezar hasta que se pida.
- **«Cerebro» de la gente.** Ir más allá de la rutina por horas (`RUTINA`, `rutina.gd`): que cada NPC importante tenga algo de estado propio entre lo que hace a cada hora (necesidades, ánimo, pequeñas decisiones según lo que le ha pasado con el jugador o entre ellos), no solo una posición fija por tramo. Encaja sobre lo ya hecho (corrillos, socios, horarios), ampliándolo con un estado por persona. Tarea grande de diseño: acotar primero a quién (¿la gente con nombre — Kiko, Josune, los presidentes…— o también la de relleno?) y qué decide por su cuenta, antes de tocar código.
