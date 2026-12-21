#!/usr/bin/env bash
# Instalador de la configuración de escritorio NieR:Automata (Noctalia + Umbriel).
#
#   ./install.sh            # modo dry-run: solo muestra lo que haría
#   ./install.sh --apply    # copia archivos y aplica los ajustes en caliente
#
# Copia la paleta, el plugin, el fondo y los shaders a sus sitios, y aplica los
# ajustes de Noctalia con `noctalia msg config-set`. NO toca la config de
# Umbriel: al final te recuerda la línea que debes añadir a [include].
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APPLY=0
for a in "$@"; do
  case "$a" in
    --apply) APPLY=1 ;;
    -h|--help) sed -n '2,11p' "$0"; exit 0 ;;
    *) echo "opción desconocida: $a (usa --apply o --help)" >&2; exit 2 ;;
  esac
done

say() { printf '%s\n' "$*"; }
run() {
  if [ "$APPLY" = 1 ]; then say "  \$ $*"; "$@"; else say "  [dry-run] $*"; fi
}
qrun() {
  if [ "$APPLY" = 1 ]; then "$@"; else say "  [dry-run] $*"; fi
}
# qrun con valores TOML: número/bool sin comillas, cadenas '"texto"', arrays '[ "a" ]'
nset() { qrun noctalia msg config-set "$1" "$2"; }

NOCTALIA=0; command -v noctalia >/dev/null 2>&1 && NOCTALIA=1
UMBRIEL=0;  command -v umbriel  >/dev/null 2>&1 && UMBRIEL=1
PICS="$(xdg-user-dir PICTURES 2>/dev/null || printf '%s' "$HOME/Imágenes")"

say "== NieR:Automata desktop · instalador =="
if [ "$APPLY" = 1 ]; then say "   APLICANDO cambios"; else say "   dry-run (usa --apply para aplicar)"; fi

# ── 1/6 · Fuentes ───────────────────────────────────────────────────────────
say ""
say "== 1/6 · Fuentes"
if command -v fc-list >/dev/null 2>&1 && fc-list | grep -qi 'FOT-Rodin Pro'; then
  say "  FOT-Rodin Pro ya está instalada"
else
  say "  faltan las fuentes del juego (no se redistribuyen). Ejecuta:"
  say "      python3 \"$HERE/fonts/fetch-fonts.py\" && fc-cache -f"
fi

# ── 2/6 · Paleta ────────────────────────────────────────────────────────────
say ""
say "== 2/6 · Paleta yorha"
run mkdir -p "$HOME/.config/noctalia/palettes"
run cp "$HERE/noctalia/palettes/yorha.json" "$HOME/.config/noctalia/palettes/yorha.json"

# ── 3/6 · Plugin nier-tabs ──────────────────────────────────────────────────
say ""
say "== 3/6 · Plugin nier-tabs"
PLUG="$HOME/.local/share/noctalia/plugins/nier-tabs"
run mkdir -p "$PLUG"
run cp -a "$HERE/noctalia/nier-tabs/." "$PLUG/"

# ── 4/6 · Ajustes de Noctalia ───────────────────────────────────────────────
say ""
say "== 4/6 · Ajustes de Noctalia (tema, barra y plugin)"
if [ "$NOCTALIA" = 0 ]; then
  say "  Noctalia no está en PATH: pega a mano el contenido de noctalia/nier.toml."
else
  # tema (paleta + modo claro)
  nset theme.source '"custom"'
  nset theme.custom_palette '"yorha"'
  nset theme.mode '"light"'
  # texto del shell con New Cezanne
  nset shell.font_family '"FOT-NewCezanne Pro M"'
  # una sola barra, la de arriba
  nset bar.order '[ "default", "topbar" ]'
  nset bar.default.enabled false
  nset bar.bottombar.enabled false
  nset bar.topbar.enabled true
  nset bar.topbar.position '"top"'
  # geometría del menú: sin radios, opaca, sin sombra ni blur
  nset bar.topbar.thickness 78
  nset bar.topbar.margin_ends 0
  nset bar.topbar.margin_edge 0
  nset bar.topbar.padding 0
  nset bar.topbar.background_opacity 1.0
  nset bar.topbar.color '"on_surface"'
  nset bar.topbar.radius 0.0
  nset bar.topbar.radius_top_left 0.0
  nset bar.topbar.radius_top_right 0.0
  nset bar.topbar.radius_bottom_left 0.0
  nset bar.topbar.radius_bottom_right 0.0
  nset bar.topbar.concave_edge_corners false
  nset bar.topbar.border '"outline_variant"'
  nset bar.topbar.border_width 0.0
  nset bar.topbar.shadow false
  nset bar.topbar.contact_shadow false
  nset bar.topbar.compositor_blur false
  nset bar.topbar.capsule false
  nset bar.topbar.capsule_radius 0.0
  nset bar.topbar.reserve_space true
  nset bar.topbar.auto_hide false
  nset bar.topbar.smart_auto_hide false
  nset bar.topbar.font_family '"FOT-Rodin Pro DB"'
  nset bar.topbar.font_weight 400
  nset bar.topbar.font_scale 1.0
  nset bar.topbar.widget_spacing 16
  nset bar.topbar.start '[]'
  nset bar.topbar.center '[ "nier_tabs" ]'
  nset bar.topbar.end '[]'
  # el widget
  nset widget.nier_tabs.type '"evergaster/nier-tabs:tabs"'
  nset widget.nier_tabs.show_ticks true
  qrun noctalia msg plugins enable evergaster/nier-tabs

  # grosor por monitor: la cenefa mide 4 px menos cada 1920/1536 de ancho lógico
  if [ "$UMBRIEL" = 1 ] && command -v python3 >/dev/null 2>&1; then
    OJ="$(umbriel outputs --json 2>/dev/null || true)"
    if [ -n "$OJ" ]; then
      while read -r mon thick; do
        [ -n "$mon" ] || continue
        nset "bar.topbar.monitor.$mon.thickness" "$thick"
      done < <(printf '%s' "$OJ" | python3 -c 'import json, math, sys
rnd = lambda x: math.floor(x + 0.5)
for o in json.load(sys.stdin):
    w = (o.get("logical_size") or {}).get("width")
    if not w:
        continue
    u = w / 1920.0
    ornament = max(2, rnd(5*u)) + max(1, rnd(2*u)) + max(2, rnd(7*u)) \
               + max(2, rnd(5*u)) + max(2, rnd(7*u))
    print(o["name"], 52 + ornament)')
    else
      say "  no se pudo preguntar a Umbriel por los monitores; ajusta [bar.topbar.monitor.<out>].thickness a mano"
    fi
  else
    say "  (sin Umbriel: si algún monitor va a escala ≠ 1, ajusta [bar.topbar.monitor.<out>].thickness a mano)"
  fi
fi

# ── 5/6 · Fondo ─────────────────────────────────────────────────────────────
say ""
say "== 5/6 · Fondo"
BG="$PICS/wallpapers/juegos/nier-automata/nier-automata-ui-1920x1080.png"
run mkdir -p "$(dirname "$BG")"
run cp "$HERE/wallpaper/nier-automata-ui-1920x1080.png" "$BG"
if [ "$NOCTALIA" = 1 ]; then
  run noctalia msg wallpaper-set "$BG"
else
  say "  aplícalo a mano:  noctalia msg wallpaper-set \"$BG\""
fi

# ── 6/6 · Umbriel ───────────────────────────────────────────────────────────
say ""
say "== 6/6 · Umbriel (transición de ventanas)"
UD="$HOME/.config/umbriel/src"
run mkdir -p "$UD/shaders/tri-shatter"
run cp "$HERE/umbriel/shaders/tri-shatter/open.glsl"  "$UD/shaders/tri-shatter/open.glsl"
run cp "$HERE/umbriel/shaders/tri-shatter/close.glsl" "$UD/shaders/tri-shatter/close.glsl"
run cp "$HERE/umbriel/nier-transition.toml" "$UD/nier-transition.toml"
if [ -f "$HOME/.config/umbriel/config.toml" ] && \
   grep -q 'src/nier-transition.toml' "$HOME/.config/umbriel/config.toml"; then
  say "  [include] ya menciona src/nier-transition.toml"
else
  say "  >>> AÑADE \"src/nier-transition.toml\" al final de files = [...] en"
  say "      ~/.config/umbriel/config.toml (si no, los presets no se cargan)."
fi
if [ "$UMBRIEL" = 1 ] && [ "$APPLY" = 1 ]; then
  run umbriel config validate
  run umbriel msg config-reload
fi

say ""
say "Listo. Si cambiaste fuentes o el include de Umbriel, cierra sesión o recarga el compositor."
