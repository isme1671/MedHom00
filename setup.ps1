# setup.ps1 - Crea la estructura inicial de MedHom (Clean Architecture, .NET 10)
# Uso: copiar este archivo a la RAIZ del repositorio clonado y ejecutar:
#   powershell -ExecutionPolicy Bypass -File .\setup.ps1

$ErrorActionPreference = "Stop"
$fw = "net10.0"

Write-Host "SDK detectado: $(dotnet --version)" -ForegroundColor Cyan

# 1. Solución y .gitignore (si no existe)
if (-not (Test-Path "MedHom.sln") -and -not (Test-Path "MedHom.slnx")) {
    dotnet new sln -n MedHom
}
if (-not (Test-Path ".gitignore")) { dotnet new gitignore }

# 2. Proyectos
dotnet new classlib -n MedHom.Domain         -o src/MedHom.Domain         -f $fw
dotnet new classlib -n MedHom.Application    -o src/MedHom.Application    -f $fw
dotnet new classlib -n MedHom.Infrastructure -o src/MedHom.Infrastructure -f $fw
dotnet new blazor   -n MedHom.Web            -o src/MedHom.Web            -f $fw --interactivity Server --all-interactive
dotnet new xunit    -n MedHom.Tests          -o tests/MedHom.Tests        -f $fw

# 3. Limpiar plantillas vacías
Remove-Item src/MedHom.Domain/Class1.cs, src/MedHom.Application/Class1.cs, src/MedHom.Infrastructure/Class1.cs -ErrorAction SilentlyContinue
Remove-Item tests/MedHom.Tests/UnitTest1.cs -ErrorAction SilentlyContinue

# 4. Carpetas base dentro de cada capa
$dirs = @(
  "src/MedHom.Domain/Entities", "src/MedHom.Domain/Enums", "src/MedHom.Domain/Interfaces",
  "src/MedHom.Application/Services", "src/MedHom.Application/DTOs", "src/MedHom.Application/Interfaces",
  "src/MedHom.Infrastructure/Persistence", "src/MedHom.Infrastructure/Repositories",
  "docs", "database"
)
foreach ($d in $dirs) {
    New-Item -ItemType Directory -Force -Path $d | Out-Null
    if ($d -notlike "docs" -and $d -notlike "database") { New-Item -ItemType File -Force -Path "$d/.gitkeep" | Out-Null }
}

# 5. Referencias entre proyectos (la dependencia siempre apunta hacia el Dominio)
dotnet add src/MedHom.Application/MedHom.Application.csproj       reference src/MedHom.Domain/MedHom.Domain.csproj
dotnet add src/MedHom.Infrastructure/MedHom.Infrastructure.csproj reference src/MedHom.Application/MedHom.Application.csproj src/MedHom.Domain/MedHom.Domain.csproj
dotnet add src/MedHom.Web/MedHom.Web.csproj                       reference src/MedHom.Application/MedHom.Application.csproj src/MedHom.Infrastructure/MedHom.Infrastructure.csproj
dotnet add tests/MedHom.Tests/MedHom.Tests.csproj                 reference src/MedHom.Domain/MedHom.Domain.csproj src/MedHom.Application/MedHom.Application.csproj

# 6. Agregar todo a la solución
dotnet sln add (Get-ChildItem -Recurse -Filter *.csproj).FullName

# 7. Verificar
dotnet build
Write-Host "`nEstructura creada. Siguiente paso: git add . ; git commit -m 'chore: estructura inicial de la solucion'" -ForegroundColor Green
