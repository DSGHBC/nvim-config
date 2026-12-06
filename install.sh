#!/usr/bin/env bash
# 一条命令恢复 nvim 工作状态（Linux / macOS / WSL）
# 用法:
#   bash <(curl -fsSL https://raw.githubusercontent.com/DSGHBC/nvim-config/main/install.sh)
# 可覆盖的变量:
#   NVIM_CONFIG_REPO  仓库地址
#   NVIM_BIN          nvim 可执行文件（默认 nvim）
set -euo pipefail

REPO_URL="${NVIM_CONFIG_REPO:-https://github.com/DSGHBC/nvim-config.git}"
NVIM_BIN="${NVIM_BIN:-nvim}"
TARGET="${XDG_CONFIG_HOME:-$HOME/.config}/nvim"

info() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[!]\033[0m %s\n' "$*"; }
die() { printf '\033[1;31m[x]\033[0m %s\n' "$*" >&2; exit 1; }

# ---------- 1. 依赖检查 ----------
command -v git >/dev/null 2>&1 || die "找不到 git，请先安装 git"
command -v "$NVIM_BIN" >/dev/null 2>&1 || die "找不到 $NVIM_BIN，请先安装 Neovim >= 0.11"

NVIM_VER="$("$NVIM_BIN" --version | head -1 | awk '{print $2}')"
if printf '%s\n0.11.0\n' "${NVIM_VER#v}" | sort -V -C; then
  die "Neovim 版本过低：$NVIM_VER（LazyVim v8 需要 >= 0.11）"
fi

# 软依赖：缺了不阻断，只是体验打折
command -v rg >/dev/null 2>&1 || warn "建议安装 ripgrep (rg)：搜索会退化为 grep"
command -v fd >/dev/null 2>&1 || command -v fdfind >/dev/null 2>&1 || warn "建议安装 fd：文件浏览/搜索会变慢"
command -v lazygit >/dev/null 2>&1 || warn "建议安装 lazygit：<leader>gg 不可用"
if ! command -v cc >/dev/null 2>&1 && ! command -v gcc >/dev/null 2>&1 && ! command -v clang >/dev/null 2>&1; then
  warn "没检测到 C 编译器：treesitter 语法高亮（38 个 parser）需要 cc/gcc/clang，首次启动会编译失败"
fi

# ---------- 2. 备份 / 更新 ----------
FRESH=1
if [ -e "$TARGET" ]; then
  ORIGIN="$(git -C "$TARGET" remote get-url origin 2>/dev/null || true)"
  REPO_NAME="$(basename "$REPO_URL" .git)"
  if [ -n "$ORIGIN" ] && { [ "$ORIGIN" = "$REPO_URL" ] || [ "${ORIGIN##*/}" = "$REPO_NAME" ] || [ "${ORIGIN##*/}" = "$REPO_NAME.git" ]; }; then
    info "已安装过，直接拉取更新：$TARGET"
    git -C "$TARGET" pull --ff-only || die "git pull 失败（本地改动或冲突），请到 $TARGET 手动处理"
    FRESH=0
  else
    BAK="$TARGET.bak.$(date +%Y%m%d-%H%M%S)"
    info "备份已有配置：$TARGET -> $BAK"
    mv "$TARGET" "$BAK"
  fi
fi

# ---------- 3. 拉取配置 ----------
if [ "$FRESH" -eq 1 ]; then
  info "clone $REPO_URL"
  git clone --depth 1 "$REPO_URL" "$TARGET"
fi

# ---------- 4. 按 lazy-lock.json 还原插件 ----------
info "还原插件（首次约 1-3 分钟，取决于网络）"
"$NVIM_BIN" --headless "+Lazy! restore" "+qa" ||
  die "Lazy restore 失败：打开 nvim 执行 :Lazy 查看日志，或 :Lazy restore 重试"

cat <<'EOF'

完成。下一步：

  nvim                    # 首次启动会自动编译 treesitter parser（1-2 分钟）
  :Lazy                   # 查看/更新插件
  :checkhealth            # 体检

常用维护：
  :Lazy restore           # 回到仓库里锁定的版本
  :Lazy update            # 升级插件，然后 git commit lazy-lock.json
EOF
