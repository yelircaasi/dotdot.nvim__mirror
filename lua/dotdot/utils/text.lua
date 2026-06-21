local M = {}

---Insert raw text at the current cursor position in a buffer.
---
---The cursor is moved to the end of the inserted text.
---@param bufnr integer Buffer handle to edit.
---@param text string Text to insert at the cursor.
local function insert_text_at_cursor(bufnr, text)
  local win = vim.api.nvim_get_current_win()
  local cursor = vim.api.nvim_win_get_cursor(win)
  local row = cursor[1] - 1
  local col = cursor[2]
  vim.api.nvim_buf_set_text(bufnr, row, col, row, col, { text })
  vim.api.nvim_win_set_cursor(win, { cursor[1], col + #text })
end
M.insert_text_at_cursor = insert_text_at_cursor

---Return the character immediately before the cursor.
---
---Returns an empty string when the cursor is at column 1.
---@return string
local function get_prev_char()
  local col = vim.fn.col(".")
  if col <= 1 then
    return ""
  end
  local line = vim.api.nvim_get_current_line()
  return line:sub(col - 1, col - 1)
end
M.get_prev_char = get_prev_char

return M
