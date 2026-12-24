# LSP 已关闭

## 需求

目前不需要 LSP，也不想为了 C/C++ 补全和跳转常驻 clangd / mason 进程。
C/C++ 的定义跳转改用 ctags，见 [cpp-navigation.md](cpp-navigation.md)。

## 当前状态

LSP 相关插件在 `lua/plugins/disable.lua` 里禁用：

```lua
{ "neovim/nvim-lspconfig", enabled = false },
{ "mason-org/mason.nvim", enabled = false },
{ "mason-org/mason-lspconfig.nvim", enabled = false },
{ "mfussenegger/nvim-lint", enabled = false },
{ "folke/trouble.nvim", enabled = false },
{ "saghen/blink.cmp", enabled = false },
{ "folke/lazydev.nvim", enabled = false },
{ "rafamadriz/friendly-snippets", enabled = false },
```

`lazyvim.json` 里只保留这些 extras：

- `lazyvim.plugins.extras.editor.fzf`
- `lazyvim.plugins.extras.editor.neo-tree`
- `lazyvim.plugins.extras.lang.cmake`

没有启用 `lang.clangd` 和 `coding.blink`。

## 注意事项

1. 现在没有 LSP 补全、诊断、代码动作，也没有 `gd` 的语义跳转。
   跨文件跳转用 `<C-]>` / `<leader>sy`，C/C++ buffer 里还可以用 `g]` 列出所有匹配。

2. `lang.cmake` 里的 `neocmake` 也依赖 LSP；因为 LSP 被禁用，它不会生效。
   CMake 文件仍有 treesitter 高亮和 `cmake-tools.nvim`（打开
   `CMakeLists.txt` 时加载）。

3. 如果以后想重新启用 LSP：
   - 从 `lua/plugins/disable.lua` 里删掉对应禁用项
   - 在 `lazyvim.json` 里加回 `lazyvim.plugins.extras.lang.clangd`
   - 重新 `:Lazy sync`，并安装 clangd
   - clangd 的语义跳转比 ctags 准，但会更吃资源；两者可以共存。
