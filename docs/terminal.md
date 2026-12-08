# 终端与 PowerShell

## 需求

Windows 下 Neovim 的 `:terminal` 默认打开 `cmd`，不好用。希望终端和 `:!`
命令都走 PowerShell。

## 我自定义的部分

在 `lua/config/options.lua` 里调用 LazyVim 自带的终端配置：

```lua
if vim.fn.has("win32") == 1 then
  LazyVim.terminal.setup("pwsh")
end
```

`LazyVim.terminal.setup("pwsh")` 会：

- 优先使用 `pwsh`（PowerShell 7）
- 没有 `pwsh` 时回退到 `powershell`（Windows PowerShell）
- 自动配置 `shellcmdflag`、`shellredir`、`shellpipe`、`shellquote` 等

## 快捷键

| 快捷键 | 模式 | 作用 |
| --- | --- | --- |
| `<Esc><Esc>` | 终端 | 退出终端模式，回到普通模式 |

单击 `<Esc>` 仍然会传给终端里正在运行的程序；只有快速按两次才会退出。

配置在 `lua/config/keymaps.lua`：

```lua
vim.keymap.set("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })
```

## 注意事项

1. 这个设置不只影响 `:terminal`，也会影响 `:!`、`system()` 以及插件里通过
   `&shell` 执行的命令。LazyVim 已经处理了大部分 PowerShell 差异，但个别插件
   仍可能不兼容。

2. `vim-gutentags` 就踩过这个坑：它用 `&shell` 调 Windows 批处理脚本，
   PowerShell 会把 `-O "--c++-kinds=+p"` 这类参数拆坏。所以 ctags 的选项放在
   `~/.ctags.d/cxx.ctags`，而不是 gutentags 的 `extra_args`。
   详见 [cpp-navigation.md](cpp-navigation.md)。

3. 如果以后换回 `cmd`，把上面那段 `LazyVim.terminal.setup("pwsh")` 删掉或注释掉即可。
