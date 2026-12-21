# Fuentes de NieR:Automata (gamefontlibrary) y dónde quedaron

Fuente de la ficha: https://www.gamefontlibrary.com/games/nier%3A-automata
(las capturas de la ficha traen el reparto real: **RODIN PRO → UI TITLES AND MENU**,
**NEW CEZANNE → BODY TEXT**, **BENGUIAT BOOK → LOGO**).

## Descargadas

El enlace «Get the Font» de la ficha apunta a `archive.org/download/Fontworks/Fonts/`,
que hoy da 404 (`is_dark`). Las fuentes son las de Fontworks, así que se sacaron del
elemento `archive.org/download/fontworks-fonts-collection` (zip de 2 GB) por rangos
HTTP, solo los OTF necesarios:

- **FOT-Rodin Pro** — L, M, B, DB, EB → `~/.local/share/fonts/nier-fontworks/FOT-RodinPro-*.otf`
  (familias `FOT-Rodin Pro`, alias `FOT-Rodin Pro B`…; pesos fontconfig: B=200, DB=180, EB=205)
- **FOT-NewCezanne Pro** — M, B, EB → `~/.local/share/fonts/nier-fontworks/FOT-NewCezannePro-*.otf`

**No descargada:** *ITC Benguiat Book* (solo el logotipo) — es commercial de MyFonts y no
está en el archivo de Fontworks; no se aplica a nada de la interfaz.

## Dónde se aplicaron

| Uso | Fuente | Dónde |
| --- | --- | --- |
| Pestañas del menú (barra superior, título/menú) | `FOT-Rodin Pro DB` | `bar.topbar.font_family` + etiquetas del plugin `evergaster/nier-tabs` (sin tracking artificial: el espaciado del juego es de la propia Rodin) |
| Texto general del shell (body text) | `FOT-NewCezanne Pro M` | `shell.font_family` (paneles, ajustes, notificaciones…) |
| Reloj grande de bloqueo (título) | `FOT-Rodin Pro DB` | `lockscreen_widgets.widget.lockscreen-widget-0000000000000001.settings.font_family` |
| Fecha del bloqueo (cuerpo) | `FOT-NewCezanne Pro M` | `lockscreen_widgets.widget.lockscreen-widget-0000000000000002.settings.font_family` |

Antes las dos de bloqueo y la barra estaban en `URW Gothic`. Verificado por captura:
la barra usa Rodin (se estrechó el texto y se quitó el espacio entre letras que se
metía a mano con URW Gothic).
