param([switch]$RebuildMeshes)
$ErrorActionPreference = 'Stop'
function Invoke-BaseTool {
    param([string]$Tool, [string[]]$Parameters)
    & $Tool @Parameters
    if ($LASTEXITCODE -ne 0) { throw "$Tool failed ($LASTEXITCODE)" }
}
Push-Location (Join-Path $PSScriptRoot '../..')
try {
    $dest = 'build/Base16B-16.04'
    New-Item -ItemType Directory -Force -Path $dest | Out-Null
    if (Test-Path "$dest/QA16B-Local.rbxl.lock") { throw 'Close local QA before rebuilding.' }
    if (Test-Path "$dest/ExtractionGame-Base.rbxl.lock") { throw 'Close local Base before rebuilding.' }
    if ($RebuildMeshes) {
        Invoke-BaseTool python @('-B','-X','utf8','tools/base16/terrain.py')
        Invoke-BaseTool python @('-B','-X','utf8','tools/base16/prepare.py')
    }
    $scene = Get-Content -LiteralPath 'build/Base16B/scene.json' -Raw -Encoding UTF8 | ConvertFrom-Json
    $ids = $scene.visual | ForEach-Object { $_[0] } | Sort-Object -Unique
    if ($ids.Count -ne 1260) { throw 'Unexpected mesh count' }
    foreach ($id in $ids) {
        if (!(Test-Path -LiteralPath "build/Base16B/CuaHam16B/$id.mesh")) { throw "Missing $id" }
    }
    Invoke-BaseTool rojo @('build','base.project.json','--output',"$dest/Seed.rbxl")
    Invoke-BaseTool rojo @('build','default.project.json','--output',"$dest/ExtractionGame.rbxl")
    Invoke-BaseTool lune @('run','tools/base16/build')
    Invoke-BaseTool lune @('run','scripts/check-base-map',"$dest/ExtractionGame-Base.rbxl")
    New-Item -ItemType Directory -Force -Path "$dest/check/build" | Out-Null
    Copy-Item -Path "$dest/ExtractionGame*.rbxl" -Destination "$dest/check/build"
    Push-Location "$dest/check"
    try {
        Invoke-BaseTool lune @('run','../../../scripts/check-places')
        Invoke-BaseTool lune @('run','../../../scripts/export-localization')
    } finally { Pop-Location }
} finally { Pop-Location }
