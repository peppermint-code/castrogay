<?php
/**
 * Sistema de Autenticación PHP
 * Reemplazo de Supabase Auth
 */

require_once 'config.php';

$pdo = getDBConnection();
$method = $_SERVER['REQUEST_METHOD'];
$input = json_decode(file_get_contents('php://input'), true);

// Rutas de autenticación
$action = $_GET['action'] ?? '';

switch ($action) {
    case 'login':
        handleLogin($pdo, $input);
        break;
    
    case 'logout':
        handleLogout();
        break;
    
    case 'session':
        handleGetSession();
        break;
    
    case 'signup':
        handleSignup($pdo, $input);
        break;
    
    case 'update-profile':
        handleUpdateProfile($pdo, $input);
        break;
    
    default:
        jsonResponse(['error' => true, 'message' => 'Acción no válida'], 400);
}

// ============================================
// FUNCIONES DE AUTENTICACIÓN
// ============================================

function handleLogin($pdo, $input) {
    if (!isset($input['email']) || !isset($input['password'])) {
        jsonResponse(['error' => true, 'message' => 'Email y contraseña son requeridos'], 400);
    }

    $email = filter_var($input['email'], FILTER_VALIDATE_EMAIL);
    if (!$email) {
        jsonResponse(['error' => true, 'message' => 'Email no válido'], 400);
    }

    try {
        // Buscar usuario por email
        $stmt = $pdo->prepare("
            SELECT u.*, m.especialidad, m.plaza_id 
            FROM usuarios u
            LEFT JOIN maestros m ON u.email = m.email
            WHERE u.email = :email
        ");
        $stmt->execute(['email' => $email]);
        $user = $stmt->fetch();

        if (!$user) {
            jsonResponse(['error' => true, 'message' => 'Credenciales inválidas'], 401);
        }

        // Verificar contraseña
        if (!password_verify($input['password'], $user['password_hash'])) {
            jsonResponse(['error' => true, 'message' => 'Credenciales inválidas'], 401);
        }

        // Crear sesión
        $_SESSION['user_id'] = $user['id'];
        $_SESSION['email'] = $user['email'];
        $_SESSION['nombre'] = $user['nombre'];
        $_SESSION['role'] = $user['role'];

        // Parsear roles y permisos personalizados
        $rolesAdicionales = null;
        if (!empty($user['roles_adicionales'])) {
            $rolesAdicionales = json_decode($user['roles_adicionales'], true);
        }
        
        $permisosPersonalizados = null;
        if (!empty($user['permisos_personalizados'])) {
            $permisosPersonalizados = json_decode($user['permisos_personalizados'], true);
        }

        // Respuesta exitosa
        jsonResponse([
            'error' => false,
            'data' => [
                'user' => [
                    'id' => $user['id'],
                    'email' => $user['email'],
                    'nombre' => $user['nombre'],
                    'role' => $user['role'],
                    'avatar_url' => $user['avatar_url'],
                    'especialidad' => $user['especialidad'] ?? null,
                    'plaza_id' => $user['plaza_id'] ?? null,
                    'roles_adicionales' => $rolesAdicionales,
                    'permisos_personalizados' => $permisosPersonalizados
                ],
                'session' => [
                    'access_token' => session_id(),
                    'expires_at' => time() + (60 * 60 * 24) // 24 horas
                ]
            ]
        ]);

    } catch (PDOException $e) {
        error_log("Error en login: " . $e->getMessage());
        jsonResponse(['error' => true, 'message' => 'Error en el servidor'], 500);
    }
}

function handleLogout() {
    session_destroy();
    jsonResponse(['error' => false, 'message' => 'Sesión cerrada exitosamente']);
}

function handleGetSession() {
    if (!isset($_SESSION['user_id'])) {
        jsonResponse([
            'error' => false,
            'data' => ['user' => null, 'session' => null]
        ]);
    }

    $pdo = getDBConnection();
    
    try {
        $stmt = $pdo->prepare("
            SELECT u.*, m.especialidad, m.plaza_id 
            FROM usuarios u
            LEFT JOIN maestros m ON u.email = m.email
            WHERE u.id = :id
        ");
        $stmt->execute(['id' => $_SESSION['user_id']]);
        $user = $stmt->fetch();

        if (!$user) {
            session_destroy();
            jsonResponse([
                'error' => false,
                'data' => ['user' => null, 'session' => null]
            ]);
        }

        // Parsear roles y permisos personalizados
        $rolesAdicionales = null;
        if (!empty($user['roles_adicionales'])) {
            $rolesAdicionales = json_decode($user['roles_adicionales'], true);
        }
        
        $permisosPersonalizados = null;
        if (!empty($user['permisos_personalizados'])) {
            $permisosPersonalizados = json_decode($user['permisos_personalizados'], true);
        }

        jsonResponse([
            'error' => false,
            'data' => [
                'user' => [
                    'id' => $user['id'],
                    'email' => $user['email'],
                    'nombre' => $user['nombre'],
                    'role' => $user['role'],
                    'avatar_url' => $user['avatar_url'],
                    'especialidad' => $user['especialidad'] ?? null,
                    'plaza_id' => $user['plaza_id'] ?? null,
                    'roles_adicionales' => $rolesAdicionales,
                    'permisos_personalizados' => $permisosPersonalizados
                ],
                'session' => [
                    'access_token' => session_id(),
                    'expires_at' => time() + (60 * 60 * 24)
                ]
            ]
        ]);

    } catch (PDOException $e) {
        error_log("Error en getSession: " . $e->getMessage());
        jsonResponse(['error' => true, 'message' => 'Error en el servidor'], 500);
    }
}

function handleSignup($pdo, $input) {
    validateSession(); // Solo admin puede crear usuarios
    
    $currentUser = getCurrentUser();
    if ($currentUser['role'] !== 'administrador') {
        jsonResponse(['error' => true, 'message' => 'No tienes permisos para crear usuarios'], 403);
    }

    // Validar datos requeridos
    $required = ['email', 'password', 'nombre', 'role'];
    foreach ($required as $field) {
        if (!isset($input[$field]) || empty($input[$field])) {
            jsonResponse(['error' => true, 'message' => "El campo $field es requerido"], 400);
        }
    }

    $email = filter_var($input['email'], FILTER_VALIDATE_EMAIL);
    if (!$email) {
        jsonResponse(['error' => true, 'message' => 'Email no válido'], 400);
    }

    // Validar role
    $validRoles = ['administrador', 'jefe_academico', 'supervisor', 'maestro'];
    if (!in_array($input['role'], $validRoles)) {
        jsonResponse(['error' => true, 'message' => 'Role no válido'], 400);
    }

    try {
        // Verificar si el email ya existe
        $stmt = $pdo->prepare("SELECT id FROM usuarios WHERE email = :email");
        $stmt->execute(['email' => $email]);
        if ($stmt->fetch()) {
            jsonResponse(['error' => true, 'message' => 'El email ya está registrado'], 400);
        }

        // Generar UUID
        $stmt = $pdo->prepare("SELECT UUID() as uuid");
        $stmt->execute();
        $uuid = $stmt->fetch()['uuid'];

        // Hash de la contraseña
        $passwordHash = password_hash($input['password'], PASSWORD_BCRYPT);

        // Iniciar transacción
        $pdo->beginTransaction();

        // Insertar en usuarios
        $stmt = $pdo->prepare("
            INSERT INTO usuarios (id, email, password_hash, nombre, role)
            VALUES (:id, :email, :password_hash, :nombre, :role)
        ");
        $stmt->execute([
            'id' => $uuid,
            'email' => $email,
            'password_hash' => $passwordHash,
            'nombre' => $input['nombre'],
            'role' => $input['role']
        ]);

        // Insertar en maestros
        $stmt = $pdo->prepare("
            INSERT INTO maestros (email, nombre, especialidad, dias_disponibles, horas_disponibilidad, max_horas_semanales, plaza_id, horas_extra, tipo_contratacion)
            VALUES (:email, :nombre, :especialidad, :dias_disponibles, :horas_disponibilidad, :max_horas_semanales, :plaza_id, :horas_extra, :tipo_contratacion)
        ");
        $stmt->execute([
            'email' => $email,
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

        jsonResponse([
            'error' => false,
            'data' => [
                'user' => [
                    'id' => $uuid,
                    'email' => $email,
                    'nombre' => $input['nombre'],
                    'role' => $input['role']
                ]
            ]
        ], 201);

    } catch (PDOException $e) {
        $pdo->rollBack();
        error_log("Error en signup: " . $e->getMessage());
        jsonResponse(['error' => true, 'message' => 'Error al crear usuario'], 500);
    }
}

function handleUpdateProfile($pdo, $input) {
    validateSession();
    
    $currentUser = getCurrentUser();
    $userId = $input['user_id'] ?? $currentUser['id'];
    
    // Solo admin puede editar otros usuarios
    if ($userId !== $currentUser['id'] && $currentUser['role'] !== 'administrador') {
        jsonResponse(['error' => true, 'message' => 'No tienes permisos'], 403);
    }

    try {
        $pdo->beginTransaction();

        // Actualizar usuarios
        $updates = [];
        $params = ['id' => $userId];

        if (isset($input['nombre'])) {
            $updates[] = "nombre = :nombre";
            $params['nombre'] = $input['nombre'];
        }
        if (isset($input['avatar_url'])) {
            $updates[] = "avatar_url = :avatar_url";
            $params['avatar_url'] = $input['avatar_url'];
        }
        if (isset($input['password']) && !empty($input['password'])) {
            $updates[] = "password_hash = :password_hash";
            $params['password_hash'] = password_hash($input['password'], PASSWORD_DEFAULT);
        }

        if (!empty($updates)) {
            $sql = "UPDATE usuarios SET " . implode(', ', $updates) . " WHERE id = :id";
            $stmt = $pdo->prepare($sql);
            $stmt->execute($params);
        }

        // Actualizar maestros si es necesario
        if (isset($input['especialidad']) || isset($input['dias_disponibles']) || isset($input['horas_disponibilidad'])) {
            $maestroUpdates = [];
            $maestroParams = ['email' => $currentUser['email']];

            if (isset($input['especialidad'])) {
                $maestroUpdates[] = "especialidad = :especialidad";
                $maestroParams['especialidad'] = $input['especialidad'];
            }
            if (isset($input['dias_disponibles'])) {
                $maestroUpdates[] = "dias_disponibles = :dias_disponibles";
                $maestroParams['dias_disponibles'] = json_encode($input['dias_disponibles']);
            }
            if (isset($input['horas_disponibilidad'])) {
                $maestroUpdates[] = "horas_disponibilidad = :horas_disponibilidad";
                $maestroParams['horas_disponibilidad'] = json_encode($input['horas_disponibilidad']);
            }

            if (!empty($maestroUpdates)) {
                $sql = "UPDATE maestros SET " . implode(', ', $maestroUpdates) . " WHERE email = :email";
                $stmt = $pdo->prepare($sql);
                $stmt->execute($maestroParams);
            }
        }

        $pdo->commit();

        jsonResponse([
            'error' => false,
            'message' => 'Perfil actualizado exitosamente'
        ]);

    } catch (PDOException $e) {
        $pdo->rollBack();
        error_log("Error en updateProfile: " . $e->getMessage());
        jsonResponse(['error' => true, 'message' => 'Error al actualizar perfil'], 500);
    }
}
