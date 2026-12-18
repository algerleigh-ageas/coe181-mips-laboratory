# Windows PowerShell 5.1 / PowerShell 7. Local-only verification.
$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$stamp = (Get-Date -Format 'yyyyMMdd_HHmmss') + '_' + [guid]::NewGuid().ToString('N').Substring(0,8)
$report = Join-Path $root "results\final_regression_$stamp"
$work = Join-Path $env:TEMP "LAB9_regression_$stamp"
$compiler = (Get-Command iverilog -CommandType Application -ErrorAction Stop).Source
$simulator = (Get-Command vvp -CommandType Application -ErrorAction Stop).Source
$core = @('control.v','pc.v','adder.v','mux2.v','sign_extender.v','zero_extender.v','load_extender.v','register_file.v','inst_rom.v','alu.v','data_memory.v','async_memory.v','serial_buf.v')
$required = $core + @('processor.v','processor_hello.v','control_tb.v','testbench.v','hello_tb.v','immediate_logic_tb.v','upper_compare_tb.v','store_size_tb.v','load_size_tb.v','branch_equal_tb.v','branch_signed_tb.v','jump_basic_tb.v','jump_link_tb.v','rom_capacity_tb.v','shift_tb.v','blank.memh')
foreach ($file in $required) {
    if (!(Test-Path -LiteralPath (Join-Path $root $file) -PathType Leaf)) { throw "Missing source: $file" }
}
foreach ($name in @('lab7-test','nbhelloworld')) {
    foreach ($suffix in @('inst_rom','data_ram0','data_ram1','data_ram2','data_ram3')) {
        $file = Join-Path $root "benchmarks\$name\$name.$suffix.memh"
        if (!(Test-Path -LiteralPath $file -PathType Leaf)) { throw "Missing local benchmark: $file" }
    }
}
foreach ($processor in @('processor.v','processor_hello.v')) {
    if ((Get-Content -LiteralPath (Join-Path $root $processor) -Raw) -notmatch '\.ADDR_WIDTH\s*\(\s*10\s*\)') { throw "ROM width not set to 10 in $processor" }
}
New-Item -ItemType Directory -Path $report,$work | Out-Null
# Use a fresh working directory to avoid overwriting previous logs or waveforms.
# Copy only required local benchmark data; never publish these copies.
Copy-Item -LiteralPath (Join-Path $root 'blank.memh') -Destination $work
foreach ($name in @('lab7-test','nbhelloworld')) {
    $dest = Join-Path $work "benchmarks\$name"
    New-Item -ItemType Directory -Path $dest -Force | Out-Null
    foreach ($suffix in @('inst_rom','data_ram0','data_ram1','data_ram2','data_ram3')) {
        Copy-Item -LiteralPath (Join-Path $root "benchmarks\$name\$name.$suffix.memh") -Destination $dest
    }
}
# Record exact tested source hashes before simulation.
$required | ForEach-Object { Get-FileHash -Algorithm SHA256 -LiteralPath (Join-Path $root $_) } | Export-Csv -NoTypeInformation -Path (Join-Path $report 'source_hashes.csv')
$suites = @(
    @{Name='control_final';Top='control_tb';Processor='';Count=58;Args=@();Marker='ALL 58 FINAL CONTROL CHECKS PASSED'},
    @{Name='baseline_processor';Top='testbench';Processor='processor.v';Count=9;Args=@();Marker='ALL 9 BENCHMARK CHECKS PASSED'},
    @{Name='immediate_logic';Top='immediate_logic_tb';Processor='processor.v';Count=14;Args=@();Marker='ALL 14 IMMEDIATE LOGIC CHECKS PASSED'},
    @{Name='upper_compare';Top='upper_compare_tb';Processor='processor.v';Count=25;Args=@();Marker='ALL 25 UPPER IMMEDIATE AND COMPARISON CHECKS PASSED'},
    @{Name='store_size';Top='store_size_tb';Processor='processor.v';Count=35;Args=@();Marker='ALL 35 STORE SIZE CHECKS PASSED'},
    @{Name='load_size';Top='load_size_tb';Processor='processor.v';Count=54;Args=@();Marker='ALL 54 LOAD SIZE CHECKS PASSED'},
    @{Name='branch_equal';Top='branch_equal_tb';Processor='processor.v';Count=38;Args=@();Marker='ALL 38 BRANCH EQUALITY CHECKS PASSED'},
    @{Name='branch_signed';Top='branch_signed_tb';Processor='processor.v';Count=74;Args=@();Marker='ALL 74 SIGNED BRANCH CHECKS PASSED'},
    @{Name='jump_basic';Top='jump_basic_tb';Processor='processor.v';Count=36;Args=@();Marker='ALL 36 BASIC JUMP CHECKS PASSED'},
    @{Name='jump_link';Top='jump_link_tb';Processor='processor.v';Count=51;Args=@();Marker='ALL 51 JUMP AND LINK CHECKS PASSED'},
    @{Name='rom_capacity_main';Top='rom_capacity_tb';Processor='processor.v';Count=13;Args=@();Marker='ALL 13 ROM CAPACITY CHECKS PASSED'},
    @{Name='rom_capacity_hello';Top='rom_capacity_tb';Processor='processor_hello.v';Count=13;Args=@();Marker='ALL 13 ROM CAPACITY CHECKS PASSED'},
    @{Name='shift_main';Top='shift_tb';Processor='processor.v';Count=274;Args=@();Marker='ALL 274 SHIFT CHECKS PASSED'},
    @{Name='shift_hello';Top='shift_tb';Processor='processor_hello.v';Count=274;Args=@();Marker='ALL 274 SHIFT CHECKS PASSED'},
    @{Name='hello_1us';Top='hello_tb';Processor='processor_hello.v';Count=0;Args=@('+duration=1000');Marker='Result: PASS'},
    @{Name='hello_5us';Top='hello_tb';Processor='processor_hello.v';Count=0;Args=@('+duration=5000');Marker='Result: PASS'}
)
$records = @()
Push-Location -LiteralPath $work
try {
    foreach ($suite in $suites) {
        $name=$suite.Name
        Write-Host "=== $name ==="
        $state='FAIL'; $reason=''; $checks=0
        try {
            if ($suite.Processor -eq '') { $files=@('control.v','alu.v','sign_extender.v','zero_extender.v','mux2.v','control_tb.v') }
            else { $files=@($suite.Processor)+$core+@($suite.Top+'.v') }
            $sources=@($files | ForEach-Object { Join-Path $root $_ })
            $compileArgs=@('-g2012','-Wall','-s',$suite.Top,'-o',"$name.out")+$sources
            # Windows PowerShell 5.1 may wrap native stderr as ErrorRecords.
            # Allow warnings to be logged; use the real native exit code as the gate.
            $ErrorActionPreference='Continue'
            & $compiler @compileArgs 2>&1 | ForEach-Object { $_.ToString() } | Set-Content -Encoding UTF8 -Path (Join-Path $report "$name.compile.txt")
            $compileExit=$LASTEXITCODE
            $ErrorActionPreference='Stop'
            if ($compileExit -ne 0 -or !(Test-Path -LiteralPath "$name.out")) { throw "Compile failed (exit $compileExit)" }
            # Clear only VCDs in this isolated work directory; preserve prior suite files under separate names.
            $runArgs=@("$name.out")+@($suite.Args)
            $ErrorActionPreference='Continue'
            & $simulator @runArgs 2>&1 | ForEach-Object { $_.ToString() } | Set-Content -Encoding UTF8 -Path (Join-Path $report "$name.sim.txt")
            $simExit=$LASTEXITCODE
            $ErrorActionPreference='Stop'
            $log=Get-Content -Raw -LiteralPath (Join-Path $report "$name.sim.txt")
            if ($simExit -ne 0) { throw "Simulation failed (exit $simExit)" }
            if ($log -match '(?im)^\s*(ERROR:|FATAL:|FAIL:)') { throw 'Simulation log contains an error or failed check' }
            if (!$log.Contains($suite.Marker)) { throw 'Expected success marker missing' }
            if ($suite.Count -gt 0) {
                $n=$suite.Count
                if ($log -notmatch "(?m)^Total Tests\s*:\s*$n\s*$" -or $log -notmatch "(?m)^Passed\s*:\s*$n\s*$" -or $log -notmatch '(?m)^Failed\s*:\s*0\s*$') { throw 'Check counts differ from expected' }
                $checks=$n
            } elseif ($log -notmatch '(?m)^Characters:\s*11\s*/\s*11\s*$') { throw 'Expected 11-character output missing' }
            $state='PASS'
        } catch { $reason=$_.Exception.Message }
        finally { $ErrorActionPreference='Stop' }
        # Keep each suite's waveform separately, including both ROM configurations.
        $waveDir=Join-Path $work "waveforms\$name"
        New-Item -ItemType Directory -Path $waveDir -Force | Out-Null
        Get-ChildItem -LiteralPath $work -Filter '*.vcd' -File | Move-Item -Destination $waveDir -Force
        $records += [pscustomobject]@{Suite=$name;Status=$state;Checks=$checks;Expected=$suite.Count;Details=$reason}
        Write-Host "$name : $state $reason"
    }
} finally { Pop-Location }
$records | Export-Csv -NoTypeInformation -Path (Join-Path $report 'summary.csv')
$records | Format-Table -AutoSize | Out-String -Width 200 | Tee-Object -FilePath (Join-Path $report 'summary.txt') | Write-Host
$passed=@($records | Where-Object {$_.Status -eq 'PASS'}).Count
$checks=($records | Measure-Object -Property Checks -Sum).Sum
Write-Host "Suites passed : $passed / 16"
Write-Host "Counted checks: $checks / 968 (plus two 11-character Hello World tests)"
Write-Host "Logs: $report"
Write-Host "Waveforms: $(Join-Path $work 'waveforms')"
if ($passed -ne 16 -or $checks -ne 968) { throw 'FINAL REGRESSION FAILED. Inspect summary and suite logs.' }
Write-Host 'ALL 16 FINAL REGRESSION SUITES PASSED'
