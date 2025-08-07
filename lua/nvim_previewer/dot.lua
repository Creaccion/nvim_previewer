local M = {}
local wezterm_preview = require('nvim_previewer.wezterm_preview')

function M.preview(dot_path, opts)
  opts = opts or {}
  local width = opts.width or 80
  local height = opts.height or 40
  local abs_dot_path = vim.fn.fnamemodify(dot_path, ":p")
  local img_path = os.tmpname() .. ".png"
  local render_cmd = string.format('dot -Tpng "%s" -o "%s"', abs_dot_path, img_path)
  local ok = os.execute(render_cmd)
  if ok ~= 0 then
    vim.notify("Error generando PNG con dot", vim.log.levels.ERROR)
    return
  end
  -- dot_path como key para identificar el preview
  wezterm_preview.open_in_wezterm_live(render_cmd, img_path, width, height, abs_dot_path)
end
return M
