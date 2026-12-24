# Nvim 自定义说明

这个目录用来记录**我自己在 LazyVim 之上做的定制**：为什么改、改在哪、快捷键是什么、有什么坑。

目的只有一个：过一段时间忘了当初为什么这么配时，能快速查回来。

## 记录范围

- 只记录从 2026-12 前后开始新增的定制，不追溯 LazyVim 默认行为和以前的历史配置。
- 一个功能一个文件，按用途分类。
- 每篇尽量包含：**需求 / 改了什么 / 快捷键 / 注意事项**。
- 新增功能时先加文件，再更新下面的索引。

## 文档索引

| 文件 | 功能 | 内容 |
| --- | --- | --- |
| [cpp-navigation.md](cpp-navigation.md) | C/C++ 代码跳转 | 不用 LSP，用 ctags 跳函数声明/定义 |
| [terminal.md](terminal.md) | 终端 | `:terminal` 使用 PowerShell，以及退出终端模式的按键 |
| [lsp.md](lsp.md) | LSP | 为什么关闭 LSP，关掉了哪些插件 |
| [plugin-review.md](plugin-review.md) | 插件取舍 | 逐个确认每个插件保留/删除的记录 |

## 本次新增快捷键速查

| 快捷键 | 模式 | 作用 |
| --- | --- | --- |
| `<Esc><Esc>` | 终端 | 从终端模式回到普通模式（单击 `<Esc>` 仍传给终端里的程序） |
| `<C-]>` | 普通 | 跳到光标下符号的定义/声明 |
| `g]` | 普通（仅 C/C++） | 列出光标下符号的所有匹配，手动选择 |
| `<C-t>` | 普通 | 从 tag 跳转返回上一个位置 |
| `<leader>sy` | 普通 | fzf 搜索整个项目的符号（tags） |
| `<leader>sY` | 普通 | fzf 搜索当前 buffer 的符号（tags） |

`<leader>` 是空格键。

## 相关文件

- `lua/config/options.lua`：全局选项、终端 shell、项目根目录识别（`vim.g.root_spec`）
- `lua/config/keymaps.lua`：自定义快捷键
- `lua/plugins/ctags.lua`：ctags / gutentags
- `ctags/cxx.ctags`：universal-ctags 配置（安装脚本部署到 `~/.ctags.d/cxx.ctags`）
- `lua/plugins/disable.lua`：禁用的插件
- `lazyvim.json`：启用的 LazyVim extras
