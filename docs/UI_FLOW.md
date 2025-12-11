# UI Flow Diagram — Sistema de Gestión de Horarios (Pantallas y Navegación)

Este documento contiene un diagrama de flujo de la navegación entre las pantallas (UI) del sistema. Está pensado para mostrar flujos de interacción típicos (sidebar → vistas → formularios/modales → acciones). No incluye arquitectura backend.

> Visualización: el diagrama está en formato Mermaid. Puedes ver el gráfico directamente en VS Code (extensión Mermaid) o en plataformas que soporten Mermaid (GitHub lo renderiza en .md en repositorios).

---

```mermaid
flowchart TD
  %% Entradas principales
  Login[[Login]] --> Topbar[Topbar]
  Topbar --> Dashboard[Dashboard]
  Topbar --> MiPerfil[Mi Perfil]
  Topbar --> Logout((Logout))

  %% Sidebar navegación
  Dashboard -->|Sidebar| Maestros[Maestros]
  Dashboard --> Plazas[Plazas]
  Dashboard --> Asignaturas[Asignaturas]
  Dashboard --> Carreras[Carreras / Retícula]
  Dashboard --> Periodos[Períodos Académicos]
  Dashboard --> Carga[Carga Académica]
  Dashboard --> Horarios[Horarios]
  Dashboard --> Aulas[Aulas / Espacios]
  Dashboard --> Perfiles[Perfiles]
  Dashboard --> Roles[Perfiles y Roles]
  Dashboard --> Config[Configuraciones]
  Dashboard --> Reportes[Reportes]
  Dashboard --> MiCarga[Mi Carga (Maestro)]

  %% General: listas -> crear/editar -> confirmar
  subgraph CRUD [CRUD Pattern]
    direction TB
    ListView[List view]
    CreateEdit[Create / Edit form (modal/page)]
    Detail[Detail / View]
    Confirm[Confirm (delete/restore)]
    ListView --> CreateEdit
    CreateEdit -->|Save| ListView
    CreateEdit -->|Validation Error| CreateEdit
    ListView --> Detail
    Detail --> CreateEdit
    ListView --> Confirm
  end

  %% Map views to CRUD pattern
  Maestros --> Maestros_List[List: Maestros]
  Maestros_List --> Maestros_Create[Modal: Nuevo / Editar Maestro]
  Maestros_Create --> Maestros_Save{Guardar Maestro}
  Maestros_Save -->|OK| Maestros_List
  Maestros_Save -->|Error| Maestros_Create

  Plazas --> Plazas_List[List: Plazas]
  Plazas_List --> Plazas_Create[Modal: Nueva / Editar Plaza]

  Asignaturas --> Asignaturas_List[List: Asignaturas]
  Carreras --> Carreras_List[List: Carreras / Retícula]
  Periodos --> Periodos_List[List: Periodos Académicos]

  Carga --> Carga_List[List: Asignaciones]
  Carga_List --> Carga_Assign[Asignar materia -> seleccionar maestro/grupo]

  Horarios --> Horarios_View[Vista de Horarios]
  Horarios_View --> Horarios_Create[Crear Horario / Bloque]
  Horarios_Create --> Horarios_Validate{Validar conflictos}
  Horarios_Validate -->|No Conflicto| Horarios_Save[Guardar Horario]
  Horarios_Validate -->|Conflicto| Horarios_Resolve[Resolver conflictos]

  Aulas --> Aulas_List[List: Aulas / Espacios]

  Perfiles --> Perfiles_List[List: Perfiles de Usuario]
  Roles --> Roles_List[List: Roles y Permisos]
  Roles_List --> Roles_Edit[Editor de Permisos (granular)]
  Roles_Edit --> Roles_Save{Guardar Permisos}

  Config --> Config_Settings[Configuraciones del Sistema]
  Config_Settings --> Config_Import[Import / Export DB]

  Reportes --> Reportes_Dashboard[Seleccionar Reporte]
  Reportes_Dashboard --> Reportes_Filter[Filtrar / Parametrizar]
  Reportes_Filter --> Reportes_Generate[Generar / Exportar (PDF, CSV)]

  MiPerfil --> Perfil_View[Ver Perfil]
  Perfil_View --> Perfil_Edit[Editar Perfil / Cambiar Contraseña]
  Perfil_Edit --> Perfil_Save{Guardar Perfil}

  MiCarga --> MiCarga_View[Ver Carga Asignada]

  %% Especiales: modal confirmaciones y toasts
  CreateEdit -.-> Toasts[Notificaciones / Toasts]
  Confirm -.-> Toasts
  Reportes_Generate -.-> Toasts

  %% Mobile note
  subgraph MobileNote[ ]
    direction LR
    MobileText[[Note: Mobile UX may need tuning — responsive tables/forms/navigation]]
  end
  MobileText --- Dashboard

  %% Legend
  classDef nodes fill:#f9f,stroke:#333,stroke-width:1px;
  class Login,Dashboard,MiPerfil nodes;

```

---

Breve explicación:
- Cada pantalla principal accesible desde el `Dashboard` (o sidebar) se representa como un nodo principal (Maestros, Plazas, Asignaturas, etc.).
- La mayoría de pantallas siguen un patrón CRUD: Lista → Crear/Editar (modal o página) → Guardar → Lista/Detalle.
- `Horarios` tiene validación adicional (conflictos), representada con lógica de validación/resolución.
- `Reportes` permite filtrado y exportación (PDF/CSV).
- `Roles / Perfiles` incluye un editor de permisos granular que actualiza el estado de permisos.
- `Mi Perfil` y `Mi Carga` son vistas personales para cada usuario/maestro.
- Se añadieron notas sobre notificaciones (toasts) y la necesidad de optimizar la UX móvil.

Siguientes pasos opcionales (puedo hacerlos ahora):
- Exportar este diagrama a SVG/PNG (requiere render local con mermaid-cli o usar una extensión de VS Code).
- Generar un diagrama más detallado por módulo (por ejemplo, todo el flujo de `Horarios` con sub-pasos).
- Incluir capturas de pantalla o wireframes para cada nodo.

Dime si quieres que:
- Lo exporte a `docs/ui_flow.svg` o `docs/ui_flow.png` (indica si tienes mermaid-cli instalado; si no, puedo generar el archivo como mermaid source y darte instrucciones para renderizar localmente).
- Añada más detalle en algún módulo en particular (p.ej. `Horarios`, `Perfiles y Roles`).

