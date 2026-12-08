#!/bin/bash
# Lanzador de LARP (larpcity/larp, antes gamingwithhomie/larp: fork comunitario que absorbió Darner = VIctory-NVIDIA
# resubido) con el MISMO Wine que victory-nv.sh: wine de GE-Proton11-14, prefijo prefix14 (vkd3d parcheado) y wineserver
# propio (árbol de vistas). Worktree VIctory-larp/ (rama larp-base); builds en bin/larp-<commit>/ (larp.exe + shader-replace/).
# Caché y datos PROPIOS (cache-larp/, data-larp/): no toca nada de la build nv ni la partida de victory-nv.sh.
#   victory-larp.sh play | translate | config   (más argumentos de larp.exe)
#   VERSION=<build de bin/>   por defecto larp-l124-p6 desde el 08-12 01:08 = larp-l124-p3 (LARP release/linux-v1.2.4
#                             + nuestros parches, +6,5 % sobre p3 en t106) + el arreglo de las sombras a cuadros (PR
#                             larpcity/larp#3121 + una línea de #432; rama larp-l124-3121 en VIctory-larp124/). Para volver:
#                             VERSION=larp-l124-p3 (la 1.2.4 sin el arreglo, misma caché) o VERSION=larp-4541604-p3
#                             (coge sola cache-larp/).
#                             (p1 = main de LARP + LARP_INPUT_SCRIPT_FROM_INPUT para las pruebas;
#                             p2 = p1 + LARP_LAZY_PIPELINES: compilar cada pipeline en su primer uso;
#                             p3 = p2 pero las 2.682 de compute se hacen todas al inicio, en paralelo)
#   LARP_LAZY_PIPELINES=0     compilar TODAS las ~80.000 pipelines del juego en la 1.ª partida, como LARP de serie
#                             (con nuestro Wine el compilador del driver tarda ~1-9 s cada una: horas)
#   DLSS=calidad|equilibrado|rendimiento|no   por defecto calidad (= DLSS=calidad de victory-nv.sh: 720p -> 1080p)
#   FG=driver              generación de fotogramas del driver (Smooth Motion), igual que victory-nv.sh
#   DATOS=test             data-larp-test (medir-larp.sh la rehace desde data-test-base: la cárcel) en vez de data-larp
#   CACHE_LARP=<carpeta>   caché de LARP; por defecto cache-larp124/ con las builds larp-l124-* y cache-larp/ con las
#                          demás (la traducción y los blobs de cada base no deben mezclarse)
BASE="$HOME/proyectos/gta6-pc"
GAME='Z:\run\media\tarzan1740\m.2 corsair\juegos\GTA6.Xbox.v1.0.2.1'
VERSION="${VERSION:-larp-l124-p6}"
EXE="${LARP_EXE:-$BASE/bin/$VERSION/larp.exe}"
[ -f "$EXE" ] || { echo "victory-larp.sh: no existe $EXE" >&2; exit 1; }
win() { printf 'Z:%s' "$1" | sed 's#/#\\#g'; }
WINE="$HOME/.local/share/Steam/compatibilitytools.d/GE-Proton11-14-x86_64/files/bin/wine"
export WINEPREFIX="$BASE/prefix14/pfx"
export WINEDLLOVERRIDES="d3d12,d3d12core,dxgi,d3d11,d3d10core,d3dcompiler_47=n,b"
DLL_MS="$BASE/d3dcompiler-ms/d3dcompiler_47.dll"
[ -f "$DLL_MS" ] && ! cmp -s "$DLL_MS" "$(dirname "$EXE")/d3dcompiler_47.dll" && cp "$DLL_MS" "$(dirname "$EXE")/"
export WINEDEBUG="${WINEDEBUG:-fixme-all}"
export WINEFSYNC=1
# Lo mismo que victory-nv.sh para la NVIDIA bajo vkd3d (VK_NV_raw_access_chains perdía el dispositivo)
export VKD3D_DISABLE_EXTENSIONS="${VKD3D_DISABLE_EXTENSIONS:-VK_NV_raw_access_chains}"
export VKD3D_FILTER_DEVICE_NAME="${VKD3D_FILTER_DEVICE_NAME:-RTX 4080}"
# MangoHud apagado salvo que se pida (LARP_MANGOHUD=1 + MANGOHUD_CONFIG: medir-larp.sh lo usa para los tiempos de fotograma)
export MANGOHUD="${LARP_MANGOHUD:-0}" DXVK_HUD=0
# Caché de shaders del driver PROPIA y grande (07-12). En la de por defecto (~/.cache/nvidia/GLCache, compartida con
# otros programas) el driver la BORRA ENTERA al arrancar si pasa de su tamaño máximo por defecto (~1 GiB), aunque esté
# SKIP_CLEANUP: pasó el 07-12 a las 18:46:53 y a las 19:35:05 (justo al lanzar una partida) y cada partida salía fría
# (LARP: 5 min de espera en el menú recompilando). README del driver: __GL_SHADER_DISK_CACHE_PATH / _SIZE (bytes).
# Tope 64 GiB (07-12 21:00; antes 20): si la caché lo pasa, el driver la borra entera, y precompilar las ~80.000
# pipelines de LARP son ~14 GB.
export __GL_SHADER_DISK_CACHE=1 __GL_SHADER_DISK_CACHE_SKIP_CLEANUP=1
export __GL_SHADER_DISK_CACHE_PATH="${GLCACHE_LARP:-$BASE/glcache/larp}" __GL_SHADER_DISK_CACHE_SIZE="${GLCACHE_SIZE:-68719476736}"
mkdir -p "$__GL_SHADER_DISK_CACHE_PATH"
export RUST_MIN_STACK="${RUST_MIN_STACK:-16777216}"
# Compilar cada pipeline cuando se usa por 1.ª vez (y al arrancar las que se dibujaron en partidas anteriores)
export LARP_LAZY_PIPELINES="${LARP_LAZY_PIPELINES:-1}"

DATA="$BASE/data-larp"; [ "${DATOS:-}" = test ] && DATA="$BASE/data-larp-test"
# Cada base de LARP con su caché (traducción y blobs distintos): la 1.2.4 en cache-larp124/, p3 y anteriores en cache-larp/
case "$VERSION" in larp-l124*) CACHE_DEF="$BASE/cache-larp124" ;; *) CACHE_DEF="$BASE/cache-larp" ;; esac
CACHE="${CACHE_LARP:-$CACHE_DEF}"
mkdir -p "$CACHE" "$DATA"
export LARP_GAME_DIR="$GAME" LARP_CACHE_DIR="$(win "$CACHE")" LARP_DATA_DIR="$(win "$DATA")"
export LARP_SHADER_REPLACE="${LARP_SHADER_REPLACE:-$(win "$(dirname "$EXE")/shader-replace")}"
export LARP_DLSS_PATH="$(win "$BASE/streamline")" LARP_FSR_PATH="$(win "$BASE/fidelityfx")"

case "${DLSS:-calidad}" in
  calidad|quality) ESCALA=quality;;
  equilibrado|balanced) ESCALA=balanced;;
  rendimiento|performance) ESCALA=performance;;
  ""|0|no) ESCALA="";;
  *) echo "victory-larp.sh: DLSS=$DLSS no vale (calidad|equilibrado|rendimiento|no)" >&2; exit 1;;
esac
if [ -n "$ESCALA" ]; then
    : "${LARP_UPSCALER:=dlss}" "${LARP_UPSCALER_SCALE:=$ESCALA}"
    export LARP_UPSCALER LARP_UPSCALER_SCALE
    # NGX necesita nvapi (dxvk-nvapi del prefijo)
    export DXVK_ENABLE_NVAPI=1 WINEDLLOVERRIDES="$WINEDLLOVERRIDES;nvapi64,nvapi=n"
else
    : "${LARP_UPSCALER:=off}"; export LARP_UPSCALER
fi
if [ "${FG:-}" = driver ]; then export NVPRESENT_ENABLE_SMOOTH_MOTION=1; fi

case "$1" in
  translate) shift; set -- translate "$GAME\\shaders.rpf" "$@";;
  play) shift; set -- run "$GAME\\game_scarlett_master.exe" --execute --console "${CONSOLA:-series-s}" "$@"
        echo "victory-larp.sh: build $VERSION ($EXE), ${CONSOLA:-series-s}, escalador ${LARP_UPSCALER}${ESCALA:+ $ESCALA}, FG=${FG:-no}, datos $DATA, caché $CACHE" >&2;;
esac
cd "$BASE"
WS_RB="$BASE/wine-rb/bin/wineserver"
if [ "${VICTORY_WINESERVER:-rb}" = rb ] && [ -x "$WS_RB" ]; then
    if "$WS_RB" -p10 2>/dev/null; then echo "victory-larp.sh: wineserver propio (árbol de vistas)" >&2
    else echo "victory-larp.sh: ya había un wineserver para el prefijo; se usa ese" >&2; fi
fi
exec "$WINE" "$EXE" "$@"
