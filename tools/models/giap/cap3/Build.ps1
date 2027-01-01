# Build one local revision. Input: guarded Base and a clean Raid from tools/base16/Build.ps1.
param([ValidatePattern('^[a-zA-Z0-9_]+$')][string]$Version='A5',[string]$StudioExe, [switch]$All)
$ErrorActionPreference = 'Stop'
Push-Location (Join-Path $PSScriptRoot '../../../..')
try {
    if (!$StudioExe) {
        $StudioExe = Get-ChildItem -Path "$env:LOCALAPPDATA/Roblox/Versions/*/RobloxStudioBeta.exe" -File |
            Sort-Object LastWriteTime -Descending | Select-Object -First 1 -ExpandProperty FullName
    }
    if (!$StudioExe -or !(Test-Path -LiteralPath $StudioExe -PathType Leaf) -or
        (Split-Path $StudioExe -Leaf) -ne 'RobloxStudioBeta.exe') { throw 'Set -StudioExe to RobloxStudioBeta.exe' }
    $content = Join-Path (Split-Path $StudioExe) 'content'
    $output = if ($All) { 'build/giap-7-cap' } else { 'build/giap-mu-cap3-r15' }
    if ($All -and $Version -notmatch '^QS[0-9]+$') { throw 'Use -Version QS7 or another QS number for all tiers.' }
    $mode = if ($All) { 'all' } else { 'cap3' }
    $target = Join-Path $content "DesertR15/$Version"
    foreach ($role in 'Base','Raid') {
        if (Test-Path -LiteralPath "$output/ThuGiap-$role-$Version.rbxl.lock") { throw "Open preview. Choose another version." }
    }
    if (!(Test-Path -LiteralPath 'build/Base16B-16.04/QA16B-Local.rbxl')) { throw 'Build guarded Base16B first.' }
    $entry = if ($All) { 'tools/models/giap/dong_bo/kit.py' } else { 'tools/models/giap/cap3/helmet.py' }
    python -B -X utf8 $entry
    if ($LASTEXITCODE) { throw 'Geometry failed' }
    lune run tools/models/giap/cap3/preview $content $Version $mode
    if ($LASTEXITCODE) { throw 'Studio preview failed' }
    New-Item -ItemType Directory -Path $target -Force | Out-Null
    $records = Get-Content -Raw -LiteralPath "$output/pieces.json" | ConvertFrom-Json
    $items = @($records.PSObject.Properties.Value.parts)
    $wanted = if ($All) { 62 } else { 10 }
    if ($items.Count -ne $wanted) { throw "Expected $wanted rigid clusters" }
    foreach ($item in $items) {
        if ($item.file -notmatch '^(GT|MU)([1-9]|1[0-2])_(Than|Lung|Dai|VaiT|VaiP|Kinh)\.mesh$') { throw 'Bad part name' }
        $src = Join-Path "$output/DesertR15" $item.file
        $dest = Join-Path $target $item.file
        $expected = (Get-FileHash -LiteralPath $src).Hash
        Copy-Item -LiteralPath $src -Destination $dest -Force
        if ((Get-FileHash -LiteralPath $dest).Hash -ne $expected) { throw "Hash error for $dest" }
    }
    if ($All) {
        foreach ($size in 512,1024) {
            foreach ($kind in 'color','rough','metal') {
                $name = "field-$size-$kind.png"
                $src = Join-Path "$output/DesertR15" $name
                $dest = Join-Path $target $name
                Copy-Item -LiteralPath $src -Destination $dest -Force
                if ((Get-FileHash -LiteralPath $dest).Hash -ne (Get-FileHash -LiteralPath $src).Hash) { throw "Hash error for $dest" }
            }
        }
    }
    Write-Output "$wanted meshes verified in $target"
    lune run tools/models/giap/cap3/check $Version $mode
    if ($LASTEXITCODE) { throw "Rig check failed" }
} finally { Pop-Location }
