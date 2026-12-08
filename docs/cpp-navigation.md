# C/C++ 代码跳转（ctags）

## 需求

经常需要从函数调用跳到函数定义。

以前的做法是用 `gd` 反复搜，或者开终端 grep，再手动打开对应的 `.hpp` / `.cpp`。太慢，而且容易找错重载。

## 方案

不用 LSP，使用：

- **universal-ctags**：生成项目符号索引 `.ctags`
- **vim-gutentags**：打开/保存文件时自动更新索引
- **fzf-lua**：模糊搜索 tags（LazyVim 的 fzf extra 已经提供）

这样既能跳到 `.cpp` 里的定义，也能跳到 `.hpp` 里的函数声明。

## 快捷键

光标停在函数名或调用上：

| 快捷键 | 作用 |
| --- | --- |
| `<C-]>` | 跳到定义/声明（有多个时跳第一个） |
| `g]` | 列出所有匹配，手动选（适合重载、同名函数） |
| `<C-t>` | 跳回上一个位置 |
| `<leader>sy` | fzf 搜索整个项目的符号 |
| `<leader>sY` | fzf 搜索当前 buffer 的符号 |

`<leader>` 是空格键。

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

### `lua/config/keymaps.lua`

新增了 `<leader>sy` 和 `<leader>sY` 两个 fzf tags 快捷键。

### `~/.ctags.d/cxx.ctags`（不在仓库里）

内容：

```text
--c++-kinds=+p
--c-kinds=+p
--fields=+iaS
--extras=+q
```

`+p` 让头文件里的函数原型也进索引，这是能跳到 `.hpp` 的关键。

## 注意事项

1. **这些 ctags 选项故意没写进 `lua/plugins/ctags.lua`。**
   本机 shell 是 PowerShell，gutentags 在 Windows 下会用 pwsh 调
   `update_tags.cmd`，带 `=` 的 `-O` 参数会被拆坏。
   所以统一放在 `~/.ctags.d/cxx.ctags`，让 universal-ctags 自己读。

2. 换机器或重装系统时，记得恢复 `~/.ctags.d/cxx.ctags`，否则只能跳到 `.cpp`
   定义，跳不到 `.hpp` 声明。

3. 第一次打开一个项目会花一点时间建索引；大项目更明显。
   索引文件是项目根目录的 `.ctags`。

4. ctags 是文本索引，不是编译器。宏、模板、条件编译特别复杂时可能不准；
   需要更精确的语义跳转时再考虑 clangd/LSP。

5. 如果 `<C-]>` 提示找不到 tag，先确认项目根目录有 `.ctags`，
   或者执行一次 `:GutentagsUpdate!`。
