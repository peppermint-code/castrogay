# 🔌 API Reference

## Tabla de Contenidos
- [Información General](#información-general)
- [Autenticación](#autenticación)
- [Endpoints](#endpoints)
- [Modelos de Datos](#modelos-de-datos)
- [Códigos de Estado](#códigos-de-estado)
- [Ejemplos de Uso](#ejemplos-de-uso)

---

## Información General

### Base URL
```
http://localhost/sistemauas2/server
```

### Formato de Datos
- **Request**: JSON
- **Response**: JSON
- **Encoding**: UTF-8

### Headers Requeridos
```http
Content-Type: application/json
```

### Autenticación
Todas las peticiones (excepto login) requieren sesión activa mediante cookies PHP.

---

## Autenticación

### POST /auth.php?action=login
Iniciar sesión en el sistema.

**Request:**
```json
{
  "email": "admin@admin.com",
  "password": "123456"
}
```

**Response (200 OK):**
```json
{
  "success": true,
  "user": {
    "id": 1,
    "nombre": "Administrador",
    "email": "admin@admin.com",
    "role": "administrador",
    "roles_adicionales": [],
    "permisos_personalizados": {}
  }
}
```

**Response (401 Unauthorized):**
```json
{
  "success": false,
  "error": "Credenciales inválidas"
}
```

### POST /auth.php?action=logout
Cerrar sesión.

**Response (200 OK):**
```json
{
  "success": true,
  "message": "Sesión cerrada exitosamente"
}
```

### GET /auth.php?action=session
Verificar sesión activa.

**Response (200 OK):**
```json
{
  "authenticated": true,
  "user": {
    "id": 1,
    "nombre": "Administrador",
    "email": "admin@uas.edu.mx",
    "role": "administrador"
  }
}
```

**Response (401 Unauthorized):**
```json
{
  "authenticated": false
}
```

---

## Endpoints

### Maestros

#### GET /api.php?endpoint=maestros
Listar todos los maestros.

**Query Parameters:**
- `activo` (opcional): `1` para activos, `0` para inactivos
- `plaza_id` (opcional): Filtrar por ID de plaza

**Response (200 OK):**
```json
{
  "success": true,
  "data": [
    {
      "id": 1,
      "nombre": "Juan Pérez García",
      "email": "juan.perez@uas.edu.mx",
      "telefono": "6691234567",
      "plaza_id": 1,
      "plaza_nombre": "Tiempo Completo",
      "plaza_horas_base": 40,
      "usuario_id": 5,
      "activo": 1,
      "carrera_id": 2,
      "horas_asignadas": 32,
      "created_at": "2024-01-15T10:30:00Z"
    }
  ]
}
```

#### GET /api.php?endpoint=maestros&id={id}
Obtener un maestro específico.

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "id": 1,
    "nombre": "Juan Pérez García",
    "email": "juan.perez@uas.edu.mx",
    "telefono": "6691234567",
    "plaza_id": 1,
    "usuario_id": 5,
    "activo": 1,
    "carrera_id": 2
  }
}
```

**Response (404 Not Found):**
```json
{
  "success": false,
  "error": "Maestro no encontrado"
}
```

#### POST /api.php?endpoint=maestros
Crear un nuevo maestro.

**Request:**
```json
{
  "nombre": "Juan Pérez García",
  "email": "juan.perez@uas.edu.mx",
  "telefono": "6691234567",
  "plaza_id": 1,
  "carrera_id": 2,
  "activo": 1
}
```

**Response (201 Created):**
```json
{
  "success": true,
  "data": {
    "id": 10,
    "nombre": "Juan Pérez García",
    "email": "juan.perez@uas.edu.mx"
  },
  "message": "Maestro creado exitosamente"
}
```

**Response (400 Bad Request):**
```json
{
  "success": false,
  "error": "El email ya está registrado",
  "code": "DUPLICATE_EMAIL"
}
```

#### PUT /api.php?endpoint=maestros&id={id}
Actualizar un maestro.

**Request:**
```json
{
  "nombre": "Juan Pérez García",
  "telefono": "6691234568",
  "activo": 1
}
```

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "id": 1,
    "nombre": "Juan Pérez García",
    "telefono": "6691234568"
  },
  "message": "Maestro actualizado exitosamente"
}
```

#### DELETE /api.php?endpoint=maestros&id={id}
Eliminar un maestro.

**Response (200 OK):**
```json
{
  "success": true,
  "message": "Maestro eliminado exitosamente"
}
```

**Response (409 Conflict):**
```json
{
  "success": false,
  "error": "El maestro tiene carga académica asignada y no puede ser eliminado",
  "code": "HAS_DEPENDENCIES"
}
```

---

### Plazas

#### GET /api.php?endpoint=plazas
Listar todas las plazas.

**Response (200 OK):**
```json
{
  "success": true,
  "data": [
    {
      "id": 1,
      "nombre": "Tiempo Completo",
      "codigo": "TC",
      "horas_semanales": 40,
      "descripcion": "Plaza de tiempo completo",
      "activo": 1,
      "num_maestros": 15,
      "created_at": "2024-01-01T00:00:00Z"
    }
  ]
}
```

#### POST /api.php?endpoint=plazas
Crear nueva plaza.

**Request:**
```json
{
  "nombre": "Medio Tiempo",
  "codigo": "MT",
  "horas_semanales": 20,
  "descripcion": "Plaza de medio tiempo",
  "activo": 1
}
```

**Response (201 Created):**
```json
{
  "success": true,
  "data": {
    "id": 5,
    "nombre": "Medio Tiempo",
    "codigo": "MT"
  },
  "message": "Plaza creada exitosamente"
}
```

---

### Carreras

#### GET /api.php?endpoint=carreras
Listar todas las carreras.

**Response (200 OK):**
```json
{
  "success": true,
  "data": [
    {
      "id": 1,
      "nombre": "Ingeniería en Software",
      "codigo": "ISW",
      "plan_estudios": "2020",
      "duracion_semestres": 8,
      "modalidad": "Escolarizado",
      "activo": 1,
      "num_asignaturas": 45,
      "created_at": "2024-01-01T00:00:00Z"
    }
  ]
}
```

#### POST /api.php?endpoint=carreras
Crear nueva carrera.

**Request:**
```json
{
  "nombre": "Ingeniería en Software",
  "codigo": "ISW",
  "plan_estudios": "2020",
  "duracion_semestres": 8,
  "modalidad": "Escolarizado",
  "activo": 1
}
```

---

### Asignaturas

#### GET /api.php?endpoint=asignaturas
Listar asignaturas.

**Query Parameters:**
- `carrera_id` (opcional): Filtrar por carrera
- `semestre` (opcional): Filtrar por semestre

**Response (200 OK):**
```json
{
  "success": true,
  "data": [
    {
      "id": 1,
      "nombre": "Programación I",
      "codigo": "PROG-101",
      "carrera_id": 1,
      "carrera_nombre": "Ingeniería en Software",
      "semestre": 1,
      "creditos": 6,
      "horas_semanales": 4,
      "tipo": "Obligatoria",
      "modalidad": "Presencial",
      "activo": 1
    }
  ]
}
```

#### POST /api.php?endpoint=asignaturas
Crear nueva asignatura.

**Request:**
```json
{
  "nombre": "Programación I",
  "codigo": "PROG-101",
  "carrera_id": 1,
  "semestre": 1,
  "creditos": 6,
  "horas_semanales": 4,
  "tipo": "Obligatoria",
  "modalidad": "Presencial",
  "activo": 1
}
```

---

### Períodos Académicos

#### GET /api.php?endpoint=periodos
Listar períodos académicos.

**Query Parameters:**
- `activo` (opcional): `1` para período activo

**Response (200 OK):**
```json
{
  "success": true,
  "data": [
    {
      "id": 1,
      "nombre": "Enero-Junio 2025",
      "codigo": "2025-1",
      "fecha_inicio": "2025-01-15",
      "fecha_fin": "2025-06-15",
      "activo": 1,
      "created_at": "2024-12-01T00:00:00Z"
    }
  ]
}
```

#### POST /api.php?endpoint=periodos
Crear nuevo período.

**Request:**
```json
{
  "nombre": "Enero-Junio 2025",
  "codigo": "2025-1",
  "fecha_inicio": "2025-01-15",
  "fecha_fin": "2025-06-15",
  "activo": 1
}
```

**Validaciones:**
- `codigo` debe ser único
- `fecha_fin` debe ser mayor que `fecha_inicio`
- Solo un período puede estar activo (se desactivan los demás automáticamente)

---

### Carga Académica

#### GET /api.php?endpoint=carga_academica
Listar asignaciones de carga.

**Query Parameters:**
- `periodo_id` (opcional): Filtrar por período
- `maestro_id` (opcional): Filtrar por maestro
- `carrera_id` (opcional): Filtrar por carrera

**Response (200 OK):**
```json
{
  "success": true,
  "data": [
    {
      "id": 1,
      "periodo_id": 1,
      "periodo_nombre": "Enero-Junio 2025",
      "maestro_id": 1,
      "maestro_nombre": "Juan Pérez García",
      "asignatura_id": 1,
      "asignatura_nombre": "Programación I",
      "asignatura_codigo": "PROG-101",
      "carrera_id": 1,
      "carrera_nombre": "Ingeniería en Software",
      "grupo": "A",
      "horas_semanales": 4,
      "created_at": "2025-01-10T00:00:00Z"
    }
  ]
}
```

#### POST /api.php?endpoint=carga_academica
Crear nueva asignación.

**Request:**
```json
{
  "periodo_id": 1,
  "maestro_id": 1,
  "asignatura_id": 1,
  "grupo": "A"
}
```

**Response (201 Created):**
```json
{
  "success": true,
  "data": {
    "id": 10,
    "maestro_nombre": "Juan Pérez García",
    "asignatura_nombre": "Programación I",
    "grupo": "A",
    "horas_semanales": 4
  },
  "message": "Carga académica asignada exitosamente"
}
```

**Response (400 Bad Request):**
```json
{
  "success": false,
  "error": "El maestro ya tiene asignada esta materia en el mismo período",
  "code": "DUPLICATE_ASSIGNMENT"
}
```

---

### Horarios

#### GET /api.php?endpoint=horarios
Listar horarios.

**Query Parameters:**
- `periodo_id` (opcional): Filtrar por período
- `maestro_id` (opcional): Filtrar por maestro
- `aula_id` (opcional): Filtrar por aula
- `grupo_id` (opcional): Filtrar por grupo

**Response (200 OK):**
```json
{
  "success": true,
  "data": [
    {
      "id": 1,
      "periodo_id": 1,
      "carga_academica_id": 1,
      "maestro_nombre": "Juan Pérez García",
      "asignatura_nombre": "Programación I",
      "grupo": "A",
      "dia": "Lunes",
      "hora_inicio": "07:00:00",
      "hora_fin": "09:00:00",
      "aula_id": 1,
      "aula_nombre": "A-101",
      "created_at": "2025-01-15T00:00:00Z"
    }
  ]
}
```

#### POST /api.php?endpoint=horarios
Crear nuevo bloque de horario.

**Request:**
```json
{
  "periodo_id": 1,
  "carga_academica_id": 1,
  "dia": "Lunes",
  "hora_inicio": "07:00",
  "hora_fin": "09:00",
  "aula_id": 1
}
```

**Validaciones automáticas:**
- Verificar conflicto de maestro (no puede estar en dos lugares)
- Verificar conflicto de aula (no puede tener dos clases)
- Verificar conflicto de grupo (no puede tener dos materias)

**Response (201 Created):**
```json
{
  "success": true,
  "data": {
    "id": 10,
    "dia": "Lunes",
    "hora_inicio": "07:00:00",
    "hora_fin": "09:00:00"
  },
  "message": "Horario creado exitosamente"
}
```

**Response (409 Conflict):**
```json
{
  "success": false,
  "error": "Conflicto de horario: El maestro Juan Pérez ya tiene clase de 07:00 a 09:00 el lunes",
  "code": "SCHEDULE_CONFLICT",
  "conflict_type": "maestro"
}
```

---

### Usuarios

#### GET /api.php?endpoint=usuarios
Listar usuarios del sistema.

**Response (200 OK):**
```json
{
  "success": true,
  "data": [
    {
      "id": 1,
      "nombre": "Administrador Sistema",
      "email": "admin@uas.edu.mx",
      "role": "administrador",
      "roles_adicionales": [],
      "permisos_personalizados": {},
      "maestro_id": null,
      "activo": 1,
      "created_at": "2024-01-01T00:00:00Z"
    }
  ]
}
```

#### POST /api.php?endpoint=usuarios
Crear nuevo usuario.

**Request:**
```json
{
  "nombre": "María López",
  "email": "maria@uas.edu.mx",
  "password": "password123",
  "role": "maestro",
  "maestro_id": 5,
  "activo": 1
}
```

**Response (201 Created):**
```json
{
  "success": true,
  "data": {
    "id": 10,
    "nombre": "María López",
    "email": "maria@uas.edu.mx",
    "role": "maestro"
  },
  "message": "Usuario creado exitosamente"
}
```

#### PUT /api.php?endpoint=usuarios&id={id}
Actualizar permisos de usuario.

**Request:**
```json
{
  "roles_adicionales": ["supervisor"],
  "permisos_personalizados": {
    "maestros": ["view", "create", "edit"],
    "horarios": ["view", "edit"]
  }
}
```

---

### Aulas

#### GET /api.php?endpoint=aulas
Listar aulas.

**Response (200 OK):**
```json
{
  "success": true,
  "data": [
    {
      "id": 1,
      "nombre": "A-101",
      "edificio": "Edificio A",
      "capacidad": 35,
      "tipo": "Aula",
      "equipamiento": "Proyector, Pizarra inteligente",
      "activo": 1
    }
  ]
}
```

---

### Grupos

#### GET /api.php?endpoint=grupos
Listar grupos.

**Response (200 OK):**
```json
{
  "success": true,
  "data": [
    {
      "id": 1,
      "identificador": "A",
      "carrera_id": 1,
      "carrera_nombre": "Ingeniería en Software",
      "semestre": 1,
      "turno": "Matutino",
      "num_alumnos": 30,
      "activo": 1
    }
  ]
}
```

---

## Modelos de Datos

### Usuario
```typescript
{
  id: number,
  nombre: string,
  email: string,
  password: string (hashed),
  role: "administrador" | "jefe_academico" | "supervisor" | "maestro",
  roles_adicionales: string[] | null,
  permisos_personalizados: object | null,
  maestro_id: number | null,
  activo: 0 | 1,
  created_at: datetime,
  updated_at: datetime
}
```

### Maestro
```typescript
{
  id: number,
  nombre: string,
  email: string,
  telefono: string | null,
  plaza_id: number,
  usuario_id: number | null,
  activo: 0 | 1,
  carrera_id: number | null,
  created_at: datetime,
  updated_at: datetime
}
```

### Plaza
```typescript
{
  id: number,
  nombre: string,
  codigo: string,
  horas_semanales: number,
  descripcion: string | null,
  activo: 0 | 1,
  created_at: datetime
}
```

### Carrera
```typescript
{
  id: number,
  nombre: string,
  codigo: string (unique),
  plan_estudios: string,
  duracion_semestres: number,
  modalidad: "Escolarizado" | "Mixto" | "Virtual",
  activo: 0 | 1,
  created_at: datetime
}
```

### Asignatura
```typescript
{
  id: number,
  nombre: string,
  codigo: string,
  carrera_id: number,
  semestre: number,
  creditos: number,
  horas_semanales: number,
  tipo: "Obligatoria" | "Optativa",
  modalidad: "Presencial" | "Virtual" | "Mixta",
  activo: 0 | 1,
  created_at: datetime
}
```

### Período Académico
```typescript
{
  id: number,
  nombre: string,
  codigo: string (unique),
  fecha_inicio: date,
  fecha_fin: date,
  activo: 0 | 1,
  created_at: datetime
}
```

### Carga Académica
```typescript
{
  id: number,
  periodo_id: number,
  maestro_id: number,
  asignatura_id: number,
  grupo: string,
  created_at: datetime
}
```

### Horario
```typescript
{
  id: number,
  periodo_id: number,
  carga_academica_id: number,
  dia: "Lunes" | "Martes" | "Miércoles" | "Jueves" | "Viernes" | "Sábado",
  hora_inicio: time,
  hora_fin: time,
  aula_id: number,
  created_at: datetime
}
```

---

## Códigos de Estado

### 2xx Success
- **200 OK**: Petición exitosa
- **201 Created**: Recurso creado exitosamente
- **204 No Content**: Petición exitosa sin contenido de respuesta

### 4xx Client Errors
- **400 Bad Request**: Datos de entrada inválidos
- **401 Unauthorized**: No autenticado (sesión inválida)
- **403 Forbidden**: Sin permisos para esta acción
- **404 Not Found**: Recurso no encontrado
- **409 Conflict**: Conflicto con estado actual (duplicado, dependencias)

### 5xx Server Errors
- **500 Internal Server Error**: Error del servidor
- **503 Service Unavailable**: Servicio temporalmente no disponible

---

## Ejemplos de Uso

### JavaScript (Fetch API)

```javascript
// Login
async function login(email, password) {
  const response = await fetch('/server/auth.php?action=login', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    credentials: 'include', // Importante para cookies de sesión
    body: JSON.stringify({ email, password })
  });
  
  const data = await response.json();
  if (data.success) {
    console.log('Usuario:', data.user);
  }
  return data;
}

// Obtener maestros
async function getMaestros() {
  const response = await fetch('/server/api.php?endpoint=maestros', {
    credentials: 'include'
  });
  
  const data = await response.json();
  return data.data; // Array de maestros
}

// Crear maestro
async function createMaestro(maestroData) {
  const response = await fetch('/server/api.php?endpoint=maestros', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    credentials: 'include',
    body: JSON.stringify(maestroData)
  });
  
  const data = await response.json();
  if (!data.success) {
    throw new Error(data.error);
  }
  return data.data;
}

// Actualizar maestro
async function updateMaestro(id, changes) {
  const response = await fetch(`/server/api.php?endpoint=maestros&id=${id}`, {
    method: 'PUT',
    headers: { 'Content-Type': 'application/json' },
    credentials: 'include',
    body: JSON.stringify(changes)
  });
  
  return await response.json();
}

// Eliminar maestro
async function deleteMaestro(id) {
  const response = await fetch(`/server/api.php?endpoint=maestros&id=${id}`, {
    method: 'DELETE',
    credentials: 'include'
  });
  
  return await response.json();
}

// Crear horario con validación de conflictos
async function createHorario(horarioData) {
  try {
    const response = await fetch('/server/api.php?endpoint=horarios', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      credentials: 'include',
      body: JSON.stringify(horarioData)
    });
    
    const data = await response.json();
    
    if (!data.success && data.code === 'SCHEDULE_CONFLICT') {
      console.error('Conflicto de horario:', data.error);
      alert(`No se puede crear el horario: ${data.error}`);
      return null;
    }
    
    return data.data;
  } catch (error) {
    console.error('Error:', error);
    throw error;
  }
}
```

### PHP (cURL)

```php
<?php
// Cliente API en PHP

class SistemaHorariosAPI {
    private $baseUrl = 'http://localhost/sistemauas2/server';
    private $sessionId = null;
    
    public function login($email, $password) {
        $response = $this->request('POST', '/auth.php?action=login', [
            'email' => $email,
            'password' => $password
        ]);
        
        if ($response['success']) {
            // Guardar cookie de sesión
            $this->sessionId = $_COOKIE['PHPSESSID'] ?? null;
        }
        
        return $response;
    }
    
    public function getMaestros($filters = []) {
        $query = http_build_query($filters);
        return $this->request('GET', "/api.php?endpoint=maestros&$query");
    }
    
    public function createMaestro($data) {
        return $this->request('POST', '/api.php?endpoint=maestros', $data);
    }
    
    private function request($method, $endpoint, $data = null) {
        $ch = curl_init($this->baseUrl . $endpoint);
        
        curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
        curl_setopt($ch, CURLOPT_CUSTOMREQUEST, $method);
        
        if ($data) {
            curl_setopt($ch, CURLOPT_POSTFIELDS, json_encode($data));
            curl_setopt($ch, CURLOPT_HTTPHEADER, [
                'Content-Type: application/json'
            ]);
        }
        
        if ($this->sessionId) {
            curl_setopt($ch, CURLOPT_COOKIE, "PHPSESSID=$this->sessionId");
        }
        
        $response = curl_exec($ch);
        curl_close($ch);
        
        return json_decode($response, true);
    }
}

// Uso
$api = new SistemaHorariosAPI();
$api->login('admin@uas.edu.mx', 'admin123');

$maestros = $api->getMaestros(['activo' => 1]);
foreach ($maestros['data'] as $maestro) {
    echo $maestro['nombre'] . "\n";
}
```

---

## Manejo de Errores

### Estructura de Error
```json
{
  "success": false,
  "error": "Mensaje de error legible",
  "code": "ERROR_CODE",
  "field": "campo_problematico",
  "details": {}
}
```

### Códigos de Error Comunes

| Código | Descripción |
|--------|-------------|
| `UNAUTHORIZED` | No autenticado |
| `FORBIDDEN` | Sin permisos |
| `NOT_FOUND` | Recurso no encontrado |
| `DUPLICATE_EMAIL` | Email ya registrado |
| `DUPLICATE_ENTRY` | Registro duplicado |
| `DUPLICATE_CODE` | Código ya existe |
| `INVALID_DATA` | Datos inválidos |
| `SCHEDULE_CONFLICT` | Conflicto de horario |
| `HAS_DEPENDENCIES` | No se puede eliminar (tiene dependencias) |
| `VALIDATION_ERROR` | Error de validación |
| `DATABASE_ERROR` | Error de base de datos |

---

## Rate Limiting

Actualmente no hay límite de peticiones implementado. En producción se recomienda:
- **100 peticiones por minuto** por IP
- **1000 peticiones por hora** por usuario autenticado

---

## Versionado

La API actualmente no tiene versionado. Cambios futuros se documentarán aquí.

**Versión actual**: 2.0.0

---

## Soporte

Para dudas sobre la API:
- 📧 Email: soporte@informatica.uas.edu.mx
- 🐛 Issues: [GitHub Issues](https://github.com/Frankz1997/Sistema-De-Horarios/issues)
- 📖 Docs: [Documentación completa](../README.md)

---

## Changelog

### 2.0.0 (2025-01-05)
- Sistema de permisos personalizados
- Roles adicionales por usuario
- Validación mejorada de horarios
- Endpoints de reportes

### 1.0.0 (2024-06-01)
- Versión inicial
- CRUD completo de recursos
- Autenticación con sesiones
- Validación de conflictos de horarios
