--!nonstrict
-- Autocomprobacion sin noctalia ni ui de verdad (luajit desde la raiz del repo):
--   luajit nier-tabs/test.luau

local DIR = "nier-tabs"
local count = 0

local function eq(actual, expected, message)
  count = count + 1
  if actual ~= expected then
    error(string.format("%s: %s ~= %s", message, tostring(actual), tostring(expected)), 2)
  end
end

local function load(path)
  return assert(loadfile(path))()
end

local function read(path)
  local file = assert(io.open(path, "r"))
  local raw = file:read("*a")
  file:close()
  return raw
end

local text = load(DIR .. "/lib/text.luau")

eq(text.fit("APPS", 10), "APPS", "cabe")
eq(text.fit("VENTANA", 6), "VEN...", "recorta y anade tres puntos")
eq(text.fit("VENTANA", 3), "VEN", "limite corto sin puntos")
eq(text.fit("APPS", 0), "", "limite cero")
eq(text.fit(nil, 4), "", "nil")
eq(text.track("AB"), "A B", "espaciado entre letras")
eq(text.sanitize("EL ICEBERG \240\159\146\128"), "EL ICEBERG ", "quita emoji")
eq(text.sanitize("\226\128\148dash"), "-dash", "raya a guion")

-- Paridad de claves de traduccion (en/es) y que el manifiesto las use.
local function keys(path)
  local raw = read(path)
  local out = {}
  for k in string.gmatch(raw, '\"([^\"]+)\"%s*:') do
    out[k] = true
  end
  return out
end

local en = keys(DIR .. "/translations/en.json")
local es = keys(DIR .. "/translations/es.json")
for k in pairs(en) do
  eq(es[k], true, "falta en es.json: " .. k)
end
for k in pairs(es) do
  eq(en[k], true, "falta en en.json: " .. k)
end

local manifest = read(DIR .. "/plugin.toml")
for key in string.gmatch(manifest, 'label_key%s*=%s*"([^"]+)"') do
  eq(en[key], true, "label_key sin traduccion: " .. key)
end
for key in string.gmatch(manifest, 'description_key%s*=%s*"([^"]+)"') do
  eq(en[key], true, "description_key sin traduccion: " .. key)
end

local source = read(DIR .. "/tabs.luau")
for key in string.gmatch(source, 'tr%("([%w_%."]+)"') do
  eq(en[key], true, "tr() sin traduccion: " .. key)
end

print(string.format("nier-tabs: %d comprobaciones OK", count))
