param([string]$StudioExe)
$ErrorActionPreference = 'Stop'
$source = Join-Path $PSScriptRoot 'CuaHam16B'
if (!(Test-Path -LiteralPath $source)) {
    $source = Join-Path $PSScriptRoot '../../build/Base16B/CuaHam16B'
}
if (!$StudioExe) {
    $StudioExe = Get-Process -Name RobloxStudioBeta -ErrorAction SilentlyContinue |
        Where-Object { $_.Path } | Sort-Object StartTime -Descending |
        Select-Object -First 1 -ExpandProperty Path
}
if (!$StudioExe) {
    $StudioExe = Get-ChildItem -Path "$env:LOCALAPPDATA/Roblox/Versions/*/RobloxStudioBeta.exe" -File |
        Sort-Object LastWriteTime -Descending | Select-Object -First 1 -ExpandProperty FullName
}
if (!$StudioExe -or !(Test-Path -LiteralPath $StudioExe -PathType Leaf) -or
    (Split-Path $StudioExe -Leaf) -ne 'RobloxStudioBeta.exe') { throw 'Set -StudioExe to RobloxStudioBeta.exe' }
$content = Join-Path (Split-Path -Parent $StudioExe) 'content'
if (!(Test-Path -LiteralPath $content -PathType Container)) { throw 'Studio content directory missing' }
$meshes = @(Get-ChildItem -LiteralPath $source -File -Filter '*.mesh')
if ($meshes.Count -ne 1260) { throw 'Expected 1260 meshes' }
$folder = Join-Path $content 'CuaHam16B'
New-Item -ItemType Directory -Path $folder -Force | Out-Null
$copied = 0
foreach ($file in $meshes) {
    $dest = Join-Path $folder $file.Name
    $expected = (Get-FileHash -LiteralPath $file.FullName).Hash
    if ((Test-Path -LiteralPath $dest) -and (Get-FileHash -LiteralPath $dest).Hash -eq $expected) { continue }
    Copy-Item -LiteralPath $file.FullName -Destination $dest
    if ((Get-FileHash -LiteralPath $dest).Hash -ne $expected) { throw $dest }
    $copied++
}
Write-Output "1260 verified, $copied copied to $folder"
