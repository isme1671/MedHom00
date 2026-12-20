using MedHom.Application.Interfaces;
using MedHom.Infrastructure.Persistence;
using MedHom.Infrastructure.Services;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;

namespace MedHom.Infrastructure;

public static class DependencyInjection
{
    /// <summary>Registra el acceso a MySQL y los servicios de la capa de aplicación.</summary>
    public static IServiceCollection AddMedHomInfrastructure(this IServiceCollection servicios, string cadenaConexion)
    {
        servicios.AddDbContextFactory<MedHomDbContext>(opciones => opciones.UseMySQL(cadenaConexion));
        servicios.AddScoped<IPacienteService, PacienteService>();
        return servicios;
    }
}
