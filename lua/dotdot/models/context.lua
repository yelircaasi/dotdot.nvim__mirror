---@class Context
---@field bufnr integer Current buffer number
---@field filetype string Buffer filetype
---@field mode string Current Neovim mode
---@field cwd string Current working directory
---@field lsp_attached boolean Whether an LSP client is attached
---@field cursor { row: integer, col: integer } Cursor position (1-indexed row, 0-indexed col)
local Context = {}
Context.__index = Context

---Build a context from current editor state.
---@return Context
function Context:build()
  local bufnr = vim.api.nvim_get_current_buf()
  local clients = vim.lsp.get_clients({ bufnr = bufnr })
  local pos = vim.api.nvim_win_get_cursor(0)

  local instance = setmetatable({}, Context)
  instance.bufnr = bufnr
  instance.filetype = vim.bo[bufnr].filetype
  instance.mode = vim.api.nvim_get_mode().mode
  instance.cwd = vim.loop.cwd()
  instance.lsp_attached = #clients > 0
  instance.cursor = { row = pos[1], col = pos[2] }
  return instance
end

return Context
