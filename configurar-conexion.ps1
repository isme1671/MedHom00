# configurar-conexion.ps1 - Guarda la cadena de conexión a MySQL como "user secret".
# La contraseña queda en tu computadora, FUERA del repositorio (no se sube a GitHub).
#   powershell -ExecutionPolicy Bypass -File .\configurar-conexion.ps1

$ErrorActionPreference = "Stop"
$proyecto = "src/MedHom.Web"

$bd = Read-Host "Nombre de la base de datos (Enter = medhom)"
if ([string]::IsNullOrWhiteSpace($bd)) { $bd = "medhom" }
$usuario = Read-Host "Usuario de MySQL (Enter = root)"
if ([string]::IsNullOrWhiteSpace($usuario)) { $usuario = "root" }
$segura = Read-Host "Contraseña de MySQL" -AsSecureString
$clave = [Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToBSTR($segura))

dotnet user-secrets init --project $proyecto
dotnet user-secrets set "ConnectionStrings:MedHom" "Server=localhost;Port=3306;Database=$bd;User=$usuario;Password=$clave;" --project $proyecto

Write-Host "`nConexión guardada para la base '$bd'. Ahora ejecuta: dotnet run --project src/MedHom.Web" -ForegroundColor Green
