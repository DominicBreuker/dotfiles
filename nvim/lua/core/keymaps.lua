local map = vim.keymap.set

-- Clear search highlight
map("n", "<esc><esc>", ":silent! nohls<cr>", { silent = true })

-- Window movement
map("n", "<C-j>", "<C-w>j")
map("n", "<C-k>", "<C-w>k")
map("n", "<C-h>", "<C-w>h")
map("n", "<C-l>", "<C-w>l")

-- Buffer delete
map("n", "<leader>c", ":Bdelete<cr>")

-- NERDTree
map("n", "<leader>nn", ":NERDTreeToggle<cr>")

-- Airline buffer nav
for i = 1, 9 do
  map("n", "<leader>" .. i, "<Plug>AirlineSelectTab" .. i)
end
map("n", "<leader>[", "<Plug>AirlineSelectPrevTab")
map("n", "<leader>]", "<Plug>AirlineSelectNextTab")

-- for fast fingers
vim.cmd [[
  command! Q qa
  command! W w
  command! WQ wq
  command! Wq wq
]]

-- local builtin = require("telescope.builtin")
-- vim.keymap.set("n", "<leader>ff", builtin.find_files, {})
-- vim.keymap.set("n", "<leader>fg", builtin.live_grep, {})
-- vim.keymap.set("n", "<leader>fb", builtin.buffers, {})
-- vim.keymap.set("n", "<leader>fh", builtin.help_tags, {})

local builtin = require("telescope.builtin")

-- Ensure we're in a normal window (not NERDTree) before opening results
local function focus_non_explorer_win()
  for i = 1, vim.fn.winnr('$') do
    local bufnr = vim.fn.winbufnr(i)
    local bt = vim.fn.getbufvar(bufnr, "&buftype")
    local ft = vim.fn.getbufvar(bufnr, "&filetype")
    if ft ~= "nerdtree" and bt == "" then
      vim.fn.execute(i .. "wincmd w")
      break
    end
  end
end

vim.keymap.set("n", "<leader>ff", function()
  focus_non_explorer_win()
  builtin.find_files()
end, {})

vim.keymap.set("n", "<leader>fg", function()
  focus_non_explorer_win()
  builtin.live_grep()
end, {})

vim.keymap.set("n", "<leader>fb", function()
  focus_non_explorer_win()
  builtin.buffers()
end, {})

vim.keymap.set("n", "<leader>fh", function()
  focus_non_explorer_win()
  builtin.help_tags()
end, {})

