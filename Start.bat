@echo off
setlocal DisableDelayedExpansion
pushd "%~dp0" || exit /b 1
set "BF1_START=%~f0"
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoLogo -NoProfile -Command "try { & ([scriptblock]::Create(([IO.File]::ReadAllText($env:BF1_START) -split '(?m)^# BF1CODE\r?$',2)[1])) } catch { Write-Host $_.Exception.Message -ForegroundColor Red; exit 1 }"
set "result=%errorlevel%"
popd
if not "%result%"=="0" pause
exit /b %result%
# BF1CODE
param([switch]$LibraryOnly)
$ErrorActionPreference = 'Stop'
function Assert-File($path) {
    if (!(Test-Path -LiteralPath $path -PathType Leaf) -or (Get-Item -LiteralPath $path).Length -eq 0) {
        throw "文件缺失或为空：$path"
    }
}

function Read-Path($prompt) {
    $value = (Read-Host $prompt).Trim().Trim('"')
    if (!$value) { throw '未输入路径。' }
    (Get-Item -LiteralPath $value).FullName
}

function Get-Branch($game) {
    $notes = "$game\_说明.txt"
    $config = "$game\config.txt"
    $dedicated = (Test-Path -LiteralPath $config -PathType Leaf) -and
        (Select-String -LiteralPath $config -Pattern '^\s*UseDedicatedServer\s*=' -Quiet)
    if (Test-Path -LiteralPath $notes -PathType Leaf) {
        $entry = Get-Content -LiteralPath $notes -Encoding UTF8 | Where-Object {
            $_ -match '^\s*v\d+\.\d+(\.\d+)?\s*[:：]'
        } | Select-Object -First 1
        if (!$entry) { $entry = Get-Content -LiteralPath $notes -Encoding UTF8 -TotalCount 1 }
        if ($entry -match '\bv0\.5(?:\.1)?(?![\d.])') { return 'V0.5' }
        if ($entry -match '\bv0\.4(?![\d.])' -and !$dedicated) { return 'V0.4' }
        if ($entry -match '\bv\d+\.\d+') { return }
    }
    if ($dedicated) { return 'V0.5' }
}

function Select-Version($branch) {
    $folders = @(Get-ChildItem -LiteralPath . -Directory | ForEach-Object {
        $path = Join-Path $_.FullName $branch
        if (Test-Path -LiteralPath "$path\Mod" -PathType Container) { $path }
    })
    if (!$folders.Count) { throw "仓库中没有 $branch 模组，请完整解压。" }
    if ($folders.Count -eq 1) { return $folders[0] }
    for ($i=0; $i -lt $folders.Count; $i++) { Write-Host "[$($i+1)] $($folders[$i])" }
    $index = [int](Read-Host '选择模组编号')
    if ($index -lt 1 -or $index -gt $folders.Count) { throw '编号无效。' }
    return $folders[$index-1]
}

function Test-Pack($game, $version, $pack, $pair) {
    if (!$pack -or $pack -match '[\\/:*?"<>|]|[. ]$') { throw '请输入方案名，不要输入路径。' }
    foreach ($name in 'bf1.exe','bf1_no_drm.exe','dinput8.dll','2042LSX.dll','navigation.bf1pack') {
        if (!(Test-Path -LiteralPath "$game\$name" -PathType Leaf)) { throw "缺少离线文件 $name" }
    }
    $data = "$game\ModData\$pack"
    $expected = @(Get-ChildItem -LiteralPath "$version\Mod" -File -Filter '*.fbmod' | Select-Object -ExpandProperty Name)
    $mods = @(Get-Content -LiteralPath "$data\Patch\mods.json" -Raw -Encoding UTF8 | ConvertFrom-Json | ForEach-Object { $_ })
    if (!$expected.Count -or $mods.Count -ne $expected.Count -or (Compare-Object $expected @($mods.file_name))) {
        throw "请用 Frosty 重新生成只含发布模组的方案：$data"
    }
    $notes = "$game\_说明.txt"
    $is051 = (Test-Path -LiteralPath $notes -PathType Leaf) -and
        (Select-String -LiteralPath $notes -Encoding UTF8 -Pattern '^\s*v0\.5\.1\s*[:：]' -Quiet)
    if (!$pair) {
        if ($is051 -or
            ((Test-Path -LiteralPath "$game\config.txt") -and
            (Select-String -LiteralPath "$game\config.txt" -Pattern '^\s*UseDedicatedServer\s*=\s*1'))) {
            throw '检测到 v0.5.1 或独立服配置，请核对版本，不能用 v0.4 启动。'
        }
        if (!(Test-Path -LiteralPath "$game\CryptBase.dll" -PathType Leaf)) { throw '缺少 Frosty 的 CryptBase.dll' }
        return $data
    }

    if (!$is051) { Write-Warning '未找到 v0.5.1 更新说明，请自行确认补丁版本。' }
    $base = "$game\Patch\win32\installation\mp_install"
    Assert-File "$base\cas.cat"
    if (Test-Path -LiteralPath "$base\cas_20.cas") { throw '本体资源与参考版本不一致，请检查独立离线副本。' }
    $setting = @(Get-Content -LiteralPath "$game\config.txt" | Where-Object { $_ -match '^\s*UseDedicatedServer\s*=' })
    if ($setting.Count -ne 1 -or $setting[0] -notmatch '^\s*UseDedicatedServer\s*=\s*1\s*$') {
        throw '请确认离线 config.txt 中只有一行 UseDedicatedServer=1'
    }
    foreach ($dir in $game,"$game\ModData",$data) {
        if ((Get-Item -LiteralPath $dir -Force).Attributes -band [IO.FileAttributes]::ReparsePoint) {
            throw "请选择实际目录，不能使用重定向目录：$dir"
        }
    }
    foreach ($name in 'Data','Update') {
        if ((Test-Path -LiteralPath "$game\$name") -and !(Test-Path -LiteralPath "$data\$name" -PathType Container)) {
            throw "方案缺少 $name，请重新生成。"
        }
    }
    $release = Get-Content -LiteralPath "$version\files.json" -Raw -Encoding UTF8 | ConvertFrom-Json
    if (!$release.mods -or !$release.resources) { throw '发布清单不完整。' }
    foreach ($item in $release.mods) {
        Assert-File "$version\Mod\$($item.file)"
        if (@($mods | Where-Object { $_.file_name -eq $item.file -and $_.version -eq $item.version }).Count -ne 1) {
            throw "方案中的模组版本不符：$($item.file)"
        }
    }
    foreach ($item in $release.resources) { Assert-File "$data\$($item.file)" }
    return $data
}

function Get-GameProcesses {
    Get-CimInstance Win32_Process -Filter "Name='bf1_no_drm.exe'" -ErrorAction Stop
}

function Assert-Idle {
    if (Get-Process -Name bf1,bf1Trial,bf1_no_drm,FrostyModManager,EAAntiCheat.GameServiceLauncher -ErrorAction SilentlyContinue) {
        throw '已有游戏、独立服或 Frosty 进程，请先正常退出。'
    }
}

function Assert-Role($proc, $exe, $data, $port) {
    $line = $proc.CommandLine
    $isServer = $line -match '(?:^|\s)-server(?=\s|$)'
    $pathPattern = '(?:^|\s)-dataPath\s+(?:"' + [regex]::Escape($data) + '\\?"|' + [regex]::Escape($data) + '\\?)(?=\s|$)'
    if ($proc.ExecutablePath -ne $exe -or !$line -or $line -notmatch $pathPattern -or
        [regex]::Matches($line,'(?i)(?:^|\s)-dataPath\b').Count -ne 1 -or $isServer -ne ($port -eq 0)) {
        throw "PID $($proc.ProcessId) 角色或 -dataPath 不符，请退出双端并检查方案。"
    }
    if ($port -and $line -notmatch "(?:^|\s)-Client\.ServerIp\s+`"?127\.0\.0\.1:$port`"?(?=\s|$)") {
        throw "客户端没有连接本机 UDP $port"
    }
}

# 只消费本次启动后的完整日志行。保留末尾片段以识别截断或重写。
function Read-ServerLog($log, $cursor) {
    if (!(Test-Path -LiteralPath $log)) { return }
    $stream = [IO.File]::Open($log,'Open','Read','ReadWrite, Delete')
    try {
        $reader = New-Object IO.BinaryReader($stream)
        $stream.Position = [Math]::Max([long]0, [long]($cursor.offset - $cursor.anchor.Length))
        $anchor = [Text.Encoding]::ASCII.GetString($reader.ReadBytes($cursor.anchor.Length))
        if ($stream.Length -lt $cursor.offset -or $anchor -cne $cursor.anchor) {
            $stream.Position = 0
            $cursor.live = $null
        }
        $bytes = $reader.ReadBytes([int]($stream.Length - $stream.Position))
        $end = [Array]::LastIndexOf($bytes,[byte]10) + 1
        $cursor.offset = $stream.Position - $bytes.Length + $end
        $stream.Position = [Math]::Max([long]0, [long]($cursor.offset - 64))
        $cursor.anchor = [Text.Encoding]::ASCII.GetString($reader.ReadBytes([int]($cursor.offset - $stream.Position)))
        foreach ($line in ([Text.Encoding]::UTF8.GetString($bytes,0,$end) -split '\r?\n')) {
            if ($line -match '^\[BF1 Server (\d+)\]\s+Server created:.*?\bUDP\s+(\d+)\b') {
                $port = [int]$Matches[2]
                if ($port -lt 1 -or $port -gt 65535) { throw '日志中的 UDP 端口无效。' }
                $cursor.live = @{Id=[int]$Matches[1]; Port=$port}
            } elseif ($line -match '^\[BF1 Server (\d+)\]\s+(Shutdown requested|Server loop stopped)' -and
                      $cursor.live.Id -eq [int]$Matches[1]) { $cursor.live = $null }
        }
    } finally { $stream.Dispose() }
}

function Start-Pair($game, $data) {
    $exe = "$game\bf1_no_drm.exe"
    $log = "$game\dedicated.log"
    $argsData = '-dataPath "' + $data + '"'
    $cursor = @{offset=0L; anchor=''; live=$null}
    if (Test-Path -LiteralPath $log) {
        $cursor.offset = (Get-Item -LiteralPath $log).Length
        Read-ServerLog $log $cursor
        $cursor.live = $null
    }
    Start-Process -FilePath $exe -WorkingDirectory $game -ArgumentList ("-server " + $argsData)
    Write-Host '等待独立服创建。保留本窗口，退出游戏后在独立服控制台按 Ctrl+C。'
    $stable = 0
    $serverId = 0
    for ($i=0; $i -lt 90; $i++) {
        Start-Sleep -Seconds 1
        Read-ServerLog $log $cursor
        $live = $cursor.live
        if (!$live) { $stable=0; continue }
        $server = Get-GameProcesses | Where-Object { $_.ProcessId -eq $live.Id }
        if (!$server -or !$server.CommandLine) { $stable=0; continue }
        Assert-Role $server $exe $data 0
        if ($serverId -ne $live.Id -or $port -ne $live.Port) {
            $serverId = $live.Id
            $port = $live.Port
            $stable = 0
        }
        if (++$stable -ge 5) { break }
    }
    if ($stable -lt 5) { throw '90 秒内未确认就绪的服务端。请检查 dedicated.log 和进程读取权限。' }
    Write-Host "服务端 PID=$serverId UDP=$port 已核对 $data"
    Start-Process -FilePath $exe -WorkingDirectory $game -ArgumentList ("-Client.ServerIp 127.0.0.1:$port " + $argsData)
    Write-Host '正在连接本机服务器。管理面板 http://127.0.0.1:10721 。请勿在主菜单另建服务器。'
    $seen = @{}
    $missing = 0
    $serverMissing = 0
    while ($true) {
        Start-Sleep -Seconds 2
        Read-ServerLog $log $cursor
        $procs = @(Get-GameProcesses)
        if (!$procs.Count -and $seen.Count) { Write-Host '双端已退出。'; return }
        if ($cursor.live -and $cursor.live.Port -ne $port) { throw '独立服端口已变化，请退出双端后重新启动。' }
        $server = $procs | Where-Object { $_.ProcessId -eq $cursor.live.Id }
        if (!$server -or !$server.CommandLine) {
            if (++$serverMissing -ge 5) { throw '独立服已关闭或无法读取参数，请退出客户端。' }
            continue
        }
        $serverMissing = 0
        Assert-Role $server $exe $data 0
        if ($serverId -ne $server.ProcessId) {
            $serverId = $server.ProcessId
            Write-Host "已重新核对服务端 PID=$serverId"
        }
        $clients = @($procs | Where-Object { $_.ProcessId -ne $serverId })
        if (!$clients.Count -or @($clients | Where-Object { !$_.CommandLine }).Count) {
            if (++$missing -ge 15) {
                if (!$seen.Count) { throw '30 秒内未确认客户端参数，可能已闪退。' }
                Write-Host '客户端已退出或无法读取。请在独立服控制台按 Ctrl+C 关服。'
                return
            }
            continue
        }
        $missing = 0
        foreach ($client in $clients) {
            Assert-Role $client $exe $data $port
            $id = $client.ProcessId
            if (!$seen[$id]) {
                $seen[$id] = $true
                Write-Host "客户端 PID=$id 已核对 $data 和端口 $port"
            }
        }
    }
}

function New-LaunchMutex { New-Object Threading.Mutex($false,'Local\BF1_OfflineSwitch_20261220') }

function Invoke-Launcher {
    $mode = Read-Host '1 打开 Frosty / 2 启动离线游戏 / 3 仅检查'
    if ($mode -eq '1') {
        $manager = Get-Item -LiteralPath (Read-Path 'FrostyModManager.exe 完整路径')
        if ($manager.Name -ne 'FrostyModManager.exe' -or $manager.PSIsContainer) { throw '请选择 FrostyModManager.exe' }
        Start-Process -FilePath $manager.FullName -WorkingDirectory $manager.DirectoryName
        return
    }
    if ($mode -notin '2','3') { throw '请选择 1、2 或 3。' }
    $game = Read-Path '独立离线游戏根目录'
    $branch = Get-Branch $game
    if (!$branch) {
        $choice = (Read-Host '版本信息不足或冲突，请核对补丁后输入 0.4 或 0.5').Trim()
        $branch = switch -Regex ($choice) {
            '^v?0\.4$' { 'V0.4' }
            '^v?0\.5(\.1)?$' { 'V0.5' }
            default { throw '无法确定补丁版本。' }
        }
    }
    $pair = $branch -eq 'V0.5'
    $version = Select-Version $branch
    Write-Host "已选择 $version"
    $pack = (Read-Host 'Mod Pack 方案名').Trim()
    $data = Test-Pack $game $version $pack $pair
    $proxy = "$game\CryptBase.dll"
    $source = $null
    if ($pair) {
        if (Test-Path -LiteralPath $proxy) { Assert-File $proxy }
        else {
            $manager = Read-Path '缺少加载文件，请粘贴 FrostyModManager.exe 完整路径，启动时将临时复制CryptBase.dll'
            if ((Split-Path -Leaf $manager) -ne 'FrostyModManager.exe') { throw '请选择 FrostyModManager.exe' }
            $source = Join-Path (Split-Path -Parent $manager) 'ThirdParty\CryptBase.dll'
            Assert-File $source
        }
    }
    Write-Host "文件检查通过：$branch / $data"
    if ($mode -eq '3') { [void](Read-Host '按回车退出'); return }

    $mutex = New-LaunchMutex
    $held = $owned = $false
    try {
        try { $held = $mutex.WaitOne(0) } catch [Threading.AbandonedMutexException] { $held = $true }
        if (!$held) { throw '已有启动器正在运行。' }
        Assert-Idle
        if (!$pair) {
            Start-Process -FilePath "$game\bf1_no_drm.exe" -WorkingDirectory $game -ArgumentList ('-dataPath "' + $data + '"')
            return
        }
        try { $null = Get-GameProcesses } catch { throw '无法通过 CIM 读取进程，请检查 Windows WMI 权限。' }
        if ($source) {
            [IO.File]::Copy($source,$proxy,$false)
            $owned = $true
            $created = Get-Item -LiteralPath $proxy
            $stamp = $created.CreationTimeUtc
            $modified = $created.LastWriteTimeUtc
            $size = $created.Length
        }
        Assert-File $proxy
        try { Start-Pair $game $data }
        catch { Write-Host $_.Exception.Message -ForegroundColor Red; throw }
        finally {
            Write-Host '请退出客户端，在独立服窗口按 Ctrl+C。启动器将等待双端退出。'
            $quiet = 0
            while ($quiet -lt 3) {
                Start-Sleep -Seconds 1
                if (Get-Process -Name bf1_no_drm -ErrorAction SilentlyContinue) { $quiet=0 } else { $quiet++ }
            }
        }
    } finally {
        try {
            if ($owned -and (Test-Path -LiteralPath $proxy)) {
                $file = Get-Item -LiteralPath $proxy -Force
                if ($file.CreationTimeUtc -ne $stamp -or $file.LastWriteTimeUtc -ne $modified -or $file.Length -ne $size -or ($file.Attributes -band [IO.FileAttributes]::ReparsePoint) -or
                    (Get-Process -Name bf1_no_drm -ErrorAction SilentlyContinue)) {
                    Write-Warning '文件已变化或进程仍在运行，保留临时加载文件。'
                } else {
                    Remove-Item -LiteralPath $proxy
                    Write-Host '本次临时加载文件已清理。'
                }
            }
        } finally {
            if ($held) { $mutex.ReleaseMutex() }
            $mutex.Dispose()
        }
    }
}

if (!$LibraryOnly) { Invoke-Launcher }
