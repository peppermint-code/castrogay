# 📖 Manual de Usuario

## Tabla de Contenidos
- [Introducción](#introducción)
- [Primeros Pasos](#primeros-pasos)
- [Roles y Permisos](#roles-y-permisos)
- [Guía por Módulo](#guía-por-módulo)
- [Operaciones Comunes](#operaciones-comunes)
- [Preguntas Frecuentes](#preguntas-frecuentes)

---

## Introducción

Bienvenido al Sistema de Gestión de Horarios de la Facultad de Informática Mazatlán - UAS. Este manual te guiará en el uso de todas las funcionalidades del sistema.

### ¿Qué puedes hacer?

Dependiendo de tu rol, podrás:
- 📅 Gestionar horarios académicos
- 👨‍🏫 Administrar maestros y plazas
- 📚 Configurar carreras y asignaturas
- 📊 Consultar reportes y estadísticas
- ⚙️ Configurar el sistema

---

## Primeros Pasos

### 1. Acceder al Sistema

1. Abrir navegador web (Chrome, Firefox, Edge, Safari)
2. Ir a la URL del sistema (ejemplo: `http://localhost/sistemauas2`)
3. Verás la pantalla de inicio de sesión

### 2. Iniciar Sesión

**Pantalla de Login:**

```
┌────────────────────────────────┐
│   🎓 Sistema de Horarios UAS   │
├────────────────────────────────┤
│                                │
│  📧 Correo electrónico:        │
│  ┌──────────────────────────┐ │
│  │                          │ │
│  └──────────────────────────┘ │
│                                │
│  🔒 Contraseña:                │
│  ┌──────────────────────────┐ │
│  │ ••••••••                 │ │
│  └──────────────────────────┘ │
│                                │
│       [Iniciar Sesión]         │
│                                │
└────────────────────────────────┘
```

**Credenciales por defecto (primera vez):**
- Email: `admin@admin.com`
- Contraseña: `123456`

⚠️ **IMPORTANTE**: Se recomienda cambiar la contraseña después del primer login

### 3. Interfaz Principal

Una vez dentro, verás:

```
┌─────────────────────────────────────────────────────┐
│  [☰] Sistema de Horarios | 🌙 | 👤 Admin | [Salir]  │
├──────┬──────────────────────────────────────────────┤
│      │                                              │
│ 🏠 I │    📊 DASHBOARD                             │
│ 👨‍🏫 M │                                              │
│ 🎯 P │    [Estadísticas y accesos rápidos]         │
│ 📚 R │                                              │
│ 📅 P │                                              │
│ 📖 C │                                              │
│ 🏢 A │                                              │
│ 📅 H │                                              │
│ 📊 R │                                              │
│ 👥 P │                                              │
│ 👤 M │                                              │
│ ⚙️ C │                                              │
│      │                                              │
└──────┴──────────────────────────────────────────────┘
```

**Componentes**:
- **Barra superior**: Logo, controles de tema, perfil y logout
- **Sidebar izquierdo**: Menú de navegación (varía según tu rol)
- **Área principal**: Contenido del módulo activo

### 4. Navegación

**Cambiar de módulo:**
- Hacer clic en cualquier opción del sidebar
- La página NO se recarga, cambia instantáneamente

**Cambiar tema (claro/oscuro):**
- Hacer clic en el ícono 🌙 (luna) o ☀️ (sol) en la barra superior
- El tema se guarda automáticamente

---

## Roles y Permisos

El sistema tiene 4 niveles de acceso:

### 👑 Administrador
**Acceso total** al sistema.

**Puede:**
- ✅ Todo lo que pueden hacer los demás roles
- ✅ Gestionar usuarios y permisos
- ✅ Configurar el sistema
- ✅ Gestionar plazas docentes

**No puede:** (ninguna restricción)

### 💼 Jefe Académico
**Gestión académica** completa.

**Puede:**
- ✅ Gestionar maestros
- ✅ Administrar carreras y asignaturas
- ✅ Crear y modificar períodos académicos
- ✅ Asignar carga académica
- ✅ Gestionar horarios
- ✅ Ver reportes

**No puede:**
- ❌ Gestionar plazas docentes
- ❌ Modificar configuración del sistema
- ❌ Crear usuarios o cambiar permisos

### 👁️ Supervisor
**Solo lectura** (auditoría).

**Puede:**
- ✅ Ver maestros y su información
- ✅ Consultar períodos académicos
- ✅ Ver carga académica
- ✅ Consultar horarios
- ✅ Generar reportes

**No puede:**
- ❌ Crear, editar o eliminar ningún recurso
- ❌ Modificar datos

### 👨‍🏫 Maestro
**Vista personal**.

**Puede:**
- ✅ Ver su carga académica
- ✅ Consultar sus horarios
- ✅ Editar su perfil personal
- ✅ Ver reportes propios

**No puede:**
- ❌ Ver información de otros maestros
- ❌ Modificar datos académicos
- ❌ Acceder a gestión administrativa

### 🔓 Permisos Personalizados

Los administradores pueden asignar permisos específicos a cualquier usuario:

**Ejemplo**: Un maestro puede recibir permiso para:
- Ver todos los maestros
- Crear períodos académicos
- Editar carga académica

Estos permisos se gestionan en el módulo **Perfiles**.

---

## Guía por Módulo

### 🏠 Dashboard (Inicio)

**Propósito**: Vista general del sistema

**Vista Administrador/Jefe Académico:**
- Estadísticas generales (maestros, carreras, períodos)
- Accesos rápidos a módulos frecuentes
- Alertas y notificaciones

**Vista Maestro:**
- **Mi Carga Académica**: Materias asignadas
- Horarios personales
- Estadísticas propias (horas semanales, grupos)

### 👨‍🏫 Maestros

**Propósito**: Gestionar el personal docente

**Operaciones:**

#### ➕ Agregar Maestro

1. Clic en botón **"+ Nuevo Maestro"**
2. Llenar formulario:
   - **Nombre completo** (obligatorio)
   - **Email** (obligatorio, debe ser único)
   - **Teléfono** (opcional)
   - **Plaza** (seleccionar de lista)
   - **Estado** (Activo/Inactivo)
   - **Carrera principal** (opcional)
3. Clic en **"Guardar"**

**Validaciones:**
- Email único (no puede repetirse)
- Formato de email válido
- Nombre no vacío

#### ✏️ Editar Maestro

1. En la tabla, clic en **ícono de lápiz** ✏️ en la fila del maestro
2. Modificar campos deseados
3. Clic en **"Guardar"**

#### 🗑️ Eliminar Maestro

1. Clic en **ícono de basura** 🗑️
2. Confirmar eliminación
3. **⚠️ CUIDADO**: Se eliminarán todas sus asignaciones de carga académica

#### 🔍 Filtros

**Filtrar por plaza:**
- Seleccionar plaza del dropdown
- La tabla se actualiza automáticamente

**Filtrar por estado:**
- Activo / Inactivo / Todos

**Filtrar por carrera:**
- Seleccionar carrera del dropdown

**Búsqueda:**
- Escribir en campo de búsqueda
- Busca en: nombre, email, plaza

#### 📊 Vista de Horas

Cada maestro muestra:
- **Horas Base**: Según su tipo de plaza
- **Horas Asignadas**: Suma de horas en carga académica
- **Horas Extras**: Si excede las horas base
- **Indicador visual**: 
  - 🟢 Verde: Dentro de horas base
  - 🟡 Amarillo: Cerca del límite
  - 🔴 Rojo: Sobrecarga

### 🎯 Plazas

**Propósito**: Gestionar tipos de contratación docente

**Tipos de plaza comunes:**
- **TC** (Tiempo Completo): 40 horas semanales
- **MT** (Medio Tiempo): 20 horas semanales
- **PA** (Por Asignatura): Variable según materias

**Operaciones:**

#### ➕ Crear Plaza

1. Clic en **"+ Nueva Plaza"**
2. Llenar:
   - **Nombre** (ej: "Tiempo Completo")
   - **Código** (ej: "TC")
   - **Horas semanales** (ej: 40)
   - **Descripción** (opcional)
3. Guardar

#### ✏️ Editar Plaza

1. Clic en ícono ✏️
2. Modificar campos
3. **⚠️ NOTA**: Cambiar horas afecta a maestros con esa plaza

#### 📊 Vista Visual

El módulo muestra:
- **Gráfica de distribución**: Cuántos maestros por plaza
- **Estadísticas**: Total de plazas, maestros por plaza
- **Lista ordenada**: Por número de maestros

### 📚 Retícula Académica

**Propósito**: Gestionar carreras y planes de estudio

**Estructura jerárquica:**
```
Carrera
└── Asignaturas (por semestre)
    ├── Semestre 1
    ├── Semestre 2
    └── ...
```

#### 🎓 Gestión de Carreras

**Crear Carrera:**
1. Clic en **"+ Nueva Carrera"**
2. Llenar:
   - **Nombre** (ej: "Ingeniería en Software")
   - **Código** (ej: "ISW", debe ser único)
   - **Plan de estudios** (ej: "2020")
   - **Duración** (semestres, ej: 8)
   - **Modalidad** (Escolarizado/Mixto/Virtual)
3. Guardar

**Editar Carrera:**
1. En la tarjeta de la carrera, clic en ✏️
2. Modificar datos
3. Guardar

**Eliminar Carrera:**
1. Clic en 🗑️ en tarjeta de carrera
2. Confirmar
3. **⚠️ CUIDADO**: Se eliminarán todas sus asignaturas

#### 📖 Gestión de Asignaturas

**Ver asignaturas de una carrera:**
1. Clic en tarjeta de la carrera
2. Se despliega lista de asignaturas por semestre

**Agregar Asignatura:**
1. Dentro de una carrera, clic en **"+ Nueva Asignatura"**
2. Llenar:
   - **Nombre** (ej: "Programación I")
   - **Código** (ej: "PROG-101")
   - **Semestre** (1-12)
   - **Créditos** (ej: 6)
   - **Horas semanales** (ej: 4)
   - **Tipo** (Obligatoria/Optativa)
   - **Modalidad** (Presencial/Virtual/Mixta)
3. Guardar

**Editar/Eliminar Asignatura:**
- Similar a editar/eliminar carreras
- Los botones aparecen en cada asignatura

#### 🎨 Vista Visual

**Vista de Carreras:**
- Tarjetas con información resumida
- Código, plan, modalidad visible
- Clic para ver asignaturas

**Vista de Asignaturas:**
- Organizadas por semestre
- Código, créditos, horas visibles
- Etiquetas de tipo y modalidad

### 📅 Períodos Académicos

**Propósito**: Gestionar ciclos escolares

**Conceptos:**
- **Código**: Identificador único (ej: "2025-1", "2024-2")
- **Período Activo**: Solo puede haber uno activo a la vez
- **Estado**: Activo/Inactivo

**Operaciones:**

#### ➕ Crear Período

1. Clic en **"+ Nuevo Período"**
2. Llenar:
   - **Nombre** (ej: "Enero-Junio 2025")
   - **Código** (ej: "2025-1", **debe ser único**)
   - **Fecha inicio** (ej: 2025-01-15)
   - **Fecha fin** (ej: 2025-06-15)
   - **Estado** (Activo/Inactivo)
3. Guardar

**⚠️ Validaciones:**
- Código único (no puede repetirse)
- Fecha fin > Fecha inicio
- Solo un período puede estar activo

**Si aparece error "Duplicate entry":**
- El código ya existe en el sistema
- Recargar la página (F5) para ver períodos actuales
- Usar un código diferente

#### 🔄 Activar/Desactivar Período

**Método 1: Al editar**
1. Editar período
2. Cambiar estado a "Activo"
3. Guardar
4. El sistema desactiva automáticamente los demás

**Método 2: Botón rápido**
1. Clic en botón de interruptor ⚡ junto al período
2. Se activa/desactiva directamente

**Período Activo:**
- Solo uno puede estar activo
- Es el período usado por defecto en carga académica
- Indicado con etiqueta verde "Activo"

#### ✏️ Editar Período

1. Clic en ícono ✏️
2. **NOTA**: El código NO se puede cambiar (está bloqueado)
3. Modificar otros campos
4. Guardar

### 📖 Carga Académica

**Propósito**: Asignar materias a maestros por período

**Conceptos:**
- **Asignación**: Relación Maestro-Materia-Grupo-Período
- **Horas**: Se suman al total del maestro
- **Grupo**: Identifica sección (ej: "A", "B", "1")

**Operaciones:**

#### ➕ Asignar Carga

1. Clic en **"+ Nueva Asignación"**
2. Seleccionar:
   - **Período académico** (por defecto el activo)
   - **Carrera** (filtra las asignaturas)
   - **Asignatura** (de la carrera seleccionada)
   - **Maestro** (lista de maestros activos)
   - **Grupo** (identificador de sección)
3. Las **horas semanales** se toman de la asignatura automáticamente
4. Guardar

**💡 Consejos:**
- Verificar horas del maestro antes de asignar
- El sistema alerta si el maestro excede sus horas base
- Asignar grupos diferentes para misma materia (ej: Grupo A, Grupo B)

#### 📊 Vistas de Carga

**Vista por Maestro:**
1. Seleccionar "Agrupar por: Maestro"
2. Muestra cada maestro con:
   - Lista de materias asignadas
   - Total de horas
   - Indicador de sobrecarga

**Vista por Materia:**
1. Seleccionar "Agrupar por: Materia"
2. Muestra cada materia con:
   - Maestros que la imparten
   - Grupos
   - Horas por grupo

**Vista General (Tabla):**
- Listado completo de asignaciones
- Filtros por período, carrera, maestro
- Búsqueda rápida

#### ✏️ Editar Asignación

1. Clic en ícono ✏️ en la asignación
2. Modificar grupo o período (no se puede cambiar materia/maestro)
3. Para cambiar materia/maestro: eliminar y crear nueva asignación

#### 🗑️ Eliminar Asignación

1. Clic en ícono 🗑️
2. Confirmar eliminación
3. Las horas se restan automáticamente del maestro

#### ⚠️ Alertas de Sobrecarga

Cuando un maestro excede sus horas:
- ⚠️ Ícono de advertencia en la asignación
- Mensaje: "El maestro excede su carga de X horas"
- Contador de horas extras: **+Y horas**

### 🏢 Aulas y Grupos

**Propósito**: Gestionar infraestructura física

#### 🏛️ Aulas

**Crear Aula:**
1. Clic en **"+ Nueva Aula"**
2. Llenar:
   - **Nombre/Número** (ej: "A-101", "Laboratorio 3")
   - **Edificio** (ej: "Edificio A")
   - **Capacidad** (número de alumnos)
   - **Tipo** (Aula/Laboratorio/Auditorio/Taller)
   - **Equipamiento** (descripción opcional)
3. Guardar

**Tipos comunes:**
- **Aula**: Salón tradicional
- **Laboratorio**: Computadoras/equipos
- **Auditorio**: Eventos grandes
- **Taller**: Prácticas especializadas

#### 👥 Grupos

**Crear Grupo:**
1. Clic en **"+ Nuevo Grupo"**
2. Llenar:
   - **Identificador** (ej: "A", "B", "1", "2")
   - **Carrera**
   - **Semestre**
   - **Turno** (Matutino/Vespertino/Mixto)
   - **Número de alumnos**
3. Guardar

**Uso:**
- Se usan al asignar carga académica
- Se asignan a horarios específicos

### 📅 Horarios

**Propósito**: Crear calendario semanal de clases

**Vista de Calendario:**
```
        Lun    Mar    Mié    Jue    Vie    Sáb
07:00   [   Matemáticas I - Grupo A - A-101   ]
08:00   
09:00   [   Programación I - Grupo B - Lab-1  ]
10:00   
...
```

**Operaciones:**

#### ➕ Crear Bloque de Horario

**Método 1: Formulario**
1. Clic en **"+ Nuevo Horario"**
2. Seleccionar:
   - **Período académico**
   - **Día** (Lunes a Sábado)
   - **Hora inicio** (ej: 07:00)
   - **Hora fin** (ej: 09:00)
   - **Materia** (del período actual)
   - **Maestro** (el asignado a esa materia)
   - **Aula**
   - **Grupo**
3. Guardar

**Método 2: Arrastrar y Soltar (si está disponible)**
1. Seleccionar una asignación de carga
2. Arrastrar al calendario
3. Soltar en día/hora deseados
4. Confirmar

#### ✏️ Editar Horario

1. Clic en bloque de horario en calendario
2. Modificar hora, aula o grupo
3. Guardar

#### 🗑️ Eliminar Horario

1. Clic en bloque de horario
2. Botón **"Eliminar"**
3. Confirmar

#### ⚠️ Validación de Conflictos

El sistema valida automáticamente:

**Conflicto de Maestro:**
- ❌ Un maestro no puede estar en dos lugares a la vez
- Error: "El maestro Juan ya tiene clase de 07:00 a 09:00 el lunes"

**Conflicto de Aula:**
- ❌ Un aula no puede tener dos clases simultáneas
- Error: "El aula A-101 ya está ocupada de 07:00 a 09:00 el lunes"

**Conflicto de Grupo:**
- ❌ Un grupo no puede tener dos clases simultáneas
- Error: "El grupo A ya tiene clase de 07:00 a 09:00 el lunes"

#### 🔍 Filtros de Vista

**Ver por Maestro:**
1. Seleccionar maestro en dropdown
2. Muestra solo horarios de ese maestro

**Ver por Aula:**
1. Seleccionar aula
2. Muestra ocupación del aula

**Ver por Grupo:**
1. Seleccionar grupo
2. Muestra horario completo del grupo

**Ver por Carrera:**
1. Seleccionar carrera
2. Muestra todos los grupos de la carrera

#### 📄 Exportar Horario

1. Configurar vista deseada (maestro/aula/grupo)
2. Clic en **"Exportar PDF"** o **"Imprimir"**
3. Se genera documento formateado

### 📊 Reportes

**Propósito**: Generar estadísticas e informes

**Tipos de Reporte:**

#### 1. Reporte por Maestro

**Información incluida:**
- Datos personales del maestro
- Plaza y horas base
- Lista de materias asignadas
- Total de horas asignadas
- Horario completo
- Horas extras (si aplica)

**Generar:**
1. Seleccionar tipo: "Maestro"
2. Elegir período académico
3. Seleccionar maestro(s)
4. Clic en **"Generar Reporte"**
5. Opción: Ver en pantalla / Exportar PDF

#### 2. Reporte por Carrera

**Información incluida:**
- Datos de la carrera
- Lista de asignaturas
- Maestros por asignatura
- Distribución de grupos
- Total de horas por semestre
- Estadísticas generales

**Generar:**
1. Tipo: "Carrera"
2. Elegir período
3. Seleccionar carrera(s)
4. Generar

#### 3. Reporte de Carga Horaria

**Información incluida:**
- Todos los maestros
- Comparación horas base vs asignadas
- Maestros con sobrecarga
- Maestros subcargados
- Distribución por plaza
- Gráficas comparativas

**Generar:**
1. Tipo: "Carga Horaria"
2. Elegir período
3. Opción: Filtrar por plaza/carrera
4. Generar

#### 4. Reporte de Aulas

**Información incluida:**
- Ocupación por aula
- Horas libres/ocupadas
- Distribución por edificio
- Porcentaje de uso

**Generar:**
1. Tipo: "Aulas"
2. Elegir período
3. Seleccionar edificio (opcional)
4. Generar

### 👥 Perfiles

**Propósito**: Gestionar usuarios y permisos del sistema

**Diferencia con Maestros:**
- **Maestros**: Personal docente (datos académicos)
- **Perfiles**: Usuarios del sistema (acceso y permisos)

**¿Quién aparece en Perfiles?**
- Administradores
- Jefes académicos
- Supervisores
- Maestros con roles/permisos adicionales

**Operaciones:**

#### ➕ Crear Usuario

1. Clic en **"+ Nuevo Usuario"**
2. Llenar:
   - **Nombre completo**
   - **Email** (será el usuario de acceso)
   - **Contraseña** (mínimo 8 caracteres)
   - **Rol principal** (Admin/Jefe/Supervisor/Maestro)
   - **Vincular a maestro** (si aplica)
3. Guardar

**💡 Nota**: Si el usuario es maestro, vincúlalo a su registro de maestro existente

#### 🔓 Asignar Permisos Personalizados

1. Editar usuario
2. Sección **"Permisos Personalizados"**
3. Seleccionar módulos:
   - **Maestros**: [Ver] [Crear] [Editar] [Eliminar]
   - **Plazas**: [Ver] [Crear] [Editar] [Eliminar]
   - **Horarios**: [Ver] [Crear] [Editar] [Eliminar]
   - Etc.
4. Marcar las acciones permitidas
5. Guardar

**Ejemplo:**
```
Un supervisor normalmente solo puede VER.
Le damos permiso adicional para:
✅ Maestros: Crear, Editar
✅ Horarios: Editar

Ahora puede crear/editar maestros y editar horarios,
además de seguir viendo todo lo demás.
```

#### 👔 Roles Adicionales

1. Editar usuario
2. Sección **"Roles Adicionales"**
3. Agregar roles extra:
   - Un maestro puede ser también supervisor
   - Un supervisor puede tener acceso de jefe académico
4. Guardar

**Uso:**
- Combina permisos de múltiples roles
- Útil para personal con responsabilidades múltiples

#### 🔍 Filtros

**Filtrar por Rol:**
- Administrador
- Jefe Académico
- Supervisor  
- Maestro (con permisos extras)

**Filtrar por Estado:**
- Activo
- Inactivo

#### 🏷️ Indicadores Visuales

**Tarjetas de Usuario muestran:**
- **Rol principal**: Etiqueta con color
- **Roles adicionales**: Etiquetas secundarias (si tiene)
- **"+ Permisos Extra"**: Badge si tiene permisos personalizados
- **Número de permisos**: Cuenta de módulos con permisos extras

### 👤 Mi Perfil

**Propósito**: Gestionar tu cuenta personal

**Secciones:**

#### 📋 Información Personal

**Editar datos:**
1. En Mi Perfil, sección "Información Personal"
2. Modificar:
   - Nombre completo
   - Email
   - Teléfono
3. Clic en **"Guardar Cambios"**

**⚠️ Nota sobre Email:**
- Si cambias tu email, será tu nuevo usuario de login
- Debe ser único en el sistema

#### 🔒 Cambiar Contraseña

1. Sección "Seguridad"
2. Clic en **"Cambiar Contraseña"**
3. Llenar:
   - **Contraseña actual** (para verificar)
   - **Nueva contraseña** (mínimo 8 caracteres)
   - **Confirmar nueva contraseña**
4. Guardar

**Requisitos de contraseña:**
- Mínimo 8 caracteres
- Se recomienda incluir:
  - Letras mayúsculas y minúsculas
  - Números
  - Caracteres especiales

#### 🎨 Preferencias

**Tema:**
- Claro / Oscuro
- También se puede cambiar desde barra superior

**Idioma:**
- Español (actualmente el único disponible)

#### 📊 Mi Información Académica (Solo Maestros)

**Si eres maestro, verás:**
- Tu plaza asignada
- Horas base
- Horas asignadas actuales
- Horas extras (si aplica)
- Tu disponibilidad horaria

### ⚙️ Configuración

**Propósito**: Ajustes globales del sistema (solo Admin)

**Secciones:**

#### 🏫 Datos Institucionales

- Nombre de la institución
- Facultad
- Logo institucional
- Dirección
- Contacto

#### 📅 Configuración de Horarios

**Horarios de clase:**
- Hora de inicio (ej: 07:00)
- Hora de fin (ej: 21:00)
- Duración de bloque (ej: 1 hora, 2 horas)
- Días laborales (Lunes a Sábado)

**Recesos:**
- Hora de receso 1 (ej: 10:00-10:15)
- Hora de receso 2 (ej: 15:00-15:15)

#### 🎨 Personalización

- Colores del tema
- Logo de la institución
- Favicon del sitio

#### 🔒 Seguridad

- Tiempo de sesión (minutos antes de logout automático)
- Política de contraseñas (longitud mínima)
- Registro de auditoría (activar/desactivar)

#### 📊 Parámetros Académicos

- Semanas por período (ej: 18 semanas)
- Créditos por hora
- Límite de alumnos por grupo

---

## Operaciones Comunes

### Buscar Información

**Búsqueda general:**
1. Usar campo de búsqueda en cada módulo
2. Escribe término (nombre, código, etc.)
3. Resultados se filtran en tiempo real

**Búsqueda avanzada:**
1. Usar combinación de filtros
2. Ejemplo en Maestros:
   - Filtrar por plaza: "Tiempo Completo"
   - Filtrar por carrera: "Ingeniería en Software"
   - Buscar: "García"
   - Resultado: Maestros TC de ISW apellidados García

### Exportar Datos

**Disponible en:**
- Reportes → PDF
- Horarios → PDF
- Tablas → CSV (algunos módulos)

**Cómo exportar:**
1. Configurar vista/filtros deseados
2. Clic en botón **"Exportar"** o **"PDF"**
3. El navegador descarga el archivo

### Importar Datos (Administradores)

**Disponible para:**
- Maestros (CSV)
- Asignaturas (CSV)

**Formato CSV requerido:**
```csv
nombre,email,telefono,plaza
"Juan Pérez","juan@uas.edu.mx","6691234567","TC"
"María López","maria@uas.edu.mx","6697654321","MT"
```

**Importar:**
1. Preparar archivo CSV con formato correcto
2. En módulo correspondiente, clic en **"Importar"**
3. Seleccionar archivo
4. Revisar vista previa
5. Confirmar importación

### Deshacer Cambios

**❌ No hay función de "Deshacer" automática**

**Soluciones:**
- **Editar**: Volver a editar y restaurar valor anterior
- **Eliminar**: Si tienes backup, restaurar desde BD
- **Prevención**: Revisar bien antes de guardar cambios críticos

### Recuperar Información Eliminada

**⚠️ Las eliminaciones son permanentes**

**Recomendaciones:**
- Hacer backups regulares de la base de datos
- Confirmar dos veces antes de eliminar
- Considerar "desactivar" en lugar de "eliminar" cuando sea posible

---

## Preguntas Frecuentes

### General

**P: ¿Cómo recupero mi contraseña?**  
R: Contacta al administrador del sistema para que restablezca tu contraseña.

**P: ¿Puedo acceder desde mi celular?**  
R: Sí, el sistema es responsivo y funciona en dispositivos móviles, aunque la experiencia es mejor en desktop/laptop.

**P: ¿Se guardan automáticamente los cambios?**  
R: No, debes hacer clic en "Guardar" para confirmar cambios.

**P: ¿Por qué veo menos opciones en el menú que otros usuarios?**  
R: Depende de tu rol. Cada rol tiene acceso a módulos específicos.

### Maestros

**P: Como maestro, ¿puedo ver la carga de otros maestros?**  
R: No, solo ves tu propia carga académica, a menos que tengas permisos adicionales.

**P: ¿Cómo sé si estoy sobrecargado de horas?**  
R: En tu dashboard y "Mi Carga" verás un indicador rojo y el número de horas extras.

**P: ¿Puedo modificar mi carga académica?**  
R: No, solo el jefe académico o administrador puede modificar asignaciones.

### Horarios

**P: No puedo crear un horario, dice "conflicto". ¿Qué hago?**  
R: Verifica:
- Que el maestro no tenga otra clase a esa hora
- Que el aula esté libre
- Que el grupo no tenga otra materia simultánea

**P: ¿Puedo tener clases simultáneas del mismo maestro?**  
R: No, un maestro solo puede estar en un lugar a la vez.

**P: ¿Cómo divido una materia en dos horarios?**  
R: Crea dos bloques de horario para la misma asignación (ej: Lunes 7-9 y Miércoles 7-9).

### Períodos

**P: ¿Puedo tener dos períodos activos?**  
R: No, solo un período puede estar activo. Al activar uno, los demás se desactivan automáticamente.

**P: Intenté crear período "2025-2" pero dice que ya existe. ¿Por qué?**  
R: El código ya fue usado. Recarga la página (F5) para ver todos los períodos actuales.

**P: ¿Puedo cambiar el código de un período?**  
R: No, el código no se puede modificar después de crear el período.

### Carga Académica

**P: Asigné una materia pero no aparece en el horario. ¿Por qué?**  
R: Asignar en "Carga Académica" solo dice qué materia da el maestro. Debes crear el horario en el módulo "Horarios".

**P: ¿Puedo asignar una materia a varios maestros?**  
R: Sí, crea asignaciones separadas para cada maestro, idealmente con grupos diferentes (Grupo A, Grupo B).

**P: ¿Qué pasa si elimino una asignación que ya tiene horario?**  
R: También se eliminan los horarios asociados. Ten cuidado.

### Permisos

**P: Le di permisos personalizados a un usuario pero no funcionan. ¿Qué hago?**  
R: Pide al usuario que cierre sesión y vuelva a entrar. Los permisos se cargan al iniciar sesión.

**P: Un maestro aparece en "Perfiles" pero debería estar solo en "Maestros". ¿Cómo lo quito?**  
R: Elimina sus roles adicionales y permisos personalizados. Aparecerá solo en "Maestros".

**P: ¿Puedo dar permisos temporales?**  
R: No hay sistema de permisos con fecha de expiración. Debes quitarlos manualmente cuando ya no sean necesarios.

### Problemas Técnicos

**P: La página se quedó en blanco. ¿Qué hago?**  
R: 
1. Recargar la página (F5)
2. Limpiar cache del navegador (Ctrl+Shift+Del)
3. Revisar consola del navegador (F12) para ver errores
4. Contactar al administrador

**P: Veo "Error 500" al guardar. ¿Qué significa?**  
R: Error del servidor. Posibles causas:
- Base de datos caída
- Datos inválidos
- Problema de conexión
Contacta al administrador del sistema.

**P: Los botones no responden. ¿Qué hago?**  
R:
1. Verificar que JavaScript esté habilitado
2. Revisar consola del navegador (F12)
3. Probar en otro navegador
4. Limpiar cache

---

## Atajos de Teclado

| Atajo | Acción |
|-------|--------|
| `Ctrl + S` | Guardar formulario actual |
| `Esc` | Cerrar modal/diálogo |
| `Ctrl + F` | Enfocar campo de búsqueda |
| `Alt + N` | Nuevo registro (si hay botón "Nuevo") |
| `F5` | Recargar página |

---

## Glosario

- **Carga Académica**: Asignación de materias a maestros
- **Plaza**: Tipo de contratación docente (TC, MT, PA)
- **Retícula**: Plan de estudios de una carrera
- **Período Académico**: Ciclo escolar (semestre)
- **Asignatura**: Materia o curso
- **Horario**: Calendario semanal de clases
- **Grupo**: Sección de alumnos (A, B, 1, 2, etc.)
- **Aula**: Espacio físico donde se imparte clase
- **Conflicto**: Traslape de horarios (maestro, aula o grupo)
- **Permisos Personalizados**: Accesos específicos por usuario
- **Rol**: Nivel de acceso al sistema

---

