[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$Tag,

    [Parameter(Mandatory = $true)]
    [string]$ZipPath,

    [string]$SourceArchive,
    [string]$NotesFile,
    [string]$Repository = 'iceblyte/portable-releases'
)

$ErrorActionPreference = 'Stop'

if ($Tag -notmatch '^[a-z0-9][a-z0-9.-]*-v\d+\.\d+\.\d+([-.][0-9A-Za-z.-]+)?$') {
    throw "Tag must follow '<app>-v<version>', got: $Tag"
}

$zip = Get-Item -LiteralPath $ZipPath
if ($zip.Extension -ne '.zip') { throw 'ZipPath must point to a .zip file.' }
if ($zip.Name -notmatch '-windows-x64\.zip$') {
    throw "Portable archive name must end with '-windows-x64.zip': $($zip.Name)"
}
if ([string]::IsNullOrWhiteSpace($SourceArchive) -eq $true) {
    Write-Warning 'No source archive supplied. AGPL/GPL builds require a corresponding source asset.'
} else {
    if (-not (Test-Path -LiteralPath $SourceArchive -PathType Leaf)) { throw "Source archive not found: $SourceArchive" }
}

$gh = Get-Command gh -ErrorAction SilentlyContinue
if (-not $gh) { throw 'GitHub CLI (gh) is required and must be authenticated.' }

$sums = Join-Path $zip.DirectoryName 'SHA256SUMS.txt'
$lines = @()
$zipHash = (Get-FileHash -LiteralPath $zip.FullName -Algorithm SHA256).Hash.ToLowerInvariant()
$lines += "$zipHash  $($zip.Name)"
if (-not [string]::IsNullOrWhiteSpace($SourceArchive)) {
    $source = Get-Item -LiteralPath $SourceArchive
    $sourceHash = (Get-FileHash -LiteralPath $source.FullName -Algorithm SHA256).Hash.ToLowerInvariant()
    $lines += "$sourceHash  $($source.Name)"
}
[IO.File]::WriteAllText($sums, ($lines -join [Environment]::NewLine) + [Environment]::NewLine, (New-Object Text.UTF8Encoding($false)))

$assets = @($zip.FullName, $sums)
if (-not [string]::IsNullOrWhiteSpace($SourceArchive)) { $assets += (Get-Item -LiteralPath $SourceArchive).FullName }

$args = @('release', 'create', $Tag, "--repo", $Repository, '--title', $Tag)
if (-not [string]::IsNullOrWhiteSpace($NotesFile)) {
    if (-not (Test-Path -LiteralPath $NotesFile -PathType Leaf)) { throw "Notes file not found: $NotesFile" }
    $args += @('--notes-file', (Resolve-Path -LiteralPath $NotesFile).Path)
} else {
    $args += @('--notes', "Portable release $Tag")
}
$args += $assets

& gh @args
if ($LASTEXITCODE -ne 0) { throw "gh release create failed with exit code $LASTEXITCODE." }
Write-Host "Published $Tag with SHA256SUMS.txt."
