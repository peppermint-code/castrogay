<?php
/**
 * Configuración de la base de datos MySQL
 * Sistema de Gestión de Horarios UAS
 */

// Configuración de la base de datos
define('DB_HOST', 'localhost');
define('DB_NAME', 'sistema_horarios');
define('DB_USER', 'root');
define('DB_PASS', ''); 

// Configuración de la aplicación
define('APP_NAME', 'Sistema de Gestión de Horarios UAS');
define('APP_VERSION', '2.0.0');

// Configuración de sesión
ini_set('session.cookie_httponly', 1);
ini_set('session.use_only_cookies', 1);
ini_set('session.cookie_secure', 0); // Cambiar a 1 en producción con HTTPS
session_start();

// Conexión a la base de datos
function getDBConnection() {
    try {
        $dsn = "mysql:host=" . DB_HOST . ";dbname=" . DB_NAME . ";charset=utf8mb4";
        $options = [
            PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
            PDO::ATTR_EMULATE_PREPARES => false,
        ];
        
        $pdo = new PDO($dsn, DB_USER, DB_PASS, $options);
        return $pdo;
    } catch (PDOException $e) {
        error_log("Error de conexión: " . $e->getMessage());
        http_response_code(500);
        echo json_encode([
            'error' => true,
            'message' => 'Error de conexión a la base de datos'
        ]);
        exit;
    }
}

// Función para responder JSON
function jsonResponse($data, $statusCode = 200) {
    http_response_code($statusCode);
    header('Content-Type: application/json; charset=utf-8');
    echo json_encode($data, JSON_UNESCAPED_UNICODE);
    exit;
}

// Función para validar sesión
function validateSession() {
    if (!isset($_SESSION['user_id']) || !isset($_SESSION['email'])) {
        jsonResponse([
            'error' => true,
            'message' => 'Sesión no válida'
        ], 401);
    }
}

// Función para obtener usuario actual
function getCurrentUser() {
    validateSession();
    return [
        'id' => $_SESSION['user_id'],
        'email' => $_SESSION['email'],
        'nombre' => $_SESSION['nombre'] ?? '',
        'role' => $_SESSION['role'] ?? 'maestro'
    ];
}

// Headers CORS
$origin = $_SERVER['HTTP_ORIGIN'] ?? 'http://localhost:3000';
header("Access-Control-Allow-Origin: $origin");
header('Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type, Authorization');
header('Access-Control-Allow-Credentials: true');

// Manejar preflight requests
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit;
}
