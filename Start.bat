@echo off
setlocal DisableDelayedExpansion
pushd "%~dp0" || exit /b 1
set "BF1_START=%~f0"
powershell.exe -NoLogo -NoProfile -Command "try { $source = Get-Content -LiteralPath $env:BF1_START -Raw -Encoding UTF8 -ErrorAction Stop; & ([scriptblock]::Create(($source -split '(?m)^# PowerShell',2)[1])) } catch { Write-Host $_.Exception.Message -ForegroundColor Red; exit 1 }"
set "result=%errorlevel%"
popd
if not "%result%"=="0" pause
exit /b %result%
# PowerShell
& {
    $ErrorActionPreference = 'Stop'
    $mode = Read-Host '1 打开 Frosty / 2 启动离线游戏 / 3 仅检查'
    if ($mode -eq '1') {
        $exe = Get-Item -LiteralPath (Read-Host 'FrostyModManager.exe 完整路径').Trim().Trim('"')
        if ($exe.Name -ne 'FrostyModManager.exe' -or $exe.PSIsContainer) { throw '请选择 FrostyModManager.exe' }
        Start-Process -FilePath $exe.FullName -WorkingDirectory $exe.DirectoryName
        return
    }
    if ($mode -notin '2','3') { return }
    $version = (Read-Host '仓库内的版本目录，如 Airbust Motar\V0.4').Trim().Trim('"')
    $game = (Get-Item -LiteralPath (Read-Host '离线游戏根目录').Trim().Trim('"')).FullName
    $pack = (Read-Host 'Mod Pack 名称').Trim()
    if (!$pack -or $pack -match '[\\/:*?"<>|]' -or $pack -in '.', '..') { throw '方案名无效' }
    $expected = @(Get-ChildItem -LiteralPath (Join-Path $version 'Mod') -File -Filter '*.fbmod' | Select-Object -ExpandProperty Name)
    if (!$expected.Count) { throw '找不到模组文件' }
    foreach ($file in 'bf1.exe','bf1_no_drm.exe','dinput8.dll','2042LSX.dll','CryptBase.dll','navigation.bf1pack') {
        if (!(Test-Path -LiteralPath (Join-Path $game $file) -PathType Leaf)) { throw "缺少 $file" }
    }
    $data = Join-Path $game "ModData\$pack"
    $manifest = Get-Content -LiteralPath (Join-Path $data 'Patch\mods.json') -Raw -Encoding UTF8 | ConvertFrom-Json
    $actual = @($manifest | ForEach-Object { $_.file_name })
    if ($actual.Count -ne $expected.Count -or (Compare-Object $expected $actual)) { throw '方案清单与 Mod 目录不符' }
    Write-Host "离线文件和方案检查通过 ($pack)"
    if ($mode -eq '3') { [void](Read-Host '按回车退出') }
    if ($mode -eq '2') {
        Start-Process -WorkingDirectory $game -FilePath (Join-Path $game 'bf1_no_drm.exe') -ArgumentList ('-dataPath "' + $data + '"')
    }
}
