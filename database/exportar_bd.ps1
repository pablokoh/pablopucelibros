# Vuelve a exportar la base 'libreria' de esta PC a database\libreria.sql
# (usalo antes de copiar el proyecto si agregaste libros y quieres llevarlos).

# ===== Configuracion =====
$PgHost = 'localhost'
$PgPort = '5432'
$PgUser = 'postgres'
$PgPass = 'Estu#26'
$DbName = 'libreria'
# =========================

Set-Location $PSScriptRoot

$pgdump = $null
$cmd = Get-Command pg_dump -ErrorAction SilentlyContinue
if ($cmd) {
    $pgdump = $cmd.Source
} else {
    $pgdump = Get-ChildItem 'C:\Program Files\PostgreSQL\*\bin\pg_dump.exe' -ErrorAction SilentlyContinue |
        Sort-Object { $n = 0.0; [void][double]::TryParse($_.Directory.Parent.Name, [ref]$n); $n } -Descending |
        Select-Object -First 1 -ExpandProperty FullName
}
if (-not $pgdump) {
    Write-Host 'No se encontro pg_dump.exe (PostgreSQL).' -ForegroundColor Red
    exit 1
}

$env:PGPASSWORD = $PgPass
& $pgdump -h $PgHost -p $PgPort -U $PgUser --no-owner --no-privileges --encoding=UTF8 -f 'libreria.sql' $DbName
if ($LASTEXITCODE -eq 0) {
    Write-Host 'Listo: database\libreria.sql actualizado.' -ForegroundColor Green
} else {
    Write-Host 'Error al exportar la base de datos.' -ForegroundColor Red
    exit 1
}
