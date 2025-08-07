-- lua/nvim_previewer/core.lua
local M = {}
local util = require("nvim_previewer.util")

local previewers = {
  -- md = require("nvim_previewer.markdown"),
  md = require("nvim_previewer.markdown"),
  html = require("nvim_previewer.html"),
  dot = require("nvim_previewer.dot"),
  svg = require("nvim_previewer.svg"),
}

local config = {}

function M.setup(opts)
  config = vim.tbl_deep_extend("force", {
    width = 80,
    height = 40,
    side = "right", -- o "left"
  }, opts or {})
end

function M.preview(filepath)
  local ext = util.get_extension(filepath)
  local previewer = previewers[ext]
  if previewer then
    previewer.preview(filepath, config)
  else
    vim.notify("No previewer for filetype: " .. ext, vim.log.levels.WARN)
  end
end

return M
