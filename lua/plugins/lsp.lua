-- LSP：只启用 C/C++ 的 clangd（由 extras.lang.clangd 配置）
-- 这里关掉 LazyVim 默认启用的 lua_ls，避免额外安装语言服务器。
return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        lua_ls = { enabled = false },
      },
    },
  },
}
