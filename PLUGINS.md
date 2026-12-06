# Neovim 插件清单

> 生成时间：2026-10-05 02:26
> 环境：Neovim v0.12.5 (nvim 0.12.5, LuaJIT) · LazyVim + lazy.nvim
> 数据来源：`lazy-lock.json`、磁盘目录 `~/.local/share/nvim/lazy/`、`lua/config/lazy.lua`、`lua/plugins/*.lua`、`lazyvim.json`

## 一、总览

 | 项目                         | 值                                                                            |
 | ---                          | ---                                                                           |
 | 插件管理器                   | lazy.nvim（bootstrap 于 `lua/config/lazy.lua`）                               |
 | 配置框架                     | LazyVim（`{ "LazyVim/LazyVim", import = "lazyvim.plugins" }`）                |
 | 自定义插件 spec 目录         | `lua/plugins/`                                                                |
 | 实际安装插件总数             | **31**（含 lazy.nvim 与 LazyVim 自身）                                        |
 | ├ LazyVim 核心自带           | 24                                                                            |
 | ├ LazyVim extras 引入        | 2                                                                             |
 | └ 自己新增（`lua/plugins/`） | 5                                                                             |
 | 声明但尚未安装               | 1（nvim-c3）                                                                  |
 | 显式禁用                     | 8（磁盘目录已清理，lock 中仍有残留条目）                                      |
 | 已启用的 extras              | `lazyvim.plugins.extras.editor.fzf`、`lazyvim.plugins.extras.editor.neo-tree` |
 | 插件安装目录                 | `~/.local/share/nvim/lazy/`                                                   |
 | 版本锁定                     | `lazy-lock.json`                                                              |

## 二、当前生效的插件（31 个）

### 1. 框架与核心（2）

 | 插件      | 仓库            | 来源         | 作用 / 备注                              |
 | ---       | ---             | ---          | ---                                      |
 | lazy.nvim | folke/lazy.nvim | LazyVim 核心 | 插件管理器本体，负责安装 / 懒加载 / 锁定 |
 | LazyVim   | LazyVim/LazyVim | 核心         | 配置发行版，提供默认 spec 与选项         |

### 2. 界面 / 外观（8）

| 插件 | 仓库 | 来源 | 作用 / 备注 |
| --- | --- | --- | --- |
| tokyonight.nvim | folke/tokyonight.nvim | 核心 | 默认配色方案 |
| catppuccin | catppuccin/nvim | 核心 | 备选配色方案 |
| lualine.nvim | nvim-lualine/lualine.nvim | 核心 | 底部状态栏 |
| bufferline.nvim | akinsho/bufferline.nvim | 核心 | 顶部 buffer / 标签栏 |
| noice.nvim | folke/noice.nvim | 核心 | 替换 cmdline / message / popupmenu UI |
| nui.nvim | MunifTanjim/nui.nvim | 核心（依赖） | UI 组件库，被 noice / neo-tree 依赖 |
| mini.icons | nvim-mini/mini.icons | 核心 | 文件类型图标库 |
| no-neck-pain.nvim | shortcuts/no-neck-pain.nvim | **自定义** | 居中单栏专注模式，`<leader>z` 切换（`lua/plugins/no-neck-pain.lua`） |

### 3. 编辑增强（8）

| 插件 | 仓库 | 来源 | 作用 / 备注 |
| --- | --- | --- | --- |
| mini.ai | nvim-mini/mini.ai | 核心 | 增强 `a` / `i` 文本对象 |
| mini.pairs | nvim-mini/mini.pairs | 核心 | 自动补全配对括号 |
| nvim-surround | kylechui/nvim-surround | **自定义** | 增 / 删 / 改包围符号（`lua/plugins/surround.lua`） |
| flash.nvim | folke/flash.nvim | 核心 | 屏幕内快速跳转 |
| ts-comments.nvim | folke/ts-comments.nvim | 核心 | 按语法树给出正确注释符 |
| todo-comments.nvim | folke/todo-comments.nvim | 核心 | TODO / FIXME 高亮与检索 |
| tabular | godlygeek/tabular | **自定义** | 文本对齐，`ga` / `:Tabularize`（`lua/plugins/tabular.lua`） |
| pathfinder.nvim | HawkinsT/pathfinder.nvim | **自定义** | 定位 / 跳转增强，`event = "VeryLazy"`（`lua/plugins/pathfinder.lua`） |

### 4. 文件浏览与搜索（4）

| 插件 | 仓库 | 来源 | 作用 / 备注 |
| --- | --- | --- | --- |
| snacks.nvim | folke/snacks.nvim | 核心 | picker / explorer / 终端 / 通知等大杂烩 |
| fzf-lua | ibhagwan/fzf-lua | **extra** `editor.fzf` | 模糊查找（接管 LazyVim 的 picker） |
| neo-tree.nvim | nvim-neo-tree/neo-tree.nvim | **extra** `editor.neo-tree` | 侧边文件树 |
| grug-far.nvim | MagicDuck/grug-far.nvim | 核心 | 项目级查找与替换 |

### 5. Git（1）

| 插件 | 仓库 | 来源 | 作用 / 备注 |
| --- | --- | --- | --- |
| gitsigns.nvim | lewis6991/gitsigns.nvim | 核心 | hunk 标记、暂存、blame |

### 6. 格式化与语法树（4）

| 插件 | 仓库 | 来源 | 作用 / 备注 |
| --- | --- | --- | --- |
| conform.nvim | stevearc/conform.nvim | 核心 | 格式化调度（配合外部工具 / LSP） |
| nvim-treesitter | nvim-treesitter/nvim-treesitter | 核心 | 语法高亮与缩进（磁盘已编译约 40 个 parser） |
| nvim-treesitter-textobjects | nvim-treesitter/nvim-treesitter-textobjects | 核心 | 函数 / 类 / 参数等代码对象 |
| nvim-ts-autotag | windwp/nvim-ts-autotag | 核心 | HTML / JSX 标签自动闭合 |

### 7. 会话、工具与依赖库（4）

| 插件 | 仓库 | 来源 | 作用 / 备注 |
| --- | --- | --- | --- |
| persistence.nvim | folke/persistence.nvim | 核心 | 会话自动保存 / 恢复 |
| which-key.nvim | folke/which-key.nvim | 核心 | 按键序列提示 |
| flatten.nvim | willothy/flatten.nvim | **自定义** | 终端内嵌 nvim 复用同一实例，`lazy = false, priority = 1001`（`lua/plugins/flatten.lua`） |
| plenary.nvim | nvim-lua/plenary.nvim | 核心（依赖） | Lua 工具库 |

> 计数核对：2 + 8 + 8 + 4 + 1 + 4 + 4 = **31**，与 `~/.local/share/nvim/lazy/` 下的目录数一致。

## 三、已在配置中声明、但当前未安装（1）

| 插件 | 仓库 | 声明位置 | 说明 |
| --- | --- | --- | --- |
| nvim-c3 | ManuLinares/nvim-c3 | `lua/plugins/nvim-c3.lua` | 磁盘无目录、`lazy-lock.json` 无记录，说明声明后尚未执行 `:Lazy sync`；其 spec 带 `build = require("c3").update()` |

## 四、显式禁用的插件（8）

来源：`lua/plugins/disable.lua`（`enabled = false`）。lazy.nvim 清理后磁盘目录已删除，但 `lazy-lock.json` 中仍保留旧条目。

| 插件 | 仓库 | 原属 | 备注 |
| --- | --- | --- | --- |
| nvim-lspconfig | neovim/nvim-lspconfig | LazyVim 核心 | 禁用后 LazyVim 的 LSP 集成不启用 |
| mason.nvim | mason-org/mason.nvim | 核心 | LSP / 工具安装器（磁盘上 `~/.local/share/nvim/mason/packages` 仍留有早先装好的 server） |
| mason-lspconfig.nvim | mason-org/mason-lspconfig.nvim | 核心 | mason 与 lspconfig 的桥接 |
| nvim-lint | mfussenegger/nvim-lint | 核心 | lint 调度 |
| trouble.nvim | folke/trouble.nvim | 核心 | 诊断列表 UI |
| blink.cmp | saghen/blink.cmp | 核心 | 补全引擎 |
| lazydev.nvim | folke/lazydev.nvim | 核心 | Neovim / Lua 开发体验增强 |
| friendly-snippets | rafamadriz/friendly-snippets | 核心 | 通用代码片段集合 |

## 五、观察到的疑点（仅记录，未做任何修改）

1. `lua/plugins/pathfinder.lua` 的 `config` 里调用的是 `require("nvim-surround").setup(...)`，与 `lua/plugins/surround.lua` 重复，看起来是复制粘贴遗留；pathfinder 本身并未被配置。
2. `lua/plugins/example.lua` 第 3 行是 `if true then return {} end`，整个文件不产生任何插件（LazyVim starter 模板残留，可安全删除）。
3. `lua/plugins/lua-lsp.lua` 配置的是 `nvim-lspconfig` 的 `lua_ls`（含 LÖVE / LuaJIT 设置），但 `nvim-lspconfig` 已被禁用，因此这份配置当前不生效。
4. `lazy-lock.json` 与磁盘目录不一致：lock 中多出第四节那 8 个条目。若要一致可执行 `:Lazy clean`（删除多余锁定条目）或 `:Lazy sync`。
5. `lua/config/lazy.lua` 中 `checker.enabled = true`，会周期性检查插件更新（`notify = false`，不弹通知）。

## 六、以后如何刷新这份清单

```bash
# 实际安装了哪些插件（最权威）
ls ~/.local/share/nvim/lazy

# 版本锁定记录
cat ~/.config/nvim/lazy-lock.json

# 已启用的 extras
cat ~/.config/nvim/lazyvim.json

# Neovim 内查看 / 管理
:Lazy        # 插件面板
:LazyExtras  # extras 面板
```
