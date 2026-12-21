# aplicar-incremento.ps1 - Conecta MedHom con MySQL (Semana 5: CRUD de pacientes).
# Uso (desde la RAÍZ del repositorio, después de copiar la carpeta src/ y estos scripts):
#   powershell -ExecutionPolicy Bypass -File .\aplicar-incremento.ps1

$ErrorActionPreference = "Stop"

# 1. Eliminar el servicio en memoria del prototipo (ya no se usa)
Remove-Item "src/MedHom.Infrastructure/Services/PacienteServiceEnMemoria.cs" -ErrorAction SilentlyContinue

# 2. Instalar el proveedor oficial de MySQL para EF Core (Oracle, compatible con EF Core 10)
dotnet add src/MedHom.Infrastructure/MedHom.Infrastructure.csproj package MySql.EntityFrameworkCore

# 3. Actualizar el registro de servicios en Program.cs
$programa = "src/MedHom.Web/Program.cs"
$contenido = Get-Content $programa -Raw
$contenido = [regex]::Replace($contenido, "(?m)^.*PacienteServiceEnMemoria.*\r?\n", "")
if ($contenido -notmatch "AddMedHomInfrastructure") {
    $linea = "var builder = WebApplication.CreateBuilder(args);"
    if ($contenido -notmatch [regex]::Escape($linea)) { throw "No se encontró '$linea' en Program.cs. Agrega el registro manualmente." }
    $bloque = $linea + "`r`n" +
        "var cadenaConexion = builder.Configuration.GetConnectionString(`"MedHom`")`r`n" +
        "    ?? throw new InvalidOperationException(`"Falta la cadena de conexión 'MedHom'. Ejecuta configurar-conexion.ps1`");`r`n" +
        "MedHom.Infrastructure.DependencyInjection.AddMedHomInfrastructure(builder.Services, cadenaConexion);"
    $contenido = $contenido.Replace($linea, $bloque)
}
Set-Content $programa $contenido -Encoding UTF8
Write-Host "Program.cs actualizado" -ForegroundColor Green

# 4. Compilar
dotnet build
Write-Host "`nListo. Siguiente: .\configurar-conexion.ps1  y luego  dotnet run --project src/MedHom.Web" -ForegroundColor Green
