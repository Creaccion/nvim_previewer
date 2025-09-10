local M = {}

M.patches = {}

function M.add_patch(patch)
  table.insert(M.patches, patch)
end

function M.clear_patches()
  M.patches = {}
end

local function get_patch_lines()
  local lines = {}
  for i, patch in ipairs(M.patches) do
    table.insert(lines, string.format(
      "[%s] %s (%s) - %s",
      patch.state or "pendiente", patch.file or "?", patch.range or "?", patch.detail or ""
    ))
    table.insert(lines, patch.content or "")
    table.insert(lines, "-----------------------")
  end
  return lines
end

function M.show_patch_window()
  local lines = get_patch_lines()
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

  -- Keymaps para aplicar parches individuales
  vim.api.nvim_buf_set_keymap(buf, "n", "<CR>", "", {
    noremap = true,
    callback = function()
      local cursor = vim.api.nvim_win_get_cursor(win)
      local idx = math.floor((cursor[1] + 2) / 3)
      local patch = M.patches[idx]
      if patch then
        local file_manager = require("copilotfiles.file_manager")
        file_manager.apply_patch(patch, function()
          patch.state = "aplicado"
          M.show_patch_window()
        end)
      end
    end,
    desc = "Aplicar patch seleccionado"
  })

  vim.api.nvim_buf_set_keymap(buf, "n", "q", "", {
    noremap = true,
    callback = function()
      vim.api.nvim_win_close(win, true)
    end,
    desc = "Cerrar ventana"
  })
end

return M
