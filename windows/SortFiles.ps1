<#
    @title        Sort Files
    @version      0.1.0
    @author       La Gia Huy
    @since        2026-10-29
    @updated      2026-10-29
    @engine       Windows PowerShell 5.1
    @target       Windows
    @about        Moves files into subfolders named after their extension; image sequences get their own subfolder.

    SortFiles.ps1
    Copy SortFiles.bat into any folder and double-click it - it runs this script on that folder.
    (Running this .ps1 directly sorts the folder it sits in.)
    Files are moved into subfolders named after their extension:
        song.wav            -> wav\song.wav
        abc_000.exr, ...    -> exr\abc\abc_000.exr, ...   (image sequences)

    Modes:
        Root : only sort files sitting directly in this folder. Existing subfolders are left alone.
        All  : sort every file, including files inside subfolders. Subfolders that end up
               empty (anything that isn't an extension/sequence folder) are deleted.

    Optional parameters (skip the prompts):
        -Mode Root | All
        -Yes              don't ask for confirmation
        -Path <folder>    folder to sort (default: the folder this script is in)
#>
param(
    [ValidateSet('Root', 'All')]
    [string]$Mode,
    [switch]$Yes,
    [string]$Path,
    [string]$Launcher   # name of the .bat that called us, so it isn't sorted
)

# Extensions treated as frame sequences (numbered files get their own subfolder)
$SequenceExtensions = @('exr', 'png', 'jpg', 'jpeg', 'tif', 'tiff', 'dpx', 'tga', 'bmp', 'cin', 'hdr', 'webp', 'sgi', 'rgb', 'psd')
# Minimum number of numbered files with the same prefix to count as a sequence
$MinSequenceLength = 2
# System clutter that is never sorted (deleted when its folder is cleaned up)
$JunkFiles = @('thumbs.db', 'desktop.ini', '.ds_store')

if ($Path) { $Root = $Path } elseif ($PSScriptRoot) { $Root = $PSScriptRoot } else { $Root = (Get-Location).Path }
$Root = (Resolve-Path -LiteralPath $Root).ProviderPath.TrimEnd('\')
$SelfFiles = @('SortFiles.ps1', 'SortFiles.bat', $Launcher) | Where-Object { $_ } | ForEach-Object { $_.ToLower() }

Write-Host ""
Write-Host "Sorting folder: $Root" -ForegroundColor Cyan
Write-Host ""

if (-not $Mode) {
    Write-Host "  [1] Only files in this folder (leave subfolders alone)"
    Write-Host "  [2] Everything, including files already in subfolders (unrelated folders get removed)"
    Write-Host ""
    do { $choice = Read-Host "Choose 1 or 2" } while ($choice -notin @('1', '2'))
    $Mode = if ($choice -eq '1') { 'Root' } else { 'All' }
}

# ---------- Collect files ----------
if ($Mode -eq 'Root') {
    $files = Get-ChildItem -LiteralPath $Root -File -Force
} else {
    $files = Get-ChildItem -LiteralPath $Root -File -Force -Recurse
}
$junk  = @($files | Where-Object { $JunkFiles -contains $_.Name.ToLower() })
$files = @($files | Where-Object {
    -not ($_.DirectoryName -eq $Root -and $SelfFiles -contains $_.Name.ToLower()) -and
    -not ($JunkFiles -contains $_.Name.ToLower())
})

if ($files.Count -eq 0 -and $junk.Count -eq 0) {
    Write-Host "Nothing to sort." -ForegroundColor Yellow
    if (-not $Yes) { Read-Host "Press Enter to exit" | Out-Null }
    return
}

# ---------- Work out destinations ----------
function Get-ExtFolder($file) {
    $ext = $file.Extension.TrimStart('.').ToLower()
    if ([string]::IsNullOrWhiteSpace($ext)) { return 'no_extension' }
    return $ext
}

# Find sequences: group numbered files by (extension, name-without-trailing-digits)
$seqGroups = @{}
foreach ($f in $files) {
    $ext = Get-ExtFolder $f
    if ($SequenceExtensions -notcontains $ext) { continue }
    $base = [System.IO.Path]::GetFileNameWithoutExtension($f.Name)
    # Trailing digits that are part of a size like 9x16 or 1080x1920 are not frame numbers
    if ($base -match '\d[xX]\d+$') { continue }
    if ($base -match '^(?<prefix>.*?)(?<num>\d+)$') {
        $key = "$ext|$($Matches.prefix.ToLower())"
        if (-not $seqGroups.ContainsKey($key)) { $seqGroups[$key] = New-Object System.Collections.ArrayList }
        [void]$seqGroups[$key].Add([pscustomobject]@{ File = $f; Prefix = $Matches.prefix; Num = $Matches.num })
    }
}

$seqFolderOf = @{}   # full file path -> sequence folder name
$seqCount = 0
foreach ($key in $seqGroups.Keys) {
    $group = $seqGroups[$key]
    # Needs enough *different* frame numbers - same-named copies (e.g. from different subfolders) don't count
    if (@($group | Select-Object -ExpandProperty Num -Unique).Count -lt $MinSequenceLength) { continue }
    $seqCount++
    $name = $group[0].Prefix.TrimEnd('_', '.', '-', ' ')
    if ([string]::IsNullOrWhiteSpace($name)) { $name = 'sequence' }
    foreach ($item in $group) { $seqFolderOf[$item.File.FullName] = $name }
}

$plan = foreach ($f in $files) {
    $destDir = Join-Path $Root (Get-ExtFolder $f)
    if ($seqFolderOf.ContainsKey($f.FullName)) {
        $destDir = Join-Path $destDir $seqFolderOf[$f.FullName]
    }
    if ($f.DirectoryName.TrimEnd('\') -ieq $destDir.TrimEnd('\')) { continue }  # already in place
    [pscustomobject]@{ File = $f; DestDir = $destDir }
}
$plan = @($plan)

# ---------- Summary + confirm ----------
Write-Host ""
Write-Host "Mode: $Mode"
Write-Host "Files to move: $($plan.Count)  (already in place: $($files.Count - $plan.Count))"
Write-Host "Sequences detected: $seqCount"
if ($junk.Count) { Write-Host "Junk files to delete (Thumbs.db, desktop.ini, .DS_Store): $($junk.Count)" }
$plan | Group-Object { $_.DestDir.Substring($Root.Length).TrimStart('\') } | Sort-Object Name |
    ForEach-Object { Write-Host ("   {0,-40} {1} file(s)" -f ($_.Name + '\'), $_.Count) }
if ($Mode -eq 'All') { Write-Host "Empty / unrelated subfolders will be deleted afterwards." -ForegroundColor Yellow }
Write-Host ""

if (-not $Yes) {
    $ok = Read-Host "Proceed? (Y/N)"
    if ($ok -notmatch '^[yY]') { Write-Host "Cancelled."; return }
}

# ---------- Move ----------
function Get-UniquePath($dir, $name) {
    $target = Join-Path $dir $name
    if (-not (Test-Path -LiteralPath $target)) { return $target }
    $stem = [System.IO.Path]::GetFileNameWithoutExtension($name)
    $ext  = [System.IO.Path]::GetExtension($name)
    $i = 1
    do { $target = Join-Path $dir "$stem ($i)$ext"; $i++ } while (Test-Path -LiteralPath $target)
    return $target
}

$moved = 0; $failed = 0
foreach ($item in $plan) {
    try {
        if (-not (Test-Path -LiteralPath $item.DestDir)) {
            New-Item -ItemType Directory -Path $item.DestDir -Force | Out-Null
        }
        $target = Get-UniquePath $item.DestDir $item.File.Name
        Move-Item -LiteralPath $item.File.FullName -Destination $target -ErrorAction Stop
        $moved++
    } catch {
        Write-Host "  Failed: $($item.File.FullName) - $($_.Exception.Message)" -ForegroundColor Red
        $failed++
    }
}

# ---------- Delete junk files ----------
$deleted = 0
foreach ($j in $junk) {
    try {
        Remove-Item -LiteralPath $j.FullName -Force -ErrorAction Stop
        $deleted++
    } catch {
        Write-Host "  Could not delete: $($j.FullName) - $($_.Exception.Message)" -ForegroundColor Red
    }
}

# ---------- Clean up unrelated folders (All mode) ----------
$removed = 0
if ($Mode -eq 'All') {
    # Deepest first so parents become empty after their children are removed
    $dirs = Get-ChildItem -LiteralPath $Root -Directory -Recurse -Force |
        Sort-Object { $_.FullName.Length } -Descending
    foreach ($d in $dirs) {
        if (@(Get-ChildItem -LiteralPath $d.FullName -Force).Count -eq 0) {
            try {
                Remove-Item -LiteralPath $d.FullName -Force -ErrorAction Stop
                $removed++
            } catch {
                Write-Host "  Could not remove folder: $($d.FullName) - $($_.Exception.Message)" -ForegroundColor Red
            }
        }
    }
}

Write-Host ""
Write-Host "Done. Moved $moved file(s)$(if ($failed) { ", $failed failed" })$(if ($deleted) { ", deleted $deleted junk file(s)" })$(if ($Mode -eq 'All') { ", removed $removed folder(s)" })." -ForegroundColor Green
if (-not $Yes) { Read-Host "Press Enter to exit" | Out-Null }
