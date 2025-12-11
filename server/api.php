<?php
/**
 * API REST para Sistema de Horarios
 * Reemplazo de Supabase Client
 */

require_once 'config.php';

validateSession(); // Todas las rutas requieren autenticación

$pdo = getDBConnection();
$method = $_SERVER['REQUEST_METHOD'];
$input = json_decode(file_get_contents('php://input'), true);

// Obtener tabla y acción
$table = $_GET['table'] ?? '';
$action = $_GET['action'] ?? '';
$id = $_GET['id'] ?? null;

// Router principal
switch ($table) {
    case 'maestros':
        handleMaestros($pdo, $method, $action, $id, $input);
        break;
    
    case 'asignaturas':
        handleAsignaturas($pdo, $method, $action, $id, $input);
        break;
    
    case 'aulas':
        handleAulas($pdo, $method, $action, $id, $input);
        break;
    
    case 'edificios':
        handleEdificios($pdo, $method, $action, $id, $input);
        break;
    
    case 'grupos':
        handleGrupos($pdo, $method, $action, $id, $input);
        break;
    
    case 'carreras':
        handleCarreras($pdo, $method, $action, $id, $input);
        break;
    
    case 'horarios':
        handleHorarios($pdo, $method, $action, $id, $input);
        break;
    
    case 'plazas':
        handlePlazas($pdo, $method, $action, $id, $input);
        break;
    
    case 'periodos_academicos':
        handlePeriodos($pdo, $method, $action, $id, $input);
        break;
    
    case 'usuarios':
        handleUsuarios($pdo, $method, $action, $id, $input);
        break;
    
    case 'reticula':
        handleReticula($pdo, $method, $action, $id, $input);
        break;
    
    case 'asignaciones_carga':
        handleAsignacionesCarga($pdo, $method, $id, $input);
        break;
    
    case 'configuracion':
        handleConfiguracion($pdo, $method, $action, $id, $input);
        break;
    
    default:
        jsonResponse(['error' => true, 'message' => 'Tabla no válida'], 400);
}

// ============================================
// HANDLERS DE TABLAS
// ============================================

function handleMaestros($pdo, $method, $action, $id, $input) {
    switch ($method) {
        case 'GET':
            if ($id) {
                $stmt = $pdo->prepare("
                    SELECT m.*, p.nombre as plaza_nombre, p.tipo as plaza_tipo
                    FROM maestros m
                    LEFT JOIN plazas p ON m.plaza_id = p.id
                    WHERE m.email = :email
                ");
                $stmt->execute(['email' => $id]);
                $data = $stmt->fetch();
                
                // Decodificar JSON fields
                if ($data) {
                    $data['dias_disponibles'] = json_decode($data['dias_disponibles'] ?? '[]', true);
                    $data['horas_disponibilidad'] = json_decode($data['horas_disponibilidad'] ?? '[]', true);
                }
            } else {
                $stmt = $pdo->query("
                    SELECT m.*, p.nombre as plaza_nombre, p.tipo as plaza_tipo
                    FROM maestros m
                    LEFT JOIN plazas p ON m.plaza_id = p.id
                    ORDER BY m.nombre
                ");
                $data = $stmt->fetchAll();
                
                // Decodificar JSON fields para cada maestro
                foreach ($data as &$maestro) {
                    $maestro['dias_disponibles'] = json_decode($maestro['dias_disponibles'] ?? '[]', true);
                    $maestro['horas_disponibilidad'] = json_decode($maestro['horas_disponibilidad'] ?? '[]', true);
                }
            }
            jsonResponse(['error' => false, 'data' => $data]);
            break;
        
        case 'POST':
            try {
                $pdo->beginTransaction();
                
                // 1. Verificar si ya existe el usuario
                $stmt = $pdo->prepare("SELECT id FROM usuarios WHERE email = :email");
                $stmt->execute(['email' => $input['email']]);
                $usuarioExistente = $stmt->fetch();
                
                if (!$usuarioExistente) {
                    // 2. Crear usuario con contraseña por defecto
                    $stmt = $pdo->prepare("SELECT UUID() as uuid");
                    $stmt->execute();
                    $uuid = $stmt->fetch()['uuid'];
                    
                    $defaultPassword = '123456';
                    $passwordHash = password_hash($defaultPassword, PASSWORD_BCRYPT);
                    
                    $stmt = $pdo->prepare("
                        INSERT INTO usuarios (id, email, password_hash, nombre, role, debe_cambiar_password)
                        VALUES (:id, :email, :password_hash, :nombre, 'maestro', TRUE)
                    ");
                    $stmt->execute([
                        'id' => $uuid,
                        'email' => $input['email'],
                        'password_hash' => $passwordHash,
                        'nombre' => $input['nombre']
                    ]);
                }
                
                // 3. Crear maestro
                $stmt = $pdo->prepare("
                    INSERT INTO maestros (email, nombre, especialidad, dias_disponibles, horas_disponibilidad, max_horas_semanales, plaza_id, horas_extra, tipo_contratacion)
                    VALUES (:email, :nombre, :especialidad, :dias_disponibles, :horas_disponibilidad, :max_horas_semanales, :plaza_id, :horas_extra, :tipo_contratacion)
                ");
                $stmt->execute([
                    'email' => $input['email'],
                    'nombre' => $input['nombre'],
                    'especialidad' => $input['especialidad'] ?? 'Sin especificar',
                    'dias_disponibles' => json_encode($input['dias_disponibles'] ?? [], JSON_UNESCAPED_UNICODE),
                    'horas_disponibilidad' => json_encode($input['horas_disponibilidad'] ?? [], JSON_UNESCAPED_UNICODE),
                    'max_horas_semanales' => $input['max_horas_semanales'] ?? 40,
                    'plaza_id' => $input['plaza_id'] ?? null,
                    'horas_extra' => $input['horas_extra'] ?? 0,
                    'tipo_contratacion' => $input['tipo_contratacion'] ?? null
                ]);
                
                $pdo->commit();
                jsonResponse(['error' => false, 'message' => 'Maestro y usuario creados correctamente. Contraseña por defecto: 123456'], 201);
            } catch (PDOException $e) {
                $pdo->rollBack();
                jsonResponse(['error' => true, 'message' => $e->getMessage()], 400);
            }
            break;
        
        case 'PUT':
            try {
                $updates = [];
                $params = ['email' => $id];
                
                foreach (['nombre', 'especialidad', 'max_horas_semanales', 'plaza_id', 'horas_extra', 'tipo_contratacion'] as $field) {
                    if (isset($input[$field])) {
                        $updates[] = "$field = :$field";
                        $params[$field] = $input[$field];
                    }
                }
                
                if (isset($input['dias_disponibles'])) {
                    $updates[] = "dias_disponibles = :dias_disponibles";
                    $params['dias_disponibles'] = json_encode($input['dias_disponibles'], JSON_UNESCAPED_UNICODE);
                }
                
                if (isset($input['horas_disponibilidad'])) {
                    $updates[] = "horas_disponibilidad = :horas_disponibilidad";
                    $params['horas_disponibilidad'] = json_encode($input['horas_disponibilidad'], JSON_UNESCAPED_UNICODE);
                }
                
                if (!empty($updates)) {
                    $sql = "UPDATE maestros SET " . implode(', ', $updates) . " WHERE email = :email";
                    $stmt = $pdo->prepare($sql);
                    $stmt->execute($params);
                }
                
                jsonResponse(['error' => false, 'message' => 'Maestro actualizado']);
            } catch (PDOException $e) {
                jsonResponse(['error' => true, 'message' => $e->getMessage()], 400);
            }
            break;
        
        case 'DELETE':
            try {
                // Primero obtener el email del maestro para eliminar el usuario
                $stmt = $pdo->prepare("SELECT email FROM maestros WHERE id = :id");
                $stmt->execute(['id' => $id]);
                $maestro = $stmt->fetch(PDO::FETCH_ASSOC);
                
                error_log("🗑️ DELETE Maestro - ID: $id");
                error_log("🗑️ Maestro encontrado: " . json_encode($maestro));
                
                if ($maestro && $maestro['email']) {
                    // Eliminar el usuario asociado
                    $stmt = $pdo->prepare("DELETE FROM usuarios WHERE email = :email");
                    $result = $stmt->execute(['email' => $maestro['email']]);
                    $deletedRows = $stmt->rowCount();
                    error_log("🗑️ DELETE usuarios - Email: {$maestro['email']}, Result: " . ($result ? 'success' : 'failed') . ", Rows: $deletedRows");
                }
                
                // Eliminar el maestro
                $stmt = $pdo->prepare("DELETE FROM maestros WHERE id = :id");
                $result = $stmt->execute(['id' => $id]);
                $deletedRows = $stmt->rowCount();
                error_log("🗑️ DELETE maestros - ID: $id, Result: " . ($result ? 'success' : 'failed') . ", Rows: $deletedRows");
                
                jsonResponse(['error' => false, 'message' => 'Maestro y usuario eliminados correctamente']);
            } catch (PDOException $e) {
                error_log("❌ DELETE Error: " . $e->getMessage());
                jsonResponse(['error' => true, 'message' => $e->getMessage()], 400);
            }
            break;
    }
}

function handleAsignaturas($pdo, $method, $action, $id, $input) {
    switch ($method) {
        case 'GET':
            if ($id) {
                $stmt = $pdo->prepare("
                    SELECT a.*, c.nombre as carrera_nombre
                    FROM asignaturas a
                    LEFT JOIN carreras c ON a.carrera_id = c.id
                    WHERE a.id = :id
                ");
                $stmt->execute(['id' => $id]);
                $data = $stmt->fetch();
            } else {
                $where = isset($_GET['activa']) ? "WHERE a.activa = " . (int)$_GET['activa'] : "";
                $stmt = $pdo->query("
                    SELECT a.*, c.nombre as carrera_nombre, c.codigo as carrera_codigo
                    FROM asignaturas a
                    LEFT JOIN carreras c ON a.carrera_id = c.id
                    $where
                    ORDER BY a.nombre
                ");
                $data = $stmt->fetchAll();
            }
            jsonResponse(['error' => false, 'data' => $data]);
            break;
        
        case 'POST':
            try {
                $stmt = $pdo->prepare("
                    INSERT INTO asignaturas (codigo, nombre, carrera_id, semestre, horas_semanales, tipo, modalidad, activa)
                    VALUES (:codigo, :nombre, :carrera_id, :semestre, :horas_semanales, :tipo, :modalidad, :activa)
                ");
                $stmt->execute([
                    'codigo' => $input['codigo'],
                    'nombre' => $input['nombre'],
                    'carrera_id' => $input['carrera_id'] ?? null,
                    'semestre' => $input['semestre'] ?? 1,
                    'horas_semanales' => $input['horas_semanales'] ?? 0,
                    'tipo' => $input['tipo'] ?? 'Obligatoria',
                    'modalidad' => $input['modalidad'] ?? null,
                    'activa' => $input['activa'] ?? true
                ]);
                jsonResponse(['error' => false, 'message' => 'Asignatura creada'], 201);
            } catch (PDOException $e) {
                jsonResponse(['error' => true, 'message' => $e->getMessage()], 400);
            }
            break;
        
        case 'PUT':
            // Similar a maestros
            $updates = [];
            $params = ['id' => $id];
            foreach (['codigo', 'nombre', 'carrera_id', 'semestre', 'horas_semanales', 'tipo', 'modalidad', 'activa'] as $field) {
                if (isset($input[$field])) {
                    $updates[] = "$field = :$field";
                    $params[$field] = $input[$field];
                }
            }
            if (!empty($updates)) {
                $sql = "UPDATE asignaturas SET " . implode(', ', $updates) . " WHERE id = :id";
                $stmt = $pdo->prepare($sql);
                $stmt->execute($params);
            }
            jsonResponse(['error' => false, 'message' => 'Asignatura actualizada']);
            break;
        
        case 'DELETE':
            $stmt = $pdo->prepare("DELETE FROM asignaturas WHERE id = :id");
            $stmt->execute(['id' => $id]);
            jsonResponse(['error' => false, 'message' => 'Asignatura eliminada']);
            break;
    }
}

function handleHorarios($pdo, $method, $action, $id, $input) {
    switch ($method) {
        case 'GET':
            if ($id) {
                $stmt = $pdo->prepare("
                    SELECT h.*, m.nombre as maestro_nombre, a.nombre as asignatura_nombre, 
                           au.nombre as aula_nombre, p.nombre as periodo_nombre
                    FROM horarios h
                    LEFT JOIN maestros m ON h.maestro_email = m.email
                    LEFT JOIN asignaturas a ON h.asignatura_id = a.id
                    LEFT JOIN aulas au ON h.aula_id = au.id
                    LEFT JOIN periodos_academicos p ON h.periodo_id = p.id
                    WHERE h.id = :id
                ");
                $stmt->execute(['id' => $id]);
                $data = $stmt->fetch();
            } else {
                $where = [];
                $params = [];
                
                if (isset($_GET['maestro_email'])) {
                    $where[] = "h.maestro_email = :maestro_email";
                    $params['maestro_email'] = $_GET['maestro_email'];
                }
                if (isset($_GET['periodo_id'])) {
                    $where[] = "h.periodo_id = :periodo_id";
                    $params['periodo_id'] = $_GET['periodo_id'];
                }
                
                $whereClause = !empty($where) ? "WHERE " . implode(' AND ', $where) : "";
                
                $stmt = $pdo->prepare("
                    SELECT h.*, m.nombre as maestro_nombre, a.nombre as asignatura_nombre, 
                           au.nombre as aula_nombre, p.nombre as periodo_nombre
                    FROM horarios h
                    LEFT JOIN maestros m ON h.maestro_email = m.email
                    LEFT JOIN asignaturas a ON h.asignatura_id = a.id
                    LEFT JOIN aulas au ON h.aula_id = au.id
                    LEFT JOIN periodos_academicos p ON h.periodo_id = p.id
                    $whereClause
                    ORDER BY h.dia, h.hora_inicio
                ");
                $stmt->execute($params);
                $data = $stmt->fetchAll();
            }
            jsonResponse(['error' => false, 'data' => $data]);
            break;
        
        case 'POST':
            try {
                $stmt = $pdo->prepare("
                    INSERT INTO horarios (maestro_email, asignatura_id, aula_id, periodo_id, dia, hora_inicio, hora_fin, semestre, grupo)
                    VALUES (:maestro_email, :asignatura_id, :aula_id, :periodo_id, :dia, :hora_inicio, :hora_fin, :semestre, :grupo)
                ");
                $stmt->execute([
                    'maestro_email' => $input['maestro_email'],
                    'asignatura_id' => $input['asignatura_id'],
                    'aula_id' => $input['aula_id'],
                    'periodo_id' => $input['periodo_id'] ?? null,
                    'dia' => $input['dia'],
                    'hora_inicio' => $input['hora_inicio'],
                    'hora_fin' => $input['hora_fin'],
                    'semestre' => $input['semestre'] ?? null,
                    'grupo' => $input['grupo'] ?? null
                ]);
                jsonResponse(['error' => false, 'message' => 'Horario creado'], 201);
            } catch (PDOException $e) {
                jsonResponse(['error' => true, 'message' => $e->getMessage()], 400);
            }
            break;
        
        case 'DELETE':
            $stmt = $pdo->prepare("DELETE FROM horarios WHERE id = :id");
            $stmt->execute(['id' => $id]);
            jsonResponse(['error' => false, 'message' => 'Horario eliminado']);
            break;
    }
}

// Implementar handlers similares para aulas, carreras, plazas, periodos, usuarios, reticula
function handleAulas($pdo, $method, $action, $id, $input) {
    genericCRUD($pdo, 'aulas', $method, $id, $input);
}

function handleEdificios($pdo, $method, $action, $id, $input) {
    switch ($method) {
        case 'GET':
            // Soportar filtro por activo
            $activo = $_GET['activo'] ?? null;
            
            if ($id) {
                $stmt = $pdo->prepare("SELECT * FROM edificios WHERE id = :id");
                $stmt->execute(['id' => $id]);
                $data = $stmt->fetch();
            } else {
                if ($activo !== null) {
                    $stmt = $pdo->prepare("SELECT * FROM edificios WHERE activo = :activo ORDER BY nombre");
                    $stmt->execute(['activo' => $activo === '1' ? 1 : 0]);
                    $data = $stmt->fetchAll();
                } else {
                    $data = $pdo->query("SELECT * FROM edificios ORDER BY nombre")->fetchAll();
                }
            }
            jsonResponse(['error' => false, 'data' => $data]);
            break;
        
        case 'POST':
            try {
                $stmt = $pdo->prepare("
                    INSERT INTO edificios (nombre, numero_pisos, activo)
                    VALUES (:nombre, :numero_pisos, :activo)
                ");
                $stmt->execute([
                    'nombre' => $input['nombre'],
                    'numero_pisos' => $input['numero_pisos'] ?? 1,
                    'activo' => $input['activo'] ?? true
                ]);
                jsonResponse(['error' => false, 'data' => ['id' => $pdo->lastInsertId()], 'message' => 'Edificio creado']);
            } catch (PDOException $e) {
                jsonResponse(['error' => true, 'message' => 'Error al crear edificio: ' . $e->getMessage()], 500);
            }
            break;
        
        case 'PUT':
            try {
                $stmt = $pdo->prepare("
                    UPDATE edificios 
                    SET nombre = :nombre, 
                        numero_pisos = :numero_pisos,
                        activo = :activo
                    WHERE id = :id
                ");
                $stmt->execute([
                    'id' => $id,
                    'nombre' => $input['nombre'],
                    'numero_pisos' => $input['numero_pisos'],
                    'activo' => $input['activo']
                ]);
                jsonResponse(['error' => false, 'message' => 'Edificio actualizado']);
            } catch (PDOException $e) {
                jsonResponse(['error' => true, 'message' => 'Error al actualizar edificio: ' . $e->getMessage()], 500);
            }
            break;
        
        case 'DELETE':
            try {
                $stmt = $pdo->prepare("DELETE FROM edificios WHERE id = :id");
                $stmt->execute(['id' => $id]);
                jsonResponse(['error' => false, 'message' => 'Edificio eliminado']);
            } catch (PDOException $e) {
                jsonResponse(['error' => true, 'message' => 'Error al eliminar edificio: ' . $e->getMessage()], 500);
            }
            break;
    }
}

function handleGrupos($pdo, $method, $action, $id, $input) {
    switch ($method) {
        case 'GET':
            // Soportar filtro por activo
            $activo = $_GET['activo'] ?? null;
            
            if ($id) {
                $stmt = $pdo->prepare("SELECT * FROM grupos WHERE id = :id");
                $stmt->execute(['id' => $id]);
                $data = $stmt->fetch();
            } else {
                if ($activo !== null) {
                    $stmt = $pdo->prepare("SELECT * FROM grupos WHERE activo = :activo ORDER BY nombre");
                    $stmt->execute(['activo' => $activo === '1' ? 1 : 0]);
                    $data = $stmt->fetchAll();
                } else {
                    $data = $pdo->query("SELECT * FROM grupos ORDER BY nombre")->fetchAll();
                }
            }
            jsonResponse(['error' => false, 'data' => $data]);
            break;
        
        case 'POST':
            try {
                $stmt = $pdo->prepare("
                    INSERT INTO grupos (nombre, turno, activo)
                    VALUES (:nombre, :turno, :activo)
                ");
                $stmt->execute([
                    'nombre' => $input['nombre'],
                    'turno' => $input['turno'] ?? 'Matutino',
                    'activo' => $input['activo'] ?? true
                ]);
                jsonResponse(['error' => false, 'data' => ['id' => $pdo->lastInsertId()], 'message' => 'Grupo creado']);
            } catch (PDOException $e) {
                jsonResponse(['error' => true, 'message' => 'Error al crear grupo: ' . $e->getMessage()], 500);
            }
            break;
        
        case 'PUT':
            try {
                $stmt = $pdo->prepare("
                    UPDATE grupos 
                    SET nombre = :nombre, 
                        turno = :turno,
                        activo = :activo
                    WHERE id = :id
                ");
                $stmt->execute([
                    'id' => $id,
                    'nombre' => $input['nombre'],
                    'turno' => $input['turno'],
                    'activo' => $input['activo']
                ]);
                jsonResponse(['error' => false, 'message' => 'Grupo actualizado']);
            } catch (PDOException $e) {
                jsonResponse(['error' => true, 'message' => 'Error al actualizar grupo: ' . $e->getMessage()], 500);
            }
            break;
        
        case 'DELETE':
            try {
                $stmt = $pdo->prepare("DELETE FROM grupos WHERE id = :id");
                $stmt->execute(['id' => $id]);
                jsonResponse(['error' => false, 'message' => 'Grupo eliminado']);
            } catch (PDOException $e) {
                jsonResponse(['error' => true, 'message' => 'Error al eliminar grupo: ' . $e->getMessage()], 500);
            }
            break;
    }
}

function handleCarreras($pdo, $method, $action, $id, $input) {
    genericCRUD($pdo, 'carreras', $method, $id, $input);
}

function handlePlazas($pdo, $method, $action, $id, $input) {
    genericCRUD($pdo, 'plazas', $method, $id, $input);
}

function handlePeriodos($pdo, $method, $action, $id, $input) {
    // Manejar acción especial de activar
    if ($action === 'activate' && $method === 'PUT' && $id) {
        try {
            // Desactivar todos los períodos
            $pdo->exec("UPDATE periodos_academicos SET activo = 0");
            
            // Activar el período seleccionado
            $stmt = $pdo->prepare("UPDATE periodos_academicos SET activo = 1 WHERE id = :id");
            $stmt->execute(['id' => $id]);
            
            jsonResponse(['error' => false, 'message' => 'Período activado correctamente']);
        } catch (PDOException $e) {
            jsonResponse(['error' => true, 'message' => 'Error al activar período: ' . $e->getMessage()], 500);
        }
        return;
    }
    
    // Para otras operaciones, usar genericCRUD
    genericCRUD($pdo, 'periodos_academicos', $method, $id, $input);
}

function handleUsuarios($pdo, $method, $action, $id, $input) {
    $currentUser = getCurrentUser();
    
    // Solo admin y jefe_academico pueden ver todos los usuarios
    $canViewAll = in_array($currentUser['role'], ['administrador', 'jefe_academico']);
    
    switch ($method) {
        case 'GET':
            if ($canViewAll) {
                // Admin/Jefe puede ver todos
                genericCRUD($pdo, 'usuarios', $method, $id, $input);
            } else {
                // Otros solo pueden ver su propio perfil
                if ($id && $id === $currentUser['id']) {
                    genericCRUD($pdo, 'usuarios', $method, $id, $input);
                } else {
                    jsonResponse(['error' => true, 'message' => 'No autorizado'], 403);
                }
            }
            break;
        
        case 'PUT':
            // Admin puede editar cualquiera, otros solo su perfil
            if ($currentUser['role'] === 'administrador' || $id === $currentUser['id']) {
                genericCRUD($pdo, 'usuarios', $method, $id, $input);
            } else {
                jsonResponse(['error' => true, 'message' => 'No autorizado'], 403);
            }
            break;
        
        default:
            // POST y DELETE solo admin
            if ($currentUser['role'] !== 'administrador') {
                jsonResponse(['error' => true, 'message' => 'No autorizado'], 403);
            }
            genericCRUD($pdo, 'usuarios', $method, $id, $input);
            break;
    }
}

function handleReticula($pdo, $method, $action, $id, $input) {
    genericCRUD($pdo, 'reticula', $method, $id, $input);
}

function handleAsignacionesCarga($pdo, $method, $id, $input) {
    switch ($method) {
        case 'GET':
            if ($id) {
                $stmt = $pdo->prepare("
                    SELECT ac.*, au.nombre as aula_nombre, e.nombre as aula_edificio
                    FROM asignaciones_carga ac
                    LEFT JOIN aulas au ON ac.aula_id = au.id
                    LEFT JOIN edificios e ON au.edificio_id = e.id
                    WHERE ac.id = :id
                ");
                $stmt->execute(['id' => $id]);
                $data = $stmt->fetch();
            } else {
                $stmt = $pdo->query("
                    SELECT ac.*, au.nombre as aula_nombre, e.nombre as aula_edificio
                    FROM asignaciones_carga ac
                    LEFT JOIN aulas au ON ac.aula_id = au.id
                    LEFT JOIN edificios e ON au.edificio_id = e.id
                    ORDER BY ac.id
                ");
                $data = $stmt->fetchAll();
            }
            jsonResponse(['error' => false, 'data' => $data]);
            break;
        
        default:
            // Para POST, PUT, DELETE usar genericCRUD normal
            genericCRUD($pdo, 'asignaciones_carga', $method, $id, $input);
            break;
    }
}

// ============================================
// HELPER GENÉRICO CRUD
// ============================================
function genericCRUD($pdo, $table, $method, $id, $input) {
    switch ($method) {
        case 'GET':
            if ($id) {
                $stmt = $pdo->prepare("SELECT * FROM $table WHERE id = :id");
                $stmt->execute(['id' => $id]);
                $data = $stmt->fetch();
            } else {
                $data = $pdo->query("SELECT * FROM $table ORDER BY id")->fetchAll();
            }
            jsonResponse(['error' => false, 'data' => $data]);
            break;
        
        case 'POST':
            try {
                $fields = array_keys($input);
                $placeholders = array_map(fn($f) => ":$f", $fields);
                $sql = "INSERT INTO $table (" . implode(', ', $fields) . ") VALUES (" . implode(', ', $placeholders) . ")";
                
                error_log("📝 INSERT SQL: $sql");
                error_log("📝 INSERT Data: " . json_encode($input));
                
                $stmt = $pdo->prepare($sql);
                $result = $stmt->execute($input);
                
                error_log("📝 INSERT Result: " . ($result ? 'success' : 'failed'));
                error_log("📝 Last Insert ID: " . $pdo->lastInsertId());
                
                jsonResponse(['error' => false, 'message' => 'Registro creado'], 201);
            } catch (PDOException $e) {
                error_log("❌ INSERT Error: " . $e->getMessage());
                jsonResponse(['error' => true, 'message' => $e->getMessage()], 400);
            }
            break;
        
        case 'PUT':
            $updates = [];
            $params = ['id' => $id];
            foreach ($input as $key => $value) {
                $updates[] = "$key = :$key";
                $params[$key] = $value;
            }
            $sql = "UPDATE $table SET " . implode(', ', $updates) . " WHERE id = :id";
            $stmt = $pdo->prepare($sql);
            $stmt->execute($params);
            jsonResponse(['error' => false, 'message' => 'Registro actualizado']);
            break;
        
        case 'DELETE':
            $stmt = $pdo->prepare("DELETE FROM $table WHERE id = :id");
            $stmt->execute(['id' => $id]);
            jsonResponse(['error' => false, 'message' => 'Registro eliminado']);
            break;
    }
}

// Handler especial para configuración
function handleConfiguracion($pdo, $method, $action, $id, $input) {
    switch ($method) {
        case 'GET':
            $stmt = $pdo->query("SELECT clave, valor FROM configuracion");
            $rows = $stmt->fetchAll();
            
            // Decodificar los valores JSON
            $data = array_map(function($row) {
                $row['valor'] = json_decode($row['valor'], true);
                return $row;
            }, $rows);
            
            jsonResponse(['error' => false, 'data' => $data]);
            break;
        
        case 'PUT':
            if (!$id) {
                jsonResponse(['error' => true, 'message' => 'Clave requerida'], 400);
            }
            
            // Convertir el valor a JSON si es necesario
            $valor = $input['valor'];
            if (is_array($valor) || is_object($valor)) {
                $valor = json_encode($valor);
            }
            
            // Verificar si la clave existe
            $stmt = $pdo->prepare("SELECT COUNT(*) FROM configuracion WHERE clave = :clave");
            $stmt->execute(['clave' => $id]);
            $exists = $stmt->fetchColumn() > 0;
            
            if ($exists) {
                // Actualizar registro existente
                $stmt = $pdo->prepare("UPDATE configuracion SET valor = :valor WHERE clave = :clave");
                $stmt->execute(['valor' => $valor, 'clave' => $id]);
            } else {
                // Insertar nuevo registro
                $stmt = $pdo->prepare("INSERT INTO configuracion (clave, valor) VALUES (:clave, :valor)");
                $stmt->execute(['clave' => $id, 'valor' => $valor]);
            }
            
            jsonResponse(['error' => false, 'message' => 'Configuración actualizada']);
            break;
        
        default:
            jsonResponse(['error' => true, 'message' => 'Método no permitido'], 405);
    }
}
