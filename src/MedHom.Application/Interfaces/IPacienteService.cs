using MedHom.Application.DTOs;
using MedHom.Domain.Entities;

namespace MedHom.Application.Interfaces;

/// <summary>Casos de uso del módulo de pacientes: CRUD completo (HU-05, HU-06, HU-07, HU-08).</summary>
public interface IPacienteService
{
    /// <summary>Lista pacientes. Por defecto solo los activos; permite buscar por nombre, apellido o cédula.</summary>
    Task<IReadOnlyList<Paciente>> ListarAsync(string? busqueda = null, bool incluirInactivos = false);

    Task<Paciente?> ObtenerAsync(int id);

    /// <summary>Registra un paciente. Lanza InvalidOperationException si la cédula ya existe.</summary>
    Task<Paciente> CrearAsync(PacienteFormDto datos);

    /// <summary>Actualiza un paciente. Lanza InvalidOperationException si no existe o la cédula ya la usa otro paciente.</summary>
    Task<Paciente> ActualizarAsync(int id, PacienteFormDto datos);

    /// <summary>Desactiva (activo = false) o reactiva un paciente. No se borra el registro para conservar el historial.</summary>
    Task CambiarEstadoAsync(int id, bool activo);
}
