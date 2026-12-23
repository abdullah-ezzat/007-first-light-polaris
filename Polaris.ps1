# SPDX-License-Identifier: MIT
# Local, version-specific installer for 007 First Light 1.1.1 on Windows x64.
[CmdletBinding()]
param(
    [ValidateSet('Install','Play','Check','Serial')]
    [string]$Action = 'Install'
)

Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'
$root = [IO.Directory]::GetParent($PSScriptRoot).FullName
$retail = [IO.Path]::Combine($root,'Retail')
$archiveName = '007-First-Light-RX580-D3D12-Fix-v1.1.1.zip'
$mode = if ($Action -eq 'Serial') { 'RX590-Serial' } else { 'RX590-Parallel' }
$destination = [IO.Path]::Combine($root,$mode)
$exe = '007FirstLight.exe'
$sourceHashes = [ordered]@{
    '007FirstLight.exe' = '5507B7E75BCBCE50505236BE6AA326DADD63DBF4B5C940234586FD37491AF81E'
    'd3d12.dll'         = '951A82E5240013E4230920E684CC855437C24C35944A12F33E555C1442670076'
    'd3d12core.dll'     = '9550DEC95A3FED14E1E2AC9A2CCE3CC817F69ABF35DAFB3388F1DB32C1692E1A'
    'dxgi.dll'          = 'C06CE3C4D327780915D857BEEEBE9C196CB4A59D306504B42A5F76DF06307CFB'
}
$lengths = @{'007FirstLight.exe'=64235912; 'd3d12.dll'=552372; 'd3d12core.dll'=5893459; 'dxgi.dll'=191287}
$targetNames = @{'007FirstLight.exe'=$exe; 'd3d12.dll'='vkf12.dll'; 'd3d12core.dll'='vkf12core.dll'; 'dxgi.dll'='dxgi.dll'}
$targetHashes = [ordered]@{
    '007FirstLight.exe' = 'FEF96D331A8912A265BE54076E627AC180D22C1426E5C6FE72C9EA64BC60C1E0'
    'vkf12.dll'         = '40859CC73FF209DF9EE99E2EE903407E3FB7DE4B3F77EB049AD7DED172586844'
    'vkf12core.dll'     = '9715D4A1D3D8140F29AF8F3A3D44475DC8AAE0961BCD60AA6390D3EEE2EA7873'
    'dxgi.dll'          = $sourceHashes['dxgi.dll']
}
if ($mode -eq 'RX590-Serial') {
    $targetHashes['vkf12core.dll'] = '2823D4F21D2B9B301915DDDDF196C261A8B4C58119853E87A5A2616AC956B397'
}
$conflicts = @('version.dll','sl.interposer.dll','d3d12.dll','d3d12core.dll')

function Get-Digest([IO.Stream]$Stream) {
    $sha = [Security.Cryptography.SHA256]::Create()
    try { return [BitConverter]::ToString($sha.ComputeHash($Stream)).Replace('-','') }
    finally { $sha.Dispose() }
}
function Test-LocalFile([string]$Path) {
    if (!(Test-Path -LiteralPath $Path -PathType Leaf)) { throw "Missing file $Path" }
    if ([IO.File]::GetAttributes($Path) -band [IO.FileAttributes]::ReparsePoint) { throw "Unexpected file link $Path" }
}
function Confirm-Install([string]$Folder) {
    if (![IO.Directory]::Exists($Folder)) { throw "Run Install.bat first. Missing $Folder" }
    if ([IO.File]::GetAttributes($Folder) -band [IO.FileAttributes]::ReparsePoint) { throw "Unexpected directory link $Folder" }
    foreach ($name in $targetHashes.Keys) {
        $path = [IO.Path]::Combine($Folder,$name)
        Test-LocalFile $path
        $stream = [IO.File]::OpenRead($path)
        try { $hash = Get-Digest $stream } finally { $stream.Dispose() }
        if ($hash -ne $targetHashes[$name]) { throw "Unexpected SHA-256 for $name in $Folder. See README.md for recovery." }
    }
    foreach ($name in $conflicts) {
        if ([IO.File]::Exists([IO.Path]::Combine($Folder,$name))) { throw "Conflicting file $name in $Folder" }
    }
    foreach ($name in 'PipelineCache.bin','D3D12\D3D12Core.dll') { Test-LocalFile ([IO.Path]::Combine($Folder,$name)) }
}
function Read-InputBytes([string]$Name, $Zip) {
    $size = $lengths[$Name]
    if ($null -ne $Zip) {
        # Never extract ZIP paths. Only read the four exact basenames, with bounded sizes.
        $matchesFound = @($Zip.Entries | Where-Object { $_.Name -ieq $Name })
        if ($matchesFound.Count -ne 1) { throw "Expected one $Name in the original RX580 v1.1.1 ZIP." }
        $entry = $matchesFound[0]
        if ($entry.Length -ne $size) { throw "Wrong size for $Name in the ZIP. Check the upstream version." }
        $stream = $entry.Open()
    } else {
        $path = [IO.Path]::Combine($retail,$Name)
        Test-LocalFile $path
        $stream = [IO.File]::OpenRead($path)
    }
    try {
        $bytes = [byte[]]::new($size)
        $offset = 0
        while ($offset -lt $size) {
            $n = $stream.Read($bytes,$offset,$size-$offset)
            if (!$n) { throw "Truncated $Name" }
            $offset += $n
        }
        if ($stream.ReadByte() -ne -1) { throw "Unexpected length for $Name" }
    } finally { $stream.Dispose() }
    $memory = [IO.MemoryStream]::new($bytes,$false)
    try { $hash = Get-Digest $memory } finally { $memory.Dispose() }
    if ($hash -ne $sourceHashes[$Name]) {
        throw "Source mismatch for $Name. Use the original RX580 v1.1.1 archive. See docs/compatibility.md."
    }
    return ,$bytes
}
function Set-LocalNames([byte[]]$Bytes,[int[]]$Offsets) {
    foreach ($at in $Offsets) {
        if ([Text.Encoding]::ASCII.GetString($Bytes,$at,5) -ine 'd3d12') { throw 'Unexpected translation library name.' }
        [Text.Encoding]::ASCII.GetBytes('vkf').CopyTo($Bytes,$at)
    }
}
function Set-ParallelCalls([byte[]]$Bytes) {
    # File offsets of CALL rel32 in the hash-pinned community build.
    # The paired Shared import thunks are 8 bytes before the Exclusive ones.
    # Include both error returns. Per-object synchronization stays as shipped.
    $acquire = @(0x4a8b2,0x4a9cf,0x4b697,0x4c77b,0x4ccfb,0x4d86d,
                 0x4df00,0x4e385,0x4f220,0x4fd77,0x7d79a,0x7df36)
    $release = @(0x4a8e3,0x4aa00,0x4b6b6,0x4c7b4,0x4c809,0x4cd34,0x4cd89,
                 0x4d8b2,0x4df4b,0x4e3c3,0x4f26d,0x4fdb8,0x7d7b9,0x7df55)
    foreach ($at in ($acquire + $release)) {
        $expected = if ($at -in $acquire) { 0x396058 } else { 0x395f40 }
        $rel = [BitConverter]::ToInt32($Bytes,$at+1)
        if ($Bytes[$at] -ne 0xE8 -or ($at+5+$rel) -ne $expected) { throw 'Unexpected compiler call target.' }
        [BitConverter]::GetBytes([int]($rel-8)).CopyTo($Bytes,$at+1)
    }
}
function Write-PatchedFiles([string]$Stage) {
    $zip = $null
    $pending = @{}
    try {
        foreach ($dir in $PSScriptRoot,$root) {
            $path = [IO.Path]::Combine($dir,$archiveName)
            if ([IO.File]::Exists($path)) {
                Write-Host "Reading $archiveName"
                Add-Type -AssemblyName System.IO.Compression.FileSystem
                $zip = [IO.Compression.ZipFile]::OpenRead($path)
                break
            }
        }
        if ($null -eq $zip) { Write-Host 'Checking Retail for the installed RX580 v1.1.1 package...' }
        foreach ($name in $sourceHashes.Keys) {
            $data = Read-InputBytes $name $zip
            switch ($name) {
                '007FirstLight.exe' {
                    Set-LocalNames $data @(0x2cd1de8,0x2d28e00,0x3379e2c)
                    # Use the detected logical count, retaining the engine's bounds and override.
                    if ($data[0x61d72] -ne 0xfe) { throw 'Unexpected worker count instruction.' }
                    $data[0x61d72] = 0
                    # Let the engine take its optional extension fallback on the Vulkan device.
                    if ([Text.Encoding]::Unicode.GetString($data,0x2d28e10,22) -cne 'amdxc64.dll') { throw 'Unexpected extension lookup.' }
                    $data[0x2d28e10] = 0x5f
                }
                'd3d12.dll' { Set-LocalNames $data @(0x1403b,0x14128,0x1a078) }
                'd3d12core.dll' {
                    Set-LocalNames $data @(0x4be341,0x50a5f4,0x50c75d,0x511f0a,0x514cb2,0x59503c)
                    if ($mode -eq 'RX590-Parallel') { Set-ParallelCalls $data }
                }
            }
            $pending[$targetNames[$name]] = $data
            Write-Host "  Verified source $name"
        }
    } finally { if ($null -ne $zip) { $zip.Dispose() } }
    # Validate all inputs before placing executable files on disk.
    [void][IO.Directory]::CreateDirectory($Stage)
    foreach ($target in $pending.Keys) {
        [IO.File]::WriteAllBytes([IO.Path]::Combine($Stage,$target),$pending[$target])
    }
}
function Confirm-GameVersion {
    $gameFile = [IO.Path]::Combine($retail,$exe)
    Test-LocalFile $gameFile
    $v = [Diagnostics.FileVersionInfo]::GetVersionInfo($gameFile)
    if ("$($v.FileMajorPart).$($v.FileMinorPart).$($v.FileBuildPart).$($v.FilePrivatePart)" -ne '1.1.1.0') {
        throw 'This release only supports game version 1.1.1.0.'
    }
}
function Install-LocalCopy {
    $nested = 'D3D12\D3D12Core.dll'
    foreach ($name in 'PipelineCache.bin',$nested) { Test-LocalFile ([IO.Path]::Combine($retail,$name)) }
    $skip = @($targetHashes.Keys) + $conflicts
    $files = @(Get-ChildItem -LiteralPath $retail -File | Where-Object {
        $_.Name -notin $skip -and $_.Extension -notin @('.exe','.log','.bak','.dmp','.zip','.bat','.cmd','.ps1')
    })
    $stage = [IO.Path]::Combine($root,'.polaris-'+[Guid]::NewGuid().ToString('N'))
    try {
        Write-PatchedFiles $stage
        Write-Host 'Copying local runtime files and any existing shader caches...'
        foreach ($item in $files) {
            Test-LocalFile $item.FullName
            [IO.File]::Copy($item.FullName,[IO.Path]::Combine($stage,$item.Name))
        }
        [void][IO.Directory]::CreateDirectory([IO.Path]::Combine($stage,'D3D12'))
        [IO.File]::Copy([IO.Path]::Combine($retail,$nested),[IO.Path]::Combine($stage,$nested))
        Confirm-Install $stage
        [IO.Directory]::Move($stage,$destination)
    } catch {
        if ([IO.Directory]::Exists($stage)) { Write-Host "Incomplete files may remain in $stage. Retail was left alone." }
        throw
    }
}
try {
    if (![Environment]::Is64BitProcess) { throw 'Use 64-bit Windows PowerShell.' }
    if (![IO.Directory]::Exists([IO.Path]::Combine($root,'Runtime')) -or ![IO.Directory]::Exists($retail)) {
        throw 'Put the extracted Polaris folder beside Retail and Runtime. See README.md.'
    }
    Confirm-GameVersion
    if ($Action -ne 'Check' -and (Get-Process -Name 007FirstLight -ErrorAction SilentlyContinue)) {
        throw '007 First Light is already running. Close it before installing or launching again.'
    }
    if ($Action -in @('Install','Serial') -and ![IO.Directory]::Exists($destination)) {
        Install-LocalCopy
    }
    Confirm-Install $destination
    Write-Host "Verified $mode" -ForegroundColor Green
    if ($Action -in @('Play','Serial')) {
        $p = Start-Process -FilePath ([IO.Path]::Combine($destination,$exe)) -WorkingDirectory $destination -PassThru
        Write-Host "Started 007 First Light (PID $($p.Id))."
    } elseif ($Action -eq 'Install') { Write-Host 'Ready. Double-click Play.bat.' }
    exit 0
} catch {
    Write-Host $_.Exception.Message -ForegroundColor Red
    exit 1
}
