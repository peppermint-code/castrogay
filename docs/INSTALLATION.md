# 📦 Guía de Instalación Completa

## Tabla de Contenidos
- [Requisitos Previos](#requisitos-previos)
- [Instalación de XAMPP](#instalación-de-xampp)
- [Configuración del Sistema](#configuración-del-sistema)
- [Configuración de la Base de Datos](#configuración-de-la-base-de-datos)
- [Verificación de la Instalación](#verificación-de-la-instalación)
- [Solución de Problemas](#solución-de-problemas)

---

## Requisitos Previos

### Hardware
- **Procesador**: 2 GHz o superior (2 núcleos recomendado)
- **RAM**: 2 GB mínimo (4 GB recomendado)
- **Espacio en disco**: 1 GB libre

### Software
- **Sistema Operativo**: Windows 10/11, macOS 10.15+, o Linux (Ubuntu 20.04+)
- **Navegador Web**: Chrome 90+, Firefox 88+, Edge 90+, o Safari 14+
- **XAMPP**: Versión 8.0 o superior

---

## Instalación de XAMPP

### Windows

1. **Descargar XAMPP**
   - Visitar: https://www.apachefriends.org/download.html
   - Descargar la versión 8.0 o superior para Windows

2. **Ejecutar el instalador**
   ```
   - Hacer doble clic en xampp-windows-x64-X.X.X-installer.exe
   - Si aparece advertencia de UAC, hacer clic en "Sí"
   ```

3. **Seleccionar componentes**
   - Apache ✅
   - MySQL ✅
   - PHP ✅
   - phpMyAdmin ✅
   - (Los demás son opcionales)

4. **Elegir directorio de instalación**
   - Por defecto: `C:\xampp`
   - Se recomienda mantener la ruta por defecto

5. **Completar instalación**
   - Hacer clic en "Next" hasta finalizar
   - Desmarcar "Learn more about Bitnami" (opcional)

6. **Iniciar XAMPP Control Panel**
   - Ejecutar `C:\xampp\xampp-control.exe`
   - Hacer clic en "Start" para Apache y MySQL
   - Los módulos deben mostrar fondo verde cuando estén activos

### macOS

1. **Descargar XAMPP**
   - Visitar: https://www.apachefriends.org/download.html
   - Descargar versión para macOS

2. **Montar la imagen DMG**
   ```bash
   # Abrir el archivo .dmg descargado
   # Arrastrar XAMPP a la carpeta Aplicaciones
   ```

3. **Dar permisos de ejecución**
   ```bash
   sudo chmod +x /Applications/XAMPP/xamppfiles/xampp
   ```

4. **Iniciar XAMPP**
   ```bash
   sudo /Applications/XAMPP/xamppfiles/xampp start
   ```

### Linux (Ubuntu/Debian)

1. **Descargar XAMPP**
   ```bash
   cd /tmp
   wget https://www.apachefriends.org/xampp-files/8.2.4/xampp-linux-x64-8.2.4-0-installer.run
   ```

2. **Dar permisos y ejecutar**
   ```bash
   chmod +x xampp-linux-x64-*.run
   sudo ./xampp-linux-x64-*.run
   ```

3. **Iniciar XAMPP**
   ```bash
   sudo /opt/lampp/lampp start
   ```

---

## Configuración del Sistema

### Paso 1: Obtener el código

#### Opción A: Clonar desde Git (recomendado)
```bash
# Windows (PowerShell)
cd C:\xampp\htdocs
git clone https://github.com/Frankz1997/Sistema-De-Horarios.git sistemauas2

# macOS/Linux
cd /Applications/XAMPP/xamppfiles/htdocs  # macOS
# o
cd /opt/lampp/htdocs  # Linux
git clone https://github.com/Frankz1997/Sistema-De-Horarios.git sistemauas2
```

#### Opción B: Descargar ZIP
1. Ir a: https://github.com/Frankz1997/Sistema-De-Horarios
2. Clic en "Code" → "Download ZIP"
3. Extraer el contenido en:
   - Windows: `C:\xampp\htdocs\sistemauas2`
   - macOS: `/Applications/XAMPP/xamppfiles/htdocs/sistemauas2`
   - Linux: `/opt/lampp/htdocs/sistemauas2`

### Paso 2: Verificar estructura de archivos

Asegúrate de que la estructura sea correcta:
```
C:\xampp\htdocs\sistemauas2\
├── public\
│   ├── index.html
│   ├── css\
│   └── js\
├── server\
│   ├── api.php
│   ├── auth.php
│   └── config.php
└── database\
    └── mysql_schema_final.sql
```

### Paso 3: Configurar permisos (Linux/macOS)

```bash
# Dar permisos de lectura/escritura
sudo chown -R daemon:daemon /opt/lampp/htdocs/sistemauas2  # Linux
# o
sudo chown -R _www:_www /Applications/XAMPP/xamppfiles/htdocs/sistemauas2  # macOS

# Dar permisos de ejecución a scripts PHP
sudo chmod -R 755 /path/to/sistemauas2
```

---

## Configuración de la Base de Datos

### Paso 1: Acceder a phpMyAdmin

1. Abrir navegador
2. Ir a: `http://localhost/phpmyadmin`
3. Usuario por defecto: `root`
4. Contraseña: (dejar en blanco)

### Paso 2: Crear la base de datos

#### Opción A: Desde phpMyAdmin (GUI)

1. Hacer clic en "Nueva" en el panel izquierdo
2. Nombre de la base de datos: `sistema_horarios`
3. Cotejamiento: `utf8mb4_general_ci`
4. Hacer clic en "Crear"

#### Opción B: Desde línea de comandos

```bash
# Windows
cd C:\xampp\mysql\bin
mysql -u root -e "CREATE DATABASE sistema_horarios CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;"

# macOS/Linux
/opt/lampp/bin/mysql -u root -e "CREATE DATABASE sistema_horarios CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;"
```

### Paso 3: Importar el esquema

#### Opción A: Desde phpMyAdmin

1. Seleccionar la base de datos `sistema_horarios` en el panel izquierdo
2. Hacer clic en la pestaña "Importar"
3. Hacer clic en "Seleccionar archivo"
4. Navegar a `C:\xampp\htdocs\sistemauas2\database\mysql_schema_final.sql`
5. Hacer clic en "Continuar" en la parte inferior
6. Esperar confirmación: "Importación finalizada correctamente"

#### Opción B: Desde línea de comandos

```bash
# Windows
cd C:\xampp\htdocs\sistemauas2\database
C:\xampp\mysql\bin\mysql -u root sistema_horarios < mysql_schema_final.sql

# macOS/Linux
cd /path/to/sistemauas2/database
/opt/lampp/bin/mysql -u root sistema_horarios < mysql_schema_final.sql
```

### Paso 4: Verificar tablas creadas

En phpMyAdmin, deberías ver estas tablas:
- ✅ aulas
- ✅ carreras
- ✅ asignaturas
- ✅ usuarios
- ✅ maestros
- ✅ plazas
- ✅ periodos_academicos
- ✅ carga_academica
- ✅ horarios
- ✅ grupos

### Paso 5: Configurar conexión a BD

Editar el archivo `server/config.php`:

```php
<?php
// Configuración de la base de datos
define('DB_HOST', 'localhost');
define('DB_NAME', 'sistema_horarios');
define('DB_USER', 'root');
define('DB_PASS', '');  // Dejar vacío si no hay contraseña
define('DB_CHARSET', 'utf8mb4');

// Si cambiaste la contraseña de MySQL, actualiza DB_PASS:
// define('DB_PASS', 'tu_contraseña');
```

---

## Verificación de la Instalación

### Paso 1: Verificar servicios de XAMPP

En XAMPP Control Panel:
- ✅ Apache: Estado "Running" (fondo verde)
- ✅ MySQL: Estado "Running" (fondo verde)

Si no están activos:
1. Hacer clic en "Start" junto a cada servicio
2. Si aparece error de puerto, ver [Solución de Problemas](#solución-de-problemas)

### Paso 2: Probar conexión a base de datos

1. Abrir navegador
2. Ir a: `http://localhost/sistemauas2/server/test_db.php`
3. Deberías ver: "✅ Conexión exitosa a la base de datos"
4. Si ves errores, revisar credenciales en `config.php`

### Paso 3: Acceder al sistema

1. Ir a: `http://localhost/sistemauas2`
2. Deberías ver la página de inicio de sesión
3. Credenciales por defecto:
   - **Email**: `admin@admin.com`
   - **Contraseña**: `123456`

### Paso 4: Verificar funcionalidades básicas

Una vez dentro:
1. ✅ El dashboard debe cargar correctamente
2. ✅ El sidebar debe mostrar todos los módulos (eres admin)
3. ✅ Probar navegación entre módulos
4. ✅ Verificar que el tema claro/oscuro funcione
5. ✅ Revisar que "Mi Perfil" cargue tus datos

### Paso 5: Cambiar contraseña de administrador

🔒 **¡IMPORTANTE!** Se recomienda cambiar la contraseña por defecto:

1. Ir a "Mi Perfil" en el sidebar
2. Hacer clic en "Cambiar Contraseña"
3. Contraseña actual: `123456`
4. Ingresar nueva contraseña segura (mínimo 8 caracteres)
5. Guardar cambios

**Nota**: El sistema requiere mínimo 6 caracteres para la contraseña.

---

## Solución de Problemas

### Problema: Apache no inicia (Puerto 80 ocupado)

**Síntoma**: Error "Port 80 in use by..."

**Solución**:

#### Windows
1. Identificar proceso usando puerto 80:
   ```powershell
   netstat -ano | findstr :80
   ```

2. Detener IIS si está activo:
   ```powershell
   net stop was /y
   iisreset /stop
   ```

3. O cambiar puerto de Apache:
   - Editar `C:\xampp\apache\conf\httpd.conf`
   - Buscar: `Listen 80`
   - Cambiar a: `Listen 8080`
   - Reiniciar Apache
   - Acceder con: `http://localhost:8080/sistemauas2`

### Problema: MySQL no inicia (Puerto 3306 ocupado)

**Síntoma**: Error "Port 3306 in use by..."

**Solución**:
1. Detener otros servicios MySQL:
   - Abrir "services.msc"
   - Buscar "MySQL" o "MySQL80"
   - Hacer clic derecho → Detener

2. O cambiar puerto de MySQL:
   - Editar `C:\xampp\mysql\bin\my.ini`
   - Buscar: `port=3306`
   - Cambiar a: `port=3307`
   - Actualizar `config.php`: `define('DB_HOST', 'localhost:3307');`

### Problema: Error de conexión a base de datos

**Síntoma**: "Connection failed" o "Access denied"

**Soluciones**:

1. Verificar credenciales en `config.php`
2. Verificar que MySQL esté corriendo
3. Probar conexión manual:
   ```bash
   # Windows
   C:\xampp\mysql\bin\mysql -u root -p
   
   # Ingresar contraseña (Enter si no hay)
   # Si conecta, el problema es la configuración
   ```

4. Resetear contraseña de MySQL:
   ```sql
   ALTER USER 'root'@'localhost' IDENTIFIED BY '';
   FLUSH PRIVILEGES;
   ```

### Problema: Página en blanco al acceder

**Posibles causas y soluciones**:

1. **Error de PHP**: Ver log de errores
   ```
   C:\xampp\apache\logs\error.log
   ```

2. **Permisos de archivo**: Verificar que todos los archivos sean accesibles

3. **Cache del navegador**: Limpiar cache (Ctrl+Shift+Del)

4. **Revisar consola del navegador** (F12):
   - Si hay errores 404, verificar rutas
   - Si hay errores CORS, verificar configuración de Apache

### Problema: "Access Denied" al iniciar sesión

**Solución**: Resetear contraseña de admin

1. Ir a phpMyAdmin
2. Seleccionar base de datos `sistema_horarios`
3. Abrir tabla `usuarios`
4. Buscar usuario con email `admin@admin.com`
5. Editar campo `password`
6. Pegar este hash (contraseña: `123456`):
   ```
   $2y$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lhS2
   ```
7. Guardar cambios

### Problema: Módulos no cargan o errores JavaScript

**Solución**:

1. Abrir consola del navegador (F12)
2. Verificar errores específicos
3. Limpiar cache del navegador
4. Recargar con Ctrl+F5 (recarga forzada)
5. Verificar que todos los archivos JS existan:
   ```
   public/js/main.js
   public/js/state.js
   public/js/api.js
   public/js/auth.js
   etc.
   ```

### Problema: Permisos en Linux/macOS

**Solución**:
```bash
# Dar permisos correctos
sudo chown -R www-data:www-data /path/to/sistemauas2  # Linux
sudo chown -R _www:_www /path/to/sistemauas2  # macOS

sudo chmod -R 755 /path/to/sistemauas2
sudo chmod -R 777 /path/to/sistemauas2/uploads  # Si hay carpeta de uploads
```

---

## Configuración Avanzada

### Configurar HTTPS (Opcional)

Para habilitar HTTPS local:

1. Generar certificado autofirmado
2. Configurar Apache para SSL
3. Ver guía completa en: [docs/SSL_SETUP.md](SSL_SETUP.md)

### Optimización de Rendimiento

1. **Aumentar límites de PHP** (`C:\xampp\php\php.ini`):
   ```ini
   upload_max_filesize = 64M
   post_max_size = 64M
   max_execution_time = 300
   memory_limit = 256M
   ```

2. **Habilitar caché de PHP (OPcache)**:
   ```ini
   [opcache]
   opcache.enable=1
   opcache.memory_consumption=128
   opcache.max_accelerated_files=4000
   ```

3. Reiniciar Apache después de cambios

### Backup Automático

Crear script de backup:

```bash
# Windows (PowerShell)
$fecha = Get-Date -Format "yyyy-MM-dd"
C:\xampp\mysql\bin\mysqldump -u root sistema_horarios > "C:\backups\sistema_horarios_$fecha.sql"

# Linux/macOS (Bash)
#!/bin/bash
fecha=$(date +%Y-%m-%d)
/opt/lampp/bin/mysqldump -u root sistema_horarios > /backups/sistema_horarios_$fecha.sql
```

---

## Próximos Pasos

Después de la instalación exitosa:

1. 📖 Leer el [Manual de Usuario](USER_MANUAL.md)
2. 🔐 Revisar [Políticas de Seguridad](../SEGURIDAD.md)
3. 👥 Crear usuarios para tu equipo
4. ⚙️ Configurar preferencias del sistema
5. 📊 Comenzar a cargar datos (carreras, maestros, períodos)

---

## Recursos Adicionales

- [Documentación de XAMPP](https://www.apachefriends.org/documentation.html)
- [PHP Manual](https://www.php.net/manual/es/)
- [MySQL Documentation](https://dev.mysql.com/doc/)
- [Repositorio del Proyecto](https://github.com/Frankz1997/Sistema-De-Horarios)

---

**¿Necesitas ayuda?**
- 🐛 [Reportar un problema](https://github.com/Frankz1997/Sistema-De-Horarios/issues)
- 📧 Email: soporte@informatica.uas.edu.mx
