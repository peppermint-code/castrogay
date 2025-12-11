# Reporte de Vulnerabilidades de Seguridad
**Sistema de Gestión de Horarios UAS**  
**Fecha:** 5 de diciembre de 2025  
**Versión:** 2.0.0

---

## VULNERABILIDADES CRÍTICAS

### 1. **Configuración de Base de Datos Sin Contraseña**
**Archivo:** `server/config.php` (línea 9)  
**Severidad:** CRÍTICA   
**Descripción:**
```php
define('DB_PASS', ''); // Sin contraseña
```
**Riesgo:** Acceso directo a la base de datos sin autenticación.  
**Solución:**
```php
define('DB_PASS', getenv('DB_PASSWORD') ?: 'contraseña_segura_aquí');
```

### 2. **Cookie de Sesión Sin HTTPS (session.cookie_secure = 0)**
**Archivo:** `server/config.php` (línea 16)  
**Severidad:** ALTA 🔴  
**Descripción:**
```php
ini_set('session.cookie_secure', 0); // Permite HTTP sin cifrar
```
**Riesgo:** Las cookies de sesión pueden ser interceptadas en conexiones HTTP (ataque Man-in-the-Middle).  
**Solución:**
```php
ini_set('session.cookie_secure', 1); // Solo HTTPS
ini_set('session.cookie_samesite', 'Strict'); // Protección CSRF
```

### 3. **Falta de Rate Limiting en Login**
**Archivo:** `server/auth.php` (función `handleLogin`)  
**Severidad:** ALTA 🔴  
**Descripción:** No hay límite de intentos de inicio de sesión.  
**Riesgo:** Ataques de fuerza bruta contra contraseñas.  
**Solución:** Implementar límite de intentos (ej: 5 intentos cada 15 minutos).

### 4. **Inyección SQL en genericCRUD**
**Archivo:** `server/api.php` (líneas 590-640)  
**Severidad:** CRÍTICA  
**Descripción:**
```php
$sql = "INSERT INTO $table (" . implode(', ', $fields) . ")..."; // $table no validado
$data = $pdo->query("SELECT * FROM $table ORDER BY id")->fetchAll(); // Concatenación directa
```
**Riesgo:** Si `$table` viene de parámetros GET sin validar, puede inyectarse SQL.  
**Solución:** Whitelist de tablas permitidas:
```php
$allowedTables = ['maestros', 'asignaturas', 'aulas', 'carreras', ...];
if (!in_array($table, $allowedTables)) {
    jsonResponse(['error' => true, 'message' => 'Tabla no válida'], 400);
}
```

---

## 🟠 VULNERABILIDADES ALTAS

### 5. **XSS (Cross-Site Scripting) en innerHTML**
**Archivos:** Múltiples archivos JS  
**Severidad:** ALTA 🟠  
**Ejemplos:**
- `public/js/views/reticula.js` (líneas 414, 430, 439, 547)
- `public/js/views/reportes.js` (líneas 372, 373, 384)
- `public/js/views/maestros.js` (líneas 296, 304, 442)
- `public/js/components/custom-select.js` (línea 48)

**Descripción:** Uso de `innerHTML` con datos no sanitizados.  
**Riesgo:** Ejecución de scripts maliciosos si un usuario malintencionado inyecta código.  
**Ejemplo de ataque:**
```javascript
maestro.nombre = '<img src=x onerror="alert(document.cookie)">';
```
**Solución:** Usar `textContent` para texto plano o sanitizar con DOMPurify:
```javascript
// Vulnerable
element.innerHTML = `<span>${user.input}</span>`;

// Seguro
element.textContent = user.input;
// o
import DOMPurify from 'dompurify';
element.innerHTML = DOMPurify.sanitize(user.input);
```

### 6. **Falta de Validación de Autorización en Operaciones**
**Archivo:** `server/api.php` (múltiples handlers)  
**Severidad:** ALTA 🟠  
**Descripción:** Algunos endpoints no validan si el usuario tiene permisos para la operación.  
**Ejemplo:** Un maestro podría intentar eliminar o editar datos de otros maestros.  
**Solución:** Implementar validación de roles en cada handler:
```php
function handleMaestros($pdo, $method, $action, $id, $input) {
    $currentUser = getCurrentUser();
    
    // Validar que solo admin o el propio maestro puede editar
    if ($method === 'PUT' && $id !== $currentUser['email'] && $currentUser['role'] !== 'administrador') {
        jsonResponse(['error' => true, 'message' => 'No autorizado'], 403);
    }
    // ...
}
```

### 7. **Exposición de Información Sensible en Logs**
**Archivo:** `server/api.php` (múltiples líneas)  
**Severidad:** MEDIA-ALTA 🟠  
**Descripción:**
```php
error_log("📝 INSERT Data: " . json_encode($input)); //Puede incluir contraseñas
```
**Riesgo:** Contraseñas y datos sensibles registrados en logs del servidor.  
**Solución:** Filtrar datos sensibles antes de registrar:
```php
$safeInput = $input;
unset($safeInput['password'], $safeInput['password_hash']);
error_log("📝 INSERT Data: " . json_encode($safeInput));
```

---

## 🟡 VULNERABILIDADES MEDIAS

### 8. **Falta de CSRF Protection**
**Severidad:** MEDIA 🟡  
**Descripción:** No hay tokens CSRF en formularios o peticiones POST/PUT/DELETE.  
**Riesgo:** Un sitio malicioso puede hacer peticiones en nombre del usuario autenticado.  
**Solución:** Implementar tokens CSRF:
```php
// Generar token
$_SESSION['csrf_token'] = bin2hex(random_bytes(32));

// Validar en cada petición POST/PUT/DELETE
if (!isset($_POST['csrf_token']) || $_POST['csrf_token'] !== $_SESSION['csrf_token']) {
    jsonResponse(['error' => true, 'message' => 'Token CSRF inválido'], 403);
}
```

### 9. **Validación de Tipos de Archivo Insuficiente**
**Archivo:** `server/upload.php` (si existe)  
**Severidad:** MEDIA 🟡  
**Descripción:** No se validó extensión y tipo MIME de archivos subidos.  
**Riesgo:** Subida de archivos ejecutables maliciosos (PHP, exe, etc.).  
**Solución:**
```php
$allowedTypes = ['image/jpeg', 'image/png', 'image/gif'];
$allowedExtensions = ['jpg', 'jpeg', 'png', 'gif'];

if (!in_array($fileType, $allowedTypes) || !in_array($extension, $allowedExtensions)) {
    die('Tipo de archivo no permitido');
}
```

### 10. **Configuración CORS Permisiva**
**Archivo:** `server/config.php` (líneas 72-76)  
**Severidad:** MEDIA 🟡  
**Descripción:**
```php
$origin = $_SERVER['HTTP_ORIGIN'] ?? 'http://localhost:3000';
header("Access-Control-Allow-Origin: $origin"); //Acepta cualquier origen
```
**Riesgo:** Cualquier sitio web puede hacer peticiones a la API.  
**Solución:** Lista blanca de orígenes:
```php
$allowedOrigins = ['http://localhost:3000', 'https://tudominio.com'];
$origin = $_SERVER['HTTP_ORIGIN'] ?? '';
if (in_array($origin, $allowedOrigins)) {
    header("Access-Control-Allow-Origin: $origin");
}
```

### 11. **Almacenamiento de Tema en localStorage**
**Archivo:** `public/js/main.js` (línea 535)  
**Severidad:** BAJA-MEDIA 🟡  
**Descripción:** Uso de `localStorage` para preferencias (tema).  
**Riesgo:** Vulnerable a XSS si se almacenan datos sensibles. Actualmente solo guarda el tema, riesgo bajo.  
**Recomendación:** No almacenar información sensible en localStorage. Para el tema es aceptable.

---

## 🟢 BUENAS PRÁCTICAS IMPLEMENTADAS

✅ **Uso de PDO con Prepared Statements** - Protección contra SQL Injection en la mayoría de queries.  
✅ **Password Hashing con bcrypt** - Contraseñas hasheadas con `password_hash()`.  
✅ **Validación de sesión** - `validateSession()` verifica autenticación en `api.php`.  
✅ **Validación de email** - `filter_var($email, FILTER_VALIDATE_EMAIL)` en `auth.php`.  
✅ **Validación de roles** - Lista de roles permitidos en signup.  
✅ **HttpOnly en cookies** - `session.cookie_httponly = 1` protege contra XSS en cookies.  
✅ **Uso de textContent** - En varios lugares se usa `textContent` en lugar de `innerHTML`.  
✅ **Try-catch en operaciones críticas** - Manejo de errores en transacciones DB.

---

## 📋 PLAN DE ACCIÓN RECOMENDADO

### PRIORIDAD 1 (Inmediato - Crítico)
1. ✅ Agregar contraseña a la base de datos
2. ✅ Activar `session.cookie_secure = 1` (requiere HTTPS)
3. ✅ Validar whitelist de tablas en `genericCRUD`
4. ✅ Implementar rate limiting en login

### PRIORIDAD 2 (Corto plazo - Alto)
5. ✅ Sanitizar todos los usos de `innerHTML` con DOMPurify
6. ✅ Implementar validación de autorización por roles
7. ✅ Filtrar datos sensibles de logs

### PRIORIDAD 3 (Mediano plazo - Medio)
8. ✅ Implementar protección CSRF
9. ✅ Validar tipos de archivo en uploads
10. ✅ Configurar CORS con whitelist

### PRIORIDAD 4 (Largo plazo - Mejoras)
11. ✅ Auditoría de seguridad completa
12. ✅ Implementar logging de auditoría
13. ✅ Agregar autenticación de dos factores (2FA)
14. ✅ Implementar Content Security Policy (CSP)

---

## 🛡️ CÓDIGO DE EJEMPLO PARA CORRECCIONES

### Corrección: Whitelist en genericCRUD
```php
function genericCRUD($pdo, $table, $method, $id, $input) {
    //  Whitelist de tablas permitidas
    $allowedTables = [
        'maestros', 'asignaturas', 'aulas', 'edificios', 
        'grupos', 'carreras', 'horarios', 'plazas', 
        'periodos_academicos', 'reticula'
    ];
    
    if (!in_array($table, $allowedTables)) {
        jsonResponse(['error' => true, 'message' => 'Tabla no válida'], 400);
    }
    
    // Resto del código...
}
```

### Corrección: Sanitización XSS
```javascript
//  ANTES (Vulnerable)
element.innerHTML = `<h3>${maestro.nombre}</h3>`;

//  DESPUÉS (Seguro)
const h3 = document.createElement('h3');
h3.textContent = maestro.nombre;
element.appendChild(h3);

// O con librería DOMPurify
import DOMPurify from 'dompurify';
element.innerHTML = DOMPurify.sanitize(`<h3>${maestro.nombre}</h3>`);
```

### Corrección: Rate Limiting
```php
function handleLogin($pdo, $input) {
    $email = filter_var($input['email'], FILTER_VALIDATE_EMAIL);
    
    //  Rate limiting
    $stmt = $pdo->prepare("
        SELECT COUNT(*) as attempts 
        FROM login_attempts 
        WHERE email = :email 
        AND attempt_time > DATE_SUB(NOW(), INTERVAL 15 MINUTE)
    ");
    $stmt->execute(['email' => $email]);
    $attempts = $stmt->fetch()['attempts'];
    
    if ($attempts >= 5) {
        jsonResponse(['error' => true, 'message' => 'Demasiados intentos. Espere 15 minutos.'], 429);
    }
    
    // Resto del código de login...
    
    // Registrar intento fallido
    if (!$loginSuccess) {
        $stmt = $pdo->prepare("INSERT INTO login_attempts (email, attempt_time) VALUES (:email, NOW())");
        $stmt->execute(['email' => $email]);
    }
}
```

---

## 📊 RESUMEN DE RIESGOS

| Severidad | Cantidad | Prioridad |
|-----------|----------|-----------|
| Crítica ⚠️ | 4 | Inmediata |
| Alta 🔴 | 3 | Corto plazo |
| Media 🟡 | 4 | Mediano plazo |
| **TOTAL** | **11** | - |

---

## 📞 CONTACTO Y RECURSOS

**Recursos de seguridad recomendados:**
- OWASP Top 10: https://owasp.org/www-project-top-ten/
- PHP Security Cheat Sheet: https://cheatsheetseries.owasp.org/cheatsheets/PHP_Configuration_Cheat_Sheet.html
- DOMPurify (sanitización XSS): https://github.com/cure53/DOMPurify

**Herramientas de análisis:**
- SonarQube (análisis estático de código)
- OWASP ZAP (escaneo de vulnerabilidades web)
- SQLMap (pruebas de SQL injection)

---

**Nota:** Este reporte fue generado mediante análisis automatizado del código fuente. Se recomienda una auditoría de seguridad profesional antes de poner el sistema en producción.
