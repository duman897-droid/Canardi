# Restores exact V27-Pilot R3 source, offline, in a fresh folder.
$ErrorActionPreference = 'Stop'
$Root = $PSScriptRoot
$ZipPath = Join-Path $Root 'Canardi_V27_Pilot_Godot.zip'
$Dest = Join-Path $Root 'restored'
$ExpectedHash = '8C720FFAF9D259E745822DC6B20C3319930CC6A0BD9C12785D7A5EC7CF6B9548'
if ((Test-Path -LiteralPath $ZipPath) -or (Test-Path -LiteralPath $Dest)) {
    throw 'Output exists. Move or rename it before restoring again.'
}
$Parts = 0..150 | ForEach-Object { Join-Path $Root ('archive/part-{0:D3}.bin' -f $_) }
foreach ($Part in $Parts) {
    if (-not (Test-Path -LiteralPath $Part -PathType Leaf)) { throw "Missing archive part: $Part" }
}
$Out = [System.IO.File]::Open($ZipPath, [System.IO.FileMode]::CreateNew)
try {
    foreach ($Part in $Parts) {
        $In = [System.IO.File]::OpenRead($Part)
        try { $In.CopyTo($Out) } finally { $In.Dispose() }
    }
} finally { $Out.Dispose() }
if (((Get-Item -LiteralPath $ZipPath).Length -ne 105062911) -or ((Get-FileHash -Algorithm SHA256 -LiteralPath $ZipPath).Hash -ne $ExpectedHash)) {
    throw 'Archive integrity check failed. No source was extracted.'
}
Expand-Archive -LiteralPath $ZipPath -DestinationPath $Dest
Write-Output "SHA-256 verified. Open: $(Join-Path $Dest 'game20/project.godot')"
