# 🏗️ Arquitectura del Sistema

## Tabla de Contenidos
- [Visión General](#visión-general)
- [Arquitectura de Capas](#arquitectura-de-capas)
- [Patrones de Diseño](#patrones-de-diseño)
- [Flujo de Datos](#flujo-de-datos)
- [Gestión de Estado](#gestión-de-estado)
- [Sistema de Autenticación](#sistema-de-autenticación)
- [API RESTful](#api-restful)
- [Base de Datos](#base-de-datos)
- [Seguridad](#seguridad)

---

## Visión General

El Sistema de Gestión de Horarios UAS está diseñado siguiendo una arquitectura de 3 capas con separación clara de responsabilidades, aplicando principios SOLID y mejores prácticas de desarrollo web moderno.

### Principios de Diseño

1. **Separación de Responsabilidades**: Cada capa tiene un propósito específico
2. **Modularidad**: Componentes independientes y reutilizables
3. **Escalabilidad**: Diseño preparado para crecimiento futuro
4. **Mantenibilidad**: Código limpio y bien documentado
5. **Seguridad**: Validación en múltiples capas y protección de datos

---

## Arquitectura de Capas

```
┌─────────────────────────────────────────────────────────┐
│                   CAPA DE PRESENTACIÓN                  │
│                  (Frontend - Cliente)                   │
├─────────────────────────────────────────────────────────┤
│  • HTML5 + CSS3 (Estructura y Estilos)                 │
│  • JavaScript Vanilla ES6+ (Lógica)                    │
│  • SPA (Single Page Application)                        │
│  • Componentes modulares reutilizables                 │
│  • Gestión de estado centralizada                      │
└─────────────────────────────────────────────────────────┘
                          ↓ ↑
                    HTTP Requests
                    JSON Responses
                          ↓ ↑
┌─────────────────────────────────────────────────────────┐
│                   CAPA DE NEGOCIO                       │
│                 (Backend - Servidor)                    │
├─────────────────────────────────────────────────────────┤
│  • PHP 8.1+ (Lenguaje del servidor)                    │
│  • API RESTful (Endpoints estructurados)               │
│  • Autenticación y autorización                        │
│  • Validación de datos                                 │
│  • Lógica de negocio                                   │
│  • Gestión de sesiones                                 │
└─────────────────────────────────────────────────────────┘
                          ↓ ↑
                    PDO (Prepared Statements)
                          ↓ ↑
┌─────────────────────────────────────────────────────────┐
│                    CAPA DE DATOS                        │
│                   (Base de Datos)                       │
├─────────────────────────────────────────────────────────┤
│  • MySQL 8.0+ (RDBMS)                                  │
│  • Modelo relacional normalizado                       │
│  • Constraints e integridad referencial                │
│  • Índices optimizados                                 │
│  • Triggers y procedimientos almacenados               │
└─────────────────────────────────────────────────────────┘
```

---

## Patrones de Diseño

### 1. MVC Simplificado (Model-View-Controller)

```
┌──────────┐      ┌──────────────┐      ┌──────────┐
│   View   │ ───> │  Controller  │ ───> │  Model   │
│ (views/) │      │  (api.php)   │      │   (DB)   │
└──────────┘      └──────────────┘      └──────────┘
     ↑                                        │
     └────────────── Response ────────────────┘
```

**Componentes**:
- **View**: Archivos en `public/js/views/*.js` (maestros.js, horarios.js, etc.)
- **Controller**: `server/api.php` maneja las peticiones HTTP
- **Model**: Tablas de MySQL con lógica de datos

### 2. Single Page Application (SPA)

```javascript
// Navegación sin recargas de página
function navigateTo(view) {
    history.pushState({ view }, '', `#${view}`);
    renderView(view);
}

// Renderizado dinámico
function renderView(view) {
    const content = document.getElementById('main-content');
    content.innerHTML = ''; // Limpiar
    
    // Cargar vista correspondiente
    switch(view) {
        case 'maestros':
            MaestrosView.render(content);
            break;
        // ... otros casos
    }
}
```

**Ventajas**:
- Experiencia de usuario fluida
- Menor carga del servidor
- Navegación instantánea
- Estado persistente

### 3. Repository Pattern (Simulado)

Aunque no hay clases formales, seguimos el patrón:

```php
// api.php estructura similar a repositorios
switch ($endpoint) {
    case 'maestros':
        // MaestrosRepository
        handleMaestros($method, $data);
        break;
    case 'horarios':
        // HorariosRepository
        handleHorarios($method, $data);
        break;
}

function handleMaestros($method, $data) {
    // CRUD operations
    switch($method) {
        case 'GET': return getMaestros();
        case 'POST': return createMaestro($data);
        case 'PUT': return updateMaestro($data);
        case 'DELETE': return deleteMaestro($data);
    }
}
```

### 4. Singleton Pattern (Estado Global)

```javascript
// state.js - Estado único y global
const state = {
    user: null,
    maestros: [],
    periodos: [],
    // ... otros recursos
};

// Solo una instancia del estado
export default state;
```

### 5. Observer Pattern (Eventos)

```javascript
// Sistema de eventos para comunicación entre componentes
window.addEventListener('stateChanged', (e) => {
    const { resource, action, data } = e.detail;
    updateView(resource, action, data);
});

// Emitir cambios
function notifyStateChange(resource, action, data) {
    window.dispatchEvent(new CustomEvent('stateChanged', {
        detail: { resource, action, data }
    }));
}
```

### 6. Strategy Pattern (Permisos)

```javascript
// permissions.js - Diferentes estrategias de acceso
function hasPermission(role, module, action, customPermissions = null) {
    // Estrategia 1: Permisos personalizados
    if (customPermissions && customPermissions[module]) {
        return checkCustomPermissions(customPermissions[module], action);
    }
    
    // Estrategia 2: Permisos por rol
    if (PERMISSIONS[role] && PERMISSIONS[role][module]) {
        return checkRolePermissions(PERMISSIONS[role][module], action);
    }
    
    // Estrategia 3: Sin acceso
    return false;
}
```

---

## Flujo de Datos

### Flujo de Lectura (GET)

```
┌──────────┐
│ Usuario  │
└────┬─────┘
     │ 1. Clic en "Maestros"
     ↓
┌────────────────┐
│  UI (views/)   │
└────┬───────────┘
     │ 2. MaestrosView.render()
     ↓
┌────────────────┐
│  API Client    │ ← state.maestros (cache)
│   (api.js)     │
└────┬───────────┘
     │ 3. Si no hay cache:
     │    fetch('/server/api.php?endpoint=maestros')
     ↓
┌────────────────┐
│  Server API    │
│   (api.php)    │
└────┬───────────┘
     │ 4. Validar sesión
     │ 5. Validar permisos
     ↓
┌────────────────┐
│   Database     │
│   (MySQL)      │
└────┬───────────┘
     │ 6. SELECT * FROM maestros...
     ↓
┌────────────────┐
│  JSON Response │
└────┬───────────┘
     │ 7. Retornar datos
     ↓
┌────────────────┐
│  API Client    │
└────┬───────────┘
     │ 8. Actualizar state.maestros
     ↓
┌────────────────┐
│  UI Render     │
└────┬───────────┘
     │ 9. Mostrar datos en tabla
     ↓
┌──────────┐
│ Usuario  │ ← Ve los maestros
└──────────┘
```

### Flujo de Escritura (POST/PUT/DELETE)

```
┌──────────┐
│ Usuario  │
└────┬─────┘
     │ 1. Llenar formulario
     ↓
┌────────────────┐
│  UI (views/)   │
└────┬───────────┘
     │ 2. Validación frontend
     │ 3. handleSubmit(formData)
     ↓
┌────────────────┐
│  API Client    │
│   (api.js)     │
└────┬───────────┘
     │ 4. fetch('/server/api.php', {
     │      method: 'POST',
     │      body: JSON.stringify(data)
     │    })
     ↓
┌────────────────┐
│  Server API    │
│   (api.php)    │
└────┬───────────┘
     │ 5. Validar sesión
     │ 6. Validar permisos
     │ 7. Validación backend
     │    (formato, duplicados, etc.)
     ↓
┌────────────────┐
│   Database     │
│   (MySQL)      │
└────┬───────────┘
     │ 8. INSERT/UPDATE/DELETE
     │ 9. Transacción
     ↓
┌────────────────┐
│  JSON Response │
└────┬───────────┘
     │ 10. { success: true, data: {...} }
     ↓
┌────────────────┐
│  API Client    │
└────┬───────────┘
     │ 11. Actualizar state local
     ↓
┌────────────────┐
│  UI Update     │
└────┬───────────┘
     │ 12. Actualizar vista
     │ 13. Mostrar notificación
     ↓
┌──────────┐
│ Usuario  │ ← Cambios reflejados
└──────────┘
```

---

## Gestión de Estado

### Estado Global Centralizado

```javascript
// state.js
const state = {
    // Usuario actual
    user: null,
    
    // Recursos cargados
    maestros: [],
    plazas: [],
    carreras: [],
    asignaturas: [],
    periodos: [],
    carga_academica: [],
    horarios: [],
    aulas: [],
    grupos: [],
    usuarios: [],
    
    // UI State
    currentView: 'dashboard',
    theme: 'light',
    sidebarCollapsed: false,
    
    // Cache control
    lastUpdate: {
        maestros: null,
        plazas: null,
        // ... etc
    }
};
```

### Actualización del Estado

```javascript
// Patrón de actualización inmutable
function updateMaestros(newMaestros) {
    state.maestros = [...newMaestros];
    state.lastUpdate.maestros = Date.now();
    
    // Notificar cambio
    notifyStateChange('maestros', 'loaded', newMaestros);
}

// Agregar elemento
function addMaestro(maestro) {
    state.maestros = [...state.maestros, maestro];
    notifyStateChange('maestros', 'added', maestro);
}

// Actualizar elemento
function updateMaestro(id, changes) {
    state.maestros = state.maestros.map(m => 
        m.id === id ? { ...m, ...changes } : m
    );
    notifyStateChange('maestros', 'updated', { id, changes });
}
```

### Cache Strategy

```javascript
// api.js - Sistema de cache
async function getMaestros(forceRefresh = false) {
    // Usar cache si existe y no está expirado
    if (!forceRefresh && state.maestros.length > 0) {
        const cacheAge = Date.now() - (state.lastUpdate.maestros || 0);
        if (cacheAge < CACHE_DURATION) {
            return state.maestros;
        }
    }
    
    // Fetch desde servidor
    const data = await apiRequest('maestros', 'GET');
    state.maestros = data;
    state.lastUpdate.maestros = Date.now();
    
    return data;
}
```

---

## Sistema de Autenticación

### Flujo de Autenticación

```
┌──────────────────────────────────────────────────────┐
│ 1. Usuario ingresa credenciales                     │
└────────────────┬─────────────────────────────────────┘
                 ↓
┌──────────────────────────────────────────────────────┐
│ 2. POST /server/auth.php action=login                │
│    { email, password }                               │
└────────────────┬─────────────────────────────────────┘
                 ↓
┌──────────────────────────────────────────────────────┐
│ 3. Backend: Buscar usuario por email                │
│    SELECT * FROM usuarios WHERE email = ?            │
└────────────────┬─────────────────────────────────────┘
                 ↓
┌──────────────────────────────────────────────────────┐
│ 4. Verificar contraseña con password_verify()        │
│    (hash bcrypt almacenado en BD)                    │
└────────────────┬─────────────────────────────────────┘
                 ↓
┌──────────────────────────────────────────────────────┐
│ 5. Si es válido: Crear sesión                       │
│    $_SESSION['user_id'] = $user['id']                │
│    $_SESSION['role'] = $user['role']                 │
└────────────────┬─────────────────────────────────────┘
                 ↓
┌──────────────────────────────────────────────────────┐
│ 6. Retornar datos de usuario + permisos             │
│    {                                                 │
│      id, nombre, email, role,                        │
│      roles_adicionales,                              │
│      permisos_personalizados                         │
│    }                                                 │
└────────────────┬─────────────────────────────────────┘
                 ↓
┌──────────────────────────────────────────────────────┐
│ 7. Frontend: Guardar en state.user                  │
│    Renderizar dashboard según rol                   │
└──────────────────────────────────────────────────────┘
```

### Verificación de Sesión

```php
// Cada request verifica sesión activa
function requireAuth() {
    if (!isset($_SESSION['user_id'])) {
        http_response_code(401);
        echo json_encode(['error' => 'No autorizado']);
        exit;
    }
}

// Verificar permisos específicos
function requirePermission($module, $action) {
    requireAuth();
    
    $user = getUserFromSession();
    if (!hasPermission($user, $module, $action)) {
        http_response_code(403);
        echo json_encode(['error' => 'Sin permisos']);
        exit;
    }
}
```

### Persistencia de Sesión

```javascript
// Frontend verifica sesión al cargar
window.addEventListener('DOMContentLoaded', async () => {
    try {
        const response = await fetch('/server/auth.php?action=session');
        const data = await response.json();
        
        if (data.authenticated) {
            state.user = data.user;
            navigateTo('dashboard');
        } else {
            showLogin();
        }
    } catch (error) {
        showLogin();
    }
});
```

---

## API RESTful

### Estructura de Endpoints

```
Base URL: /server/api.php

GET    /api.php?endpoint=maestros          - Listar todos
GET    /api.php?endpoint=maestros&id=123   - Obtener uno
POST   /api.php?endpoint=maestros          - Crear nuevo
PUT    /api.php?endpoint=maestros&id=123   - Actualizar
DELETE /api.php?endpoint=maestros&id=123   - Eliminar
```

### Formato de Respuestas

#### Respuesta Exitosa
```json
{
    "success": true,
    "data": {
        "id": 123,
        "nombre": "Juan Pérez",
        "email": "juan@uas.edu.mx"
    },
    "message": "Maestro creado exitosamente"
}
```

#### Respuesta con Error
```json
{
    "success": false,
    "error": "El email ya está registrado",
    "code": "DUPLICATE_EMAIL",
    "field": "email"
}
```

### Manejo de Errores

```php
// api.php - Manejo centralizado de errores
try {
    // Operación
    $result = createMaestro($data);
    
    echo json_encode([
        'success' => true,
        'data' => $result
    ]);
    
} catch (PDOException $e) {
    // Error de base de datos
    http_response_code(500);
    
    if (strpos($e->getMessage(), 'Duplicate entry') !== false) {
        echo json_encode([
            'success' => false,
            'error' => 'El registro ya existe',
            'code' => 'DUPLICATE_ENTRY'
        ]);
    } else {
        echo json_encode([
            'success' => false,
            'error' => 'Error en la base de datos'
        ]);
    }
    
} catch (Exception $e) {
    // Error general
    http_response_code(500);
    echo json_encode([
        'success' => false,
        'error' => $e->getMessage()
    ]);
}
```

---

## Base de Datos

### Modelo Entidad-Relación Simplificado

```
┌─────────────┐       ┌──────────────┐       ┌─────────────┐
│  USUARIOS   │───────│   MAESTROS   │───────│   PLAZAS    │
└─────────────┘  1:1  └──────────────┘  N:1  └─────────────┘
                            │
                            │ 1:N
                            ↓
                  ┌──────────────────┐
                  │ CARGA_ACADEMICA  │
                  └──────────────────┘
                       │          │
                    N:1│          │N:1
                       ↓          ↓
              ┌─────────────┐  ┌────────────┐
              │ ASIGNATURAS │  │  PERIODOS  │
              └─────────────┘  └────────────┘
                     │
                  N:1│
                     ↓
              ┌─────────────┐
              │  CARRERAS   │
              └─────────────┘
```

### Normalización

**Forma Normal**: 3NF (Tercera Forma Normal)

- **1NF**: Todos los atributos son atómicos
- **2NF**: No hay dependencias parciales
- **3NF**: No hay dependencias transitivas

### Índices Optimizados

```sql
-- Índices principales
CREATE INDEX idx_maestros_usuario ON maestros(usuario_id);
CREATE INDEX idx_maestros_plaza ON maestros(plaza_id);
CREATE INDEX idx_asignaturas_carrera ON asignaturas(carrera_id);
CREATE INDEX idx_carga_maestro ON carga_academica(maestro_id);
CREATE INDEX idx_carga_periodo ON carga_academica(periodo_id);
CREATE INDEX idx_horarios_maestro ON horarios(maestro_id);
CREATE INDEX idx_horarios_aula ON horarios(aula_id);

-- Índices únicos para integridad
CREATE UNIQUE INDEX idx_usuarios_email ON usuarios(email);
CREATE UNIQUE INDEX idx_periodos_codigo ON periodos_academicos(codigo);
CREATE UNIQUE INDEX idx_carreras_codigo ON carreras(codigo);
```

Para más detalles, ver [DATABASE.md](DATABASE.md)

---

## Seguridad

### Capas de Seguridad

```
┌────────────────────────────────────────┐
│  1. Frontend Validation                │
│     - Formato de datos                 │
│     - Longitud de campos               │
│     - Tipos de datos                   │
└────────────────────────────────────────┘
                  ↓
┌────────────────────────────────────────┐
│  2. Session Validation                 │
│     - Usuario autenticado              │
│     - Sesión válida y activa           │
│     - Token CSRF                       │
└────────────────────────────────────────┘
                  ↓
┌────────────────────────────────────────┐
│  3. Permission Validation              │
│     - Rol autorizado                   │
│     - Permisos específicos             │
│     - Recursos propios                 │
└────────────────────────────────────────┘
                  ↓
┌────────────────────────────────────────┐
│  4. Backend Validation                 │
│     - Sanitización de inputs           │
│     - Validación de negocio            │
│     - Prepared Statements              │
└────────────────────────────────────────┘
                  ↓
┌────────────────────────────────────────┐
│  5. Database Constraints               │
│     - Foreign Keys                     │
│     - Unique Constraints               │
│     - Check Constraints                │
└────────────────────────────────────────┘
```

### Protección contra Vulnerabilidades

#### SQL Injection
```php
// ❌ VULNERABLE
$sql = "SELECT * FROM usuarios WHERE email = '$email'";

// ✅ SEGURO
$stmt = $pdo->prepare("SELECT * FROM usuarios WHERE email = ?");
$stmt->execute([$email]);
```

#### XSS (Cross-Site Scripting)
```php
// ❌ VULNERABLE
echo "<div>$userInput</div>";

// ✅ SEGURO
echo "<div>" . htmlspecialchars($userInput, ENT_QUOTES, 'UTF-8') . "</div>";
```

#### CSRF (Cross-Site Request Forgery)
```php
// Generar token
$_SESSION['csrf_token'] = bin2hex(random_bytes(32));

// Validar token
if (!hash_equals($_SESSION['csrf_token'], $_POST['csrf_token'])) {
    die('Token CSRF inválido');
}
```

#### Password Hashing
```php
// Crear hash
$hash = password_hash($password, PASSWORD_BCRYPT, ['cost' => 12]);

// Verificar
if (password_verify($password, $hash)) {
    // Contraseña correcta
}
```

Para más información, ver [SEGURIDAD.md](../SEGURIDAD.md)

---

## Escalabilidad y Optimización

### Estrategias de Optimización

1. **Cache en Cliente**
   - Estado centralizado reduce peticiones
   - Cache de recursos estáticos

2. **Lazy Loading**
   - Cargar vistas bajo demanda
   - Datos paginados cuando sea necesario

3. **Índices de Base de Datos**
   - Optimización de consultas frecuentes
   - Análisis de planes de ejecución

4. **Compresión**
   - Minificación de JS/CSS (producción)
   - Compresión gzip en servidor

### Preparado para Crecimiento

- **Microservicios**: Endpoints independientes facilitan separación futura
- **API First**: Listo para aplicaciones móviles
- **Modular**: Agregar nuevos módulos sin afectar existentes
- **Stateless**: Sesiones pueden moverse a Redis/Memcached

---

## Diagrama de Componentes Completo

```
┌─────────────────────────────────────────────────────────────┐
│                        FRONTEND                             │
├─────────────────────────────────────────────────────────────┤
│  index.html                                                 │
│    └─ js/                                                   │
│        ├─ main.js (Inicialización)                         │
│        ├─ state.js (Estado global)                         │
│        ├─ api.js (Cliente API)                             │
│        ├─ auth.js (Autenticación)                          │
│        ├─ permissions.js (Control de acceso)               │
│        ├─ ui.js (Utilidades UI)                            │
│        ├─ toast.js (Notificaciones)                        │
│        ├─ components/                                       │
│        │   └─ custom-select.js                             │
│        └─ views/                                            │
│            ├─ dashboard.js                                  │
│            ├─ maestros.js                                   │
│            ├─ plazas.js                                     │
│            ├─ reticula.js                                   │
│            ├─ periodos-academicos.js                        │
│            ├─ carga-academica.js                            │
│            ├─ horarios.js                                   │
│            ├─ perfiles.js                                   │
│            ├─ mi-perfil.js                                  │
│            ├─ configuraciones.js                            │
│            ├─ aulas.js                                      │
│            ├─ carreras.js                                   │
│            ├─ asignaturas.js                                │
│            └─ reportes.js                                   │
└─────────────────────────────────────────────────────────────┘
                              ↓ ↑
                        HTTP/JSON API
                              ↓ ↑
┌─────────────────────────────────────────────────────────────┐
│                        BACKEND                              │
├─────────────────────────────────────────────────────────────┤
│  server/                                                    │
│    ├─ config.php (Configuración DB)                        │
│    ├─ auth.php (Autenticación y sesiones)                  │
│    └─ api.php (Endpoints RESTful)                          │
│        ├─ GET /maestros                                     │
│        ├─ POST /maestros                                    │
│        ├─ PUT /maestros/:id                                 │
│        ├─ DELETE /maestros/:id                              │
│        └─ ... (otros recursos)                              │
└─────────────────────────────────────────────────────────────┘
                              ↓ ↑
                          PDO/MySQL
                              ↓ ↑
┌─────────────────────────────────────────────────────────────┐
│                       DATABASE                              │
├─────────────────────────────────────────────────────────────┤
│  sistema_horarios (MySQL)                                   │
│    ├─ usuarios                                              │
│    ├─ maestros                                              │
│    ├─ plazas                                                │
│    ├─ carreras                                              │
│    ├─ asignaturas                                           │
│    ├─ periodos_academicos                                   │
│    ├─ carga_academica                                       │
│    ├─ horarios                                              │
│    ├─ aulas                                                 │
│    └─ grupos                                                │
└─────────────────────────────────────────────────────────────┘
```

---

## Conclusión

La arquitectura del Sistema de Gestión de Horarios UAS combina simplicidad y potencia, utilizando tecnologías estándar de la web (HTML, CSS, JavaScript, PHP, MySQL) de manera estructurada y escalable.

**Ventajas del diseño actual**:
- ✅ Fácil de mantener y extender
- ✅ Sin dependencias de frameworks complejos
- ✅ Rendimiento óptimo
- ✅ Código limpio y legible
- ✅ Preparado para crecimiento futuro

**Próximas mejoras posibles**:
- TypeScript para mayor seguridad de tipos
- Framework frontend (React/Vue) para UI más compleja
- ORM para abstracción de BD
- Contenedorización con Docker
- CI/CD automatizado

---

**Recursos relacionados**:
- [Manual de Desarrollo](DEVELOPMENT.md)
- [Documentación de API](API.md)
- [Guía de Base de Datos](DATABASE.md)
