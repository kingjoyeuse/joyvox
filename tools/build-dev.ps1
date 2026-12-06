# Build a separate development launcher, leaving published releases intact.
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'setup-go.ps1')
Push-Location $joyRoot
try {
    $python = $null
    foreach ($command in @(Get-Command python.exe -All -CommandType Application -ErrorAction SilentlyContinue)) {
        if ($command.Source -notmatch '(?i)\\Microsoft\\WindowsApps\\python\.exe$') { $python = $command.Source; break }
    }
    if (-not $python) {
        $launcher = Get-Command py.exe -ErrorAction SilentlyContinue
        if ($launcher -and $launcher.Source -notmatch '(?i)\\Microsoft\\WindowsApps\\py\.exe$') {
            foreach ($line in @(& $launcher.Source -0p 2>$null)) {
                $m = [regex]::Match([string]$line, '(?i)((?:[a-z]:\\|\\\\)[^\r\n]*?python\.exe)\s*$')
                if ($m.Success -and (Test-Path -LiteralPath $m.Groups[1].Value -PathType Leaf)) { $python = $m.Groups[1].Value; break }
            }
        }
    }
    if (-not $python) {
        foreach ($candidate in @('.joyvox\python\python.exe', '.joyvox\venv\Scripts\python.exe')) {
            $full = Join-Path $joyRoot $candidate
            if (Test-Path -LiteralPath $full -PathType Leaf) { $python = $full; break }
        }
    }
    if (-not $python) { throw 'Python 3.10 or later is needed to build embedded resources.' }
    & $python tools/build_release.py --resources-only
    if ($LASTEXITCODE -ne 0) { throw 'Resource generation failed.' }
    $env:GOOS = 'windows'
    $env:GOARCH = 'amd64'
    $env:CGO_ENABLED = '0'
    $env:GOPROXY = 'off'
    $env:GOSUMDB = 'off'
    & $joyGo test ./gui
    if ($LASTEXITCODE -ne 0) { throw 'Launcher tests failed.' }
    New-Item -ItemType Directory -Path build -Force | Out-Null
    $candidate = Join-Path $joyRoot 'build\JoyVox-dev.next.exe'
    & $joyGo build -trimpath -ldflags '-s -w -H=windowsgui' -o $candidate ./gui
    if ($LASTEXITCODE -ne 0) { throw 'Launcher build failed.' }
    $target = Join-Path $joyRoot 'JoyVox-dev.exe'
    Move-Item -LiteralPath $candidate -Destination $target -Force
    $shell = New-Object -ComObject WScript.Shell
    $shortcut = $shell.CreateShortcut((Join-Path $joyRoot 'JoyVox - Latest Build.lnk'))
    $shortcut.TargetPath = $target
    $shortcut.WorkingDirectory = $joyRoot
    $shortcut.Description = 'Latest local JoyVox development build'
    $shortcut.Save()
    Write-Host "Built $target"
} finally {
    Pop-Location
}
