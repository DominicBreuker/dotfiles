vim.api.nvim_create_augroup("MarkdownSpell", { clear = true })
vim.api.nvim_create_autocmd({ "FileType" }, {
  group = "MarkdownSpell",
  pattern = "markdown",
  callback = function()
    vim.opt_local.spell = true
    vim.opt_local.spelllang = "en,de"
  end,
})

vim.api.nvim_create_augroup("TexSpell", { clear = true })
vim.api.nvim_create_autocmd({ "FileType", "BufRead", "BufNewFile" }, {
  group = "TexSpell",
  pattern = { "*.tex" },
  callback = function()
    vim.opt_local.spell = true
    vim.opt_local.spelllang = "en,de"
  end,
})
vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile" }, {
  group = "TexSpell",
  pattern = { "*.tex" },
  callback = function()
    vim.cmd("syntax spell toplevel")
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  pattern = "make",
  callback = function()
    vim.opt_local.expandtab = false
  end,
})

vim.api.nvim_create_augroup("PlantUML", { clear = true })
vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile" }, {
  group = "PlantUML",
  pattern = { "*.pu", "*.uml", "*.plantuml", "*.puml", "*.iuml" },
  callback = function()
    vim.bo.filetype = "plantuml"
  end,
})
vim.api.nvim_create_autocmd("BufRead", {
  pattern = "*",
  callback = function()
    if not vim.bo.filetype and vim.fn.getline(1):match("@startuml") then
      vim.bo.filetype = "plantuml"
    end
  end,
})

-- NERDTree startup behavior
vim.api.nvim_create_autocmd("StdinReadPre", {
  callback = function()
    vim.g.std_in = 1
  end,
})
vim.api.nvim_create_autocmd("VimEnter", {
  callback = function()
    if vim.fn.argc() == 0 and vim.g.std_in == nil then
      vim.cmd("NERDTreeToggle")
    elseif vim.fn.argc() == 1 and vim.fn.isdirectory(vim.fn.argv(0)) == 1 and vim.g.std_in == nil then
      vim.cmd("NERDTreeToggle")
      vim.cmd("wincmd p | ene | cd " .. vim.fn.argv(0))
    end
  end,
})
vim.api.nvim_create_autocmd("BufEnter", {
  callback = function()
    if vim.fn.winnr("$") == 1 and vim.b.NERDTree and vim.b.NERDTree.isTabTree then
      vim.cmd("q")
    end
  end,
})
