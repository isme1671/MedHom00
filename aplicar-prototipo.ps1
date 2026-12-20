# aplicar-prototipo.ps1 - Aplica el prototipo navegable de la Semana 4 sobre la solución MedHom.
# Uso (desde la RAÍZ del repositorio, después de copiar las carpetas src/, database/ y docs/):
#   powershell -ExecutionPolicy Bypass -File .\aplicar-prototipo.ps1

$ErrorActionPreference = "Stop"

# 1. Eliminar páginas de ejemplo de la plantilla que ya no se usan
Remove-Item "src/MedHom.Web/Components/Pages/Counter.razor" -ErrorAction SilentlyContinue
Remove-Item "src/MedHom.Web/Components/Pages/Weather.razor" -ErrorAction SilentlyContinue

# 2. Registrar el servicio en Program.cs (solo si aún no está registrado)
$programa = "src/MedHom.Web/Program.cs"
$contenido = Get-Content $programa -Raw
if ($contenido -notmatch "IPacienteService") {
    $linea = "var builder = WebApplication.CreateBuilder(args);"
    $registro = $linea + "`r`nbuilder.Services.AddSingleton<MedHom.Application.Interfaces.IPacienteService, MedHom.Infrastructure.Services.PacienteServiceEnMemoria>();"
    if ($contenido -notmatch [regex]::Escape($linea)) { throw "No se encontró '$linea' en Program.cs. Agrega el registro manualmente." }
    $contenido = $contenido.Replace($linea, $registro)
    Set-Content $programa $contenido -Encoding UTF8
    Write-Host "Servicio registrado en Program.cs" -ForegroundColor Green
}

# 3. Compilar
dotnet build
Write-Host "`nListo. Ejecuta: dotnet run --project src/MedHom.Web" -ForegroundColor Green
