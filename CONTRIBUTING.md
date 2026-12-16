# Guía de contribución

## Flujo de trabajo

1. `main` siempre debe compilar. **Nadie hace push directo a `main`.**
2. Cada tarea del backlog se trabaja en su propia rama creada desde `main` actualizada:
   ```bash
   git checkout main
   git pull
   git checkout -b feature/pacientes-registro
   ```
3. Haz commits pequeños y frecuentes.
4. Sube la rama y abre un **Pull Request** hacia `main`, enlazando la historia de usuario.
5. Al menos **un compañero** revisa y aprueba antes del merge.
6. Tras el merge, borra la rama y actualiza tu `main` local.

## Nombres de ramas

| Prefijo | Uso | Ejemplo |
| --- | --- | --- |
| `feature/` | Nueva funcionalidad | `feature/citas-agendar` |
| `fix/` | Corrección de errores | `fix/login-validacion` |
| `docs/` | Documentación | `docs/modelo-er` |
| `chore/` | Configuración y mantenimiento | `chore/estructura-inicial` |

## Mensajes de commit

Formato: `tipo: descripción corta en minúsculas`

```
feat: agregar formulario de registro de pacientes
fix: corregir validacion de cedula duplicada
docs: documentar modelo entidad-relacion
chore: configurar conexion a mysql
test: agregar pruebas de CitaService
```

## Antes de abrir un Pull Request

- [ ] La solución compila (`dotnet build`)
- [ ] Las pruebas pasan (`dotnet test`)
- [ ] No hay contraseñas ni cadenas de conexión reales en el código
- [ ] Se respeta la separación de capas (ver `docs/ARQUITECTURA.md`)
- [ ] El PR describe qué hace y a qué historia de usuario corresponde
