# Arquitectura CSS Modular - Sistema de Horarios UAS

## 📁 Estructura de Archivos

```
public/css/
├── style.css                 # Punto de entrada principal (3.2 KB)
├── variables.css             # Variables CSS y temas (1.9 KB)
├── style-legacy.css          # Backup del CSS original (129.7 KB)
│
├── base/                     # Estilos fundamentales
│   ├── reset.css            # Reset y estilos base HTML/body (1.4 KB)
│   └── animations.css       # Animaciones @keyframes (1.9 KB)
│
├── components/               # Componentes reutilizables
│   ├── buttons.css          # Botones y variantes (1.7 KB)
│   ├── forms.css            # Formularios, inputs, custom-select (14.1 KB)
│   ├── cards.css            # Cards y variantes (10.3 KB)
│   ├── modals.css           # Modales y overlays (15.1 KB)
│   ├── tables.css           # Tablas de datos (3.1 KB)
│   └── toast.css            # Notificaciones toast (1.7 KB)
│
├── layout/                   # Estructura de la aplicación
│   ├── main-layout.css      # Layout principal y contenedores (1.3 KB)
│   ├── navbar.css           # Barra de navegación superior (12.1 KB)
│   └── sidebar.css          # Barra lateral de menú (3.9 KB)
│
├── views/                    # Estilos específicos por vista
│   ├── login.css            # Pantalla de login (4.0 KB)
│   ├── dashboard.css        # Dashboard principal (6.1 KB)
│   ├── horarios.css         # Vista de horarios (8.2 KB)
│   ├── maestros.css         # Vista de maestros (5.3 KB)
│   ├── asignaturas.css      # Vista de asignaturas (0.7 KB)
│   ├── carga-academica.css  # Carga académica (3.2 KB)
│   ├── reticula.css         # Retícula académica (10.3 KB)
│   ├── plazas.css           # Gestión de plazas (8.4 KB)
│   ├── reportes.css         # Reportes y estadísticas (2.1 KB)
│   └── configuraciones.css  # Configuraciones del sistema (2.6 KB)
│
└── utilities/                # Clases helper
    └── utilities.css        # Clases utilitarias (5.0 KB)
```

**Total: 25 archivos modulares | ~113 KB de CSS modular**

---

## 🎯 Principios de Diseño

### 1. **Modularidad**
- Cada archivo tiene una responsabilidad única
- Los módulos son independientes y reutilizables
- Fácil de mantener y escalar

### 2. **Cascada Controlada**
Orden de importación en `style.css`:
```css
Variables → Base → Components → Layout → Views → Utilities
```

### 3. **Nomenclatura BEM**
```css
.component {}                    /* Bloque */
.component__element {}           /* Elemento */
.component--modifier {}          /* Modificador */
```

### 4. **Mobile First**
- Estilos base para móvil
- Media queries para pantallas más grandes
- Responsive por defecto

---

## 📚 Guía de Módulos

### **Variables** (`variables.css`)
Tokens de diseño centralizados:
- **Colores institucionales**: `--uas-blue`, `--uas-gold`
- **Temas**: `:root` (claro) y `[data-theme="dark"]` (oscuro)
- **Espaciado**: `--spacing-*`
- **Sombras**: `--shadow-*`
- **Bordes**: `--radius`, `--border-color`

**Ejemplo de uso:**
```css
.mi-componente {
    background-color: var(--uas-blue);
    padding: var(--spacing-md);
    border-radius: var(--radius);
}
```

### **Base**
- **reset.css**: Normalización de estilos del navegador
- **animations.css**: Animaciones reutilizables (@keyframes)

### **Components**
Componentes reutilizables en toda la aplicación:

#### `buttons.css`
```css
.btn                 /* Base */
.btn-primary        /* Azul UAS */
.btn-secondary      /* Alternativo */
.btn-danger         /* Rojo destructivo */
.btn-ghost          /* Transparente */
.btn-outline        /* Con borde */
```

#### `forms.css`
- `.form-group`: Contenedor de campo
- `.custom-select`: Select personalizado con búsqueda
- `.input-with-icon`: Input con icono
- Validación y mensajes de error

#### `cards.css`
- `.card`: Card base
- `.stat-card`: Estadísticas
- `.maestro-card`: Cards de maestros
- `.profile-card`: Cards de perfil

#### `modals.css`
- `.modal-container`: Overlay
- `.modal-content`: Contenedor del modal
- `.modal-header/body/footer`: Secciones

#### `tables.css`
- `.data-table`: Tablas de datos
- `.report-table`: Tablas de reportes
- Responsive scroll horizontal

#### `toast.css`
- `.toast-container`: Contenedor de notificaciones
- Integración con Toastify

### **Layout**
Estructura principal de la aplicación:

#### `main-layout.css`
```css
.main-layout        /* Contenedor flex principal */
.main-content       /* Área de contenido */
.view               /* Contenedor de vista */
```

#### `navbar.css`
- Barra superior con logo institucional
- Menú de usuario con dropdown
- Theme toggle (claro/oscuro)
- Responsive móvil

#### `sidebar.css`
- Menú lateral de navegación
- Botones de navegación con iconos
- Overlay móvil

### **Views**
Estilos específicos para cada vista de la aplicación:

| Vista | Archivo | Descripción |
|-------|---------|-------------|
| Login | `login.css` | Pantalla de autenticación |
| Dashboard | `dashboard.css` | Panel principal con estadísticas |
| Horarios | `horarios.css` | Calendario de horarios |
| Maestros | `maestros.css` | Gestión de maestros |
| Asignaturas | `asignaturas.css` | Gestión de asignaturas |
| Carga Académica | `carga-academica.css` | Asignación de cargas |
| Retícula | `reticula.css` | Plan de estudios por semestre |
| Plazas | `plazas.css` | Gestión de plazas docentes |
| Reportes | `reportes.css` | Reportes y estadísticas |
| Configuraciones | `configuraciones.css` | Configuraciones del sistema |

### **Utilities** (`utilities.css`)
Clases helper para uso rápido:
```css
.hidden             /* display: none */
.capitalize         /* text-transform: capitalize */
.text-center        /* text-align: center */
.text-muted         /* Color de texto apagado */
.flex               /* display: flex */
.items-center       /* align-items: center */
.justify-between    /* justify-content: space-between */
.grid-cols-2        /* Grid de 2 columnas */
```

---

## 🚀 Cómo Usar

### Agregar un Nuevo Componente
1. Crear archivo en `/components/mi-componente.css`
2. Escribir estilos con nomenclatura BEM
3. Importar en `style.css`:
```css
@import './components/mi-componente.css';
```

### Agregar una Nueva Vista
1. Crear archivo en `/views/mi-vista.css`
2. Usar componentes existentes cuando sea posible
3. Importar en `style.css`:
```css
@import './views/mi-vista.css';
```

### Modificar Temas
Editar `variables.css`:
```css
:root {
    --mi-nuevo-color: #hexcode;
}

[data-theme="dark"] {
    --mi-nuevo-color: #hexcode-dark;
}
```

---

## 🔧 Mantenimiento

### Auditoría de CSS No Usado
```bash
# Buscar selectores no utilizados
grep -r "\.nombre-clase" public/js/
```

### Optimización para Producción
```bash
# Minificar CSS (ejemplo con cssnano)
cssnano style.css style.min.css
```

### Testing de Temas
1. Abrir DevTools
2. Ejecutar: `document.documentElement.setAttribute('data-theme', 'dark')`
3. Verificar que todos los componentes se vean correctamente

---

## 📈 Escalabilidad

### ✅ Ventajas de esta Arquitectura

1. **Desarrollo en Paralelo**: Múltiples desarrolladores pueden trabajar en diferentes archivos sin conflictos
2. **Carga Optimizada**: Solo se cargan los estilos necesarios (posible code-splitting futuro)
3. **Mantenimiento Fácil**: Cambios localizados no afectan otros módulos
4. **Testing Aislado**: Cada componente se puede probar independientemente
5. **Documentación Clara**: La estructura de archivos es auto-documentada

### 🔮 Futuras Mejoras

- **CSS Modules**: Considerar migración a CSS Modules para scope local
- **PostCSS**: Integrar PostCSS para autoprefixing y optimizaciones
- **Critical CSS**: Extraer CSS crítico para above-the-fold
- **Dark Mode Auto**: Detectar preferencia del sistema con `prefers-color-scheme`
- **CSS Variables Dinámicas**: Permitir personalización por usuario

---

## 🐛 Debugging

### El CSS no se aplica
1. Verificar que `style.css` esté vinculado en `index.html`
2. Comprobar la ruta de los `@import` (son relativas a `style.css`)
3. Revisar el orden de cascada (specificity)

### Conflictos de Estilos
1. Usar DevTools para ver qué regla está ganando
2. Verificar la especificidad con herramientas como [Specificity Calculator](https://specificity.keegan.st/)
3. Evitar `!important` a menos que sea absolutamente necesario

### Modo Oscuro No Funciona
1. Verificar que `document.documentElement.getAttribute('data-theme')` retorne `'dark'`
2. Comprobar que las variables estén definidas en `[data-theme="dark"]`
3. Revisar que los componentes usen `var(--variable)` y no colores hardcodeados

---

## 📝 Changelog

### v2.0 - Refactorización Modular (Diciembre 2025)
- ✅ Creada arquitectura modular completa
- ✅ Extraídos 22 módulos independientes
- ✅ Mantenido 100% de compatibilidad con código existente
- ✅ `style-legacy.css` preservado como backup
- ✅ Documentación completa

### v1.0 - CSS Monolítico
- CSS original en un solo archivo de 5590 líneas

---

## 🤝 Contribuir

Para mantener la consistencia:

1. **Seguir nomenclatura BEM**
2. **Usar variables CSS** de `variables.css`
3. **Probar en modo claro y oscuro**
4. **Documentar componentes nuevos** en este README

---
