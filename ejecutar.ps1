# Arranca la aplicacion "libreria" en esta PC.
#   1) Comprueba que haya Java y PostgreSQL.
#   2) Si la base 'libreria' no existe, la crea y carga database\libreria.sql.
#   3) Arranca la aplicacion en http://localhost:8080/libros

# ===== Configuracion (cambiala solo si esta PC usa otros datos) =====
$PgHost = 'localhost'
$PgPort = '5432'
$PgUser = 'postgres'
$PgPass = 'Estu#26'
$DbName = 'libreria'
# =====================================================================

Set-Location $PSScriptRoot

function Write-Fail($msg) {
    Write-Host $msg -ForegroundColor Red
    exit 1
}

# --- Java ---
if (-not (Get-Command java -ErrorAction SilentlyContinue)) {
    Write-Fail 'No se encontro Java. Instala el JDK 21 (por ejemplo Eclipse Temurin 21) y vuelve a ejecutar.'
}

# --- PostgreSQL (psql) ---
$psql = $null
$cmd = Get-Command psql -ErrorAction SilentlyContinue
if ($cmd) {
    $psql = $cmd.Source
} else {
    $psql = Get-ChildItem 'C:\Program Files\PostgreSQL\*\bin\psql.exe' -ErrorAction SilentlyContinue |
        Sort-Object { $n = 0.0; [void][double]::TryParse($_.Directory.Parent.Name, [ref]$n); $n } -Descending |
        Select-Object -First 1 -ExpandProperty FullName
}
if (-not $psql) {
    Write-Fail 'No se encontro PostgreSQL (psql.exe). Instala PostgreSQL y vuelve a ejecutar.'
}
Write-Host "PostgreSQL: $psql"

$env:PGPASSWORD = $PgPass
$env:PGCLIENTENCODING = 'UTF8'
$conn = @('-h', $PgHost, '-p', $PgPort, '-U', $PgUser)

# --- Base de datos ---
$existe = & $psql @conn -d postgres -tAc "SELECT 1 FROM pg_database WHERE datname = '$DbName'"
if ($LASTEXITCODE -ne 0) {
    Write-Fail "No se pudo conectar a PostgreSQL en ${PgHost}:$PgPort con el usuario $PgUser. Revisa que el servicio este iniciado y que la contrasena sea la correcta."
}
if ("$existe".Trim() -eq '1') {
    Write-Host "La base '$DbName' ya existe: no se modifica."
} else {
    Write-Host "Creando la base '$DbName'..."
    & $psql @conn -d postgres -c "CREATE DATABASE $DbName"
    if ($LASTEXITCODE -ne 0) { Write-Fail 'No se pudo crear la base de datos.' }
    Write-Host 'Cargando database\libreria.sql...'
    & $psql @conn -d $DbName -q -f 'database\libreria.sql'
}

# --- Aplicacion ---
$dbArgs = @(
    "--spring.datasource.url=jdbc:postgresql://${PgHost}:$PgPort/$DbName",
    "--spring.datasource.username=$PgUser",
    "--spring.datasource.password=$PgPass"
)
Write-Host 'Arrancando... cuando aparezca "Started LibreriaApplication" abre http://localhost:8080/libros  (Ctrl+C para detener)' -ForegroundColor Green
if (Test-Path 'app\libreria.jar') {
    & java -jar 'app\libreria.jar' @dbArgs
} else {
    & .\mvnw.cmd spring-boot:run "-Dspring-boot.run.arguments=$($dbArgs -join ' ')"
}
