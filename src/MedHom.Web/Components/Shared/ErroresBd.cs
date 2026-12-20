namespace MedHom.Web.Components.Shared;

/// <summary>Mensaje amigable cuando falla el acceso a la base de datos (evita que la app se cierre).</summary>
public static class ErroresBd
{
    public static string Describir(Exception ex) =>
        "No se pudo completar la operación con la base de datos. " +
        "Verifique que MySQL esté en ejecución y que la conexión esté configurada. " +
        $"Detalle técnico: {ex.GetBaseException().Message}";
}
