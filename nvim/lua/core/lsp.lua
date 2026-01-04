local lspconfig = require("lspconfig")

-- Default capabilities (extend if needed later)
local capabilities = vim.lsp.protocol.make_client_capabilities()

-- Python
lspconfig.pyright.setup {
  capabilities = capabilities,
}

-- Go
lspconfig.gopls.setup {
  capabilities = capabilities,
}

-- (Optional) Format on save for LSPs
vim.api.nvim_create_autocmd("BufWritePre", {
  pattern = { "*.go", "*.py" },
  callback = function()
    vim.lsp.buf.format({ async = false })
  end,
})

vim.diagnostic.config({
  virtual_text = false,
  signs = true,
  underline = true,
  update_in_insert = false,
})
