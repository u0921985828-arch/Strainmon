# Guion cronológico — Landrace Hunters

Lo que pasa, por orden, de principio a fin, con los caminos que se pueden tomar. Solo la versión de Godot
(`ribera-verde/godot/src/*.gd`), con `Datos.CAL`. Las cifras exactas (precios, probabilidades, nombres de rivales…)
se citan de `godot/datos/datos.json`; el código que decide cada paso, con su archivo y su línea aproximada.

No es una sola línea de tiempo: la historia principal (los ocho capítulos y la deuda) corre en paralelo con tres
hilos que el jugador dispara cuando quiere — el cuaderno azul de la tía, la caza de landraces por la comarca y la
Copa de otoño —, y dos de ellos (el cuaderno y la caza) alimentan después los Actos II, III y IV. Este documento
sigue primero la columna vertebral (los capítulos) y luego cada hilo por separado, con la nota de cuándo se cruzan.

## 1 · Prólogo y capítulo 1 — La herencia

- Partida nueva: `chapter(1)` (`src/juego.gd:904,931,983`). El jugador llega al caserío de Mendialde (prólogo) y
  después al piso de la tía en Ribera Verde, con la carta y el primer encuentro con Kiko.
- Paso a capítulo 2: la primera cosecha (`S.flags.harvest1`, `src/trama.gd:1666-1669`).
- Lo que se activa: el growshop de Kiko, el calor de la calle y la venta a los clientes.

## 2 · Capítulo 2 — La calle

- Paso a capítulo 3: vender 300 € en la calle (`META_VENTAS`, `S.ch == 2 and S.sales >= D.META_VENTAS`,
  `src/trama.gd:1674-1676`). Al cambiar se fija el primer plazo: `S.due = PLAZOS["3"]` = 3.000 €,
  `S.deadline = day + dias_plazo(3)`.
- Se activan: Darko en la calle (capítulos 2 a 6, sin haberlo vencido ya; `src/mundo.gd:1697`), Txaro, Iñaki, el
  policía de paisano, el ladrón de la calle y las primeras patrullas (`src/mundo.gd:1693-1695`, `src/calle.gd:580,591`).
- **El hilo del cuaderno azul** puede arrancar aquí si ya tienes la carta: ver § 9.
- **La caza de landraces** y las fiestas fijas también corren desde este capítulo: ver § 11.

## 3 · Capítulo 3 — La deuda

- Toño avisa del primer plazo y Baltasar aparece en El Ancla (`src/trama.gd:934-941,1679-1682`); si tardas más de
  2 días en ir, te lo hace notar («Llegas tarde», `src/trama.gd:935`).
- Pagar el primer plazo (3.000 €) lleva a `chapter(4)` (`src/trama.gd:967-971,995-999`); llegar tarde dispara el
  impago (§ 6).
- Se activan: Miren en Errotabarri, Txaro por dentro, nuevas líneas de autobús por capítulo.

## 4 · Capítulo 4 — Genética

- Paso a capítulo 5: tener el laboratorio y haber estabilizado (F1→F4 o más) dos variedades en la mesa de genética
  (`S.flags.lab and rec_count() >= 2`, `src/trama.gd:1692-1698`).
- Al cambiar: segundo plazo de 12.000 € (o el 50 % de lo facturado si es mayor), `S.deadline` a 16 días con
  `Datos.PLAY` (10 sin PLAY) — `src/trama.gd:1693-1695`.
- Se activan: la mesa de cruces, Patxi, Baltasar pide pruebas.

## 5 · Capítulo 5 — El sargento

- Molina entra en la calle (`S.ch >= 5`, `src/mundo.gd:1705`) y cita al jugador en la comisaría la primera vez
  (`src/calle.gd:587`); desde aquí puede haber orden de registro con aviso de un día (`src/trama.gd:1819-1820`).
- Pagar el segundo plazo lleva a `chapter(6)` (`src/trama.gd:972-975`); Baltasar propone la Copa.
- **El Acto II** («Quién entró en el piso») puede arrancar desde este capítulo, un día después de cerrar el hilo
  del cuaderno: ver § 12.

## 6 · Capítulo 6 — La Copa de Ribera Verde

- Objetivo: una muestra de 20 g con más de 26,8 % de THC (`COPA_THC`) ante el jurado de la plaza
  (`talk_jurado`, `src/trama.gd:884-926`).
- Ganarla: el premio (`PREMIO_COPA`), la deuda pasa a ser solo lo que queda (`S.due = S.debt`),
  `S.deadline` a `dias_plazo(7)`, se cierran las misiones de la Copa (`cerrar_copa`) y `chapter(7)`
  (`src/trama.gd:909-922`).
- Molina y Darko siguen en la calle (Darko solo si no se le venció ya).

## 7 · Capítulo 7 — Libertad

- Último plazo: 15.000 € (24 días con `Datos.PLAY`, 7 sin PLAY).
- El robo de Darko: la primera noche que duermes en este capítulo, si llevas más de 1.000 € o más de 100 g de flor
  y rosin fuera de la caja, Darko entra (`src/granja.gd:1084`, ejecución en `src/policia.gd:666-695`): se lleva la
  mitad del dinero, la mitad de cada lote de flor y la mitad del rosin de fuera y de la nevera. La caja de detrás
  del diploma no se toca. Marca `S.flags.robo`.
- Pagar el último plazo con Baltasar: `S.debt = 0`, arranca el contador del imperio (`S.imp0 = S.sales`) y
  `ending()` → `chapter(8)` (`src/trama.gd:977-982,1914-1934`).
- **La Copa de otoño** (17 de octubre) puede caer dentro de este capítulo o del 8, según la fecha de calendario:
  ver § 13.
- **El Acto III** («La patente de la Haze») arranca en este capítulo: ver § 14.

## 8 · Capítulo 8 — Tu imperio

- Ajuste de cuentas con Darko: pelea de jefe (vida 4, carga, `src/trama.gd:838-840`); ganarla marca
  `S.flags.darkoFin` y Darko no vuelve a los astilleros.
- Molina y la cuota: 1.500 € (`SOBORNO`) cada 10 días (`CUOTA_DIAS`) para seguir protegido; si no se paga, el calor
  sube (`src/trama.gd:852-882`).
- El imperio: `imperio_nivel()` mira lo facturado desde `S.imp0` contra las cuatro metas de `IMPERIO`
  (Cultivador, Proveedor del barrio 25.000 €, Distribuidor de la ría 100.000 €, Mayorista del norte 250.000 €;
  `src/trama.gd:1655-1663`); cada rango sube el cupo de venta al por mayor y manda un SMS de Iñaki.
- **El Acto IV** («Lo que queda de la tía») se dispara una semana después de resolverse el Acto III: ver § 15.

### La deuda, los plazos y el embargo (fuera de capítulo, válido en todos)

- Plazo vencido (`penalty_event`, `src/trama.gd:1733-1765`): intereses sobre lo debido, −15 de salud, 5 días más
  de margen y sube `S.vencidos`.
- Al tercer plazo vencido en la partida, embargo (`src/trama.gd:1749-1765,1790-1801`): Toño se lleva la carpa más
  grande de B o C, o la mitad del efectivo si no hay carpas; solo una vez por capítulo.

## 9 · El hilo del cuaderno azul (desde el capítulo 3, en paralelo)

Visible desde el capítulo 3 con la carta ya leída (`HILO.ch = 3`, `src/hilo.gd:9,34`).

1. Amanece con un SMS de Kiko (`hilo_dia`, `src/hilo.gd:40-45`).
2. **Kiko** cuenta el cuaderno azul y a Delroy (`hilo_kiko`, `src/hilo.gd:87-94`): pista «LA NOCHE DEL 98».
3. **Delroy** cuenta la Copa del 98 (la tía perdió contra Baltasar, el tarro cambiado por Toño, el cuaderno roto en
   tres; `hilo_delroy`, `src/hilo.gd:96-105`): +5 de confianza, pista «EL CUADERNO EN TRES».
4. Los tres trozos, en cualquier orden (`hilo_trozo`, `src/hilo.gd:108-118`):
   - **Miren**, en Errotabarri, con la página del diario; si te quedas a cenar, suma cariño.
   - **La serora de la ermita**: ofrece encender una vela por la tía (50 €; con menos dinero, una de un euro);
     +cariño, −5 de calor.
   - **La abuela Txaro**: café (+cariño, +5 de confianza).
   Al juntar los tres, se lee el cuaderno entero y Delroy manda a la huerta.
5. **La lata del manzano**, en la huerta (`hilo_lata`, `src/hilo.gd:165-190`): 5 semillas de la Haze del 98 (línea
   sin fijar, F1) y, si existe el banco de la tía, la llave de su cuarto trasero.
6. **La elección** (sin poder cancelar, `src/hilo.gd:182-186`):
   - **Contarlo en la asociación** (con Delroy): +15 de confianza con él, +5 de reputación, 3 semillas de
     Lamb's Bread; el cuaderno se cuelga en la asociación.
   - **Ir a por Baltasar**: 3.000 €, +5 de calor; Toño deja de vigilar la puerta del bar.
   - **Guardártelo**: cierra el hilo al instante, sin recompensa.
7. Cierre (`hilo_fin`, `src/hilo.gd:213-221`): SMS de Kiko distinto según la elección; con 2 o más de cariño
   acumulado, agradece que te quedaras con la gente que quería a la tía.

Esta elección (el `el` de `S.hilo`) decide quién te ayuda en el Acto II (§ 12) y si cuentas con la asamblea como
prueba en el Acto III (§ 14).

## 10 · El banco de semillas de la tía (desde el paso 5 del hilo)

Seis colecciones de semillas que entregar en el cuarto de atrás de la asociación (`src/bancotia.gd`); cada una
destapa un mueble:

1. **Cámara fría** — una semilla guardada cada tanto.
2. **Laboratorio** — se abre la puerta precintada (ver § 10b); dentro, estabilizar cuesta una semilla en vez de dos.
3. **Sala de catas** — un lote analizado al día.
4. **Archivo** — una receta de los cuadernos de la tía al día.
5. **Mostrador de los socios** — un sobre de una landrace cada tanto.
6. **La Haze del 98** — el último cajón: solo se entrega tras las otras cinco.

Al entregar las seis, el banco pasa a ser del barrio: Delroy cuelga la placa, sube la reputación y el prestigio, y
llega un SMS de Kiko (`src/bancotia.gd:197-209`). Haber abierto el banco es una de las condiciones del final
«banco del barrio» del Acto IV (§ 15).

### 10b · El laboratorio: normas y descendencia propia

- Siete normas que se cumplen de verdad: línea amarilla, EPI antes de cruzarla, autoclave diario, nada de comer,
  beber ni fumar dentro, nadie trabaja colocado ni borracho (`src/bancotia.gd:645-751`).
- Un trabajo al día. **Fijar una línea** (una semilla, sube de generación). **Autofecundar (S1)**: fija sin subir de
  generación, con tope por línea. **Retrocruzar (BX)**: cruza un híbrido con uno de sus padres y sale variedad
  nueva, tirando a la madre. **Fijar la línea (IBL)**: varias selecciones seguidas hasta que ninguna planta se
  sale de la madre.
- **Tetraploidía**, desde el capítulo que marque `TETRA.ch`: un frasco del reactivo, dos semillas por intento; tras
  unos días, la bandeja sale tetraploide (dos semillas nuevas), muere o sale normal; una línea tetraploide no cruza
  con una normal.

## 11 · La caza de landraces y las tres fiestas fijas (desde el capítulo 2, en paralelo)

- 17 personas dan, cada una, una landrace una sola vez por partida (Koldo, la serora, el especiero, el florista, el
  verdulero, Patxi, la abuela Txaro, Julen, Bixente, Andoni, Txomin, Iñaki, Arrieta, Delroy, Miren, Kiko y el
  capataz del muelle; `src/caza.gd:9-17`). Cada una pide sus condiciones: capítulo, estación, tiempo, fiesta,
  haber conocido a alguien, o confianza mínima (`caza_ok`, `src/caza.gd:34-49`); si dice que no hoy, no insiste
  hasta el día siguiente.
- Tres fiestas fijas en el calendario, con SMS la víspera (`src/caza.gd:95-127`):
  - **Feria de semillas** — 15 de mayo, 3 días, en el mercado de la Ribera (Bilbao): tres landraces de pago
    (40 € cada una, especias, flores y verdura).
  - **Fiestas del barrio** — 14 de agosto, 5 días: Patxi y la abuela Txaro regalan la suya.
  - **Romería de la ermita** — 8 de septiembre, 1 día: la serora da la Ethiopian Highland.
- Las landraces de estación (sin fiesta) llegan por confianza de 20 o más con la persona, en su estación: verano
  (Julen, Iñaki), otoño (Bixente, Arrieta), primavera (Andoni, Miren) e invierno (Andoni también, Delroy, Kiko).
  Koldo da la suya un día de temporal en el muelle.
- Estas landraces no se venden en el banco del PC: solo se cazan.

## 12 · Acto II — «Quién entró en el piso» (desde el capítulo 5, un día tras cerrar el hilo)

- Entrada: la abuela Txaro escribe al día siguiente de cerrar el hilo del cuaderno (§ 9), con capítulo 5 o más
  (`src/acto2.gd:50-57`). La caja de detrás del diploma está forzada.
- Al abrirla, pista de quien te ayudó en la elección del hilo: **Delroy** (contarlo en la asociación) señala
  Hacienda; **Baltasar** (ir a por él) señala el muelle; **Kiko** (guardártelo, o valor por defecto) señala el
  ordenador de la tía.
- Cinco pistas, en cualquier orden (`src/acto2.gd:109-135`): el ordenador (un correo de Semillas Ondarea, 40.000 €
  por la madre de la Haze), la catedral (un hombre de traje con tarjeta de Ondarea), el teatro (Garro mintió sobre
  dónde estaba), Hacienda (el sello de un recurso de Molina no cuadra con la hora) y el muelle (Koldo dice que
  Darko estaba en la mar, solo si ya se conoce a Koldo).
- Acusar pide 4 pistas como mínimo, con la del ordenador siempre dentro (`A2.min = 4`, `src/acto2.gd:138-144`).
- **La acusación** (`src/acto2.gd:154-181`):
  - **A Unai Garro** (Semillas Ondarea): 3 semillas de Malana, +5 de reputación, +10 de confianza con quien
    te ayudó; aviso de que Ondarea sigue detrás de la Haze (encadena con el Acto III, § 14).
  - **A Darko o a Molina** (equivocada): el calor sube (+10 Darko, +20 Molina) y baja la confianza con tu ayudante.

## 13 · La Copa de otoño (17 de octubre, desde el capítulo 7)

- Cinco categorías, cada una con una muestra al año (`COPA_OT.cats`): **Potencia** (10 g curados, rango de THC
  22-26 %), **Sabor** (nota de cata sobre 100: curado, afinado, aroma único y del año; 62-74), **Landrace pura**
  (10 g sin cruzar, 15-18 % THC), **Cruce propio** (10 g de un cruce tuyo sin receta, 19-23 %) y **Extracción**
  (2 g sin disolventes, 52-62 %).
- Cuatro rivales (Txoko Berdea, Huerta Oihana, Los de Arratia y Semillas Ondarea) que suben de nivel cada año hasta
  su tope.
- Podio con dinero (3.000 / 1.200 / 500 €) y prestigio (2 / 1 / 1); ganar la primera categoría cuenta para la
  tienda de semillas doradas.
- **Copa absoluta**: tres oros el mismo año dan 5.000 € y 3 de prestigio extra (`COPA_OT.abs`).

## 14 · Acto III — «La patente de la Haze» (desde el capítulo 7)

- Semillas Ondarea pide registrar la Haze del 98 y tres landraces del banco de la tía; 30 días de plazo para
  oponerse (`A3.plazo`, `src/acto3.gd:79-81`).
- Pruebas que se pueden presentar (`src/acto3.gd:41-60`): el cuaderno azul cerrado (§ 9), la Haze fijada en F4 o
  más, tres colecciones del banco de la tía entregadas (§ 10), el correo de Garro (solo si se le acusó en el
  Acto II, § 12), haber contado el cuaderno a la asociación (la elección «asociación» del hilo), y las huellas de
  la ruta de la tía por los pueblos.
- Oponerse pide 3 pruebas como mínimo y entre ellas la Haze fijada (`A3.min = 3`). Sin nada presentado al acabar
  el plazo, Ondarea se queda el registro directamente.
- Resolución, 7 días después: con la oposición sostenida, la tía gana y Ondarea pierde el registro; si no, Ondarea
  se queda con él. Decide el Acto IV.

## 15 · Acto IV — «Lo que queda de la tía» (una semana después del Acto III)

Unai Garro llama con una oferta: 250.000 € si ganaste la oposición, 60.000 € si no (a mitad de precio sin la Haze
fijada). Cuatro caminos, cada uno con su condición (`src/acto3.gd:149-204`):

- **El banco del barrio** — si ya se abrió el banco de la tía (§ 10): +10 de reputación y un préstamo.
- **Vender a Ondarea** — si quedan semillas de la Haze: se pierden semillas, cogollos y extractos de la Haze a
  cambio del dinero; −15 de reputación y −15 de confianza con quien te ayudó en el Acto II.
- **Irte con Miren a Errotabarri** — con la Haze fijada y 30 o más de confianza con Miren: +10 de confianza con
  ella; final tranquilo, lejos del negocio.
- **Colgar** — si ganaste la oposición, Garro vuelve a llamar más adelante (sin final); si la perdiste, Ondarea va
  a por ti: **la caída** (+30 de calor y la Haze perdida, con la policía encima).

El final que sale depende de tres cosas: cómo acabó el Acto III (ganada o perdida la oposición), si la línea de la
Haze del 98 está fijada (la genética, no una decisión manual) y si quedan semillas suyas o el banco está abierto.

## Resumen de las decisiones que de verdad cambian el camino

| Momento | Elección | Lo que cambia |
|---|---|---|
| Hilo del cuaderno (§ 9) | Asociación / Baltasar / guardártelo | Quién ayuda en el Acto II; si hay prueba de «asamblea» en el Acto III |
| Caja forzada, Acto II (§ 12) | A quién se acusa | Semillas de Malana y reputación, o calor y confianza perdida; si Ondarea sigue detrás de la Haze |
| Oposición, Acto III (§ 14) | Presentar pruebas o no | Quién se queda el registro de la Haze; decide el Acto IV |
| Llamada de Garro, Acto IV (§ 15) | Banco / vender / Miren / colgar | El final de la partida |
| Cada plazo de la deuda (§ 3-8) | Pagar a tiempo o no | Intereses, salud, embargo a la tercera vez |
