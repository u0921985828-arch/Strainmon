## 1.61.1 · El título, sin mandos y con START y SONIDO centrados

- **El título, más despejado** (lo pidió el usuario: «está todo muy apelotonado… quitaría los controles, que sea táctil»): en
  el título ya no se pintan la cruceta ni A/B; START y SONIDO van uno al lado del otro, centrados bajo el lema y encima del
  aviso, y el menú del título se coloca por debajo de esa fila (`mandos_titulo`, `en_titulo` y `tit_fila` en `ui.gd`). Al
  entrar al juego, cada mando vuelve a su sitio.
- Se va el «PULSA START» que parpadeaba abajo: el botón está a la vista.
- **El menú del título cabe en cualquier pantalla** (lo pidió el usuario: «CRÉDITOS se sale de la pantalla» a 2340×1080):
  con `Datos.CAL` la separación de las filas es 0, pero el alto se repartía descontando `TIT_SEP` de más, así que el menú
  medía 340 px en un hueco de 240 y CRÉDITOS acababa 70 px fuera de la escena. Ahora la fila se reparte el hueco de verdad
  (`_menu_titulo`), la pastilla baja con ella y, si aun así no cabe, el bloque entero sube sobre el cielo (`_tit_cabe`,
  `_tit_fila_pon`): la escena mide 180 u y el lienzo del título 160. Medido: a 1080p el menú acaba en 960 con el fondo en
  960; a 4K, en 2028 con 2028.
- **START, SONIDO y el lema, con más contraste** (lo pidió el usuario): el relleno de START, MÓVIL y SONIDO pasa a casi
  negro y opaco (alfa 0,9) con el canto blanco a 0,8, y el lema, a `#eaffee` con contorno oscuro simétrico. Medido en los
  píxeles: canto/relleno 17,5:1 a 1080p y 17,3:1 a 4K; el lema sobre su contorno, 19,9:1 y 18,8:1 (antes, 3,3:1 sobre la hierba).
- **`tests/titulo_ui.gd` a 960×540, 1080p y a 4K** (`tools/tests.py` lanza las tres filas, `titulo_ui-540`,
  `titulo_ui-1080` y `titulo_ui-4k`, y Xvfb se abre al tamaño de la ventana que pide la fila): además del centrado, mide
  que el menú no se sale por abajo ni se sube encima de START y SONIDO, que el rótulo está dentro de la escena y el
  contraste de START y del lema. 0 fallos en 720p, 960×540 (el menú acaba en 444 con el fondo en 444, y el canto de START
  queda a 14,1:1), 1080p y 4K. El contorno del lema ahora es una sola pasada centrada (1.61.2).

## 1.61.0 · El día se guarda solo, y la partida dañada se recupera

- **Autoguardado al cambiar de día** (lo pidió el usuario: «evita que un jugador pierda una tarde de cultivo»). `new_day()`
  llama a `autoguarda()` (`juego.gd`) al final, con el mismo guardado de siempre: a un `.tmp`, se relee entero y se cambia de
  nombre, y la anterior pasa a `.bak`. En las pruebas (`oraculo`) no escribe: cada suite mira su propio archivo.
- **La partida dañada se recupera y se dice.** `load_save()` deja en `aviso_carga` qué pasó: `bak` (la principal no valía y
  se ha cargado la copia anterior), `arreglada` (venía de otra versión y `repara_partida` la ha dejado válida) o `rota` (no hay
  nada que leer). El título lo cuenta una vez, antes del menú (`aviso_carga_txt`), en vez de empezar de cero en silencio. Un
  JSON cortado, que antes se saltaba sin copia, también queda en `partida.rota.json`.
- **El inglés, completo** (lo pidió el usuario: «completá el inglés de las 957 cadenas que faltan»): en `strings.csv` no
  queda ninguna fila sin la tercera columna. Eran 511 (el CSV tiene campos con saltos de línea y el recuento por líneas daba
  957): 78 son texto que se ve y se ha traducido uno a uno (el aviso de privacidad, la reforma de KAIA, el dispensario, el
  camarote, la acidez y el abono, la prensa, el Ice Hash, las notas de los locales, los tres avisos de la partida guardada…) y
  433 son identificadores de sprites, mapas y flags (`BANCO_TIA`, `floorC`, `neonH`…) que en inglés se quedan igual. Los
  marcadores `{n}`, `%s` y `%.1f` siguen intactos en cada fila; `i18n.py faltan` da 0.
- **Pruebas:** `tests/autoguardado.gd`, 17 comprobaciones, 0 fallos (el día nuevo guardado con su día y su hora; con `oraculo`
  no escribe; la `.bak` cuando la principal está dañada; la de otra versión arreglada; sin nada que leer, la copia y el aviso;
  la buena, sin aviso). `saltar` 25/0, `copia` 9/0, `reloj` 17/0, `calendario` 56/0, `tienda` 47/0 y `retencion` 45/0.
  Batería entera con Xvfb: 160 filas, 0 fallos (incluidas `capui-es` y `capui-en`, 12 pantallas y 0 cortes cada una, y
  `dialogo_lineas`, 638 páginas).

## 1.60.0 · Cada club con su planta, y un ascensor de verdad

- **Las 258 fuentes del arte, en carpetas por categoría** (lo pidió el usuario: «movéme las 258 fuentes de art/procesado a
  subcarpetas por categoría, actualizá las referencias y pasá la batería»). `art/procesado/<grupo>` pasa a
  `art/procesado/<categoría>/<grupo>` con las mismas nueve categorías del catálogo (personajes 39, cultivo 24, edificios 84,
  interiores 52, tiles 18, objetos 18, fondos 3, ui 8, vfx 12), sin renombrar ningún grupo ni tocar el atlas. El mapa queda
  en `art/procesado/categorias.json` y lo leen `tools/sprites/procesado.py` (las herramientas de Python) y
  `tools/sprites/procesar.js` (el atlas, que sigue usando la clave `<grupo>/<sprite>/<dir>/<NN>` sin la categoría).
  `tools/ordena_arte.py --comprobar` dice si algo quedó suelto; hoy, 0. Las referencias de las 25 herramientas están al día
  (literales y las que reciben el grupo por variable).
- **El ascensor del Ensanche tenía su fotograma en el atlas pero no su fuente**: al reconstruir el atlas desde
  `art/procesado` desaparecía (`ocio-alto/ascensorP`). Se recuperó del atlas a
  `art/procesado/interiores/ocio-alto/ascensorP/unica/00.png`; el atlas reconstruido ya da los mismos 3.049 fotogramas y las
  mismas claves.
- **`obj:ascensorP`, declarado en el manifiesto** (lo pidió el usuario: «arreglá el aviso del manifiesto… añadilo y comprobá
  que el cubre reconstruido sale entero»). `ocio-alto` de `art/manifest.json` lo añade a su `cubre` (con su `ajuste_por_sprite`
  en `exacto`, como `humidor` y `papelE`) y `ascensorP` entra en los `objetos` de `art/inventario.json`, que es de donde
  `validar.js` saca la cobertura; `tools/sprites/referencias.js` lo añade también al inventario que genera, porque lo pone
  `montar_accesos` en los clubs y no está en `MAPS` al cargar. El atlas reconstruido en un directorio aparte sale entero: los
  mismos 3.049 fotogramas, los mismos `anims` y `celdas`, y el `cubre` igual al de `godot/arte/atlas.json` (1.202 nombres,
  `obj:ascensorP` → `ocio-alto` incluido). `validar.js` da las mismas 970 marcas de antes del cambio (la cobertura del
  inventario está desfasada desde antes; ninguna es del ascensor): 0 nuevas.
- **Pruebas:** la batería entera, 157 filas, en verde (0 fallos), y el atlas reconstruido en un directorio aparte con las
  mismas 3.049 claves que `godot/arte/atlas.json`.

- **El catálogo del arte, ordenado por categoría y nombre** (lo pidió el usuario: «ordenar todos los tiles, todas las
  imágenes, todos los recursos por carpetas, pero por nombres… para poder mejorarlos en calidad, nitidez y detalle»).
  `tools/catalogo_assets.py` lee `godot/arte/atlas.json` y clasifica sus 258 celdas y 3.049 fotogramas en diez
  categorías —personajes (39 celdas), cultivo (24), edificios (84), interiores (52), suelos y tiles (18), objetos (18),
  fondos (3), interfaz (8), efectos (12) y otros (0)—, sin tocar ninguna ruta del juego. Escribe `docs/ASSETS.md` con
  la tabla de cada categoría (nombre, píxeles, animaciones, fotogramas, nombres de uso y carpeta fuente),
  `art/catalogo/indice.json` con lo mismo para herramientas, y una hoja PNG por categoría con el primer fotograma de
  cada animación y su nombre debajo, para revisar el arte de un vistazo antes de mejorarlo. Todas las celdas tienen su
  fuente en `art/procesado/<nombre>`.

- **Las seis salas de los clubs, cada una con sus medidas y su distribución** (lo dijo el usuario: «El club de Ribera Verde y
  KAIA siguen midiendo 16 × 10… Quiero medidas y distribución propias de verdad en cada club»). Las salas se copiaban la
  planta: 16 × 10, la barra arriba a la izquierda, las islas en el mismo sitio y el billar en la misma esquina. Ahora cada
  club tiene la suya, hecha y comprobada por `tools/clubes.py`: Kalea 15 × 8 (el pequeño, dos islas y el billar a la
  derecha), Ribera Verde 14 × 11 (estrecha y larga, la barra y el dispensario a la derecha, tres islas y el billar al fondo),
  Itsaso 17 × 11 (la más grande del puerto, con la red y el timón de pared y el billar al fondo), La Fundición 19 × 10 (la
  barra a la derecha, los engranajes y la diana en el centro, el billar a la izquierda), KAIA 18 × 10 (la barra a la derecha,
  la gramola junto a la puerta de la sala de cultivo y el billar abajo) y el Ensanche 22 × 12 (el más grande, con el ascensor
  en su pared). El script escribe la planta y todo lo que cuelga de ella: las salidas, las puertas de dentro (el almacén y el
  cuarto de atrás o la sala de cultivo), la gente del club y su rutina, y las piezas de ORDENAR EL LOCAL; y avisa si algo no
  cabe o si no se llega a algún sitio. La sala de Ribera Verde ya no tiene la librería: con la barra, las tres islas y el
  billar no quedaba sitio.
- **El ascensor, con su sprite** (lo dijo el usuario: «el ascensor del Ensanche es la puerta metálica del taller… quiero un
  sprite de ascensor en condiciones»). `ascensorP` es un sprite nuevo, dibujado a mano en `tools/sprites/a-mano/ascensor.py`
  (32 × 48, de frente): las dos hojas de acero cepillado con la junta en el medio, el umbral, el visor del piso con la flecha
  de subir encendida y la de bajar apagada, la placa del botón y el remate de latón. Va en la pared del Ensanche (20, 1) y en
  la del reservado; la puerta metálica del taller (`puertaM`) ya no se usa para el ascensor.
- **El reservado del Ensanche, a su medida**: `club-ens-2` pasa a 14 × 10, con su barra, dos islas, la gramola y las plantas
  del mismo estilo; el ascensor lo pone `montar_accesos` en su pared.
- **Lo ordenado en las salas de antes, a su sitio**: como las salas tienen otra planta, la primera vez que se abre una partida
  de una versión anterior lo que estuviera movido en los clubs vuelve a su sitio de serie (`S.colv`, en `migrate`).
- **Pruebas:** `tests/clubes_acceso.gd`, de 137 a 146 comprobaciones, 0 fallos (las seis salas con su medida de `SALAS`,
  ninguna igual a otra, ninguna con la misma planta, y el ascensor `ascensorP` arriba y abajo); `tests/solapes.gd` en 74 (0
  solapes en 70 mapas, también en las seis salas y en el reservado).
- **Los topes de `tests/perf.gd` suben y la fila falla si se pasan** (lo pidió el usuario: «pon umbrales de rendimiento en
  tests/perf.gd: ms por fotograma, memoria y arranque, para que la suite falle si se pasa, y dime qué cifras da hoy»). Las
  diez medidas se comparan con un tope y la suite sale con 1 si alguna se pasa (`LIM`, `tope()`, «perf: 10 límites, N
  fallos», y los `FALLO límite …` también en el `.md`). Los de tiempo van con holgura sobre una corrida cargada, que es el
  peor caso normal (la batería en paralelo daba 70,85 ms por fotograma con el tope de 50 y la fila salía en rojo): arranque
  2000 ms, calle 150 ms por fotograma y 250 ms de proceso, carpa g150 250 ms de proceso; memoria 384 MB al arrancar y 512 MB
  al final, +10 % de la 1.ª a la 4.ª vuelta; 200 draw calls y 2 redibujos. Cifras de hoy, sola / cargada: arranque 290 /
  628 ms, calle 21,2 / 70,9–82,0 ms por fotograma y 42,5 / 106,6–121,9 ms de proceso, 83,4 draw calls y 1,0 redibujos, carpa
  51,8 / 109,6–142,8 ms de proceso con 71 draw calls, memoria 130,9 MB al arrancar y 144,9 MB al final (+0,0–0,1 %). La fila
  `perf` de `tools/tests.py` en verde, sola y con seis procesos de carga (`/tmp/perf-topes1..3`).
- **El texto de las filas de los menús, centrado por la letra y no por su caja** (lo dijo el usuario: «el texto no está
  centrado en los botones… tiene más aire de un lado»). Las pastillas del título ya se centraban por la tinta de la H; ahora
  también cada fila de START, OPCIONES, el combate, la tienda, la Genoteca, la mochila, el objetivo y las preguntas, y su
  número de la derecha: la línea base va al centro de la tinta de la mayúscula. Lo pinta `TxtFila`, un nodo de una sola pieza
  que reserva su hueco y dibuja la letra con su sombra, y recorta con puntos lo que no cabe. Antes el texto caía 3,5–5,5 px
  alto: en una fila de 44 px, 5 arriba y 16 abajo; hoy 11 y 11, con medio píxel de diferencia. La caja del combate ya no mide
  44 u fijas: toma el alto de sus filas y su margen (aire 37/35 px arriba y abajo, antes 18/28) y con dos opciones sale corta,
  sin el hueco de debajo.
- **Pruebas:** `tests/capturas_ui.gd` mide en la imagen pintada la tinta de la primera mayúscula de cada fila y falla si no
  está en el centro (tope 2,2 px); con el código de antes daba 35 cortes. `capturas_ui` 12 pantallas, 0 cortes en castellano
  y en inglés; `titulo_ui` 4 botones, 0 fallos.

## 1.59.0 · Cada club con sus medidas, y el premium con dos pisos y ascensor

- **El portal y la recepción, a la medida de cada club** (lo pidió el usuario: «que el portal y la recepción no midan lo
  mismo en todos los clubs: que cada club tenga sus propias medidas, además del estilo»). Fuera las medidas iguales para
  todos: `ACCESO` en `calle.gd` da a cada club su portal y su recepción —su ancho, su alto, en qué columna va la puerta y
  de qué lado la ventanilla y la puerta de la sala—, y `portal_geo`/`rec_geo` colocan el timbre, la puerta de dentro, la
  ventanilla, el camarero y la salida en su sitio. De Ribera Verde a KAIA: 5 × 4 y 9 × 7 en la asociación, 4 × 4 y 7 × 6 en
  Itsaso, 6 × 5 y 11 × 8 en La Fundición, 4 × 6 y 7 × 9 en Kalea, 7 × 5 y 13 × 8 en el Ensanche y 6 × 4 y 10 × 7 en KAIA.
  El estilo del suelo y de las paredes sigue siendo el de cada club. Las salas ya tenían cada una su tamaño y su
  distribución (de 15 × 8 a 20 × 10, con sus sofás, su billar y su barra en otro sitio).
- **El club premium, con dos pisos y ascensor** (lo pidió el usuario: «tiene que haber uno con dos pisos y ascensor, el
  premium premium»). El CLUB ENSANCHE tiene el ascensor en su pared (13, 1) y, arriba, su reservado (`club-ens-2`, 12 × 9,
  hecho al entrar como el portal): la barra, los sofás, el tocadiscos y las plantas del mismo estilo. A en el ascensor sube
  y baja (`_sube`/`_baja` en `montar_accesos`, `puertaM` en `_ol_acceso_club`), y la luz de la sala es la suya (`_luz_local`).
- **El camarero, donde esté su ventanilla.** `build_ents` lo pone en la casilla que guarda la recepción (`_por`), no en un
  4, 2 fijo.
- **Pruebas:** `tests/clubes_acceso.gd`, de 72 a 137 comprobaciones, 0 fallos: las medidas de cada club (y que no hay dos
  iguales), el timbre, la ventanilla, el camarero, la puerta de la calle a su casilla, la salida de la sala a la suya, el
  recorrido entero y el ascensor del premium, ida y vuelta. `tests/obras.gd` sigue en 56 y `tests/solapes.gd` en 73 (0
  solapes en 69 mapas).

## 1.58.0 · El acceso a los clubs por niveles: la calle, el portal, la recepción y la sala

- **Cuatro niveles para entrar en un club** (lo pidió el usuario: «yo quería varias puertas de acceso, rollo entras desde
  la calle a un portal, desde ese portal tienes un timbre, que entras a otra sala donde ya hay una ventanilla, ya hablas
  con el encargado, camarero que haya en ese momento y ya puedes entrar»). Cada club con carné —Itsaso, La Fundición,
  Kalea, Ensanche y la asociación de Ribera Verde— y KAIA tienen ahora su portal y su recepción, hechos al entrar
  (`mapa_portal`, `mapa_rec` y `montar_accesos` en `calle.gd`, como el garaje): la puerta de la calle lleva al portal, con
  la placa del club con el timbre en la pared; el timbre abre la recepción, con la ventanilla, el cartel de las normas y el
  camarero detrás; y de la recepción, con el carné, se pasa a la sala. La salida del club ya no da a la calle: da a la
  recepción. El portal mide 5 × 4 y la recepción 9 × 7, con el suelo y las paredes del estilo de su club.
- **El carné, en la ventanilla.** La puerta de la calle ya no lo pide: solo el capítulo. Lo pide el camarero de la
  recepción (`talk_vent` en `movil.gd`), y sin él la puerta de la sala no se abre (`_ol_acceso_club` en `venta.gd`).
  El camarero sale como portero o portera según el club (`NPCDEF` no lo trae: lo pone `build_ents` solo en `rec-<club>`).
- **KAIA y la asociación.** KAIA entra por su portal como los demás, sin carné (es tuya), y la asociación conserva la
  visita del día y la llegada de Delroy, que ahora ocurren al entrar en la sala desde la recepción (`entra_aso`).
- **Pruebas:** `tests/clubes_acceso.gd` (72 comprobaciones, 0 fallos): el portal y la recepción de cada club, la puerta
  de la calle que lleva al portal, la salida del club a la recepción, el timbre, el camarero detrás de la ventanilla, el
  carné en la ventanilla y el recorrido entero, ida y vuelta.

## Escenas dirigidas: la redada y el embargo

- Quinta y sexta escenas con las mismas primitivas (`escena_npc`/`escena_ruta`/`escena_camara`). La redada
  (`raid_event`, `godot/src/trama.gd`) deja de contarse solo con el piso quieto: si estás en casa, un fundido y dos
  agentes entran por la puerta, cruzan el salón hasta la fila de las carpas con la cámara en uno de ellos, y se
  quedan ahí mientras se cuentan las plantas, los esquejes y la multa; al acabar se van y la cámara vuelve al
  jugador (`escena_redada`, que devuelve sus entidades para quitarlas). Las dos comparten el mismo `escena_visita`
  (entrar, cruzar y, si vuelven, salir), para que la cámara se trate en un solo sitio. Fuera de casa (la calle, el camarote) no
  monta a nadie, y el estado se cambia antes, como siempre.
- El embargo de Toño (`embargo`, pasados tres plazos) también se ve: entra con su hombre por la puerta del piso,
  llega al fondo del salón, espera y sale con lo que se lleva, con la cámara en él y de vuelta al jugador
  (`escena_embargo`). La carpa ya está fuera del mapa cuando empieza (la quita `embargo_aplica`, sin tocar su
  orden): la escena cuenta el viaje.
- Pruebas `tests/escena_redada.gd` (12 comprobaciones, 0 fallos) y `tests/escena_embargo.gd` (14 comprobaciones, 0 fallos): los
  dos agentes/Toño en el mapa, la cámara en ellos y de vuelta, el camino de verdad hasta la fila 4 y la vuelta a la
  puerta, las entidades fuera al terminar, lo que se llevan y que fuera del piso no se monta la escena.

## Escenas dirigidas: la placa de la tía y Molina

- Tercera y cuarta escenas con las mismas primitivas (`escena_npc`/`escena_ruta`/`escena_camara`). La placa del
  banco de la tía (`bt_fin`, `godot/src/bancotia.gd`) ya no se cuenta solo en el texto: Delroy entra en el cuarto
  de atrás, cruza hasta la pared de arriba y cuelga la placa delante de ti, con la cámara en él; hasta que la pone,
  la pared está vacía. La charla de cierre y la suya van con él delante y, al acabar, se va y la cámara vuelve al
  jugador (`escena_placa`, que devuelve su entidad para quitarla; fuera del cuarto no monta a nadie).
- La primera vez que el sargento Molina habla contigo en la plaza (`talk_molina`, `godot/src/trama.gd`) cruza la
  plaza andando hasta la fila de delante del jugador, con la cámara en él, y entonces habla; antes se quedaba
  plantado en su casilla. Solo la primera vez: después ya no se mueve (`S.flags.molina1`).
- Pruebas `tests/escena_placa.gd` (17 comprobaciones, 0 fallos) y `tests/escena_molina.gd` (15, 0 fallos): la
  cámara en él y de vuelta al jugador, el camino de verdad (no el salto al final), la placa que no está hasta que
  la cuelga, la entidad fuera al terminar, los textos y que fuera de su mapa o la segunda vez no mueve a nadie.

## Escenas dirigidas: Delroy viene a tu encuentro

- Segunda escena con las mismas primitivas (`escena_de`, nueva en `godot/src/calle.gd`, busca el NPC de verdad del
  mapa por su id en vez de crear uno). Al entrar en la asociación la vez en que Delroy puede revelarse
  (`entra_aso`, `godot/src/nave.gd`), ya no se queda quieto junto a la foto de la tía esperando a que vayas tú: se
  acerca andando, la cámara se fija en él, y entonces habla.
- Prueba `tests/escena_delroy.gd` (9 comprobaciones, 0 fallos).

## Escenas dirigidas: el robo de Darko, en movimiento

- Lo pidió el usuario: «escenas en el propio mapa programadas como historia», «RPG clásico con movimiento». Hasta
  ahora toda la historia era solo texto (`say`/`talk`); el robo de Darko decía «te despierta un portazo» sin que
  nadie se viera. Primitivas nuevas en `godot/src/calle.gd` para contar algo moviendo gente por el mapa, sin que el
  jugador tenga mandos mientras dura (ya está dentro de `run()`):
  - `escena_paso(e, x1, y1)` / `escena_anda(e, x1, y1)`: una entidad anda, casilla a casilla en línea recta, con la
    animación de siempre; manual (no depende de `update_ents`, que con `Datos.oraculo` no se llama nunca, así anda
    igual en el juego de verdad y en las pruebas).
  - `escena_camara(e)` / `escena_camara_jugador()`: la cámara se fija en una entidad en vez de seguir al jugador
    (`CAM_FOCO` en `mundo.gd`, leído por `camara()` en `pinta.gd`).
  - `escena_npc(id, x, y, look, dir)` / `escena_quita(e)`: un NPC que no vive en ese mapa se añade a `ents` solo
    para la escena y se quita al terminar.
- El robo de Darko (`robo_darko`, `godot/src/policia.gd`): tras el portazo, Darko entra por la puerta del piso, la
  cámara se fija en él, cruza hasta donde duermes, se cuenta lo robado, y se va por donde vino antes del SMS; la
  cámara vuelve al jugador. El dinero y la flor que se lleva, igual que antes.
- Prueba `tests/escena_robo.gd` (13 comprobaciones, 0 fallos): antes y después de la escena Darko no está en el
  mapa y la cámara sigue al jugador; el robo se ejecuta sin bloquearse; el dinero y la flor bajan lo esperado; el
  texto del portazo y el SMS salen; `escena_anda`, aislada, pasa de verdad por la casilla intermedia (no salta de
  golpe al destino) y llega a donde toca.

## La vida en la calle y en los locales

- Lo pidió el usuario: «no hay más cosas que mejorar… más humanamente, detalles». La gente estaba plantada en su
  casilla a las tres de la mañana igual que a mediodía. Ahora cada uno tiene su hora: `D.RUTINA`, de
  `tools/rutina.py`, y la lógica en `godot/src/rutina.gd` (entre `ciudad.gd` y `hilo.gd`), siempre con `Datos.CAL`.
- Rutina por tramos (`RUTINA.npc`, por `"<mapa>|<id>"`): fuera de todos sus tramos el muñeco no está, y dentro de
  uno se pone en su casilla mirando a donde toca (`rutina_pos`, `rutina_ok` desde `npc_cond`, el recolocado al final
  de `build_ents`). Si al montar el mapa esa casilla ha dejado de estar libre, se coge la más cercana que valga
  (`_casilla`), así que ni los hitos de las plazas ni los muebles del estilo del club dejan a nadie encima de algo.
- Los seis negocios abren y cierran (`RUTINA.neg`): la panadera enciende el horno a las 6:30 y está en el mostrador
  de 7:00 a 14:00; el del taller, en el elevador por la mañana y en el foso por la tarde, y de 13:30 a 15:30 se va a
  comer al club de su pueblo (un tramo con `map`, que lo saca de su local y lo mete en el otro mapa, `rutina_npcs`);
  el tabernero prepara la cafetera a las 10:00 y abre la barra a las 11:00; el lavadero, la quesería y la lavandería,
  con su turno de mañana y de tarde. El local es tuyo, así que entras con tu llave a cualquier hora, pero fuera del
  horario sale el aviso de la persiana (`rutina_neg_txt`, `rutina_neg_abierto`, el toast de `entra_local`).
- Los socios de cada club se sientan, se fuman uno y se van (`RUTINA.npc` de los `cg*`, con `fuma`): `cg1` en el sofá
  de 12:00 a 17:00 y luego de pie en la vitrina, `cg2` por la tarde-noche y `cg3` a mediodía; de madrugada el club se
  queda vacío. Sentado, lo que dice es otra cosa (`rutina_fuma` en `talk_gente_club`).
- Cuatro corrillos de dos o tres vecinos que se paran a hablar entre ellos a la caída de la tarde, cada uno con sus
  frases (`RUTINA.corrillo`, `rutina_talk`), y siete tandas de gente de más a primera hora y a la salida, repartidas
  por el mapa (`RUTINA.punta`).
- Las casillas no se escriben a mano: `tools/rutina.py` parte de un ancla (un mueble del mapa o la casilla del propio
  muñeco), busca la casilla libre más cercana dentro de lo que se anda y no repite ninguna.
- Fuera `tests/historia.gd`, la última prueba contra el HTML, congelado en la 1.37: sus 91 diferencias no eran fallos,
  eran lo que Godot lleva de más. `tests/historia.json` se queda, que lo lee `tests/ftue.gd`.
- Repaso tras la revisión por ataque (siete hallazgos, cuatro graves):
  - **El reloj.** Un día son ocho minutos de verdad, así que la rutina no puede aplicarse solo al entrar al mapa: con
    `tick_minute` (en `rutina.gd`, sobre el de `granja.gd`), en cuanto cambia el conjunto de tramos de este mapa
    (`rutina_firma`) se rehace la gente en el sitio, sin salir ni volver a entrar. El corrillo de las 19:00 aparece
    delante de ti y a las 22:00 se va solo.
  - **Los socios se sientan de verdad.** Antes se quedaban de pie al lado del sofá mientras el diálogo decía
    «siéntate»: ahora el tramo lleva su ancla (`anc`, `sent`, `sd`) y el muñeco va EN la casilla del asiento, con el
    dibujo de sentado del protagonista (`_sentado` en `pinta.gd`, de `_pj_sentado`, con `SENT_GEO`,
    `piernas_sentado` y el taburete). Hablarle, sentarte tú al lado o que no te deje su sitio: como con cualquiera.
  - **Y por eso ya no pisa ORDENAR EL LOCAL.** La casilla del asiento se busca en el mapa ya montado (`_asiento`),
    no en los datos: si mueves el sofá, el socio se sienta donde lo hayas puesto.
  - **Nadie sella un paso.** Al elegir casilla, tanto el generador (`alcanza`, `primera`, con las semillas del mapa)
    como el juego (`_casilla` con `_alcance_pj`, que mira el mapa en vivo con su atrezo) comprueban que ocuparla no
    deja ninguna otra casilla sin acceso. Los sentados, además, no quitan paso: están sobre su mueble.
  - **El horario no miente.** `abre`, `cierra` y `pausa` salen de los tramos del empleado (ya no se escriben a mano),
    así que la persiana y quien está dentro dicen lo mismo; a la hora de comer el aviso dice cuándo vuelve, con el
    nombre del negocio (`rutina_neg_abierto`, `rutina_neg_txt`). Fuera `rutina_neg_de`, que no lo llamaba nadie.
  - **Las horas punta se notan.** Cuatro o cinco personas por tanda en vez de una o dos, y al pararles dicen lo de su
    hora y su sitio (`RUTINA.punta.charla`, `rutina_talk`), no la frase de relleno.
  - **En inglés también.** Los veintisiete textos nuevos, en `godot/i18n/partes/rutina.csv`.
- Prueba `tests/rutinas.gd` (622, antes 488): además de lo de arriba, el reloj corriendo dentro del mapa, que la
  gente de la rutina no quita acceso a ninguna casilla en dieciséis mapas y horas, el socio siguiendo a su sofá
  cuando se mueve, la hora de comer de cada negocio y las frases de la punta.
- Lo que ya comprobaba: cada muñeco, a la hora media de cada tramo, en una casilla libre, alcanzable
  andando y sin nadie encima; los horarios de los seis negocios; el panadero de día y no de noche; el del taller
  comiendo en el club; los socios sentados, de pie y fuera; los corrillos y la punta solo en su franja; y los de
  siempre, a cualquier hora.

## La destreza en el gesto de cultivo

- Lo pidió el usuario: «cómo podríamos mejorar la experiencia de juego». El plano de detalle de cada acción (1.54) se
  veía pero no se jugaba: A solo lo cerraba antes de tiempo, así que regar, abonar, esquejar o cosechar daban siempre
  lo mismo. Ahora el gesto se hace mejor o peor y el resultado lo nota la planta.
- Cuatro gestos llevan pulso (`GESTO_PULSO`, `GESTO_VENT` en `src/trama.gd`: regar .55, abonar .5, esqueje .5 y
  cosechar .6, con una ventana de ±.11 del gesto). Debajo del plano de 144 × 96 sale una barra con su ventana en verde
  y un cursor que corre (`_pulso_rects` en `src/eventos.gd`); A marca el momento y el gesto sigue (ya no lo corta), B
  lo deja. De ahí sale `gesto_nota`: 1 si cae en la ventana, 0 si no, .5 si no se pulsa, que es lo neutro: quien pasa
  de largo juega como antes.
- `Cultivo.pulso_mult` (`PULSO` = .96 · 1 · 1.08) la convierte en juego: regar bien da +2 de salud y a destiempo −1;
  la dosis de abono se aprovecha más o menos (`p.fv`/`p.fq`, tope 1); el esqueje limpio deja −3 de salud en la madre
  en vez de −5, y el torpe −7; y la cosecha sale con más o menos gramos. Nada de esto se acumula: es por gesto.
- Con el oráculo del HTML (`J.oraculo`) y sin `Datos.CAL`, sin destreza: las cifras de siempre.
- Prueba `tests/pulso.gd`.

## La pantalla del móvil, bien planteada

- Lo dijo el usuario: «la app que ejerce de mapa está fuera de la pantalla, está en el chasis del móvil». La rejilla era
  de 3 × 3 fija y, con diez aplicaciones (Pisos, desde el primer envío por mar), la décima se pintaba por debajo de la
  pantalla, encima de la carcasa.
- Ahora la rejilla sale del número de aplicaciones (`mv_filas`, `mv_geo`, `mv_x` en `src/movil.gd`): las filas que hagan
  falta, el paso y el margen calculados para que todo caiga dentro de los 70 × 100 de la pantalla, y la última fila a
  medias, centrada. Con cuatro filas o más, el tiempo de fuera deja el centro y se va pequeño a la barra de estado,
  que crece a 11 px con la hora, el icono del tiempo, los °C, la cobertura y la batería (`_barra_estado`); con tres
  filas o menos, todo sigue como estaba. ▼ desde la última fila llena baja al último icono.
- Prueba `tests/movil.gd` (32): con 4, 7, 9 y 10 aplicaciones, ni un rectángulo ni un sprite fuera de la pantalla.

# Cambios

## WordPress 1.7.8

- Plugin `landrace-hunters` 1.7.8 con el juego de la 0.85.0 (el bajo de Txomin, profesional y el doble de grande,
  con el cruce de micelios en la campana, y el sótano del piso con una sala para cada cosa).
- `descargas/landrace-hunters-1.7.8.zip` y `-ligero.zip` (`node tools/wordpress.js`), con la entrada de cambios
  del readme escrita para quien instala el plugin.

## 1.58 · Google Play (en curso, por fases del plan)

### El bajo de Txomin, profesional y el doble de grande (0.85, lo pidió el usuario: «el lugar donde está, en el sótano, las setas, en el sótano de la casa, debería de ser el mismo mapa o algo más grande, el doble de grande molaría, y mejor organizado todo, que sea el bajo de Txomin, donde ahí pues sea más profesional el cultivo de setas, que también se pueda cruzar micelios para crear nuevas variedades de setas»)

- **El mapa**, de 18 × 7 a **22 × 12** (126 → 264 casillas, más del doble), organizado en dos bandas separadas por un
  tabique con su hueco de paso (`tools/bajo_pro.py` → `MAPS["setas-g"]`): arriba, el obrador (armario de almacén,
  malla de secado, deshidratador y mesa de trabajo) y, con su suelo técnico, el laboratorio de Txomin (lavamanos
  de pedal, autoclave, estufa de incubación, campana de flujo, microscopio, balanza, contenedor de lo
  contaminado, extintor y botiquín, con el arte que ya tenía el banco de la tía); abajo, la nave de cultivo con
  **catorce estanterías de rejilla (28 bandejas**, antes 18), el pulverizador y la mesa de Ekaitz.
- La planta pasa a `MAPS["setas"]` de una vez, con el alto y las salidas, y la puerta del callejón se apunta a la
  fila de delante de la suya (`setas_grande` en `src/mundo.gd`, al entrar a cualquier mapa). Sin `Datos.CAL`, el
  bajo de antes.
- **Cruzar micelios en la campana** (`CEPAS.cruce`, `cruzar_micelios` en `src/setas.gd`): lo que la mesa no junta
  porque no está en el cuaderno, aquí sí, y lo que sale es una **cepa tuya**, con nombre propio en euskera, su
  forma, su color y sus números heredados de las dos (`S.setas.mis`, hasta 8 por partida; lo del cuaderno se
  sigue juntando en la mesa y lo que se repele, tampoco aquí). Las cepas propias entran en el cuaderno con las
  demás (`cepa_v`, `cepa_hay`, `cepas_ks`). Nada de método ni de dosis.
- Prueba: `tests/bajo_pro.gd` (24), y `tests/sotano.gd` al día.

### El sótano, una habitación para cada cosa (lo dijo el usuario: «usamos el mismo mapa, o sea, la misma habitación para poner tanto unos como otros… te dije que copiaras la sala, pero que una fuese una cosa y la otra fuese otra. Lo lógico y normal»)

- El mapa `sotano` servía a la vez para dos cosas: el cultivo de setas (la obra de `SOTANO`, fuera de Play) y
  la antesala de la sala fría. En Play, donde no hay setas, la habitación salía igual con sus baldas, el
  humidificador y la malla, y un solo texto para todo.
- **Ahora cada uso tiene su habitación** (`montar_sotano` en `src/salafria.gd`, llamada desde `enter_map`): el
  mapa de los datos es el sótano de las setas tal cual; con `Datos.PLAY` y la sala fría, la misma sala se monta
  como el trastero de delante de la sala fría: fuera `baldaS`, `humidS`, `secaS`, `deshidS`, `armS` y `mesaS`
  (`SOT_SETAS`), y dentro su atrezo (`FRIA.sot` de `tools/sala_fria.py`: la bajante, las cajas de la mudanza de
  la tía, dos cajones y el cubo con la fregona), todo con sprites que ya estaban en el atlas.
- Textos propios por objeto en `bt_obj`, y el menú de las bandejas del bajo (`_ol_setas`) ya no salta en el
  sótano de Play (`sot_play`).
- Pruebas: `tests/play.gd` § 6c (el atrezo en su sitio, ni un mueble de setas, los textos y cero solapes, que
  `tests/solapes.gd` no mide porque corre con `Datos.PLAY = false`) y `tests/sala_fria.gd` § 5b (sin Play, el
  sótano de las setas intacto).

### El bajo de Txomin, sin cobrar en Play (lo vio el usuario: «no se puede contactar en persona con él y tener acceso al bajo, pero te sigue cobrando los 400»)

- Una partida de la versión entera (`Datos.PLAY = false`, como la copia al máximo) podía traer el bajo de la
  Kale Zaharra alquilado. En la aplicación de Play no hay setas: Txomin no sale en el mapa (`npc_cond`) y la
  puerta no es tuya (`entra_local`), pero `setas_dia` seguía cobrando el recibo cada `RECIBO.dias`.
- **Al cargar la partida** (`_play_sin_setas`, al final de `migrate`): se suelta el bajo, la fianza vuelve al
  efectivo y el sótano se queda sin nada de setas (bandejas, lo tendido, lo seco, los panes y el ayudante);
  la sala fría sigue usando el sótano como antes.
- **Y por si acaso**: `setas_dia` no hace nada con `Datos.PLAY` y `recibos()` ya no lista el bajo.
- Prueba: `tests/play.gd` § 6b (siete comprobaciones; sin el arreglo, tres fallos).

### WordPress 1.7.7

- El plugin `landrace-hunters` rehecho con el juego de esta tanda (las 116 variedades): `descargas/landrace-hunters-1.7.7.zip` y el ligero.

### Genéticas actuales (lo pidió el usuario: «me refería a genéticas más actuales»; y después: «Si el linaje no está claro, no quiero genéticas inventadas ni nada»)

- **Una variedad moderna más** (`tools/catalogo3.py`, al final de `STRAINS`): la Lemon Tree (Lemon Skunk ×
  Sour Diesel), la única del grupo cuyo linaje está publicado sin discusión y cuyos dos padres ya están en
  el juego, así que la receta del juego es el linaje de verdad.
- **Catorce descartadas, y por qué.** La regla que puso el usuario manda: si el linaje no está claro, fuera.
  OG Kush (≈ Chemdawg × Hindu Kush), Granddaddy Purple (≈ Purple Urkle × Big Bud), Sunset Sherbet (≈ GSC ×
  Pink Panties), Do-Si-Dos (≈ GSC × Face Off OG), Original Glue (≈ Chem Sister × Sour Dubb × Chocolate
  Diesel) y Purple Punch (≈ Larry OG × GDP) tienen el linaje discutido o un padre que no está en el juego:
  meterlas habría sido inventarles la receta. GSC, Cherry Pie, Wedding Cake, Gelato y Forbidden Fruit sí
  tienen el linaje claro, pero cuelgan de una de esas, así que caen con ella; y las autoflorecientes GSC
  Auto, Gelato Auto y Wedding Cake Auto se quedan sin su padre de fotoperiodo.
- **Sin familia nueva**: con una sola variedad, la Lemon Tree va a la familia `skunk`, como sus padres.
- **Los números siguen saliendo de los padres**, con la misma regla que la tanda anterior, y la receta se
  comprueba contra las que ya había para que ninguna choque.
- **Contadores**: 116 variedades, 94 sin contar las autoflorecientes y 22 autoflorecientes.
- Textos nuevos traducidos (`godot/i18n/partes/catalogo3.csv`).

### Más descendencias en el catálogo: 115 variedades (lo pidió el usuario: «Ampliarlo»)

- **Once variedades reales más** (`tools/catalogo2.py`, al final de `STRAINS` para no mover los números de antes):
  seis cruces clásicos con su linaje publicado —Skunk Kush, Sour Cheese, Chocolate Haze, Critical Super Silver Haze,
  Amnesia Lemon y Sour Jack— y cinco autoflorecientes —Critical Mass Auto, Super Lemon Haze Auto, Pineapple Express
  Auto, Tangie Auto y White Russian Auto—. Nada inventado y sin criadores, bancos ni personas: todos los padres ya
  estaban en el juego.
- **Los números salen de los padres, no a ojo**: el THC de un cruce es la media de sus padres con tope 24, la cosecha,
  los días, la resistencia y el % índica también por media (los días a cuartos, el índica a múltiplos de 5), y el color
  y la hoja se mezclan; una autofloreciente baja 3 puntos de THC, rinde el 55 % y florece un día antes que su padre.
- **Enganchadas a todo lo que ya había**: receta por conjunto de hojas (`RECIPES`, `AUTO.recipes`), ficha en la
  CannaDex (`DEX`, `AUTO.dex`), nota en el diario de la tía (`DIARIO`) y familia en el RECETARIO (`FAMILIAS`), de modo
  que ninguna se queda sin motivo para cultivarla.
- **Contadores**: 115 variedades en total, 93 sin contar las autoflorecientes y 22 autoflorecientes.
- Textos nuevos traducidos (`godot/i18n/partes/catalogo2.csv`, 33 filas).

### El esquema de genealogía, con líneas a 90° (lo pidió el usuario: «todo el esquema bien hecho y sin líneas engorrosas? Un esquema con líneas a ángulos de 90°»)

- **Trazado ortogonal.** Las aristas de `docs/plano/genealogia/arbol.svg` ya no son curvas de Bézier: cada una sale
  del canto de su padre, dobla en ángulo recto por su canal y entra por el canto del hijo (`M … H … V … H …`).
- **Nodos de paso.** Las 61 aristas que saltan de generación ya no cruzan por encima de las fichas: se parten en
  carriles propios de 18 px en cada columna intermedia (`CAD`, `E`, `CAP_E` en `tools/genealogia_svg.py`), que entran
  en el reparto de filas como una ficha más.
- **Un canal por destino, en el orden de la columna.** El pasillo entre columnas se ensancha según cuántas líneas
  tiene que llevar (`PAS`, `PASO_C`), de modo que ninguna vertical se solapa con otra ni se cruzan de más.
- **Menos cruces.** El orden dentro de cada capa sale del baricentro por mediana con 16 pasadas alternas y las
  variedades que no cruzan con nadie bajan al fondo de su columna; los nodos de paso se alinean luego con sus vecinos
  para que las líneas salgan lo más rectas que deja su carril.
- **Un tono por padre** (`tono()`), dentro de la gama del plano, para seguir con la vista de quién sale cada línea.
- **Comprobado en el propio script**: 154 aristas en 638 tramos, todos horizontales o verticales y ninguno por encima
  de una ficha; si alguno lo estuviera, `python3 -I tools/genealogia_svg.py` falla.

### Más descendencias, no más landraces (lo pidió el usuario: «más que más landraces me refería a meter más descendencias no más landraces»; solo Godot, con `Datos.CAL`)

- **Cinco vías nuevas, ningún nombre de fuera.** El catálogo sigue en 104 variedades: lo que se amplía son las maneras
  de sacar variedad de lo que ya cultivas, de modo que cada partida acaba con genética propia que no está en ninguna
  lista. `tools/descendencia.py` → `DESC` y `GENETICA.ibl` en `datos/datos.json`, sin mover ni un número de los 104;
  toda la lógica en `godot/src/descend.gd`, estática y sin estado propio.
- **Corte de madre.** En el armario de las madres, GUARDAR ESTE CORTE apunta el fenotipo exacto de esa madre con nombre
  propio («Skunk #1 · corte 1») y la madre pasa a llamarse así en la vista. De ahí en adelante se mete madre DE UN CORTE
  GUARDADO, el corte no se gasta y cada esqueje sale idéntico: mismo THC, mismo porte, mismas rarezas. Hasta
  `DESC.corte.tope` (4) cortes a la vez (`S.cortes`, `corte_pon`, `corte_desc`, `madre_de_corte`). La madre que entra de
  un corte no sale hecha: viene a `DESC.corte.v` (55) % de vigor y solo una al día (`S.nave.ctd`), para que el corte no
  sea un repuesto gratis de la carpa de las madres.
- **Polinizar entre clones.** En un taco vacío del carro de esquejes, con dos esquejes pinchados de variedades
  distintas, uno hace de madre y otro de padre: `DESC.clon.sem` (3) semillas F1 y las dos líneas siguen vivas en el
  armario, así que no se pierde ninguna al cosechar. El cruce gasta los dos esquejes y solo cuaja uno cada
  `DESC.clon.dias` (1 día, `S.clonx`, `clones_espera`), de modo que no sale más barato que la mesa de cruces. Pasa por el
  filtro de la triploide como la mesa (`clones_ya`, `clones_cruce` en `granja.gd`).
- **S1, BX e IBL en el laboratorio de la tía.** Tercer trabajo de la cabina, TRABAJAR UNA LÍNEA TUYA, con las siete
  normas de siempre y sus días de ocupación (`DESC.<vía>.dias`: 3 el S1, 2 el BX y el IBL): **autofecundar** (gasta 2
  semillas y da 2, así que no multiplica; tope `DESC.s1.tope` de 2 por línea, `S.s1`; +2 en los cuatro genes de la
  línea y un nivel más de fijación en sus rarezas; no gana generación, es la misma línea más fijada), **retrocruzar con
  la madre** (variedad nueva con clave propia `"b" + b36(hash)` para no pisar la del cruce normal, nombre «<madre> BX1»,
  «BX2»…, numerado por madre para que ningún nombre se repita, y un 75-88 % de esa madre) y **fijar la línea** (dos selecciones seguidas de una línea ya en F4: pasa al tipo
  genético `ibl`, la sigma más baja de las ocho, y sus genes no bajan de 26). `bt_desc`, `bt_s1`, `bt_bx`, `bt_ibl`.
- **El recetario de la CannaDex**, con cinco vías más que no listan variedades porque las fabricas tú: el corte, el
  cruce entre clones, el S1, el BX y la IBL, cada una con lo que hay que hacer para sacarla (`dex_vias`, clave `mio`).
- **Ni landraces ni cruces comerciales nuevos.** Lo dijo el usuario para las landraces; los cruces con linaje publicado
  se quedan fuera porque su linaje no se pudo comprobar en fuentes desde esta sesión y el proyecto prohíbe inventar
  genética. Nada de método, dosis ni reactivos, como en la tetraploidia. Estudio en `docs/GENETICAS-AMPLIACION.md`.
- **Revisión por ataque**, con lo que salió de ella arreglado: el cruce entre clones ya no es gratis ni ilimitado, el S1
  no multiplica semillas ni lleva una línea al tope sin coste, la madre de un corte no repone la carpa de balde, el
  nombre de un BX no se repite, «Nada» en el taco vacío ya no pincha los esquejes igual y los días del laboratorio se
  leen de `dias` y no del campo de las semillas (`DESC.lab`, que no se usaba, fuera).
- Pruebas: `tests/descendencia.gd` (57, nueva), `tests/cortes.gd` (33, nueva), `tests/cannadex.gd` (56, con las vías).

### Una partida con todo al máximo (lo pidió el usuario: «mandame una partida actualizada con todo al máximo todo comprado y todo lo mejor»; solo Godot, con `Datos.CAL`)

- **La APK, firmada.** `bundletool build-apks --mode=universal` sin `--ks` no firma nada, así que el APK universal de
  la 0.84 salió **sin firma** y Android lo daba por «paquete no válido» al instalarlo. `tools/godot-aab.js` lo firma
  ahora cuando no hay upload key, con la clave de depuración fija de uber-apk-signer 1.3.0 (pública y la misma en cada
  sesión, de modo que una versión nueva se instala encima de la anterior y nadie pierde la partida), comprueba otra vez
  el `zipalign -P 16` y exige que `apksigner verify --print-certs` dé el certificado, o falla. Firma SHA-1
  `5d08264b44e0e53fbccc70b4f016474cc6c5ab5c`.
- **El generador de la partida al máximo.** `godot/tests/maxima.gd` no es una prueba: es la herramienta que la fabrica.
  Parte de `new_state()`, la rellena por áreas con las funciones del juego (`tests/max/cultivo.gd`, `historia.gd`,
  `negocios.gd` y `mundo.gd`), la pasa por `migrate()` y `partida_valida()`, comprueba 21 cosas al máximo (`_mira`), la
  escribe al disco y la vuelve a leer con `load_save()`, la carga de verdad con `enter_game()` y la deja exportada en el
  formato de COPIA DE SEGURIDAD (`cierra_partida`: `LH1.` + gzip, XOR y base64 con su suma) y en JSON:
  `descargas/partida-maxima.txt` y `.json`. 46 comprobaciones, 0 fallos · JSON 47.365 B · código LH1 12.837 B.
- **Qué lleva al máximo.** Cultivo: las tres carpas más grandes que caben en cada sitio con su mejor foco (15 plazas al
  tope de litros), extracción, intractor, goteo, el inventario entero, la caja empotrada, el arcón, el camarote y el
  salón. Historia: capítulo 8, deuda a 0, las 104 variedades descubiertas y fijadas en F4, los actos II a IV, las copas,
  los 27 logros, la revista con sus doce técnicas y la suscripción, el banco de la tía con sus seis colecciones y 9.999
  semillas doradas. Negocios: la nave comprada y equipada con sus cuatro mesas y las madres, la fase 2 de KAIA con ocho
  mesas, el muelle con sus cinco obras y los tres barcos, los seis locales con todas las mejoras, la presidencia, el
  bajo de las setas, Hiriburu y la plantilla. Mundo: 500.000 € en efectivo y 5.000.000 en la cuenta, los cuatro
  vehículos del concesionario en el garaje con seguro, impuesto y depósito lleno, la huerta ampliada con todas sus
  mejoras, confianza con toda la gente y los recados hechos.

### El cuadro con busto sin aire y las manos que cogen la revista (0.84, lo dijo el usuario: «se va demasiado arriba el texto y ese aire encima del Sprite del personaje queda mal» y «la animación de coger la revista como las manos que deberían de aparecer al agarrar deben estar hechas correctamente, no están bien»; solo Godot, con `Datos.CAL`)

- **La ficha, centrada cuando el cuadro da de sí.** Con busto, la ficha se anclaba siempre al pie del cuadro, así que
  en cuanto el texto pedía tres o cuatro líneas quedaba un palmo de aire muerto encima del retrato mientras el texto
  empezaba arriba del todo. Ahora el sitio de la ficha es el menor de los dos: el pie de siempre o el centro del cuadro
  (`y_pie`/`y_cen` en `_coloca`, `src/ui.gd`), de modo que el aire sobrante se reparte arriba y abajo. Las dos reglas
  empalman sin salto: en el límite el centro cae justo en el pie, y con el cuadro corto el busto sigue asomando por
  arriba con su saliente.
- **Sin escalones de dos píxeles.** Cuando al busto le faltaban unos pocos u para caber, el saliente dibujaba un
  escaloncito ridículo sobre el canto del cuadro. Ahora el cuadro da esos u de sí (`SAL_SUBE`, 8 u) y el busto cabe
  entero; el saliente se reserva para cuando asoma de verdad. El estirón deja hueco **par** por arriba y por abajo
  (`ceilf(RETRATO_M)`) y, cuando el hueco sale impar, el u que sobra cae **debajo** del busto y nunca encima, que es
  justo lo que queda mal. Pruebas `tests/retratos.gd` (488, con el caso de media página: sin escalón, el cuadro da lo
  justo y no más de `SAL_SUBE`, y el aire de arriba nunca mayor que el de abajo) y `tests/capturas_ui.gd` (12
  pantallas, 0 cortes: la ficha, al pie con el margen de la izquierda o centrada con el mismo aire arriba y abajo).
- **Las manos que cogen EL ESQUEJE, las del usuario.** El gesto de la revista ponía dos `gm-vacia` —los puños de
  pellizcar un billete— flotando sobre el papel, sin agarrar nada. Ahora la mano es **el sprite que mandó el usuario**
  (lo dijo él: «No usaste la imagen que te mandé» · «La de la mano, tal y como quería los sprites»), guardado tal cual
  en `tools/sprites/a-mano/fuentes/mano_revista.png` (40 × 49, celda `gs_rev_mano`): mano derecha de perfil con el
  pulgar hacia la izquierda, el dorso subiendo en diagonal y la manga granate saliendo por abajo a la derecha. Sale en
  dos piezas del mismo lienzo, para que casen al píxel colocadas en el mismo sitio (`_mano_rev` en
  `tools/sprites/a-mano/gestos.py` → `gs-rev-mano`, `gs-rev-mano-i`, `gs-rev-pulgar`, `gs-rev-pulgar-i`): el pulgar
  (columnas 0-9 de las filas 15-21), que va **encima** de la hoja, y todo lo demás, que va **detrás**. Como el fondo de
  la revista es opaco y ocupa el plano entero, la mano no se puede pintar debajo: se pinta encima **recortada** a lo
  que queda fuera del canto de la hoja (x < 14 y x ≥ 128), que da el mismo resultado —lo que cae en el papel queda
  tapado, «lo negro que pinté de la mano»— y el pulgar entero encima, con su corte recto justo en el canto («según
  sigues el dedo gordo para arriba, ya debería ser recto, para que coincida con el corte de la hoja»). Una mano en cada
  canto del número, lo más separadas que da la revista. Las del generador (`gm-rev`, `gm-rev-ab`, `pv-rev-0.png`) salen
  de `sprgen_gestos.py` y del manifiesto.
- **Y la animación, en su orden.** El número está en la mesa y las dos manos llegan a él **ya a la vista**, desde fuera
  y desde abajo, hasta pinzarlo por sus dos cantos; lo suben con un rebote corto al asentarlo, respira en la mano (una
  onda que vale cero en los dos extremos, sin salto al empezar a bajar) y al final lo **devuelven a la mesa**, de donde
  salió (`"revista"` en `_gesto_rects`, `src/eventos.gd`); antes la revista subía sola, las manos aparecían ya puestas
  y el número se quedaba a medio camino.
- **Un apaño de taller.** `llaves()` creaba sus carpetas en una línea comentada, así que `sprgen_gestos.py` solo
  escribía las llaves por tipo si ya existían de antes: al rehacer el atlas en un contenedor limpio se perdían las doce
  (`os.makedirs` descomentado). Con el atlas reempaquetado, los 46 rectángulos de `godot/arte/carpa.json` se reapuntaron
  por la huella de sus píxeles antes de volver a pasar `tools/carpa_hoja.py`.

### EL ESQUEJE con publicidad, noticias y sobre de regalo, la tetraploidia en el laboratorio y los dos rótulos dibujados (0.83, lo pidió el usuario: «molaría hacer banners de publicidad, no que sean solo texto, publicidad de Kiko por ejemplo, de algún Club, de la discoteca Gaua también por ejemplo, comercios locales .. también noticias del cannabis» · «Molaría implantar la tetraploidia en el laboratorio pero de alguna forma no tan complicada de explicar supongo» · «molaría que hubiese como un OpenDoc con una semilla dentro y como un paquetillo de regalo» · «Molaría hacer un sprite del título de la revista, como también molaría hacer un sprite del título del juego… Tiene que ser un título visual para poder utilizarlo en las fotos de publicidad»; solo Godot, con `Datos.CAL`)

- **Los anuncios, dibujados.** Las dos planas de anuncios de cada número ya no son texto suelto: cada anunciante del juego
  lleva su banner a mano (el growshop de Kiko, GROW IBARBIDE, los clubs, la discoteca GAUA, la lonja, la chatarrería, el
  molino y los comercios del barrio), con su recuadro, su reclamo y su letra pequeña (`ANU` en `tools/revista.py`, `rev_anu`
  en `src/revista.gd`, arte en `tools/sprites/a-mano/revista.py`). Rótulos y lemas, propios.
- **EL MUNDO DEL CANNABIS.** Una sección más con noticias de fuera de la comarca: dieciséis sucesos propios (aduanas,
  ferias, museos, cooperativas, congresos, la factura de la luz, reglamentos, analíticas, patentes, robos de bancos de
  semillas, copas y censos), uno por número, que no dependen de la partida y conviven con NOTICIAS DE LA COMARCA, que sí
  (`MUN` en `tools/revista.py`).
- **EL SOBRE DEL MES.** Grapado a su plana, el sobre de papel con `REG.n` semillas, dibujado a mano (`sobre` cerrado y
  `regalo`, el sobrecito de semillas, en `tools/sprites/a-mano/revista.py`): se despega al cerrar el número, y solo si se
  ha llegado a su plana, y las semillas van al banco (`REG`, `rev_sobre`, `rev_regalo`, `rev_reg_hay`, `rev_reg_visto`,
  `rev_reg_cobra`, `S.rev.reg`). Uno por número, no por ejemplar. La variedad del sobre **no** es la del mes: sale del
  catálogo del banco del PC (`rev_reg_ks`, `rev_reg_var`), nunca de las que se cazan, de receta, del banco de la tía ni
  autoflorecientes, para que el sobre ahorre el sobre y no se salte ninguna vía.
- **El despiece, rehecho** (lo dijo el usuario: «hay como pues que parece un kebab de hierba… No sé lo que quieres hacer con
  eso»): debajo de la ilustración, un recuadro de papel al sol con su pleca verde, la viñeta a su tamaño y los renglones del
  texto, en vez del bulto de antes (`rects_revista` en `src/revista.gd`); y la viñeta de la variedad del mes, que era ese
  bulto, se redibuja como la hoja palmeada de cinco foliolos con su surco (`vg_var`, `_foliolo`).
- **Repasado por ataque.** De la revisión salieron, arreglados: la estación de EL MUNDO DEL CANNABIS, que no pesaba (las dos
  ramas del filtro eran la misma: ahora las de otra estación solo entran si faltan, `rev_mun_de`); la tetraploidia, que
  marcaba la línea para siempre y podía dejar una receta sin poder cruzarse (ahora se deshace en el laboratorio,
  `bt_tetra_ls`/`bt_tetra_tira`, y el aviso dice que afecta a toda la línea, también a la semilla que consigas después); la
  línea tratada, que solo se expresaba en una de cada cuatro plantas mientras el cruce la bloqueaba al 100 % (la tetraploide
  ya no va por la probabilidad del nivel: la línea lo es entera, `rarezas_de`); y la guarda del rótulo del título, que
  medía 144 u cuando el sprite mide 164 (ahora sale del rótulo de verdad con su escala, `ajusta` en `src/ui.gd`).
- **El lector, a la medida de su texto.** Un texto corto dejaba la caja del lector con aire o a media pantalla la primera
  vez que se abría, y al segundo abrirlo salía bien (venía de antes de esta tanda). La columna de párrafos ya no estira la
  caja (`SIZE_FILL` en vez de `SIZE_EXPAND_FILL`) y, mientras el lector está abierto, se recoloca en cada fotograma, como
  ya hacía la revista: dentro del contenedor, un texto con corte de línea no sabe su alto hasta que el reparto le da su
  ancho, así que la primera medida salía mayor (`leer` en `src/ui.gd`; prueba `tests/pixel.gd`, 180 comprobaciones).
- **La mancheta nueva.** EL ESQUEJE se rotula con letras dibujadas por código (`tools/sprites/a-mano/rotulos.py`: barras de
  4 px en caja de 14 × 20, bisel con la luz arriba a la izquierda, contorno y sombra proyectada), con la cinta del artículo
  arriba, los filetes y el esqueje al lado; cabe en la caja de composición de la portada (100 × 36).
- **El rótulo del juego.** `tools/sprites/a-mano/titulo.py` dibuja el logotipo con esas mismas letras: LANDRACE HUNTERS en
  dos líneas doradas biseladas, con contorno, sombra proyectada y una hojita de siete foliolos a cada lado de la de abajo.
  Dos piezas en `godot/arte/titulo.png` + `titulo.json`: `logo` (164 × 46), que `_pinta_titulo` pinta centrado y a escala
  entera sobre la calle del fondo de la pantalla de inicio (`tit_art`, `_tit_logo`, `_tit_alto`, `_tit_fin` en `src/ui.gd`),
  y `logo-placa` (176 × 58), el mismo sobre su placa verde, para el gráfico destacado de la ficha de la tienda
  (`tests/capturas.gd`). Se centra el cuerpo de las letras, no el lienzo: contando la sombra proyectada el rótulo quedaba
  1 px escorado.
- **La tetraploidia en el laboratorio** (con CAL): la rareza `tetra` no sale sola, solo del laboratorio del banco de la tía.
  El frasco del reactivo se pide a la cuenta y da para varios intentos; cada intento gasta 2 semillas y un uso, la bandeja va
  a la estufa y a los días se ve si cuajó (cuaja, se queda por el camino o sale normal). La línea tetraploide da más THC,
  menos cosecha y va más lenta, y cruzada con una normal no cuaja semilla. **El juego no cuenta en ningún sitio ni el nombre
  del reactivo, ni concentración, ni tiempos, ni método**: solo el manejo seguro (armario de tóxicos, ficha de seguridad,
  guantes dobles, cabina, contenedor amarillo y etiquetas), y la prueba lo comprueba sobre el código (`TETRA` en
  `tools/revista.py`→`datos.json`, `src/bancotia.gd`, `Cultivo.tetra_linea`/`triploide`, `S.bt.tt`).
- Pruebas: `tests/tetra.gd` (nueva, 33 comprobaciones), `tests/titulo_ui.gd` (el rótulo cargado, centrado, a escala entera y
  sin pisar las pastillas), `tests/revista_vista.gd` 651 y `tests/revista.gd` 160.

### EL ESQUEJE, el maquetado a punto (lo dijo el usuario: «el maquetado de la revista debe de ser perfecto o casi, interlineado, entre párrafos, límites, margen y demás»; solo Godot, con `Datos.CAL`)

- **La rejilla de márgenes.** Cada hoja tiene su caja de composición: lomo 7 u, corte 9 u, cabeza 8 u y pie 12 u
  (`REV_M_INT`, `REV_M_EXT`, `REV_M_CAB`, `REV_M_PIE`, `rev_cols(der)`), y de ahí salen el texto, los filetes, las grapas y el
  arte. El margen de dentro es más estrecho que el de fuera, como en un pliego de verdad; en la portada, los dos iguales.
- **El interlineado, en la rejilla del lienzo.** El avance de línea es 1,30 cuerpos redondeado a un entero de píxeles del
  lienzo (`REV_LINEA`, `_rev_av`), así que todas las líneas de la plana caen en la misma rejilla y ninguna queda a medio píxel.
- **El aire entre párrafos, media línea.** El texto de la plana se parte en un `Label` por párrafo (`_rev_pon`,
  `lector_par`) y entre ellos va media línea (`REV_PARR`), no una entera en blanco: con una entera la plana se desarmaba.
- **En bandera, no justificado.** La columna de una plana es de unos treinta caracteres: justificada abría calles de
  espacios, y un bloque con saltos propios se estiraba hasta el canto en cada salto.
- **Los espacios que no se parten** (`_rev_nbsp`, en la presentación, no en los datos): entre la cifra y su unidad
  (10 %, 720 W, 25 L), antes del punto medio y detrás de las palabras de una o dos sílabas (de, el, la, con, por…), que ya no
  se quedan colgando al final de la línea.
- **El cuerpo, el mayor que cabe de verdad.** El ajuste se medía sobre `lector.size`, que crece con su contenido y no es el
  hueco de la plana: con el texto largo medía de más y la plana salía con la letra mínima y el pie con ▲▼ aunque sobrara
  media hoja. Ahora el hueco sale de la zona de la plana (`z.size.y * u`), la medida se repite los primeros fotogramas
  (`REV_FIT_N`, hasta que el reparto da su ancho a los párrafos) y `_coloca` corre mientras la revista está abierta.
  Las veinte planas del número pasan de 4,67 u a 5,7–7 u y ninguna hay que deslizarla.
- **Nada encima de la plana.** Con la revista abierta se esconde también el aviso (el del itinerario se quedaba encima del
  póster), no solo el HUD.
- **La variedad del mes, en dos bloques:** la ficha (nombre, mezcla y origen) y, con el aire de un párrafo, el comentario.
- Prueba `tests/revista_vista.gd`: 392 comprobaciones (218 antes), con `_maqueta()` — la caja en la hoja, cabeza y pie, el
  texto dentro de la caja, los dos márgenes, que cabe sin deslizar, el interlineado entero, el aire entre párrafos, el pie sin
  ▲▼, que el aviso no se pone encima y que con medio cuerpo más el texto ya no cabría.

Los siete ataques de la revisión, arreglados: el cuerpo de la revista ya no pasa por el suelo de la interfaz
(`fs_rev`, que respeta TAMAÑO DE TEXTO y el suelo propio `REV_CUERPO_MIN`; con el de `fs_txt`, en el móvil 7 u y
4,5 u daban lo mismo y la plana se quedaba con ▲▼); la medida del cuerpo converge (`REV_FIT_N`, `_rev_cu`, con
`Datos.PLAY` en el sello) y `_coloca` ya no fuerza la barra de deslizar; los espacios que no se parten, en dos
pasadas (`de la casa` dejaba suelto el «la»); el marco de las ilustraciones, por dentro de la caja; la cabeza de
la portada, `REV_M_CAB_POR` 4 u, que es donde sangra la mancheta; los filetes del pie, anclados por su propio
alto (`_rev_pie`: la última fila cae en la última de la caja, antes se salían 1 y 2 px); y la prueba mide el
avance de línea que de verdad se aplica (`rev_av`/`rev_fl` en `ui.gd`: el cuerpo que se pide no es el tamaño de
letra redondeado, y con 6,5 u a escala 3 salían 24 y 27).

### EL ESQUEJE, con el arte del juego

- Lo pidió el usuario: «lo lógico sería utilizar los sprites que ya tenemos disponibles en el repositorio del juego para hacer
  la revista». Las once ilustraciones de la revista (ocho de portada y de sección, `pt-*`, y las tres láminas del póster, `ps-*`)
  ya no se dibujan a mano: se montan con los sprites que el juego tiene en `godot/arte/atlas.png` + `atlas.json`, recortados y
  puestos sobre el papel, sin escalar (`atlas()`, `cel()`, `ajusta()` en `tools/sprites/a-mano/revista.py`).
- Y, como dijo el usuario («en el cultivo en las carpas, las plantas no son así»), las plantas son las de la **vista C de las
  carpas** (celda `carpa-c-plantas-a`: `planta-c-<porte>-<ancho>`, con el `2` para el vegetativo), no las de arriba de las mesas
  de la nave: `planta_c()` recorta su fotograma de alto y `tinte_cog()` pasa la rampa clave magenta de los cogollos al color de
  la variedad, como hace el motor; `planta_cabe()` elige el fotograma más alto que entra en el hueco.
- El reparto: la portada y la variedad del mes, la carpa por dentro (pared plateada, LED de 720 W, tres macetas de tela de 25 L y
  sus plantas); el taller, el equipo de la carpa (filtro de carbón, extractor, ventilador de pinza, depósito del goteo, garrafa)
  con una madre en vegetativo; la Copa, el cogollo premiado sobre el podio con dos del jurado; el mar, la caseta del pesquero
  sobre la ría; y la nave, el club, la comisaría y el mercado de la Ribera, con su gente. El póster, la planta a toda plana con
  su porte (índica baja y ancha, híbrida en medio, sativa espigada), de 104 × 80.
- `impreso()` pasa el negro de los sprites a la tinta de la revista (`#2b2a26`): en el papel no hay negro puro, y la prueba que
  busca huecos sin pintar sigue valiendo.
- La portada enseña los 62 px de abajo de la ilustración (`REV_POR_H`), que es donde están las plantas y el suelo, y el filete y
  el texto suben con ella: el titular y el reclamo más largos caben sin deslizar.
- Pruebas: `revista_vista` 218/0, `revista` 153/0, `paleta` 50/0, `fuentes` 39/0.

### EL ESQUEJE, con forma de A4: la hoja de pie, la doble página y el texto al hueco (lo dijo el usuario: «la revista no tiene forma de A4 ni de magazine… no me parece todavía una revista en condiciones»; solo Godot, con `Datos.CAL`)

- **La hoja, un A4 de pie.** La plana deja de ser un cuadro ancho: cada hoja mide 118 × 168 u (`REV_PW`, `REV_PH`), la proporción de un A4 puesto de pie, y `rev_pw()` la encoge solo lo justo si el lienzo no da para dos hojas (nunca por debajo de 84 u). `REV_Y` la baja 6 u del canto de arriba.
- **La portada, una hoja sola; el resto, la doble página abierta.** `rev_portada()` y `rev_caja()`: en la portada se ve una hoja centrada, como quien tiene la revista cerrada en la mano; a partir de la primera sección, las dos hojas con el **lomo** de 4 u entre ellas (`REV_LOMO`), sus dos grapas y el doblez. `rev_hoja(der)` dice cuál es cada una.
- **El arte a la izquierda, el texto a la derecha.** En la doble página, la hoja de la izquierda lleva la ilustración de la sección recortada a `REV_FOTO_H` con su marco y, debajo, el despiece con la viñeta de la sección **al doble** (`rev_x2`, que cachea la ampliación en `REV_ART`); la de la derecha, el texto entre filetes. El anuncio a toda página pone el megáfono en la izquierda y el recuadro del anuncio en la derecha; el póster central, la lámina a toda hoja.
- **El texto se ajusta al hueco, no al revés.** Una plana de revista se lee de un vistazo, así que el cuerpo de la letra baja de 7 u hasta 4,5 u hasta que el texto cabe en el hueco de su plana (`REV_CUERPO`, `REV_CUERPO_MIN`, `_rev_cuerpo` en `ui.gd`), con el interlineado bajando con él y **sin barra de deslizar** cuando cabe (la barra le robaba ancho al texto y le sumaba líneas). Se mide una vez por plana, hueco, tamaño de texto y escala, no en cada fotograma.
- Arreglado por el camino: `rev_hay` estaba dos veces (la de la maqueta pasa a `rev_existe`), el recuadro del despiece se salía de la hoja, el recuadro del anuncio se quedaba corto para el anuncio más largo con el texto grande (de 34..146 a 24..152) y la prueba medía la caja una sola vez y el alto del lector por el widget (en modo sin ventana la escala es minúscula y nunca baja de su alto mínimo: ahora, por dónde arranca y por su ancho).
- Prueba `tests/revista_vista.gd`, 218 comprobaciones, 0 fallos: la caja de cada plana dentro del lienzo, el hueco del texto dentro de la hoja de la derecha, el papel sin negros, que ninguna plana se desliza (ni la portada con el titular y el reclamo más largos, ni el anuncio y el póster más largos con el texto grande) y que el cuerpo va en píxeles del lienzo y no encoge cuando la interfaz es más pequeña que él. **Hay que lanzarla con ventana** (`xvfb-run` + `opengl3`, como la batería): con `--headless` el driver pasa a dummy y `RenderingServer.frame_post_draw` no se emite nunca.

### EL ESQUEJE, parodia del género: la entrevista, el consultorio, el banco de pruebas, el póster central, los anuncios, el horóscopo y la fe de errores (lo pidió el usuario: «Quiero que la revista de El Esqueje sea como una parodia a SoftSecrets»; solo Godot, con `Datos.CAL`)

- **Se parodia el género, no una revista en concreto.** EL ESQUEJE pasa a leerse como una revista de cultivo de quiosco de las de siempre: ocho secciones nuevas con sus tics (la entrevista al veterano que ya cultivaba antes, el consultorio que acaba vendiendo lo de la página de al lado, el banco de pruebas donde nada baja del nueve, el póster central de regalo, las páginas de anuncios, el horóscopo del cultivador y la fe de errores del número pasado). Nombre, lema, textos y arte, **100 % propios**: ni el nombre, ni el logotipo, ni los lemas, ni la identidad visual de ninguna publicación real, aquí ni en el código, que lo deja dicho en un comentario.
- **La cabecera, con su lema y su pie de imprenta.** `CAB.lema` («Desde el 98 · Más páginas de anuncios que de cultivo, y aún así la mejor de la comarca») y `CAB.pie` («Edita la Federación de Clubs de la Comarca · Redacción en el Ensanche · Tirada: la que sale · Esta revista la pagan los anuncios de las páginas de al lado…»).
- **LA ENTREVISTA** (`ENT`, ocho): Kiko detrás del mostrador, Delroy de fundador, Bixente en la chatarrería, Begoña de jardinera, Arrieta con sus naves, Andoni en el molino, Iñaki en las extracciones y la serora de la ermita. Cada una, el nombre, el oficio y tres preguntas con su respuesta, en el tono de quien contesta lo que le da la gana («¿Qué ha cambiado en treinta años detrás del mostrador?» · «Los focos. Lo demás lo sigue preguntando la misma gente: si riego poco o riego mucho. Riegas mucho.»).
- **EL CONSULTORIO** (`CON`, ocho): la carta del lector y la respuesta que, de paso, coloca el producto de la página de al lado («Le sobra abono. Baja la mitad y riega dos veces con agua sola… Medidores, en la página de al lado»), salvo la que no tiene nada que vender («No hay nada que comprar para arreglar esto, y mira que lo hemos buscado»).
- **BANCO DE PRUEBAS** (`TST`, seis) con la nota en un sello de tinta y el publirreportaje al pie: extractor de 125 con filtro, LED de 480 W, medidor de pH/EC, maceta de tela de 35 L, propagador con calor de fondo y prensa de rosin de mano. Ninguna nota baja del nueve, y lo dice el propio pie: «el aparato lo manda quien lo vende y aquí no lo devolvemos. Si alguna vez leen un cinco en esta sección, será que ese mes nadie se anunció» (lo comprueba la prueba: `t["no"][0] == "9"`).
- **PÓSTER CENTRAL · PARA LA PUERTA DE LA CARPA**, a toda página y **en la grapa** (la plana del póster cae siempre en el centro del número, ±3): la lámina con su chincheta, la variedad del mes y «Arranca por la grapa con cuidado. Si lo rompes, el mes que viene hay otro».
- **Dos planas de anuncios por número** (`ANU`, ocho anunciantes del juego: el grow de Kiko, GROW IBARBIDE, la chatarrería de Valdehierro, la lonja de Puerto Viejo, el molino de Errotabarri, los estancos, AUTOS RIBERA y la propia Federación, que edita la revista y «tampoco lo vamos a esconder»). Van a toda página, sin cabecera de sección, con su recuadro de dos lados gruesos y el megáfono de la viñeta; cada número saca dos distintos.
- **EL HORÓSCOPO DEL CULTIVADOR** (`HOR`, doce, uno por mes de verdad: el número de junio saca el de junio) y **FE DE ERRORES** (`ERR`, seis erratas del número anterior; en el número 1, «No hay número anterior, así que esta vez no hemos podido equivocarnos. El mes que viene, sin falta»).
- **El reclamo de la portada** (`FAL`, ocho, de 30 caracteres como mucho) en una cinta de esquina sobre la ilustración: «REGALO: PÓSTER CENTRAL», «BANCO DE PRUEBAS: NOTA 9,4», «CON LA FE DE ERRORES DE SIEMPRE». Para que quepan el titular más largo y el reclamo sin deslizar, la ilustración de la portada se recorta a 62 px, el filete sube a y+91 y el hueco del texto crece a 54 px.
- **El arte, a mano y propio:** nueve piezas más en `tools/sprites/a-mano/revista.py` (micrófono, lupa sobre carta, aparato con pantalla y dial, luna y estrellas, plana tachada con lápiz, megáfono, lámina con chincheta, la cinta del reclamo y el sello de la nota) → `revista.png` de 33 piezas, 33 colores, 0 nuevos en la paleta, recomprimido sin pérdida.
- **El número, de 8 a 16 secciones.** `rev_secciones` intercala las nuevas donde van en una revista de verdad: la entrevista tras las noticias; el primer anuncio, el consultorio, el banco de pruebas y el póster tras el taller; el segundo anuncio tras el mercado; el horóscopo y la fe de errores tras las cartas, y la legal al final. El texto corrido de siempre sigue saliendo del mismo sitio.
- Prueba `tests/revista_vista.gd` de 109 a 192 comprobaciones: por números 1, 3, 7, 12 y 25, que están las ocho secciones nuevas, que el póster cae en la grapa, que el horóscopo es el del mes, que la entrevista trae siete líneas y el consultorio cuatro, que los dos anuncios son distintos, que el número 1 no tiene fe de errores de verdad, y el render de las planas de anuncio y de póster (papel sin negros y sin deslizar). `tests/revista.gd` de 147 a 153/0. Inglés: 149 filas nuevas en `i18n/strings.csv`.

### EL ESQUEJE, a la vista: repaso tras la revisión por ataque (solo Godot, con `Datos.CAL`)

- La letra de la plana se mide en píxeles del lienzo (`u`), no en los de la interfaz (`us`): en un móvil `us` es más pequeño y el texto encogía, dejando la plana tres cuartos vacía (`_lector_estilo`, `uu`; también el deslizamiento con ▲▼).
- La cabecera dibujada, en el idioma del juego: el nombre de la revista está traducido, así que el atlas trae `mancheta` y `mancheta-en` («THE CUTTING»), con seis glifos más (T, H, C, I, N, G) y `rev_mancheta()` eligiendo (`tools/sprites/a-mano/revista.py`).
- La paleta de `arte/revista.png` (33 colores), declarada en `art/paleta/ribera.json`; `tests/paleta.gd` pasa de 46/1 a 50/0.
- La portada, con sitio para un titular de cuatro líneas (la cabecera y la ilustración, 3 px más arriba) y el titular de los meses tranquilos por la estación del número: en junio salía «Un otoño tranquilo» (`REVISTA.tit.calma`, `rev_est`).
- El HUD ya no se queda encima de la revista (`update_hud`), y con él escondido la plana se coloca en el fotograma siguiente, con el texto ya medido (`leer`).
- Las tijeras del taller y el mazo de la sección legal, redibujados: antes eran dos rayas y una maza suelta. Fuera `papel2`, que no usaba nadie.
- Prueba `tests/revista_vista.gd` de 95 a 101: las dos cabeceras, la letra con `us` menor que `u`, el titular más largo sin deslizar y el HUD escondido. Y los `.uid` que faltaban (`revista_vista`, `huerta_reveg`).

### EL ESQUEJE, a la vista: portada y páginas dibujadas (lo pidió el usuario: «que los números se vean como revista, con portada y páginas dibujadas»; solo Godot, con `Datos.CAL`)

- **El número ya no es un texto corrido: es una revista.** Al leer un número (de la MOCHILA, del buzón o recién comprado) se abre la plana de la revista, centrada en la pantalla: el papel con su grano, el doblez y las dos grapas del lomo, la cabecera y, al pie, un punto por plana con el de la suya relleno. La **portada** lleva la mancheta EL ESQUEJE con su esqueje de remate, un filete doble, la ilustración del mes y debajo la línea de cabecera y el titular; cada **sección**, su plana, con la viñeta de la sección arriba, el nombre en verde y su texto entre filetes. ◀ ▶ pasa de plana, ▲▼ desliza si una sección no cabe y B cierra.
- **El arte, a mano y propio: `tools/sprites/a-mano/revista.py`** → `godot/arte/revista.png` + `revista.json` (24 piezas, atlas propio como el del billar, así no hay que reempaquetar `atlas.png`). Papel de 64 × 64 tileable con grano y fibras y su versión en sombra, la mancheta de 127 × 20 con los seis glifos dibujados uno a uno, dos filetes tileables, la grapa, el doblez, **nueve viñetas** de sección (noticias, variedad, taller, mercado, Copa, agenda, clasificados, cartas y legal) y **ocho ilustraciones de portada** de 104 × 72 (planta, carpa, Copa, barco, nave, club, redada y feria). Paleta cerrada de dos tintas sobre papel, nada escalado ni suavizado.
- **La portada dice de qué va el mes.** `rev_ilu` elige la ilustración por el suceso que manda en el titular (redada, orden, acusación y embargo → la puerta forzada; Copa → el podio; KAIA, la ley, la presidencia e Hiriburu → el club; la nave y el concesionario → la nave; el mar → el pesquero; las tres fiestas → el puesto de la feria; el banco de la tía, la patente, la rareza y la huerta → la planta) y, si el mes viene tranquilo, por el estado de la partida (la licencia del mar, octubre y noviembre, mayo, la nave alquilada, la presidencia, las carpas).
- **Las planas salen del mismo número de siempre.** `rev_texto` se parte en `rev_secciones` (cada sección, `{k, tit, txt}`) y de ahí salen las dos cosas: el texto corrido de antes, letra por letra igual, y las planas (`rev_paginas`), una por sección, partiendo en dos las que no caben. No se pierde ni se repite nada.
- **El lector, en modo revista.** `leer(t, texto, rev)` acepta las planas ya hechas: sin caja, en tinta sobre el papel, la letra a 7 u, el título de la sección en verde y el pie debajo (en la fila del título le robaba el ancho a la plana y la caja se salía del papel). Sin `rev`, el lector de siempre, intacto. `rev_zona` dice el hueco del texto en cada plana y `rects_revista` lo que se dibuja; lo pinta `_encima()` de `pinta.gd`. Con la revista abierta el lienzo deja de estar quieto (`lienzo_quieto`), que si no la plana no se repintaba al pasar de página.
- Prueba `tests/revista_vista.gd` (95 comprobaciones, con render de verdad): el atlas y sus 24 piezas, las planas de cinco números (la portada primero y sin viñeta, ninguna plana vacía, todas las secciones, la ilustración en el atlas), el hueco del texto dentro del papel, que nada se dibuja fuera de la plana y, en la imagen pintada, que el papel se pinta sin negros, que el texto cae dentro del papel, que ◀ ▶ pasa de plana y que B cierra y deja el lector como estaba. `tests/revista.gd` sigue en 147/0. Inglés: 2 filas nuevas en `i18n/strings.csv`.

### Al cosechar en la huerta: arrancarla o dejarla revegetar (lo pidió el usuario: «Se corta vaya o se deja que revegete»)

- **La pregunta, al cosechar al aire libre.** Hasta ahora la huerta de la tía usaba el mismo `harvest` que las carpas: al cosechar, la planta desaparecía del sitio y la tierra volvía a estar sin trabajar. Ahora, en la huerta —y solo en la huerta, que es donde manda el calendario y no tú—, después de decirte los gramos y el THC se elige: **ARRANCARLA**, como siempre, o **DEJARLA REVEGETAR**, podándola a dos yemas por rama (`reveg` en `campo.gd`, con el hueco `reveg` en `granja.gd`, que es quien lo llama desde `harvest`; `HUERTA.rev`). La de la rareza de doble cosecha no pregunta: esa rebrota sola, como antes.
- **La revegetada se queda en el sitio.** Vuelve a vegetativo (`rev.prog` 0,40) con el estrés de la poda (−20 de salud, con un suelo de 45), sin la botritis ni el acortamiento de la temporada anterior, el riego lleno y 40 min de reloj; la tierra labrada o cavada **sigue** labrada, y en el dibujo es la mata pequeña de la fase 2 (`sprite_huerta`). En su ficha, «Revegetada: 2.º año» (`ra_txt`).
- **Una cosecha al año: parada hasta la primavera que viene.** El reposo va por la fecha de la poda (`p.rvd`), no por el fotoperiodo del día: `huerta_reposa` la deja quieta —ni crece ni bebe— hasta el 20 de abril del año siguiente a la poda (`huerta_prim`), que es lo que promete el aviso. Así no hay manera de sacarle dos cosechas el mismo año podándola en junio. Al volver los días largos tira otra vez y en agosto florece como cualquiera.
- **Y no es gratis: el invierno a la intemperie.** Mientras reposa, la helada (25) y la nieve (50) le van quitando salud, aunque solo `rev.frio` (el 15 %) de lo que le harían, que ya es leñosa, **y no se cura sola**. Medido con el tiempo real del juego (`tools/invierno.py`, el mismo generador que `Datos.tiempo`): un invierno trae de 3 a 10 nevadas, así que la podada sale con entre 5 y 50 de salud y 2 de cada 15 inviernos se la llevan por delante; con la planta ya tocada (el suelo de 45), 13 de 15. En primavera, regada, se repone sola como cualquier planta.
- **El abono, a cero.** La poda borra el abono del año anterior (`fert`, `fq`, `fo`, `fv`, `fvo`): si no, ABONAR no se volvía a ofrecer nunca y la planta cobraba gratis el +25 % de rendimiento y el THC de la temporada pasada en todas las siguientes.
- **Las autoflorecientes no revegetan.** Florecen por la edad y no por la luz: podarlas no las devuelve a vegetativo, así que se arrancan y lo dice.
- **El premio: la raíz hecha.** La temporada siguiente arranca con el armazón y la raíz puestos: `rev.g` más de cosecha **y de tope** por año revegetado (+50 % el segundo año, +100 % el tercero), hasta `rev.max` 2 años; al tercero ya no da para más y se arranca sin preguntar. El tope sube con el bono porque, si no, la mitad de las variedades se quedaban topadas en los 500 g de `HUERTA.cap` y el +50 % del aviso no llegaba nunca.
- Prueba `tests/huerta_reveg.gd` (52 comprobaciones): la pregunta y las dos salidas, la poda y su dibujo, el abono reiniciado y ABONAR otra vez a mano, el reposo (20 días sin crecer, y un mes de días largos sin tirar si se podó en julio), el frío de una helada, que no se cura sola, el invierno entero día a día sin tocarle la salud (el de 2026 la deja con 1,2; el de 2028, seca), la temporada siguiente (de 323 g a 484 g y el tope con el bono), el +50 % con una abonada y a tope de vegetativo, el tope de años, la de doble cosecha, la autofloreciente y que dentro de casa y sin `Datos.CAL` no se revegeta. `tests/huerta.gd` 192/0, `huerta_sitios.gd` 340/0, `huerta_amp.gd` 804/0, `huerta_mej.gd` 107/0, `rarezas.gd` 54/0, `autos.gd` 61/0, `tierra.gd` 29/0, `patrones.gd` 50/0, `nave.gd` 32/0 y `kaia_cult.gd` 342/0 siguen igual. Inglés: 8 filas nuevas en `i18n/strings.csv`.
- De paso, dos arreglos de fondo: en `harvest`, el sitio se vacía **antes** de los mensajes (si no, la vista C seguía pintando una planta ya cosechada y `plants_advance` seguía corriendo sobre ella) y lo que dice si volvió a su sitio es el estado de la planta, no lo que devuelve la llamada, porque al reanudar de un `await` el valor no llegaba a la línea de después; y en `ra_txt`, la ficha de una planta con la lista de rasgos raros vacía reventaba en `y_lista`.

### Que nadie pierda la partida al cambiar la firma (lo pidió el usuario: «Pero ahora todos los beta tester perderán sus progresos» · «Estudia todo esto que te he contado y desarrolla a ver cómo podríamos hacer»)

- **El estudio, por escrito: `docs/MIGRACION-BETA.md`.** Por qué se pierde una partida en Android (la identidad de una aplicación es el paquete más la firma: con otra firma, el sistema no deja actualizar —`INSTALL_FAILED_UPDATE_INCOMPATIBLE`— y hay que desinstalar, y al desinstalar se borra el directorio privado, donde vive `user://partida.json`). El juego **todavía no está publicado** (lo dijo el usuario: «No está publicada todavía»), así que manda la rama B: la beta se repartió como APK, no hay reinicio de clave de carga que valga y cada tester tiene que exportar su partida **antes** de desinstalar. El documento trae el guion de seis pasos, el aviso para los testers listo para copiar (§ 4), la clave nueva y sus reglas, la trampa de la huella SHA-1 en los servicios de juego (se añade la nueva credencial y la partida de la nube sigue ahí), la rama A para cuando el juego esté en Play y lo que no vale (copias del directorio privado, copias dentro de `user://`, cambiar el paquete, firmar con la clave de depuración).
- **La clave de firma nueva, preparada y sin ejecutar: `tools/clave-firma.sh`.** `keytool -genkeypair` en PKCS12, alias `upload`, RSA de 4096 y 30 años de validez (Play exige que caduque después del 22-10-2033); se niega a escribir dentro del repositorio o encima de una clave que ya exista, no pasa la contraseña por la línea de órdenes y al acabar imprime la huella SHA-1 y las tres variables que pide `tools/godot-aab.js`. Generar la firma define la identidad de la aplicación para siempre, así que el script no se lanza solo: lo lanza el usuario y guarda el `.jks` fuera del contenedor, que es efímero —así se perdió el primero—.
- `store/play-console.md` § 5 al día: primero el aviso a los testers y la clave nueva; Play App Signing en la primera subida es lo que evita que esto se repita.
- **La copia de seguridad, a un archivo de verdad.** EXPORTAR PARTIDA ya no se queda en el portapapeles: con el selector del sistema (sin ningún permiso de almacenamiento) pregunta GUARDAR EN UN ARCHIVO, MANDARLA A OTRA APP o COPIAR EL TEXTO (`exporta_donde`, `copia_nombre` → `landrace-<nombre>-d<día>.txt`). En el plugin, `guardar_doc` (ACTION_CREATE_DOCUMENT), `abrir_doc` (ACTION_OPEN_DOCUMENT) y `compartir` (ACTION_SEND), con `onMainActivityResult` y las señales `guardado` y `abierto`; en `plataforma.gd`, `doc_hay`, `guarda_doc`, `abre_doc` y `comparte`, con `PRUEBA_DOC` y `PRUEBA_ABIERTO` para las pruebas y un no-op en escritorio.
- **IMPORTAR PARTIDA pregunta de dónde viene** (`importa_de`): ABRIR UN ARCHIVO, PEGAR EL TEXTO o CARGAR DE LA NUBE (esta última ya no se repite en COPIA DE SEGURIDAD cuando hay selector).
- **RECUPERAR PARTIDA, a la vista en el título.** Sin partida guardada, el título trae la fila entre NUEVA PARTIDA y OPCIONES, para no obligar a nadie a buscarla en OPCIONES → COPIA DE SEGURIDAD.
- Prueba `tests/migracion.gd` (32 comprobaciones): sin selector, como siempre; con selector, los tres destinos y lo que pasa si el jugador lo deja; el origen al importar, el archivo cargado y guardado; y el título con y sin `Datos.CAL`. `tests/copia.gd` 9/0, `copia_comp.gd` 20/0, `retencion.gd` 45/0 y `tienda.gd` 47/0 siguen igual.

### LA TIENDA de extras y las semillas doradas: fuera la demo (lo pidió el usuario: «Quiero que el juego no sea demo pero que podamos elegir cosas para que sean como extras o dlc, objetos para comprar y demas / O incluso algún tipo de moneda especial»)

- **Ya no hay demo.** `Retencion.DEMO` pasa de `OS.has_feature("tienda")` a `false`: los ocho capítulos vienen con la aplicación, el plazo del capítulo 3 ya no corta la partida (`demo_corta` devuelve `false` y borra la marca `demo4` de las partidas que se quedaron a medias) y de START desaparece la fila JUEGO COMPLETO. La marca «tienda» del AAB (`tools/godot-aab.js`) ya solo dice si se puede pagar con dinero de verdad (`Tienda.TIENDA_REAL`).
- **La moneda, las semillas doradas.** `S.tn` = `{sd, c, g, r}` (lo que tienes, lo comprado, lo ganado por vía y el regalo). Se ganan jugando por ocho vías (`TIENDA.gana`): objetivo diario +1, capítulo +8, podio de la Copa de otoño +10, Copa absoluta +30, planta con rareza +3, número de EL ESQUEJE leído +2, logro +2 y la Copa del 98 +25 (con su tope). Los ganchos son `tn_gana(k)` en `trama.gd` (capítulo, logro, Copa del 98), `copaot.gd`, `revista.gd`, `granja.gd` (rareza) y `retencion.gd` (diario).
- **LA TIENDA, en START.** Fila nueva con lo que llevas (`tienda_menu`, `tn_cat`), con cuatro categorías: SEMILLAS DORADAS (los paquetes de pago, solo en el AAB de Play), GENÉTICAS (landraces, variedades de receta, autoflorecientes y la Haze del 98), CULTIVO (abono, abono bio, tarros, maceta de 35 L, LED de 720 W, sobres de humedad) y EXTRAS (arcón, reformas pagadas, concesionario, camarote, despacho, huerta, laboratorio y la sala de KAIA). Y CÓMO SE GANAN, con lo que lleva cada vía.
- **Nada de atajos en la historia.** Cada extra lleva su requisito (`tn_req`): el laboratorio pide la llave del cuarto de atrás, la sala de KAIA el muelle, el despacho la nave, los sobres el camarote y la Haze haberla descubierto. La pantalla dice por qué todavía no, y lo que ya tienes sale como HECHO. Un extra solo adelanta el acceso: ningún capítulo, misión ni escena se desbloquea pagando.
- **Las compras con dinero de verdad, consumibles.** Cuatro paquetes (`sd_120` 2,99 €, `sd_400` 7,99 €, `sd_1000` 17,99 €, `sd_2600` 39,99 €), con el precio por semilla bajando con el tamaño. El plugin de Android (`LandracePlay.java`) consume los que empiezan por `sd_` con `ConsumeParams` antes de reconocerlos, para que se puedan volver a comprar; `plataforma.gd` ya no toma un consumible como «juego comprado».
- **A quien compró el juego completo, 300 semillas doradas.** `tn_regalo()` las da una vez a quien tenga `aj.completo` o la compra de `juego_completo` en Play. En la consola, ese producto se desactiva, no se borra (los que ya lo compraron tienen que poder seguir consultándolo).
- **La ficha y la privacidad, al día.** `store/play-console.md` con la tabla de los cuatro consumibles y la nota del regalo; `store/data-safety.md`, `iarc.md`, `ficha-es.md`, `ficha-en.md` y `privacy-policy.md` sin la promesa de «una compra única, sin pagos dentro»: ahora se juega entero sin conexión y sin anuncios, y los extras de LA TIENDA son opcionales.
- **Probado.** `tests/tienda.gd` 47 comprobaciones, 0 fallos (el catálogo, las vías con su tope, los requisitos, lo que manda cada compra, el cobro, el regalo y los paquetes) y `tests/retencion.gd` 45, 0 fallos (sin demo: el plazo del capítulo 3 pasa al 4, no queda «FIN DE LA DEMO» y START no trae JUEGO COMPLETO). Inglés: 89 filas nuevas en `i18n/strings.csv`.

### Los setos, con canto a izquierda y derecha (lo dijo el usuario: «Los setos no tienes borde derecho no izquierdo»)

- **El tramo horizontal es el que pasa de largo.** El seto de la calle sale del generador de sprites (`sprgen_setos.py`) y hasta ahora `seto_pieza` solo miraba a los lados: con vecino a izquierda o derecha, el tramo alterno (`setoH`/`setoH2`) y su remate redondo en las puntas (`setoHi`/`setoHd`); sin vecino, también el tramo. Pero el tramo horizontal no lleva canto a los lados, porque sigue de largo: un seto suelto, o una columna de setos, salía cortado a derecha e izquierda.
- **Dos piezas más.** `setoVb`, el pie del tramo vertical (el canto izquierdo de la esquina y el derecho del remate, los dos con la cara de delante), y `setoU`, la mata suelta (ese pie con el remate redondo de arriba encima). Con ellas, catorce piezas en `art/procesado/seto-huerta` y en el atlas.
- **Y `seto_pieza` mira las cuatro vecinas.** Con seto a los lados, lo de siempre. Sin él: `setoV`/`setoV2` si sigue arriba y abajo, `setoV0` si solo sigue abajo (el remate redondo), `setoVb` si solo sigue arriba (el pie) y `setoU` suelto. En los mapas, 44 setos cambian de pieza: 15 sueltos, 26 en columna y 3 remates.
- **El atlas movido, y `carpa.json` con él.** Al añadir las dos piezas, el atlas se reempaqueta y 13 de los 46 rectángulos que `godot/arte/carpa.json` guarda de `atlas.png` apuntaban a otros píxeles (de ahí que el filtro de KAIA dejara de caber). Se reapuntan por la huella de sus píxeles contra el atlas anterior, antes de volver a pasar `carpa_hoja.py`.
- **Probado.** `tests/vallas.gd` 1.111 comprobaciones, 0 fallos: la pieza de cada seto de los nueve mapas y, en el dibujo de cada una, que las cinco verticales llevan el contorno en los dos lados de todas sus filas, que el tramo horizontal no lo lleva en ninguno y que cada remate lo lleva solo por su lado. Y, por el atlas, `kaia_orden` 5/0, `kaia_cult` 342/0, `kaia_vista` 272/0 y `capas` 48.184/0.

### Únicamente esa esquina: el reborde se queda en las otras tres (lo dijo el usuario: «Únicamente esa esquina joder, el reborde del Sprite no lo quites ahora tio»)

- **La caja, con su redondeo de siempre.** Al cuadrar la unión del saliente se había quitado el radio a todas las cajas del juego, y no era eso: la clase `Caja` vuelve a redondear sus tres capas y el único cambio que se queda para todas es `anti_aliasing = false`, que es lo que metía medios tonos y corría medio píxel el canto del redondeo.
- **Solo la de arriba a la izquierda, y solo mientras hace falta.** `Caja.esq_recta(si)` pone a 0 el `CORNER_TOP_LEFT` de las tres capas y lo devuelve; `_esq_dlg(si)`, en `_coloca`, la cuadra cuando el saliente del busto empalma ahí y la redondea en cuanto el busto cabe en el cuadro y el saliente se esconde. Las otras tres esquinas del cuadro, y las de cualquier otra caja, no se tocan.
- **El ángulo, de 90° de verdad.** `SAL_PIE` baja de 5 a 3,5 u (justo el canto de arriba: 2 de línea y 1,5 de filete) y las capas del saliente pasan a `[LINEA, 0, SAL_PIE − 2]`, `[LINEA2, 2, 0]` y `[BOX, 3,5, 0]`, de modo que cada vertical acaba en la fila de su igual del cuadro en vez de bajar por debajo: la unión queda recta, sin muesca ni entrante.
- **Probado.** `tests/retratos.gd` 484 comprobaciones, 0 fallos, con dos nuevas sobre la imagen pintada: el píxel del vértice de arriba a la izquierda es la línea del contorno (esquina de 90°) y los de las otras tres no lo son (el reborde sigue ahí). Medido en `retratos-unai-contento.png`: el canto de arriba del cuadro arranca en x 615 en sus diez filas, el mismo lado izquierdo que el saliente, y acaba en 1769 → 1781, la curva de la esquina derecha.

### El cuadro del diálogo, a la medida del texto, y el contorno que rodea el busto (lo dijo el usuario: «me da la sensación que el cuadro de texto es siempre igual y que se adapta el texto al cuadro. Pero tiene que ser quid pro quo» y, al elegir la variante, «la que más me cuadra es la C, pero no haría que el rectángulo del texto del habla, que no se recorte, o sea, que haga como el contorno por encima y por el lado izquierdo y derecho de la foto, del sprite de la persona también»)

- **Con busto, el cuadro ya no mide siempre lo mismo.** Desde la 0.80 el cuadro se ajustaba a las líneas del texto, pero solo sin retrato: con busto, el alto mínimo lo ponía la ficha (`rw + 2 + 2 · RETRATO_M`), así que cualquier frase salía en una caja de 82 u con el texto flotando. Ahora el mínimo es el mismo con busto y sin él (24 u con `Datos.CAL`) y el alto lo manda el cuerpo: medido, 42 u con una línea, 54 con dos y 78-82 con cuatro, donde antes eran 82 siempre.
- **La ficha, anclada al pie.** El retrato deja de ir centrado en alto: se apoya en el pie del cuadro, a `RETRATO_M` del canto por la izquierda y por abajo, con su marco y la cinta del nombre como siempre. Lo que no cabe en lo que mide el cuadro asoma por arriba, que es lo que el usuario eligió de las tres variantes que se le mandaron.
- **Y el contorno sube a rodearlo.** El busto no se recorta ni queda cruzado por la línea de arriba del cuadro: un saliente (`dlg_sal`, clase `Saliente`) pinta las tres capas de la caja —línea `#46749a` de 2 u, filete `#a9d2ec` de 1,5 y fondo— sin el canto de abajo, desde encima de la ficha hasta dentro del cuadro. Su fondo tapa la línea de arriba en ese tramo y sus dos verticales se juntan con ella, así que el contorno sale de una pieza, con el lado izquierdo del saliente justo en el lado izquierdo del cuadro (`SAL_CANTO` 3,5 u de canto + `SAL_AIRE` 2 de aire = los 5,5 de `RETRATO_M`). Las esquinas y el ángulo de la unión, de 90° (lo dijo el usuario: «la esquina y el ángulo tiene que ser de 90 grados. No puede ser ahí como la mini entrada esa que tiene»): el saliente va sin redondeo y con `anti_aliasing = false` —el radio y el suavizado dejaban medios tonos y una muesca—, su pie baja a `SAL_PIE` (5 u) por dentro del borde de arriba del cuadro, pasada la curva de esa esquina —radio 4 de la línea y el filete, 4,5 del fondo—, de modo que no asoma ni medio píxel de ella, y la línea y el filete acaban a 4 u, donde sus iguales del cuadro ya van rectas. Cuando la página llena el cuadro y el busto cabe entero, el saliente se esconde y la caja es el rectángulo de siempre.
- **Probado.** `tests/retratos.gd` 482 comprobaciones, 0 fallos (la ficha en el pie y con el mismo aire a la izquierda, el busto asomando, el saliente a la vista, pegado al lado izquierdo del cuadro, con el mismo canto por los tres lados, el pie metido en la caja y su sitio en el árbol; y el caso contrario: con la página llena el cuadro crece, el busto cabe y el saliente desaparece). `tests/capturas_ui.gd` mide lo mismo en las doce pantallas.

### El reloj, igual para todos (lo pidió el usuario: «la velocidad a la que va el juego no puede ser seleccionable, o sea, tiene que ser siempre la misma… porque si no, el que juega el juego puede ponerla más rápido, más lento y le da tiempo más a hacer cosas durante el día o menos»)

- **Fuera OPCIONES → RELOJ.** La fila que dejaba elegir entre 4, 8, 12 y 24 minutos de verdad por día del juego ya no está en el menú, ni desde el título ni desde START, y con ella se van sus dos textos de `strings.csv`.
- **8 minutos el día, siempre.** `reloj_i()` devuelve `RELOJ_SERIE` pase lo que pase, así que `ms_por_min()` da los mismos 333,3 ms el minuto para todo el mundo: el día del juego dura lo mismo en todas las partidas y nadie gana (ni pierde) horas para hacer cosas. Sin `Datos.CAL` sigue el ritmo del HTML (`D.MS_PER_MIN`), que es el de las pruebas contra el oráculo.
- **Las partidas de antes, al ritmo común.** Los ajustes guardados (`aj.rl`, y el `aj.reloj` más viejo) se ignoran; quien tuviera puesto el de 24 pasa a 8 al abrir.
- **Prueba.** `tests/reloj.gd` (17 comprobaciones): los 8 minutos medidos contando minutos del juego por tiempo real, que ningún valor de `aj.rl` ni de `aj.reloj` los cambie, que sin CAL siga el ritmo del HTML y que OPCIONES ya no traiga la fila RELOJ y sí las demás.

### La guía de genéticas, como recetario, y la revista con noticias del juego (0.81, lo pidió el usuario: «También hay cosas a mejorar, la guía para conseguir genéticas, igual más como recetario, en la revista del esqueje, realmente sea algo más del juego, donde haya noticias y demás»)

- **RECETARIO: cómo se consigue cada variedad, por vía.** Entrada nueva de la CannaDex (entre POR GENERACIÓN y TODAS) con una fila por manera de conseguir semillas, sacada de los datos del juego y no de una lista a mano: el growshop (`D.SHOP`), el banco de semillas del PC (`D.BANCO`), de receta (`recetas()`), lo que escondió la tía (`D.REGALO`), de premio en una misión (`D.MISIONES`), la gente y las fiestas (`D.CAZA.l`), el banco de la tía (`D.BANCO_TIA.col`) y las autoflorecientes. Cada fila lleva su cuenta (`dex_cuenta`), su explicación y, debajo, las variedades de esa vía —las que no has descubierto, con `??????`—, y dentro abre la lista de siempre con su ficha, su receta y su cata. El título dice el n/total de toda la CannaDex (`dex_vias`, `dex_orden`, `dex_via_falta`, `dex_recetario` en `menus.gd`).
- **«Solo las que me faltan».** Fila penúltima del recetario que se marca con A: cada vía pasa a enseñar solo lo que no tienes y su columna cambia a «faltan N»; una vía completa se queda apagada. Con eso, la guía sirve para ir a cazar y no solo para leer.
- **NOTICIAS DE LA COMARCA: lo que ha pasado en tu partida.** La revista tiene un registro de sucesos (`S.rev.nw`) que llena `rev_nota(k, v)` —stub virtual en `mundo.gd`, así lo llama cualquier módulo de la cadena— desde veintiún sitios del juego: la redada y la orden de registro, el embargo, la Copa de otoño y la de la deuda, KAIA y la ley de la distribuidora, la presidencia de la asociación, el banco de la tía (abierto y completo), la compra de la nave, el concesionario, las tres fiestas, un fenotipo raro, la acusación del Acto II, la patente del Acto III, el primer envío por mar, la huerta y Hiriburu. Cada número cuenta hasta tres (`NW_MAX`), por prioridad y sin repetir clave, las de su mes y, si no llena, las del anterior; el registro guarda las últimas sesenta y una misma noticia del mismo día no entra dos veces (los podios de la Copa suman su cifra con `maxi`).
- **El titular de la portada sale de la noticia gorda del mes.** Si el mes trae sucesos, el titular es el de la noticia de más prioridad; si no, el de antes (la ley, la Copa, el banco de la tía, la policía).
- **Y si no ha pasado nada, lo que hay.** Siete noticias de relleno deducidas del estado de la partida —el tiempo del mes por el calendario, el nivel de la policía, las variedades apuntadas, las obras del muelle, los dispensarios, la lonja y el puesto del mercado— para que ningún número salga sin su página de noticias (nunca menos de dos líneas).
- **LA AGENDA DEL MES.** Sección nueva al final con lo que viene por el calendario: la Copa de otoño con su fecha, las fiestas con sus días, el plazo de la deuda que vence ese mes, la ventana para comprar la nave, los recibos y el próximo número; un mes sin nada lo dice.
- **Probado.** `tests/revista.gd` 147 comprobaciones, 0 fallos (el registro, la prioridad, el relleno, el tope, el titular desde la noticia y la agenda de la Copa, las fiestas y el plazo); `tests/cannadex.gd` 45 comprobaciones, 0 fallos (las ocho vías con variedades de verdad en el orden de la CannaDex, la cobertura, el filtro y las cuentas). Inglés de los 88 textos nuevos en `i18n/partes/menus.csv` y `revista.csv`.

### Los cuadros de texto a la medida y la pantalla de inicio (0.80, lo dijo el usuario: «los cuadros de texto no se adaptan al texto cuando es menor del máximo no?» y «la pantalla de inicio deja que desear además de que los textos no están centrados»)

- **El cuadro, del alto del texto.** El cuerpo del diálogo reservaba siempre cuatro líneas (`DLG_LINEAS`), así que un «Vale.» salía en una caja con tres líneas de hueco. Ahora el cuadro reserva las que ocupa de verdad la página, de 1 a 4 (`_cuerpo_dlg` cuenta las líneas al poner el texto y `_pon_dlg_txt` recibe cuántas; `_alto_dlg_u` mide con las reservadas y el mínimo de la caja sin busto baja de 44 a 24 u). Con busto, la ficha del retrato sigue poniendo el suelo: el retrato no se encoge.
- **Las líneas se cuentan sin esperar al layout.** El Label parte el texto en el dibujado, así que `get_line_count()` aún dice 1 en el fotograma en que se le pone: `_lineas_ts` se lo pregunta al servidor de texto (`get_multiline_string_size` con las mismas banderas que `AUTOWRAP_WORD_SMART`), contando cada salto escrito por su cuenta. Sobre el texto entero de la página, no sobre lo que lleva mecanografiado, para que la caja no cambie de alto mientras las letras van saliendo. Si ni con el cuerpo más pequeño caben cuatro líneas, se quita el tope y la caja crece, como antes.
- **Los textos del título, centrados al píxel.** El texto de cada pastilla se centraba con decimales (medio píxel a un lado) y podía llegar hasta las flechas ◀ ▶ del botón elegido: ahora el ancho y la línea de base se redondean y, si el texto no cabe en el hueco que dejan las flechas, se le baja el cuerpo hasta que entre.
- **El rótulo se lee sobre la calle.** La calle del fondo (0.77) dejaba el título y los botones sobre hierba y aceras claras: un velo sobre la pantalla, más cerrado en la mitad de abajo (donde van las pastillas).
- **Probado.** `tests/dialogo_lineas.gd` 597 páginas, 0 fallos (mide el alto de la caja por líneas: 210 · 270 · 350 · 410 px sin busto, creciente, y comprueba que ninguna página se corta); `tests/titulo_ui.gd` (nueva, en la batería gráfica) mide en la imagen los píxeles del texto de los tres botones: centrados a ±2 px del centro de su pastilla y sin tocar las flechas.

### La primera carga, la mitad (plugin de WordPress 1.7.6, lo dijo el usuario: «la carga del juego en web con el plugin ligero tarda muchísimo… necesita un par de optimizaciones»)

- **Qué pasaba, medido.** `tools/web-sw.js` cuenta ahora los bytes que el servidor entrega en la primera visita: **119,7 MB**, con cada pieza bajada **dos veces** (`index.wasm` ×2,0, `index.pck` ×2,0). El motor se bajaba el juego para arrancar y, aparte, el trabajador que lo guarda en el aparato (1.7.0) se lo volvía a bajar entero al instalarse. Encima, desde la 1.6.9 el `index.pck` va cifrado y no comprime, así que ya no tapaba lo que el `index.wasm` sin comprimir cuesta.
- **Una sola descarga.** El trabajador ya no se baja las piezas gordas al instalarse: la página espera unos milisegundos a que mande en ella (`LH_SW`, el registro va en la cabecera y `clients.claim()` lo pone al mando) y el `index.wasm` y el `index.pck` se guardan **de la misma descarga con la que arranca el juego**, al pasar por su `fetch`; de lo pequeño (el `index.js`, los worklets y las imágenes) sigue haciendo copia al instalarse, con `no-cache`, que el servidor contesta con un 304 y no manda cuerpo. La comprobación de que una pieza no llegó a medias (1.7.5) se hace ahora sobre lo ya guardado, que es el tamaño de verdad aunque el servidor lo mande comprimido.
- **El motor, comprimido.** `comprime_piezas()` deja en la carpeta del juego `index.wasm.gz` (9,3 MB de 36,7) e `index.js.gz`, al activar el plugin, tras «Descargar el juego» y al cambiar de versión (en segundo plano, que comprimir 36 MB no puede colgarse de la visita de nadie); `game/.htaccess` las sirve con `Content-Encoding: gzip` en Apache y en Ajustes → Landrace Hunters sale lo que pesan, con su botón. Para nginx, la línea de `gzip_static` está en el `readme.txt`. El `index.pck` se deja como está: cifrado, comprimido no baja nada.
- **Resultado.** Primera visita: **119,7 → 32,3 MB** (`index.wasm` 9,3 · `index.pck` 22,9 · `index.js` 0,1), cada pieza bajada una sola vez; segunda visita: **cero** archivos al servidor; sin servidor, el juego sigue abriendo; 0 errores de JavaScript.
- **Probado.** `tools/web-sw.js` con el zip 1.7.6: 7 comprobaciones, 0 fallos, y el caso reservado (una pieza a medias) sigue en verde: no se guarda y la instalación no se da por entera. Zips en `descargas/landrace-hunters-1.7.6.zip` y `-ligero.zip`.


### La instalación a medias, avisada (plugin de WordPress 1.7.5, lo vio el usuario: el juego en su WordPress salía con «Failed loading file 'index.pck'»)

- **Qué pasaba.** El zip 1.7.4 está bien (`index.wasm` e `index.js` idénticos a los del 1.7.3, el `index.pck` con su cabecera `GDPC` y sus `flags` 3, y la prueba `tools/web-sw.js` del zip con 0 fallos y el título del juego en pantalla). El aviso sale cuando una pieza del juego llega **cortada** al servidor (una subida por FTP que se corta, una descarga a medias del plugin ligero): el motor pide el paquete, el tamaño no cuadra y se queda en negro. Reproducido recortando el `index.pck` a 21,0 MB de 24,0: la pantalla queda negra y, con el código de antes, ni el plugin ni el trabajador del navegador lo avisaban.
- **El plugin lo mide.** La exportación web de Godot escribe en `index.html` el tamaño que espera de cada pieza (`fileSizes`): `tamanos()` lo lee y `piezas_malas()` compara con lo que hay en disco. La dirección del juego responde con el aviso (503) nombrando la pieza y, en Ajustes → Landrace Hunters, sale en rojo con el tamaño que tiene y el que debe tener, y el botón para volver a descargar el juego.
- **El navegador no se queda con la pieza mala.** El trabajador (`game/lh-sw.js`) recibe los tamaños en `LH_SIZES` (los pone el PHP, como la lista de archivos), mide cada respuesta y solo guarda la que llega entera; mientras falte una, no marca la copia como entera (`lh-entera`) y **no borra la copia buena de antes**, así que el juego sigue abriendo con la versión que ya funcionaba.
- **Probado.** `tools/web-sw.js` lleva el caso reservado: con una pieza a medias comprueba que no se guarda y que la instalación no se da por entera (2/0); con el juego entero, los cinco de siempre (0 fallos). Zips en `descargas/landrace-hunters-1.7.5.zip` (32,3 MB) y `-ligero.zip` (34 KB).


### La medida de fluidez, cerrada (0.79, lo pidió el usuario: «Cumple con todo lo pendiente»); plugin de WordPress 1.7.4 en `descargas/landrace-hunters-1.7.4.zip`

- **El pintado, medido antes y después.** Lo único que el repaso 0.76 dejaba sin cerrar era repetir la medida `--rend` con la máquina tranquila. Con el coste de GDScript en `capa0` (llvmpipe, 1280 × 720): `home` 1,9 → **1,7** · `nave` 2,3 → **2,0** · `zorroza` 3,5 → **3,0** · `casco` 3,9 → **3,3** · `abando` 4,6 → **3,5** · `town` 6,6 → **4,0** ms, de 51,9 fps en el piso a 41,0 en el pueblo. Baja en los seis mapas de la línea base, y donde más donde hay más objetos y suelo animado (`town` −39 %, `abando` −24 %, `casco` −15 %): son la caché del sprite de cada objeto, los trozos aparte del suelo animado y los lotes de rectángulos de la tanda anterior. Las cifras, en `docs/REPASO-ESTRUCTURA.md` § 3.
- **La medida se cierra sola.** La primera corrida dejaba el juego abierto después de «REND fin» y contaminaba la siguiente (un 25-30 % más de `capa0`): con `--rend-cierra`, `_rend()` llama a `get_tree().quit()` al acabar.
- **El plugin, con esta versión** (`landrace-hunters` 1.7.4, `node tools/wordpress.js --cifrar`): el juego 0.79.0 con el `index.pck` cifrado (22,9 MB), el zip completo de 32,3 MB (1,6 MB menos que el 1.7.3, por los PNG recomprimidos del repaso) y el ligero de 32 KB para los servidores que cortan las subidas grandes. Zips en `descargas/landrace-hunters-1.7.4.zip` y `-ligero.zip`.


### Lo que quedaba del repaso, segunda vuelta (0.78, lo pidió el usuario: «Ahora vete cumpliendo cada mejora»)

Los hallazgos que el repaso 0.76 dejaba en «recomendado» (`docs/REPASO-ESTRUCTURA.md`), aplicados por bloques. Estructura y rendimiento:

- **Cada mapa, en su función.** `obj_local()` (308 líneas) y `object_action()` (208) eran dos cadenas de `if S.map == …`: ahora una función por mapa que dice si lo ha atendido (`_ol_pre`, `_ol_discovip`, `_ol_cuartot`, `_ol_naves`, `_ol_naveh`, `_ol_loc`, `_ol_alm`, `_ol_shop`, `_ol_club`, `_ol_nave`, `_ol_setas`, `_ol_conce`, `_ol_disco` en `venta.gd`; `_oa_home`, `_oa_camarote`, `_oa_ama`, `_oa_txt`, `_oa_general` en `calle.gd`), llamadas en el mismo orden de antes, así que lo que se ve no cambia.
- **Un solo esqueleto para los visores «en vitrina».** Los nueve (caja fuerte, nevera, carro de esquejes, el bajo, el armario, las madres, las mesas de KAIA, la ficha de variedad, el móvil, el calendario y el mapa) repetían doce líneas de abrir el diálogo fijo y cerrarlo: `_vis_abre` y `_vis_cierra` (`setas.gd`).
- **El prólogo de las ventas, una vez.** Las nueve ventas que ponen los lotes en un menú con «Nada» al final usan `_pide_lote(lots, título)` (`mundo.gd`), que devuelve el elegido o -1.
- **Sin llamadas por cadena de texto.** `call("relanzar")` y `call("save")` y `get("relanza")` esquivaban el parser: `relanzar()`, `save()` y `relanza` quedan declarados en `mundo.gd`, como el resto de la cadena.
- **`_pinta_menu`, de 204 líneas a 92.** El título con su raya, cada fila de la lista y la descripción de abajo, en `_pm_titulo`, `_pm_fila` y `_pm_desc` (`ui.gd`).
- **`migrate()` ya no lee lo que aún no existe.** `S.deadline` y `S.rel` se leían antes de que `new_state()` los rellenara, en partidas muy viejas.
- **El sprite de cada objeto, una vez.** `_arte_obj` lo resolvía en cada fotograma (2,9 ms en el Casco Viejo): `_obj_f` con caché por objeto, mapa y generación de la rejilla (`OBJ_CACHE`); lo animado, lo que se seca y la huerta siguen sin caché. Prueba `tests/obj_cache.gd` (184 comprobaciones: los 91 mapas, de día y de noche, iguales píxel a píxel con caché y sin ella, y la pantalla cambia al poner un mueble nuevo).
- **El suelo animado, en su propio trozo.** El agua, la arena y el baile se pintan a 2-4 fps pero arrastraban los 60 repintados del suelo entero: ahora las casillas animadas van en trozos aparte que solo se rehacen cuando su fotograma cambia (`SD_ON`, `_sd_claves`, `_sd_trozo`, `_sd_sello` en `pinta.gd`); `tests/suelo_cache.gd` 364/0.
- **Menos cuentas por fotograma.** `Cultivo.huecos(S)` con caché por las carpas que hay (se llamaba una vez por planta), `Vista.geo` una vez por `pinta()` en vez de dos, y `_arte_edificios` descarta el edificio que no toca la cámara.
- **Dos dibujos en vez de cientos.** El cono de la policía pinta sus hasta 242 casillas en un solo lote (`_rects_lote`, como la lluvia) y `tapa_obj` deja las claves de texto por enteros (`tx + (ty << 12)`); `tests/tapa_mapas.gd` 187425/0.

Arte y sprites (`docs/_repaso-arte.md`):

- **La paleta real, declarada y comprobada.** Se comprobaba contra la paleta del arte procedural (121 colores), que fallaba en las nueve hojas y dejaba fuera el 96 % de los colores de verdad: ahora `art/paleta/ribera.json` trae la lista medida de cada hoja de `godot/arte` (`node tools/sprites/paleta.js --solo-arte`) y `godot/tests/paleta.gd` (36/0) falla si una hoja usa un color que no está en la suya o si hay alfa a medias.
- **`carpa.png` ya no repite el atlas.** De los 181 rectángulos de la hoja de la vista C, 175 estaban ya en `atlas.png`: `tools/carpa_hoja.py` los deja apuntando al atlas (`"atlas"` en `carpa.json`; `arte.gd` corta de una hoja o de la otra) y en `carpa.png` quedan solo los seis propios: **1024 × 889 → 160 × 141**.
- **Fotogramas repetidos, un solo sitio.** `tools/sprites/procesar.js` da el mismo rectángulo a los fotogramas con los mismos píxeles (155 de 3.042): el atlas pasa de 1024 × 6277 a **1024 × 6128** y de 1.189.247 a **1.147.556 B**, con las mismas 3.042 claves y los mismos píxeles uno a uno.
- **Dos escalas corregidas.** `labDucha` 48 → **37 px** (2,31 m, la regadera a 2,06) y `cirioI` 37 → **29 px** (1,81 m) a 16 px/m. La nevera de `props-escala` no era un error: su frente mide 1,81 m y los 7 px de arriba son la tapa a medio fondo, como el resto de los muebles de frente.
- **Descartado con la medida.** El 43 % de transparencia del atlas es el aire de las celdas de tamaño fijo (de él dependen las anclas y el recorte), y los 1.303 archivos iguales entre el crudo y el procesado no pesan ni un byte en la app ni en el repositorio (`art/crudo/` no se versiona y `art/procesado/` no viaja), así que el ahorro de quitarlos es 0.

Economía, genética y estadísticas (`docs/_repaso-eco-gen.md`), todo con claves nuevas detrás de `Datos.CAL` que escribe `tools/repaso_eco_gen.py`:

- **La deuda vuelve a importar en el capítulo 5.** El plazo se quedaba en los 12.000 € pactados cuando Iñaki ya daba 4.000 €/día (tres días de carga). `plazo_due(5)` (`trama.gd`, `PLAZO_PCT` 0,5) pide lo pactado o la mitad de lo facturado desde el plazo anterior (marca `S.plazoS` al cobrar), y lo que pide de más sube la deuda. A los tres perfiles de `tests/economia.gd`, que facturan 5.949-9.430 € entre plazos, no les toca; al que tira de la nave o del barco le pide 20.000 €.
- **Cada canal de venta, con su sitio.** Los clubs cogían 200 g fijos desde el primer día (los cinco juntos igualaban el kilo de Iñaki pagando un 43 % más por gramo): `MERCADO.club.topec` va de 100 g sin conocerte a 130 de socio —los cinco a tope, 650 g y 3.900 € al día, por debajo del kilo de Iñaki— y el calor de la entrega sube con los gramos (`CLUB.calorg`, 1 + 1 por cada 75 g: 0,021 por gramo frente a los 0,012 del por mayor), así que el club paga mejor el gramo y el por mayor es el canal del volumen y el más discreto.
- **Las líneas nuevas ya no nacen peores que su ficha.** Los IV salían de [6, 18], media 12, por debajo del punto neutro (16): `IVS.basec` [10, 22] tiene media 16 con el mismo abanico.
- **El generador y las placas hacen falta.** Lo contratado era 5.750 W en el piso y 15.000 en la nave, que nadie pasaba: `ENERGIA.*.limc` 4.600 W (un escalón real) en los dos, y a tope el piso (5.320 W) y la nave (5.760) se pasan.
- **Las rarezas se heredan y la doble cosecha sirve.** En las feminizadas con esquejes, fijar una rareza pasa de 33,3 a 4 cosechas (`ra_sin_semilla`), y «Doble cosecha» sube de ×1,06 a ×1,20 en las mesas de la nave y de KAIA (`prog_rebrote`).
- **Los documentos cuentan la cadena de calidad de verdad.** Decían +15 % y la cadena llega a ×1,35 (curado, manicurado y afinado), ×2,21 con ocho semanas en tarro, ×2,44 con las técnicas de EL ESQUEJE, ×3,04 con aroma único y ×15,22 con variedad rara. Al día `docs/ECONOMIA.md`, `GENETICA.md` y `ANALISIS.md`, y el mismo texto en la plantilla `tools/generar-docs.js`.
- **Descartado con la medida.** «79 de 88 variedades dominadas» es cierto, pero ninguna de las 88 (las 87 del repaso y la Ruderalis, que es landrace y no autofloreciente) queda sin motivo —79 en familia de la CannaDex, 46 madre o padre de receta, 31 en las colecciones de la tía— y retocar las cifras de variedades reales sería inventarlas; queda como regresión en la prueba.
- **La regresión de la 0.77, cerrada.** `S.molS` se creaba sin `Datos.CAL` y el oráculo compara el `S` entero: `tests/historia.gd` vuelve a 120 pasos y **0 diferencias** (eran 85).
- **La revisión por ataque, cerrada.** Siete ataques de un agente que no vio la construcción, todos resueltos: `obj_cache` no estaba en las gráficas de `tools/tests.sh` y la batería la mataba el reloj sin decir nada (ahora va con xvfb y `--sin-arranque`); `plazo_due` no tenía ninguna prueba y los otros dos caminos a `S.due` del capítulo 5 (la migración de `juego.gd`) se saltaban el arreglo (ahora pasan por él, acotados por la deuda, y sin la marca del plazo anterior se paga lo pactado, igual que la cuota de Molina); `tests/paleta.gd` calculaba los colores declarados sin usar y no los comprobaba (ahora es fallo: 45 comprobaciones); la clave de `OBJ_CACHE` no llevaba `Datos.CAL` ni `Datos.PLAY`, que en las pruebas cambian en vivo; y la Ruderalis, que es landrace, quedaba fuera de las variedades del repaso por estar en `AUTO.dex`.
- **Pruebas.** `tests/repaso_eco_gen.gd` nueva (61 comprobaciones, 0 fallos) y `extr_venta` 27/0 (las cantidades de una extracción que el club coge salen ahora del tope del día, no de una lista fija), `genetica` 34/0, `familias` 258/0, `rarezas` 54/0, `cannadex` 31/0, `clubs` 81/0, `nave` 32/0, `negocios` 350/0, `paleta` 45/0, `obj_cache` 184/0, `pendientes` 32/0, `historia` 120 pasos y 0 diferencias, `economia` en verde.

### Lo que quedaba del repaso (0.77, lo pidió el usuario: «Pues cumple con lo pendiente al 100% y compila»)

Los cuatro hallazgos de economía que el repaso 0.76 dejó en «recomendado», aplicados. Todos con claves nuevas que solo se leen con `Datos.CAL`, para que el oráculo del HTML (congelado en la 1.37) siga calcando cifra a cifra:

- **La cuota de Molina ya no es gratis cuando el negocio mueve miles.** `cuota_molina()` (`granja.gd`) cobra el máximo entre el soborno de siempre y el 5 % de lo facturado desde el último pago (`D.CUOTA_PCT`, marca `S.molS` con `S.sales` al pagar), y parar una orden de registro deja el calor en 75 en vez de en la mitad, así que la siguiente llega antes.
- **La luz se paga por lo que tienes enchufado.** Tarifa de potencia: lo contratado de serie son 3,45 kW… que nadie pasaba. Ahora `POTENCIA` (2.300 W de serie, escalones de 1.150 W a 6 €/día) cobra todos los días cada escalón de más, encendido o no (`Cultivo.potencia_w`, `Cultivo.factura_potencia`, sumada en la factura de la luz que ya sale en el título del menú CULTIVO), así que poner un LED de 720 W donde cabe uno de 400, o tres carpas con filtro de 150 y aire acondicionado, cuesta dinero.
- **Las máquinas caras rinden lo que cuestan.** La lavadora de extracción (900 €) y la máquina de static (4.500 €) rendían menos por gramo que la prensa de 250 €: `EXTR.lava.rendc` 0,14 → 0,19 y `EXTR.stat.rendc` 0,06 → 0,12, y el rosin premia la flor potente con `EXTR.rosin.topec` 75 → 80 % de THC.
- **Los locales de 30.000 € rinden lo que cuestan.** La quesería y la panadería vendían como el lavadero de 3.000 €: `NEGOCIO.k.<k>.basec` (330 y 310, contra 120 del lavadero) y `genc` (70 y 65) con el género a la medida (`neg_venta`, `neg_genero`).
- **El mar es volumen, no el mejor precio.** Cada destino pagaba por encima de los clubs: `MAR.rutas[*].pxc` baja de ×1,5/1,75/2,0/2,4 a ×1,1/1,2/1,3/1,4 (`mar_px`) y la bodega del atunero pasa de 40 a 25 kg (`kgc`, `barco_k`), para que un envío no amortice el barco.
- **Pruebas.** `tests/pendientes.gd` (25 comprobaciones, 0 fallos: la cuota por lo facturado, la tarifa por escalones con el carro de esquejes, el rendimiento de las dos máquinas y el tope del rosin, y lo que paga cada ruta, con y sin CAL); `tests/muelle.gd` y `tests/bodega.gd` calculan lo esperado con `mar_px`; `tests/economia.gd` sigue en verde (la deuda se salda igual con los tres perfiles de jugador) y `tests/negocios.gd` 351/0. La tarifa se cobra donde se cobra la luz de verdad (`Cultivo.avanza`), no solo en el título del menú.

### Repaso de estructura, arte, optimización y estadísticas (0.76, lo pidió el usuario: «mejoremos la estructura del juego… cómo está creado, los sprites, cómo funciona, la optimización… las estadísticas y esas movidas»)

Seis auditorías (arquitectura, rendimiento, riesgos, sprites, economía y genética) y, de lo que salió, lo que se arregla ahora:

- **Peso del paquete.** Los PNG del juego viajan crudos (`importer="keep"`), así que cada byte del PNG es un byte de la APK; pngjs los escribía con la estrategia Z_RLE y el atlas ocupaba el doble. `tools/png-opt.py` los recomprime sin pérdida (mismos píxeles, comprobado uno a uno) y los generadores ya escriben con la estrategia normal (`deflateLevel: 9, deflateStrategy: 0` en `tools/sprites/procesar.js` y `tools/godot.js`): `arte/atlas.png` 2.723.581 → 1.189.247 B y 2,49 MB menos en total. `tools/tests.sh` lo vigila con `png-opt.py --check`.
- **Cachés que soltaban lo que se estaba pintando.** `arte.gd`, `pinta.gd` y `procedural.gd` vaciaban su caché de golpe al llegar al tope (`cache.clear()`), el mismo fallo de los destellos que ya se arregló para las texturas en la 0.69.4. Ahora van por generaciones (`_cpon`/`_ctiene`, `cache_v`): al llenarse, lo de ahora pasa a ser lo de antes y lo que se vuelve a pedir sube otra vez.
- **Código muerto.** Nueve funciones que no llamaba nadie (`barrio_de`, `del_neg`, `bt_visible`, `en_mesa`, `gestiona_kaia`, `kc_N`, `es_chico`, `una_bola`, `ef_txt`); guarda en `metro_d()` (leía `S.metro` sin comprobar que existiera) y el cuerpo de `olor_nave` en `mundo.gd`, que no se ejecuta nunca y reventaba si se ejecutaba, como hueco de la cadena.
- **El techo del THC, el mismo en todas partes.** `Cultivo.THC_TOPE` (35 %) se aplica también en la nave y en KAIA: una mesa de Jack Herer podía salir al 45 %.
- **Los focos de la nave cumplen lo que prometen.** `FOCO_NAVE.rend` no se usaba en la cosecha de la mesa (el sodio anunciaba un +10 % que no llegaba); ahora entra en el cálculo, en la nave y en KAIA.
- **Sin arbitraje.** Comprar al por mayor y mandarlo por mar daba de +44 % a +72 % sin cultivar nada. `MERCADO.mayor.f` pasa de 1,6 a 2,8, por encima de lo que paga el mejor destino (×2,4 con el curado); `tests/negocios.gd` lo comprueba.
- **El árbol de generaciones crece.** Cannalope Haze, Neville's Haze y Chronic salían de la misma generación que sus padres (y de ahí, en cascada, Purple Haze, Chocolope y Hawaiian Snow); `gen` de Purple Afghani, Lemon Skunk, California Orange y Chemdawg, e historia de Afghani, Hindu Kush, Acapulco Gold y Malawi Gold. `tests/cannadex.gd` exige que el hijo sea de generación posterior a la de cada padre.
- **Pintado más barato.** `Atlas.frame_de`, la primitiva que comparten casillas, objetos, muñecos y la vista C (unas 160 llamadas por fotograma), memoriza lo que no depende del tiempo (`_fd_de`: claves, espejo, fps, bucle y celda); el hash profundo de la rejilla, que `_suelo_base` y `_suelo_mira` rehacían en cada llamada, se saca una vez por fotograma (`_mapa_gh`), y las farolas de un mapa sin `LAMPS` dejan de barrer el mapa entero en cada fotograma de noche (`_far_c`; el segundo argumento de `get()` en GDScript se evalúa siempre).
- **Errores de partida.** Hablar con el empleado después de dejar el local desde dentro reventaba la charla (`neg_o` sin `has`, y el muñeco se quedaba en pantalla: ahora avisa y `build_ents()` va con el `erase`); dejar el local se quedaba con el efectivo metido hoy sin decirlo (mismo aviso que la rama de fuera); vender un vehículo destruía lo que llevara el maletero (los lotes van a la caja fuerte y el abono a los botes, avisando); retirar del dispensario y vaciar el alijo del piso franco se saltaban el tope de la mochila (`libre_mochila()`, y lo que no quepa se queda), y el trabajador de la sala de KAIA se quedaba mudo tras cambiarle el puesto (`match` con rama `_:` y `build_ents()` al liberar el puesto).
- **Tras la revisión por ataque.** Siete ataques de un revisor que no vio la construcción, todos cerrados: el maletero del coche vendido ya no se vuelca sin mirar el sitio (si no cabe en la caja fuerte y la mochila, no se vende, y lo que cabe va primero a la caja); `FOCO_NAVE.rend` solo entra con `Datos.CAL`, para que el oráculo del HTML siga calcando; `metro_ya()` exige el día de apertura (`S.metro.d`), que solo pone `metro_dia`, así que la guarda nueva de `metro_d()` no abre Hiriburu por su cuenta; la tabla de generaciones de `tests/historia.gd` se recalculó desde `datos/datos.json` (57 variedades con `gen`) sin tocar el título del paso, que es la clave del oráculo; y los lotes comprados hechos llevan su fracción `cp` (ponderada por gramos como `cu`, `mc`, `af` y `ar`, y copiada por `junta_lote`, `mover_lote`, `cura_de`, `add_rosin` y `mover_rosin`), que les quita la prima de calidad al revenderlos: comprar al por mayor y revender ya no deja margen por ningún canal, ni en flor ni en extracciones.
- **Pruebas de los arreglos.** `kaia` 43/0 (retirar del dispensario con la mochila a tope deja el lote en la vitrina), `negocios` 351/0 (lo comprado hecho no gana prima y ningún canal paga más de lo que cuesta al por mayor, con la revista entera aprendida), `historia` 120 pasos · 0 diferencias con el HTML. `tools/tests.sh` llama a `png-opt.py --check` y a `virtuales.py --check` desde la carpeta buena.
- **El informe.** Los 69 hallazgos de las seis auditorías, con lo aplicado y lo que queda medido para la siguiente tanda, en `docs/REPASO-ESTRUCTURA.md`.

### La letra propia, también en el móvil (0.75.1, lo vio el usuario: «la nueva fuente de texto… ¿por qué no lo has aplicado?»)

- `fuentes/RiberaPixel.ttf` y `RiberaPixel-Bold.ttf` iban como recurso importado (`importer="font_data_dynamic"`): al exportar, Godot cambia el archivo de `fuentes/` por su `.fontdata`, así que `FileAccess.get_file_as_bytes("res://fuentes/RiberaPixel.ttf")` devolvía 0 bytes en la APK, el `FontFile` se quedaba vacío y el texto salía con la reserva del sistema (la sans del móvil). En el escritorio el archivo sí está, y por eso las pruebas no lo veían.
- Los dos `.import` pasan a `importer="keep"`, como los `woff2`, y el archivo viaja entero en el paquete.
- Prueba: bloque 6 de `tests/fuentes.gd`, que exige `importer="keep"` en las seis letras que el juego lee con `FileAccess` (39 comprobaciones, 0 fallos; con el `.import` de antes, 1 fallo).

### Sin alusiones a terceros en el código ni en los archivos (0.75, lo pidió el usuario: «Que en el código y archivos no haya ningún comentario o alusión a algún estilo de algo que tenga copyright»)

- Fuera los nombres de franquicias y consolas comerciales de comentarios, documentos y textos (`docs/ESTUDIO.md`, `docs/ORIGINALIDAD.md`, `CONTEXTO.md`, `README.md`, `docs/PROMPTS_SPRITES.md`, `prompts/*.json`, `src/audio.js`, `src/isogame.js`): se habla de «portátil de 16 bits», «franquicias comerciales» y «un simulador de granja comercial». `tools/ficha.py` mide las fichas sin nombrar marcas.
- La herramienta de sprites deja de nombrarse: carpetas `tools/sprites/sprgen-*`, scripts `sprgen_*.py`, `docs/SPRITES-GEN.md`, constantes `SPRGEN*` y, en los comentarios, «el generador de sprites». Los créditos del juego ya no la citan y las cuatro filas viejas salen de `i18n/strings.csv` (6.905 filas).
- El asistente de desarrollo tampoco se cita en documentos («el asistente de código»).
- Se quedan como están, por ser configuración que no viaja en el juego y sin la que la herramienta no funciona: `.mcp.json`, `.claude/`, el nombre de la rama de git y la llamada `window.claude` del HTML congelado.
- Pruebas: `licencias` 27/0, `retratos` 474/0, `acceso` 111/0 y la batería entera.

### Solo WOLFCADE en los créditos (0.75, lo pidió el usuario: «Quiero que únicamente como creador del juego aparezca WOLFCADE, como empresa de desarrolo de juegos y los beta tester»)

- `CREDITOS` (`src/juego.gd`) queda con el título y la versión, «Un juego de WOLFCADE.», los ocho BETA TESTERS, el aviso de FICCIÓN y la línea que remite a CRÉDITOS · LICENCIAS. Fuera «Hecho con Godot Engine», AGRADECIMIENTOS, ARTE (el generador de sprites), MÚSICA Y SONIDO y FUENTES.
- `licencias()` no se toca: Godot (MIT), las tres fuentes enteras, los avisos de Android, la Apache 2.0 y las partes de terceros siguen completos en CRÉDITOS · LICENCIAS.
- Inglés al día en `i18n/partes/juego.csv`. Pruebas: `tests/licencias.gd` 27/0 (el bloque 3 ahora exige WOLFCADE y los beta testers, y que CRÉDITOS no nombre a terceros) y `tests/ciclo.gd` 0 fallos.

### EL ESQUEJE, la revista mensual de cultivo (0.75, lo pidió el usuario: «Molaría que hubiese un periódico del cannabis o alguna revista, desarrolla»; solo Godot, con `Datos.CAL`)

- **Un número por mes del calendario** (el n.º 1, el del mes en que empieza la partida; `rev_num`, `rev_mes`), armado con el estado de la partida: portada con **titular según el nivel de la policía, la ley del muelle, la Copa y el hilo de la tía**; LA VARIEDAD DEL MES (una de `STRAINS`, con su pista de `CAZA` o de `REGALO` si aún no la tienes); TALLER; MERCADO con los precios de verdad (lonja, clubs y catadores); LA COPA Y LAS CATAS; CLASIFICADOS; CARTAS; y LEGAL. Se lee con el lector de siempre (`leer`), con su plano de detalle al abrirla (gesto `revista`).
- **Doce técnicas de cultivo reales**, una por número, que ciclan: poda apical, lavado de raíces, defoliado, trasplante a tiempo, malla horizontal, riego por peso, tricomas al corte, secado lento, madres por turnos, calor de fondo, limpieza entre ciclos y curado en tarro. La primera vez que se lee un número **la técnica se aprende** y **da su efecto de verdad**, pequeño y con tope (`Cultivo.rev_bono`, `REVISTA.tope`): cosecha +15 % como mucho (`gramos_planta`), calidad +12 % (`calidad`), THC +2 % (`thc_cosecha`), moho −25 % y esquejes que aguantan un día más (`esq_dias`). Nada de dosis ni de cifras de abono.
- **Dónde se compra** (4,50 €): el quiosco de prensa del Ensanche, los dos growshops (GROW IBARBIDE hace su 10 %), los estancos y el puesto de la panadera del mercado de la Ribera. **Suscripción** de doce números (45 €) en la tienda online: llega al buzón el día 1 de cada mes, con SMS.
- Los números se guardan y se releen desde la MOCHILA (`rev_menu`), con la ficha de lo que llevas aprendido (`rev_ficha`).
- `tools/revista.py` → `REVISTA` en `datos.json`; `godot/src/revista.gd` (cadena … → acto3 → **revista** → retencion → juego), `S.rev = {col, tec, sus}`; portada a mano en `tools/sprites/a-mano/gestos.py` (`gs-f-revista`). Prueba nueva `tests/revista.gd` (119 comprobaciones), con el caso reservado de los doce números leídos: cada efecto queda exactamente en su tope y el n.º 13 recicla la técnica del n.º 1.

### El fondo negro de la iglesia (0.74, lo vio el usuario: «ahí en la iglesia también se ve como el sprite tiene un fondo negro»; solo Godot, con `Datos.CAL`)

- El sprite no tenía nada: las casillas de un edificio llevan en `g` claves sin arte de suelo (`wall_`, `roofT_`, `roofB_`, `win_`, `door_`), así que **donde la fachada es transparente** —el hueco entre las dos torres de la parroquia de Zorroza, el alero del molino, el remate de la catedral— se veía el negro de debajo, como un marco alrededor del campanario.
- Ahora, antes del edificio, se pinta el **suelo de la casilla pisable más cercana** (la acera, la plaza o el agua que lo rodea), buscando primero hacia abajo: `_tile_hay` y `_suelo_base` en `pinta.gd`, con la clave de cada casilla calculada una vez por mapa.
- Prueba nueva `tests/negro_render.gd` (gráfica): pinta 27 mapas enteros, trozo a trozo, y busca cuadros lisos de 8 × 8 muy oscuros. Con el código de antes, 32 en Zorroza, el Casco Viejo y Abando; ahora, ninguno.

### El agujero negro de la calle (0.74, lo vio el usuario: «¿Y ese pedazo de error en el mapa?»; solo Godot, con `Datos.CAL`)

- El **carril de entrada del aparcamiento** (y el suelo del propio aparcamiento) se ponían con la clave `road`, que **no existe en el atlas**: `_arte_tile` no pinta nada y la casilla se queda negra, un tajo negro en la acera de hasta 20 casillas. Ahora es `roadX`, el asfalto de cruce del mosaico (`mo-roadX`), que sí tiene arte y sigue contando como vía (`APARC_VIA` va por `begins_with("road")`).
- 54 casillas negras en 6 mapas: Puerto Viejo (17), Abando (15), el Casco Viejo (14), Zorroza (3), Valdehierro (3) y Errotabarri (2).
- Prueba nueva `tests/suelo_negro.gd` (90 mapas montados): ninguna casilla de `g` se queda sin arte de suelo y sin un sprite de edificio que la tape. Con el código de antes, 6 mapas con fallo.

### Las licencias de las bibliotecas de Android, dentro del juego (0.74)

- CRÉDITOS → LICENCIAS añade el bloque **ANDROID: BIBLIOTECAS DE TERCEROS** (Play Billing, Play Games v2, AndroidX y Sentry) con su aviso de copyright y el texto entero de la **Apache 2.0** y de la **MIT** de Sentry, que es lo que esas licencias obligan a incluir: `godot/licencias/AVISOS-ANDROID.txt` y `APACHE-2.0.txt`, metidos en el `include_filter` del export.
- Prueba nueva `tests/licencias.gd` (23 comprobaciones): los archivos existen, van en la exportación y la pantalla trae todos los avisos y textos.
- De paso, `i18n.py cuenta` vuelve a 0: el nombre del jugador de la medida de rendimiento y los nombres de archivo de la fuente quedan marcados `# i18n-no`. Y `package.json` lleva una descripción propia en vez de citar otro juego.

### La ficha del diálogo, centrada otra vez (0.74, lo dijo el usuario: «el sprite no está centrado donde debería… hay píxeles de aire que no los cuentas»; solo Godot, con `Datos.CAL`)

- Medido en la captura: el busto sí estaba centrado por su cuadro de 64 u, pero la **cinta del nombre** cuelga por debajo, así que la ficha entera quedaba 24 px por debajo del centro (60 px de aire arriba, 16 abajo).
- El **margen de la ficha al canto** pasa de 5 a 8 u (`RETRATO_M`): los mismos 40 px por la izquierda que por arriba y por abajo (lo dijo el usuario: «desde el borde hasta el sprite tendría que haber la misma distancia»).
- La **caja se redondea a un alto par** en píxeles de rejilla (el alto del texto, a un múltiplo de 4 u): con 406 px la ficha caía a 40 px del borde de arriba y 36 del de abajo, y con 410 quedan 40 y 40 exactos (lo dijo el usuario: «no está perfecto, está casi»).
- Se quita la bajada de media cinta de la 0.74 (se había puesto para que el eje del busto fuera el del texto, y a la vista quedaba peor): **la ficha entera, marco y cinta, va centrada en la caja**, y el reparto se redondea en vez de truncar (`roundf`), que deja 1 u de diferencia como mucho.
- `tests/capturas_ui.gd` lo comprueba por el aire de arriba y el de abajo de la ficha (antes medía el eje busto-texto): 12 pantallas, 0 cortes. `tests/retratos.gd`, 474 comprobaciones, 0 fallos.

### El cuadro de texto, de 4 líneas como mucho (0.74, lo pidió el usuario: «que el cuadro de texto únicamente pueda tener máximo 4 líneas… o igual bajarle un poco el tamaño de la letra»; solo Godot, con `Datos.CAL`)

- La caja mide siempre **4 líneas** (`DLG_LINEAS`) y el texto que no cabe se **parte en páginas** que se pasan con A como siempre (`paginas_dlg` en `ui.gd`, desde `say`): el corte va por palabras, nunca a mitad de una.
- Si una página sigue pasándose (una palabra larguísima, un idioma más ancho), el **cuerpo baja** de medio en medio punto de `DLG_FS` (9,5 u) a `DLG_FS_MIN` (7,5 u) con el ancho ya medido del Label (`_mide_dlg`, llamado desde `_coloca`); si ni al mínimo cabe, se quita el tope de alto y la caja crece, que es mejor que cortar texto.
- El alto fijo lo pone `_pon_dlg_txt` y las líneas se cuentan como las parte el Label, por palabras (`_lineas_dlg`).
- Prueba `tests/dialogo_lineas.gd`: los 120 textos más largos del juego, con retrato y sin él, página a página, midiendo el Label de verdad (`get_line_count`).

### El cuadro de texto y el menú (0.74, lo dijo el usuario: «el cuadro de texto y el menú están mal, no están perfectos»; solo Godot, con `Datos.CAL`)

- La **cabecera del menú** arranca en la misma columna que las etiquetas de la lista (un espaciador de 10 u + la columna del icono, con la separación del contenedor a 0, que metía 4 u de más) y el texto de la derecha acaba donde las cifras de las filas. El ancho de la columna del icono (`ic_w`) se calcula ahora antes de pintar el título.
- El **texto del diálogo**, centrado en la caja (su alto lo manda el busto y se apoyaba arriba): `vertical_alignment` y `size_flags_vertical` en `_estilos`.
- El **busto y el texto, al mismo eje** (lo dijo el usuario: «la línea que pasa por en medio del sprite y por en medio del texto no está en el mismo punto»): lo que se ve del busto acaba donde empieza la cinta del nombre, así que la ficha baja media cinta; medido en la captura, de 15 px de desfase a 3,5.
- La **caja del diálogo, más alta** (lo dijo el usuario: «hay hueco encima y debajo de la foto, pero el texto está ajustado»): margen vertical de 11 u (antes 8), para que el texto tenga aire como la foto.
- La **máquina de escribir** ya no reescribe el texto letra a letra (`dlg_txt.text`), sino que lo pone entero y descubre las letras con `visible_characters`: el bloque no se mueve mientras se escribe y se puede centrar.

### Todos los textos, centrados (0.74, lo pidió el usuario: «tienen que estar todos los textos, centrados y maquetados correctamente, en botones, cuadros de texto y demás»; solo Godot, con `Datos.CAL`)

- El texto de los mandos (SONIDO, START, MÓVIL, A y B) quedaba ~1 píxel de rejilla alto y medio a la izquierda dentro de su pastilla: Ribera Pixel dibuja la mayúscula en la parte de arriba de la caja de línea y el píxel de separación cuelga a la derecha. Se compensa con el margen de la caja de cada botón (`BOTON_DY`, `BOTON_DX` en `_estilo` de `ui.gd`), que es lo que Godot usa para centrarlo.
- La letra, con el alto de línea centrado en la mayúscula (`setupHorizontalHeader` de 9/−2, antes 8/−2).
- `tests/capturas_ui.gd` lo mide en la imagen ya pintada (`_mira_botones`: la tinta clara dentro del botón contra el centro del botón, con 3/4 de píxel de rejilla de tolerancia) y comprueba además (`_mira_centrado`) que ningún botón se queda corto para su texto, que un texto centrado cabe en su caja y que lo que va dentro de cada caja (diálogo, menú, aviso, nombre, ficha de la carpa) respeta su margen a los dos lados: 12 pantallas, 0 cortes.

### La tipografía, maquetada (lo pidió el usuario: «hay que maquetarlo bien, la tipografía»; solo Godot, con `Datos.CAL`)

- **Espacio de 4 px** (antes 3): el número ya no se pega a la palabra («Agua 70 %»).
- **Cifras tabulares**: las diez al mismo avance, así los precios y las columnas de números cuadran unos debajo de otros.
- El **%** rehecho: los dos ojos en las esquinas y la barra entre ellos (antes el ojo de abajo se comía la barra y se leía como una X). El **1** con pie entero y el **7** con el travesaño corto, que se confundían con la i y con la Z.
- El **diálogo**, con aire: caja de 8 × 12 (antes 6 × 10), cuerpo de 9,5 u (10) e interlineado de 14,5 u (13,5), para que el texto no se coma el recuadro.
- `tests/capturas_ui.gd` comprueba además que el icono de cada fila y su texto van a la misma altura (menos de 1 u): 12 pantallas, 0 cortes.

### Ribera Pixel, de serie en el juego (lo pidió el usuario: «actualízalo y a ver qué tal se ve»; solo Godot, con `Datos.CAL`)

- `_fuente_de` en `ui.gd` carga **Ribera Pixel** en los tres sitios: `letra` (Regular), `negrita` (Bold) y `display` (Regular), sin suavizado, para que cada píxel de la rejilla caiga entero. Sin `Datos.CAL` (las pruebas de píxel contra el HTML) siguen Atkinson y Press Start 2P, que es contra lo que están hechos los oráculos.
- Dos arreglos de maquetado que destapó la letra nueva: la ficha de la carpa pasa de 66 a **74 u** de ancho (con `Carpa 100×100` se cortaba con puntos suspensivos) y la cabecera de los menús con dos textos reserva **4 u de hueco** entre ellos (en START la fecha y el dinero se tocaban: «08:00150 €»).
- `tests/capturas_ui.gd` comprueba ahora ese hueco de la cabecera: 12 pantallas, 0 cortes.

### Ribera Pixel, la fuente propia (lo pidió el usuario: «analices y las modifiques para que no tengamos problemas con copyright, de las típicas letras de una franquicia comercial, y así conseguimos un detalle más original»)

- Las siete que mandó, analizadas una a una por los metadatos de su archivo: solo **Good Old DOS** es libre (SIL OFL 1.1). Las otras seis son no comerciales (FontStruct NC, CC BY-NC-SA) o «all rights reserved», y **Parisienne** además prohíbe las obras derivadas. Tabla en `tools/fuente/LICENCIAS-ORIGEN.md`.
- **Ninguna se ha tocado**: modificar una fuente con copyright crea una obra derivada, que sigue infringiendo. Solo sirvieron de referencia de estilo.
- En su lugar, **Ribera Pixel**: 138 glifos dibujados píxel a píxel (`tools/fuente/glifos_may.py`, `glifos_min.py`, `glifos_sig.py`), con mayúsculas, minúsculas, cifras, signos, todo el español (ñÑ, acentos, diéresis, ¿¡, «») y los símbolos del juego (€, ·, ▲▼◀▶, ★, ≈, →, …). Caja de 7 filas, altura de x de 5, descendentes de 2, trazo de 1 px y anchos variables.
- **Rehecha al aire de Good Old DOS** (lo pidió el usuario, «molaría que fuera más parecida a Good Old DOS»): caja de 12 × 9, asta de 2 px con remates y monoespaciada. **Descartada** (lo dijo el usuario: «me gustaba más la anterior… cuando has cogido todas y has hecho un mix»); queda en el commit 5b54980 por si vuelve a hacer falta.
- **Dos pesos sobre el dibujo del mix** (lo pidió el usuario: «que tenga Bold, Regular, Cursiva…» y luego «con tener la regular y la negrita, vale… lo de la cursiva igual lo quitamos», que el juego no usa cursiva). Se vuelve al dibujo original —caja de 7 filas, altura de x 5, descendentes 2, trazo de 1 px, **anchos variables** (proporcional) y 1 px de separación— y la **Bold** sale de él por código, engordando cada píxel 1 px a la derecha (trazo 2; el avance crece con el glifo). `engorda`, `ESTILOS` en `tools/fuente/ribera_pixel.py`; `inclina` (la oblicua por bandas de 3 filas) se queda en el archivo, sin usarse, por si algún día hace falta.
- Rasgos propios: esquinas de las curvas achaflanadas (O, C, G, Q, S), vértices en punta cerrados con un píxel (A, M, N, V, W), R de pata diagonal, G con espolón, Q con la cola fuera de la caja.
- `python3 -I tools/fuente/ribera_pixel.py` escribe los dos TTF en `godot/fuentes/` (`RiberaPixel.ttf` y `-Bold`; cada píxel un cuadrado exacto de la rejilla, 1 px = 100 unidades, upm 1000) con `macStyle` y `fsSelection` correctos, y la muestra `tools/fuente/muestra-ribera-pixel.png` con los dos pesos. `tests/fuentes.gd` (33 comprobaciones, 0 fallos) comprueba que Godot carga los dos, que traen los 132 caracteres del juego, que son proporcionales, que cada avance es de píxeles enteros y que las cursivas no están.
- **Todavía no está puesta de serie**: cambiarla toca todas las pantallas y las pruebas de píxel (`pantallas.gd`, `capturas_ui.gd`), así que espera el visto bueno.

### 0.73.0 (código 102) · Créditos al día (lo pidió el usuario: «quiero que actualices bien los créditos y añadas a Josu, a Ander, a Bitxone, a Edorta»; solo Godot)

- Los beta testers, los ocho: Kerman, Ibai, Adrián, Urko, **Josu, Ander, Bitxone y Edorta**.
- **ARTE**, lo que hay de verdad hoy: del generador de sprites, los personajes, los muebles de los locales y parte de los escenarios, revisados y retocados a mano; a mano y píxel a píxel, las carpas por dentro, las plantas, el equipo, las extracciones, los planos de cerca de cada acción, la calle y sus firmes, los pueblos, las zonas de ciudad, los interiores, los vehículos, los iconos, la interfaz y el icono de la app.
- **MÚSICA Y SONIDO**: las canciones por zona, hora y momento, compuestas y grabadas para el juego (faltaban: solo se nombraba el chiptune), más el chiptune y sus efectos.
- **FUENTES**: la DejaVu Sans, que se usa de reserva para los glifos que no trae la del móvil y cuya licencia ya salía en LICENCIAS, ahora también aquí.
- **FICCIÓN**: Ibarbide y Hiriburu con los demás sitios, los negocios, y la línea de que las zonas de ciudad son un homenaje de forma, sin rótulos, escudos ni marcas de nadie.
- `CREDITOS` en `godot/src/juego.gd`, con su inglés en `godot/i18n/partes/juego.csv`; `tests/ciclo.gd` comprueba los ocho nombres.

### 0.72.0 (código 101) · El maquetado de la interfaz, repasado (lo preguntó el usuario: «el maquetado de la UI sería posible analizarlo y mejorarlo?»; solo Godot, con `Datos.CAL`)

- Un director de interfaz miró las doce pantallas de `tests/capturas_ui.gd` en un móvil de 2400 × 1080 a 420 ppp y de ahí salen seis arreglos:
  - **La pregunta ya no se tapa**: el menú de opciones de un `ask` se colocaba a 49 u fijas del suelo, pero una caja de diálogo con busto mide unas 70, así que el menú caía encima y escondía lo que se preguntaba. Ahora se apoya justo encima del diálogo (`_coloca` en `ui.gd`).
  - **El HUD no sale con el menú abierto**: con START, la tienda, la CANNADEX, la MOCHILA, OPCIONES u OBJETIVO, la fecha, la hora y el dinero salían dos veces (el recuadro y la cabecera del menú). El HUD se esconde mientras dura el menú y vuelve al cerrarlo (`hud_tapado`; antes se escondía y el bucle lo devolvía al fotograma siguiente).
  - **Los mandos se leen sobre cualquier fondo**: A, B, START, MÓVIL y SONIDO eran translúcidos al 55 % y sobre la pared del piso la B daba 3,3:1 de contraste (sobre el negro, 12:1). Relleno al 82 % y canto al 45 % (`MANDO_ALFA`, `MANDO_CANTO`).
  - **La marca de «sigue la lista»**, de 5 a 8,5 u de alto y de letra 6 a 8 (`FLECHA_H`, `FLECHA_FS`): se ve y se toca.
  - **El pie de los menús** reservaba siempre dos líneas para una descripción que casi siempre ocupa una: queda una fila más de lista y sin hueco en blanco debajo (`desc_min()`).
  - **El borde izquierdo de las listas, recto**: las filas sin icono reservan su hueco y la flecha de las secciones («▸ Semillas») va en la columna del icono, no delante del texto, así que ya no hay dos triángulos seguidos en la fila elegida.
  - Y las cajas de vida del combate ya no se apartan del botón MÓVIL, que en el combate está oculto (`be_r`).
- `tests/capturas_ui.gd`: cuatro pantallas más (OBJETIVO, la vista de carpa, una pregunta con opciones y el aviso de arriba) y cuatro comprobaciones nuevas de maquetado (el menú no pisa el diálogo, el HUD no sale con el menú, las etiquetas de una lista arrancan todas en la misma columna y la marca ▲▼ mide 8 u o más): 12 pantallas, 0 cortes; con el código de antes, 9.
- Queda sin tocar lo que el informe daba por discutible: el ancho variable de las cajas de la derecha, la medida del diálogo con busto y sin él, y las tres líneas de la caja del jugador en el combate.

### 0.71.0 (código 100) · El letrero de los clubs entero, la luz del armario y la web guardada en el móvil (lo dijo el usuario: «pues el letrero es importante», «la lámpara CFL… no se ve la luz cuando está encendida» y «que el host esté mucho más libre»; con `Datos.CAL`)

- El letrero de los clubs, entero (lo dijo el usuario: «pues el letrero es importante»; solo Godot): el CLUB de los tres clubs de pueblo se leía cortado por la mitad de abajo. La causa: el sprite de la puerta cubre las 32 últimas filas del edificio en 32 px de ancho y, al subirlo a la medida del protagonista (0.69.2), su dintel repintado se comía la parte baja de la placa que tenía justo encima. Ahora la placa de latón del club de Puerto Viejo y la crema del de Valdehierro suben con su fachada (`FACHADA` en `tools/sprites/a-mano/puertas_altas.py`, como ya hacían el bar, el club del Ensanche y GAUA), con su farol y su aplique; y la del Casco Viejo, que la pisaba por el lado, pasa al estuco de encima del portal (`locales.py`). De paso, las tres puertas que iban corridas con `dx` (la asociación, el club del Casco Viejo y el bajo de las setas) se recortan ya en su sitio y `CORRE` se queda solo con la del casco. Prueba: `tests/puertas_libres.gd` mira además, por cada fachada con rótulo (los tres clubs, la asociación, el club del Ensanche y GAUA), que su caja no cae en el rectángulo de la puerta y que la puerta cerrada no le tapa ni un píxel (63 comprobaciones, 0 fallos; con el arte de antes, 57 px del CLUB de Puerto Viejo y 27 del Casco Viejo tapados). Referencias nuevas de `puerto-tarde` e `ibarbide` en `tools/ref/pantallas/`.
- `tests/kaia_cult.gd`, sin fallos a ratos: no fijaba el azar, así que `Cultivo.azar()` caía en `randf()` y una plaga secaba a veces la planta de la carpa (3 de 12 pasadas, también con el código de antes). Ahora empieza con `Cultivo.pm = 4242`, como el ciclo y el billar: 8 de 8 pasadas en verde.
- Nada tapa una puerta ni su rótulo (lo dijo el usuario: «seguramente algún letrero o algo tapará las puertas de varios lugares»; solo Godot, con `Datos.CAL`): al entrar en un mapa de calle, el mobiliario que deje píxeles sobre el hueco de una puerta que se entra, o sobre los 64 px de encima donde va el rótulo del local, se quita de ahí (`puertas_libres` y `_tapa_puerta` en `mundo.gd`, junto a `arboles_fuera`; no se corre de sitio, que las farolas van a ritmo fijo; sin CAL vuelve). Dos farolas tapaban la puerta de la estación de Zorroza y la de la catedral del Casco Viejo. Prueba nueva `tests/puertas_libres.gd` (45 comprobaciones, 0 fallos; con el código de antes, 2 fallos), y `tests/bilbao.gd` acepta que falte la farola que taparía una entrada.
- Dos sprites que no tenían sentido (lo dijo el usuario, con sus capturas: «hay ciertos sprites que no funcionan bien ahí»; solo Godot, con `Datos.CAL`): **el aparcamiento**, que era un rectángulo de asfalto plantado en medio de la acera sin salida a ninguna calle, ahora se entra desde la calle: si no toca una vía, se le traza un carril de una casilla desde la boca de su pasillo hasta la vía más cercana o hasta la puerta de carretera del pueblo, por donde se anda y sin pisar nada (`_aparc_ruta`, `APARC_CARRIL`, `APARC_VIA`, `_aparc_puertas` en `calle.gd`; sin CAL vuelve el suelo de antes). Los diez aparcamientos quedan conectados: cuatro ya lo estaban y seis llevan carril (Puerto Viejo 17 casillas hasta la carretera, Abando 15, Casco Viejo 14, Zorroza y Valdehierro 3, Errotabarri 2). Y **el ventilador de pinza** de la vista C, que a 55 cm se quedaba medio tapado dentro de la copa de la planta de al lado, ahora sube con ellas: pinzado al poste justo debajo de la boca del foco, contando el aire que el sprite lleva encima (`VENT_BAJO`, `vaire` en `vista.gd`). Pruebas: `aparc_bilbao` 85/0, `bilbao` 426/0, `vehiculos` 163/0, `conexiones` 153/0, `solapes` 73/0, `atrezo` 54/0, `capas` 48184/0, `pantallas` 62 escenas sin diferencias, `kaia_vista` 272/0, `luz_carpa` 213/0 y `ciclo` 0 fallos.
- La web, con la marca de la casa (plugin **WOLFCADE Web 1.1.0**, antes Kuboplay Web; `wolfcade-web/`, lo pidió el usuario: «la empresa se llama WOLFCADE… dejarlo bien llamativo, con espacio para los anuncios»): el nombre del plugin, la barra de arriba, el pie y el titular por defecto dicen WOLFCADE; carpeta y archivo renombrados (la clave de los ajustes, `kpweb`, se queda: así no se pierde lo guardado). La portada, con insignias bajo el botón, el botón con pulso, las dos capturas del juego («Así se juega», `img/cap-plaza.jpg` y `cap-club.jpg`, sacadas de las de la ficha de la tienda) y cuatro huecos de anuncios en vez de dos: arriba, del medio, una columna de 300 × 600 a la derecha en pantallas anchas (`ad_side`, que en el móvil baja al final) y abajo. Ningún anuncio, por ancho que sea, estira la página en el móvil (`min-width:0` en las columnas, `contain:inline-size` en el hueco y todo recortado a su ancho), y eso se comprueba midiendo en Chromium a 390 y a 1200 px (`tools/wolfcade-portada.js`: 0 desbordes, con cuadros en el sitio de cada anuncio). Zip en `descargas/wolfcade-web-1.1.0.zip`.
- La portada de la web, con el arte del juego (`wolfcade-web/`): el rótulo LANDRACE HUNTERS en vez del título de texto (con el `<h1>` detrás para los buscadores y los lectores de pantalla), y debajo del botón el club, el protagonista y una planta sobre una línea de suelo; la hoja, de marca de agua en los tres recuadros. Los cinco PNG salen del propio juego (`descargas/portada/`, pixelados y a escala entera) y pesan 20 KB en total. Para verla sin WordPress: `php tools/kubo-portada.php <salida.html>` y `node tools/kubo-portada.js <salida.html> <capturas>` (móvil y ordenador). Zip en `descargas/kuboplay-web-1.1.0.zip`.
- Las letras del juego, con todos sus glifos (MAESTRO [10]): prueba `tests/fuentes.gd` que recorre carácter por carácter todo el texto de verdad del juego (`i18n/strings.csv` y `datos/datos.json`) más los símbolos de los menús, y comprueba que cada letra (Atkinson normal y negrita, Press Start 2P) o su reserva propia (DejaVu, subconjunto) sabe dibujarlos: acentos, ñ, ü, ¿, ¡, el euro, las flechas y las estrellas. Comprueba además que ninguno sale como la caja de «sin glifo» (comparado con U+E000, del área privada), que cada letra lleva su reserva propia antes que la del móvil y que las cuatro van dentro del paquete exportado, ahora también nombradas en el `include_filter` del preset (`fuentes/*.woff2`, `*.ttf`, `*.otf`); 21 comprobaciones, 0 fallos.
- El juego, guardado en el móvil (plugin 1.7.0, lo pidió el usuario: «que el host esté mucho más libre»): un trabajador de servicio (`wordpress/game/lh-sw.js`, servido por `/<dirección>/sw.js` desde `Landrace_Hunters::sw`, con la versión, la lista de archivos y la página puestas arriba por el PHP) guarda el motor y el paquete en el navegador la primera vez. Después, abrir el juego no le pide ni un archivo al servidor y arranca aunque no haya conexión (la página, red primero y caché de respaldo); al subir de versión cambia el nombre de la caché, se rehace sola y se borran las viejas. La caché del navegador pasa de un día a un mes con `stale-while-revalidate` y el `.pck`, ya cifrado, sale de la compresión (no baja nada). Prueba `tools/web-sw.js` (servidor que imita al PHP + Chromium): 1.ª visita 6 archivos, 2.ª visita 0 y, con el servidor apagado, el juego abre igual; 5 comprobaciones, 0 fallos.
- La web, cifrada y con portada (lo pidió el usuario: «que los scripts no se puedan leer del paquete» y «sprites para la portada de la web»): `node tools/wordpress.js --cifrar` exporta el index.pck cifrado con AES-256 (`encrypt_pck`, `encrypt_directory`, `encryption_include_filters="*"`, la clave por `GODOT_SCRIPT_ENCRYPTION_KEY`) desde `~/.landrace/pck.key` (64 hex, fuera del repo) y con el motor de la plantilla compilada con esa clave (`tools/plantilla-web.sh`: Emscripten 4.0.11 y `scons platform=web target=template_release threads=no` con `SCRIPT_AES256_ENCRYPTION_KEY` → `~/.landrace/web_nothreads_release.zip`); sin esa plantilla, `--cifrar` se niega. Plugin 1.6.9, el primero cifrado: en el index.pck no queda ni un nombre de archivo (`res://src`, `juego.gd`, `datos.json`: 0 apariciones, 92/5/1 en la 1.6.8) y en Chromium arranca igual. Y cinco PNG con fondo transparente para la portada, a unos 512 px de alto y escala entera (`descargas/portada/`: protagonista, planta, club, hoja y el rótulo LANDRACE HUNTERS con la fuente y los colores del título).
- Más fluido en la web (lo pidió el usuario: «que no vaya petado… por más que no haya un servidor y sea un hosting, que vaya lo más fluido posible»; plugin de WordPress 1.6.8): cada trozo de 16 × 16 casillas del suelo se pinta una sola vez en su SubViewport (`UPDATE_ONCE`) y se enseña con un Sprite2D, en vez de que el motor vuelva a procesar sus 256 casillas cada fotograma (la calle, de 208 a 59 llamadas de dibujo y de 2.232 a 623 objetos); la lluvia y la nieve, en un solo dibujo de triángulos (`_rects_lote` en `pinta.gd`: 340 rectángulos → 1) y sus hashes, una vez. Medido en Chromium sin tarjeta (SwiftShader, `tools/web-rend.js` y `--rend` en `juego.gd`): casa 31 → 33 fps; calle 20 → 29, barrio alto 16 → 28, Abando 18 → 30 y Casco Viejo 18 → 30. Los píxeles, iguales: `tests/suelo_cache.gd` y `tests/lluvia_lote.gd` (nueva: 45 comprobaciones, 0 fallos; 36 fallos sin pintar el lote).
- La luz del armario (lo dijo el usuario: «la lámpara CFL… no se ve la luz cuando está encendida» y «si no está encendido, no hay nada que refleje la luz en las paredes»; con `Datos.CAL`): el CFL encendido, con su blanco azulado más fuerte (`LUZ_CAL` y `luz_c` en `arte.gd`: color 150, 205, 255 a fuerza 1, antes 220, 240, 255 a 0,6, que se perdía en la pared plateada), que tiñe el suelo, las macetas y la pared bajo la campana; y la carpa apagada, también sin plantas, a oscuras y sin luz en las paredes, con la luz verde de trabajo (lo pidió el usuario: «como si tuviese luz verde en el armario para no joder las plantas en crecimiento y flora sobre todo»; `Arte.VERDE_C`, lo que se ve multiplicado por 0,09/0,26/0,12, en vez del `NOCHE_C` gris de antes); la campana, sus poleas y el depósito, también (lo dijo el usuario: «el foco se tendría que ver a oscuras»), y lo mismo en la carpa de las madres y en las mesas de KAIA (`Arte.VERDE_R`). `tests/luz_carpa.gd` (con el código de antes, 3 fallos) y `tests/madres_vista.gd`, al día. En todas las carpas y con todos los focos (lo dijo el usuario: «lo mismo tiene que pasar en todas las carpas y con todas las luces»), y sin el reflejo de arriba con el foco encendido (lo dijo el usuario: «arriba… salen como un poco de reflejo… es un error»): con CAL, `Arte.luz` deja vacías las filas por encima de la boca de la carpa (`VCA.boca`); `tests/luz_carpa.gd` recorre las 56 combinaciones de carpa y foco (213 comprobaciones; 56 fallos sin el arreglo).

### 0.70.0 (código 99) · Cosas que hacer en cada pueblo, un día más corto y los ladrones de noche (lo pidió el usuario: «que haya cosas para hacer en cada pueblo… que la historia tenga algo que ver», «el tiempo del día… un intermedio» y «que por el día no aparezcan carteristas, ni ladrones… que sea la noche»; con `Datos.CAL`)

- La ruta de la tía (`tools/ruta_tia.py` → `SECUNDARIAS` con `tia` y `RUTA_TIA` en `datos.json`): seis recados, uno por pueblo y junto a su sitio (el frontón de Mendialde, el faro de Puerto Viejo, la chimenea de Valdehierro, el colmenar de Errotabarri, la prensa de Ibarbide y la grúa de los astilleros), de gente que conoció a la tía Maite; hecho el recado, su testimonio (`ruta_testimonio` en `trama.gd`). Con tres, una prueba más en la oposición del Acto III (`ruta` en `PRUEBAS3`, `acto3.gd`); con los seis, reputación y SMS de Delroy. En OBJETIVO → RECADOS, la fila LA RUTA DE LA TÍA con la cuenta y cada testimonio.
- El reloj: un día del juego, 8 minutos de verdad (antes 12); en OPCIONES → RELOJ, 8, 12, 24 o 4 (`RELOJ_DIA`, `aj.rl`, `reloj_i` en `juego.gd`; quien había elegido 24 lo conserva).
- Los ladrones y carteristas de la calle, solo de noche (21:00–6:00; `prob_ladron` en `calle.gd`); de día queda la policía. Los chicos de Darko en los astilleros y las peleas por fiado siguen como antes.
- Prueba `tests/ruta_tia.gd` (44 comprobaciones, 0 fallos); `tests/reloj.gd` (15) y `tests/recados.gd` (94), al día.

### 0.69.4 (código 98) · Sin destellos en la casa ni en la carpa (lo dijo el usuario: «pasaba eso, pero en interiores… en la casa, en el armario no puede pasar»)

- Las cachés de texturas (`Atlas.tex` y `Arte.tex`, la de la vista C) tenían un tope que, al llenarse, hacía `clear()`: soltaba las texturas que ya estaban en la orden de pintar de ese fotograma (`draw_texture` solo guarda el RID) y las plantas, la pared o la luz de la carpa, o lo que no sale de las hojas del atlas en el piso, salían en blanco o sin pintar un fotograma. Ahora van por generaciones (`tx`/`tx_v`, `texs`/`texs_v`, `tex_de`): al llenarse, las de ahora pasan a las de antes y la que se vuelve a pedir vuelve a las de ahora; la que se usa cada fotograma no se suelta nunca.
- Prueba `tests/texturas.gd` (19 comprobaciones, 0 fallos; con el código de antes, 16 fallos).

### 0.69.3 (código 97) · El protagonista entra entero en cada puerta y sin relámpagos (lo pidió el usuario: «tiene que entrar perfecto el personaje en la puerta. No, no entra ninguno bien» y «sigue habiendo destellos… pam, pam, cada cierto tiempo»; con `Datos.CAL`)

- Las puertas de la calle (`tools/sprites/a-mano/puertas_altas.py`, reescrito): el hueco, de la columna 7 a la 24 y de la fila 1 al suelo del sprite de la puerta, donde cabe el protagonista de espaldas con 1 px de aire; las que estaban corridas (la asociación, el club de Kalea, el bajo de las setas y el estanco del casco) se corren dentro del sprite y su `dx` pasa a 0 en `datos.json`; la corredera de la nave se abre del todo; la del casco (el taller y el estanco de Ibarbide), en la esquina de su fachada, sin la jamba que se salía de ella (`RECORTA`).
- En las puertas anchas (dos casillas), el protagonista entra por el medio, no por una de las hojas (`_dx_ancha` en `pinta.gd`).
- Bilbao: las nueve fachadas que se entran y no le dejaban (las estaciones, la Diputación, Campos Elíseos, la de la Concordia, la Milagrosa, el Arriaga, la catedral y San Antón), con su portal oscuro de 18 px libres recto, en arco o apuntado hasta el suelo (`PORTALES`, `portal` en `tools/sprites/a-mano/bilbao.py`).
- La tormenta ya no pone la pantalla entera en blanco cada 7 s (`_tiempo` en `pinta.gd`): más oscura y con lluvia, sin relámpagos.
- Prueba `tests/puertas_alto.gd`: en todas las puertas, sus 30 fotogramas de espaldas (él y ella, quieto, andando y corriendo) dentro del hueco abierto, de jamba a jamba (67 comprobaciones, 0 fallos; con las fachadas de antes, las nueve de Bilbao fallaban); `--pintar <dir>`, las capturas. `tests/tiempo.gd`: con tormenta, la calle no se aclara en el instante en que caía el relámpago (falla con el de antes).

### 0.69.2 (código 96) · Las puertas, a la medida del protagonista (lo pidió el usuario: «la puerta es demasiado pequeña para el personaje»; con y sin `Datos.CAL`)

- Medido: a 16 px/m el protagonista mide 27 px (1,70 m); había puertas de 18 a 26 px de alto (GAUA, 1,1 m; el club del Ensanche, el bar y la casa, 1,3 m) y hojas de 9 px (la asociación, el club de Kalea, el estanco del casco, el bajo de las setas): al pasar, la cabeza salía por encima del dintel.
- `tools/sprites/a-mano/puertas_altas.py`: cada puerta de la calle (sus 4 fotogramas, en `art/procesado` y en el crudo) sube a 29 px de hueco (1,80 m) y las estrechas se ensanchan 2–4 px, repitiendo la fila y la columna de su hoja que menos cambian, solo en su hueco y 4 px de marco (sin dibujar nada nuevo); en el bar, el club del Ensanche y GAUA, con el rótulo justo encima, sube la planta baja entera de la fachada.
- Bilbao (`bilbao.py`): la estación de la plaza, la de la ría, la parroquia de Zorroza, la Diputación y el portón del molino, con puertas de 1,8 a 2 m (la vidriera, el ventanal y la marquesina, más arriba).
- Prueba `tests/puertas_alto.gd`: cada puerta, abierta, con un hueco más alto que el protagonista y de 10 px de ancho o más (40 comprobaciones; con las de antes, 22 fallos). `tests/pantallas.gd` deja pasar la puerta y, en esas tres, la fachada (`FACHADA_ALTA`); `tests/negocios.gd`, lo de su hueco y su marco.

### 0.69.1 (código 95) · Más fluido en la web (lo pidió el usuario: «optimizar lo que son los FPS para que vaya más fluido el juego… en web»; con y sin `Datos.CAL`); plugin de WordPress 1.6.6 en `descargas/landrace-hunters-1.6.6.zip`

- El suelo de cada mapa (baldosa, orilla, arena del agua, lo de Bilbao) se pinta una vez al entrar, en trozos de 16 × 16 casillas que solo se mandan a la tarjeta si se ven (`suelo`, `_suelo_mira`, `_suelo_pinta`, `SUELO_TROZO` en `pinta.gd`), y cada fotograma solo se mueve con la cámara; se repintan las casillas que cambian con el tiempo (animadas, la pista de GAUA, la playa; `_suelo_dinamica`) y la que pisa el protagonista. Se vuelve a pintar si cambia el mapa o su suelo (`m.g.hash()`).
- El cono de vista de la policía, calculado una vez por sitio y dirección del agente (`_vista_c`).
- Medido (escritorio, el mismo fotograma de la calle): el mapa pasa de 42 a 14 ms de GDScript por fotograma; el cono, de 3,7 a 0,4 ms.
- `epi_puesto` sin el error de `bool(null)` y el almacén de KAIA sin `S.mar`, que salían al pintar esos mapas con una partida vieja.
- Prueba `tests/suelo_cache.gd`: en los 91 mapas, de día y de noche, con el suelo pintado 3,1 s antes, la pantalla igual píxel a píxel que pintándolo casilla a casilla (364 comprobaciones; sin detectar lo que se mueve, fallan la playa y GAUA).

### 0.69.0 (código 94) · Cada controlador en su sala y lo que no cuadraba (lo pidió el usuario: «si hay un controlador de clima fuera de la sala del cultivo… y luego hay otro controlador dentro»; con `Datos.CAL`); con las entradas y la translucidez de abajo; APK en `descargas/LandraceHunters.apk`

- KAIA, fase 2: con la carpa de sala, el cuadro del pasillo (`ctrlN` en `KAIA_CULT.ctrl`) se quita en `kc_monta`; solo queda el de dentro (`f2.o`), que lleva el clima, el goteo y la corriente.
- KAIA, fase 1: el cuadro ya no dice que lleva la luz; la lleva el temporizador de cada carpa (18/6 creciendo, 12/12 en flor).
- KAIA: la carpa de sala solo se entra por su puerta (la cremallera de delante, `f2.carpa.puerta` ±1); desde cualquier otra casilla, la tela cerrada.
- La nave: el clima, en el extractor que lo lleva (`extrN`/`extrG`, con su texto), no en el controlador del riego (`ctrlN`, solo el riego); el filtro, solo su texto.
- La nave: la estantería del despacho y la habitación, las carpetas del despacho, no otra estantería de abonos de la nave.

### Las entradas, cuadradas con las baldosas (lo pidió el usuario: «todas las entradas a edificios y demás deberían estar cuadradas con las baldosas»; con `Datos.CAL`)

- Bilbao: las casillas de puerta de San Antón (42), la parroquia de Zorroza (22) y la de Indautxu (4), debajo de la puerta que dibuja su fachada (`PUERTAS` en `tools/bilbao.py`, con su salida de dentro).
- El Teatro del Ensanche, de 8 casillas (antes 7, con la puerta a caballo de dos): el arco y la puerta, centrados en sus dos casillas (`camposE` en `tools/sprites/a-mano/bilbao.py`, doorX 34); el molino de mareas entra por el portón del muelle de carga, de 32 px en sus dos casillas (doorX 16); el almacén del muelle, con su puerta de 32 px encima de las dos.
- El bajo de las setas: la puerta de encima, sobre la de la fachada (`dx` 8; antes 8 px a la izquierda de su casilla).
- Prueba `tests/puertas_rejilla.gd`: en todos los mapas, la hoja de cada puerta (o el hueco oscuro de la fachada en Bilbao) centrada en sus casillas; 69 comprobaciones (antes, 7 fuera).

### La translucidez, baldosa a baldosa (lo pidió el usuario: «revisa cada baldosa para asegurar que no hay errores de transparencia y destellos cuando opaca algún objeto»; con `Datos.CAL`)

- Las piezas seguidas de un mismo mueble en su fila (mostrador, barra, banco largo) se vuelven translúcidas juntas: antes, medio mostrador translúcido y el resto entero (`tapa_obj`, `_tapa_reg` en `pinta.gd`); de los árboles y el monte, solo las que pisan el cuerpo.
- Sin destellos: lo translúcido se queda así mientras le pise el cuerpo (`_tapa_mem`), no se enciende en los últimos 4 px antes de su fila (`TAPA_FILA`) y lo animado (la fuente) se mide por su primer fotograma.
- El atlas, revisado: 3.041 sprites sin un píxel semitransparente. Prueba `tests/tapa_mapas.gd` (187.425 posiciones en todos los mapas; antes, 6.366 piezas partidas y 102 destellos).

### 0.68.0 (código 93) · La partida exportada, comprimida y cifrada (lo pidió el usuario: «que no ocupe tanto»; con `Datos.CAL`); APK en `descargas/LandraceHunters.apk`

- EXPORTAR PARTIDA da `LH1.` + el JSON comprimido con gzip, cifrado con XOR por clave y en base64, más un punto y una suma de 8 cifras (`cierra_partida` en `menus.gd`): la partida llena pasa de 50.221 a 14.433 caracteres y no se lee a simple vista.
- IMPORTAR PARTIDA (`abre_partida`) acepta el texto con espacios, saltos de línea o texto alrededor, y también el JSON de antes (del primer `{` al último `}`); la suma se mira antes de descomprimir, y si no cuadra avisa de que ha llegado cortada o cambiada.
- Sin `CAL`, exportar da el JSON de siempre (`historia.gd` contra el HTML). `descargas/partida-llena.txt`, ahora en LH1. Prueba `tests/copia_comp.gd` (20/0).

### 0.67.0 (código 92) · KAIA como en casa, el laboratorio a la vista y el clima en pantalla (lo pidió el usuario; con `Datos.CAL`); APK en `descargas/LandraceHunters.apk` (87 MB)

- El servicio de las carpas de KAIA, en su pared también en el mapa (revisión por ataque): la puerta lateral, sus ventanas de malla y el intractor ya no se dibujan en el frente del sprite (`kaia_carpa.py`, `detalles`); van en la pared del lado (`kc_lado`), la que enseña la vista C. En el frente, solo las puertas de entrar y, en las de 400, la ventana de entre las dos. kaia_cult 342/0, kaia_vista 272/0, patrones 50/0, solapes 73/0.
- El tallo y la tierra, a la vista (lo pidió el usuario: «lo mismo con las plantas, lo que viene siendo el tallo y la tierra… tiene que estar a la vista»): en la vista C, si una maceta, una planta o una garrafa de delante pisa la tierra (del borde de la maceta a 2 filas bajo la superficie, `zona_tierra`) o las 8 filas de abajo del tallo (`zona_tallo`) de otra, esa tierra y ese tallo se repintan encima al 65 % (`a_la_vista`, `_a_la_vista`, `A_VISTA` en `vista.gd`), y las barras se apartan de ellas; prueba `tests/tallo_vista.gd` (compone el orden de pintado píxel a píxel).
- En tresbolillo, con los planos desde arriba (lo pidió el usuario: «un plano desde arriba… para aprovechar el espacio y que desde la vista C se vean… lo mejor posible las plantas… en tres bolillos… en las que se pueda»): las filas seguidas con las mismas plazas, corridas a un lado y a otro un cuarto de su separación o lo que deje la maceta (`tresbolillo`, `plaza_rejilla`, `TRES_HOLGURA`, `TRES_MIN`); los 30 esquemas de casa y de KAIA, dibujados desde arriba en `docs/plano/plantacion/` (`PLANTACION.md`), con la prueba `tests/plantacion.gd` (dentro de la carpa, sin solaparse, corridas donde cabe); la de 120 × 120 con las de 25 L no deja.
- KAIA, el tubo y el servicio sin pisarse (revisión por ataque): el lado del servicio se queda fijo al mover otra carpa (`S.kc.ld`), en el sitio del servicio y del tubo no se coloca nada (reglas `servicio` y `tubo` de `cabe_pieza`), los tubos van por un colector con ramas (`kc_ruta`) y el filtro cuelga entre las cuerdas de los LED: de lado si cabe y si no, de frente, al fondo (`kc_techo`, `kc_filtro_en`, `kc_cabe_filtro`, sprites `kc-filtrof-28/39` de `kaia_vc.py`); pruebas `tests/kaia_cult.gd` y `tests/kaia_vista.gd`.

- La gasolina en el aparcamiento: A en el coche, «Echar gasolina (N L · €)» en la gasolinera de la salida (`op_gasolina`; en el garaje, de las garrafas), y «Cargar abono en el <coche>» (`eventos.gd`); prueba `tests/vehiculos.gd`.
- Las carpas de KAIA, como las de casa (lo pidió el usuario: «te dije que como las de casa… tiene que ser visual»): A en una carpa abre la vista C de casa con sus plantas en filas, los LED repartidos a lo ancho (`fxs` en `vista.gd`, `luz_led` en `arte.gd`), el temporizador y plantar, regar y lo demás desde la vista; la de 400 × 400, por mitades (`kc_vista`, `kc_vista_on/off`, `KCV` en `kaiacult.gd`: mientras está abierta, la carpa de KAIA ocupa el sitio de las de casa y el tiempo y el guardado las devuelven a su sitio); el equipo y el esquema desde la vista (`kc_equipo`); sin pantalla, la lista de antes (`kc_lista`); prueba nueva `tests/kaia_vista.gd`.
- El laboratorio, a la vista (lo pidió el usuario: «que el personaje de verdad se pusiera una bata, unas gafas y demás, que sean visuales como las extracciones»): con el EPI puesto, el protagonista con la bata blanca, los guantes de nitrilo azules y las gafas, de pie y sentado; parado y andando, el protagonista y la protagonista del generador de sprites en las cuatro direcciones (lo pidió el usuario: «tienen que ser de calidad»; `transfer_outfit` sobre sus fotogramas de idle y walk, `tools/sprites/sprgen_epi.py` → `arte/epi_pl.png` + `.json`, `epi_pl`; originales en `tools/sprites/sprgen-epi/`), lo demás (sentado, las acciones) por colores (`epi_c`/`epi_img` en `bancotia.gd`), y en el laboratorio no se corre (`_pj_frame` en `pinta.gd`); y cada cosa del laboratorio con sus pasos reales, su barra y su escena encima, como las extracciones: lavarse las manos, ponerse el EPI, el autoclave a 121 °C, la cabina de flujo, el microscopio, la balanza y los residuos (`lab_pasos`, `lab_ver`; escenas `lmanos`…`lres` en `escena_extr.gd`); en `tests/extracciones.gd` (55 escenas, con la protagonista y sin correr).
- El controlador de clima, a la vista (lo pidió el usuario: «el controlador de clima de KAIA, que sea visual, también aplicar a la nave»): el cuadro de KAIA y el de la nave abren su pantalla con la temperatura, la humedad y el VPD, las 24 horas con la luz del temporizador y la temperatura de cada hora sobre la franja buena, el sol o la luna y el extractor girando a su carga, con sus pilotos (`clima_v`, `vista_clima` en `kaiacult.gd`, `clima` en `escena_extr.gd`); en la nave, la temperatura sale del calor de los focos sobre lo que saca la extracción (pasada la carga, el sofoco); prueba nueva `tests/clima_vista.gd`.

- KAIA por niveles que conviven (lo pidió el usuario: «como la 3, pero que la sala sea previamente una carpa»): cuatro carpas de 2 × 2, luego dos de 4 × 2 y luego una de 4 × 4, sin quitar las de antes (`S.kc.kits` con 7 huecos, las plazas seguidas por `kc_off`; «Pasar a la …» solo cobra la nueva), y al final la carpa de sala, que ocupa toda la zona y se entra por su puerta (`KAIA_CULT.f2.carpa`, la sala `cult-sala` de 13 × 9): ocho mesas profesionales de flujo y reflujo de 240 × 120 en dos filas, cada una con su LED doble, su goteo y su tubería de drenaje al depósito de recogida (`tubos_dren`, `drenKS`), el tanque, el riego y el cuadro (`tools/kaia_cult.py`); las carpas, de segunda mano al 40 %; prueba `tests/kaia_cult.gd`.
- Cada mesa, a la vista (lo pidió el usuario: «la vista C por cada mesa»): A en una mesa abre su vista con la pared de la carpa de fondo, el LED doble colgado de sus cuerdas a su temporizador (18/6 mientras crece, 12/12 en flor) y delante la mesa con su fila de plantas en su fase, con el tono y el cogollo de su variedad; ◀ ▶ cambian de mesa, ▲ ▼ de fila, A abre lo de la mesa y B cierra (`vista_mesas`, `elegir_mesak`, `rects_mesak`, `MESA_KV` en `kaiacult.gd`); el HUD se esconde mientras (también en las madres); en `tests/kaia_vista.gd`.
- Las escenas de las extracciones, del laboratorio y de la manicura, del generador de sprites (lo pidió el usuario: «quiero que lo hagas con el generador de sprites, no lo hagas tú con dibujos», «con esta calidad», y nunca en isométrico: de frente o a 3/4 de frente), con la mesa de flujo y reflujo y el LED doble de KAIA (`tools/sprites/sprgen_kaia.py` → `arte/kaia_pl.png` + `.json`, `Escena.pl`; originales en `tools/sprites/sprgen-kaia/`); `tests/extracciones.gd` exige la suya en cada paso.
- Repaso por ataque de la tanda: la copia en la nube al pausar no se lleva la carpa de KAIA abierta como si fuera de casa (`kc_guarda_fuera` en `al_pausar`); con la vista de una carpa de KAIA abierta no saltan misiones ni logros de casa (`revisa_misiones`/`revisa_logros`); el clima de la nave y el de KAIA, con sus focos y su temporizador de verdad (la nave por su sofoco; KAIA por carpa o por mesa, a 18/6 y a 12/12 a la vez); en las carpas de KAIA, solo el ventilador como extra y los LED por su número y vatios (`KC_EXTRAS`, `vc_foco`); y en el aparcamiento la gasolina es de la gasolinera, no de las garrafas (`repostar(k, garaje)`); pruebas `tests/kaia_vista.gd`, `clima_vista.gd`, `vehiculos.gd`, `kaia_orden.gd` y `patrones.gd`.
- KAIA rehecha como pidió el usuario («así no son las carpas, como te he dicho que las haga, de como están hechas en casa», «lo quiero como la nave», «hazlo con pincelada», «nunca en isométrico»):
  - Las carpas de la zona de cultivo, cerradas y negras como las del piso: salen de la carpa de 150 de casa (`carpa-g150-mapa`), repitiendo solo sus columnas y filas, con el techo a medio fondo, la barra plateada del armazón, la puerta con su cremallera (dos en las de 4 m) y el travesaño de en medio en la de 400 × 400 (`tools/sprites/a-mano/kaia_carpa.py`: `kcs`, `kcm`, `kcl`), a 16 px/m; la de sala (`kcx`, 13 × 7 casillas, 2,5 m) con la puerta para entrar andando. Lo de dentro, en su vista (la vista C de casa).
  - El tubo de extracción de cada carpa, como en casa: sale por la boca del techo, va pegado al techo de la sala hasta la pared de atrás y la atraviesa por un pasamuros; uno por carpa, dos en la de sala, sin pisarse (`tubos_ext`, `_tubos_kaia` en `pinta.gd`).
  - La carpa de sala por dentro, como la nave: la pared de tela de la carpa (`t-pared` del generador de sprites, de pliegues lisos), ocho mesas `mesaN` de la nave (con sus plantas en la bandeja, sus focos en poleas y su luz) en dos filas con un pasillo y sin el armario grande.
  - El riego y el drenaje con lógica, como en una sala de flujo y reflujo de verdad (`red_riego`, `tubos_dren`): la bomba del tanque al programador con sus dosificadoras, la impulsión de PE negro por el suelo y las paredes hasta debajo de cada fila con una electroválvula por mesa, el desagüe de cada mesa a su colector de PVC gris, el colector al depósito de recogida (`drenKS`, del generador de sprites) y la vuelta filtrada al tanque; nada cruza un pasillo.
  - La vista de cada mesa, de frente: la pared plateada de la carpa de fondo, la mesa de flujo y reflujo del generador de sprites (`o-mesaF`) con sus cinco macetas de 11 L dentro de la bandeja a tresbolillo y en cada una su planta de la vista C en su fase y con su variedad, y el LED doble (dos LED de 720 W de casa) colgado de sus cuerdas, que sube con las plantas (`MESAK_*`, `_mesak_planta`, `rects_mesak`); el controlador de clima, como estaba.
  - Las partidas con la sala de seis mesas pasan a las ocho sin perder ninguna (`kc()`).
  - Cada cosa en su sitio, con lógica (lo pidió el usuario: «la tendrás que hacer de la medida que vaya a ocupar en la sala, la carpa… Y luego ya adentro, ya la habitación», «que tampoco sea el depósito… tendrá que estar fuera de las carpas y demás» y «en esas carpas pues hay puertas laterales, ventilaciones, agujeros para extractor, intractor y eso»): la carpa de sala por fuera, de la medida que ocupa en la zona, y por dentro, la habitación entera; dentro, solo las mesas y las tuberías, y contra la pared de atrás el cuadro y, debajo de cada tubo de extracción, el filtro de carbón y el extractor de la nave; el tanque, el programador y el depósito de recogida, fuera, en el paso de delante y a la derecha de su puerta, de una casilla de alto (`tanqueKB`, `riegoKB`, `drenKB` de `tools/sprites/a-mano/kaia_riego.py`), con la impulsión y el drenaje por la boca de servicio del frente (`red_fuera`, `KC_BOCA`).
  - Las carpas de la zona con lo que tienen las de verdad: la puerta lateral en el lado de sombra, las ventanas de malla de abajo con su solapa enrollada y la boca del intractor con su tubo hasta el intractor, en el suelo (`kaia_carpa.py`); el tubo de extracción sigue saliendo por la boca del techo.
  - El depósito del goteo de cada carpa, fuera de ella y a su lado, con el grifo hacia ella y su manguera hasta el armazón (`dep` por nivel en `KAIA_CULT.niv`, `depK`/`depKd` del bidón azul de la huerta, `tubos_dep`); la última de 200, contra la pared, lo lleva a su izquierda, encima del de la de al lado. Se mueve con su carpa al ordenar, no se monta en nada ni tapa una puerta, y ningún tubo del techo pasa por encima. A en él lo explica, con sus litros. Prueba `tests/kaia_cult.gd` (336).
  - Cada depósito a su tamaño y la vista C según dónde está la carpa (lo pidió el usuario: «el extractor y el intractor… se verá… en la vista C, dependiendo de dónde esté la mesa colocada» y «los depósitos se deben de dibujar de diferentes tamaños también… lo más realista posible»): unos 25 L por salida del goteo (`dl` en `KAIA_CULT.niv`: 100, 200 y 400 L), el bidón de 100 L en las de 2 × 2, el de 200 L (56 × 94 cm, dos nervios y dos tapones) en las de 4 × 2 y el de 400 L (69 × 106 cm, tres nervios y tapa de rosca) en la de 4 × 4, sobre bloques de hormigón y con el grifo a la misma altura (`depKm`/`depKmd`, `depKl`/`depKld` a mano en `kaia_riego.py`; `goteo_l` lee `dl`; los kits dicen sus litros). En la vista C, el servicio (la puerta lateral con su cremallera en U y sus cintas de velcro, la ventana de malla con la solapa enrollada y la manga del intractor con su cordón, a mano y en perspectiva en `tools/sprites/a-mano/kaia_vc.py`: `kc-serv-*` en `arte/carpa.png`, con su sitio en la tira en `Arte.off`) va en la pared del lado con más sitio libre junto a la carpa en el mapa, donde cabe quien la abre y de donde viene el aire limpio, y si empatan, en el de su depósito (`kc_lado`; a la izquierda, `kc_def.sl`, en espejo; en el mapa, `kcsi`/`kcmi`/`kcli`); el aire entra abajo por un lado y sale arriba por el otro: el tubo sale por la boca del techo de la mitad contraria (`tubos_ext`, bandera `mitad`; si no cabe, donde quepa sin pisar otro tubo ni un depósito) y en la vista C el extractor cuelga con su filtro donde sale su tubo (`kc_ux`, `kc_filtro`; uno por carpa, `fil`); el temporizador, en la pared de enfrente; el depósito del goteo se queda fuera, que la tela no deja verlo: solo entra su manguera por el pasamuros (`depi`); la de 4 × 4, por mitades: delante, la puerta y una ventana; al fondo, la manga, otra ventana y el extractor (`kc_def(ci, h)`: `serv`, `ext`); los LED de 720 W a su escala y separados (`foco-c-led720-75` en las de 2 m, `-36` en las de 4 m, de `equipo_c.py`), sin subir por encima del extractor (`tope`). Nada encima de nada en la pared ni en el techo; pruebas `tests/kaia_vista.gd` (227) y `tests/kaia_cult.gd` (336).
- Las escenas de las extracciones, del laboratorio y de la manicura, animadas con el generador de sprites (lo pidió el usuario: «rehaz las demás animaciones, con esta calidad»): de cada una de las 49, cuatro fotogramas de `animate_image` sobre la escena elegida (originales en `tools/sprites/sprgen-kaia/anim/`, con su orden en `anim.json`; las que salían mal, rehechas con «solo se mueve…»), en `arte/kaia_pl_anim.png` (4 × 49, aparte del atlas por el tope de 16384 px) con su modo en `kaia_pl.json` (`ra`, `anim`); `Escena.pl_t` elige el fotograma por la hora, de 170 ms, en vaivén (0 1 2 3 4 3 2 1) o en bucle lo que gira (el tambor de la lavadora, el remolino del cubo); `tests/extracciones.gd` y `tests/manicura.gd` exigen en cada paso los cuatro fotogramas y que en pantalla se vea el que toca. Fuera de la hoja las piezas del generador de sprites que ya no se usaban (`o-ledK`, `o-carpaKX`, `o-mesaKP`).

### 0.66.1 (código 91) · el cono de los agentes más suave; APK en `descargas/LandraceHunters.apk` (89 MB)

- El cono de visión de los agentes, más suave (lo pidió el usuario: «hazlos más suaves»; con `Datos.CAL`): alfa 34 en vez de 87 (`VISTA_ALFA` en `pinta.gd`); sin CAL, como el HTML.

### 0.66.0 (código 90) · las seis tandas del ESTUDIO y los esquemas de macetas; APK en `descargas/LandraceHunters.apk`

- `descargas/LandraceHunters.apk` (89 MB, `apk-instalar.py` + `zipalign -P 16` + `apksigner`, la misma firma y el mismo paquete que la 0.65.4); AAB firmado de 82 MB, targetSdk 36, 16 KB en las 4 `.so`. Batería entera en verde antes de compilar.

#### Los Actos III y IV, «La patente de la Haze» y «Lo que queda de la tía» (ESTUDIO, tanda 6; lo pidió el usuario: «metas mano a las mejoras que hablamos»; con `Datos.CAL`)

- Cerrado el Acto II, desde el capítulo 7, Delroy avisa: Semillas Ondarea pide registrar como suyas la Haze del 98 y tres landraces del banco de la tía. Treinta días para oponerse desde el ordenador de la tía, con pruebas que salen de lo jugado: el cuaderno azul, la Haze del 98 fijada en F4, tres colecciones del banco de la tía, el correo de Garro (si le acusaste en el Acto II) y la firma de la asamblea (si contaste lo del cuaderno en la asociación); con tres, la oficina deniega el registro a los siete días (`src/acto3.gd`, `S.a3`).
- Acto IV: Unai Garro llama cada semana con su oferta (250.000 €, o 60.000 € si perdiste) y los finales los decide la genética: el banco de la tía es del barrio (con el banco completo), vender a Ondarea, irte con Miren a Errotabarri (con la Haze fijada y su confianza) o, perdida la oposición y sin ceder, la caída (sin la Haze y con calor). Quien te ayudó en el Acto II te acompaña; OBJETIVO → LA TÍA MAITE con los pasos III y IV. Tras la revisión por ataque: la oposición solo se gana con la Haze fijada entre las pruebas (`a3_vale`), el ordenador pregunta antes de abrir el expediente, vender pide semillas de la Haze y sin fijar paga la mitad, vender y la caída se llevan también sus cogollos y extractos (`a3_quita_haze`), cerrar la llamada con B no es colgar, el banco con la oposición perdida tiene su texto y OBJETIVO cuenta lo presentado. Prueba `tests/acto3.gd` 44/0.

#### La Copa de otoño por categorías (ESTUDIO, tanda 5; lo pidió el usuario: «metas mano a las mejoras que hablamos»; con `Datos.CAL`)

- Cada 17 de octubre, desde el capítulo 7, el jurado de la plaza abre la Copa de otoño con cinco categorías —potencia (10 g curados), sabor (nota sobre 100: curado, afinado, aroma único y el aroma del año), landrace pura, cruce propio (sin receta) y extracción (2 g)—, una muestra por categoría y año (`COPA_OT` de `tools/copa_ot.py`, `src/copaot.gd`, `S.cot`).
- Cuatro rivales —los tres de la CannaCup y Semillas Ondarea, la empresa del Acto II— con su nivel fijo, que suben cada año hasta un tope (`sube`, `tope`) y nunca bajan; el podio da 3.000/1.200/500 €, trofeo y 2/1/1 de prestigio, y tres oros el mismo año, la Copa absoluta (5.000 € y 3 de prestigio, `S.cot.abs`). SMS de la asociación a 3 días y el mismo día, y la fecha en el calendario. Tras la revisión por ataque: el bronce con prestigio, el sabor ganable sin rarezas el primer año (nota de 50 + 25 de curado + 10 de afinado + 8 de aroma único + 7 del aroma del año), los rivales traducidos (también en la CannaCup) y el SMS de la primera edición. Prueba `tests/copa_ot.gd` 39/0.

#### Las landraces por estación y por gente y las fiestas fijas (ESTUDIO, tanda 4; lo pidió el usuario: «metas mano a las mejoras que hablamos»; con `Datos.CAL`)

- Diecisiete landraces que ya no se venden en el banco del PC: solo las da la gente que ya está, una vez por partida, en su estación, un día de temporal o en su fiesta, y a veces con confianza (`CAZA` de `tools/caza.py`, `src/caza.gd`, `S.caza`): Koldo con temporal (Zamal), la serora en la romería (Ethiopian Highland), tres puestos del mercado de la Ribera en la feria (Kashmiri, Vietnamese Black y Highland Thai, 40 € en efectivo), Patxi y Txaro en las fiestas del barrio (Colombian Gold y Punto Rojo), y por estación Julen, Bixente, Andoni, Andoni, Iñaki, Arrieta, Delroy, Miren (después de la Luang Prabang), Kiko y el capataz del almacén del muelle de Bilbao. Con las 12 de `REGALO` y la Malana del Acto II, 30 que se cazan; el recetario dice quién y cuándo.
- Tres fiestas fijas en el calendario, este año y el que viene: la feria de semillas de primavera (15-17 de mayo, en el mercado de la Ribera), las fiestas del barrio (14-18 de agosto) y la romería de la ermita (8 de septiembre); el SMS la víspera y el aviso al llegar. Prueba `tests/caza.gd`.
- La revisión por ataque: las diecisiete fuera del banco del PC (`Datos._aplica_auto`; el trueque de Andoni las vuelve a dar ya cazadas), la Lebanese de Andoni en invierno (Txomin no está en Google Play), Koldo solo conocido el muelle (`mar`), dicho que no en la feria el puesto vuelve a lo suyo ese día (`S.cazaN`), una marca por fiesta en el calendario para no tapar los plazos y sin SMS ni aviso cuando la fiesta no tiene nada que dar (`fiesta_pend`). Prueba `tests/caza.gd` 38/0.

#### El Acto II, «Quién entró en el piso» (ESTUDIO, tanda 3; lo pidió el usuario: «metas mano a las mejoras que hablamos»; con `Datos.CAL`)

- Cerrado el cuaderno azul, al día siguiente la abuela Txaro avisa de que vio luz en el piso de la tía la semana del entierro; en el diploma, la rueda de la caja está forzada (`a2_rueda`). Tres sospechosos: Darko, Unai Garro (un comprador de semillas de Bilbao, de Semillas Ondarea, inventada) y el sargento Molina (`src/acto2.gd`, `S.a2`).
- Cinco pistas, sin morbo: el correo de la tía en su ordenador (la oferta de Garro y el ordenador encendido durante el funeral), el cura de la catedral, el teatro (la coartada de Garro, falsa), Hacienda (Molina, con sello a la misma hora) y Koldo en el muelle (Darko, en la mar). Quien te ayuda sale de lo que hiciste con el cuaderno —Delroy, Baltasar o Kiko— y te da una (`AYUDA`, `AYUDA_PISTA`).
- Con cuatro, se acusa delante de él, una vez y para siempre (`S.a2.acu`): Garro devuelve las semillas de Malana de la tía (+3 semillas y reputación); Darko o Molina, más calor y menos confianza. OBJETIVO → LA TÍA MAITE sigue con el Acto II. Prueba `tests/acto2.gd`.
- La revisión por ataque: empieza desde el cap. 5 (Molina); el misterio cuadra por horas (Garro se va del funeral a las 11:05, el ordenador se enciende a las 11:40, Molina sella a las 11:20 en Bilbao); hace falta el ordenador para acusar; quien te ayuda sigue con lo suyo (pagar a Baltasar, la tienda de Kiko) mientras investigas —tras un `await`, `hilo_talk` no vuelve con false: se entra otra vez por `npc_talk`, `_a2_salta`—; Koldo, solo después de conocerlo; con la caja empotrada, la rueda de la caja vieja.

#### Rarezas heredables y el cuaderno de fenotipos (ESTUDIO, tanda 2; lo pidió el usuario: «metas mano a las mejoras que hablamos»; con `Datos.CAL`)

- Rasgos raros que se heredan (`RAREZAS` de `tools/rarezas.py`): 1 de cada 50 plantas sale con uno sin que lo lleve su línea —enana (crece un 15 % más deprisa y rinde un 10 % menos), doble cosecha (rebrota una vez a vegetativo y da una segunda cosecha del 60 %), aroma único (su hierba se paga un 25 % más, por gramos en el lote: `ar` en `junta_lote`, `mover_lote`, `cura_de` y `calidad`) y resinosa (+1,5 de THC)—. Por hash de la planta (`Datos.hash_str`), sin tocar el azar del juego (`rarezas_de` al final de `genes`, `ra_tiene`).
- Se fijan generación a generación: si cosechas semillas de una planta que lo saca, su línea lo lleva un nivel por encima del que tenía cuando nació esa planta (`f.ral`; la primera, nivel 1: 25 de cada 100 lo sacan), hasta el 4.º (todas: fijado; `hereda_ra`, `S.ra`). Las hermanas, los esquejes y la segunda cosecha de la doble son la misma generación y no suben más; estabilizar la línea también sube un nivel, y estable, la deja fijada (`estabiliza_ra`). Al cruzar, el hijo lo hereda un nivel por debajo (`cruza_ra`). Sin semillas no pasa a la línea (los esquejes son la misma planta y lo sacan).
- El gerente cosecha igual (aroma al lote, semillas a la línea, cuaderno y rebrote, `rebrote`), y en las mesas de la nave y de KAIA los clones llevan los rasgos de su planta (`ra_crec`, `ra_g_mesa`, `ra_thc`, `ra_ar`). La que rebrota no se acorta otra vez a 12/12. Las listas en inglés, con «and» (`y_lista`).
- El cuaderno de fenotipos en la GENOTECA (CUADERNO DE FENOTIPOS, cuando hay alguna): cada planta rara cosechada, con sus rasgos (y la rara de color, que no se hereda), el día, el sitio y lo que lleva ya su línea (`S.album`, `apunta_album`, `cuaderno_fenos`, `lugar_album`). La ficha de la planta dice su rasgo desde el 35 % y si está rebrotada.
- Prueba `tests/rarezas.gd`.

#### Los esquemas de macetas de las carpas (lo pidió el usuario: «Posibilidad de poner x de cierto tamaño, elegir por patrones igual, cuando ya tienes ciertas macetas para completar todo el esquema de la carpa te ofrece poner X cantidad dependiendo de cada maceta»; con `Datos.CAL`)

- En KAIA, cada carpa con su esquema: A en la carpa → «Esquema de la carpa» elige cuántas macetas lleva y de qué tamaño (`KC_PATRON` de `tools/patrones.py`, en rejilla y sin pasar de 100 L por m²: la de 200 × 200, 16 de 25 L, 9 de 35 L o 4 de 50 L; la de 400 × 200, 32, 18 u 8; la de 400 × 400, 64, 36 o 16). Con las macetas que tienes se ponen sin pagar y la carpa te dice qué esquemas puedes completar ya; si faltan, se piden las que faltan por la cuenta. Solo con la carpa vacía; las que quitas, a la mochila (las del kit no son tuyas: se retiran con él). La luz de la carpa se reparte entre todas, al mismo ritmo (los mismos gramos por carpa, por la maceta): más plantas pequeñas, más fenotipos donde elegir; menos y más grandes, las de 50 L rinden más por cosecha. El dibujo de la carpa, a escala. Al pasar al nivel siguiente o reformar, las macetas que pusiste tú vuelven a la mochila (`S.kc.pat`, `kc_pat`, `kc_off`, `kc_ci`, `kc_esquema`, `kc_pon_pat`, `kc_devuelve_macetas`, `kc_dibujo`; las plazas de las carpas van seguidas en `S.kc.p`; sin esquema, el del kit, como antes).
- La maceta de tela de 50 L (`MACETA50`, 410 g por planta, cosecha +10 %, 8 €, cap. 4, detrás de la de 35 L en la tienda): solo para los esquemas de KAIA (ninguna carpa de casa la admite): en la tienda solo con la licencia de KAIA (`kaia` en la tienda, `shop_cond`), y la mochila lo dice.
- En casa, completar la carpa: con macetas de un tamaño para todas las plazas vacías que no lo llevan, y sin pasar de la tierra de la carpa, la carpa (y una plaza vacía, aunque ya lleve esa maceta) ofrece «Completar con macetas» (`completa_macetas`, `completar_macetas` en `granja.gd`); las viejas, a la mochila.
- Prueba `tests/patrones.gd`.

### 0.65.4 (código 89) · nombres reales, más tierra, la maceta de 35 L y el seto (lo pidió el usuario); APK en `descargas/LandraceHunters.apk` (89 MB)

- Con `Datos.PLAY` vuelven los nombres reales de las variedades y las extracciones («volviésemos a usar los nombres originales de cepas y de extracciones»); solo el kit Ice-o-lator sale como «Ice Hash» («Ais-o-lator… es demasiado cateto»). `NOMBRES` en `tools/play.py` (las parodias de antes en `PARODIA`, sin usar), `datos/play.json`, i18n sin parodias; prueba `tests/play.gd`.
- Con `Datos.CAL`, cada carpa admite al menos sus plazas × su maceta más grande de tierra (`litros_max` en `granja.gd`): la de 120 × 120, 150 L, para las seis de 25 L (antes 144); prueba `tests/tierra.gd`.
- La maceta de tela de 35 L (lo pidió el usuario: «en la siguiente carpa más grande, deberían de entrar macetas algo más grandes… la cantidad de tierra pues eso lo mismo»; con `Datos.CAL`): `MACETA35` en `datos.json` (290 g por planta, cosecha +8 %, 6 €, cap. 4, al final de la tienda), que `_aplica_auto` pone en `MACETAS`, `MACETA_CM` y `SHOP`; cabe en la carpa de 150 × 100 (`lmax` 35: 6 × 35 = 210 L de tierra) y la llevan las carpas de KAIA (`KAIA_CULT.maceta`); en la de 120, no. Su dibujo en la vista C, de tela verde oliva (`maceta-c-tela35-28` en `equipo_c.py`, pegada en `godot/arte/carpa.png` con `tools/maceta35.py`); prueba `tests/tierra.gd` (29/0).
- El seto de la fila de abajo ya no sale en un cuadro translúcido bajo los pies (lo vio el usuario en el móvil): asoma 1 o 2 px sobre su casilla y rozaba los pies; lo que solo roza las últimas `TAPA_PIES` filas del cuerpo no tapa (`tapa_pj` en `pinta.gd`); prueba `tests/translucido.gd`.

### 0.65.3 (código 88) · el reloj más lento (lo pidió el usuario: «el tiempo en el juego debería pasar más lento»; con `Datos.CAL`)

- Un día del juego dura 12 minutos de verdad (antes, 4): el minuto del juego pasa de 167 ms a 500 ms (`ms_por_min` en `juego.gd`). OPCIONES → RELOJ lo cambia en bucle: 12, 24 o 4 minutos el día (`RELOJ_DIA`, `aj.reloj`, se guarda en los ajustes). Sin CAL, el ritmo del HTML (`D.MS_PER_MIN`). Prueba `tests/reloj.gd` (11/0).

### 0.65.2 (código 87) y plugin de WordPress 1.6.5 · sin franjas blancas en lo translúcido (lo vio el usuario en el móvil)

- La capa de la 0.65.1 dejaba en el móvil franjas blancas a lo alto de la pantalla detrás de árboles y farolas: una sola textura para todas las capas del fotograma, que se rehacía al cambiar de tamaño y se liberaba con la orden de pintarla aún pendiente (rectángulo blanco). Ahora la capa es solo para las mesas con plantas, focos o bandejas, recortada a lo que tiene (`get_used_rect`), con una textura por capa y fotograma (`_capt_tex`) y las cambiadas vivas hasta el siguiente (`_capt_viejo`); lo que va solo (árbol, farola), con su alfa de siempre. Prueba `tests/translucido.gd` (14/0).

### 0.65.1 (código 86) y plugin de WordPress 1.6.4 · la mesa con plantas, translúcida en una sola capa (lo pendiente de la 0.65.0; con `Datos.CAL`)

- Detrás de una mesa con plantas (la nave, KAIA), la mesa, las plantas y los focos se pintan juntos en una capa (`capa_unica`, `_con_alfa_capa` en `pinta.gd`: `_img` y `_rect` mezclan en `_capt` en vez de pintar) y esa capa sale a `TAPA_ALFA`: ya no se ve la mesa a través de las plantas. Prueba `tests/translucido.gd` (12/0).
- `descargas/landrace-hunters-1.6.4.zip` (29 MB) y el ligero de 28 KB con la 0.65.1.

### 0.65.0 (código 85) · KAIA por niveles, las madres por dentro, la sala fría, la manicura a la vista, el billar con efecto y lo que tapa, translúcido (tanda nueva, lo pidió el usuario; con `Datos.CAL`)

- **KAIA por niveles** (lo pidió el usuario: «4 de 2×2, luego 2 de 4×2, luego una de 4×4 y después la reforma de la sala a mesas»): `KAIA_CULT.niv` en `tools/kaia_cult.py` — cuatro carpas de 200 × 200 (2 LED de 720 W, 4 plazas; kit 2.700 €), dos de 400 × 200 (4 LED, 8 plazas; 5.140 €) y una de 400 × 400 (8 LED, 16 plazas; 10.200 €), cada una una pieza de ORDENAR de su tamaño en casillas (`kc<nivel><i>`). En el cuadro, «Comprar una carpa» y «Pasar a la …» (`kc_sube`: con las plazas vacías, las de antes de segunda mano al 40 % y la primera del nivel nuevo al día siguiente); en el último nivel, «Reformar la sala». Las carpas, a mano en `kaia_carpa.py` (`carpa_kc`: frente, techo por metros, un LED por columna, extractor y filtro). Las partidas de antes pasan al nivel 1 (o al 0 con la obra) con sus plantas.
- **Las madres por dentro** (`vista_madres` en `nave.gd`): la carpa de la vista C con dos LED a 18/6 y su temporizador, cada madre con el tono de su hoja, su barra de vigor y sus esquejes; flechas, A (cortarle esquejes tú una vez al día con vigor ≥ 40, recoger los listos o meter una en el hueco), B cierra. Prueba `tests/madres_vista.gd`.
- **La sala fría del sótano** (`tools/sala_fria.py` → `FRIA`, `MAPS.fria` 11 × 6; `src/salafria.gd`): por la puerta (3, 1) del sótano, cerrada hasta la obra de la tienda online (6.800 €: paneles de 80 mm, equipo de frío a 4 °C y mesa de acero; en Play, 11.000 € con el sótano). Hecha, las máquinas de extracción dejan el piso y se montan allí contra la pared de abajo, y lo que se saca rinde más (`FRIA.rend`: hielo, lavadora y tamiz +15 %, static +10 %, prensa +5 %). Arte a mano en `sala_fria.py` (el evaporador y la mesa). Prueba `tests/sala_fria.gd`.
- **La manicura a la vista** (`MANICURA.pasos` de `tools/manicura.py`, escena «mani» en `escena_extr.gd`): tres pasos con su barra (las hojas grandes, las de azúcar a ras, redondear) y encima el cogollo en la bandeja de rejilla, el guante de nitrilo y las tijeras de punta fina; lo que entra deja el lote en 0,6 + 0,4 × q, y por debajo de 1 se puede repasar (nunca baja). Prueba `tests/manicura.gd`.
- **El billar, con control** (`billar8.gd`, `_b8_tuyo` en `venta.gd`): arriba y abajo, de un toque, 0,2° (`B8_PASO`); a los lados, despacio al principio; un toque de A cambia el efecto (al centro, retroceso, seguir: `dispara(…, efe)`, en el primer choque de la blanca, `EFECTO`; en la banda se pierde); la barra con sus marcas de un cuarto, la del último tiro y la blanca con el punto del taco.
- **El rival, equilibrado y rápido:** su pulso sube 0,04 si le ganas y baja si pierdes, hasta ±0,12 por club (`b8_ajuste`, `b8_apunta`, `S.b8aj`); piensa, gira el taco y carga sin hacerse esperar (`B8_PIENSA_R`, `B8_GIRA`, `B8_CARGA_R`). Prueba `tests/billar8_tiro.gd`.
- **Lo que tapa al protagonista, translúcido** («como en los Sims»): lo alto que se pinta delante de él y le pisa el cuerpo (los árboles, las farolas, los muebles altos, las carpas del piso) se pinta al 45 % (`tapa_pj`, `_con_alfa`, `alfa` en `pinta.gd`); sentado, en los menús y sin CAL, como antes. Prueba `tests/translucido.gd`.
- **Tras la revisión:** cada nivel de KAIA rinde más por plaza (`efi`: 0,9; 1; 1,12), así que subir compensa; las salas de antes devuelven lo que no cabe (los kits de más a la cuenta y una semilla por planta, con aviso); con la sala fría, la mesa de la tía solo ofrece lo que se hace a mano (`extr_ya` en `salafria.gd`); el rival del billar piensa en otro hilo sobre una copia y con tope (`B8_PIENSA_MAX`, `elige(…, lim)`): la mesa no se congela; las plantas de las mesas de la nave y de KAIA también se vuelven translúcidas (`tapa_encima`); «Quitarla» en las madres también en inglés y el plano de cortarle esquejes con su variedad.
- Inglés en `godot/i18n/partes/copa.csv`.

### El banco de semillas de la tía, la meta del juego (ESTUDIO, tanda 1; lo pidió el usuario: «también quiero que metas mano a las mejoras que hablamos»; con `Datos.CAL`)

- **La meta ya no es facturar.** Con la lata abierta, OBJETIVO dice «Restaura el banco de semillas de la tía…: n/6 colecciones» y la más cercana (`bt_objetivo`, antes que el imperio); OBJETIVO → EL BANCO DE LA TÍA abre la lista. El tráfico (pisos, franco, mar) queda como rama aparte.
- **El cuaderno azul es el Acto I.** La lata del manzano trae, además de la Haze del 98 (ahora en F1, de una polinización al aire: hay que fijarla), la llave del cuarto de atrás de la asociación y dos notas de la tía (`hilo_lata`).
- **El cuarto de atrás** (`banco-rv`, 12 × 8, por la puerta (9, 1) de la asociación, cerrada hasta tener la llave; `tools/banco_tia.py` → `BANCO_TIA`, `MAPS["banco-rv"]`, `PUERTAS_INT`). Todo tapado con sábanas menos el fichero.
- **Seis colecciones** en el fichero, dos semillas de cada variedad: Kush e Himalaya, la costa, África y el Mediterráneo, la sierra americana, Asia (31 landraces de verdad) y la Haze del 98, cinco y fijada en F4. Cada una destapa su mueble: la cámara fría (una semilla de lo guardado cada 7 días), el laboratorio (estabilizar con una semilla, una vez al día y una vez por cosecha de cada línea: cada generación, una cosecha; `estabilizar(k, coste)` dice si se hizo, `cult_apunta` cuenta las cosechas), la sala de catas (un lote analizado al día), el archivo (una receta de los cuadernos al día) y el mostrador de los socios (2 semillas de una landrace sin descubrir cada 7 días, nunca de las que escondió la tía); la Haze va en el último cajón y cuelga la placa, que se toca desde delante del fichero: escena con Delroy, Kiko, Miren y Txaro, reputación y prestigio (`bt_fin`).
- **Arte a mano** (`tools/sprites/a-mano/banco_tia.py`, grupo `banco-tia`): el fichero con la lata y el cuaderno, la cámara, el archivo, el laboratorio, el mostrador, la mesa de catas, lo tapado y la placa.
- **Código:** `src/bancotia.gd` (entre `hilo` y `retencion`; `S.bt`), `bt_entra` en `enter_map`, `bt_obj` en `object_action`. Inglés en `godot/i18n/partes/copa.csv`. Prueba `tests/banco_tia.gd`.

### Nada encima de nada, y la sala de KAIA por fases (lo pidió el usuario: «No quiero que ningún objeto de pared o suelo se superponga sobre otro / Queda mal y descuidado» y, de KAIA, «como en casa, cultivo con carpas, pero más grandes de primeras, con una inversión realista, después como en la nave en esa misma habitación, ya con posibilidad de poner a alguien a trabajar ahí y la inversión será más grande»; con `Datos.CAL`)

- **Ningún mueble encima de otro.** Prueba nueva `tests/solapes.gd`: en cada interior, con los sprites de verdad (`mide` en `pinta.gd`, `cajas_obj`/`solapes_de` en `calle.gd`), ningún píxel opaco de un objeto cae sobre otro de otra casilla (salvo las piezas seguidas de un mismo mueble y el asiento pegado a su mesa). De 47 solapes a 0: `tools/solapes.py` aparta lo que estaba montado (expositores, cajas, mesillas, nasas, la barra de la taberna), las puertas de dentro a 16 px con su contorno (`sotano.py`, `laboratorio.py`), la vitrina del grow y el atrezo de la comisaría y el taller (`mundo.gd`), y la iglesia por dentro y el cartel de Bilbao (`bilbao.py`).
- **Al ordenar, tampoco.** Regla `solapa` en `cabe_pieza` (`pieza_solapa`): una pieza no cabe donde su sprite pisaría el de otra; motivo «…quedaría encima de otra cosa».
- **KAIA, fase 1: carpas grandes por kits.** La sala (`cult-muelle`, ahora 16 × 10) empieza vacía; en el cuadro del pasillo, «Comprar un kit de carpa · 3.180 €» a precio de tienda (carpa de 240 × 240 × 200 cm, dos LED de 720 W, extractor de 250 mm con filtro de carbón y goteo de 9 salidas), por la cuenta, llega al día siguiente; hasta cuatro, de nueve plazas cada una (`KAIA_CULT.kit`, `S.kc.kits`). Cada carpa lleva su extracción en su propio sprite (`kaia_carpa.py`, `carpaKG-<plantas>`), así que no hay nada fijo en la pared que quede encima o suelto al moverlas; solo en la zona de cultivo y sin solaparse.
- **KAIA, fase 2: como la nave.** «Reformar la sala · 45.000 €» (obra, seis mesas de 240 × 120 con su LED doble, riego centralizado y extracción), con las carpas vacías: se venden de segunda mano al 40 %, la obra dura 5 días y deja las mesas, el tanque y el programador del riego (`KAIA_CULT.f2`). Rinde más que las cuatro carpas (8.640 W frente a 5.760 W).
- **Alguien que la lleve.** Desde el móvil, «A la sala de KAIA» pone a un trabajador de la plantilla con el rol `kaia` (45 € al día por `PLANTILLA.sueldo`): cada mañana las mesas avanzan, se cortan enteras, se secan y lo seco va al almacén de KAIA hasta su tope (lo que sobra, en la mesa: «Llevarte lo seco»). Sin nadie, no avanzan. Su muñeco, en la sala.
- **Las mesas, pintadas como las de la nave** (`mesa_de` en `nave.gd` y `kaiacult.gd`, que usan `_arte_obj` y `_focos_mesa`); los focos de la segunda fila cuelgan de su techo (`t0` en `_poleas_nave`), sin cruzar las de delante.
- **La copa no toca el foco.** En la sala de KAIA (poco techo), con las plantas muy crecidas el foco ya no puede subir más: la copa pierde filas enteras, como en la vista C (`copa_bajo_foco` en `pinta.gd`, con `Arte.aplasta`), y la punta queda a `FOCO_AIRE` px del foco en su altura más baja. En la nave caben enteras.
- **Partidas de antes:** el `S.kc` de las tres carpas pasa a tres kits con sus plantas en sus plazas.
- **Sin mover nada al cargar.** Lo que una partida ya tenía puesto no se recoloca por la regla `solapa` (`cabe_pieza(…, sol)`, solo para lo que mueves tú); la carpa grande del piso se queda donde estaba.
- **Sin romper lo de antes.** Lo que se aparta en los mapas de antes del calendario va solo con `Datos.CAL` (`SOLAPE_CAL` en `mundo.gd`: el expositor de GROW IBARBIDE y las cajas del almacén; `defc` y `def_p` en `calle.gd`: las máquinas de las extracciones del piso, con una casilla libre entre cada dos y la de la puerta libre), así que las pruebas contra el HTML no cambian. Todo lo apartado deja el paso: la mesilla del cuartucho junto a su mesa (no delante del cuadro), el escritorio de la comisaría en la sala, el extintor del taller fuera del calendario de la pared y la caja de la taberna al final de la barra.
- **La sala de KAIA en la plantilla.** Quien la lleva sale en MÓVIL → PLANTILLA en «La sala de KAIA», no «Sin trabajo» (`local_staff`); y la obra no se hace con un kit pagado que aún no ha llegado.
- Pruebas `tests/kaia_cult.gd` (192), `tests/kaia_orden.gd` (al día, con las carpas de 240 × 240), `tests/solapes.gd` (con la carpa grande de una partida de antes) y `tests/orden_sala.gd`. Inglés en `godot/i18n/partes/copa.csv`.

### La sala de cultivo de KAIA (lo pidió el usuario: «incluso molaría tener un cultivo finalmente en la nueva asociación de KAIA» y, de las carpas, «tiene que tener lógica con el suelo que hay al rededor y las zonas donde las colocas»; con `Datos.CAL`)

- **Por su puerta, con la licencia.** La puerta (15, 1) de KAIA (la gramola, una casilla a la izquierda; delante, libre al ordenar el club) lleva a la sala de cultivo (`cult-muelle`, 14 × 8; `tools/kaia_cult.py` → `KAIA_CULT`, `MAPS`, `PUERTAS_INT` con `llave: "kc"`), cerrada hasta sacar la licencia (`S.mar.lic`, `kc_cerrada`).
- **El suelo dice dónde va cada cosa.** A la izquierda, el pasillo con el suelo del club; pasada la junta, la zona de cultivo con el suelo de resina y desagüe del grow (`floorG`). La extracción con sus filtros encima, el cuadro del temporizador y el depósito y la bomba del goteo al fondo.
- **Tres carpas de 120 × 120 con su LED, cuatro plazas cada una.** A en una carpa, sus plazas; en cada una, lo de siempre (plantar, abonar, tratar, esquejar, cosechar: `pot_action` con `hu`, como la huerta). Crecen con el clima controlado de la sala y el goteo las riega solas, también sin estar dentro (`kc_avanza` desde `plants_advance`). Cada carpa se ve con las plantas que tiene (`carpaM-<n>`).
- **Ordenar con lógica.** Desde el cuadro de la pared, ORDENAR LA SALA DE CULTIVO: las carpas solo caben encima del suelo de su zona (regla `zona` de las piezas en `cabe_pieza`, motivo «Las carpas, en la zona de cultivo…»); una carpa guardada fuera vuelve a la zona al entrar.
- **Código:** `src/kaiacult.gd` (entre `bancotia` y `retencion`; `S.kc`), `kc_cerrada` en `object_action`. Inglés en `godot/i18n/partes/copa.csv`. Prueba `tests/kaia_cult.gd`.

### El laboratorio de la tía, de verdad (lo pidió el usuario: «el laboratorio debe parecer un laboratorio de verdad, no los materiales de labo y ya, las normas que tienes que tener en un laboratorio real»; con `Datos.CAL`)

- **Su sala, por su puerta.** La colección de la sierra ya no destapa una mesa del cuarto de atrás: abre la puerta (8, 1), precintada con cinta hasta entonces (`puertaLabP`), al laboratorio (`lab-rv`, 12 × 8; `LAB` en `tools/banco_tia.py`, `PUERTAS_INT` con `llave: "lab"`).
- **Como uno de verdad.** Azulejo blanco con media caña, suelo continuo y una línea amarilla de pared a pared (`floorLabL`, columna `LAB.linea`) que parte la antesala (lavamanos de pedal, percha con batas, gafas y guantes, cartel de normas con sus pictogramas) de la zona limpia: cabina de flujo laminar, autoclave, estufa de germinación, nevera de muestras, microscopio, balanza con urna, contenedores amarillo y rojo, ducha de emergencia, lavaojos, extintor de CO2 y botiquín.
- **Las normas mandan.** Siete normas firmadas «M.» en el cartel; la línea no se pasa sin manos lavadas y EPI, por ese orden (con guantes no se lavan); no se cata dentro; colocado o bebido no se trabaja; el instrumental, al autoclave cada día (media hora, `LAB.esteril`); el puesto, recogido al contenedor antes de volver a estabilizar; el EPI se queda dentro al salir (`lab_norma`, `linea_lab` en `try_move`, `S.bt.ld`).
- **Arte a mano** en `tools/sprites/a-mano/laboratorio.py` (`interior-lab`, `lab-alto`, `lab-ancho`). Inglés en `godot/i18n/partes/copa.csv`. Prueba `tests/banco_tia.gd` (§ 7: alcance de cada mueble, la línea, el orden del EPI, catar, colocado, autoclave, recoger y la salida).

### El tren de la comarca llega a su apeadero (lo pidió el usuario: «si te permite ir a demás pueblos, debería de haber estación de tren en los demás pueblos, no puede ser que subas al tren y aparezcas en la parada del bus»; con `Datos.CAL`)

- **Un apeadero en cada pueblo de la parada.** Ribera Verde, Puerto Viejo, Valdehierro, Mendialde, Errotabarri e Ibarbide tienen su apeadero: la caseta de la vía estrecha de Zorroza (`edificio-apeadero`), puesta como hito con `M.apeadero` en `tools/pueblos.py`. Se quitan el monte y los árboles que lo tapaban.
- **El tren va de estación en estación.** Llega delante del apeadero y ya no a la parada del autobús (`apeadero_de`). Desde un apeadero se va a los otros pueblos o a Bilbao, donde se llega a la puerta de la estación de Zorroza (`TREN_BILBAO`).
- **El precio y el horario.** El billete sale por el tramo entre el origen y el destino (`tren_viaje(k, de)`). El apeadero sigue el horario de las estaciones: cerrado de 23:00 a 6:00.
- **La vía al lado de cada apeadero** (lo pidió el usuario: «el apeadero deberá de estar cerca de unas vías»). Vía estrecha (`viaE`, y en vertical `viaEV`) pegada a la caseta, con `M.via` en `tools/pueblos.py`: en Mendialde pasa por la ladera de canto a canto; en los demás entra por el canto del mapa y acaba en su topera (`viaEF`, `viaEFN`, `viaEFS`, la viga a franjas rojas y blancas, a mano en `tools/sprites/a-mano/bilbao.py`). Ribera Verde, por el canto de poniente hacia el sur; Puerto Viejo, bajando del monte por detrás de las casas; Valdehierro, por la valla del desguace; Errotabarri, al pie del monte; Ibarbide, por el canto de levante del parque. Sin pasos a nivel: la vía no pisa caminos, puertas, salidas ni calzadas y no corta nada (lo comprueba el alcance de `pueblos.py`). Los apeaderos de Ribera Verde, Puerto Viejo e Ibarbide se mueven junto a su vía.
- **El andén, entre la caseta y la vía** (lo pidió el usuario: «lo suyo sería que las vías sean accesibles, ¿no? Desde el apeadero»). Cada apeadero tiene su andén de losas con el bordillo blanco y la raya amarilla del lado de la vía (`andenN`, `andenO`, `andenE`, a mano en `tools/sprites/a-mano/bilbao.py`), que se anda: lo pone el sexto argumento de `M.apeadero` y el tren llega a él (`bld.anden`, `apeadero_de`). Con A hacia la vía desde el andén se coge el tren igual que en la ventanilla (`en_anden` en `ciudad.gd`). La vía sigue sin pisarse. Prueba `tests/pueblos.gd` § 3b (348/0).
- **Pruebas:** `tests/pueblos.gd` (§ 3b: delante de cada apeadero se llega andando, cierra de noche, el tren llega al apeadero y su vía va pegada, no se pisa y sale del mapa o acaba en la topera) y `tests/interiores_bilbao.gd` (de Zorroza, al apeadero de Puerto Viejo).

### El cuaderno azul de la tía Maite (lo pidió el usuario: «el juego ya me aburre… igual le falta historia, falta contexto»; con `Datos.CAL`)
- Un hilo de historia por encima de la deuda (`src/hilo.gd`, entre `ciudad` y `retencion`; `S.hilo`): Kiko (SMS al amanecer desde el capítulo 3), Delroy y la noche de la Copa del 98, los tres trozos del cuaderno con Miren, la serora de la ermita y la abuela Txaro (en cualquier orden), la lata del manzano de la huerta y una elección: contarlo en la asociación, ir a por Baltasar o guardártelo. Texto completo en `docs/GUION.md`.
- Pararte con la gente (la cena de Miren, la vela de la serora, el café de Txaro) cambia el SMS del final.
- OBJETIVO → LA TÍA MAITE con los pasos; las escenas entran por `hilo_talk` al principio de `npc_talk` (si no toca, lo de siempre), `hilo_dia` al amanecer y `hilo_entra` en `enter_map`. Inglés en `godot/i18n/partes/hilo.csv`.
- Prueba `tests/hilo.gd`.

### Bilbao por dentro y los pueblos con su sitio (lo pidió el usuario: «hay edificios que no se puede acceder… molaría poder acceder al teatro… y a la iglesia también… piensa en qué edificios podrían tener juego en la historia» y «toca también los otros… que no sea todo el mismo esquema de pueblo… más natural, que no sea tan cuadrado. Pero que los píxeles sean perfectos»)
- Con `Datos.CAL`, se entra al teatro, la catedral, San Nicolás, la parroquia de Zorroza y el mercado de la Ribera (`BILBAO.IN`, `BILBAO.NPC` de `tools/bilbao.py`; interiores a mano en `tools/sprites/a-mano/interiores_bilbao.py`; `src/ciudad.gd`, entre `copa` y `retencion`), cada uno con su horario en la puerta (`HORARIO`, `entra_ciudad`).
- El teatro: taquilla de 18:00 a 21:00 (`TAQUILLA`, 18 €), una obra inventada por semana (`OBRAS`), la función de 21:00 a 23:00 en la butaca y el entreacto, donde Ainhoa te pide el número (un VIP en la agenda); el actor que ensaya y el cartel, el telón, el decorado y el palco con su texto.
- Las iglesias: el cepillo (20 €, una vez al día, baja el calor), el confesionario (una vez por semana, baja más), las velas (una por la tía Maite), el banco (un rato en silencio baja el calor 3) y la feligresa y el sacerdote que se acuerdan de la tía.
- El mercado: ocho puestos con su vendedor por horario (`PUESTOS`, `OFICIO`) y la barra de pintxos: comer da vida y baja la borrachera.
- Los nueve mapas de siempre, con plazas, charcas y sendas en mancha, sin esquinas a escuadra (`tools/pueblos.py` → `PUEBLOS` en `datos.json`; `mancha()` poda los picos sueltos) y un sitio propio en cada uno (`hito`, arte a mano en `tools/sprites/a-mano/pueblos.py`): el lavadero del barrio, el estanque y el kiosko del barrio alto (la banda los domingos a mediodía), la grúa de los astilleros, el frontón y la ermita de Mendialde, el faro de Puerto Viejo, la chimenea de Valdehierro y el kiosko del Ensanche (`hito_obj`).
- La ermita de Mendialde por dentro (`ermita-in`) con su serora, que conocía a la tía; de 8:00 a 20:00.
- `pueblos_mapa` va detrás de `montar_locales`, `montar_alto` y `montar_estancos` y se aplica siempre (con CAL los cambios, sin CAL lo de antes): si fuera antes, la copia `_neg0` se tomaba con los cambios puestos y sin CAL se quedaban.
- Pruebas `tests/pueblos.gd` (132: cada cambio puesto, cada hito sólido y alcanzable, todos los clientes alcanzables, sin CAL como antes, lo que hace cada hito y la ermita) y `tests/interiores_bilbao.gd` (50: horarios, taquilla, función, entreacto, cepillo, confesionario, velas, puestos y su gente).

### Más edificios con juego, salidas por su lado, el seto nuevo en la calle y la tierra con atrezo (lo pidió el usuario: «hay edificios que no se puede acceder», «si yo voy del camino de izquierda a derecha… tendré que aparecer a la izquierda. Eso tiene que estar bien conectado y escrito en código», «el seto… hicimos otro ya. No sé por qué se sigue utilizando» y «le daría más atrezo a los suelos de la tierra… me parece muy plano. Lo haría más imperfecto»; con `Datos.CAL`)
- Bilbao, de 5 a 15 edificios que se entran (`PUERTAS`, `IN_N` en `tools/bilbao.py`): las estaciones de Zorroza, Abando y la Concordia (taquillero y máquina: el tren a la comarca, más barato y rápido que el bus, `TREN`, `tren`; panel de salidas, vigilante según el calor), San Antón y la parroquia de Indautxu, el Teatro del Ensanche (otra obra y su propia entrada, `C.entM`), la Diputación (Hacienda foral: declarar efectivo hasta 3.000 € a la semana, se queda el 30 % y el resto entra limpio en la cuenta, `HACIENDA`), el molino de mareas (la muela según la marea, `marea_sube`; una cabezada en los sacos, `CABEZADA`) y el almacén del muelle (descargar tres horas por 45 €, `JORNAL`). Lo que queda (torres, bloques, pisos) son casas de otros.
- Cierran a su hora: dentro, «Vamos, que cerramos.» y a la puerta (`ciudad_cerrada`, `echar_ciudad`, también en el paso de `calle.gd`).
- Cada pueblo con su sitio y algo que hacer en él (`hito_obj`): la torre del reloj de Ibarbide (esperar a una hora), el quiosco de prensa del Ensanche (el periódico: el tiempo de mañana y los sucesos según la policía), el colmenar de Errotabarri (la miel, o te pica), los jubilados del kiosko entre semana, el pórtico de la ermita, rebuscar al pie de la chimenea, el saco de la grúa (experiencia de pelea); arte a mano en `tools/sprites/a-mano/pueblos.py`; sin clientes bajo las copas nuevas (`COPA_N`).
- Salidas por su lado: de un mapa de fuera a otro se llega por el borde de enfrente y se vuelve por donde se llegó; las carreteras van de lado a lado y `tools/carreteras.py` no deja montar una al revés.
- El seto de la calle con el del generador de sprites de la huerta (`seto_pieza` en `pinta.gd`: el tramo alterno y el remate redondo en cada punta).
- La tierra y la pista con atrezo: manchas húmedas y secas y grietas en el mosaico de tierra (`m_dirt` de `detalle.py`) y ocho detalles a mano de 16 × 16 por el hash de la casilla (`tools/sprites/a-mano/tierra.py`, `tierra-detalles`, `_detalle_tierra`): piedra, huellas, matojo seco, charco, grieta, ramita, piedrecitas y terrón.
- Las vallas encima de lo que acotan también tras los pueblos nuevos (la vía muerta de Valdehierro, corta y al fondo; la huerta de Errotabarri, con un claro en medio).
- Pruebas: `tests/interiores_bilbao.gd` (864), `tests/pueblos.gd` (169), `tests/conexiones.gd` (153), `tests/vallas.gd` (1096, con el seto) y `tests/detalle.gd` (84, con la tierra).

### Bilbao con su trazado y sus edificios icónicos, y aparcamiento también en los pueblos (lo pidió el usuario: «tanto en los mapas nuevos como en los viejos […] tienes que buscar la estructura del mapa que se parezca al lugar donde te he dicho. Además de tener edificios icónicos, para que sea una experiencia más realista»)
- Trazado de cada zona (`tools/bilbao.py`, sin nada al azar): Zorroza con la ría arriba y el Kadagua al oeste, la vía ancha doble con su paseo, la estación, la avenida, la plaza de la iglesia y la vía estrecha abajo con su apeadero; La Punta en diagonal entre la ría y el Kadagua, con el molino de mareas en la punta, el muelle con norays y las naves; Abando con la ría al este y su puente, la Gran Vía con plátanos, la plaza elíptica, la plaza con la estatua, la torre de oficinas y las dos estaciones; el Casco Viejo con la ría al oeste y al sur, las Siete Calles paralelas con la catedral en medio, la plaza porticada cerrada, el mercado en la orilla, la iglesia junto al puente viejo y el Arenal con su templete.
- 21 edificios icónicos dibujados a mano (`ICONOS` en `tools/sprites/a-mano/bilbao.py`; homenajes de forma, sin rótulos, escudos ni letras reales) y los bloques bajos de Zorroza (`bloqueZ`, `bloqueZ2`); la catedral pasa a 4 × 6 para caber entre dos calles; la estatua (`estatua`, con su texto) y el puente de piedra (`puenteV`).
- El paso subterráneo de Zorroza, en dos (`g` en cada boca de `ESC_Z`): la vía ancha, entre el paseo de la ría y su andén; la estrecha, entre la ladera y el suyo; se sale por la otra boca del mismo paso, sin menú (`bajar_escalera`, `andable`).
- Aparcamientos: en Bilbao, en el sitio del trazado nuevo (Zorroza (13, 21), La Punta (20, 21), Abando (54, 3), el Casco Viejo (6, 29)); en los pueblos de la parada (Puerto Viejo, Valdehierro, Mendialde, Errotabarri, Ibarbide y Hiriburu), su aparcamiento de 3 × 4 junto a la parada (`APARC`; en Valdehierro y Errotabarri se abre el hueco, `APARC_OBRA`). Los pueblos son inventados: su trazado no cambia.
- Pruebas: `tests/bilbao.gd` (426; `forma()` mira el trazado de cada zona: ríos, vías, plazas, calles, puentes y dónde va cada edificio), `tests/aparc_bilbao.gd` (85, con los pueblos) y `tests/escaleras.gd` (30, los dos pasos).
- Tras la revisión: la fila de oeste a este es La Punta → Zorroza → Abando → Casco Viejo (`CADENA`): el Kadagua, solo en La Punta (la punta, sin salida al oeste) y Zorroza de tierra firme, con la costura de cada dos zonas comprobada; Abando con la retícula del Ensanche: tres calles de norte a sur que cruzan la Gran Vía (`V_ABANDO`; casillas nuevas `roadL`, `roadR` y `roadX`, el asfalto del cruce, en `mo-roadL/R/X` de `detalle.py`), manzanas entre ellas y las dos plazas en glorieta con la fuente y la estatua en su isleta (`glorieta`, `MOYUA`, `CIRCULAR`); las Siete Calles con fachada seguida y un solo cantón; la iglesia neogótica de ladrillo, en Abando (Indautxu), y en Zorroza su parroquia genérica con el campanario exento (`iglesiaZ`); el teatro con un óculo y la Diputación con un remate liso, sin nada que se lea como escudo; y el aparcamiento de Hiriburu, también en `METRO.aparc` (`maestro9.py`).

### Aparcamiento en las zonas de Bilbao (lo pidió el usuario: «En los nuevos mapas no hay parking, hay que estudiar el espacio jugable que no sea agobiante»)
- Zorroza, La Punta, Abando y el Casco Viejo tienen su aparcamiento de 3 × 4 (cuatro plazas y el pasillo), como los pueblos: `BILBAO.APARC` en `tools/bilbao.py` deja el hueco y `APARC` en `calle.gd` lo monta. Zorroza (13, 15) en el parque bajo la parada, sin el primer árbol; La Punta (22, 15) en el muelle; Abando (6, 15) en el paseo; el Casco Viejo (4, 10) en la plaza.
- Sin agobio: la primera vuelta alrededor, libre del todo (ni farolas ni bancos pegados); ninguna fachada a dos casillas; con las cuatro plazas llenas se llega a todo. Abando pasa de 26 a 30 filas para que quepa con el paseo y la plaza enteros.
- En coche se va a cada zona (`conducir`): las cuatro salen en «¿A dónde vas?» con su nombre (`nombre_lugar`, de `D.ZONAS`), detrás de Zorroza; de una a otra, 2 km y 5 min por la calle (`BILBAO_KM`); a los pueblos, como desde Zorroza (`parada_de`). Se aparca en la de la zona y te deja en el pasillo (`llegada_parque`); la multa y el viaje de perfil dicen la zona; los pueblos de fondo, por tipo (`PUEBLO_DE`).
- Prueba `tests/aparc_bilbao.gd` (48 comprobaciones; con el código de antes no arranca: sin `nombre_lugar` ni aparcamientos); `tests/vehiculos.gd` recorre también los de Bilbao; `tests/bilbao.gd --pintar` saca los mapas con el aparcamiento y dos coches.

### Las estanterías, una por baldosa en todos los mapas (lo preguntó el usuario: «o las estanterías del almacén son muy anchas para con la baldosa, o se necesita una baldosa de espacio entre cada estantería» y «asegúrate que todas las estanterías del mapa funcionan igual»)
- `almC` (`negocios.py`) medía 20 px (1,25 m) en casillas de 16 px y las cuatro de `alm-rv` y `alm-muelle` se montaban; ahora 14 px más el contorno (0,9 m, el ancho de una estantería de acero), una por casilla, sin baldosa libre entre ellas.
- Igual las demás que se salían de su casilla: las baldas de rejilla del bajo y del sótano (`baldaS`), el armario del bajo (`armS`, con las puertas de canto), la estantería de los abonos (`estanteN`), la librería de la asociación (`libreria`), la de la quesería (`curaQ`), los bidones de la lavandería (`prodL`), la del camarote (`estanteC`), las de los estancos (`estanteE`, dos casillas) y su humidificador (`humidor`), la de ruedas del taller (`rackT`) y el carro de bandejas de la panadería (`rackP`, del generador de sprites, estrechado a 16 px sin tocar el alto: `ESTRECHA` en `sprgen_negocios.py`).
- Prueba `tests/estanterias.gd` (248 comprobaciones; 61 fallos con el arte de antes): en cada mapa, lo que se pinta de cada estantería cabe en sus casillas; con `--salida`, capturas de los mapas con estanterías en fila.

### El garaje por dentro (lo pidió el usuario: «un garage por dentro, grande como el taller, que estén aparcados ahí los vehículos, A en cada vehículo para salir, abrir el maletero […] con forma de maletero de coche, o cargar gasolina del coche, no abono»)
- Con `Datos.CAL`, la puerta seccional del garaje de la tía lleva dentro (`GARAJE_IN`, `mapa_garaje` en `calle.gd`): 14 × 10 (lo pidió el usuario: «si haces líneas de aparcamiento, que estén bien hechas, es muy grande»), con el pasillo de 2 m del portón en el medio y dos plazas de 6 × 3 m a cada lado, cerradas por su línea amarilla de atrás, la de entre las dos y la de delante, por el medio de la casilla a 0,5 m de las ruedas (`GARAJE_LINEA`, la casilla `floorGl` en `garaje_dentro.py`) y abiertas al pasillo, el sumidero en el pasillo, pocas manchas de aceite, el banco, el grifo con la manguera, las garrafas de gasolina, aceites, neumáticos, cajonera, extintor y bidón de serrín (textos en `ATREZO_TXT.garaje`); arte a mano en `tools/sprites/a-mano/garaje_dentro.py` (el deportivo sin la plataforma giratoria, garrafas y grifo).
- Cada vehículo comprado, aparcado en su plaza (`GARAJE_PLAZA`: utilitario y berlina arriba, deportivo y moto abajo) y sólido; el que está fuera deja su plaza vacía. Sin vehículos, «Está vacío».
- A en un vehículo (`garaje_coche`): «Salir en …» (sales con él por el portón, como antes), «Abrir el maletero», «Echar gasolina» y «Nada»; sin abono (se sigue cargando en los aparcamientos de los pueblos). Al volver a casa, entras al garaje junto a su plaza (`llegada_garaje`).
- El depósito (`TANQUE`: moto 7 L, utilitario 45, berlina 60, deportivo 70; `S.coches[k].gas`): se llena con las garrafas al precio del litro (`repostar`), los viajes gastan de él (`gasta_deposito`) y solo se paga en el surtidor lo que falte (`pago_gasolina`); con el depósito vacío, como antes.
- El maletero en vitrina, con forma de maletero (`rects_almacen`, tipo `mal`, en `setas.gd`): el vehículo visto por detrás con el portón abierto, amortiguadores, pilotos, junta, moqueta, umbral, parachoques y matrícula sin letras, del color de cada vehículo (`MAL_COLOR`); en la moto, el baúl con su piloto.
- Prueba `tests/garaje.gd` (72 comprobaciones; con `--salida`, capturas del garaje y de los maleteros); `vehiculos.gd`, `volante.gd` y `concesionario.gd` entran por el garaje.

### 0.64.0 (código 84)
- El AAB de Play (con la demo) y el APK universal (`descargas/LandraceHunters.apk`, sin el bloqueo) con nada encima de nada, la sala de KAIA por fases y la copa que no toca el foco.

### 0.63.0 (código 83) y plugin de WordPress 1.6.3
- El AAB de Play (con la demo) y el APK universal (`descargas/LandraceHunters.apk`, sin el bloqueo) con Bilbao por dentro, los pueblos con su sitio, las salidas por su lado, el seto nuevo y la tierra con atrezo; la senda de tierra bajo el portal de casa, fija en `tools/pueblos.py` (`FIJOS`). AAB 82 MB firmado; APK 89 MB (con `tools/apk-instalar.py`, firma v2/v3 con la upload key, versión 83/0.63.0).
- `descargas/landrace-hunters-1.6.3.zip` (29 MB) y el ligero de 28 KB con la 0.63.0.

### 0.62.0 (código 82) y plugin de WordPress 1.6.2
- El AAB de Play (con la demo) y el APK universal (`descargas/LandraceHunters.apk`, sin el bloqueo) con el garaje por dentro. AAB 82 MB firmado; APK 89 MB (con `tools/apk-instalar.py`, firma v2/v3 con la upload key, versión 82/0.62.0).
- El turno del rival del billar, fluido pero no un flash (lo pidió el usuario): «Estudia la mesa…» se ve como poco 600 ms (`B8_PIENSA` en `venta.gd`) aunque el móvil piense antes; el tope de lo que piensa por tiro en `billar8.gd` y `billar8_ia.gd`, de 400 a 700 ms (el aviso lo tapa).
- `descargas/landrace-hunters-1.6.2.zip` (29 MB) y el ligero de 28 KB con la 0.62.0.

### 0.61.0 (código 81) y plugin de WordPress 1.6.1
- El AAB de Play (con la demo), el APK universal (`descargas/LandraceHunters.apk`, sin el bloqueo) y `descargas/landrace-hunters-1.6.1.zip` (y el ligero de 28 KB), con el rival del billar de verdad y las bolas con sprite y apuestas grandes. AAB 82 MB firmado; APK 89 MB (con `tools/apk-instalar.py`, firma v2/v3 con la upload key, versión 81/0.61.0); zip 29 MB.

### El rival del billar, un jugador de verdad (lo pidió el usuario: «Tiene que ser un jugador realista de billar»)
- Con `Datos.CAL`, el rival de la bola 8 (`src/billar8.gd`) mira cada bola suya con cada tronera y calcula la probabilidad de meterla con su pulso: el corte, lo que anda la blanca, lo que anda la tocada y lo ancha que le queda la boca desde donde está (`boca_desde`, `tiros`, con la función de error `erf`); apunta al centro de lo que entra y afina la bola fantasma con la física de la mesa (`afina`).
- Juega la posición: de los tiros más fáciles prueba la fuerza justa, algo más y fuerte, y se queda con el que mejor le deja la siguiente y menos le deja al otro si falla (`prueba`, `deja`, `mejor_p`).
- Si no hay tiro claro, defiende: toca una suya flojo (lo justo para llegar) y esconde la blanca; cuanto más sabe, antes lo ve. Tapado, sale por banda con el ángulo que da la banda de verdad (`bandas`). Al sacar, de lleno a la del vértice con todo; con bola en mano, la pone donde le queda el tiro más fácil (`coloca_ia(V, q, hab)`).
- Falla como una persona: el pulso (`pulso_ang`, `pulso_f`, según `BILLAR.hab`) pesa más de lejos y en los cortes finos; con más pulso, mete más y gana más. Canta el tiro: «La 3, a la esquina.», «Esta, a defender.», «La 11, por banda.».
- La física, más fina: el choque entre bolas se resuelve en el instante exacto del contacto dentro del paso (antes el corte dependía de cuánto se solapaban en el paso, hasta 4°), para el rival y para ti.
- Prueba `tests/billar8_ia.gd` (12 partidas de .55 contra .30 y la blanca tapada): antes el de .55 metía el 36 % y no defendía nunca; ahora mete el 61 %, gana 10 de 12, defiende, sale por banda (18 de 21 tocan la suya), saca metiendo y con bola en mano se deja tiros de p 0,82; ninguno se pasa de 400 ms por tiro.

### Las bolas con sprite y apuestas grandes (lo pidió el usuario: «Las bolas también tienen que tener sprites, cuando se mueven y demás / Molaría que se puedan apostar cantidades más grandes o incluso semillas o objetos para cultivar especiales»)

- Las bolas, a mano (`tools/sprites/a-mano/bolas.py` → `godot/arte/billar_bolas.png` + `.json`): cada una pintada como una esfera con la luz de arriba a la izquierda, en 3 tonos por material, con la franja de las rayadas y el círculo del número. Ruedan en 8 direcciones × 8 fases (una vuelta cada 2πR de camino: `rod` y `dir` por bola en `paso`, `celda_bola`), llevan su sombra en el paño (`_sombra`) y, al entrar en la tronera, caen hacia su centro en 3 fotogramas cada vez más pequeños y oscuros (`V.caen`, `CAE_MS`, `celda_caida`). La fila de debajo, también con sprites. `pinta.gd` acepta la celda de origen como sexto campo de `["@", …]`.
- Apuestas (con CAL y sin PLAY, `BILLAR.cal` en `datos.json`): «Dinero», de 10 € a 1.000 € hasta el tope de cada club (Valdehierro y la asociación 250 €, Puerto Viejo y KAIA 500 €, Ibarbide y el Ensanche 1.000 €), o «Su premio»: el rival pone 3 semillas de una variedad de receta (White Widow, Haze, Northern Lights, AK-47…; ni la meta ni las de la Copa) o una garrafa de 5 L de abono MEATZA u ORTUA BIO, según el día y el club (`billar_premio`, por `Datos.hash_str`), y tú pones lo mismo en dinero o 5 semillas de un lote tuyo (`billar_apuesta`). Su premio se gana una vez al día (`Db.premio`); si pierdes las semillas, el lote baja y, a 0, desaparece.
- Prueba `tests/billar8.gd` (118 comprobaciones): el atlas, las 8 fases y 8 direcciones, el rodar en `paso`, la caída en 3 fotogramas, las sombras, los topes por club, el premio del día, perder las semillas y ganar el premio; captura `billar8-rueda.png` con `--pintar`.

### El billar a la bola 8 de verdad (lo pidió el usuario: «Hay que mejorar el minijuego de billar para que sea estilo 8 ball pool»)
- Con `Datos.CAL`, la partida del billarista de cada club se juega en una mesa vista desde arriba (`src/billar8.gd`, `MESA8`, `billar8` en `venta.gd`): 15 bolas en triángulo y la blanca, choques entre bolas con impulso, bandas con rebote, roce del paño y seis troneras, a 240 pasos por segundo.
- Apuntas con las flechas (izquierda y derecha giran y aceleran; arriba y abajo afinan) con la línea de tiro, la bola fantasma y hacia dónde salen la bola tocada y la blanca; la fuerza, con A apretado (sube y baja en la barra de la izquierda, y el taco se echa atrás); al soltar, tiras; B para dejarlo (la pierdes).
- Reglas de la bola 8: sacas tú desde la cabecera; mesa abierta hasta la primera que metas tras el saque (lisas o rayadas); faltas (se cuela la blanca, no toca ninguna, toca primero una que no es tuya) con bola en mano para el otro; la negra al sacar vuelve al pie; la negra antes de tiempo o con falta pierde; con las tuyas dentro, gana. Las bolas metidas de cada uno, debajo de la mesa.
- El rival tira con la misma física: busca tiros directos a tronera, los prueba en una copia de la mesa y tira con el pulso de `BILLAR.hab` (Ander, Izaskun, Txetxu, Olatz, Koldo); con bola en mano, se la deja detrás de la más fácil.
- Las apuestas (o «Una partida» con `Datos.PLAY`), la partida al día, la confianza y lo que se paga, como antes; a los `2 × BILLAR.turnos` tiros se hace tarde y gana a quien le quedan menos bolas suyas (`al_tope`; tablas solo con la mesa abierta o empate). Sin CAL, el billar de barras de la 1.35.
- La mesa y el taco del generador de sprites (lo pidió el usuario: «Hazlo con sprites del generador mejor»): `tools/sprites/sprgen_billar.py` monta la mesa de madera con cantoneras de latón, rombos y troneras a la medida del tapete (168 × 84 y 11 px de banda) y gira el taco en 64 ángulos con su punta apuntada (`arte/billar.png` + `billar.json`, `B8.carga`); las bolas, por código (5 px). Sin el atlas, la mesa de rectángulos.
- Tras la revisión: el saque abre el triángulo y mete alguna (los choques en varias vueltas por paso, `CHOQUES`; el saque, `SAQUE` × la fuerza; roce 80 px/s²), la tronera se mira donde la bola cruza la banda (lo que cae no depende de la velocidad), el rival busca tiros que aguanten su pulso, da de lleno cuando no tiene tiro y la fuerza sale del roce, piensa con «Estudia la mesa…» ya en pantalla, y los textos de falta dicen de quién es y por qué se pierde con la negra.
- Prueba `tests/billar8.gd` (el triángulo, el saque determinista y lo que mete, troneras a toda velocidad, faltas, la negra, al tope, el rival, el dibujo con los sprites, los mandos de verdad y la partida desde el billarista; con `--pintar`, las capturas).

### Repaso de coherencia con la partida del usuario (día 200, cap. 8) y el almacén del club por su puerta (lo pidió el usuario: «Deberíamos de crear una puerta para acceder al almacén del dispensario y que sea más visual, en cambio el dispensario es un menu como el de la caja de casa solo que son vitrinas»)
- Con `Datos.CAL`, los muebles que no decían nada responden (`OBJ_MUDO` en `mundo.gd`, por «mapa:objeto»): plantas de decoración, carteles, mesas del bar, la barra de GAUA, el piso franco, el noray de La Punta, la nave, el pasillo y el bajo; los barcos del muelle dicen que se cargan desde su noray.
- El encargado de KAIA (`club_muelle`) habla como los de los demás clubs; el póster del dormitorio ya no abre el PC gaming: deja cambiar el dibujo.
- La asociación y KAIA tienen una puerta en la pared del fondo (3, 1) al almacén del club (`alm-rv`, `alm-muelle`, 8 × 5 en `PUERTAS_INT` con `llave`): cerrada si no eres presidente; dentro, cuatro estanterías (`almC-0/1/2` por lo que hay), la mesa de pesar y cajas de tarros. «El almacén» sale del panel de Delroy cuando ya hay puerta.
- El dispensario se ve como la caja de casa, pero en vitrina (`vista_disp`, tipo `disp` de la vista de almacén en `setas.gd`): cristal con su luz, balda y zócalo de madera, el lote en tarros de `ALM.tarro` (los extractos, en botes), el elegido en grande con su THC y su precio; A gestiona (el menú de siempre), B cierra. En la asociación, KAIA y los clubs de Hiriburu. El lote de la asociación guarda su THC.
- Prueba nueva `tests/repaso.gd` (87/0; con `--pintar`, el club, el almacén y la vitrina).

### Plugin de WordPress 1.6.0: el ligero (lo pidió el usuario: la subida de 30 MB daba «413 Request Entity Too Large» de nginx)
- `descargas/landrace-hunters-1.6.0-ligero.zip` (28 KB): el plugin sin el motor web ni el `index.pck`. Con un botón («Descargar el juego», en el aviso del escritorio y en Ajustes → Landrace Hunters) el servidor baja `landrace-hunters-1.6.0.zip` de GitHub y copia sus piezas a `game/` (`fetch_game`, `game_ready`, `FULL_URL`, `PIEZAS`; con `ZipArchive` y por flujos); sin ellas, la dirección del juego dice que falta descargarlo. `tools/wordpress.js` saca los dos zips y borra la copia del proyecto (1,5 GB) al acabar. Probado con un WordPress simulado: la descarga deja `game/` igual que el zip completo.

### 0.60.0 (código 80) y plugin de WordPress 1.5.9
- El AAB de Play (con la demo), el APK universal (`descargas/LandraceHunters.apk`, sin el bloqueo) y `descargas/landrace-hunters-1.5.9.zip`, con un dispensario en cada club, Bilbao como zonas nuevas, las vallas por piezas, la nave por salas y el viaje del generador de sprites. AAB 82 MB firmado; APK 89 MB (con `tools/apk-instalar.py`, firma v2/v3 con la upload key, versión 80/0.60.0); zip 29 MB. La partida de copia de seguridad del día 200 (cap. 8) se importa, migra y guarda en la 0.60.0.

### Un dispensario en cada club (lo pidió el usuario: «El club … que hay en Hiribide … no tienen ni dispensario, esos son errores bastante grandes … eso pasa en varios clubs, molaría que fuese más coherente todo»)
- Con `Datos.CAL`, la vitrina de todos los clubs (los cinco de la comarca, la asociación y KAIA) es el dispensario: A en ella habla con el encargado de detrás (antes, solo un texto).
- La asociación siendo presidente: el encargado abre tu panel (el dispensario y el almacén) y ya no te compra a ti como a un cliente.
- Club Zenit y Club Ilargi de Hiriburu, con su dispensario: vitrina, tarros, pizarra y cartel de normas, y su encargada (NAIARA y ENEKO, `METRO.disp`); siendo tuyos, lo llenas tú (25/50/100/250 g, al precio de club × 1,6) y los socios retiran 30 g al día, que van a la cuenta con la noche; SMS al acabarse.
- El dispensario de KAIA y los de Hiriburu, con las mismas funciones (`disp_llena`, `disp_dia`, `disp_gestiona` en `eventos.gd`).
- GAUA es la discoteca del Ensanche: sin dispensario, como un local de copas.
- Prueba nueva `tests/clubs.gd` (81/0; con el código de antes, error en el dispensario VIP); textos en inglés en `partes/copa.csv`.

### Bilbao, zonas nuevas (lo pidió el usuario: «Los mapas del juego hazlos los más parecidos y realistas a Bilbao centro y sus barrios, Zorroza no puede faltar», y después «Añade como zonas nuevas / No quiero caos», «el mobiliario urbano, la distribución en el suelo de alcantarillas y demás» y «Fuck metro»)
- Los seis mapas de siempre vuelven a ser los de antes; Bilbao entra con `Datos.CAL` como cuatro zonas nuevas en fila por la calle: **Zorroza** (la parada «Bilbao» del autobús, desde el cap. 2: torres, plaza con fuente, la estación, la vía doble con su paso a nivel, el parque y la ría), **La Punta** (naves, la explanada y el muelle con norays y dos grúas), **Abando** (las casas del Ensanche, la calle con plátanos y la plaza con fuente; sin boca de metro) y el **Casco Viejo** (teatro, plaza, mercado, catedral y la Ribera).
- Sin caos: las casillas sin detalles al azar y el mobiliario a ritmo fijo (farolas enfrentadas cada 8, banco con su papelera cada 16, plátanos cada 8, contenedores cada 16 en la acera de abajo, bolardos a los lados de cada paso de cebra) y lo del suelo como calcomanías (`BILBAO.DEC` → `m.dec`, `_arte_dec` en `pinta.gd`): imbornales en los dos cantos de la calzada cada 8, tapas de alcantarilla cada 16 y la cebra.
- `tools/bilbao.py` → `BILBAO` (mapas, `DEC`, farolas, clientes y ronda solo donde se llega, parada, zonas, patrullas, km); `Datos._aplica_auto` lo mete con CAL y lo quita sin él; `mapas_bilbao` en `campo.gd`; clientes, desmayo, croquis y viaje para las cuatro. Arte a mano en `tools/sprites/a-mano/bilbao.py` (papelera, bolardo, contenedores, tapa, imbornales y cebra).
- Zorroza con sus dos trenes y el bus (lo dijo el usuario: «en Zorroza no hay [metro]. Hay tren renfe y feve. Y bus»): la vía doble de ancho ibérico con el andén de la estación y, más abajo, junto a la ría, la vía única de ancho métrico (`viaE`, `viaEX` en el paso a nivel: los carriles más juntos) con su andén; el bus, en la parada de la calle. Sin marcas ni rótulos.
- Prueba `tests/bilbao.gd` (344/0: los seis de siempre intactos, parada y tablas, salidas de ida y vuelta, todo alcanzable, ritmo del mobiliario y del suelo, nada bajo un objeto, sin CAL nada de Bilbao).

### El paso subterráneo de Zorroza y las vallas encima de lo que acotan (lo pidió el usuario: «los pasos a nivel para pasar encima de las vías tienen que estar… O escaleras, que bajes unas escaleras y aparezcas en las del otro lado, sin cambiar el mapa. Mejor que lo del ascensor. Me gusta más. Porque además en la estación de tren de Zorroza el ascensor no funciona» y «las vallas… deberían estar encima de las baldosas de tierra… en todos los lugares donde se pongan vallas»)
- Con `Datos.CAL`, las vías no se cruzan andando (`via_cerrada` en `tile_solid` y `pisable`) y Zorroza ya no tiene pasos a nivel: tres bocas de escalera de 2 casillas (`escZ`/`escZ2`; `ESC_Z` en `tools/bilbao.py` → `m.escaleras`) en el andén de la vía ancha, en el de la estrecha (sin mobiliario, que es de una casilla) y en el paseo de la ría, y al lado el ascensor de la estación, averiado (`ascensorZ`: luz roja y cinta cruzada, «no funciona. Por la escalera»).
- Andando a la derecha hacia una boca: a qué lado sales (las otras dos o «Nada»), bajas peldaño a peldaño hundiéndote hasta perderte (`bajar_escalera`, `_escalon`, `ESC.h`; `_pj` te corta por abajo y sin sombra), fundido y, sin cambiar de mapa, subes por la otra boca mirando a la izquierda hasta su entrada. `andable` enlaza las bocas; los clientes y la ronda, solo a este lado de las vías.
- Las vallas de madera que cierran tierra o hierba alta (`VALLA_CERCA`), encima de su último cuadro y no en el de fuera (`vallas_dentro` en `mundo.gd`, desde `enter_map`; reversible sin CAL, `_val0`): corrales y cercados de Valdehierro, Mendialde, Errotabarri y Astilleros; las sueltas, donde estaban.
- Arte a mano en `tools/sprites/a-mano/bilbao.py` (`escalera`, `ascensor`). Pruebas: `tests/escaleras.gd` nueva (23/0; con `--pintar`, la bajada y la subida fotograma a fotograma), `tests/vallas.gd` (596/0), `tests/bilbao.gd` (330/0) y `tests/ciclo.gd` (las zonas de Bilbao llevan la música del barrio al que se parecen).

### Las vallas, en x y en y (lo pidió el usuario: «Las vallas tienen que ser tanto en dirección izquierda y derecha como alante a atrás, como x, y, porque si no no conectan entre ellas cuando se cambia la dirección»)
- Con `Datos.CAL`, la valla de madera (`fence`) y la barandilla de la ría (`baranda`) salen con la pieza de sus vecinas de la misma clase (N, E, S, O: 16 piezas cada una, `mascara_valla` y `VALLAS` en `pinta.gd`): de lado, el sprite aprobado; de delante a atrás, la valla vista a lo largo con su poste; esquinas, T y cruces, juntando las dos. Arte a mano en `tools/sprites/a-mano/vallas.py` (asset `vallas`). Sin CAL, el sprite de siempre.
- Prueba nueva `tests/vallas.gd` (571/0: las 32 piezas tocan el borde de cada lado que conecta, en todos los mapas cada valla con su pieza y las de arriba y abajo se tocan; vallas en vertical en Astilleros, Valdehierro, Mendialde y Errotabarri).

### La nave por salas (lo pidió el usuario: «las estanterías de curado están en medio de la nave… que la otra puerta sea verdaderamente el secadero y la zona de curado»)
- Con `Datos.CAL`, la nave queda para el cultivo: el secadero y las estanterías de tarros de 10 L pasan a su sala, `nave-s`, que es el mapa del camarote del piso (lo pidió el usuario: «para lo mismo, utiliza el mismo mapa»): 10 × 6 con el suelo y las paredes de la nave, las estanterías donde las del camarote con su baldosa de hueco, el secadero donde el deshumidificador, la caja donde la caja y la entrada por abajo, en la alfombrilla de (4, 5), donde la trampilla; por la puerta 14 de la nave («La puerta del secadero»), que antes daba a la habitación; `montar_secadero` en `mundo.gd` pone el secadero en `CURADO_NAVE.secadero` (9, 2) y las estanterías en `CURADO_NAVE.sitio` ((1, 2), (3, 2), (5, 2) y (7, 2)) (`CURADO_NAVE.mapa`), también las de la ampliación; A en ellos, como antes (`venta.gd`).
- La habitación se entra desde el despacho, por una puerta nueva en (7, 1) (`PUERTAS_INT["nave-d"]`); la caja del despacho, a (0, 2) para dejarle el paso, y en el de lujo la caja fuerte en (0, 2) y la kentia en (0, 4) (`DESPACHO.o`/`quita`). La pared de monitores, dentro de la pared y no por encima de su canto (lo pidió el usuario: «la tele está encima de la pared»; `MON_DY` en `despacho.py`).
- Sin CAL, la nave de siempre con el secadero en (6, 2). Prueba nueva `tests/nave_salas.gd` (31/0: la nave libre, la sala con el mapa del camarote pieza a pieza, los monitores sin nada sobre la pared, la sala con secadero y estanterías, 4 con la ampliación, A en los dos, puertas, accesos de `nave-s`, `nave-d` y `nave-h`); al día `despacho.gd` (78/0) y `sotano.gd` (102/0).

### El autobús y el cielo del generador de sprites (lo pidió el usuario: «el sprite del bus, más del estilo del juego, muebles con el generador de sprites, como también el fondo del cielo»)
- El autobús del viaje, la carga y el título, del generador de sprites Pro (de la base de `viaje.py`, el candidato con la puerta de cristal y el conductor): recortado a 149 × 37 y 28 colores en `tools/sprites/sprgen-viaje/bus.png`, con los pasos de rueda en sombra; `autobus()` de `viaje.py` sienta a los pasajeros y al protagonista en las ventanas (`BUS_VENT`); ruedas de 14 (`rueda-14-*`) en (26, 37) y (118, 37), suelo 44.
- El cielo: el degradado en 6 tonos tramados con Bayer 4 × 4 (`cielo_img`, cacheado por ancho y luz; `CIELO_TONOS`, `BAYER`), cuatro nubes, el sol y la luna del generador de sprites (`nube-0..3`, `sol`, `luna` en `viaje.png`) en vez de los rectángulos; las nubes van a la deriva (`NUBES`, `corre` en `_cielo`) y se tiñen por la luz (`NUBE_TINTE`); al atardecer, el sol bajo y anaranjado. Lo usan el viaje, la carga y el título.
- El autobús, el 2.º de los cuatro candidatos del generador de sprites (lo eligió el usuario: «la 2»): el del aire acondicionado y la puerta con flechas, 148 × 41, ruedas en (26, 40) y (110, 40), suelo 47 (`BUS_VENT`, `BUS_Y`).
- Los pueblos de detrás con el arte del juego (lo pidió el usuario: «los pueblos que se ven al iniciar el juego, que se parezcan más al juego»): `medio()` de `viaje.py` monta, sobre un prado con el seto corrido, las fachadas (caserío, borda, caserío 3 y caserío 2) y los árboles y el manzano del atlas de Godot (`PUEBLO`, `del_atlas`), 704 × 108; en `CAPAS`, a y 40 con el pie de las casas detrás del quitamiedos.
- Pueblos distintos y casas más pequeñas cuanto más lejos (lo pidió el usuario: «que no todos los pueblos sean iguales y que, por lo alejadas que estén las casas de la carretera, se vean más o menos pequeñas»): cinco pueblos en `PUEBLOS` de `viaje.py` (rural de caseríos y bordas, costa de marineras, industria de naves y fundición, barrio y ciudad), cada uno en dos capas: `pueblo-<tipo>` junto a la carretera, a su tamaño y más espaciado, y `lejos-<tipo>`, a la mitad (`mitad`: cada 2 × 2, su color más repetido y el contorno primero), más arriba, con neblina y su prado; en `CAPAS`, `lejos` a y 56 con parallax 0,22 entre el monte y el pueblo. El pueblo sale por el destino (`PUEBLO_DE`, `pueblo(V)`, `VIAJE_V.k`) o, si no se conoce, por el trayecto, que también da dónde empieza. Prueba `tests/viaje.gd` (147: tamaños, lo de lejos ≤ 60 % de alto, pueblos distintos, cada parada con el suyo; `pueblo-<parada>.png` con `--pintar`).
- El texto del viaje, siempre legible (lo pidió el usuario: «mientras no se tape el texto»): el trayecto y los minutos con contorno oscuro por los ocho lados (`_texto`, `TEXTO_BORDE`), no solo la sombra abajo a la derecha; se lee encima de cualquier tejado o fachada. Prueba en `tests/viaje.gd` (148; con el de antes, 575 px al aire).
- La fundición del viaje, entera (lo preguntó el usuario: «del edificio fundición falta un cacho de techo»): el sprite del atlas acaba a mitad de tejado; `remata` de `viaje.py` le sigue la chapa 6 filas con su cumbrera oscura y, para que resalte (lo pidió el usuario: «que resalte por encima del tejado»), la chimenea sube 16 px por encima, perfilada contra el cielo y con su corona de hormigón más ancha que el fuste (`REMATE` = 22, `CUMBRE`, `CORONA`; el atlas sin tocar), también la de lejos; las capas de los pueblos, 22 y 8 px más altas (`CERCA_H` 130, `LEJOS_H` 88; `pueblo` a y 18 y `lejos` a y 48 en `CAPAS`, con el pie donde estaba). Prueba en `tests/viaje.gd` (151: la cumbrera, la chimenea ≥ 14 px por encima y la corona en `pueblo-industria`).
- Prueba: `tests/viaje.gd` (124/0): cada rueda en su paso, el protagonista en la ventana, el pueblo, las piezas del cielo y los 6 tonos tramados de arriba abajo.

### 0.59.0 (código 79) y plugin de WordPress 1.5.8
- El AAB de Play (con la marca `tienda`: la demo), el APK universal (`descargas/LandraceHunters.apk`, sin el bloqueo) y `descargas/landrace-hunters-1.5.8.zip` (sin el bloqueo), con el colocón en el combate y los combates más llevaderos. AAB 82 MB firmado; APK 88 MB (con `tools/apk-instalar.py`, firma v2/v3 con la upload key); zip 29 MB, probado en Chromium (aviso de edad y título). La marca `tienda` solo en el `project.binary` del AAB.

### El APK y WordPress, como Play pero sin el bloqueo (lo pidió el usuario)
- El bloqueo de la demo (el corte del capítulo 4 y la compra única) solo en el AAB de Google Play: `Retencion.DEMO` sale de la marca de exportación `tienda`. `tools/godot-aab.js` exporta dos veces: el AAB de Play con la marca y otro sin ella del que sale el APK universal. WordPress se exporta sin la marca. Los tres, con el mismo contenido (`Datos.PLAY`). Prueba `tests/retencion.gd` (47/0).

### El colocón se nota en el combate y combates más llevaderos (lo pidió el usuario)
- Colocado de índica, los golpes duelen un 25 % menos pero aciertas, esquivas y huyes peor; de sativa, aciertas, esquivas y huyes mejor; borracho, aciertas y esquivas peor (`FISIO.comb`, `mod_comb`). Un aviso al empezar la pelea y el ojo, el humo y la borrachera también en la pantalla del combate.
- Ladrones y rivales con un 20 % menos de vida y de golpe (`COMBATE7.facil`): en el capítulo 8, sin subir de nivel y a puñetazos, se ganan unas 42 de 60 peleas (antes, unas 13). Prueba `tests/combate_colocon.gd`; `colocon.gd` y `estados.gd` al día.

### Plugin de WordPress 1.5.7
- `landrace-hunters` 1.5.7 con el Godot 0.58.0 (`node tools/wordpress.js` → `descargas/landrace-hunters-1.5.7.zip`, 30 MB): probado en Chromium, carga el aviso de edad y el título.

### Fase 1 · plataforma
- **Godot 4.7** (antes 4.3): el proyecto, las pruebas y la exportación; `.uid` de los scripts en el repo. Arreglos por el cambio de versión: `prueba.gd` compara los números por su valor (4.4+ escribe `1.0` donde 4.3 escribía `1`) y `paginas()` de `ui.gd` cuenta los saltos de línea y parte las líneas de más de 3.500 letras (una página de las licencias salía de 3.501).
- **AAB con la plantilla Gradle** (`tools/godot-aab.js`, `npm run godot:aab`; sustituye a `godot-apk.js`): paquete `com.landracehunters.game`, targetSdk 36, minSdk 24, arm64-v8a y armeabi-v7a, icono monocromo de Android 13, iconos por vecino más próximo dentro del AAB, firma con la upload key (variables `LH_KEYSTORE*` o `LH_ENV`, la keystore fuera del repo; se niega a usar una dentro) y comprobaciones: páginas de 16 KB (`zipalign -P 16` y `readelf` en las `.so` de 64 bits) y targetSdk 36 en el manifiesto. Saca también el APK universal con bundletool para probar en el móvil.
- **Música e iconos versionados** (`godot/musica/`, `godot/icono/`): ya no hace falta regenerarlos para exportar.
- **Batería entera** en `tools/tests.sh` (`npm run test:godot`), con las banderas de cada prueba (`mandos_geo` a 2600 × 1700 y `--sin-arranque`, `pantallas` con sus referencias, `ciclo` con `--fixed-fps 60`). Línea base en `.modo-absoluto/base.txt`.

### Fase 2 · identidad y cumplimiento
- **`Datos.PLAY`** (por defecto `true`, la versión de la tienda): los cambios de contenido van detrás de esta constante; con `false`, el juego entero de antes (lo usan todas las pruebas contra el HTML y las de la versión entera). `datos/play.json` (lo escribe `tools/play.py`) dice qué cambia: `Datos.carga` lo aplica en su sitio (las mismas listas y diccionarios, solo los textos) y lo deshace al volver a `false`; `Datos.tp()` hace lo mismo con los textos del código en los diálogos, menús y avisos.
- **Sin cifras reales de cultivo** (C1/C2): ni °C, ni micras, ni µm, ni pH en lo que se ve. El pH pasa a «corrector», «riego» o «acidez»; las extracciones, el foro, los consejos de Kiko y la pizarra, con textos de juego; en la ficha de las plantas, «riego a ojo / a medias / bien» en vez de la EC y el pH.
- **Los híbridos con nombre propio** (C5): 54 cruces con nombre de marca o de persona pasan a nombres inventados (Ría Uno, Ondarra, Ipar, Leyenda, Escarcha…), también dentro de los textos; las landraces, igual.
- **Sin el bajo de las setas** (C3): ni Txomin, ni su SMS, ni la línea del mapa, ni el cartel; la puerta gris queda cerrada y el sótano no sale en la tienda online.
- **El billar, sin apuestas** (C4): «Una partida» o «Nada», sin euros.
- **Fuera los restos de otro juego** (C6): `pk-*` → `mo-*`, `exterior-pk` → `exterior-mosaico`, `PK_TILE` → `MOSAICO_TILE` (en el código, el atlas, el arte y los documentos), y con PLAY la cortinilla del combate en persiana de lamas verticales.
- **El aviso de edad nuevo** (C7) y **la copia de seguridad de Android** (U8, `user_data_backup/allow=true`); el texto de PRIVACIDAD del juego lo dice.
- **`store/`**: política de privacidad (es + en), formulario de seguridad de los datos, cuestionario IARC, fichas en español e inglés (`tools/ficha.py` las mide), icono de 512, gráfico destacado de 1024 × 500 y 8 capturas de 1920 × 1080 sacadas del juego con PLAY (`tests/capturas.gd`).
- Prueba nueva `tests/play.gd` (27): ningún texto de los datos ni del código con cifras reales, los nombres nuevos y ninguno viejo, ida y vuelta de PLAY, sin setas, el billar, el aviso y la copia de seguridad.

### Fase 3 · bugs E1–E14
- **Guardado seguro** (E1, E2): `escribe_partida` escribe el `.tmp`, comprueba el error de escritura y lo vuelve a leer antes de cambiarlo por la partida; la de antes pasa a `.bak`. `load_save` prueba la partida y, si está rota, cortada o no pasa `partida_valida`, la `.bak`.
- **La casilla al cargar** (E3): `casilla_libre` busca por BFS la casilla libre más cercana dentro del mapa y que se llegue andando desde una salida (nunca la salida misma); si la guardada está libre, se queda.
- **Sin guardar a medias** (E4–E6): `guarda_al_salir` (al pausar o cerrar la app) no guarda con un guion en marcha (`lock > 0`) ni fuera del mapa o la carpa (el combate); la redada y el plazo vencido (con el embargo, `embargo_aplica`) cambian `S` antes del primer aviso, así que cerrar a mitad no los repite ni los pierde.
- **Los avisos de la cola se guardan** (E7): `queue(k, fn, av)` guarda el texto de cada aviso (`_cola` en la partida, `cola_guardar`/`cola_cargar`); los que se calculan (plazo, calor, historia, misión, logro, itinerario) se vuelven a encolar por su nombre.
- **Importar** (E8–E10): `partida_valida` mira el tipo de cada clave de `new_state()` y los rangos de `day`, `min` y `ch`; la caja de texto es de varias líneas con PEGAR (el portapapeles solo al tocarlo), con tope de 1 MB (`IMPORTA_MAX`); importada en partida, se abre al cerrar los menús (`relanza`, `relanzar`), como CONTINUAR (con `Datos.CAL`; sin él, en caliente como en la 1.22, para la historia contra el HTML).
- **START cierra el móvil** (E11), **los céntimos no se pierden** al pagar la luz (E12), **`pop(fn)` quita su manejador** y no el de arriba (E13, `type_text`) y **fuera «en este navegador»** (E14).
- START (la pausa) guarda antes de abrir el menú.
- Prueba nueva `tests/bugs.gd` (29 comprobaciones: una o más por bug, que fallaban antes del arreglo).

### Fase 4 · rendimiento (R1–R15)
- **Medidas** (`tests/perf.gd`, fuera de la batería; `.modo-absoluto/perf-base.txt` → `perf-final.txt`, 1280 × 720 en Xvfb con GL por software): draw calls en la calle 407 → 112 (−72 %); con el menú START abierto, 446 → 66 y 1,00 → 0,00 redibujos por fotograma; memoria estática tras recorrer las escenas 143 → 110 MB, +0,1 % de la 1.ª a la 4.ª vuelta; escala a 720p 3,933 → 3 (entera); arranque 262 → 259 ms en escritorio.
- **R1 + R8, el atlas en hojas de GPU** (`atlas.gd`): el atlas de 1024 × 4168 sube en dos texturas de ≤ 4096 (`HOJA_MAX`, `hojas`, `hoja_y`) y cada fotograma y su espejo quedan registrados con su recuadro (`reg`, `_registra`); `Atlas.dibuja` pinta con `draw_texture_rect_region` (el espejo, con el ancho de destino negativo) en vez de una textura por fotograma. La imagen de CPU se queda: la usan los recoloreados de ropa y genética.
- **R2, pintar solo si cambia** (`juego.gd`, `lienzo_quieto`): con el fundido en negro o un menú, el lector o la importación encima del mapa o la carpa (sin minijuego, vista ni andar), el lienzo deja de redibujarse a los dos fotogramas y su `SubViewport` pasa a `UPDATE_DISABLED`.
- **R3** el juego a 60 FPS como mucho y, con `Datos.CAL`, OPCIONES → AHORRO a 30 (`aj.ahorro`); solo en la escena del juego, no en las pruebas. **R15** `hud_pon` no rehace el HUD si no ha cambiado nada (`hud_ultimo`).
- **R4** los colores de texto leídos una vez (`_css`). **R7** tope en todas las cachés (`Atlas.tx`, `Arte.cache`/`texs`, `Procedural.cache`, la del pintor): al pasar el tope se vacían y se rehacen al pedirlas.
- **R10, la música** (`sonido.gd`): los OGG se leen cuando tocan, no todos al arrancar (`hilo_vivo`: el hilo vuelve si se pide otra canción después de acabar); en memoria, solo la que suena y la que se apaga.
- **R11** a escala entera (×2 o más) siempre con `Datos.CAL` (720p → ×3, con bandas). **R12** en el móvil, la zona segura se vuelve a mirar al volver a la app y cada segundo (giros, recortes). **R13** al perder el foco en el móvil, el juego se para y se calla, y vuelve como estaba. **R14** mando: cruceta y palanca izquierda, A, B, START, BACK (= B) e Y (el móvil) (`BOTONES_JOY`, `_joy`).
- Sin hacer: **R5** (el balanceo de las plantas por shader: es un recorte por filas del sprite, no una deformación, y el lienzo ya no se redibuja con los menús), **R6** (`vista.gd` no pinta píxel a píxel: las plantas salen de `Procedural.planta34`, en caché por su clave de alto) y **R9** (el arranque entero ya está en ~0,26 s en escritorio, de ellos ~0,14 s el sonido con sus efectos; la música va en su hilo). El arranque en frío en el emulador x86_64 no se ha podido medir aquí (sin KVM).

### Fase 5 · primera hora, economía, texto y accesibilidad (U1–U5)
- **Arranque corto** (`new_game_corto` en `juego.gd`, con `Datos.PLAY` y `Juego.FTUE_CORTO`): sin el prólogo de Mendialde, Kiko pregunta el nombre y apareces en el piso delante del armario, con 3 semillas de Skunk #1, el abono, la carta en dos líneas y el SMS de Kiko; la carga dura 0,5 s (antes 3,6). Una flecha amarilla sobre el objetivo del capítulo 1 (`objetivo_xy`, `pinta.gd`). Prueba nueva `tests/ftue.gd`: de NUEVA PARTIDA a la semilla plantada, 20-29 s para una persona (≤ 90).
- **Economía simulada** (`tests/economia.gd`, `tools/economia.sh` → `docs/ECONOMIA-SIM.md`): tres jugadores (prudente, medio, torpe) con el motor de cultivo de verdad. Con `Datos.PLAY`: días de plazo `PLAZO_DIAS` 12/16/24 (antes 7/10/7), el recargo sobre lo que pedía el plazo (sin interés compuesto) y como mucho `RESCATE.tope` (50 %), el rescate de Toño al primer impago (la mitad de recargo y `RESCATE.dias` más) y el embargo como mucho una vez por capítulo (`S.emb_ch`). Resultado con 4 semillas: el medio paga los tres plazos a tiempo; el torpe, tras el rescate, se recupera y acaba la deuda sin embargos.
- **Texto** (`ui.gd`): −42 % de cajas en los capítulos 1-3 (95 → 55, contando el arranque corto; `RECORTE` en `datos.json` quita 15 líneas de relleno), A mantenida pasa el texto y las cajas solas (`RAPIDO_MS`) y START → REGISTRO enseña las últimas 80 cajas (`registro`).
- **OPCIONES de accesibilidad**: TAMAÑO DE TEXTO S/M/L (nunca por debajo de 14 sp, `fs_txt`), ZURDO (la cruceta a la derecha y A/B a la izquierda), DALTÓNICO (gota y marca de lista junto a las barras de las plantas, `Vista.DALTONICO`) y SIN DESTELLOS (sin parpadeo de las barras, del enemigo golpeado, del temblor ni del relámpago, `Vista.CALMA`).

### Fase 6 · retención y métricas (U7, U10, U11), con `Datos.PLAY`
- **Progreso offline** (`retencion.gd`: `minutos_fuera`, `crece_fuera`, `fuera_desde`): al volver o al CONTINUAR, las plantas crecen el tiempo real que estuviste fuera (`OFFLINE.min_h` minutos de juego por hora, tope `OFFLINE.tope_h` = 8 h) sin sed, plagas ni muertes; el reloj y la deuda no corren. Desde `OFFLINE.aviso` minutos, la pantalla «MIENTRAS ESTABAS FUERA» (cuántas crecieron y cuántas están listas). `S.ts` se guarda con la partida.
- **Aviso de cosecha** opcional (OPCIONES · AVISO DE COSECHA, apagado): al salir, una notificación local para cuando la primera planta esté lista (`seg_cosecha`); `POST_NOTIFICATIONS` se pide solo al activarlo.
- **Objetivos diarios** (`DIARIOS` en `datos.json`; START → OBJETIVO → DIARIOS): tres al día, rotando por la fecha, con un abono por cada uno.
- **Demo + compra única** (`COMPLETO`): los capítulos 1-3 gratis; al pagar el plazo del capítulo 3, «FIN DE LA DEMO» con «Comprar el juego completo» (`juego_completo`, no consumible) o «Más tarde» (START → JUEGO COMPLETO). Sin ventajas de pago.
- **Play Games v2**: los 27 logros (`datos/play_games.json`, 1000 puntos) y CARGAR DE LA NUBE en COPIA DE SEGURIDAD (se sube al salir).
- **Informes de errores** (OPCIONES · INFORMES DE ERRORES, opt-in): Sentry sin PII y eventos del embudo de la primera hora (`evento`: capítulos, primer riego, plantar, cosecha) solo con el consentimiento.
- **Plugin Android** propio (`tools/android-plugin`, `tools/plugin-android.sh` → `godot/addons/landrace_play/bin/landrace-play.aar`; `addons/landrace_play/export_plugin.gd` añade el AAR, Billing 7.1.1, Play Games v2 20.1.2, Sentry 7.22.6 y el APP_ID). `plataforma.gd` lo envuelve y, sin él, no hace nada.
- PRIVACIDAD, `store/privacy-policy.md`, `data-safety.md`, `iarc.md`, las fichas, `store/play-console.md` (lo que hace Eddie) y `store/logros-play-games.csv`. Prueba nueva `tests/retencion.gd` (41 comprobaciones: 0 h, 3 h y 30 h → tope; logros 27/27; compra cancelada, más tarde y hecha).

### APK de la tanda Play · Godot 0.48.0 (código 67)
- `node tools/godot-aab.js` con la upload key: `dist/landrace-hunters.aab` (79 MB, firmado) y el APK universal (176 MB: las `.so` sin comprimir por los 16 KB).
- `descargas/LandraceHunters.apk` (85 MB, para instalar a mano; GitHub no admite más de 100 MB): `tools/apk-instalar.py` pone `extractNativeLibs=true` y comprime las `.so`; después `zipalign -P 16` y `apksigner` con la upload key. Paquete `com.landracehunters.game`: hay que desinstalar antes la de `com.riberaverde.godot`.

### Fase 8 · `trama.gd` y `mundo.gd` en módulos, sin cambiar el comportamiento
- `tools/partir.py` (planes `tools/plan_trama.json` y `tools/plan_mundo.json`) parte cada script en una cadena de herencia: los miembros y las funciones static se quedan en la base; cada función va al módulo de su tramo; lo que una parte anterior llama y vive en una posterior lleva un stub en la base.
- Cadena: ui → mundo → `calle` → granja → trama → `menus` → `policia` → `movil` → `venta` → `nave` → `setas` → `eventos` → retencion → juego. Ningún archivo de `src/` pasa de 2.500 líneas (antes `trama.gd` 9.438 y `mundo.gd` 3.659; ahora el mayor, `mundo.gd`, 2.216).
- Los 89 comentarios con la versión delante (`# 1.47: …`) se quedan sin ella en el código y van, por versión, a «Notas del código por versión (fase 8)», al final de este archivo.
- historia 120 pasos y vista C con 0 diferencias; batería entera en verde.

### Fase 7 · el juego en inglés
- Los textos que se ven pasan por `T()` (frase con huecos con nombre: `{n}`, `{g}`), `K()` (literal que se traduce al enseñarlo y que el código también compara) o `I18n.v()` (lo que se pinta a mano); el castellano es la clave y sale letra a letra igual que antes (las pruebas contra el HTML no cambian). Género y plural, con una plantilla por variante; nada de frases pegadas a trozos.
- `godot/i18n/strings.csv` (clave, es, en; 4.878 filas) lo hace `python3 -I tools/i18n.py extrae` desde `godot/i18n/partes/*.csv` (es,en, por script y los datos), con las variantes de PLAY (`Datos.tp`). `tools/i18n.py cuenta` cuenta los literales visibles fuera de `T`/`K`/`v`: 0 (`# i18n-no` marca lo que no se enseña).
- OPCIONES → IDIOMA (sistema, español, inglés; por defecto el del móvil: es, eu, ca y gl en castellano, lo demás en inglés). En inglés no se pasa `Datos.tp` por el texto traducido (cambiaría «Ice» o «Critical»): `I18n.vt`. Un nombre en minúscula («la skunk #1») se busca con mayúscula.
- Prueba nueva `tests/capturas_ui.gd` (combate, START, OPCIONES, diálogo, tienda, Genoteca, mochila y móvil, en castellano y en inglés, a los ppp de un móvil): 8 pantallas, 0 textos cortados. En la batería.

### Repaso de la APK de Play (lo pidió el usuario: «hay errores… faltan iconos… los nombres de las genéticas son de risa»)
- La caja de vida del jugador en el combate ya no tapa al jugador: si A, B o START la echan a la izquierda, va debajo de la del enemigo (`capturas_ui`, con los ppp de un móvil, falla sin el arreglo).
- Los nombres de las variedades en la versión de Play, parodias de los reales (una letra o el orden): Skonk #1, Limon Haize, Supra Skonk, Bluberri, Big Bod, Norzen Lights, Jak Herrer, Whyte Widou, Saur Disel, Amnesya Haize… y en mayúsculas en los avisos (JAK HERRER, SKONK #1). `tools/play.py` → `datos/play.json`; las traducciones migradas de los nombres de antes.
- La fila Vida de la MOCHILA, con su icono (un corazón a mano en `salon.py`, `iconos-menu`). Prueba nueva `tests/iconos.gd`: cada icono que piden los menús, la tienda y el equipo está en el atlas (131, 0 fallos).
- Los botones SONIDO/MÓVIL, CALOR y VIDA del HUD y del combate, en el idioma elegido.

### APK de Play con el inglés · Godot 0.49.0 (código 68)
- `node tools/godot-aab.js` con la upload key: `dist/landrace-hunters.aab` (79 MB, firmado, targetSdk 36, 16 KB en las 4 `.so`) y el APK universal.
- `descargas/LandraceHunters.apk` (82 MB, `apk-instalar.py` + `zipalign -P 16` + `apksigner`): fases 7 y 8, el repaso de la APK de Play (combate, nombres parodia, icono de la vida) y el idioma.
- En inglés tampoco sale un nombre real: las filas de PLAY sin inglés caían en la del nombre real (Northern Lights × Haze, Durban Poison); ahora Norzen Lights × Haize, Durvan Poizon y la marca Ice-o-lator como Ais-o-lator (`play.gd` recorre `strings.csv` en inglés: 12 → 0).
- Menús a toda pantalla sin aire (lo vio el usuario en la tienda): las 5 filas eran las de la pantalla de 160 px; ahora todas las que caben, y si caben todas, la caja a su alto (`capturas_ui`: 6 huecos → 0).

### APK de la tanda del documento maestro · Godot 0.50.0 (código 69)
- `node tools/godot-aab.js` con la upload key: `dist/landrace-hunters.aab` (firmado, targetSdk 36, 16 KB) y el APK universal.
- `descargas/LandraceHunters.apk` (83 MB, `apk-instalar.py` + `zipalign -P 16` + `apksigner`, la misma firma que la 0.49.0): MAESTRO [2], [4] a [9] con `Datos.CAL`.

### Saltar el tutorial y la partida de antes · Godot 0.51.0 (código 70)
- **Saltar el tutorial** (lo pidió el usuario: «que ya hagas todo el cultivo, el primer cultivo»; con `Datos.CAL`): NUEVA PARTIDA pregunta «Jugarlo / Saltarlo»; saltado, el nombre y el personaje, y la partida empieza en el piso como tras la primera cosecha (`saltar_tutorial`: la carta, Kiko, el itinerario hasta cosechar, 41 g de Skunk #1 sin curar, una semilla y el abono) y pasa al capítulo 2 con el SMS de Kiko (`new_game_saltado`, `Juego.SALTAR`; `ciclo` y `ftue` lo apagan).
- **La partida no se pierde** (lo vio el usuario: «empieza otra vez el juego»): `load_save` arregla la guardada con una clave de otro tipo o un mapa que ya no existe (`repara_partida`: esa clave, a la de partida nueva; día, hora y capítulo, a su rango) en vez de empezar de cero, y la que no tiene arreglo se copia en `partida.rota.json` (`guarda_rota`). Importar sigue estricto (E8).
- Por qué las dos últimas APK empezaban de cero: desde la 0.48 el paquete es `com.landracehunters.game` con la upload key (antes `com.riberaverde.godot` con otra firma), así que Android la instala como otra app, con sus propios datos. Desde aquí el paquete y la firma no cambian; la partida de la app vieja se pasa con OPCIONES → COPIA DE SEGURIDAD → EXPORTAR en la vieja e IMPORTAR en la nueva.
- Prueba nueva `tests/saltar.gd` (25; con el código de antes, 13 fallos).
- `descargas/LandraceHunters.apk` (`apk-instalar.py` + `zipalign -P 16` + `apksigner`, la misma firma y el mismo paquete que la 0.50.0) y el plugin de WordPress 1.5.5 con esta versión (`tools/wordpress.js` pasa a Godot 4.7: el motor web sin hilos sale de la plantilla instalada, con `index.audio.position.worklet.js`).

### Píxeles cuadrados y cajas sin aire · Godot 0.52.0 (código 71)
- **Todos los píxeles cuadrados** (lo pidió el usuario: «tienen que ser cuadrados todos los píxeles»; con `Datos.CAL`): el mundo, siempre a un número entero de píxeles de pantalla por píxel del juego, también en una ventana pequeña o estrecha (`ajusta`); y la UI (cajas, retratos, iconos, HUD), igual: `us` redondeado a entero (antes, 3,4 o 4,43 en un móvil: el retrato de 64 salía a 283 px y sus píxeles, de 4 y 5).
- **Las cajas, del tamaño del texto** (lo pidió el usuario: «lo que ocupe el texto y un extra por cada lado, pero no más»; medido en píxeles con la captura: 6 u de margen, 4-9 u entre líneas y la caja a toda pantalla con 4 líneas): el lector (MIENTRAS ESTABAS FUERA, créditos…) del ancho de su línea más larga y del alto de sus líneas, en el centro, con 3-4 u de margen, interlineado de 11 y sin ▲▼ ni barra de scroll si cabe (a toda pantalla y con scroll si no); el aviso de arriba (ITINERARIO…) con 4 u de margen y medido con su letra de verdad (antes «tía» saltaba de línea).
- **El cumpleaños, en rejilla** (lo pidió el usuario: «más ordenado»): los meses de 3 en 3 y los días de 7 en 7 en una caja de su tamaño en el centro, con las cuatro flechas (`menu(…, {"cls": "centro", "cols": n})`), en vez de una lista a toda pantalla.
- **La UI hacia abajo** (`floorf`, no `round`): el escenario de 240 us cabe siempre entre los mandos (en un 2400 × 1080 a 420 ppp, us 3).
- **Fuera el progreso sin jugar** (lo pidió el usuario: «pierde el sentido… igual se te secan las plantas»; venía del U7 del plan): `Retencion.OFFLINE := false` apaga MIENTRAS ESTABAS FUERA, el crecimiento con la app cerrada, el aviso de cosecha y la opción AVISO DE COSECHA; `tests/retencion.gd` comprueba las dos cosas.
- Prueba nueva `tests/pixel.gd` (180, en `tools/tests.sh`): diez pantallas (seis móviles y cuatro ventanas), escala entera del mundo y de la UI, el retrato múltiplo exacto, el lector corto sin aire y centrado, el largo a toda altura, y la rejilla del cumpleaños.

### Retratos con caras y privacidad sin avisos · Godot 0.52.0 (código 71)
- **Los 26 retratos con sus caras** (lo pidió el usuario: «hazlo con los otros 26»): cada personaje, como Kiko, con su busto del generador de sprites fiel al muñeco y a la historia, contorno de 1 px y 8 estados (hablando, parpadeo, contento, enfadado y dudando, dos de cada gesto) sacados de las animaciones de voz y del retoque de imagen del generador de sprites (`tools/sprites/retratos/estados/`); el atlas, 27 retratos y 204 estados.
- **La cinta del nombre, sin aire arriba ni abajo** (lo pidió el usuario: «que el espacio de arriba y abajo del texto sea más pequeño que el de los lados»): 0 en vertical y 5 u a los lados; `tests/retratos.gd` lo exige (falla con la de antes).
- **Privacidad y ficha sin el aviso de cosecha**: apagado desde la 0.52 (`Retencion.OFFLINE`), el texto de PRIVACIDAD del juego, `store/privacy-policy.md` y `store/data-safety.md` ya no lo ofrecen; `tests/retencion.gd` lo comprueba (falla con el texto de antes).
- `descargas/LandraceHunters.apk` y `dist/landrace-hunters.aab` firmados con la upload key, el mismo paquete `com.landracehunters.game`.

### Lo que dijeron los que lo probaron (lo pidió el usuario), con `Datos.CAL`
- **El rastro de la chatarrería:** Bixente pregunta «¿Compras o vendes?»; con VENDERLE compra lo que te sobra en la mochila (focos, macetas y accesorios, también el CFL y la maceta de 7 L de serie) a la mitad de lo que cuesta nuevo (`RASTRO.compra` en `datos.json`; `rastro_pieza`, `vender_rastro` en `trama.gd`), sin tope, y antes pregunta «¿Seguro…? Lo vendido no se recupera». No es una casa de empeños: lo vendido, vendido (no hay puesto ni se recompra; en COMPRAR, solo la chatarra del día, también a la mitad, así que no hay trampa). Lo montado en las carpas no se vende. La primera vez que cambias un foco o una maceta, el aviso dice dónde venderlo (`pista_rastro`, `S.flags.rastroP`). Prueba `tests/rastro.gd`.
- **La gente, menos técnica:** los clientes ya no piden «una híbrida con aroma cítrico»: el pedido es solo lo fuerte que sea («Busco 5 g de algo fuerte, del 18 % de THC para arriba»), el gusto de cada uno es solo el olor («Le gusta la de olor dulce», en la agenda) y los encargos de las charlas, por THC (`pedido_de`, `gusto_de`, `ofrece_encargo`, `entrega_encargo` en `vida.gd`; los de antes, con `ef`, valen con cualquier lote). El recado del pastor pide «algo fuerte (18 % de THC o más)» en vez de una índica del 70 %. El efecto de la índica y la sativa al fumar se queda. Prueba `tests/vida.gd`.
- **La silla del ordenador:** USAR EL ORDENADOR desde la silla de la tía o la gaming te sienta primero y te quedas sentado; sentado, el ordenador está en el menú (`sent_mesa`, `menu_sentado` en `calle.gd`). Sentado al ordenador ya no se ve con los brazos colgando: los codos fuera y las manos en la mesa, a los lados de la cabeza (`SENT_MESA` en `pinta.gd`, con los colores del fotograma y la ropa; en la gaming, más baja que su mesa, los antebrazos más largos, `brazos_mesa`). En la silla de la tía, la espalda empieza detrás del respaldo: los hombros asoman por encima (`SENT_GEO.silla`, cadera de 5 a 1). Prueba `tests/escala.gd`.
- **Sin el bloqueo de la demo, por ahora:** el capítulo 4 ya no pide la compra única (`Retencion.DEMO := false`; `completo()` da el juego entero). El código se queda apagado y la prueba lo enciende; una partida que ya se quedó en la demo sigue desde START · JUEGO COMPLETO. Prueba `tests/retencion.gd`.

### El retrato de los ladrones y los agentes (lo vio el usuario: «me ha salido el sprite de un tío con sombrero cuando me han intentado atracar»)
- En la pelea de la calle, el ENCAPUCHADO, el ATRACADOR, el DESCONOCIDO, el TIRONERO y el CARTERISTA salían con la cara de un cliente al azar: su nombre no es de nadie del mapa y `retrato_de` tiraba de `rand_look`. Ahora sale el de su pelea (`B.look`), con capucha (`Retrato.grupo` pasa `ladronN` a su busto `ladronN-combate`), y los agentes del control, el del agente (antes, sin retrato). Prueba `tests/retratos.gd` (426; con el código de antes, 20 fallos de los ladrones).

### APK de lo que dijeron los que lo probaron · Godot 0.53.0 (código 72)
- Lo pidió el usuario: «mándame un apk con lo ya actualizado, sin el bloqueo de la demo». El rastro sin tope, la silla del ordenador, la gente menos técnica y el juego entero sin la compra única (`Retencion.DEMO := false`).
- `descargas/LandraceHunters.apk` y `dist/landrace-hunters.aab` firmados con la upload key, el mismo paquete `com.landracehunters.game`.

### Las decisiones, los gestos con la planta de verdad y KAIA tuyo (lo pidió el usuario), con `Datos.CAL`
- **La Copa sin pH ni EC:** «Floración a tope» dice lo mismo con un texto llano (`mision_desc`, el campo `dc` de la misión); sin CAL, el de siempre. Prueba `tests/copa_texto.gd`.
- **El pelo de la protagonista:** cambiar de pelo cambiaba también el iris (el mismo marrón que el pelo). `Atlas.con_rampa(c, mapa, id, iris)` deja el color junto al blanco del ojo o a la piel (`_junto_blanco`), y `ROPA.pelo.src["player-f"]` lleva sus dos tonos. Prueba `tests/pelo.gd`.
- **Cada gesto, con la planta tal como está** (lo vio el usuario: «cuando la riegas… sale la planta en grande»): regar, tratar, abonar, esquejar y cosechar pintan el fotograma de la vista C de esa planta, de su alto y su fase, con los colores de su variedad, los daños y seca (la muerta, en marrones; `gesto_planta`, `gesto_p` desde `granja.gd`); manicurar, estabilizar y cruzar, con los colores de su variedad (`gesto_sid`: la cola, el cogollo y las hojas de `gestos.py` pasan por `_gs_color`). Sin planta, la genérica de siempre.
- **KAIA, de verdad tuyo** (lo vio el usuario: «no actúas tú como encargado del dispensario… del diseño y de todo»): el panel del jefe (`panel_club("muelle")`) con EL DISPENSARIO, EL ALMACÉN, EL DISEÑO y ORDENAR EL LOCAL; el dispensario se gestiona (`gestiona_kaia`): lo que hay y lo que sale al día, rellenar con más del mismo lote, subir y bajar el precio (`MAR.kaia.precio`: un 10 % por paso, de ×0,7 a ×1,5; más caro salen menos y más barato más, `kaia_tiron`) y retirar lo que queda; la vitrina abre el dispensario. El diseño: marinero, de barrio, industrial, moderno o clásico, 2.500 € por transferencia, listo al día siguiente (`diseno_kaia`, `S.mar.kd`/`kdd`; `montar_club` cambia el estilo de las casillas y los muebles). ORDENAR KAIA desde el panel o una mesita (`ORDEN_P["club-muelle"]`, con su título: el mismo que el del club de la asociación confundía la prueba `orden_sala`: los tres sofás, el billar, la gramola y las dos plantas). Sin el muelle (`S.mar`), la vitrina y la mesita no son tuyas. Prueba `tests/kaia.gd` (41, con los gestos).

### APK de las decisiones, los gestos y KAIA · Godot 0.54.0 (código 73)
- Lo pidió el usuario: «Está todo hecho? Entonces manda apk» (solo el APK). Batería entera 63/63 en verde antes de compilar.
- `descargas/LandraceHunters.apk` (87,9 MB, firma v2/v3 con la upload key, el mismo paquete `com.landracehunters.game`).

### Documento maestro (`docs/MAESTRO.md`), por tandas, con `Datos.CAL`
- **[10] La letra:** reserva propia para flechas, ▲▼◀▶, ★, ≈ y −.
- **[1] El personaje:** chico o chica y el cumpleaños al empezar (`S.sexo`, `S.cumple`), sin ventajas por sexo (solo cambia el aspecto); el regalo del cumpleaños una vez al año (el 29 de febrero, también); la protagonista con su sprite del generador de sprites en el mapa y en el combate (`player-f`, `player-f-combate`), con boca, y la ropa cambia las mismas piezas. Prueba `tests/personaje.gd`.
- **[3] Los vehículos:** el garaje dibujado junto al piso; se viaja desde el garaje y el coche se queda en el aparcamiento dibujado junto a la parada de cada pueblo (plaza de 2 × 1), no se conduce por el mapa; el maletero por kg (con la envasadora al vacío), cura en botes con los tarros y lleva el abono a los tanques de la nave; la grúa al depósito. Fuera del garaje no hay otro sitio que el aparcamiento; con el coche más de 3 días en el mismo pueblo, cada día te pueden multar (un 35 %, 90 €, SMS del Ayuntamiento; `CONCE.multa`, `multa_aparcado`, por hash, sin el azar). Pruebas `tests/vehiculos.gd` y `tests/concesionario.gd`.
- **[5] La genética:**
  - **Los valores ocultos:** cada línea lleva 4 (`IVS`: potencia, producción, floración y resistencia, de 1 a 31; `S.iv[sid]`) y cada planta, los suyos (`f.iv`, los de su línea ± 3). Salen por hash, sin tirar del azar. Cambian el THC y los gramos (±15 %), la floración (±15 %) y el moho (±50 %).
  - **Herencia y lectura:** las semillas suben la línea a lo mejor de la planta; el cruce, a lo mejor de los dos padres y hasta 2 más (tope 31). Solo se ven con el analizador, en la ficha de la semilla.
  - **La planta rara** (`SHINY`, 1 de cada 500): cogollos morados, albinos o dorados, a su lote `sid!` (`b.sh`), que se paga ×5. Sus semillas no salen así; sus esquejes sí.
  - **La saturación** (`SATURA`): lo vendido en la calle de cada pueblo (`S.sat`) baja el precio de esa variedad hasta la mitad con 100 g; cada día se olvida un 15 %.
  - **La hierba verde** (`VERDE`, `verde`): recién cortada vale un 35 % y está seca del todo a los 4 días; curada en tarros, un 8 % más por semana, hasta 8 semanas. `calidad(b, flor)`: lo verde y la rara, solo en los cogollos.
  - Prueba `tests/genetica.gd`.
- **[2] Borrachera y colocón** (`FISIO`, `S.borr`, `S.colo`, `S.efe`): de 0 a 100, bajan con las horas.
  - **Beber** (`BEBIDAS`, 4.º número): la caña, el vino, la cerveza y la copa suben; el café, el refresco y el zumo, no.
  - **Borracho:** de 31 a 70 el paso se tuerce y al soltar sigues una casilla (`vaiven`, `deriva`); de 70 para arriba, la pantalla en triple con los colores separados (`src/vision.gdshader`); a 100 en la calle, el desmayo: 8 horas después en la parada del pueblo, sin el 30 % del efectivo ni la mitad de los cogollos y extractos que llevabas (`desmayo`).
  - **Fumar y catar** (`colocar`): sube por los mg de THC; la sativa o la índica, por el % índica de la variedad. Sativa: andas un 15 % más rápido y la policía te ve una casilla antes. Índica: andas más despacio, levantas un 30 % menos de sospecha, las extracciones tardan un 20 % menos y el curado de la mañana cunde un 25 % más.
  - En el HUD, ALCOHOL y COLOCÓN cuando los hay (`hud_fisio`). Prueba `tests/estados.gd`.
- **[4] El mundo abierto:**
  - **El puerto al raso:** el muelle (y la comarcal) con el tiempo, el atardecer, la noche y las farolas de la calle (`_al_raso` en `pinta.gd`).
  - **La botritis** (`BOTRITIS`): en flor (del 65 %), cada día la puede coger una planta de las carpas de casa: un 8 % si llueve fuera y la carpa no está sellada, un 12 % con la humedad por encima del 80 % (un 75 % menos sellada) y menos con la resistencia de su línea. Por hash, sin el azar (`prob_botritis`, `botritis_dia`). Pierde 8 de salud al día hasta morir y, cosechada, un 40 % de los gramos (`botritis_merma`). En el growshop, el fungicida (la para), el preventivo (una semana sin ella) y el kit de sellado de la carpa, al final de la tienda. La nave, no.
  - **La carretera comarcal** (`MAPS.comarcal`, 44 × 16, desde el cap. 2): de Mendialde a Errotabarri por las salidas de lado (`montar_campo`), con un claro de landraces salvajes (`CAMPO`): en verano, para esquejes; en otoño, con semillas; en invierno, nada; con tormenta o nieve no se ven; lo recogido no vuelve en una semana. Por hash semanal.
  - **El refugio** (`MAPS.refugio`): el caserío abandonado de la comarcal, con camastro para dormir y un arcón donde esconder los cogollos (`escondite`), donde no llegan ni la redada ni los ladrones.
  - **El control de carretera** (`CONTROL`): yendo en tu vehículo, lo que pesa el maletero sube la probabilidad; al pararte, huir (40 %, 55 % en moto, 75 % en el deportivo; si te pillan, te lo quitan, 600 € de multa y calor), sobornar (200 € + 1,5 €/g; menos probable con calor; si no cuela, se queda el sobre y registran), entregar la carga (sin multa) o dejar que registren, como antes (`resolver_control`).
  - `src/campo.gd` entra en la cadena entre `eventos` y `retencion`. Prueba `tests/campo.gd` (53).
- **[6] La gestión:**
  - **KAIA como dispensario:** el club del puerto y el de la asociación comparten el panel (`panel_club`): el dispensario de siempre y el almacén del club (`almacen_club(id)`, `S.mar.al` en KAIA, que cobra a la cuenta con la licencia).
  - **La plantilla por local** (`plantilla_locales`, `cuadricula`): MÓVIL → PLANTILLA abre la lista de locales (el piso, la nave, la calle y cada negocio) y, en cada uno, su gente en filas de rol · sueldo · lealtad · eficiencia (`fila_staff`); los puestos de siempre (`STAFF.roles`).
  - **Lealtad de 1 a 10 y topos** (`STAFF`, `w.lt`): la de antes, ×2; con el sueldo bajo o el calor por encima de 70 baja en la franja de 4 a 7, con el alto sube hasta 9 y la prima, hasta 10. Cuanto menos leal, más fácil que sea un chivato (`prob_topo`, por hash al contratarle y al bajar de franja): suma 2 de calor al día y dobla el riesgo de redada en la nave; un capataz de lealtad 10 en el mismo local lo descubre y te avisa por SMS («(!)» en su fila).
  - **El sueldo** (bajo ×0,75, normal, alto ×1,25; `sueldo_w`) y **la eficiencia** (40 + 12 por labia o cuidado, según el puesto).
  - **El contable** (`contable_dia`): un trabajador lleva la caja de un negocio y cada mañana mete en ella el efectivo que cabe hasta el tope del local, por su eficiencia; cobra solo su comisión (8 %).
  - **El olor de la nave** (`OLOR_NAVE`): el carbón de los filtros se gasta (1,5 al día, ×1,5 con lluvia o niebla) y saturado huele como sin filtro (`olor_nave` multiplica la redada); se cambia desde el escritorio (EL OLOR). El ozonizador en el conducto, con el carbón bueno, quita el olor; en la sala también, pero lo que se cuelga se vende un 20 % peor (`oz`).
  - **La seguridad** (`SEGURIDAD`, `S.seg`): puerta blindada, alarma, perro y cámaras para la nave y cada negocio; cada noche, un 2 % de robo (menos con cada cosa) que se lleva lo del secadero o la caja (`robos_dia`); con cámaras se recupera la mitad y, en una redada de la nave, tu gente sale por detrás y no se pierde. Los monitores del despacho dicen lo de cada local.
  - `src/gestion.gd` entra en la cadena entre `campo` y `retencion`. Prueba `tests/gestion.gd` (55).
- **[7] La gente viva:**
  - **Gustos y arquetipo** (`GENTE7.arq`/`arqs`): cada cliente, por su id, tiene un efecto (sativa, índica o híbrida) y un aroma que le van (`gusto_de`) y una manera de ser según su tipo (estudiante, chaval de la plaza, currela, jubilado, turista, pijo) que decide si paga, cuándo y si se pelea. En MÓVIL → GENTE, junto a cada fijo. El nombre y el muñeco ya iban juntos desde la 1.43.3 (`GENERO`).
  - **La manera de hablar por zona** (`GENTE7.zonas`/`jerga`): el pueblo (Mendialde, Errotabarri, la comarcal), el centro (el barrio alto, Ibarbide, GAUA, los clubs del Ensanche y del Casco) y el barrio (lo demás), cada uno con sus saludos, síes, noes y chismes.
  - **La memoria y los encargos** (`S.mem`, `S.encargo7`, `S.charla7`): los fijos se acuerdan de la última cepa que les vendiste; con reputación 20, de una venta o de una charla sentado (una al día por persona) sale a veces un encargo para otro pueblo, más con unas copas (borrachera de 31); se entrega llamando desde la calle de ese pueblo y caduca.
  - **Fiar** (`GENTE7.fiar`, `S.fiado`, `cal_fiar`, `vida_dia`): a veces un fijo te pide fiárselo; si pagan (según su arquetipo; el jubilado, dos días tarde), al buzón con SMS y la vez siguiente un chisme y −5 de calor; si no, en GENTE → Deudas: perdonar (+2 de reputación), exigir con el 20 % (solo en la calle; a veces pelea) o amenazar (+6 de calor). «Que pague ya» es la venta de siempre.
  - **Pedidos por efecto y aroma** (`GENTE7.pedido`, `pedido_de`): un 35 % de los días el cliente pide una sativa, índica o híbrida con su aroma y un mínimo de THC; acertar paga un 25 % más y regala algo (papel, mechero, bocata o spray); fallar cuela peor y, sin pedido, lo que le va cuela mejor.
  - **Combates** (`COMBATE7`): golpes con nombre, lo que te dan, el bate (+3, aturde) y la cadena de bici (+2, sangra) en la chatarrería de Bixente; aturdido pierde su turno; el sangrado resta 2 tres turnos (tú no caes por sangrar); uno de cada cinco ladrones lleva navaja y corta.
  - **Tiendas por secciones, tipos y marcas** (`CATALOGO`, `filtra_tienda`): en las tiendas de más de 8 artículos, filas ▸ para quedarse con una sección, un tipo y una marca (inventadas, en euskera) y ◂ para volver; la marca en la ficha. El estanco con papel de arroz, boquillas y mechero de gasolina (`ESTANCO_MAS`) y las cartas del bar, el club y GAUA con más bebidas (`CARTA`). El concesionario, el mecánico y los clubs tienen pocas cosas: sin filtro.
  - Todo por `Datos.hash_str`, sin tocar el azar del oráculo. `src/vida.gd` entra en la cadena entre `gestion` y `retencion`. Prueba `tests/vida.gd` (284).
- **[8] La nave a lo grande y las caras:**
  - **El curado en la nave** (`CURADO_NAVE`, `S.nave.cur`): las estanterías de tarros de 10 L de la nave (`estanteC`) curan lo que sale del secadero como las del camarote; con A, la vista de tarros (GUARDAR) y sacar. **Ampliar el curado** (1.500 €, en las mejoras del escritorio): dos estanterías más, el doble de tarros y de nodos en la escena (`navc_est`, `navc_cap`). La redada se lo lleva (`navc_g`).
  - **El despacho de lujo** (`DESPACHO`, 25.000 €, solo con la extracción y el riego de la nave al último nivel, `_nave_tope`): tarima de roble, paredes de obra, librería, sofá de terciopelo, la pared de monitores con las cámaras de tus locales (`monD`, seis pantallas con su piloto de grabación) y la caja fuerte de alta capacidad (`cajaD`, 250.000 € y 20 kg; `S.desp`), arte a mano en `tools/sprites/a-mano/despacho.py`. La caja no va con la nave: la redada no la encuentra; al dejar la nave, lo de dentro vuelve a tus bolsillos.
  - **Los retratos** (`src/retrato.gd`, el `PortraitRect` de `ui.gd`): en los diálogos, las llamadas y los SMS, a la izquierda de la caja, el busto de 32 × 32 de quien habla, sacado de su look (pelo, piel, camisa, gafas, barba; los de chica, con pestañas) y con su cara según el tono de lo que dice (neutra, alegre, enfadada o con dudas, por palabras en castellano y en inglés); la boca se mueve mientras sale el texto. `retrato_de(nombre)` busca a la persona (NPCDEF, LOOKS, el protagonista, el cliente con quien hablas; si no, un look por hash del nombre) y no pone cara a la carta, el banco ni el móvil. Los SMS se abren como diálogo (`SMS · <quién>`).
  - Prueba `tests/despacho.gd` (78; `--pintar` saca el despacho, las estanterías y dos retratos).
- **[9] Los pisos de venta y la ciudad:**
  - **La red de pisos** (`PISOS9`, `S.pisos`, `metro.gd`): desde el primer envío por mar (`S.mar.paso >= 1` o `S.mar.exp >= 1`, que pone `cargar_envio` con el SMS de Iñaki), MÓVIL → PISOS (icono `mv-pisos` en `movil.py`): un piso por pueblo (y en la ciudad, abierta), alquilado en efectivo (el recibo cada 30 días con `cobra`; sin pagar, se pierde) o comprado con la cuenta. Al frente, un **lugarteniente** de tu plantilla (rol `lugar`, `pv`), que cada mañana (`pisos_dia`, desde `curro_dia`) vende lo que le dejas en el almacén (hasta 5 kg; el género y la caja, solo en el pueblo) según su labia, la **pureza** (pura, rebajada, muy rebajada: rinde más gramos y da más calor) y el **precio** (barata, normal, cara: vende más o menos) que le marcas, se queda un 15 % y, si es poco leal, a veces sisa. El calor del piso sube con lo vendido y lo rebajado y baja cada día; a 90, la redada: se llevan el almacén y la caja y detienen al lugarteniente.
  - **Hiriburu, la ciudad de la autopista** (`METRO`, `MAPS.metropoli` 46 × 30, `tools/maestro9.py`): se abre cuando tu patrimonio neto (efectivo, cuenta, cajas, despacho, piso franco y pisos, menos la deuda; `patrimonio`) llega a 500.000 € (SMS de Iñaki) y se va con tu vehículo desde la parada (`conducir`; 140 km y 18 € de peaje en `tramo`), con su aparcamiento (`APARC`); el autobús de la comarca no llega, solo el de línea a Ibarbide desde su parada (`parada_action`). Dos filas de manzanas, avenidas, la plaza con la fuente, cajero, patrullas, clientes que pagan un 50 % más (`ZONAS`, `PATRULLAS`, `CLIENT_TILES`, `RONDA` con CAL en `_aplica_auto`).
  - **Los clubs VIP** (Club Zenit, 180.000 €; Club Ilargi, 240.000 €; `vip-zen`, `vip-ila`): se compran en la puerta con la cuenta (`vip_puerta`, después con la llave), su encargado los lleva y lo de cada noche va a la cuenta (`vip_noche`: más con el control del barrio), con dos mejoras (reservados, +25 %; seguridad en la puerta, la mitad de riesgo de cierre).
  - **El concejal** (ZUBIRI, en la puerta del Ayuntamiento): 12.000 € al mes en efectivo y la clausura por inspección (precinto de 7 días y 15.000 € de multa, más probable con calor) baja a la cuarta parte.
  - **Las bandas** (Los del Puente y La Peña Gris, inventadas) y los cuatro barrios (`barrios`): el control de cada uno se gana peleando con su jefe (`battle("rival")` con su look, +40), pactando (20.000 €, +15) o se pierde perdiendo; las bandas empujan donde tienes algo (SMS) y te esperan al llegar (`metro_llegada`: plantarles cara, pagar o irte). Todo por `Datos.hash_str`.
  - **Tras la revisión por ataque:** dejar el piso pasa la caja al efectivo y el género a la mochila hasta donde cabe (lo demás se queda y el piso sigue tuyo); el patrimonio suma lo que tienes (`bienes`: la nave comprada, los pisos y su género, los clubs VIP, los barcos, los coches y los lotes a precio de mayor, que comprar no lo baje); ocho paseantes por la ciudad (`m9_t*`, con `wander`) y sus clientes (`spawn_clients`, letra `h`); los lugartenientes, en el local «Los pisos» (`local_staff`), sin sueldo aparte; plantarles cara sin dinero ya no deja pagar; Hiriburu con canción propia de día y de noche (`metropoli`, `metropoli_n` en `tools/musica/temas.js`); los sitios del curado de la nave, fuera de debajo del extractor.
  - Prueba `tests/metro.gd` (263).
- **[5] Lo que faltaba (CannaDex, CannaCup y potencia contratada):** `tools/maestro_copa.py` escribe `FAMILIAS`, `CUP` y `ENERGIA` en `datos.json`; `src/copa.gd` entra en la cadena entre `metro` y `retencion`.
  - **CannaDex por familias** (`FAMILIAS`, `S.cult`): diez familias (Kush, Asia, América, África, las del olor fuerte, Haze, las del norte, las blancas, la leyenda y las autos) que cubren todas las de la DEX; cada variedad cuenta al cosecharla en casa o en la nave (`cult_apunta`). Completa una y su bono es para siempre (`Cultivo.fam`): resistencia (un 25 % menos de moho y botritis), floración un 4 % más rápida, un 5 % más de gramos o un 3-4 % más de THC. GENOTECA → CANNADEX · FAMILIAS.
  - **La CannaCup por calendario** (`CUP`, desde el cap. 7): el 15 de marzo, junio, septiembre y diciembre, en la plaza de Ribera Verde con el jurado; SMS de la asociación 3 días antes y el mismo día; cada edición pide un tipo y un aroma (por hash) y se presenta un tarro curado del todo (≥ 99 %, 20 g). Los puntos: THC, más el tipo, el aroma y el afinado; tres rivales inventados. El podio da 6.000/2.500/1.000 €, prestigio (`S.prest`) y un trofeo (`S.cup`); una vez por edición; las fechas salen en el calendario del móvil.
  - **Los clubs VIP exigen prestigio**: 3 o más para que el dueño te venda (`vip_puerta`).
  - **La potencia contratada** (`ENERGIA`, `S.ener`): 5,75 kW en el piso y 15 kW en la nave; lo que se pasa (focos y extras de las carpas vivas y los aparatos de la sala; los focos de las mesas ocupadas de la nave) sube el calor 3 por kW cada día (firma térmica). Las placas solares (5.200 €, 2,5 kW, sin gasto) y el generador diésel insonorizado (2.400 €, 5 kW, gasóleo en efectivo cada día que trabaja; sin efectivo no arranca) lo cubren; se piden en la tienda online → LA INSTALACIÓN ELÉCTRICA y llegan al día siguiente.
  - Todo por `Datos.hash_str`, sin tocar el azar del oráculo. Prueba `tests/familias.gd` (258).
- **Los gestos con mano del generador de sprites** (lo pidió el usuario: «la regadera y la mano flotan… la llave… molaría hacerlas con sprites creados en el generador de sprites»), con `Datos.CAL`:
  - **Regar:** el brazo con la regadera del generador de sprites (`gs-regar`) entra con la manga pegada al canto derecho del plano y el chorro sale de la alcachofa y cae en la tierra de la maceta (antes la mano flotaba y el agua caía al lado de la planta).
  - **La llave:** la mano con la llave (`acc-llave-0`) entra por el canto derecho de la puerta, mete la llave en el bombín (lo de dentro, recortado) y gira la muñeca (`acc-llave-1`, del generador de sprites sobre la primera); el candado, la misma mano girada desde abajo (`acc-llave-v0/1`).
  - **El teclado, el cajero y la caja de la tía:** el dedo (`acc-dedo`, la manga por abajo) pulsa cada tecla de la clave y del PIN y señala cada rueda que se para; al final, la manilla.
  - `tools/sprites/sprgen_gestos.py` pasa las elegidas de `tools/sprites/sprgen-gestos/crudo` al atlas (fuera la columna gris del canto, sin semitransparencias, manga en el canto comprobada). `tests/acceso.gd` (67): la mano llega al canto en cada momento de la llave, el candado, la clave, el PIN y la rueda; la llave gira; el brazo de regar en el canto y el agua dentro de la maceta.
  - **Todas las manos, por el canto** (0.55, lo pidió el usuario: «cumple todo lo pendiente»): 14 manos del generador de sprites (`gm-*`, con la misma manga granate que la llave; la del cliente, espejada y de azul, `-i`) en tratar (el pulverizador), abonar (la botella, el chorro del tapón a la tierra), plantar y sembrar (la semilla entre los dedos y la mano que aprieta la tierra), esquejar, cosechar y manicurar (las tijeras abiertas y cerradas), polinizar (el pincel), fumar (el porro, la pipa y el vaporizador; el bong sigue en la mesa), vender (la mano del cliente por la izquierda con el billete, la tuya con la bolsita; se cambian) y pagar (tu mano deja los billetes uno a uno y empuja el montón). `_gsm` alarga la manga hasta el canto del plano: nunca flota. Fuera la regadera a mano vieja (`gs-regadera-0/1`).
  - **El porro, con o sin tabaco** (lo pidió el usuario: «si es con o sin tabaco se tiene que diferenciar»): con tabaco, la punta retorcida con hebras marrones y el humo gris, y «El tabaco rasca la garganta y tapa el sabor»; solo hierba, hebras verdes, el humo blanco y «Solo hierba: sabe a la variedad y sube más» (`gesto("fumar", {"m", "tab"})`, `_gesto_fumar(…, tab)`).
  - `tests/acceso.gd` (85): cada mano nueva llega a su canto (la del cliente, al izquierdo), las dos variantes del porro se distinguen y la regadera vieja ya no sale.
  - **El mechero, en la otra mano** (lo pendiente de la 0.55): la mano izquierda del generador de sprites (`gm-mech0-ab`, `gm-mech1-ab`: la misma, encendida y sin la llama; `-ab`, la manga en el canto de abajo) sube con el mechero, enciende el porro, la pipa o el bong por la punta y baja; fuera el mechero suelto (`gs-mechero-0/1`).
  - **En primera persona** (lo pidió el usuario: «molaría que la vista sea POV»): las manos de los gestos rehechas en el generador de sprites desde tus ojos, con la de `pv-vacia-0` de referencia: tu antebrazo entra en diagonal desde la esquina de abajo a la derecha con la herramienta arriba a la izquierda (la regadera, `gm-regar`, en vez de la de perfil; el pulverizador, la botella de abono, las tijeras abiertas y cerradas —editadas sobre las mismas—, la semilla y la mano vacía, el porro, la pipa, el vaporizador, el billete, la bolsita y el pincel); la del mechero, en espejo desde abajo a la izquierda; la del cliente, enfrente, girada media vuelta desde arriba a la izquierda. `_gsm` alarga la manga con su inclinación (`_gs_manga`: la fila donde ya es entera, su tramo y lo que se corre por fila) hasta el canto. `tests/acceso.gd` (89) con `mano_canto` `pov`/`pov-ab`/`pov-i` y sin la regadera de perfil.
  - **Pagar, del fajo al montón:** tu mano va vacía al fajo, coge un billete y lo deja en el montón, cinco veces, y al final lo empuja.
  - `tests/acceso.gd` (89): el mechero en la mano desde el canto de abajo, encendido a mitad, y la mano de pagar en el fajo, vacía y con el billete.
- **Los retratos, el muñeco del mapa en grande** (lo pidió el usuario: «los sprites de las personas cuando hablan tienen que ser los del personaje que se ve en el mapa, pero más desarrollados, más grandes»): un busto de 64 × 64 por cada muñeco del atlas (los 27 grupos de las claves `look:`), sacado con el generador de sprites del sprite de frente (`create_portrait_character`, de personaje a retrato, 24 colores); Revisados uno a uno contra su sprite (lo pidió el usuario: «algunos son de un género en el juego y de otro en el retrato, y la ropa varía; lo más idénticos posible»): Kiko y Unai repetidos con otra semilla, y la ropa, el género o la edad corregidos con `edit_image_pro_flash` con el sprite de referencia en Iñaki (camiseta de rayas), el cliente 2 (chaleco), Delroy (camisa crema), Baltasar (traje morado), Josune (chaleco y camisa blanca), el cliente 3 (camisa hawaiana), el protagonista (la gorra hacia delante), la clienta 4 (de chica), Kiko (de hombre, con barba de días) y Miren (mayor). Originales en `tools/sprites/retratos/`, juntos en `godot/arte/retratos.png` + `retratos.json` con `python3 -I tools/retratos.py` (quita la línea clara que deja el generador de sprites abajo en alguno).
  - `retrato.gd`: `grupo(look, mujer)` = el grupo del mapa (`Atlas.grupo_look`; los de la calle, por su hash) y, si el cliente no es de su sexo, uno que sí; `busto(g, boca)` con el vaivén de 1 px al hablar en lugar de la boca dibujada. Sin busto, el dibujado de antes.
  - `retrato_de` (`mundo.gd`) da el mismo muñeco que se ve en el mapa cuando el nombre lo cambia: `GENERO.look` (Bixente y los presidentes, como `mk_ent`), la protagonista (`player-f`) y los rivales (`look_rival`).
  - `ui.gd`: el busto a 1:1 (64 u), de pie sobre el canto de abajo de la caja y asomando por encima, con el texto y el nombre a su derecha (`retrato_w`).
  - Prueba `tests/retratos.gd` (gráfica, en la batería).
- **Los retratos con estados** (lo pidió el usuario: «tiene que tener diferentes estados, hablando y demás»; con `Datos.CAL`): 204 estados del generador de sprites (inpaint de Pro Flash sobre cada busto, solo la boca, los ojos o las cejas; lo de fuera, intacto) en `tools/sprites/retratos/estados/<grupo>-<estado>.png`: `n1` hablando, `p` parpadeo, `a0`/`e0`/`d0` contento, enfadado y dudando, y `a1`/`e1`/`d1` lo mismo hablando. Los tres ladrones, tapados, solo ojos y cejas (al hablar, su gesto con el vaivén).
  - `tools/retratos.py` los pone debajo de los bustos, una fila por grupo, en `"estados"` de `retratos.json` (seis bajados a 32 colores).
  - `retrato.gd`: `estado(g, expr, boca, ojos)` y `textura(…, ojos)`; el gesto sale de `expresion` (lo que dice) y la boca se abre y cierra al ritmo del texto con el gesto puesto; parpadeo solo tranquilo y callado. Sin CAL, el busto de siempre con el vaivén.
  - `ui.gd`: `retrato_e`/`retrato_hab`/`retrato_ojo` y `_parpadeo` en `_process_ui`: 130 ms cada 3,6 s en tiempo real (no toca el reloj del juego ni el oráculo).
  - `tests/retratos.gd` (400): los estados de los 27, la celda de cada gesto con y sin boca, el parpadeo en la caja (y no escribiendo), los tapados y sin CAL.

- **La planta dentro de la maceta en los gestos** (lo pidió el usuario: «el sprite de la planta se queda detrás del de la maceta… partir la maceta en dos, la trasera y delantera»): la maceta se pinta en dos mitades recortadas (`_gs_mac`, `GS_MAC_CORTE` = 8: el canto de atrás y la tierra, filas 0-7, detrás; el canto de delante y el cuerpo, delante) con la planta, el brote o la semilla entre las dos, en regar, tratar, abonar, plantar, sembrar, esqueje, cosechar y polinizar. `tests/acceso.gd` (97): en los ocho, lo de dentro va entre las dos mitades y las mitades se tocan sin pisarse.
- **Cada abono en su fase** (lo pidió el usuario: «en crecimiento no debe estar permitido echar abono de floración, y lo mismo en floración; mecánicas algo más simples»; con `Datos.CAL`): en crecimiento (hasta el 65 %) solo el de CRECIMIENTO y en floración solo el de FLORACIÓN; ABONAR sale si falta el de su fase y, sin él, lo dice y no echa el otro (antes, en crecimiento ya abonada o sin el de crecimiento, echaba el de floración). Sin CAL, como antes. Prueba nueva `tests/abono_fase.gd` (17; 4 fallos con el código de antes).

- **Los brazos en perspectiva** (lo pidió el usuario: «más cortos y anchos hacia abajo»): la manga de tu mano se alarga en una imagen que se ensancha 0,7 px por fila hacia el canto de abajo, como un antebrazo visto desde los ojos (`_gs_brazo`, `GS_BRAZO`, con caché por mano y largo), y las manos van más bajas en regar, tratar, abonar y polinizar para que el brazo sea más corto; la del cliente (`-i`), como antes. `tests/acceso.gd` (97): la manga llega al canto también como imagen.

- **El brazo se desvanece** (lo pidió el usuario: «que se desvanezca por la parte del brazo… las mismas proporciones de mano y brazo en cada sprite» y «acortar el brazo de manera redonda al final y desvanecerlo así»): en todas las manos el brazo sale del corte de la manga hacia su hombro, fuera del panel (`_gs_hombro`: el tuyo abajo a la derecha, el del mechero abajo a la izquierda, el del cliente arriba a la izquierda), mide lo mismo por su eje (`GS_BRAZO_L` = 22 px), se ensancha `GS_BRAZO` = 0,4 px por px (el del cliente, no) con el contorno a los lados y acaba en punta redonda; los últimos `GS_BRAZO_FUNDE` = 6 px se deshacen en tres bandas de tramado de Bayer (3/4, 1/2, 1/4) que siguen la curva, sin contorno en el tramado ni semitransparencias. `tests/acceso.gd` (97, `brazo_fundido`): cada brazo con su largo, entero junto a la manga y con menos de un tercio en la punta.

- La bodega del barco (lo pidió el usuario: «que tú metas esos 10, puedas salir del menú y volver a meter más»; solo Godot, con `Datos.CAL`): lo que cargas desde el noray pasa a la bodega de ese barco (`S.mar.bod[barco]`) y se queda a bordo hasta zarpar, así que se carga en varias vueltas aunque la mochila no dé para todo; DESCARGAR saca a la mochila lo que quepa y DEJARLO CARGADO sale del menú sin perder nada (`bodega`, `bodega_g` en `eventos.gd`); prueba `tests/bodega.gd` (12).

- **Los brazos de los gestos, en cilindro** (lo pidió el usuario: «desde la manga… tiene que tirar la línea negra hasta el final» y «que sea como un cilindro… completarlo con un giro circular… que no tenga esos picos en la manga»): la manga del generador de sprites se quita desde el puño (la tela por su tono, con sus luces y sombras, y la raya negra que la rodeaba, sin tocar la del puño ni la de la mano) y en su sitio va un cilindro recto de través a la raya dorada del puño y de su ancho (se ajusta al puño, no a la manga recortada; si no, en el billete, la semilla y el polen salía torcido y con hueco), con el sombreado de su corte de lado a lado, sin restos de la manga vieja ni por detrás del puño, la raya negra por los dos lados y la punta en media luna, `GS_CIL_L` = 30 px desde el centro del puño en todas las manos; sin tramado ni semitransparencias (`_gs_cilindro`, `_gs_negro`; el degradado de la punta, `gs_funde` en px con el tramado de Bayer `GS_BAYER`, a 0 hasta que el usuario elija con o sin; sustituye a `_gs_brazo`, `_gs_hombro` y `_gs_contorno`). Prueba `brazo_cilindro` en `tests/acceso.gd` (sin picos de la tela fuera del cilindro, raya negra y luego vacío por cada lado y por la punta): 11 fallos antes, 0 después.
- **El porro, verde o marrón y verde** (lo pidió el usuario: «el peta sin tabaco va a ser verde. En el peta con tabaco se verán que es marrón y verde detrás del papel»): el papel de `gm-porro` se tiñe por motas al pintarlo (`_gsm(…, relleno)` → `_gs_relleno`, `GS_HIERBA` / `GS_TABACO`, caché por nombre y relleno). **El pulgar en el mechero encendido** (lo pidió el usuario: «a la hora de encender el mechero, desaparece el dedo gordo»): `gm-mech1-ab` lleva la yema con la uña sobre la rueda y la llama dos píxeles a la derecha (`pulgar`, `PULGAR` en `tools/sprites/sprgen_gestos.py`). Pruebas en `tests/acceso.gd`: 2 fallos antes, 0 después.
- **Cada cerradura, su llave** (lo pidió el usuario: «lo haría más personalizado para abrir una cerradura u otra, y el tipo de llave también que concuerde con la cerradura»): `CERRADURA` en `eventos.gd` (portal, local, club, franco, nave y setas, con sus vueltas) y `cerradura(V)`; cada puerta se dibuja a su manera (`_puerta_llave`: el portal de madera con el bombín redondo de latón, el local de aluminio y cristal con el cilindro europeo, el club lacado en negro con roseta y tirador, el piso franco blindado con escudo y llave de gorjas) y el candado grande de acero de la nave o el pequeño de latón del bajo; la llave de cada una sale de la del generador de sprites (`llave_tipo` en `sprgen_gestos.py`: cabeza por metal, paletón de serreta, de puntos, de gorjas o de candado; `acc-llave-<cerradura>-0/1` y `-v0/v1`) y gira las vueltas de su cerradura (`ACC_VUELTA` = 300 ms, un «clac» por vuelta). **El puño dorado, entero en las dos manos** (lo pidió el usuario: «el dorado de la manga desaparece en una mano como en otra»): `_gs_cilindro` elige el color del puño por el dorado (`dorado`) y solo quita lo de su tono (`de_puno`). **Créditos**: «Un juego desarrollado por WolfCade», agradecimientos a los beta testers Kerman, Ibai, Adrián y Urko (también en inglés y en la privacidad de `store/`). Pruebas en `tests/acceso.gd` (108/0; el puño, 3 fallos antes) y `tests/ciclo.gd`.
- **La muñeca, la del sprite** (lo pidió el usuario: «sigue esas dos líneas del brazo, del sprite original, y luego lo cierras; no tienes por qué abrir una nueva línea desde la muñeca»): `_gs_cilindro` ya no quita la manga del generador de sprites; la deja entera con el puño y la muñeca, busca la dirección de sus dos rayas (la que las junta en dos rectas, de grado en grado), las sigue rectas hasta `GS_CIL_L` copiando la manga hacia atrás por esa dirección y cierra con la media luna; el corte de la manga ya no se come la fila de la mano en el mechero. Prueba «la muñeca y la manga, las del sprite» en `tests/acceso.gd` (17 manos, todas fallaban antes; 109/0).

- **Las puertas, dibujadas como los gestos** (lo pidió el usuario: «los fondos del candado y de las cerraduras… se nota que no se ha creado con lo mismo»): `acc-f-<cerradura>` a mano en `gestos.py` (104 × 84, celda `acc_fondo`, con el contorno, la luz arriba a la izquierda y 3-4 tonos por material: el portal de tablas con el escudo de latón, el local de aluminio con el cristal, el club lacado con la roseta, el franco blindado, la persiana de la nave y la chapa del bajo con su pasador); el candado, con contorno. `tests/acceso.gd` 109/0.

### APK de la huerta y el combate · Godot 0.58.0 (código 78)
- Lo pidió el usuario: «Saca la APK no?». Lleva la huerta (bancales de 7 × 4 con las matas dentro, ampliable a 16 sitios, setos del generador de sprites, riego centrado, tallo en el centro), el combate en su lado (enemigo arriba a la izquierda, protagonista abajo a la derecha), el retrato del cliente y la nave cerrada hasta alquilarla. Batería entera en verde (bat17: 80 suites, 0 fallos).
- `descargas/LandraceHunters.apk` (88,6 MB, `apk-instalar.py` + `zipalign -P 16` + `apksigner`, la misma firma y el mismo paquete que la 0.57.1); AAB firmado de 81,8 MB, targetSdk 36, 16 KB en las 4 `.so`.

### APK del teclado y el ratón · Godot 0.57.1 (código 77)
- Lo pidió el usuario: «pásame también el APK con esto». En el móvil no cambia nada (la cruceta y A/B, como siempre); con un ratón o un teclado conectados, el clic izquierdo es A, el derecho B y W A S D las flechas. Batería entera en verde (67) y las de pantalla y mandos repetidas con el cambio.
- `descargas/LandraceHunters.apk` (88 MB, `apk-instalar.py` + `zipalign -P 16` + `apksigner`, la misma firma y el mismo paquete que la 0.57.0); AAB firmado de 81 MB, targetSdk 36, 16 KB en las 4 `.so`.

### El retrato del cliente y la nave cerrada hasta alquilarla (lo pidió el usuario), con `Datos.CAL`
- **El retrato, el del cliente con el que hablas** (lo vio el usuario: «los sprites al hablar portrait que sean los del personaje que interactúas»): la etiqueta del cliente (TURISTA, PIJO, CURRANTE…, de `CTYPES` y de `GENERO.ctM`) coincidía con el nombre del NPC turista y salía su cara de sombrero. Ahora `retrato_de` da el muñeco de `habla_look` cuando la etiqueta es de un cliente (`etiquetas_ct` en `mundo.gd`). Prueba en `tests/retratos.gd` (§3c).
- **La nave, cerrada hasta alquilarla** (lo pidió el usuario: «no se debería poder abrir la puerta, como en los locales que no están alquilados»): la persiana de la nave y la puerta de los locales sin alquilar se pintan cerradas aunque estés delante (`puerta_cerrada`, `gate_cerrado` en `venta.gd`, usado en `_arte_edificios` de `pinta.gd`).
- **Ver la nave por reformar** (lo pidió el usuario: «cuando lo vayas a alquilar, entres al local y por reformar»): Arrieta da a elegir ALQUILARLA, VERLA POR DENTRO o NO; por dentro, la nave vacía con cajas, sacos, bidones, neumáticos y la garrafa del último inquilino (`MAPS["nave-r"]`, `NAVE_RUINA`, `mapa_nave_r` en `mundo.gd`), cada trasto con su frase, y al salir te vuelve a hacer la oferta (`S.flags.naveVer`, `nave_vista`). Prueba nueva `tests/nave_puerta.gd` (28).

- **El foco, por el temporizador** (lo pidió el usuario: «cuando esté en 12 h y esté a oscuras se tiene que ver a oscuras»): con plantas vivas, el foco se enciende a las 6:00 y se apaga a las 24:00 en 18/6 y a las 18:00 en 12/12; en automático, 18/6 hasta que una planta florece y 12/12 desde entonces (`Cultivo.foco_on`, `horas_luz`, `LUZ_DESDE`). En sus horas de noche, la vista C sin haz y a oscuras (`NOCHE_C` en `vista.gd`, `oscuro` en el shader), la campana apagada, el piloto del temporizador apagado y, en el piso, sin la mancha de luz delante de la carpa. De día, igual que antes. Sin CAL, como el HTML. Prueba nueva `tests/luz_carpa.gd` (25, gráfica).

- **El colocón en la pantalla** (lo pidió el usuario: «dependiendo del porcentaje de colocón… que la vista de la pantalla se hace más pequeña, con la forma ovalada de un ojo, y que se ve humo también cuando fumas. Difuminado»): de `FISIO.efecto` (20) para arriba, la pantalla se cierra en forma de ojo con el borde difuminado, más cuanto más colocado (`ojo_k` en `juego.gd`), con lo de dentro un poco borroso y rojizo; al fumar o catar, humo blanco difuminado que sube y se va en 7 s (`humo_k`, `HUMO_MS`, `humo_ms` desde `colocar`). En `vision.gdshader`, junto a la borrachera; en el mapa y en la carpa, no en los combates ni en los menús. Prueba nueva `tests/colocon.gd` (16; con pantalla y `--pintar`, las capturas).
- **El colocón en pixel art** (lo pidió el usuario: «los efectos y los sprites tienen que ser del mismo estilo que el juego»): `vision.gdshader` calcula todo por píxel del juego (la rejilla de la pantalla baja, no la del móvil), el borde del ojo en escalones con tramado ordenado Bayer 4 × 4 y un canto rojizo, y el humo en tres tonos de la paleta con tramado, sin degradados ni desenfoque; la borrachera, con desplazamientos enteros. `tests/colocon.gd` (22): cada píxel del juego de un solo color y ≤ 40 colores (con el filtro de antes, 6 fallos).
- **La CannaDex única** (lo pidió el usuario: «juntarlo todo… que en CannaDex salga la misma información… catalogarlo por zonas o por los cruces»): con `Datos.CAL`, START → CANNADEX (y CannaDex en el ordenador) junta la Genoteca, el diario de la tía Maite y las familias: POR FAMILIAS, POR GENERACIÓN (landraces, 1.ª a 4.ª, autoflorecientes y otras), TODAS, TUS CRUCES y LA ÚLTIMA PÁGINA; cada variedad con su ficha, la nota de la tía, la receta o dónde están sus semillas, la familia (cosechada o no) y la cata; Ver la hoja / Lo que entra / Leerlo todo (`cannadex`, `dex_*` en `menus.gd`). Sin CAL, la Genoteca de antes. Prueba nueva `tests/cannadex.gd` (30); `ciclo.gd` al día.
- **Los caminos en el mapa del móvil** (lo pidió el usuario: «en el mapa se deberían de ver los caminos que conectan los pueblos»): con `Datos.CAL`, el croquis dibuja las carreteras en curva entre los pueblos (borde, línea clara y puente sobre el mar) y la pista a Errotabarri, con los minutos del autobús en medio (`CAMINOS`, `camino_pts`, `_camino` en `croquis.gd`); sin las rayas de antes. `tests/calendario.gd` (42): los caminos se recorren y llegan a cada pueblo.
- **Los caminos del mapa, los del juego** (lo pidió el usuario: «hay mapas que conectan ciertos pueblos, eso se tiene que ver reflejado en el mapa»): fuera los caminos inventados (Puerto Viejo – Valdehierro, Valdehierro – Mendialde, Ibarbide – Errotabarri); quedan las carreteras de las líneas del autobús desde Ribera Verde con sus minutos, la carretera comarcal entre Mendialde y Errotabarri (el mapa `comarcal`, que se anda) en su color, con su nombre y el caserío abandonado a un lado, en gris hasta `CAMPO.ch`, y la autopista a Hiriburu por el borde cuando se abre la ciudad (`imagen(D, ch, metro)`, `camino_ok`, `refugio_p`, `AUTOPISTA`). `tests/calendario.gd` (56).
- **La red de carreteras que se andan** (lo pidió el usuario: «no hay más caminos entre los demás pueblos? Habría que crearlos»; eligió la red completa): con `Datos.CAL`, siete carreteras nuevas de 40 × 14 con su paisaje (`MAPS["carr-<k>"]`: la de la costa Puerto Viejo – Ribera Verde, la del valle a Valdehierro, la del monte a Mendialde, la general a Ibarbide con aceras y farolas, la del molino a Errotabarri, la pista de los acantilados Valdehierro – Puerto Viejo y la de la ribera Ibarbide – Errotabarri con el río y su puente), que se abren en el borde de cada pueblo desde el capítulo del pueblo más tardío (`CARRETERAS`: rutas, puertas y casillas que se abren; `montar_carreteras` en `campo.gd` pone las salidas y abre el borde, y lo deja como estaba al cerrarse o sin CAL). Las escribe `tools/carreteras.py` (se puede repetir). El croquis dibuja cada una sobre su mapa real (`CAMINOS` con el mapa, `camino_ok` por `CARRETERAS.rutas`). `tests/carreteras.gd` (176): cerradas al principio, se anda pueblo → carretera → otro pueblo con los mandos y sin CAL no hay ninguna; `tests/calendario.gd` (56): cada camino del croquis es un mapa de verdad.
- **Las carreteras en curva** (lo pidió el usuario: «molaría que los caminos no siempre sean rectos»; después, «más tramos rectos» y «un poco mal los sprites, hazlo mejor»): con `Datos.CAL`, la calzada de seis de las siete carreteras sube o baja una fila dos veces por el paisaje, con tramos rectos de 8 a 14 casillas (`CURVAS` en `tools/carreteras.py`; la general a Ibarbide, recta con sus aceras); cada giro es una pieza de 4 × 3 casillas `cv<R|O|P>-<d>-<c><r>` (asfalto, asfalto roto o pista) que `_curva` en `pinta.gd` dibuja columna a columna de 1 px con la calzada recta corrida por una S suave de escalones limpios (de largos a cortos y de cortos a largos, 7-5-4-3…: `_cv_tabla`, `_cv_o`), sobre hierba, con el canto de la hierba en el asfalto y la orilla de hierba de la recta en la pista (`tierra-03`/`tierra-12`). El atrezo, con sentido: las vallas de los prados y la barandilla del acantilado seguidas y paralelas a la calzada (`VALLAS`), las farolas de la general en la acera de arriba, como en el pueblo, y los bancos de la ribera mirando al río; suelto, solo árboles, matas, frutales y setos, nunca pegados a la calzada (fuera las vallas sueltas, las cajas y las farolas en mitad del prado). Puerto Viejo abre también (38, 13), que tapaba la salida a la pista de los acantilados antes del capítulo 8 (`abre` lleva la salida que lo abre). `tests/carreteras.gd` (357): las curvas se pisan, ninguna carretera es recta (salvo la general), cada curva de 4 casillas, tramos rectos largos, la S con los escalones limpios y sin vallas sueltas ni estorbos pegados a la calzada.
- **La playa, los biomas y al volante por las carreteras** (lo pidió el usuario: «la playa molaría que no sea todo el rato recta, que haya alguna zona más entrada de la arena… más al interior será más verde todo», «diferentes biomas… zona playa, o zona más de monte, o zona más de llano, zona más de tierra, pero poco más» y «por esos caminos sí que se puede utilizar tanto el coche como la moto, como el otro coche, como el superdeportivo, lo que sea»): con `Datos.CAL`, cada carretera con su bioma (`BIOMA` en `tools/carreteras.py`, `CARRETERAS.rutas[*].bioma`: playa en la costa y los acantilados, monte, llano en el valle, la ribera y la general, y tierra en el molino). La playa, una casilla nueva `arena` (`PLAYA` por tramos de columnas: el mar entra más o menos y la arena es más o menos ancha, nunca pegada a la calzada) pintada por código (`playa_img`, `_playa`, `_playa_agua` en `pinta.gd`): la orilla por la media del agua en `PLAYA_R` px alrededor de cada píxel, con las esquinas redondas y ondulada, la espuma, la arena mojada, el grano, alguna concha, matas de duna junto a la hierba y la ola que se mueve en cuatro fases; los acantilados con dos calas de arena y la barandilla partida; hacia el interior, lo verde (`SUELTO`: hierba alta y flores bajo la calzada de la costa, el bosque encima de la del monte, prados con flores en el llano). La tierra, bancales de tierra arada por encima de la calzada del molino (`BANCALES`, casilla `surco`, `surco_img`). Al volante: desde el garaje o el aparcamiento, «Por la carretera a…» de las carreteras abiertas de ese pueblo (`carreteras_de`, `al_volante`, `tramo_carretera`: la gasolina y los km de `CONCE.km` entre los dos, 8 como poco); en la carretera vas en el coche, la moto o el superdeportivo (`S.volante`, `vehiculo()`), solo por la calzada (`fuera_calzada`), y al salir por un extremo se queda aparcado en ese pueblo (en Ribera Verde, en el garaje) con el taller y el control de tráfico (`volante_llega`, `volante_fin` desde `warp`); la bici y el patinete, también por las carreteras y por donde quieras. `tests/carreteras.gd` (386): los biomas, la arena lejos de la calzada, el agua con su playa debajo y sin salientes, las calas, los bancales de 2 × 2, el bosque y los prados, y la orilla (agua, espuma, mojada y seca, no recta, la ola); `tests/volante.gd` (31): cerradas, la gasolina y los km, el coche en la calzada, aparcado al llegar, de pueblo a pueblo, al garaje, la moto y el superdeportivo, sin gasolina, la bici y sin CAL.
- **Ningún árbol encima de un edificio** (lo preguntó el usuario: «los árboles no pueden estar encima de los edificios, ¿no?»): con `Datos.CAL`, al entrar en un mapa (`arboles_fuera` en `mundo.gd`, desde `enter_map`), los árboles, manzanos y matas del monte cuya copa pisaba un edificio se pintan antes que los edificios si su pie queda detrás o al lado (`m.tras`, que `pinta.gd` dibuja antes de las fachadas) y se quitan si están delante y taparían la fachada (`_arb0`; vuelven sin CAL). Se mira píxel a píxel, con el desfase y el espejo de cada árbol. `tests/arboles_edificios.gd` (23): en todos los mapas con edificios, ningún píxel de un árbol encima de uno (con los mapas de antes había más de cien), los de detrás detrás, los quitados (pocos), la esquina de Astilleros y el Ensanche, y sin CAL como estaban.
- **La huerta abandonada de la tía** (lo pidió el usuario: «la posibilidad de encontrar la huerta abandonada de al lado de casa, en el pueblo, para poder cultivar ahí en exterior»): con `Datos.CAL`, detrás del garaje del barrio, la cancilla comida por las zarzas (A en (9, 1) o (10, 1): «Abrirte paso»; el cartel del barrio da la pista) abre la senda a la huerta (`HUERTA`, `S.huerta`, `montar_huerta`, `mapa_huerta` en `campo.gd`: 30 × 12 con el monte alrededor, el seto, el camino de tierra, cuatro bancales de hierba alta y zarzas, el bidón, el cubo, la caja, los sacos y un manzano). Desbrozar los bancales lleva 4 horas y deja 8 sitios para plantar al aire libre, con las mismas semillas y esquejes que en casa (`pot_action`, `plantar`, `harvest` y `sacar_esqueje` de `granja.gd` aceptan la huerta). Fuera manda el calendario: crece en vegetativo hasta primeros de agosto (`veg`: del 20 de abril al 5 de agosto) y florece después; lo que crezca antes de florecer da más (hasta `HUERTA.g` = 250 g, tope 500), el sol del mes (`Cultivo.f_clima` con el tiempo del día), el agua se va por mes y la lluvia riega; el bidón riega todas a la vez. La helada (−25) y la nieve (−50) hacen daño de noche, y con lluvia en flor puede salir la botritis; las secas se pintan en pardo (`hs<v>-<fase>`, `_seca` en `pinta.gd`), con las plantas de `huerto-pl` por su % índica y su fase. `tests/huerta.gd` (118): sin CAL el pueblo igual, la pista, abrirse paso, la puerta, el mapa, que se llega a todo, desbrozar, plantar, crecer, la temporada (plantada en abril da más que en julio y más que una maceta de 7 L), la lluvia, regar, cosechar, helada, nieve, la seca, guardar y cargar, y sin CAL otra vez.
- **Las mejoras de la huerta** (lo pidió el usuario: «opción a comprar mejoras como tanques de agua de 1 m3 o tanques azules de 100 L dependiendo, también sistema de riego… herramientas para trabajar la tierra o motoazada siguiente mejora… habría que hacer los sprites y eso»): con `Datos.CAL`, desbrozada la huerta, la tienda online trae «La huerta: depósitos, riego y herramientas» (`HUERTA_MEJ` en `campo.gd`, `huerta_tienda`), con tarjeta y para el día siguiente (`S.huerta.ped`, `llega_huerta` en `new_day`): bidones azules de 100 L (35 €, hasta 3, junto a la cancilla), depósitos IBC de 1 m³ en su jaula (95 €, hasta 2, el nivel por cuartos, `ibcD-0..4`), el goteo con bomba solar (150 €, pide algún depósito: tuberías del depósito al camino y un ramal con gotero por fila de sitios, `_manguera_huerta` en `pinta.gd`), las herramientas (60 €, azada, pala y rastrillo: cavar cada sitio vacío, 45 min, +15 %) y la motoazada (490 €, pide las herramientas: labrar los vacíos en 40 min, +30 %; `S.huerta.t`, `huerta_f`). Los depósitos se llenan con A (`S.huerta.agua`, 15 L/min) y el goteo riega solo cada planta por debajo del 50 % con lo que pide su tamaño (3–20 L, `huerta_gotea`), no cuando llueve; un día de julio con ocho plantas grandes gasta unos 76 L. La tierra cavada se ve oscura y esponjada (`surcoV`) y cosechar la deja sin labrar. Sprites a mano (`tools/sprites/a-mano/huerta_mej.py`, asset `huerta-mej`: `bidonA`, `ibcD-*`, `herrH`, `motoA`, `bombaS`). Prueba `tests/huerta_mej.gd` (106 comprobaciones; falla con el código de antes).
- **Las plantas de la huerta, en el suelo y al sol** (lo pidió el usuario: «El cultivo tiene que ser igual que en la nave digamos, pero solo que no hay focos, está únicamente la luz del sol. No van por macetas sino que se plantan en el suelo pero se hacen más grandes cada planta y la distancia de una a otra es de una baldosa, en los bancales que has hecho en el mapa, bien centradas. Los tubos no están muy centrados que digamos no? Ajustalos bien a los bancales»): con `Datos.CAL`, cada sitio de la huerta es un bloque de 2 × 2 casillas dentro de su bancal (dos por bancal, con una baldosa libre entre las dos y centrados; `huerta_bloque`, `huerta_idx` en `campo.gd`): la planta, en la tierra y sin maceta, con el pie en el centro del bloque y las cuatro casillas sólidas (`hgx`), y A en cualquiera de ellas la cuida. Las plantas, a mano como las de las mesas de la nave pero más grandes (48 × 56, de 32 a 40 px de ancho en flor; índica, híbrida y sativa en cinco fases, `hg-<porte>-<fase>` y la seca `hgs-`; `tools/sprites/a-mano/huerta_pl.py`, asset `huerta-pl`), con los colores de su variedad (`_tinte_planta` en `pinta.gd`, el mismo que las mesas). Los tubos del goteo, centrados (`tubos_huerta` en `pinta.gd`): la general por la mitad de la fila de arriba, el tronco por el centro del camino y un ramal por la línea del medio de cada bancal, con 10 px de margen igual a los dos lados y un gotero en el centro de cada bloque. La motoazada, a (21, 4) para no cerrar el paso a la caja. El plano de cerca en la huerta (`gesto_sol`): el cielo, el monte y el seto al sol (`gs-f-huerta`) y el alcorque en la tierra en lugar de la maceta (`gs-tierra`, `gs-tierra-m` regado; `gestos.py`). Prueba `tests/huerta_sitios.gd` (242 comprobaciones; no carga con el código de antes); `tests/huerta.gd` y `tests/huerta_mej.gd`, al día.
- **El seto de la huerta, del generador de sprites** (lo pidió el usuario: «Los setos también habría que ajustarlos incluso hacer los sprites con el generador también»): con `Datos.CAL`, el seto que cierra la huerta va por piezas sacadas de una imagen del generador de sprites (`tools/sprites/sprgen_setos.py`, asset `seto-huerta`): los tramos de los lados con su remate arriba (`setoV0`, `setoV`, `setoV2` y los de la derecha `…d`), las dos esquinas (`setoL`, `setoR`) y el tramo de abajo con sus remates junto al camino (`setoH`, `setoH2`, `setoHd`, `setoHi`), con dos variantes alternas para que no se vea la repetición; una casilla de hierba a cada lado, que el monte no lo tape (`mapa_huerta` en `campo.gd`). `tests/huerta.gd`: las piezas en su sitio y en el atlas.
- **El riego y las plantas, en medio del bancal** (lo pidió el usuario: «los riegos deben de ir bien centrados en el bancal y en la planta, las plantas deben estar también en medio de los bancales»): con `Datos.CAL`, la tierra arada lleva su canto por los cuatro lados, también junto al camino de tierra (`_mascara` en `pinta.gd`: para `surco`/`surcoV`, todo lo que no es bancal cuenta como borde), así que el ramal del goteo y el gotero quedan en el centro del bancal que se ve; la mata de cada planta, centrada en su pie (`huerta_pl.py`, la celda `planta_huerta` pasa a 48 × 64) y el plano de cerca, en el pie (`huerta_hu`). `tests/huerta_sitios.gd`: la mata en medio de su bancal (±2,5 px) y el canto junto al camino.
- **Los brazos al ordenador** (lo pidió el usuario: «como coloca los brazos cuando usa el ordenador Gaming o el de la tía» y «Has primero el Sprite del jugador con los brazos puestos y después lo sientas en la silla, pidiendo su Sprite por detrás»): sentado delante del ordenador de la tía o del gaming, el protagonista (chico o chica) usa el fotograma `teclea` del generador de sprites, de espaldas con los codos abiertos y los antebrazos hacia el teclado (`tools/sprites/sprgen_teclea.py`, que lo pasa a los colores del base para que la ropa lo vista), en vez de los brazos pintados a mano (fuera `SENT_MESA` por filas y `brazos_mesa`; `frame_sentado` en `pinta.gd`). `tests/escala.gd`: el fotograma con los brazos puestos, más ancho que el base, con los colores de la ropa, y sin mesa el base.
- **Los combates, más realistas** (lo pidió el usuario: «Habría que mejorar los sprites de los combates, que realmente sean más realistas»): con `Datos.CAL`, cada luchador sale del generador de sprites a unas 6 cabezas de alto (`create_image_pro` con la pose y el estilo → `create_character` v3 → `animate_character` v3), con las mismas animaciones, direcciones y fotogramas que el de siempre: el protagonista y la protagonista de espaldas (idle, golpe, patada, spray, comer, herido, desmayo), los tres ladrones y Darko (idle, ataque, herido, huir) y el agente (idle, alto, multa, soborno, perseguir). `tools/sprites/sprgen_combate.py` los pasa a la paleta (el protagonista, a los 15 colores del `player-combate` para que ROPA los vista, con el pelo y las suelas por material; los demás, a 15 por grupo: 10 por MEDIANCUT y 5 más, uno a uno, los que más error quitan, para que no se pierdan el blanco de las zapatillas ni la camisa del agente), quita los sueltos y los encaja en la celda de 64 × 64 con los pies en la fila 62, en grupos aparte `<grupo>-combate-r` (sin `cubre`); `grupo_combate` (`policia.gd`) los elige con CAL y sin CAL deja los de siempre (el oráculo). Prueba nueva `tests/combate_r.gd`.
- **El combate en su lado** (lo pidió el usuario: «si te atacan desde la derecha, el sprite te tendría que defender a la izquierda y los personajes deberían estar colocados en la pantalla de combate correcta y lógicamente» y «el combate está al revés, a la izquierda arriba el enemigo, a la derecha abajo el personaje»): con `Datos.CAL`, la escena en espejo (`lado_x` en `policia.gd`: el enemigo con los pies en x 62, arriba, y el protagonista de espaldas en x 176, abajo), con el fondo y sus plataformas en espejo (`_espejo_img`, los cortes de los lados cambiados); cada golpe, hacia el rival: el del protagonista hacia la izquierda y el del enemigo hacia la derecha (las animaciones del generador de sprites que salieron hacia el otro lado van en espejo, `COMB_ESPEJO`/`comb_espejo`; la caída no, que cae lejos del enemigo), los efectos donde cae el golpe y el espray desde la derecha (`vfx_combate` con `esp`), y al huir el enemigo corre hacia la izquierda. Las dos cajas de vida, una encima de otra, arriba a la derecha, a la izquierda de SONIDO, START, MÓVIL, A y B si les caen encima (`be_r` en `ui.gd`). Sin CAL, como siempre (el oráculo). Prueba nueva `tests/combate_lado.gd` (78; falla con el código de antes); `tests/capturas_ui.gd` mide que las cajas no tapan a ninguno de los dos y ya no pinta la escena con el ancho del oráculo (salía a la izquierda).
- **La huerta, ampliable al doble** (lo pidió el usuario: «molaría que fuese ampliable en espacio la huerta, para poder plantar por lo menos el doble de plantas»): con `Datos.CAL`, la tienda online de la huerta trae «Ampliar la huerta» (1.200 €, una vez, al día siguiente; `HUERTA_MEJ.amp`): una cuadrilla desbroza el monte de abajo, baja el seto 6 filas y hace cuatro bancales más, de 8 a 16 sitios (`huerta_def` y `huerta_amp` en `campo.gd`: el mapa, los sitios, los bancales, el seto, la salida y el atrezo de abajo salen de ahí; `S.huerta.p` y `t` crecen a 16 conservando lo plantado y lo cavado). El goteo llega a los bancales nuevos (`tubos_huerta` con `huerta_def`) y la cancilla del pueblo lleva a la llegada de abajo. Prueba nueva `tests/huerta_amp.gd` (496; falla con el código de antes): sin obra, la de siempre; la tienda, pagar y llegar; el doble de sitios en su bancal, simétricos, con su baldosa libre, sin solapes y que se llega a todos andando; una planta en un sitio nuevo; el goteo con 16 goteros; guardar y cargar; sin CAL, la huerta de siempre.
- **Las plantas, dentro del bancal** (lo dijo el usuario: «Me parece como que están fuera las plantas no?»): con `Datos.CAL`, las matas en flor (hasta 40 px de ancho y 45 de alto) se salían entre 4 y 7 px de los bancales de 5 × 2. Ahora los bancales son de 7 × 4, con una casilla de tierra alrededor de los dos bloques de 2 × 2 (`HUERTA` en `campo.gd`: el mapa de 30 × 16, el seto de (5, 1) a (24, 14), los sitios en las filas 6 y 11, la llegada en (15, 13); las herramientas a (6, 8) y la motoazada a (23, 8), fuera de los bancales; la obra, `amp.dy` 10, con sus cuatro bancales iguales). `tests/huerta_sitios.gd`: cada píxel de cada `hg-<porte>-<fase>`, en cada sitio, dentro de su bancal con 4 px de margen (8 fallos con el de antes); `huerta.gd`, `huerta_amp.gd` y `huerta_mej.gd`, al día.
- **El tallo de la huerta, en el centro** (lo vio el usuario: «el tallo de la planta no está centrado ¿no?»): el pie de cada planta caía medio píxel a la izquierda del centro del bloque de 2 × 2; `al_eje` en `huerta_pl.py` corre la mitad izquierda del sprite una columna y el pie queda justo en la raya entre las columnas 23 y 24, el centro del bloque. `tests/huerta_sitios.gd` (259), más estricta: el centro de la mata, exacto, y el tallo de la plántula en esas dos columnas (18 fallos con el atlas de antes).
- **Las plantas de la otra rama, vistas y no usadas** (el usuario las señaló en `claude/pheno-hunter-game-wzl06e`): son plantas de lado en maceta de terracota (51 × 150, unos 250 colores, 1.600–2.000 píxeles semitransparentes), no pasan el control del atlas (15 colores, sin semitransparencias) y la huerta se ve desde arriba; quedan como opción para el plano de cerca, cuantizadas.

### Teclado y ratón en el ordenador · plugin de WordPress 1.5.6
- Lo pidió el usuario: «el juego con los controles conectados al AWSD y el botón A y B, que sea el clic izquierdo y derecho». W A S D ya eran las flechas; ahora el clic izquierdo que no cae en un mando, un menú ni el diálogo es A y el derecho es B en cualquier sitio, también encima de un menú (`RATON`, `_raton` en `ui.gd`); el ratón que Godot imita con un dedo no aprieta nada. En la página del plugin, el clic derecho ya no abre el menú del navegador (`oncontextmenu` en el canvas). Prueba `tests/raton.gd` (7; 3 fallos antes).
- Desde el ordenador (lo pidió el usuario: «cuando se entra desde el ordenador a la web»): en el navegador sin pantalla táctil, la cruceta y A/B no se pintan ni ocupan sitio (`solo_raton`, `mandos_raton` en `ui.gd`; el escenario de diálogos y menús, a la escala de la pantalla); START, MÓVIL y SONIDO se quedan. En el móvil y la tableta, los mandos de siempre. `tests/raton.gd` con `RATON_PRUEBA` (12; 2 fallos antes).
- `descargas/landrace-hunters-1.5.6.zip` (28 MB, `node tools/wordpress.js`), con el Godot 0.57.0 y lo de arriba; probado en Chromium de escritorio: sin la cruceta ni A/B, el clic izquierdo pasa el aviso, S y W mueven la opción y el derecho cierra el menú.

### APK de las muñecas y las puertas · Godot 0.57.0 (código 76)
- Lo pidió el usuario: «pásame el APK cuando esté». Batería entera 66/66 en verde antes de compilar.
- `descargas/LandraceHunters.apk` (88 MB, `apk-instalar.py` + `zipalign -P 16` + `apksigner`, la misma firma y el mismo paquete que la 0.56.0); AAB firmado de 81 MB, targetSdk 36, 16 KB en las 4 `.so`.

### APK de los gestos en primera persona · Godot 0.56.0 (código 75)
- Lo pidió el usuario: «Entrega el apk», tras «Molaría que la vista sea POV». Batería entera 64/64 en verde antes de compilar.
- `descargas/LandraceHunters.apk` (87,9 MB, firma v2/v3 con la upload key, el mismo paquete `com.landracehunters.game`).

### APK de las manos por el canto y el porro con o sin tabaco · Godot 0.55.0 (código 74)
- Lo pidió el usuario: «Cumple todo lo pendiente y compila el apk para entregarlo aquí». Batería entera 64/64 en verde antes de compilar.
- `descargas/LandraceHunters.apk` (87,9 MB, firma v2/v3 con la upload key, el mismo paquete `com.landracehunters.game`).

## 1.57.2 · Godot 0.47.1 (código 66; plugin de WordPress 1.5.4)

Lo que pidió el usuario tras la 1.57.1 («Ha desaparecido la puerta del taller, y aún así está muy vacío, molaría meterle otro tipo de suelo en diferentes zonas… el atrezzo deja que desear o por lo menos como está usado» y «en la carretera de la pantalla de carga, que se vea alguna planta en vegetativo, alguna floración, dependiendo del punto del año… cómo sería el cultivo en exterior»). Solo Godot, con `Datos.CAL`.

- **La puerta del cuartucho del taller ya no desaparece**: al comprar una mejora estando dentro, `montar_locales` rehacía el local desde su copia y se llevaba la puerta (`PUERTAS_INT`); ahora vuelve a ponerla (`montar_puertas`) y el atrezo.
- **El suelo del taller por zonas** (`TALLER_SUELO`, `montar_taller` en `mundo.gd`; arte a mano en `tools/sprites/a-mano/taller.py`, `interior-taller`): el hormigón gris de los puestos del elevador y del foso (y del segundo elevador), con manchas de aceite y rodadas por el hash de casilla, la línea amarilla que los separa del paso, el sumidero de rejilla entre el elevador y el foso, la goma antifatiga delante del banco y del lavabo y el gres beige de la espera junto a la caja; el resto, la resina azul de antes.
- **El atrezo del taller, cada cosa en su sitio** (`ATREZO["loc-valde"]`, `taller-alto`, de frente a 16 px/m): el enrollador de la manguera del aire colgado sobre el elevador, el calendario de pared, el lavabo de acero con el papel y el jabón entre el banco y el compresor, la estantería de ruedas nuevas, el extintor con su placa, dos bidones de 200 L, el gato de carretilla y la grúa de motores junto a los puestos, el armario de herramientas grande, la silla de la espera y la máquina de café. Cada cosa con su texto (`ATREZO_TXT`); nada corta el paso.
- **El bancal de exterior en la calle de la carga y del título** (`HUERTO`, `fase_huerto`, `_huerto` en `escena_viaje.gd`): en la hierba de detrás, tres plantas en su bancal según la fecha del sistema y el calendario del norte, con las plantas de cada variedad que ya había (`plantas-vista`, `HUERTO_SM`; sin sprites nuevos, lo pidió el usuario): nada de noviembre a mediados de abril, plántulas hasta mediados de mayo, vegetativo hasta julio, floración en agosto y septiembre, cosecha hasta el 20 de octubre (la del medio, una fase por detrás) y después el bancal vacío.
- **La taberna de Puerto Viejo, toda en muebles a mano** (lo pidió el usuario: «los sprites… en el bar este del Puerto Viejo… no están para nada acorde con el estilo… Una silla tiene que ser de verdad un mueble… crea todo como muebles… que parezca que la haya creado la misma persona»; `tools/sprites/a-mano/taberna.py`, `taberna-alto` y `taberna-ancho`, a 16 px/m con la madera y el contorno del salón): la barra de pintxos con la vitrina (`barraTb`), el botellero (`botTb`), la cafetera de dos grupos (`cafeTb`), las barricas de pie (`barrilTb`), los taburetes (`taburTb`) y, en vez de la mesa con las sillas pegadas (`mesaT`), mesas de pino (`mesaTb`) con sus sillas sueltas, de cara (`sillaTs`) y de espaldas (`sillaTn`, la silla de la tía), en las que te sientas (`ASIENTOS`, `SENT_GEO`; el taburete con las piernas de la barra, `TABURETES`). Las mejoras, con su mesa y sus sillas, sin cortar el paso. La espera del taller (`sillaT`) también es asiento.
- **El atrezo del taller, a la escala del coche** (lo pidió el usuario: «si tú ves el coche, eso tendría que ser como referencia de dimensiones… No pueden ser unos neumáticos igual de grandes que el capó»): todo medido a 16 px/m contra la rueda del coche del elevador (63 cm, 10 px). La pila de ruedas (`neumT`, `negocios.py`), tres ruedas tumbadas de 63 × 20 cm con el hueco de la llanta arriba, y una sola pila por sitio (`montar_taller` quita la segunda, que de fondo hacía una torre); la estantería de ruedas (`rackT`), 1 × 1,8 m con cuatro ruedas de canto por balda; el bidón de 200 L, 58 × 88 cm; el extintor de 6 kg, 50 cm, a 1 m del suelo; el armario de herramientas, 68 cm × 1 m; el lavabo, 60 cm; el calendario, 40 × 60 cm; la máquina de café, 80 cm × 1,8 m; el gato, 90 cm; las sillas de la espera con el asiento a 45 cm (`SENT_GEO.sillaT`). Prueba en `tests/negocios.gd` (las medidas en el atlas).
- **Las plantas del bancal, con contorno y en el estilo de la calle** (lo pidió el usuario: «no tienen el contorno para cerrar el diseño. No son del mismo estilo que los sprites… de la carretera como la acera»): las de `plantas-vista` eran las antiguas de la vista de carpa B (pintadas, sin contorno), no las de la nave ni las de casa. Ahora, dibujadas a mano (`tools/sprites/a-mano/huerto.py`, grupo `huerto-pl`, `hp<variedad>-<fase>`) con la hoja de abanico de las plantas de casa (`prim.hoja`) y su paleta, en pequeño y con el contorno verde casi negro como el árbol y el seto: índica, sativa e híbrida en cinco fases, de la plántula de 20 cm a la madura de 1,4–1,9 m con los pistilos naranjas y las hojas de abajo amarillas. Prueba en `tests/viaje.gd` (las quince, a 16 px/m y creciendo).
- **Al sembrar, la semilla** (lo pidió el usuario: «sería mejor echar una semilla al plantar y al sembrar»): el gesto `sembrar` (`GESTOS`, `GESTO_DE`; `gs-semilla`, `gs-pinza-0/1` en `gestos.py`): los dedos bajan con la semilla, la sueltan en la tierra y la mano la tapa. Al plantar un esqueje, el gesto de antes, pero con el brote dentro de la maceta, delante del canto de atrás (antes se quedaba detrás).
- **La escalera del sótano baja hacia la derecha** (lo pidió el usuario: «girada… que el final se vea a la derecha del todo, no abajo»): el hueco del pasillo, de 2 × 2 casillas (`bajS1`..`bajS4` en `sotano.py`), con los peldaños en bandas del claro al oscuro y la barandilla delante.
- **La franja de la pantalla de carga**: el cielo (`_cielo`) solo llegaba a la fila 120 y entre el monte y la carretera quedaban 2 filas sin pintar, por las que se veía lo de detrás; ahora llega hasta abajo (también en el viaje).
- Pruebas: `tests/negocios.gd` (la puerta y el atrezo tras la mejora, el suelo por zonas, el arte y que se llegue a todo, también en la taberna), `tests/escala.gd` (85: las mesas, sillas y taburetes sueltos de la taberna, que te sientes, su arte; con `--pintar`, sentado en la taberna y en la espera), `tests/sotano.gd` (el hueco de 2 × 2), `tests/acceso.gd` (el gesto de sembrar) y `tests/viaje.gd` (106: las fases del bancal por fecha, que no vayan hacia atrás y las plantas de cada variedad; con `--pintar`, `huerto-<mes>-<día>`).

## 1.57.1 · Godot 0.47.1

Lo que pidió el usuario tras la 1.57 («que aparezcan en la pantalla de carga los sprites reales de césped, árboles, setos, también molaría que pasasen algún transeúnte… los botones de la UI principal más pequeños, que así le da el toque más limpio… mejor que se quede de fondo la carretera andando coches y por la acera transeúntes andando, en bici, patinete»). Solo Godot, con `Datos.CAL`.

- **La calle de la carga, con el arte del juego** (`pinta_calle`, `CALLE_FIL`, `PEATONES` en `escena_viaje.gd`): la calle vista de lado y quieta, de abajo arriba: hierba, la acera de delante, la calzada de dos carriles, la acera de detrás y dos filas de hierba con setos y árboles sueltos (los mismos firmes en mosaico, el canto de la hierba, el seto en matas y los dos árboles del mapa, corridos y en espejo por el hash de casilla), y el monte y el cielo detrás. Por la calzada, los vehículos de perfil de antes; por las aceras, ocho personas: andando, en bici (pedaleando) y en patinete, en los dos sentidos. La barra, en la hierba de abajo.
- **El título, sobre la misma calle** (modo `calle` en `pinta.gd`): sigue donde la dejó la carga (el mismo reloj, `carga_t0`), en vez de la partida de fondo, con un velo azul arriba más suave para que se lean el título y el lema. Sin CAL, la partida de fondo de antes.
- **Los botones del título, más pequeños** (`TIT_WV`, `TIT_HV` en `ui.gd`): la pastilla de 84 × 12 u con la letra de 7 u (antes 132 × 17 y 9,5), en el centro de su botón, que se sigue tocando en 48 dp de alto.
- **El extracto, en el porro con tabaco** (lo pidió el usuario: «las extracciones se deberían de poder fumar también con tabaco, sin tabaco no, porque sería con la pipa»; `FUMAR.porro.grt` en `mundo.gd`): sentado, al liarte uno «Con tabaco», también salen los extractos (0,1 g con 0,7 g de tabaco); «Solo hierba», solo los cogollos, y si no llevas cogollos te dice que el extracto solo se lía con tabaco o va en la pipa, el bong o el vaporizador.
- Pruebas: `tests/viaje.gd` (92; con `--pintar`, `calle-carga-*` y `calle-title-*`), `tests/ocio.gd` (67: el extracto con y sin tabaco) y `tests/ciclo.gd` (el título con la calle de fondo).

## 1.57 · Godot 0.47.0

Lo que pidió el usuario tras la 1.56 («estos recursos se podrían usar antes de la pantalla de inicio, usarlo como de carga del juego, en una carretera sin texto, los vehículos andando y la barra cargándose. Luego aparece la pantalla de inicio START con más atrezo»). Solo Godot, con `Datos.CAL`.

- **La carga del juego** (`arranque` en `juego.gd`, `pinta_carga` en `escena_viaje.gd`, modo `carga` en `pinta.gd`): al abrir, la carretera del viaje de día, sin letras ni botones, con el utilitario, el scooter y el superdeportivo por este carril y el autobús y la berlina por el de enfrente (al revés y un poco más oscuros), cada carril a su marcha y sin montarse (`CARGA_V`, `MARCHA`, `HUECO`), las ruedas girando y, abajo, la barra que se llena en 3,6 s (`CARGA`); A, B o START la pasan; después, fundido al título. `--sin-carga` va directo al título; las pruebas que ponen `oraculo`, al título de antes (`_arranca`).
- **El título con más atrezo** (`DEMO_CAL`, `demo_coche` en `mundo.gd`): el protagonista y el poli por las aceras, dos personas más andando y el utilitario, la berlina, el scooter y el superdeportivo con su conductor por la calzada, cada uno en su carril, que entran por un lado y salen por el otro (`e.veh` en `_pj`).
- **Los tubos llegan a las carpas** (lo pidió el usuario: «los tubos no llegan a las carpas, falta 1 o 2 píxeles»): la boca se calcula con el ancla del dibujo de la carpa, como la pinta `_carpa_mapa`, y el tubo entra un píxel en el techo (`_tubos_casa`).
- **Los codos del tubo** (lo pidió el usuario: «en las curvas o giros del tubo no se deben cortar»): en cada giro, un codo curvo (un cuarto de toro de 5 px, hasta 3 px de radio por dentro, redondo por fuera) y los tramos rectos abiertos que empalman con él, sin el canto de la bajada cruzando el del techo (`_tubo_codos`, `_codo`, `_tubo(…, abierto)`).
- **Los mandos, para jugar horas** (lo pidió el usuario: «los controles tienen que ser perfectos, para poder jugar horas»):
  - un dedo que se queda colgado (Android no manda el soltar: una notificación, un gesto del sistema) ya no bloquea la cruceta ni deja A o B apretados: el toque nuevo manda y el viejo se suelta;
  - la cruceta con histéresis (`CRUZ_HISTERESIS`): al deslizar el pulgar, la flecha de al lado tiene que ganar por unos 11° pasada la diagonal, sin zigzag;
  - andando seguido, cada paso arranca con lo que sobró del anterior (`paso_sobra`): 240 ms por casilla exactos, sin tirones entre casillas (antes, 250 a 60 fps);
  - un toque de vibración al apretar cada mando (`vibra`), con OPCIONES → VIBRACIÓN (sí por defecto; permiso `vibrate` en el APK).
- **Los mandos donde caen los pulgares** (lo pidió el usuario: «que sean lo mejor para jugar con el móvil en horizontal, estudiando en qué zonas caen los dedos, por proporciones, para Android, iOS y demás»; `geo_pulgar` y `PUL` en `ui.gd`):
  - en milímetros de verdad: en el móvil y la tableta, los ppp de la pantalla (`screen_get_dpi`) en vez de estimarlos por el alto;
  - más grandes (lo pidió el usuario: «la idea es hacerlos más grandes, no más pequeños»): la cruceta de 30 mm (flechas de 10 mm) donde descansa el pulgar izquierdo, a unos 25 mm del canto y 24 del borde de abajo; A y B de 14 mm (el doble de los 48 dp de Android y los 44 pt de iOS) en diagonal por el arco del pulgar derecho, A más arriba y fuera, B más abajo y dentro, a unos 19 mm; nunca más pequeños que los de antes (`fmin`, por `geo_mandos`): en los móviles, de un 20 a un 35 % más; en la tableta, como antes o algo más;
  - nada a menos de 9 mm de los cantos de los lados (el gesto de Atrás de Android) ni de 8 del de abajo (la barra de inicio de iOS), y dentro de la zona segura (muesca, isla, esquinas redondas), midiendo el pulgar desde el canto de verdad;
  - START y MÓVIL juntos encima de A y B (MÓVIL al lado de START o, si no cabe, encima), fuera del arco de descanso y sin pisar el recuadro del HUD; la zona de toque de A y B, mayor que el dibujo pero por debajo de ellos y sin entrar en el escenario de diálogos;
  - en los táctiles (Android, iOS, tabletas y la web en el móvil, `es_movil`); en el escritorio, los de antes;
  - si no caben al lado del texto (un móvil pequeño), primero se arriman al canto y después encogen, hasta el 80 % (y nunca por debajo de los de antes).
- Pruebas: `tests/mandos_geo.gd` (242, con las ventanas de escritorio de 4:3 a 21:9 y los tamaños de antes y de ahora en mm: seis pantallas —Android 20:9, Android barato, iPhone con isla, iPhone SE, iPad y tableta Android— con sus ppp y su zona segura), `tests/viaje.gd` (91) y `tests/ciclo.gd` (arranca con la carga y acaba sola en el título; los dedos colgados, la histéresis y los 240 ms por casilla).

## 1.56 · Godot 0.47.0

Lo que pidió el usuario tras la 1.55.3 («en el autobús no hay animación como tampoco en los demás vehículos, como una pantalla de carga, pero que sea el vehículo andando recto desde una vista de perfil»). Solo Godot, con `Datos.CAL`.

- **El viaje, de perfil** (`escena_viaje.gd`, `anim_viaje` y `VIAJE_V` en `granja.gd`): al coger el autobús en una parada o salir en tu vehículo del concesionario, una pantalla de carga con el autobús (los pasajeros, el conductor y tú en la ventanilla), el scooter, el utilitario, la berlina o el superdeportivo de perfil, que entra por la izquierda, rueda por la carretera con las ruedas girando y sale por la derecha, mientras el monte, los caseríos con los postes de la luz y el guardarraíl pasan por detrás a distinta velocidad. El cielo, por la hora (día con sol, atardecer, noche con estrellas, luna y los faros encendidos); arriba, de dónde a dónde y los minutos; abajo, la barra. Unos 3 s; A o B lo pasan.
- Arte a mano en `tools/sprites/a-mano/viaje.py` (`godot/arte/viaje.png` + `viaje.json`: recortes, ruedas, suelo y faro de cada vehículo).
- Prueba: `tests/viaje.gd` (77).

## 1.55.3 · Godot 0.46.2

Lo que pidió el usuario tras la 1.55.2 («fallos de arquitectura notables y todavía no has configurado bien en todos los muebles donde se puede sentar, la altura correcta»). Solo Godot, con `Datos.CAL`.

- **Sentarse a la altura de cada asiento** (`SENT_GEO` en `mundo.gd`, `_pj_sentado` en `pinta.gd`): la cadera en el cojín medido en cada sprite (silla, silla gaming, sillón, sofá, sofás del club y del reservado, banco y taburete). La silla gaming, centrada en sus dos casillas y no a un lado; de espaldas, solo el torso, con la cabeza asomando por encima del respaldo (en la silla, 3 px más arriba que antes); de frente, las piernas dobladas de la cadera al suelo, tantas espinillas como haga falta (`piernas_sentado`); el humo sale de la boca en cada asiento (`boca_sentado`).
- **El tubo de extracción**: pegado al techo, por encima de puertas y cuadros, y entra en la ventana por una placa de chapa en la hoja de arriba (la de abajo sigue siendo cristal), en vez de tapar la ventana entera con una rejilla; cada carpa a su ventana, sin tramos de techo uno encima de otro (`ventanas_tubos`, `_asigna_ventanas`).
- Pruebas: `tests/escala.gd` (66) y `tests/carpas_casa.gd` (88).

## 1.55.2 · Godot 0.46.1

- El de las madres de la nave ya no tapa la puerta de la habitación (lo pidió el usuario): con CAL y las puertas de dentro, se pone en (16, 3), delante de su carpa y mirando a ella (`build_ents` en `mundo.gd`); `tests/sotano.gd` comprueba que nadie de la nave está delante de una puerta (93 comprobaciones).

## 1.55.1 · Godot 0.46.0

Lo que pidió el usuario tras la 1.55 («no parece el personaje tumbado en la cama», «la pipa no parece de una sola pieza» y «que se pueda ordenar cualquier mueble de la casa; delante de la puerta y donde la escalera del camarote, libre siempre»). Solo Godot, con `Datos.CAL`.

- **Dormir**: el protagonista entero, de lado, con la mejilla en la almohada, el pelo, la oreja, los ojos cerrados y la nariz; tapado hasta la barbilla con el edredón marcando el hombro, la cadera y los pies, el embozo de la sábana y el brazo por encima; respira (`gs-dormido-0/1`, 128 × 66).
- **La pipa**: de madera y de una pieza (cazoleta, caña y boquilla con un solo contorno), cogida por debajo de la caña.
- **Ordenar cualquier mueble de la casa**: también la cama, el ordenador de la tía con su silla y la mesa de cruces (`si: "cal"`).
- **Siempre libres**: la casilla de delante de la puerta del pasillo y la de la escalera del camarote y la de delante, aunque el camarote no esté hecho; ningún mueble ni carpa se puede dejar ahí.

## 1.55.0 · Godot 0.46.0

Lo que pidió el usuario («la puerta del sótano está inaccesible porque hay una carpa delante», «debería salir un tubo de extracción de cada carpa hacia una de las ventanas» y «poder ordenar las carpas al gusto»). Solo Godot, con `Datos.CAL`.

- **La puerta del sótano, libre**: la carpa C, de serie junto a la cama (casillas 1-2), ya no tapa la puerta del pasillo; la planta del dormitorio pasa a (12, 2) si no cabe y la nevera, a su sitio de reserva.
- **Ordenar las carpas**: ORDENAR LA CASA trae las tres carpas que tengas (A, B y C), en la fila de la pared, como cualquier mueble: ocupan lo que mide la suya (1 o 2 casillas), no se dejan delante de una puerta ni cortando el paso.
- **El tubo de extracción**: con el extractor puesto, el tubo flexible de aluminio sale por arriba de la carpa, corre por lo alto de la pared (por encima de las puertas) y baja a una rejilla en la ventana más cercana que no tape la propia carpa; se mueve con la carpa.
- Prueba nueva `tests/carpas_casa.gd`.

## 1.54.1 · Godot 0.46.0

Lo que pidió el usuario al ver la 1.54 («eso no son sprites en condiciones en el mismo estilo que los muebles del juego»). Solo Godot, con `Datos.CAL`.

- **Los planos de cerca, de sprites**: cada acción se compone con sprites dibujados a mano en el estilo de los muebles (contorno `#2a2a34`, luz de arriba a la izquierda, 3–4 tonos por material) en un panel de 144 × 96 a la escala de la vista C:
  - la planta (vegetativa y en flor), la plántula, la maceta de tela (seca y mojada) y la pared plateada de la carpa salen de la vista C;
  - regadera, pulverizador, botella de abono, tijeras, esqueje y vaso, pincel, cola (con hojas y pelada), bichos, bruma y gotas;
  - porro, pipa, bong con burbujas, vaporizador con piloto, mechero con llama y humo;
  - bolsita, billete, fajo y manos (la tuya y la del cliente), el que duerme y las zetas;
  - fondos: la carpa, la mesa de madera, el salón de noche con el sofá, la calle de ladrillo y la cama de noche y de día.
- Las cerraduras (llave, candado, teclado, PIN y rueda) siguen como en la 1.53.

## 1.54.0 · Godot 0.46.0

Lo que pidió el usuario tras la 1.53 («que todas las acciones del juego sean más realistas, acompañadas de algo gráfico»). Solo Godot, con `Datos.CAL`.

- **Cada acción, de cerca**: como la llave de la 1.53, al hacerla sale un plano de detalle en el centro de la pantalla, con su sonido (A o B lo pasan):
  - **regar**: la regadera se inclina, cae el agua y la tierra se oscurece;
  - **tratar la plaga**: el pulverizador echa dos nubes y los bichos caen de la hoja;
  - **abonar**: la botella llena el vaso medidor;
  - **plantar**: la mano hace el hoyo con el dedo, cae la semilla y se tapa;
  - **sacar un esqueje**: las tijeras cortan la punta y cae en su taco;
  - **cosechar**: las tijeras cortan la cola y cae en la bandeja, con los tricomas brillando;
  - **manicurar**: cuatro tijeretazos y las hojitas caen a la rejilla;
  - **polinizar**: el pincel con polen sobre los pelos de la flor;
  - **fumar y catar**: con papel, el mechero, la brasa y el humo; la pipa; el bong, con sus burbujas; el vaporizador, con su piloto y el vapor;
  - **vender**: la bolsita va hacia el cliente y los billetes hacia ti;
  - **pagar a Toño**: los billetes caen uno a uno sobre la mesa;
  - **dormir**: la ventana con la luna (o el sol en la siesta), la almohada y las zetas.
- Las extracciones ya tenían su escena desde la 1.38. Tres sonidos nuevos: el agua, la tijera y el mechero. Dibujado en código, en píxeles (`gesto`, `GESTOS`, `_gesto_rects`, `_gesto_fumar` en `trama.gd`); `accion()` de `mundo.gd` lo lanza para regar, plantar, cosechar, cruzar y vender. Prueba `tests/acceso.gd`.

## 1.53.0 · Godot 0.46.0

Lo que pidió el usuario tras la 1.52.1 («que funcionen con una clave o simulando teclear una clave o meter una llave, como animación… que ese toque a la A sea más realista o acompañado de algo gráfico»). Solo Godot, con `Datos.CAL`.

- **Abrir lo tuyo se ve**: al pulsar A en lo que se abre con llave o con clave, un momento en el centro de la pantalla con su sonido (A o B lo pasan):
  - el portal del piso, los locales alquilados, el piso franco y el club KAIA: la puerta de madera con su escudo de latón, la llave que entra, gira y hace clic;
  - la nave: el candado de la persiana (la llave sube, gira y salta el arco) y el teclado de la alarma, con sus 4 cifras;
  - el bajo de Txomin: su candado;
  - el cajero: la tarjeta entra por la ranura y se teclea el PIN, con el piloto rojo y luego verde;
  - la caja fuerte de la tía: las cuatro ruedas que giran y se paran en su cifra, el piloto y la manilla que gira (con una combinación mala, el piloto parpadea en rojo y la manilla no se mueve); la empotrada, con su teclado.
- Dibujado en código, en píxeles (`rects_acceso`, `_teclado`, `_llave_h`, `_llave_v` y una letra de 3 × 5 para las cifras, `ACC_GLIFO`), y tres sonidos nuevos: la tecla, la llave y el «clac» (`sonido.gd`). Las cifras de cada teclado son siempre las mismas en cada partida (`cifras_acceso`). Prueba `tests/acceso.gd`.

## 1.52.1 · Godot 0.46.0

Lo que pidió el usuario tras probar la 1.52 («cómo va a estar el mueble de ordenar una sala en otra»). Solo Godot, con `Datos.CAL`.

- **Cada sala se ordena desde dentro de ella**: desde la 1.51 el escritorio está en el despacho y desde allí se movían las mesas y el tanque de la nave, que está al otro lado de la pared. Ahora ORDENAR LA NAVE sale en la nave: en la estantería de los abonos y en el riego (tanque, bomba y controlador); el escritorio del despacho ya no lo ofrece (sin CAL, con el escritorio en la nave, como antes). Y `ordenar(mapa)` no abre nada si no estás en ese mapa.
- Repaso de todos los sitios: la casa (la mesa redonda, en el piso; el pasillo y el sótano no ordenan nada), el local de la asociación (las mesitas, dentro) y las salas de al lado (el cuartucho del taller, el despacho y la habitación de la nave). Prueba `tests/orden_sala.gd`: en cada mapa ordenable y en sus salas de al lado, A en cada mueble; el menú de ordenar un mapa solo sale dentro de ese mapa y cada mapa ordenable tiene dentro un mueble que lo ordena.

## 1.52.0 · Godot 0.45.0

Lo que pidió el usuario tras la 1.51 (el tiempo en el móvil, las autoflorecientes, la skill de sprites, las proporciones de las puertas y el muelle por obras). Solo Godot, con `Datos.CAL`.

- **El tiempo de fuera** (lo pidió el usuario: «en vez de la hora en grande… los grados, el clima y su dibujo, por estaciones»): en la pantalla del móvil, el dibujo del tiempo (sol, nubes, lluvia, niebla, tormenta o nieve) y los °C en grande; en la descripción, máxima, mínima y la estación. El tiempo sale del mes del calendario (`TIEMPO`: máximas y mínimas de la costa cantábrica por mes, probabilidad de cada tiempo por mes, estaciones por equinoccios y solsticios) con la temperatura por hora (la mínima a las 6, la máxima a las 15; `Datos.tiempo`, `Datos.estacion`, `ICONO_TIEMPO`). En la calle se ve: lluvia en diagonal, copos, niebla y relámpagos (`_tiempo` en `pinta.gd`); con lluvia, tormenta o nieve la calle calienta menos al vender (`calle_tiempo`). Prueba `tests/tiempo.gd`.
- **Ruderalis y las autoflorecientes** (lo pidió el usuario: «se nos ha olvidado meter Ruderalis y toda la gran variedad de genéticas que hay AUTO»): la Ruderalis en el banco de semillas (landrace de 4 % de THC) y 16 autoflorecientes con su linaje («X × Ruderalis»): la Lowryder y las versiones auto de Northern Lights, White Widow, Amnesia, Blueberry, AK-47, Jack Herer, Skunk, Big Bud, Super Skunk, Cheese, Blue Dream, Sour Diesel, Super Silver Haze, Purple Kush y Durban Poison, cada una con su nota en el diario. Florecen solas por su edad, sin 12/12 (con 12/12 rinden un 15 % menos), más bajas y con menos rendimiento; no sirven de madre ni se sacan esquejes; auto × auto da auto (`AUTO` en `datos.json`, que solo entra con CAL; `cross_result`, `plant_step`). Prueba `tests/autos.gd`.
- **La skill del director de sprites en el repo** (lo pidió el usuario): `.claude/skills/director-sprites/SKILL.md`, `tools/sprite_qa.py`, el MCP `sprgen-mcp` en `.mcp.json` (con `SPRGEN_SECRET` del entorno) y Pillow en `requirements.txt`; prueba de humo: un slime de 32 × 32 con su idle de 4 fotogramas (`sprites/slime/`, QA 4/4).
- **Las puertas de dentro, más bajas que la pared** (lo pidió el usuario: «el alto de la pared no puede ser igual que el de la puerta»): las del sótano y del pasillo con su dintel y la pared encima (`TOP` en `tools/sprites/a-mano/sotano.py`).
- **El muelle, destartalado y por obras** (lo pidió el usuario: «comenzar destartalado… ir reformándolo poco a poco, edificio por edificio… para meter un barco más grande se tiene que reformar el espacio… montar otro club ahí»): las casas de la cofradía en ruina (cristales tapiados, pintura desvaída, desconchones, óxido y grietas) y el pantalán con tablones podridos, hasta su obra. Koldo → Las obras del muelle, por transferencia y en sus días: el pantalán (12.000 €, el pesquero ya puede atracar), el dique (45.000 €, el atunero), la caseta de la cofradía (8.000 €, un 30 % menos de patrulleras), las casas de los pescadores (20.000 €, 600 € de alquiler cada semana) y la casa blanca, que es **el club KAIA**: el tuyo, sin carné, con su encargada y el dispensario que llenas tú (40 g al día a los socios). Arte a mano en `tools/sprites/a-mano/muelle_obras.py` (`MAR.obras`, `S.mar.ob`, `obra_ya`, `obras_muelle`, `obras_dia`, `talk_kaia`).
- **La ley** (lo pidió el usuario: «una legalización del cannabis en España que abriría un mercado mucho mayor, ya es otra peli»): 30 días después de abrir KAIA, el Congreso aprueba la ley; con la licencia (25.000 €), la Distribuidora Kaia te compra hasta 5 kg al día con factura, por el banco y sin calor, y KAIA despacha el triple (`MAR.legal`, `licencia_mar`, `vender_legal`). Prueba `tests/obras.gd`.

## 1.51.0 · Godot 0.45.0

Lo que pidió el usuario tras la 1.50 (el final de partida, el atrezo, misiones secundarias, el móvil con iconos, el sótano, las puertas de dentro y las hojas por variedad). Solo Godot, con `Datos.CAL`.

- **El muelle de Puerto Viejo** (lo pidió el usuario: «un mapa lateral en Puerto Viejo, un mini puerto para hacer envíos, invertir en un barco, empezando por uno pequeño»): desde el capítulo 8, al final de la plaza, a la derecha, el paso al muelle de la cofradía (`MAPS.muelle`, 34 × 16; salidas de lado con `lado` en `exits`, `montar_muelle` en `mundo.gd`), con las casas marineras, la acera, el pantalán con sus norays, redes, nasas y cajas, y el agua. Koldo, el amigo de la tía Maite, te manda un SMS y te da su txalupa *Maite* (6 m); el pesquero *Itsaso* (10 m, 65.000 €) y el atunero *Maite Bi* (14 m, 180.000 €) se compran por transferencia y se amarran cada uno en su noray (arte a mano en `tools/sprites/a-mano/puerto.py`).
- **Los envíos por mar**: en el noray de cada barco, la ruta (Burdeos, Brest, Cork y Róterdam, que abre la reputación), la carga por lotes hasta lo que cabe en la bodega (desde 500 g) y zarpar; a los días de viaje, la conservera paga por transferencia (limpio, a la cuenta) al por mayor por la ruta; la patrullera puede parar un barco (según el barco, la ruta y el calor) y quedarse la carga. Rango por kilos exportados (de Txalupero a Almirante del Cantábrico), un pedido cada semana con prima y, con reputación, **el último trabajo** de Koldo: 10 kg a Róterdam en un viaje, con prima de 50.000 € y el final de su historia (`MAR`, `S.mar`, `talk_koldo`, `cargar_envio`, `mar_dia`).
- **El piso franco de Gorka** (lo pidió el usuario: «distribución a gran escala por un piso franco o una persona»): tras el primer envío, la puerta de la casa amarilla del muelle; se alquila (1.500 € al mes en efectivo), lo que dejas en el alijo lo reparte él al por mayor cada mañana (300 g al día; con la furgoneta, 700 g, y con la red de pisos, 1,5 kg) y se queda un 12 %; la caja se recoge en mano; si la calle se calienta, redada en el piso (`FRANCO`, `S.franco`, `talk_gorka`, `alijo_franco`, `franco_dia`).
- **El sótano** (lo pidió el usuario): una puerta en el dormitorio del piso al pasillo de abajo y, con la obra de la tienda online, la escalera al sótano de la tía, con estanterías para bandejas de setas (`SOTANO`, `PUERTAS_INT`).
- **El bajo de Txomin, más grande** (lo pidió el usuario: «que se cultive como la nave»): nueve estanterías en tres páginas y Ekaitz, el sobrino de Txomin, de ayudante: cada mañana pulveriza, recoge lo listo y lo tiende a secar (`SETAS_AY`).
- **Puertas de dentro**: en el taller, al cuartucho con la cama; en la nave, al despacho (con el escritorio) y a la habitación (con la cama) (`PUERTAS_INT`, `puertas_int`).
- **Las hojas por variedad** (lo pidió el usuario: «dependiendo de la variedad o linaje, las hojas son diferentes»): la hoja de abanico de cada una dibujada en código según su % índica (foliolos, ancho, abertura) y, en las landraces que se distinguen, su ficha propia (`HOJA`: las tailandesas de puntas caídas, la hawaiana ancha y clara…), en la ficha de la Genoteca (`src/hoja.gd`).
- **Recados por la comarca**: diez misiones secundarias que aparecen según el capítulo (el jubilado de la rodilla, el bocata para la mar, el camión de Valdehierro…), con su premio en dinero y reputación (`SECUNDARIAS`, `recados_menu`).
- **El atrezo** de la casa de Txaro, el caserío de ama, la comisaría y el almacén (`ATREZO`, `ATREZO_TXT`).
- **El móvil con su pantalla**: la hora en grande y las aplicaciones en una rejilla con sus iconos, a mano (`tools/sprites/a-mano/movil.py`, `MOVIL_V`, `rects_movil`).
- Pruebas: `tests/muelle.gd`, `sotano.gd`, `hojas.gd`, `recados.gd`, `atrezo.gd` y `movil.gd`.

## 1.50.0 · Godot 0.44.0

Lo que pidió el usuario tras probar la 1.49. Solo Godot, con `Datos.CAL`.

- **El recuadro del HUD**: debajo de la fecha y la hora, una tabla ordenada con EFECTIVO, BANCO (la cuenta), FLORES y ROSIN que llevas encima, la etiqueta a la izquierda y la cifra a la derecha, entre dos rayas (`hud_filas`, `_pinta_hud_tab` en `ui.gd`; `update_hud` en `juego.gd`). Encima de CALOR y SOSPECHA.
- **Los nombres enteros en los mercados**: «Hoy tenemos» de los clubs, Iñaki y la lonja salía en la columna de la derecha y cortaba las variedades («Beldi», «Zam», «Dry s»); ahora es un menú a lo ancho con la ficha de cada lote debajo (`comprar_mercado`).
- **Sin hueco al final de los menús largos**: al pasar a una fila con la descripción más corta caben más filas y la lista se quedaba corrida, con el ▲ arriba y un hueco debajo (la tienda de Kiko); ahora se ajusta (`m_top` en `menu`).
- **Menos de 10 g con su décima** en la caja fuerte y el camarote: un lote de 0,4 g ya no sale como «0 g» (`g_lote`).
- **Los estancos con estanquero**: en Valdehierro, Errotabarri e Ibarbide no salía nadie detrás del mostrador porque su muñeco (`cliente4`, `cliente6`, `cliente2`) no estaba en `LOOKS`; ya están (`datos.json`). Repasados todos los `look` de `NPCDEF`: no falta ninguno más (la gente de los negocios sale cuando el local está alquilado).
- **Los menús de comprar y vender enseñan todo**: el de la derecha se ensancha hasta casi toda la pantalla antes de cortar; a toda pantalla, una fila larga ya no estira la ventana fuera de la pantalla; y si el nombre de lo elegido aún no cabe, sale entero debajo, encima de su ficha (`_desc_sel`, `maxw` en `_pinta_menu`).
- **Las mesitas de los clubs, desde arriba**: el tablero ocupa toda la casilla (30 × 11 px, de una casilla a la otra) visto de frente y desde bastante arriba, con el canto y las patas apenas asomando, y lo de encima visto desde arriba (cenicero, grinder, librillo, mechero; la vela, el baúl con la botella, el tablón sobre los bidones, el cristal con la revista). Sentado en el sofá de abajo, de espaldas, solo te asoma la cabeza por encima del respaldo y la mesa se sigue viendo (`mesa_ancha`, `w-mesita-*` en `tools/sprites/a-mano/ocio.py`).
- **Los bancos donde sentarse**: el banco de la calle, la comisaría y los locales, nuevo y a escala (1,6 m de largo, asiento a 45 cm, respaldo a 80 cm, listones de madera y costados de hierro); sentado se ve a los dos lados de quien se sienta, y pegado al borde del mapa se mete hacia dentro (`banco` en `tools/sprites/a-mano/escala.py`, `e-bench`). La altura en el sofá ya era la real: sentado, la cabeza queda a ≈ 1,37 m y por detrás asoma por encima del respaldo de 85 cm.
- **Sentado de frente, en el asiento y no en el suelo**: de frente (bancos y sofás de cara), el culo va en el asiento y se ven las piernas dobladas: los muslos encima del asiento, las rodillas, las espinillas colgando delante del canto (entre ellas, el banco) y las zapatillas en el suelo, con los colores de la ropa que lleves (`SENT_PIERNAS` en `pinta.gd`, `SENT_CORTA_SUR`).
- **En el taburete de la barra, sentado de verdad**: de espaldas, el culo encima del asiento (a 72 cm), el taburete delante de la espalda ya no la tapa, y las piernas cuelgan a los lados del pie con las zapatillas en el reposapiés (`SENT_TABURETE`, `TABURETE_SUBE` en `pinta.gd`). En los sofás, sillones y sillas de espaldas el respaldo tapa las piernas, como en la realidad, y se queda como estaba.
- **La carta de la tía Maite, encima de la mesa**: se pintaba a la altura del pie de la mesa redonda; ahora va sobre el tablero (de 3 px por encima de la casilla a 2 px dentro), después de la mesa, con su sello rojo.
- La prueba de los créditos de `ciclo.gd` lee la versión de `project.godot`, no una fija.

## 1.49.0 · Godot 0.43.0

Los muebles del taller, la panadería, el bar y la lavandería, de frente (lo pidió el usuario: «recuerda cómo deben ser los sprites», con la skill del director de sprites y fotos de la lavandería y de una cafetera de dos grupos). Solo Godot, con `Datos.CAL`.

- **Rehechos en el generador de sprites de frente**, nunca girados ni isométricos: los de una casilla en alzado recto (vista sidescroller) y los de dos en 3/4 de frente; solo con texto, sin subir las fotos ni poner marcas. La spec está en `tools/sprites/director/negocios-frente/spec.yaml` y el QA en `tools/sprite_qa.py` (0 semitransparencias, 0 huérfanos, ≤ 32 colores).
- **A escala por su alto real** (`PIEZAS` en `sprgen_negocios.py`, en px a 16 px/m): la lavadora de 14 kg (1,4 m), la secadora de 18 kg (1,6 m), el cambiador de monedas colgado en la pared, la mesa alta de patas negras con el cesto y la papelera al lado, el horno de pisos y el botellero (1,8–1,9 m), los taburetes (75 cm)…
- **La bancada metálica de tres asientos** de la foto en la lavandería, en lugar del banco (`d-bench-loc-ibar`, por mapa con `_detalle_obj`; se sigue pudiendo sentar).
- **Segunda vuelta, todas de frente** (lo dijo el usuario: «la vista NO DEBE SER ISOMÉTRICA… hay algunas que están bien, otras que no»): rehechas en el generador de sprites en alzado de frente con la tapa a la vista y con las piezas buenas (mostrador y botellero) como referencia de estilo las nueve que salían giradas: el horno y la mesa de acero de la panadería, el carro de bandejas, la barra con vitrina del bar, el carro de herramientas, las cajas, la mesa con sillas y la estantería de recambios del taller y la mesa de doblar de la lavandería. Las demás, como estaban.
- **Sentarse de verdad** (lo pidió el usuario: «que te puedas sentar de verdad… y poder hacer cosas sentado»): en los bancos de la calle, los sofás de los clubs y del reservado de GAUA, los taburetes del bar y las sillas de casa, sentarte ya no es un menú que te tiene parado: te quedas sentado mientras el mundo sigue (la gente anda, el reloj corre, START y el móvil funcionan) y te levantas con B o con una flecha, que te deja mirando hacia ella sin dar el paso. Con A, lo de sentado (`menu_sentado`): fumarte uno (donde se puede), pedir algo en el bar, los clubs y GAUA (`BEBIDAS`, a precio de barra), hablar con quien tengas al lado (`al_lado`, `hablar_con`), mirar el móvil, quedarte un rato (media hora; en un banco de la calle, de día, la sospecha baja 1) o levantarte. Al cambiar de sitio, de pie (`SENT`, `levantarte`, en `mundo.gd`); prueba en `tests/escala.gd`.
- **La cafetera de dos grupos** encima de su mueble bajo (`CAFE`), en el bar y en el taller.

## 1.48.0 · 16 de octubre de 2026

La calle más como un RPG clásico y los muebles con lo que traen (lo pidió el usuario: «el mapa lo quiero más realista, no estilo Minecraft sino más de RPG clásico» y «la calidad de los otros sprites también, que se note que es el sprite y lo que trae»). Solo Godot (0.42.0), con `Datos.CAL`: sin CAL, las pantallas del oráculo no cambian. Todo a mano y de frente a 3/4, sin marcas (`tools/sprites/a-mano/detalle.py`).

- **Los firmes, sin la rejilla de 16 en 16** (`exterior-mosaico`, celda `tile_mosaico`): cada firme es un mosaico de 64 × 64 cortado en 16 casillas, y el juego coge la que le toca por su posición (`MOSAICO_TILE` en `pinta.gd`).
  - La hierba, con sus matitas repartidas; las flores, en ramilletes de cuatro pétalos; la hierba alta, en matas redondas.
  - La acera, de losas grandes de 2 × 1 m a matajuntas, con su luz y su sombra; la plaza, de losas de piedra de varios tamaños.
  - La calzada, con el bordillo de piedra (juntas cada metro y la sombra en el asfalto) y la raya discontinua.
  - El camino de tierra, liso, con alguna piedrecita.
  - La hierba, la plaza y la tierra conservan el color de fondo, así que las orillas de siempre siguen casando.
- **El canto de la hierba** (`_canto_hierba`): donde la hierba toca acera, calzada u hormigón, dos píxeles más oscuros hacen de borde, en vez del corte seco de casilla a casilla.
- **El seto, en matas redondas** (`d-seto`), con el borde oscuro, la luz arriba y la sombra del pie.
- **Los muebles, con lo que traen** (`_detalle_obj`: `d-<mueble>-<mapa>-<tramo>`, por mapa y alternando tres tramos por casilla):
  - El mostrador del grow de Kiko y el de GROW IBARBIDE: la caja registradora, los botes de abono y el expositor de los sobres de semillas.
  - El de la comisaría: los papeles con el sello, el monitor y la bandeja de documentos.
  - La barra del bar: los grifos de cerveza, las cañas con el servilletero y una fuente de pintxos; la de GAUA, con el neón del canto, la cubitera con la botella, los cócteles y la coctelera.
  - La vitrina del grow, iluminada, con los sobres, un grinder, los botes, el medidor de pH y los tamices dentro.
  - Las cajas: en el puerto y los astilleros, las de pescado (con hielo y el pescado); en los demás sitios, de madera, abiertas, con una pieza y una bolsa sobre la paja.
  - Las baldas del grow, con los botes de abono; las de la comisaría, con los archivadores; los sacos de sustrato con la hoja en la etiqueta; las botellas del bar, de cada clase.
- Prueba `tests/detalle.gd`.

## 1.47.0 · 16 de octubre de 2026

Muebles a escala, sentarse a fumar, catar lo que quieras, estancos, la vitrina del grow, GAUA con el reservado arriba y cuatro locales como en las fotos (lo pidió el usuario: «el mobiliario debe de ser a escala realista para con el personaje, también en los clubs, casas y demás»; «que se pueda sentarse a fumarse uno, y opción de levantarse, lo mismo en los asientos de casa»; las fotos del taller, la panadería, el bar y la lavandería, y «¿por qué no estás usando la API del generador de sprites?»). Solo Godot (0.41.0), con `Datos.CAL`: sin CAL, las pantallas del oráculo no cambian.

- **Los muebles a escala con el protagonista** (27 px = 1,70 m, 16 px/m) en casas, clubs, grows, la nave, el bajo, la discoteca y los locales.
  - Los que se quedaban cortos salen otra vez a su alto real (`tools/sprites/a-mano/escala.py`): `e-<sprite>` en `escala-alto` (32 × 48) y `escala-ancho` (48 × 48).
  - Así salen mesas, mostradores, barras, vitrinas, el banco, la gramola, las lavadoras, la caja de los locales y los sofás.
  - Con CAL, `_arte_obj` los cambia por los de siempre.
  - El box del lavadero mide 5 m, como los coches (`boxL`, `NEG_LARGO`).
- **Sentarse** en sofás, sillones, sillas, bancos y taburetes, en casa, en los clubs y en la calle (A delante del asiento: `ASIENTOS`, `asiento`, `sentado`).
  - El protagonista se sienta de frente o de espaldas según el asiento (`_pj_sentado`).
  - Desde el asiento puedes fumarte uno o levantarte. En las sillas de los ordenadores, también usar el ordenador.
  - **Fumarte uno** (`fumar_sentado`): gasta lo que pida la forma de fumar (ver más abajo) del lote que elijas y pasa un cuarto de hora, con el humo.
  - En la calle, el calor sube 3. En comisaría no; en el bar, la discoteca y los locales tampoco: «Aquí dentro no se puede fumar».
- **El taller, la panadería, el bar y la lavandería, como en las fotos del usuario:**
  - Los muebles salen del generador de sprites (`create_1_direction_object`, solo con texto: las fotos llevan marcas y no se subieron). Están en `tools/sprites/sprgen-negocios/` y se ajustan a 16 px/m con `tools/sprites/a-mano/sprgen_negocios.py`, en los grupos `negocios-pl-alto`, `negocios-pl-ancho` y `negocios-pl-coche`.
  - Los suelos y las paredes están hechos a mano (`tools/sprites/a-mano/negocios2.py`, `interior-negocios`).
  - **El taller:** suelo de resina azul y pared blanca con la franja azul, blanca y roja. El elevador tiene las columnas azules (`e-elevT`). Hay un carro de herramientas rojo, la recogedora de aceite, una estantería de recambios de 2 m y cajas azules.
  - **La panadería:** baldosa gris clara y azulejo de metro. Tiene el horno de pisos, el carro de bandejas, el estante del pan con los cestos, la mesa de acero con la masa y el mostrador con las campanas y la cafetera.
  - **El bar:** suelo de pizarra, pared gris azulada y el machihembrado de pino. Tiene la barra de pintxos de mármol con la vitrina, el botellero con los vasos, la cafetera, taburetes de hierro negro (`e-stool`) y mesas de pino con sus sillas.
  - **La lavandería:** laminado gris y pared azul con burbujas. Tiene lavadoras y secadoras industriales de acero, la caja de pago (el género), la mesa de doblar y el carro de la ropa.
  - Las barras y los mostradores dejan hablar por encima (`COUNTERS`). Los de dos casillas están en `NEG_ANCHO`.
- **Catar lo que sea** (lo pidió el usuario: «que se pueda probar todo tipo de cogollos y extracción (catar 0.5, o la cantidad que sea hasta un límite lógico claro)»):
  - Desde la MOCHILA, cualquier lote de cogollos o de extracto: «Catar…» y la cantidad (`cata_cuanto`, `CATA_MAX`, `CATA_PASOS`).
  - Cogollos: 0,1, 0,25, 0,5 o 1 g de una vez. Extracto: 0,1, 0,2, 0,3 o 0,5 g. Nunca más de lo que queda.
  - Queda la nota de cata en el lote (`marca_cata`). Según los mg de THC, te deja tocado o mirando a la pared (`cata_efecto`).
  - Fumar también es catar.
- **Con qué se fuma** (`FUMAR`):
  - El porro necesita papel y mechero. Con tabaco lleva 0,3 g de hierba y 0,7 de tabaco; con el grinder, 0,4 g en vez de 0,5.
  - La pipa (0,2 g de cogollo o 0,1 de extracto) y el bong (0,3 g o 0,1) necesitan mechero.
  - El vaporizador (0,2 g o 0,1) no necesita mechero y en la calle sube el calor 1 en vez de 3.
  - Si tienes más de una forma, te pregunta «¿Cómo?»; si llevas más de un lote, «¿DE CUÁL?».
- **Un estanco en cada pueblo** (lo pidió el usuario: «uno en cada pueblo, para comprar, tabaco, papel y eso»; `ESTANCO`, `montar_estancos`, `est-<pueblo>`):
  - Están en una casa libre de cada pueblo, con la puerta de su fachada y el rótulo de la T colgado encima (`rotulo` en `blds`).
  - En el barrio alto es una casa nueva del Casco, en (21, 5).
  - Por dentro: terrazo, friso de madera, la estantería de las cajetillas (colores lisos, sin marcas), el mostrador con la vitrina de los mecheros, el humidificador de puros y el expositor del papel.
  - Atiende un estanquero o una estanquera (`est_<pueblo>`, `talk_estanco`) que vende el librillo de papel (50 hojas), los filtros, el tabaco de liar y el mechero.
- **Las pipas y demás, en el grow, en su vitrina** (`PARAFERNALIA`, una de cada):
  - Se venden el grinder, la pipa de cristal, el bong y el vaporizador.
  - Están en la vitrina iluminada de Kiko y en la de GROW IBARBIDE (`vitrinaP`).
  - Aparecen en la MOCHILA y tienen sus iconos (`iconos-fumar`).
- **Las mesas de los sofás de los clubs, de frente a 3/4 como los sofás y el billar** (lo pidió el usuario):
  - Cada par de mesitas es ahora una mesa baja de dos casillas (`w-mesita` y `w-mesita-<estilo>`).
  - Por estilo: la de siempre, el nogal con la vela (Kalea), el baúl de marinero (Itsaso), los dos bidones con el tablón (Fundición) y el cristal con las patas de acero (Ensanche).
- **El cajero del pueblo, fuera de detrás de la farola** (lo pidió el usuario: «está detrás de la farola… muévelo una baldosa a la izquierda y asegúrate de que no haya pasado en otros pueblos»): a (30, 8) (`CAJERO_CAL`). `tests/ocio.gd` repasa todos los mapas de calle: ningún cajero ni puerta tiene una farola delante.
- **GAUA, grande y con el reservado arriba** (lo pidió el usuario: «la discoteca tiene que ser más grande, el piso de arriba reservado, desde el que se ve el piso de abajo, en la cristalera del suelo, transparente»; `DISCO_CAL`, `montar_disco`):
  - **La planta baja**, de 22 × 12: la barra larga, la cabina del DJ entre dos altavoces, la pista de 8 × 5, dos rincones con sofá y la escalera al reservado con su cordón.
  - **El reservado, arriba** (`disco-vip`): moqueta, su barra con camarera, tres mesas con sofá, gente VIP y la escalera de bajada.
  - **La cristalera**, en el suelo, de 14 × 7 casillas: tapa la pista entera y lo de alrededor (lo pidió el usuario: «se tiene que ver algo más que la pista de baile solamente»). A través del cristal se ve la planta baja en su sitio, recortada al cristal: la pista con sus luces, el final de la barra, los altavoces, la gente que baila y la de alrededor (`gentD1`–`gentD3`, con sus frases en `DISCO_CAL.gente`; `_cristalera`).
  - Para subir hace falta la mesa del reservado de esa noche: la vende la RRPP y, al pagarla, te sube.
  - A las 6, el portero también echa a la gente del reservado.
  - Las escaleras están dibujadas a mano de frente (`escaleraD`, `escaleraDB`).
- El arte nuevo está dibujado a mano y siempre de frente a 3/4, nunca en isométrica (`tools/sprites/a-mano/ocio.py`). Los grupos son `iconos-fumar`, `interior-estanco`, `ocio-ancho`, `ocio-alto` y `ocio-16`.
- Prueba nueva `tests/ocio.gd` (61 comprobaciones; con `--pintar`, los estancos por dentro y por fuera, GAUA, el reservado, los clubs y los grows).
- Prueba nueva `tests/escala.gd` (32 comprobaciones; con `--pintar`, cada sitio y la gente sentada). `tests/negocios.gd` pasa a 299.

## 1.46.0 · 16 de octubre de 2026

Las cepas de setas y el taller a escala (lo pidió el usuario: «que se puedan comprar diferentes panes… diferentes micelios… como razas… juntar esos micelios y crear nuevas variedades… preestablecidas en un libro de recetas… que no se permita hacer ciertos cruces… son diferentes formas de las setas»; y «ya hay sprites de coches del concesionario, usa esas medidas para crear los fosos con las máquinas de levantar… a escala»). Solo Godot (0.40.0), con `Datos.CAL`. Las cepas son inventadas y genéricas: nada de método ni de dosis.

- **Doce cepas en cuatro formas** (`CEPAS` en `datos.json`): cúpula, campana, plato y racimo, cada una con sus colores, su rendimiento (×0,85 a ×1,35) y su precio (×0,9 a ×2,4).
  - Cinco panes de micelio que vende Txomin en la puerta (Txuria, Urrezko, Iluna, Adartxo y Gaztain; 20–40 €, `panes_txomin`).
  - Cinco de 2.ª generación (Ilargi, Ekaitz, Errota, Orri y Gautxori) y dos de 3.ª (Izar, la última del cuaderno, y Basoa).
- **La bandeja de tu cepa:** al comprar una bandeja, Txomin pone la Txuria o uno de tus panes (`S.setas.panes`). La bandeja dice su cepa y sus setas salen con su forma y su color.
- **Juntar micelios** en la mesa de trabajo (`juntar_micelios`, 2 h): dos panes dan dos de la cepa nueva, pero solo si la pareja está en el cuaderno (`CEPAS.r`).
  - El racimo no se junta con la cúpula ni con la campana: se repelen (`CEPAS.veta`).
  - Lo que no está en el cuaderno no prende. En los dos casos no se gasta nada.
- **El cuaderno de las cepas** en la mesa (`cuaderno_setas`): todas, con ✓ las que has tenido, su forma, de qué sale cada una y lo que no se junta.
- **Por cepa hasta la venta:** lo recogido se seca por cepa (`fr[].v`), el armario dice cuánto hay de cada una (`S.setas.gv`) y Txomin paga cada cepa a su precio. Los lotes de la mesa salen de la cepa de la que más hay.
- **El taller, a escala con los coches del concesionario** (16 px/m, 5 casillas como la exposición; grupo `negocios-coche`):
  - el elevador es de cuatro columnas, de 5 m, con las rampas a 1,2 m y el utilitario de 4 m subido;
  - el foso mide 5 m de largo, con la berlina de 4,8 m encima, la escalera y la lámpara;
  - el local pasa a 20 × 10. La segunda mejora pone la cabina de diagnosis y la equilibradora (`diagT`, `equiT`).
- Prueba nueva `tests/cepas.gd` (68 comprobaciones; con `--pintar`, las doce cepas en las baldas). `tests/negocios.gd` (287) comprueba el taller a escala.

## 1.45.0 · 15 de octubre de 2026

Los negocios por dentro y los mercados que compran y venden (lo pidió el usuario: «que tú puedas acceder a ese sitio y controlarlo desde ahí… tanto el taller como los demás negocios»; «un cuartucho donde haya una cama pequeña…»; «en el club se tiene que poder tanto comprar como vender extracciones y diferentes tipos de hierba… a todos los mercados»). Solo Godot (0.39.0), con `Datos.CAL`.

- **Cada local alquilado se entra por su puerta** (gate `neg:<k>`, `montar_locales`): el taller de Valdehierro, el lavadero de los astilleros, la taberna del puerto, la quesería de Mendialde, la panadería de Errotabarri y la lavandería de Ibarbide (`MAPS.loc-<k>`). La puerta es la que ya está dibujada en la fachada, con su estilo, su tamaño y en su sitio (lo pidió el usuario): la animación se recorta de la propia base (`edificio-ladrillo-pu`, `edificio-marinera-pu` y `edificio-casco-pu`, en `puertas_neg` de `mundo.py`; los caseríos, con la suya), y la prueba comprueba que, cerrada, calca la fachada píxel a píxel. Sin alquilar, «Cerrado: SE TRASPASA». El rótulo de la calle sigue para alquilarlo y, ya tuyo, manda dentro.
- **Por dentro, con su atrezo** (arte a mano en `tools/sprites/a-mano/negocios.py`): el taller con el elevador y el coche subido, el foso con la escalera, el banco de trabajo, el compresor, los recambios y los neumáticos; los boxes de lavado, los aspiradores y la máquina de fichas; la barra, los barriles y las mesas de la taberna; la cuba, la prensa, la cámara de curación y el mostrador de la quesería; el horno de leña, la amasadora y los estantes del pan; las lavadoras, las secadoras y la mesa de doblar. En cada uno, su empleado (Iker, Unai, Pello, Antxon, Itziar e Idoia).
- **Se lleva desde dentro:** la caja (meter efectivo, las cuentas, reponer género, las mejoras y dejar el local), el género en su estante y la fregona.
- **Un negocio que funciona** (`NEGOCIO`, `neg_venta`, cada mañana en `recibos_dia`): vende su base × la limpieza (baja 5 al día; la fregona, una hora, la deja en 100) × las mejoras (+30 % cada una) × el género (sin género, al 30 %) ± 15 %, y entra en la cuenta como ventas, además de lo que laves por la caja. Dos mejoras por local (se ven dentro), que suben también el tope de la caja un 50 % cada una.
- **Dormir fuera de casa:** el cuartucho del taller, detrás de un tabique, con cama, mesilla, escritorio y armario (cambiarte de ropa); y el camastro de la nave, al fondo.
- **El almacén del club** (asociación, de presidente; `almC`): guardas cogollos y extracciones hasta 2 kg y los socios retiran 40 g al día a precio de dispensario.
- **Mercados que compran y venden** (`MERCADO`, `comprar_mercado`, `mercado_lista`): los clubs, Iñaki y la lonja tienen cada día tres variedades y dos extracciones (rosin, dry sift, ice, charas o static) con sus gramos; y compran varios lotes al día hasta su tope (los clubs, 200 g; Iñaki, su carga; la lonja, sus 500 g el día que carga).
- Prueba nueva `tests/negocios.gd` (284 comprobaciones; con `--pintar`, cada local por dentro y su puerta en la calle).

## 1.44.0 · 15 de octubre de 2026

El bajo de las setas entero (lo pidió el usuario: «los sprites y todo para crear el piso bajo, donde se cultivan, se secan, almacenan y se crean microdosis y comestibles»). Solo Godot (0.38.0), con `Datos.CAL`. Nada de método ni de dosis: lotes y cajas, como el resto del bajo.

- **Muebles nuevos** (`montar_setas`, `SETAS_PRO.x`), dibujados a mano en `tools/sprites/a-mano/bajo.py`:
  - el armario de almacén (3, 2), con sus tres baldas a la vista según lo lleno (`armS-<b>-<m>-<c>`);
  - la mesa de trabajo (7, 5), con la báscula y, si las tienes, la encapsuladora y los moldes (`mesaS-<e>-<m>`);
  - el deshidratador (8, 2), con setas y el piloto cuando está secando (`deshidS-<0|1>`).
- **Secar:** lo que recoges se tiende a secar (`S.setas.fr`).
  - En la malla del secadero tarda 3 días; con el deshidratador (90 €, de Txomin), 1.
  - Seco, pasa al armario al amanecer (`secar_setas`). El secadero y el deshidratador dicen cuánto se seca y qué día pasa.
- **Almacenar:** A en el armario lo abre por dentro (`vista_armario`, `rects_armario`): los botes de setas secas (uno por cada 50 g), las cajitas de microdosis y las cajas de comestibles.
- **La mesa de trabajo:**
  - con la encapsuladora (120 €), un lote de 10 g secos hace una caja de microdosis (1 h);
  - con los moldes (45 €), el lote más 6 € de chocolate hace una caja de comestibles (1 h 30).
- **Vender:** Txomin, en la puerta, compra las cajas: 140 € la de microdosis y 150 € la de comestibles. Sube el calor 2 por caja, y la redada se lo lleva todo.
- Prueba nueva `tests/bajo.gd` (45 comprobaciones; con `--pintar`, el bajo amueblado y el armario por dentro).

## 1.43.9 · 15 de octubre de 2026

El bajo de las setas a la vista (lo pidió el usuario: «que puedas entrar al bajo y veas las setas crecer»). Como el carro de esquejes, ya no es un menú. Solo Godot (0.37.9), con `Datos.CAL`.

- **Las baldas por dentro:** A en una de las tres estanterías del bajo abre la vista de las seis bandejas, dos por estantería, arriba y abajo (`vista_bajo`, `elegir_bajo`, `rects_bajo`). Se mueve con las flechas. A abre lo de las bandejas (pulverizar, recoger o tirar) y después vuelve a las baldas; B cierra.
- **Se ven crecer:** cada bandeja está dibujada a mano por rectángulos (`_bandeja_seta`).
  - El micelio blanco cubre el sustrato día a día y hora a hora (`t_seta`).
  - Después salen los primordios, los tallos y los sombreros, que se abren; cada seta va a su ritmo.
  - Las gotas de la tapa dependen de la humedad, y se ve lo contaminado (verde) y lo seco.
  - Las setas son genéricas, sin especie ni método.
- **La elegida, en grande:** a la derecha, con la barra de humedad y la del ciclo (colonizar → fructificar). El texto dice la fase, el % de micelio o de setas, el día de 10 y la humedad.
- Prueba nueva `tests/setas_vista.gd` (26 comprobaciones; con `--pintar`, las capturas día a día).

## 1.43.8 · 15 de octubre de 2026

Dónde está el bajo de las setas (lo pidió el usuario: «no existe mapa y sitio del bajo de las setas»). El bajo ya estaba (Ibarbide → el callejón junto a GROW IBARBIDE → la Kale Zaharra → la puerta gris de Txomin), pero nada en el juego decía dónde. Solo Godot (0.37.8), con `Datos.CAL`.

- **SMS de Julen:** con Ibarbide abierta (cap. 4, `SETAS.ch`) y el bajo sin alquilar, una vez (`S.flags.setasSms`), el sitio y cómo se llega (`SETAS_SITIO.sms`; se guarda en los SMS del móvil).
- **MÓVIL → Mapa:** al elegir Ibarbide, la línea del bajo de las setas (`SETAS_SITIO.mapa`, `desc_mapa` en `croquis.gd`).
- **El cartel de la Kale Zaharra** (8, 10) añade dónde está la puerta del bajo (`SETAS_SITIO.cartel`).
- Prueba nueva `tests/setas_sitio.gd` (23 comprobaciones: mapas, puertas, que se llega andando de la parada a Txomin y a la puerta, el SMS, el mapa y el cartel, y nada sin `Datos.CAL`).

## 1.43.7 · 15 de octubre de 2026

Las extracciones se venden donde los cogollos (lo pidió el usuario: «las extracciones se deberían de poder vender al por mayor, en clubes y donde se pueda vender cogollos»). Solo Godot (0.37.7), con `Datos.CAL`.

- **Al por mayor:** Iñaki y la lonja de Puerto Viejo te compran también las extracciones que llevas encima, desde 10 g (`VENTA_EXTR.min`), a la mitad de lo que pagan los catadores en la calle (`precio_rosin` × el `px` de cada extracción × `VENTA_EXTR.mayor`; la lonja, con su 15 % más). La carga del día cuenta en gramos de flor (1 g de extracción = 5 g de flor, `ROSIN.rend`), y el calor también.
- **En los clubs:** el lote del día puede ser una extracción, de 10, 25 o 50 g (`VENTA_EXTR.club_g`), a tres cuartos del precio de la calle (`VENTA_EXTR.club`).
- **El dispensario de la asociación:** se le puede dejar una extracción; los socios retiran 5 g al día en vez de 20 (`VENTA_EXTR.dia`).
- En la calle siguen comprándolas los catadores, como antes. El curado cuenta en todos los precios (`calidad`).
- Prueba nueva `tests/extr_venta.gd` (27 comprobaciones).

## 1.43.6 · 15 de octubre de 2026

El camarote de arriba, de almacén (lo pidió el usuario: «habilitar el camarote de arriba, el piso de arriba, como almacén», con «botes más grandes de cristal con bóvedas de humedad»). Solo Godot (0.37.6), con `Datos.CAL`.

- **La obra** (tienda online → El camarote: almacén, con tarjeta, llega al día siguiente): habilitar el camarote, 3.500 €; la escalera escamoteable baja en el piso entre la carpa A y la B, debajo de la ventana (`escaleraC` en (9, 2), se usa desde (9, 3); ORDENAR no deja nada ahí, `reserva_orden`, y lo que estaba se recoloca).
- **Arriba** (`MAPS.camarote`, 10 × 6): tarima de pino, techo abuhardillado con dos ventanas de tejado, murete de pladur, deshumidificador y la trampilla para bajar.
- **Estanterías de tarros de 10 L** (180 €, hasta 4): 6 tarros de cristal de 290 g cada una (`CAMAROTE.est`, `cam_cap`). Curan los lotes como los tarros de Kiko, sin necesitarlos.
- **Sobres de humedad al 62 %** (36 € la caja de 12 sobres de 67 g): un sobre por tarro dura 60 días (`CAMAROTE.dura`); con sobres, lo curado se afina en 14 días (`af`): +10 % en todas las ventas (`calidad`). Se gastan por tarros ocupados al día, con aviso al acabarse.
- **La vista por dentro** (CAMAROTE, como la caja y la nevera): los tarros de 10 L por estante, GUARDAR, la ficha con curado y afinado (`items_almacen("cam")`, `rects_almacen`, `_guardar_cam`).
- **La redada** se lleva lo del camarote: el desván no está escondido como la caja.
- Arte a mano en `tools/sprites/a-mano/camarote.py` (casillas, estantería, escalera, deshumidificador) y `almacen.py` (el fondo del camarote, el tarro de 10 L y lo de dentro). Prueba nueva `tests/camarote.gd` (70 comprobaciones).

## 1.43.5 · 15 de octubre de 2026

El APK también para móviles de 32 bits (lo pidió el usuario, tras la revisión de Gemini). Solo Godot (0.37.5).

- `export_presets.cfg`: `armeabi-v7a` además de `arm64-v8a`; el APK pasa de 52 a 75 MB. Firma v1/v2/v3 verificada.
- De la revisión de Gemini, lo demás ya estaba bien: el atlas y la vista C se leen con `load_png_from_buffer` (por eso `importer="keep"`), las fuentes `.woff2` las carga `FontFile.data`, `icono/` y `musica/` los genera `godot:apk`, los `.json` van por `include_filter`, los tests se excluyen, las licencias OFL tienen que ir y `libc++_shared.so` es de la plantilla oficial.

## 1.43.4 · 15 de octubre de 2026

Exportar e importar la partida, más escondidos (lo pidió el usuario). Solo Godot (0.37.4), con `Datos.CAL`.

- En OPCIONES ya no salen EXPORTAR PARTIDA ni IMPORTAR PARTIDA: van en COPIA DE SEGURIDAD, la última fila antes de VOLVER (`copia_seguridad` en `juego.gd`); en el título, solo importar. Siguen ahí para pasar la partida a otro móvil.
- Prueba nueva `tests/copia.gd`.

## 1.43.3 · 15 de octubre de 2026

Cada nombre con su muñeco (lo pidió el usuario: «los nombres de chica tienen que ir con personajes chica, y los chicos lo mismo»). Solo Godot (0.37.3), con `Datos.CAL` (las pruebas contra el HTML, como antes).

- **Los presidentes de los clubs:** Xabier (Itsaso) y Eneko (Kalea) salían con muñeco de chica y Rosario (La Fundición) y Nagore (Ensanche) con muñeco de chico; ahora Xabier de traje, Eneko de chico, Rosario la señora del moño gris y Nagore la de la melena (`GENERO.look`).
- **Bixente** (Mendialde), con muñeco de chico.
- **La agenda:** el nombre que le pones a un cliente de la calle es del sexo de su muñeco (`nombre_fijo`); y la chica que compra caro es la PIJA, y la del rosin, la CATADORA (`etiqueta_ct`).
- **La nave:** cada navero y quien cuida las madres sale con un muñeco de su sexo (Jaione, Edurne, Amaia… de chica; Mikel, Koldo… de chico; `look_genero`).
- **Yolanda**, la rival del Ensanche, ya no sale con barba (`look_rival`).
- **Los clubs:** en La Fundición y en el Ensanche quien está en la puerta es una mujer: «la encargada» en los textos (`con_encargada`, `GENERO.enc`), y las socias que hablan en el club salen como SOCIA.
- Prueba nueva `tests/generos.gd` (417 comprobaciones).

## 1.43.2 · 15 de octubre de 2026

Lo que cuesta tener un vehículo (lo pidió el usuario: «los coches y la moto sirven para no pagar el autobús para ir de pueblo a pueblo; el gasto es la gasolina, eso sí. Gasto al año de seguro y más cosas, igual al mes o por cierto uso de distancia»). Solo Godot (0.37.2).

- **Sin billete:** con tu vehículo, de parada en parada no pagas autobús, solo la gasolina del tramo (como en la 1.43.0).
- **El seguro, al año** (`seguro_anio`, `CONCE.anio`): se paga el año entero al firmar y se renueva domiciliado cada 365 días. Sin saldo, devuelto y, pasada la gracia, anulado, como antes.
- **El impuesto de circulación** (`CONCE.v[k].ivtm`, `S.coches[k].iv`): un recibo al año, domiciliado, desde el día de la entrega, según la potencia fiscal y con cuotas de ayuntamiento de hoy: 9 € la moto, 62 € el utilitario, 128 € la berlina y 232 € el superdeportivo. Sin pagar, devuelto y, pasada la gracia, por apremio con un 20 % de recargo (`CONCE.recargo`), cobrado de la cuenta, de lo que llevas y de la caja.
- **El taller, por km** (`kilometros`, `S.coches[k].km`): cada viaje suma sus km y, al pasar cada tramo, el taller cobra con su SMS:
  - la revisión (aceite y filtros): la moto cada 6.000 km (120 €), el utilitario y la berlina cada 15.000 (220 € y 320 €) y el superdeportivo cada 10.000 (1.600 €);
  - los neumáticos: la moto cada 12.000 km (160 €), el utilitario cada 40.000 (300 €), la berlina cada 35.000 (480 €) y el superdeportivo cada 15.000 (2.200 €).
- La ficha de cada vehículo dice lo que cuesta al año y por km; el seguro y el impuesto salen en la banca y en el calendario; al venderlo, sus km.
- `cobra` admite el campo de la fecha (`f`, «r» por defecto), para llevar dos recibos en el mismo vehículo.
- **Pruebas:** `tests/concesionario.gd`, 94 comprobaciones (el seguro al año, el impuesto y su apremio, los km y el taller a los 15.000 y a los 40.000).

## 1.43.1 · 14 de octubre de 2026

Vehículos de juguete y ruedas con llanta (lo pidió el usuario: «cuando está montando en la moto parece una bici», «no haría los coches tan realistas porque son demasiado grandes; debe ser un estilo y una escala lógica para con el personaje», «muy finas las ruedas de la moto; en sí son finas todas las ruedas, sin llanta casi»). Solo Godot (0.37.1).

- **La moto, un scooter:** gordito, con el culo redondo, el escudo azul curvo, el piso tapado, el guardabarros, los espejos y las ruedas pequeñas y gordas. Vas sentado: se te ve de la cadera para arriba (`VEHICULOS.moto`: `sube` 3, `corta` 25).
- **Los coches, de juguete:** más cortos y redondos, con la burbuja de la cabina, el techo redondo, los faros redondos y los pasos de rueda. Del tamaño del protagonista sentado, no de un coche de verdad.
  - El utilitario y la berlina con techo: se te ve la cara por el parabrisas. La visera de la gorra ya no se sale del cristal: con `cabina`, `_en_cabina` en `pinta.gd` solo pinta al protagonista por dentro de la cabina.
  - El superdeportivo, descapotable, con el parabrisas más bajo para que se te vea la cara de frente.
- **Ruedas gordas y con llanta** en todos los vehículos (`rueda_lado`, `rueda_frente` en `vehiculos.py`): contorno, goma y llanta clara con el buje y los radios que giran. De frente, la banda de goma más ancha con su dibujo. También en la bici y el patinete.
- **Pruebas:** en `tests/pantallas.gd`, la calle con la bici y con el patinete ya no son las del HTML congelado: lo que cambia tiene que quedarse dentro de la celda del vehículo (32 × 32) y todo lo demás, igual (`RUEDAS`).

## 1.43.0 · 14 de octubre de 2026

Ventanas centradas, el concesionario del barrio y las bandejas de clones de la nave (lo pidió el usuario: «esos pop-up o pestañas tienen que estar centradas como la nevera y la caja fuerte», «abren un concesionario en el barrio y puedes comprar una moto, un coche sin más, uno de gama media y un superdeportivo ya cuando tengas mucho dinero, precios realistas y todas las mecánicas realistas, espacio y lugar del concesionario con el atrezo, los coches y vehículos en venta», «en la nave debería haber bandejas de clones también, ¿no?»). Solo Godot (0.37.0).

- **Ventanas centradas** (`croquis.gd`: `LIBRE`, `centro_y`, `origen_mapa`/`origen_cal` con el alto libre; `alto_libre` en `ui.gd`):
  - El calendario y el mapa del móvil van centrados como la nevera y la caja: a lo ancho y, a lo alto, en lo que deja el cuadro del texto, sin que lo pise.
  - El mapa ya no lleva pestaña con el nombre encima del croquis, y sus textos son más cortos (como mucho tres marcas en el calendario: «y N más»).
  - El cuadro del texto ya no sale gigante la primera vez (se recoloca en el fotograma siguiente).
- **AUTOS RIBERA, el concesionario** (`D.CONCE`; `montar_alto` en `mundo.gd`; `talk_conce`, `comprar_coche`, `vender_coche`, `asegurar_coche`, `conce_dia`, `conducir`, `tramo`, `control_trafico` en `trama.gd`):
  - Abre en el barrio alto, al lado de la asociación, desde el capítulo 5 y con 20.000 € entre efectivo y cuenta. Avisa por SMS. Antes, el barrio alto está como siempre.
  - Por fuera: fachada con dos escaparates, el rótulo, la puerta de cristal de dos hojas, la acera y dos banderolas. Por dentro (18 × 10): suelo de baldosa, la pared con la franja azul, el rótulo, los precios, la cafetera, el expositor de catálogos, los neumáticos, plantas, la mesa de Arantxa (la comercial) con su ordenador y un cliente mirando.
  - A la venta, a precios de hoy con IVA: scooter de 125 cc (3.490 €), utilitario (15.900 €), berlina de gama media (34.500 €) y un superdeportivo de motor central (245.000 €). Todo el arte es propio y sin marcas.
  - Aparte, el impuesto de matriculación por emisiones (0 % hasta 120 g de CO2/km, 4,75 %, 9,75 % y 14,75 % desde 200 g, sobre el precio sin IVA; la moto, exenta) y 300 € de gestoría y placas.
  - En efectivo, como mucho 1.000 € (Ley 11/2021); el resto, por transferencia desde la cuenta.
  - Se entrega a los días de matricularlo (la moto en 2, el utilitario en 5, la berlina en 7) y el superdeportivo, bajo pedido, en 30. El superdeportivo, además, sube el calor: en el barrio se habla.
  - El seguro (de 190 € al año la moto a 4.900 € el superdeportivo) va domiciliado cada mes y sale en la banca y en el calendario. Sin saldo, el recibo se devuelve y, pasada la gracia, la póliza se anula.
  - Con un vehículo, en cualquier parada de autobús eliges «¿Cómo vas?»: vas a cualquier hora, sin esperar, en menos tiempo que el autobús, y pagas la gasolina por los km de cada tramo y el consumo del vehículo (1,60 €/l).
  - A veces hay control de tráfico (el superdeportivo, el triple). Sin seguro: 1.500 € de multa y el vehículo a la grúa hasta que lo asegures. Con algo encima, si te registran, te lo requisan con su multa.
  - Se puede revender: pierde un 20 % al salir del concesionario y un 1,2 % cada mes, hasta el 30 % de lo que valía. Lo pagan por transferencia.
  - La moto, además, se lleva en la calle: vas montado, más rápido que en bici. No se vende en la tienda online.
- **Los coches por la calle, a escala de juguete** (lo pidió el usuario: «este rollo de que el coche sea más bajo que el personaje mola, aunque no van a ser todos descapotables, con lo que habría un conflicto con el personaje y el techo del vehículo»; `VEHICULOS.utilitario`/`berlina`/`deportivo` con `sube` negativo y `corta`, `_pj` en `pinta.gd`):
  - El utilitario, la berlina y el superdeportivo también se llevan por la calle, más bajos que el protagonista de pie, y con el mejor que tengas (el superdeportivo, la berlina, el utilitario y la moto, por ese orden). El que está en la grúa, no.
  - El utilitario (blanco) y la berlina (gris) llevan techo: el protagonista va sentado dentro, de la cintura para arriba, y se le ve la cara por el parabrisas, con dos reflejos en el cristal; de espaldas, la nuca por la luna de atrás.
  - El superdeportivo (rojo) es descapotable: la cabeza y los hombros asoman por encima del parabrisas bajo, con el respaldo detrás y el alerón.
  - Cuanto más caro, más rápido (y con B, aún más).
- **Las bandejas de clones de la nave** (`S.nave.bc`; `corta_bandeja`, `bandejas_listas`, `bandejas_nave` en `trama.gd`):
  - Un carro con dos baldas, sus tubos T5 y sus bandejas con tapa, contra la pared, entre el secadero y el escritorio.
  - Antes de pasar cada mesa a 12/12, quien la cuida le corta 24 esquejes y los pincha en una bandeja. Echan raíces en un día (al ritmo del juego, como las mesas) y, al cosechar, la mesa vuelve a empezar con ellos.
  - Con A, el carro te enseña cada bandeja: de qué mesa es, la variedad y si ya tiene raíces. Las enraizadas también se pueden plantar a mano en una mesa vacía.
  - El carro se ve más o menos lleno según las bandejas.
- **Arte** (todo a mano y propio): `tools/sprites/a-mano/concesionario.py` (la fachada, el suelo y la pared, el rótulo, los precios, los neumáticos, los catálogos, la cafetera, las banderolas, la mesa, los cuatro vehículos de exposición y el carro de bandejas) y la moto y los tres coches (atrás y delante, en tres direcciones) en `vehiculos.py`.
- **Pruebas:** `tests/concesionario.gd`, 78 comprobaciones: los precios, el impuesto, la apertura, el edificio y su vuelta atrás, que se llega a todo, la compra con el tope de efectivo, la entrega, el seguro (cobrado, devuelto y anulado), el viaje, el control, la grúa, la reventa, el superdeportivo, la moto y los coches en la calle, las bandejas de clones y los renders. `tests/calendario.gd` comprueba el centrado (44 con los renders).

## 1.42.0 · 14 de octubre de 2026

El calendario de verdad, el mapa de la comarca y el juego en WordPress (lo pidió el usuario: «que empiece el juego el 20 de abril de 2026, y de ahí se van sumando días; 7 días son 1 semana; haz todos los días del mes y del año», «un mapa donde se vean todos los pueblos, no detalladamente pero modo croquis texturizado» y «convierte el juego en un plugin para WordPress como este, actualizado»). Solo Godot, 0.36.0.

- **El calendario** (`datos.gd`: `CAL`, `CAL0`, `fecha`, `dia_de`, `fd`, `fd_corto`, `fd_hud`, `fd_larga`):
  - El día 1 de la partida es el lunes 20 de abril de 2026. Cada día suma uno: semanas de lunes a domingo, meses con sus días (30, 31, 28 y 29 en los bisiestos) y años.
  - El HUD, el menú START y el móvil dicen el día de la semana y la fecha («LUN 20 ABR · 08:00»).
  - Los plazos, los recibos, los encargos, las primas, la asamblea, los esquejes, los logros y la banca dicen la fecha («antes de que acabe el 1 de mayo»). Si cae en otro año, lo dicen también.
  - El mes del clima de la sala es el del calendario (`Cultivo.mes_de`).
- **El calendario en el móvil** (MÓVIL → Calendario; `elegir_cal`, `marcas_cal` en `trama.gd`; `rects_cal`, `desc_cal`, `mueve_cal` en `croquis.gd`):
  - Muestra la hoja del mes, de lunes a domingo, con hoy en amarillo, los días pasados apagados y los domingos en rojo.
  - Marca los días señalados: el plazo de Don Baltasar en rojo, los recibos en azul, los encargos en verde y la asamblea en morado. Debajo salen con su texto.
  - Con las flechas cambias de mes.
- **El mapa de la comarca** (MÓVIL → Mapa; `elegir_mapa` en `trama.gd`; `croquis.gd`):
  - Es un croquis en papel con su grano: el mar con olas, la costa, la ría de Ribera Verde con las grúas de los astilleros, los montes de Mendialde, bosques, los campos y el molino de Errotabarri, las chimeneas de Valdehierro, el muelle de Puerto Viejo y la cuadrícula del Ensanche de Ibarbide.
  - Lleva las líneas de autobús a trazos desde Ribera Verde, con sus minutos. Los pueblos sin línea todavía salen en gris.
  - Marca dónde estás con una chincheta.
  - Con las flechas eliges un pueblo y te dice qué hay y cuánto cuesta el autobús.
  - La fuente de letras de 3 × 5 y todo el dibujo son propios.
- **Pruebas:**
  - `tests/calendario.gd`, 35 comprobaciones: el 20-4-2026 lunes, semanas de 7 durante 800 días, el 1 de mayo, el año nuevo, el 29 de febrero de 2028, el mes del clima, los textos, el calendario y el mapa dentro de la pantalla, los pueblos cerrados en gris y los renders.
  - Las pruebas contra el HTML congelado (historia, C1, capas y pantallas) ponen `Datos.CAL = false` y siguen como antes: «día N» y un mes por día.
  - `historia.gd` quita las dos filas nuevas del móvil (`NUEVO_MOVIL`).
- **La nave con opción a compra** (lo pidió el usuario: «cuando seas presidente de la asociación del barrio, alquilas con opción a compra la nave, por la tranquilidad; cada mes te da la opción de comprarla a tocateja, a un precio realista»). Está en `opcion_nave`, `comprar_nave`, `resto_nave`, `gastos_nave` y `nave_alquiler` (`trama.gd`), con los datos en `NAVE.compra`.
  - Siendo presidente, Arrieta te ofrece la opción. El día 1 de mes manda un SMS y, en la nave, sale «Opción a compra».
  - El precio es de 220.000 € por 320 m² en el polígono, unos 690 €/m². El alquiler de siempre, 60 € al día, son unos 1.800 € al mes (5,6 €/m²).
  - La prima es de 10.000 €, por transferencia, y se descuenta. La mitad de cada alquiler va a cuenta. El precio no se mueve.
  - Los 7 primeros días de cada mes puedes comprarla a tocateja con lo que falte más un 5 % de gastos (transmisiones, notario y registro), por transferencia desde la cuenta. Te devuelven la fianza.
  - El primero de mes, Arrieta manda un SMS con lo que queda. El calendario marca cuándo se puede comprar.
  - Comprada, no hay alquiler, ni recibo, ni cerradura que cambiar. Si dejas la nave antes, pierdes la opción.
  - Prueba: `tests/compra.gd`, 26 comprobaciones.
- **WordPress:** el plugin `landrace-hunters` 1.3.0 (`wordpress/`, `tools/wordpress.js` → `descargas/landrace-hunters-1.3.0.zip`).
  - Sirve la versión web del juego Godot de hoy (motor 4.3 sin hilos y el `index.pck` de esta versión, con la música).
  - Sigue igual que el plugin 1.2.0: dirección propia a pantalla completa, el atajo `[landrace_hunters]`, instalable como app y el panel de ajustes.

## 1.41.0 · 14 de octubre de 2026

La nave, por ciclos de cultivo, y la caja fuerte con los tarros que se llenarían de verdad (lo pidió el usuario: «el cultivo en la nave no funciona por ciclos; es muy importante que sea realista, también en el visor de la caja»). Solo Godot, 0.35.0.

- **Cada mesa, un ciclo entero** (`nave_dia`, `prog_mesa`, `cosecha_mesa`, `dias_mesa` en `trama.gd`):
  - Los clones de la madre entran en la mesa enraizando (`NAVE.clon`, 0,12, como los esquejes del piso). Crecen a 18/6 y florecen a 12/12 al ritmo de su variedad: 1/d por mañana, como las plantas del piso. La Skunk #1 tarda 3 días (unas 10 semanas reales); una sativa como la Kali Mist, 4.
  - Las fases salen del ciclo (`fase_mesa`): esquejes enraizando, vegetativo (18/6), floración (12/12) y cogollos engordando.
  - Al acabar, el navero corta la mesa entera y la cuelga en el secadero. Luego vuelve a empezar con los esquejes que sacó antes de pasarla a 12/12 (`Me.n`, el ciclo).
  - Sin navero, la mesa no avanza.
- **La cosecha, con cifras reales:**
  - El cálculo: los vatios de los focos × los g/W de cada luz (`FOCO_NAVE.w`, `gpw`), por la variedad y el fenotipo, el cuidado del navero, el riego y el calor.
  - Los focos: LED de barras 2 × 720 W a 0,85 g/W, como el LED 720 del piso; sodio 2 × 600 W a 0,55; cerámica 4 × 315 W a 0,7.
  - Una mesa de LED con la Skunk #1 da unos 1,4 kg por ciclo.
  - El abono cuenta por los días del ciclo que lo tuvo (`Me.am`, `Me.ao` de `Me.dn`).
  - Antes, cada mesa daba 20 g al día para siempre.
- **El secadero:** lo cortado cuelga `NAVE.seca` (1) día secándose (`Me.h`). A la mañana siguiente pasa a lo que se descuelga, con el día de la cosecha para el curado.
  - Mientras se seca, no se puede descolgar ni replantar la mesa.
  - La redada también se lo lleva.
- **Textos:**
  - Cada mesa y el escritorio dicen la fase, cuántos días faltan para la cosecha, el ciclo y lo que cuelga.
  - El navero explica cómo trabaja, y su ficha, cuánto da la cosecha con su cuidado.
  - El sodio ya no dice «más gramos»: da menos por vatio que los LED.
- **La caja fuerte, por tarros de verdad** (`items_almacen`):
  - Cada lote ocupa los tarros que llenaría: de 4 L, `ALM.tarro` = 115 g sin aplastar. 300 g son tres tarros (115 + 115 + 70), y cada uno se ve lleno a su nivel.
  - El texto dice en cuántos tarros va y cuánto lleva el elegido. Sacar sigue sacando el lote.
- **Las mesas de antes** (por días, sin ciclo) siguen igual hasta la primera mañana: entran en el ciclo casi al final y se cosechan.
- **Pruebas:**
  - `tests/nave.gd` (32 comprobaciones, en la batería): plantar, las fases día a día, la cosecha contada aparte, el secado, descolgar, el abono entero y a medias, sin navero, sodio < cerámica < LED, la sativa más larga, la mesa de antes, la redada con lo colgado y los tarros de la caja. Con `--pintar`, la caja llena.
  - La historia compara con el HTML congelado sin la parte de la nave de antes (`NAVE_DESDE`, `NAVE_R`, `PLANTA_NUEVA`, `SODIO_ANTES`). Esa parte la comprueba ahora con las cifras nuevas.
  - Las PNG de `caja-dentro` y `caja-guardar` de `tools/ref/pantallas/` son ya de Godot.

## 1.40.1 · 14 de octubre de 2026

Los esquejes de las bandejas, esquejes de verdad (lo pidió el usuario: «así es solamente una hoja; eso no es un esqueje»). Solo Godot, 0.34.1.

- **`CLON`, de 13 × 12 a 15 × 15:** el tallo largo, dos hojas de cannabis abiertas a los lados con sus peciolos, el brote de arriba y dos brotes en el tallo, como la referencia.
- **Las bandejas, sin el hueco de antes:** la tapa, encima de los esquejes, y las filas de tacos a 22 px para que quepa el esqueje entero; el carro mide lo mismo.

## 1.40.0 · 14 de octubre de 2026

El carro de esquejes, a la vista (lo pidió el usuario: «que no sea un menú; que se vea la bandeja, una arriba y una abajo»). Solo Godot, 0.34.0.

- **El carro por dentro** (`rects_carro`, `elegir_carro` en `trama.gd`; `pinta.gd` lo dibuja con `CARRO_V`): el carro con sus patas y ruedas y dos bandejas, la de arriba y la de abajo, cada una con su tubo T5, su tapa transparente y 12 alvéolos negros (6 × 2) con su taco de turba. Los 24 tacos se llenan por orden y cada esqueje sale en el suyo, dibujado a mano a 1 px: el tallo y una hoja de cannabis de 7 dedos con su nervio (`CLON`, `_esqueje`, `_taco`; en el propagador, `CLON_MINI`), del color de hoja de su variedad; el que está en su último día, amarillento (lo pidió el usuario al verlos: «eso no parecen clones de cannabis»).
  - Flechas para elegir el taco (`mueve_carro`), A para usarlo y B para cerrar; abajo, el texto del elegido (`desc_carro`).
  - A la derecha, el elegido en grande (`CLON_G`, 48 × 40, de `tools/sprites/a-mano/esqueje.py`; con la imagen de referencia del usuario): el tallo largo, cuatro hojas de cannabis de 7 dedos —las de atrás en sombra— y dos brotes, en su taco de turba suelto, con las raíces asomando por debajo según los días que lleva (`RAICES`); debajo, una barra con los días que le quedan y el propagador con los esquejes que esperan.
- **A en un taco vacío pincha** los del propagador (los mismos textos de antes: los que caben y los que se quedan); **A en un esqueje**, nombrarlo o tirarlo, como antes. Sin menú.
- **La cruceta, más ergonómica** (lo pidió el usuario: «más espaciadas las flechas del cuadrado del medio»): cada flecha es una tecla suelta con sus cuatro esquinas redondas, separada del cuadrado del medio por un hueco (`CRUZ_HUECO`, 0,16 del brazo, en `ui.gd`); el cuadrado del medio, redondeado y con su borde. La zona de toque no cambia: la flecha sale del ángulo desde el centro.
- **Pruebas:** `tests/carro.gd`, sin el HTML (24 comprobaciones: la rejilla y sus bordes, el dibujo de los 24 tacos, el marco del elegido, el del último día, todo dentro de la pantalla, pinchar, el carro casi lleno, tirar un esqueje, el taco vacío sin propagador; con `--pintar`, cuatro capturas).
  - La historia compara con el HTML congelado sin el texto ni el menú del carro de antes (`CARRO_FUERA`; el taco se elige con `gancho_carro`).

## 1.39.0 · 14 de octubre de 2026

La nevera, a tamaño de nevera (lo pidió el usuario: «cómo se van a poder meter solo 200 g en una nevera»; eligió la opción B). Solo Godot, 0.33.0.

- **La nevera de serie, 1 kg** (`NEVERA.g` en `datos.json`; antes, 200 g).
- **Arcón congelador en la tienda online:** 320 €, con tarjeta. Llega al día siguiente y lo dejan enchufado al lado de la nevera: caben 5 kg más (6 kg en frío).
  - Como la caja empotrada, no es un mueble aparte: se abre desde la nevera, que lo cuenta todo (`nevera_cap`, `S.nevera.arcon`: el día de llegada en negativo mientras está pedido, 1 en casa).
  - La redada vacía la nevera, pero el arcón se queda.
- **Botes de 40 g** (`NEVERA.bote`): lo que se ve dentro de cada bote ya no depende del tamaño de la nevera.
- **Pruebas:** `tests/nevera.gd`, sin el HTML (23 comprobaciones: 1 kg de serie, la fila de la tienda, sin dinero no se pide, cobro, llegada al día siguiente, 6 kg y el aviso, en casa, redada y partida guardada).
  - La historia compara con el HTML congelado sin la fila nueva de la tienda (`NUEVO_TIENDA`).
  - Las referencias de `nevera-dentro` y `nevera-guardar` pasan a ser las de Godot, con la nevera de 1 kg y los botes de 40 g.

## 1.38.0 · 14 de octubre de 2026

Cada extracción se ve mientras se hace (lo pidió el usuario: «que sea visual»). Solo Godot, 0.32.0.

- **Encima de la barra, la escena del paso** (`escena_extr.gd`, 160 × 76). Las máquinas son las del piso (`extraccion.py`), con sus colores y sus piezas, a 3 o 4 veces su tamaño, y se mueven como en el proceso de verdad. Abajo, a la derecha, un punto por paso: el de ahora, en verde.
- **Ice-o-lator en lavadora:** la lavadora de carga superior, con la cuba azul translúcida.
  - Al cargar, entra el agua con hielo y el termómetro marca la barra (por debajo de 4 °C).
  - En el lavado, a baja velocidad, los cogollos y los cubitos dan vueltas dentro, a un lado y al otro, con espuma; la lavadora tiembla y su luz verde parpadea.
  - En el reposo, la manguera desagua al cubo de las bolsas.
  - Al recoger, cada bolsa (120, 90 y 73) sube, escurre y deja la resina en el fondo, y pasa al tamiz de secar.
- **Ice-o-lator a mano:** el cubo de 20 L con las bolsas colgadas del borde, abierto por delante.
  - El hielo flota y el termómetro está a 1–3 °C.
  - La pala de madera remueve 15 minutos, con su reloj de cocina.
  - Se saca cada bolsa, de la de trabajo (220) a la fina; escurre y la resina va con la cuchara al cartón.
  - Al final, se desmenuza con el colador y se seca al aire del ventilador.
- **Dry sift:** el bastidor de madera con la seda (el de los tamices del piso).
  - Los cogollos desmenuzados saltan encima mientras las manos lo menean.
  - El polen cae al papel de cocina de la mesa: verdoso en el de 220, dorado en los finos.
  - El montón crece, la malla se cierra en cada paso y los tamices que quedan esperan apilados.
  - En el último paso, la tarjeta lo junta.
- **Rosin:** la prensa de palanca roja con sus planchas.
  - Al precalentar, la luz parpadea y el brillo es la barra.
  - Al apretar, la palanca baja despacio, la bolsa se aplasta y el rosin sale por los lados del papel.
  - Al soltar, el papel sale con el charco y se recoge con la herramienta.
- **Charas:** las palmas frotan la cola de la planta viva, en el monte, y se van oscureciendo. Después se rasca la resina y se amasa la bola.
- **Hachís prensado:** el kief envuelto en papel, tibio en la misma prensa. Al apretar se vuelve una placa marrón.
- **Moonrock:** el rosin se funde en su bote sobre la placa. El cogollo se baña con las pinzas, se reboza en el kief del cristal y se seca en la rejilla.
- **Static:** la máquina negra con su bandeja, las guías y la pantallita.
  - La flor congelada se tamiza a la bandeja.
  - La placa se carga con el paño y saltan chispas.
  - La altura de la placa es la barra: lejos, no sube nada; a su altura, suben las cabezas; demasiado cerca, sube también la hoja.
  - Al final, la tarjeta rasca la placa.
- El proceso se ha mirado en guías de extracción sin disolventes (agua con hielo a 1:1 y por debajo de 4 °C, 15–20 minutos suaves, reposo y bolsas de la gruesa a la fina; tamices de seda y flor congelada; papel de horno y presión poco a poco; carga estática; charas de la planta viva; moonrock bañado y rebozado).
- `extraer` pasa a `tiro_billar` la extracción y el paso (`TIRO.esc`, `paso`, `n`). El billar y las pantallas de antes no los llevan y no cambian.
- Prueba nueva, `tests/extracciones.gd`: en cada tipo y paso (28 escenas) comprueba que la escena se pinta y se mueve.

## 1.37.0 · 14 de octubre de 2026

Ordenar la casa, la asociación y la nave (lo pidió el usuario). Godot, 0.31.0.

- **La nevera, en su sitio.** De serie va entre la planta y el ordenador de la tía (2, 2), y abajo queda sitio para la esquina de los procesados. Con la tercera carpa montada, a su sitio de reserva (0, 6).
- **ORDENAR LA CASA** desde la mesa redonda, en cuanto se ha leído la carta: la nevera, la mesa redonda, las dos plantas, la mesa de manicurar, cada máquina de extracción, la tele, el PC gaming (con su silla), el sofá, el sillón, el carro de esquejes y la alfombra. Con las flechas se lleva, A la deja si cabe y B la devuelve a donde estaba. No cabe encima de otra cosa, en el hueco de una carpa ni cortando el paso (desde la puerta, a la cama y a todo lo que se usa); el motivo sale en el cuadro. La cama, la caja fuerte, el ordenador de la tía y lo de las paredes no se mueven.
- **ORDENAR EL LOCAL** en la asociación, siendo su presidente, desde una mesita: los sofás con sus socios, el billar con su jugador y la lámpara encima, la librería, la gramola y las plantas. El dispensario no se mueve.
- **ORDENAR LA NAVE** desde el escritorio: las cuatro mesas (con su foco, sus poleas y su trabajador) y el tanque del riego con el controlador y la máquina. La manguera sale del tanque por el pie de la pared y baja a cada mesa por el suelo libre, por el camino más corto. Una mesa o un tanque que la dejen sin camino no caben.
- La gente no se pisa: nadie se queda sin poder hablarle (desde al lado o por encima de un mostrador) y no se cuenta como paso libre; la planta de la entrada de la asociación se queda en su sitio de serie.
- Lo elegido se guarda en `S.coloca` (`12d-orden.js`: `ORDEN_P`, `posPieza`, `cabePieza`, `moverPieza`, `rutaRiego`, `mangueraNave`). Godot: `mundo.gd` (`pos_pieza`, `cabe_pieza`, `aplica_orden`, `ruta_riego`, `manguera_nave`) y `trama.gd` (`mover_pieza`, `ordenar`).
- Pruebas: un paso más en la historia (120) y tres pantallas (casa-orden, nave-orden y club-orden, 62).

## 1.36.2 · 14 de octubre de 2026

El taller de extracciones, contra la pared, y lo de dentro de los tarros y botes, como es de verdad (lo pidió el usuario). Godot, 0.30.2.

- **El paso, libre.** La lavadora, el cubo de mallas, la máquina de static y la mesa de manicurar (ahora en (4, 7)) van en fila contra la pared de abajo, a la izquierda de la puerta, y la prensa y los tamices, a la derecha (`MUEBLE_EXTR`): del salón y las carpas a la nevera y la cama se pasa por el medio sin rodeos.
- **Los cogollos, pelados o sin pelar.** Lo que se ve dentro de cada tarro depende del lote: manicurado (`alm-cog-p`: cogollos limpios, redondos y con más escarcha) o sin pelar (`alm-cog-s`: con las hojitas de azúcar asomando), siempre en el color de la variedad, con los pelos naranjas, y a cuatro niveles según lo lleno que está.
- **Cada extracción, la suya** (`alm-x-<tipo>`, cuatro niveles): el rosin fresco, ámbar y translúcido como savia, con su brillo; el rosin curado en frío, opaco y cremoso (badder); el tamizado en seco, un montón de arena rubia; el ice (bubble hash), arena rubia en grumos; el charas, bolas oscuras amasadas a mano, con el brillo de la grasa; el hash prensado, en placas marrones apiladas; el moonrock, cogollos bañados en aceite y rebozados en kief; y la static, un polvo finísimo, casi blanco.
- `tarro(…, den, k, v)` y `dentroLote` en `11m-almacen.js` (Godot, `_tarro` y `_dentro_lote` en `trama.gd`); arte a mano en `tools/sprites/a-mano/almacen.py`.
- Fuentes del aspecto: trimleaf.com (hash 101, tipos de hash), weedmaps.com (fresh press, cold-cure badder y jam), floraflex.com (cogollos manicurados o no), thebluntness.com (moon rocks) y la Junta de Control de la Marihuana de Alaska (dry sift); el charas y la static, por su descripción habitual.

## 1.36.1 · 14 de octubre de 2026

Los tarros y la nevera, más realistas (lo pidió el usuario). Godot, 0.30.1.

- Los tarros de cogollos (`alm-tarro`, `alm-tarro-s`): de cristal, con la tapa de rosca estriada más ancha que el cuello, los hombros y el culo redondos, el culo grueso y sus brillos. Por dentro, los cogollos apilados (`alm-cogos`: cada uno con su sombra, la escarcha arriba y algún pelo naranja, sobre el color de la variedad), la cima irregular (`alm-copa`) y la etiqueta de papel escrita a mano (`alm-etiqueta`), con el sello verde del curado.
- Los botes de los extractos (`alm-bote`): bajos, de boca ancha y culo grueso, con la tapa negra de rosca; en la nevera, lo vacío se ve blanco a través del cristal (`tarro(…, v)`).
- La nevera por dentro (`alm-nevera`): la junta de goma, el plástico blanco con las paredes en sombra y el fondo más frío abajo, el plafón con su luz, la rejilla del aire, las baldas de cristal con su canto, el perfil blanco, las guías y su sombra, los portaetiquetas y el visor de lo lleno que está como una pantalla.
- Todo a mano en `tools/sprites/a-mano/almacen.py`; Godot, `_tarro` en `trama.gd`.

## 1.36.0 · 14 de octubre de 2026

El curado sin pérdidas y con un 1 % más de THC, en la caja fuerte y en la nevera (adiós al arcón); tirar cogollos y extractos; los visores de la caja y la nevera dibujados, con GUARDAR y la ficha de lo que eliges; los minijuegos centrados; la mesa de manicurar; un mueble por cada extracción, con la lavadora y la máquina de static; las mallas 00; y las extracciones contadas como se hacen de verdad. Godot, 0.30.0.

- **Curar ya no corre prisa.** Lo que no está curado ya no pierde THC (tampoco lo que llevan tu plantilla o los vendedores). Con los tarros de Kiko, los cogollos se curan en la **caja fuerte** y los extractos, en frío, en la **nevera** (caben 200 g), en 2 días: pierden algo de agua, así que el THC sube un 1 % (no se crea THC: es el mismo en menos peso), y se venden un 15 % más caros.
- **Sin arcón.** Las cajas de al lado de la nevera ya no están: lo seguro es la caja de detrás del diploma (cogollos y dinero) y la nevera (extractos). Lo que no cabe al cosechar va a la caja fuerte y, si tampoco cabe, se queda encima. La redada se lleva la nevera y lo de encima (la caja, nunca); Darko, la mitad de lo de fuera y de la nevera; el gerente de la plantilla cosecha a la caja. En las partidas de antes, lo del arcón pasa a la caja (o encima, sin ella) y a la nevera, y el rosin que había en la caja, a la nevera.
- **Tirar productos.** Como las semillas: desde la MOCHILA, un lote de cogollos (con catar y analizar) o un extracto, la cantidad que quieras. El dinero, no.
- **Minijuegos centrados.** Las barras del billar y de las extracciones salen en el centro de la pantalla.
- **La mesa de manicurar.** Junto a las mesas de la tía, con las tijeras de punta fina, los guantes y la bandeja de rejilla: pela un lote de cogollos (medio minuto por gramo, como mucho 4 h) y se vende un 10 % más caro. El charas se frota aquí.
- **La caja fuerte, por dentro.** Dibujada a mano como el resto del juego: los fajos de billetes, el tarro de **GUARDAR** y los tarros de cogollos según lo llena que está, de más a menos THC; con las flechas eliges y con A sacas un tarro, guardas (todos los cogollos o un lote) o vas al menú del dinero.
- **La nevera, por dentro.** Abierta, con la fila de **GUARDAR** arriba (todos los extractos o uno) y un piso por tipo de extracción con sus botes, del de más THC al de menos; las filas corren en carrusel con las flechas, y con A sacas.
- **La ficha de lo que eliges.** Al lado de la caja y de la nevera, el tarro elegido en grande con su nombre, sus gramos, su THC, cuánto lleva curado y si está manicurado, en barras con iconos.
- **Un mueble por máquina.** Cada aparato se compra y, al tenerlo, se monta en el piso: la prensa de rosin en su mesita, los tamices de seda en su bastidor, el cubo con las bolsas de malla, la **lavadora de extracción** (900 €, desde el capítulo 4: una pequeña de carga superior, con la cuba de plástico azul; Ice-o-lator más limpio, con su barra al ritmo del motor) y la **máquina de static** (4.500 €, desde el capítulo 5: la placa cargada levanta las cabezas de la flor fría; su barra tiene la zona buena moviéndose). Cada una, con su minijuego.
- **Las mallas 00.** Escondidas en un arbusto de Mendialde: con ellas el dry sift lleva un paso más, la malla más fina, y sale menos pero más puro.
- **Las extracciones, como se hacen.** Los textos y los pasos de cada barra siguen el proceso real: el rosin con las planchas a 80-100 °C, la bolsa de 90-120 micras y la presión poco a poco; el dry sift con flor congelada de malla en malla (220, 160, 120 y 73 micras); el Ice-o-lator con hielo y agua a partes iguales por debajo de 4 °C, 15 minutos removiendo, reposo, bolsas de 220 a 73 micras y secado en frío; el charas frotado a mano de la planta viva; el hachís prensado del kief con calor suave; y la static, de la flor tamizada a la bandeja y la placa cargada a la altura justa.
- Arte a mano, sin el generador de sprites: la caja, la nevera, la ficha, los tarros, los botes, los fajos y los iconos de los visores en `tools/sprites/a-mano/almacen.py`; la mesa de manicurar, la prensa, los tamices, el cubo con las mallas, la lavadora (redibujada de carga superior, sin marcas) y la máquina de static en `tools/sprites/a-mano/extraccion.py`. Las partidas de antes: lo que había perdido no vuelve; desde hoy, nada se pierde.
- Igual en Godot. Tests: `npm test` 119/119 (paso nuevo: la caja y la nevera por dentro con GUARDAR, el curado en las dos, la manicura, la lavadora, la static y las mallas 00; la mochila y los extractos a salvo, sin arcón; el arcón de una partida vieja) y accesos 0 fallos; `test:arte` 29/29; Godot, historia 119 pasos, 59 pantallas (el piso con todas las máquinas, la caja y la nevera por dentro, las dos con GUARDAR elegido, y las barras de la static y la lavadora) y el ciclo.

## 1.35.0 · 14 de octubre de 2026

El dinero negro y el limpio; un local por pueblo para lavarlo; los recibos con su aviso; el billar a la bola 8; seis extracciones sin disolventes; la nave más real; y la pantalla de inicio nueva. Godot, 0.29.0.

- **El banco y el efectivo.** Ahora hay dos dineros: el efectivo de la calle (lo de siempre) y la cuenta del banco (empieza con 300 €). Con tarjeta, de la cuenta, se paga lo que deja rastro: la tienda online (muebles, vehículos y reformas), el banco de semillas del ordenador y los locales. En los cajeros (el barrio, Puerto Viejo, Valdehierro, el Casco Viejo y el Ensanche) sacas hasta 600 € al día e ingresas hasta 400 € de efectivo al día sin que el banco pregunte. En el móvil, BANCA: el saldo, los recibos que vienen y los últimos movimientos.
- **Un local por pueblo, para lavar.** El lavadero de los astilleros, la taberna de Puerto Viejo, el taller de Valdehierro, la quesería de Mendialde, la panadería de Errotabarri y la lavandería de Ibarbide: delante de cada uno, su cartel de «se traspasa». Los alquila un amigo de Don Baltasar, y solo cuando le has pagado lo bastante de la deuda (desde 3.000 € el primero hasta 30.000 € los de los pueblos y la ciudad). Fianza y recibo semanal, domiciliados; cada día metes en su caja hasta su tope de efectivo y a la mañana siguiente lo tienes en la cuenta como ingresos del negocio, menos los gastos e impuestos (del 10 al 15 %).
- **Los recibos, con su SMS.** La nave de Arrieta y el bajo de Txomin se pagan cada 7 días en efectivo (de lo que llevas y de la caja): te avisan dos días antes, y si no hay, vuelven al día siguiente; después cambian la cerradura. Los locales, domiciliados: el banco avisa, lo devuelve sin saldo y a los 3 días rescinde el contrato. Molina también avisa antes de que se acabe lo vuestro.
- **El billar, a la bola 8.** Una partida corta con la mesa a la vista (el tapete, las troneras y las bolas que quedan): en tu turno eliges el tiro (al hueco; al rincón, más difícil pero deja la blanca bien; o jugar seguro) y lo das en dos barras, la dirección y la fuerza. Si te pasas, la blanca se cuela y el otro juega con bola en mano. Cada rival juega distinto. Quien mete la negra con las suyas dentro, gana.
- **Seis extracciones, sin disolventes.** En la mesa del piso, además del rosin: el dry sift con los tamices de seda (60 €), el Ice-o-lator con agua y hielo (140 €), el charas a mano, el hachís prensado (del kief de los tamices o del hielo) y el moonrock, lo más difícil (un cogollo bañado en rosin y rebozado en kief). Cada una es una tanda de barras: cuantas más en el verde, más rendimiento y más THC, con cifras reales (el dry sift saca un 10 % de la flor, el hielo un 12 %, el charas un 4 %). Los catadores de la calle compran de todo, cada uno a su precio.
- **La nave, más real.** El agua entra por un grifo encima del tanque; de la bomba sale la tubería por el pie de la pared, con abrazaderas, y en cada mesa una T con su llave (o su electroválvula, con el cable al controlador) y la bajada a la bandeja. Tu gente ya no está siempre plantada delante de su mesa: a lo largo del día se mueve alrededor de ella, sin tapar nada.
- **Cada cosa en su sitio.** GROW IBARBIDE, con la carpa de exposición al fondo, fuera del paso, y las baldas detrás del mostrador.
- **La pantalla de inicio, nueva.** Detrás del azul, el barrio de verdad, como un vídeo: tú paseando, un cliente esperando y una patrulla pasando. El lema, «Caza genéticas. Salda la deuda. Que no te pillen.», y los botones grandes, en pastilla, con el elegido marcado; se abren solos, sin «pulsa START».
- Las partidas de antes: la cuenta con 300 € y los recibos a 7 días desde hoy.
- Arte a mano, sin el generador de sprites: los cajeros, los carteles de los locales y el edificio de ladrillo de los astilleros, la mesa del billar y la tubería de la nave. Igual en Godot. Tests: `npm test` 118/118 (pasos nuevos: las extracciones y el banco con los locales) y accesos 0 fallos; `test:arte` 29/29; Godot, historia 118 pasos, pantallas y el ciclo.

## 1.34.0 · 14 de octubre de 2026

Cada local, el suyo; el bajo de las setas por dentro; las madres de la nave y más mando sobre tu gente; los clubs de fuera, con su presidente. Godot, 0.28.0.

- **El bajo de Txomin, por dentro.** En la Kale Zaharra, la casa de Txomin tiene ahora su puerta de chapa al bajo: cerrada con candado si no lo alquilas y, si lo alquilas, se entra (10 × 7, a oscuras con una bombilla). Tres baldas con las bandejas a la vista en su fase (recién sembrada, colonizando, con setas, contaminada o seca), el pulverizador de mochila, el secadero (vacío o con setas), la tubería que suda, las cajas de Txomin y el cubo. En las baldas se pulveriza, se recoge y se tiran las malas; comprar bandejas, venderle las setas y dejar el bajo, con él en la puerta.
- **Cada club, distinto.** Ya no son el mismo local con otro nombre: Kalea (Casco Viejo), el pequeño, de piedra y vigas con terciopelo granate; Itsaso (Puerto Viejo), marinero, con tablas de cubierta, cuero azul, ojo de buey, timón y red; La Fundición (Valdehierro), grande, de hormigón y ladrillo, con cuero marrón, barriles de mesa, diana y un engranaje; Ensanche, el más grande, blanco y moderno, con sofás de diseño, mesas de cristal y un neón con una hoja; y la asociación de la tía Maite, con sus libros y las copas de sus premios. Cada uno con su suelo, su pared, sus sofás, mesas, vitrina y billar, de 15 × 8 a 20 × 10, con más sofás (de 2 a 5 grupos), el billar con sitio alrededor para jugar, la lámpara encima y más socios sentados que hablan contigo.
- **Los clubs de fuera se ganan.** En la asociación del barrio los socios ya te conocen por la tía, pero en Itsaso, La Fundición, Kalea y Ensanche no compran a cualquiera: para venderles un lote o aceptar un encargo de semillas tienes que ganarte al encargado y a su presidente o presidenta (Xabier, Rosario, Eneko y Nagore, sentados en el club), 15 de confianza con cada uno. Suma hablar con ellos cada día, invitarles a probar 2 g de lo tuyo (una vez al día cada uno), comprar en el dispensario y, ya dentro, vender y cumplir. Cuando se fían los dos, te lo dicen. En el móvil, GENTE, salen los presidentes y lo que falta. Las partidas de antes: donde ya vendías, se fían de ti.
- **Los grows, distintos.** El de Kiko, con su pizarra de consejos (cambia cada día), sacos de sustrato y macetas de tela. GROW IBARBIDE, más grande (12 × 9): baldosa gris, ladrillo blanco, neón verde, botes de abono en la pared, el propagador de esquejes y una carpa de exposición montada con su LED.
- **La carpa de las madres, en la nave.** A la derecha, una carpa de 150 × 150 a 18/6 con hasta 4 madres: mete una con una semilla o un esqueje de lo que quieras guardar. Pon a alguien de tu plantilla **a las madres** (30 € al día): cada mañana las riega y les saca un esqueje (dos, con cuidado 4 o más), hasta 4 por madre, que recoges en la carpa al propagador. Las mesas se plantan con el clon de una madre sin gastar nada. Sin nadie que las cuide, pierden vigor y se mueren.
- **Más mando sobre tu gente.** En el escritorio de la nave, LA GENTE: quién cuida cada mesa y las madres, cambiarlos de mesa (si está ocupada, se cambian) y, a cualquiera de la plantilla (también desde el móvil), una **prima** (100 €: lealtad +1; con lealtad 5, no hace falta) o un **curso** (250 €: cuidado +1; a los de la calle, labia +1), hasta 5 y una vez por semana cada uno.
- **Todo se puede andar.** Prueba nueva, `node tools/test-accesos.js` (va en `npm test`): en los 26 mapas con todo montado, desde cada entrada, se llega a cada puerta y salida, se puede hablar con cada persona quieta y mirar cada mueble; arregló una mesita encerrada entre sofás, una caja tapada y gente parada delante de la estantería.
- Arte a mano, sin el generador de sprites: suelos, paredes, sofás, mesas, vitrinas, billares y lo de las paredes de cada club, el bajo y sus bandejas, la fachada de la casa de Txomin, los grows y la carpa de las madres en `tools/sprites/a-mano/locales.py`. Las partidas de antes: la nave, con la carpa vacía.
- Igual en Godot. Tests: `npm test` 116/116 (paso nuevo: los locales y las madres) y accesos 0 fallos; `test:arte` 29/29; Godot, historia 116 pasos, 52 pantallas (los cuatro clubs nuevos, el bajo con sus bandejas y la nave con las madres) y el ciclo.

## 1.33.0 · 14 de octubre de 2026

La nave, equipada de verdad: focos a elegir, extracción con filtros y riego que crece contigo. Delroy, con rastas. Godot, 0.27.0.

- **Focos por mesa: LED, sodio o cerámica (CMH).** En cada mesa de la nave, FOCOS: LED de barras (dos de 720 W, 1.800 €: gastan poco y apenas calientan), sodio (dos campanas de 600 W con balastro, 600 €: un 10 % más de gramos, pero el doble de calor) o cerámica (cuatro de halogenuro metálico cerámico de 315 W, 1.400 €: luz de día con algo de ultravioleta, un punto más de THC). Los de antes se los queda Arrieta. Cada uno con su dibujo y su luz: rosada, naranja o blanca.
- **Los focos cuelgan de poleas** y nunca tocan las puntas: dos cuerdas por foco bajan del techo (se desvanecen hacia arriba) a dos poleas con su tirador, y el foco queda a unos centímetros de la planta más alta de la mesa; a medida que crecen, sube, como en las carpas de casa.
- **Extracción con filtros de carbón**, en el escritorio → MEJORAS: un extractor de 250 mm con su filtro (450 €), uno de 315 mm con dos filtros (1.200 €) o dos de 315 mm con cuatro filtros (2.600 €). Cada nivel saca más calor y deja salir menos olor: la redada en la nave baja al 70 %, al 45 % y al 25 %. Si los focos calientan más de lo que saca la extracción (CLIMA, en el escritorio), las plantas crecen menos: un 8 % por cada punto de más, hasta un 40 %.
- **La estantería cuenta los decimales**: con el controlador o la máquina, cada mesa gasta 0,8 o 0,7 dosis, y lo que queda se ve con su decimal (antes, «×0» con abono todavía dentro).
- **Riego escalable**, también en MEJORAS: el tanque de 1.000 L con su bomba y una manguera a cada mesa (650 €: el abono ya mezclado, +5 % de gramos), el controlador de riego con electroválvulas y un gotero por maceta (1.600 €: +10 % y un 20 % menos de abono) y la máquina de fertirrigación que mide el pH y la EC y dosifica sola (4.500 €: +18 %, medio punto más de THC y un 30 % menos de abono). Todo se ve montado en la nave: los extractores y los filtros en la pared, el controlador, el tanque con su palé y su bomba, la máquina y la manguera por la pared del fondo bajando a cada mesa. La nave sube de nivel: pelada, apañada, en marcha, seria, profesional, de concurso e industrial.
- **Delroy, con rastas**: las rastas canas, en cordones con su vuelta y las puntas sueltas por encima de los hombros; de frente, dos le caen sobre el pecho.
- **La foto de la tía Maite, más grande y mejor**: ocupa dos casillas, con marco de madera tallada, paspartú, la tía Maite y Delroy de jóvenes en un campo junto a una mata en flor, y la placa de latón.
- **La APK, por GitHub**: va en `descargas/LandraceHunters.apk` de la rama, para descargarla entera desde el enlace.
- Arte a mano, sin el generador de sprites: los focos, extractores, filtros, controlador, tanque y máquina y la foto en `tools/sprites/a-mano/locales.py`; las rastas, en `tools/sprites/a-mano/delroy.py`. Las partidas de antes llevan LED en todas las mesas y la nave sin mejoras.
- Igual en Godot. Tests: `npm test` 115/115 (paso nuevo: la nave equipada); `test:arte` 29/29; Godot, historia 115 pasos, 47 pantallas (la nave equipada a tope, con sodio y cerámica) y el ciclo.

## 1.32.0 · 14 de octubre de 2026

Mesas de la nave que parecen mesas, la asociación de la tía Maite y Delroy. Godot, 0.26.0.

- **Las mesas de la nave, de nuevo.** Ahora se ven a medio fondo, como el billar: la bandeja blanca con su borde, las acanaladuras y el desagüe, el bastidor y las patas, con el suelo por debajo, y los dos LED de barras colgados encima. En cada mesa, **cinco macetas de 11 L a tresbolillo**: tres en la fila de delante (la de los trabajadores) y dos en la del fondo, en los huecos. Las plantas son más grandes y se ven desde arriba, con su **corona y las puntas**, nada de pinos: matas con hojas de cinco y siete dedos y, en flor, las colas con sus pistilos; el porte y los colores siguen saliendo de la variedad (índica, ancha y baja, con cogollos gordos; sativa, alta y fina, con colas largas).
- **La Asociación Cannábica Ribera Verde**, en el barrio alto, junto a la comisaría (desde el capítulo 3): la casa alta de almagre con la placa de latón, la ventana esmerilada y el portal verde. Por dentro es un club (el carné en la puerta, el dispensario, los sofás con Imanol, el billar con Koldo), y en la pared, **la foto de la tía Maite**.
- **Delroy, el «tío» que nunca lo fue de papeles.** La segunda vez que vas (otro día) está junto a la foto: el compañero jamaicano de la tía Maite durante treinta años, mayor, con las rastas y la barba canas, camisa crema con una cadena fina, pantalón de pinzas y botas de ante color camel. Te cuenta que ella fundó la asociación y la presidió muchos años, y que desde que se fue la lleva una gestora y la presidencia está vacía. Entra en MÓVIL → GENTE.
- **Presidir la asociación**, de dos maneras: **presentarte** a la asamblea (a los 3 días, al amanecer; hacen falta 21 votos de 40: votan por ti 8 de los de siempre de la tía, Delroy 4, cada uno del barrio que se fía de ti —Kiko, Julen, Josune, Begoña, Patxi, Txaro e Iñaki, con 20 de confianza— otros 4, y uno por cada 10 de confianza con la asociación; si gana la gestora, a los 7 días puedes volver a presentarte) o **refundarla**, pagando 3.000 € de deudas y registro (también con la asamblea pendiente). De presidente, **el dispensario**: le dejas a Delroy un lote (50, 100 o 200 g) y cada mañana los socios retiran 20 g a precio de club con un 15 % más; el dinero, a tu buzón. Logro nuevo: «Como la tía Maite».
- Arte a mano, sin el generador de sprites: la mesa, las macetas y las plantas y la fachada de la asociación y la foto en `tools/sprites/a-mano/locales.py` (con la Ó con su tilde en la placa); Delroy, del dibujo de Kiko, por zonas, en `tools/sprites/a-mano/delroy.py`, con sus ojos, su respiración y su porro.
- Igual en Godot. Tests: `npm test` 114/114 (paso nuevo: la asociación); `test:arte` 29/29; Godot, historia 114 pasos, 46 pantallas (la asociación por fuera y por dentro, con Delroy, y la nave con las mesas nuevas) y el ciclo.

## 1.31.0 · 14 de octubre de 2026

Menús largos con flechas, garrafas de abono, pH− por litros y las plantas de la nave según la variedad. Godot, 0.25.0.

- **Los menús largos ya no se salen de la pantalla.** Los de la derecha (el arcón y la caja fuerte con muchos lotes, ¿QUÉ LOTE?, las preguntas con muchas respuestas, START) enseñan las filas que caben entre el borde de arriba y el diálogo, con ▲ y ▼ cuando hay más arriba o más abajo; la cruceta llega hasta el último, y ▲ y ▼ también se tocan. La misma cuenta en el HTML y en Godot, a cualquier tamaño de pantalla.
- **Garrafas de abono** de 5, 10 y 25 L (desde los capítulos 2, 3 y 4) de los cuatro abonos, MEATZA y ORTUA BIO, además de la botella de 1 L: 4 dosis el litro, y cuanto más grande, más barata la dosis (la floración MEATZA: 14 € el litro, 55 € la de 5 L, 99 € la de 10 L, 215 € la de 25 L).
- **pH− por litros**: la botella de 250 ml pasa a ser de 1 L (capítulo 1), 2 L (capítulo 2) y 5 L (capítulo 3), 40 dosis el litro (MEATZA 10, 17 y 35 €; ORTUA BIO 12, 20 y 42 €).
- **Las plantas de la nave, según su variedad.** Como en las carpas de casa: el porte sale del % índica (índica baja y ancha, sativa alta y fina, híbrida entre las dos) y el color de las hojas y los cogollos, de la variedad. Las mesas pasan de verde a la flor con sus pistilos y a los cogollos maduros; dibujadas a mano y nuevas (`tools/sprites/a-mano/locales.py`, encima de la mesa). Y encima de cada mesa, dos **LED de barras como los de las carpas** (de 100 cm y 8 barras, colgados de sus cuerdas con trinquete y la fuente encima): encendidos con la mesa plantada, con su luz rosada sobre las plantas, y apagados con la mesa vacía.
- **Arreglos de los locales.** El billar no empieza siempre la barra en el mismo sitio (contar ya no vale). La RRPP de GAUA mira antes de cobrar si cabe alguien más en la agenda. Cada trabajador de la nave tiene su mesa fija (despedir o mover a uno ya no cambia la mesa de los demás; las partidas de antes conservan la que tenían). Lo que se recoge en el secadero lleva el día de la cosecha (y empieza a contar el curado desde ahí). La barra, el DJ y el reservado de GAUA, cerrados a partir de las seis. En Godot, una canción grabada que no se puede leer suena con la de reserva en lugar de quedarse en silencio.
- Igual en Godot. Tests: `npm test` 113/113 (paso nuevo: garrafas y botellas de pH−; el de la plantilla, con la mesa fija y el día del secadero; el de los locales, con la agenda llena, GAUA cerrada y la partida vieja); `test:arte` 29/29; Godot, historia 113 pasos, 44 pantallas (la nave con cuatro variedades en sus fases) y el ciclo.

## 1.30.0 · 13 de octubre de 2026

Los locales se entran como una casa y la música es nueva. Godot, 0.24.0.

- **Los clubs por dentro.** Cada club (Itsaso en Puerto Viejo, La Fundición en Valdehierro, Kalea en el Casco Viejo y el del Ensanche) tiene su fachada propia con su puerta, y dentro una sala de 12 × 8: el dispensario con la vitrina y el encargado detrás (comprar, vender, encargos, como antes), los tarros, la pizarra con la variedad del día, las normas, los sofás chester con la mesa baja, el billar bajo su lámpara de techo, el taquero, la gramola y las plantas, en penumbra cálida. El carné se pide en la puerta la primera vez.
- **Billar con apuesta.** El del billar juega a 10, 20 o 50 €: 3 tiros cada uno con una barra de fuerza que va y viene (A en el verde, la bola dentro, 3 puntos; en el amarillo, la rozas, 1). Quien sume más se lleva la apuesta; 3 partidas al día con cada uno, y ganar suma confianza con el club.
- **Un socio en los sofás.** Se charla o se comparte un gramo de lo tuyo (una vez al día, media hora): +3 de confianza con el club.
- **La nave por dentro.** Cuatro mesas de cultivo en fila, una por trabajador (cada uno junto a la suya). Plantas tú, con semilla o esqueje (el THC sale de la variedad y del fenotipo, y la estrella va a su lote), y eliges el abono de cada mesa: MEATZA u ORTUA BIO, que se dejan en la estantería y se gastan una dosis por mesa y día (más gramos y algo más de THC). Cada mesa pasa por recién plantada, creciendo, en flor y dando cogollos, que se ve en la mesa; desde el quinto día cuelga cada mañana lo suyo en el secadero, que se recoge allí. El escritorio enseña las cuatro mesas. Sin alquilar, la persiana está echada. Las naves de antes pasan su variedad y lo que había en el secadero a las cuatro mesas.
- **GAUA, la discoteca del Ensanche** (desde el capítulo 4, de 23:00 a 6:00). El portero cobra la entrada (15 €, una vez por noche). Dentro: la barra (copa 10 €, hasta 3; invitar a una ronda 40 €, +1 de reputación), la pista con luces de colores, la cabina del DJ (bailar media hora; a veces alguien te pide el número y entra en la agenda) y el reservado (300 €, una hora): la RRPP te presenta a un **cliente VIP** que va a la agenda. El VIP pide de lo bueno, como un pijo, y paga un 60 % más. A las seis se encienden las luces y el portero echa a todo el mundo. La gente de GAUA cuenta como una sola confianza en MÓVIL → GENTE.
- **Música nueva** (solo en la app de Godot): 40 canciones grabadas en lugar del chiptune, con instrumentos de verdad sintetizados (piano eléctrico, guitarra, bajo, acordeón, órgano, cuerdas, metales, marimba…), batería, reverb y eco, cada una con su intro y su bucle sin cortes. Una por sitio y momento: cada zona de la calle de día y otra de noche, el piso de día y de noche, el growshop, el bar, el club, la nave, GAUA, la comisaría, el almacén, el caserío, el título, el final, la alarma de la patrulla, la redada y cuatro combates (ladrón, policía, rival y Darko).
- Igual en Godot (los locales, la luz de cada uno y la barra del billar). Arte a mano, sin el generador de sprites: `tools/sprites/a-mano/locales.py` (fachadas, suelos y paredes, la pista y los muebles, con la mesa de cultivo en sus cinco fases); la gente de los locales sale de los personajes que ya había.
- Tests: `npm test` 112/112 (paso nuevo: los locales; el de los clubs, dentro del club; el de la plantilla, con las mesas, la estantería y el secadero de la nave); `test:arte` 29/29; Godot, historia 112 pasos, 44 pantallas (el club con la barra del billar, la nave con sus mesas y GAUA de noche) y el ciclo, con la música grabada.

## 1.29.2 · 13 de octubre de 2026

Precio real del analizador. Godot, 0.23.2.

- El analizador de cannabinoides y terpenos cuesta 3.000 € en el growshop (antes, 180 €), como un aparato de verdad que mide THC, CBD y terpenos; pedido a Kiko por el móvil, 3.450 € (su 15 %). Lo demás de lo añadido últimamente ya tenía precios de tienda reales (tarros 30 €, medidor de pH y EC 35 €, prensa de rosin 250 €, carro de esquejes 165 €, deshumidificador 190 €, aire acondicionado 320 €, PC gaming 1.490 €) y no cambia.
- Igual en Godot. Tests: `npm test` 111/111; Godot, historia 111 pasos.

## 1.29.1 · 13 de octubre de 2026

Lo que quedaba del curado. Godot, 0.23.1.

- El lote que le dejas a un vendedor de la agenda también pierde THC si no está curado, como el de la plantilla: cuenta desde el día de la cosecha, no desde el día en que se lo das, y vende al THC que le queda. Curado, no pierde.
- Las partidas de antes: el día que guardaban los vendedores era el de la entrega; se borra al cargar, así que lo que ya llevan no pierde nada (como los lotes de antes de la 1.29).
- Igual en Godot. Tests: `npm test` 111/111 (el paso del curado añade el vendedor: el día de la cosecha, lo que pierde, uno de antes que no pierde y la partida vieja); Godot, historia 111 pasos.

## 1.29.0 · 13 de octubre de 2026

La hierba se cura y, sin curar, se estropea. Godot, 0.23.0.

- **Nuevo: el curado.** Cada lote de cogollos lleva el día de la cosecha y sale **sin curar**. En el arcón de casa, con los **tarros de curado** de Kiko (30 €, en el growshop o por el móvil, desde el capítulo 1), se cura en 2 días. Curado, el THC no sube (como en la realidad), pero se vende un 15 % más caro en la calle, a Iñaki (los 10 g y al por mayor), en la lonja, en los clubs y con los vendedores y la plantilla, la cata lo nota («Bien curada: suave y con todo el aroma») y ya no pierde nada.
- **Nuevo: perecedera.** Sin curar, a los 3 días de la cosecha empieza a perder un 2 % de su THC cada día, esté en la mochila, en el arcón o en la caja fuerte (a medio curar, la mitad). Al amanecer avisa el primer día que pierde («Sin curar, pierde THC: …») y el día que queda curada en el arcón.
- La primera cosecha lo cuenta, una vez. En la MOCHILA, cada lote dice si está curado, curándose o desde qué día pierde, y al catarlo sale en la línea («· curada», «· sin curar»). El arcón dice que con los tarros se cura lo de dentro.
- Al juntar dos lotes (cosechar otra de la misma variedad, guardar o sacar del arcón), el THC, lo curado y el día van por gramos. Lo que compras en un club ya viene curado. Lo que lleva alguien de la plantilla en la calle también pierde si no está curado, y lo que le queda vuelve al arcón con su curado y su día (los lotes de antes, sin día).
- Las partidas de antes: los lotes que ya tenías no pierden nada (no tienen día); lo que coseches desde ahora, sí.
- La misión «Llegar al 27 %» avisa: sin curar, a los 3 días empieza a perder THC; preséntala antes o cúrala en el arcón.
- Igual en Godot. Desde esta versión solo se construye y se entrega la app de Godot: el HTML queda como fuente de datos, arte y pruebas de Godot (`npm run godot`), sin APK propia.
- Tests: `npm test` 111/111 (paso nuevo: los tarros, 2 días de curado en el arcón, lo que pierde un lote sin curar desde el 4.º día, los avisos, el precio al por mayor un 15 % más alto, la cata, cómo se juntan los lotes y la plantilla); Godot, historia 111 pasos, 41 pantallas y el ciclo.

## 1.28.0 · 13 de octubre de 2026

Misiones para la Copa: cómo llegar al 27 %. Godot, 0.22.0.

- **Nuevo: tres misiones en el capítulo 6**, en START → OBJETIVO, con su SMS de Kiko y su regalo, como las de antes:
  - **Una genética potente:** la marca de Darko es una Amnesia Haze del 26,8 % y, sin un fenotipo estrella, solo pasan de ahí, con buena luz y abono, las de receta del 26 % o más (Amnesia Haze, Jack Herer y Sour Diesel). La más a mano, la Sour Diesel: Chemdawg × Super Skunk en la mesa, con sus precios. Se cumple al sacar una en la mesa. Regalo: 4 dosis de MEATZA FLORACIÓN y 4 de pH−.
  - **Floración a tope:** el LED de 720 W (+1,4 de THC; en la carpa de 120 o la de 150) y el abono de floración con pH− y el medidor (+0,3 si lo aprovecha entero; el orgánico, +0,4). Se cumple con una planta abonada así bajo el LED de 720 W. Regalo: 2 dosis de ORTUA BIO FLORACIÓN y 2 de su pH−.
  - **Llegar al 27 %:** 20 g de un solo lote en la mochila con más del 26,8 %, redondeado como lo mide el jurado; recuerda que el lote se queda con la media (cosecha la mejor y preséntala antes que otra de la misma variedad; las de fenotipo estrella van aparte). Se cumple al tenerlo y Kiko te manda al jurado.
- Al ganar la Copa, las que falten se dan por hechas, sin aviso ni regalo, igual que en las partidas que ya la ganaron. Nada cambia en el equilibrio: la marca sigue en 26,8 %.
- Igual en Godot.
- Tests: `npm test` 110/110 (paso nuevo: las tres misiones, con 26,8 % que no llega y 26,9 % que sí, sus SMS y regalos; al ganar la Copa, la que falta, cerrada, también en `migrate`); Godot, historia 110 pasos, 41 pantallas y el ciclo.

## 1.27.1 · 13 de octubre de 2026

Una silla delante de cada ordenador. Godot, 0.21.1.

- **Nuevo: la silla de madera de la tía**, delante de su ordenador del dormitorio, y **la silla gaming** (negra con franjas magenta, pistón y base de cinco radios), que llega con el PC gaming (ahora «PC gaming con mesa y silla», al mismo precio) delante de su mesa, en sus dos casillas. Las dos se ven por detrás, mirando a la pantalla, y no se pisan: con A sobre la silla, desde cualquier lado, se usa el ordenador que tiene delante. Arte a mano en `tools/sprites/a-mano/salon.py` (`silla`, `sillaG`).
- Igual en Godot. En `docs/MAPA.md`, las sillas son `r`.
- Tests: `npm test` 109/109 (el paso de la 1.27 mira las sillas: sólidas, A hacia el ordenador y la gaming con el PC); `test:arte` 29/29 (las sillas, también sin atlas); Godot, historia 109 pasos, 41 pantallas (el piso, con las dos sillas) y el ciclo.

## 1.27.0 · 13 de octubre de 2026

La casa a tu gusto y los logros. Godot, 0.21.0.

- **Nuevo: reformas del piso**, en la tienda online (REFORMAS: SUELO Y PAREDES). El suelo, en tarima de roble (la de serie), de nogal, vinílico gris o baldosa hidráulica, y las paredes, en papel crema de rayas (el de serie), pintura verde salvia o azul grisáceo, o ladrillo visto, con precios reales por los 108 m² de suelo y unos 120 m² de pared, colocación incluida. Se paga al pedir y el instalador o el pintor viene al día siguiente; lo que ya tienes sale como «en casa». Arte a mano: `tools/sprites/a-mano/casa.py` (asset `casa-reforma`).
- **Nuevo en la tienda online: un póster enmarcado** (39 €; el faro, la ola, la planta en flor o el mapa de la costa), en la pared del dormitorio, encima del ordenador, y **una alfombra de 180 × 140** (129 €; bereber crema, persa granate o lisa gris) para el salón, entre la tele y el sofá: se pisa y va sobre el suelo que tengas.
- **DECORAR LA CASA en la cama**: el tapizado del sofá y del sillón, la lámina del cuadro, el dibujo del póster y el estampado de la alfombra, todo en un sitio.
- **Nuevo: LOGROS**, en START → OBJETIVO → LOGROS: 26, de la primera venta y la primera cosecha a la Jack Herer, la Genoteca completa, las landraces de la tía, el rosin, la cata, el club, el goteo, los plazos, la deuda saldada, las ventas, los rivales, Darko, la plantilla, la nave, las ruedas y la casa reformada, cada uno con el día en que se consiguió. Al conseguir uno sale su aviso; si a la vez llega el de la misión o el del itinerario, va debajo, en el mismo aviso, para que no se pisen. En las partidas de antes, lo ya conseguido se apunta sin aviso.
- Igual en Godot.
- **Arreglado (pruebas de Godot):** el paso de la 1.25 de `historia.gd` leía `REGALO` del juego en vez de los datos (7 errores de script, sin cambiar el resultado).
- Tests: `npm test` 109/109 (paso nuevo: reformas, póster y alfombra en la tienda online, al día siguiente; DECORAR LA CASA; los logros, su aviso detrás del de la misión y en una partida de antes); `test:arte` 29/29; Godot, historia 109 pasos, 41 pantallas (`casa-reforma`, `casa-reforma2`) y el ciclo, con LOGROS en OBJETIVO.

## 1.26.0 · 13 de octubre de 2026

Más genéticas, todas reales: 87 variedades y 50 de receta. Ninguna landrace ni ningún linaje inventado. Godot, 0.20.0.

- **Seis landraces más en el banco del PC** (19 en total), de regiones donde se cultivan de siempre: **Kashmiri** (valle de Cachemira, cap. 3), **Swazi Gold** (Esuatini), **Malana** (valle de Parvati, la del charas) y **Vietnamese Black** (cap. 4), y **Zamal** (isla de la Reunión) y **Ethiopian Highland** (cap. 5). No entran en ninguna receta: son para tus cruces.
- **Trece cruces clásicos más**, con el linaje que se publicó (≈ donde no está claro): **Chronic** (Skunk #1 × Northern Lights × AK-47) y **White Rhino** (White Widow × una índica norteamericana sin documentar, ≈; en la mesa, con Afghani), de 2.ª generación; **White Shark** (Super Skunk × brasileña × India del Sur: con White Widow o con Manga Rosa y Kerala), **Hawaiian Snow** (Hawaiian Haze × Neville's Haze × Haze), **Ice** (Afghani × Northern Lights × Shiva Skunk), **Northern Light Blue** (Northern Lights × Blueberry), **Critical 47** y **Critical Cheese** (una Critical con AK-47 o con Cheese, ≈: no está claro qué Critical; en la mesa, la Critical Mass), de 3.ª; y **Jack Flash** (Jack Herer × Super Skunk × Haze), **Jack 47** (Jack Herer × AK-47), **Sour Tangie** (Sour Diesel × Tangie), **NL × Big Bud** y **Critical Jack** (≈), de 4.ª. Cada una con su nota en el diario de la tía.
- **El trueque del molino** (Andoni) ya no deja perder las landraces que no se venden: una vez descubiertas, entran en lo que ofrece y, si te quedas sin semillas de alguna, te la ofrece antes que las demás (las del banco, no: esas se compran).
- Los escondites de Lamb's Bread y de Kerala, bien descritos: al fondo del callejón del este de Puerto Viejo y junto a una borda, al este de Mendialde.
- El diario cuenta las variedades que haya (no un 68 escrito a mano) y `REGALO` pasa a Godot por `datos.json`. `docs/MAPA.md` dice qué dan los arbustos de la tía.
- Igual en Godot.
- Tests: `npm test` 108/108 (el árbol, con las 53 de la tabla; el recetario, con las 50); Godot, historia 108 pasos.

## 1.25.0 · 13 de octubre de 2026

Cazar genéticas: el diario de la tía, bajo la almohada, y las landraces que no se venden. Godot, 0.19.0.

- **Nuevo: el diario de la tía Maite se encuentra.** La primera vez que duermes o te echas la siesta en el piso, das vueltas, ahuecas la almohada y dentro de la funda está su cuaderno. Hasta entonces no sale ni en la Genoteca ni en el sillón; en las partidas de antes ya lo tienes (`S.flags.diario`, `almohada` en 09-cultivo).
- **El diario trae las 68 variedades**, en el orden de la Genoteca, cada una con una nota de la tía (antes, solo las 37 de receta). A la derecha, «receta», «N recetas», «tienda» o «landrace»; en las de receta, A abre lo que entra; en las demás, la nota y dónde están sus semillas. El contador va sobre las 68.
- **Nuevo: siete landraces que no están en ningún banco**, para que algunos cruces cuesten más. El banco del PC se queda con 13; las otras 7, donde las dejó la tía (y su nota del diario da la pista): **Chocolate Thai** en la nevera del piso (3 semillas, en un bote de cristal), **Highland Oaxacan Gold** al fondo de la caja fuerte (3; en las partidas con la caja ya abierta, la próxima vez que la abres), **Lamb's Bread** en un arbusto de Puerto Viejo, **Kerala** en el monte de Mendialde, **Manga Rosa** en Errotabarri y **Hawaiian** en un seto del Ensanche de Ibarbide (2 cada una), y **Luang Prabang** con Miren, junto con la última página (3; si ya tenías la página, al volver a hablarle). Así, la Purple Thai pide la nevera y la caja; la Amnesia Haze, la Purple Thai para Miren; la White Widow, dos pueblos.
- **La Genoteca cuenta cada nueva**: «NUEVA EN LA GENOTECA · n/68».
- **Ojos de la opción C en las acciones de los NPC** (fumar, el móvil, la pipa, contar, servir…): `tools/sprites/a-mano/npc_ojos_acc.py`, después de `npc_ojos.py`/`npc_cara.py`, pega la cara nueva donde casa la cabeza de antes y dibuja a mano las que giran la cara; los ojos cerrados (al dar una calada, al mirar abajo) y los perfiles se quedan como estaban.
- Igual en Godot.
- Tests: `npm test` 108/108 (paso nuevo: el diario bajo la almohada, el banco con 13 y las 7 de la tía; Miren da la de Laos; el diario, con nota en las 68); Godot, historia 108 pasos; el ciclo, la Genoteca sin el diario hasta la primera noche.

## 1.24.0 · 13 de octubre de 2026

Más genéticas y los ojos que faltaban. Godot, 0.18.0.

- **Nuevo: cuatro landraces más**, de las regiones clásicas que faltaban, con la forma de su planta en la historia de la Genoteca: **Kerala** (India del Sur, sativa: tronco recio, hasta 3 m, ramas como un helecho, flor pequeña y muy resinosa, aroma especiado), **Lebanese** (valle de la Bekaa: baja, tallos finos, hoja ancha, cogollo resinoso con hoja; la del hachís), **Manga Rosa** (Brasil) y **Durban Poison** (Sudáfrica). Se piden al banco de semillas del PC: Lebanese desde el capítulo 3, Kerala y Manga Rosa desde el 4 y Durban Poison desde el 5.
- **Nuevo: cinco híbridos clásicos de receta**, con su linaje real: **White Widow** (Manga Rosa × Kerala; su padre real fue una índica del sur de la India sin documentar; ≈), **Purple Haze** (Purple Thai × Haze; ≈), **White Russian** (White Widow × AK-47), **Blue Widow** (Blueberry × White Widow) y **Super Lemon Haze** (Lemon Skunk × Super Silver Haze, la primera de 4.ª generación). La Haze tiene otra receta con la India del Sur (Punto Rojo + Michoacán + Thai + Kerala). El diario de la tía Maite pasa de 32 a 37 variedades, cada una con su nota; la Genoteca, de 59 a 68 (las nuevas, al final, para no cambiar el número de las demás).
- **Ojos de la opción C en Josune, Iñaki, Patxi y Molina** (de frente y de lado) y en los lados de Baltasar y Darko: los ojos que el generador de sprites les dibujó no se podían buscar por su blanco (sin blanco, o con brillos y cejas blancas), así que van a mano (`A_MANO` en `tools/sprites/a-mano/npc_ojos.py`), donde estaban los viejos.
- Patxi y Kiko dan pistas de las recetas nuevas. En las partidas de antes, un cruce propio que se llamaba como una variedad nueva (Purple Thai × Haze era «Purple Haze») cambia de nombre.
- **Arreglado:** contra la carga de Darko, la guardia o la esquiva de la ronda en que coge la barra se gastan; ya no protegían del golpe doble de la ronda siguiente.
- Igual en Godot.
- Tests: `npm test` 107/107 (el árbol, con las 40 de la tabla hasta la 4.ª generación; el recetario, con las 37; la carga de Darko gasta la guardia y la esquiva); Godot, historia 107 pasos.

## 1.23.0 · 13 de octubre de 2026

Marcas de abono, Julen y el itinerario. Godot, 0.17.0.

- **Nuevo: marcas de abono y pH−** (inventadas). **MEATZA**, mineral: crecimiento, floración y pH− de ácido fosfórico, como el abono de antes (+25 % de cosecha, +0,3 de THC y florece un 10 % antes; sin pH−, la mitad). **ORTUA BIO**, orgánico, de liberación lenta: +20 % de cosecha y +0,4 de THC sin acelerar la floración, el de crecimiento da un 8 % (el mineral, un 15 %) y la tierra amortigua el pH (sin pH−, ×0,85; a ojo, ×0,95). Con algo orgánico y nada mineral (tampoco el pH− fosfórico), el **sustrato vivo** frena las plagas (×0,75). El pH− que se gasta es el de la marca del abono y, si no hay, el otro; con las dos marcas, al abonar eliges cuál (`PRODUCTOS`, `ABONO_BIO`, `abonar`, 09-cultivo). En la tienda, 6 productos; en la mochila, uno por fila con lo que hace; en PLANTAS, «bio» y «sustrato vivo».
- **Nuevo: Julen, el hijo de Kiko** (estudia Agrónomas; sprite de Kiko con otro pelo y otra ropa, `tools/sprites/a-mano/julen.py`). Desde que conoces a Kiko hasta la primera cosecha está en el piso, delante del armario: te regala 2 dosis de ORTUA BIO CRECIMIENTO y 4 de pH− ORTUA BIO, te explica el pH y la diferencia entre mineral y orgánico, te dice qué toca ahora y comenta cada paso. Con la primera cosecha se despide y vuelve al growshop, donde da consejos (`11h-guia.js`; en GENTE).
- **Nuevo: el itinerario** (START → OBJETIVO → ITINERARIO, hasta el capítulo 4): 14 pasos desde el autobús hasta el primer plazo pagado (plantar, regar, los dos abonos, cosechar, vender, los 300 €, Baltasar, juntar el plazo y pagarlo). Al cumplir uno sale «ITINERARIO · n/14» con el siguiente; el objetivo del capítulo 1 es el paso de ahora. Las partidas viejas apuntan lo que ya tienen, sin aviso (`ITINERARIO`, `S.itin`).
- Kiko habla de las dos marcas en sus consejos y te manda a ver a Julen.
- Detalles: con riego automático (garrafas o goteo), «Regar» se cumple al plantar; las partidas de antes con la planta ya abonada no se atascan en los abonos; Julen lleva su «!» hasta que hablas con él y, si lo conoces después de cosechar, te saluda sin ofrecerse a ayudar; se despide antes del capítulo 2; el pH del medidor sale con la marca de cada dosis, y si gastas el pH− de la otra marca, te lo dice.
- Igual en Godot.
- Tests: `npm test` 107/107 (paso nuevo: las marcas, Julen y el itinerario; las partidas viejas apuntan el itinerario); Godot, historia 107 pasos.

## 1.22.0 · 13 de octubre de 2026

Repaso: HUD más pequeño, importar la partida y errores. Godot, 0.16.0.

- **HUD más pequeño:** letra de 6,5 px de juego en vez de 7,5, barras de 28 × 2,5 en vez de 34 × 3 y menos margen: tapa menos del mapa. Igual en Godot (`HUD_*` en `ui.gd`, los mismos números que `.hud` en el CSS).
- **Nuevo: IMPORTAR PARTIDA** (START → OPCIONES, junto a EXPORTAR PARTIDA; en Godot, también en las OPCIONES del título). Se pega la partida exportada en la caja de texto (lo que haya en el portapapeles sale ya escrito; sin `<`, `>`, `"` ni `` ` ``, que no salen en el juego); si es una partida, pregunta («¿Cargar la partida de …, día …? La de ahora se pierde.»), la carga como CONTINUAR (`migrate`) y la guarda. Lo que no es una partida, no se carga. Desde el título de Godot se guarda y sale CONTINUAR. Si no se puede guardar, lo dice.
- Arreglos de la ropa (1.21): la gorra, la camiseta, el pantalón y el pelo de combate tienen colores propios (`player_ropa.py`), así que las zapatillas, la regadera y la planta ya no cambian con ellos; la caché de cada combinación lleva todas las piezas (antes, pantalón y pelo se pisaban). PULVERIZAR pasada la medianoche dice la humedad que queda.
- Errores: un vendedor que se larga a medianoche mientras viene a la llamada ya no aparece a comprar; lo que venden los vendedores, la plantilla de calle y el bajo de las setas cuenta para la historia (`checkStory`); el CBD del analizador sale del 0,2 al 1 % (salía diez veces más); el olor de la noche también da el aviso de calor (`heatWarn` al cambiar el día), y hablar con Darko en los astilleros sube su confianza (antes, la de otra ficha).
- Sprites: `validar.js` da 0 errores (los tapizados y láminas `k-N` cuentan como su mueble; el inventario lleva los muebles que se compran y el combate de Darko; los personajes nuevos de la 1.15 a la 1.21, cubiertos en el manifiesto) y el catálogo, al día.
- Tests: `npm test` 106/106 (paso nuevo: importar algo que no es una partida y la exportada); Godot, historia 106 pasos; el ciclo, con IMPORTAR en las OPCIONES del título.

## 1.21.0 · 13 de octubre de 2026

Arte: ropa y pelo, Darko y Miren con sprite propio y los ojos de los personajes. Godot, 0.15.0.

- **Nuevo: ropa y pelo** (la cama del piso → CAMBIARTE DE ROPA; `ROPA`, `S.ropa`, `vestirte`, 12c-salon). Camiseta (7 colores), pantalón (5), gorra (6) y pelo (5): cambian los colores del protagonista andando, montado y de espaldas en el combate (`ropaC`, por colores exactos con `conRampa`). Fuera del piso, la cama no lo ofrece.
- **Darko pelea con su sprite** (`darko-combate`: sudadera negra y pañuelo rojo; antes, el del ladrón) y **Miren lleva el suyo** (`miren`: pelo canoso y top verde; antes, el de una clienta).
- **Ojos de los personajes** como los del protagonista (opción C, `tools/sprites/a-mano/npc_ojos.py`): párpado, blanco e iris de frente y de lado, en la cabeza de cada dirección, que `npc_cara.py` pega en cada paso. Iñaki, Josune, Molina y Patxi se quedan como estaban (sus ojos no se dejan medir) y Baltasar y Darko, solo de frente; con gafas, Jurado y Txaro, sin tocar.
- Pelo del protagonista: sus dos tonos ya no son los de la cara (`player_pelo.py`), para poder cambiarlos sin tocar cejas ni sombras.
- Arreglos de la 1.19 y la 1.20: el alquiler de la nave se cobra antes que los sueldos (sin él, Arrieta cambia la cerradura antes de que nadie trabaje); PULVERIZAR pasada la medianoche ya no deja el menú del bajo abierto si el bajo se ha cerrado al cambiar de día.
- Igual en Godot. Pantallas: 39 (con el piso con ropa y el combate de Darko).
- Tests: `npm test` 105/105 (paso nuevo: la ropa en la cama del piso y fuera de él, los colores del protagonista, el combate y el sprite de Darko y el de Miren); Godot, historia 105 pasos.

## 1.20.0 · 13 de octubre de 2026

El bajo de las setas: un local clandestino en la Kale Zaharra. Godot, 0.14.0.

- **Nuevo: el bajo de las setas** (Txomin, en la Kale Zaharra, desde el capítulo 4; `SETAS`, `S.setas`, 11g-setas). Txomin, el setero viejo del callejón, alquila el bajo de su casa: 1.500 € de fianza y 20 € al día, que cobra cada mañana. Él prepara las bandejas (45 € cada una, hasta 6); tú las tienes húmedas (PULVERIZAR, 10 minutos, las deja al 100 %; cada día pierden 34 puntos) y esperas: 6 días colonizando, 4 fructificando y listas.
- Cada mañana, una bandeja que no está lista puede contaminarse (2 %; un 15 % más por debajo de la mitad de humedad) y, a 0, se seca: las dos se tiran (TIRAR LAS MALAS). RECOGER da de 25 a 40 g por bandeja lista, que se secan en el bajo, y Txomin te los compra a 9 € el gramo (calor +3).
- Una redada en el bajo (1 % al día con bandejas vivas) se lo lleva todo, el local incluido (calor +15). Sin el alquiler, Txomin cambia la cerradura y se queda la fianza y lo de dentro; si lo dejas, te la devuelve.
- Igual en Godot.
- Tests: `npm test` 104/104 (paso nuevo: alquilar, las bandejas, la humedad, las fases, contaminar y secar, recoger, vender, la redada, impagar y dejarlo); Godot, historia 104 pasos.

## 1.19.0 · 13 de octubre de 2026

La plantilla: poner al barrio a trabajar. Godot, 0.13.0.

- **Nuevo: la plantilla** (MÓVIL → PLANTILLA, desde el capítulo 3; `PLANTILLA`, `S.plantilla`, 11f-plantilla). Patxi te manda a alguien del barrio por un sobre de 150 €: no sabes a quién hasta que llega, y le contratas o no (el sobre ya está pagado). Cada uno trae tres números del 1 al 5: **labia** (vende más y le timan menos), **cuidado** (le para la policía y le atracan menos; en la nave, saca más) y **lealtad** (se larga menos con lo tuyo y, de gerente, sisa menos). Hasta 6 a la vez; se les cambia de trabajo, se les deja libres o se les despide desde el móvil.
- **A la calle** con un lote de 25, 50 o 100 g: cada mañana vende de 2 a 4 g por punto de labia a precio de calle del barrio y se queda el 30 %; o le para la policía (5 % con cuidado 1, 1 % con 5: pierde el lote y el calor sube 10), le atracan (8 % → 2 %: la mitad del lote), se larga con todo (6 % con lealtad 1, nunca con 5; la mitad con gerente) o le pagan con billetes falsos (6 % → 2 %: los gramos, sin dinero). Lo que le quede al dejarlo vuelve al arcón.
- **De gerente** (uno, 40 € al día): cada mañana riega, trata las plagas con tu insecticida y rellena garrafas y depósitos, como Begoña, y cosecha lo que esté listo al arcón (las semillas y la estrella, como tú), quitando su sisa: un 3 % por cada punto de lealtad por debajo de 5.
- **La nave de Valdehierro** (Arrieta, al lado de la nave, desde el capítulo 5; `NAVE`, `S.nave`): 3.000 € de fianza y 60 € al día. Pones a trabajar hasta 4 (30 € al día cada uno) y eliges la variedad con una semilla: cada uno saca 16-24 g al día según su cuidado, al 90 % del THC de la variedad, que se recogen allí. Una redada (del 1,7 % al 0,5 % al día, según el más cuidadoso) se lo lleva todo, nave y gente incluidos (calor +20). Sin el alquiler, Arrieta cambia la cerradura y se queda la fianza; si la dejas, te la devuelve.
- Sin dinero para el sueldo, el gerente y los de la nave lo dejan.
- Igual en Godot. Begoña y el gerente comparten `cuidarPlantas`; la cosecha, `thcCosecha` y `semillasCosecha`.
- Tests: `npm test` 103/103 (paso nuevo: los sobres, la calle con sus cinco salidas, el gerente con su sisa, la nave con el alquiler, lo que crece, la redada, dejarla e impagarla); Godot, historia 103 pasos.

## 1.18.0 · 13 de octubre de 2026

Combates con más fondo: esquivar, amenazar y experiencia. Godot, 0.12.0.

- **Nuevo: ESQUIVAR** (LUCHAR → ESQUIVAR). Te quedas atento para apartarte del golpe siguiente: si lo consigues (45 %, +6 % por cada punto de REFLEJOS), no te toca y tu golpe siguiente no falla y hace 3 más («Le pillas abierto.»); si no, te da entero. Contra la barra de Darko, si te apartas, la barra se queda en nada. CUBRIRSE sigue siendo lo seguro: la mitad del golpe y tu golpe siguiente asegurado. Una postura quita la otra.
- **Nuevo: AMENAZAR** (HABLAR → CALMAR o AMENAZAR). CALMAR es el HABLAR de antes (mejor con reputación). AMENAZAR funciona mejor cuanto más tocado está el otro (10 % de base y hasta un 60 % más según la vida que ha perdido, +3 % por punto de FUERZA, con un tope del 80 %): se lo piensa mejor y se va. Si falla, su golpe siguiente hace 2 más. A Darko no se le amenaza. Con la policía, nada cambia.
- **Nuevo: experiencia de pelea** (`PELEA`, `S.pelea`, `experiencia`). Cada pelea ganada da experiencia (un ladrón 1, un rival 2, Darko 3); con 2, 5, 9, 14, 20, 27, 35, 44, 54 y 65 subes un nivel y eliges qué entrenas: **FUERZA** (+1 de daño en cada golpe) o **REFLEJOS** (+2 % de puntería, hasta el 98 %; +6 % de esquivar, y +4 % de escapar de ladrones y rivales, hasta el 70 %), hasta 5 cada una. Al subir hay que elegir: B no la salta. Sigues ganando VIDA máxima como antes. En la MOCHILA, la fila **Pelea** (desde la primera victoria) dice el nivel, la fuerza, los reflejos y lo que falta para el siguiente.
- Igual en Godot. `docs/ANALISIS.md` sigue sin experiencia de pelea (HABLAR es CALMAR).
- Tests: `npm test` 102/102 (paso nuevo con esquivar, la contra, amenazar, la rabia, Darko, subir de nivel, los topes y la fila de la MOCHILA); Godot, historia 102 pasos.

## 1.17.0 · 13 de octubre de 2026

Más fondo: el ajuste de cuentas con Darko y la amiga de la tía Maite. Godot, 0.11.0.

- **Nuevo: el ajuste de cuentas con Darko** (capítulo 8, astilleros; `ajusteDarko`, `DARKO`, 13-combate). Al hablarle, te reta: «Esto lo arreglamos tú y yo». Pelea como un rival con 4 de vida más y, a veces (30 %), coge una barra de hierro: el golpe siguiente vale el doble, y CUBRIRSE lo deja en la mitad. Con él no vale HABLAR, y lleva la «!» mientras te espera. Si le ganas («Darko cae al suelo, sin aire.»; +10 de reputación y +2 de VIDA máxima), se va de los astilleros (`S.flags.darkoFin`): ni él ni sus chicos vuelven a salirte al vender, y Don Baltasar te escribe. Si te vence o huyes, te espera allí.
- **Nuevo: Miren** (Errotabarri, desde el capítulo 4; `talkMiren`, `MIREN`, 11d-comarca), la amiga con la que la tía Maite cultivaba hace treinta años. Te pide 20 g de Purple Thai, la que hacían las dos (de uno o varios lotes; primero los que no son estrella), y te da la página que faltaba del diario (`PAGINA`, al final del DIARIO DE LA TÍA MAITE: de dónde salió la deuda con Baltasar) y 5 semillas de Haze.
- CUBRIRSE asegura también tu siguiente golpe (1.16, tras la revisión).
- En el combate, Darko lleva el sprite del ladrón (su personaje del atlas es de 32 px) y Miren, el de un cliente: el arte propio de los dos queda pendiente.

## 1.16.0 · 12 de octubre de 2026

El diario de la tía Maite, los rivales de cada zona y la casa a tu gusto. Godot, 0.10.0.

- **Nuevo: el diario de la tía Maite.** El recetario de la Genoteca es ahora su cuaderno (DIARIO DE LA TÍA MAITE): cada una de las 32 variedades de receta lleva su nota escrita por ella (`DIARIO`, 12-menus), encima de sus recetas y de dónde sale cada semilla.
- **Nuevo: los rivales** (`RIVALES`, 13-combate): en el barrio alto, Puerto Viejo, Valdehierro, el Casco Viejo, el Ensanche y la Kale Zaharra, desde el capítulo 3, un camello que no quiere competencia (los astilleros siguen siendo de Darko). Cada venta en la calle de su zona le suma una; a la 8.ª sale a buscarte: pelear (más duro que un ladrón: +6 de vida y +1 a cada golpe), pagarle su cuota (200 € por el precio de la zona) o apartarte (vuelve 2 ventas después). Si le ganas, se va 7 días, sus clientes te pagan un 5 % más y ganas reputación.
- **Nuevo en los combates: CUBRIRSE** (LUCHAR → CUBRIRSE): el siguiente golpe duele la mitad.
- **Nuevo: personalizar la casa.** En la tienda online, el sillón orejero con lámpara de pie (229 €; desde él se lee el diario de la tía Maite, 30 min) y un cuadro para la pared del salón (59 €). El sofá y el sillón cambian de tapizado (tres cada uno) y el cuadro, de lámina (la ría, el caserío o la hoja), desde el propio mueble (`DECO`, `S.deco`; arte a mano en `tools/sprites/a-mano/salon.py`).

## 1.15.0 · 12 de octubre de 2026

La gente: confianza con cada persona, trabajadores, clubs cannábicos y la cata. Godot, 0.9.0.

- **Nuevo: la confianza** (`S.rel`, de 0 a 100; MÓVIL → GENTE) con cada persona con nombre. Sube hablando (1 al día), vendiendo a buen precio a los de la agenda (rebaja 3, justo 2, caro 1), con regalos (2 g: +5, una vez al día) y favores (Txaro, +10; cada compra a Kiko y cada venta a Iñaki, +1); baja pidiendo caro (−2) o fallando. Con 20 (amigo): Kiko hace un 5 %, Iñaki paga un 5 % más al por mayor, Begoña se deja contratar y los de la agenda aceptan mejor el precio (+confianza/250). Con 50 (socio): uno de la agenda vende para ti.
- **Nuevo: trabajadores.** Begoña, de jardinera (desde el cap. 3, con 20 de confianza): cada mañana riega todas las plantas, rellena garrafas y depósito y trata las plagas con tu insecticida, por 20 € (sin dinero, se va; calor +0,5 al día). Vendedores a comisión (hasta 2, desde el móvil): un cliente de la agenda con 50 al que le dejas 25, 50 o 100 g; cada día vende de 5 a 15 g a precio de calle del barrio y te deja el 70 % en el buzón (SMS). Riesgo diario: un 4 % de que lo pare la policía (pierde lo que lleva, calor +10) y hasta un 10 % de que se largue con todo (menos cuanta más confianza; sale de la agenda).
- **Nuevo: clubs cannábicos** (`CLUBS`): CLUB ITSASO (Puerto Viejo) y CLUB LA FUNDICIÓN (Valdehierro) desde el cap. 3, CLUB KALEA (Casco Viejo) y CLUB ENSANCHE desde el 4, con el encargado en la puerta. Con el carné (30 o 50 €, una vez): vender un lote al día (50, 100 o 200 g, a 3 + 0,15 × THC € el gramo —entre Iñaki y la calle—, calor +1; un 5 % más si va analizado), comprar 10 g de la variedad del día (entra en la Genoteca) y encargos de semillas (10 de una variedad, en 7 días: las de tienda pagan un 20 % más de lo que cuestan y las de receta que ya tienes, 800 €; uno a la vez; si vence, reputación −3 y confianza −10).
- **Nuevo: la cata y el analizador de cannabinoides y terpenos.** En la MOCHILA, A sobre un lote: catar medio gramo (30 min) deja su nota (aroma por variedad, efecto por el % índica y la potencia) en la Genoteca, y el lote catado se vende algo mejor. El analizador de cannabinoides y terpenos (Kiko, 180 €, desde el cap. 3): analiza un lote —THC, CBD y su terpeno principal— (se vende mejor en la calle y un 5 % más en los clubs) y la cata dice el THC exacto y el terpeno de cada aroma.
- `docs/IDEAS.md`: lo pendiente, por tandas.

## 1.14.0 · 12 de octubre de 2026

La comarca crece con la historia: una ciudad grande, líneas de autobús que se abren por capítulos y un sitio con algo que hacer en cada pueblo. Godot, 0.8.0.

- **Nuevo: Ibarbide, la ciudad grande** (desde el capítulo 4; 4 € y 35 min en autobús). Dos barrios: el **Casco Viejo** (44 × 30: casas estrechas de piedra y madera con miradores, la Plaza Nueva con su fuente, la avenida y un parque) y, por la avenida, el **Ensanche** (46 × 22: bloques de pisos, la carretera y un parque con plaza y fuente). Cada uno con su música de día y de noche, 2 agentes de día (2 y 3 de noche), más ladrones en el Ensanche y el gramo un 30 y un 25 % más caro; clientes desde el capítulo 4 (3 en cada barrio, 4 desde el 5) y catadores de rosin. Fachadas dibujadas a mano (`tools/sprites/a-mano/mundo.py`: `casco`, `growcity`, `bloque`).
- **Nuevo: las líneas de autobús se abren por capítulos** (`PARADAS.cap`): Mendialde desde el principio, Puerto Viejo y Valdehierro en el 2, Errotabarri en el 3 e Ibarbide en el 4. Al abrirse, un SMS de la compañía.
- **Nuevo: GROW IBARBIDE** (Ane, en el Casco Viejo): el equipo de Kiko un 10 % más barato y un capítulo antes; sin semillas, carro ni aparatos de la sala.
- **Nuevo: la lonja de Puerto Viejo** (Nerea, desde el capítulo 3): carga para los barcos de fuera, de 100 a 500 g, un 15 % por encima de lo que paga Iñaki, cada 3 días.
- **Nuevo: la chatarrería del solar de Valdehierro** (Bixente, desde el capítulo 2): 3 piezas de equipo al día (focos, extractores, intractor, ventilador, calefactor, humidificador), de segunda mano, a mitad de precio.
- **Nuevo: el molino de Errotabarri** (Andoni, desde el capítulo 3): 3 semillas de una landrace del banco que aún no tengas por 20 g de lo tuyo, una vez por semana.
- **Nuevo: la Kale Zaharra** (Ibarbide, desde el capítulo 4): por un callejón entre GROW IBARBIDE y las casas del casco, una plazuela de piedra sin patrullas, con más ladrones y el gramo a ×1,3. Se vuelve por el mismo callejón. Algo hay escondido en el arbusto.
- **Cambiado: los mapas ya no son todo cuadrícula** (`senda`): los caminos de tierra de los parques del barrio, del Casco Viejo y del Ensanche van en curva; la Plaza Nueva lleva una fuente con parterre y jardineras con tres entradas, la plaza del Ensanche es ovalada y se entra por los huecos del seto, y la plaza del barrio tiene entradas por los lados.

## 1.13.0 · 12 de octubre de 2026

Patinete y bici, y un repaso de errores. Godot, 0.7.0.

- **Nuevo: el patinete y la bici** (`VEHICULOS`, 12c-salon). Se compran en la tienda online (Muebles y transporte: patinete 119 €, bici de segunda mano 239 €) y el mensajero los deja en el portal al día siguiente. En la calle (cualquier zona exterior) vas montado: el patinete, 150 ms por casilla (110 con B); la bici, 110 (80 con B), la más rápida para dejar atrás a una patrulla (los agentes corren a 180-210). En casa y en los interiores, a pie. La bici, corta (17 px de rueda a rueda, casi una casilla), para no invadir las casillas de al lado. Dibujados a mano (`tools/sprites/a-mano/vehiculos.py`) en dos capas, detrás y delante del protagonista, con las ruedas que giran y el pedal de la bici.
- **Arreglado: Darko ya no entra a robar durante una siesta**; solo al dormir hasta el día siguiente.
- **Arreglado: la redada solo se lleva lo de encima si estás en casa** (el arcón, siempre). El texto dice lo que encuentran, esquejes incluidos (o «No encuentran nada que llevarse») y la multa entera; si no te llega, cuánto pagas.
- **Arreglado: el aviso de la orden** solo menciona a Molina desde el capítulo 5 (antes no lo conoces).
- **Arreglado: la factura de la luz** dice lo que pagas y lo que te falta si no llega.
- **Arreglado: al cargar la partida** salen el aviso de la orden, la redada o el plazo vencido que quedaron pendientes al guardar en la cama.
- **Arreglado: los encargos de Baltasar** piden una bolsa en la que quepan (2 kg, bolsa de deporte; 5 y 10 kg, maleta).
- **Cambiado: los plazos dicen «antes de que acabe el día X»** (el día X todavía vale).
- **Cambiado: la ficha de la planta en la vista C** lleva su número o su nombre y la ★.

## 1.12.0 · 12 de octubre de 2026

Pantalla más alta, nombre nuevo y personajes sin caras que cambian. Godot, 0.6.0.

- **Cambiado: el juego se llama Landrace Hunters** (título, pestaña, aviso de edad, créditos, privacidad y las dos apps). Ribera Verde sigue siendo el barrio; los paquetes de Android (`com.riberaverde.*`) no cambian, así que la app se actualiza encima y las partidas guardadas se cargan igual. En el título, LANDRACE / HUNTERS en dos líneas, arriba, sin tapar la hoja.
- **Cambiado: la pantalla, de 160 a 180 px de alto** (`SH`), píxel a píxel, y de 240 a 450 de ancho (`SW_MAX`, hasta 21:9). En la calle y el piso se ven más casillas; el título, la intro, el combate y la carpa (escenas de 240 × 160) van abajo y la franja de arriba es el reflejo de su fondo (en la vista C, negra).
- **Cambiado: los personajes, por partes** (`tools/sprites/a-mano/npc_cara.py`): la cabeza de cada uno sale de una sola pieza por dirección (la de su postura de base) en el idle y al andar, así la cara ya no cambia en cada fotograma; el idle es la postura de base respirando, sin el «ictus».

## 1.11.0 · 9 de octubre de 2026

Genética por generaciones, policía por niveles con aviso, accesorios de carpa que cuentan y misiones guiadas para pagar la deuda. Godot, 0.5.0.

- **Cambiado: el árbol de la genética** (`docs/GENETICA.md`). 59 variedades: los landraces y, por generaciones, los híbridos clásicos (1.ª: Skunk #1, Haze, Northern Lights, Purple Thai, AK-47, Master Kush…; 2.ª: Blueberry, Super Skunk, Shiva Skunk, Critical Mass, Cheese, Amnesia Haze…; 3.ª: Jack Herer, Super Silver Haze, Blue Dream, Blue Cheese, Sour Diesel, Kali 47…). Los de linaje dudoso llevan «≈ origen incierto». Nuevas: Kali Mist, Cheese, California Orange, Chemdawg, Colombian Gold, Chocolate Thai, Highland Thai, Hawaiian, AK-47, Laughing Buddha, Cannalope Haze, Congo × Panama, Malawi × Panama, Malawi × PCK, NL5 × Haze, Neville's Haze, Chocolope y Kali 47; renombradas a su nombre real las que no lo eran. Sin criadores, bancos ni personas en el juego.
  - **Recetas por conjunto de variedades:** un híbrido propio recuerda de qué variedades sale, así que las de 3 o 4 padres (Skunk #1, Amnesia Haze, Jack Herer…) se sacan cruzando en cualquier orden; las que dependen de quién es la madre (Super Skunk, Critical Mass, NL5 × Haze, Silver Haze) siguen dependiendo.
  - La meta del final es la **Jack Herer** (Haze × (Northern Lights × Shiva Skunk)); la Copa se gana con Amnesia Haze o Sour Diesel.
- **Cambiado: la policía, por niveles y con aviso.** El calor marca el nivel: tranquilo (0-29) y vigilancia (30-59) bajan 12 al día; investigación (60-89), 8 y una patrulla más por zona; con 90 al cambiar de día, **orden de registro**: el calor no baja, Kiko te avisa por SMS y la redada llega al día siguiente. El HUD dice ORDEN mientras dura. Con la protección de Molina, la bajada es × 1,5 y no hay orden.
  - **La redada es justa:** se lleva las plantas, el equipo montado en sus carpas y lo que está a la vista (lo de encima y el arcón). **La caja fuerte no la tocan**: solo sale de ella la multa que no llegue con lo de fuera. La multa es por lo que encuentran: 601 € + 300 € por planta + 3 € por gramo, hasta 30.000 €; el calor queda en 40. Con el día de aviso, guardar en la caja es la jugada.
- **Nuevo: accesorios de la carpa que cuentan.**
  - **Extractores con filtro de carbón** de 100, 125 y 150 mm (250, 400 y 750 m³/h; 75, 110 y 190 €). Cada carpa pide un caudal (su volumen renovado cada minuto, × 1,3 por el filtro, más lo que calienta su foco). Sin extractor, la floración suma 2 de calor al día; con uno corto de caudal, 1; a su medida, nada. Montar uno nuevo devuelve el anterior a la mochila.
  - **Intractor** de 100 mm (45 €): sin él, el extractor rinde un 85 %.
  - **Clima por carpa:** de día, el foco calienta la carpa (el sodio más que el CFL, el LED lo que menos) y cada planta suma humedad; el extractor se lleva casi todo. PLANTAS enseña el caudal y, con termohigrómetro, el clima de dentro. Fuera de rango, crecen menos; con humedad de noche en flor, moho (el aviso de la mañana lo dice por carpa).
  - **Ventilador:** crecen un 3 % más, la mitad de moho y plagas × 0,7.
  - **Abono por fases y pH/EC:** abono de crecimiento (12 €, crecen hasta un 15 % más en vegetativo) además del de floración; **pH−** (6 €, 10 dosis): sin él, el abono rinde la mitad, y con él, tres cuartos; con el **medidor de pH/EC** (35 €), entero, y PLANTAS enseña la EC y el pH de cada maceta.
- **Nuevo: música por zona.** Cada zona de la calle suena distinta, de día y de noche: Ribera (la de siempre, ahora con una segunda parte y batería), el barrio alto (lounge en fa, con séptimas), los astilleros (industrial en mi menor, bajo de sierra), Puerto Viejo (vals marinero), Valdehierro (mina, la menor dórico), Mendialde (6/8 de caserío con flauta) y Errotabarri (pastoral lenta). De noche, la misma canción más lenta, con flauta y sin bombo. Los interiores llevan la suya: la tienda (reggae), el bar (tango), la comisaría (tensa), el almacén (la de los astilleros de noche), la casa de Txaro y el piso (la de casa) y el caserío (la de Mendialde de noche). Al cambiar de canción, la que suena se apaga y entra la nueva. Todo original, en chiptune: ondas de pulso de 25 y 12,5 %, ligaduras, arpegios y batería de ruido (05-audio: las canciones se escriben en notas y acordes y `tema()` las convierte; Godot las sintetiza en un hilo aparte, primero la que toca).
- **Nuevo: misiones guiadas** (`11c-misiones.js`): lo que hay que montar para pagar la deuda a tiempo, en START → OBJETIVO, que ahora es una lista con el objetivo del capítulo, las misiones (con lo que cuesta cada cosa y dónde) y la deuda (el plazo, lo que llevas entre el bolsillo y la caja, ventas, reputación y calor). Salen desde que conoces a Kiko: la caja de la tía y luz de verdad (un LED de 100 W y macetas de tela) en el capítulo 1; una carpa, un extractor e Iñaki en el 2; el por mayor y un sodio de 400 W en el 3; un LED de 480 W y una carpa de seis plazas en el 4. Al cumplir una, Kiko manda un SMS y deja un regalo (abono, pH−, insecticida o semillas; nunca dinero). Siguiéndolas, el primer plazo se paga hacia el día 10 (vence el 12), el segundo hacia el 18 (vence el 22) y el último hacia el 20 (vence el 24). Las partidas guardadas dan por hechas las de los capítulos pasados, sin regalo.
- **Nuevo: el carro de esquejes** (165 €, en el growshop desde el capítulo 2). Kiko lo sube al piso al día siguiente y lo monta delante de las carpas: un carro con ruedas, dos bandejas de propagación de 12 tacos tapadas bajo tubos T5 y una mesita con la tabla de corte, el bisturí y la hormona de enraizamiento (dibujado a mano, `salon.py`). En la tabla de corte se pinchan los esquejes del propagador: en las bandejas aguantan 3 días (sueltos, 1) hasta que haya hueco en una carpa, y se plantan desde la plaza vacía como los demás («bandeja»). Con alguno pinchado, los tubos gastan 4 € de luz al día; la redada se los lleva.
- **Nuevo: avisos del plazo.** Toño manda un SMS cuando quedan 3 días y el último día, con lo que llevas y lo que te falta; el objetivo de los capítulos 3, 5 y 7 dice lo que llevas.
- **Cambiado: el calor de la calle.** Cada venta en la calle sube 2 + 0,3 por gramo (antes, 3 + 0,5; el rosin, 2 + 2,5 por gramo, `CALOR_CALLE`), y con 50 de calor sale un aviso que dice por dónde vender sin tanto calor (Iñaki). Con 200 partidas simuladas, el jugador que vendía en la calle a todo el que pedía pagaba el primer plazo a tiempo un 2 % de las veces (casi siempre llegaba antes la redada); con la calle nueva, unas tres de cada cuatro.
- Las cifras de los textos salen de las constantes del juego (`NIVEL_POLI`, `INTRA`, `VENT`, `ABONO`, `RENUEVA`, `FILTRO_X`), también en Godot: si cambia una, cambia el texto.
- **Arreglado: la luz al dormir.** El aviso de la cama enseñaba la factura del día cada vez que te acostabas, aunque fuera una siesta de 3 h que no pasa de las 12 y no cobra nada. Ahora dice solo lo que se ha pagado durmiendo (la factura sigue siendo de un día entero, a medianoche).
- **Arreglado: la cara del protagonista.** Cada fotograma de estar quieto, andar y correr traía su cara (en unos los ojos se juntaban y se quedaba bizco, en otros se abría la boca o cambiaba la gorra). Ahora la cabeza es la misma en todos, por dirección, con la cara de frente dibujada a mano (`tools/sprites/a-mano/player_cara.py`: ojos finos, sin brillo ni sombra de la visera en la frente), va pegada al cuerpo (sube y baja con él, sin bailar de lado) y de lado el cuello ya no parece barba. También en las acciones (cosechar, regar, plantar, oler, el móvil y vender) donde la cara se ve entera; donde se tapa con la mano, mira al móvil o pasa la regadera por encima, se queda como estaba. Quieto, respira en las cuatro direcciones: la postura de pie con la cabeza 1 px más abajo a la mitad, en vez de cambiar de cuerpo en cada fotograma (mirando a la derecha, el muñeco crecía 3 px al pararse). **Los ojos, más reales e iguales en todos los fotogramas:** de lado seguían con el blanco al lado de la pupila (saltones) y en las acciones cada uno era distinto. Ahora, de frente, párpado y debajo blanco, iris marrón y blanco; de lado, párpado y el blanco detrás del iris; los mismos al estar quieto, andar, correr y en las acciones (donde la cara se ve).
- **Nuevo: cada planta con su número y su nombre.** Cada planta lleva el número de su fenotipo («Skunk #1 nº 12») en la maceta, en PLANTAS, en la mochila y en las bandejas del carro, y sus esquejes, el mismo. En la maceta (también cuando está lista para cosechar), **Nombrar** le pone un nombre (hasta 12 letras, números, espacio y # ' . -) que heredan sus esquejes: «Skunk #1 «Madre Lima» ★». Con B no cambia nada; en blanco vuelve a su número. Para seleccionar madres sin perderse.
- **Nuevo: tirar semillas y esquejes.** En la MOCHILA, una semilla se tira de una en una o todas; un esqueje (también en las bandejas del carro) se nombra o se tira.
- **Cambiado: los nombres de los cruces, cortos.** Un cruce propio se llama con dos palabras de sus padres (hasta 20 letras, sin repetir otra variedad; si no queda ninguna, con «#2», «#3»…), nunca «A × B»: al cruzar cruces salían nombres de 50 letras. Las partidas viejas pasan a nombres cortos al cargar (la variedad es la misma). En la GENOTECA, A sobre una variedad propia le cambia el nombre (sin repetir el de otra, ni cambiando mayúsculas).
- **Nuevo: el recetario**, lo primero de la GENOTECA: las 32 variedades de receta con sus maneras de sacarlas (en cualquier orden o madre × padre) y, de cada variedad que entra, dónde se consiguen las semillas: el regalo de Kiko, Txaro o Iñaki, el growshop o el banco del PC (desde qué capítulo), una misión o su receta; la Acapulco Gold, escondida en el parque.
- **Nuevo: exportar la partida.** START → OPCIONES → EXPORTAR PARTIDA copia la partida (JSON) al portapapeles para guardarla en una nota o pasarla a otro aparato.
- **Nuevo: la caja de texto** (`pedirTexto`) para el nombre del jugador, el de una planta y el de una variedad: A (o Intro) acepta y B (o Esc) cancela, salvo en el nombre del jugador.
- Tests: `npm test` 91/91 (pasos nuevos de las plantas con nombre, los cruces cortos y el recetario, exportar la partida, la cama, del carro de esquejes, de la genética, la orden de registro, la redada con la caja y los accesorios; el menú OBJETIVO con las misiones, el SMS de Toño a 3 días del plazo y las misiones de las partidas viejas); `npm run analisis` con los niveles, la orden y la redada nueva jugados (`docs/ANALISIS.md` § 2.7).

## App de Android 0.4.0 (Godot) · 9 de octubre de 2026

La app de Godot es la de Android y pasa las normas básicas de un juego para móvil (`docs/NORMAS-MOVIL.md`); la ficha de Google Play, en `docs/PLAY.md`.

- **Nuevo: icono de la app**, dibujado a mano (`tools/sprites/a-mano/icono.py`): una hoja de 7 foliolos verde fresco con el halo del foco detrás, sobre la ribera de noche (la orilla y el río). Clásico y adaptativo (Android 8+, entero dentro de cualquier máscara), nítido en cada densidad, en las dos APK; el de la ficha de Play, a 512. Antes, la app de WebView recortaba la hoja del título y la de Godot llevaba un dibujo de prueba.
- **Nuevo: pantalla de arranque** con el icono sobre el fondo del juego (sin el logo del motor), y la app se llama «Ribera Verde».
- **Nuevo: aviso de edad** la primera vez: juego de ficción para mayores de 18 años; «SALIR» cierra la app.
- **Nuevo: el título** con CONTINUAR, NUEVA PARTIDA, **OPCIONES** y **CRÉDITOS** (créditos, licencias enteras de Godot y de las fuentes, y privacidad, en un texto con scroll; las licencias, unas 80.000 letras, por páginas para que abran al momento).
- **Nuevo: OPCIONES** (en el título y en el menú START, en lugar de SONIDO): volumen de la música y de los efectos por separado (de 25 en 25 %), velocidad del texto (normal, rápido o al momento), sonido y, en el título, borrar la partida. Se guardan aparte de la partida y se recuerdan. En el HTML, las mismas OPCIONES en START (sin borrar partida).
- **Cambiado: el botón Atrás** andando por el mapa abre la pausa (el menú START) en vez de cerrar la app; en el título sale. Al volver a la app, el juego espera en pausa.
- **Cambiado: START, MÓVIL y SONIDO se tocan en 48 × 48 dp** como poco (el mínimo de Android), aunque se vean igual.
- `docs/PRIVACIDAD.md` (no recoge ningún dato) y `docs/play/` (icono 512, gráfico destacado y capturas).

## 1.10.0 · 8 de octubre de 2026

Sale con el arte del plan de producción (`docs/PLAN-PRODUCCION.md`, P3–P6 cerrados). Godot, 0.3.0.

- **Nuevo: la carpa por dentro con todo el equipo (lámina B de la vista C).** Con el arte, la carpa se ve siempre por dentro (vista C); la vista B queda para cuando falta el arte. Dibujado a mano (`tools/sprites/a-mano/equipo_c.py`, sin el generador de sprites), con la paleta de la campana aprobada:
  - **Focos LED de barras** (como los de 720 W de 8 barras: barras delgadas con aire entre ellas): 3 barras el de 100 W, 4 el de 200, 6 el de 480 y 8 el de 720, cada uno a su ancho real en cada carpa, con la cara de diodos encendida (apagados, en gris). Su luz es la suya: blanca de espectro completo, algo rosada, un haz por barra que baja hasta el suelo y se abre hasta las paredes de la carpa (según el ancho de la carpa, el del foco y cuántas barras lleva), con un charco más ancho en el suelo; el **CFL** también en las carpas de 200 cm (la campana aprobada, más pequeña).
  - **Macetas** de tela de 11 y 25 L y de plástico de 18 L, cada una a su tamaño, con la tierra a su altura.
  - **La planta muerta:** la de su porte, seca y marrón, más baja y quieta.
  - **Extras:** el filtro de carbón colgado arriba (el extractor tiembla), el ventilador de pinza con las aspas girando (con él, las plantas se mecen el doble de rápido), el depósito del goteo con el agua que le queda en la mirilla y, en el suelo, un ramal por fila con la llave y el microtubo de cada maceta; con garrafas, cada maceta lleva la suya a su tamaño, con el agua que le queda y las rayas en la curva del cilindro.
  - Cada maceta deja su sombra en el suelo, y el suelo de la carpa se oscurece hacia los bordes.
  - **La luz del foco, lisa:** el cono ya no lleva la textura de la imagen A, que era la sombra de las cortinas; queda un resplandor bajo la boca del foco y un haz central, en los mismos tonos y con el color de cada foco.
  - **El foco sube a medida que crecen:** cuelga a la distancia que pide la fase de las plantas (germinando y plántula, 1,5 veces la distancia de seguridad del foco; vegetativo, 1,4; floración y lista, la de seguridad: el LED de 720 W a 60, 56 y 40 cm) de la planta que lo tiene más cerca (de una muerta, a la distancia de seguridad), y sube con ellas: mientras crecen, nunca baja. Bajado, cuelga de dos poleas del techo, cada una con su tirador, y su luz baja con él.
- **Nuevo: temporizador en cada carpa:** en la pared, a su izquierda (en el piso y en la vista de carpa), con la rueda de pinzas del color del modo: **automático** (18 h de luz mientras crecen y 12 en floración, como hasta ahora), **18/6** (las que no florecen aún, no florecen: madres para sacar esquejes; gasta más luz) y **12/12** (florecen ya: el vegetativo dura la mitad y la cosecha baja hasta un 40 %; gasta menos). Se elige en la vista de carpa con ◀ desde el foco o desde la planta de la izquierda, y A; la factura de la luz va con las horas del modo.
- **Nuevo: el salón del piso.** El piso crece a 18 × 8 m: a la derecha, el salón, vacío al llegar (es la casa de la tía). Los muebles se compran en la **tienda online** (en el ordenador de la tía, en el PC gaming o en el móvil), se pagan con lo que llevas y, si no llega, con la caja fuerte, y llegan al día siguiente, montados (`12c-salon.js`; arte a mano, `tools/sprites/a-mano/salon.py`):
  - **Sofá de 2 plazas** (399 €, 180 cm): una cabezada de 1 h (+5 de vida) o ver la tele desde él.
  - **Tele de 43" con mueble** (449 €): las noticias (según tu calor: el tiempo, una detención en el puerto o la policía buscando un cultivo en el barrio) o un documental (landraces, hachís, bancos de semillas), 1 h.
  - **PC gaming con mesa** (1.490 €): jugar 2 h, el **foro de cultivo** (consejos de verdad: pH, humedad en floración, madres a 18/6, fugas de luz y hermafroditas, tricomas, secado y curado, abono y riego, distancia del foco) y la tienda.
- **Cambiado: el menú START**, con un icono por opción y lo que importa a la derecha (variedades de la Genoteca, kilos encima, SMS sin leer, plantas vivas, capítulo, sonido SÍ/NO); arriba, el día, la hora y el dinero.
- **Nuevo: botón MÓVIL** encima de la cruceta (y la tecla P): abre el móvil de un toque, sin pasar por START. Solo se ve andando por el mapa.
- **Cambiado: nada se pisa en pantalla.** Los avisos se apartan del HUD (a su derecha si caben y, si no, debajo), de la ficha de la carpa y de SONIDO; con un menú a pantalla completa salen encima de él, abajo, y no detrás. En el combate, el texto no pasa por debajo del menú. El rótulo del título baja si SONIDO le pisa la esquina. Auditado en 11 tamaños de pantalla (de 568 × 320 a 1920 × 1080) y 11 estados: 0 solapes (antes, 40 de 121).
- **Cambiado: los iconos, alineados con el texto y pixel perfect.** Cada icono se centra en su celda por lo que pinta y en la línea del texto, y sale a un múltiplo entero de sus píxeles en la pantalla (16, 32, 48… píxeles del dispositivo; los de 32, también a la mitad): todos los píxeles, iguales.
- **Cambiado: el cogollo de la Genoteca**, redibujado a mano: verde fresco, con los cálices apilados, pistilos naranjas y la escarcha de los tricomas (el de antes parecía seco y marrón).
- **Cambiado: las carpas del piso, a su medida también de fondo.** El frente ya iba a su ancho y alto reales a 16 px/m; ahora el techo va a medio fondo como la nevera y los muebles: +1 px la de 100 y la de 150 y +2 la de 120 × 120 (`tools/sprites/a-mano/carpas_mapa.py`).
- **Nuevo: iconos del equipo** (lámina 12, a mano): armario, carpa, LED, ventilador, filtro, garrafa y goteo, en la tienda, la mochila, la lista de plantas y el menú de focos (los LED, de barras; el resto de focos, la lámpara).
- **Nuevo: la nevera y las cajas a escala** (lámina 13, a mano): la nevera de 60 × 180 cm y las cajas de 40 cm a 1 casilla = 1 m, en el piso y en el almacén.
- **Nuevo: sombras y noche en el piso.** Los muebles (mesas, taburetes, nevera, cajas, mostradores, la gramola, la cama…) dejan su sombra en el suelo sin pisar la del vecino. De noche el piso se oscurece como la calle y cada carpa con plantas vivas deja delante una mancha de luz del color de su foco.
- Igual en Godot (0.3.0): 9 escenas de la vista C (LED y extras, garrafas, muertas) y 29 pantallas (con el piso de noche) comparadas con el HTML, 0 diferencias; la partida jugada con los mandos ve siempre la vista C.

- **Nuevo: el móvil.** En el menú START, estés donde estés (`12b-movil.js`):
  - **Llamar** a Kiko (un consejo), a Toño (lo que debes y hasta cuándo) y a Iñaki (la carga al por mayor del día).
  - **Agenda de clientes:** quien te compra en la calle te da su número (hasta 8, con nombre propio). Llamado, viene a buscarte a la calle en 20 minutos (+1 de calor), una vez al día y nunca con la policía detrás; desde casa, «Quedamos en la calle».
  - **Pedir a Kiko** lo del growshop (no semillas, carpas ni la prensa): un 15 % más caro y llega a casa al día siguiente por la mañana, con su SMS.
  - **Mensajes:** los SMS de Kiko, Toño, Iñaki, Molina y Darko se guardan (los 30 últimos).
- **Nuevo: el arcón y la mochila con tope.** Lo que llevas encima (cogollos y rosin) tiene tope: la mochila 1 kg, la bolsa de deporte 3 kg (35 €, capítulo 3) y la maleta con ruedas 10 kg (90 €, capítulo 5). Al cosechar, lo que no cabe va al arcón de casa, entre la cama y la nevera: guardar todo, guardar o sacar un lote (hasta el tope; de la caja fuerte, igual). Un control en la calle no lo ve; una redada se lo lleva (no la caja fuerte) y Darko, la mitad (y cuenta para que entre a robar). La mochila del menú enseña las dos cosas.
- **Nuevo: el clima de la sala** (`09c-sala.js`). Temperatura y humedad según el mes (12 días son un año; el día 1 es abril), de día o de noche, el calor de los focos encendidos (el sodio calienta 2,5 veces más que el LED), la humedad de las plantas y los extractores con filtro. Fuera de 18-30 °C o 40-60 % las plantas crecen más despacio (−6 % por grado y −1,5 % por punto) y, con la humedad por encima del 60 % en floración, les sale moho (−0,1 de salud por hora y punto de más; lo avisa al despertar). Kiko vende el termohigrómetro (12 €; sin él, PLANTAS enseña «¿?»), el calefactor, el humidificador, el deshumidificador y el aire acondicionado: son termostatos (el calefactor sube hasta 6 °C, el aire baja hasta 12, el humidificador sube 15 puntos y el deshumidificador baja 20), solo trabajan con plantas y se pagan en la factura de la luz. Lo pedido por el móvil no se vuelve a vender en la tienda.
- **Cambiado: el riego automático, en dos niveles.** Antes el goteo regaba la mitad para siempre. Ahora:
  - **Garrafas de riego** (15 €, capítulo 1, una tanda por carpa): una garrafa con gotero junto a cada maceta, de 0,65 L por litro de su tierra (16 L la de 25 L): le dura media cosecha. «Rellenar garrafas» en la vista de carpa, que enseña los litros que quedan.
  - **Riego por goteo** (1.200 €, capítulo 4; antes 55 €): un depósito grande con bomba para toda la carpa de 6,5 L por litro de tierra que admite (650 L la de 100): unas cinco cosechas con la carpa llena. Se rellena con «Rellenar depósito». Al ponerlo, las garrafas de esa carpa vuelven a la mochila. Un goteo de una partida vieja sigue puesto y se rellena hasta su nuevo tamaño.
  - Los dos riegan igual: la planta que baja del 50 % vuelve al 100 % gastando la mitad de los litros de su maceta por cada 100 %; vacío, no riega. En la vista B, cada maceta lleva su garrafa detrás a la derecha (de 5 a 16 L, a su tamaño real, con el agua que le queda y el tubo del gotero) y el depósito del goteo va al lado de la carpa a su tamaño real (de 234 a 975 L: un cilindro de 0,6 a 1 m de ancho, con los aros curvados como el cilindro y un tubo de nivel con el agua que le queda); su manguera entra por la pared derecha y baja al suelo, de ahí sale un ramal por detrás de cada fila y cada maceta tiene su llave y su microtubo, que sube por su lado hasta el borde, a la altura de su maceta, y entra en la tierra; la vista C también las dibuja (ver arriba); al cambiar la maceta, su garrafa queda llena. Una cosecha gasta ~1,3 L de agua por litro de tierra (1-1,7 según foco, maceta y variedad: medido con el juego).
- **Arreglado: los restos de las cortinas en la vista C.** La luz del foco aún tenía 40 píxeles de los brillos de las cortinas junto al suelo (x 32-35 y 203-207), fuera de la bandeja; borrados.
- Igual en Godot: los cuatro cambios, con sus 5 pasos en la historia (82, 0 diferencias con el HTML).

- **Cambiado: la carpa por dentro (vista C), plateada.** La pared verdeazulada con cortinas de la imagen A da paso a la tela plateada (mylar) y el armazón negro de las carpas del piso y de la vista B: vetas verticales, laterales más oscuros hacia delante, la bandeja blanca con su rejilla, los postes y la cremallera de la puerta abierta. Misma pared del fondo y laterales, así que plantas, macetas, focos y luz van donde iban; la luz del foco pierde los brillos que tenía pintados en las cortinas. Dibujada a mano (`tools/sprites/a-mano/carpa_c.py`). Igual en Godot.
- **Nuevo: tope de tierra por carpa.** Además de la maceta más grande que cabe en cada plaza, la tierra de todas las macetas de una carpa no pasa de 100 L por m² de suelo (`LITROS_M2`; 36 L el armario de 60, 64 el de 80, 100 la carpa de 100, 144 la de 120 y 150 la de 150). «Cambiar maceta» solo ofrece las que caben y, si no cabe ninguna por la tierra, lo dice («No cabe más tierra en la carpa (tierra 132 de 144 L)»); la ficha de la carpa en PLANTAS enseña el tope y lo puesto. Igual en Godot.
- **Cambiado: la carpa abierta, con las plateadas.** La vista B (desde la lámina B de esta versión, solo cuando falta el arte de la vista C) ya no pinta la carpa en 3/4 por código: pinta de frente la carpa plateada aprobada de su tamaño (`carpa-<t>-vista`, las 5, también las de 80 y 120) y las macetas, plantas, focos y extras se colocan sobre su suelo, que se cierra hacia el fondo. La escala pasa de 48 a 60 px/m de ancho y alto, la del sprite: el foco, a 28 cm del techo, cuelga justo bajo el techo de dentro del dibujo, y nada de lo que cuelga sube de ahí; el depósito del goteo va al lado de la carpa, con el tubo por la puerta. Sin atlas sigue la de 3/4. Igual en Godot.
- **Cambiado: el rosin, como la flor.** La caja fuerte lo guarda y lo saca («Guardar rosin» / «Sacar rosin», y también «Guardar todo» y «Sacar todo»), en el mismo hueco que los cogollos; lo de dentro no lo toca Darko, que se lleva la mitad del de fuera, y la redada que encuentra la caja se lo lleva también. Los ladrones y el robo de Darko cuentan el rosin como la flor de la que sale (1 g = 5 g). La mochila enseña el rosin de la caja. Igual en Godot.
- **Nuevo: perder el último autobús.** Fuera de hora, el poste de la parada ofrece «Esperar al de las 7:00» (el reloj corre hasta las siete y sigue el viaje); en Mendialde, la cama de casa de ama: «Dormir hasta las 7», sin robo de Darko ni avisos de las plantas del piso.
- **Arreglado: la barra de sospecha, al momento.** El HUD la repinta en el fotograma en que cambia (antes, hasta 250 ms tarde). Igual en Godot.
- **Nuevo: el armario de 80 y la carpa de 120 con arte** (`tools/sprites/a-mano/carpas.py`), alargando por dentro el arte aprobado de sus vecinas (de 60 y de 100): solo columnas y filas que ya estaban, misma paleta. Aprobados los de la vista B; los del piso, pendientes de aprobación.
- **Mandos a la medida del pulgar.** Se miden en milímetros (1 px CSS = 1/160 de pulgada) y van donde descansan los pulgares con el móvil en horizontal: cruceta de 24 mm (brazos de 8; antes 19 y 6,5 en un móvil de 360 de alto) con el centro a 16 mm del lado y 18 de abajo (antes 12 y 12), A y B de 10,5 mm (antes 8,6) inclinados 28°, A a 12 mm del lado y 19 de abajo, START encima de A, al alcance del pulgar (antes arriba del todo), y SONIDO arriba a la derecha, de 7 mm de alto (antes 4). La cruceta es de un dedo: se desliza de una flecha a otra sin levantarlo y responde 3 mm por fuera de la cruz; A y B, 2,5 mm por fuera de cada botón. En un móvil estrecho encogen hasta que el escenario de diálogos cabe entre ellos (en 568 × 320, del tamaño de antes); el escenario se estrecha para dejarles sitio (740 × 360: 1,46 px por píxel en vez de 1,9; nunca menos de 1,3), también con la muesca a un solo lado. En el combate, la caja de vida se aparta de A, B y START. Si el juego pierde el foco con un dedo puesto (otra app, la pantalla apagada), los mandos se sueltan. Igual en Godot.
- **Nuevo: la comarca, por biomas, y el autobús.** Además de Ribera Verde (la ciudad grande: el barrio, el barrio alto y los astilleros), dos ciudades pequeñas y dos pueblos, cada uno con sus casas, sus clientes y su riesgo (`ZONAS`): **Puerto Viejo** (40 × 24; casas marineras de colores, paseo y pantalanes; un agente de patrulla, ladrones ×0,6, el gramo ×1,15; turistas), **Valdehierro** (40 × 24; bloques de ladrillo, la fundición y un solar vallado; un agente, ladrones ×1,4, el gramo ×0,9), **Mendialde** (48 × 34; caseríos, plaza, maizal y manzanal) y **Errotabarri** (36 × 24; el río, el puente y el molino), los dos pueblos con sin policía, ladrones ×0,1 y un solo cliente al día. Se va en **autobús**: en el poste de cada parada (de 7:00 a 21:00), a dónde, cuánto (2–3 € desde Ribera Verde; entre dos de fuera, la suma) y cuánto tarda (20–40 min, que corren en el reloj). Un vecino en cada sitio (vecina, excursionista, turista y obrero) y sus carteles.
- **Nuevo: el prólogo en el pueblo.** La partida empieza en el caserío de la familia, en Mendialde: Kiko llama por teléfono, ama deja una nota y un táper de alubias en la nevera (un bocata) y el primer autobús, que paga ama, te deja en la parada de enfrente del piso. Las partidas guardadas de antes siguen en el piso.
- **Arreglado: los árboles, a escala, y el arte de cada sitio.** El árbol medía 1,5 m: ahora 5,8 m (6 m reales), con su sombra y tapando lo de detrás; los lindes de los mapas son monte (bosque espeso) y seto, y ya no hay nada escondido bajo una copa (los clientes no salen tapados). La comisaría (sillar, puerta doble) y el almacén (nave de chapa, puerta corredera) tienen su fachada en vez de la gris de Txaro; caseríos con su puerta, casas marineras, bloques de ladrillo, la fundición y la parada, todo dibujado a mano (`tools/sprites/a-mano/mundo.py`, sin el generador de sprites). Los objetos altos ya no aparecen de golpe al entrar en pantalla.
- **Cambiado: el mundo, menos cuadriculado.** Los árboles y el monte ya no van a compás de la rejilla: cada uno se corre unos píxeles (hasta 6 a los lados y 3 arriba o abajo) y la mitad va en espejo, siempre igual para la misma casilla; hay dos árboles nuevos (un árbol alto de copa estrecha y el manzano). La hierba lleva detalles sueltos (flores, matas, piedras y hojas) en 1 de cada 4 casillas y los firmes nuevos, variantes (juntas, musgo, manchas, charcos, baches y grietas). Los bordes de los mapas de la comarca entran y salen y hay bosquetes. **Mendialde** crece a 48 × 34 y tiene partes: arriba, el barrio viejo por pistas de hormigón; en medio, la carretera y la plaza; abajo, las afueras por una pista de tierra (el maizal, el manzanal y una borda). **Errotabarri** (36 × 24) no tiene asfalto: una pista de tierra cruza el río, que ahora serpentea, por un puente de madera. **Valdehierro** tiene la carretera rota (baches, parches y la raya borrada) y una nave entre los bloques. Casas de varios tamaños, parecidas entre sí: el caserío pequeño (6 × 5), la borda (4 × 4) y las casas marineras de 3 × 5 y de 5 × 7 (dos pisos) de Puerto Viejo. La vecina, el excursionista, el turista y el obrero salen ya con su sprite del atlas (el manifiesto los tenía y el atlas no se había rehecho). Todo dibujado a mano (`tools/sprites/a-mano/mundo.py`), igual en Godot; el barrio, el barrio alto y los astilleros conservan su trazado (solo se mueven sus árboles).
- **Nuevo: la caja fuerte de la tía.** Detrás del diploma de la Copa de 1998 hay una caja con rueda de cuatro cifras; la pista está en las notas del ordenador («la combinación, el año en que lo gané») y dentro hay 300 €. Caben 20.000 € y 2 kg, y lo que está dentro no va encima: no cuenta para los encuentros ni para el soborno, y no te lo quitan un control, un ladrón ni Darko. En una redada la encuentran 1 de cada 4 veces. Desde el capítulo 4, por el ordenador, la **caja empotrada** (380 €, la instala Kiko al día siguiente): 50.000 € y 2,5 kg. La luz, el ordenador y la multa de la redada se pagan de fuera y, si no llega, de la caja; la mochila enseña las dos cosas.
- **Nuevo: el mapa crece.** Dos zonas de 40 × 30 con su riesgo: el **barrio alto**, al norte (plaza del Ensanche y la comisaría; 2 agentes de patrulla también de día y la mitad de ladrones; pijos y turistas desde el capítulo 3), y los **astilleros**, al este del muelle (el almacén; un solo agente, también de noche, el doble de ladrones y el gramo un 20 % más caro, pero son las esquinas de Darko: 1 de cada 3 ventas acaba en pelea). Y tres interiores: la casa de Txaro, la comisaría y el almacén. Cada zona tiene sus farolas y su secreto (80 € en un arbusto del barrio alto, 2 sprays en los astilleros).
- **Nuevo: patrullas de policía que se ven.** La policía ya no sale al azar al dar un paso: los agentes andan por la calle (desde el capítulo 2; 1 de día y 2 de noche en el barrio, 2 en el barrio alto, 1 en los astilleros, Puerto Viejo y Valdehierro, ninguno en los pueblos), siguen recto, se paran a mirar y giran (`10b-patrulla.js`). Ven 5 casillas hacia delante en cono, si no tapa un edificio, un árbol, un seto o unas cajas; de día se ve el cono, de noche no.
  - **Sospecha:** si un agente te ve con algo encima, se llena la barra SOSPECHA del HUD: de día, despacio y con aviso («Un agente te está mirando»); de noche, 2,5 veces más deprisa y el aviso («Oyes pasos detrás de ti») llega tarde. Sube más con más gramos (hasta 100) y con calor, y la protección de Molina la divide por 2,5. Sin verte, baja. Vender con un agente a 5 casillas o menos (aunque no mire) la sube 60 de golpe. Si una persecución deja a un agente fuera de la calle, vuelve a ella; si al amanecer se va el que te seguía, lo has despistado. Al caer KO, el ladrón también se lleva la mitad del rosin, y ahora lo dice.
  - **Alarma:** llena, suena la alarma («¡ALTO, POLICÍA! Corre (B): métete en un portal o aléjate.») y, tras 0,6 s quieto para dar tiempo a reaccionar, el agente corre a por ti. Corriendo le sacas distancia; andando, no. Si se pone a tu lado cuando estás parado, control (el de siempre: sobornar, hablar, huir o entregar). Te pierde si entras por una puerta, sales del mapa o subes al autobús, o a más de 10 casillas y 4 s sin verte. Tras un control, 30 s de tregua.
  - Lo de la caja fuerte no cuenta: sin nada encima, ni sospecha. Los ladrones siguen saliendo al azar, pero no mientras te persigue un agente.
- **Nuevo: rosin.** Kiko vende una prensa (250 €, capítulo 3). En la mesa del piso, «Prensar rosin»: de 5 g de cogollo sale 1 g con el triple de THC (hasta el 75 %), en media hora. Lo compran los catadores, clientes nuevos con su propio bocadillo (una gota ámbar): 1-3 g, a 10 + 0,6 × THC el gramo (unos 42 € al 54 %); 2 al día en el barrio y 1 en los astilleros, Puerto Viejo y Valdehierro. Prensar compensa desde el 12,5 % de THC de la flor, y cada gramo vendido sube el calor 2,5. La mochila y el HUD enseñan el rosin aparte; en Godot, lo mismo.
- **Cambiado: el guion, completo** (los 8 problemas de `docs/ANALISIS.md`):
  - el **capítulo 4** pide sacar en la mesa 2 variedades de receta y cosechar una planta de cada (antes se pasaba solo comprando semillas);
  - el **primer plazo** corre desde que aparece Toño («tienes siete días para el primer pago»); si tardas más de 2 días en ir al bar, Baltasar te recibe con «Llegas tarde»;
  - **Darko** roba el piso en el capítulo 7 (la primera vez que duermes con más de 1.000 € o 100 g fuera de la caja se lleva la mitad) y desde entonces vigila los astilleros;
  - **Baltasar** da encargos en el imperio: 2 kg (5 y 10 kg en los rangos altos) a 6 €/g, entregados de noche a Toño en el almacén en 2 días; si fallas, reputación −10 y 5 días sin encargos;
  - al **tercer plazo vencido**, Toño se lleva la carpa más grande del piso con sus plantas (sin carpas, la mitad del dinero);
  - la Copa ya no es «el sábado»: se juega «estos días»;
  - **Molina** cobra 1.500 € cada 10 días, en la comisaría del barrio alto, y avisa por SMS cuando se acaba;
  - el objetivo del capítulo 2 dice «vendiendo»;
  - y la abuela Txaro, en su casa desde el capítulo 4, pide 10 g de una índica y da 3 semillas de Chitral Kush.
- **Cambiado: el equilibrio de la calle.** Al por mayor sube el calor 2 + 1 por cada 100 g (antes, por cada 250 g); el soborno suma el 5 % del dinero que llevas encima; los ladrones, desde el capítulo 5, tienen 4 de vida más y pegan 1 más.
- **Arreglado: las puertas de los edificios grises y las alturas.** En la casa de Txaro, la comisaría y el almacén la puerta ya cabe: las dos ventanas de abajo se apartan 9 px hacia fuera (`fachada_puerta.py`, fachada `gray-puerta`) y la puerta es una sola, la de casa, sin pisar la pared. La farola mide 3,5 m (antes 1,69), el mostrador y la barra 1 m (antes 0,69; la barra ya es más alta que los taburetes) y la gramola 1,5 m (`alturas.py`, retoque a mano, sin créditos); las ventanas y los carteles de pared (el diploma) se cuelgan a 0,9 m, las baldas de las plantas a 1 m y el botellero a 1,05 m (`ALZA`).
- **Arreglado (revisión):** Toño ya no pide el encargo en el almacén cuando el plazo se acabó («El plazo se acabó. Don Baltasar ya te escribirá.»); Darko y el aviso de la plaza no vuelven a salir en el pueblo desde el capítulo 7.
- **Nuevo: análisis del guion y de los riesgos de la calle** (`docs/ANALISIS.md`, `npm run analisis`): la historia y las misiones, probabilidades de ladrones por paso, por zona y por trayecto, la sospecha y la huida de las patrullas, cada estrategia de combate, el soborno, el calor, la redada, la Copa y la caja fuerte. Las tablas salen de un modelo exacto y se comprueban jugando cada caso con las funciones del juego, también los viajes y la redada con la caja llena.
- **Nuevo: el juego entero en Godot 4 (`godot/`, 0.2.0).** Lo que empezó como corte de prueba (la vista C y un ciclo de cultivo) es ya el juego completo portado a Godot 4.3: el barrio, el piso, la tienda y el bar con sus personajes y clientes, la historia de los 8 capítulos con la deuda, el imperio y el final, el cultivo entero (esquejes, cambio de maceta y de foco, extras, Genoteca, banco de semillas y mesa de genética), la carpa en vista B y en vista C, los combates, el título y la intro, los menús, el sonido y el guardado. Sale como APK aparte (`npm run godot:apk` → `dist/ribera-verde-godot.apk`, paquete `com.riberaverde.godot`), que se instala al lado del de siempre.
  - **Igual que el HTML, comprobado:** la historia 1 → 8 con el mismo piloto y el mismo azar que `npm test` (77 pasos, con la caja, las zonas, el guion nuevo, el prólogo, el autobús, el rosin y las patrullas; 0 diferencias en diálogos, estado y dónde está cada cosa); 27 pantallas pintadas por los dos y comparadas píxel a píxel (el piso, la calle de día y de tarde, la tienda, el bar, el barrio alto, los astilleros de noche, la casa de Txaro, la comisaría, el almacén, Mendialde, Errotabarri, Valdehierro, Puerto Viejo al atardecer, una patrulla de día con su cono y otra de noche persiguiéndote, la vista B y la C, los combates, los títulos y la intro: lo opaco, idéntico; lo que se mezcla, como mucho a 4 de 255 por canal); la vista C, los ciclos de cultivo, la cama y la cosecha como en el corte.
  - **Jugado con los mandos:** una partida nueva desde el título (con el nombre escrito a mano), el menú START entero, un paseo por la calle y un ciclo de cultivo de punta a punta, andando hasta la carpa y hasta la cama, con el dedo, el teclado y el ratón, y CONTINUAR desde el título (`tests/ciclo.gd`).
  - Los mandos, menús, diálogos, avisos y el HUD van como en el HTML; en el ordenador, los mandos salen del tamaño de un móvil.
- **Nuevo en el HTML: barras, avisos y daños de plaga** (los tenía solo el port de Godot). Encima de cada planta, una barra de agua (roja y parpadeando por debajo del 30 %: toca regar) y otra de cosecha (dorada y parpadeando cuando está lista), con una «!» roja si tiene plaga; las de delante de la planta elegida, en transparencia como su planta, y ninguna pisa a otra ni al cursor. Al despertar, un aviso dice qué plantas han cogido plaga (y cuánto insecticida queda), cuáles la siguen teniendo y cuáles se han secado del todo esa noche. En la vista C, la plaga se ve en la planta: manchas amarillas y pardas y punteado en las hojas, telilla y podrido en los cogollos, sacados de los píxeles de cada sprite y más fuertes cuanta menos salud le queda; tratada, vuelve a ser la de siempre.
- **Nuevo: cifras reales** (`docs/ECONOMIA.md`, generado con `npm run docs`). Lo único comprimido es el tiempo: un día de juego son unas 4 semanas de cultivo.
  - **Cosecha por gramos por vatio:** cada foco da `W × g/W` por cosecha (CFL 0,25, sodio 0,45–0,55, LED 0,65–0,85; abonando, ×1,25), repartidos entre las plazas de la carpa (una plaza vacía es luz perdida), con el rinde de la variedad y un tope por maceta de unos 8 g por litro (56 g en 7 L, 210 g en 25 L). La carpa enseña sus W/m² y la ficha de cada variedad, sus g/m².
  - **Luz:** 392 h de foco y 672 h de extras por día de juego a 0,16 €/kWh: CFL 8 €, sodio 400 W 25 €, LED 720 W 45 €. El ventilador (25 W) y el extractor (75 W) también gastan.
  - **Precios de growshop:** focos de 85 a 950 €, carpas de 90 a 150 €, macetas de 2 a 4 €, abono de 1 L (4 dosis) 14 €, insecticida de neem (3 tratamientos) 12 €.
  - **Calle:** 6,4–10 €/g según el THC. **Multas:** 601 € en la calle (la mínima de la Ley de Seguridad Ciudadana) y hasta 3.000 € en una redada.
- **Nuevo: semillas como en un growshop.** Feminizadas, a precio por semilla (5–10 €), en sobres de 1, 3, 5 y 10 con descuento y, desde el capítulo 3, bolsas de 50 a granel. El banco del PC vende sobres de 10 (20–45 €). Al cosechar, una feminizada casi nunca da semilla (12 % hermafroditas, 1–3); las regulares (las landraces, como el Afghani que te da Kiko, y tus líneas fijadas) dan 1–3, y una línea sin fijar se poliniza entre ella y da 2–5. Así nunca te quedas sin Afghani ni Hindu Kush para las recetas.
- **Nuevo: fenotipos.** Cada semilla es una planta distinta (THC y gramos, cada uno por su lado). La ficha de cada variedad dice su tipo (landrace, línea estable, cruce F1 con sus padres, polihíbrido o F1–F3 propia) y cada cuántas plantas sale un **fenotipo estrella** según su pureza: 1 de cada ~16.000 en una línea estable, ~2.000 en un F1 de tienda, ~100 en una landrace, ~60 en un polihíbrido y ~40 en una F2. La estrella va a un lote aparte (★), que se vende y se presenta a la Copa por separado. Sustituye al ×0,8–1,1 de las F1 de la 1.9.
- **Nuevo: esquejes.** A una planta en crecimiento se le saca un esqueje: es la misma planta, con su fenotipo. Se planta desde el menú de semillas (empieza de plántula) y se seca si no se planta antes de que acabe el día siguiente. Así se guarda una estrella.
- **Nuevo: venta al por mayor.** Desde el capítulo 3, Iñaki carga lotes de 100 g para arriba a 3,2–5 €/g, una vez al día y hasta 1 kg.
- **Cambiado: la deuda, a escala.** 30.000 € en plazos de 3.000, 12.000 y 15.000 €; intereses del 20 % del plazo, Copa de 5.000 € y protección de Molina por 1.500 €. Con las cifras nuevas, los plazos se pagan en unas 4, 8 y 9 cosechas, lo mismo que antes (simulación en `docs/ECONOMIA.md`).
- **Nuevo: tu imperio.** Saldada la deuda («DEUDA SALDADA» en vez de «FIN»), el capítulo 8 sigue con rangos por lo facturado desde el último pago: Cultivador, Proveedor del barrio (25.000 €), Distribuidor de la ría (100.000 €) y Mayorista del norte (250.000 €). Cada uno sube lo que Iñaki carga al día (1, 2, 5 y 10 kg) y llega con un SMS.
- **P3 del plan de producción: vista C (corte de prueba aprobado).** La carpa se ve por dentro a toda la altura de la pantalla, como la imagen A del tablero de estilos, y su arte sale de esa imagen: pared, luz, campana del foco de sodio, maceta de 7 L e índica en floración.
  - La pared solo lleva la tela, con sus brillos y sombras, sin la forma del cono de luz. Macetas y plantas tampoco llevan la luz pintada.
  - La luz del foco es una capa aparte que se pinta delante de todo (pared, macetas y plantas) y se apaga con el foco.
  - Cada carpa va a su escala, con la boca del foco a su altura real. Las copas no pasan de la distancia segura, tampoco en el armario 80 con dos filas.
  - A los lados de la carpa, el cuarto queda a oscuras.
  - Mientras falte arte para algo de la carpa (otros focos, macetas, extras, fases o portes), se ve la vista B.
  - Se descarta la lámina 1 (fondo del cuarto para la vista B), porque no se parecía a la imagen A.
- **P3, lámina A (el CFL, pendiente; la híbrida, sustituida por la planta A, abajo): el CFL y la híbrida en el armario 60.** La vista C ya sale con el foco CFL y con la Skunk #1 (híbrida) en sus 5 fases: germinando, plántula, vegetativo, floración y lista.
  - La luz del CFL es la misma capa de luz con su color frío y más suave. Apagado, el tubo se ve gris.
  - Cada fase tiene su sprite a su tamaño (entre ×0,75 y ×1,33 del real, como en la vista B), y más alta quiere decir más nudos: más pisos de ramas y más cogollos, no los mismos estirados (lista de 99 px, 11 nudos; de 40, 3). Floración y lista comparten sprite. Con el CFL la planta sube hasta 10 cm del foco; con el sodio de 250 W, hasta 30.
  - La híbrida está dibujada a cada alto (floración y lista, de 40 a 99 px; vegetativo, de 18 a 52): más baja, en floración o por la distancia al foco, es otro dibujo con menos nudos, no el grande con trozos de menos.
  - La índica, más baja que su sprite, pierde pisos de ramas enteros del medio (el más bajo que quepa; el de arriba y el de abajo se quedan, para que no asome el corte de un piso como un estante) y filas de tallo pelado, sin aplastar los píxeles; la de 36 (carpas de 100 y 150), por ahora solo filas de tallo pelado.
  - La híbrida está dibujada a mano, sin el generador de sprites: hojas de abanico grandes abajo, ramas con colas a los dos lados, cogollos pegados al tallo, la cola arriba y pistilos naranjas, en verde frío (paleta A). La de antes, montada con trozos de la índica, no se leía como cannabis.
  - Todas las híbridas comparten ese arte (cada una con el color de sus cogollos). Las índicas siguen en la vista B hasta la floración y las sativas, siempre. En las carpas de 200 cm, el CFL y la híbrida en floración y lista de la 100 y la 150 también, hasta que llegue su arte.
- **P3, planta A (aprobada; el vegetativo y los cogollos sin pera, pendientes de visto bueno): la forma sale de la genética.** Una sola planta, dibujada a mano, para índicas, híbridas y sativas en las 5 fases: baja, despuntada y en mainline, con una corona de 6 ramas y sus colas en zigzag (3 detrás, más altas, y 3 delante), con aire entre las puntas; cada rama pelada abajo (lollipop), yemas en pares cruzados con sus hojas y cogollos de cálices con pistilos y tricomas. En vegetativo, la misma corona con hojas de abanico en cada nudo y un brote en cada punta.
  - **Cogollos sin forma de pera:** cada cogollito de la cola es ancho arriba y estrecho abajo, con las puntas de los cálices hacia arriba y afuera, y las yemas de los nudos son dos cálices con una hoja de azúcar. Con una sola punta arriba y la base redonda, parecían peras.
  - **% índica de cada variedad** (dato real de las 41) y su **tono de hoja**. El porte sale de ahí: índica desde el 70 %, sativa por debajo del 30 % e híbrida entre medias. La índica tiene foliolos anchos, colas gordas y hoja oscura; la sativa sube más, con internudos más largos, colas largas y finas, 9 foliolos estrechos y hoja clara. Con esto, la Mango Kush pasa a híbrida y la Fire OG, a índica.
  - **Tamaños de lista:** índica 60 cm de ancho y 65 de alto, sativa 55 × 90 e híbrida 58 × 70 (despuntadas).
  - **Cruces nuevos** (los que no son de receta): el F1 sale en un X % de la madre (al azar, del 30 al 70 %) y el resto del padre: su % índica, su tono de hoja y el color de sus cogollos se mezclan en esa proporción. La Genoteca lo dice en la ficha: «Índica 62 % · sativa 38 % · 60 % madre · 40 % padre».
  - **Cada planta, la suya hasta la F4:** el fenotipo tira también el % índica de la planta alrededor del de su variedad (σ 0 en una línea estable, 3 en un F1 de tienda, 8 en tu F1, 15 en la F2, 10 en la F3 y en una landrace, 12 en un polihíbrido). Su porte y su tono de hoja salen de ese %: dos plantas de la misma F2 pueden salir una índica y otra sativa.
  - En la carpa, cada planta usa el dibujo más ancho (38 o 32 px) que deja aire con las de su fila y con las paredes, y el fotograma de su alto (hay uno cada 2 px), así que ya no pierde pisos de ramas.
  - Sustituye a la híbrida de la lámina A y a la índica de la imagen A (retiradas en el manifiesto). El atlas pesa 220 KB más.
- **P2 del plan de producción: vista de carpa B.** La carpa se abre recortada en 3/4, como en la 1.6–1.7, pero a escala real (48 px/m de ancho y alto, 24 px/m de fondo), con un foco centrado y la luz recortada a la carpa. Plantas en 3 portes (índica, sativa e híbrida). Todo procedural hasta P3–P4: `npm run sprites:huellas` saca las huellas de las láminas. `npm run plano` mide la vista B (29 de 35 piezas entre ×0,94 y ×1,06; germinando y plántula, ×2) y saca `docs/plano/vista-b.png`.
- **P1 del plan de producción** (decisiones D1–D6 aprobadas): datos y reglas del equipo nuevo.
  - **Armario 80×80** (90 €, capítulo 3): sustituye al de 60 en el sitio A. 3 plazas (la de atrás centrada), focos de hasta 400 W y macetas de hasta 18 L.
  - **Carpa 120×120** (150 €, capítulo 5): tercera carpa, en el sitio C nuevo, junto a la cama, cuando ya hay carpa en B. 6 plazas, hasta 720 W y 25 L. El máximo pasa de 8 plantas a 15.
  - **LED 100 W** (110 €, capítulo 1): el primer paso por encima del CFL.
  - **Extras**, uno de cada por carpa: ventilador de pinza (20 €, cap. 1, plagas ×0,7), extractor con filtro de carbón (110 €, cap. 2) y riego por goteo (55 €, cap. 3, el agua baja a la mitad). Al comprarlos, «¿Te lo pongo ya?»; si no, desde la vista de carpa (▲ hasta el foco y A). La ficha del foco enseña los que tiene la carpa.
  - **Regla nueva, el olor:** cada carpa sin filtro con alguna planta en floración suma +2 de calor al día (sale también en el aviso de la cama).
  - **Piso:** la ventana y el diploma de la pared pasan a (9,1) y (7,1), donde no los tapa ninguna carpa. El hueco de C se marca en el suelo cuando ya tienes carpa en B.
  - **Tienda:** un extra solo se ofrece si alguna carpa lo necesita y no lo llevas ya en la mochila.
  - **Cambiar de carpa:** cada planta y cada maceta se quedan en su carpa y su plaza (antes las plazas nuevas iban al final de la lista, lo que con el armario 80 habría movido las plantas de la carpa del fondo).
- **Nuevo: distancia segura en la vista de carpa.** Cada maceta va en el centro de su parte de la carpa, lo más separada posible (30 cm entre centros en el armario 60, 40 en el 80 y la carpa 120, 50 en las de 100 y 150). Una planta en floración ya no invade a sus vecinas ni las paredes: su copa se dibuja como mucho del hueco que le toca, menos 4 cm de aire, y su cima se queda a la distancia de seguridad del foco (CFL 10 cm, LED 25–40, sodio 30–50), como si la podaras y la doblaras. Con una plaza de atrás elegida, la fila de delante se ve en transparencia. Tabla en `docs/PLANO.md` §6.
- **Corregido:** el menú se redibuja al girar o cambiar el tamaño de la pantalla. El abono se llama igual en la tienda, la mochila, el suelo y los diálogos (antes, «fertilizante» en unos sitios). Al empezar los capítulos 5 y 7, la partida se guardaba antes de poner el plazo nuevo: si cerrabas sin dormir, al volver debías 0 € y podías saltarte 12.000 o 15.000 €; ahora el plazo va antes y una partida guardada así lo recupera al cargar. Al saldar la deuda sale el rótulo «CAPÍTULO 8 · Tu imperio», y el objetivo de cada capítulo espera a que acabe su rótulo en vez de taparlo. Las cifras de 4 cifras llevan punto de miles, como las demás (3.000 €, no 3000 €).
- **Partidas viejas:** una partida de la 1.9 carga igual (mismas plazas, plantas y macetas; extras a 0). La deuda pasa a la escala nueva del capítulo en que estás (los intereses ya cobrados se pierden) y el plazo abierto vuelve a contar desde que cargas, con sus 7 o 10 días; una partida acabada empieza el imperio desde cero.
- **Tests:** `npm test` 52/52 (de 50): semillas regulares y feminizadas al cosechar; una partida de la 1.9 con un plazo abierto y una guardada sin plazo; el plazo de los capítulos 5 y 7 ya está en lo guardado; armario 80, extras y carpa 120; Iñaki al por mayor; el imperio a 25.000 €; fenotipos (200.000 plantas por tipo: la frecuencia de estrellas cuadra con la de la ficha y va de la línea estable a la F2); esquejes (el clon guarda el fenotipo y su cosecha va al lote ★; sin plantar se seca); cifras reales (CFL ≈ 0,3 g/W, LED 720 W ≈ 1–1,35 g/W y 45 € de luz, tope de la maceta). `npm run test:arte` 24/24, con la vista B y su distancia segura (las 5 carpas con cada foco y maceta) y la vista C (las 5 carpas con sodio y la de 60 con el CFL y la híbrida en sus 5 fases).

## 1.9.0 · 6 de octubre de 2026

- **Nuevo: las genéticas de Strainmon.** La Genoteca pasa de 23 a 41 variedades con la información de `../src/species.js`, todas con nombre real y su historia (se lee en la Genoteca y en el banco).
  - 12 landraces: Michoacán, Punto Rojo, Thai, Luang Prabang, Chitral Kush, Nepalese, Congolese, Lamb's Bread, Kif, Beldia, Oaxaca y Panama Red.
  - 6 híbridos clásicos que salen de cruzarlas: Haze (Punto Rojo × Thai o Michoacán × Thai), Northern Lights (Afghani × Thai), Afghan Kush (Afghani × Hindu Kush), Shiva Skunk (Northern Lights × Skunk #1), Silver Haze (Haze × Northern Lights) y Super Silver Haze (Silver Haze × Skunk #1). 20 recetas en total.
  - Fuera las dos reliquias inventadas de Strainmon y las variedades con nombre de persona.
- **Nuevo: estabilizar.** Lo que sale de un cruce nuevo es una F1: sus cosechas dan gramos desiguales (×0,8–1,1; el THC no cambia, para no poner en riesgo la Copa). En la mesa de genética, «estabilizar» cruza la variedad consigo misma: gasta 2 semillas y guarda 1 de la generación siguiente, así que entre generación y generación hay que cultivarla. En la F4 la línea queda fija; también se puede estabilizar sin tener semillas de otra variedad. La Genoteca dice en qué generación va cada una.
- **Nuevo: banco de semillas.** Desde el capítulo 2, el ordenador de la tía vende sobres de 3 semillas de landraces (35–90 €; 5 en el capítulo 2, 10 en el 3 y las 12 en el 4) que llegan al día siguiente.
- **Corregido:** en los menús a toda altura, una descripción de 4 líneas tapaba la lista; ahora se ven las filas que caben.
- **Banco:** si pides dos veces la misma variedad llegan 6 semillas en un solo aviso, y cada landrace nueva sale en la Genoteca con su aviso.
- **Partidas viejas:** una partida de la 1.8 carga igual; las variedades que ya tenías cuentan como estables.
- **Tests:**
  - `npm test` 42/42: estabilizar Critical Mass (F1 → F2 → F3 → estable), el banco (Punto Rojo y Thai, llegan al día siguiente) y el cruce Punto Rojo × Thai → Haze con cosechas desiguales.
  - `npm run test:arte` 22/22: plantas de la vista para las 41 variedades.
- **Docs:** `docs/GENETICA.md` con la historia de cada variedad y la regla de estabilizar; `docs/GDD.md` al día.

## 1.8.0 · 6 de octubre de 2026

- **Cambiado: una sola escala (opción A de `docs/PLANO.md`).**
  - El piso pasa a 12 × 8 casillas a 1 casilla = 1 m (72 m²; antes 20 × 12, 240 m²). Dormitorio a la izquierda, escritorio y mesa de genética al fondo, carpas al fondo a la derecha y la salida en (5,7).
  - Las carpas son muebles sólidos: el armario 60 y la carpa 100 ocupan 1 casilla, la carpa 150 ocupa 2 (sprites nuevos `carpa-<t>-mapa`, a ×1 de su tamaño real).
  - Fuera la bandeja de cultivo, las mesitas y las plazas como casillas del mapa.
- **Nuevo: vista de carpa.** Con A delante de una carpa se abre de frente, a 64 px por metro, sobre el fondo de un cuarto de cultivo.
  - La cruceta elige la plaza (las filas de atrás, al tresbolillo) o el foco; A riega, abona, cosecha o cambia maceta y foco como antes; B sale. El tiempo no corre mientras miras.
  - Ficha a la izquierda con la variedad, la fase, el agua, la salud y la plaga; con el foco, su potencia y la luz que gasta al día.
  - Luz de cada foco sobre las plantas, plantas recortadas al interior de la carpa y la luz que se escapa bajo la puerta en el piso.
- **Nuevo: plantas por variedad.** Las plantas de la vista son el arte de cepas del repositorio (`../assets/plants`, 18 cepas × 5 fases) sin su tiesto y a escala: cada variedad con la cepa más parecida en porte y color de cogollo (los híbridos propios, por hash). Secas, amarillean; muertas, se quedan pardas.
- **Arte:** 4 generaciones del generador de sprites (carpas del piso, carpas de la vista, macetas y el cuarto), frente a las 120–180 previstas. Retirados los sprites de carpas, mesa, macetas y plantas de la 1.6–1.7.
- **Partidas viejas:** una partida de la 1.7 carga con sus carpas y sus plantas intactas; si el jugador estaba fuera del piso nuevo, aparece en una casilla libre.
- **Plano** (`docs/PLANO.md`, `npm run plano`) rehecho: decisión A aplicada, carpas a ×1,0 en el piso y la vista medida a 64 px/m (carpas, macetas y focos ×0,76–×1,09; plantas ×0,85–×2,3, estilizadas).
- **Tests:**
  - `npm test` 39/39: paso nuevo de la vista de carpa (A abre, ▶ plaza 2, A riega, B sale).
  - `npm run test:arte` 22/22: carpas como muebles en el piso de 12 × 8, plantas de la vista (23 variedades × 5 fases, seca y muerta sin verdes) y la vista con el arte del atlas.
- **Capturas:** nueva `03b-vista-carpa.png`.

## 1.7.0 · 6 de octubre de 2026

- **Nuevo: plano del juego** (`npm run plano`, `docs/PLANO.md`).
  - Cada mapa sale entero con rejilla, coordenadas y rótulos de edificios, puertas, salidas, NPC, objetos, carpas y plazas (`docs/plano/*.png`).
  - Una hoja de escala pone todos los sprites junto al jugador y los mide contra su tamaño real (`docs/plano/escala.png`, `medidas.json`).
  - Conclusión: con 1 casilla = 1 m, personajes y muebles cuadran (×0,8–×1,3), la zona de cultivo va a ×2,5–×5 y el exterior a ×0,25–×0,5.
  - El documento propone tres maneras de dejar una sola escala (A: vista de carpa a escala de detalle; B: interiores a ×2; C: ajuste dentro del estilo actual), con su coste en el generador de sprites, **para decidir**.
- **Cambiado: pantalla completa, solo en horizontal.**
  - Fuera el chasis de la consola: la pantalla ocupa el móvil entero, con un reborde fino.
  - Los mandos flotan encima, fijos: cruceta abajo a la izquierda, A/B abajo a la derecha, SONIDO y START arriba a la derecha.
  - El ancho del juego se adapta al móvil (de 240 a 400 px, siempre 160 de alto y píxeles cuadrados): en un móvil de 844 × 390 se ven 358 px de mundo.
  - Diálogos y menús van en un escenario de 240 centrado que encoge lo justo para caber entre la cruceta y A/B (letra de 13 px como mínimo) y empieza debajo de SONIDO/START. Con un menú a toda altura abierto, el HUD se aparta.
  - Título y combate siguen compuestos a 240 y su fondo se alarga a los lados. En el combate, sin repetir trozos de las tarimas.
  - En vertical sale «Gira el móvil».
  - Al primer toque se pide pantalla completa y se bloquea el giro. El APK va en `sensorLandscape`.
- **Cambiado: variedades con nombres reales y guion serio.**
  - Las 23 variedades son reales, con su linaje: Skunk #1, Lemon Haze, OG Kush, Blueberry, Mango y Purple Afghani en la tienda; Afghani, Hindu Kush, Acapulco Gold y Malawi Gold como landraces; y cruces como Lemon Skunk, Critical Mass, Blue Dream, Super Lemon Haze, Amnesia Haze y Fire OG, hasta la legendaria Ghost Train Haze (29 %).
  - Cogollos en tonos verdes realistas.
  - Los híbridos propios se nombran con las variedades de los padres (Skunk #1 × Hindu Kush → «Skunk Kush»).
  - Todo el guion, reescrito en serio:
    - intro de Kiko sin presentador;
    - carta de Maite con la deuda;
    - uso medicinal de Txaro durante la quimio;
    - Copa de la asociación cannábica con análisis de laboratorio;
    - Darko, Molina y Baltasar sin chistes;
    - ladrones sin apodos (encapuchado, atracador, carterista…);
    - combate sin coletillas («Fallas.», «¿Qué haces?», «Consigues…»).
  - Subtítulo: «genética de barrio».
- **Cambiado: fuente más legible.** Atkinson Hyperlegible (400 y 700) en diálogos, menús y HUD; Press Start 2P solo en rótulos. Sale Pixelify Sans.
- **Cambiado: bandeja de cultivo.** Las «mesitas» de madera por plaza (otra escala y otra calidad que la carpa) se cambian por una bandeja continua por carpa: cubeta de plástico sobre bastidor metálico con desagüe, con la paleta de la carpa.
- **Tests:**
  - `npm test` 38/38, con los nombres nuevos.
  - `npm run test:arte` 22/22: pantalla completa en 7 tamaños horizontales (pantalla ≥ 90 % del móvil, píxeles cuadrados, mandos dentro y sin tapar diálogos ni menús en ningún tamaño) y «Gira el móvil» en 2 verticales; bandeja continua.
- **Capturas** de 720 × 480 (×3 exacto) y la del móvil en horizontal (844 × 390).

## 1.6.1 · 6 de octubre de 2026

- **Corregido: el marco en el móvil.** La pantalla del juego quedaba pequeña y los mandos se comían el resto; en horizontal la pantalla se quedaba en 90 × 60 px. Ahora la consola es la app entera, sin scroll, y `ajustarPantalla()` reparte el hueco real (`visualViewport`, con barras del sistema y muescas) con límites fijos para cada parte:
  - **vertical:** pantalla arriba a todo el ancho (332 × 221 en un móvil de 360 × 740; antes 288 × 192) y cruceta, A/B, SONIDO y START debajo, con al menos un tercio del alto para ellos;
  - **horizontal:** cruceta | pantalla a toda la altura | A/B (449 × 299 en 740 × 360; antes 90 × 60), con SONIDO y START debajo de cada lado;
  - los mandos se escalan con el hueco (cruceta de 96 a 210 px) y la pantalla se ajusta a un múltiplo entero de 240 píxeles físicos cuando está a menos de un 8 % (píxeles nítidos).
- **Quitado:** la línea de ayuda del teclado bajo la consola (es una app de móvil; el teclado sigue funcionando en el PC). Sin zoom con dos dedos ni doble toque.
- **Corregido: sprites antiguos.** En la intro, Kiko salía con el muñeco procedural ampliado; ahora es el del generador de sprites (×2, con su animación). Los menús usan por fin los iconos y los cogollos que ya estaban en el atlas: mochila, tienda, cultivo, combate, venta y Genoteca (el cogollo de cada variedad con su forma y su color).
- **Corregido (herramientas):** `npm run capturas` podía quedarse colgado tras el combate (el cambio de capítulo encolado acababa con `lock` en −1).
- **Tests:** `npm run test:arte` 22/22 (intro y menús con el arte del atlas; marco en 7 tamaños, vertical y horizontal).

## 1.6.0 · 6 de octubre de 2026

- **Nuevo: carpas de cultivo de verdad en el piso.** El armario de la tía (60×60, 2 plantas) es el de serie; en el growshop se compra una **carpa de 100×100** (450 €, capítulo 2, 4 plantas) y después se cambia por una **de 150×100** (900 €, capítulo 4, 6 plantas: se quedan plantas, foco y macetas). El piso pasa a 20 × 12 casillas, con las dos carpas al fondo.
  - **Desde fuera** la carpa está cerrada: techo con la salida del extractor, frente negro con puerta de cremallera y rejilla. Si hay plantas vivas, se escapa una línea de luz bajo la puerta.
  - **Al entrar** (por la puerta) desaparecen el techo y las paredes de delante y de la derecha: se ven la pared del fondo y la izquierda, de mylar, el suelo, **una mesa por plaza con su maceta encima** y los **focos colgando, medio transparentes**, con su cono de luz detrás de las plantas.
- **Nuevo: macetas de 4 tipos** (plástico 7 L de serie; tela 11 L, plástico 18 L y tela 25 L en la tienda). La de tela airea las raíces: más cosecha y menos plagas, pero bebe más; la grande da más y crece algo más lenta. Se cambian en una plaza vacía; la vieja va a la mochila. Cada carpa admite una maceta máxima (11 L en el armario).
- **Nuevo: 7 focos** (CFL 125 W de serie; sodio 250/400/600 W y LED 200/480/720 W). Cada uno cubre 2, 4 o 6 plantas: un foco pequeño en una carpa grande no llega a todas y rinden menos. El sodio es barato pero calienta y seca las macetas; el LED cuesta más, rinde más, sube más el THC y casi no seca. Cada carpa aguanta unos vatios como mucho. Al comprarlos, Kiko pregunta si los cuelga ya; también se cambian desde la pared de la carpa.
- **Nuevo: factura de la luz.** Cada día, 0,02 € por vatio de cada carpa con alguna planta viva.
- **Cambiado:** fuera «Maceta extra» y «Lámpara LED». Las partidas guardadas se convierten solas: con macetas extra tienes la carpa de 100, la LED pasa a un LED en cada carpa y las plantas siguen donde estaban. Lo de serie da exactamente el cultivo de antes.
- **Menús:** PLANTAS enseña cada carpa con su foco, su factura y sus plazas con la maceta; la mochila enseña las macetas y los focos de repuesto; consejos nuevos de Kiko.
- **Arte (F8):** carpa por dentro y cerrada con `create_image_pixflux` img2img sobre su huella procedural (una generación de cada vista para la de 150; la de 100 y la de 60 se recortan de ella), macetas con `create_1_direction_object` usando la maceta de tela recortada a 16 px como estilo, focos y mesa en otros dos lotes. El motor quita la maceta de tela de cada fotograma de la planta y pinta la nueva debajo. Atlas: 1099 fotogramas. La carpa de la 1.5 queda en `descartadas`.
- **Tests:** `npm test` 38/38 (carpa, focos, macetas y factura) y `npm run test:arte` 20/20 (carpas, focos, macetas y mesa del atlas).
- **Coste:** 64 generaciones (4 pixflux y 3 lotes; uno descartado porque las macetas salían demasiado grandes).

## 1.5.0 · 6 de octubre de 2026

- **Nuevo: el resto del mundo sale del generador de sprites (F3-resto, F4, F5, F6 y F7).** El atlas pasa de 569 a 1086 fotogramas; lo procedural queda de reserva.
  - **Humos y efectos:** cigarro, puro, porro, pipa, nube de vaper, golpe, gotas, brillo, polen, ácaros, monedas y spray, cada uno animado con `animate_object`. **Gaviotas y palomas** animadas (aleteo y picoteo).
  - **Tiles:** 12 del barrio con `create_tiles_pro` (dos llamadas: tierra y puentes se repitieron con la barandilla en su borde), agua, flores y hierba pisada animadas con `animate_image`; paredes y suelos de los tres interiores, felpudo y suelo de la carpa, también con `create_tiles_pro`.
  - **Fachadas:** piso, growshop, bar y casa gris con `create_image_pixflux` img2img sobre la huella del edificio (strength 30); las puertas se abren con `animate_image`. La casa gris no tiene puerta (se tapó la que pintó el generador de sprites con una ventana).
  - **Objetos:** árbol, farola y fuente (con agua animada) con `create_map_object` sobre el mapa; carpa de cultivo con pixflux sobre una huella; 20 props pequeños (con las luces de la gramola), nevera y cama.
  - **Plantas:** 6 fases, maceta vacía (sale de la germinación sin el brote) y balanceo en vegetativo, floración y lista. Los cogollos siguen en la rampa magenta y salen del color de cada variedad.
  - **Combate:** jugador de espaldas, policía y 3 ladrones con `create_image_pro` → `create_character` v3 → animaciones v3 a medida (golpe, patada, spray, comer, herido, desmayo; ataque, herido, huida; alto, multa, soborno, persecución). Fondos del callejón y de la calle con img2img.
  - **Iconos y título:** la bolsa y 12 iconos más, 4 cogollos de la Genoteca y la pantalla de título.
  - **Protagonista:** las 8 acciones que faltaban (correr, regar, plantar, cosechar, cruzar, oler, vender y móvil), con los 13 colores del sprite aprobado.
- **Nuevo: orillas (F4b).** Tres Wang de `create_topdown_tileset` encadenados por la misma hierba (agua, tierra y plaza). El motor (`arteOrilla`) pinta la transición sobre el agua, la tierra o la plaza que toca hierba, con máscara de esquinas; debajo sigue el tile de siempre (el agua, animada). La hierba de las orillas es la del tile aprobado, así que no hay costuras.
- **Nuevo:** el título sale del atlas cuando está (`arteTitulo`); sin atlas, el procedural. El calco incluye el título y las orillas, y `npm run test:arte` los comprueba (19/19).
- **Descartado:** `create_building_kit` (piezas en perspectiva de 24×42 que no casan con la rejilla de 16 px) y, para fachadas y carpa, `create_map_object` y `create_image_pro` (casas estrechas, carpa rara). Están en el manifiesto con su motivo.
- **Corregido: la carpa de cultivo.** La primera versión era una carpa vista de frente, con la pared trasera ocupando dos tercios del alto, y las macetas de arriba parecían colgadas de la pared. Ahora se ve desde arriba: del arte del generador de sprites quedan el panel LED, el marco, una franja corta de pared trasera y las paredes laterales, y dentro se ve el suelo de mylar donde apoyan las macetas. Además mide 72 px de ancho (4 más por cada lado) para que las macetas de la izquierda no pisen el marco.
- **Nuevo: APK de Android** (`npm run apk` → `dist/ribera-verde.apk`, 0,8 MB). Una actividad con un WebView a pantalla completa e inmersiva que carga el `index.html` del build; sin permisos ni red; Atrás = B (si no hay nada que cerrar, la app pasa a segundo plano). Se construye sin Android SDK: stubs de la API + dalvik-dx + apktool + uber-apk-signer. Mínimo Android 7 (API 24), objetivo API 34, firma v2/v3.
- **Coste:** 425 generaciones en esta fase (de 1534 a 1109), 9 de ellas en las orillas.

## 1.4.0 · 6 de octubre de 2026

- **Nuevo: F1, protagonista generado con el generador de sprites** (aprobado). `base` + `idle` + `walk` en 4 direcciones (36 fotogramas, 14 colores), en el atlas `assets/sprites/atlas.{png,json}` e incrustado en el build. El resto del juego sigue procedural.
  - `create_image_pro` (64 candidatos de 32×32, prompt de RPG de portátil pulido) → el candidato 17 → `create_character` v3 con esa referencia → `idle` y `walk` con animación v3 a medida (las plantillas lo ponían de espaldas mirando al sur).
  - 27-28 px de alto y 16 de ancho, cabeza grande, ojos legibles, contorno limpio, 13 colores (`reduce_colors` con los 36 fotogramas juntos).
  - Coste real: unas 195 generaciones, incluidas tres versiones descartadas (estándar de 24-27 px, editada de 22-23 px y de 16 px).
- **Nuevo: F3, los 19 personajes con la misma receta** (13 NPC y 6 clientes, 510 fotogramas en el atlas).
  - Cada uno: `create_image_pro` 32×32 con el player como imagen de estilo (64 candidatos) → `create_character` v3 con el elegido → animaciones v3 a medida → `reduce_colors` a 15 colores.
  - `idle` al sur (y sur, norte y este en Kiko, Josune, Baltasar y Toño); `walk` sur/norte/este en los que caminan (el oeste es espejo del este); las acciones de ambiente de siempre (fumar, puro, pipa, vapear, semillas, servir, punto, radio, móvil…).
  - El caminar al sur se pide «de frente toda la animación»: la descripción normal lo giraba de lado (a Begoña se le repitió).
  - Coste: unas 480 generaciones (20 del Pro, 1 del v3 y 1 por dirección animada en cada personaje).
- **Cambiado:** el motor solo pone el `idle` en las direcciones que lo tienen (o su espejo este/oeste); en las demás, la base. `npm run test:arte` lo comprueba (17/17) y compara el atlas de calco con el número de PNG calcados en vez de con un mínimo fijo.

## 1.3.0 · 5 de octubre de 2026

- **Nuevo: el motor ya usa sprites (F2).** `src/js/01b-arte.js` carga el atlas que incrusta el build y dibuja con él personajes, tiles, objetos, edificios, plantas, combate y efectos; lo que falte sigue saliendo procedural. Incluye:
  - caminar y correr sincronizados con el paso, `idle` con fase propia por NPC;
  - acciones de ambiente (los fumadores fuman con su humo aparte; Unai nunca);
  - acciones del jugador (regar, plantar, cosechar, oler, cruzar, vender) y animaciones de combate;
  - cogollos del color de cada variedad, planta seca y plaga;
  - `?arte=procedural` para comparar.
- **Nuevo:** catálogo de sprites por familia del generador de sprites (`docs/CATALOGO-SPRITES.md`, `npm run sprites:catalogo`).
  - Cada sprite va a la herramienta que mejor lo resuelve.
  - Fachadas, carpa, árbol, farola y fuente se pintan con `create_map_object` sobre recortes del mapa con máscara.
  - Personajes de combate con paso previo `create_image_pro` + `create_character` v3 para no perder la identidad.
  - Fondos y título con img2img.
  - Dos lotes compartidos de `create_1_direction_object`.
  - Coste documentado: ~410 generaciones (antes ~460) y herramientas descartadas con su motivo.
- **Nuevo:** `tools/sprites/calco.js` y `npm run test:arte`: atlas de calco sin gastar créditos y 16 comprobaciones del motor. Con ese atlas la historia completa también da 34/34.
- **Cambiado:**
  - `procesar.js` cuenta el tope de colores por sprite en tiles y objetos, encaja los efectos que crecen y admite `ajuste_por_sprite`.
  - `atlas.json` pasa a la versión 2, con `cubre`, `ambiente`, `fumador` y `menores`.
  - `validar.js` comprueba familias, lotes, pasos previos, máscaras y dependencias.
  - Las animaciones de balanceo de la planta tienen nombre propio.
  - Los scripts de Playwright aceptan `CHROMIUM_PATH`, `RV_HTML` y `RV_SALIDA`.

## 1.2.0 · 5 de octubre de 2026

- **Nuevo:** kit pro de sprites y animaciones con el generador de sprites para el asistente de código. El juego no cambia.
  - `docs/SPRITES-GEN.md` (guía): dirección de arte, fases, animaciones, comportamientos de ambiente (fumadores con humo aparte), integración en el motor, QA, presupuesto y problemas típicos.
  - `art/manifest.json` (47 assets + 14 items, cobertura del 100 %).
  - `art/inventario.json`, `art/referencias/` y `art/paleta/`.
  - `tools/sprites/` (`referencias`, `paleta`, `validar`, `procesar`).
  - Comando `/sprites` y `.mcp.json.ejemplo`.

## 1.1.0 · 5 de octubre de 2026

- **Arreglado:** los cruces sin receta fallaban. Se gastaban las semillas y no salía el híbrido propio.
- **Arreglado:** las redadas no podían ocurrir porque el calor bajaba antes de comprobarse. Ahora saltan con calor ≥ 90 al empezar el día.
- **Arreglado:** el capítulo 5 no empezaba si la 8.ª variedad llegaba por un regalo (abuela Txaro) o por un arbusto, hasta la siguiente cosecha, venta o cruce.
- **Arreglado:** no se podía hablar con Josune, la camarera, porque quedaba detrás de dos taburetes. Ahora está en (2,2).
- **Ajuste:** los ladrones de capítulos altos ganaban casi siempre. Ahora tienen vida `12 + 2 × cap. + 0…4` y daño `2 + cap./4` a `4 + cap./2`, y cada ladrón vencido sube +2 la VIDA máxima (tope 60).
- **Nuevo:** código separado en 16 módulos (`src/js`) con build reproducible, `index.html` jugable sin conexión con las fuentes incrustadas, test automático de la historia completa (34 pasos), generador de documentación, capturas y documentación de diseño, guion, genética, mapa y sprites.

## 1.0.0 · 5 de octubre de 2026

- Primera versión, publicada como Artifact.

## Notas del código por versión (fase 8)

Los comentarios del código que empezaban por su versión («# 1.51: …») la pierden aquí; esta es la lista, por versión, con el archivo y lo que comentan.

### 1.57.2
- `escena_viaje.gd` · `HUERTO`: (lo pidió el usuario: «que se vea alguna planta en vegetativo, alguna floración, dependiendo del punto del año… cómo sería el
- `mundo.gd` · `montar_taller`: (lo pidió el usuario): el taller por zonas, con CAL; montar_locales lo vuelve a poner cada vez que rehace el local
- `mundo.gd`: (lo pidió el usuario: «está muy vacío… el atrezo deja que desear o por lo menos cómo está usado»): el taller, cada cosa en
- `mundo.gd` · `TALLER_SUELO`: el suelo del taller por zonas (x0, y0, x1, y1, casilla): el hormigón de los puestos (con manchas de aceite por hash_t), la

### 1.57.1
- `calle.gd` · `gx`: (lo pidió el usuario: «las extracciones se deberían de poder fumar también con tabaco, sin tabaco no, porque sería con la
- `escena_viaje.gd` · `CALLE_FIL`: (lo pidió el usuario: «que aparezcan en la pantalla de carga los sprites reales de césped, árboles, setos, también molaría que

### 1.57
- `escena_viaje.gd` · `CARGA`: (lo pidió el usuario: «estos recursos se podrían usar antes de la pantalla de inicio, como de carga del juego, en una carretera
- `juego.gd` · `carga_t0`: (lo pidió el usuario: «estos recursos se podrían usar antes de la pantalla de inicio, como de carga del juego, en una carretera
- `mundo.gd` · `DEMO_CAL`: (lo pidió el usuario: «luego aparece la pantalla de inicio START con más atrezo»): en el título, con CAL, el protagonista y el
- `pinta.gd` · `arriba`: (lo pidió el usuario: «los tubos no llegan a las carpas, falta 1 o 2 píxeles»): la boca, en la primera fila opaca del
- `pinta.gd` · `_tubo_codos`: (lo pidió el usuario: «en las curvas o giros del tubo no se deben cortar»): de la carpa (xa, hasta ya) al techo (yc), por el
- `ui.gd` · `DPI_PRUEBA`: para las pruebas de los mandos por móvil (tests/mandos_geo.gd): los ppp y la zona segura de un móvil de verdad
- `ui.gd`: (lo pidió el usuario: «que sean lo mejor para jugar con el móvil en horizontal, estudiando en qué zonas caen los dedos»): los
- `ui.gd` · `CRUZ_HISTERESIS`: al deslizar de una flecha a la de al lado, la nueva tiene que ganar por CRUZ_HISTERESIS (unos 11° pasada la diagonal):
- `ui.gd` · `vibra`: un toque corto del vibrador al apretar un mando (OPCIONES → VIBRACIÓN), en el móvil

### 1.56
- `granja.gd` · `VIAJE_V`: el viaje, de perfil, como pantalla de carga (escena_viaje.gd): el autobús o tu vehículo por la carretera; A o B lo pasan

### 1.55.3
- `mundo.gd` · `SENT_GEO`: (lo pidió el usuario: «la altura correcta en todos los muebles donde se puede sentar»): por asiento, [dx, cadera]: dx,
- `pinta.gd` · `f`: (lo pidió el usuario): sube de la boca del techo de la carpa al techo de la habitación, corre pegado al techo (por
- `pinta.gd` · `cs`: a cada carpa con extractor, su ventana (que no quede detrás de ella), con los tramos de techo sin pisarse y lo más

### 1.55
- `mundo.gd` · `sitio`: (lo pidió el usuario: «la puerta del sótano está inaccesible porque hay una carpa delante» y «poder ordenar las carpas al
- `pinta.gd` · `_tubos_casa`: (lo pidió el usuario: «debería salir un tubo de extracción de cada carpa hacia una de las ventanas»): con el extractor puesto,

### 1.54.1
- `trama.gd` · `GS_W`: (lo pidió el usuario: «eso no son sprites en condiciones en el mismo estilo que los muebles del juego»): el plano de

### 1.52
- `calle.gd` · `calle_tiempo`: con lluvia, tormenta o nieve hay menos gente en la calle: el calor de cada venta, por esto
- `datos.gd` · `_cal_d`: las autoflorecientes (AUTO) entran en la Genoteca, las recetas y el banco solo con CAL (las pruebas contra el HTML, sin ellas)
- `datos.gd` · `K`: el club KAIA del muelle, el tuyo (solo con CAL: las pruebas contra el HTML recorren D.CLUBS)
- `eventos.gd`: las obras del muelle, el club KAIA y la ley
- `mundo.gd`: (lo pidió el usuario: «comenzar destartalado… ir reformándolo poco a poco, edificio por edificio»): cada casa, en ruina hasta
- `mundo.gd` · `obra_ya`: una obra del muelle, terminada (S.mar.ob: el día en que se acaba cada una)
- `trama.gd` · `ICONO_TIEMPO`: el dibujo del tiempo, 13 × 9 (. vacío, s sol, n nube, m sombra de la nube, g gota, r rayo, b nieve, f niebla)

### 1.51
- `eventos.gd`: el muelle de Puerto Viejo, los envíos por mar y el piso franco
- `mundo.gd` · `puertas_int`: (lo pidió el usuario: «una puerta en la casa, luego un mapa pequeño como un mini pasillito»; y en el taller y en la nave): las
- `mundo.gd` · `_muelle0`: (lo pidió el usuario: «un mapa lateral en Puerto Viejo, un mini puerto para los envíos»): desde el capítulo de MAR.ch, el paso
- `mundo.gd` · `ATREZO`: (lo pidió el usuario: «la casa de Txaro es la casa con menos atrezo que hay en el mundo… que en casi todos los lugares donde
- `setas.gd` · `ayudante_setas`: (lo pidió el usuario: «que se cultive como la nave»): Ekaitz, el ayudante del bajo grande, cada mañana: todo húmedo y lo listo, a secar
- `trama.gd` · `_SOT`: (lo pidió el usuario: «antes de… alquilar el bajo… habilitar el sótano de la casa»): las setas, en el bajo de Txomin

### 1.50
- `nave.gd` · `i`: a lo ancho, con el nombre entero (en la columna de la derecha se cortaba: «Beldi», «Zam»…)
- `pinta.gd` · `SENT_PIERNAS`: de frente, sentado: los muslos encima del asiento (vistos desde arriba), las rodillas, las espinillas colgando
- `pinta.gd` · `SENT_TABURETE`: de espaldas en el taburete de la barra (asiento a 72 cm, 11 px): el culo encima del asiento y, a los lados del pie,
- `policia.gd` · `g_lote`: un lote de menos de 10 g, con su décima (0,4 g no es «0 g»); sin CAL, como g_txt
- `ui.gd` · `HUD_TAB_SEP`: el recuadro, etiqueta a la izquierda y cifra a la derecha, con una raya arriba y abajo

### 1.49
- `calle.gd` · `levantarte`: (lo pidió el usuario: «que te puedas sentar de verdad»): sentado es un estado, no un menú; el mundo sigue (la gente

### 1.48
- `pinta.gd` · `MOSAICO_TILE`: los firmes en mosaico (exterior-mosaico) y el canto de la hierba donde toca acera, calzada u hormigón: dos píxeles más oscuros,
- `pinta.gd` · `_det_c`: (lo pidió el usuario: «que se note que es el sprite y lo que trae»): d-<objeto>-<mapa>-<tramo>, d-<objeto>-<mapa>,

### 1.47
- `mundo.gd` · `_disco_cal`: (lo pidió el usuario: «la discoteca tiene que ser más grande, el piso de arriba reservado»), solo con Datos.CAL: GAUA, la planta
- `mundo.gd` · `montar_estancos`: (lo pidió el usuario: «un estanco en cada pueblo»), solo con Datos.CAL: la puerta en una casa libre de cada pueblo (en el barrio
- `mundo.gd` · `FUMAR`: (lo pidió el usuario): con qué se fuma. El papel, el tabaco, las boquillas y el mechero, del estanco (ESTANCO); la pipa,
- `nave.gd` · `subir_vip`: (lo pidió el usuario): el reservado, arriba; desde la cristalera del suelo se ve la pista de abajo
- `pinta.gd` · `_bailan`: (lo pidió el usuario: «desde el que se ve el piso de abajo, en la cristalera del suelo, transparente»): en el reservado, la gente
- `pinta.gd` · `g0`: (lo pidió el usuario: «que se vea algo más que la pista»): por el cristal, lo de abajo entero en su sitio, recortado al
- `pinta.gd` · `_rotulo_x`: el rótulo del estanco, centrado encima de su puerta
- `trama.gd` · `talk_estanco`: (lo pidió el usuario): el estanco de cada pueblo, papel, filtros, tabaco y mecheros (D.ESTANCO)
- `trama.gd` · `CATA_MAX`: (lo pidió el usuario: «que se pueda probar todo tipo de cogollos y extracción… hasta un límite lógico claro»): catar cualquier

### 1.46
- `mundo.gd` · `NEG_LARGO`: el elevador y el foso, a escala con los coches del concesionario (5 casillas, como la exposición); 1.47, el box de lavado
- `setas.gd` · `cp`: cada cepa con su forma y sus colores (CEPAS.v): cúpula (la de siempre), campana, plato o racimo

### 1.45
- `mundo.gd`: (lo pidió el usuario: «en la nave en la que cultivas, lo mismo»): el camastro del rincón, para dormir allí

### 1.43.8
- `trama.gd`: (lo pidió el usuario: «no existe mapa y sitio del bajo de las setas»; con Datos.CAL): nada te decía dónde estaba. Con

### 1.43.7
- `mundo.gd` · `lotes_venta`: (lo pidió el usuario: «las extracciones se deberían poder vender al por mayor, en clubs y donde se pueda vender cogollos»;

### 1.43.6
- `mundo.gd` · `CM`: la escalera escamoteable del camarote, entre las carpas A y B, bajo la ventana; se sube desde la casilla de delante

### 1.43.4
- `juego.gd` · `copia_seguridad`: (lo pidió el usuario: exportar e importar, más escondidos): al final de OPCIONES, en su submenú y con su aviso

### 1.43.3
- `movil.gd` · `look_rival`: el muñeco del rival, del sexo de su nombre (GENERO.rival)
- `mundo.gd` · `sprite_look`: (GENERO): el muñeco de un look (como Atlas.grupo_look: los de la calle, por su hash) y si es de chica
- `venta.gd` · `con_encargada`: donde lleva el club una mujer (GENERO.enc), «la encargada»

### 1.43.2
- `eventos.gd` · `kilometros`: los km de cada vehículo; al pasar cada CONCE.v[k].revKm, la revisión (aceite y filtros), y cada neuKm, los neumáticos

### 1.43
- `calle.gd` · `coche_ya`: un vehículo del concesionario (S.coches: {k: {dia: cuándo llega, p: lo pagado, r: el próximo recibo del seguro o null}}), ya entregado
- `croquis.gd` · `LIBRE`: (lo pidió el usuario): centrados como la nevera y la caja fuerte, a lo ancho y en el alto que deja libre el cuadro del texto
- `mundo.gd`: el carro de las bandejas de clones (S.nave.bc), contra la pared, entre el secadero y el escritorio
- `ui.gd` · `alto_libre`: lo que queda libre del lienzo (en píxeles del juego) por encima del cuadro del texto, para centrar ahí el calendario y el mapa
- `ui.gd`: la primera vez, el texto aún no sabe su ancho y el cuadro sale de toda la pantalla; se recoloca al fotograma siguiente

### 1.41
- `setas.gd` · `tg`: (lo pidió el usuario: realista): cada lote, en los tarros de ALM.tarro g que llenaría de verdad (de 4 L, sin aplastar)

### 1.40
- `granja.gd` · `cap`: (lo pidió el usuario): el carro se ve tal cual, dos bandejas de tacos (arriba y abajo) en vez de un menú; A en un taco
- `ui.gd` · `g`: (lo pidió el usuario: «más ergonómicos, más espaciadas las flechas del cuadrado del medio»): cada flecha, una tecla suelta

### 1.37
- `calle.gd` · `j`: (lo pidió el usuario): con la carta leída, la mesa redonda ordena la casa (12d-orden)

### 1.36
- `policia.gd` · `caja_action`: (lo pidió el usuario): al abrirla, la caja por dentro (rects_almacen): los billetes abren el menú de siempre y un tarro, sacarlo

### 1.35
- `juego.gd` · `_titulo_entra`: el aviso de edad (la primera vez) y, sin PULSA START, los botones del título; con B se cierran y A o START los abren
- `ui.gd` · `LEMA`: (lo pidió el usuario): el rótulo, el lema y, debajo, los botones (el menú «titulo»); detrás, la partida de fondo (pinta.gd)
- `venta.gd` · `nave_alquiler`: cada RECIBO.dias, en efectivo, con su aviso (cobra, granja.gd)

### 1.34
- `movil.gd` · `club_te_compra`: (PRESI): fuera del barrio, un club solo te compra (lotes y encargos) si se fían de ti el encargado y su presidente
- `venta.gd` · `de_la_nave`: con el de las madres (cuida_madres)
- `venta.gd` · `talk_gente_club`: los demás socios de cada club (GENTE_CLUB)

### 1.30
- `sonido.gd`: la música grabada (tools/musica.js → musica/<clave>.ogg, con indice.json: dónde empieza el bucle) va antes que el

### 1.27
- `mundo.gd` · `vs`: el suelo y las paredes de la reforma (REFORMA) y la alfombra (suelo: 1, sus 4 trozos sobre el suelo que haya)

### 1.25
- `menus.gd` · `tipo_diario`: todas las de la Genoteca, en su orden; las de receta abren lo que entra; las demás dicen dónde están sus semillas
- `trama.gd` · `lao_miren`: y MIREN.n2 de la de Laos (MIREN.s2, que no está en el banco; S.flags.lao: las partidas de antes, al volver a hablarle)

### 1.23
- `granja.gd` · `ph_item`: por marca (D.PRODUCTOS): el pH− que se gasta es el de su marca y, si no hay, el otro
- `granja.gd` · `abonar`: (09-cultivo: abonar): el de crecimiento (veg_k: los que hay, en vegetativo y sin él) o el de floración; con dos marcas, eliges

### 1.13
- `juego.gd`: lo que se quedó en la cola al guardar (la cama guarda antes de que salgan los avisos de la noche)

### 1.11
- `calle.gd` · `heat_warn`: un aviso antes, con 50 (con 60 investigan), que dice por dónde se vende sin tanto calor
- `trama.gd` · `llevas`: en los plazos, lo que llevas entre el bolsillo y la caja

### 1.10
- `juego.gd`: el plazo del capítulo 3 corre desde Toño (las partidas sin él, desde hoy) y la protección de Molina dura 10 días desde hoy
