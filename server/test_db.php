<?php
/**
 * Script de prueba para verificar usuarios en la base de datos
 */

require_once 'config.php';

try {
    $pdo = getDBConnection();
    
    echo "<h2>Verificación de Usuarios en la Base de Datos</h2>";
    
    // Buscar todos los usuarios
    $stmt = $pdo->query("SELECT id, email, nombre, role, password_hash FROM usuarios");
    $usuarios = $stmt->fetchAll();
    
    echo "<h3>Total de usuarios: " . count($usuarios) . "</h3>";
    
    if (count($usuarios) === 0) {
        echo "<p style='color: red;'><strong>⚠️ NO HAY USUARIOS EN LA BASE DE DATOS</strong></p>";
        echo "<p>Necesitas ejecutar el archivo mysql_schema_final.sql en phpMyAdmin</p>";
    } else {
        echo "<table border='1' cellpadding='10'>";
        echo "<tr><th>ID</th><th>Email</th><th>Nombre</th><th>Role</th><th>Password Hash</th></tr>";
        
        foreach ($usuarios as $user) {
            echo "<tr>";
            echo "<td>" . htmlspecialchars($user['id']) . "</td>";
            echo "<td>" . htmlspecialchars($user['email']) . "</td>";
            echo "<td>" . htmlspecialchars($user['nombre']) . "</td>";
            echo "<td>" . htmlspecialchars($user['role']) . "</td>";
            echo "<td style='font-size: 10px;'>" . htmlspecialchars(substr($user['password_hash'], 0, 30)) . "...</td>";
            echo "</tr>";
        }
        
        echo "</table>";
        
        // Verificar si existe admin@admin.com
        $stmt = $pdo->prepare("SELECT * FROM usuarios WHERE email = :email");
        $stmt->execute(['email' => 'admin@admin.com']);
        $admin = $stmt->fetch();
        
        if ($admin) {
            echo "<h3 style='color: green;'>✅ Usuario admin@admin.com existe</h3>";
            echo "<p><strong>Hash almacenado:</strong> " . htmlspecialchars($admin['password_hash']) . "</p>";
            
            // Verificar si la contraseña funciona
            $password = 'admin123';
            if (password_verify($password, $admin['password_hash'])) {
                echo "<p style='color: green;'><strong>✅ La contraseña 'admin123' ES VÁLIDA</strong></p>";
            } else {
                echo "<p style='color: red;'><strong>❌ La contraseña 'admin123' NO ES VÁLIDA</strong></p>";
                echo "<p>Hash correcto para 'admin123': " . password_hash('admin123', PASSWORD_BCRYPT) . "</p>";
            }
        } else {
            echo "<h3 style='color: red;'>❌ Usuario admin@admin.com NO existe</h3>";
        }
    }
    
} catch (Exception $e) {
    echo "<p style='color: red;'>Error: " . htmlspecialchars($e->getMessage()) . "</p>";
}
