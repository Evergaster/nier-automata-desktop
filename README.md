# NieR:Automata · escritorio para Noctalia + Umbriel

![Escritorio NieR:Automata: barra de pestañas con cenefa y fondo de menú YoRHa](previews/desktop.png)

Configuración de escritorio que imita la interfaz del **menú de NieR:Automata** sobre
[Noctalia](https://docs.noctalia.dev) (barra + plugins) y el compositor
[Umbriel](https://github.com/noctalia-dev/umbriel) (animaciones GLSL):

- **Paleta «YoRHa»**: papel `#D6D0B4` / tinta `#403D33`, salmón y olivo como únicos acentos,
  en modo claro (y un modo oscuro a juego).
- **Barra superior** que es la tira de pestañas del juego: iconos en cuadrado, etiquetas en
  mayúsculas, pestaña activa invertida que baja hasta la regla, y la **cenefa** bajo la línea
  (bloques colgando + tríos de puntos redondos).
- **Tipografías originales del juego**: FOT-Rodin Pro (títulos y menú) y FOT-NewCezanne Pro
  (texto general).
- **Fondo de menú YoRHa** recoloreado al `surface` exacto para que la barra se funda con él.
- **Transición de apertura/cierre de ventanas**: retícula de líneas blancas → triángulos que
  se encienden con la ventana en orden aleatorio → la retícula se apaga, como en el menú
  del juego.

Probado en Fedora 45 x86_64 · Noctalia 5.8.0 (plugins Luau, API 54) · Umbriel 1.x ·
monitores 1920×1080 a escala 1.0 y 1.25.

## Previews

| | |
| --- | --- |
| ![Barra superior](previews/topbar.png) | ![Cenefa de la barra vs. cenefa del fondo](previews/cenefa-vs-fondo.png) |
| La barra (pestañas + regla + cenefa) | Arriba: la cenefa de la barra. Abajo: la del fondo. Mismo ritmo: paso 77 px, bloques 10×5, tríos de puntos de 7 px |
| ![Transición de ventana](previews/transicion-ventana.jpg) | |
| La transición del shader (p = 0.07 → 1.00) con la ventana = menú y el fondo = juego | |

## Qué incluye

| Pieza | Archivo | Qué hace |
| --- | --- | --- |
| Paleta | `noctalia/palettes/yorha.json` | 15 roles + terminal, modos claro y oscuro. Muestreada de capturas reales del juego. |
| Plugin de barra | `noctalia/nier-tabs/` | `evergaster/nier-tabs`: la tira de pestañas completa (APPS · espacios de trabajo · ventana · medios · avisos · reloj). |
| Ajustes de Noctalia | `noctalia/nier.toml` | Bloque listo para pegar (tema, barra `topbar`, plugin, fuente). |
| Descarga de fuentes | `fonts/fetch-fonts.py` | Baja los OTF de Fontworks desde archive.org por rangos HTTP (solo ~25 MB). |
| Fondo | `wallpaper/nier-automata-ui-1920x1080.png` | Fondo del menú YoRHa con la tinta ajustada a la paleta. |
| Shader de ventanas | `umbriel/shaders/tri-shatter/{open,close}.glsl` | Transición de ventana GLSL (apertura y cierre). |
| Ajustes de Umbriel | `umbriel/nier-transition.toml` | Presets `nier-open`/`nier-close` y `animation.windows_in/out`. |
| Instalador | `install.sh` | Aplica todo (por defecto solo enseña lo que haría). |

## Requisitos

- **Noctalia** ≥ 5.8 con plugins Luau (para la paleta y la barra).
- **Umbriel** (u otro compositor con efectos GLSL de Umbriel) para la transición de
  ventanas — opcional si solo quieres la barra.
- **Python 3** (descargar las fuentes y calcular el grosor por monitor).
- **`fc-list` / fontconfig** para comprobar las fuentes.

> Las fuentes FOT-Rodin Pro y FOT-NewCezanne Pro son comerciales de Fontworks y **no se
> incluyen**; `fonts/fetch-fonts.py` las descarga de un archivo público.

## Instalación rápida

```sh
git clone https://github.com/Evergaster/nier-automata-desktop.git
cd nier-automata-desktop
./install.sh            # dry-run: muestra todo lo que haría
./install.sh --apply    # copia archivos y aplica los ajustes de Noctalia en caliente
```

El instalador deja tu configuración de Umbriel sin tocar: al final te recuerda añadir
`"src/nier-transition.toml"` al **final** de `files = [...]` en `[include]` de
`~/.config/umbriel/config.toml` (si no, los presets no se cargan) y recargar.

## Instalación paso a paso

### 1 · Fuentes

```sh
python3 fonts/fetch-fonts.py      # → ~/.local/share/fonts/nier-fontworks/*.otf
fc-cache -f
fc-list | grep -i -E 'Rodin|Cezanne'
```

Se usan dos familias (la ficha de gamefontlibrary las asigna así al juego):

| Uso | Fuente | Dónde |
| --- | --- | --- |
| Títulos y menú | **FOT-Rodin Pro DB** | `bar.topbar.font_family` y etiquetas del plugin |
| Texto de cuerpo | **FOT-NewCezanne Pro M** | `shell.font_family` |

### 2 · Paleta

```sh
mkdir -p ~/.config/noctalia/palettes
cp noctalia/palettes/yorha.json ~/.config/noctalia/palettes/
noctalia msg color-scheme-set custom yorha
noctalia msg theme-mode-set light
```

(o equivalentemente `theme.source = "custom"`, `theme.custom_palette = "yorha"`,
`theme.mode = "light"`, que es lo que fija `install.sh`).

### 3 · Plugin de la barra

```sh
mkdir -p ~/.local/share/noctalia/plugins/nier-tabs
cp -a noctalia/nier-tabs/. ~/.local/share/noctalia/plugins/nier-tabs/
noctalia msg plugins enable evergaster/nier-tabs
```

### 4 · Configuración de Noctalia

O pega el contenido de [`noctalia/nier.toml`](noctalia/nier.toml) al final de
`~/.config/noctalia/config.toml`, o aplica las claves equivalentes:

```sh
noctalia msg config-set bar.order '[ "default", "topbar" ]'
noctalia msg config-set bar.default.enabled false
noctalia msg config-set bar.bottombar.enabled false
noctalia msg config-set bar.topbar.thickness 78
noctalia msg config-set bar.topbar.margin_ends 0
noctalia msg config-set bar.topbar.padding 0
noctalia msg config-set bar.topbar.background_opacity 1.0
noctalia msg config-set bar.topbar.radius 0.0
noctalia msg config-set bar.topbar.border '"outline_variant"'
noctalia msg config-set bar.topbar.border_width 0.0
noctalia msg config-set bar.topbar.shadow false
noctalia msg config-set bar.topbar.compositor_blur false
noctalia msg config-set bar.topbar.font_family '"FOT-Rodin Pro DB"'
noctalia msg config-set bar.topbar.center '[ "nier_tabs" ]'
noctalia msg config-set bar.topbar.start '[]'
noctalia msg config-set bar.topbar.end '[]'
noctalia msg config-set widget.nier_tabs.type '"evergaster/nier-tabs:tabs"'
noctalia msg config-set widget.nier_tabs.show_ticks true
# monitor a escala ≠ 1: la cenefa mide distinto → grosor propio (ver «Cómo está hecho»)
noctalia msg config-set bar.topbar.monitor.eDP-1.thickness 74
```

La lista completa de claves está en `noctalia/nier.toml` y la aplica `install.sh`.

### 5 · Fondo

```sh
mkdir -p ~/Imágenes/wallpapers/juegos/nier-automata
cp wallpaper/nier-automata-ui-1920x1080.png ~/Imágenes/wallpapers/juegos/nier-automata/
noctalia msg wallpaper-set ~/Imágenes/wallpapers/juegos/nier-automata/nier-automata-ui-1920x1080.png
```

### 6 · Umbriel: transición de ventanas

```sh
mkdir -p ~/.config/umbriel/src/shaders/tri-shatter
cp umbriel/shaders/tri-shatter/*.glsl ~/.config/umbriel/src/shaders/tri-shatter/
cp umbriel/nier-transition.toml ~/.config/umbriel/src/nier-transition.toml
```

Añade `"src/nier-transition.toml"` **al final** de `files = [...]` en `[include]` de
`~/.config/umbriel/config.toml` (el último incluido es quien fija los escalares de
`animation.windows_in/out`) y aplica:

```sh
umbriel config validate
umbriel msg config-reload
umbriel effects | grep nier          # nier-open y nier-close → compiled
```

## Cómo está hecho

### Paleta

`noctalia/palettes/yorha.json` (v2) — modo **claro** (el de los menús del juego):

| Rol | Hex | Rol | Hex |
| --- | --- | --- | --- |
| `surface` (papel) | `#D6D0B4` | `primary` (tinta) | `#34322B` |
| `on_surface` | `#403D33` | `on_primary` | `#EDE8CC` |
| `surface_container` | `#CBC5A8` | `secondary` (salmón) | `#C4634C` |
| `on_surface_variant` | `#4B4635` | `tertiary` (olivo) | `#58634A` |
| `outline_variant` | `#8F8A72` | `error` | `#A8432C` |
| `hover` | `#E6E0C0` | `on_hover` | `#34322A` |

El modo **oscuro** es el negativo (fondo `#14110C`, tinta `#D6D0B4`, mismos acentos).
Noctalia deriva los contenedores y etiquetas que falten.

### La barra: pestañas + cenefa

Todo lo dibuja el plugin `nier-tabs` (Luau, API 54) dentro de una barra Noctalia sin radios,
opaca y del color del papel. Ocupa el ancho completo (`start = []`, `center = ["nier_tabs"]`,
`end = []`, `margin_ends = 0`, `padding = 0`). Medidas en píxeles lógicos:

- **Pestañas** (7 en total: APPS · espacios · ventana enfocada · medios · avisos · reloj):
  inactiva 30 de alto, **activa 46** (+16, como la del juego que es ~1,5× más alta) y baja
  hasta tocar la regla; 4 px de aire sobre ellas; texto 17 px, icono en cuadrado de
  0,39×alto; gap 0,18×ancho; `paddingH` 0,07×ancho.
- **Regla** de 2 px (`on_surface/0.8`).
- **Cenefa**, calcada de la del fondo: bloques de 10×5 px cada 77 que cuelgan de la regla y,
  a medio paso, **tríos de puntos redondos** de 7 px (dos arriba separados 16 y uno centrado
  debajo). Los bloques van rectos (`radius = 0`), los puntos con `radius = dotW/2`. Medidas
  proporcionales al ancho: `u = width/1920`, paso `77·u`, alturas `floor(n·u + 0.5)`.
- **Grosor de la barra** = 4 (aire) + 46 (activa) + 2 (regla) + cenefa. La cenefa mide 26
  lógicos con 1920 de ancho lógico (barra de 78) y 22 con 1536 (barra de 74), así que en
  monitores con escala ≠ 1 hace falta el override por conectores:
  `[bar.topbar.monitor.<conector>] thickness = 74`. `install.sh` lo calcula.
- Colores por rol con alfa: pestaña inactiva `on_surface/0.14`, activa `on_surface/0.74` con
  texto `on_primary`, icono en cuadrado invertido, etc.
- Cada pestaña es un botón: APPS lanza `apps_command` (por defecto `vicinae toggle`), los
  espacios llaman a `workspace-switch`, medios/avisos/reloj abren el centro de control de
  Noctalia. Ajustes del widget: `margin_ends`, `tab_height`, `apps_command`, `show_ticks`.

### El fondo

`wallpaper/nier-automata-ui-1920x1080.png` es una **recreación de la comunidad** del fondo
de los menús de NieR:Automata (papel con diagonales, arcos dobles, reglas con puntos arriba
y abajo, emblema YoRHa abajo a la derecha), recoloreada (+1, −1, −8) para que su papel sea
exactamente el `surface` `#D6D0B4`: el borde de la barra y el fondo dan el mismo píxel y no
hay costura. La cenefa superior del fondo queda tapada por la barra (que dibuja la suya).
Procedencia y créditos en [Créditos](#créditos-y-licencias).

### La transición de ventanas

Shader `animation` de Umbriel (`vec4 animation(vec2 uv)`, RGBA premultiplicado) para
`[animation.windows_in]` y `[animation.windows_out]`:

1. **Retícula de líneas blancas** (±45°, 1,6 px lógicos, blanco al 60 %) que barre la
   pantalla desde arriba-izquierda (p 0 → 0,24). Primero solo diagonales, formando rombos.
2. **Horizontales** que parten cada rombo en dos triángulos rectángulos isósceles
   (entran en p 0,30 → 0,50).
3. **Llenado**: cada triángulo se enciende de golpe con el contenido de la ventana, en orden
   aleatorio entre p 0,50 y 0,97 (`pow(seed, 2.2)` sesga al inicio para que casi todo esté
   antes de 0,90). Al encenderse entra con una aberración cromática breve (~0,12 de p) que
   se asienta.
4. **La retícula se apaga** en p 0,74 → 0,90.
5. Geometría: rombos (cuadrícula girada 45°) con diagonal `D = 0,2037 × alto` (220 px a
   1080p) partidos por su horizontal; el cierre es la misma animación con `p` invertido
   (`direction < 0`). Todo en píxeles lógicos (`umbriel_size`), así no se deforma en
   ventanas de otra proporción.

Ajustes rápidos: `animation.windows_in.duration_ms` (500 aquí; el menú del juego tarda
~600), o las constantes del shader: `DIAMOND_FRAC`, `LINE_WIDTH`, `LINE_ALPHA`,
`FILL_START`, `FILL_END`.

## Personalización rápida

| Quieres… | Dónde |
| --- | --- |
| Ventanas que no cambien la barra ni la cenefa | `widget.nier_tabs.show_ticks = false` o `tab_height` |
| Otra app en la pestaña APPS | ajuste `apps_command` del widget (def. `vicinae toggle`) |
| Transición más lenta | `animation.windows_in.duration_ms = 600` |
| Retícula más/menos densa | `DIAMOND_FRAC` (más pequeño = más triángulos) |
| Otro papel | cambia `surface`/`on_surface` en la paleta y el delta de color del PNG |

## Créditos y licencias

- **Código** (plugin `nier-tabs`, shaders GLSL, paleta, scripts): MIT — ver [`LICENSE`](LICENSE).
- **Fuentes**: FOT-Rodin Pro y FOT-NewCezanne Pro © Fontworks Inc. (comerciales, no incluidas;
  `fonts/fetch-fonts.py` solo las descarga del archivo público de archive.org). Ficha de
  referencia: [gamefontlibrary.com/games/nier:automata](https://www.gamefontlibrary.com/games/nier%3A-automata).
- **Fondo**: recreación del fondo de menú de NieR:Automata publicada por la comunidad en
  r/nier («NieR Automata - UI Desktop Backgrounds», álbum Imgur `TOODo`), recoloreada aquí
  al color de la paleta. NieR:Automata y YoRHa son propiedad de PlatinumGames / Square Enix.
  Uso personal/fan; se incluye con atribución a su autor original.
- **Shaders**: la idea y las proporciones salen del propio juego (medidas sobre el video
  «Using an item» de interfaceingame.com); implementación propia para Umbriel.

## Notas

- La cenefa superior del fondo y la de la barra están alineadas en ritmo (paso 77 px) pero
  no en fase: en el juego tampoco coinciden.
- Si cambias de monitor/ escala, vuelve a ejecutar `install.sh --apply` (o ajusta
  `[bar.topbar.monitor.<conector>].thickness` a mano) para que la cenefa no se recorte.
- El plugin `nier-tabs` vive también en [Evergaster/personal_plugins](https://github.com/Evergaster/personal_plugins);
  aquí va una copia para que este repo sea autosuficiente.
