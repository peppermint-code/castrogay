/**
 * Lógica de autenticación y sesión
 * Sistema PHP/MySQL - Sin Supabase
 */

import { state, setUser } from './state.js';
import { initializeApp } from './main.js';
import { initializeCustomSelects } from './components/custom-select.js';
import { API_URLS } from './config.js';

// Variable para rastrear si estamos en modo registro
let isRegistering = false;

/**
 * Cliente de autenticación PHP
 */
export const auth = {
    /**
     * Inicia sesión con email y contraseña
     */
    async signIn(email, password) {
        try {
            const response = await fetch(API_URLS.login, {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json'
                },
                credentials: 'include', // Importante para cookies de sesión
                body: JSON.stringify({ email, password })
            });

            const result = await response.json();

            if (result.error || !response.ok) {
                throw new Error(result.message || 'Error al iniciar sesión');
            }

            return result.data;
        } catch (error) {
            console.error('Error en signIn:', error);
            throw error;
        }
    },

    /**
     * Cierra la sesión actual
     */
    async signOut() {
        try {
            const response = await fetch(API_URLS.logout, {
                method: 'POST',
                credentials: 'include'
            });

            const result = await response.json();

            if (result.error) {
                throw new Error(result.message || 'Error al cerrar sesión');
            }

            return result;
        } catch (error) {
            console.error('Error en signOut:', error);
            throw error;
        }
    },

    /**
     * Obtiene la sesión actual
     */
    async getSession() {
        try {
            const response = await fetch(API_URLS.session, {
                method: 'GET',
                credentials: 'include'
            });

            const result = await response.json();

            if (result.error) {
                return { data: { user: null, session: null } };
            }

            return { data: result.data };
        } catch (error) {
            console.error('Error en getSession:', error);
            return { data: { user: null, session: null } };
        }
    },

    /**
     * Crea un nuevo usuario (solo admin)
     */
    async signUp(userData) {
        try {
            const response = await fetch(API_URLS.signup, {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json'
                },
                credentials: 'include',
                body: JSON.stringify(userData)
            });

            const result = await response.json();

            if (result.error || !response.ok) {
                throw new Error(result.message || 'Error al crear usuario');
            }

            return result.data;
        } catch (error) {
            console.error('Error en signUp:', error);
            throw error;
        }
    },

    /**
     * Actualiza el perfil del usuario
     */
    async updateProfile(updates) {
        try {
            const response = await fetch(API_URLS.updateProfile, {
                method: 'PUT',
                headers: {
                    'Content-Type': 'application/json'
                },
                credentials: 'include',
                body: JSON.stringify(updates)
            });

            const result = await response.json();

            if (result.error || !response.ok) {
                throw new Error(result.message || 'Error al actualizar perfil');
            }

            return result;
        } catch (error) {
            console.error('Error en updateProfile:', error);
            throw error;
        }
    }
};

/**
 * Muestra un mensaje de error usando toast
 */
function showError(message) {
    window.showToast.error(message);
    
    const errorEl = document.getElementById('error-message');
    if (errorEl) {
        errorEl.classList.add('hidden');
    }
}

/**
 * Verifica si ya existe un administrador
 * NOTA: En PHP esto se maneja en el backend, siempre retorna true
 */
async function checkAdminExists() {
    // En la nueva versión PHP, el admin siempre existe (creado en schema)
    return true;
}

/**
 * Maneja el envío del formulario de login/registro
 */
async function handleAuthSubmit(event) {
    event.preventDefault();
    
    const email = document.getElementById('email').value.trim();
    const password = document.getElementById('password').value;

    if (!email || !password) {
        showError('Por favor completa todos los campos');
        return;
    }

    // Mostrar loading
    const submitBtn = event.target.querySelector('button[type="submit"]');
    const originalText = submitBtn.textContent;
    submitBtn.disabled = true;
    submitBtn.textContent = 'Procesando...';

    try {
        if (isRegistering) {
            // Registro de nuevo admin (no se usa en producción)
            showError('El registro está deshabilitado. Contacta al administrador.');
        } else {
            // Login
            const { user } = await auth.signIn(email, password);
            
            if (!user) {
                throw new Error('Credenciales inválidas');
            }

            // Guardar usuario en el estado
            setUser(user);
            
            // Ocultar formulario de login
            const authContainer = document.getElementById('auth-container');
            if (authContainer) {
                authContainer.classList.add('hidden');
            }

            // Mostrar notificación de éxito
            window.showToast.success(`¡Bienvenido, ${user.nombre || user.email}!`);

            // Inicializar la aplicación
            await initializeApp();
        }
    } catch (error) {
        console.error('Error en autenticación:', error);
        showError(error.message || 'Error al autenticarse');
    } finally {
        submitBtn.disabled = false;
        submitBtn.textContent = originalText;
    }
}

/**
 * Maneja el cierre de sesión
 */
async function handleLogout() {
    try {
        await auth.signOut();
        
        // Limpiar estado
        setUser(null);
        
        // Recargar la página para volver al login
        window.location.reload();
    } catch (error) {
        console.error('Error al cerrar sesión:', error);
        window.showToast.error('Error al cerrar sesión');
    }
}

/**
 * Alterna entre login y registro
 */
function toggleAuthMode() {
    // Registro deshabilitado en producción
    showError('El registro está deshabilitado. Contacta al administrador.');
}

/**
 * Verifica si hay una sesión activa al cargar la página
 */
export async function checkSession() {
    try {
        const { data } = await auth.getSession();
        
        if (data.user) {
            // Usuario autenticado
            setUser(data.user);
            
            const authContainer = document.getElementById('auth-container');
            if (authContainer) {
                authContainer.classList.add('hidden');
            }
            
            await initializeApp();
            return true;
        } else {
            // No hay sesión, mostrar login
            const authContainer = document.getElementById('auth-container');
            if (authContainer) {
                authContainer.classList.remove('hidden');
            }
            return false;
        }
    } catch (error) {
        console.error('Error al verificar sesión:', error);
        const authContainer = document.getElementById('auth-container');
        if (authContainer) {
            authContainer.classList.remove('hidden');
        }
        return false;
    }
}

/**
 * Inicializa los event listeners del formulario de autenticación
 */
export async function setupAuthEventListeners() {
    const loginForm = document.getElementById('login-form');
    const toggleAuthModeLink = document.getElementById('toggle-auth-mode');
    const authToggleContainer = document.getElementById('auth-toggle-container');

    // Ocultar opción de registro (deshabilitado)
    if (authToggleContainer) {
        authToggleContainer.style.display = 'none';
    }

    if (loginForm) {
        loginForm.addEventListener('submit', handleAuthSubmit);
    }

    if (toggleAuthModeLink) {
        toggleAuthModeLink.addEventListener('click', toggleAuthMode);
    }
}

/**
 * Configura el listener para el botón de logout
 */
export function setupLogoutListener() {
    document.addEventListener('click', (e) => {
        const logoutBtn = e.target.closest('#logout-button, #user-logout');
        if (logoutBtn) {
            handleLogout();
        }
    });
}

// Inicializar cuando el DOM esté listo
if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', () => {
        setupAuthEventListeners();
        checkSession();
    });
} else {
    setupAuthEventListeners();
    checkSession();
}

// Exportar funciones útiles
export { handleLogout, checkAdminExists };
