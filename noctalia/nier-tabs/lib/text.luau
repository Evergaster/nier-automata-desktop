--!nonstrict
-- text.luau — limpieza, recorte y espaciado de las etiquetas de las pestañas.

local utf8lib = rawget(_G, "utf8")

local M = {}

-- bytes UTF-8 de un code point, para cuando no hay librería utf8 (luajit en test)
local function encode(code)
  if utf8lib ~= nil then
    return utf8lib.char(code)
  end
  if code < 0x80 then
    return string.char(code)
  elseif code < 0x800 then
    return string.char(0xC0 + math.floor(code / 0x40), 0x80 + code % 0x40)
  elseif code < 0x10000 then
    return string.char(0xE0 + math.floor(code / 0x1000), 0x80 + math.floor(code / 0x40) % 0x40, 0x80 + code % 0x40)
  end
  return string.char(
    0xF0 + math.floor(code / 0x40000),
    0x80 + math.floor(code / 0x1000) % 0x40,
    0x80 + math.floor(code / 0x40) % 0x40,
    0x80 + code % 0x40
  )
end

-- Llama fn(code) por cada carácter de s (utf8 lib si existe; si no, a mano).
local function eachCode(s, fn)
  if utf8lib ~= nil and utf8lib.len(s) ~= nil then
    for _, code in utf8lib.codes(s) do
      fn(code)
    end
    return
  end
  local i = 1
  while i <= #s do
    local b = s:byte(i)
    if b < 0x80 then
      fn(b)
      i = i + 1
    elseif b >= 0xF0 and i + 3 <= #s then
      fn((b % 0x08) * 0x40000 + (s:byte(i + 1) % 0x40) * 0x1000 + (s:byte(i + 2) % 0x40) * 0x40 + (s:byte(i + 3) % 0x40))
      i = i + 4
    elseif b >= 0xE0 and i + 2 <= #s then
      fn((b % 0x10) * 0x1000 + (s:byte(i + 1) % 0x40) * 0x40 + (s:byte(i + 2) % 0x40))
      i = i + 3
    elseif b >= 0xC0 and i + 1 <= #s then
      fn((b % 0x20) * 0x40 + (s:byte(i + 1) % 0x40))
      i = i + 2
    else
      fn(b)
      i = i + 1
    end
  end
end

-- El juego usa puntos suspensivos y rayas; URW Gothic cubre Latin-1, así que se
-- mapean a ASCII antes de medirlas o dibujarlas.
local REPLACE = {
  [0x00A0] = " ",
  [0x00B7] = "-",
  [0x2009] = " ",
  [0x200A] = " ",
  [0x2010] = "-",
  [0x2011] = "-",
  [0x2012] = "-",
  [0x2013] = "-",
  [0x2014] = "-",
  [0x2015] = "-",
  [0x2018] = "'",
  [0x2019] = "'",
  [0x201C] = '"',
  [0x201D] = '"',
  [0x2022] = "-",
  [0x2026] = "...",
  [0x202F] = " ",
}

-- Quita emoji y símbolos fuera de Latin-1: URW Gothic no los tiene y Noctalia
-- los pinta como recuadros con el código. Conserva acentos (á, é, ñ, ¿).
function M.sanitize(s)
  if s == nil then
    return ""
  end
  local out = {}
  eachCode(s, function(code)
    local rep = REPLACE[code]
    if rep ~= nil then
      table.insert(out, rep)
    elseif code >= 0x20 and code <= 0x7E then
      table.insert(out, string.char(code))
    elseif code >= 0xA1 and code <= 0xFF then
      table.insert(out, encode(code))
    end
  end)
  return table.concat(out)
end

function M.chars(s)
  local count = 0
  eachCode(s, function()
    count = count + 1
  end)
  return count
end

-- Recorta a `limit` caracteres, terminando en "..." cuando no cabe.
function M.fit(s, limit)
  if s == nil then
    return ""
  end
  if limit == nil or limit < 1 then
    return ""
  end
  local n = M.chars(s)
  if n <= limit then
    return s
  end
  if limit <= 3 then
    local out = {}
    local i = 0
    eachCode(s, function(code)
      if i < limit then
        i = i + 1
        table.insert(out, encode(code))
      end
    end)
    return table.concat(out)
  end
  local out = {}
  local i = 0
  eachCode(s, function(code)
    if i < limit - 3 then
      i = i + 1
      table.insert(out, encode(code))
    end
  end)
  return table.concat(out) .. "..."
end

-- Espaciado entre letras como el de las pestañas del juego. URW Gothic no trae
-- espacio fino (U+2009) y Noctalia lo pinta como recuadro, así que va un espacio.
function M.track(s)
  if s == nil or s == "" then
    return ""
  end
  local out = {}
  eachCode(s, function(code)
    table.insert(out, encode(code))
  end)
  return table.concat(out, " ")
end

return M
