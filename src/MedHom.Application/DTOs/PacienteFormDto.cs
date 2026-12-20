using System.ComponentModel.DataAnnotations;

namespace MedHom.Application.DTOs;

/// <summary>
/// Datos del formulario de registro de paciente (HU-05).
/// Las validaciones replican las restricciones de la tabla pacientes
/// (longitudes de VARCHAR, campos NOT NULL y formato de cédula).
/// </summary>
public class PacienteFormDto : IValidatableObject
{
    [Required(ErrorMessage = "La cédula es obligatoria.")]
    [RegularExpression(@"^\d{3}-\d{7}-\d$", ErrorMessage = "Formato de cédula: 000-0000000-0")]
    public string? Cedula { get; set; }

    [Required(ErrorMessage = "Los nombres son obligatorios.")]
    [StringLength(80, ErrorMessage = "Máximo 80 caracteres.")]
    public string? Nombres { get; set; }

    [Required(ErrorMessage = "Los apellidos son obligatorios.")]
    [StringLength(80, ErrorMessage = "Máximo 80 caracteres.")]
    public string? Apellidos { get; set; }

    [Required(ErrorMessage = "La fecha de nacimiento es obligatoria.")]
    public DateTime? FechaNacimiento { get; set; }

    public string? Sexo { get; set; }

    [Required(ErrorMessage = "El teléfono es obligatorio.")]
    [RegularExpression(@"^\d{3}-\d{3}-\d{4}$", ErrorMessage = "Formato de teléfono: 809-555-0100")]
    public string? Telefono { get; set; }

    [EmailAddress(ErrorMessage = "Correo no válido.")]
    [StringLength(120, ErrorMessage = "Máximo 120 caracteres.")]
    public string? Correo { get; set; }

    [StringLength(200, ErrorMessage = "Máximo 200 caracteres.")]
    public string? Direccion { get; set; }

    public IEnumerable<ValidationResult> Validate(ValidationContext validationContext)
    {
        if (FechaNacimiento.HasValue && FechaNacimiento.Value.Date > DateTime.Today)
            yield return new ValidationResult("La fecha de nacimiento no puede ser futura.", [nameof(FechaNacimiento)]);
    }
}
