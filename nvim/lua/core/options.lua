local opt = vim.opt
local g = vim.g

-- General
opt.number = true
opt.autoindent = true
opt.smarttab = true
opt.expandtab = true
opt.tabstop = 4
opt.shiftwidth = 4
opt.ignorecase = true
opt.smartcase = true
opt.incsearch = true
opt.hlsearch = true
opt.termguicolors = true
opt.scrolloff = 1
opt.sidescrolloff = 5
opt.laststatus = 2
opt.ruler = true
opt.wildmenu = true
opt.display:append("lastline")
opt.backspace = { "indent", "eol", "start" }
opt.nrformats:remove("octal")

-- Airline
g["airline#extensions#tabline#enabled"] = 1
g.airline_highlighting_cache = 1
g["airline#extensions#tabline#buffer_idx_mode"] = 1

-- ALE
g.ale_linters = {
  python = { "pylint", "pyright", "bandit", "prospector" },
  go = { "staticcheck", "gofmt", "revive" },
  javascript = { "eslint" },
}
g.ale_fix_on_save = 1
g.ale_fixers = {
  python = { "black" },
  javascript = { "prettier", "eslint" },
}

-- Others
g.terraform_fmt_on_save = 1
g.go_metalinter_command = "staticcheck"
g.go_metalinter_autosave = 1
g.NERDTreeShowHidden = 1
g.NERDTreeIgnore = { "\\.pyc$", "\\.swp$" }


-- Terraform
vim.g.terraform_fmt_on_save    = 1
vim.g.terraform_align          = 1      -- optional: aligns key/value in blocks
vim.g.terraform_fold_sections  = 1      -- optional: fold sections

