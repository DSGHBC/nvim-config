-- 禁用不需要的插件：LSP / 补全 / 语法检查
return {
  { "neovim/nvim-lspconfig", enabled = false },
  -- { "williamboman/mason.nvim", enabled = false },
  -- { "williamboman/mason-lspconfig.nvim", enabled = false },
  { "mason-org/mason.nvim", enabled = false },
  { "mason-org/mason-lspconfig.nvim", enabled = false },
  { "mfussenegger/nvim-lint", enabled = false },
  { "folke/trouble.nvim", enabled = false },
  { "saghen/blink.cmp", enabled = false },
  { "folke/lazydev.nvim", enabled = false },
  { "rafamadriz/friendly-snippets", enabled = false },
  -- 不使用前端，关闭 HTML/JSX 标签自动闭合
  { "windwp/nvim-ts-autotag", enabled = false },
}
