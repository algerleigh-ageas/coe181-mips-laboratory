# Windows PowerShell 5.1 / PowerShell 7. Run from the LAB9 source directory.
# No HDL or instructor memory image in LAB9 is modified.
$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$stamp = (Get-Date -Format 'yyyyMMdd_HHmmss') + '_' + [guid]::NewGuid().ToString('N').Substring(0,8)
$report = Join-Path $root "results\application_benchmarks_$stamp"
$work = Join-Path $env:TEMP "LAB9_app_$stamp"
$compiler = (Get-Command iverilog -CommandType Application).Source
$simulator = (Get-Command vvp -CommandType Application).Source
$core = @('processor.v','control.v','pc.v','adder.v','mux2.v','sign_extender.v','zero_extender.v','load_extender.v','register_file.v','inst_rom.v','alu.v','data_memory.v','async_memory.v','serial_buf.v','application_benchmark_tb.v')
$suffixes = @('inst_rom','data_ram0','data_ram1','data_ram2','data_ram3')
$cases = @(
    @{Name='nbhelloworld';Mode=0;Cycles=40;Nops=13;Bytes=11;Static=27;Words=40;End='004000a0'},
    @{Name='hello_world';Mode=1;Cycles=554;Nops=126;Bytes=12;Static=266;Words=348;End='00400020'},
    @{Name='fib';Mode=2;Cycles=4159;Nops=900;Bytes=27;Static=308;Words=400;End='00400020'},
    @{Name='lab8-test';Mode=3;Cycles=89;Nops=7;Bytes=11;Static=-1;Words=-1;End='00400108'}
)
foreach ($file in $core) {
    if (!(Test-Path -LiteralPath (Join-Path $root $file) -PathType Leaf)) { throw "Missing source: $file" }
}
$p = Get-Content -LiteralPath (Join-Path $root 'processor.v') -Raw
if ($p -notmatch '\.ADDR_WIDTH\s*\(\s*10\s*\)') { throw 'Expected 10-bit instruction ROM' }
# Confirm all five hard-coded paths before using an isolated directory alias.
foreach ($suffix in $suffixes) {
    $path = "benchmarks/lab7-test/lab7-test.$suffix.memh"
    if (!$p.Contains('"'+$path+'"')) { throw "Unexpected processor memory configuration: $path" }
}
foreach ($case in $cases) {
    foreach ($suffix in $suffixes) {
        $name = $case.Name
        $path = Join-Path $root "benchmarks\$name\$name.$suffix.memh"
        if (!(Test-Path -LiteralPath $path -PathType Leaf)) { throw "Missing benchmark image: $path" }
    }
}
New-Item -ItemType Directory -Path $report,$work | Out-Null
Write-Host "Results: $report"
Write-Host "Temporary working directory: $work"
# Archive the source and benchmark hashes (not instructor binaries).
$hashes = foreach ($file in ($core+@('Run-LAB9-Benchmarks.ps1','benchmark_image_hashes.csv'))) {
    $h=Get-FileHash -LiteralPath (Join-Path $root $file) -Algorithm SHA256
    [pscustomobject]@{File=$file;SHA256=$h.Hash}
}
$hashes | Export-Csv -NoTypeInformation -Path (Join-Path $report 'source_hashes.csv')
$referenceHashes=Import-Csv -LiteralPath (Join-Path $root 'benchmark_image_hashes.csv')
$images = foreach ($case in $cases) {
    $name=$case.Name
    foreach ($suffix in $suffixes) {
        $rel="benchmarks/$name/$name.$suffix.memh"
        $hash=(Get-FileHash -LiteralPath (Join-Path $root $rel) -Algorithm SHA256).Hash
        $ref=@($referenceHashes | Where-Object {$_.File -eq $rel})
        $status='Local only (not in uploaded archive)'
        if ($ref.Count -eq 1) {
            if ($hash -ne $ref[0].SHA256) { throw "Original archive hash mismatch: $rel. Inspect before proceeding." }
            $status='Matches uploaded archive'
        } elseif ($name -ne 'lab8-test') { throw "Missing reference hash: $rel" }
        [pscustomobject]@{File=$rel;SHA256=$hash;Verification=$status}
    }
}
$images | Export-Csv -NoTypeInformation -Path (Join-Path $report 'benchmark_hashes.csv')
function Read-Rom([string]$Path) {
    $index=0
    $words=@{}
    $raw=Get-Content -LiteralPath $Path -Raw
    if ([string]::IsNullOrWhiteSpace($raw)) { throw "Empty ROM: $Path" }
    # The supplied files contain only hexadecimal word data and @word addresses.
    foreach ($token in ($raw -split '\s+' | Where-Object {$_ -ne ''})) {
        if ($token -match '^@([0-9a-fA-F]+)$') { $index=[Convert]::ToInt32($Matches[1],16) }
        elseif ($token -match '^[0-9a-fA-F]{8}$') {
            if ($index -lt 0 -or $index -ge 1024 -or $words.ContainsKey($index)) { throw "Invalid/duplicate ROM index $index" }
            $words[$index]=([string]$token).ToLowerInvariant()
            $index++
        } else { throw "Unexpected ROM token: $token" }
    }
    if ($words.Count -eq 0) { throw 'No ROM words' }
    $words
}
function Read-Metric([string]$Log,[string]$Label) {
    $pattern='(?m)^'+[regex]::Escape($Label)+':\s*(\d+)\s*$'
    $match=[regex]::Match($Log,$pattern)
    if (!$match.Success) { throw "Missing metric: $Label" }
    [int]$match.Groups[1].Value
}
$records=@()
foreach ($case in $cases) {
    $name=$case.Name
    Write-Host "=== $name ==="
    $dest=Join-Path $report $name
    $run=Join-Path $work $name
    $alias=Join-Path $run 'benchmarks\lab7-test'
    New-Item -ItemType Directory -Path $dest,$alias -Force | Out-Null
    $status='FAIL'; $reason=''; $cycles=$null; $executed=$null; $nops=$null; $zeroAdds=$null; $sll=$null; $sra=$null; $static=$null; $wordCount=$null; $bytes=$null; $cpi=$null; $ns=$null
    try {
        $romPath=Join-Path $root "benchmarks\$name\$name.inst_rom.memh"
        $rom=Read-Rom $romPath
        $wordCount=$rom.Count
        $maxWords=1+($rom.Keys | Measure-Object -Maximum).Maximum
        $static=@($rom.Values | Where-Object {$_ -ne '00000000'}).Count
        if ($case.Words -ge 0 -and ($wordCount -ne $case.Words -or $static -ne $case.Static)) { throw 'Static ROM counts differ from archive reference' }
        foreach ($suffix in $suffixes) {
            $src=Join-Path $root "benchmarks\$name\$name.$suffix.memh"
            Copy-Item -LiteralPath $src -Destination (Join-Path $alias "lab7-test.$suffix.memh")
        }
        # Compile the exact Stage 7.2 source; the path alias exists only in this run's temp directory.
        Push-Location -LiteralPath $run
        try {
            $files=@($core | ForEach-Object {Join-Path $root $_})
            $argsCompile=@('-g2012','-Wall','-s','application_benchmark_tb','-o','benchmark.out')+$files
            $ErrorActionPreference='Continue'
            & $compiler @argsCompile 2>&1 | ForEach-Object {$_.ToString()} | Set-Content -Encoding UTF8 -Path (Join-Path $dest 'compile.txt')
            $code=$LASTEXITCODE
            $ErrorActionPreference='Stop'
            if ($code -ne 0 -or !(Test-Path -LiteralPath 'benchmark.out')) { throw "Compilation failed (exit $code)" }
            $argsRun=@('benchmark.out',"+mode=$($case.Mode)","+words=$maxWords")
            $ErrorActionPreference='Continue'
            & $simulator @argsRun 2>&1 | ForEach-Object {$_.ToString()} | Set-Content -Encoding UTF8 -Path (Join-Path $dest 'simulation.txt')
            $code=$LASTEXITCODE
            $ErrorActionPreference='Stop'
            if ($code -ne 0) { throw "Simulation failed (exit $code)" }
        } finally { $ErrorActionPreference='Stop'; Pop-Location }
        $log=Get-Content -LiteralPath (Join-Path $dest 'simulation.txt') -Raw
        if ($log -match '(?im)^\s*(ERROR:|FATAL:|FAIL:)' -or !$log.Contains('APPLICATION BENCHMARK PASSED')) { throw 'Simulation failed or missing pass marker' }
        $cycles=Read-Metric $log 'Cycles'
        $executed=Read-Metric $log 'Executed instructions'
        $nops=Read-Metric $log 'Executed canonical NOPs'
        $zeroAdds=Read-Metric $log 'Executed add zero,zero,zero'
        $sll=Read-Metric $log 'Executed SLL'
        $sra=Read-Metric $log 'Executed SRA'
        $bytes=Read-Metric $log 'Serial bytes'
        $ns=Read-Metric $log 'Execution time ns'
        if ($cycles -ne $case.Cycles -or $executed -ne $cycles -or $nops -ne $case.Nops -or $bytes -ne $case.Bytes -or $ns -ne 20*$cycles) { throw 'Measured metrics differ from reference' }
        if ($log -notmatch ('(?im)^Completion PC:\s*'+$case.End+'\s*$')) { throw 'Incorrect completion PC' }
        $trace=Import-Csv -LiteralPath (Join-Path $run 'execution_trace.csv')
        if (@($trace).Count -ne $cycles) { throw 'Trace length does not match execution count' }
        # Independently verify each fetched instruction against the loaded ROM image (including endian conversion).
        $prevNext='00400000'; $rowCount=0
        foreach ($row in $trace) {
            $rowCount++
            if ([int]$row.cycle -ne $rowCount -or $row.pc -ne $prevNext) { throw "Trace discontinuity at cycle $rowCount" }
            $addr=[Convert]::ToInt64($row.pc,16)
            $index=[int](($addr-0x400000)/4)
            if (!$rom.ContainsKey($index)) { throw "Executed uninitialized ROM index $index" }
            $raw=$rom[$index]
            $decoded=$raw.Substring(6,2)+$raw.Substring(4,2)+$raw.Substring(2,2)+$raw.Substring(0,2)
            if ($decoded -ne $row.instruction) { throw "Fetched word mismatch at cycle $rowCount" }
            $prevNext=$row.next_pc
        }
        if ($prevNext -ne $case.End) { throw 'Trace completion PC mismatch' }
        $cpi=[double]$cycles/$executed
        $status='PASS'
    } catch { $reason=$_.Exception.Message }
    finally {
        $ErrorActionPreference='Stop'
        foreach ($evidence in @('execution_trace.csv','serial.txt','serial.hex','application_benchmark.vcd')) {
            $src=Join-Path $run $evidence
            if (Test-Path -LiteralPath $src -PathType Leaf) { Copy-Item -LiteralPath $src -Destination $dest }
        }
    }
    $records += [pscustomobject]@{Benchmark=$name;Status=$status;ROMWords=$wordCount;StaticNonNOP=$static;Cycles=$cycles;Executed=$executed;ExecutedNOPs=$nops;ExecutedZeroAdds=$zeroAdds;ExecutedNonNOP=$(if ($null -ne $executed -and $null -ne $nops) {$executed-$nops});SLL=$sll;SRA=$sra;SerialBytes=$bytes;CPI=$cpi;Execution_ns=$ns;Details=$reason}
    Write-Host "$name : $status $reason"
}
$records | Export-Csv -NoTypeInformation -Path (Join-Path $report 'summary.csv')
$records | Format-Table Benchmark,Status,ROMWords,StaticNonNOP,Cycles,Executed,ExecutedNOPs,SerialBytes,CPI,Execution_ns -AutoSize | Out-String -Width 200 | Tee-Object -FilePath (Join-Path $report 'summary.txt') | Write-Host
$pass=@($records | Where-Object {$_.Status -eq 'PASS'}).Count
Write-Host "Benchmarks passed: $pass / 4"
Write-Host "Results: $report"
if ($pass -ne 4) { throw 'APPLICATION BENCHMARKS FAILED. Inspect per-benchmark simulation.txt and summary.csv.' }
Write-Host 'ALL 4 APPLICATION BENCHMARKS PASSED'
