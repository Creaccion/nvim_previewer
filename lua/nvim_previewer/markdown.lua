local M = {}
local wezterm_preview = require('nvim_previewer.wezterm_preview')

function M.preview(md_path, opts)
  opts = opts or {}
  local width = opts.width or 80
  local height = opts.height or 40
  local abs_md_path = vim.fn.fnamemodify(md_path, ":p")
  local tmp_html = os.tmpname() .. ".html"
  local img_path = os.tmpname() .. ".png"

  -- 1. Convierte Markdown a HTML
  local md_to_html_cmd = string.format('pandoc "%s" -o "%s"', abs_md_path, tmp_html)
  -- 2. Convierte HTML a PNG
  local html_to_png_cmd = string.format('wkhtmltoimage --width 600 --height 800 "%s" "%s"', tmp_html, img_path)
  -- 3. Comando combinado
  local render_cmd = string.format('%s && %s', md_to_html_cmd, html_to_png_cmd)

  local ok = os.execute(render_cmd)
  if ok ~= 0 then
    vim.notify("Error generando PNG con wkhtmltoimage", vim.log.levels.ERROR)
    return
  end
  -- Genera PNG inicial
  os.execute(render_cmd)
  wezterm_preview.open_in_wezterm_live(render_cmd, img_path, width, height, abs_md_path)
end

return M
