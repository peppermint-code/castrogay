/**
 * Configuración de la aplicación
 * Sistema de Gestión de Horarios UAS - Versión PHP/MySQL
 */

// Configuración del API Backend (PHP)
export const API_CONFIG = {
    baseUrl: 'http://localhost/sistemauas2/server',
    authEndpoint: '/auth.php',
    apiEndpoint: '/api.php'
};

// URLs completas
export const API_URLS = {
    login: `${API_CONFIG.baseUrl}${API_CONFIG.authEndpoint}?action=login`,
    logout: `${API_CONFIG.baseUrl}${API_CONFIG.authEndpoint}?action=logout`,
    session: `${API_CONFIG.baseUrl}${API_CONFIG.authEndpoint}?action=session`,
    signup: `${API_CONFIG.baseUrl}${API_CONFIG.authEndpoint}?action=signup`,
    updateProfile: `${API_CONFIG.baseUrl}${API_CONFIG.authEndpoint}?action=update-profile`,
    api: API_CONFIG.baseUrl + API_CONFIG.apiEndpoint
};

// NOTA: Ajusta baseUrl según tu configuración de XAMPP
// Si tu proyecto está en c:/xampp/htdocs/sistemauas2/
// entonces baseUrl sería: 'http://localhost/sistemauas2/server'
