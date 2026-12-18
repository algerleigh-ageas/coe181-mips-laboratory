# Run from LAB9/hardware/de1soc_support. Windows PowerShell 5.1 compatible.
# Creates a new isolated project; no Quartus compilation or programming performed.
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..\..')).Path
$project = Join-Path $root 'hardware\de1soc_hello'
if (Test-Path -LiteralPath $project) { throw "Project already exists, no files overwritten: $project" }
$compiler = (Get-Command iverilog -CommandType Application -ErrorAction Stop).Source
$simulator = (Get-Command vvp -CommandType Application -ErrorAction Stop).Source
$core = @('processor.v','control.v','pc.v','adder.v','mux2.v','sign_extender.v','zero_extender.v','load_extender.v','register_file.v','inst_rom.v','alu.v','data_memory.v','async_memory.v','serial_buf.v')
$suffixes = @('inst_rom','data_ram0','data_ram1','data_ram2','data_ram3')
$images = @($suffixes | ForEach-Object { "benchmarks/hello_world/hello_world.$_.memh" })
$expected = @($core + $images)
$refs = @(Import-Csv -LiteralPath (Join-Path $PSScriptRoot 'verified_hashes.csv'))
if ($refs.Count -ne 19) { throw 'Reference manifest must contain 19 entries.' }
foreach ($file in $expected) {
    $ref = @($refs | Where-Object { $_.File -ceq $file })
    if ($ref.Count -ne 1) { throw "Missing or duplicate manifest entry: $file" }
    $path = Join-Path $root $file
    if (!(Test-Path -LiteralPath $path -PathType Leaf)) { throw "Missing: $file" }
    $hash = (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash
    if ($hash -ne $ref[0].SHA256) { throw "Hash mismatch, stop before copying: $file" }
    Write-Host "VERIFIED: $file"
}
$sourceText = Get-Content -LiteralPath (Join-Path $root 'processor.v') -Raw
foreach ($suffix in $suffixes) {
    if (!$sourceText.Contains('"benchmarks/lab7-test/lab7-test.' + $suffix + '.memh"')) { throw "Unexpected memory image path: $suffix" }
}
if ($sourceText -notmatch '\.ADDR_WIDTH\s*\(\s*10\s*\)') { throw 'Expected 10-bit ROM.' }
$support = @('de1soc_hello.v','de1soc_hello_tb.v','de1soc_hello.qpf','de1soc_hello.qsf','de1soc_hello.sdc','verified_hashes.csv')
foreach ($file in $support) {
    if (!(Test-Path -LiteralPath (Join-Path $PSScriptRoot $file) -PathType Leaf)) { throw "Missing support file: $file" }
}
New-Item -ItemType Directory -Path $project | Out-Null
# This generated directory contains local instructor memory images; exclude everything in it.
Set-Content -LiteralPath (Join-Path $project '.gitignore') -Encoding ASCII -Value '*'
$alias = Join-Path $project 'benchmarks\lab7-test'
New-Item -ItemType Directory -Path $alias | Out-Null
foreach ($file in $core) { Copy-Item -LiteralPath (Join-Path $root $file) -Destination $project }
foreach ($file in $support) { Copy-Item -LiteralPath (Join-Path $PSScriptRoot $file) -Destination $project }
foreach ($suffix in $suffixes) {
    $src = Join-Path $root "benchmarks\hello_world\hello_world.$suffix.memh"
    $dest = Join-Path $alias "lab7-test.$suffix.memh"
    Copy-Item -LiteralPath $src -Destination $dest
    if ((Get-FileHash -LiteralPath $src).Hash -ne (Get-FileHash -LiteralPath $dest).Hash) { throw "Copy hash mismatch: $suffix" }
}
foreach ($file in $core) {
    if ((Get-FileHash -LiteralPath (Join-Path $root $file)).Hash -ne (Get-FileHash -LiteralPath (Join-Path $project $file)).Hash) { throw "Copied RTL hash mismatch: $file" }
}
Write-Host "All 14 core source files and 5 original program images verified."
Write-Host "Project: $project"
Push-Location -LiteralPath $project
try {
    $argsCompile = @('-g2012','-Wall','-s','de1soc_hello_tb','-o','board_test.out') + $core + @('de1soc_hello.v','de1soc_hello_tb.v')
    $ErrorActionPreference = 'Continue'
    & $compiler @argsCompile 2>&1 | ForEach-Object { $_.ToString() } | Tee-Object -FilePath 'compile.txt' | Write-Host
    $code = $LASTEXITCODE
    $ErrorActionPreference = 'Stop'
    if ($code -ne 0 -or !(Test-Path -LiteralPath 'board_test.out')) { throw "Board simulation compilation failed: $code" }
    $ErrorActionPreference = 'Continue'
    & $simulator 'board_test.out' 2>&1 | ForEach-Object { $_.ToString() } | Tee-Object -FilePath 'simulation.txt' | Write-Host
    $code = $LASTEXITCODE
    $ErrorActionPreference = 'Stop'
    $log = Get-Content -LiteralPath 'simulation.txt' -Raw
    if ($code -ne 0 -or $log -match '(?im)^\s*(ERROR:|FATAL:|FAIL:)' -or $log -notmatch 'BOARD WRAPPER TEST PASSED: 12 / 12 checks') { throw 'Board wrapper simulation failed. Preserve logs and send the output.' }
} finally { $ErrorActionPreference = 'Stop'; Pop-Location }
Write-Host ''
Write-Host 'DE1-SOC BOARD PROJECT PREPARED; 12 / 12 SIMULATION CHECKS PASSED'
Write-Host "Quartus project: $(Join-Path $project 'de1soc_hello.qpf')"
Write-Host 'No FPGA programming performed. Stop for review before compiling/programming.'
