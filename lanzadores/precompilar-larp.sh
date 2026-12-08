#!/bin/bash
# Precompila de una vez TODAS las pipelines de LARP que el juego creó en partidas anteriores (~88.700 con la 1.2.4: las
# del menú y las de la carga del mundo, de cache-larp*/pipelines/created-pipelines.bin), para que jugando no haya
# tirones de 0,3-1,4 s cada vez que aparece una pipeline nueva (con blob + caché del driver se carga en ~5-15 ms).
# Usa la precarga de LARP: LARP_PRELOAD=1 + LARP_LAZY_PIPELINES=0 → la espera del menú hace toda la lista, guarda los
# blobs y LARP se cierra solo antes de dejar jugar (espera hasta LARP_PRELOAD_FLUSH_S=120 s al escritor de blobs y
# escribe "pipelines: preload done, leaving"). Las que ya tienen blob se las salta.
# UNA PASADA BASTA (07-12): la de las 22:52 tardó 7 min (41.765 creadas sin blob, casi todas ya en la caché del driver
# por partidas anteriores; esa caché creció 0,7 GB, unas 4.000 compiladas de verdad) con blobs_not_written=0.
# Comprobado a las 23:05 con larp-l124-p4 + LARP_PRELOAD_LOAD_BLOBS=1 (crea CADA una desde su blob en vez de
# saltársela): las 88.749 en 43 s, ~5 ms cada una, sin crecer la caché del driver; lo que el driver guarda al crearlas
# sin blob también le sirve al cargarlas del blob. Lo de "dos partidas para quedar caliente" (07-12 21:34) no se
# cumple aquí (en l124601 sí pasó, 4.634 del blob a ~1,16 s cada una: sigue sin explicar). Tras actualizar el
# driver de NVIDIA (caché del driver y carpeta de blobs nuevas) serán unas 2 h (estimado: 88.749 x ~1 s / 12 hilos).
#   precompilar-larp.sh [máx_min_por_pasada=240] [hilos=12] [pasadas=1]
#   por defecto, la build por defecto de victory-larp.sh y su caché (cache-larp124/ para la 1.2.4, cache-larp/ para
#   p3 y anteriores);
#   VERSION=larp-4541604-p3 precompilar-larp.sh   # para p3 (coge sola cache-larp/)
#   PRIORIDAD=-11 precompilar-larp.sh             # nice de los hilos del juego: 10 por defecto (baja), -11 lo más alto sin root
#   ¿Está caliente?  VERSION=larp-l124-p4 LARP_PRELOAD_LOAD_BLOBS=1 precompilar-larp.sh 30 12 1
#     p4 = la 1.2.4 del lanzador + ese parche (misma traducción, mismos blobs). Caliente: ~45 s y workers_making_s /
#     made de ~5 ms. Deja el índice de la precarga (warm-manifest; su identidad incluye el hash del exe) con la de p4:
#     la siguiente precarga de otra build lo rehace (jugando, con LARP_LAZY_PIPELINES=1, solo cuenta para las ~2.700
#     de compute).
# 12 hilos: con 22 iba más lento (7-9 pipelines/s frente a 11,7). Hay que hacerlo con la build con la que se vaya a
# jugar: otra traducción = otros blobs (07-12: la 1.2.4 solo aprovechó la mitad de los de p3). Mismos ajustes que al
# jugar (DLSS=calidad FG=driver LARP_FRAME_RATE=60).
# Cada pasada para sola cuando LARP se cierra (hecho), al agotar su tiempo, si la RAM disponible baja de 3 GiB o con
# errores NVRM/Xid; la siguiente solo empieza si la anterior terminó bien. No arranca si ya hay juego (pgrep -x main)
# o Blender.
# Datos: data-larp-test rehecha desde data-test-base (NO toca data-larp, data-nv ni cache-nv). La caché del driver
# (glcache/larp) crece ~160 KB por pipeline que compila de verdad (07-12: 3,1 GB en total); el tope es 64 GiB.
# CPU a tope: SOLO con el OK del jugador. Con nice 10 (el defecto), si él usa el PC a la vez sus programas pasan
# delante y la precompilación solo tarda más; con PRIORIDAD=-11 va por delante de Discord (-8) y por detrás de
# Hyprland (-12, ananicy), así que el escritorio sigue respondiendo.
# 07-12 22:45: la lista (~88.500) es casi todo el juego: el juego crea ~84.000 pipelines al cargar, esté donde esté
# (99,6 % de las combinaciones de shaders que victory apuntó en sus sesiones ya están en ella).
BASE="$HOME/proyectos/gta6-pc"
cd "$BASE" || exit 1
max_min="${1:-240}"; hilos="${2:-12}"; pasadas="${3:-1}"
# La build y la caché, explícitas (las mismas que elegiría victory-larp.sh) para que el registro diga cuáles son
lanzador=$(sed -n -E 's/^VERSION="\$\{VERSION:-([^}]+)\}".*/\1/p' "$BASE/victory-larp.sh" | head -1)
export VERSION="${VERSION:-${lanzador:-larp-l124-p3}}"
case "$VERSION" in larp-l124*) CACHE_DEF="$BASE/cache-larp124" ;; *) CACHE_DEF="$BASE/cache-larp" ;; esac
export CACHE_LARP="${CACHE_LARP:-$CACHE_DEF}"
# Prioridad (nice) a la que se pone cada minuto TODO hilo del juego: Wine da a cada hilo el nice de su prioridad de
# Windows, así que el de la orden de lanzar no dura. Sin root se llega hasta 20 - ulimit -e (aquí -11).
objetivo="${PRIORIDAD:-10}"; minimo=$((20 - $(ulimit -e))); [ "$objetivo" -lt "$minimo" ] && objetivo=$minimo
if pgrep -x main > /dev/null; then echo "el juego ya está abierto (pgrep -x main): NO lanzo"; exit 3; fi
pgrep -x blender > /dev/null && { echo "Blender está en marcha: NO lanzo"; exit 3; }
WS="$BASE/wine-rb/bin/wineserver"
export WINEPREFIX="$BASE/prefix14/pfx"
export DATOS=test LARP_PRELOAD=1 LARP_LAZY_PIPELINES=0 LARP_PRELOAD_THREADS="$hilos"
export DLSS="${DLSS:-calidad}" FG="${FG:-driver}" LARP_FRAME_RATE="${LARP_FRAME_RATE:-60}"
WE="$HOME/.local/bin/we-wallpaper"
[ -x "$WE" ] && "$WE" stop > /dev/null 2>&1
trap '[ -x "$WE" ] && "$WE" restore > /dev/null 2>&1' EXIT
echo "precompilando LARP ($VERSION, caché $CACHE_LARP, $hilos hilos, nice $objetivo, $pasadas pasadas de máx. $max_min min) desde $(date '+%H:%M:%S')"

pasada() {
    local p="$1" n=1 log desde t0 pid motivo ahora linea falta disp gl addr d
    "$WS" -k 2>/dev/null
    if [ -d "$BASE/data-larp-test" ] && [ -n "$(find "$BASE/data-larp-test" \( -name '*.crash.log' -o -name '*.dmp' \) -print -quit)" ]; then
        d="$BASE/fallos/sin-nombre-$(date +%Y%m%d-%H%M%S)"; mkdir -p "$d"
        find "$BASE/data-larp-test" \( -name '*.crash.log' -o -name '*.dmp' \) -exec mv -t "$d/" {} +
    fi
    rm -rf "$BASE/data-larp-test" && cp -a "$BASE/data-test-base" "$BASE/data-larp-test"
    while [ -e "precompilar-larp-$n.log" ]; do n=$((n + 1)); done
    log="precompilar-larp-$n.log"
    desde=$(date '+%Y-%m-%d %H:%M:%S'); t0=$(date +%s)
    nice -n $((objetivo - $(nice))) "$BASE/victory-larp.sh" play > "$log" 2>&1 &
    pid=$!
    echo "== pasada $p/$pasadas: $log (pid $pid) desde $desde"
    motivo="LARP se cerró solo"
    while kill -0 "$pid" 2>/dev/null; do
        sleep 60
        g=$(pgrep -x main | head -1)
        [ -n "$g" ] && renice -n "$objetivo" -p $(ls "/proc/$g/task" 2>/dev/null) > /dev/null 2>&1
        ahora=$(( $(date +%s) - t0 ))
        linea=$(sed 's/\x1b\[[0-9;]*m//g' "$log" | grep -a -E 'host: [0-9.]+ fps' | tail -1)
        falta=$(sed -n -E 's/.*\(([0-9]+) being made\).*/\1/p' <<< "$linea")
        disp=$(awk '/MemAvailable/ {printf "%d", $2/1048576}' /proc/meminfo)
        gl=$(du -sh "${GLCACHE_LARP:-$BASE/glcache/larp}" 2>/dev/null | cut -f1)
        echo "[pasada $p, $((ahora / 60)) min] ${falta:-?} pipelines por hacer, RAM libre ${disp} GiB, caché del driver $gl"
        [ "${disp:-99}" -lt 3 ] && { motivo="RAM disponible por debajo de 3 GiB: paro"; break; }
        journalctl -k --since "$desde" 2>/dev/null | grep -q -E 'NVRM: Xid|NVRM: .*(intermapRegisterDmaMapping|NV_ERR_NO_MEMORY)' && { motivo="errores NVRM/Xid en el kernel: paro"; break; }
        [ "$ahora" -ge $((max_min * 60)) ] && { motivo="se acabó el tiempo ($max_min min)"; break; }
    done
    echo "fin de la pasada $p: $motivo"
    if kill -0 "$pid" 2>/dev/null; then
        addr=$(hyprctl clients -j | python3 -c 'import json,sys; c=[w for w in json.load(sys.stdin) if w.get("class","").lower()=="larp.exe"]; print(c[0]["address"] if c else "")')
        [ -n "$addr" ] && hyprctl dispatch "hl.dsp.window.close({ window = 'address:$addr' })" > /dev/null
        timeout 180 tail --pid="$pid" -f /dev/null
        kill -0 "$pid" 2>/dev/null && echo "no se cerró en 3 min: wineserver -k (se pierde lo que quedara en la cola de blobs)"
    fi
    "$WS" -k 2>/dev/null
    if [ -n "$(find "$BASE/data-larp-test" \( -name '*.crash.log' -o -name '*.dmp' \) -print -quit 2>/dev/null)" ]; then
        mkdir -p "$BASE/fallos/${log%.log}"
        find "$BASE/data-larp-test" \( -name '*.crash.log' -o -name '*.dmp' \) -exec mv -t "$BASE/fallos/${log%.log}/" {} +
        echo "EL JUEGO FALLÓ: informe en fallos/${log%.log}/"
    fi
    sed 's/\x1b\[[0-9;]*m//g' "$log" | grep -a -E 'every queued one is made|preload done' | cut -c1-400
    sed 's/\x1b\[[0-9;]*m//g' "$log" | grep -a -q 'pipelines: preload done, leaving'
}

for p in $(seq 1 "$pasadas"); do
    pasada "$p" || { echo "la pasada $p no terminó con 'preload done': no sigo"; break; }
done
du -sh "$CACHE_LARP/pipelines" "${GLCACHE_LARP:-$BASE/glcache/larp}"
echo "terminado a las $(date '+%H:%M:%S')"
