# Guion cronológico — Landrace Hunters

Lo que pasa, por orden, de principio a fin, con los caminos que se pueden tomar. Solo la versión de Godot
(`ribera-verde/godot/src/*.gd`), con `Datos.CAL`. Las cifras exactas (precios, probabilidades, nombres de rivales…)
se citan de `godot/datos/datos.json`; el código que decide cada paso, con su archivo y su línea aproximada.

No es una sola línea de tiempo: la historia principal (los ocho capítulos y la deuda) corre en paralelo con tres
hilos que el jugador dispara cuando quiere — el cuaderno azul de la tía, la caza de landraces por la comarca y la
Copa de otoño —, y dos de ellos (el cuaderno y la caza) alimentan después los Actos II, III y IV. Este documento
sigue primero la columna vertebral (los capítulos, con el título real de cada uno) y luego cada hilo por separado,
con la nota de cuándo se cruzan.

## La columna vertebral: los ocho capítulos y la deuda de 30.000 €

La deuda de la tía con Baltasar es de **30.000 €** (`DEUDA`), repartida en tres plazos que se van fijando capítulo
a capítulo: **3.000 €** al pasar al capítulo 3, **12.000 €** al pasar al 5 y **15.000 €** al pasar al 7
(`PLAZOS`). Llegar tarde a un plazo suma un **20 %** de interés sobre lo debido (`INTERES = 0.2`) y resta 15 de
salud; el margen se alarga 5 días más (`penalty_event`, `src/trama.gd:1733-1765`). El tercer plazo vencido de toda
la partida trae el **embargo**: Toño se lleva la carpa más grande de B o C, o la mitad del efectivo encima si no
hay carpas (`src/trama.gd:1749-1801`); solo pasa una vez por capítulo.

### Capítulo 1 — «La herencia»

- **Arranque de la partida** (`chapter(1)`, `src/juego.gd:904,931,983`). El jugador llega primero al caserío de
  Mendialde (el prólogo) y después al piso que le dejó la tía Maite en Ribera Verde, con la carta de la herencia
  ya en la mano.
- Se activan Kiko (el growshop) y la venta a los clientes de la calle; el calor empieza a subir desde la primera
  venta (`CALOR_CALLE`: +2 y +0,3 por gramo).
- **Paso al capítulo 2**: la primera cosecha de la partida (`S.flags.harvest1`, `src/trama.gd:1666-1669`).

### Capítulo 2 — «La calle»

- Se activan Darko en la calle (capítulos 2 a 6, mientras no se le haya vencido ya; `src/mundo.gd:1697`), Txaro,
  Iñaki y el policía de paisano (desde el capítulo 2, `src/mundo.gd:1693-1695`), el primer ladrón de la calle y las
  primeras patrullas de policía.
- **Paso al capítulo 3**: vender **300 €** en la calle (`META_VENTAS`, `S.ch == 2 and S.sales >= D.META_VENTAS`,
  `src/trama.gd:1674-1676`). En el mismo instante se fija el primer plazo: `S.due = 3.000 €`,
  `S.deadline = day + dias_plazo(3)` (12 días con `Datos.PLAY`, 7 sin PLAY).
- Desde aquí pueden empezar en paralelo **el hilo del cuaderno azul** (si ya se tiene la carta, § siguiente) y
  **la caza de landraces** con las tres fiestas fijas (más abajo).

### Capítulo 3 — «La deuda»

- Toño avisa del primer plazo y manda al jugador a ver a Baltasar en El Ancla (`src/trama.gd:934-941,1679-1682`);
  si se tarda más de 2 días en presentarse, Baltasar lo nota («Llegas tarde»).
- **Paso al capítulo 4**: pagar el primer plazo de 3.000 € (`src/trama.gd:967-971,995-999`).
- Se activan Miren en Errotabarri, Txaro por dentro de su casa y las primeras líneas de autobús nuevas del
  capítulo.

### Capítulo 4 — «Genética»

- Se abre la mesa de cruces y Patxi aparece en el barrio; Baltasar empieza a pedir pruebas de que el negocio
  funciona.
- **Paso al capítulo 5**: tener el laboratorio (la mesa de genética) y haber estabilizado (F1 → F4 o más) **dos
  variedades distintas** (`S.flags.lab and rec_count() >= 2`, `src/trama.gd:1692-1698`).
- Al cambiar se fija el segundo plazo: **12.000 €** (o el 50 % de lo facturado, lo que sea mayor), con
  `S.deadline` a 16 días con `Datos.PLAY` (10 sin PLAY).

### Capítulo 5 — «El sargento»

- El sargento **Molina** entra en la calle (`S.ch >= 5`, `src/mundo.gd:1705`) y cita al jugador en la comisaría la
  primera vez que habla con él (`src/calle.gd:587`, marca `S.flags.molina1`); desde este capítulo puede caer una
  orden de registro, con un día de aviso antes de la redada (`src/trama.gd:1819-1820`).
- **Paso al capítulo 6**: pagar el segundo plazo de 12.000 €. Baltasar propone entonces presentarse a la Copa.
- Desde este capítulo, un día después de cerrar el hilo del cuaderno azul, puede arrancar **el Acto II** («Quién
  entró en el piso», más abajo).

### Capítulo 6 — «La Copa de Ribera»

- Objetivo: presentar al jurado de la plaza una muestra de **20 g** con más de **26,8 % de THC** (`COPA_THC`,
  `talk_jurado`, `src/trama.gd:884-926`).
- Al ganarla: el premio (**5.000 €**, `PREMIO_COPA`), la deuda pasa a ser solo lo que quede realmente (`S.due =
  S.debt`, ya no un plazo fijo), `S.deadline` a `dias_plazo(7)`, se cierran las misiones de la Copa (`cerrar_copa`)
  y **paso al capítulo 7** (`src/trama.gd:909-922`).

### Capítulo 7 — «Libertad»

- Último plazo: **15.000 €**, con 24 días de margen con `Datos.PLAY` (7 sin PLAY).
- **El robo de Darko**: la primera noche que se duerme ya en el capítulo 7, si se lleva encima más de 1.000 € o
  más de 100 g de flor y rosin fuera de la caja fuerte, Darko entra en el piso (`src/granja.gd:1084`, ejecutado en
  `src/policia.gd:666-695`): se lleva la mitad del dinero, la mitad de cada lote de flor y la mitad del rosin que
  esté fuera de la caja o en la nevera. La caja de detrás del diploma no se toca. Marca `S.flags.robo`; solo pasa
  una vez.
- **Paso al capítulo 8**: pagar el último plazo con Baltasar. En ese momento `S.debt = 0`, arranca el contador del
  imperio (`S.imp0 = S.sales`, § «El imperio» más abajo) y `ending()` lleva al capítulo 8
  (`src/trama.gd:977-982,1914-1934`).
- **La Copa de otoño** (17 de octubre) y **el Acto III** («La patente de la Haze») pueden arrancar ya en este
  capítulo (más abajo); cuál cae antes depende de la fecha del calendario en que se llegue aquí.

### Capítulo 8 — «Tu imperio»

- **Ajuste de cuentas con Darko**: pelea de jefe, con vida 4 y un golpe de carga que vale 0,3 de lo normal
  (`DARKO.carga`, `src/trama.gd:838-840`); ganarla marca `S.flags.darkoFin` y Darko no vuelve a los astilleros.
- **Molina y la cuota**: 1.500 € (`SOBORNO`) cada 10 días (`CUOTA_DIAS`) para seguir protegido; sin pagar, el calor
  sube (`src/trama.gd:852-882`).
- **El imperio**: `imperio_nivel()` mira lo facturado desde `S.imp0` contra cuatro metas (`IMPERIO`): **Cultivador**
  (meta 0 €, cupo diario de venta al por mayor 1.000 g), **Proveedor del barrio** (25.000 €, 2.000 g),
  **Distribuidor de la ría** (100.000 €, 5.000 g) y **Mayorista del norte** (250.000 €, 10.000 g). Cada rango sube
  el cupo de venta a Iñaki y manda un SMS suyo (`src/trama.gd:1655-1690`).
- **El Acto IV** («Lo que queda de la tía») se dispara una semana después de resolverse el Acto III.

## El hilo del cuaderno azul de la tía Maite (desde el capítulo 3, en paralelo)

Visible desde el capítulo 3, con la carta de la herencia ya leída (`HILO.ch = 3`, `src/hilo.gd:9,34`).

1. Al amanecer llega un SMS de Kiko («Un mensaje de Kiko», `hilo_dia`, `src/hilo.gd:40-45`).
2. **Kiko** cuenta que la tía tenía un cuaderno azul con la receta de la Haze del 98 y que Delroy estuvo con ella
   la noche de la Copa (`hilo_kiko`, `src/hilo.gd:87-94`); da la pista «LA NOCHE DEL 98».
3. **Delroy**, en la asociación, cuenta cómo fue aquella noche: la tía perdió la Copa del 98 contra Baltasar, el
   tarro de su muestra se cambió por obra de Toño, y el cuaderno terminó partido en tres trozos
   (`hilo_delroy`, `src/hilo.gd:96-105`): +5 de confianza con Delroy y la pista «EL CUADERNO EN TRES».
4. **Los tres trozos**, en cualquier orden (`hilo_trozo`, `src/hilo.gd:108-118`):
   - **Miren**, en Errotabarri: pide la página del diario de la tía (`S.flags.pagina`, conseguida antes con
     Miren por 20 g de Purple Thai). Antes de darte el trozo pregunta si te quedas a cenar; si aceptas, suma
     cariño con ella.
   - **La serora de la ermita**: ofrece encender una vela por la hermana de la tía por **50 €** (`HILO.vela`); con
     menos dinero, enciende una de un euro igualmente. Suma cariño y −5 de calor en la calle.
   - **La abuela Txaro**: ofrece un café; aceptarlo suma cariño y +5 de confianza con ella.
   Al reunir los tres, se lee el cuaderno entero y llega un SMS de Delroy: «ve a la huerta».
5. **La lata del manzano**, en la huerta de la tía (`hilo_lata`, `src/hilo.gd:165-190`): dentro, **5 semillas** de
   la Haze del 98 (línea sin fijar, F1, `HILO.n = 5`) y, si existe ya el banco de la tía, la llave del cuarto de
   atrás de la asociación.
6. **La elección**, sin poder cancelarla (`src/hilo.gd:182-186`):
   - **Contarlo en la asociación** (con Delroy): +15 de confianza con él (`HILO.confia`), +5 de reputación
     (`HILO.rep`), 3 semillas de Lamb's Bread (`HILO.lamb`); el cuaderno se cuelga en la asociación, a la vista de
     todos.
   - **Ir a por Baltasar**: 3.000 € (`HILO.baltasar`), +5 de calor en la calle; a cambio, Toño deja de vigilar la
     puerta de El Ancla.
   - **Guardártelo**: cierra el hilo al instante, sin ninguna recompensa, pero sin que nadie más lo sepa.
7. **Cierre** (`hilo_fin`, `src/hilo.gd:213-221`): un SMS de Kiko distinto según la elección; si se acumuló
   bastante cariño por el camino (2 o más), Kiko da las gracias por haberte quedado con la gente que de verdad
   quería a la tía.

Esta elección decide **quién ayuda en el Acto II** (Delroy, Baltasar o Kiko, según se contara, se vengara o se
guardara) y si cuenta la prueba de «la asamblea» en el Acto III.

## El banco de semillas de la tía (desde el paso 5 del hilo)

Seis colecciones de semillas que entregar en el cuarto de atrás de la asociación (`src/bancotia.gd`); cada
colección destapa un mueble, hasta entonces tapado con sábanas:

1. **Cámara fría** — una semilla de lo guardado cada cierto número de días.
2. **Laboratorio** — se abre su puerta precintada (normas y descendencia propia, abajo); estabilizar cuesta una
   semilla en vez de dos dentro de él.
3. **Sala de catas** — un lote analizado al día.
4. **Archivo** — una receta de los cuadernos de la tía al día.
5. **Mostrador de los socios** — un sobre de una landrace cada tanto.
6. **La Haze del 98** — el último cajón: solo se entrega cuando ya se han entregado las otras cinco.

Al entregar las seis, el banco pasa a ser del barrio (`bt_fin`, `src/bancotia.gd:197-209`): Delroy cuelga la placa
con el nombre de la tía, sube la reputación y el prestigio, y llega un último SMS de Kiko. Haber abierto el banco
es una de las condiciones del final «banco del barrio» del Acto IV.

### El laboratorio: siete normas y la descendencia propia

Una sala con antesala y zona limpia partidas por una línea amarilla, con su propio EPI (`src/bancotia.gd:645-751`):

- Antes de cruzar la línea amarilla, manos lavadas, bata, gafas y guantes puestos (`linea_lab`).
- Nada de comer, beber ni fumar dentro (ni catar cogollo ni extracto).
- Nadie trabaja colocado ni borracho (`lab_sereno`).
- El instrumental se esteriliza en el autoclave cada día; lo usado va al contenedor amarillo antes de volver a
  empezar.
- El EPI no sale del laboratorio.

Un trabajo al día como máximo. Cuatro formas de sacar genética propia, sin inventar landraces ni cruces
comerciales (`src/bancotia.gd`):

- **Fijar una línea** — una semilla, sube una generación (F1 → F2 → F3 → F4).
- **Autofecundar (S1)** — gasta semillas de una línea propia y da semillas S1: no sube de generación, pero fija
  un poco más la línea, con un tope por línea.
- **Retrocruzar (BX)** — cruza un híbrido propio con uno de sus dos padres; sale variedad nueva, tirando hacia la
  madre, entre un 75 y un 88 % de ella.
- **Fijar la línea (IBL)** — varias selecciones seguidas de una línea ya en F4, hasta que ninguna planta se sale
  de la madre.
- **Tetraploidía** — desde el capítulo que marque `TETRA.ch`, con un frasco del reactivo comprado al proveedor
  (sin nombrarlo ni dar concentración, tiempos ni método): dos semillas por intento; tras unos días en la estufa,
  la bandeja sale tetraploide (dos semillas nuevas), se muere o sale normal. Una línea tetraploide no cruza con
  una normal; se puede descartar para que vuelva a ser normal.

## La caza de landraces y las tres fiestas fijas (desde el capítulo 2, en paralelo)

**17 personas** dan, cada una, una landrace una sola vez por partida (`src/caza.gd:9-17`): Koldo, la serora de la
ermita, el especiero, el florista y el verdulero de la feria, Patxi, la abuela Txaro, Julen, Bixente, Andoni,
Txomin, Iñaki, Arrieta, Delroy, Miren, Kiko y el capataz del almacén del muelle. Cada una pide sus condiciones
propias — capítulo mínimo, estación, tiempo atmosférico, fiesta concreta, haber conocido a alguien, o confianza
mínima de 20 — y si hoy dice que no, no vuelve a insistir hasta el día siguiente (`caza_ok`, `src/caza.gd:34-49`).
Ninguna de estas landraces se vende en el banco del PC.

**Tres fiestas fijas en el calendario**, con SMS la víspera (`CAZA.fi`, `src/caza.gd:95-127`):

- **Feria de semillas de primavera** — 15 de mayo, 3 días, en el mercado de la Ribera (Bilbao). Tres landraces de
  pago (40 € cada una): Kashmiri (el puesto de especias), Vietnamese Black (el de flores) y Highland Thai (el de
  verdura).
- **Fiestas del barrio** — 14 de agosto, 5 días, en el propio pueblo. Patxi da la Colombian Gold (ganada por la
  tía en la tómbola de la txosna) y la abuela Txaro, la Punto Rojo.
- **Romería de la ermita** — 8 de septiembre, 1 día. La serora da la Ethiopian Highland, de un sobre que dejó la
  tía para quien subiera ese día.

Las landraces de estación (sin fiesta, con confianza 20 o más) llegan en su mes: Michoacán de Julen y Durban
Poison de Iñaki en verano; Kif del Rif de Bixente y Swazi Gold de Arrieta en otoño; Beldia de Andoni y Nepalese de
Miren en primavera; Bekaa (libanesa) de Andoni, Congolese de Delroy, Panama Red de Kiko y Thai del capataz del
muelle en invierno. Koldo da su Zamal un día de temporal en el muelle.

## Acto II — «Quién entró en el piso» (desde el capítulo 5, un día tras cerrar el hilo del cuaderno)

- **Entrada**: la abuela Txaro escribe al día siguiente de cerrar el hilo del cuaderno azul, con capítulo 5 o más
  (`src/acto2.gd:50-57`). La caja de detrás del diploma está forzada.
- Al abrirla, pista de quién ayuda, según la elección del hilo del cuaderno: **Delroy** (si se contó en la
  asociación) señala Hacienda; **Baltasar** (si se fue a por él) señala el muelle; **Kiko** (si se guardó, o por
  defecto) señala el ordenador de la tía.
- **Las cinco pistas**, en cualquier orden (`src/acto2.gd:109-135`):
  - **El ordenador de la tía**: un correo de Unai Garro, de Semillas Ondarea, que ofrecía 40.000 € por la madre de
    la Haze del 98 y que conocía el piso; el ordenador se encendió a las 11:40 el día del entierro.
  - **La catedral**: un señor de traje, con tarjeta de Semillas Ondarea, salió de la misa a las 11:05.
  - **El teatro**: Garro dijo que estuvo en un ensayo esa mañana, pero el teatro estaba cerrado por obras.
  - **Hacienda**: un recurso que presentó Molina lleva sello de las 11:20 en Bilbao, cuando a las 11:40 no podía
    estar a la vez en Ribera Verde.
  - **El muelle**: Koldo cuenta que Darko estaba en la mar ese día (solo si ya se conoce a Koldo).
- **Acusar** pide al menos **4 pistas**, siempre con la del ordenador entre ellas (`A2.min = 4`,
  `src/acto2.gd:138-144`).
- **La acusación** (`src/acto2.gd:154-181`):
  - **A Unai Garro** (la correcta): 3 semillas de Malana, +5 de reputación, +10 de confianza con quien ayudó; aviso
    de que Ondarea sigue detrás de la Haze del 98 (encadena con el Acto III).
  - **A Darko o a Molina** (equivocada): el calor sube (+10 con Darko, +20 con Molina) y baja la confianza con
    quien ayudó.

## La Copa de otoño (17 de octubre, desde el capítulo 7)

Cinco categorías, cada una jugada con **una sola muestra al año** (`COPA_OT.cats`):

| Categoría | Qué se presenta | Rango de THC o nota que se juega |
|---|---|---|
| Potencia | 10 g de cogollo curado del todo | 22-26 % de THC |
| Sabor | 10 g de cualquier cogollo | nota de cata 62-74 sobre 100 (curado, afinado, aroma único y aroma del año) |
| Landrace pura | 10 g de landrace sin cruzar, curada | 15-18 % de THC |
| Cruce propio | 10 g de un cruce tuyo sin receta, curado | 19-23 % de THC |
| Extracción | 2 g sin disolventes | 52-62 % de THC |

- **Cuatro rivales** que suben de nivel cada año hasta su tope: Txoko Berdea, Huerta Oihana, Los de Arratia y
  Semillas Ondarea.
- **Podio**: 3.000 / 1.200 / 500 € y 2 / 1 / 1 de prestigio para el primero, segundo y tercer puesto.
- **Copa absoluta**: tres oros el mismo año dan 5.000 € y 3 de prestigio extra (`COPA_OT.abs`).

## Acto III — «La patente de la Haze» (desde el capítulo 7)

- Semillas Ondarea pide registrar como suya la Haze del 98 y tres landraces del banco de la tía; hay **30 días**
  de plazo para oponerse (`A3.plazo`, `src/acto3.gd:79-81`).
- **Pruebas que se pueden presentar** (`src/acto3.gd:41-60`): el cuaderno azul cerrado, la Haze fijada en F4 o
  más, tres colecciones del banco de la tía entregadas, el correo de Garro (solo si se le acusó en el Acto II), 
  haber contado el cuaderno a la asociación (elección «asociación» del hilo), y las huellas de la ruta de la tía
  por los pueblos (los seis recados con testimonio).
- Oponerse pide **3 pruebas como mínimo**, con la Haze fijada siempre entre ellas (`A3.min = 3`). Sin nada
  presentado al acabar el plazo, Ondarea se queda el registro sin más.
- **Resolución**, 7 días después de presentar la oposición: con ella sostenida, la tía gana y Ondarea pierde el
  registro; si no, Ondarea se queda con él. Esto decide el Acto IV.

## Acto IV — «Lo que queda de la tía» (una semana tras resolverse el Acto III)

Unai Garro llama con una oferta por lo que quede de la Haze del 98: **250.000 €** si se ganó la oposición, o
**60.000 €** si no (a mitad de precio si la línea no está fijada). Cuatro caminos (`src/acto3.gd:149-204`):

- **El banco del barrio** — necesita tener ya abierto el banco de la tía. Final «banco»: +10 de reputación y un
  préstamo del banco para seguir.
- **Vender a Ondarea** — necesita tener semillas de la Haze. Final «vender»: se pierden las semillas, los
  cogollos y los extractos de la Haze a cambio del dinero; −15 de reputación y −15 de confianza con quien ayudó en
  el Acto II.
- **Irte con Miren a Errotabarri** — necesita la Haze fijada y 30 o más de confianza con Miren. Final tranquilo,
  lejos del negocio, con +10 de confianza con ella.
- **Colgar** — si se ganó la oposición, Garro vuelve a llamar más adelante (sin final todavía); si se perdió,
  Ondarea va a por el jugador: **la caída** (+30 de calor, se pierde la Haze, la policía encima).

El final que sale depende de tres cosas: cómo acabó el Acto III (oposición ganada o perdida), si la línea de la
Haze del 98 está fijada (sale de la genética jugada, no de una decisión manual) y si quedan semillas suyas o el
banco está abierto.

## Resumen de las decisiones que de verdad cambian el camino

| Momento | Elección | Lo que cambia |
|---|---|---|
| Hilo del cuaderno (cap. 3+) | Asociación / Baltasar / guardártelo | Quién ayuda en el Acto II; si hay prueba de «la asamblea» en el Acto III |
| Caja forzada, Acto II (cap. 5+) | A quién se acusa | Semillas de Malana y reputación, o calor y confianza perdida; si Ondarea sigue detrás de la Haze |
| Oposición, Acto III (cap. 7+) | Presentar pruebas o no | Quién se queda el registro de la Haze; decide el Acto IV |
| Llamada de Garro, Acto IV | Banco / vender / Miren / colgar | El final de la partida |
| Cada plazo de la deuda (cap. 2-7) | Pagar a tiempo o no | Intereses del 20 %, salud, embargo a la tercera vez |
