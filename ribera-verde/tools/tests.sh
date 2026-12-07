#!/usr/bin/env bash
# Todas las suites de godot/tests, con veredicto propio: cada suite deja su log en $OUT, la tabla final dice
# qué pasó y el código de salida es 1 si algo falla, se agota su tope o no imprime la línea final.
#   Uso: G=/ruta/godot tools/tests.sh [salida] [suite...]
# Las que necesitan pantalla van con Xvfb y opengl3 (XVFB, medida a base de correrlas con --headless: se quedan
# esperando el primer fotograma dibujado); sin xvfb-run se saltan con SKIP. EXIGIR_TODO=1 cuenta los SKIP como rojos.
set -u
cd "$(dirname "$0")/../godot" || exit 1
G=${G:-/home/user/godot-bin/Godot_v4.7-stable_linux.x86_64}
if [ ! -x "$G" ]; then
  echo "no está el binario de Godot: $G (pasa G=/ruta/Godot_v4.7-stable_linux.x86_64)"
  exit 1
fi
OUT=${1:-/tmp/lh-tests}
shift 2>/dev/null || true
SOLO="$*"
mkdir -p "$OUT"
TOPE=${TOPE:-900}
PY=${PY:-python3}
GRAFICA=(--rendering-driver opengl3 --audio-driver Dummy)
export LIBGL_ALWAYS_SOFTWARE=1
X=()
if command -v xvfb-run >/dev/null 2>&1; then
  X=(xvfb-run -a -s "-screen 0 2600x1700x24")
fi
HAY_X=$([ ${#X[@]} -gt 0 ] && echo 1 || echo 0)

# Las 15 que no acaban con --headless (2026-12-07, cabeceras de las suites y prueba con tope de 100 s cada una).
# Las otras 6 de antes con Xvfb —pixel, prueba, capas, mandos_geo, raton y ftue— dan su veredicto sin pantalla.
XVFB=" capturas capturas_ui ciclo dialogo_lineas extracciones luz_carpa lluvia_lote negro_render obj_cache pantallas perf retratos revista_vista suelo_cache titulo_ui "

FILAS=()
OK=0; MAL=0; SALT=0; ROJO=0
INI=$SECONDS

# corre <nombre del log> <suite> <grafica|headless> [flags del motor] [-- args del script]
corre() {
  local nom=$1 t=$2 modo=$3; shift 3
  local log="$OUT/$nom.log" t0=$SECONDS rc estado etq=$t ver f
  if [ "$modo" = grafica ] && [ "$HAY_X" = 0 ]; then
    echo "SKIP   $nom · pide pantalla y no hay xvfb-run"
    SALT=$((SALT + 1)); FILAS+=("$(printf '%-6s %-26s %6s  %s' SKIP "$nom" "—" "sin xvfb-run")")
    [ "${EXIGIR_TODO:-0}" = 1 ] && ROJO=$((ROJO + 1))
    return 0
  fi
  # --script va antes que los flags y que el «--» de los argumentos del script, que es donde Godot los espera
  if [ "$modo" = grafica ]; then
    timeout "$TOPE" "${X[@]}" "$G" --path . "${GRAFICA[@]}" --script "res://tests/$t.gd" "$@" >"$log" 2>&1
  else
    timeout "$TOPE" "$G" --headless --path . --audio-driver Dummy --script "res://tests/$t.gd" "$@" >"$log" 2>&1
  fi
  rc=$?
  [ "$t" = prueba ] && etq=C1
  [ "$t" = pantallas ] && etq="C2 pantallas"
  ver=$(grep -E "^${etq}: " "$log" | tail -1)
  f=$(sed -nE 's/.*[ ,:]([0-9]+) (fallos|diferencias|cortes).*/\1/p' <<<"$ver" | tail -1)
  if [ "$rc" -eq 124 ]; then
    estado=TIMEOUT
  elif [ -z "$ver" ]; then
    estado="SIN VEREDICTO"
  elif [ "$rc" -ne 0 ] || { [ -n "$f" ] && [ "$f" -gt 0 ]; }; then
    estado=FALLO
  else
    estado=OK
  fi
  case "$estado" in
    OK) OK=$((OK + 1)) ;;
    *) MAL=$((MAL + 1)); ROJO=$((ROJO + 1))
       echo "       $(grep -E "^(FALLO|SCRIPT ERROR|Parse Error)" "$log" | head -3)"
       echo "       $(tail -2 "$log" | tr '\n' ' ')"
       ;;
  esac
  echo "$(printf '%-6s %-26s %5ss  %s' "$estado" "$nom" "$((SECONDS - t0))" "${ver:-—}")"
  FILAS+=("$(printf '%-6s %-26s %5ss  %s' "$estado" "$nom" "$((SECONDS - t0))" "${ver:-—}")")
}

for f in tests/*.gd; do
  t=$(basename "$f" .gd)
  if [ -n "$SOLO" ] && [[ " $SOLO " != *" $t "* ]]; then continue; fi
  case "$XVFB" in *" $t "*) modo=grafica ;; *) modo=headless ;; esac
  case "$t" in
    extracciones) corre "$t" "$t" "$modo" -- --sin-arranque --salida "$OUT/ex" ;;
    luz_carpa | suelo_cache | lluvia_lote | obj_cache | negro_render | retratos) corre "$t" "$t" "$modo" -- --sin-arranque ;;
    pantallas) mkdir -p "$OUT/pp"; cp ../tools/ref/pantallas/html-p-*.png "$OUT/pp/" 2>/dev/null
               corre "$t" "$t" "$modo" -- --sin-arranque --pintar "$OUT/pp" ;;
    ciclo) corre "$t" "$t" "$modo" --fixed-fps 60 -- --salida "$OUT/ciclo" ;;
    capturas) corre "$t" "$t" "$modo" -- --sin-arranque --salida "$OUT/capturas" ;;
    capturas_ui) for L in es en; do
                   corre "capui-$L" "$t" "$modo" --resolution 2400x1080 -- --salida "$OUT/capui-$L" --idioma "$L" --dpi 420
                 done ;;
    dialogo_lineas) corre "$t" "$t" "$modo" --resolution 2400x1080 ;;
    revista_vista | titulo_ui) corre "$t" "$t" "$modo" ;;
    perf) corre "$t" "$t" "$modo" -- --sin-arranque --salida "$OUT/perf.md" ;;
    mandos_geo | raton) corre "$t" "$t" "$modo" -- --sin-arranque ;;
    ftue) corre "$t" "$t" "$modo" --fixed-fps 60 ;;
    *) corre "$t" "$t" "$modo" ;;
  esac
done

# los que no son suites de Godot: código de salida y última línea
otro() {
  local nom=$1; shift
  local log="$OUT/$nom.log" rc
  "$@" >"$log" 2>&1; rc=$?
  if [ "$rc" -eq 0 ]; then OK=$((OK + 1)); else MAL=$((MAL + 1)); ROJO=$((ROJO + 1)); fi
  echo "$(printf '%-6s %-26s %5ss  %s' "$([ "$rc" -eq 0 ] && echo OK || echo FALLO)" "$nom" "—" "$(tail -1 "$log")")"
  FILAS+=("$(printf '%-6s %-26s %5ss  %s' "$([ "$rc" -eq 0 ] && echo OK || echo FALLO)" "$nom" "—" "$(tail -1 "$log")")")
}
if [ -z "$SOLO" ] || [[ " $SOLO " == *" png_opt "* ]]; then otro png_opt bash -c "cd .. && '$PY' -I tools/png-opt.py --check godot/arte"; fi
if [ -z "$SOLO" ] || [[ " $SOLO " == *" virtuales "* ]]; then otro virtuales bash -c "cd .. && '$PY' -I tools/virtuales.py --check"; fi

echo
echo "== RESUMEN · $((SECONDS - INI)) s · logs en $OUT"
printf '%s\n' ${FILAS[@]+"${FILAS[@]}"}
echo "-----------------------------------------------------------------"
echo "OK $OK · fallos $MAL · saltadas $SALT · filas $((OK + MAL + SALT)) ($(ls tests/*.gd | wc -l) suites; capturas_ui va en es y en, más png_opt y virtuales)"
if [ "$SALT" -gt 0 ]; then
  echo "sin correr (no hay xvfb-run): $SALT ejecuciones — instala Xvfb para cubrirlas"
fi
if [ -n "$SOLO" ] && [ ${#FILAS[@]} -eq 0 ]; then
  echo "no ha casado ninguna suite con «$SOLO»"
  exit 1
fi
if [ "$ROJO" -eq 0 ]; then echo "BATERÍA EN VERDE"; else echo "BATERÍA EN ROJO ($ROJO)"; fi
exit $([ "$ROJO" -eq 0 ] && echo 0 || echo 1)
