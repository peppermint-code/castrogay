/**
 * Sistema de permisos por rol
 * Define qué acciones puede realizar cada tipo de usuario
 */

export const ROLES = {
    ADMINISTRADOR: 'administrador',
    JEFE_ACADEMICO: 'jefe_academico',
    SUPERVISOR: 'supervisor',
    MAESTRO: 'maestro'
};

/**
 * Jerarquía de roles (de mayor a menor privilegio)
 */
const ROLE_HIERARCHY = [
    ROLES.ADMINISTRADOR,
    ROLES.JEFE_ACADEMICO,
    ROLES.SUPERVISOR,
    ROLES.MAESTRO
];

/**
 * Definición de permisos por módulo y acción
 */
export const PERMISSIONS = {
    // Dashboard
    dashboard: {
        view: [ROLES.ADMINISTRADOR, ROLES.JEFE_ACADEMICO, ROLES.SUPERVISOR, ROLES.MAESTRO],
        view_all_stats: [ROLES.ADMINISTRADOR, ROLES.JEFE_ACADEMICO],
        view_own_stats: [ROLES.MAESTRO]
    },
    
    // Perfiles (gestión de usuarios del sistema)
    perfiles: {
        view: [ROLES.ADMINISTRADOR, ROLES.JEFE_ACADEMICO],
        create: [ROLES.ADMINISTRADOR, ROLES.JEFE_ACADEMICO],
        edit: [ROLES.ADMINISTRADOR, ROLES.JEFE_ACADEMICO],
        delete: [ROLES.ADMINISTRADOR]
    },
    
    // Maestros
    maestros: {
        view: [ROLES.ADMINISTRADOR, ROLES.JEFE_ACADEMICO, ROLES.SUPERVISOR],
        create: [ROLES.ADMINISTRADOR],
        edit: [ROLES.ADMINISTRADOR],
        delete: [ROLES.ADMINISTRADOR],
        assign_subjects: [ROLES.ADMINISTRADOR, ROLES.JEFE_ACADEMICO],
        view_availability: [ROLES.ADMINISTRADOR, ROLES.JEFE_ACADEMICO, ROLES.SUPERVISOR]
    },
    
    // Plazas
    plazas: {
        view: [ROLES.ADMINISTRADOR],
        create: [ROLES.ADMINISTRADOR],
        edit: [ROLES.ADMINISTRADOR],
        delete: [ROLES.ADMINISTRADOR]
    },
    
    // Carreras
    carreras: {
        view: [ROLES.ADMINISTRADOR, ROLES.JEFE_ACADEMICO, ROLES.SUPERVISOR],
        create: [ROLES.ADMINISTRADOR],
        edit: [ROLES.ADMINISTRADOR],
        delete: [ROLES.ADMINISTRADOR]
    },
    
    // Retícula Académica
    reticula: {
        view: [ROLES.ADMINISTRADOR, ROLES.JEFE_ACADEMICO],
        create: [ROLES.ADMINISTRADOR, ROLES.JEFE_ACADEMICO],
        edit: [ROLES.ADMINISTRADOR, ROLES.JEFE_ACADEMICO],
        delete: [ROLES.ADMINISTRADOR],
        activate: [ROLES.ADMINISTRADOR, ROLES.JEFE_ACADEMICO]
    },
    
    // Períodos Académicos
    periodos: {
        view: [ROLES.ADMINISTRADOR, ROLES.JEFE_ACADEMICO, ROLES.SUPERVISOR],
        create: [ROLES.ADMINISTRADOR, ROLES.JEFE_ACADEMICO],
        edit: [ROLES.ADMINISTRADOR, ROLES.JEFE_ACADEMICO],
        delete: [ROLES.ADMINISTRADOR, ROLES.JEFE_ACADEMICO],
        activate: [ROLES.ADMINISTRADOR, ROLES.JEFE_ACADEMICO]
    },
    
    // Carga Académica
    carga: {
        view: [ROLES.ADMINISTRADOR, ROLES.JEFE_ACADEMICO, ROLES.SUPERVISOR],
        create: [ROLES.ADMINISTRADOR, ROLES.JEFE_ACADEMICO],
        edit: [ROLES.ADMINISTRADOR, ROLES.JEFE_ACADEMICO],
        delete: [ROLES.ADMINISTRADOR, ROLES.JEFE_ACADEMICO]
    },
    
    // Aulas
    aulas: {
        view: [ROLES.ADMINISTRADOR],
        create: [ROLES.ADMINISTRADOR],
        edit: [ROLES.ADMINISTRADOR],
        delete: [ROLES.ADMINISTRADOR]
    },
    
    // Horarios
    horarios: {
        view: [ROLES.ADMINISTRADOR, ROLES.JEFE_ACADEMICO, ROLES.MAESTRO],
        view_all: [ROLES.ADMINISTRADOR, ROLES.JEFE_ACADEMICO],
        view_own: [ROLES.MAESTRO],
        create: [ROLES.ADMINISTRADOR, ROLES.JEFE_ACADEMICO],
        edit: [ROLES.ADMINISTRADOR, ROLES.JEFE_ACADEMICO],
        delete: [ROLES.ADMINISTRADOR]
    },
    
    // Reportes
    reportes: {
        view: [ROLES.ADMINISTRADOR, ROLES.JEFE_ACADEMICO, ROLES.SUPERVISOR, ROLES.MAESTRO],
        view_all: [ROLES.ADMINISTRADOR, ROLES.JEFE_ACADEMICO, ROLES.SUPERVISOR],
        view_own: [ROLES.MAESTRO],
        export: [ROLES.ADMINISTRADOR, ROLES.JEFE_ACADEMICO]
    },
    
    // Mi Perfil (para todos los usuarios)
    'mi-perfil': {
        view: [ROLES.ADMINISTRADOR, ROLES.JEFE_ACADEMICO, ROLES.SUPERVISOR, ROLES.MAESTRO],
        edit: [ROLES.ADMINISTRADOR, ROLES.JEFE_ACADEMICO, ROLES.SUPERVISOR, ROLES.MAESTRO]
    },
    
    // Mi Carga Académica (vista de maestro)
    'mi-carga': {
        view: [ROLES.MAESTRO]
    },
    
    // Configuración
    configuraciones: {
        view: [ROLES.ADMINISTRADOR],
        edit_general: [ROLES.ADMINISTRADOR],
        edit_advanced: [ROLES.ADMINISTRADOR],
        manage_users: [ROLES.ADMINISTRADOR],
        manage_system: [ROLES.ADMINISTRADOR]
    },
    
    // Usuarios
    usuarios: {
        view: [ROLES.ADMINISTRADOR],
        create: [ROLES.ADMINISTRADOR],
        edit: [ROLES.ADMINISTRADOR],
        delete: [ROLES.ADMINISTRADOR],
        change_role: [ROLES.ADMINISTRADOR]
    }
};

/**
 * Verifica si un usuario tiene permiso para realizar una acción
 * @param {string|Array} userRole - Rol primario o array de roles del usuario
 * @param {string} module - Módulo del sistema (ej: 'maestros')
 * @param {string} action - Acción a realizar (ej: 'create')
 * @param {Object} customPermissions - Permisos personalizados (opcional)
 * @returns {boolean} - true si tiene permiso, false si no
 */
export function hasPermission(userRole, module, action, customPermissions = null) {
    if (!userRole || !module || !action) return false;
    
    // Convertir a array si es un solo rol
    const roles = Array.isArray(userRole) ? userRole : [userRole];
    
    // Verificar permisos personalizados primero
    if (customPermissions && customPermissions[module]) {
        const modulePerms = customPermissions[module];
        
        // Si modulePerms es un array, verificar si contiene la acción
        if (Array.isArray(modulePerms)) {
            // Verificar si tiene la acción específica o permiso total (*)
            if (modulePerms.includes(action) || modulePerms.includes('*')) {
                return true;
            }
        }
        // Si modulePerms es un objeto, verificar la estructura antigua
        else if (typeof modulePerms === 'object') {
            if (modulePerms[action] === true || modulePerms['*'] === true) {
                return true;
            }
        }
    }
    
    // Si no hay permisos personalizados que concedan acceso, verificar permisos por rol
    const modulePermissions = PERMISSIONS[module];
    if (!modulePermissions) return false;
    
    const actionPermissions = modulePermissions[action];
    if (!actionPermissions) return false;
    
    // Verificar si alguno de los roles del usuario tiene el permiso
    return roles.some(role => actionPermissions.includes(role));
}

/**
 * Obtiene el nivel jerárquico de un rol (menor número = mayor privilegio)
 * @param {string} role - Rol a evaluar
 * @returns {number} - Índice en la jerarquía
 */
export function getRoleLevel(role) {
    const level = ROLE_HIERARCHY.indexOf(role);
    return level === -1 ? 999 : level;
}

/**
 * Verifica si un rol tiene mayor o igual privilegio que otro
 * @param {string} role1 - Primer rol
 * @param {string} role2 - Segundo rol
 * @returns {boolean} - true si role1 >= role2 en jerarquía
 */
export function isRoleHigherOrEqual(role1, role2) {
    return getRoleLevel(role1) <= getRoleLevel(role2);
}

/**
 * Obtiene el nombre legible de un rol
 * @param {string} role - Rol en formato técnico
 * @returns {string} - Nombre legible
 */
export function getRoleName(role) {
    const roleNames = {
        [ROLES.ADMINISTRADOR]: 'Administrador',
        [ROLES.JEFE_ACADEMICO]: 'Jefe Académico',
        [ROLES.SUPERVISOR]: 'Supervisor',
        [ROLES.MAESTRO]: 'Maestro'
    };
    return roleNames[role] || role;
}

/**
 * Obtiene la descripción de un rol
 * @param {string} role - Rol en formato técnico
 * @returns {string} - Descripción del rol
 */
export function getRoleDescription(role) {
    const descriptions = {
        [ROLES.ADMINISTRADOR]: 'Control completo del sistema académico, maestros, horarios, configuración y gestión de usuarios',
        [ROLES.JEFE_ACADEMICO]: 'Gestiona carga académica, asignaciones de maestros y retícula',
        [ROLES.SUPERVISOR]: 'Supervisa horarios y maestros con permisos de solo lectura',
        [ROLES.MAESTRO]: 'Consulta sus propios horarios, asignaturas y reportes'
    };
    return descriptions[role] || 'Rol sin descripción';
}

/**
 * Filtra elementos de UI basándose en permisos
 * @param {Array} items - Lista de elementos con propiedad 'requiredPermission'
 * @param {string} userRole - Rol del usuario actual
 * @returns {Array} - Elementos filtrados
 */
export function filterByPermissions(items, userRole) {
    return items.filter(item => {
        if (!item.requiredPermission) return true;
        const [module, action] = item.requiredPermission.split('.');
        return hasPermission(userRole, module, action);
    });
}

/**
 * Obtiene el color asociado a un rol (para badges/tags)
 * @param {string} role - Rol
 * @returns {string} - Clase CSS para el color
 */
export function getRoleColor(role) {
    const colors = {
        [ROLES.ADMINISTRADOR]: 'bg-gold',
        [ROLES.JEFE_ACADEMICO]: 'bg-blue',
        [ROLES.SUPERVISOR]: 'bg-yellow',
        [ROLES.MAESTRO]: 'bg-green'
    };
    return colors[role] || 'bg-gray';
}
