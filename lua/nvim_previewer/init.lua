
-- lua/nvim_previewer/init.lua
local core = require("nvim_previewer.core")

local M = {}

-- Setup para configuración del usuario
function M.setup(opts)
  core.setup(opts or {})
end

local function get_preview_path(arg)
  return arg ~= "" and arg or vim.fn.expand("%:p")
end

vim.api.nvim_create_user_command("PreviewFile", function(opts)
  core.preview(get_preview_path(opts.args))
end, { nargs = "?" })

vim.api.nvim_create_autocmd("BufReadPost", {
  pattern = {"*.dot", "*.md", "*.html", "*.svg", "*.markdown"},
  callback = function(args)
    core.preview(get_preview_path(args.file))
  end,
})
return M
