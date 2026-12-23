# 一条命令恢复 nvim 工作状态（Windows / PowerShell）
# 用法（PowerShell）:
#   irm https://raw.githubusercontent.com/DSGHBC/nvim-config/main/install.ps1 | iex
# 可覆盖的环境变量: NVIM_CONFIG_REPO / NVIM_BIN / TREE_SITTER_VERSION
$ErrorActionPreference = 'Stop'

$RepoUrl = if ($env:NVIM_CONFIG_REPO) { $env:NVIM_CONFIG_REPO } else { 'https://github.com/DSGHBC/nvim-config.git' }
$NvimBin = if ($env:NVIM_BIN) { $env:NVIM_BIN } else { 'nvim' }
$TsVersion = if ($env:TREE_SITTER_VERSION) { $env:TREE_SITTER_VERSION } else { '0.27.3' }
$TsMinVersion = '0.26.1'
$CtagsVersion = if ($env:CTAGS_VERSION) { $env:CTAGS_VERSION } else { '6.1.0' }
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

# ---------- 1.1 tree-sitter CLI（nvim-treesitter main 需要 >= 0.26.1） ----------
$tsOk = $false
if (Get-Command tree-sitter -ErrorAction SilentlyContinue) {
  $tsOut = & tree-sitter --version 2>$null
  $tsVer = if ("$tsOut" -match '(\d+\.\d+\.\d+)') { $Matches[1] } else { '' }
  try {
    if ($tsVer -and ([version]$tsVer -ge [version]$TsMinVersion)) { $tsOk = $true }
  } catch { }
  if (-not $tsOk) {
    Warn "tree-sitter CLI 版本过低：$(if ($tsVer) { $tsVer } else { '未知' })（需要 >= $TsMinVersion），自动更新"
  }
}
if (-not $tsOk) {
  if ($env:PROCESSOR_ARCHITECTURE -eq 'ARM64' -or $env:PROCESSOR_ARCHITEW6432 -eq 'ARM64') {
    $tsArch = 'arm64'
  } elseif ([Environment]::Is64BitOperatingSystem) {
    $tsArch = 'x64'
  } else {
    $tsArch = 'x86'
  }
  $tsUrl = "https://github.com/tree-sitter/tree-sitter/releases/download/v$TsVersion/tree-sitter-cli-windows-$tsArch.zip"
  $tsDir = Join-Path $env:LOCALAPPDATA 'Programs\tree-sitter'
  $tsTmp = Join-Path $env:TEMP ("tree-sitter-" + [guid]::NewGuid().ToString('N'))
  Info "安装 tree-sitter CLI v$TsVersion -> $(Join-Path $tsDir 'tree-sitter.exe')"
  try {
    New-Item -ItemType Directory -Force -Path $tsTmp | Out-Null
    $tsZip = Join-Path $tsTmp 'tree-sitter.zip'
    $oldProgress = $ProgressPreference
    $ProgressPreference = 'SilentlyContinue'
    try {
      Invoke-WebRequest -Uri $tsUrl -OutFile $tsZip -UseBasicParsing
    } finally {
      $ProgressPreference = $oldProgress
    }
    Expand-Archive -LiteralPath $tsZip -DestinationPath $tsTmp -Force
    $tsExe = Get-ChildItem -LiteralPath $tsTmp -Filter 'tree-sitter.exe' -Recurse | Select-Object -First 1
    if (-not $tsExe) { throw '压缩包里找不到 tree-sitter.exe' }
    New-Item -ItemType Directory -Force -Path $tsDir | Out-Null
    Copy-Item -LiteralPath $tsExe.FullName -Destination (Join-Path $tsDir 'tree-sitter.exe') -Force
  } catch {
    Die "安装 tree-sitter CLI 失败：$($_.Exception.Message)（下载地址：$tsUrl）"
  } finally {
    Remove-Item -LiteralPath $tsTmp -Recurse -Force -ErrorAction SilentlyContinue
  }
  $userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
  $userParts = @($userPath -split ';' | Where-Object { $_ })
  if ($userParts -notcontains $tsDir) {
    $newUserPath = (@($tsDir) + $userParts) -join ';'
    [Environment]::SetEnvironmentVariable('Path', $newUserPath, 'User')
    Info "已将 $tsDir 加入用户 PATH（新开的终端生效）"
  }
  if (@($env:Path -split ';') -notcontains $tsDir) { $env:Path = "$tsDir;$env:Path" }
  Info "tree-sitter CLI 就绪：$(& (Join-Path $tsDir 'tree-sitter.exe') --version)"
}

# ---------- 1.2 universal-ctags（gutentags / tags 跳转依赖） ----------
function Test-UniversalCtags([string]$exe) {
  try {
    $out = (& $exe --version 2>$null | Select-Object -First 1)
    return ("$out" -match 'Universal Ctags')
  } catch { return $false }
}
function Resolve-CtagsPath([string]$p) {
  if (-not $p) { return $null }
  $p = $p.Trim().Trim('"')
  if (-not $p) { return $null }
  if (Test-Path -LiteralPath $p -PathType Container) {
    foreach ($name in @('ctags.exe', 'ctags')) {
      $candidate = Join-Path $p $name
      if (Test-Path -LiteralPath $candidate -PathType Leaf) { $p = $candidate; break }
    }
  }
  if ((Test-Path -LiteralPath $p -PathType Leaf) -and (Test-UniversalCtags $p)) {
    return (Resolve-Path -LiteralPath $p).Path
  }
  return $null
}

$ctagsExe = $null
if ($env:CTAGS_BIN) {
  $ctagsExe = Resolve-CtagsPath $env:CTAGS_BIN
  if (-not $ctagsExe) { Die "CTAGS_BIN=$($env:CTAGS_BIN) 不是可用的 Universal Ctags 可执行文件" }
} else {
  $cmd = Get-Command ctags -ErrorAction SilentlyContinue
  if ($cmd) { $ctagsExe = Resolve-CtagsPath $cmd.Source }
}
if (-not $ctagsExe -and [Environment]::UserInteractive -and $Host.Name -eq 'ConsoleHost') {
  Info 'PATH 中未找到 Universal Ctags'
  try {
    $answer = Read-Host '如果本机已安装，请输入 ctags.exe 完整路径（留空则自动下载安装）'
    if ($answer) {
      $ctagsExe = Resolve-CtagsPath $answer
      if (-not $ctagsExe) { Warn "路径无效或不是 Universal Ctags：$answer，改为自动下载安装" }
    }
  } catch { }
}
if (-not $ctagsExe) {
  $ctagsDir = Join-Path $env:LOCALAPPDATA 'Programs\ctags'
  $ctagsTarget = Join-Path $ctagsDir 'ctags.exe'
  if ((Test-Path -LiteralPath $ctagsTarget) -and (Test-UniversalCtags $ctagsTarget)) {
    $ctagsExe = $ctagsTarget
  } else {
    if ([Environment]::Is64BitOperatingSystem) { $ctagsArch = 'x64' } else { $ctagsArch = 'x86' }
    $ctagsUrl = "https://github.com/universal-ctags/ctags-win32/releases/download/v$CtagsVersion/ctags-v$CtagsVersion-$ctagsArch.zip"
    $ctagsTmp = Join-Path $env:TEMP ("ctags-" + [guid]::NewGuid().ToString('N'))
    Info "安装 Universal Ctags v$CtagsVersion -> $ctagsTarget"
    try {
      New-Item -ItemType Directory -Force -Path $ctagsTmp | Out-Null
      $ctagsZip = Join-Path $ctagsTmp 'ctags.zip'
      $oldProgress = $ProgressPreference
      $ProgressPreference = 'SilentlyContinue'
      try {
        Invoke-WebRequest -Uri $ctagsUrl -OutFile $ctagsZip -UseBasicParsing
      } finally {
        $ProgressPreference = $oldProgress
      }
      Expand-Archive -LiteralPath $ctagsZip -DestinationPath $ctagsTmp -Force
      $ctagsFound = Get-ChildItem -LiteralPath $ctagsTmp -Filter 'ctags.exe' -Recurse | Select-Object -First 1
      if (-not $ctagsFound) { throw '压缩包里找不到 ctags.exe' }
      New-Item -ItemType Directory -Force -Path $ctagsDir | Out-Null
      Copy-Item -LiteralPath $ctagsFound.FullName -Destination $ctagsTarget -Force
    } catch {
      Die "安装 Universal Ctags 失败：$($_.Exception.Message)（可手动安装后设置环境变量 CTAGS_BIN 指向 ctags.exe，下载地址：$ctagsUrl）"
    } finally {
      Remove-Item -LiteralPath $ctagsTmp -Recurse -Force -ErrorAction SilentlyContinue
    }
    $ctagsExe = $ctagsTarget
  }
}
$ctagsDirFinal = Split-Path -Parent $ctagsExe
$userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
$userParts = @($userPath -split ';' | Where-Object { $_ })
if ($userParts -notcontains $ctagsDirFinal) {
  $newUserPath = (@($ctagsDirFinal) + $userParts) -join ';'
  [Environment]::SetEnvironmentVariable('Path', $newUserPath, 'User')
  Info "已将 $ctagsDirFinal 加入用户 PATH（新开的终端生效）"
}
if (@($env:Path -split ';') -notcontains $ctagsDirFinal) { $env:Path = "$ctagsDirFinal;$env:Path" }
Info "Universal Ctags 就绪：$(& $ctagsExe --version | Select-Object -First 1)"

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

# ---------- 3.1 部署 ctags 配置（~/.ctags.d/cxx.ctags） ----------
$ctagsCfgSrc = Join-Path $Target 'ctags\cxx.ctags'
$ctagsCfgDst = Join-Path $HOME '.ctags.d\cxx.ctags'
if (Test-Path -LiteralPath $ctagsCfgSrc) {
  New-Item -ItemType Directory -Force -Path (Split-Path -Parent $ctagsCfgDst) | Out-Null
  $srcText = Get-Content -Raw -LiteralPath $ctagsCfgSrc
  if (-not (Test-Path -LiteralPath $ctagsCfgDst)) {
    Copy-Item -LiteralPath $ctagsCfgSrc -Destination $ctagsCfgDst -Force
    Info "已部署 ctags 配置：$ctagsCfgDst"
  } elseif ((Get-Content -Raw -LiteralPath $ctagsCfgDst) -ne $srcText) {
    $bak = "$ctagsCfgDst.bak.$(Get-Date -Format 'yyyyMMdd-HHmmss')"
    Copy-Item -LiteralPath $ctagsCfgDst -Destination $bak -Force
    Warn "已备份原有 ctags 配置：$bak"
    Copy-Item -LiteralPath $ctagsCfgSrc -Destination $ctagsCfgDst -Force
    Info "已更新 ctags 配置：$ctagsCfgDst"
  }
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
