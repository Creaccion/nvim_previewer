local file_manager = require("copilotfiles.file_manager")
local patch_window = require("copilotfiles.patch_window")
local patch_parser = require("copilotfiles.patch_parser")

local M = {}

local patch_queue = {}

function M.setup(opts)
  opts = opts or {}
  if opts.debug ~= nil then
    M.set_debug(opts.debug)
  end
  -- Puedes agregar aquí más opciones de configuración
end
local debug_enabled = false
local function debug_print(msg)
  if debug_enabled then
    print("[DEBUG] " .. msg)
  end
end

function M.set_debug(enabled)
  debug_enabled = enabled
  file_manager.set_debug(enabled)
end

function M.add_patch_to_queue(patch)
  debug_print("Adding patch to queue:\n" .. vim.inspect(patch))
  table.insert(patch_queue, patch)
end

function M.clear_patch_queue()
  debug_print("Clearing patch queue.")
  patch_queue = {}
end

function M.get_patch_queue()
  return patch_queue
end

-- Procesa texto para extraer y agregar bloques patch a la cola
function M.process_text_for_patches(text)
  local patches = patch_parser.extract_patches(text)
  debug_print("Found " .. tostring(#patches) .. " patch blocks in text.")
  for _, patch in ipairs(patches) do
    M.add_patch_to_queue(patch)
    debug_print("Added patch to queue:\n" .. vim.inspect(patch))
  end
end

-- Show the patch queue in a floating window (split inferior style)
function M.show_patch_queue()
  debug_print("Showing patch queue. Total blocks: " .. tostring(#patch_queue))
  local lines = {}
  for i, patch in ipairs(patch_queue) do
    table.insert(lines, string.format(
      "[%s] %s (%s) - %s",
      patch.estado or "pendiente", patch.file or "?", patch.meta and (patch.meta.start_line or "?") .. "-" .. (patch.meta.end_line or "?") or "?", patch.mode or ""
    ))
    table.insert(lines, patch.content or "")
    table.insert(lines, "-----------------------")
  end

  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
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
end

-- Apply all patches in the queue
function M.apply_patch_queue(callback)
  debug_print("Applying all patches in queue. Total: " .. tostring(#patch_queue))
  local idx = 1
  local function apply_next()
    if idx > #patch_queue then
      debug_print("All patches applied.")
      if callback then callback() end
      return
    end
    local patch = patch_queue[idx]
    debug_print(string.format("Applying patch #%d:\n%s", idx, vim.inspect(patch)))
    file_manager.apply_patch(patch, function()
      idx = idx + 1
      apply_next()
    end)
  end
  apply_next()
end

local function sync_patch_window()
  patch_window.patches = {}
  for idx, patch in ipairs(patch_queue) do
    patch_window.add_patch({
      id = idx,
      file = patch.file or "?",
      range = patch.meta and (patch.meta.start_line or "?") .. "-" .. (patch.meta.end_line or "?") or "?",
      state = patch.estado or "pendiente",
      detail = patch.mode or "",
      content = patch.content or "",
    })
  end
end

-- Show patch window with state and detail
local function show_patch_window()
  sync_patch_window()
  patch_window.show_patch_window()
end

vim.api.nvim_create_user_command("CopilotFilesProcessChatBuffer", function()
  local buf = vim.api.nvim_get_current_buf()
  local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
  local text = table.concat(lines, "\n")
  debug_print("Processing current buffer for patch blocks...")
  M.process_text_for_patches(text)
end, {})

vim.api.nvim_create_user_command("CopilotFilesShowQueue", function()
  M.show_patch_queue()
end, {})

vim.api.nvim_create_user_command("CopilotFilesClearQueue", function()
  M.clear_patch_queue()
end, {})

vim.api.nvim_create_user_command("CopilotFilesApplyQueue", function()
  require("copilotfiles.init").apply_patch_queue()
end, {})

vim.api.nvim_create_autocmd({"TextChanged", "TextChangedI"}, {
  pattern = "*",
  callback = function(args)
    local buf = args.buf or vim.api.nvim_get_current_buf()
    local bufname = vim.api.nvim_buf_get_name(buf)
    -- Ajusta el patrón según el nombre de tu buffer CopilotChat
    if bufname:match("copilot%-chat") then
      vim.cmd("CopilotFilesProcessChatBuffer")
    end
  end,
})

vim.api.nvim_create_user_command("CopilotFilesShowPatchWindow", show_patch_window, {})

return M
