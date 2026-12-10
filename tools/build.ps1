# Compila o larp-mod e atualiza dist\bin (o que o start-mod.bat instala em Larp\bin).
# Requer: Visual Studio 2022 (ou Build Tools) com C++ x64 e CMake 3.24+.
$ErrorActionPreference = 'Stop'
$root  = Split-Path -Parent $PSScriptRoot
$build = Join-Path $root 'build'
$dist  = Join-Path $root 'dist\bin'

cmake -S $root -B $build -G 'Visual Studio 17 2022' -A x64 `
    -DVISE_BUILD_CORE=ON -DVISE_BUILD_ADAPTERS=ON -DVISE_BUILD_PLUGINS=ON `
    -DVISE_BUILD_LUAU_PLUGIN=ON -DVISE_ENABLE_IMGUI_OVERLAY=ON
if ($LASTEXITCODE) { throw 'cmake configure falhou' }
cmake --build $build --config Release --parallel `
    --target vise_core_dll vise_adapter_xinput1_4 vise_menu_asi
if ($LASTEXITCODE) { throw 'cmake build falhou' }

if (Test-Path $dist) { Remove-Item -Recurse -Force $dist }
New-Item -ItemType Directory -Force "$dist\plugins", "$dist\profiles", "$dist\licenses" | Out-Null
$rel = 'Release'
Copy-Item "$build\adapters\xinput1_4\$rel\xinput1_4.dll" $dist
Copy-Item "$build\core\$rel\larp-mod-core.dll"            $dist
Copy-Item "$build\plugins\larp-mod\$rel\larp-mod.asi"     "$dist\plugins"
Copy-Item "$root\profiles\1.0.2.1.json", "$root\profiles\natives.1.0.2.1.json" "$dist\profiles"
Copy-Item "$root\LICENSE" "$dist\licenses\LICENSE.txt"
[IO.File]::WriteAllText("$dist\larp-mod.ini", "[larp-mod]`ntick_hz = 60`nlog_level = info`n", (New-Object Text.UTF8Encoding $false))
Get-ChildItem -Recurse $dist -File | ForEach-Object { '{0,12:N0}  {1}' -f $_.Length, $_.FullName.Substring($dist.Length + 1) }
