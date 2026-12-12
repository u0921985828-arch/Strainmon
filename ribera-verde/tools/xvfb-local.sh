#!/bin/sh
# Xvfb sin root para la batería gráfica (las XVFB de tools/tests.py).
#
# Esta máquina no deja instalar paquetes: sin sudo (no-new-privileges) y /usr es de solo lectura.
# Así que el servidor X, sus librerías y Mesa (dibujo por software, llvmpipe) se sacan de los .deb de
# Ubuntu y se quedan en un prefijo del usuario; xkbcomp y /usr/share/X11 entran con proot (montajes sin
# root) y un xvfb-run propio ocupa el sitio del de verdad, que es lo que busca tools/tests.py.
#
#   sh tools/xvfb-local.sh                     monta lo que falte y dice qué exportar
#   sh tools/xvfb-local.sh python3 -I tools/tests.py /tmp/bat
#                                              lo monta y lanza la batería con el PATH ya puesto
#   LH_XVFB=/otro/sitio                        dónde dejarlo (por defecto /tmp/lh-xvfb)
#
# Tras un reinicio, /tmp se vacía: se vuelve a lanzar y baja otra vez lo que falte (unos 300 MB).
# Con xvfb-run ya en el sistema (apt sí deja), el script no hace nada y lo dice.
set -e

BASE=${BASE:-https://archive.ubuntu.com/ubuntu}
PREF=${LH_XVFB:-/tmp/lh-xvfb}
RAIZ=$PREF/root
LIB=$RAIZ/usr/lib/x86_64-linux-gnu

# Los .deb, clavados a la versión de Ubuntu 24.04 (noble) que se probó: xvfb 21.1.12 y Mesa 25.2.8.
# La Mesa es la de noble-updates a propósito: con la 24.0.5 del lanzamiento, el Xvfb arranca pero no da
# ni un fbconfig («couldn't find RGB GLX visual or fbconfig») y Godot se queda sin OpenGL. Y libpciaccess0
# no es opcional: el servidor la carga al vuelo para la DRI y sin ella se queda igual, sin GLX.
DEBS='
pool/universe/x/xorg-server/xvfb_21.1.12-1ubuntu1_amd64.deb
pool/main/x/xorg-server/xserver-common_21.1.12-1ubuntu1_all.deb
pool/main/x/x11-xkb-utils/x11-xkb-utils_7.7+8build2_amd64.deb
pool/main/x/xkeyboard-config/xkb-data_2.41-2ubuntu1_all.deb
pool/main/x/xorg/x11-common_7.7+23ubuntu3_all.deb
pool/main/libx/libx11/libx11-data_1.8.7-1ubuntu0.1_all.deb
pool/main/x/xauth/xauth_1.1.2-1build1_amd64.deb
pool/main/libx/libxfont/libxfont2_2.0.6-1build1_amd64.deb
pool/main/libx/libxkbfile/libxkbfile1_1.1.0-1build4_amd64.deb
pool/main/libx/libxau/libxau6_1.0.9-1build6_amd64.deb
pool/main/libx/libxdmcp/libxdmcp6_1.1.3-0ubuntu6_amd64.deb
pool/main/libx/libx11/libx11-6_1.8.7-1build1_amd64.deb
pool/main/libx/libx11/libx11-xcb1_1.8.7-1build1_amd64.deb
pool/main/libx/libxcb/libxcb1_1.15-1ubuntu2_amd64.deb
pool/main/libx/libxcb/libxcb-dri2-0_1.15-1ubuntu2_amd64.deb
pool/main/libx/libxcb/libxcb-dri3-0_1.15-1ubuntu2_amd64.deb
pool/main/libx/libxcb/libxcb-glx0_1.15-1ubuntu2_amd64.deb
pool/main/libx/libxcb/libxcb-present0_1.15-1ubuntu2_amd64.deb
pool/main/libx/libxcb/libxcb-randr0_1.15-1ubuntu2_amd64.deb
pool/main/libx/libxcb/libxcb-shm0_1.15-1ubuntu2_amd64.deb
pool/main/libx/libxcb/libxcb-sync1_1.15-1ubuntu2_amd64.deb
pool/main/libx/libxcb/libxcb-xfixes0_1.15-1ubuntu2_amd64.deb
pool/main/libx/libxext/libxext6_1.3.4-1build2_amd64.deb
pool/main/libx/libxrender/libxrender1_0.9.10-1.1build1_amd64.deb
pool/main/libx/libxfixes/libxfixes3_6.0.0-2build1_amd64.deb
pool/main/libx/libxcursor/libxcursor1_1.2.1-1build1_amd64.deb
pool/main/libx/libxinerama/libxinerama1_1.1.4-3build1_amd64.deb
pool/main/libx/libxrandr/libxrandr2_1.5.2-2build1_amd64.deb
pool/main/libx/libxi/libxi6_1.8.1-1build1_amd64.deb
pool/main/libx/libxkbcommon/libxkbcommon0_1.6.0-1build1_amd64.deb
pool/main/libx/libxshmfence/libxshmfence1_1.3-1build5_amd64.deb
pool/main/libb/libbsd/libbsd0_0.12.1-1build1_amd64.deb
pool/main/libf/libfontenc/libfontenc1_1.1.8-1build1_amd64.deb
pool/main/libu/libunwind/libunwind8_1.6.2-3build1_amd64.deb
pool/main/a/audit/libaudit1_3.1.2-2.1build1_amd64.deb
pool/main/libg/libgcrypt20/libgcrypt20_1.10.3-2build1_amd64.deb
pool/main/p/pixman/libpixman-1-0_0.42.2-1build1_amd64.deb
pool/main/libg/libglvnd/libglvnd0_1.7.0-1build1_amd64.deb
pool/main/libg/libglvnd/libgl1_1.7.0-1build1_amd64.deb
pool/main/libg/libglvnd/libglx0_1.7.0-1build1_amd64.deb
pool/main/f/freetype/libfreetype6_2.13.2+dfsg-1build3_amd64.deb
pool/main/libp/libpng1.6/libpng16-16t64_1.6.43-5build1_amd64.deb
pool/main/b/bzip2/libbz2-1.0_1.0.8-5.1_amd64.deb
pool/main/libg/libglvnd/libegl1_1.7.0-1build1_amd64.deb
pool/main/m/mesa/mesa-libgallium_25.2.8-0ubuntu0.24.04.5_amd64.deb
pool/main/m/mesa/libglx-mesa0_25.2.8-0ubuntu0.24.04.5_amd64.deb
pool/main/m/mesa/libgl1-mesa-dri_25.2.8-0ubuntu0.24.04.5_amd64.deb
pool/main/m/mesa/libgbm1_25.2.8-0ubuntu0.24.04.5_amd64.deb
pool/main/m/mesa/libegl-mesa0_25.2.8-0ubuntu0.24.04.5_amd64.deb
pool/main/l/llvm-toolchain-20/libllvm20_20.1.2-0ubuntu1~24.04.3_amd64.deb
pool/main/libd/libdrm/libdrm2_2.4.125-1ubuntu0.1~24.04.2_amd64.deb
pool/main/libd/libdrm/libdrm-amdgpu1_2.4.125-1ubuntu0.1~24.04.2_amd64.deb
pool/main/libd/libdrm/libdrm-intel1_2.4.125-1ubuntu0.1~24.04.2_amd64.deb
pool/main/libd/libdrm/libdrm-nouveau2_2.4.125-1ubuntu0.1~24.04.2_amd64.deb
pool/main/libd/libdrm/libdrm-radeon1_2.4.125-1ubuntu0.1~24.04.2_amd64.deb
pool/main/libx/libxxf86vm/libxxf86vm1_1.1.4-1build4_amd64.deb
pool/main/libp/libpciaccess/libpciaccess0_0.17-3build1_amd64.deb
pool/main/e/elfutils/libelf1t64_0.190-1.1ubuntu0.2_amd64.deb
pool/main/e/expat/libexpat1_2.6.1-2build1_amd64.deb
pool/main/libf/libffi/libffi8_3.4.6-1build1_amd64.deb
pool/main/libe/libedit/libedit2_3.1-20230828-1build1_amd64.deb
pool/main/libz/libzstd/libzstd1_1.5.5+dfsg2-2ubuntu0.1_amd64.deb
pool/main/l/lm-sensors/libsensors5_3.6.0-9build1_amd64.deb
pool/main/v/vulkan-loader/libvulkan1_1.3.275.0-1build1_amd64.deb
pool/main/w/wayland/libwayland-client0_1.22.0-2.1build1_amd64.deb
pool/main/w/wayland/libwayland-server0_1.22.0-2.1build1_amd64.deb
pool/universe/m/mesa-demos/mesa-utils-bin_9.0.0-2_amd64.deb
pool/universe/m/mesa-demos/mesa-utils_9.0.0-2_amd64.deb
'

if command -v xvfb-run >/dev/null 2>&1; then
  echo "xvfb-run ya está en el sistema ($(command -v xvfb-run)): no hay nada que montar."
  [ $# -gt 0 ] && exec "$@"
  exit 0
fi

baja() {   # baja <url> <destino>
  [ -f "$2" ] && return 0
  curl -fsS --max-time 600 -o "$2.part" "$1" && mv "$2.part" "$2"
}

# 1 · los .deb y su contenido
mkdir -p "$PREF/deb" "$RAIZ" "$PREF/bin"
nuevo=0
for p in $DEBS; do
  d=$PREF/deb/$(basename "$p")
  [ -f "$d" ] || { echo "bajando $(basename "$p")…"; baja "$BASE/$p" "$d"; nuevo=1; }
done
if [ ! -f "$PREF/.extraido" ] || [ "$nuevo" = 1 ]; then
  echo "extrayendo los .deb en $RAIZ…"
  for p in $DEBS; do dpkg-deb -x "$PREF/deb/$(basename "$p")" "$RAIZ"; done
  : > "$PREF/.extraido"
fi

# 2 · proot: los montajes de xkbcomp y /usr/share/X11 sin root
[ -x "$PREF/bin/proot" ] || { baja https://proot.gitlab.io/proot/bin/proot "$PREF/bin/proot"; chmod +x "$PREF/bin/proot"; }

# 3 · el xvfb-run que busca tools/tests.py
cat > "$PREF/bin/xvfb-run" <<SH
#!/bin/sh
# xvfb-run de esta máquina: arranca el Xvfb del prefijo con proot y le pasa el comando.
N=99
SARG="-screen 0 1280x1024x24"
while [ \$# -gt 0 ]; do
  case "\$1" in
    -a) shift ;;
    -n) N="\$2"; shift 2 ;;
    -s) SARG="\$2"; shift 2 ;;
    --server-num=*) N="\${1#*=}"; shift ;;
    --server-args=*) SARG="\${1#*=}"; shift ;;
    -e) shift 2 ;;
    --) shift; break ;;
    -*) shift ;;
    *) break ;;
  esac
done
[ \$# -eq 0 ] && { echo "xvfb-run: falta el comando" >&2; exit 2; }
X=$PREF/root
LIB=\$X/usr/lib/x86_64-linux-gnu
DISP=":\$N"
[ -e "/tmp/.X11-unix/X\$N" ] && { N=\$((N + 1)); DISP=":\$N"; }
setsid env LD_LIBRARY_PATH="\$LIB" LIBGL_DRIVERS_PATH="\$LIB/dri" $PREF/bin/proot \\
  -b \$X/usr/share/X11:/usr/share/X11 \\
  -b \$X/usr/bin/xkbcomp:/usr/bin/xkbcomp \\
  -b \$X/usr/share/glvnd:/usr/share/glvnd \\
  -b \$LIB/dri:/usr/lib/x86_64-linux-gnu/dri \\
  \$X/usr/bin/Xvfb "\$DISP" \$SARG -ac -nolisten tcp >"/tmp/xvfb-\$N.log" 2>&1 &
SRV=\$!
i=0
while [ ! -e "/tmp/.X11-unix/X\$N" ] && [ \$i -lt 100 ]; do sleep 0.1; i=\$((i + 1)); done
if [ ! -e "/tmp/.X11-unix/X\$N" ]; then
  echo "xvfb-run: no arrancó Xvfb (\$DISP)" >&2; tail -5 "/tmp/xvfb-\$N.log" >&2
  kill -TERM -\$SRV 2>/dev/null; exit 1
fi
DISPLAY="\$DISP" LD_LIBRARY_PATH="\$LIB:\$LD_LIBRARY_PATH" \\
  LIBGL_DRIVERS_PATH="\$LIB/dri" LIBGL_ALWAYS_SOFTWARE=1 GALLIUM_DRIVER=llvmpipe \\
  XKB_CONFIG_ROOT=\$X/usr/share/X11/xkb XLOCALEDIR=\$X/usr/share/X11/locale \\
  XCOMPOSEFILE=\$X/usr/share/X11/locale/en_US.UTF-8/Compose \\
  __EGL_VENDOR_LIBRARY_DIRS=\$X/usr/share/glvnd/egl_vendor.d \\
  "\$@"
RC=\$?
kill -TERM -\$SRV 2>/dev/null
sleep 0.3
kill -KILL -\$SRV 2>/dev/null
rm -f "/tmp/.X11-unix/X\$N" "/tmp/.X\$N-lock"
exit \$RC
SH
chmod +x "$PREF/bin/xvfb-run"

# 4 · que no le falte ninguna librería
faltan=$(LD_LIBRARY_PATH="$LIB" ldd "$RAIZ/usr/bin/Xvfb" 2>/dev/null | awk '/not found/{print $1}' | tr '\n' ' ')
if [ -n "$faltan" ]; then
  echo "a Xvfb le faltan librerías: $faltan" >&2
  exit 1
fi

if [ $# -gt 0 ]; then
  PATH=$PREF/bin:$PATH exec "$@"
fi

echo "Xvfb listo en $PREF."
echo "Para la batería gráfica:  export PATH=$PREF/bin:\$PATH"
echo "  o de una vez:           sh tools/xvfb-local.sh python3 -I tools/tests.py /tmp/bat"
echo "Comprobación rápida:      xvfb-run -a glxinfo -B"
