import { state } from '../state.js';
import { hasPermission } from '../permissions.js';

/**
 * Vista: Mi Carga Académica
 * Muestra las asignaciones del maestro autenticado
 */

export function renderMiCarga() {
    const maestro = state.maestros?.find(m => m.email === state.user?.email);
    
    if (!maestro) {
        return `
            <div class="view-header">
                <div>
                    <h2>Mi Carga Académica</h2>
                    <p>Bienvenido, ${state.user?.nombre || 'Usuario'}</p>
                </div>
            </div>
            <div class="card empty-state">
                <i data-lucide="alert-circle"></i>
                <h3>Perfil incompleto</h3>
                <p>No se encontró tu registro de maestro. Por favor contacta al administrador.</p>
            </div>
        `;
    }

    // Obtener período activo
    const periodoActivo = state.periodos?.find(p => p.activo);
    
    if (!periodoActivo) {
        return `
            <div class="view-header">
                <div>
                    <h2>Mi Carga Académica</h2>
                    <p>Bienvenido, ${maestro.nombre}</p>
                </div>
            </div>
            <div class="card empty-state">
                <i data-lucide="calendar-x"></i>
                <h3>Sin período activo</h3>
                <p>No hay un período académico activo en este momento.</p>
            </div>
        `;
    }

    // Obtener asignaciones del maestro en el período activo
    const misAsignaciones = state.asignaciones?.filter(a => 
        a.maestro_email === state.user.email && 
        a.periodo_id === periodoActivo.id
    ) || [];

    const totalHoras = misAsignaciones.reduce((sum, a) => sum + (parseInt(a.horas_semanales) || 0), 0);
    const totalGrupos = new Set(misAsignaciones.map(a => a.grupo_id)).size;
    const totalMaterias = new Set(misAsignaciones.map(a => a.asignatura_id)).size;

    // Stats cards (estilo dashboard) - solo 3 cards
    const statsHtml = `
        <div class="grid-container grid-cols-3 lg-grid-cols-3 dashboard-stats-grid" style="margin-bottom: 2rem;">
            <div class="card dashboard-stat-card">
                <div class="card-header">
                    <div class="stat-card-header">
                        <h3 class="stat-card-title">MATERIAS</h3>
                        <div class="icon-wrapper bg-uas-blue">
                            <i data-lucide="book-open" class="text-white"></i>
                        </div>
                    </div>
                </div>
                <div class="card-content">
                    <div class="stat-card-value">${totalMaterias}</div>
                </div>
            </div>
            <div class="card dashboard-stat-card">
                <div class="card-header">
                    <div class="stat-card-header">
                        <h3 class="stat-card-title">GRUPOS</h3>
                        <div class="icon-wrapper bg-uas-green">
                            <i data-lucide="users" class="text-white"></i>
                        </div>
                    </div>
                </div>
                <div class="card-content">
                    <div class="stat-card-value">${totalGrupos}</div>
                </div>
            </div>
            <div class="card dashboard-stat-card">
                <div class="card-header">
                    <div class="stat-card-header">
                        <h3 class="stat-card-title">HORAS SEMANALES</h3>
                        <div class="icon-wrapper bg-uas-gold">
                            <i data-lucide="clock" class="text-uas-blue"></i>
                        </div>
                    </div>
                </div>
                <div class="card-content">
                    <div class="stat-card-value">${totalHoras}</div>
                </div>
            </div>
        </div>
    `;

    // Lista de materias con estilo mejorado
    let materiasHtml = '';
    
    if (misAsignaciones.length === 0) {
        materiasHtml = `
            <div class="card empty-state">
                <i data-lucide="inbox"></i>
                <h3>Sin asignaciones</h3>
                <p>No tienes asignaciones en el período ${periodoActivo.nombre}</p>
            </div>
        `;
    } else {
        // Agrupar por materia
        const asignacionesPorMateria = {};
        misAsignaciones.forEach(asig => {
            if (!asignacionesPorMateria[asig.asignatura_id]) {
                asignacionesPorMateria[asig.asignatura_id] = [];
            }
            asignacionesPorMateria[asig.asignatura_id].push(asig);
        });

        materiasHtml = Object.entries(asignacionesPorMateria).map(([asignaturaId, asignaciones]) => {
            const asignatura = state.asignaturas?.find(a => a.id == asignaturaId);
            if (!asignatura) return '';

            const gruposHtml = asignaciones.map(asig => {
                const grupo = state.grupos?.find(g => g.id === asig.grupo_id);
                const aula = state.aulas?.find(a => a.id === asig.aula_id);
                const edificio = aula?.edificio_id ? state.edificios?.find(e => e.id === aula.edificio_id) : null;
                const aulaTexto = aula ? (edificio ? `${aula.nombre}/${edificio.nombre}` : aula.nombre) : 'Sin asignar';

                return `
                    <div class="carga-grupo-item">
                        <div class="carga-grupo-header">
                            <span class="carga-grupo-badge">${grupo?.nombre || 'Sin grupo'}</span>
                            <span class="carga-grupo-turno">${grupo?.turno || ''}</span>
                        </div>
                        <div class="carga-grupo-details">
                            <div class="carga-detail-item">
                                <i data-lucide="clock"></i>
                                <span>${asig.horas_semanales} hrs/semana</span>
                            </div>
                            <div class="carga-detail-item">
                                <i data-lucide="door-open"></i>
                                <span>${aulaTexto}</span>
                            </div>
                        </div>
                        ${asig.notas ? `<div class="carga-grupo-notas">Notas: ${asig.notas}</div>` : ''}
                    </div>
                `;
            }).join('');

            return `
                <div class="carga-materia-card">
                    <div class="carga-materia-header">
                        <div class="carga-materia-info">
                            <h3 class="carga-materia-title">
                                <i data-lucide="book-open"></i>
                                ${asignatura.nombre}
                            </h3>
                            <div class="carga-materia-meta">
                                ${asignatura.codigo || 'Sin código'} • Semestre ${asignatura.semestre || '-'}
                            </div>
                        </div>
                        <span class="carga-grupo-count">${asignaciones.length} grupo${asignaciones.length !== 1 ? 's' : ''}</span>
                    </div>
                    <div class="carga-materia-content">
                        ${gruposHtml}
                    </div>
                </div>
            `;
        }).join('');
    }

    // Inicializar iconos de Lucide después de renderizar
    setTimeout(() => {
        if (window.lucide) {
            lucide.createIcons();
        }
    }, 0);

    return `
        <div class="view-header">
            <div>
                <h2>Mi Carga Académica</h2>
                <p>Materias y grupos asignados - ${periodoActivo.nombre}</p>
            </div>
        </div>
        ${statsHtml}
        <div class="carga-materias-container">
            ${materiasHtml}
        </div>
    `;
}
