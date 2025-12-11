# 🛠️ Guía de Desarrollo

## Tabla de Contenidos
- [Configuración del Entorno](#configuración-del-entorno)
- [Estructura del Proyecto](#estructura-del-proyecto)
- [Convenciones de Código](#convenciones-de-código)
- [Desarrollo Frontend](#desarrollo-frontend)
- [Desarrollo Backend](#desarrollo-backend)
- [Debugging](#debugging)
- [Testing](#testing)
- [Contribución](#contribución)

---

## Configuración del Entorno

### Requisitos

- **XAMPP** 8.0+ (Apache, MySQL, PHP)
- **Git** para control de versiones
- **VS Code** (editor recomendado) con extensiones:
  - PHP Intelephense
  - ESLint
  - MySQL (cweijan.vscode-mysql-client2)
  - Better Comments

### Clonar el Repositorio

```bash
# Clonar
git clone https://github.com/Frankz1997/Sistema-De-Horarios.git

# Mover a htdocs
cd Sistema-De-Horarios
cp -r . C:/xampp/htdocs/sistemauas2
```

### Configurar Base de Datos

```bash
# Crear BD
mysql -u root -e "CREATE DATABASE sistema_horarios CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;"

# Importar esquema
mysql -u root sistema_horarios < database/mysql_schema_final.sql

# Verificar
mysql -u root sistema_horarios -e "SHOW TABLES;"
```

### Configurar PHP

Editar `server/config.php`:
```php
define('DB_HOST', 'localhost');
define('DB_NAME', 'sistema_horarios');
define('DB_USER', 'root');
define('DB_PASS', ''); // Tu contraseña si la hay
```

### Verificar Instalación

```bash
# Iniciar XAMPP
# Abrir en navegador:
http://localhost/sistemauas2

# Probar conexión BD:
http://localhost/sistemauas2/server/test_db.php
```

---

## Estructura del Proyecto

```
sistemauas2/
├── 📁 public/                    # Frontend (accesible públicamente)
│   ├── index.html               # Punto de entrada
│   ├── 📁 css/
│   │   └── style.css            # Estilos globales
│   └── 📁 js/
│       ├── main.js              # Inicialización
│       ├── state.js             # Estado global
│       ├── api.js               # Cliente API
│       ├── auth.js              # Autenticación
│       ├── permissions.js       # Sistema de permisos
│       ├── ui.js                # Utilidades UI
│       ├── toast.js             # Notificaciones
│       ├── 📁 views/            # Vistas modulares
│       │   ├── dashboard.js
│       │   ├── maestros.js
│       │   ├── plazas.js
│       │   └── ...
│       └── 📁 components/       # Componentes reutilizables
│           └── custom-select.js
├── 📁 server/                   # Backend (PHP)
│   ├── api.php                  # API RESTful principal
│   ├── auth.php                 # Autenticación
│   └── config.php               # Configuración DB
├── 📁 database/                 # Scripts SQL
│   ├── mysql_schema_final.sql   # Esquema completo
│   └── backupv2.sql             # Datos de ejemplo
├── 📁 docs/                     # Documentación
└── 📁 scripts/                  # Scripts de utilidad
```

### Convención de Nombres

**Archivos**:
- **JavaScript**: `kebab-case.js` (ej: `periodos-academicos.js`)
- **PHP**: `snake_case.php` (ej: `api.php`, `test_db.php`)
- **CSS**: `kebab-case.css`

**Código**:
- **Variables JS**: `camelCase`
- **Constantes JS**: `UPPER_SNAKE_CASE`
- **Funciones JS**: `camelCase`
- **Funciones PHP**: `snake_case`
- **Clases (si se usan)**: `PascalCase`

---

## Convenciones de Código

### JavaScript

#### Variables y Constantes

```javascript
// ✅ BIEN
const API_BASE_URL = '/server';
let currentView = 'dashboard';
const maestrosList = [];

// ❌ MAL
const apibaseurl = '/server';
let CurrentView = 'dashboard';
```

#### Funciones

```javascript
// ✅ BIEN: Verbos descriptivos
function getMaestros() { }
function createMaestro(data) { }
function updateMaestro(id, changes) { }
function deleteMaestro(id) { }

// Async functions
async function loadMaestros() { }

// Event handlers
function handleSubmit(event) { }
function handleEditClick(maestroId) { }

// ❌ MAL
function maestros() { }
function data() { }
```

#### Comentarios

```javascript
// Comentarios de una línea para explicaciones breves

/**
 * Comentarios JSDoc para funciones importantes
 * @param {number} id - ID del maestro
 * @param {object} changes - Cambios a aplicar
 * @returns {Promise<object>} - Maestro actualizado
 */
async function updateMaestro(id, changes) {
    // Implementación
}

// TODO: Implementar validación
// FIXME: Bug en filtro de fechas
// NOTE: Esta función será deprecada en v3.0
```

#### Estructura de Vistas

```javascript
// Patrón estándar para vistas
const MaestrosView = {
    // Estado local de la vista
    state: {
        filtros: {},
        ordenamiento: 'nombre'
    },
    
    // Renderizado principal
    render(container) {
        container.innerHTML = '';
        this.renderHeader(container);
        this.renderFilters(container);
        this.renderContent(container);
    },
    
    // Métodos de renderizado
    renderHeader(container) { },
    renderFilters(container) { },
    renderContent(container) { },
    
    // Event handlers
    handleCreate() { },
    handleEdit(id) { },
    handleDelete(id) { },
    
    // Utilidades
    filtrarMaestros(maestros) { },
    ordenarMaestros(maestros) { }
};

export default MaestrosView;
```

### PHP

#### Funciones

```php
// ✅ BIEN
function get_maestros($activo = null) { }
function create_maestro($data) { }
function update_maestro($id, $data) { }

// ❌ MAL
function getMaestros() { }
function Maestros() { }
```

#### Estructura de API

```php
// api.php estructura estándar
switch ($endpoint) {
    case 'maestros':
        handle_maestros($method, $data, $params);
        break;
    case 'plazas':
        handle_plazas($method, $data, $params);
        break;
    // ...
}

function handle_maestros($method, $data, $params) {
    requireAuth();
    
    switch($method) {
        case 'GET':
            if (isset($params['id'])) {
                return get_maestro($params['id']);
            }
            return get_maestros();
            
        case 'POST':
            requirePermission('maestros', 'create');
            return create_maestro($data);
            
        case 'PUT':
            requirePermission('maestros', 'edit');
            return update_maestro($params['id'], $data);
            
        case 'DELETE':
            requirePermission('maestros', 'delete');
            return delete_maestro($params['id']);
    }
}
```

#### Respuestas API

```php
// ✅ BIEN: Estructura consistente
function send_response($success, $data = null, $message = null, $code = 200) {
    http_response_code($code);
    echo json_encode([
        'success' => $success,
        'data' => $data,
        'message' => $message
    ]);
    exit;
}

// Uso
send_response(true, $maestro, 'Maestro creado', 201);
send_response(false, null, 'Error al crear maestro', 400);
```

### SQL

#### Queries

```sql
-- ✅ BIEN: Nombres descriptivos, formatted
SELECT 
    m.id,
    m.nombre,
    m.email,
    p.nombre AS plaza_nombre
FROM maestros m
JOIN plazas p ON m.plaza_id = p.id
WHERE m.activo = 1
ORDER BY m.nombre;

-- ❌ MAL: Todo en una línea, sin alias
SELECT * FROM maestros WHERE activo=1;
```

#### Prepared Statements

```php
// ✅ SIEMPRE usar prepared statements
$stmt = $pdo->prepare("SELECT * FROM maestros WHERE email = ?");
$stmt->execute([$email]);

// ❌ NUNCA concatenar directamente (SQL Injection)
$query = "SELECT * FROM maestros WHERE email = '$email'";
```

---

## Desarrollo Frontend

### Crear Nueva Vista

1. **Crear archivo de vista**

`public/js/views/mi-vista.js`:
```javascript
const MiVistaView = {
    state: {
        // Estado local
    },
    
    render(container) {
        container.innerHTML = `
            <div class="view-container">
                <header class="view-header">
                    <h1>Mi Vista</h1>
                </header>
                <div class="view-content">
                    <!-- Contenido -->
                </div>
            </div>
        `;
        
        this.attachEventListeners(container);
    },
    
    attachEventListeners(container) {
        // Event listeners
    }
};

export default MiVistaView;
```

2. **Importar en main.js**

```javascript
import MiVistaView from './views/mi-vista.js';

// En loadView()
case 'mi-vista':
    MiVistaView.render(content);
    break;
```

3. **Agregar al sidebar** (ui.js)

```javascript
const menuItems = [
    // ...
    {
        id: 'mi-vista',
        label: 'Mi Vista',
        icon: 'icon-name',
        module: 'mi-vista',
        action: 'view'
    }
];
```

### Trabajar con el Estado

```javascript
// Leer del estado
const maestros = state.maestros;

// Actualizar el estado (inmutable)
state.maestros = [...state.maestros, nuevoMaestro];

// Notificar cambio
window.dispatchEvent(new CustomEvent('stateChanged', {
    detail: { resource: 'maestros', action: 'added', data: nuevoMaestro }
}));

// Escuchar cambios
window.addEventListener('stateChanged', (e) => {
    const { resource, action, data } = e.detail;
    if (resource === 'maestros') {
        actualizarVista();
    }
});
```

### Hacer Peticiones API

```javascript
// Usando api.js
import { apiRequest } from './api.js';

// GET
const maestros = await apiRequest('maestros', 'GET');

// POST
const nuevoMaestro = await apiRequest('maestros', 'POST', {
    nombre: 'Juan Pérez',
    email: 'juan@uas.edu.mx',
    plaza_id: 1
});

// PUT
const actualizado = await apiRequest('maestros', 'PUT', {
    id: 1,
    nombre: 'Juan Pérez García'
});

// DELETE
await apiRequest('maestros', 'DELETE', { id: 1 });

// Con manejo de errores
try {
    const maestro = await apiRequest('maestros', 'POST', data);
    showToast('Maestro creado exitosamente', 'success');
} catch (error) {
    showToast(error.message || 'Error al crear maestro', 'error');
}
```

### Crear Componentes Reutilizables

`public/js/components/data-table.js`:
```javascript
/**
 * Componente de tabla de datos
 */
class DataTable {
    constructor(container, options) {
        this.container = container;
        this.options = {
            columns: [],
            data: [],
            onEdit: null,
            onDelete: null,
            ...options
        };
    }
    
    render() {
        const table = document.createElement('table');
        table.className = 'data-table';
        
        // Header
        const thead = this.renderHeader();
        table.appendChild(thead);
        
        // Body
        const tbody = this.renderBody();
        table.appendChild(tbody);
        
        this.container.innerHTML = '';
        this.container.appendChild(table);
    }
    
    renderHeader() {
        const thead = document.createElement('thead');
        const tr = document.createElement('tr');
        
        this.options.columns.forEach(col => {
            const th = document.createElement('th');
            th.textContent = col.label;
            tr.appendChild(th);
        });
        
        // Columna de acciones
        const thActions = document.createElement('th');
        thActions.textContent = 'Acciones';
        tr.appendChild(thActions);
        
        thead.appendChild(tr);
        return thead;
    }
    
    renderBody() {
        const tbody = document.createElement('tbody');
        
        this.options.data.forEach(item => {
            const tr = this.renderRow(item);
            tbody.appendChild(tr);
        });
        
        return tbody;
    }
    
    renderRow(item) {
        const tr = document.createElement('tr');
        
        this.options.columns.forEach(col => {
            const td = document.createElement('td');
            td.textContent = item[col.field];
            tr.appendChild(td);
        });
        
        // Botones de acción
        const tdActions = document.createElement('td');
        tdActions.className = 'actions';
        
        if (this.options.onEdit) {
            const btnEdit = document.createElement('button');
            btnEdit.innerHTML = '✏️';
            btnEdit.onclick = () => this.options.onEdit(item);
            tdActions.appendChild(btnEdit);
        }
        
        if (this.options.onDelete) {
            const btnDelete = document.createElement('button');
            btnDelete.innerHTML = '🗑️';
            btnDelete.onclick = () => this.options.onDelete(item);
            tdActions.appendChild(btnDelete);
        }
        
        tr.appendChild(tdActions);
        return tr;
    }
    
    update(newData) {
        this.options.data = newData;
        this.render();
    }
}

export default DataTable;
```

**Uso**:
```javascript
import DataTable from './components/data-table.js';

const table = new DataTable(container, {
    columns: [
        { field: 'nombre', label: 'Nombre' },
        { field: 'email', label: 'Email' },
        { field: 'plaza_nombre', label: 'Plaza' }
    ],
    data: state.maestros,
    onEdit: (maestro) => handleEdit(maestro),
    onDelete: (maestro) => handleDelete(maestro)
});

table.render();
```

---

## Desarrollo Backend

### Crear Nuevo Endpoint

1. **Agregar caso en api.php**

```php
switch ($endpoint) {
    // ... casos existentes
    
    case 'mi_recurso':
        handle_mi_recurso($method, $data, $params);
        break;
}
```

2. **Implementar handler**

```php
function handle_mi_recurso($method, $data, $params) {
    requireAuth();
    
    switch($method) {
        case 'GET':
            requirePermission('mi_recurso', 'view');
            
            if (isset($params['id'])) {
                $item = get_mi_recurso($params['id']);
                send_response(true, $item);
            } else {
                $items = get_mi_recursos($params);
                send_response(true, $items);
            }
            break;
            
        case 'POST':
            requirePermission('mi_recurso', 'create');
            validate_mi_recurso($data);
            $item = create_mi_recurso($data);
            send_response(true, $item, 'Creado exitosamente', 201);
            break;
            
        case 'PUT':
            requirePermission('mi_recurso', 'edit');
            $id = $params['id'];
            validate_mi_recurso($data, $id);
            $item = update_mi_recurso($id, $data);
            send_response(true, $item, 'Actualizado exitosamente');
            break;
            
        case 'DELETE':
            requirePermission('mi_recurso', 'delete');
            delete_mi_recurso($params['id']);
            send_response(true, null, 'Eliminado exitosamente');
            break;
            
        default:
            send_response(false, null, 'Método no permitido', 405);
    }
}
```

3. **Implementar funciones CRUD**

```php
function get_mi_recursos($params = []) {
    global $pdo;
    
    $sql = "SELECT * FROM mi_tabla WHERE 1=1";
    $bindings = [];
    
    // Filtros opcionales
    if (isset($params['activo'])) {
        $sql .= " AND activo = ?";
        $bindings[] = $params['activo'];
    }
    
    $sql .= " ORDER BY nombre";
    
    $stmt = $pdo->prepare($sql);
    $stmt->execute($bindings);
    
    return $stmt->fetchAll(PDO::FETCH_ASSOC);
}

function get_mi_recurso($id) {
    global $pdo;
    
    $stmt = $pdo->prepare("SELECT * FROM mi_tabla WHERE id = ?");
    $stmt->execute([$id]);
    
    $item = $stmt->fetch(PDO::FETCH_ASSOC);
    
    if (!$item) {
        send_response(false, null, 'Recurso no encontrado', 404);
    }
    
    return $item;
}

function create_mi_recurso($data) {
    global $pdo;
    
    $stmt = $pdo->prepare("
        INSERT INTO mi_tabla (nombre, descripcion, activo)
        VALUES (?, ?, ?)
    ");
    
    $stmt->execute([
        $data['nombre'],
        $data['descripcion'] ?? null,
        $data['activo'] ?? 1
    ]);
    
    $id = $pdo->lastInsertId();
    return get_mi_recurso($id);
}

function update_mi_recurso($id, $data) {
    global $pdo;
    
    // Verificar que existe
    get_mi_recurso($id);
    
    $stmt = $pdo->prepare("
        UPDATE mi_tabla 
        SET nombre = ?, descripcion = ?, activo = ?
        WHERE id = ?
    ");
    
    $stmt->execute([
        $data['nombre'],
        $data['descripcion'] ?? null,
        $data['activo'] ?? 1,
        $id
    ]);
    
    return get_mi_recurso($id);
}

function delete_mi_recurso($id) {
    global $pdo;
    
    // Verificar que existe
    get_mi_recurso($id);
    
    // Verificar dependencias
    $stmt = $pdo->prepare("SELECT COUNT(*) FROM tabla_dependiente WHERE mi_recurso_id = ?");
    $stmt->execute([$id]);
    
    if ($stmt->fetchColumn() > 0) {
        send_response(false, null, 'No se puede eliminar, tiene dependencias', 409);
    }
    
    $stmt = $pdo->prepare("DELETE FROM mi_tabla WHERE id = ?");
    $stmt->execute([$id]);
}

function validate_mi_recurso($data, $id = null) {
    $errors = [];
    
    // Validaciones
    if (empty($data['nombre'])) {
        $errors[] = 'El nombre es obligatorio';
    }
    
    // Validar único
    if (!empty($data['codigo'])) {
        global $pdo;
        $sql = "SELECT COUNT(*) FROM mi_tabla WHERE codigo = ?";
        $bindings = [$data['codigo']];
        
        if ($id) {
            $sql .= " AND id != ?";
            $bindings[] = $id;
        }
        
        $stmt = $pdo->prepare($sql);
        $stmt->execute($bindings);
        
        if ($stmt->fetchColumn() > 0) {
            $errors[] = 'El código ya existe';
        }
    }
    
    if (!empty($errors)) {
        send_response(false, null, implode(', ', $errors), 400);
    }
}
```

### Agregar Permisos

1. **En permissions.js** (frontend):

```javascript
const PERMISSIONS = {
    administrador: {
        // ... otros módulos
        'mi_recurso': ['view', 'create', 'edit', 'delete']
    },
    jefe_academico: {
        'mi_recurso': ['view', 'create', 'edit']
    },
    supervisor: {
        'mi_recurso': ['view']
    },
    maestro: {
        // Sin acceso
    }
};
```

2. **En api.php** (backend):

```php
function requirePermission($module, $action) {
    $permissions = [
        'administrador' => ['*' => ['*']],
        'jefe_academico' => [
            'mi_recurso' => ['view', 'create', 'edit']
        ],
        'supervisor' => [
            'mi_recurso' => ['view']
        ],
        'maestro' => []
    ];
    
    // Verificar permiso...
}
```

---

## Debugging

### Frontend

#### Console Logging

```javascript
// Debug específico
console.log('Estado actual:', state);
console.log('Maestros cargados:', state.maestros);

// Con formato
console.table(state.maestros);

// Errores
console.error('Error al cargar:', error);
console.warn('Advertencia: datos incompletos');

// Grupos
console.group('Cargando maestros');
console.log('Petición enviada...');
console.log('Respuesta recibida:', data);
console.groupEnd();
```

#### Breakpoints en VS Code

1. Abrir archivo JS
2. Hacer clic en el margen izquierdo para agregar breakpoint (punto rojo)
3. F5 → "Chrome" → Seleccionar `http://localhost/sistemauas2`
4. Navegar en el navegador hasta activar el breakpoint
5. Usar F10 (step over), F11 (step into), F5 (continue)

#### Chrome DevTools

- **F12**: Abrir DevTools
- **Console**: Ver logs y ejecutar código
- **Sources**: Debuggear con breakpoints
- **Network**: Ver peticiones HTTP
- **Application > Local Storage**: Ver datos guardados

### Backend

#### Error Logging

```php
// Activar errores en desarrollo
error_reporting(E_ALL);
ini_set('display_errors', 1);

// Log personalizado
error_log("Debug: " . print_r($data, true));

// En producción: guardar en archivo
ini_set('log_errors', 1);
ini_set('error_log', __DIR__ . '/errors.log');

---

## Próximas Mejoras y Optimización

- 📱 **Optimización para móviles**: Se recomienda mejorar la responsividad y experiencia en pantallas pequeñas. Actualmente la app está optimizada principalmente para desktop y tablet, por lo que pueden existir detalles en tablas, formularios y navegación en móviles que requieren ajustes futuros.
```

#### Debugging con XDebug

1. **Instalar XDebug** (si no está):
```ini
; php.ini
[XDebug]
zend_extension = "C:/xampp/php/ext/php_xdebug.dll"
xdebug.mode = debug
xdebug.start_with_request = yes
xdebug.client_port = 9003
```

2. **Configurar VS Code**:

`.vscode/launch.json`:
```json
{
    "version": "0.2.0",
    "configurations": [
        {
            "name": "Listen for XDebug",
            "type": "php",
            "request": "launch",
            "port": 9003,
            "pathMappings": {
                "/xampp/htdocs/sistemauas2": "${workspaceFolder}"
            }
        }
    ]
}
```

3. **Usar**:
- Agregar breakpoint en PHP
- F5 en VS Code
- Hacer petición desde navegador
- Debuggear

#### Debugging SQL

```php
// Ver queries ejecutadas
$stmt = $pdo->prepare($sql);
error_log("SQL: " . $sql);
error_log("Params: " . json_encode($params));
$stmt->execute($params);

// Usar explain
$explain = $pdo->query("EXPLAIN " . $sql);
error_log("Query plan: " . print_r($explain->fetchAll(), true));
```

---

## Testing

### Testing Manual

**Checklist para nuevas features:**

- [ ] Crear recurso
- [ ] Listar recursos
- [ ] Editar recurso
- [ ] Eliminar recurso
- [ ] Validaciones funcionan
- [ ] Errores se muestran correctamente
- [ ] Permisos funcionan por rol
- [ ] Responsive en móvil
- [ ] Funciona en Chrome, Firefox, Edge

### Testing de API con curl

```bash
# GET
curl http://localhost/sistemauas2/server/api.php?endpoint=maestros

# POST
curl -X POST http://localhost/sistemauas2/server/api.php?endpoint=maestros \
  -H "Content-Type: application/json" \
  -d '{"nombre":"Test Maestro","email":"test@uas.edu.mx","plaza_id":1}'

# PUT
curl -X PUT "http://localhost/sistemauas2/server/api.php?endpoint=maestros&id=1" \
  -H "Content-Type: application/json" \
  -d '{"nombre":"Test Updated"}'

# DELETE
curl -X DELETE "http://localhost/sistemauas2/server/api.php?endpoint=maestros&id=1"
```

### Testing de Permisos

```javascript
// Script de testing en consola del navegador
async function testPermissions() {
    const roles = ['administrador', 'jefe_academico', 'supervisor', 'maestro'];
    const modules = ['maestros', 'plazas', 'reticula'];
    const actions = ['view', 'create', 'edit', 'delete'];
    
    roles.forEach(role => {
        console.group(`Rol: ${role}`);
        modules.forEach(module => {
            console.log(`${module}:`);
            actions.forEach(action => {
                const hasPermission = hasPermission(role, module, action);
                console.log(`  ${action}: ${hasPermission ? '✅' : '❌'}`);
            });
        });
        console.groupEnd();
    });
}

testPermissions();
```

---

## Contribución

### Workflow de Git

```bash
# 1. Crear rama para feature
git checkout -b feature/nueva-funcionalidad

# 2. Hacer cambios y commits
git add .
git commit -m "feat: agregar módulo de reportes"

# 3. Push a GitHub
git push origin feature/nueva-funcionalidad

# 4. Crear Pull Request en GitHub
# 5. Code review
# 6. Merge a main
```

### Convención de Commits

Usar [Conventional Commits](https://www.conventionalcommits.org/):

```
<tipo>(<scope>): <descripción>

[cuerpo opcional]

[footer opcional]
```

**Tipos**:
- `feat`: Nueva funcionalidad
- `fix`: Corrección de bug
- `docs`: Documentación
- `style`: Formato (sin cambio de código)
- `refactor`: Refactorización
- `test`: Agregar tests
- `chore`: Tareas de mantenimiento

**Ejemplos**:
```bash
git commit -m "feat(maestros): agregar filtro por carrera"
git commit -m "fix(horarios): corregir validación de conflictos"
git commit -m "docs(api): documentar endpoint de reportes"
git commit -m "refactor(ui): extraer componente de tabla"
```

### Code Review Checklist

**Antes de crear PR:**
- [ ] Código sigue convenciones del proyecto
- [ ] No hay console.logs olvidados
- [ ] Funciona en desarrollo local
- [ ] Documentación actualizada (si aplica)
- [ ] Commits tienen mensajes descriptivos

**Al revisar PR:**
- [ ] Código es legible y mantenible
- [ ] No hay vulnerabilidades de seguridad
- [ ] Validaciones adecuadas
- [ ] Manejo de errores correcto
- [ ] Permisos implementados correctamente

---

## Recursos Adicionales

### Documentación del Proyecto
- [README principal](../README.md)
- [Manual de Usuario](USER_MANUAL.md)
- [Arquitectura](ARCHITECTURE.md)
- [API Reference](API.md)
- [Base de Datos](DATABASE.md)
- [Permisos](PERMISSIONS.md)

### Recursos Externos
- [PHP Manual](https://www.php.net/manual/es/)
- [MDN Web Docs](https://developer.mozilla.org/)
- [MySQL Documentation](https://dev.mysql.com/doc/)
- [Git Book](https://git-scm.com/book/es)

---

## Soporte para Desarrolladores

- 💬 **Discusiones**: [GitHub Discussions](https://github.com/Frankz1997/Sistema-De-Horarios/discussions)
- 🐛 **Issues**: [GitHub Issues](https://github.com/Frankz1997/Sistema-De-Horarios/issues)
- 📧 **Email**: dev@informatica.uas.edu.mx

---

<p align="center">
  <strong>¡Feliz Desarrollo! 🚀</strong>
</p>
