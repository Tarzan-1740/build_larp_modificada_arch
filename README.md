# Build de LARP modificada (Linux)

Copia privada de mi build de GTA VI para PC (Linux + NVIDIA). **No compartir.**

| Carpeta | Qué es | Dónde va |
|---|---|---|
| `bin/larp-l124-p6/` | La build que abre `gta6`: LARP 1.2.4 (rama de Linux) + el arreglo de las sombras a cuadros (PR #3121 de larpcity/larp) + nuestros parches. `COMMIT` dice de qué commit sale | `~/proyectos/gta6-pc/bin/` |
| `lanzadores/gta6` | El atajo para jugar (`gta6 ayuda` lista los modos) | `~/.local/bin/` |
| `lanzadores/victory-larp.sh`, `precompilar-larp.sh` | El lanzador de LARP bajo Wine y la precompilación de shaders | `~/proyectos/gta6-pc/` |
| `perfiles/` | Ajustes del juego: `serie.ini` (el que se usa) y `ultra.ini` (NO vale: rejilla en el suelo y la gráfica llena) | `~/proyectos/gta6-pc/data-larp/perfiles/` |
| `dll/streamline/`, `dll/fidelityfx/` | DLSS y FSR | `~/proyectos/gta6-pc/streamline/` y `fidelityfx/` |
| `LEEME.md` | La guía | `~/proyectos/gta6-pc/` |

La rama **`codigo`** tiene el código fuente de la build (LARP `release/linux-v1.2.4` con nuestros commits encima;
el último, `f06f1bec5`). Se compila con
`XWIN_ACCEPT_LICENSE=1 cargo xwin build --release -p larp --target x86_64-pc-windows-msvc`.

No incluye el juego, ni las partidas, ni las cachés de shaders, ni Wine (GE-Proton, el `wineserver` propio y el
prefijo con vkd3d-proton).
