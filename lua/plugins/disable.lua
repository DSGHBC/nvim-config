-- 禁用不需要的插件：语法检查 / 诊断列表 / Neovim 配置开发辅助
-- 说明：LSP（nvim-lspconfig + mason）和补全（blink.cmp）已启用，仅用于 C/C++。
return {
  { "mfussenegger/nvim-lint", enabled = false },
  { "folke/trouble.nvim", enabled = false },
  { "folke/lazydev.nvim", enabled = false },
}
