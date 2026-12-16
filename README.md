# MedHom

Sistema web de gestión médica: pacientes, médicos y especialidades, empleados y usuarios, citas e historias clínicas, con acceso por roles.

Proyecto del Seminario de Proyecto II (ISW-411), 2026.

## Stack

| Capa | Tecnología |
| --- | --- |
| Interfaz | Blazor (.NET 10), HTML5, CSS3, Bootstrap |
| Backend | C# con ASP.NET Core |
| Base de datos | MySQL |
| Control de versiones | Git y GitHub |

## Estructura

```
MedHom/
├── src/
│   ├── MedHom.Web/             Interfaz Blazor (presentación)
│   ├── MedHom.Application/     Casos de uso, servicios y DTOs
│   ├── MedHom.Domain/          Entidades y reglas de negocio
│   └── MedHom.Infrastructure/  Acceso a MySQL y persistencia
├── tests/
│   └── MedHom.Tests/           Pruebas
├── database/                   Scripts SQL y modelo entidad-relación
└── docs/                       Documentación (arquitectura, backlog)
```

## Requisitos

- Visual Studio 2026 Community (o .NET 10 SDK)
- MySQL Server y MySQL Workbench
- Git

## Cómo ejecutar

```bash
git clone <URL-DEL-REPOSITORIO>
cd MedHom
dotnet build
dotnet run --project src/MedHom.Web
```

> La cadena de conexión a MySQL se configura en `src/MedHom.Web/appsettings.Development.json`
> (o con *user secrets*). **Nunca subir contraseñas al repositorio.**

## Equipo

| Integrante | Rol |
| --- | --- |
| _(completar)_ | _(completar)_ |

## Documentación

- [Arquitectura](docs/ARQUITECTURA.md)
- [Guía de contribución](CONTRIBUTING.md)
