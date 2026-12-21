# aplicar-tema.ps1 - Aplica el tema rojo, negro y blanco de MedHom.
# Uso (desde la RAÍZ del repositorio, después de copiar src/ y tema/):
#   powershell -ExecutionPolicy Bypass -File .\aplicar-tema.ps1

$ErrorActionPreference = "Stop"
$css = "src/MedHom.Web/wwwroot/app.css"
if (-not (Test-Path $css)) { throw "No se encontró $css. Ejecuta este script desde la raíz del repositorio." }

if (Select-String -Path $css -Pattern "MEDHOM-TEMA" -Quiet) {
    Write-Host "El tema ya estaba aplicado en app.css." -ForegroundColor Yellow
} else {
    Get-Content "tema/tema-medhom.css" -Raw | Add-Content $css -Encoding UTF8
    Write-Host "Estilos agregados a app.css" -ForegroundColor Green
}

dotnet build
Write-Host "`nListo. Ejecuta: dotnet run --project src/MedHom.Web  (y pulsa Ctrl+F5 en el navegador)" -ForegroundColor Green
