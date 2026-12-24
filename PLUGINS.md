# Neovim 插件清单

> 生成时间：2026-12-24 18:25
> 环境：Neovim v0.12.5 (nvim 0.12.5, LuaJIT) · LazyVim + lazy.nvim
> 数据来源：`lazy-lock.json`、磁盘目录 `~/.local/share/nvim/lazy/`（Windows 为 `%LOCALAPPDATA%\nvim-data\lazy\`）、`lua/config/lazy.lua`、`lua/plugins/*.lua`、`lazyvim.json`

## 一、总览

| 项目 | 值 |
| --- | --- |
| 插件管理器 | lazy.nvim（bootstrap 于 `lua/config/lazy.lua`） |
| 配置框架 | LazyVim（`{ "LazyVim/LazyVim", import = "lazyvim.plugins" }`） |
| 自定义插件 spec 目录 | `lua/plugins/` |
| 实际生效插件总数 | **33**（含 lazy.nvim 与 LazyVim 自身） |
| ├ LazyVim 核心自带 | 23 |
| ├ LazyVim extras 引入 | 3 |
| └ 自己新增（`lua/plugins/`） | 7 |
| 显式禁用 | 9（多数磁盘目录已清理，`lazy-lock.json` 中仍有条目） |
| `lazy-lock.json` 条目数 | 42（33 生效 + 9 已禁用残留） |
| 已启用的 extras | `lazyvim.plugins.extras.editor.fzf`、`lazyvim.plugins.extras.editor.neo-tree`、`lazyvim.plugins.extras.lang.cmake` |
| 插件安装目录 | `~/.local/share/nvim/lazy/`（Windows：`%LOCALAPPDATA%\nvim-data\lazy\`） |
| 版本锁定 | `lazy-lock.json` |

## 二、当前生效的插件（33 个）

### 1. 框架与核心（2）

| 插件 | 仓库 | 来源 | 作用 / 备注 |
| --- | --- | --- | --- |
| lazy.nvim | folke/lazy.nvim | LazyVim 核心 | 插件管理器本体，负责安装 / 懒加载 / 锁定 |
| LazyVim | LazyVim/LazyVim | 核心 | 配置发行版，提供默认 spec 与选项 |

### 2. 界面 / 外观（9）

| 插件 | 仓库 | 来源 | 作用 / 备注 |
| --- | --- | --- | --- |
| tokyonight.nvim | folke/tokyonight.nvim | 核心 | 默认配色方案 |
| catppuccin | catppuccin/nvim | 核心 | 备选配色方案 |
| lualine.nvim | nvim-lualine/lualine.nvim | 核心 | 底部状态栏 |
| bufferline.nvim | akinsho/bufferline.nvim | 核心 | 顶部 buffer / 标签栏 |
| noice.nvim | folke/noice.nvim | 核心 | 替换 cmdline / message / popupmenu UI |
| nui.nvim | MunifTanjim/nui.nvim | 核心（依赖） | UI 组件库，被 noice / neo-tree 依赖 |
| mini.icons | nvim-mini/mini.icons | 核心 | 文件类型图标库 |
| which-key.nvim | folke/which-key.nvim | 核心 | 按键序列提示 |
| no-neck-pain.nvim | shortcuts/no-neck-pain.nvim | **自定义** | 居中单栏专注模式，`<leader>z` 切换；**待深入使用**（之前不记得用途，已调宽度自适应）（`lua/plugins/no-neck-pain.lua`） |

### 3. 编辑增强（9）

| 插件 | 仓库 | 来源 | 作用 / 备注 |
| --- | --- | --- | --- |
| mini.ai | nvim-mini/mini.ai | 核心 | 增强 `a` / `i` 文本对象（默认占用 `g]`，C/C++ 里被 ctags 配置覆盖回 tag 选择）；**待深入使用**（增强对象还没充分利用） |
| mini.pairs | nvim-mini/mini.pairs | 核心 | 自动补全配对括号 |
| nvim-surround | kylechui/nvim-surround | **自定义** | 增 / 删 / 改包围符号（`lua/plugins/surround.lua`） |
| flash.nvim | folke/flash.nvim | 核心 | 屏幕内快速跳转 |
| ts-comments.nvim | folke/ts-comments.nvim | 核心 | 按语法树给出正确注释符 |
| todo-comments.nvim | folke/todo-comments.nvim | 核心 | TODO / FIXME 高亮与检索 |
| tabular | godlygeek/tabular | **自定义** | 文本对齐，`ga` / `:Tabularize`（`lua/plugins/tabular.lua`） |
| pathfinder.nvim | HawkinsT/pathfinder.nvim | **自定义** | 开箱即用的定位增强，`event = "VeryLazy"`（`lua/plugins/pathfinder.lua`） |
| flatten.nvim | willothy/flatten.nvim | **自定义** | 终端内嵌 nvim 复用同一实例，`lazy = false, priority = 1001`（`lua/plugins/flatten.lua`） |

### 4. 文件浏览与搜索（4）

| 插件 | 仓库 | 来源 | 作用 / 备注 |
| --- | --- | --- | --- |
| snacks.nvim | folke/snacks.nvim | 核心 | picker / explorer / 终端 / 通知等大杂烩 |
| fzf-lua | ibhagwan/fzf-lua | **extra** `editor.fzf` | 模糊查找（接管 LazyVim 的 picker，`<leader>sy` / `<leader>sY` 走它） |
| neo-tree.nvim | nvim-neo-tree/neo-tree.nvim | **extra** `editor.neo-tree` | 侧边文件树 |
| grug-far.nvim | MagicDuck/grug-far.nvim | 核心 | 项目级查找与替换 |

### 5. Git（1）

| 插件 | 仓库 | 来源 | 作用 / 备注 |
| --- | --- | --- | --- |
| gitsigns.nvim | lewis6991/gitsigns.nvim | 核心 | hunk 标记、暂存、blame |

### 6. 格式化、语法树与代码索引（5）

| 插件 | 仓库 | 来源 | 作用 / 备注 |
| --- | --- | --- | --- |
| conform.nvim | stevearc/conform.nvim | 核心 | 格式化调度（配合外部工具 / LSP）；**待深入使用**（当前没配外部 formatter，只靠 `==` 缩进） |
| nvim-treesitter | nvim-treesitter/nvim-treesitter | 核心 | 语法高亮与缩进（parser 编译在 `nvim-data/site/parser/`） |
| nvim-treesitter-textobjects | nvim-treesitter/nvim-treesitter-textobjects | 核心 | 函数 / 类 / 参数等代码对象 |
| cmake-tools.nvim | Civitasv/cmake-tools.nvim | **extra** `lang.cmake` | CMake 配置 / 构建 / 运行（打开 `CMakeLists.txt` 时加载） |
| vim-gutentags | ludovicchabant/vim-gutentags | **自定义** | 打开/保存文件时自动更新项目 `.ctags` 索引，配合 universal-ctags（`lua/plugins/ctags.lua`） |

### 7. 语言支持（1）

| 插件 | 仓库 | 来源 | 作用 / 备注 |
| --- | --- | --- | --- |
| nvim-c3 | ManuLinares/nvim-c3 | **自定义** | C3 语言支持，`build = require("c3").update()`（`lua/plugins/nvim-c3.lua`） |

### 8. 会话与依赖库（2）

| 插件 | 仓库 | 来源 | 作用 / 备注 |
| --- | --- | --- | --- |
| persistence.nvim | folke/persistence.nvim | 核心 | 会话自动保存 / 恢复 |
| plenary.nvim | nvim-lua/plenary.nvim | 核心（依赖） | Lua 工具库 |

> 计数核对：2 + 9 + 9 + 4 + 1 + 5 + 1 + 2 = **33**，与 `lazy.core.config.plugins` 和插件目录数一致。

## 三、显式禁用的插件（9）

来源：`lua/plugins/disable.lua`（`enabled = false`）。多数磁盘目录已删除，但 `lazy-lock.json` 中仍保留旧条目。

| 插件 | 仓库 | 原属 | 备注 |
| --- | --- | --- | --- |
| nvim-lspconfig | neovim/nvim-lspconfig | LazyVim 核心 | 禁用后 LazyVim 的 LSP 集成不启用；C/C++ 跳转改用 ctags |
| mason.nvim | mason-org/mason.nvim | 核心 | LSP / 工具安装器（磁盘上 `mason/packages` 可能仍有早先装好的 server） |
| mason-lspconfig.nvim | mason-org/mason-lspconfig.nvim | 核心 | mason 与 lspconfig 的桥接 |
| nvim-lint | mfussenegger/nvim-lint | 核心 | lint 调度 |
| trouble.nvim | folke/trouble.nvim | 核心 | 诊断列表 UI |
| blink.cmp | saghen/blink.cmp | 核心 | 补全引擎 |
| lazydev.nvim | folke/lazydev.nvim | 核心 | Neovim / Lua 开发体验增强 |
| friendly-snippets | rafamadriz/friendly-snippets | 核心 | 通用代码片段集合 |
| nvim-ts-autotag | windwp/nvim-ts-autotag | 核心 | HTML / JSX 标签自动闭合，确认不使用；磁盘目录可能仍在，可 `:Lazy clean` 清理 |

## 四、待深入使用的插件（尚未充分利用）

这些插件目前保留，但还没有真正用起来，后续逐步熟悉：

| 插件 | 当前状态 | 可以研究的方向 |
| --- | --- | --- |
| mini.ai | 基本只用默认的 `va(` / `viw` 这类基础对象 | LazyVim 配好的 `af` 函数、`ac` 类、`ao` 代码块、`ad` 数字、`ag` 整个 buffer、`u` / `U` 函数调用等增强对象 |
| no-neck-pain.nvim | 之前忘了为什么装，刚修好窄终端无效果的问题 | 用 `<leader>z` 切换居中专注模式，结合宽屏/超宽屏使用；另有 `:NoNeckPainResize`、`:NoNeckPainToggleLeftSide` 等命令 |
| conform.nvim | 当前没有配置外部 formatter，只用内置 `==` 缩进 | 以后装 `clang-format` / `stylua` / `shfmt` 等工具后，用 `<leader>cf` 做完整格式化 |

## 五、观察到的疑点（仅记录，未做任何修改）

1. `lua/plugins/example.lua` 第 3 行是 `if true then return {} end`，整个文件不产生任何插件（LazyVim starter 模板残留，可安全删除）。
2. `lua/plugins/lua-lsp.lua` 配置的是 `nvim-lspconfig` 的 `lua_ls`（含 LÖVE / LuaJIT 设置），但 `nvim-lspconfig` 已被禁用，因此这份配置当前不生效。
3. `lazyvim.json` 启用了 `lang.cmake`，其中 `neocmake` 依赖 LSP；因为 `nvim-lspconfig` 被禁用，它不会生效，但 `cmake-tools.nvim` 仍可用。
4. `lazy-lock.json` 与磁盘目录不一致：lock 中多出第三节那 9 个禁用条目。若要一致可执行 `:Lazy clean`（删除多余锁定条目）或 `:Lazy sync`。
5. `lua/config/lazy.lua` 中 `checker.enabled = true`，会周期性检查插件更新（`notify = false`，不弹通知）。
6. `lua/plugins/ctags.lua` 依赖 `PATH` 里的 universal-ctags 和 `~/.ctags.d/cxx.ctags`（安装脚本部署 `ctags/cxx.ctags`）。Windows 上改过 PATH 后要完全重开终端，确保 `:echo executable('ctags')` 返回 `1`。详见 `docs/cpp-navigation.md`。
7. `lua/config/options.lua` 里自定义了 `vim.g.root_spec`，根标记与 gutentags 保持一致，保证没有 `.git` 的项目（如解压的发布包）也能识别到正确项目根。

## 六、以后如何刷新这份清单

```bash
# 实际安装了哪些插件（最权威）
ls ~/.local/share/nvim/lazy          # Windows: %LOCALAPPDATA%\nvim-data\lazy

# 版本锁定记录
cat ~/.config/nvim/lazy-lock.json    # Windows: %LOCALAPPDATA%\nvim\lazy-lock.json

# 已启用的 extras
cat ~/.config/nvim/lazyvim.json

# Neovim 内查看 / 管理
:Lazy        # 插件面板
:LazyExtras  # extras 面板
```

需要重新生成本文时，以 `lazy.core.config.plugins` 里实际生效的插件、磁盘目录和 `lazy-lock.json` 为准，并同步更新第三节的禁用列表和第四节疑点。
