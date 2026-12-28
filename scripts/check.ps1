# The same checks CI runs, on this PC.
$ErrorActionPreference = 'Stop'
Set-Location (Join-Path $PSScriptRoot '..')

function Invoke-Step([string]$name, [scriptblock]$command) {
    Write-Host "`n== $name" -ForegroundColor Cyan
    & $command
    if ($LASTEXITCODE -ne 0) {
        Write-Host "`nFailed: $name" -ForegroundColor Red
        exit 1
    }
}

Invoke-Step 'Dependencies' { bun install --frozen-lockfile }
Invoke-Step 'Translations' { bun scripts/check-locales.mjs }
Invoke-Step 'Frontend' { bun run build }
Set-Location src-tauri
Invoke-Step 'Lint' { cargo clippy --bin nectar --locked }
Invoke-Step 'Test' { cargo test --bin nectar --locked }

Write-Host "`nAll checks passed." -ForegroundColor Green
