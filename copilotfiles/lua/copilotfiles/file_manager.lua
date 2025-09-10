local patch_parser = require("copilotfiles.patch_parser")
local M = {}

local debug_enabled = false
local function debug_print(msg)
  if debug_enabled then
    print("[DEBUG] " .. msg)
  end
end

function M.set_debug(enabled)
  debug_enabled = enabled
end

local patch_mode = "manual"

function M.set_patch_mode(mode)
  patch_mode = mode or "manual"
end

-- Extrae bloques patch de un texto y retorna la lista
function M.get_patches_from_text(text)
  return patch_parser.extract_patches(text)
end

-- Show patch preview in a temporary buffer and confirm before applying
local function show_patch_preview_and_confirm(patch, apply_callback, callback)
  local preview_lines = {}
  table.insert(preview_lines, string.format("File: %s", patch.file or "?"))
  table.insert(preview_lines, string.format("Mode: %s", patch.mode or "?"))
  if patch.meta then
    table.insert(preview_lines, string.format("Lines: %s-%s", patch.meta.start_line or "?", patch.meta.end_line or "?"))
  end
  table.insert(preview_lines, "")
  for line in (patch.content or ""):gmatch("[^\r\n]+") do
    table.insert(preview_lines, line)
  end

  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, preview_lines)
  local width = math.max(40, math.min(80, vim.o.columns - 10))
  local height = math.max(10, math.min(20, vim.o.lines - 6))
  local win = vim.api.nvim_open_win(buf, true, {
    relative = "editor",
    width = width,
    height = height,
    row = (vim.o.lines - height) / 2,
    col = (vim.o.columns - width) / 2,
    style = "minimal",
    border = "rounded",
  })
  local confirm = vim.fn.confirm("Apply patch to file?", "&Yes\n&No", 1)
  vim.api.nvim_win_close(win, true)
  if confirm == 1 then
    apply_callback()
  else
    debug_print("User cancelled patch application in preview.")
    if callback then callback() end
  end
end

-- Aplica un patch a un archivo, mostrando preview y confirmación
function M.apply_patch(patch, callback)
  debug_print("Patch received:\n" .. vim.inspect(patch))

  local path = patch.file
  local mode = patch.mode
  local meta = patch.meta or {}
  local start_line = meta.start_line
  local end_line = meta.end_line

  -- Validación de metadatos requeridos
  if not path or not mode then
    debug_print("Patch missing required metadata (file, mode), skipping.")
    if callback then callback() end
    return
  end

  -- Filtra paths inválidos (debe ser absoluto y tener extensión)
  if not path:match("^/") or not path:match("%.%w+$") then
    debug_print("Invalid patch path (not a file), skipping block: " .. tostring(path))
    if callback then callback() end
    return
  end

  -- Crea directorio si no existe
  local dir = path:match("(.+)/[^/]+$")
  if dir and vim.fn.isdirectory(dir) == 0 then
    debug_print("Creating directory: " .. dir)
    local ok = vim.fn.mkdir(dir, "p")
    if ok == 0 then
      debug_print("Failed to create directory: " .. dir)
    end
  end

  -- Crea archivo vacío si no existe
  if vim.fn.filereadable(path) == 0 then
    debug_print("Creating empty file: " .. path)
    local f, err = io.open(path, "w")
    if not f then
      debug_print("Failed to create file: " .. tostring(err))
    else
      f:close()
    end
  end

  -- Convierte marcadores de línea a números reales
  local bufnr = vim.fn.bufadd(path)
  vim.fn.bufload(bufnr)
  local last_line = vim.api.nvim_buf_line_count(bufnr)
  if start_line == "<última línea>" or start_line == "<last line>" then
    debug_print("Converting start_line marker to: " .. tostring(last_line))
    start_line = last_line
  end
  if end_line == "<última línea>" or end_line == "<last line>" then
    debug_print("Converting end_line marker to: " .. tostring(last_line))
    end_line = last_line
  end

  debug_print(string.format("Applying patch: path=%s, start_line=%s, end_line=%s, mode=%s", path, start_line or "?", end_line or "?", mode))
  local content = patch.content
  debug_print("Patch content to apply:\n" .. (content or "<nil>"))
  if (not content or content == "") and mode ~= "delete" then
    debug_print("Patch missing content, skipping.")
    if callback then callback() end
    return
  end

  local function do_apply()
    debug_print("Applying patch to buffer: " .. path)
    debug_print("Target buffer number: " .. tostring(bufnr))
    local lines = vim.split(content or "", "\n")
    start_line = tonumber(start_line)
    end_line = tonumber(end_line)
    local last_line_buf = vim.api.nvim_buf_line_count(bufnr)
    debug_print("Patch lines to apply:")
    for i, line in ipairs(lines) do
      debug_print(string.format("  [%d] %s", i, line))
    end
    if mode == "replace" and start_line == 1 and end_line == last_line_buf then
      debug_print("Replacing entire file content.")
      vim.api.nvim_buf_set_lines(bufnr, 0, last_line_buf, false, lines)
    elseif mode == "replace" then
      vim.api.nvim_buf_set_lines(bufnr, start_line - 1, end_line, false, lines)
    elseif mode == "insert" then
      vim.api.nvim_buf_set_lines(bufnr, start_line - 1, start_line - 1, false, lines)
    elseif mode == "append" then
      vim.api.nvim_buf_set_lines(bufnr, end_line, end_line, false, lines)
    elseif mode == "delete" then
      vim.api.nvim_buf_set_lines(bufnr, start_line - 1, end_line, false, {})
    end
    -- Guarda el buffer después de aplicar el patch
    vim.api.nvim_buf_call(bufnr, function() vim.cmd("write") end)
    debug_print("Buffer saved: " .. path)
    if callback then callback() end
  end

  -- Muestra preview y pide confirmación antes de aplicar
  show_patch_preview_and_confirm(patch, do_apply, callback)
end

return M
