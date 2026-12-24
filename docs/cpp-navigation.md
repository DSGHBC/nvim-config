# C/C++ 代码跳转（ctags）

## 需求

经常需要从函数调用跳到函数定义。

以前的做法是用 `gd` 反复搜，或者开终端 grep，再手动打开对应的 `.hpp` / `.cpp`。太慢，而且容易找错重载。

## 方案

不用 LSP，使用：

- **universal-ctags**：生成项目符号索引 `.ctags`（安装脚本会自动准备，也可用 `CTAGS_BIN` 指定已有可执行文件）
- **vim-gutentags**：打开/保存文件时自动更新索引
- **fzf-lua**：模糊搜索 tags（LazyVim 的 fzf extra 已经提供）

这样既能跳到 `.cpp` 里的定义，也能跳到 `.hpp` 里的函数声明。

## 快捷键

光标停在函数名或调用上：

| 快捷键 | 作用 |
| --- | --- |
| `<C-]>` | 跳到定义/声明（有多个时跳第一个） |
| `g]` | C/C++ buffer 里列出所有匹配，手动选（重载、同名函数） |
| `<C-t>` | 跳回上一个位置 |
| `<leader>sy` | fzf 搜索整个项目的符号 |
| `<leader>sY` | fzf 搜索当前 buffer 的符号 |

`<leader>` 是空格键。`g]` 在其他文件类型里是 LazyVim 的 mini.ai 文本对象移动键；
在 C/C++ 里由 `ctags.lua` 按 buffer 重映射回 `:tselect`，也可以用
`:tselect <C-r><C-w>` 手动触发。

手动重建索引：

```vim
:GutentagsUpdate!
```

## 我自定义的部分

### `lua/plugins/ctags.lua`

- 启用 `ludovicchabant/vim-gutentags`
- tags 文件名设为 `.ctags`，和 `options.lua` 里的 `vim.opt.tags` 对应
- 项目根目录识别：`.git`、`CMakeLists.txt`、`Makefile`、`compile_commands.json`、`configure.ac`
- 排除目录：`.git`、`build`、`out`、`cmake-build-*`、`node_modules`
- 在 `c` / `cpp` / `objc` / `objcpp` / `cuda` buffer 里把 `g]` 重映射为 `:tselect`

### `lua/config/keymaps.lua`

新增了 `<leader>sy` 和 `<leader>sY` 两个 fzf tags 快捷键。

### `lua/config/options.lua`

`vim.g.root_spec` 的根标记和 `ctags.lua` 的 gutentags 根目录保持一致。
否则没有 `.git` 的发布包（如解压的 nlohmann-json）会被识别成子目录，
`<leader>sy` 传给 fzf-lua 的 cwd 不对，tag 的相对路径就打不开了。

### `ctags/cxx.ctags`（仓库里）

内容：

```text
# universal-ctags 选项（由 install.sh / install.ps1 部署到 ~/.ctags.d/cxx.ctags）
# 见 docs/cpp-navigation.md
--c++-kinds=+p
--c-kinds=+p
--fields=+iaS
--extras=+q
```

`+p` 让头文件里的函数原型也进索引，这是能跳到 `.hpp` 的关键。
注意：ctags 配置文件里的注释必须用 `#`，不能用 Lua 的 `--`，否则 ctags 会把注释当成
未知选项，报 `Unknown option`，导致 `gutentags` / `<leader>sY` 失败。
安装脚本会把它部署到 `~/.ctags.d/cxx.ctags`；已有内容不同会先备份成 `.bak.时间戳`。

## 注意事项

1. **这些 ctags 选项故意没写进 `lua/plugins/ctags.lua`。**
   本机 shell 是 PowerShell，gutentags 在 Windows 下会用 pwsh 调
   `update_tags.cmd`，带 `=` 的 `-O` 参数会被拆坏。
   所以统一放在 `~/.ctags.d/cxx.ctags`，让 universal-ctags 自己读。

2. **universal-ctags 和 `~/.ctags.d/cxx.ctags` 由安装脚本自动处理。**
   脚本会按以下顺序找 ctags：
   - 环境变量 `CTAGS_BIN`（指向 `ctags` 可执行文件或其所在目录）；
   - `PATH` 里已有的 universal-ctags；
   - 交互运行时提示输入已安装的 ctags 路径（留空则自动下载安装）；
   - Windows 下载到 `%LOCALAPPDATA%\Programs\ctags`，Linux/macOS 尝试用包管理器安装。
   版本可用 `CTAGS_VERSION` 覆盖（Windows 默认 `6.1.0`）。
   Windows 上脚本只改用户 PATH 注册表，已经打开的终端（Windows Terminal、
   VS Code 集成终端等）不会自动刷新环境变量；装完要完全关闭终端程序再重开，
   必要时注销/重启，然后在 nvim 里确认 `:echo executable('ctags')` 返回 `1`。
   如果不通过脚本部署，手动把 `ctags/cxx.ctags` 复制到 `~/.ctags.d/cxx.ctags`，
   否则只能跳到 `.cpp` 定义，跳不到 `.hpp` 声明。

3. 第一次打开一个项目会花一点时间建索引；大项目更明显。
   索引文件是项目根目录的 `.ctags`。
   Windows 上如果在索引还没跑完时退出 nvim，gutentags 会删掉正在生成的 `.ctags`；
   等它完成再退出，或执行 `:GutentagsUpdate!` 等结束后再退出。

4. ctags 是文本索引，不是编译器。宏、模板、条件编译特别复杂时可能不准；
   需要更精确的语义跳转时再考虑 clangd/LSP。

5. `<leader>sy` / `<leader>sY` 按了没反应，或 `<C-]>` 提示找不到 tag 时：
   - 在 nvim 里执行 `:echo executable('ctags')`，必须是 `1`，否则 gutentags 会被禁用、
     也不会生成 `.ctags`，按 `<leader>sy` 只会闪过一行“Tags file does not exist”；
   - 确认项目根目录有 `.ctags`，也可以执行 `:GutentagsUpdate!` 手动生成；
   - 用 `:lua print(LazyVim.root())` 看项目根是否正确（不是 `:echo LazyVim.root()`，
     那是 Vimscript 语法会报 `Undefined variable`）；
   - 用 `:lua print(vim.inspect(vim.fn.tagfiles()))` 看当前 buffer 能识别到哪些 tags 文件。
     fzf-lua 找不到 tags 时会回退提示 `tags`，所以报 `Tags file ('...\tags') does not exist`
     本质还是 `.ctags` 没找到。

6. `.ctags` 是生成文件，建议加进各个项目的 `.gitignore`，不要提交。
