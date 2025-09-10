local M = {}

-- Extrae todos los bloques patch del texto
function M.extract_patches(text)
  local patches = {}
  for block in text:gmatch("```patch(.-)```") do
    local patch = M.parse_patch(block)
    if patch then
      table.insert(patches, patch)
    end
  end
  return patches
end

-- Parsea y valida los metadatos y contenido de un bloque patch
function M.parse_patch(block)
  local header, content = block:match("^%s*(.-)\n(.*)")
  if not header or not content then return nil end

  local meta = {}
  for k, v in header:gmatch("(%w+):%s*([^\n]+)") do
    meta[k] = v
  end

  -- Validación mínima de metadatos requeridos
  if not meta.file or not meta.mode then return nil end

  return {
    file = meta.file,
    mode = meta.mode,
    meta = meta,
    content = content,
    estado = "pendiente",
    id = tostring(os.time()) .. math.random(1000,9999)
  }
end

return M

