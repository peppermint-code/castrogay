<?php
/**
 * Manejo de subida de archivos
 */

require_once 'config.php';

header('Content-Type: application/json');

// Obtener conexión a la base de datos
$pdo = getDBConnection();

// Verificar autenticación
if (!isset($_SESSION['user_id'])) {
    http_response_code(401);
    echo json_encode(['error' => true, 'message' => 'No autenticado']);
    exit;
}

// Verificar que sea POST
if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    http_response_code(405);
    echo json_encode(['error' => true, 'message' => 'Método no permitido']);
    exit;
}

// Verificar que se envió un archivo
if (!isset($_FILES['avatar']) || $_FILES['avatar']['error'] !== UPLOAD_ERR_OK) {
    http_response_code(400);
    echo json_encode(['error' => true, 'message' => 'No se recibió el archivo o hubo un error en la subida']);
    exit;
}

$file = $_FILES['avatar'];
$userId = $_SESSION['user_id'];

// Validar tipo de archivo
$allowedTypes = ['image/jpeg', 'image/jpg', 'image/png', 'image/gif', 'image/webp'];
$fileType = mime_content_type($file['tmp_name']);

if (!in_array($fileType, $allowedTypes)) {
    http_response_code(400);
    echo json_encode(['error' => true, 'message' => 'Tipo de archivo no permitido. Solo se aceptan imágenes (JPG, PNG, GIF, WEBP)']);
    exit;
}

// Validar tamaño (máximo 5MB)
$maxSize = 5 * 1024 * 1024; // 5MB en bytes
if ($file['size'] > $maxSize) {
    http_response_code(400);
    echo json_encode(['error' => true, 'message' => 'El archivo es demasiado grande. Tamaño máximo: 5MB']);
    exit;
}

// Crear nombre único para el archivo
$fileExt = pathinfo($file['name'], PATHINFO_EXTENSION);
$fileName = $userId . '-' . time() . '.' . $fileExt;

// Ruta de destino (relativa a la carpeta server)
$uploadDir = dirname(__DIR__) . '/public/uploads/avatars/';
$uploadPath = $uploadDir . $fileName;

// Crear directorio si no existe
if (!is_dir($uploadDir)) {
    mkdir($uploadDir, 0755, true);
}

// Eliminar avatar anterior si existe
try {
    $stmt = $pdo->prepare("SELECT avatar_url FROM usuarios WHERE id = ?");
    $stmt->execute([$userId]);
    $user = $stmt->fetch(PDO::FETCH_ASSOC);
    
    if ($user && $user['avatar_url']) {
        // Extraer nombre de archivo de la URL
        $oldFileName = basename($user['avatar_url']);
        $oldFilePath = $uploadDir . $oldFileName;
        if (file_exists($oldFilePath)) {
            unlink($oldFilePath);
        }
    }
} catch (Exception $e) {
    // Continuar aunque falle la eliminación del archivo anterior
}

// Mover archivo subido
if (!move_uploaded_file($file['tmp_name'], $uploadPath)) {
    http_response_code(500);
    echo json_encode(['error' => true, 'message' => 'Error al guardar el archivo']);
    exit;
}

// URL pública del archivo (la ruta /public/ es accesible desde Apache)
$avatarUrl = 'http://localhost/sistemauas2/public/uploads/avatars/' . $fileName;

// Actualizar base de datos
try {
    $stmt = $pdo->prepare("UPDATE usuarios SET avatar_url = ? WHERE id = ?");
    $stmt->execute([$avatarUrl, $userId]);
    
    echo json_encode([
        'error' => false,
        'message' => 'Foto de perfil actualizada correctamente',
        'avatar_url' => $avatarUrl
    ]);
} catch (PDOException $e) {
    // Si falla la BD, eliminar el archivo subido
    if (file_exists($uploadPath)) {
        unlink($uploadPath);
    }
    
    http_response_code(500);
    echo json_encode(['error' => true, 'message' => 'Error al actualizar la base de datos: ' . $e->getMessage()]);
}
