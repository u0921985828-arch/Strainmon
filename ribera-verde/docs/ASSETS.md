# Catálogo del arte

Todo lo que hay en el atlas, ordenado por categoría y nombre. Lo genera `tools/catalogo_assets.py` desde
`godot/arte/atlas.json`: no cambia ninguna ruta del juego. Cada categoría tiene su hoja en
`art/catalogo/<categoría>.png`, con el primer fotograma de cada animación y su nombre debajo, para revisar
y mejorar el arte. El detalle por nombre está en `art/catalogo/indice.json`.

## Resumen

| Categoría | Celdas | Animaciones | Hoja |
|---|---:|---:|---|
| Personajes | 39 | 330 | [personajes.png](../art/catalogo/personajes.png) |
| Cultivo | 24 | 229 | [cultivo.png](../art/catalogo/cultivo.png) |
| Edificios | 84 | 100 | [edificios.png](../art/catalogo/edificios.png) |
| Interiores | 52 | 627 | [interiores.png](../art/catalogo/interiores.png) |
| Suelos y tiles | 18 | 160 | [tiles.png](../art/catalogo/tiles.png) |
| Objetos y props | 18 | 94 | [objetos.png](../art/catalogo/objetos.png) |
| Fondos | 3 | 5 | [fondos.png](../art/catalogo/fondos.png) |
| Interfaz e iconos | 8 | 156 | [ui.png](../art/catalogo/ui.png) |
| Efectos | 12 | 12 | [vfx.png](../art/catalogo/vfx.png) |

Total: 258 celdas y 3049 fotogramas.

## Personajes

| Nombre | px | Animaciones | Fotogramas | Nombres de uso | Fuente |
|---|---:|---|---:|---:|---|
| `baltasar` | 32 × 32 | base, contar, idle, puro | 9 | 2 | `art/procesado/personajes/baltasar` |
| `begona` | 32 × 32 | base, cotillear, idle, walk | 9 | 2 | `art/procesado/personajes/begona` |
| `cliente1` | 32 × 32 | base, idle, movil, walk | 9 | 13 | `art/procesado/personajes/cliente1` |
| `cliente2` | 32 × 32 | base, fumar, idle, walk | 9 | 10 | `art/procesado/personajes/cliente2` |
| `cliente3` | 32 × 32 | base, idle, movil, walk | 9 | 9 | `art/procesado/personajes/cliente3` |
| `cliente4` | 32 × 32 | base, idle, movil, walk | 9 | 8 | `art/procesado/personajes/cliente4` |
| `cliente5` | 32 × 32 | base, fumar, idle, walk | 9 | 8 | `art/procesado/personajes/cliente5` |
| `cliente6` | 32 × 32 | base, idle, movil, walk | 9 | 10 | `art/procesado/personajes/cliente6` |
| `cop` | 32 × 32 | base, idle, radio, walk | 9 | 2 | `art/procesado/personajes/cop` |
| `darko` | 32 × 32 | base, idle, vapear | 7 | 3 | `art/procesado/personajes/darko` |
| `darko-combate` | 64 × 64 | ataque, base, herido, huir, idle | 5 | 1 | `art/procesado/personajes/darko-combate` |
| `darko-combate-r` | 64 × 64 | ataque, base, herido, huir, idle | 5 | 0 | `art/procesado/personajes/darko-combate-r` |
| `delroy` | 32 × 32 | base, fumar, idle | 8 | 2 | `art/procesado/personajes/delroy` |
| `gaviota` | 16 × 16 | idle | 1 | 0 | `art/procesado/personajes/gaviota` |
| `inaki` | 32 × 32 | base, cabo, idle, pipa | 8 | 2 | `art/procesado/personajes/inaki` |
| `josune` | 32 × 32 | base, idle, secar_vaso, servir | 9 | 2 | `art/procesado/personajes/josune` |
| `julen` | 32 × 32 | base, idle | 7 | 2 | `art/procesado/personajes/julen` |
| `jurado` | 32 × 32 | base, idle, notas | 6 | 2 | `art/procesado/personajes/jurado` |
| `kiko` | 32 × 32 | base, fumar, idle, semillas | 9 | 2 | `art/procesado/personajes/kiko` |
| `ladron1-combate` | 64 × 64 | ataque, base, herido, huir, idle | 5 | 1 | `art/procesado/personajes/ladron1-combate` |
| `ladron1-combate-r` | 64 × 64 | ataque, base, herido, huir, idle | 5 | 0 | `art/procesado/personajes/ladron1-combate-r` |
| `ladron2-combate` | 64 × 64 | ataque, base, herido, huir, idle | 5 | 1 | `art/procesado/personajes/ladron2-combate` |
| `ladron2-combate-r` | 64 × 64 | ataque, base, herido, huir, idle | 5 | 0 | `art/procesado/personajes/ladron2-combate-r` |
| `ladron3-combate` | 64 × 64 | ataque, base, herido, huir, idle | 5 | 2 | `art/procesado/personajes/ladron3-combate` |
| `ladron3-combate-r` | 64 × 64 | ataque, base, herido, huir, idle | 5 | 0 | `art/procesado/personajes/ladron3-combate-r` |
| `miren` | 32 × 32 | base, fumar, idle, walk | 9 | 2 | `art/procesado/personajes/miren` |
| `molina` | 32 × 32 | base, fumar, idle | 6 | 2 | `art/procesado/personajes/molina` |
| `paloma` | 16 × 16 | idle | 1 | 0 | `art/procesado/personajes/paloma` |
| `patxi` | 32 × 32 | base, idle, palomas | 7 | 6 | `art/procesado/personajes/patxi` |
| `player` | 32 × 32 | base, cosechar, cruzar, idle, oler, plantar, regar, run, teclea, telefono, vender, walk | 36 | 1 | `art/procesado/personajes/player` |
| `player-combate` | 64 × 64 | base, comer, desmayo, golpe, herido, idle, patada, spray | 8 | 1 | `art/procesado/personajes/player-combate` |
| `player-combate-r` | 64 × 64 | base, comer, desmayo, golpe, herido, idle, patada, spray | 8 | 0 | `art/procesado/personajes/player-combate-r` |
| `player-f` | 32 × 32 | base, cosechar, cruzar, idle, oler, plantar, regar, run, teclea, telefono, vender, walk | 36 | 1 | `art/procesado/personajes/player-f` |
| `player-f-combate` | 64 × 64 | base, comer, desmayo, golpe, herido, idle, patada, spray | 8 | 1 | `art/procesado/personajes/player-f-combate` |
| `player-f-combate-r` | 64 × 64 | base, comer, desmayo, golpe, herido, idle, patada, spray | 8 | 0 | `art/procesado/personajes/player-f-combate-r` |
| `policia-combate` | 64 × 64 | alto, base, idle, multa, perseguir, soborno | 6 | 1 | `art/procesado/personajes/policia-combate` |
| `policia-combate-r` | 64 × 64 | alto, base, idle, multa, perseguir, soborno | 6 | 0 | `art/procesado/personajes/policia-combate-r` |
| `txaro` | 32 × 32 | base, idle, punto | 6 | 2 | `art/procesado/personajes/txaro` |
| `unai` | 32 × 32 | base, idle, pelota, walk | 9 | 2 | `art/procesado/personajes/unai` |

## Cultivo

| Nombre | px | Animaciones | Fotogramas | Nombres de uso | Fuente |
|---|---:|---|---:|---:|---|
| `carpa-c-extras` | 48 × 48 | extra-c-deposito, extra-c-filtro-28, extra-c-filtro-39, extra-c-garrafa-20, extra-c-garrafa-23, extra-c-garrafa-26, extra-c-garrafa-29, extra-c-llave, extra-c-vent | 9 | 9 | `art/procesado/cultivo/carpa-c-extras` |
| `carpa-c-focos` | 48 × 16 | foco-c-40, foco-c-44, foco-c-46 | 3 | 3 | `art/procesado/cultivo/carpa-c-focos` |
| `carpa-c-focos-cfl` | 48 × 16 | foco-c-cfl-36 | 1 | 1 | `art/procesado/cultivo/carpa-c-focos-cfl` |
| `carpa-c-focos-led` | 48 × 16 | foco-c-cfl-25, foco-c-led100-20, foco-c-led100-26, foco-c-led200-24, foco-c-led200-30 | 5 | 5 | `art/procesado/cultivo/carpa-c-focos-led` |
| `carpa-c-focos-led-ancho` | 80 × 16 | foco-c-led480-47, foco-c-led720-36, foco-c-led720-75, foco-c-led720-78 | 4 | 4 | `art/procesado/cultivo/carpa-c-focos-led-ancho` |
| `carpa-c-macetas` | 32 × 32 | maceta-c-15, maceta-c-22 | 2 | 2 | `art/procesado/cultivo/carpa-c-macetas` |
| `carpa-c-macetas-b` | 32 × 32 | maceta-c-plastico18-23, maceta-c-plastico18-26, maceta-c-tela11-20, maceta-c-tela11-26, maceta-c-tela25-27 | 5 | 5 | `art/procesado/cultivo/carpa-c-macetas-b` |
| `carpa-c-plantas-a` | 40 × 96 | planta-c-h-32, planta-c-h-38, planta-c-h0-8, planta-c-h1-18, planta-c-h2-32, planta-c-h2-38, planta-c-i-32, planta-c-i-38, planta-c-i2-32, planta-c-i2-38, planta-c-s-32, planta-c-s-38, planta-c-s2-32, planta-c-s2-38 | 14 | 14 | `art/procesado/cultivo/carpa-c-plantas-a` |
| `carpas-mapa` | 32 × 48 | carpa-g150-mapa, carpa-m100-mapa, carpa-p60-mapa | 3 | 3 | `art/procesado/cultivo/carpas-mapa` |
| `carpas-medias-mapa` | 32 × 48 | carpa-m120-mapa, carpa-p80-mapa | 2 | 2 | `art/procesado/cultivo/carpas-medias-mapa` |
| `carpas-medias-vista` | 104 × 136 | carpa-m120-vista, carpa-p80-vista | 2 | 2 | `art/procesado/cultivo/carpas-medias-vista` |
| `carpas-vista` | 104 × 136 | carpa-g150-vista, carpa-m100-vista, carpa-p60-vista | 3 | 3 | `art/procesado/cultivo/carpas-vista` |
| `cogollos-genoteca` | 32 × 32 | hibrido, indica, legendario, sativa | 4 | 0 | `art/procesado/cultivo/cogollos-genoteca` |
| `extraccion-piso` | 32 × 32 | lavadora, mallas, prensaM, staticM, tamizM, trim | 6 | 6 | `art/procesado/cultivo/extraccion-piso` |
| `focos` | 32 × 32 | foco-cfl, foco-led, foco-sodio | 3 | 3 | `art/procesado/cultivo/focos` |
| `huerta-mej` | 32 × 48 | bidonA, bombaS, herrH, ibcD-0, ibcD-1, ibcD-2, ibcD-3, ibcD-4, motoA | 9 | 9 | `art/procesado/cultivo/huerta-mej` |
| `huerta-pl` | 48 × 64 | hg-h-1, hg-h-2, hg-h-3, hg-h-4, hg-h-5, hg-i-1, hg-i-2, hg-i-3, hg-i-4, hg-i-5, hg-s-1, hg-s-2, hg-s-3, hg-s-4, hg-s-5 | 15 | 15 | `art/procesado/cultivo/huerta-pl` |
| `huerto-pl` | 32 × 48 | hp0-1, hp0-2, hp0-3, hp0-4, hp0-5, hp1-1, hp1-2, hp1-3, hp1-4, hp1-5, hp2-1, hp2-2, hp2-3, hp2-4, hp2-5 | 15 | 15 | `art/procesado/cultivo/huerto-pl` |
| `kaia-carpa` | 80 × 80 | kcl, kcli, kcm, kcmi, kcs, kcsi | 6 | 7 | `art/procesado/cultivo/kaia-carpa` |
| `kaia-carpa-sala` | 208 × 112 | kcx | 1 | 1 | `art/procesado/cultivo/kaia-carpa-sala` |
| `kaia-riego` | 32 × 48 | depK, depKd, depKl, depKld, depKm, depKmd, drenKB, riegoKB, tanqueKB | 9 | 9 | `art/procesado/cultivo/kaia-riego` |
| `macetas-vista` | 32 × 24 | maceta-vista-plastico18, maceta-vista-plastico7, maceta-vista-tela11, maceta-vista-tela25 | 4 | 4 | `art/procesado/cultivo/macetas-vista` |
| `plantas-vista` | 48 × 64 | sm00-1, sm00-2, sm00-3, sm00-4, sm00-5, sm01-1, sm01-2, sm01-3, sm01-4, sm01-5, sm02-1, sm02-2, sm02-3, sm02-4, sm02-5, sm03-1, sm03-2, sm03-3, sm03-4, sm03-5, sm04-1, sm04-2, sm04-3, sm04-4, sm04-5, sm05-1, sm05-2, sm05-3, sm05-4, sm05-5, sm06-1, sm06-2, sm06-3, sm06-4, sm06-5, sm07-1, sm07-2, sm07-3, sm07-4, sm07-5, sm08-1, sm08-2, sm08-3, sm08-4, sm08-5, sm09-1, sm09-2, sm09-3, sm09-4, sm09-5, sm10-1, sm10-2, sm10-3, sm10-4, sm10-5, sm11-1, sm11-2, sm11-3, sm11-4, sm11-5, sm12-1, sm12-2, sm12-3, sm12-4, sm12-5, sm13-1, sm13-2, sm13-3, sm13-4, sm13-5, sm14-1, sm14-2, sm14-3, sm14-4, sm14-5, sm15-1, sm15-2, sm15-3, sm15-4, sm15-5, sm16-1, sm16-2, sm16-3, sm16-4, sm16-5, sm17-1, sm17-2, sm17-3, sm17-4, sm17-5 | 90 | 1 | `art/procesado/cultivo/plantas-vista` |
| `seto-huerta` | 32 × 32 | setoH, setoH2, setoHd, setoHi, setoL, setoR, setoU, setoV, setoV0, setoV0d, setoV2, setoVb, setoVd, setoVd2 | 14 | 14 | `art/procesado/cultivo/seto-huerta` |

## Edificios

| Nombre | px | Animaciones | Fotogramas | Nombres de uso | Fuente |
|---|---:|---|---:|---:|---|
| `edificio-abandoE` | 128 × 112 | base | 1 | 4 | `art/procesado/edificios/edificio-abandoE` |
| `edificio-aparcamiento` | 48 × 64 | base | 1 | 0 | `art/procesado/edificios/edificio-aparcamiento` |
| `edificio-apeadero` | 64 × 48 | base | 1 | 4 | `art/procesado/edificios/edificio-apeadero` |
| `edificio-asociacion` | 80 × 112 | base, puerta | 2 | 0 | `art/procesado/edificios/edificio-asociacion` |
| `edificio-bajo-setas` | 80 × 112 | base, puerta | 2 | 1 | `art/procesado/edificios/edificio-bajo-setas` |
| `edificio-bar` | 112 × 96 | base, puerta | 2 | 5 | `art/procesado/edificios/edificio-bar` |
| `edificio-bloque` | 128 × 112 | base | 1 | 4 | `art/procesado/edificios/edificio-bloque` |
| `edificio-bloque2` | 128 × 112 | base | 1 | 4 | `art/procesado/edificios/edificio-bloque2` |
| `edificio-bloqueZ` | 96 × 80 | base | 1 | 4 | `art/procesado/edificios/edificio-bloqueZ` |
| `edificio-bloqueZ2` | 96 × 80 | base | 1 | 4 | `art/procesado/edificios/edificio-bloqueZ2` |
| `edificio-borda` | 64 × 64 | base | 1 | 4 | `art/procesado/edificios/edificio-borda` |
| `edificio-camposE` | 128 × 112 | base | 1 | 4 | `art/procesado/edificios/edificio-camposE` |
| `edificio-carlton` | 112 × 112 | base | 1 | 4 | `art/procesado/edificios/edificio-carlton` |
| `edificio-casco` | 64 × 96 | base | 1 | 4 | `art/procesado/edificios/edificio-casco` |
| `edificio-casco-pu` | 128 × 96 | puerta | 1 | 0 | `art/procesado/edificios/edificio-casco-pu` |
| `edificio-casco2` | 48 × 80 | base | 1 | 4 | `art/procesado/edificios/edificio-casco2` |
| `edificio-casco3` | 80 × 112 | base | 1 | 4 | `art/procesado/edificios/edificio-casco3` |
| `edificio-cascoB` | 48 × 64 | base | 1 | 4 | `art/procesado/edificios/edificio-cascoB` |
| `edificio-cascoB2` | 48 × 64 | base | 1 | 4 | `art/procesado/edificios/edificio-cascoB2` |
| `edificio-caserio` | 128 × 96 | base, puerta | 2 | 5 | `art/procesado/edificios/edificio-caserio` |
| `edificio-caserio2` | 128 × 96 | base, puerta | 2 | 4 | `art/procesado/edificios/edificio-caserio2` |
| `edificio-caserio3` | 96 × 80 | base | 1 | 4 | `art/procesado/edificios/edificio-caserio3` |
| `edificio-catedral` | 64 × 96 | base | 1 | 4 | `art/procesado/edificios/edificio-catedral` |
| `edificio-chavarri` | 112 × 80 | base | 1 | 4 | `art/procesado/edificios/edificio-chavarri` |
| `edificio-chimenea` | 32 × 96 | base | 1 | 0 | `art/procesado/edificios/edificio-chimenea` |
| `edificio-club-ensanche` | 128 × 112 | base, puerta | 2 | 1 | `art/procesado/edificios/edificio-club-ensanche` |
| `edificio-club-fundicion` | 128 × 96 | base, puerta | 2 | 1 | `art/procesado/edificios/edificio-club-fundicion` |
| `edificio-club-itsaso` | 64 × 96 | base, puerta | 2 | 1 | `art/procesado/edificios/edificio-club-itsaso` |
| `edificio-club-kaia` | 80 × 112 | base | 1 | 0 | `art/procesado/edificios/edificio-club-kaia` |
| `edificio-club-kalea` | 64 × 96 | base, puerta | 2 | 1 | `art/procesado/edificios/edificio-club-kalea` |
| `edificio-colmenas` | 48 × 32 | base | 1 | 0 | `art/procesado/edificios/edificio-colmenas` |
| `edificio-comisaria` | 96 × 96 | base, puerta | 2 | 5 | `art/procesado/edificios/edificio-comisaria` |
| `edificio-conce` | 128 × 96 | base, puerta | 2 | 0 | `art/procesado/edificios/edificio-conce` |
| `edificio-concordia` | 64 × 96 | base | 1 | 4 | `art/procesado/edificios/edificio-concordia` |
| `edificio-diputacion` | 128 × 96 | base | 1 | 4 | `art/procesado/edificios/edificio-diputacion` |
| `edificio-disco` | 128 × 112 | base, puerta | 2 | 1 | `art/procesado/edificios/edificio-disco` |
| `edificio-ensB` | 112 × 128 | base | 1 | 4 | `art/procesado/edificios/edificio-ensB` |
| `edificio-ensB2` | 112 × 128 | base | 1 | 4 | `art/procesado/edificios/edificio-ensB2` |
| `edificio-ermita` | 64 × 64 | base | 1 | 0 | `art/procesado/edificios/edificio-ermita` |
| `edificio-estacion` | 128 × 64 | base | 1 | 4 | `art/procesado/edificios/edificio-estacion` |
| `edificio-fabrica` | 128 × 96 | base | 1 | 4 | `art/procesado/edificios/edificio-fabrica` |
| `edificio-faro` | 32 × 80 | base | 1 | 0 | `art/procesado/edificios/edificio-faro` |
| `edificio-fronton` | 96 × 48 | base | 1 | 0 | `art/procesado/edificios/edificio-fronton` |
| `edificio-garaje` | 32 × 48 | base | 1 | 0 | `art/procesado/edificios/edificio-garaje` |
| `edificio-gray` | 96 × 96 | base | 1 | 4 | `art/procesado/edificios/edificio-gray` |
| `edificio-gray-puerta` | 96 × 96 | base | 1 | 1 | `art/procesado/edificios/edificio-gray-puerta` |
| `edificio-growcity` | 96 × 96 | base, puerta | 2 | 5 | `art/procesado/edificios/edificio-growcity` |
| `edificio-grua` | 64 × 112 | base | 1 | 4 | `art/procesado/edificios/edificio-grua` |
| `edificio-gruaT` | 64 × 112 | base | 1 | 0 | `art/procesado/edificios/edificio-gruaT` |
| `edificio-home` | 112 × 96 | base, puerta | 2 | 5 | `art/procesado/edificios/edificio-home` |
| `edificio-iglesiaZ` | 96 × 128 | base | 1 | 4 | `art/procesado/edificios/edificio-iglesiaZ` |
| `edificio-kiosko` | 48 × 32 | base | 1 | 4 | `art/procesado/edificios/edificio-kiosko` |
| `edificio-ladrillo` | 112 × 96 | base | 1 | 4 | `art/procesado/edificios/edificio-ladrillo` |
| `edificio-ladrillo-pu` | 128 × 96 | puerta | 1 | 0 | `art/procesado/edificios/edificio-ladrillo-pu` |
| `edificio-lavadero` | 64 × 48 | base | 1 | 0 | `art/procesado/edificios/edificio-lavadero` |
| `edificio-marinera` | 64 × 96 | base | 1 | 4 | `art/procesado/edificios/edificio-marinera` |
| `edificio-marinera-pu` | 128 × 96 | puerta | 1 | 0 | `art/procesado/edificios/edificio-marinera-pu` |
| `edificio-marinera2` | 64 × 96 | base | 1 | 3 | `art/procesado/edificios/edificio-marinera2` |
| `edificio-marinera3` | 64 × 96 | base | 1 | 4 | `art/procesado/edificios/edificio-marinera3` |
| `edificio-marinera3-ruina` | 64 × 96 | base | 1 | 0 | `art/procesado/edificios/edificio-marinera3-ruina` |
| `edificio-marinera4` | 64 × 96 | base | 1 | 4 | `art/procesado/edificios/edificio-marinera4` |
| `edificio-marinera4-ruina` | 64 × 96 | base | 1 | 0 | `art/procesado/edificios/edificio-marinera4-ruina` |
| `edificio-marinera5` | 80 × 112 | base | 1 | 4 | `art/procesado/edificios/edificio-marinera5` |
| `edificio-marinera5-ruina` | 80 × 112 | base | 1 | 0 | `art/procesado/edificios/edificio-marinera5-ruina` |
| `edificio-marinera6` | 48 × 80 | base | 1 | 4 | `art/procesado/edificios/edificio-marinera6` |
| `edificio-marinera6-ruina` | 48 × 80 | base | 1 | 0 | `art/procesado/edificios/edificio-marinera6-ruina` |
| `edificio-mercado` | 128 × 80 | base | 1 | 4 | `art/procesado/edificios/edificio-mercado` |
| `edificio-mercadoR` | 224 × 64 | base | 1 | 4 | `art/procesado/edificios/edificio-mercadoR` |
| `edificio-milagrosa` | 96 × 128 | base | 1 | 4 | `art/procesado/edificios/edificio-milagrosa` |
| `edificio-molino` | 128 × 144 | base | 1 | 4 | `art/procesado/edificios/edificio-molino` |
| `edificio-nave` | 96 × 96 | base, puerta | 2 | 5 | `art/procesado/edificios/edificio-nave` |
| `edificio-plazaL` | 32 × 96 | base | 1 | 4 | `art/procesado/edificios/edificio-plazaL` |
| `edificio-plazaN` | 256 × 64 | base | 1 | 4 | `art/procesado/edificios/edificio-plazaN` |
| `edificio-plazaR` | 32 × 96 | base | 1 | 4 | `art/procesado/edificios/edificio-plazaR` |
| `edificio-plazaS` | 112 × 64 | base | 1 | 4 | `art/procesado/edificios/edificio-plazaS` |
| `edificio-prensa` | 32 × 32 | base | 1 | 0 | `art/procesado/edificios/edificio-prensa` |
| `edificio-reloj` | 32 × 80 | base | 1 | 0 | `art/procesado/edificios/edificio-reloj` |
| `edificio-sanAnton` | 96 × 96 | base | 1 | 4 | `art/procesado/edificios/edificio-sanAnton` |
| `edificio-sanNicolas` | 96 × 112 | base | 1 | 4 | `art/procesado/edificios/edificio-sanNicolas` |
| `edificio-shop` | 112 × 96 | base, puerta | 2 | 5 | `art/procesado/edificios/edificio-shop` |
| `edificio-teatro` | 128 × 112 | base | 1 | 4 | `art/procesado/edificios/edificio-teatro` |
| `edificio-torreBBVA` | 96 × 224 | base | 1 | 4 | `art/procesado/edificios/edificio-torreBBVA` |
| `edificio-torreZ` | 96 × 144 | base | 1 | 4 | `art/procesado/edificios/edificio-torreZ` |
| `edificio-torreZ2` | 96 × 144 | base | 1 | 4 | `art/procesado/edificios/edificio-torreZ2` |

## Interiores

| Nombre | px | Animaciones | Fotogramas | Nombres de uso | Fuente |
|---|---:|---|---:|---:|---|
| `almacen` | 18 × 25 | alm-bote, alm-bote-g, alm-caja, alm-camarote, alm-cog-p-1, alm-cog-p-1-g, alm-cog-p-1-xl, alm-cog-p-2, alm-cog-p-2-g, alm-cog-p-2-xl, alm-cog-p-3, alm-cog-p-3-g, alm-cog-p-3-xl, alm-cog-p-4, alm-cog-p-4-g, alm-cog-p-4-xl, alm-cog-s-1, alm-cog-s-1-g, alm-cog-s-1-xl, alm-cog-s-2, alm-cog-s-2-g, alm-cog-s-2-xl, alm-cog-s-3, alm-cog-s-3-g, alm-cog-s-3-xl, alm-cog-s-4, alm-cog-s-4-g, alm-cog-s-4-xl, alm-etiqueta, alm-etiqueta-g, alm-fajo, alm-fajo-g, alm-guardar, alm-ic-cu, alm-ic-eur, alm-ic-g, alm-ic-hr, alm-ic-mc, alm-ic-thc, alm-mas, alm-mas-g, alm-mas-xl, alm-nevera, alm-panel, alm-tarro, alm-tarro-g, alm-tarro-s, alm-tarro-s-g, alm-tarro-xl, alm-tarro-xl-s, alm-x-charas-1, alm-x-charas-1-g, alm-x-charas-2, alm-x-charas-2-g, alm-x-charas-3, alm-x-charas-3-g, alm-x-charas-4, alm-x-charas-4-g, alm-x-hash-1, alm-x-hash-1-g, alm-x-hash-2, alm-x-hash-2-g, alm-x-hash-3, alm-x-hash-3-g, alm-x-hash-4, alm-x-hash-4-g, alm-x-ice-1, alm-x-ice-1-g, alm-x-ice-2, alm-x-ice-2-g, alm-x-ice-3, alm-x-ice-3-g, alm-x-ice-4, alm-x-ice-4-g, alm-x-moon-1, alm-x-moon-1-g, alm-x-moon-2, alm-x-moon-2-g, alm-x-moon-3, alm-x-moon-3-g, alm-x-moon-4, alm-x-moon-4-g, alm-x-rosin-1, alm-x-rosin-1-g, alm-x-rosin-2, alm-x-rosin-2-g, alm-x-rosin-3, alm-x-rosin-3-g, alm-x-rosin-4, alm-x-rosin-4-g, alm-x-rosin-cu-1, alm-x-rosin-cu-1-g, alm-x-rosin-cu-2, alm-x-rosin-cu-2-g, alm-x-rosin-cu-3, alm-x-rosin-cu-3-g, alm-x-rosin-cu-4, alm-x-rosin-cu-4-g, alm-x-seco-1, alm-x-seco-1-g, alm-x-seco-2, alm-x-seco-2-g, alm-x-seco-3, alm-x-seco-3-g, alm-x-seco-4, alm-x-seco-4-g, alm-x-stat-1, alm-x-stat-1-g, alm-x-stat-2, alm-x-stat-2-g, alm-x-stat-3, alm-x-stat-3-g, alm-x-stat-4, alm-x-stat-4-g | 114 | 114 | `art/procesado/interiores/almacen` |
| `bajo-alto` | 32 × 32 | armS-0-0-0, armS-0-0-1, armS-0-0-2, armS-0-1-0, armS-0-1-1, armS-0-1-2, armS-0-2-0, armS-0-2-1, armS-0-2-2, armS-1-0-0, armS-1-0-1, armS-1-0-2, armS-1-1-0, armS-1-1-1, armS-1-1-2, armS-1-2-0, armS-1-2-1, armS-1-2-2, armS-2-0-0, armS-2-0-1, armS-2-0-2, armS-2-1-0, armS-2-1-1, armS-2-1-2, armS-2-2-0, armS-2-2-1, armS-2-2-2, mesaS-0-0, mesaS-0-1, mesaS-1-0, mesaS-1-1 | 31 | 2 | `art/procesado/interiores/bajo-alto` |
| `banco-tia` | 48 × 48 | btArchivo, btCamara, btCata, btFichero, btLab, btMostrador, btPlaca, btTapado | 8 | 8 | `art/procesado/interiores/banco-tia` |
| `camarote-alto` | 32 × 32 | escaleraC, estanteC | 2 | 2 | `art/procesado/interiores/camarote-alto` |
| `casa-reforma` | 16 × 16 | alf0a, alf0a-1, alf0a-2, alf0a-3, alf0b, alf0b-1, alf0b-2, alf0b-3, alf0c, alf0c-1, alf0c-2, alf0c-3, alf0d, alf0d-1, alf0d-2, alf0d-3, alf1a, alf1a-1, alf1a-2, alf1a-3, alf1b, alf1b-1, alf1b-2, alf1b-3, alf1c, alf1c-1, alf1c-2, alf1c-3, alf1d, alf1d-1, alf1d-2, alf1d-3, alf2a, alf2a-1, alf2a-2, alf2a-3, alf2b, alf2b-1, alf2b-2, alf2b-3, alf2c, alf2c-1, alf2c-2, alf2c-3, alf2d, alf2d-1, alf2d-2, alf2d-3, floor-1, floor-2, floor-3, iwB_home-1, iwB_home-2, iwB_home-3, iwT_home-1, iwT_home-2, iwT_home-3 | 57 | 57 | `art/procesado/interiores/casa-reforma` |
| `conce-expo` | 80 × 48 | expoM, expoMo, expoS, expoU | 4 | 4 | `art/procesado/interiores/conce-expo` |
| `cuarto-cultivo` | 240 × 160 | cuarto-cultivo | 1 | 1 | `art/procesado/interiores/cuarto-cultivo` |
| `despacho-alto` | 32 × 32 | cajaD | 1 | 1 | `art/procesado/interiores/despacho-alto` |
| `despacho-ancho` | 48 × 48 | monD | 1 | 1 | `art/procesado/interiores/despacho-ancho` |
| `escala-alto` | 32 × 48 | e-barcounter, e-barraD, e-barrilT, e-bench, e-btable, e-cajaL, e-cambioL, e-counter, e-display, e-jukebox, e-lab, e-lab2, e-lavaL, e-mesaC, e-mesita, e-mesita-ensanche, e-mesita-fundicion, e-mesita-itsaso, e-mesita-kalea, e-pc, e-secaL, e-table, e-vitrina, e-vitrina-ensanche, e-vitrina-fundicion, e-vitrina-itsaso, e-vitrina-kalea | 27 | 19 | `art/procesado/interiores/escala-alto` |
| `escala-ancho` | 48 × 48 | e-sofaB, e-sofaB-ensanche, e-sofaB-fundicion, e-sofaB-itsaso, e-sofaB-kalea, e-sofaF, e-sofaF-ensanche, e-sofaF-fundicion, e-sofaF-itsaso, e-sofaF-kalea, e-sofaV | 11 | 3 | `art/procesado/interiores/escala-ancho` |
| `garaje-alto` | 32 × 48 | garrafasG, grifoG | 2 | 2 | `art/procesado/interiores/garaje-alto` |
| `garaje-coche` | 80 × 48 | gS | 1 | 1 | `art/procesado/interiores/garaje-coche` |
| `garaje-suelo` | 16 × 16 | floorGl | 1 | 1 | `art/procesado/interiores/garaje-suelo` |
| `interior-baile` | 64 × 16 | baile | 1 | 1 | `art/procesado/interiores/interior-baile` |
| `interior-bar` | 16 × 16 | floorB, iwB_bar, iwT_bar | 3 | 3 | `art/procesado/interiores/interior-bar` |
| `interior-bilbao` | 16 × 16 | alfombraI, escalonI, escalonT, floorIg, floorMe, floorTeat, iwB_ig, iwB_me, iwB_teat, iwB_teatF, iwB_teatP, iwT_ig, iwT_me, iwT_teat, presbI, tablado | 16 | 16 | `art/procesado/interiores/interior-bilbao` |
| `interior-bilbao-alto` | 32 × 48 | bancoI, butaca, cajasMe, cartelT, cartelT2, cepilloI, cirioI, columnaI, maquinaE, pilaI, plantaT, taburMe, telonD, telonI, velasI | 15 | 15 | `art/procesado/interiores/interior-bilbao-alto` |
| `interior-bilbao-ancho` | 48 × 48 | altarI, barraMe, confesI, cruzZ, decoT, palcoT, panelE, puestoCa, puestoEs, puestoFl, puestoFr, puestoPa, puestoPe, puestoQu, puestoVe, retabloB, retabloI, ruedaM, taquillaT | 19 | 19 | `art/procesado/interiores/interior-bilbao-ancho` |
| `interior-estanco` | 16 × 16 | floorE, floorV, iwB_est, iwT_est | 4 | 4 | `art/procesado/interiores/interior-estanco` |
| `interior-home` | 16 × 16 | floor, iwB_home, iwT_home | 3 | 3 | `art/procesado/interiores/interior-home` |
| `interior-lab` | 16 × 16 | floorLab, floorLabL, iwB_lab, iwT_lab | 4 | 4 | `art/procesado/interiores/interior-lab` |
| `interior-locales` | 16 × 16 | floorC, floorC_ensanche, floorC_fundicion, floorC_itsaso, floorC_kalea, floorD, floorG, floorK, floorN, floorSe, iwB_bajo, iwB_club, iwB_club_ensanche, iwB_club_fundicion, iwB_club_itsaso, iwB_club_kalea, iwB_conce, iwB_disco, iwB_grow, iwB_nave, iwT_bajo, iwT_club, iwT_club_ensanche, iwT_club_fundicion, iwT_club_itsaso, iwT_club_kalea, iwT_conce, iwT_disco, iwT_grow, iwT_nave | 30 | 30 | `art/procesado/interiores/interior-locales` |
| `interior-negocios` | 16 × 16 | floorLv, floorPa, floorTa, floorTb, iwB_lav, iwB_pan, iwB_tab, iwB_taller, iwT_lav, iwT_pan, iwT_tab, iwT_taller | 12 | 12 | `art/procesado/interiores/interior-negocios` |
| `interior-shop` | 16 × 16 | floorS, iwB_shop, iwT_shop | 3 | 3 | `art/procesado/interiores/interior-shop` |
| `interior-taller` | 16 × 16 | floorTc, floorTc2, floorTc3, floorTcR, floorTcT, floorTd, floorTg, floorTr | 8 | 8 | `art/procesado/interiores/interior-taller` |
| `lab-alto` | 32 × 48 | labAutoclave, labBotiquin, labDucha, labEstufa, labExtintor, labLavaojos, labNevera, labNormas, labPercha, labPila, labResiduos, labTaburete, puertaLab, puertaLabP | 14 | 14 | `art/procesado/interiores/lab-alto` |
| `lab-ancho` | 48 × 48 | labBalanza, labFlujo, labMicro | 3 | 3 | `art/procesado/interiores/lab-ancho` |
| `locales-16` | 16 × 16 | barraD, botesW, cartelC, catalogoK, copas, cordon, cordonF, ctrlN, cuboS, diana, engranaje, extrG, extrN, filtroN, focoN-lec-0, focoN-lec-1, focoN-led-0, focoN-led-1, focoN-sodio-0, focoN-sodio-1, fotoK, fotoMaite, humidS, macetasP, mesaV, mesita, mesita-ensanche, mesita-fundicion, mesita-itsaso, mesita-kalea, neon, neonG, neonH, ojoBuey, pizarra, preciosK, red, rotuloL-0, rotuloL-1, ruedasK, sacos, semillero, tacos, tarros, timon, tuboS, vitrina, vitrina-ensanche, vitrina-fundicion, vitrina-itsaso, vitrina-kalea | 51 | 36 | `art/procesado/interiores/locales-16` |
| `locales-alto` | 32 × 32 | altavoz, baldaS, bandejaS-colonizando-0, bandejaS-colonizando-1, bandejaS-contaminada-0, bandejaS-contaminada-1, bandejaS-fructificando-0, bandejaS-fructificando-1, bandejaS-lista-0, bandejaS-lista-1, bandejaS-seca-0, bandejaS-seca-1, banderaK, cafeK, cajero, estanteN, libreria, riegoN, secaS-0, secaS-1, secadero, tanqueN | 22 | 11 | `art/procesado/interiores/locales-alto` |
| `locales-ancho` | 48 × 48 | billar, billar-ensanche, billar-fundicion, billar-itsaso, billar-kalea, cabina, carpaDemo, carpaM-0, carpaM-1, carpaM-2, carpaM-3, carpaM-4, clonN-0, clonN-1, clonN-2, escritorio, fotoMaite, mesaK, mesaN-0, mesaN-1, plantasN-1, plantasN-2-h, plantasN-2-i, plantasN-2-s, plantasN-3-h, plantasN-3-i, plantasN-3-s, plantasN-4-h, plantasN-4-i, plantasN-4-s, rotuloK, sofaB, sofaB-ensanche, sofaB-fundicion, sofaB-itsaso, sofaB-kalea, sofaF, sofaF-ensanche, sofaF-fundicion, sofaF-itsaso, sofaF-kalea, sofaV | 42 | 17 | `art/procesado/interiores/locales-ancho` |
| `negocios-16` | 16 × 16 | amasaP, aspiraL, barrilT, cajaL, cambioL, compT, fichasL, fregona, lavaL, mesaC, neumT, prensaQ, secaL | 13 | 13 | `art/procesado/interiores/negocios-16` |
| `negocios-alto` | 32 × 32 | almC-0, almC-1, almC-2, armR, curaQ, diagT, equiT, panP, prodL, recambT, tabique | 11 | 9 | `art/procesado/interiores/negocios-alto` |
| `negocios-ancho` | 48 × 48 | bancoT, boxL, cubaQ, doblaL, hornoP, mostrP, mostrQ | 7 | 6 | `art/procesado/interiores/negocios-ancho` |
| `negocios-coche` | 80 × 48 | boxL, elevT, fosoT | 3 | 3 | `art/procesado/interiores/negocios-coche` |
| `negocios-pl-alto` | 32 × 48 | aceiteT, cafeT, cajasT, carroT, cestaL, e-stool, kioskL, lavaN, mesaT, rackP, secaN | 11 | 11 | `art/procesado/interiores/negocios-pl-alto` |
| `negocios-pl-ancho` | 48 × 48 | barraN, botN, doblaN, e-recambT, estP, hornoN, mesaP, mostrN | 8 | 8 | `art/procesado/interiores/negocios-pl-ancho` |
| `negocios-pl-coche` | 80 × 48 | e-elevT | 1 | 1 | `art/procesado/interiores/negocios-pl-coche` |
| `ocio-16` | 16 × 16 | rotuloE | 1 | 1 | `art/procesado/interiores/ocio-16` |
| `ocio-alto` | 32 × 48 | ascensorP, humidor, papelE | 3 | 3 | `art/procesado/interiores/ocio-alto` |
| `ocio-ancho` | 48 × 48 | escaleraD, escaleraDB, estanteE, mostrE, vitrinaP, w-mesita, w-mesita-ensanche, w-mesita-fundicion, w-mesita-itsaso, w-mesita-kalea | 10 | 5 | `art/procesado/interiores/ocio-ancho` |
| `puerto-alto` | 32 × 32 | nasas, noray, redes | 3 | 3 | `art/procesado/interiores/puerto-alto` |
| `puerto-barcoA` | 240 × 80 | barcoA | 1 | 1 | `art/procesado/interiores/puerto-barcoA` |
| `puerto-barcoP` | 176 × 64 | barcoP | 1 | 1 | `art/procesado/interiores/puerto-barcoP` |
| `puerto-barcoT` | 112 × 64 | barcoT | 1 | 1 | `art/procesado/interiores/puerto-barcoT` |
| `sala-fria` | 16 × 16 | frioF, mesaF | 2 | 2 | `art/procesado/interiores/sala-fria` |
| `salon` | 48 × 48 | carro, gpc, silla, sillaG, sillon, sillon-1, sillon-2, sofa, sofa-1, sofa-2, tv | 11 | 7 | `art/procesado/interiores/salon` |
| `salon-pared` | 16 × 16 | cartel, cartel-1, cartel-2, cartel-3, cuadro, cuadro-1, cuadro-2 | 7 | 2 | `art/procesado/interiores/salon-pared` |
| `sotano-alto` | 32 × 32 | perchero, puertaI, puertaM | 3 | 3 | `art/procesado/interiores/sotano-alto` |
| `taberna-alto` | 32 × 48 | barrilTb, cafeTb, mesaTb, sillaTn, sillaTs, taburTb | 6 | 6 | `art/procesado/interiores/taberna-alto` |
| `taberna-ancho` | 48 × 48 | barraTb, botTb | 2 | 2 | `art/procesado/interiores/taberna-ancho` |
| `taller-alto` | 32 × 48 | bidonT, cafeM, cajonT, calT, extinT, gatoT, gruaT, lavabT, mangT, rackT, sillaT | 11 | 11 | `art/procesado/interiores/taller-alto` |

## Suelos y tiles

| Nombre | px | Animaciones | Fotogramas | Nombres de uso | Fuente |
|---|---:|---|---:|---:|---|
| `bajo-16` | 16 × 16 | deshidS-0, deshidS-1 | 2 | 1 | `art/procesado/tiles/bajo-16` |
| `camarote-16` | 16 × 16 | deshumC | 1 | 1 | `art/procesado/tiles/camarote-16` |
| `camarote-tiles` | 16 × 16 | floorCam, iwB_cam, iwT_cam, iwT_camV, trampC | 5 | 5 | `art/procesado/tiles/camarote-tiles` |
| `detalle-16` | 16 × 16 | d-bottles, d-sacos, d-seto, d-shelfW-comisaria, d-shelfW-growcity, d-shelfW-shop | 6 | 0 | `art/procesado/tiles/detalle-16` |
| `detalle-alto` | 32 × 48 | d-barcounter-0, d-barcounter-1, d-barcounter-2, d-barraD-0, d-barraD-1, d-barraD-2, d-bench-loc-ibar, d-counter-comisaria-0, d-counter-comisaria-1, d-counter-comisaria-2, d-counter-growcity-0, d-counter-growcity-1, d-counter-growcity-2, d-counter-shop-0, d-counter-shop-1, d-counter-shop-2, d-crate, d-crate-astilleros, d-crate-puerto, d-display-0, d-display-1 | 21 | 0 | `art/procesado/tiles/detalle-alto` |
| `detalles-hierba` | 40 × 8 | detalles | 1 | 1 | `art/procesado/tiles/detalles-hierba` |
| `exterior-mosaico` | 256 × 16 | mo-dirt, mo-flowers, mo-grass, mo-plaza, mo-roadB, mo-roadL, mo-roadR, mo-roadT, mo-roadX, mo-tallgrass, mo-walk | 11 | 0 | `art/procesado/tiles/exterior-mosaico` |
| `muelle-tiles` | 16 × 16 | dockR | 1 | 1 | `art/procesado/tiles/muelle-tiles` |
| `props-16` | 16 × 16 | barcounter, bench, bottles, btable, bush, counter, crate, display, fence, iwin, jukebox, lab, lab2, luces, pc, plantDeco, poster, shelfW, sign, stool, table | 21 | 16 | `art/procesado/tiles/props-16` |
| `props-32` | 32 × 32 | bedB, bedT, fridge | 3 | 2 | `art/procesado/tiles/props-32` |
| `sotano-tiles` | 16 × 16 | bajS1, bajS2, bajS3, bajS4, escS | 5 | 5 | `art/procesado/tiles/sotano-tiles` |
| `suelo-bilbao` | 16 × 16 | cebra, imbB, imbT, tapa | 4 | 0 | `art/procesado/tiles/suelo-bilbao` |
| `tierra-detalles` | 128 × 16 | tierra | 1 | 1 | `art/procesado/tiles/tierra-detalles` |
| `tiles-bilbao` | 64 × 16 | adoq, andenE, andenN, andenO, muelleP, puenteV, via, viaE, viaEF, viaEFN, viaEFS, viaEV, viaEX, viaV, viaX, viaXV | 16 | 16 | `art/procesado/tiles/tiles-bilbao` |
| `tiles-exterior` | 16 × 16 | agua, bridgeB, bridgeT, dirt, dock, flores, flowers, grass, hierba-pisada, plaza, roadB, roadT, tallgrass, walk, water | 15 | 12 | `art/procesado/tiles/tiles-exterior` |
| `tiles-firmes` | 64 × 16 | hormigon, pista, rotoB, rotoT | 4 | 4 | `art/procesado/tiles/tiles-firmes` |
| `tiles-interior-extra` | 16 × 16 | mat | 1 | 1 | `art/procesado/tiles/tiles-interior-extra` |
| `tileset-transiciones` | 16 × 16 | agua-01, agua-02, agua-03, agua-04, agua-05, agua-06, agua-07, agua-08, agua-09, agua-10, agua-11, agua-12, agua-13, agua-14, plaza-01, plaza-02, plaza-03, plaza-04, plaza-05, plaza-06, plaza-07, plaza-08, plaza-09, plaza-10, plaza-11, plaza-12, plaza-13, plaza-14, tierra-01, tierra-02, tierra-03, tierra-04, tierra-05, tierra-06, tierra-07, tierra-08, tierra-09, tierra-10, tierra-11, tierra-12, tierra-13, tierra-14 | 42 | 0 | `art/procesado/tiles/tileset-transiciones` |

## Objetos y props

| Nombre | px | Animaciones | Fotogramas | Nombres de uso | Fuente |
|---|---:|---|---:|---:|---|
| `prop-arbol` | 32 × 32 | tree | 1 | 0 | `art/procesado/objetos/prop-arbol` |
| `prop-arbol-alto` | 64 × 96 | tree | 1 | 1 | `art/procesado/objetos/prop-arbol-alto` |
| `prop-arbol-alto2` | 64 × 96 | tree2 | 1 | 1 | `art/procesado/objetos/prop-arbol-alto2` |
| `prop-farola` | 32 × 32 | lamp | 1 | 0 | `art/procesado/objetos/prop-farola` |
| `prop-farola-alta` | 32 × 64 | lamp | 1 | 1 | `art/procesado/objetos/prop-farola-alta` |
| `prop-fuente` | 32 × 32 | agua, fountain | 2 | 1 | `art/procesado/objetos/prop-fuente` |
| `prop-gramola-alta` | 32 × 32 | jukebox | 1 | 1 | `art/procesado/objetos/prop-gramola-alta` |
| `prop-manzano` | 48 × 64 | manzano | 1 | 1 | `art/procesado/objetos/prop-manzano` |
| `prop-monte` | 48 × 48 | monte, monte2 | 2 | 2 | `art/procesado/objetos/prop-monte` |
| `prop-parada` | 16 × 48 | parada | 1 | 1 | `art/procesado/objetos/prop-parada` |
| `prop-seto` | 16 × 16 | seto | 1 | 1 | `art/procesado/objetos/prop-seto` |
| `props-altura` | 16 × 16 | barcounter, counter | 2 | 2 | `art/procesado/objetos/props-altura` |
| `props-bilbao` | 16 × 16 | baranda, bolardo, papelera | 3 | 3 | `art/procesado/objetos/props-bilbao` |
| `props-bilbao-alto` | 32 × 64 | estatua, platano | 2 | 2 | `art/procesado/objetos/props-bilbao-alto` |
| `props-bilbao-ancho` | 48 × 48 | ascensorZ, contenedores, escZ, metroB | 4 | 4 | `art/procesado/objetos/props-bilbao-ancho` |
| `props-escala` | 32 × 48 | crate, fridge | 2 | 2 | `art/procesado/objetos/props-escala` |
| `vallas` | 16 × 16 | baranda-0, baranda-1, baranda-10, baranda-11, baranda-12, baranda-13, baranda-14, baranda-15, baranda-2, baranda-3, baranda-4, baranda-5, baranda-6, baranda-7, baranda-8, baranda-9, fence-0, fence-1, fence-10, fence-11, fence-12, fence-13, fence-14, fence-15, fence-2, fence-3, fence-4, fence-5, fence-6, fence-7, fence-8, fence-9 | 32 | 0 | `art/procesado/objetos/vallas` |
| `vehiculos` | 32 × 32 | berlina-atras, berlina-delante, bici-atras, bici-delante, deportivo-atras, deportivo-delante, moto-atras, moto-delante, patinete-atras, patinete-delante, utilitario-atras, utilitario-delante | 36 | 0 | `art/procesado/objetos/vehiculos` |

## Fondos

| Nombre | px | Animaciones | Fotogramas | Nombres de uso | Fuente |
|---|---:|---|---:|---:|---|
| `carpa-c-fondo` | 240 × 160 | carpa-c-luz, carpa-c-luz-led, carpa-c-pared | 3 | 3 | `art/procesado/fondos/carpa-c-fondo` |
| `fondo-combate-ladron` | 240 × 160 | base | 1 | 1 | `art/procesado/fondos/fondo-combate-ladron` |
| `fondo-combate-policia` | 240 × 160 | base | 1 | 1 | `art/procesado/fondos/fondo-combate-policia` |

## Interfaz e iconos

| Nombre | px | Animaciones | Fotogramas | Nombres de uso | Fuente |
|---|---:|---|---:|---:|---|
| `gestos` | 24 × 24 | acc-dedo, acc-f-club, acc-f-franco, acc-f-local, acc-f-nave, acc-f-portal, acc-f-setas, acc-llave-0, acc-llave-1, acc-llave-club-0, acc-llave-club-1, acc-llave-franco-0, acc-llave-franco-1, acc-llave-local-0, acc-llave-local-1, acc-llave-nave-v0, acc-llave-nave-v1, acc-llave-portal-0, acc-llave-portal-1, acc-llave-setas-v0, acc-llave-setas-v1, acc-llave-v0, acc-llave-v1, gm-abono, gm-billete, gm-billete-i, gm-bolsita, gm-bolsita-i, gm-mech0-ab, gm-mech1-ab, gm-pincel, gm-pipa, gm-porro, gm-regar, gm-semilla, gm-spray, gm-tij-a, gm-tij-c, gm-vacia, gm-vapo, gs-bicho, gs-billete, gs-billete-m, gs-bolsita, gs-bolsita-c, gs-bong, gs-botella-0, gs-botella-1, gs-brote, gs-bruma-0, gs-bruma-1, gs-bruma-2, gs-burbuja, gs-cola, gs-cola-p, gs-dormido-0, gs-dormido-1, gs-esqueje, gs-f-calle, gs-f-cama-d, gs-f-cama-n, gs-f-carpa, gs-f-cuarto, gs-f-huerta, gs-f-mesa, gs-f-revista, gs-fajo, gs-gota, gs-hojita, gs-humo-0, gs-humo-1, gs-humo-2, gs-maceta, gs-maceta-m, gs-mano, gs-mano-billete, gs-mechero-0, gs-mechero-1, gs-pincel, gs-pinza-0, gs-pinza-1, gs-pipa, gs-planta-f, gs-planta-v, gs-porro, gs-regar, gs-rev-mano, gs-rev-mano-i, gs-rev-pulgar, gs-rev-pulgar-i, gs-semilla, gs-spray-0, gs-spray-1, gs-tierra, gs-tierra-m, gs-tijeras-0, gs-tijeras-1, gs-vapo-0, gs-vapo-1, gs-vaso, gs-z | 101 | 101 | `art/procesado/ui/gestos` |
| `iconos` | 16 × 16 | abono, billetes, bocadillo, bolsa, cogollo, insecticida, lampara, maceta, monedas, polinizador, semillas, spray, trofeo | 13 | 1 | `art/procesado/ui/iconos` |
| `iconos-equipo` | 16 × 16 | armario, carpa, filtro, garrafa, goteo, led, ventilador | 7 | 0 | `art/procesado/ui/iconos-equipo` |
| `iconos-fumar` | 16 × 16 | bong, filtros, grinder, mechero, papel, pipa, tabaco, vapo | 8 | 0 | `art/procesado/ui/iconos-fumar` |
| `iconos-menu` | 16 × 16 | altavoz, cogollo, corazon, guardar, movil, salir | 6 | 0 | `art/procesado/ui/iconos-menu` |
| `movil` | 18 × 18 | mv-banca, mv-cal, mv-gente, mv-kiko, mv-llamar, mv-mapa, mv-movil, mv-pisos, mv-plantilla, mv-sms, mv-tienda | 11 | 11 | `art/procesado/ui/movil` |
| `titulo` | 240 × 160 | base | 1 | 1 | `art/procesado/ui/titulo` |
| `tono` | 32 × 32 | base, fumar, idle, nudillos | 9 | 3 | `art/procesado/ui/tono` |

## Efectos

| Nombre | px | Animaciones | Fotogramas | Nombres de uso | Fuente |
|---|---:|---|---:|---:|---|
| `vfx-acaros` | 16 × 16 | efecto | 1 | 0 | `art/procesado/vfx/vfx-acaros` |
| `vfx-brillo` | 16 × 16 | efecto | 1 | 0 | `art/procesado/vfx/vfx-brillo` |
| `vfx-golpe` | 16 × 16 | efecto | 1 | 0 | `art/procesado/vfx/vfx-golpe` |
| `vfx-gotas` | 16 × 16 | efecto | 1 | 0 | `art/procesado/vfx/vfx-gotas` |
| `vfx-humo-cigarro` | 16 × 16 | efecto | 1 | 0 | `art/procesado/vfx/vfx-humo-cigarro` |
| `vfx-humo-pipa` | 16 × 16 | efecto | 1 | 0 | `art/procesado/vfx/vfx-humo-pipa` |
| `vfx-humo-porro` | 16 × 16 | efecto | 1 | 0 | `art/procesado/vfx/vfx-humo-porro` |
| `vfx-humo-puro` | 16 × 16 | efecto | 1 | 0 | `art/procesado/vfx/vfx-humo-puro` |
| `vfx-monedas` | 16 × 16 | efecto | 1 | 0 | `art/procesado/vfx/vfx-monedas` |
| `vfx-nube-vaper` | 32 × 32 | efecto | 1 | 0 | `art/procesado/vfx/vfx-nube-vaper` |
| `vfx-polen` | 16 × 16 | efecto | 1 | 0 | `art/procesado/vfx/vfx-polen` |
| `vfx-spray` | 32 × 32 | efecto | 1 | 0 | `art/procesado/vfx/vfx-spray` |
