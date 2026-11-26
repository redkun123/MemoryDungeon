$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$pack = Join-Path $root 'SlayTheSpire2.pck'
$reader = [IO.BinaryReader]::new([IO.File]::OpenRead($pack))
try {
    if ($reader.ReadUInt32() -ne 0x43504447) { throw 'Not a Godot PCK' }
    $version = $reader.ReadUInt32()
    if ($version -ne 3) { throw 'This inspector supports PCK v3 only' }
    $engine = '{0}.{1}.{2}' -f $reader.ReadUInt32(), $reader.ReadUInt32(), $reader.ReadUInt32()
    $flags = $reader.ReadUInt32()
    if ($flags -band 1) { throw 'Encrypted directory: unsupported' }
    $base = $reader.ReadUInt64()
    $directory = $reader.ReadUInt64()
    if ($directory -ge $reader.BaseStream.Length) { throw 'Invalid directory offset' }
    $reader.BaseStream.Position = $directory
    $count = $reader.ReadUInt32()
    if ($count -gt 1000000) { throw 'Invalid entry count' }
    $entries = @(for ($i = 0; $i -lt $count; $i++) {
        $length = $reader.ReadUInt32()
        if ($length -gt 32768) { throw 'Invalid path length' }
        $path = [Text.Encoding]::UTF8.GetString($reader.ReadBytes($length)).TrimEnd([char]0)
        $offset = $reader.ReadUInt64() + $base
        $size = $reader.ReadUInt64()
        $md5 = [BitConverter]::ToString($reader.ReadBytes(16)).Replace('-', '').ToLowerInvariant()
        $entryFlags = $reader.ReadUInt32()
        if ($offset -gt $reader.BaseStream.Length -or $size -gt ($reader.BaseStream.Length - $offset)) { throw "Entry out of bounds: $path" }
        [pscustomobject]@{Path=$path; Offset=$offset; Size=$size; MD5=$md5; Flags=$entryFlags; Extension=[IO.Path]::GetExtension($path)}
    })
    $entries | Export-Csv (Join-Path $PSScriptRoot 'pack-inventory.csv') -NoTypeInformation -Encoding UTF8
    $summary = [ordered]@{
        PackFormat=$version; Engine=$engine; PackFlags=$flags; FileBase=$base; DirectoryOffset=$directory; EntryCount=$count
        EncryptedEntries=@($entries | Where-Object { $_.Flags -band 1 }).Count
        Extensions=@($entries | Group-Object Extension | Sort-Object Count -Descending | Select-Object Name,Count)
    }
    $summary | ConvertTo-Json -Depth 5 | Set-Content (Join-Path $PSScriptRoot 'pack-summary.json') -Encoding UTF8
    $summary | ConvertTo-Json -Depth 5
} finally { $reader.Dispose() }
$assemblyPath = Join-Path $root 'data_sts2_windows_x86_64/sts2.dll'
$raw = [Text.Encoding]::ASCII.GetString([IO.File]::ReadAllBytes($assemblyPath))
[regex]::Matches($raw, '[\x20-\x7e]{8,}') | ForEach-Object Value | Where-Object { $_ -match '^MegaCrit\.' } | Sort-Object -Unique | Set-Content (Join-Path $PSScriptRoot 'assembly-symbols.txt') -Encoding UTF8
@('release_info.json','data_sts2_windows_x86_64/sts2.dll','SlayTheSpire2.pck') | ForEach-Object { Get-FileHash (Join-Path $root $_) -Algorithm SHA256 } | Select-Object Path,Hash | ConvertTo-Json | Set-Content (Join-Path $PSScriptRoot 'baseline-hashes.json') -Encoding UTF8
