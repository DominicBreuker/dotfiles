local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git", "clone", "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git", "--branch=stable", lazypath
  })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  { "nvim-treesitter/nvim-treesitter", build = ":TSUpdate" },
  { "nvim-treesitter/nvim-treesitter-textobjects" },
  { "nvim-lua/plenary.nvim" },
  { "dense-analysis/ale",
    ft = { "python", "go", "javascript", "typescript", "sh", "bash", "markdown", "terraform" },
    config = function()
      vim.g.ale_linters = {
        python = { "pylint", "pyright", "bandit", "prospector" },
        go = { "staticcheck", "gofmt", "revive" },
        javascript = { "eslint" },
      }
      vim.g.ale_fix_on_save = 1
      vim.g.ale_fixers = {
        python = { "black" },
        javascript = { "prettier", "eslint" },
      }
    end,
  },
  { "neovim/nvim-lspconfig", lazy = false },
  { "preservim/nerdtree",
    cmd = { "NERDTree", "NERDTreeToggle" },    -- load when these commands are used
    keys = { "<leader>nn" },                   -- or when this key is pressed
  },
  { "vim-airline/vim-airline", lazy = false },
  { "moll/vim-bbye", lazy = false },
  { "fatih/vim-go",
    ft = "go",
    build = ":GoUpdateBinaries",
    config = function()
      vim.g.go_fmt_command = "goimports"
      vim.g.go_metalinter_command = "staticcheck"
      vim.g.go_metalinter_autosave = 1
    end,
  },
  { "nvim-telescope/telescope.nvim", dependencies = { "nvim-lua/plenary.nvim" }, lazy = false },
  { "hashivim/vim-terraform", ft = { "terraform" }, },
  { "joshdick/onedark.vim" },

  { "github/copilot.vim", lazy = false, enabled = false }, -- set to true to enable Copilot
  { "numirias/semshi", build = ":UpdateRemotePlugins", ft = "python", enabled = false }, -- seems to be broken
}, {
  rocks = {
    enabled = false,
  },
  ui = { border = "rounded" },
  defaults = { lazy = true },
})
