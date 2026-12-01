local path = vim.api.nvim_get_runtime_file('lsp/clangd.lua', false)[1]
local clangd_on_attach = dofile(path).on_attach

return {
  filetypes = { "c", "cpp", "objc", "objcpp", "cuda" },
  -- nvim-lspconfig's clangd config overrides on_attach, so we override it back...
  on_attach = function(client, bufnr)
    -- ...the global on_attach...
    require('lsp').on_attach(client, bufnr)
    -- ...plus the clangd-specific one
    if clangd_on_attach then
      clangd_on_attach(client, bufnr)
    end
  end,
}
