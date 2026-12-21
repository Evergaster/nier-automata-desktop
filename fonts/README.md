# Fuentes originales del juego

El menú de NieR:Automata usa dos tipografías de **Fontworks** (según la ficha de
[gamefontlibrary.com](https://www.gamefontlibrary.com/games/nier%3A-automata)):

| Uso en el juego | Fuente | Dónde se aplica aquí |
| --- | --- | --- |
| Títulos y menú | **FOT-Rodin Pro** (nosotros usamos el peso **DB**) | `bar.topbar.font_family` y las etiquetas del plugin `nier-tabs` |
| Texto de cuerpo | **FOT-NewCezanne Pro** (peso **M**) | `shell.font_family` (paneles, ajustes, notificaciones) |
| Logotipo | ITC Benguiat Book | no se usa (solo es el logo) |

**No se incluyen en el repositorio**: son fuentes comerciales de Fontworks. El script
las descarga del archivo público de archive.org, extrayendo solo los OTF necesarios del
zip de 2 GB con peticiones HTTP `Range` (unos 25 MB y ~1 minuto):

```sh
python3 fonts/fetch-fonts.py          # a ~/.local/share/fonts/nier-fontworks
fc-cache -f
fc-list | grep -i -E 'Rodin|Cezanne'  # comprobar que aparecen
```

Baja estos 8 OTF: `FOT-RodinPro-{L,M,B,DB,EB}.otf` y `FOT-NewCezannePro-{M,B,EB}.otf`.

Si prefieres hacerlo a mano, el zip está en
`https://archive.org/download/fontworks-fonts-collection/Fontworks%20Fonts%20Collection.zip`
y los OTF viven en `Fontworks Fonts Collection/` dentro del zip. El enlace «Get the Font»
de la ficha del juego (`archive.org/download/Fontworks/Fonts/`) da 404 desde hace tiempo,
por eso se usa la colección completa.

Detalles de la investigación (pesos, familias fontconfig, dónde se aplicaron):
[`fuentes-nier.md`](fuentes-nier.md).

> **Licencia:** FOT-Rodin Pro y FOT-NewCezanne Pro son propiedad de Fontworks Inc. y
> tienen licencia comercial. Descárgalas solo si tienes derecho a usarlas; este repo
> únicamente automatiza la descarga desde un archivo público.
