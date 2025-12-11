# 🗄️ Documentación de Base de Datos

## Tabla de Contenidos
- [Visión General](#visión-general)
- [Diagrama Entidad-Relación](#diagrama-entidad-relación)
- [Esquema de Tablas](#esquema-de-tablas)
- [Relaciones](#relaciones)
- [Índices](#índices)
- [Triggers y Procedimientos](#triggers-y-procedimientos)
- [Consultas Comunes](#consultas-comunes)
- [Mantenimiento](#mantenimiento)

---

## Visión General

### Información General
- **Motor**: MySQL 8.0+
- **Codificación**: UTF-8 (utf8mb4)
- **Cotejamiento**: utf8mb4_general_ci
- **Tamaño aproximado**: ~10 MB (datos de ejemplo)
- **Nombre de BD**: `sistema_horarios`

### Principios de Diseño
- **Normalización**: Tercera Forma Normal (3NF)
- **Integridad Referencial**: Foreign Keys con CASCADE
- **Auditoría**: Timestamps (created_at, updated_at)
- **Soft Deletes**: Campos `activo` en lugar de DELETE físico

---

## Diagrama Entidad-Relación

```
┌──────────────┐       ┌──────────────┐       ┌──────────────┐
│   USUARIOS   │───────│   MAESTROS   │───────│    PLAZAS    │
│              │  1:1  │              │  N:1  │              │
│ - id         │       │ - id         │       │ - id         │
│ - nombre     │       │ - nombre     │       │ - nombre     │
│ - email      │       │ - email      │       │ - codigo     │
│ - password   │       │ - telefono   │       │ - horas_sem  │
│ - role       │       │ - plaza_id   │       └──────────────┘
│ - permisos   │       │ - usuario_id │
└──────────────┘       │ - carrera_id │
                       └──────────────┘
                              │
                              │ N:1
                              ↓
                       ┌──────────────┐
                       │   CARRERAS   │
                       │              │
                       │ - id         │
                       │ - nombre     │
                       │ - codigo     │
                       │ - plan       │
                       └──────────────┘
                              │
                              │ 1:N
                              ↓
                       ┌──────────────┐
                       │ ASIGNATURAS  │
                       │              │
                       │ - id         │
                       │ - nombre     │
                       │ - codigo     │
                       │ - semestre   │
                       │ - creditos   │
                       │ - horas_sem  │
                       └──────────────┘
                              │
                              │ N:1
                              ↓
┌──────────────┐       ┌──────────────┐       ┌──────────────┐
│   PERIODOS   │───────│    CARGA     │───────│   MAESTROS   │
│              │  1:N  │  ACADEMICA   │  N:1  │              │
│ - id         │       │              │       └──────────────┘
│ - nombre     │       │ - id         │
│ - codigo     │       │ - periodo_id │
│ - fecha_ini  │       │ - maestro_id │
│ - fecha_fin  │       │ - asign_id   │
│ - activo     │       │ - grupo      │
└──────────────┘       └──────────────┘
                              │
                              │ 1:N
                              ↓
                       ┌──────────────┐
                       │   HORARIOS   │       ┌──────────────┐
                       │              │───────│    AULAS     │
                       │ - id         │  N:1  │              │
                       │ - carga_id   │       │ - id         │
                       │ - dia        │       │ - nombre     │
                       │ - hora_ini   │       │ - edificio   │
                       │ - hora_fin   │       │ - capacidad  │
                       │ - aula_id    │       └──────────────┘
                       └──────────────┘
```

---

## Esquema de Tablas

### usuarios

Usuarios del sistema con autenticación y permisos.

```sql
CREATE TABLE usuarios (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(255) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    role ENUM('administrador', 'jefe_academico', 'supervisor', 'maestro') NOT NULL DEFAULT 'maestro',
    roles_adicionales JSON DEFAULT NULL,
    permisos_personalizados JSON DEFAULT NULL,
    maestro_id INT DEFAULT NULL,
    activo TINYINT(1) DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    INDEX idx_email (email),
    INDEX idx_role (role),
    INDEX idx_maestro (maestro_id),
    FOREIGN KEY (maestro_id) REFERENCES maestros(id) ON DELETE SET NULL
);
```

**Campos**:
- `id`: Identificador único
- `nombre`: Nombre completo del usuario
- `email`: Correo electrónico (único, usado para login)
- `password`: Contraseña hasheada (bcrypt)
- `role`: Rol principal del usuario
- `roles_adicionales`: JSON array de roles extra
- `permisos_personalizados`: JSON object con permisos específicos
- `maestro_id`: Vínculo a registro de maestro (si aplica)
- `activo`: Estado del usuario (1=activo, 0=inactivo)

### plazas

Tipos de contratación docente.

```sql
CREATE TABLE plazas (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    codigo VARCHAR(20) NOT NULL UNIQUE,
    horas_semanales INT NOT NULL,
    descripcion TEXT,
    activo TINYINT(1) DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    INDEX idx_codigo (codigo),
    INDEX idx_activo (activo)
);
```

**Ejemplos de plazas**:
- TC (Tiempo Completo): 40 horas
- MT (Medio Tiempo): 20 horas
- PA (Por Asignatura): Variable

### maestros

Personal docente de la institución.

```sql
CREATE TABLE maestros (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(255) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    telefono VARCHAR(20),
    plaza_id INT NOT NULL,
    usuario_id INT DEFAULT NULL,
    activo TINYINT(1) DEFAULT 1,
    carrera_id INT DEFAULT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    INDEX idx_email (email),
    INDEX idx_plaza (plaza_id),
    INDEX idx_usuario (usuario_id),
    INDEX idx_carrera (carrera_id),
    INDEX idx_activo (activo),
    
    FOREIGN KEY (plaza_id) REFERENCES plazas(id) ON DELETE RESTRICT,
    FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE SET NULL,
    FOREIGN KEY (carrera_id) REFERENCES carreras(id) ON DELETE SET NULL
);
```

**Campos**:
- `plaza_id`: Tipo de contratación (RESTRICT: no se puede eliminar plaza con maestros)
- `usuario_id`: Vínculo a cuenta de usuario (opcional, SET NULL si se elimina usuario)
- `carrera_id`: Carrera de adscripción principal

### carreras

Programas académicos ofrecidos.

```sql
CREATE TABLE carreras (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(255) NOT NULL,
    codigo VARCHAR(20) NOT NULL UNIQUE,
    plan_estudios VARCHAR(50) NOT NULL,
    duracion_semestres INT NOT NULL DEFAULT 8,
    modalidad ENUM('Escolarizado', 'Mixto', 'Virtual') DEFAULT 'Escolarizado',
    activo TINYINT(1) DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    INDEX idx_codigo (codigo),
    INDEX idx_activo (activo)
);
```

**Campos**:
- `codigo`: Código único de la carrera (ej: "ISW", "ITI")
- `plan_estudios`: Año del plan (ej: "2020", "2018")
- `duracion_semestres`: Semestres del programa (típicamente 8 o 9)
- `modalidad`: Forma de impartición

### asignaturas

Materias del plan de estudios.

```sql
CREATE TABLE asignaturas (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(255) NOT NULL,
    codigo VARCHAR(50) NOT NULL,
    carrera_id INT NOT NULL,
    semestre INT NOT NULL,
    creditos INT NOT NULL,
    horas_semanales INT NOT NULL,
    tipo ENUM('Obligatoria', 'Optativa') DEFAULT 'Obligatoria',
    modalidad ENUM('Presencial', 'Virtual', 'Mixta') DEFAULT 'Presencial',
    activo TINYINT(1) DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    INDEX idx_carrera (carrera_id),
    INDEX idx_semestre (semestre),
    INDEX idx_codigo (codigo),
    INDEX idx_activo (activo),
    
    UNIQUE KEY unique_asignatura (carrera_id, codigo),
    FOREIGN KEY (carrera_id) REFERENCES carreras(id) ON DELETE CASCADE
);
```

**Campos**:
- `carrera_id`: Carrera a la que pertenece (CASCADE: se eliminan si se elimina carrera)
- `semestre`: Semestre recomendado (1-12)
- `creditos`: Créditos académicos
- `horas_semanales`: Horas de clase por semana
- `tipo`: Obligatoria u Optativa
- `modalidad`: Forma de impartición

### periodos_academicos

Ciclos escolares (semestres).

```sql
CREATE TABLE periodos_academicos (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    codigo VARCHAR(20) NOT NULL UNIQUE,
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE NOT NULL,
    activo TINYINT(1) DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    INDEX idx_codigo (codigo),
    INDEX idx_activo (activo),
    INDEX idx_fechas (fecha_inicio, fecha_fin),
    
    CHECK (fecha_fin > fecha_inicio)
);
```

**Campos**:
- `codigo`: Código único (ej: "2025-1", "2024-2")
- `activo`: Solo un período puede estar activo a la vez
- **Constraint**: fecha_fin debe ser mayor que fecha_inicio

### carga_academica

Asignaciones de materias a maestros.

```sql
CREATE TABLE carga_academica (
    id INT AUTO_INCREMENT PRIMARY KEY,
    periodo_id INT NOT NULL,
    maestro_id INT NOT NULL,
    asignatura_id INT NOT NULL,
    grupo VARCHAR(10) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    INDEX idx_periodo (periodo_id),
    INDEX idx_maestro (maestro_id),
    INDEX idx_asignatura (asignatura_id),
    
    UNIQUE KEY unique_asignacion (periodo_id, maestro_id, asignatura_id, grupo),
    
    FOREIGN KEY (periodo_id) REFERENCES periodos_academicos(id) ON DELETE CASCADE,
    FOREIGN KEY (maestro_id) REFERENCES maestros(id) ON DELETE CASCADE,
    FOREIGN KEY (asignatura_id) REFERENCES asignaturas(id) ON DELETE CASCADE
);
```

**Campos**:
- `grupo`: Identificador del grupo (ej: "A", "B", "1", "2")
- **Constraint unique**: No duplicados de (período, maestro, asignatura, grupo)
- **CASCADE**: Si se elimina período/maestro/asignatura, se eliminan asignaciones

### aulas

Espacios físicos para impartir clases.

```sql
CREATE TABLE aulas (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    edificio VARCHAR(100) NOT NULL,
    capacidad INT NOT NULL DEFAULT 30,
    tipo ENUM('Aula', 'Laboratorio', 'Auditorio', 'Taller') DEFAULT 'Aula',
    equipamiento TEXT,
    activo TINYINT(1) DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    INDEX idx_edificio (edificio),
    INDEX idx_tipo (tipo),
    INDEX idx_activo (activo),
    
    UNIQUE KEY unique_aula (edificio, nombre)
);
```

**Campos**:
- `nombre`: Número o nombre del aula (ej: "101", "Lab-3")
- `edificio`: Edificio donde se ubica
- `capacidad`: Número de alumnos
- `tipo`: Clasificación del espacio
- `equipamiento`: Descripción de recursos disponibles

### grupos

Secciones de alumnos.

```sql
CREATE TABLE grupos (
    id INT AUTO_INCREMENT PRIMARY KEY,
    identificador VARCHAR(10) NOT NULL,
    carrera_id INT NOT NULL,
    semestre INT NOT NULL,
    turno ENUM('Matutino', 'Vespertino', 'Mixto') DEFAULT 'Matutino',
    num_alumnos INT DEFAULT 0,
    activo TINYINT(1) DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    INDEX idx_carrera (carrera_id),
    INDEX idx_semestre (semestre),
    INDEX idx_activo (activo),
    
    UNIQUE KEY unique_grupo (carrera_id, semestre, identificador),
    FOREIGN KEY (carrera_id) REFERENCES carreras(id) ON DELETE CASCADE
);
```

**Campos**:
- `identificador`: Letra o número del grupo (ej: "A", "B", "1")
- `turno`: Horario general del grupo
- `num_alumnos`: Cantidad de estudiantes inscritos

### horarios

Calendario semanal de clases.

```sql
CREATE TABLE horarios (
    id INT AUTO_INCREMENT PRIMARY KEY,
    periodo_id INT NOT NULL,
    carga_academica_id INT NOT NULL,
    dia ENUM('Lunes', 'Martes', 'Miércoles', 'Jueves', 'Viernes', 'Sábado') NOT NULL,
    hora_inicio TIME NOT NULL,
    hora_fin TIME NOT NULL,
    aula_id INT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    INDEX idx_periodo (periodo_id),
    INDEX idx_carga (carga_academica_id),
    INDEX idx_dia (dia),
    INDEX idx_horas (hora_inicio, hora_fin),
    INDEX idx_aula (aula_id),
    
    FOREIGN KEY (periodo_id) REFERENCES periodos_academicos(id) ON DELETE CASCADE,
    FOREIGN KEY (carga_academica_id) REFERENCES carga_academica(id) ON DELETE CASCADE,
    FOREIGN KEY (aula_id) REFERENCES aulas(id) ON DELETE RESTRICT,
    
    CHECK (hora_fin > hora_inicio)
);
```

**Campos**:
- `carga_academica_id`: Asignación que se programa
- `dia`: Día de la semana
- `hora_inicio`, `hora_fin`: Bloque horario
- `aula_id`: Espacio asignado (RESTRICT: no eliminar aulas con horarios)

---

## Relaciones

### Relaciones Principales

#### 1. usuarios ↔ maestros (1:1 opcional)
```sql
usuarios.maestro_id → maestros.id
maestros.usuario_id → usuarios.id
```
**Tipo**: Uno a uno (opcional)  
**Regla**: Un usuario puede ser maestro, un maestro puede tener cuenta

#### 2. maestros → plazas (N:1)
```sql
maestros.plaza_id → plazas.id
```
**Tipo**: Muchos a uno (obligatorio)  
**Regla**: Cada maestro tiene una plaza, una plaza puede tener muchos maestros

#### 3. maestros → carreras (N:1 opcional)
```sql
maestros.carrera_id → carreras.id
```
**Tipo**: Muchos a uno (opcional)  
**Regla**: Maestros pueden tener carrera de adscripción

#### 4. asignaturas → carreras (N:1)
```sql
asignaturas.carrera_id → carreras.id
```
**Tipo**: Muchos a uno (obligatorio)  
**Regla**: CASCADE - eliminan asignaturas si se elimina carrera

#### 5. carga_academica → periodos, maestros, asignaturas (N:1)
```sql
carga_academica.periodo_id → periodos_academicos.id
carga_academica.maestro_id → maestros.id
carga_academica.asignatura_id → asignaturas.id
```
**Tipo**: Muchos a uno (todos obligatorios)  
**Regla**: CASCADE - eliminan carga si se elimina cualquiera

#### 6. horarios → carga_academica, aulas (N:1)
```sql
horarios.carga_academica_id → carga_academica.id
horarios.aula_id → aulas.id
```
**Tipo**: Muchos a uno (obligatorios)  
**Regla**: 
- CASCADE en carga_academica
- RESTRICT en aulas (no eliminar aulas con horarios)

---

## Índices

### Índices por Tabla

**usuarios**:
- `PRIMARY KEY (id)`
- `UNIQUE KEY (email)`
- `INDEX idx_email (email)` - Búsqueda por email
- `INDEX idx_role (role)` - Filtrar por rol
- `INDEX idx_maestro (maestro_id)` - Join con maestros

**maestros**:
- `PRIMARY KEY (id)`
- `UNIQUE KEY (email)`
- `INDEX idx_plaza (plaza_id)` - Join y filtros
- `INDEX idx_carrera (carrera_id)` - Filtrar por carrera
- `INDEX idx_activo (activo)` - Filtrar activos/inactivos

**carreras**:
- `PRIMARY KEY (id)`
- `UNIQUE KEY (codigo)` - Búsqueda por código

**asignaturas**:
- `PRIMARY KEY (id)`
- `UNIQUE KEY (carrera_id, codigo)` - No duplicar códigos en misma carrera
- `INDEX idx_semestre (semestre)` - Filtrar por semestre

**periodos_academicos**:
- `PRIMARY KEY (id)`
- `UNIQUE KEY (codigo)` - Códigos únicos
- `INDEX idx_activo (activo)` - Buscar período activo rápido
- `INDEX idx_fechas (fecha_inicio, fecha_fin)` - Consultas de rango

**carga_academica**:
- `PRIMARY KEY (id)`
- `UNIQUE KEY (periodo_id, maestro_id, asignatura_id, grupo)` - No duplicados
- `INDEX idx_periodo (periodo_id)` - Filtrar por período
- `INDEX idx_maestro (maestro_id)` - Ver carga de maestro
- `INDEX idx_asignatura (asignatura_id)` - Ver quién imparte materia

**horarios**:
- `PRIMARY KEY (id)`
- `INDEX idx_periodo (periodo_id)` - Filtrar por período
- `INDEX idx_carga (carga_academica_id)` - Ver horarios de asignación
- `INDEX idx_dia (dia)` - Filtrar por día
- `INDEX idx_horas (hora_inicio, hora_fin)` - Buscar por rango horario
- `INDEX idx_aula (aula_id)` - Ver ocupación de aula

### Índices Compuestos Útiles (Agregar si se necesita rendimiento)

```sql
-- Búsqueda de conflictos de maestro
CREATE INDEX idx_horarios_maestro_dia 
ON horarios(periodo_id, carga_academica_id, dia, hora_inicio, hora_fin);

-- Búsqueda de conflictos de aula
CREATE INDEX idx_horarios_aula_dia 
ON horarios(aula_id, dia, hora_inicio, hora_fin);

-- Carga académica por período y maestro
CREATE INDEX idx_carga_periodo_maestro 
ON carga_academica(periodo_id, maestro_id);
```

---

## Triggers y Procedimientos

### Trigger: Actualizar timestamp

```sql
-- Ya implementado con ON UPDATE CURRENT_TIMESTAMP en todas las tablas
```

### Trigger: Validar período activo único

```sql
DELIMITER //

CREATE TRIGGER before_periodo_activate
BEFORE UPDATE ON periodos_academicos
FOR EACH ROW
BEGIN
    IF NEW.activo = 1 AND OLD.activo = 0 THEN
        -- Desactivar todos los demás períodos
        UPDATE periodos_academicos 
        SET activo = 0 
        WHERE id != NEW.id AND activo = 1;
    END IF;
END//

DELIMITER ;
```

### Procedimiento: Calcular horas de maestro

```sql
DELIMITER //

CREATE PROCEDURE calcular_horas_maestro(
    IN p_maestro_id INT,
    IN p_periodo_id INT,
    OUT p_total_horas INT
)
BEGIN
    SELECT COALESCE(SUM(a.horas_semanales), 0)
    INTO p_total_horas
    FROM carga_academica ca
    JOIN asignaturas a ON ca.asignatura_id = a.id
    WHERE ca.maestro_id = p_maestro_id
      AND ca.periodo_id = p_periodo_id;
END//

DELIMITER ;

-- Uso:
-- CALL calcular_horas_maestro(1, 1, @horas);
-- SELECT @horas;
```

### Procedimiento: Verificar conflicto de horario

```sql
DELIMITER //

CREATE PROCEDURE verificar_conflicto_horario(
    IN p_maestro_id INT,
    IN p_aula_id INT,
    IN p_dia ENUM('Lunes','Martes','Miércoles','Jueves','Viernes','Sábado'),
    IN p_hora_inicio TIME,
    IN p_hora_fin TIME,
    IN p_periodo_id INT,
    OUT p_conflicto VARCHAR(255)
)
BEGIN
    DECLARE v_conflicto_maestro INT;
    DECLARE v_conflicto_aula INT;
    
    SET p_conflicto = NULL;
    
    -- Verificar conflicto de maestro
    SELECT COUNT(*) INTO v_conflicto_maestro
    FROM horarios h
    JOIN carga_academica ca ON h.carga_academica_id = ca.id
    WHERE ca.maestro_id = p_maestro_id
      AND h.periodo_id = p_periodo_id
      AND h.dia = p_dia
      AND (
          (p_hora_inicio >= h.hora_inicio AND p_hora_inicio < h.hora_fin) OR
          (p_hora_fin > h.hora_inicio AND p_hora_fin <= h.hora_fin) OR
          (p_hora_inicio <= h.hora_inicio AND p_hora_fin >= h.hora_fin)
      );
      
    IF v_conflicto_maestro > 0 THEN
        SET p_conflicto = 'CONFLICTO_MAESTRO';
        RETURN;
    END IF;
    
    -- Verificar conflicto de aula
    SELECT COUNT(*) INTO v_conflicto_aula
    FROM horarios h
    WHERE h.aula_id = p_aula_id
      AND h.periodo_id = p_periodo_id
      AND h.dia = p_dia
      AND (
          (p_hora_inicio >= h.hora_inicio AND p_hora_inicio < h.hora_fin) OR
          (p_hora_fin > h.hora_inicio AND p_hora_fin <= h.hora_fin) OR
          (p_hora_inicio <= h.hora_inicio AND p_hora_fin >= h.hora_fin)
      );
      
    IF v_conflicto_aula > 0 THEN
        SET p_conflicto = 'CONFLICTO_AULA';
    END IF;
END//

DELIMITER ;

-- Uso:
-- CALL verificar_conflicto_horario(1, 5, 'Lunes', '07:00', '09:00', 1, @conflicto);
-- SELECT @conflicto;
```

---

## Consultas Comunes

### 1. Listar maestros con sus horas asignadas

```sql
SELECT 
    m.id,
    m.nombre,
    m.email,
    p.nombre AS plaza,
    p.horas_semanales AS horas_base,
    COALESCE(SUM(a.horas_semanales), 0) AS horas_asignadas,
    COALESCE(SUM(a.horas_semanales), 0) - p.horas_semanales AS horas_extras
FROM maestros m
JOIN plazas p ON m.plaza_id = p.id
LEFT JOIN carga_academica ca ON m.id = ca.maestro_id
LEFT JOIN asignaturas a ON ca.asignatura_id = a.id
WHERE m.activo = 1
  AND ca.periodo_id = 1  -- Período activo
GROUP BY m.id, m.nombre, m.email, p.nombre, p.horas_semanales
ORDER BY m.nombre;
```

### 2. Ver carga académica de un maestro

```sql
SELECT 
    m.nombre AS maestro,
    pa.nombre AS periodo,
    c.nombre AS carrera,
    a.codigo,
    a.nombre AS asignatura,
    a.horas_semanales,
    ca.grupo
FROM carga_academica ca
JOIN maestros m ON ca.maestro_id = m.id
JOIN asignaturas a ON ca.asignatura_id = a.id
JOIN carreras c ON a.carrera_id = c.id
JOIN periodos_academicos pa ON ca.periodo_id = pa.id
WHERE m.id = 1
  AND pa.activo = 1
ORDER BY c.nombre, a.semestre, a.nombre;
```

### 3. Ver horario completo de un maestro

```sql
SELECT 
    h.dia,
    h.hora_inicio,
    h.hora_fin,
    a.nombre AS asignatura,
    ca.grupo,
    au.nombre AS aula,
    au.edificio
FROM horarios h
JOIN carga_academica ca ON h.carga_academica_id = ca.id
JOIN asignaturas a ON ca.asignatura_id = a.id
JOIN aulas au ON h.aula_id = au.id
WHERE ca.maestro_id = 1
  AND h.periodo_id = 1
ORDER BY 
    FIELD(h.dia, 'Lunes', 'Martes', 'Miércoles', 'Jueves', 'Viernes', 'Sábado'),
    h.hora_inicio;
```

### 4. Encontrar aulas disponibles en un horario

```sql
SELECT 
    a.id,
    a.nombre,
    a.edificio,
    a.capacidad,
    a.tipo
FROM aulas a
WHERE a.activo = 1
  AND a.id NOT IN (
      SELECT h.aula_id
      FROM horarios h
      WHERE h.periodo_id = 1
        AND h.dia = 'Lunes'
        AND (
            ('07:00' >= h.hora_inicio AND '07:00' < h.hora_fin) OR
            ('09:00' > h.hora_inicio AND '09:00' <= h.hora_fin) OR
            ('07:00' <= h.hora_inicio AND '09:00' >= h.hora_fin)
        )
  )
ORDER BY a.edificio, a.nombre;
```

### 5. Reporte de ocupación de aulas

```sql
SELECT 
    a.edificio,
    a.nombre AS aula,
    a.capacidad,
    COUNT(h.id) AS num_clases,
    SUM(TIMESTAMPDIFF(HOUR, h.hora_inicio, h.hora_fin)) AS horas_ocupadas,
    ROUND((SUM(TIMESTAMPDIFF(HOUR, h.hora_inicio, h.hora_fin)) / (14 * 6)) * 100, 2) AS porcentaje_uso
FROM aulas a
LEFT JOIN horarios h ON a.id = h.aula_id AND h.periodo_id = 1
WHERE a.activo = 1
GROUP BY a.id, a.edificio, a.nombre, a.capacidad
ORDER BY a.edificio, porcentaje_uso DESC;
```

### 6. Maestros con sobrecarga horaria

```sql
SELECT 
    m.nombre,
    p.nombre AS plaza,
    p.horas_semanales AS horas_base,
    SUM(a.horas_semanales) AS horas_asignadas,
    SUM(a.horas_semanales) - p.horas_semanales AS horas_extras
FROM maestros m
JOIN plazas p ON m.plaza_id = p.id
JOIN carga_academica ca ON m.id = ca.maestro_id
JOIN asignaturas a ON ca.asignatura_id = a.id
WHERE ca.periodo_id = 1
GROUP BY m.id, m.nombre, p.nombre, p.horas_semanales
HAVING horas_extras > 0
ORDER BY horas_extras DESC;
```

### 7. Asignaturas sin maestro asignado

```sql
SELECT 
    c.nombre AS carrera,
    a.semestre,
    a.codigo,
    a.nombre AS asignatura,
    a.horas_semanales
FROM asignaturas a
JOIN carreras c ON a.carrera_id = c.id
WHERE a.activo = 1
  AND a.id NOT IN (
      SELECT DISTINCT asignatura_id 
      FROM carga_academica 
      WHERE periodo_id = 1
  )
ORDER BY c.nombre, a.semestre, a.nombre;
```

---

## Mantenimiento

### Backup de Base de Datos

```bash
# Backup completo
mysqldump -u root -p sistema_horarios > backup_$(date +%Y%m%d).sql

# Backup solo estructura
mysqldump -u root -p --no-data sistema_horarios > schema_only.sql

# Backup solo datos
mysqldump -u root -p --no-create-info sistema_horarios > data_only.sql
```

### Restauración

```bash
mysql -u root -p sistema_horarios < backup_20250105.sql
```

### Optimización de Tablas

```sql
-- Analizar tablas para actualizar estadísticas
ANALYZE TABLE maestros, carga_academica, horarios;

-- Optimizar tablas (desfragmentar)
OPTIMIZE TABLE maestros, carga_academica, horarios;

-- Verificar y reparar tablas
CHECK TABLE maestros, carga_academica, horarios;
REPAIR TABLE maestros;
```

### Limpieza de Datos Antiguos

```sql
-- Eliminar períodos antiguos (cuidado: CASCADE eliminará carga y horarios)
DELETE FROM periodos_academicos 
WHERE activo = 0 
  AND fecha_fin < DATE_SUB(NOW(), INTERVAL 2 YEAR);

-- Archivar datos antiguos antes de eliminar
CREATE TABLE periodos_academicos_archivo LIKE periodos_academicos;
INSERT INTO periodos_academicos_archivo 
SELECT * FROM periodos_academicos 
WHERE fecha_fin < DATE_SUB(NOW(), INTERVAL 2 YEAR);
```

### Monitoreo de Rendimiento

```sql
-- Ver tamaño de tablas
SELECT 
    table_name,
    ROUND(((data_length + index_length) / 1024 / 1024), 2) AS size_mb
FROM information_schema.TABLES
WHERE table_schema = 'sistema_horarios'
ORDER BY size_mb DESC;

-- Ver uso de índices
SELECT * FROM sys.schema_unused_indexes 
WHERE object_schema = 'sistema_horarios';

-- Consultas lentas (activar slow query log en my.cnf)
-- slow_query_log = 1
-- slow_query_log_file = /var/log/mysql/slow-query.log
-- long_query_time = 2
```

---

## Migración y Versionado

### Script de Migración

```sql
-- migrations/001_initial_schema.sql
-- Ya ejecutado: mysql_schema_final.sql

-- migrations/002_add_grupos_table.sql
CREATE TABLE IF NOT EXISTS grupos (
    ...
);

-- migrations/003_add_json_permissions.sql
ALTER TABLE usuarios 
ADD COLUMN IF NOT EXISTS roles_adicionales JSON DEFAULT NULL,
ADD COLUMN IF NOT EXISTS permisos_personalizados JSON DEFAULT NULL;
```

### Control de Versiones

```sql
CREATE TABLE schema_migrations (
    version INT PRIMARY KEY,
    description VARCHAR(255),
    executed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO schema_migrations (version, description) VALUES
(1, 'Initial schema'),
(2, 'Add grupos table'),
(3, 'Add JSON permissions to usuarios');
```

---

## Recursos Adicionales

- [Manual de Usuario](USER_MANUAL.md)
- [Documentación de API](API.md)
- [Arquitectura del Sistema](ARCHITECTURE.md)
- [MySQL Documentation](https://dev.mysql.com/doc/)

---
