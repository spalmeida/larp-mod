@echo off
setlocal
title larp-mod
rem ==========================================================================
rem  larp-mod: baixa/atualiza o mod, instala em Larp\bin e abre o jogo.
rem  Fica na mesma pasta do Iniciar-Larp.bat (a que tem a pasta "Larp").
rem
rem  Abrir o jogo no final: 1 = sim, 0 = so instalar/atualizar o mod
set "LARPMOD_INICIAR=1"
rem ==========================================================================
set "LARPMOD_SELF=%~f0"
powershell -NoProfile -ExecutionPolicy Bypass -Command "$t=[IO.File]::ReadAllText($env:LARPMOD_SELF); iex $t.Substring($t.LastIndexOf('#==PS'+'==#'))"
if errorlevel 1 pause
exit /b
#==PS==#
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

$RepoUrl = 'https://github.com/spalmeida/larp-mod.git'
$batDir  = Split-Path -Parent $env:LARPMOD_SELF
$repo    = Join-Path $batDir 'larp-mod'
$larp    = if ($env:LARPMOD_LARP_DIR) { $env:LARPMOD_LARP_DIR } else { Join-Path $batDir 'Larp' }
$bin     = Join-Path $larp 'bin'
$launch  = "$env:LARPMOD_INICIAR".Trim() -ne '0'

function Say([string]$m) { Write-Host "[larp-mod] $m" }
function Fail([string]$m) { Write-Host "[larp-mod] $m" -ForegroundColor Yellow; exit 1 }

# ------------------------------------------------------------------ git
if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    Fail 'Git nao encontrado. Instale o Git for Windows (https://git-scm.com) e rode de novo.'
}
if (Test-Path (Join-Path $repo '.git')) {
    Say 'Atualizando o mod...'
    git -C $repo pull --ff-only
    if ($LASTEXITCODE) { Fail 'git pull falhou (alteracoes locais na pasta larp-mod?).' }
} else {
    if (Test-Path $repo) { Fail "A pasta '$repo' existe mas nao e o repositorio do larp-mod. Renomeie ou apague e rode de novo." }
    Say 'Baixando o mod (repositorio privado: o Git pode pedir login do GitHub)...'
    git clone $RepoUrl $repo
    if ($LASTEXITCODE) { Fail 'git clone falhou. Confira o login do GitHub e o acesso ao repositorio.' }
}

# ------------------------------------------------------------------ install
$src = Join-Path $repo 'dist\bin'
if (-not (Test-Path (Join-Path $src 'plugins\larp-mod.asi'))) { Fail "Pacote incompleto em '$src'." }
if (-not (Test-Path (Join-Path $bin 'larp.exe'))) {
    Fail "larp nao encontrado em '$bin'. Rode o Iniciar-Larp.bat uma vez para instalar o jogo e depois rode este."
}
if (Get-Process larp -ErrorAction SilentlyContinue) {
    Fail 'O larp esta aberto. Feche o jogo e rode de novo.'
}

# Another loader may already use xinput1_4.dll: keep it as a backup instead of overwriting it.
$marker = Join-Path $bin 'larp-mod.installed'
$xin    = Join-Path $bin 'xinput1_4.dll'
if ((Test-Path $xin) -and -not (Test-Path $marker)) {
    $bak = "$xin.antes-do-larp-mod"
    Copy-Item -LiteralPath $xin -Destination $bak -Force
    Say "Havia outro xinput1_4.dll em bin\: copia salva em $(Split-Path -Leaf $bak)"
}

Get-ChildItem -LiteralPath $src -Recurse -File | ForEach-Object {
    $rel  = $_.FullName.Substring($src.Length + 1)
    $dest = Join-Path $bin $rel
    # Keep the user's own ini once it exists.
    if ($rel -eq 'larp-mod.ini' -and (Test-Path $dest)) { return }
    New-Item -ItemType Directory -Force (Split-Path -Parent $dest) | Out-Null
    Copy-Item -LiteralPath $_.FullName -Destination $dest -Force
}
$ver = (git -C $repo log -1 --format='%h %cd' --date=short) 2>$null
[IO.File]::WriteAllText($marker, "larp-mod $ver`r`n", (New-Object Text.UTF8Encoding $false))
Say "Instalado em $bin ($ver)."
Say 'No jogo: F11 ou RB + D-pad Esquerda abre o menu.'

# ------------------------------------------------------------------ launch
if (-not $launch) { exit 0 }
$iniciar = Join-Path $batDir 'Iniciar-Larp.bat'
if (-not (Test-Path $iniciar)) { Fail "Iniciar-Larp.bat nao encontrado em '$batDir'." }
Say 'Abrindo o jogo...'
& cmd /c "`"$iniciar`""
exit $LASTEXITCODE
