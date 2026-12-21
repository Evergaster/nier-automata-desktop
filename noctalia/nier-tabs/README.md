# NieR Tabs

Barra superior estilo menú de NieR:Automata: una tira de pestañas rectangulares con el icono en un cuadrado y la etiqueta en mayúsculas, la pestaña activa invertida (carbón, texto papel) que baja hasta tocar la regla, y la cenefa bajo la regla (bloques y tríos de puntos redondos, como el fondo del menú).

## Plugin

| ID | Entries |
| --- | --- |
| `evergaster/nier-tabs` | `tabs` (bar widget) |

## Uso

- **APPS** — abre las aplicaciones (comando configurable, `vicinae toggle` por defecto).
- **Espacios numerados** — uno por espacio del monitor; el activo es la pestaña invertida. Clic para cambiar (`noctalia.umbriel.action`).
- **VENTANA** — título de la ventana en foco del monitor (se recorta al ancho de la pestaña).
- **MEDIOS** — pista que suena; clic abre el panel de medios.
- **AVISOS** — clic abre las notificaciones del centro de control.
- **RELOJ** — hora; clic abre el calendario.

Los espacios y el título salen del flujo de eventos del compositor (`noctalia.compositor.subscribe`, Umbriel); los medios de `noctalia.mediaPlayer()`.

Para la estética del juego, en la barra: `font_family = "FOT-Rodin Pro DB"` (la UI del juego usa Rodin Pro; sin espacio entre letras), `background_opacity = 1.0`, `radius = 0`, sin sombra ni blur, `border_width = 0.0` y `padding = 0`; el widget ocupa el ancho de la salida (`start = []`, `center = ["<nombre de la entrada>"]`, `end = []`).

## Settings

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `margin_ends` | int | 96 | Margen lateral de la fila de pestañas en px lógicos |
| `tab_height` | int | 30 | Altura de las pestañas inactivas; la activa mide 16 px más y baja hasta la regla |
| `apps_command` | string | `vicinae toggle` | Comando al pulsar APPS |
| `show_ticks` | bool | true | Dibuja la cenefa bajo la regla (bloques + tríos de puntos redondos) |

## Notes

- Necesita `plugin_api = 54` por `noctalia.compositor.subscribe`.
