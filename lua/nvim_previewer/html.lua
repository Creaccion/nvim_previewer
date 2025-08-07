local M = {}
local wezterm_preview = require('nvim_previewer.wezterm_preview')

function M.preview(html_path, opts)
  opts = opts or {}
  local width = opts.width or 80
  local height = opts.height or 40
  local abs_html_path = vim.fn.fnamemodify(html_path, ":p")
  local img_path = os.tmpname() .. ".png"

  -- Convierte HTML a PNG
  local render_cmd = string.format('wkhtmltoimage --width 600 --height 800 "%s" "%s"', abs_html_path, img_path)

  -- Genera PNG inicial
  os.execute(render_cmd)
  wezterm_preview.open_in_wezterm_live(render_cmd, img_path, width, height, abs_html_path)
end

return M
