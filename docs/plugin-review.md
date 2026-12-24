# 插件逐个确认清单（minimal 分支）

目的：在不动手删除任何插件前，逐个确认是否保留，避免误删已经习惯的 LazyVim 功能。
分支：`minimal`（已合并回 `main`）。确认过程中逐步记录「保留 / 删除 / 替换 / 最后处理」。

- 保留：继续使用
- 删除：从配置中移除
- 替换：删掉后用更小的插件/自写配置替代

## 当前生效插件（34 个）

### 框架与核心

| 插件 | 用途 | 删除影响 | 决策 |
| --- | --- | --- | --- |
| lazy.nvim | 插件管理器 | 没有插件管理器（除非完全不用插件） | 保留 |
| LazyVim | 配置框架，提供大量默认插件、键位、选项 | 变成纯 lazy.nvim 配置，需要自己补常用键位和选项（目标最终状态，但需最后处理） | 最后处理 |

### 界面 / 外观

| 插件 | 用途 | 删除影响 | 决策 |
| --- | --- | --- | --- |
| tokyonight.nvim | 默认配色 | 失去当前配色，可换别的或自选 | 保留 |
| catppuccin | 备选配色 | 如果不用就无影响 | 保留 |
| lualine.nvim | 底部状态栏 | 没有状态栏 | 保留 |
| bufferline.nvim | 顶部 buffer/标签栏 | 没有顶部 buffer 列表 | 保留 |
| noice.nvim | 消息框、cmdline、通知 UI | 恢复 Neovim 默认消息/cmdline；同时可能少掉依赖 nui 的一层 | 保留 |
| nui.nvim | UI 组件库 | 如果删 noice/neo-tree 后不再需要它 | 保留 |
| mini.icons | 文件类型图标库 | 图标消失或退化 | 保留 |
| which-key.nvim | 按键序列提示 | 不再提示菜单快捷键 | 保留 |
| no-neck-pain.nvim | 居中单栏专注模式，`<leader>z` | 失去 `<leader>z` 功能 | 保留（待深入使用） |

### 编辑增强

| 插件 | 用途 | 删除影响 | 决策 |
| --- | --- | --- | --- |
| mini.ai | 增强 `a` / `i` 文本对象（也占用 `g]`） | 失去增强文本对象和 `g]` 文本对象移动；C/C++ 的 `g]` 仍由 ctags 配置覆盖 | 保留（待深入使用） |
| mini.pairs | 自动补全配对括号 | 不会自动补括号 | 保留 |
| nvim-surround | 增/删/改包围符号（自定义） | 失去 surround 操作 | 保留 |
| flash.nvim | 屏幕内快速跳转（LazyVim 默认 `s`） | 失去 flash 跳转 | 保留 |
| ts-comments.nvim | 按语法树给出正确注释符 | 注释退回 Neovim 默认行为 | 保留 |
| todo-comments.nvim | TODO/FIXME 高亮与检索 | 无 TODO 高亮和列表 | 保留 |
| tabular | 文本对齐，`ga` / `:Tabularize`（自定义） | 失去对齐功能 | 保留 |
| pathfinder.nvim | 定位增强，开箱即用（自定义） | 失去 pathfinder | 保留 |
| flatten.nvim | 终端内嵌 nvim 复用实例（自定义） | 终端里再开 nvim 回到嵌套行为 | 保留 |

### 文件浏览与搜索

| 插件 | 用途 | 删除影响 | 决策 |
| --- | --- | --- | --- |
| snacks.nvim | LazyVim 核心大杂烩：picker/dashboard/终端/通知等 | 可能影响 LazyVim 的默认 picker、启动页、通知等；`<leader>sy` 仍可用 fzf-lua | 最后处理 |
| fzf-lua | 模糊查找，`<leader>sy` / `<leader>sY` 依赖它 | 失去项目的 tags 选择和大部分模糊搜索 | 保留 |
| neo-tree.nvim | 侧边文件树 | 失去文件树；依赖 nui.nvim、plenary.nvim | 保留 |
| grug-far.nvim | 项目级查找替换 | 失去批量替换 UI | 保留 |

### Git

| 插件 | 用途 | 删除影响 | 决策 |
| --- | --- | --- | --- |
| gitsigns.nvim | hunk 标记、暂存、blame | 失去 git 行内标记和操作 | 保留 |

### 格式化、语法树与代码索引

| 插件 | 用途 | 删除影响 | 决策 |
| --- | --- | --- | --- |
| conform.nvim | 格式化调度 | 失去保存/手动格式化统一入口（仍可用外置命令/其他方式） | 保留（待深入使用） |
| nvim-treesitter | 语法高亮与缩进 | 失去 treesitter 高亮/缩进，退回正则高亮 | 保留 |
| nvim-treesitter-textobjects | 函数/类/参数等代码对象 | 失去 treesitter 文本对象 | 保留 |
| nvim-ts-autotag | HTML/JSX 标签自动闭合 | HTML/JSX 不再自动补闭合标签 | 删除 |
| cmake-tools.nvim | CMake 配置/构建/运行（extra `lang.cmake`） | 失去 CMake 集成（neocmake LSP 本来就禁用） | 保留 |
| vim-gutentags | 自动生成/更新 `.ctags`（自定义） | 失去自动索引，`<leader>sy` / `<leader>sY` 依赖它生成 tags | 保留 |

### 语言支持

| 插件 | 用途 | 删除影响 | 决策 |
| --- | --- | --- | --- |
| nvim-c3 | C3 语言支持（自定义） | 失去 C3 相关支持 | 保留 |

### 会话与依赖库

| 插件 | 用途 | 删除影响 | 决策 |
| --- | --- | --- | --- |
| persistence.nvim | 会话自动保存/恢复 | 失去自动恢复上次会话 | 保留 |
| plenary.nvim | Lua 工具库，多个插件的依赖 | 依赖它的插件可能不可用（如 neo-tree 等） | 保留 |

## 已禁用插件（8 个，当前不生效）

来源：`lua/plugins/disable.lua`。后续可以只从 `lazy-lock.json` 清理残留，不需要再决定是否保留功能。

| 插件 | 说明 |
| --- | --- |
| nvim-lspconfig | 已禁用，C/C++ 跳转改用 ctags |
| mason.nvim | 已禁用 |
| mason-lspconfig.nvim | 已禁用 |
| nvim-lint | 已禁用 |
| trouble.nvim | 已禁用 |
| blink.cmp | 已禁用 |
| lazydev.nvim | 已禁用 |
| friendly-snippets | 已禁用 |

## 确认后的处理顺序

1. 按分组逐项确认「保留 / 删除 / 替换」。
2. 删除时先从 `lua/plugins/` 和依赖关系下手，再更新 `lazy-lock.json` 与 `PLUGINS.md`。
3. 逐步去掉 LazyVim 默认行为时，同步补齐需要保留的常用键位和选项。
4. 每一步都在 `minimal` 分支提交，保持可回滚。
