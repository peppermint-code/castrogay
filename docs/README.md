# 🎓 Sistema de Gestión de Horarios - UAS

Sistema integral para la gestión de horarios académicos, carga docente y administración de recursos educativos de la Facultad de Informática Mazatlán - Universidad Autónoma de Sinaloa.

![Version](https://img.shields.io/badge/version-2.0.0-blue.svg)
![PHP](https://img.shields.io/badge/PHP-8.1+-777BB4.svg?logo=php)
![MySQL](https://img.shields.io/badge/MySQL-8.0+-4479A1.svg?logo=mysql)
![JavaScript](https://img.shields.io/badge/JavaScript-ES6+-F7DF1E.svg?logo=javascript)
![License](https://img.shields.io/badge/license-MIT-green.svg)
![Status](https://img.shields.io/badge/status-production-success.svg)

## 📋 Tabla de Contenidos

- [Características Principales](#-características-principales)
- [Requisitos del Sistema](#-requisitos-del-sistema)
- [Instalación](#-instalación)
- [Arquitectura](#-arquitectura)
- [Módulos del Sistema](#-módulos-del-sistema)
- [Sistema de Roles y Permisos](#-sistema-de-roles-y-permisos)
- [Documentación Adicional](#-documentación-adicional)
- [Tecnologías Utilizadas](#-tecnologías-utilizadas)
- [Estructura del Proyecto](#-estructura-del-proyecto)
- [Contribución](#-contribución)
- [Licencia](#-licencia)

---

## ✨ Características Principales

### 🎯 Gestión Integral
- **Horarios Académicos**: Creación y gestión de horarios con validación de conflictos
- **Carga Académica**: Asignación de materias a docentes por período
- **Retícula Curricular**: Gestión completa de carreras y planes de estudio
- **Control de Recursos**: Administración de aulas, edificios y espacios

### 👥 Sistema de Usuarios
- **4 Niveles de Roles**: Administrador, Jefe Académico, Supervisor, Maestro
- **Permisos Personalizados Mejorados**: Sistema granular de permisos por módulo y acción con validación en frontend y backend
- **Roles Adicionales**: Asignación de roles múltiples a usuarios
- **Perfiles Dinámicos**: Separación entre maestros puros y usuarios con permisos extras
- **Control de Acceso Refinado**: Verificación de permisos en cada operación CRUD

### 📊 Reportes y Análisis
- **Dashboards Personalizados**: Vista específica según rol de usuario
- **Mi Carga Académica**: Vista detallada para docentes de sus materias y grupos
- **Estadísticas en Tiempo Real**: Métricas de carga horaria y disponibilidad
- **Visualización de Plazas**: Sistema visual de gestión de plazas docentes

### 🎨 Interfaz de Usuario
- **Tema Claro/Oscuro**: Cambio dinámico con preferencia persistente y estilos optimizados
- **Diseño Responsivo**: Optimizado para desktop, tablet y móvil
- **Componentes Modernos**: UI/UX profesional con animaciones suaves
- **Navegación Intuitiva**: Sidebar dinámico según permisos de usuario
- **Modo Oscuro Mejorado**: Paleta de colores optimizada para reducir fatiga visual

---

## 🖥️ Requisitos del Sistema

### Software Necesario
- **XAMPP** 8.0 o superior (incluye Apache, MySQL y PHP)
- **PHP** 8.1 o superior
- **MySQL** 8.0 o superior
- **Navegador Web Moderno** (Chrome 90+, Firefox 88+, Edge 90+, Safari 14+)

### Extensiones PHP Requeridas
- `pdo_mysql` - Conexión a MySQL
- `json` - Manejo de JSON
- `session` - Gestión de sesiones
- `mbstring` - Manejo de cadenas multibyte

### Recursos del Servidor
- **RAM**: Mínimo 2GB recomendado
- **Espacio en Disco**: 500MB para la aplicación + BD
- **Procesador**: Cualquier CPU moderna (2 núcleos recomendado)

---

## 🚀 Instalación

### Instalación Rápida

1. **Configurar la base de datos**
   - Abrir phpMyAdmin: `http://localhost/phpmyadmin`
   - Crear base de datos: `sistema_horarios`
   - Importar esquema: `database/mysql_schema_final.sql`

2. **Configurar credenciales**
   - Editar `server/config.php` con tus credenciales de MySQL
   - Por defecto usa: usuario `root`, sin contraseña

3. **Acceder al sistema**
   - URL: `http://localhost/sistemauas2`
   - Usuario: `admin@admin.com`
   - Contraseña: `123456`

### Instalación Detallada

Para instrucciones paso a paso, consulta [INSTALLATION.md](./docs/INSTALLATION.md)

---

## 🏗️ Arquitectura

### Arquitectura de 3 Capas

```
┌─────────────────────────────────────────┐
│         CAPA DE PRESENTACIÓN            │
│  HTML5 + CSS3 + JavaScript (Vanilla)    │
│  - Vistas modulares                     │
│  - Componentes reutilizables            │
│  - Gestión de estado (state.js)         │
└─────────────────────────────────────────┘
                   ↓ ↑
┌─────────────────────────────────────────┐
│          CAPA DE NEGOCIO                │
│          PHP (Server-side)              │
│  - Autenticación y sesiones             │
│  - Validación de permisos               │
│  - Lógica de negocio                    │
│  - API RESTful                          │
└─────────────────────────────────────────┘
                   ↓ ↑
┌─────────────────────────────────────────┐
│          CAPA DE DATOS                  │
│         MySQL Database                  │
│  - Modelo relacional                    │
│  - Integridad referencial               │
│  - Triggers y procedimientos            │
└─────────────────────────────────────────┘
```

### Patrón de Diseño
- **MVC Simplificado**: Separación de vistas, lógica y datos
- **SPA (Single Page Application)**: Navegación sin recargas
- **API RESTful**: Comunicación cliente-servidor
- **Estado Centralizado**: Gestión de estado en el cliente

Para más detalles, ver [ARCHITECTURE.md](./docs/ARCHITECTURE.md)

---

## 📦 Módulos del Sistema

### 1. **Dashboard (Inicio)**
Panel principal con estadísticas y accesos rápidos según el rol del usuario.

**Funcionalidades:**
- Vista personalizada por rol
- Estadísticas en tiempo real
- Accesos directos a módulos frecuentes
- Mi Carga Académica (para maestros)

### 2. **Gestión de Maestros**
Administración completa del personal docente.

**Funcionalidades:**
- CRUD de maestros
- Asignación de plazas
- Gestión de disponibilidad horaria
- Control de horas semanales y extras
- Filtros avanzados (plaza, estado, carrera)

### 3. **Plazas Docentes**
Catálogo de tipos de contratación y plazas.

**Funcionalidades:**
- Gestión de plazas (TC, Asignatura, MT)
- Visualización gráfica de distribución
- Control de horas por plaza
- Estados activo/inactivo

### 4. **Retícula Académica**
Administración de carreras y planes de estudio.

**Funcionalidades:**
- Gestión de carreras
- CRUD de asignaturas por carrera
- Organización por semestres
- Filtros por tipo, modalidad y estado
- Navegación jerárquica carreras → asignaturas

### 5. **Períodos Académicos**
Control de ciclos escolares y semestres.

**Funcionalidades:**
- Creación de períodos
- Activación/desactivación automática
- Validación de fechas
- Solo un período activo a la vez

### 6. **Carga Académica**
Asignación de materias a docentes por período.

**Funcionalidades:**
- Asignación maestro-materia-grupo
- Control de horas semanales
- Visualización por maestro y por materia
- Detección de sobrecarga horaria
- Historial de asignaciones

### 7. **Espacios y Grupos**
Gestión de infraestructura física.

**Funcionalidades:**
- Administración de aulas
- Control de edificios
- Gestión de grupos académicos
- Capacidad y tipo de espacios

### 8. **Horarios**
Creación y gestión del calendario académico.

**Funcionalidades:**
- Calendario visual semanal
- Validación de conflictos (maestro, aula, grupo)
- Arrastrar y soltar
- Vista por maestro/aula/grupo
- Exportación a PDF

### 9. **Reportes**
Generación de reportes y estadísticas.

**Funcionalidades:**
- Reportes por maestro
- Reportes por carrera
- Estadísticas de carga horaria
- Exportación a PDF/Excel

### 10. **Perfiles y Usuarios**
Administración de cuentas y permisos.

**Funcionalidades:**
- Gestión de usuarios del sistema
- Asignación de roles a maestros
- Permisos personalizados granulares
- Vista separada: maestros vs usuarios con permisos

### 11. **Mi Perfil**
Gestión de cuenta personal.

**Funcionalidades:**
- Edición de datos personales
- Cambio de contraseña
- Configuración de tema
- Vista de disponibilidad horaria

### 12. **Configuración**
Ajustes globales del sistema.

**Funcionalidades:**
- Configuración de horarios
- Datos institucionales
- Logo personalizado
- Parámetros de validación
- Preferencias de interfaz

---

## 🔐 Sistema de Roles y Permisos

### Roles Predefinidos

#### 1. **Administrador** 🛡️
Control total del sistema.
- Acceso a todos los módulos
- Gestión de usuarios y perfiles
- Configuración del sistema
- Sin restricciones

#### 2. **Jefe Académico** 💼
Gestión académica y docente.
- Gestión de maestros
- Retícula y períodos académicos
- Carga académica y asignaciones
- Horarios y reportes
- Sin acceso a: Plazas, Configuración, Gestión de usuarios

#### 3. **Supervisor** 👁️
Vista de solo lectura (auditoría).
- Vista de maestros, períodos y carga
- Reportes completos
- Sin permisos de edición
- Rol de auditoría y supervisión

#### 4. **Maestro** 👨‍🏫
Vista personal y consulta.
- Mi Carga Académica
- Mi Perfil
- Horarios personales
- Reportes propios

### Sistema de Permisos Personalizados

El sistema permite asignar permisos granulares por módulo y acción:

**Estructura de Permisos:**
```javascript
{
  "maestros": ["view", "create", "edit"],
  "plazas": ["view"],
  "horarios": ["view", "create", "edit", "delete"]
}
```

**Acciones Disponibles:**
- `view` - Ver/Consultar
- `create` - Crear nuevo
- `edit` - Editar existente
- `delete` - Eliminar
- `*` - Todos los permisos del módulo

**Comportamiento:**
- Los permisos personalizados se evalúan primero
- Si no hay permisos personalizados, se usan los del rol
- Un maestro con permisos extras aparece en "Perfiles"
- Al remover permisos, vuelve a aparecer solo en "Maestros"

Para más detalles, ver [PERMISSIONS.md](./docs/PERMISSIONS.md)

---

## 📚 Documentación Adicional

- **[Guía de Instalación](./docs/INSTALLATION.md)** - Instalación paso a paso
- **[Arquitectura del Sistema](./docs/ARCHITECTURE.md)** - Diseño y patrones
- **[Manual de Usuario](./docs/USER_MANUAL.md)** - Guía completa para usuarios
- **[API Reference](./docs/API.md)** - Documentación de endpoints
- **[Guía de Desarrollo](./docs/DEVELOPMENT.md)** - Para desarrolladores
- **[Sistema de Permisos](./docs/PERMISSIONS.md)** - Roles y permisos detallados
- **[Base de Datos](./docs/DATABASE.md)** - Esquema y relaciones
- **[Seguridad](./SEGURIDAD.md)** - Políticas y mejores prácticas
- **[Migración desde Supabase](./MIGRACION_XAMPP.md)** - Guía de migración

---

## 🛠️ Tecnologías Utilizadas

### Frontend
- **HTML5** - Estructura semántica
- **CSS3** - Estilos modernos con variables CSS
- **JavaScript (Vanilla ES6+)** - Sin frameworks, código modular
- **Lucide Icons** - Iconografía moderna
- **SPA Architecture** - Navegación sin recargas

### Backend
- **PHP 8.1+** - Lenguaje del servidor
- **MySQL 8.0+** - Base de datos relacional
- **PDO** - Capa de abstracción de datos
- **Sessions** - Gestión de autenticación

### Herramientas
- **XAMPP** - Entorno de desarrollo
- **Git** - Control de versiones
- **phpMyAdmin** - Administración de BD
- **VS Code** - Editor recomendado

---

## 📁 Estructura del Proyecto

```
sistemauas2/
├── 📁 public/                    # Archivos públicos (frontend)
│   ├── index.html               # Punto de entrada
│   ├── 📁 css/                  # Estilos
│   │   ├── style.css            # Estilos principales
│   │   └── 📁 views/            # Estilos por vista
│   ├── 📁 js/                   # JavaScript
│   │   ├── main.js              # Inicialización
│   │   ├── state.js             # Gestión de estado
│   │   ├── api.js               # Cliente API
│   │   ├── auth.js              # Autenticación
│   │   ├── permissions.js       # Sistema de permisos
│   │   ├── ui.js                # Utilidades UI
│   │   ├── toast.js             # Notificaciones
│   │   ├── 📁 views/            # Vistas modulares
│   │   └── 📁 components/       # Componentes reutilizables
│   └── version.json             # Control de versión
├── 📁 server/                   # Backend (PHP)
│   ├── api.php                  # API RESTful principal
│   ├── auth.php                 # Autenticación
│   ├── config.php               # Configuración de BD
│   └── test_db.php              # Pruebas de conexión
├── 📁 database/                 # Scripts de base de datos
│   ├── mysql_schema_final.sql   # Esquema completo
│   ├── backupv2.sql             # Respaldo
│   └── drop_all_tables.sql      # Limpieza
├── 📁 docs/                     # Documentación
│   ├── INSTALLATION.md
│   ├── ARCHITECTURE.md
│   ├── USER_MANUAL.md
│   ├── API.md
│   ├── DEVELOPMENT.md
│   ├── PERMISSIONS.md
│   └── DATABASE.md
├── 📁 scripts/                  # Scripts de utilidad
│   └── update-version.js
├── README.md                    # Este archivo
├── SEGURIDAD.md                 # Políticas de seguridad
├── MIGRACION_XAMPP.md          # Guía de migración
└── LICENSE                      # Licencia del proyecto
```

---

## 🤝 Contribución

¡Las contribuciones son bienvenidas! Para contribuir:

1. Fork el proyecto
2. Crea una rama para tu feature (`git checkout -b feature/AmazingFeature`)
3. Commit tus cambios (`git commit -m 'Add some AmazingFeature'`)
4. Push a la rama (`git push origin feature/AmazingFeature`)
5. Abre un Pull Request

### Guías de Contribución
- Sigue el estilo de código existente
- Documenta nuevas funcionalidades
- Incluye pruebas cuando sea posible
- Actualiza la documentación

---

## 📄 Licencia

Este proyecto está bajo la Licencia MIT. Ver el archivo [LICENSE](LICENSE) para más detalles.

---

## 👥 Autores

- **Desarrollo Principal** - [Francisco Emiliano Castro](https://github.com/Frankz1997)
- **Institución** - Facultad de Informática Mazatlán - UAS

---

## 🆕 Mejoras Recientes

### Sistema de Permisos Mejorado (v2.0)
- ✅ **Validación en múltiples capas**: Frontend y backend verifican permisos en cada operación
- ✅ **Permisos personalizados refinados**: Mayor granularidad en el control de acceso por módulo
- ✅ **Roles adicionales optimizados**: Combinación fluida de múltiples roles por usuario
- ✅ **Separación de maestros y perfiles**: Lógica mejorada para usuarios con permisos especiales
- 🔄 **En desarrollo**: Validación adicional de permisos en operaciones CRUD complejas

### Optimización de UI/UX
### Optimización de UI/UX
- ✅ **Tema oscuro optimizado**: Paleta de colores refinada para reducir fatiga visual
- ✅ **Contraste mejorado**: Mejor legibilidad en modo oscuro
- ✅ **Transiciones suaves**: Cambio fluido entre temas claro y oscuro
- ✅ **Componentes actualizados**: Botones, modales y formularios con mejor estética
- ✅ **Sidebar mejorado**: Navegación más intuitiva con indicadores visuales

### Próximas Mejoras
- 📱 **Optimización para móviles**: Mejorar la responsividad y experiencia en pantallas pequeñas. Se recomienda revisar tablas, formularios y navegación en dispositivos móviles, ya que pueden existir detalles pendientes de optimizar.

### Correcciones y Estabilidad
- ✅ **Validación de períodos duplicados**: Prevención de errores al crear períodos académicos
- ✅ **Manejo de errores mejorado**: Mensajes más descriptivos y útiles para el usuario
- ✅ **Sincronización de estado**: Mejor manejo del estado global en el frontend
- ✅ **Prevención de doble submit**: Bloqueo de botones durante operaciones async

---

## 📊 Estado del Proyecto

- **Versión Actual**: 2.0.0
- **Estado**: ✅ Producción
- **Última Actualización**: Diciembre 2025
- **Mantenimiento**: Activo

---

