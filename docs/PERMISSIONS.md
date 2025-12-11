# 🔐 Sistema de Permisos y Roles

## Tabla de Contenidos
- [Visión General](#visión-general)
- [Roles Predefinidos](#roles-predefinidos)
- [Permisos por Módulo](#permisos-por-módulo)
- [Permisos Personalizados](#permisos-personalizados)
- [Roles Adicionales](#roles-adicionales)
- [Implementación Técnica](#implementación-técnica)
- [Casos de Uso](#casos-de-uso)

---

## Visión General

El sistema implementa un modelo de permisos basado en roles (RBAC - Role-Based Access Control) con capacidad de personalización granular por usuario.

> **Nota de Versión 2.0**: El sistema de permisos ha sido significativamente mejorado con validación en múltiples capas (frontend y backend) y mayor granularidad en el control de acceso. Algunas funcionalidades avanzadas aún están en proceso de refinamiento para garantizar la máxima seguridad y flexibilidad.

### Niveles de Control

```
┌────────────────────────────────────────────┐
│  1. PERMISOS PERSONALIZADOS                │
│     (Específicos por usuario)              │
└────────────────────────────────────────────┘
                   ↓
┌────────────────────────────────────────────┐
│  2. ROLES ADICIONALES                      │
│     (Combinación de múltiples roles)       │
└────────────────────────────────────────────┘
                   ↓
┌────────────────────────────────────────────┐
│  3. ROL PRINCIPAL                          │
│     (Admin, Jefe, Supervisor, Maestro)     │
└────────────────────────────────────────────┘
```

**Prioridad**: Los permisos personalizados tienen prioridad sobre los roles.

---

## Roles Predefinidos

### 👑 Administrador

**Propósito**: Control total del sistema

**Permisos completos en:**
- ✅ Maestros (view, create, edit, delete)
- ✅ Plazas (view, create, edit, delete)
- ✅ Carreras (view, create, edit, delete)
- ✅ Asignaturas (view, create, edit, delete)
- ✅ Períodos Académicos (view, create, edit, delete)
- ✅ Carga Académica (view, create, edit, delete)
- ✅ Aulas (view, create, edit, delete)
- ✅ Grupos (view, create, edit, delete)
- ✅ Horarios (view, create, edit, delete)
- ✅ Reportes (view, generate)
- ✅ Perfiles/Usuarios (view, create, edit, delete)
- ✅ Configuración (view, edit)

**Restricciones**: Ninguna

**Casos de uso:**
- Administrador del sistema
- Personal de TI con acceso total

---

### 💼 Jefe Académico

**Propósito**: Gestión académica completa

**Permisos:**

| Módulo | view | create | edit | delete |
|--------|------|--------|------|--------|
| Maestros | ✅ | ✅ | ✅ | ✅ |
| Plazas | ❌ | ❌ | ❌ | ❌ |
| Carreras | ✅ | ✅ | ✅ | ✅ |
| Asignaturas | ✅ | ✅ | ✅ | ✅ |
| Períodos | ✅ | ✅ | ✅ | ✅ |
| Carga Académica | ✅ | ✅ | ✅ | ✅ |
| Aulas | ✅ | ✅ | ✅ | ✅ |
| Grupos | ✅ | ✅ | ✅ | ✅ |
| Horarios | ✅ | ✅ | ✅ | ✅ |
| Reportes | ✅ | ✅ | - | - |
| Perfiles | ❌ | ❌ | ❌ | ❌ |
| Configuración | ❌ | ❌ | ❌ | ❌ |

**Restricciones**:
- No puede gestionar plazas docentes
- No puede crear/modificar usuarios
- No puede cambiar configuración del sistema

**Casos de uso:**
- Director de programa académico
- Coordinador de carrera
- Jefe de departamento académico

---

### 👁️ Supervisor

**Propósito**: Auditoría y consulta (solo lectura)

**Permisos:**

| Módulo | view | create | edit | delete |
|--------|------|--------|------|--------|
| Maestros | ✅ | ❌ | ❌ | ❌ |
| Plazas | ❌ | ❌ | ❌ | ❌ |
| Carreras | ✅ | ❌ | ❌ | ❌ |
| Asignaturas | ✅ | ❌ | ❌ | ❌ |
| Períodos | ✅ | ❌ | ❌ | ❌ |
| Carga Académica | ✅ | ❌ | ❌ | ❌ |
| Aulas | ✅ | ❌ | ❌ | ❌ |
| Grupos | ✅ | ❌ | ❌ | ❌ |
| Horarios | ✅ | ❌ | ❌ | ❌ |
| Reportes | ✅ | ✅ | - | - |
| Perfiles | ❌ | ❌ | ❌ | ❌ |
| Configuración | ❌ | ❌ | ❌ | ❌ |

**Restricciones**:
- Solo puede consultar información
- No puede modificar ningún dato
- Puede generar reportes

**Casos de uso:**
- Auditor interno
- Personal de control escolar (consulta)
- Subdirector de seguimiento

---

### 👨‍🏫 Maestro

**Propósito**: Vista personal y consulta limitada

**Permisos:**

| Módulo | view | create | edit | delete | Alcance |
|--------|------|--------|------|--------|---------|
| Mi Perfil | ✅ | - | ✅ | - | Propio |
| Mi Carga | ✅ | ❌ | ❌ | ❌ | Propia |
| Mis Horarios | ✅ | ❌ | ❌ | ❌ | Propios |
| Mis Reportes | ✅ | ✅ | - | - | Propios |
| Otros módulos | ❌ | ❌ | ❌ | ❌ | N/A |

**Restricciones**:
- Solo ve su propia información
- No puede ver datos de otros maestros
- No puede modificar su carga académica
- Solo puede editar su perfil personal

**Casos de uso:**
- Docente regular
- Profesor de asignatura
- Cualquier personal docente sin responsabilidades administrativas

---

## Permisos por Módulo

### Estructura de Permisos

Cada módulo tiene 4 acciones principales:
- **view**: Ver/Consultar
- **create**: Crear nuevo
- **edit**: Editar existente
- **delete**: Eliminar

Algunos módulos tienen acciones especiales:
- **generate**: Generar reportes
- **export**: Exportar datos
- **import**: Importar datos

### Módulos del Sistema

#### 1. Maestros
```javascript
"maestros": {
  "view": true,     // Ver lista de maestros
  "create": true,   // Crear nuevo maestro
  "edit": true,     // Editar datos de maestro
  "delete": true    // Eliminar maestro
}
```

#### 2. Plazas
```javascript
"plazas": {
  "view": true,
  "create": true,
  "edit": true,
  "delete": true
}
```

#### 3. Retícula (Carreras y Asignaturas)
```javascript
"reticula": {
  "view": true,
  "create": true,   // Crear carreras y asignaturas
  "edit": true,
  "delete": true
}
```

#### 4. Períodos Académicos
```javascript
"periodos": {
  "view": true,
  "create": true,
  "edit": true,
  "delete": true
}
```

#### 5. Carga Académica
```javascript
"carga": {
  "view": true,     // Ver asignaciones
  "create": true,   // Asignar materias a maestros
  "edit": true,     // Modificar asignaciones
  "delete": true    // Eliminar asignaciones
}
```

#### 6. Horarios
```javascript
"horarios": {
  "view": true,
  "create": true,   // Crear bloques de horario
  "edit": true,
  "delete": true,
  "export": true    // Exportar a PDF
}
```

#### 7. Aulas y Grupos
```javascript
"aulas": {
  "view": true,
  "create": true,
  "edit": true,
  "delete": true
}
```

#### 8. Reportes
```javascript
"reportes": {
  "view": true,
  "generate": true,  // Generar reportes
  "export": true     // Exportar a PDF/Excel
}
```

#### 9. Perfiles (Usuarios)
```javascript
"perfiles": {
  "view": true,
  "create": true,     // Crear usuarios
  "edit": true,       // Editar usuarios y permisos
  "delete": true
}
```

#### 10. Configuración
```javascript
"configuracion": {
  "view": true,
  "edit": true        // Modificar configuración global
}
```

---

## Permisos Personalizados

### ¿Qué son?

Permisos específicos asignados a un usuario individual, que **sobrescriben** los permisos de su rol.

### Formato de Almacenamiento

**En Base de Datos (JSON):**
```json
{
  "maestros": ["view", "create", "edit"],
  "horarios": ["view", "edit"],
  "reportes": ["view", "generate"]
}
```

### Formato de Array (Alternativo)
```json
{
  "maestros": ["view", "create", "edit"],
  "horarios": ["*"]
}
```
- `["*"]` significa **todos los permisos** del módulo

### Cómo se Asignan

1. **Desde el módulo Perfiles**:
   - Editar usuario
   - Sección "Permisos Personalizados"
   - Marcar módulos y acciones deseadas
   - Guardar

2. **Desde la API**:
```javascript
PUT /api.php?endpoint=usuarios&id=5
{
  "permisos_personalizados": {
    "maestros": ["view", "create", "edit"],
    "horarios": ["view", "edit"]
  }
}
```

### Ejemplos de Uso

#### Ejemplo 1: Maestro con permisos administrativos
```json
{
  "role": "maestro",
  "permisos_personalizados": {
    "maestros": ["view"],
    "periodos": ["view", "create", "edit"],
    "carga": ["view", "create", "edit"]
  }
}
```
**Resultado**: Puede ver otros maestros, y gestionar períodos y carga académica.

#### Ejemplo 2: Supervisor con permisos de edición limitados
```json
{
  "role": "supervisor",
  "permisos_personalizados": {
    "maestros": ["view", "edit"],
    "horarios": ["view", "create", "edit"]
  }
}
```
**Resultado**: Mantiene permisos de vista de supervisor, pero puede editar maestros y gestionar horarios.

#### Ejemplo 3: Jefe con acceso a Perfiles
```json
{
  "role": "jefe_academico",
  "permisos_personalizados": {
    "perfiles": ["view", "create", "edit"]
  }
}
```
**Resultado**: Todos los permisos de jefe académico + puede gestionar usuarios.

---

## Roles Adicionales

### ¿Qué son?

Permiten asignar **múltiples roles** a un usuario, combinando sus permisos.

### Formato de Almacenamiento

**En Base de Datos (JSON Array):**
```json
["supervisor", "jefe_academico"]
```

### Cómo se Combinan

```
Usuario:
  - rol_principal: "maestro"
  - roles_adicionales: ["supervisor"]
  
Permisos resultantes:
  = Permisos de "maestro"
  + Permisos de "supervisor"
```

### Ejemplo

**Usuario: María López**
- Rol principal: `maestro`
- Roles adicionales: `["jefe_academico"]`

**Permisos resultantes:**
- ✅ Su carga académica (como maestro)
- ✅ Ver todos los maestros (como jefe)
- ✅ Gestionar períodos (como jefe)
- ✅ Asignar carga académica (como jefe)
- ✅ Gestionar horarios (como jefe)

**Uso**: Maestro que también es coordinador de programa.

---

## Implementación Técnica

### Backend (PHP)

**Estructura en BD:**
```sql
CREATE TABLE usuarios (
  id INT PRIMARY KEY,
  nombre VARCHAR(255),
  email VARCHAR(255) UNIQUE,
  password VARCHAR(255),
  role ENUM('administrador', 'jefe_academico', 'supervisor', 'maestro'),
  roles_adicionales JSON,
  permisos_personalizados JSON,
  ...
);
```

**Función de Verificación:**
```php
function hasPermission($user, $module, $action) {
    // 1. Verificar permisos personalizados (prioridad)
    if ($user['permisos_personalizados']) {
        $permisos = json_decode($user['permisos_personalizados'], true);
        if (isset($permisos[$module])) {
            return in_array($action, $permisos[$module]) || 
                   in_array('*', $permisos[$module]);
        }
    }
    
    // 2. Verificar roles adicionales
    if ($user['roles_adicionales']) {
        $roles = json_decode($user['roles_adicionales'], true);
        foreach ($roles as $role) {
            if (checkRolePermission($role, $module, $action)) {
                return true;
            }
        }
    }
    
    // 3. Verificar rol principal
    return checkRolePermission($user['role'], $module, $action);
}

function checkRolePermission($role, $module, $action) {
    $permissions = [
        'administrador' => ['*' => ['*']],
        'jefe_academico' => [
            'maestros' => ['view', 'create', 'edit', 'delete'],
            'reticula' => ['view', 'create', 'edit', 'delete'],
            // ... etc
        ],
        'supervisor' => [
            'maestros' => ['view'],
            'reticula' => ['view'],
            // ... etc
        ],
        'maestro' => [
            'mi-perfil' => ['view', 'edit'],
            'mi-carga' => ['view'],
            // ... etc
        ]
    ];
    
    if (!isset($permissions[$role][$module])) {
        return false;
    }
    
    $modulePerms = $permissions[$role][$module];
    return in_array('*', $modulePerms) || in_array($action, $modulePerms);
}
```

### Frontend (JavaScript)

**permissions.js:**
```javascript
const PERMISSIONS = {
  administrador: {
    maestros: ['view', 'create', 'edit', 'delete'],
    plazas: ['view', 'create', 'edit', 'delete'],
    // ... todos los módulos
  },
  jefe_academico: {
    maestros: ['view', 'create', 'edit', 'delete'],
    // ... sin plazas, perfiles, configuracion
  },
  supervisor: {
    maestros: ['view'],
    // ... solo view en mayoría
  },
  maestro: {
    'mi-perfil': ['view', 'edit'],
    'mi-carga': ['view'],
  }
};

function hasPermission(role, module, action, customPermissions = null) {
  // 1. Verificar permisos personalizados primero
  if (customPermissions && customPermissions[module]) {
    const perms = customPermissions[module];
    
    // Formato array
    if (Array.isArray(perms)) {
      return perms.includes(action) || perms.includes('*');
    }
    
    // Formato objeto (legacy)
    if (typeof perms === 'object') {
      return perms[action] === true || perms['*'] === true;
    }
  }
  
  // 2. Verificar permisos del rol
  if (PERMISSIONS[role] && PERMISSIONS[role][module]) {
    const perms = PERMISSIONS[role][module];
    return perms.includes(action) || perms.includes('*');
  }
  
  return false;
}

// Uso en vistas
if (hasPermission(state.user.role, 'maestros', 'create', state.user.permisos_personalizados)) {
  showCreateButton();
}
```

**Uso en Componentes:**
```javascript
// maestros.js
function renderMaestrosView(container) {
  const canCreate = hasPermission(
    state.user.role, 
    'maestros', 
    'create',
    state.user.permisos_personalizados
  );
  
  if (canCreate) {
    const btnNew = document.createElement('button');
    btnNew.textContent = '+ Nuevo Maestro';
    btnNew.onclick = openCreateForm;
    container.appendChild(btnNew);
  }
}
```

### Validación en Sidebar

**ui.js:**
```javascript
const menuItems = [
  { 
    id: 'maestros', 
    label: 'Maestros', 
    icon: 'user',
    module: 'maestros',
    action: 'view'
  },
  // ... otros items
];

function renderSidebar() {
  menuItems.forEach(item => {
    // Si tiene module/action definidos, verificar permiso
    if (item.module && item.action) {
      if (!hasPermission(
        state.user.role, 
        item.module, 
        item.action,
        state.user.permisos_personalizados
      )) {
        return; // No mostrar este item
      }
    }
    
    // Renderizar item
    const menuItem = createMenuItem(item);
    sidebar.appendChild(menuItem);
  });
}
```

---

## Casos de Uso

### Caso 1: Maestro como Coordinador

**Escenario**: Juan es maestro pero también coordina el programa de ISW.

**Solución**:
```json
{
  "nombre": "Juan Pérez",
  "role": "maestro",
  "roles_adicionales": ["jefe_academico"],
  "permisos_personalizados": null
}
```

**Resultado**:
- Ve su carga académica personal ✅
- Puede gestionar todos los maestros ✅
- Puede asignar carga académica ✅
- Puede crear horarios ✅

### Caso 2: Supervisor con Permiso de Edición

**Escenario**: María es supervisora pero necesita poder corregir errores en horarios.

**Solución**:
```json
{
  "nombre": "María López",
  "role": "supervisor",
  "permisos_personalizados": {
    "horarios": ["view", "edit"]
  }
}
```

**Resultado**:
- Ve todo (como supervisor) ✅
- No puede crear/eliminar nada ❌
- EXCEPTO: Puede editar horarios ✅

### Caso 3: Asistente Administrativo

**Escenario**: Pedro captura datos pero no debe tener acceso a configuración ni usuarios.

**Solución**:
```json
{
  "nombre": "Pedro García",
  "role": "supervisor",
  "permisos_personalizados": {
    "maestros": ["view", "create", "edit"],
    "periodos": ["view", "create", "edit"],
    "carga": ["view", "create", "edit"],
    "horarios": ["view", "create", "edit"]
  }
}
```

**Resultado**:
- Puede gestionar datos operativos ✅
- No puede eliminar nada ❌
- No puede crear usuarios ❌
- No puede cambiar configuración ❌

### Caso 4: Jefe con Acceso a Gestión de Usuarios

**Escenario**: La directora (jefe académico) necesita crear cuentas de maestros.

**Solución**:
```json
{
  "nombre": "Ana Martínez",
  "role": "jefe_academico",
  "permisos_personalizados": {
    "perfiles": ["view", "create", "edit"]
  }
}
```

**Resultado**:
- Todos los permisos de jefe académico ✅
- ADEMÁS: Puede crear/editar usuarios ✅
- NO puede eliminar usuarios ❌ (seguridad)
- NO puede cambiar configuración ❌ (solo admin)

---

## Mejores Prácticas

### 1. Principio de Mínimo Privilegio
Dar solo los permisos necesarios, no más.

```javascript
// ✅ BIEN: Permisos específicos
{
  "horarios": ["view", "edit"]
}

// ❌ MAL: Dar todos los permisos innecesariamente
{
  "horarios": ["*"]
}
```

### 2. Usar Roles Adicionales para Combinaciones Comunes
```javascript
// ✅ BIEN: Usar rol adicional
{
  "role": "maestro",
  "roles_adicionales": ["supervisor"]
}

// ❌ MAL: Listar todos los permisos manualmente
{
  "role": "maestro",
  "permisos_personalizados": {
    "maestros": ["view"],
    "periodos": ["view"],
    // ... muchos más
  }
}
```

### 3. Documentar Permisos Especiales
Agregar nota en el perfil del usuario explicando por qué tiene permisos extras.

### 4. Revisar Permisos Periódicamente
- Auditar usuarios con permisos personalizados
- Remover permisos cuando ya no sean necesarios
- Verificar que roles adicionales sigan siendo relevantes

### 5. Testear Permisos Después de Asignar
- Usuario debe cerrar sesión y volver a entrar
- Verificar que sidebar muestre opciones correctas
- Probar acciones permitidas/prohibidas

---

## Troubleshooting

### Problema: Permisos no funcionan después de asignarlos

**Solución**:
1. Usuario debe cerrar sesión (`logout`)
2. Volver a iniciar sesión
3. Los permisos se cargan al login

### Problema: Usuario ve módulo pero no puede hacer nada

**Causa**: Tiene permiso `view` pero no `create/edit/delete`

**Solución**:
- Verificar permisos específicos
- Asignar acciones faltantes

### Problema: Maestro aparece en "Perfiles" en lugar de "Maestros"

**Causa**: Tiene `roles_adicionales` o `permisos_personalizados`

**Solución**:
1. Ir a Perfiles → Editar usuario
2. Remover roles adicionales
3. Limpiar permisos personalizados
4. Guardar → Aparecerá solo en "Maestros"

### Problema: Administrador no puede acceder a módulo

**Verificar**:
```javascript
// El administrador debe tener esto:
PERMISSIONS.administrador = {
  '*': ['*']  // Acceso a TODO
};
```

---

## Referencia Rápida

### Matriz de Permisos por Rol

| Módulo | Admin | Jefe Académico | Supervisor | Maestro |
|--------|-------|----------------|------------|---------|
| Maestros | CRUD | CRUD | R | - |
| Plazas | CRUD | - | - | - |
| Retícula | CRUD | CRUD | R | - |
| Períodos | CRUD | CRUD | R | - |
| Carga | CRUD | CRUD | R | R (propia) |
| Horarios | CRUD | CRUD | R | R (propios) |
| Reportes | CRUD | CRUD | R | R (propios) |
| Perfiles | CRUD | - | - | - |
| Config | CRUD | - | - | - |

**Leyenda**:
- **C**: Create (crear)
- **R**: Read (leer/ver)
- **U**: Update (actualizar/editar)
- **D**: Delete (eliminar)
- **CRUD**: Todos los permisos
- **-**: Sin acceso

---

## Recursos Adicionales

- [Manual de Usuario](USER_MANUAL.md)
- [Documentación de API](API.md)
- [Arquitectura del Sistema](ARCHITECTURE.md)
- [Seguridad](../SEGURIDAD.md)

---

**¿Necesitas ayuda con permisos?**
- 📧 Email: soporte@informatica.uas.edu.mx
- 🐛 Reportar problema: [GitHub Issues](https://github.com/Frankz1997/Sistema-De-Horarios/issues)
