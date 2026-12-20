using MedHom.Application.DTOs;
using MedHom.Application.Interfaces;
using MedHom.Domain.Entities;
using MedHom.Infrastructure.Persistence;
using Microsoft.EntityFrameworkCore;

namespace MedHom.Infrastructure.Services;

/// <summary>Implementación real del módulo de pacientes sobre MySQL (EF Core).</summary>
public class PacienteService : IPacienteService
{
    private readonly IDbContextFactory<MedHomDbContext> _fabrica;

    // Blazor Server mantiene la conexión del usuario abierta mucho tiempo, por eso se crea
    // un DbContext nuevo y corto para cada operación en lugar de compartir uno.
    public PacienteService(IDbContextFactory<MedHomDbContext> fabrica) => _fabrica = fabrica;

    public async Task<IReadOnlyList<Paciente>> ListarAsync(string? busqueda = null, bool incluirInactivos = false)
    {
        await using var db = await _fabrica.CreateDbContextAsync();

        IQueryable<Paciente> consulta = db.Pacientes.AsNoTracking();

        if (!incluirInactivos)
            consulta = consulta.Where(p => p.Activo);

        if (!string.IsNullOrWhiteSpace(busqueda))
        {
            var texto = busqueda.Trim();
            consulta = consulta.Where(p =>
                p.Nombres.Contains(texto) ||
                p.Apellidos.Contains(texto) ||
                p.Cedula.Contains(texto));
        }

        return await consulta.OrderBy(p => p.Apellidos).ThenBy(p => p.Nombres).ToListAsync();
    }

    public async Task<Paciente?> ObtenerAsync(int id)
    {
        await using var db = await _fabrica.CreateDbContextAsync();
        return await db.Pacientes.AsNoTracking().FirstOrDefaultAsync(p => p.Id == id);
    }

    public async Task<Paciente> CrearAsync(PacienteFormDto datos)
    {
        await using var db = await _fabrica.CreateDbContextAsync();

        var cedula = datos.Cedula!;
        if (await db.Pacientes.AnyAsync(p => p.Cedula == cedula))
            throw new InvalidOperationException("Ya existe un paciente registrado con esa cédula.");

        var paciente = new Paciente { FechaRegistro = DateTime.Now, Activo = true };
        Copiar(datos, paciente);

        db.Pacientes.Add(paciente);
        await GuardarAsync(db);
        return paciente;
    }

    public async Task<Paciente> ActualizarAsync(int id, PacienteFormDto datos)
    {
        await using var db = await _fabrica.CreateDbContextAsync();

        var paciente = await db.Pacientes.FirstOrDefaultAsync(p => p.Id == id)
            ?? throw new InvalidOperationException("El paciente que intenta editar ya no existe.");

        var cedula = datos.Cedula!;
        if (await db.Pacientes.AnyAsync(p => p.Cedula == cedula && p.Id != id))
            throw new InvalidOperationException("Otro paciente ya tiene registrada esa cédula.");

        Copiar(datos, paciente);
        await GuardarAsync(db);
        return paciente;
    }

    public async Task CambiarEstadoAsync(int id, bool activo)
    {
        await using var db = await _fabrica.CreateDbContextAsync();

        var paciente = await db.Pacientes.FirstOrDefaultAsync(p => p.Id == id)
            ?? throw new InvalidOperationException("El paciente ya no existe.");

        paciente.Activo = activo;
        await GuardarAsync(db);
    }

    private static void Copiar(PacienteFormDto origen, Paciente destino)
    {
        destino.Cedula = origen.Cedula!.Trim();
        destino.Nombres = origen.Nombres!.Trim();
        destino.Apellidos = origen.Apellidos!.Trim();
        destino.FechaNacimiento = origen.FechaNacimiento!.Value.Date;
        destino.Sexo = string.IsNullOrWhiteSpace(origen.Sexo) ? null : origen.Sexo;
        destino.Telefono = origen.Telefono!.Trim();
        destino.Correo = string.IsNullOrWhiteSpace(origen.Correo) ? null : origen.Correo.Trim();
        destino.Direccion = string.IsNullOrWhiteSpace(origen.Direccion) ? null : origen.Direccion.Trim();
    }

    private static async Task GuardarAsync(MedHomDbContext db)
    {
        try
        {
            await db.SaveChangesAsync();
        }
        catch (DbUpdateException ex)
        {
            // Normalmente es una restricción UNIQUE violada por una condición de carrera.
            throw new InvalidOperationException(
                "No se pudo guardar el paciente. Verifique que la cédula no esté registrada y que los datos sean válidos.", ex);
        }
    }
}
