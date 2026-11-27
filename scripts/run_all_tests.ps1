$ErrorActionPreference = "Stop"

# Ubicarse en la raiz del proyecto
Set-Location (Join-Path $PSScriptRoot "..")

# Crear carpeta de resultados
New-Item -ItemType Directory -Force -Path results | Out-Null

# Verificar herramientas
if (-not (Get-Command iverilog -ErrorAction SilentlyContinue)) {
    throw "Icarus Verilog is not installed."
}

if (-not (Get-Command vvp -ErrorAction SilentlyContinue)) {
    throw "VVP is not installed."
}

# Obtener todos los archivos RTL
$rtl_files = @(
    Get-ChildItem -Path rtl -Recurse -Filter *.sv |
    ForEach-Object { $_.FullName }
)

# Obtener todos los testbenches
$testbenches = @(
    Get-ChildItem -Path testbench -Recurse -Filter tb_*.sv |
    Sort-Object FullName
)

if ($rtl_files.Count -eq 0 -or $testbenches.Count -eq 0) {
    throw "RTL files or testbenches not found."
}

$passed = 0
$failed = 0
$failed_tests = @()

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host " RV32I PIPELINE - AUTOMATED TEST SUITE" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

Write-Host "RTL modules: $($rtl_files.Count)"
Write-Host "Testbenches: $($testbenches.Count)"

foreach ($tb in $testbenches) {

    $name = $tb.BaseName
    $output = "results/$name.vvp"

    Write-Host ""
    Write-Host "Running $name..." -ForegroundColor Yellow

    # Compilar testbench
    & iverilog -g2012 -s $name -o $output $rtl_files $tb.FullName

    if ($LASTEXITCODE -ne 0) {

        Write-Host "[FAIL] Compilation: $name" -ForegroundColor Red

        $failed++
        $failed_tests += $name
        continue
    }

    # Ejecutar simulacion
    & vvp $output

    if ($LASTEXITCODE -eq 0) {

        Write-Host "[PASS] $name" -ForegroundColor Green
        $passed++

    } else {

        Write-Host "[FAIL] Simulation: $name" -ForegroundColor Red

        $failed++
        $failed_tests += $name
    }
}

# Resumen final
Write-Host ""
Write-Host "========================================"
Write-Host " FINAL VERIFICATION SUMMARY"
Write-Host "========================================"

Write-Host "RTL modules: $($rtl_files.Count)"
Write-Host "Total testbenches: $($testbenches.Count)"
Write-Host "Passed: $passed" -ForegroundColor Green
Write-Host "Failed: $failed" -ForegroundColor Red

if ($failed -eq 0) {

    Write-Host ""
    Write-Host "ALL TESTBENCHES PASSED" -ForegroundColor Green
    exit 0

} else {

    Write-Host ""
    Write-Host "FAILED TESTBENCHES:" -ForegroundColor Red

    foreach ($name in $failed_tests) {
        Write-Host "- $name"
    }

    exit 1
}