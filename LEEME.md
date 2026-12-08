# GTA VI (dump de Xbox) en el PC — cómo va y cómo se juega

Todo vive en `~/proyectos/gta6-pc/`. Motor: VIctory (rama propia `nv-80` en el worktree `VIctory-nv/`,
basada en VIctory-NVIDIA de trustno1-coder + arreglos de Vice-Tay, fxceless, foxhound, biskwit y propios), bajo el
wine de GE-Proton11-14 con un wineserver propio (`wine-rb/`).

## Jugar con LARP (desde el 07-12: casi el doble de fps)

LARP es otra base (resubida de un proyecto retirado por DMCA: solo para esta build privada, no se comparte). Medido en
la cárcel el 07-12, con DLSS calidad + FG del driver como juegas: **~46 fps reales con el tope del juego a 60** (la
gráfica al 100 %) y 30 fijos con el tope de serie (la gráfica al ~63 %). nv-80, en el mismo sitio, da ~24.
**Desde el 07-12 22:50 el lanzador usa LARP 1.2.4**, que va un 6,5 % más que la de antes (medidas intercaladas; esa
noche todo iba ~15 % más lento por algo de fondo aún sin identificar: 1.2.4 ~41,5 fps frente a ~39 la anterior).

    gta6          # LO RECOMENDADO desde el 08-12: Series X con los ajustes de la consola, 1440p, DLSS calidad + FG del driver, tope 60 y MangoHud
    gta6 seriex   # lo mismo que gta6
    gta6 seriess  # lo de hasta el 08-12: Series S con los ajustes de serie (menos calidad, más fps)
    gta6 rapido   # igual que gta6 con DLSS rendimiento: dibuja a 720p y sale a 1440p
    gta6 1080     # igual que gta6 sacando 1080p (en Series S se midieron ~46 fps reales, ~92 con FG)
    DLSS=calidad FG=driver LARP_FRAME_RATE=60 ~/proyectos/gta6-pc/victory-larp.sh play   # = gta6 1080, sin MangoHud
    DLSS=calidad FG=driver ~/proyectos/gta6-pc/victory-larp.sh play                      # tope de serie: 30 fps fijos (60 con FG)

- `gta6 ayuda` lista los demás modos (`gta6 40`, `gta6 30`, `gta6 sinfg`; `gta6 nv` abre victory-nv, lo de antes).
- La salida la pone `LARP_RESOLUTION` (manda sobre la de F10): `gta6` usa 2560x1440. A 1440p con DLSS calidad el
  juego dibuja a ~960p en vez de 720p: más nítido pero más trabajo para la gráfica (sin medir aún).
- **Sombras/luces a cuadros donde da el sol: ARREGLADO desde el 08-12 01:08** con la build `larp-l124-p6` (la de
  `gta6`): es la 1.2.4 + el arreglo de la PR #3121 de LARP (aún sin fusionar allí) para cómo se traducen a una
  NVIDIA los programas de sombras por teselas, + una línea de la #432 para las lámparas. Comprobado en la toma de
  Lucia tras la valla de la cárcel (con p3 la luz salía a escalones en la cara). El truco de ajustes que daba LARP
  (`settings.ini`) NO servía. Con las sombras RT en ultra el juego se colgaba al cargar (Xid 13): por eso el perfil
  ultra las deja de serie; mejor no tocarlas. Si notas cuelgues o algo raro, `VERSION=larp-l124-p3 gta6`
  vuelve a la de antes (misma caché).
- `gta6` lleva MangoHud: Shift izq + F1 lo oculta y lo vuelve a sacar; para jugar sin él, `LARP_MANGOHUD=0 gta6`.
- Calidad: Series X con los ajustes de la consola es lo mejor que se ha visto bien (en la casa de Jason, 32-40 fps
  reales y la gráfica a 13,1 GB, frente a ~38 fps en Series S), con un tope de 4.000 MB al streaming de texturas
  para que en una sesión larga no se llene la gráfica (el juego trae 6.236). El ultra (`PERFIL=ultra gta6`, 48
  ajustes al máximo) NO vale: rejilla de puntos en el suelo, 23-27 fps y la gráfica llena. Los ajustes van por
  perfiles en `data-larp/perfiles/` (`serie.ini`, el de todos los modos, y `ultra.ini`): lo que cambies con F10 se
  queda en el perfil.
- Vigilante de VRAM: `gta6` avisa si la gráfica pasa de 15.000 MiB y a 15.800 cierra el juego por la ventana (si
  se llena, el driver de NVIDIA se come la RAM y solo se recupera reiniciando). `VRAM_CIERRE=0 gta6` solo avisa.
- Cada partida de `gta6` deja su registro en `logs/gta6-FECHA.log` (los 20 últimos). Si el juego se cierra solo,
  ese fichero dice qué estaba haciendo la gráfica.
- Para volver a la 1.2.4 sin el arreglo de las sombras, `VERSION=larp-l124-p3` delante; a la LARP de antes de la
  1.2.4, `VERSION=larp-4541604-p3` (coge sola su caché).
- **Precompilación**: el 07-12 se precompilaron para la 1.2.4 las ~88.700 pipelines que crea el juego (es casi todo
  el juego: las crea al cargar, estés donde estés). Tardó 7 minutos porque casi todas ya estaban compiladas de tus
  partidas; ahora cada una carga en ~5 ms. Hay que repetirla si se actualiza el driver de NVIDIA o cambia la build
  (sin jugar mientras; tras un driver nuevo, unas 2 h; `PRIORIDAD=-11` la pone por delante de Discord):

      PRIORIDAD=-11 ~/proyectos/gta6-pc/precompilar-larp.sh

- Si aun así notas tirones al llegar a sitios nuevos: `LARP_PIPELINE_WAIT_MS=8` delante (mismos fps; en vez de
  parar el fotograma hasta 1 s, puede faltar algún objeto durante un fotograma).

- `LARP_FRAME_RATE` sube el tope del juego: 60 da lo máximo; 40 sale más regular. El juego va a su velocidad:
  comparando capturas, las cinemáticas van igual a 30 que a 60.
- Su partida está en `data-larp` (copia de `data-nv` del 07-12: empieza en la cárcel) y no toca la de `victory-nv.sh`.
  Guarda en el mismo formato, así que tu partida de antes también vale aquí (se pierden los ajustes de F10):

      rm -rf ~/proyectos/gta6-pc/data-larp/7952987A && cp -a ~/proyectos/gta6-pc/data-nv-respaldos/20261207-0106/7952987A ~/proyectos/gta6-pc/data-larp/

- Si se queda unos minutos en el menú sin dejarte pulsar (con una build nueva o tras actualizar el driver), está
  compilando: espera; luego son ~10-15 s.
- F10: opciones de LARP (gráficos, controles, idioma; también suelta el ratón). F9: panel de rendimiento.
- Para cerrar: la X de la ventana. Lo compilado se escribe en cola y, si se mata el juego, se pierde.
- Mando: en modo XInput, como con `victory-nv.sh` (aún no probado con LARP).

## Jugar con victory-nv (lo de antes)

    DLSS=calidad FG=driver ~/proyectos/gta6-pc/victory-nv.sh play     # LO RECOMENDADO ANTES DE LARP: ~23-25 fps reales en el prólogo (el doble con FG), sin planos rotos
    SALIDA=1440 DLSS=rendimiento FG=driver ~/proyectos/gta6-pc/victory-nv.sh play   # igual, sacando 1440p (más nítido, ~4 % menos)
    FG=driver ~/proyectos/gta6-pc/victory-nv.sh play       # sin DLSS (escalador del juego): algo más rápido, menos nítido
    VERSION=nv-61 ~/proyectos/gta6-pc/victory-nv.sh play   # una build concreta de bin/

Para cerrar: la X de la ventana (así guarda la librería de pipelines). Nunca `pkill -f victory.exe`.

**Desde el 07-12 la partida (`data-nv`) empieza en la cárcel, al principio del prólogo** (el mismo guardado que usan las
pruebas). Tu partida de antes está guardada; para volver a ella:

    rm -rf ~/proyectos/gta6-pc/data-nv/7952987A && cp -a ~/proyectos/gta6-pc/data-nv-respaldos/20261207-0106/7952987A ~/proyectos/gta6-pc/data-nv/

Si una partida va a 1-2 fps el primer minuto con el mundo ya cargado, es la caché de shaders del driver vacía (pasa tras
un cuelgue o tras llenarse la VRAM): se rellena sola y la siguiente partida va bien. Desde el 07-12 cada lanzador la
guarda en su carpeta (`glcache/nv`, `glcache/larp`): la de por defecto del driver la vaciaba él mismo al pasar de ~1 GiB,
y por eso muchas partidas salían frías sin motivo aparente.

Tras cambiar de build con un traductor distinto, una vez antes de jugar:

    VERSION=<build> ~/proyectos/gta6-pc/victory-nv.sh shaders              # ~90 s: traduce los 25.689 shaders
    VERSION=<build> ~/proyectos/gta6-pc/victory-nv.sh warm --used --jobs 6  # ~2 min, sin ventana: crea las ~2.700 pipelines
                                                                            # (si no, la 1.ª partida pasa ~4 min compilando en la carga)

**No jugar ni probar mientras Blender (u otra cosa pesada de la gráfica) está renderizando**: el 30-11 a las 12:37 una
partida de prueba y un render de Blender a la vez llenaron la VRAM, corrompieron el driver de NVIDIA (errores
`NVRM: intermapRegisterDmaMapping` / `can't update VA space` / `NV_ERR_NO_MEMORY` en `journalctl -k`) y el PC se colgó
entero. `medir.sh` ya no arranca con Blender abierto y cierra el juego si aparece Blender o esos errores.

## Builds guardadas (`bin/<versión>/`)

| Versión | Qué es |
|---|---|
| `nv-final` | la del 26-11 por la tarde (~22 fps, estable, con niebla marrón y moteado) |
| `nv-fix` | + 26 arreglos de Vice-Tay (texturas, shaders para NVIDIA), pila, carrera SSE4a |
| `nv-wide` | + la niebla: `CS_TransmissionVolumetrics_Tiled` en forma "wave-wide" |
| `nv-latch` | + un único latch por bucle: los 12 shaders de rayos que colgaban a vkd3d ya compilan |
| `nv-tex` / `nv-tex2` | + subidas de texturas decididas al enviar (adiós caras en mosaico) + revisión continua de texturas |
| `nv-luz` | + reflejos de foxhound (`VICTORY_AMBIENT_SPECULAR`): adiós al brillo metálico en interiores |
| `nv-1440` | + salida 1440p nativa en Series X (`RES=1440` / `RES=1080x`; ~10 fps de momento) |
| `nv-434` | + arreglo de los cuerpos estirados del modo rápido (avatarmanz PR #434) |
| `nv-60` / `nv-dlss` | + arreglos de CPU para Wine (PAGEMAP_SCAN, CLAMP_SYNC), FETCH_CHECK / + DLSS por NGX (de Vice-Tay) |
| `nv-61` | + 4 arreglos de texturas (biskwit/Vice-Tay) y copias de alias directas (la de antes por defecto) |
| `nv-62` | + `FILL_FORWARD` (avatarmanz PR #436); en este juego no hace nada |
| `nv-63` | + pipelines con muestreadores estáticos fuera de la librería, DSP de audio (se oyen teles, llamadas y reverb) |
| `nv-64`..`nv-66` | diagnóstico de los planos rotos (trazas del escalador) |
| `nv-67` | + `GPU_RO_SKIP` (menos esperas a la gráfica; verificado: la gráfica nunca escribe ahí) + `PRESENT_DRAIN` |
| `nv-69` / `nv-70` | + preguntas de memoria que retienen solo sus páginas (VIctory-NVIDIA), guardas en bloque (foxhound), copia en varios hilos (anyx, `VICTORY_WIDE_COPY=1`), AVX2 en la copia de vuelta. Medido: **un 3-8 % más lenta** que nv-68 (las guardas en bloque cargan el hilo de envío) |
| `nv-71` | nv-70 con las guardas en bloque apagadas (`VICTORY_GUARD_BATCH=1` las enciende). Sin medir |
| `nv-73` | la de por defecto desde el 30-11 por la noche: + sombras RT tapadas sin estructuras (adiós a la rejilla de puntos blancos en la sombra; `VICTORY_SHADOW_RAYS_LIT=1` = antes) + `TEAM_FAST` y `SEND_FREE_FIRST` de 101Leafy. Con el modo por defecto del lanzador (relevo 2 + envío adelantado + drenado + 12 hilos de refresco): **18,3 fps** frente a 16,9 de nv-68, 0 planos rotos. (`VICTORY_TEAM_FAST=1` da ~2 % más pero puede colgarse: fuera) |
| `nv-68` | la de por defecto antes del 30-11: + formas exactas de NVIDIA para max/min/med3/legacy (foxhound midió -10 ms de GPU en su ciudad; en la cárcel no se nota) y arreglo del agua de foxhound (según él, sin bloques oscuros y -8,5 ms; sin probar aquí: en la cárcel no hay agua) |
| `nv-77` | + arreglo del cuelgue `extrq` (la de por defecto del 03-12) |
| `nv-touched` | + `TOUCHED` (solo se refresca la memoria que el juego tocó): +6,8 % de fps (por defecto el 05-12 de madrugada) |
| **`nv-80`** | **la de por defecto desde el 05-12**: + `CARDED` indexado y copia directa en refrescos enteros (de ReVIctory; en la práctica va igual que `nv-touched`). Rehecha limpia el 07-12 (OpenCode la había pisado; la pisada está en `bin/nv-80-opencode/`, no usarla) |

Pruebas del 30-11 con `nv-68`, mismo recorrido grabado: DLSS con el drenado → 0 planos rotos (sin drenado, 15);
sin DLSS → 0. El drenado cuesta un 4-10 % de fps; nv-68 va ~2 % por encima de nv-64.

Más del 30-11: **`CARD_AWAKE` apagado (ya por defecto en el lanzador) = +11-15 % de fps** (la gráfica tarda 5-7 ms menos
por fotograma). Más hilos (12/8/8) no se notan. El modo rápido (`CALIDAD=0`) con el drenado ya sale limpio (sus "cuerpos
estirados" eran los mismos planos rotos), pero tampoco es más rápido.

## Interruptores útiles del lanzador

| Variable | Efecto |
|---|---|
| `RES=540\|720\|900\|1080` | altura a la que se dibuja el mundo en Series S (720 por defecto; hasta 1080: más nítido, más lento) |
| `SALIDA=1440` | Series S sacando 2560x1440 en vez de 1080p (para la pantalla de 1440p; con DLSS, el DLSS escribe a 1440p) |
| `RES=1440` / `RES=1080x` | Series X con salida 2560x1440 nativa (escena a 1440p o a 1080p) |
| `CONSOLA=series-x` | perfil Series X (más lento) |
| `DLSS=calidad\|equilibrado\|rendimiento` | DLSS (solo Series S y builds `nv-dlss` en adelante; con otra build el lanzador avisa y no arranca) |
| `FSR=calidad\|...` | FSR 3.1 de PC por la misma ruta que DLSS (para comparar) |
| `DRENAR=1` | con DLSS/FSR, vuelve la espera al fotograma anterior (lo de antes del 03-12; más lento). Por defecto, como mucho 64 listas en el aire, sin planos rotos |
| `FG=driver` | generación de fotogramas del driver de NVIDIA (Smooth Motion): duplica los fps que ves |
| `CALIDAD=viejo` | el modo de antes del 30-11 por la noche (relevo 1): más lento con nv-73 (15,7 frente a 17,8 fps) |
| `CALIDAD=0` | modo rápido (`RELAY=2 CARD_STEPS=2`): con el drenado (que el lanzador le pone) sale limpio, pero no es más rápido; por defecto `CALIDAD=1` |
| `MEMORIA=normal` | sin perfil de memoria: bastante más lento (la gráfica tarda el doble). Por defecto `16-todo` (desde el 03-12: todo búfer con copia en la gráfica) |
| `RT=sombras` | solo salta los reflejos por trazado (las sombras RT corren) |
| `RT=completo` | constructor BVH encendido y rayos de verdad (experimental; traducir antes con el mismo RT). Probado el 07-12: **~11 fps** (sin RT ~21-25) y con fallos de imagen (suelo negro en exteriores). Con cualquier `RT=` el lanzador usa su propia caché de pipelines (`cache-nv-rt`) para no estropear la normal |
| `VICTORY_RAYMISS_KEEP=0` | salta el programa de rayos de reflejo fallidos (quita grano blanco en suelos de interiores, pero mancha de blanco la chapa de los coches) |

## Herramientas

- Si el juego se estrella en una partida de `medir.sh`, su informe de fallo (Breakpad) queda en `fallos/<partida>/`.

- `medir.sh <nombre> [seg]` — partida de prueba con capturas cada 10 s y resumen de fps; deja además `gpu-<nombre>.csv`
  (vatios, temperatura, relojes, frenos de la gráfica, escrito al disco cada 0,5 s) y resume la gráfica al final.
- `herramientas/prueba-grabada.sh <nombre>` — `medir.sh` + grabación (`videos/<nombre>/`) + cuenta de planos rotos
  (`herramientas/rotos.py`; ojo: el brazo de la camarera da a veces un falso positivo).
- `herramientas/por_draws.py medir-a.log medir-b.log ...` — compara partidas a igualdad de escena (por tramos de draws).
- `herramientas/telemetria_gpu.py --resumen gpu-<nombre>.csv` — resumen del registro de la gráfica.
- `herramientas/nombres_shaders.py` — hash → nombre de los ~19.000 shaders (`herramientas/shaders-nombres.tsv`).
- `herramientas/probar_pipelines.sh <exe> <dir>` / `herramientas/cazar_pipelines.sh` — traducen y compilan fuera del
  juego contenedores sueltos (`herramientas/sacar_shader.py` los saca de `cache-nv/pipelines/known-shaders.bin`).
- Tests del traductor bajo Wine: hacen falta los overrides de DLL del lanzador
  (`WINEDLLOVERRIDES="d3d12,d3d12core,dxgi,d3d11,d3d10core,d3dcompiler_47=n,b"`); sin ellos los de la gráfica fallan con
  "no SM 6.6 device".

## Ojo: la gráfica se cayó del bus (Xid 79) dos veces el 27-11

20:02 con Genshin (sin el port) y 21:08 en una prueba del port con `MEMORIA=16`; la repetición exacta aguantó. El PC
hay que reiniciarlo a mano. No hay overclock (LACT: solo ventiladores y 320 W) y el port no pasa de ~150 W ni de 45 °C.
Lo típico de un Xid 79 es la alimentación: revisar que el conector de 16 pines esté metido a fondo en la gráfica y en
la fuente y que no esté tostado. Si vuelve a pasar en una partida de `medir.sh`, `gpu-<nombre>.csv` dice qué hacía la
gráfica justo antes. (El cuelgue del 30-11 NO fue esto: fue el driver con Blender a la vez, ver arriba.)

## Si se congela con Xid 31 en la persecución de después del prólogo

En VIctory-NVIDIA (RTX 4090 bajo Proton) casi todas las partidas se colgaban ahí con `Xid 31` (`GPCCLIENT_GCC`). Lo quitó
`VKD3D_CONFIG=no_descriptor_heap` (vkd3d-proton#3197), sin coste de fps medible:

    VKD3D_CONFIG=no_descriptor_heap DLSS=calidad FG=driver ~/proyectos/gta6-pc/victory-nv.sh play

## Copia privada en GitHub (desde el 08-12)

- `github.com/Tarzan-1740/build_larp_modificada_arch`: esta build (`bin/larp-l124-p6`), los lanzadores, los perfiles, DLSS y FSR y
  esta guía; la rama `codigo` tiene el código fuente de la build.
- `github.com/Tarzan-1740/build_larp_modificada_win11`: la misma build montada para Windows 11 (**sin probar allí**): se baja
  con *Code → Download ZIP* y se sigue su README.
- Los dos son **privados**: no hacerlos públicos ni pasar los enlaces. No llevan el juego, ni partidas, ni cachés.
- Copias locales en `repos/`.
