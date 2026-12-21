using MedHom.Domain.Entities;
using Microsoft.EntityFrameworkCore;

namespace MedHom.Infrastructure.Persistence;

/// <summary>
/// Contexto de EF Core. La base de datos ya existe (script database/medhom_schema.sql),
/// por eso aquí solo se mapean las entidades a los nombres reales de tablas y columnas.
/// </summary>
public class MedHomDbContext : DbContext
{
    public MedHomDbContext(DbContextOptions<MedHomDbContext> opciones) : base(opciones) { }

    public DbSet<Paciente> Pacientes => Set<Paciente>();

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        modelBuilder.Entity<Paciente>(e =>
        {
            e.ToTable("pacientes");
            e.HasKey(p => p.Id);

            e.Property(p => p.Id).HasColumnName("id_paciente");
            e.Property(p => p.Cedula).HasColumnName("cedula").HasMaxLength(13).IsRequired();
            e.Property(p => p.Nombres).HasColumnName("nombres").HasMaxLength(80).IsRequired();
            e.Property(p => p.Apellidos).HasColumnName("apellidos").HasMaxLength(80).IsRequired();
            e.Property(p => p.FechaNacimiento).HasColumnName("fecha_nacimiento").HasColumnType("date");
            e.Property(p => p.Sexo).HasColumnName("sexo").HasMaxLength(1);
            e.Property(p => p.Telefono).HasColumnName("telefono").HasMaxLength(20).IsRequired();
            e.Property(p => p.Correo).HasColumnName("correo").HasMaxLength(120);
            e.Property(p => p.Direccion).HasColumnName("direccion").HasMaxLength(200);
            e.Property(p => p.Activo).HasColumnName("activo");
            e.Property(p => p.FechaRegistro).HasColumnName("fecha_registro");

            e.HasIndex(p => p.Cedula).IsUnique();

            // Propiedades calculadas: no existen como columnas.
            e.Ignore(p => p.NombreCompleto);
            e.Ignore(p => p.Edad);
        });
    }
}
