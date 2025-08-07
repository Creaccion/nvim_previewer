-- lua/nvim_previewer/util.lua
local M = {}

function M.get_extension(filepath)
  return filepath:match("^.+%.([^.]+)$") or ""
end

return M

