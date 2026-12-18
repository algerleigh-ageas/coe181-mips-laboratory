# Windows PowerShell 5.1. No Quartus compilation or FPGA programming.
$ErrorActionPreference = 'Stop'
$hardware = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..')).Path
$lab = (Resolve-Path -LiteralPath (Join-Path $hardware '..')).Path
$source = Join-Path $hardware 'de1soc_hello_uart'
$target = Join-Path $hardware 'de1soc_fib_hex_uart'
if (Test-Path -LiteralPath $target) { throw "Target already exists: $target. Preserve it for review; do not overwrite." }
$core = @('processor.v','control.v','pc.v','adder.v','mux2.v','sign_extender.v','zero_extender.v','load_extender.v','register_file.v','inst_rom.v','alu.v','data_memory.v','async_memory.v','serial_buf.v')
$refs = @(Import-Csv -LiteralPath (Join-Path $PSScriptRoot 'verified_hashes.csv'))
if ($refs.Count -ne 19) { throw 'Invalid reference manifest' }
function Assert-Hash([string]$path, [string]$expected) {
    if (!(Test-Path -LiteralPath $path -PathType Leaf)) { throw "Missing $path" }
    if ((Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash -ne $expected) { throw "Hash mismatch: $path" }
}
foreach ($ref in $refs) {
    if ($ref.File -like 'benchmarks/fib/*') { $base = $lab } else { $base = $source }
    Assert-Hash (Join-Path $base $ref.File) $ref.SHA256
}
$controllerHash = 'CB9F601D29F34C64E4BB9447533891B65DB1F1297A371E683112ABD2288785B7'
Assert-Hash (Join-Path $source 'mips_uart_tx.v') $controllerHash
Assert-Hash (Join-Path $PSScriptRoot 'mips_uart_tx.v') $controllerHash
Write-Host 'VERIFIED: 14 original core files, 5 Fibonacci memory images, unchanged UART controller.'
$ip = Join-Path $source 'jtag_uart_system\synthesis\jtag_uart_system.v'
$qip = Join-Path $source 'jtag_uart_system\synthesis\jtag_uart_system.qip'
$qsys = Join-Path $source 'jtag_uart_system.qsys'
foreach ($path in @($ip,$qip,$qsys)) {
    if (!(Test-Path -LiteralPath $path -PathType Leaf)) { throw "Missing $path" }
}
$hdl = Get-Content -LiteralPath $ip -Raw
foreach ($name in @('clk_clk','reset_reset_n','jtag_uart_0_irq_irq','uart_chipselect','uart_address','uart_read_n','uart_readdata','uart_write_n','uart_writedata','uart_waitrequest')) {
    if ($hdl -notmatch ('\b'+[regex]::Escape($name)+'\b')) { throw "Generated IP port missing: $name" }
}
if ($hdl -notmatch 'module\s+jtag_uart_system\s*\(' -or $hdl -notmatch '\.writeBufferDepth\s*\(\s*64\s*\)' -or $hdl -notmatch '\.readBufferDepth\s*\(\s*64\s*\)') { throw 'Unexpected IP interface or FIFO depth' }
if ((Get-Content -LiteralPath $qsys -Raw) -notmatch 'name="clockFrequency"\s+value="50000000"') { throw 'Expected 50 MHz clock' }
$compiler = (Get-Command iverilog -CommandType Application -ErrorAction Stop).Source
$simulator = (Get-Command vvp -CommandType Application -ErrorAction Stop).Source
New-Item -ItemType Directory -Path $target | Out-Null
# All generated sources and proprietary benchmark data remain local.
Set-Content -LiteralPath (Join-Path $target '.gitignore') -Value '*' -Encoding ASCII
foreach ($name in $core) { Copy-Item -LiteralPath (Join-Path $source $name) -Destination $target }
$memory = Join-Path $target 'benchmarks\lab7-test'
New-Item -ItemType Directory -Path $memory -Force | Out-Null
foreach ($ref in $refs) {
    if ($ref.File -like 'benchmarks/fib/*') {
        $name = (Split-Path $ref.File -Leaf) -replace '^fib\.', 'lab7-test.'
        $dest = Join-Path $memory $name
        Copy-Item -LiteralPath (Join-Path $lab $ref.File) -Destination $dest
        Assert-Hash $dest $ref.SHA256
    } else { Assert-Hash (Join-Path $target $ref.File) $ref.SHA256 }
}
# Copy generated IP directory, not old Quartus output files or database.
Copy-Item -LiteralPath (Join-Path $source 'jtag_uart_system') -Destination $target -Recurse
Copy-Item -LiteralPath $qsys -Destination $target
$files = @('mips_uart_tx.v','fib_output_checker.v','fib_hex_display.v','de1soc_fib_uart.v','jtag_uart_mock.v','de1soc_fib_uart_tb.v')
foreach ($name in ($files + @('de1soc_fib.sdc','verified_hashes.csv','expected_pins.csv'))) {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot $name) -Destination $target
}
Push-Location -LiteralPath $target
try {
    $argsCompile = @('-g2012','-Wall','-s','de1soc_fib_uart_tb','-o','fib_uart_test.out') + $core + $files
    $ErrorActionPreference = 'Continue'
    & $compiler @argsCompile 2>&1 | ForEach-Object { $_.ToString() } | Tee-Object -FilePath 'fib_uart_compile.txt' | Write-Host
    $code = $LASTEXITCODE
    $ErrorActionPreference = 'Stop'
    if ($code -ne 0 -or !(Test-Path -LiteralPath 'fib_uart_test.out')) { throw "Simulation compilation failed: $code" }
    $ErrorActionPreference = 'Continue'
    & $simulator 'fib_uart_test.out' 2>&1 | ForEach-Object { $_.ToString() } | Tee-Object -FilePath 'fib_uart_simulation.txt' | Write-Host
    $code = $LASTEXITCODE
    $ErrorActionPreference = 'Stop'
    $log = Get-Content -LiteralPath 'fib_uart_simulation.txt' -Raw
    if ($code -ne 0 -or $log -match '(?im)^\s*(ERROR:|FATAL:|FAIL:)' -or $log -notmatch 'FIB HEX UART WRAPPER TEST PASSED: 24 / 24 checks') { throw 'Fibonacci UART simulation failed; no QPF/QSF installed.' }
    foreach ($name in @('de1soc_fib.qpf','de1soc_fib.qsf')) {
        Copy-Item -LiteralPath (Join-Path $PSScriptRoot $name) -Destination $target
    }
} finally { $ErrorActionPreference = 'Stop'; Pop-Location }
Write-Host 'FIBONACCI HEX UART PROJECT PREPARED; 24 / 24 SIMULATION CHECKS PASSED'
Write-Host "Quartus project: $(Join-Path $target 'de1soc_fib.qpf')"
Write-Host 'No Quartus compilation or FPGA programming performed. Stop for review.'
