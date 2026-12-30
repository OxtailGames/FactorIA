# Windows twin of scripts/editor-baseline.sh: measures the editor's window and writes the numbers as JSON (start-up to
# the first frame, idle processor time over 30 s with an empty scene and with an example game, frames a second,
# milliseconds a frame and why those frames ran, resident memory after a minute, size of the program). See docs/design/TOOLUI_BASELINE.md.
#
#   powershell -ExecutionPolicy Bypass -File scripts\editor-baseline.ps1 [-Factoria PATH] [-Example NAME] [-Out FILE]
#       [-InputLatency [-Entities N]]
#
# -InputLatency measures input latency instead: the editor gives its own window pointer and wheel events (the pointer
# over a panel, a splitter dragged, a tab moved, the Hierarchy scrolled) and times each to the submitted frame, with an
# empty scene, with the example game and with a scene of N entities (100000). Milliseconds as median, 99th percentile and worst.
#
# Without -Factoria it builds factoria in Release into build\editor-baseline (from a prompt with MSVC loaded). It opens
# editor windows (about five minutes in all) with a user folder of its own.
param(
    [string]$Factoria = "",
    [string]$Example = "sky-hopper",
    [string]$Out = "",
    [switch]$InputLatency,
    [int]$Entities = 100000
)
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
if (-not $Out) { $Out = Join-Path $root "build\editor-baseline.json" }
$exampleDir = Join-Path $root "examples\$Example"
if (-not (Test-Path $exampleDir)) { throw "editor-baseline: no examples\$Example" }
if (-not $Factoria) {
    $build = Join-Path $root "build\editor-baseline"
    cmake -S $root -B $build -G Ninja -DCMAKE_BUILD_TYPE=Release -DFA_BUILD_TESTS=OFF
    if ($LASTEXITCODE) { throw "editor-baseline: configure failed" }
    cmake --build $build --target factoria
    if ($LASTEXITCODE) { throw "editor-baseline: build failed" }
    $Factoria = Join-Path $build "tools\cli\factoria.exe"
}
$Factoria = (Resolve-Path $Factoria).Path
New-Item -ItemType Directory -Force (Split-Path -Parent $Out) | Out-Null

$work = Join-Path ([IO.Path]::GetTempPath()) ("fa-editor-baseline-" + [Guid]::NewGuid().ToString("N").Substring(0, 8))
$userDir = Join-Path $work "home"
New-Item -ItemType Directory -Force $userDir | Out-Null
# What this script sets for the editors it starts, put back at the end: the console that ran it stays as it was.
$saved = @{}
foreach ($name in "FACTORIA_HOME", "USERPROFILE", "APPDATA", "LOCALAPPDATA", "FA_EDITOR_AUTOTEST", "FA_EDITOR_PROBE") {
    $saved[$name] = [Environment]::GetEnvironmentVariable($name, "Process")
}
$env:FACTORIA_HOME = Join-Path $userDir ".factoria"
$env:USERPROFILE = $userDir
$env:APPDATA = Join-Path $userDir "AppData\Roaming"
$env:LOCALAPPDATA = Join-Path $userDir "AppData\Local"
Remove-Item Env:\FA_EDITOR_AUTOTEST -ErrorAction SilentlyContinue

function Get-UnixMs { [DateTimeOffset]::UtcNow.ToUnixTimeMilliseconds() }

# The editor's probe file (FA_EDITOR_PROBE); $null before the first frame. It is rewritten while we read.
function Get-Snapshot([string]$path) {
    for ($i = 0; $i -lt 20; $i++) {
        if (-not (Test-Path $path)) { return $null }
        try { return Get-Content -Raw -Encoding UTF8 $path | ConvertFrom-Json } catch { Start-Sleep -Milliseconds 10 }
    }
    return $null
}

function Start-Editor([string]$project, [string]$tag) {
    $probe = Join-Path $work "$tag.probe.json"
    $env:FA_EDITOR_PROBE = $probe
    $launched = Get-UnixMs
    $process = Start-Process -FilePath $Factoria -ArgumentList @("editor", "`"$project`"") -PassThru `
        -RedirectStandardOutput (Join-Path $work "$tag.log") -RedirectStandardError (Join-Path $work "$tag.err")
    return @{ process = $process; probe = $probe; launched = $launched }
}

function Wait-FirstFrame($editor) {
    $end = (Get-Date).AddSeconds(60)
    while ((Get-Date) -lt $end -and -not $editor.process.HasExited) {
        $state = Get-Snapshot $editor.probe
        if ($state) { return $state }
        Start-Sleep -Milliseconds 50
    }
    return $null
}

function Stop-Editor($editor) {
    if (-not $editor.process.HasExited) {
        Stop-Process -Id $editor.process.Id -Force
        $editor.process.WaitForExit(10000) | Out-Null
    }
}

function Get-Project([string]$name) {
    $path = Join-Path $work $name
    if ($name -eq "empty") {
        & $Factoria new $path --template 2d-empty | Out-Null
        if ($LASTEXITCODE) { throw "editor-baseline: factoria new failed" }
    } else {
        Copy-Item -Recurse $exampleDir $path
    }
    return $path
}

function Get-LargeProject {
    $path = Join-Path $work "large"
    & $Factoria new $path --template 2d-empty | Out-Null
    if ($LASTEXITCODE) { throw "editor-baseline: factoria new failed" }
    $scene = Join-Path $path "scenes\main.scene.json"
    $data = Get-Content -Raw -Encoding UTF8 $scene | ConvertFrom-Json
    # The entities are written as text: ConvertTo-Json takes minutes for this many objects.
    $all = New-Object Collections.Generic.List[string]
    foreach ($e in $data.entities) { $all.Add((ConvertTo-Json -InputObject $e -Depth 8 -Compress)) }
    for ($i = 0; $i -lt $Entities; $i++) {
        $all.Add("{""id"":""e$i"",""name"":""Entity $i"",""components"":{""Transform"":{""position"":" +
            "[$($i % 500),$([Math]::Floor($i / 500)),0]}}}")
    }
    $text = "{""format"":""$($data.format)"",""entities"":[" + [string]::Join(",", $all) + "]}"
    [IO.File]::WriteAllText($scene, $text, (New-Object Text.UTF8Encoding $false))
    return $path
}

# The editor feeds itself the events; we wait until it says it is done.
function Measure-Input([string]$name, [string]$path) {
    $env:FA_EDITOR_PROBE_INPUT = "15"
    $editor = Start-Editor $path $name
    Remove-Item Env:\FA_EDITOR_PROBE_INPUT
    try {
        $state = $null
        $end = (Get-Date).AddSeconds(1800)
        while ((Get-Date) -lt $end -and -not $editor.process.HasExited) {
            Start-Sleep -Seconds 1
            $read = Get-Snapshot $editor.probe
            if ($read) { $state = $read }
            if ($state -and $state.input.done) {
                return [ordered]@{ name = $name; scenarios = $state.input.scenarios; hidden = $state.hidden
                    width = $state.width; height = $state.height; dpiScale = $state.dpiScale }
            }
        }
        return [ordered]@{ name = $name; note = "the events were not all drawn (the editor ended, or no desktop)" }
    } finally {
        Stop-Editor $editor
    }
}

function Measure-Scene([string]$name, [string]$path) {
    $editor = Start-Editor $path $name
    try {
        if (-not (Wait-FirstFrame $editor)) {
            return [ordered]@{ name = $name; note = "no frame in 60 s (no desktop to draw on?)" }
        }
        Start-Sleep -Seconds 30
        $editor.process.Refresh()
        $cpu0 = $editor.process.TotalProcessorTime.TotalSeconds
        $clock = [Diagnostics.Stopwatch]::StartNew()
        $state0 = Get-Snapshot $editor.probe
        Start-Sleep -Seconds 30
        $editor.process.Refresh()
        $cpu1 = $editor.process.TotalProcessorTime.TotalSeconds
        $seconds = $clock.Elapsed.TotalSeconds
        $state1 = Get-Snapshot $editor.probe
        $frames = $state1.frames - $state0.frames
        $spent = $state1.frameMsTotal - $state0.frameMsTotal
        $frameMs = $null
        if ($frames) { $frameMs = [Math]::Round($spent / $frames, 2) }
        # What was counted during the measured time, by who.
        $more = @{}
        foreach ($key in "causes", "wakes") {
            $counted = [ordered]@{}
            foreach ($p in $state1.$key.PSObject.Properties) {
                $before = $state0.$key.($p.Name)
                if ($p.Value -gt $before) { $counted[$p.Name] = $p.Value - $before }
            }
            $more[$key] = $counted
        }
        return [ordered]@{
            name = $name
            cpuPercent = [Math]::Round(($cpu1 - $cpu0) / $seconds * 100, 1)
            framesPerSecond = [Math]::Round($frames / $seconds, 1)
            frameMs = $frameMs
            causes = $more["causes"]
            wakes = $more["wakes"]
            residentMB = [Math]::Round($editor.process.WorkingSet64 / 1MB, 1)
            onDemand = $state1.onDemand
            hidden = ($state0.hidden -or $state1.hidden)
            width = $state1.width
            height = $state1.height
            dpiScale = $state1.dpiScale
        }
    } finally {
        Stop-Editor $editor
    }
}

$result = [ordered]@{
    date = (Get-Date -Format "yyyy-MM-dd HH:mm")
    system = [Environment]::OSVersion.VersionString
    cpus = [Environment]::ProcessorCount
    program = [ordered]@{ bytes = (Get-Item $Factoria).Length }
}
try {
    & $Factoria version | Out-Null  # a just built program is scanned by the system once
    $clock = [Diagnostics.Stopwatch]::StartNew()
    $result.version = (& $Factoria version | Out-String).Trim()
    $result.programStartMs = [Math]::Round($clock.Elapsed.TotalMilliseconds)
    $empty = Get-Project "empty"
    $starts = @()
    $runs = 4
    if ($InputLatency) {
        $result.entities = $Entities
        $result.input = @((Measure-Input "empty" $empty), (Measure-Input "example" (Get-Project "example")),
            (Measure-Input "large" (Get-LargeProject)))
        $result.example = $Example
        $runs = 0
    }
    for ($i = 0; $i -lt $runs; $i++) {  # the first one warms the system's caches and is not counted
        $editor = Start-Editor $empty "start$i"
        try { $state = Wait-FirstFrame $editor } finally { Stop-Editor $editor }
        if (-not $state) { break }
        if ($i) { $starts += $state.firstFrameUnixMs - $editor.launched }
    }
    if ($InputLatency) {
        # Only the latency was asked for.
    } elseif ($starts.Count) {
        $median = ($starts | Sort-Object)[[int][Math]::Floor($starts.Count / 2)]
        $result.firstFrameMs = [ordered]@{ runs = $starts; median = $median }
        $result.scenes = @((Measure-Scene "empty" $empty), (Measure-Scene "example" (Get-Project "example")))
        $result.example = $Example
    } else {
        $result.firstFrameMs = $null
        $result.scenes = $null
        $result.note = "no window drew a frame: no desktop to draw on"
    }
} finally {
    $json = $result | ConvertTo-Json -Depth 6
    [IO.File]::WriteAllText($Out, $json + "`n", (New-Object Text.UTF8Encoding $false))
    Remove-Item -Recurse -Force $work -ErrorAction SilentlyContinue
    foreach ($name in $saved.Keys) { [Environment]::SetEnvironmentVariable($name, $saved[$name], "Process") }
}
Write-Output $json
Write-Output "editor-baseline: written to $Out"
