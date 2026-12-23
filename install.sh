#!/usr/bin/env bash
# 一条命令恢复 nvim 工作状态（Linux / macOS / WSL）
# 用法:
#   bash <(curl -fsSL https://raw.githubusercontent.com/DSGHBC/nvim-config/main/install.sh)
# 可覆盖的变量:
#   NVIM_CONFIG_REPO  仓库地址
#   NVIM_BIN          nvim 可执行文件（默认 nvim）
#   TREE_SITTER_VERSION  tree-sitter CLI 版本（默认 0.27.3）
set -euo pipefail
export PATH="$HOME/.local/bin:$PATH"

REPO_URL="${NVIM_CONFIG_REPO:-https://github.com/DSGHBC/nvim-config.git}"
NVIM_BIN="${NVIM_BIN:-nvim}"
TARGET="${XDG_CONFIG_HOME:-$HOME/.config}/nvim"
TREE_SITTER_VERSION="${TREE_SITTER_VERSION:-0.27.3}"
TREE_SITTER_MIN_VERSION="0.26.1"
CTAGS_VERSION="${CTAGS_VERSION:-6.1.0}"
CTAGS_BIN="${CTAGS_BIN:-}"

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

# ---------- 1.1 tree-sitter CLI（nvim-treesitter main 需要 >= 0.26.1） ----------
ts_ok=0
if command -v tree-sitter >/dev/null 2>&1; then
  TS_VER="$(tree-sitter --version 2>/dev/null | awk '{print $2}')"
  if [ -n "$TS_VER" ] && printf '%s\n%s\n' "$TREE_SITTER_MIN_VERSION" "$TS_VER" | sort -V -C; then
    ts_ok=1
  else
    warn "tree-sitter CLI 版本过低：${TS_VER:-未知}（需要 >= $TREE_SITTER_MIN_VERSION），自动更新"
  fi
fi
if [ "$ts_ok" -eq 0 ]; then
  command -v curl >/dev/null 2>&1 || die "缺少 curl，无法下载 tree-sitter CLI"
  case "$(uname -s)/$(uname -m)" in
    Linux/x86_64) ts_asset="tree-sitter-linux-x64.gz" ;;
    Linux/aarch64|Linux/arm64) ts_asset="tree-sitter-linux-arm64.gz" ;;
    Darwin/x86_64) ts_asset="tree-sitter-macos-x64.gz" ;;
    Darwin/arm64) ts_asset="tree-sitter-macos-arm64.gz" ;;
    *) die "不支持的平台：$(uname -s)/$(uname -m)，请手动安装 tree-sitter >= $TREE_SITTER_MIN_VERSION" ;;
  esac
  ts_url="https://github.com/tree-sitter/tree-sitter/releases/download/v${TREE_SITTER_VERSION}/${ts_asset}"
  info "安装 tree-sitter CLI v${TREE_SITTER_VERSION} -> $HOME/.local/bin/tree-sitter"
  ts_tmp="$(mktemp -d)"
  if ! curl -fsSL --retry 2 "$ts_url" -o "$ts_tmp/tree-sitter.gz"; then
    rm -rf "$ts_tmp"
    die "下载 tree-sitter CLI 失败：$ts_url"
  fi
  mkdir -p "$HOME/.local/bin"
  if ! gzip -dc "$ts_tmp/tree-sitter.gz" > "$ts_tmp/tree-sitter"; then
    rm -rf "$ts_tmp"
    die "解压 tree-sitter CLI 失败"
  fi
  install -m 755 "$ts_tmp/tree-sitter" "$HOME/.local/bin/tree-sitter"
  rm -rf "$ts_tmp"
  hash -r 2>/dev/null || true
  info "tree-sitter CLI 就绪：$(tree-sitter --version)"
fi

# ---------- 1.2 universal-ctags（gutentags / tags 跳转依赖） ----------
is_universal_ctags() {
  [ -x "$1" ] || return 1
  local out
  out="$("$1" --version 2>/dev/null || true)"
  case "$out" in
    *"Universal Ctags"*) return 0 ;;
    *) return 1 ;;
  esac
}
resolve_ctags_path() {
  local p="$1"
  [ -n "$p" ] || return 1
  if [ -d "$p" ]; then
    if [ -x "$p/ctags" ]; then
      p="$p/ctags"
    elif [ -x "$p/ctags.exe" ]; then
      p="$p/ctags.exe"
    else
      return 1
    fi
  fi
  is_universal_ctags "$p" || return 1
  printf '%s\n' "$p"
}

CTAGS_EXE=""
if [ -n "$CTAGS_BIN" ]; then
  CTAGS_EXE="$(resolve_ctags_path "$CTAGS_BIN" || true)"
  [ -n "$CTAGS_EXE" ] || die "CTAGS_BIN=$CTAGS_BIN 不是可用的 Universal Ctags 可执行文件"
fi
if [ -z "$CTAGS_EXE" ] && command -v ctags >/dev/null 2>&1; then
  CTAGS_EXE="$(resolve_ctags_path "$(command -v ctags)" || true)"
fi
if [ -z "$CTAGS_EXE" ] && [ -t 0 ]; then
  info "PATH 中未找到 Universal Ctags"
  read -r -p "如果本机已安装，请输入 ctags 可执行文件路径（留空则自动安装/跳过）: " answer || answer=""
  if [ -n "$answer" ]; then
    CTAGS_EXE="$(resolve_ctags_path "$answer" || true)"
    [ -n "$CTAGS_EXE" ] || warn "路径无效或不是 Universal Ctags：$answer，改为自动安装"
  fi
fi
if [ -z "$CTAGS_EXE" ]; then
  installed=0
  SUDO=""
  can_sudo() {
    [ "$(id -u)" -eq 0 ] && return 0
    command -v sudo >/dev/null 2>&1 || return 1
    if [ -t 0 ]; then return 0; fi
    sudo -n true 2>/dev/null
  }
  [ "$(id -u)" -eq 0 ] || SUDO="sudo"
  if [ "$(uname -s)" = "Darwin" ] && command -v brew >/dev/null 2>&1; then
    info "安装 universal-ctags（brew）"
    brew install universal-ctags >/dev/null 2>&1 && installed=1 || warn "brew 安装 universal-ctags 失败"
  elif command -v apt-get >/dev/null 2>&1; then
    if can_sudo; then
      info "安装 universal-ctags（apt-get）"
      $SUDO apt-get install -y universal-ctags >/dev/null 2>&1 && installed=1 || warn "apt-get 安装 universal-ctags 失败"
    else
      warn "需要 sudo 才能用 apt-get 安装 universal-ctags，跳过自动安装"
    fi
  elif command -v dnf >/dev/null 2>&1; then
    if can_sudo; then
      info "安装 universal-ctags（dnf）"
      $SUDO dnf install -y ctags >/dev/null 2>&1 && installed=1 || warn "dnf 安装 ctags 失败"
    fi
  elif command -v pacman >/dev/null 2>&1; then
    if can_sudo; then
      info "安装 universal-ctags（pacman）"
      $SUDO pacman -S --noconfirm ctags >/dev/null 2>&1 && installed=1 || warn "pacman 安装 ctags 失败"
    fi
  elif command -v apk >/dev/null 2>&1; then
    if can_sudo; then
      info "安装 universal-ctags（apk）"
      $SUDO apk add ctags >/dev/null 2>&1 && installed=1 || warn "apk 安装 ctags 失败"
    fi
  fi
  if [ "$installed" -eq 1 ] && command -v ctags >/dev/null 2>&1; then
    CTAGS_EXE="$(resolve_ctags_path "$(command -v ctags)" || true)"
  fi
  if [ -z "$CTAGS_EXE" ]; then
    warn "未找到 Universal Ctags：gutentags 和 <leader>sy 会失效。请手动安装后设置 CTAGS_BIN=/path/to/ctags 重跑脚本"
  fi
fi
if [ -n "$CTAGS_EXE" ]; then
  if ! command -v ctags >/dev/null 2>&1; then
    mkdir -p "$HOME/.local/bin"
    ln -sf "$CTAGS_EXE" "$HOME/.local/bin/ctags"
    hash -r 2>/dev/null || true
    info "已链接 ctags -> $HOME/.local/bin/ctags（确保该目录在 PATH 中）"
  fi
  CTAGS_VER="$("$CTAGS_EXE" --version 2>/dev/null || true)"
  CTAGS_VER="${CTAGS_VER%%$'\n'*}"
  info "Universal Ctags 就绪：$CTAGS_EXE（$CTAGS_VER）"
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

# ---------- 3.1 部署 ctags 配置（~/.ctags.d/cxx.ctags） ----------
CTAGS_CFG_SRC="$TARGET/ctags/cxx.ctags"
if [ -f "$CTAGS_CFG_SRC" ]; then
  mkdir -p "$HOME/.ctags.d"
  CTAGS_CFG_DST="$HOME/.ctags.d/cxx.ctags"
  if [ ! -f "$CTAGS_CFG_DST" ]; then
    cp "$CTAGS_CFG_SRC" "$CTAGS_CFG_DST"
    info "已部署 ctags 配置：$CTAGS_CFG_DST"
  elif ! cmp -s "$CTAGS_CFG_SRC" "$CTAGS_CFG_DST"; then
    BAK="$CTAGS_CFG_DST.bak.$(date +%Y%m%d-%H%M%S)"
    cp "$CTAGS_CFG_DST" "$BAK"
    warn "已备份原有 ctags 配置：$BAK"
    cp "$CTAGS_CFG_SRC" "$CTAGS_CFG_DST"
    info "已更新 ctags 配置：$CTAGS_CFG_DST"
  fi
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
