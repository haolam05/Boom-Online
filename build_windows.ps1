<#
.SYNOPSIS
    Build a standalone Windows executable (dist\BoomOnline.exe) for Boom-Online.

.DESCRIPTION
    Bundles the Ruby interpreter, the gosu / gosu_more_drawables gems, and every
    image/audio asset into a single self-contained .exe using Ocran. End users do
    NOT need Ruby installed to run the result.

.PREREQUISITES
    - Ruby 3.2 (x64) with DevKit. Install once with:
        winget install --id RubyInstallerTeam.RubyWithDevKit.3.2 --silent `
            --accept-package-agreements --accept-source-agreements
      (Other 3.x versions usually work too, as long as gosu ships a matching
       precompiled binary.)

.USAGE
    From the repository root:
        powershell -ExecutionPolicy Bypass -File .\build_windows.ps1
    The exe is written to dist\BoomOnline.exe. Tip: add /dist/ to .gitignore so
    the large artifact is not committed.

.NOTES
    The OCRAN_BUILDING env var below makes lib\game.rb skip launching the game
    while Ocran traces dependencies (see the guard at the bottom of game.rb).
#>

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $root

# --- locate Ruby --------------------------------------------------------------
$rubyBin = $null
if (Get-Command ruby -ErrorAction SilentlyContinue) {
    $rubyBin = Split-Path (Get-Command ruby).Source
} else {
    foreach ($d in (Get-ChildItem 'C:\' -Filter 'Ruby*' -Directory -ErrorAction SilentlyContinue)) {
        if (Test-Path "$($d.FullName)\bin\ruby.exe") { $rubyBin = "$($d.FullName)\bin"; break }
    }
}
if (-not $rubyBin) { throw "Ruby not found. Install it (see .PREREQUISITES in this script)." }
$env:PATH = "$rubyBin;$env:PATH"
Write-Host "Using Ruby at: $rubyBin"
ruby -v

# --- install build dependencies ----------------------------------------------
Write-Host "Ensuring gems (gosu, gosu_more_drawables, ocran)..."
gem install gosu gosu_more_drawables ocran --no-document

# --- build --------------------------------------------------------------------
New-Item -ItemType Directory -Force -Path (Join-Path $root 'dist') | Out-Null
$env:OCRAN_BUILDING = '1'   # tell game.rb not to open a window during dep tracing
Write-Host "Building dist\BoomOnline.exe ..."
ocran lib/game.rb images audio `
    --output dist\BoomOnline.exe `
    --gem-full=gosu `
    --add-all-core `
    --chdir-first `
    --windows
Remove-Item Env:\OCRAN_BUILDING

if (Test-Path dist\BoomOnline.exe) {
    $mb = [math]::Round((Get-Item dist\BoomOnline.exe).Length / 1MB, 1)
    Write-Host "Done -> dist\BoomOnline.exe ($mb MB)"
} else {
    throw "Build failed: dist\BoomOnline.exe was not produced."
}
