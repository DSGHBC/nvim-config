# 一条命令恢复 nvim 工作状态（Windows / PowerShell）
# 用法（PowerShell）:
#   irm https://raw.githubusercontent.com/DSGHBC/nvim-config/main/install.ps1 | iex
# 可覆盖的环境变量: NVIM_CONFIG_REPO / NVIM_BIN
$ErrorActionPreference = 'Stop'

$RepoUrl = if ($env:NVIM_CONFIG_REPO) { $env:NVIM_CONFIG_REPO } else { 'https://github.com/DSGHBC/nvim-config.git' }
$NvimBin = if ($env:NVIM_BIN) { $env:NVIM_BIN } else { 'nvim' }
$ConfigRoot = if ($env:XDG_CONFIG_HOME) { $env:XDG_CONFIG_HOME } else { $env:LOCALAPPDATA }
$Target = Join-Path $ConfigRoot 'nvim'

function Info($msg) { Write-Host "==> $msg" -ForegroundColor Blue }
function Warn($msg) { Write-Host "[!] $msg" -ForegroundColor Yellow }
function Die($msg) { Write-Host "[x] $msg" -ForegroundColor Red; exit 1 }

# ---------- 1. 依赖检查 ----------
if (-not (Get-Command git -ErrorAction SilentlyContinue)) { Die '找不到 git：winget install --id Git.Git -e' }
if (-not (Get-Command $NvimBin -ErrorAction SilentlyContinue)) { Die '找不到 nvim：winget install --id Neovim.Neovim -e' }

$verLine = (& $NvimBin --version | Select-Object -First 1)
$ver = ($verLine -split '\s+')[1].TrimStart('v')
$verCore = ($ver -split '-')[0]
if ([version]$verCore -lt [version]'0.11.0') {
  Die "Neovim 版本过低：$verLine（LazyVim v8 需要 >= 0.11）"
}

foreach ($tool in @('rg', 'fd', 'lazygit')) {
  if (-not (Get-Command $tool -ErrorAction SilentlyContinue)) {
    Warn "建议安装 $tool（scoop/winget），缺失会影响搜索/文件浏览/Git 面板"
  }
}
# treesitter 编译：有 cc/clang/zig 之一即可
$hasCC = $false
foreach ($cc in @('cc', 'clang', 'zig')) {
  if (Get-Command $cc -ErrorAction SilentlyContinue) { $hasCC = $true }
}
if (-not $hasCC) {
  Warn '没检测到 C 编译器（MSVC Build Tools / clang / zig）：treesitter parser 首次启动会编译失败'
}

# ---------- 2. 备份 / 更新 ----------
$fresh = $true
if (Test-Path $Target) {
  $isOurs = $false
  if (Test-Path (Join-Path $Target '.git')) {
    $url = git -C $Target remote get-url origin 2>$null
    $repoName = (($RepoUrl -split '/')[-1]) -replace '\.git$', ''
    if ($LASTEXITCODE -eq 0 -and $url -match [regex]::Escape($repoName)) { $isOurs = $true }
  }
  if ($isOurs) {
    Info "已安装过，直接拉取更新：$Target"
    git -C $Target pull --ff-only
    if ($LASTEXITCODE -ne 0) { Die 'git pull 失败，请到该目录手动处理冲突' }
    $fresh = $false
  } else {
    $bak = "$Target.bak.$(Get-Date -Format 'yyyyMMdd-HHmmss')"
    Info "备份已有配置：$Target -> $bak"
    Move-Item -LiteralPath $Target -Destination $bak
  }
}

# ---------- 3. 拉取配置 ----------
if ($fresh) {
  Info "clone $RepoUrl"
  git clone --depth 1 $RepoUrl $Target
  if ($LASTEXITCODE -ne 0) { Die 'git clone 失败，检查网络/代理' }
}

# ---------- 4. 按 lazy-lock.json 还原插件 ----------
Info '还原插件（首次约 1-3 分钟，取决于网络）'
& $NvimBin --headless '+Lazy! restore' '+qa'
if ($LASTEXITCODE -ne 0) { Die 'Lazy restore 失败：打开 nvim 执行 :Lazy 查看日志' }

Write-Host @'

完成。下一步：

  nvim                    # 首次启动会自动编译 treesitter parser（1-2 分钟）
  :Lazy                   # 查看/更新插件
  :checkhealth            # 体检

常用维护：
  :Lazy restore           # 回到仓库里锁定的版本
  :Lazy update            # 升级插件，然后 git commit lazy-lock.json
'@ -ForegroundColor Green
