# Build de LARP modificada — Linux (Arch + NVIDIA)

[English](README.md) · **Español** · Versión de Windows: [build_larp_modificada_win11](https://github.com/Tarzan-1740/build_larp_modificada_win11)

LARP 1.2.4 (rama de Linux) con el arreglo de las sombras a cuadros de la PR #3121 y unos parches de pipelines, más
los lanzadores y perfiles de ajustes para jugar con Wine en Arch Linux con una NVIDIA RTX. La guía completa está en
[`LEEME.md`](LEEME.md).

No incluye el juego, ni las partidas, ni las cachés de shaders, ni Wine (GE-Proton, el `wineserver` propio y el
prefijo con vkd3d-proton).

## Qué cambia respecto a LARP oficial

Base: LARP `release/linux-v1.2.4` (`467490690`). Encima van estos commits, del más antiguo al más nuevo. El código
está en la [rama `codigo`](../../tree/codigo).

| Commit | Autor | Cambio |
|---|---|---|
| `f51ff5c` | tarzan | `LARP_INPUT_SCRIPT_FROM_INPUT=1`: los tiempos del guion de entrada cuentan desde que acaba la espera de pipelines |
| `27ec7b2` | tarzan | `LARP_LAZY_PIPELINES=1`: crea cada pipeline la primera vez que se dibuja o despacha |
| `478befc` | tarzan | Con pipelines perezosas, las de cómputo se siguen creando todas en la espera del menú |
| `95ced01` | tarzan | `LARP_PRELOAD_LOAD_BLOBS=1`: crea directamente desde su blob las pipelines que solo tienen blob |
| `847c0e7` | shapeaep | **PR #3121**: marca la palabra empaquetada de teselas de cascada con un OR atómico |
| `586377f` | Bruno Magalhães | **PR #3121**: IR de sombras por teselas con guarda y seis rutas de la #432 |
| `cfb24d5` | shapeaep | **PR #3121**: empareja los diez escritores de teselas wave32 que faltaban, sin quitarles el respaldo |
| `244127d` | shapeaep | **PR #3121**: marca atómicamente los dos votos de cascada y la palabra de teselas |
| `f06f1be` | tarzan | La línea `WaveWide` de la #432 para `CS_RTConstantCostShadowsTileClassificationNormalCones` |

Los cuatro parches de pipelines solo se activan con su variable de entorno: por defecto no cambian nada. Los de la
PR #3121 arreglan las sombras y luces a cuadros en gráficas NVIDIA. `bin/larp-l124-p6/COMMIT` dice el commit exacto,
y `shader-replace/` está regenerado con él.

Para compilarla tú (desde `codigo`):

```
XWIN_ACCEPT_LICENSE=1 cargo xwin build --release -p larp --target x86_64-pc-windows-msvc
```

Los hashes de todos los binarios están en [`SHA256SUMS.txt`](SHA256SUMS.txt). `larp.exe` tiene el mismo hash que el del
repo de Windows.

## Qué va dónde

| Carpeta | Qué es | Dónde va |
|---|---|---|
| `bin/larp-l124-p6/` | La build que abre `gta6` | `~/proyectos/gta6-pc/bin/` |
| `lanzadores/gta6` | El atajo para jugar (`gta6 ayuda` lista los modos) | `~/.local/bin/` |
| `lanzadores/victory-larp.sh`, `precompilar-larp.sh` | El lanzador de LARP con Wine y la precompilación de shaders | `~/proyectos/gta6-pc/` |
| `perfiles/` | Ajustes del juego: `serie.ini` (el que se usa) y `ultra.ini` (NO vale: rejilla en el suelo y la gráfica llena) | `~/proyectos/gta6-pc/data-larp/perfiles/` |
| `dll/streamline/`, `dll/fidelityfx/` | DLSS (NVIDIA) y FSR (AMD) | `~/proyectos/gta6-pc/streamline/` y `fidelityfx/` |
| `LEEME.md` | La guía | `~/proyectos/gta6-pc/` |

## Jugar

```
gta6           # lo recomendado: Series X, 1440p, DLSS calidad + FG del driver, tope 60 y MangoHud
gta6 seriess   # ajustes de Series S (menos calidad, más fps)
gta6 rapido    # DLSS rendimiento: dibuja a 720p y sale a 1440p
gta6 1080      # salida a 1080p
gta6 ayuda     # todos los modos
```

Ciérralo con la X de la ventana para que se guarden las pipelines compiladas. Más detalles, medidas y soluciones en
[`LEEME.md`](LEEME.md).
