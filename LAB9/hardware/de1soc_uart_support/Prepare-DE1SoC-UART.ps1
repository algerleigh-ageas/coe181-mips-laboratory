# Windows PowerShell 5.1; close Quartus before running. No FPGA programming.
$ErrorActionPreference = 'Stop'
$project = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..\de1soc_hello_uart')).Path
$baseline = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..\de1soc_hello')).Path
$core = @('processor.v','control.v','pc.v','adder.v','mux2.v','sign_extender.v','zero_extender.v','load_extender.v','register_file.v','inst_rom.v','alu.v','data_memory.v','async_memory.v','serial_buf.v')
$refs = @(Import-Csv -LiteralPath (Join-Path $PSScriptRoot 'verified_hashes.csv'))
if ($refs.Count -ne 19) { throw 'Invalid reference manifest' }
foreach ($ref in $refs) {
    $rel = $ref.File
    if ($rel -like 'benchmarks/hello_world/*') { $rel = $rel.Replace('hello_world','lab7-test') }
    foreach ($dir in @($project,$baseline)) {
        $path = Join-Path $dir $rel
        if (!(Test-Path -LiteralPath $path -PathType Leaf)) { throw "Missing $path" }
        if ((Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash -ne $ref.SHA256) { throw "Hash mismatch: $path" }
    }
}
foreach ($name in @('de1soc_hello.v','de1soc_hello.sdc')) {
    if ((Get-FileHash -LiteralPath (Join-Path $project $name)).Hash -ne (Get-FileHash -LiteralPath (Join-Path $baseline $name)).Hash) { throw "Original wrapper or SDC differs: $name" }
}
Write-Host 'VERIFIED: 14 core files, 5 memory images and original wrapper/SDC in both projects.'
$ip = Join-Path $project 'jtag_uart_system\synthesis\jtag_uart_system.v'
$qip = Join-Path $project 'jtag_uart_system\synthesis\jtag_uart_system.qip'
$qsys = Join-Path $project 'jtag_uart_system.qsys'
foreach ($path in @($ip,$qip,$qsys,(Join-Path $project 'de1soc_hello.qpf'),(Join-Path $project 'de1soc_hello.qsf'))) {
    if (!(Test-Path -LiteralPath $path -PathType Leaf)) { throw "Missing $path" }
}
$hdl = Get-Content -LiteralPath $ip -Raw
foreach ($name in @('clk_clk','reset_reset_n','jtag_uart_0_irq_irq','uart_chipselect','uart_address','uart_read_n','uart_readdata','uart_write_n','uart_writedata','uart_waitrequest')) {
    if ($hdl -notmatch ('\b'+[regex]::Escape($name)+'\b')) { throw "Generated IP port missing: $name" }
}
if ($hdl -notmatch 'module\s+jtag_uart_system\s*\(' -or $hdl -notmatch '\.writeBufferDepth\s*\(\s*64\s*\)' -or $hdl -notmatch '\.readBufferDepth\s*\(\s*64\s*\)') { throw 'Unexpected generated IP module or FIFO configuration' }
if ((Get-Content -LiteralPath $qsys -Raw) -notmatch 'name="clockFrequency"\s+value="50000000"') { throw 'Expected 50 MHz system clock' }
$compiler = (Get-Command iverilog -CommandType Application -ErrorAction Stop).Source
$simulator = (Get-Command vvp -CommandType Application -ErrorAction Stop).Source
$stamp = Get-Date -Format 'yyyyMMdd_HHmmss_fff'
$backup = Join-Path $project "uart_backup_$stamp"
New-Item -ItemType Directory -Path $backup | Out-Null
$files = @('mips_uart_tx.v','de1soc_hello_uart.v','jtag_uart_mock.v','de1soc_hello_uart_tb.v')
foreach ($name in $files) {
    $dest = Join-Path $project $name
    if (Test-Path -LiteralPath $dest) { Copy-Item -LiteralPath $dest -Destination $backup }
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot $name) -Destination $dest -Force
}
Push-Location -LiteralPath $project
try {
    $argsCompile = @('-g2012','-Wall','-s','de1soc_hello_uart_tb','-o','uart_test.out') + $core + @('de1soc_hello.v') + $files
    $ErrorActionPreference = 'Continue'
    & $compiler @argsCompile 2>&1 | ForEach-Object { $_.ToString() } | Tee-Object -FilePath 'uart_compile.txt' | Write-Host
    $code = $LASTEXITCODE
    $ErrorActionPreference = 'Stop'
    if ($code -ne 0 -or !(Test-Path -LiteralPath 'uart_test.out')) { throw "Simulation compilation failed: $code" }
    $ErrorActionPreference = 'Continue'
    & $simulator 'uart_test.out' 2>&1 | ForEach-Object { $_.ToString() } | Tee-Object -FilePath 'uart_simulation.txt' | Write-Host
    $code = $LASTEXITCODE
    $ErrorActionPreference = 'Stop'
    $log = Get-Content -LiteralPath 'uart_simulation.txt' -Raw
    if ($code -ne 0 -or $log -match '(?im)^\s*(ERROR:|FATAL:|FAIL:)' -or $log -notmatch 'UART WRAPPER TEST PASSED: 10 / 10 checks') { throw 'UART simulation failed; QSF left unchanged.' }
    # Keep the existing project/revision name and replace only the UART project's QSF.
    Copy-Item -LiteralPath 'de1soc_hello.qsf' -Destination $backup
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'uart_project.qsf') -Destination 'de1soc_hello.qsf' -Force
    Write-Host 'QSF configured: de1soc_hello_uart top, real QIP, 12 corrected pin assignments.'
} finally { $ErrorActionPreference = 'Stop'; Pop-Location }
Write-Host 'UART PROJECT PREPARED; 10 / 10 SIMULATION CHECKS PASSED'
Write-Host "Quartus project: $(Join-Path $project 'de1soc_hello.qpf')"
Write-Host "Backup: $backup"
Write-Host 'No compilation or FPGA programming performed. Stop for review.'
