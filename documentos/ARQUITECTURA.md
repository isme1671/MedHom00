# Arquitectura de MedHom

## Patrón

Clean Architecture en cuatro capas. **Regla de oro: las dependencias apuntan hacia adentro**, hacia el Dominio.

```
Web  ──►  Application  ──►  Domain
 │                            ▲
 └──►  Infrastructure ────────┘
        (implementa interfaces definidas en Application/Domain)
```

## Responsabilidades

| Proyecto | Contiene | No debe contener |
| --- | --- | --- |
| `MedHom.Domain` | Entidades (Paciente, Medico, Especialidad, Empleado, Usuario, Cita, HistoriaClinica), enums, interfaces de repositorio, reglas de negocio | Referencias a EF Core, Blazor o MySQL |
| `MedHom.Application` | Servicios / casos de uso, DTOs, validaciones, interfaces de servicios | Acceso directo a la base de datos, código de UI |
| `MedHom.Infrastructure` | `DbContext`, configuración de entidades, repositorios, migraciones, conexión MySQL, identidad | Lógica de negocio |
| `MedHom.Web` | Páginas y componentes Blazor, navegación, autenticación/autorización en la UI, inyección de dependencias (`Program.cs`) | Consultas a la base de datos, reglas de negocio |
| `MedHom.Tests` | Pruebas unitarias de Domain y Application | — |

## Módulos funcionales

1. Usuarios y roles (Administrador, Recepción, Médico)
2. Pacientes
3. Médicos y especialidades
4. Empleados
5. Citas
6. Historias clínicas

## Convenciones

- Nombres de clases, métodos y propiedades en PascalCase; campos privados con `_camelCase`.
- Nombres de entidades y de dominio en español (`Paciente`, `Cita`), coherentes con el negocio.
- Un servicio por módulo en Application (`PacienteService`, `CitaService`...).
- Los componentes Blazor no acceden al `DbContext`: siempre pasan por un servicio de Application.
- Validar datos de entrada y manejar errores en la capa de Application.

## Seguridad (decisiones iniciales)

- Autenticación con ASP.NET Core Identity y autorización por roles.
- Contraseñas siempre con hash (nunca en texto plano).
- Cadenas de conexión y secretos fuera del repositorio (user secrets / variables de entorno).
- Las historias clínicas solo son visibles para roles autorizados (Médico, Administrador).

## Pendiente de confirmar con el equipo y el experto

- [ ] Estructura definitiva de carpetas
- [ ] Proveedor de EF Core para MySQL (Pomelo u Oracle) compatible con .NET 10
- [ ] Modelo entidad-relación (Semana 4)
