<div align="center">

<img src=".github/assets/banner.svg" alt="Build de LARP modificada para Arch Linux, Wine y NVIDIA RTX" width="100%">

<br>

[![LARP 1.2.4](https://img.shields.io/badge/LARP-1.2.4-ff4f8b?style=for-the-badge)](#-qué-cambia-respecto-a-larp-oficial)
[![Arreglo de sombras](https://img.shields.io/badge/sombras-PR%20%233121-ffb347?style=for-the-badge)](#-qué-cambia-respecto-a-larp-oficial)
![Arch Linux](https://img.shields.io/badge/Arch%20Linux-1793D1?style=for-the-badge&logo=archlinux&logoColor=white)
![Wine](https://img.shields.io/badge/Wine-GE--Proton%2011-800000?style=for-the-badge&logo=wine&logoColor=white)
![Probado en RTX 4080](https://img.shields.io/badge/probado-RTX%204080-76B900?style=for-the-badge&logo=nvidia&logoColor=white)

**LARP 1.2.4 con el arreglo de las sombras a cuadros en NVIDIA, más el lanzador de Wine, los ajustes y el vigilante de VRAM para jugar en Arch Linux.**

[English](README.md) · **Español** · [Versión de Windows →](https://github.com/Tarzan-1740/build_larp_modificada_win11)

[Novedades](#-qué-trae) · [Resultados](#-resultados) · [Instalar](#-instalar) · [Uso](#-uso) · [Cambios](#-qué-cambia-respecto-a-larp-oficial) · [Comprobar](#-compruébalo-tú) · [Dudas](#-dudas-frecuentes) · [Créditos](#-créditos)

</div>

> [!NOTE]
> Es una configuración personal. Los lanzadores esperan todo en `~/proyectos/gta6-pc/` y un prefijo de Wine que no
> va incluido. El juego tampoco va incluido: necesitas tu propia copia.

## ✨ Qué trae

- 🧩 **Sombras a cuadros arregladas.** La PR #3121 y una línea de la #432 cambian cómo se traducen los shaders de
  sombras por teselas para las gráficas NVIDIA, y las zonas donde da el sol dejan de salir como un tablero de
  cuadros claros y oscuros.
- 🚀 **Casi el doble de fps** que el motor de antes (victory-nv), en el mismo sitio y con los mismos ajustes.
- 🎮 **Un lanzador de una palabra.** `gta6` abre lo recomendado; `gta6 <modo>` cambia el perfil de consola, la
  resolución, el tope de fps o la generación de fotogramas.
- 🧠 **Vigilante de VRAM.** Avisa a 15.000 MiB y cierra el juego a 15.800, antes de que la gráfica llena haga que
  el driver de NVIDIA se coma la RAM hasta reiniciar.
- 💾 **Perfiles de ajustes.** Lo que cambies en F10 se guarda en su perfil al cerrar.
- ⚡ **Precompilación de shaders.** Una pasada crea las ~88.700 pipelines que hace el juego, y luego cada una carga
  en unos 5 ms en vez de dar tirones jugando.
- 📝 **Registro de cada partida.** Cada sesión guarda su registro y otro de la VRAM segundo a segundo (los 20
  últimos).

<img src=".github/assets/shadow-fix.es.svg" alt="Antes: el suelo al sol sale a cuadros claros y oscuros. Después: sombras limpias." width="100%">

<sub>Ilustración. En NVIDIA, LARP 1.2.4 pintaba las zonas al sol como un tablero de teselas mal sombreadas. Con la
PR #3121 salen limpias.</sub>

## 📊 Resultados

<img src=".github/assets/fps.es.svg" alt="Fps reales en el mismo sitio: victory-nv unos 24, LARP unos 46" width="100%">

Medido con esta configuración (RTX 4080, fps reales sin generación de fotogramas):

| Ajustes | Fps reales | Dónde |
|---|---|---|
| ⭐ `gta6`: Series X · 1440p · DLSS calidad · tope 60 | 32–40 (13,1 GB de VRAM) | Interior, 08-12-2026 |
| `gta6 seriess`: Series S, misma salida | ~38 | El mismo sitio |
| Series S · 1080p · DLSS calidad · tope 60 | ~46 (~92 con la FG del driver) | Cárcel, 07-12-2026 |

## 📋 Requisitos

| | Probado con |
|---|---|
| **Distro** | Arch Linux (CachyOS) con Hyprland |
| **Gráfica** | NVIDIA RTX 4080, 16 GB |
| **Wine** | GE-Proton11-14, un prefijo con vkd3d-proton y dxvk-nvapi (lo necesita DLSS) |
| **Herramientas** | `nvidia-smi`, MangoHud, `python3`; `hyprctl` y `notify-send` para el vigilante de VRAM |
| **Disco** | Hasta ~14 GB para la caché de shaders del driver, más la caché de pipelines de LARP |

## 📥 Instalar

```sh
git clone https://github.com/Tarzan-1740/build_larp_modificada_arch && cd build_larp_modificada_arch
P=~/proyectos/gta6-pc
mkdir -p "$P/bin" "$P/data-larp/perfiles" "$P/streamline" "$P/fidelityfx" ~/.local/bin
cp -r bin/larp-l124-p6 "$P/bin/"
cp lanzadores/victory-larp.sh lanzadores/precompilar-larp.sh LEEME.md "$P/"
install -m 755 lanzadores/gta6 ~/.local/bin/gta6
cp --update=none perfiles/*.ini "$P/data-larp/perfiles/"   # no pisa lo que cambiaste con F10
cp dll/streamline/* "$P/streamline/"
cp dll/fidelityfx/* "$P/fidelityfx/"
```

Luego abre `~/proyectos/gta6-pc/victory-larp.sh` y revisa tres cosas:

- `GAME=`: la ruta de Wine (`Z:\…`) a la carpeta con `game_scarlett_master.exe`.
- `WINE=` y `WINEPREFIX=`: tu GE-Proton y tu prefijo (por defecto, `prefix14/pfx` dentro del proyecto).
- `VKD3D_FILTER_DEVICE_NAME`: pon el nombre de tu gráfica si no es una RTX 4080.

<details>
<summary><b>Qué va dónde</b></summary>

<br>

```
build_larp_modificada_arch/
├── bin/larp-l124-p6/          → ~/proyectos/gta6-pc/bin/
│   ├── larp.exe, larp.pdb     la capa de compatibilidad y sus símbolos (compilados de codigo)
│   ├── d3dcompiler_47.dll
│   ├── shader-replace/        los shaders de reemplazo (generados desde codigo)
│   └── COMMIT                 el commit exacto del código
├── lanzadores/
│   ├── gta6                   → ~/.local/bin/
│   ├── victory-larp.sh        → ~/proyectos/gta6-pc/   LARP con Wine
│   └── precompilar-larp.sh    → ~/proyectos/gta6-pc/   precompilación de shaders
├── perfiles/                  → ~/proyectos/gta6-pc/data-larp/perfiles/
│   ├── serie.ini              el perfil que usan todos los modos
│   └── ultra.ini              NO vale: rejilla de puntos en el suelo y la gráfica llena
├── dll/streamline/            → ~/proyectos/gta6-pc/streamline/   DLSS de NVIDIA
├── dll/fidelityfx/            → ~/proyectos/gta6-pc/fidelityfx/   FSR de AMD
├── LEEME.md                   → ~/proyectos/gta6-pc/   la guía completa
└── SHA256SUMS.txt             hashes de todos los binarios
```

No incluye el juego, ni las partidas, ni las cachés de shaders, ni Wine (GE-Proton, el `wineserver` propio y el
prefijo), ni `victory-nv.sh`, que es el que usa `gta6 nv`.

</details>

## 🎮 Uso

| Comando | Qué hace |
|---|---|
| ⭐ `gta6` | Series X, 1440p, DLSS calidad + generación de fotogramas del driver, tope 60 y MangoHud |
| `gta6 seriex` | Lo mismo que `gta6` |
| `gta6 seriess` | Ajustes de Series S: menos calidad, más fps |
| `gta6 rapido` | DLSS rendimiento: dibuja a 720p y saca 1440p |
| `gta6 1080` | Salida a 1080p |
| `gta6 40` | Tope a 40: menos fps pero más regular |
| `gta6 30` | El tope de serie del juego: 30 fijos (60 en pantalla con generación de fotogramas) |
| `gta6 sinfg` | Sin generación de fotogramas: sin imágenes deformadas al girar |
| `gta6 nv` | El motor de antes, victory-nv (no va incluido) |
| `gta6 ayuda` | Lista todos los modos |

Cualquier variable del lanzador se puede poner delante del comando:

| Variable | Efecto |
|---|---|
| `VERSION=larp-l124-p3` | LARP 1.2.4 sin el arreglo de las sombras (misma caché) |
| `LARP_RESOLUTION=3840x2160` | Otra resolución de salida |
| `LARP_FRAME_RATE=40` | Otro tope de fps |
| `LARP_PIPELINE_WAIT_MS=8` | Menos tirones al llegar a sitios nuevos |
| `TOPE_STREAMING=0` | El tope de streaming de texturas del juego en vez de 4.000 MB |
| `VRAM_CIERRE=0` | El vigilante solo avisa, no cierra el juego |
| `LARP_MANGOHUD=0` | Sin MangoHud (en el juego, <kbd>Shift izq.</kbd> + <kbd>F1</kbd> lo oculta) |

En el juego: <kbd>F10</kbd> ajustes de LARP, <kbd>F9</kbd> panel de rendimiento. Ciérralo con la X de la ventana:
las pipelines compiladas se escriben en segundo plano y se pierden si se mata el juego.

### ⚡ Precompilar los shaders

Hazlo después de actualizar el driver de NVIDIA o de cambiar de build, y no juegues mientras tanto (tras un driver
nuevo tarda unas 2 horas):

```sh
PRIORIDAD=-11 ~/proyectos/gta6-pc/precompilar-larp.sh
```

`PRIORIDAD=-11` la pone por delante de Discord y demás programas, pero por detrás del escritorio, así que el PC
sigue respondiendo.

## 🔍 Qué cambia respecto a LARP oficial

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
| `f06f1be` | tarzan (línea de BenjaminEmag) | La línea `WaveWide` de la #432 para `CS_RTConstantCostShadowsTileClassificationNormalCones` |

Los cuatro parches de pipelines solo se activan con su variable de entorno: por defecto no cambian nada
(`victory-larp.sh` activa `LARP_LAZY_PIPELINES`). `bin/larp-l124-p6/COMMIT` dice el commit exacto, y
`shader-replace/` está regenerado con él. Historial de builds: [`CHANGELOG.md`](CHANGELOG.md).

## 🔐 Compruébalo tú

Desde la carpeta del repo:

```sh
sha256sum -c SHA256SUMS.txt
```

`larp.exe` tiene el mismo hash que el del repo de Windows. Para compilarlo tú desde `codigo`:

```sh
XWIN_ACCEPT_LICENSE=1 cargo xwin build --release -p larp --target x86_64-pc-windows-msvc
```

## ❓ Dudas frecuentes

<details>
<summary><b>Se queda en el menú y no me deja pulsar nada</b></summary>

<br>

Está compilando. Pasa con una build nueva o después de actualizar el driver. Espera; luego tarda unos 10–15 s.
Si haces la precompilación una vez, no pasa.

</details>

<details>
<summary><b>El primer minuto va a 1–2 fps</b></summary>

<br>

La caché de shaders del driver está vacía, cosa que pasa tras un cuelgue o después de llenarse la gráfica. Se
rellena sola y la siguiente partida va bien. Cada lanzador guarda su propia caché (`glcache/larp`) porque la que
trae el driver por defecto se vacía ella sola al pasar de ~1 GiB.

</details>

<details>
<summary><b>El juego se ha cerrado solo</b></summary>

<br>

Mira `logs/gta6-<fecha>.vram`: si lo cerró el vigilante, la última línea dice que la gráfica estaba llena. Si no,
`logs/gta6-<fecha>.log` dice qué estaba haciendo la gráfica cuando se paró.

</details>

<details>
<summary><b>¿Puedo tener Blender abierto mientras juego?</b></summary>

<br>

No. Un render de Blender y el juego a la vez llenaron la VRAM, corrompieron el driver de NVIDIA y colgaron el PC
entero. `precompilar-larp.sh` ni siquiera arranca con Blender abierto.

</details>

<details>
<summary><b>¿Uso el perfil ultra?</b></summary>

<br>

No. `PERFIL=ultra gta6` sacó una rejilla de puntos en el suelo, iba a 23–27 fps y llenó la gráfica. Las sombras RT
en ultra colgaban el juego al cargar, así que hasta el perfil ultra las deja de serie.

</details>

## 🙏 Créditos

- **LarpCity y quienes contribuyen a LARP**, por la capa de compatibilidad.
- **shapeaep** y **Bruno Magalhães**, por la PR #3121, el arreglo de las sombras por teselas.
- **BenjaminEmag**, por la línea `WaveWide` de la #432.
- **Tarzan-1740**, por los parches de pipelines, los lanzadores y los ajustes.
- **GloriousEggroll** (GE-Proton) y los proyectos **vkd3d-proton**, **dxvk-nvapi** y **MangoHud**.
- **NVIDIA** (DLSS, Streamline) y **AMD** (FidelityFX), por los componentes redistribuibles, que mantienen sus
  propias licencias (mira `dll/streamline/license.txt`).

## ⚖️ Aviso

Sin relación con Rockstar Games, Take-Two Interactive, NVIDIA ni AMD, ni respaldado por ellos. No incluye ningún
fichero del juego.
