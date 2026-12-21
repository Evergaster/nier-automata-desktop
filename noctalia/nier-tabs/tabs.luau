--!nonstrict
-- tabs.luau — la tira de pestañas del menú de NieR:Automata como widget de barra.
--
-- Una sola tira que ocupa el ancho de la salida: pestañas rectangulares con el
-- icono en un cuadrado y la etiqueta en mayúsculas; la pestaña activa (el
-- espacio de trabajo en foco) va invertida en carbón y baja hasta tocar la
-- regla; debajo, la regla de 1 px y las marcas. Los datos salen del flujo de
-- eventos del compositor (Umbriel), de noctalia.mediaPlayer() y de formatTime.

local text = require("./lib/text.luau")

-- Ajustes de la entrada.
local marginEnds = tonumber(noctalia.getConfig("margin_ends")) or 64
local tabHeight = tonumber(noctalia.getConfig("tab_height")) or 30
local appsCommand = tostring(noctalia.getConfig("apps_command") or "vicinae toggle")
local showTicks = noctalia.getConfig("show_ticks") ~= false

local TOP_PAD_RATIO = 0.14
local ICON_RATIO = 0.39
local GAP_RATIO = 0.18
-- La pestaña activa es más alta y baja hasta tocar la regla: en el juego la
-- inactiva mide 47 px y la activa 72 (72/47 ≈ 1,5): 16 px más sobre 30.
local ACTIVE_EXTRA = 16
-- Aire entre el borde de la pantalla y las pestañas (el juego deja más, aquí cabe poco).
local TOP_GAP = 4

local outName = barWidget.outputName()

-- Estado que llega del compositor.
local workspaces = {}
local windows = {}
local windowsById = {}

local FONT_SIZE = 17
-- Ancho medio de un carácter de FOT-Rodin Pro DB en mayúsculas a FONT_SIZE.
local CHAR_PX = 11.9
local ICON_GAP = 8
-- Proporciones medidas de las pestañas del juego (pestaña 216x72, icono 28,
-- texto a 10 px del borde superior).

local function indexWindows()
  windowsById = {}
  for _, w in ipairs(windows) do
    if w.id ~= nil then
      windowsById[w.id] = w
    end
  end
end

local function outputWorkspaces()
  local list = {}
  for _, ws in ipairs(workspaces) do
    if ws.output == outName then
      table.insert(list, ws)
    end
  end
  table.sort(list, function(a, b)
    return (tonumber(a.index) or 0) < (tonumber(b.index) or 0)
  end)
  return list
end

local function focusedWindowTitle(wsList)
  local active = nil
  for _, ws in ipairs(wsList) do
    if ws.active == true then
      active = ws
      break
    end
  end
  if active ~= nil and active.focused_window ~= nil and active.focused_window ~= "" then
    local w = windowsById[active.focused_window]
    if w ~= nil and w.title ~= nil and w.title ~= "" then
      return tostring(w.title)
    end
  end
  for _, w in ipairs(windows) do
    if w.output == outName and w.focused == true and w.title ~= nil and w.title ~= "" then
      return tostring(w.title)
    end
  end
  return nil
end

local function mediaTitle()
  local player = noctalia.mediaPlayer()
  if player == nil then
    return nil
  end
  local title = player.title
  if title == nil or title == "" then
    return nil
  end
  return tostring(title)
end

local function switchWorkspace(index)
  if index == nil or outName == nil then
    return
  end
  noctalia.umbriel.action({ action = "workspace-switch", workspace = index, output = outName })
end

local function run(cmdOrArgv)
  if cmdOrArgv == nil or cmdOrArgv == "" then
    return
  end
  noctalia.runAsync(cmdOrArgv)
end

-- Tabla de pestañas: { key, glyph, label, active?, onClick?, tooltip? }.
local function buildTabs()
  local tabs = {}
  local wsList = outputWorkspaces()

  table.insert(tabs, {
    key = "apps",
    glyph = "apps",
    label = noctalia.tr("tab.apps"),
    tooltip = noctalia.tr("tip.apps"),
    onClick = function()
      run(appsCommand)
    end,
  })

  for _, ws in ipairs(wsList) do
    local index = tonumber(ws.index) or 0
    local name = tostring(ws.name ~= nil and ws.name ~= "" and ws.name or index)
    table.insert(tabs, {
      key = "ws-" .. tostring(ws.id or index),
      glyph = "circle-filled",
      label = name,
      active = ws.active == true,
      tooltip = noctalia.tr("tip.workspace", { name = name }),
      onClick = function()
        switchWorkspace(index)
      end,
    })
  end

  local title = focusedWindowTitle(wsList)
  table.insert(tabs, {
    key = "window",
    glyph = "app-window",
    label = title ~= nil and string.upper(title) or noctalia.tr("tab.window"),
    tooltip = title ~= nil and title or noctalia.tr("tip.window"),
  })

  local track = mediaTitle()
  table.insert(tabs, {
    key = "media",
    glyph = "music",
    label = track ~= nil and string.upper(track) or noctalia.tr("tab.media"),
    tooltip = track ~= nil and track or noctalia.tr("tip.media"),
    onClick = function()
      run({ "noctalia", "msg", "panel-toggle", "control-center", "media" })
    end,
  })

  table.insert(tabs, {
    key = "notices",
    glyph = "bell",
    label = noctalia.tr("tab.notices"),
    tooltip = noctalia.tr("tip.notices"),
    onClick = function()
      run({ "noctalia", "msg", "panel-toggle", "control-center", "notifications" })
    end,
  })

  table.insert(tabs, {
    key = "clock",
    glyph = "clock",
    label = noctalia.formatTime("{:%H:%M}"),
    tooltip = noctalia.formatTime("{:%A %-d %B}"),
    onClick = function()
      run({ "noctalia", "msg", "panel-toggle", "control-center", "calendar" })
    end,
  })

  return tabs
end

local function outputWidth()
  local width = 1920
  local outs = noctalia.outputs()
  if outs ~= nil then
    for _, o in ipairs(outs) do
      if o.name == outName and o.width ~= nil then
        width = tonumber(o.width) or width
        break
      end
    end
  end
  return width
end

function render()
  if barWidget.isVertical() then
    barWidget.render(ui.label({ text = noctalia.tr("tab.apps") }))
    return
  end

  local width = outputWidth()
  local tabs = buildTabs()
  local n = #tabs
  local margin = math.clamp(math.floor(marginEnds), 0, math.floor(width / 4))
  local innerW = math.max(240, width - margin * 2)

  -- Reparto del juego: pestaña 216, hueco 38 (0.176 del ancho).
  local tabW = math.floor(innerW / (n + GAP_RATIO * (n - 1)))
  local gap = math.max(6, math.floor(tabW * GAP_RATIO + 0.5))
  tabW = math.max(48, math.floor((innerW - gap * (n - 1)) / n))

  local activeH = tabHeight + ACTIVE_EXTRA
  local padH = math.max(6, math.floor(tabW * 0.07))
  local topPad = math.max(2, math.floor(activeH * TOP_PAD_RATIO))
  local iconSize = math.clamp(math.floor(activeH * ICON_RATIO + 0.5), 12, 28)
  local iconGlyph = math.clamp(iconSize - 5, 8, 18)
  local labelPx = tabW - padH * 2 - iconSize - ICON_GAP
  local maxChars = math.max(2, math.floor(labelPx / CHAR_PX))

  local nodes = {}
  for i, t in ipairs(tabs) do
    local active = t.active == true
    local h = active and activeH or tabHeight
    local fill = active and "on_surface/0.74" or "on_surface/0.14"
    local fg = active and "on_primary" or "on_surface/0.9"
    local boxFill = active and "on_primary" or "on_surface/0.74"
    local boxFg = active and "on_surface" or "on_primary"

    nodes[i] = ui.row({
      key = "tab-" .. tostring(t.key),
      width = tabW,
      height = h,
      fill = fill,
      align = "start",
      paddingH = padH,
      paddingV = topPad,
      onClick = t.onClick,
      tooltip = t.tooltip,
    }, {
      ui.row({
        align = "center",
        gap = ICON_GAP,
      }, {
        ui.row({
          width = iconSize,
          height = iconSize,
          fill = boxFill,
          align = "center",
          justify = "center",
        }, {
          ui.glyph({ name = t.glyph, size = iconGlyph, color = boxFg }),
        }),
        ui.label({
          text = text.fit(text.sanitize(t.label), maxChars),
          fontSize = FONT_SIZE,
          color = fg,
          maxLines = 1,
        }),
      }),
    })
  end

  local rowH = activeH
  local tabsRow = ui.row({
    width = width,
    height = rowH,
    align = "start",
    justify = "start",
    gap = gap,
    paddingH = margin,
  }, nodes)

  local children = {
    ui.box({
      key = "top-gap",
      width = width,
      height = TOP_GAP,
    }),
    tabsRow,
    ui.box({
      key = "rule",
      width = width,
      height = 2,
      fill = "on_surface/0.8",
    }),
  }

  if showTicks then
    -- Cenefa bajo la regla, calcada de la del fondo/menú del juego: bloques
    -- colgando de la línea (10×5 px físicos cada 77) y, a medio paso, grupos de
    -- tres puntos de 7 px (dos arriba separados 16 y uno centrado debajo).
    -- Todo proporcional al ancho de la salida: el ritmo coincide con la cenefa
    -- inferior del fondo en ambos monitores.
    local u = width / 1920
    local sqW = math.max(3, math.floor(10 * u + 0.5))
    local sqH = math.max(2, math.floor(5 * u + 0.5))
    local dotW = math.max(2, math.floor(7 * u + 0.5))
    local gap1 = math.max(1, math.floor(2 * u + 0.5))
    local gap2 = math.max(2, math.floor(5 * u + 0.5))

    local function strip(key, rowH, boxW, fill, leftAt, corner)
      local kids, x, k = {}, 0, 0
      while true do
        local left = leftAt(k)
        if left == nil or left >= width then
          break
        end
        local l = math.max(x, math.floor(left + 0.5))
        if l > x then
          kids[#kids + 1] = ui.box({ key = key .. "-g" .. k, width = l - x, height = rowH })
        end
        local w = math.min(boxW, width - l)
        if w > 0 then
          kids[#kids + 1] = ui.box({ key = key .. "-b" .. k, width = w, height = rowH, fill = fill, radius = corner or 0 })
        end
        x = l + boxW
        k = k + 1
      end
      if x < width then
        kids[#kids + 1] = ui.box({ key = key .. "-end", width = width - x, height = rowH })
      end
      return ui.row({ key = key, width = width, height = rowH, align = "start", justify = "start", gap = 0 }, kids)
    end

    table.insert(children, strip("orn-sq", sqH, sqW, "on_surface/0.86", function(k)
      return (67 + 77 * k) * u
    end))
    table.insert(children, ui.box({ key = "orn-gap1", width = width, height = gap1 }))
    table.insert(children, strip("orn-dot-top", dotW, dotW, "on_surface/0.92", function(k)
      local j = math.floor(k / 2)
      return ((k % 2 == 0) and (99 + 77 * j) or (115 + 77 * j)) * u
    end, dotW / 2))
    table.insert(children, ui.box({ key = "orn-gap2", width = width, height = gap2 }))
    table.insert(children, strip("orn-dot-bottom", dotW, dotW, "on_surface/0.92", function(k)
      return (107 + 77 * k) * u
    end, dotW / 2))
  end

  barWidget.render(ui.column({
    key = "strip",
    width = width,
    gap = 0,
  }, children))
end

-- Primer render y luego cada segundo (reloj; el resto empuja eventos).
noctalia.setUpdateInterval(1000)
render()

noctalia.compositor.subscribe({ events = { "workspaces", "windows" } }, function(event, data)
  if event == "workspaces" then
    workspaces = data or {}
  elseif event == "windows" then
    windows = data or {}
    indexWindows()
  elseif event == "reset" then
    workspaces = {}
    windows = {}
    windowsById = {}
  else
    return
  end
  render()
end)

function update()
  render()
end