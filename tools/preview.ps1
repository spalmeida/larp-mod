# Gera imagens do menu sem abrir o jogo: tools\preview.ps1 [-Out pasta]
param([string]$Out = (Join-Path $env:TEMP 'larp-mod-preview'))
$ErrorActionPreference = 'Stop'
$root  = Split-Path -Parent $PSScriptRoot
$build = Join-Path $root 'build'
cmake -S $root -B $build -G 'Visual Studio 17 2022' -A x64 -DLARPMOD_BUILD_PREVIEW=ON | Out-Null
cmake --build $build --config Release --target larpmod_preview | Out-Null
New-Item -ItemType Directory -Force $Out | Out-Null
$exe = Join-Path $build 'plugins\larp-mod\Release\larp-mod-preview.exe'
& $exe --out (Join-Path $Out 'menu-principal.png')
& $exe --self --out (Join-Path $Out 'jogador.png')
