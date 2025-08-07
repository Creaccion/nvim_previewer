local M = {}
local preview_panes = {}

--- Abre una nueva ventana de WezTerm y muestra la imagen generada por render_cmd,
-- actualizándola automáticamente cada vez que el archivo fuente cambia.
-- @param render_cmd string: comando shell para generar la imagen
-- @param img_path string: ruta de la imagen generada
-- @param width number: ancho para imgcat
-- @param height number: alto para imgcat
-- @param key string: identificador único para el preview (ej: archivo fuente)
function M.open_in_wezterm_live(render_cmd, img_path, width, height, key)
  -- Detecta el sistema operativo para usar el watcher adecuado
  local watcher
  if vim.loop.os_uname().sysname == "Darwin" then
    watcher = string.format('fswatch -1 "%s" >/dev/null 2>&1;', key)
  else
    watcher = string.format('inotifywait -e close_write "%s" >/dev/null 2>&1;', key)
  end

  local watcher_cmd = string.format([[
    while true; do
      %s;
      printf '\033c';
      wezterm imgcat --width %d --height %d "%s";
      %s
    done
  ]], render_cmd, width, height, img_path, watcher)

  local wezterm_cmd = string.format(
    'wezterm cli spawn --new-window -- sh -c %q',
    watcher_cmd
  )

  vim.defer_fn(function()
    local handle = io.popen(wezterm_cmd)
    local pane_id = handle:read("*a"):gsub("%s+", "")
    handle:close()
    if pane_id and #pane_id > 0 then
      preview_panes[key] = pane_id
    end
  end, 1000)
end

vim.api.nvim_create_autocmd({"BufUnload", "BufDelete"}, {
  pattern = "*",
  callback = function(args)
    local key = vim.fn.expand("<afile>:p")
    local pane_id = preview_panes[key]
    if pane_id then
      os.execute('wezterm cli kill-pane --pane-id ' .. pane_id)
      preview_panes[key] = nil
    end
  end,
})

vim.api.nvim_create_autocmd("VimLeavePre", {
  callback = function()
    for _, pane_id in pairs(preview_panes) do
      os.execute('wezterm cli kill-pane --pane-id ' .. pane_id)
    end
    preview_panes = {}
  end,
})
return M
