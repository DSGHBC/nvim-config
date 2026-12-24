# nvim

LazyVim 配置。插件不存仓库里，靠 `lazy-lock.json` 锁版本重下。

## 恢复

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/DSGHBC/nvim-config/main/install.sh)
```

Windows:

```powershell
irm https://raw.githubusercontent.com/DSGHBC/nvim-config/main/install.ps1 | iex
```

脚本会备份已有的 `~/.config/nvim`（Windows 是 `%LOCALAPPDATA%\nvim`），clone/更新，
按 `lazy-lock.json` 还原插件，并准备 tree-sitter CLI、universal-ctags 和 ctags 配置。
Windows 上 PATH 改动要重开终端才生效。

手动两步也行（不会自动准备 ctags，需自己装 universal-ctags 并把 `ctags/cxx.ctags` 复制到 `~/.ctags.d/cxx.ctags`）：

```bash
git clone https://github.com/DSGHBC/nvim-config.git ~/.config/nvim
nvim --headless "+Lazy! restore" +qa
```

## 依赖

必须：nvim >= 0.11、git、curl、C 编译器（编 treesitter parser 用）、universal-ctags。
脚本会自动安装 tree-sitter CLI（>= 0.26.1）：Linux/macOS 装到 `~/.local/bin/tree-sitter`，Windows 装到 `%LOCALAPPDATA%\Programs\tree-sitter` 并加入用户 PATH；可设 `TREE_SITTER_VERSION` 覆盖版本。
脚本也会自动准备 universal-ctags：优先用 `CTAGS_BIN`，其次找 PATH，找不到会提示输入已有路径或自动下载/安装，并把 `ctags/cxx.ctags` 部署到 `~/.ctags.d/cxx.ctags`；可设 `CTAGS_VERSION` 覆盖 Windows 下载版本。Windows 上装完要完全关闭并重开终端（包括 Windows Terminal / VS Code 集成终端）让 PATH 生效。
可选：rg、fd、lazygit。

网络不好先设代理，git 和 lazy.nvim 都读环境变量：

```bash
export https_proxy=http://127.0.0.1:7890
```

## 说明

- 不用 LSP：`lua/plugins/disable.lua` 关掉了 lspconfig、mason、blink、lint。
- 本机私有配置写 `lua/config/local.lua`，已 ignore，新机器上没有这个文件也不报错。

## 自定义文档

新增定制的需求、快捷键和踩过的坑记录在 [docs/README.md](docs/README.md)。

## 维护

`:Lazy update` 之后提交 `lazy-lock.json`；想退回仓库里的版本用 `:Lazy restore`。
