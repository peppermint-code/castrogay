# 📝 Registro de Cambios (Changelog)

Todos los cambios notables en este proyecto serán documentados en este archivo.

El formato está basado en [Keep a Changelog](https://keepachangelog.com/es-ES/1.0.0/),
y este proyecto adhiere a [Versionado Semántico](https://semver.org/lang/es/).

---

## [2.0.0] - 2025-12-05

### ✨ Agregado
- **Sistema de Permisos Mejorado**:
  - Validación de permisos en múltiples capas (frontend y backend)
  - Permisos personalizados con mayor granularidad por módulo y acción
  - Roles adicionales con combinación fluida de permisos
  - Separación mejorada entre maestros puros y usuarios con permisos especiales
  - Verificación de permisos en cada operación CRUD

- **Documentación Completa**:
  - Manual de instalación detallado
  - Guía de arquitectura del sistema
  - Manual de usuario completo
  - Referencia de API REST
  - Documentación de base de datos
  - Guía de desarrollo
  - Sistema de permisos documentado

- **Mi Carga Académica para Maestros**:
  - Vista personalizada en el dashboard de maestros
  - Visualización de materias, grupos y horarios asignados
  - Estadísticas de horas semanales
  - Removida del sidebar para evitar redundancia

### 🎨 Optimizado
- **Tema Oscuro**:
  - Paleta de colores refinada para reducir fatiga visual
  - Mejor contraste en textos y componentes
  - Transiciones suaves entre tema claro y oscuro
  - Botones y formularios con estética mejorada
  - Cards y tablas optimizadas para modo oscuro
  - Sidebar con mejores indicadores visuales

- **Interfaz de Usuario**:
  - Componentes modernos con animaciones suaves
  - Diseño responsivo mejorado
  - Navegación más intuitiva
  - Feedback visual en operaciones async

### 🐛 Corregido
- **Validación de Períodos Duplicados**:
  - Prevención de errores al crear períodos con códigos existentes
  - Validación frontend antes de enviar al servidor
  - Mensajes de error más descriptivos
  - Sugerencia de recargar página si el estado está desincronizado

- **Eventos de Retícula Académica**:
  - Corrección en botones de editar/eliminar carreras
  - Conversión correcta de IDs de string a number con parseInt()

- **Doble Submit en Formularios**:
  - Prevención de envíos múltiples en formularios
  - Deshabilitación de botones durante operaciones async
  - Indicador visual "Guardando..." con spinner

- **Permisos No Cargaban**:
  - Corrección en auth.php para parsear roles_adicionales y permisos_personalizados desde JSON
  - Actualización de hasPermission() para verificar permisos personalizados primero
  - Todas las vistas ahora pasan state.user.permisos_personalizados correctamente

- **Separación Maestros/Perfiles**:
  - Maestros puros (sin roles extras) aparecen solo en sección Maestros
  - Usuarios con permisos especiales o roles adicionales aparecen en Perfiles
  - Badge "+ Permisos Extra" para identificar maestros con permisos
  - Filtros mejorados en ambas secciones

### 🔒 Seguridad
- **Credenciales Actualizadas**:
  - Usuario administrador: `admin@admin.com`
  - Contraseña por defecto: `123456`
  - Hash bcrypt: `$2y$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lhS2`
  - Se recomienda cambiar la contraseña después del primer inicio de sesión

- **Validación Mejorada**:
  - Verificación de permisos en cada endpoint de la API
  - Validación de datos tanto en frontend como backend
  - Prevención de SQL injection con prepared statements
  - Sanitización de inputs del usuario

### 📚 Documentación
- README.md completo con badges e información del proyecto
- Guías de instalación para Windows, macOS y Linux
- Manual de usuario con capturas y ejemplos
- Documentación técnica de arquitectura
- Referencia completa de API REST
- Esquema de base de datos con diagramas ER
- Guía de desarrollo para contribuidores
- Sistema de permisos documentado con casos de uso

### 🔄 En Desarrollo
- Validación adicional de permisos en operaciones CRUD complejas
- Mejoras en reportes y estadísticas
- Optimizaciones de rendimiento en consultas SQL
- Sistema de notificaciones en tiempo real
- Exportación de horarios en formatos adicionales

### 📱 Próximas Mejoras
- **Optimización para Dispositivos Móviles**:
  - Mejorar responsividad en pantallas pequeñas
  - Optimizar tablas y formularios para móviles
  - Ajustar navegación y sidebar para touch screens
  - Mejorar visualización de horarios en dispositivos móviles
  - Adaptar dashboard y gráficas para pantallas táctiles

---

## [1.0.0] - 2024-06-01

### ✨ Inicial
- Lanzamiento inicial del Sistema de Gestión de Horarios UAS
- CRUD completo de maestros, plazas, carreras y asignaturas
- Sistema de períodos académicos
- Asignación de carga académica
- Creación de horarios con validación de conflictos
- Sistema básico de roles (Admin, Jefe Académico, Supervisor, Maestro)
- Dashboard con estadísticas
- Gestión de aulas y grupos
- Reportes básicos
- Tema claro/oscuro
- Autenticación con sesiones PHP

---

## Tipos de Cambios

- **Agregado** (`✨`) - Para nuevas funcionalidades
- **Cambiado** (`🔄`) - Para cambios en funcionalidades existentes
- **Obsoleto** (`⚠️`) - Para funcionalidades que serán removidas
- **Removido** (`🗑️`) - Para funcionalidades removidas
- **Corregido** (`🐛`) - Para corrección de bugs
- **Seguridad** (`🔒`) - Para vulnerabilidades de seguridad
- **Optimizado** (`🎨`) - Para mejoras de rendimiento o UI/UX
- **Documentación** (`📚`) - Para cambios en documentación

---

## Versionado

Este proyecto usa [Versionado Semántico](https://semver.org/lang/es/):

- **MAJOR** (X.0.0): Cambios incompatibles con versiones anteriores
- **MINOR** (0.X.0): Nuevas funcionalidades compatibles con versiones anteriores
- **PATCH** (0.0.X): Correcciones de bugs compatibles con versiones anteriores

---


- [Documentación Completa](./README.md)

---

**Mantenido por**: 
[Francisco Emiliano Castro]
**Última actualización**: Diciembre 5, 2025
