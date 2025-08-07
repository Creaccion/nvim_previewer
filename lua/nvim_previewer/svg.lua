local M = {}
local wezterm_preview = require('nvim_previewer.wezterm_preview')

function M.preview(svg_path, opts)
  opts = opts or {}
  local width = opts.width or 80
  local height = opts.height or 40
  local abs_svg_path = vim.fn.fnamemodify(svg_path, ":p")
  local img_path = os.tmpname() .. ".png"
  -- Usa rsvg-convert para convertir SVG a PNG
  local render_cmd = string.format('rsvg-convert -o "%s" "%s"', img_path, abs_svg_path)
  -- Genera PNG inicial
  os.execute(render_cmd)
  wezterm_preview.open_in_wezterm_live(render_cmd, img_path, width, height, abs_svg_path)
end

return M
