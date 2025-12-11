/**
 * Cliente API REST para PHP Backend
 * Centraliza las llamadas al servidor
 */

import { API_URLS } from './config.js';

/**
 * Realiza una petición HTTP al API PHP
 */
async function fetchAPI(endpoint, options = {}) {
    const defaultOptions = {
        credentials: 'include', // Importante para sesiones PHP
        headers: {
            'Content-Type': 'application/json',
            ...options.headers
        }
    };

    try {
        const response = await fetch(endpoint, { ...defaultOptions, ...options });
        
        // Verificar el content-type de la respuesta
        const contentType = response.headers.get('content-type');
        if (!contentType || !contentType.includes('application/json')) {
            // Si no es JSON, probablemente es un error de PHP
            const text = await response.text();
            console.error('❌ Respuesta no es JSON:', text.substring(0, 500));
            throw new Error('El servidor devolvió un error. Revisa la consola para más detalles.');
        }
        
        const result = await response.json();

        if (result.error || !response.ok) {
            throw new Error(result.message || 'Error en la petición');
        }

        return result.data;
    } catch (error) {
        console.error('Error en fetchAPI:', error);
        throw error;
    }
}

/**
 * Construye URL para endpoints de API
 */
function buildAPIUrl(table, id = null, params = {}) {
    let url = `${API_URLS.api}?table=${table}`;
    
    if (id) {
        url += `&id=${encodeURIComponent(id)}`;
    }
    
    // Agregar parámetros adicionales
    Object.keys(params).forEach(key => {
        url += `&${key}=${encodeURIComponent(params[key])}`;
    });
    
    return url;
}

/**
 * Objeto API que interactúa con el backend PHP
 */
export const api = {
    // ==========================================
    // MAESTROS
    // ==========================================
    maestros: {
        async getAll() {
            return await fetchAPI(buildAPIUrl('maestros'), {
                method: 'GET'
            });
        },

        async getByEmail(email) {
            return await fetchAPI(buildAPIUrl('maestros', email), {
                method: 'GET'
            });
        },

        async add(maestroData) {
            return await fetchAPI(buildAPIUrl('maestros'), {
                method: 'POST',
                body: JSON.stringify(maestroData)
            });
        },

        async update(email, maestroData) {
            return await fetchAPI(buildAPIUrl('maestros', email), {
                method: 'PUT',
                body: JSON.stringify(maestroData)
            });
        },

        async delete(id) {
            return await fetchAPI(buildAPIUrl('maestros', id), {
                method: 'DELETE'
            });
        }
    },

    // ==========================================
    // ASIGNATURAS
    // ==========================================
    asignaturas: {
        async getAll(activa = null) {
            const params = activa !== null ? { activa: activa ? '1' : '0' } : {};
            return await fetchAPI(buildAPIUrl('asignaturas', null, params), {
                method: 'GET'
            });
        },

        async getById(id) {
            return await fetchAPI(buildAPIUrl('asignaturas', id), {
                method: 'GET'
            });
        },

        async add(asignaturaData) {
            return await fetchAPI(buildAPIUrl('asignaturas'), {
                method: 'POST',
                body: JSON.stringify(asignaturaData)
            });
        },

        async update(id, asignaturaData) {
            return await fetchAPI(buildAPIUrl('asignaturas', id), {
                method: 'PUT',
                body: JSON.stringify(asignaturaData)
            });
        },

        async delete(id) {
            return await fetchAPI(buildAPIUrl('asignaturas', id), {
                method: 'DELETE'
            });
        }
    },

    // ==========================================
    // HORARIOS
    // ==========================================
    horarios: {
        async getAll(filters = {}) {
            return await fetchAPI(buildAPIUrl('horarios', null, filters), {
                method: 'GET'
            });
        },

        async getById(id) {
            return await fetchAPI(buildAPIUrl('horarios', id), {
                method: 'GET'
            });
        },

        async getByMaestro(maestroEmail) {
            return await fetchAPI(buildAPIUrl('horarios', null, { maestro_email: maestroEmail }), {
                method: 'GET'
            });
        },

        async getByPeriodo(periodoId) {
            return await fetchAPI(buildAPIUrl('horarios', null, { periodo_id: periodoId }), {
                method: 'GET'
            });
        },

        async add(horarioData) {
            return await fetchAPI(buildAPIUrl('horarios'), {
                method: 'POST',
                body: JSON.stringify(horarioData)
            });
        },

        async update(id, horarioData) {
            return await fetchAPI(buildAPIUrl('horarios', id), {
                method: 'PUT',
                body: JSON.stringify(horarioData)
            });
        },

        async delete(id) {
            return await fetchAPI(buildAPIUrl('horarios', id), {
                method: 'DELETE'
            });
        }
    },

    // ==========================================
    // AULAS
    // ==========================================
    aulas: {
        async getAll() {
            return await fetchAPI(buildAPIUrl('aulas'), {
                method: 'GET'
            });
        },

        async getById(id) {
            return await fetchAPI(buildAPIUrl('aulas', id), {
                method: 'GET'
            });
        },

        async add(aulaData) {
            return await fetchAPI(buildAPIUrl('aulas'), {
                method: 'POST',
                body: JSON.stringify(aulaData)
            });
        },

        async update(id, aulaData) {
            return await fetchAPI(buildAPIUrl('aulas', id), {
                method: 'PUT',
                body: JSON.stringify(aulaData)
            });
        },

        async delete(id) {
            return await fetchAPI(buildAPIUrl('aulas', id), {
                method: 'DELETE'
            });
        }
    },

    // ==========================================
    // EDIFICIOS
    // ==========================================
    edificios: {
        async getAll(params = {}) {
            return await fetchAPI(buildAPIUrl('edificios', null, params), {
                method: 'GET'
            });
        },

        async getById(id) {
            return await fetchAPI(buildAPIUrl('edificios', id), {
                method: 'GET'
            });
        },

        async add(edificioData) {
            return await fetchAPI(buildAPIUrl('edificios'), {
                method: 'POST',
                body: JSON.stringify(edificioData)
            });
        },

        async update(id, edificioData) {
            return await fetchAPI(buildAPIUrl('edificios', id), {
                method: 'PUT',
                body: JSON.stringify(edificioData)
            });
        },

        async delete(id) {
            return await fetchAPI(buildAPIUrl('edificios', id), {
                method: 'DELETE'
            });
        }
    },

    // ==========================================
    // GRUPOS
    // ==========================================
    grupos: {
        async getAll(params = {}) {
            return await fetchAPI(buildAPIUrl('grupos', null, params), {
                method: 'GET'
            });
        },

        async getById(id) {
            return await fetchAPI(buildAPIUrl('grupos', id), {
                method: 'GET'
            });
        },

        async add(grupoData) {
            return await fetchAPI(buildAPIUrl('grupos'), {
                method: 'POST',
                body: JSON.stringify(grupoData)
            });
        },

        async update(id, grupoData) {
            return await fetchAPI(buildAPIUrl('grupos', id), {
                method: 'PUT',
                body: JSON.stringify(grupoData)
            });
        },

        async delete(id) {
            return await fetchAPI(buildAPIUrl('grupos', id), {
                method: 'DELETE'
            });
        }
    },

    // ==========================================
    // CARRERAS
    // ==========================================
    carreras: {
        async getAll() {
            return await fetchAPI(buildAPIUrl('carreras'), {
                method: 'GET'
            });
        },

        async getById(id) {
            return await fetchAPI(buildAPIUrl('carreras', id), {
                method: 'GET'
            });
        },

        async add(carreraData) {
            return await fetchAPI(buildAPIUrl('carreras'), {
                method: 'POST',
                body: JSON.stringify(carreraData)
            });
        },

        async update(id, carreraData) {
            return await fetchAPI(buildAPIUrl('carreras', id), {
                method: 'PUT',
                body: JSON.stringify(carreraData)
            });
        },

        async delete(id) {
            return await fetchAPI(buildAPIUrl('carreras', id), {
                method: 'DELETE'
            });
        }
    },

    // ==========================================
    // PLAZAS
    // ==========================================
    plazas: {
        async getAll() {
            return await fetchAPI(buildAPIUrl('plazas'), {
                method: 'GET'
            });
        },

        async getById(id) {
            return await fetchAPI(buildAPIUrl('plazas', id), {
                method: 'GET'
            });
        },

        async add(plazaData) {
            return await fetchAPI(buildAPIUrl('plazas'), {
                method: 'POST',
                body: JSON.stringify(plazaData)
            });
        },

        async update(id, plazaData) {
            return await fetchAPI(buildAPIUrl('plazas', id), {
                method: 'PUT',
                body: JSON.stringify(plazaData)
            });
        },

        async delete(id) {
            return await fetchAPI(buildAPIUrl('plazas', id), {
                method: 'DELETE'
            });
        }
    },

    // ==========================================
    // PERIODOS ACADÉMICOS
    // ==========================================
    periodos: {
        async getAll() {
            return await fetchAPI(buildAPIUrl('periodos_academicos'), {
                method: 'GET'
            });
        },

        async getById(id) {
            return await fetchAPI(buildAPIUrl('periodos_academicos', id), {
                method: 'GET'
            });
        },

        async add(periodoData) {
            return await fetchAPI(buildAPIUrl('periodos_academicos'), {
                method: 'POST',
                body: JSON.stringify(periodoData)
            });
        },

        async update(id, periodoData) {
            return await fetchAPI(buildAPIUrl('periodos_academicos', id), {
                method: 'PUT',
                body: JSON.stringify(periodoData)
            });
        },

        async delete(id) {
            return await fetchAPI(buildAPIUrl('periodos_academicos', id), {
                method: 'DELETE'
            });
        },

        async activate(id) {
            return await fetchAPI(buildAPIUrl('periodos_academicos', id, { action: 'activate' }), {
                method: 'PUT',
                body: JSON.stringify({ activo: true })
            });
        }
    },

    // ==========================================
    // USUARIOS
    // ==========================================
    usuarios: {
        async getAll() {
            return await fetchAPI(buildAPIUrl('usuarios'), {
                method: 'GET'
            });
        },

        async getById(id) {
            return await fetchAPI(buildAPIUrl('usuarios', id), {
                method: 'GET'
            });
        },

        async update(id, usuarioData) {
            return await fetchAPI(buildAPIUrl('usuarios', id), {
                method: 'PUT',
                body: JSON.stringify(usuarioData)
            });
        },

        async delete(id) {
            return await fetchAPI(buildAPIUrl('usuarios', id), {
                method: 'DELETE'
            });
        }
    },

    // ==========================================
    // RETÍCULA
    // ==========================================
    reticula: {
        async getAll() {
            return await fetchAPI(buildAPIUrl('reticula'), {
                method: 'GET'
            });
        },

        async getById(id) {
            return await fetchAPI(buildAPIUrl('reticula', id), {
                method: 'GET'
            });
        },

        async add(reticulaData) {
            return await fetchAPI(buildAPIUrl('reticula'), {
                method: 'POST',
                body: JSON.stringify(reticulaData)
            });
        },

        async update(id, reticulaData) {
            return await fetchAPI(buildAPIUrl('reticula', id), {
                method: 'PUT',
                body: JSON.stringify(reticulaData)
            });
        },

        async delete(id) {
            return await fetchAPI(buildAPIUrl('reticula', id), {
                method: 'DELETE'
            });
        }
    },

    // ==========================================
    // ASIGNACIONES DE CARGA
    // ==========================================
    asignaciones: {
        async getAll() {
            return await fetchAPI(buildAPIUrl('asignaciones_carga'), {
                method: 'GET'
            });
        },

        async getById(id) {
            return await fetchAPI(buildAPIUrl('asignaciones_carga', id), {
                method: 'GET'
            });
        },

        async add(asignacionData) {
            return await fetchAPI(buildAPIUrl('asignaciones_carga'), {
                method: 'POST',
                body: JSON.stringify(asignacionData)
            });
        },

        async update(id, asignacionData) {
            return await fetchAPI(buildAPIUrl('asignaciones_carga', id), {
                method: 'PUT',
                body: JSON.stringify(asignacionData)
            });
        },

        async delete(id) {
            return await fetchAPI(buildAPIUrl('asignaciones_carga', id), {
                method: 'DELETE'
            });
        }
    },

    // ==========================================
    // CONFIGURACIÓN
    // ==========================================
    configuracion: {
        async getAll() {
            return await fetchAPI(buildAPIUrl('configuracion'), {
                method: 'GET'
            });
        },

        async update(key, value) {
            return await fetchAPI(buildAPIUrl('configuracion', key), {
                method: 'PUT',
                body: JSON.stringify({ valor: value })
            });
        }
    }
};

// Exportar funciones auxiliares
export { fetchAPI, buildAPIUrl };
