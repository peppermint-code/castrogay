import { state, setReticulaView, loadData, setEditingItem } from '../state.js';
import { api } from '../api.js';
import { openModal, closeModal, showConfirmDialog } from '../ui.js';
import { renderCurrentView } from '../main.js';
import { showToast } from '../toast.js';

// Estado para acordeones de semestre
let semestresExpandidos = new Set(['1']); // 1er semestre expandido por defecto

// Estado de filtros para asignaturas
let filtrosAsignaturas = {
    busqueda: '',
    semestre: '',
    tipo: '',
    modalidad: '',
    estado: 'todas'
};

/**
 * Filtrar asignaturas según criterios activos
 */
function filtrarAsignaturas(asignaturas) {
    return asignaturas.filter(a => {
        // Filtro de búsqueda (código o nombre)
        if (filtrosAsignaturas.busqueda) {
            const busqueda = filtrosAsignaturas.busqueda.toLowerCase();
            const coincide = 
                a.codigo.toLowerCase().includes(busqueda) ||
                a.nombre.toLowerCase().includes(busqueda);
            if (!coincide) return false;
        }

        // Filtro de semestre
        if (filtrosAsignaturas.semestre) {
            if (String(a.semestre) !== filtrosAsignaturas.semestre) return false;
        }

        // Filtro de tipo
        if (filtrosAsignaturas.tipo) {
            if (a.tipo !== filtrosAsignaturas.tipo) return false;
        }

        // Filtro de modalidad
        if (filtrosAsignaturas.modalidad) {
            if (a.modalidad !== filtrosAsignaturas.modalidad) return false;
        }

        // Filtro de estado
        if (filtrosAsignaturas.estado === 'activas' && !a.activa) return false;
        if (filtrosAsignaturas.estado === 'inactivas' && a.activa) return false;

        return true;
    });
}

// Helper function para calcular horas asignadas de una asignatura
function calcularHorasAsignadas(asignaturaId) {
    const horariosAsignatura = state.horarios.filter(h => h.asignatura_id === asignaturaId);
    let totalHoras = 0;
    
    for (const horario of horariosAsignatura) {
        const [horaInicioH, horaInicioM] = horario.hora_inicio.split(':').map(Number);
        const [horaFinH, horaFinM] = horario.hora_fin.split(':').map(Number);
        const horas = (horaFinH * 60 + horaFinM - horaInicioH * 60 - horaInicioM) / 60;
        totalHoras += horas;
    }
    
    return totalHoras;
}

/**
 * Vista unificada de Retícula Académica
 * Combina Carreras y Asignaturas con navegación jerárquica
 */

// ====== FUNCIÓN PRINCIPAL DE RENDERIZADO ======
export function renderReticula() {
    if (state.reticula.vistaActual === 'asignaturas' && state.reticula.carreraSeleccionada) {
        return renderAsignaturasPorCarrera();
    }
    return renderCarreras();
}

// ====== HELPER: Calcular asignaturas por carrera ======
function contarAsignaturasPorCarrera(carreraId) {
    return state.asignaturas.filter(a => a.carrera_id === carreraId).length;
}

// ====== VISTA 1: LISTA DE CARRERAS ======
function renderCarreras() {
    const header = `
        <div class="view-header">
            <div>
                <h2>📚 Retícula Académica</h2>
                <p>Gestiona las carreras y sus planes de estudio.</p>
            </div>
            <button id="add-carrera-btn" class="btn btn-secondary">
                <i data-lucide="plus"></i>Agregar Carrera
            </button>
        </div>
    `;

    if (state.carreras.length === 0) {
        return header + `
            <div class="card empty-state">
                <i data-lucide="graduation-cap"></i>
                <p>No hay carreras registradas</p>
            </div>`;
    }

    const cards = state.carreras.map(carrera => {
        const numAsignaturas = contarAsignaturasPorCarrera(carrera.id);
        
        return `
            <div class="card card-clickable" data-carrera-id="${carrera.id}">
                <div class="card-header bg-blue">
                    <div class="card-header-content">
                        <div class="card-title-group">
                            <div class="icon-wrapper bg-gold">
                                <i data-lucide="graduation-cap"></i>
                            </div>
                            <div>
                                <h3 class="card-title">${carrera.codigo}</h3>
                                <span class="tag tag-nivel">${carrera.nivel_academico || ''}</span>
                            </div>
                        </div>
                        <div class="card-actions" onclick="event.stopPropagation();">
                            <button class="edit-carrera-btn" data-id="${carrera.id}">
                                <i data-lucide="edit"></i>
                            </button>
                            <button class="delete-carrera-btn delete" data-id="${carrera.id}">
                                <i data-lucide="trash-2"></i>
                            </button>
                        </div>
                    </div>
                </div>
                <div class="card-content">
                    <h3 style="margin-top:0;">${carrera.nombre}</h3>
                    <div class="info-row">
                        <i data-lucide="building-2"></i>
                        <span>${carrera.departamento || 'Sin departamento'}</span>
                    </div>
                    <div class="info-row status-row">
                        <i data-lucide="${carrera.activo ? 'check-circle' : 'x-circle'}" 
                           class="status-icon ${carrera.activo ? 'status-active' : 'status-inactive'}"></i>
                        <span class="status-text ${carrera.activo ? 'status-active' : 'status-inactive'}">
                            ${carrera.activo ? 'Activa' : 'Inactiva'}
                        </span>
                    </div>
                </div>
                <div class="card-footer" style="border-top: 1px solid var(--border); padding: 0.75rem 1rem; background: var(--muted); display: flex; justify-content: space-between; align-items: center;">
                    <span style="display: flex; align-items: center; gap: 0.5rem; color: var(--muted-foreground); font-size: 0.875rem;">
                        <i data-lucide="book-open" style="width: 16px; height: 16px;"></i>
                        <strong style="color: var(--foreground);">${numAsignaturas}</strong> asignaturas
                    </span>
                    <span style="color: var(--primary); font-size: 0.875rem; font-weight: 500;">
                        Ver materias →
                    </span>
                </div>
            </div>
        `;
    }).join('');

    return header + `<div class="grid-container grid-cols-3 lg-grid-cols-3">${cards}</div>`;
}

// ====== VISTA 2: ASIGNATURAS DE UNA CARRERA ======
function renderAsignaturasPorCarrera() {
    const carrera = state.reticula.carreraSeleccionada;
    const todasAsignaturas = state.asignaturas.filter(a => a.carrera_id === carrera.id);
    const asignaturasCarrera = filtrarAsignaturas(todasAsignaturas);

    // Obtener opciones únicas para los filtros
    const semestresUnicos = [...new Set(todasAsignaturas.map(a => a.semestre).filter(s => s))].sort((a, b) => a - b);
    const tiposUnicos = [...new Set(todasAsignaturas.map(a => a.tipo).filter(t => t))];
    const modalidadesUnicas = [...new Set(todasAsignaturas.map(a => a.modalidad).filter(m => m))];

    const header = `
        <div class="view-header">
            <div style="display: flex; flex-direction: column; gap: 0.5rem;">
                <button id="volver-carreras-btn" class="btn-back" style="align-self: flex-start;">
                    <i data-lucide="arrow-left"></i>
                    <span>Volver a Carreras</span>
                </button>
                <div class="breadcrumb" style="display: flex; align-items: center; gap: 0.5rem; color: var(--muted-foreground); font-size: 0.875rem;">
                    <span class="breadcrumb-item">Retícula</span>
                    <i data-lucide="chevron-right" style="width: 16px; height: 16px;"></i>
                    <span class="breadcrumb-item" style="color: var(--foreground); font-weight: 500;">${carrera.nombre}</span>
                </div>
                <h2 style="margin: 0;">Asignaturas de ${carrera.codigo}</h2>
                <p style="margin: 0;">Plan de estudios y materias del programa.</p>
            </div>
            <button id="add-asignatura-btn" class="btn btn-secondary">
                <i data-lucide="plus"></i>Agregar Asignatura
            </button>
        </div>

        <!-- Filtros -->
        <div class="filters-section" style="background: var(--card); padding: 1rem; border-radius: 8px; margin-bottom: 1.5rem; border: 1px solid var(--border);">
            <div class="filters-row" style="display: flex; gap: 1rem; align-items: center; flex-wrap: wrap;">
                <!-- Búsqueda -->
                <div class="search-input-wrapper" style="position: relative; flex: 0 0 280px;">
                    <i data-lucide="search" style="position: absolute; left: 0.75rem; top: 50%; transform: translateY(-50%); color: var(--muted-foreground); width: 18px; height: 18px; z-index: 10; pointer-events: none;"></i>
                    <input 
                        type="text" 
                        id="busqueda-asignatura" 
                        class="search-input" 
                        placeholder="Buscar por código o nombre..."
                        value="${filtrosAsignaturas.busqueda}"
                        style="width: 100%; padding: 0.5rem 0.75rem 0.5rem 2.5rem; border: 1px solid var(--border); border-radius: 4px; background: #e8e8e8; box-sizing: border-box;"
                    >
                </div>

                <!-- Filtro de Semestre -->
                <div class="filter-select" style="flex: 0 0 180px;">
                    <select id="filtro-semestre" style="width: 100%; padding: 0.5rem; border: 1px solid var(--border); border-radius: 4px; background: var(--background); box-sizing: border-box;">
                        <option value="" ${!filtrosAsignaturas.semestre ? 'selected' : ''}>Todos los semestres</option>
                        ${semestresUnicos.map(s => `
                            <option value="${s}" ${filtrosAsignaturas.semestre === String(s) ? 'selected' : ''}>${s}° Semestre</option>
                        `).join('')}
                    </select>
                </div>

                <!-- Filtro de Tipo -->
                <div class="filter-select" style="flex: 0 0 180px;">
                    <select id="filtro-tipo" style="width: 100%; padding: 0.5rem; border: 1px solid var(--border); border-radius: 4px; background: var(--background); box-sizing: border-box;">
                        <option value="" ${!filtrosAsignaturas.tipo ? 'selected' : ''}>Todos los tipos</option>
                        ${tiposUnicos.map(t => `
                            <option value="${t}" ${filtrosAsignaturas.tipo === t ? 'selected' : ''}>${t}</option>
                        `).join('')}
                    </select>
                </div>

                <!-- Filtro de Modalidad -->
                <div class="filter-select" style="flex: 0 0 180px;">
                    <select id="filtro-modalidad" style="width: 100%; padding: 0.5rem; border: 1px solid var(--border); border-radius: 4px; background: var(--background); box-sizing: border-box;">
                        <option value="" ${!filtrosAsignaturas.modalidad ? 'selected' : ''}>Todas las modalidades</option>
                        ${modalidadesUnicas.map(m => `
                            <option value="${m}" ${filtrosAsignaturas.modalidad === m ? 'selected' : ''}>${m}</option>
                        `).join('')}
                    </select>
                </div>

                <!-- Filtro de Estado -->
                <div class="filter-select" style="flex: 0 0 180px;">
                    <select id="filtro-estado-asignatura" style="width: 100%; padding: 0.5rem; border: 1px solid var(--border); border-radius: 4px; background: var(--background); box-sizing: border-box;">
                        <option value="todas" ${filtrosAsignaturas.estado === 'todas' ? 'selected' : ''}>Todas</option>
                        <option value="activas" ${filtrosAsignaturas.estado === 'activas' ? 'selected' : ''}>Activas</option>
                        <option value="inactivas" ${filtrosAsignaturas.estado === 'inactivas' ? 'selected' : ''}>Inactivas</option>
                    </select>
                </div>

                <!-- Botón Limpiar -->
                <button id="limpiar-filtros-asignaturas" class="btn" style="padding: 0.5rem 1rem; height: fit-content;">
                    <i data-lucide="x"></i>
                    Limpiar
                </button>
            </div>

            <!-- Contador de resultados -->
            <div style="margin-top: 0.75rem; color: var(--muted-foreground); font-size: 0.875rem;">
                Mostrando <strong style="color: var(--foreground);">${asignaturasCarrera.length}</strong> de <strong style="color: var(--foreground);">${todasAsignaturas.length}</strong> asignaturas
            </div>
        </div>
    `;

    if (asignaturasCarrera.length === 0) {
        const hayFiltrosActivos = filtrosAsignaturas.busqueda || filtrosAsignaturas.semestre || 
                                  filtrosAsignaturas.tipo || filtrosAsignaturas.modalidad || 
                                  filtrosAsignaturas.estado !== 'todas';
        
        if (hayFiltrosActivos) {
            return header + `
                <div class="card empty-state">
                    <i data-lucide="search-x"></i>
                    <p>No se encontraron asignaturas con los filtros aplicados</p>
                    <button id="limpiar-filtros-asignaturas" class="btn btn-secondary" style="margin-top: 1rem;">
                        <i data-lucide="x"></i>Limpiar Filtros
                    </button>
                </div>`;
        }
        
        return header + `
            <div class="card empty-state">
                <i data-lucide="book-open"></i>
                <p>No hay asignaturas registradas para esta carrera</p>
                <button id="add-asignatura-empty-btn" class="btn btn-secondary" style="margin-top: 1rem;">
                    <i data-lucide="plus"></i>Agregar Primera Asignatura
                </button>
            </div>`;
    }

    // Agrupar por semestre
    const porSemestre = {};
    asignaturasCarrera.forEach(a => {
        const sem = a.semestre || 0;
        if (!porSemestre[sem]) porSemestre[sem] = [];
        porSemestre[sem].push(a);
    });

    const semestresOrdenados = Object.keys(porSemestre).sort((a, b) => Number(a) - Number(b));

    const cardsHTML = semestresOrdenados.map(semestre => {
        const asignaturas = porSemestre[semestre];
        const semestreLabel = semestre == 0 ? 'Sin semestre asignado' : `${semestre}° Semestre`;
        const isExpanded = semestresExpandidos.has(semestre);

        const cards = asignaturas.map(a => {
            // Calcular horas asignadas
            const horasAsignadas = calcularHorasAsignadas(a.id);
            const horasSemanales = a.horas_semanales || 0;
            const porcentaje = horasSemanales > 0 ? (horasAsignadas / horasSemanales) * 100 : 0;
            const color = porcentaje >= 90 ? '#ef4444' : porcentaje >= 70 ? '#f59e0b' : '#10b981';
            
            return `
            <div class="card asignatura-card-compacta">
                <div class="card-header bg-gold">
                    <div class="card-header-content">
                        <div class="card-title-group">
                            <div class="icon-wrapper bg-white">
                                <i data-lucide="book-open" class="text-gold"></i>
                            </div>
                            <div>
                                <h3 class="card-title">${a.codigo}</h3>
                                <span class="tag tag-nivel">${a.modalidad || 'N/A'}</span>
                            </div>
                        </div>
                        <div class="card-actions">
                            <button class="edit-asignatura-btn" data-id="${a.id}" title="Editar">
                                <i data-lucide="edit"></i>
                            </button>
                            <button class="delete-asignatura-btn delete" data-id="${a.id}" title="Eliminar">
                                <i data-lucide="trash-2"></i>
                            </button>
                        </div>
                    </div>
                </div>
                <div class="card-content">
                    <h3 style="margin-top:0; margin-bottom: 0.75rem;">${a.nombre}</h3>
                    <div class="info-row">
                        <i data-lucide="clock"></i>
                        <span><strong>${horasSemanales}</strong> h/semana</span>
                    </div>
                    <div class="info-row">
                        <i data-lucide="activity"></i>
                        <div style="flex: 1;">
                            <span style="color: var(--muted-foreground); font-size: 0.875rem;">
                                <strong style="color: ${color};">${horasAsignadas.toFixed(1)} / ${horasSemanales}h</strong>
                            </span>
                            <div style="width: 100%; height: 6px; background-color: var(--muted); border-radius: 3px; overflow: hidden; margin-top: 0.25rem;">
                                <div style="width: ${Math.min(porcentaje, 100)}%; height: 100%; background-color: ${color}; transition: width 0.3s ease;"></div>
                            </div>
                        </div>
                    </div>
                    <div class="info-row">
                        <i data-lucide="bookmark"></i>
                        <span>${a.tipo || 'Obligatoria'}</span>
                    </div>
                    ${!a.activa ? `
                    <div class="info-row status-row">
                        <i data-lucide="x-circle" class="status-icon status-inactive"></i>
                        <span class="status-text status-inactive">Inactiva</span>
                    </div>
                    ` : ''}
                </div>
            </div>
        `;
        }).join('');

        return `
            <div class="semestre-accordion" data-semestre="${semestre}">
                <div class="semestre-header" data-semestre="${semestre}">
                    <div class="semestre-header-content">
                        <i data-lucide="${isExpanded ? 'chevron-down' : 'chevron-right'}" class="semestre-accordion-icon"></i>
                        <div class="semestre-info">
                            <h3 class="semestre-title">${semestreLabel}</h3>
                            <span class="semestre-count">${asignaturas.length} ${asignaturas.length === 1 ? 'materia' : 'materias'}</span>
                        </div>
                    </div>
                </div>
                <div class="semestre-grid-wrapper" style="${isExpanded ? '' : 'max-height: 0; overflow: hidden;'}">
                    <div class="grid-container grid-asignaturas">${cards}</div>
                </div>
            </div>
        `;
    }).join('');

    return header + `<div id="acordeones-container">${cardsHTML}</div>`;
}

// Variable para controlar si los listeners ya están configurados
let reticulaListenersConfigured = false;

// Referencias a las funciones handler para poder removerlas correctamente
let handleCarreraClickRef = null;
let handleSemestreClickRef = null;
let handleLimpiarClickRef = null;

// ====== TOGGLE FUNCTIONS ======

/**
 * Actualizar solo el grid de asignaturas sin re-renderizar toda la vista
 */
function actualizarGridAsignaturas() {
    const carrera = state.reticula.carreraSeleccionada;
    if (!carrera) return;

    const todasAsignaturas = state.asignaturas.filter(a => a.carrera_id === carrera.id);
    const asignaturasCarrera = filtrarAsignaturas(todasAsignaturas);

    // Actualizar contador
    const contadorDiv = document.querySelector('.filters-section > div:last-child');
    if (contadorDiv) {
        contadorDiv.innerHTML = `Mostrando <strong style="color: var(--foreground);">${asignaturasCarrera.length}</strong> de <strong style="color: var(--foreground);">${todasAsignaturas.length}</strong> asignaturas`;
    }

    // Obtener el contenedor de acordeones
    const acordeonesContainer = document.getElementById('acordeones-container');
    if (!acordeonesContainer) {
        console.error('No se encontró el contenedor de acordeones');
        return;
    }

    if (asignaturasCarrera.length === 0) {
        const hayFiltrosActivos = filtrosAsignaturas.busqueda || filtrosAsignaturas.semestre || 
                                  filtrosAsignaturas.tipo || filtrosAsignaturas.modalidad || 
                                  filtrosAsignaturas.estado !== 'todas';
        
        if (hayFiltrosActivos) {
            acordeonesContainer.innerHTML = `
                <div class="card empty-state">
                    <i data-lucide="search-x"></i>
                    <p>No se encontraron asignaturas con los filtros aplicados</p>
                    <button id="limpiar-filtros-asignaturas" class="btn btn-secondary" style="margin-top: 1rem;">
                        <i data-lucide="x"></i>Limpiar Filtros
                    </button>
                </div>`;
        } else {
            acordeonesContainer.innerHTML = `
                <div class="card empty-state">
                    <i data-lucide="book-open"></i>
                    <p>No hay asignaturas registradas para esta carrera</p>
                    <button id="add-asignatura-empty-btn" class="btn btn-secondary" style="margin-top: 1rem;">
                        <i data-lucide="plus"></i>Agregar Primera Asignatura
                    </button>
                </div>`;
        }
        if (window.lucide) window.lucide.createIcons();
        // NO llamar setupReticulaEventListeners aquí - los listeners ya existen con event delegation
        return;
    }

    // Agrupar por semestre
    const porSemestre = {};
    asignaturasCarrera.forEach(a => {
        const sem = a.semestre || 0;
        if (!porSemestre[sem]) porSemestre[sem] = [];
        porSemestre[sem].push(a);
    });

    const semestresOrdenados = Object.keys(porSemestre).sort((a, b) => Number(a) - Number(b));

    const acordeonesHTML = semestresOrdenados.map(semestre => {
        const asignaturas = porSemestre[semestre];
        const semestreLabel = semestre == 0 ? 'Sin semestre asignado' : `${semestre}° Semestre`;
        const isExpanded = semestresExpandidos.has(semestre);

        const cards = asignaturas.map(a => {
            const horasAsignadas = calcularHorasAsignadas(a.id);
            const horasSemanales = a.horas_semanales || 0;
            const porcentaje = horasSemanales > 0 ? (horasAsignadas / horasSemanales) * 100 : 0;
            const color = porcentaje >= 90 ? '#ef4444' : porcentaje >= 70 ? '#f59e0b' : '#10b981';
            
            return `
            <div class="card asignatura-card-compacta">
                <div class="card-header bg-gold">
                    <div class="card-header-content">
                        <div class="card-title-group">
                            <div class="icon-wrapper bg-white">
                                <i data-lucide="book-open" class="text-gold"></i>
                            </div>
                            <div>
                                <h3 class="card-title">${a.codigo}</h3>
                                <span class="tag tag-nivel">${a.modalidad || 'N/A'}</span>
                            </div>
                        </div>
                        <div class="card-actions">
                            <button class="edit-asignatura-btn" data-id="${a.id}" title="Editar">
                                <i data-lucide="edit"></i>
                            </button>
                            <button class="delete-asignatura-btn delete" data-id="${a.id}" title="Eliminar">
                                <i data-lucide="trash-2"></i>
                            </button>
                        </div>
                    </div>
                </div>
                <div class="card-content">
                    <h3 style="margin-top:0; margin-bottom: 0.75rem;">${a.nombre}</h3>
                    <div class="info-row">
                        <i data-lucide="clock"></i>
                        <span><strong>${horasSemanales}</strong> h/semana</span>
                    </div>
                    <div class="info-row">
                        <i data-lucide="activity"></i>
                        <div style="flex: 1;">
                            <span style="color: var(--muted-foreground); font-size: 0.875rem;">
                                <strong style="color: ${color};">${horasAsignadas.toFixed(1)} / ${horasSemanales}h</strong>
                            </span>
                            <div style="width: 100%; height: 6px; background-color: var(--muted); border-radius: 3px; overflow: hidden; margin-top: 0.25rem;">
                                <div style="width: ${Math.min(porcentaje, 100)}%; height: 100%; background-color: ${color}; transition: width 0.3s ease;"></div>
                            </div>
                        </div>
                    </div>
                    <div class="info-row">
                        <i data-lucide="bookmark"></i>
                        <span>${a.tipo || 'Obligatoria'}</span>
                    </div>
                    ${!a.activa ? `
                    <div class="info-row status-row">
                        <i data-lucide="x-circle" class="status-icon status-inactive"></i>
                        <span class="status-text status-inactive">Inactiva</span>
                    </div>
                    ` : ''}
                </div>
            </div>
        `;
        }).join('');

        return `
            <div class="semestre-accordion" data-semestre="${semestre}">
                <div class="semestre-header" data-semestre="${semestre}">
                    <div class="semestre-header-content">
                        <i data-lucide="${isExpanded ? 'chevron-down' : 'chevron-right'}" class="semestre-accordion-icon"></i>
                        <div class="semestre-info">
                            <h3 class="semestre-title">${semestreLabel}</h3>
                            <span class="semestre-count">${asignaturas.length} ${asignaturas.length === 1 ? 'materia' : 'materias'}</span>
                        </div>
                    </div>
                </div>
                <div class="semestre-grid-wrapper" style="${isExpanded ? '' : 'max-height: 0; overflow: hidden;'}">
                    <div class="grid-container grid-asignaturas">${cards}</div>
                </div>
            </div>
        `;
    }).join('');

    acordeonesContainer.innerHTML = acordeonesHTML;

    // Re-inicializar iconos lucide
    if (window.lucide) {
        window.lucide.createIcons();
    }

    // Re-configurar listeners para botones de editar/eliminar asignaturas
    setupAsignaturaActionButtons();
}

/**
 * Colapsar/expandir un semestre
 */
function toggleSemestre(semestreNum) {
    const semestreStr = String(semestreNum);
    
    // Toggle estado
    if (semestresExpandidos.has(semestreStr)) {
        semestresExpandidos.delete(semestreStr);
    } else {
        semestresExpandidos.add(semestreStr);
    }
    
    // Obtener elementos del DOM
    const accordion = document.querySelector(`.semestre-accordion[data-semestre="${semestreStr}"]`);
    if (!accordion) return;
    
    const icon = accordion.querySelector('.semestre-accordion-icon');
    const wrapper = accordion.querySelector('.semestre-grid-wrapper');
    
    // Actualizar UI
    if (semestresExpandidos.has(semestreStr)) {
        // Expandir
        icon.setAttribute('data-lucide', 'chevron-down');
        wrapper.style.maxHeight = '';
        wrapper.style.overflow = '';
    } else {
        // Colapsar
        icon.setAttribute('data-lucide', 'chevron-right');
        wrapper.style.maxHeight = '0';
        wrapper.style.overflow = 'hidden';
    }
    
    // Re-inicializar iconos lucide
    if (window.lucide) {
        window.lucide.createIcons();
    }
}

// ====== EVENT LISTENERS ======
/**
 * Configurar listeners para botones de acción de asignaturas (editar/eliminar)
 * Se llama después de actualizar el HTML de los acordeones
 */
function setupAsignaturaActionButtons() {
    const container = document.getElementById('main-content');
    if (!container) return;

    // Remover listeners anteriores si existen (prevenir duplicados)
    const editButtons = container.querySelectorAll('.edit-asignatura-btn');
    const deleteButtons = container.querySelectorAll('.delete-asignatura-btn');
    
    editButtons.forEach(btn => {
        const newBtn = btn.cloneNode(true);
        btn.replaceWith(newBtn);
        newBtn.addEventListener('click', (e) => {
            e.stopPropagation();
            handleEditAsignatura(parseInt(newBtn.dataset.id));
        });
    });

    deleteButtons.forEach(btn => {
        const newBtn = btn.cloneNode(true);
        btn.replaceWith(newBtn);
        newBtn.addEventListener('click', (e) => {
            e.stopPropagation();
            handleDeleteAsignatura(parseInt(newBtn.dataset.id));
        });
    });
}

export function setupReticulaEventListeners() {
    const container = document.getElementById('main-content');
    if (!container) return;

    // Click en card de carrera para ver sus asignaturas (usando event delegation)
    // Recrear el handler cada vez para asegurar que funcione con datos actualizados
    handleCarreraClickRef = (e) => {
        // Evitar procesar clicks en botones de acción
        if (e.target.closest('.card-actions') || e.target.closest('button')) {
            return;
        }
        
        const card = e.target.closest('.card-clickable[data-carrera-id]');
        if (card) {
            const carreraId = parseInt(card.dataset.carreraId);
            const carrera = state.carreras.find(c => c.id === carreraId);
            if (carrera) {
                setReticulaView('asignaturas', {
                    id: carrera.id,
                    nombre: carrera.nombre,
                    codigo: carrera.codigo
                });
                renderCurrentView();
            }
        }
    };

    // Remover listener anterior si existe y agregar nuevo
    container.removeEventListener('click', handleCarreraClickRef);
    container.addEventListener('click', handleCarreraClickRef);

    // Botón volver a carreras
    const volverBtn = document.getElementById('volver-carreras-btn');
    if (volverBtn) {
        volverBtn.replaceWith(volverBtn.cloneNode(true));
        const newVolverBtn = document.getElementById('volver-carreras-btn');
        newVolverBtn.addEventListener('click', () => {
            setReticulaView('carreras', null);
            renderCurrentView();
        });
    }

    // Botones de carreras
    const addCarreraBtn = document.getElementById('add-carrera-btn');
    if (addCarreraBtn) {
        addCarreraBtn.replaceWith(addCarreraBtn.cloneNode(true));
        const newAddBtn = document.getElementById('add-carrera-btn');
        newAddBtn.addEventListener('click', handleAddCarrera);
    }

    // Usar event delegation para botones de editar/eliminar carrera
    container.querySelectorAll('.edit-carrera-btn').forEach(btn => {
        const newBtn = btn.cloneNode(true);
        btn.replaceWith(newBtn);
        newBtn.addEventListener('click', (e) => {
            e.stopPropagation();
            handleEditCarrera(parseInt(newBtn.dataset.id));
        });
    });

    container.querySelectorAll('.delete-carrera-btn').forEach(btn => {
        const newBtn = btn.cloneNode(true);
        btn.replaceWith(newBtn);
        newBtn.addEventListener('click', (e) => {
            e.stopPropagation();
            handleDeleteCarrera(parseInt(newBtn.dataset.id));
        });
    });

    // Botones de asignaturas
    const addAsignaturaBtn = document.getElementById('add-asignatura-btn');
    const addAsignaturaEmptyBtn = document.getElementById('add-asignatura-empty-btn');
    
    if (addAsignaturaBtn) {
        addAsignaturaBtn.replaceWith(addAsignaturaBtn.cloneNode(true));
        const newAddAsigBtn = document.getElementById('add-asignatura-btn');
        newAddAsigBtn.addEventListener('click', handleAddAsignatura);
    }
    if (addAsignaturaEmptyBtn) {
        addAsignaturaEmptyBtn.replaceWith(addAsignaturaEmptyBtn.cloneNode(true));
        const newAddAsigEmptyBtn = document.getElementById('add-asignatura-empty-btn');
        newAddAsigEmptyBtn.addEventListener('click', handleAddAsignatura);
    }

    // Configurar botones de editar/eliminar asignaturas usando event delegation
    const editButtons = container.querySelectorAll('.edit-asignatura-btn');
    const deleteButtons = container.querySelectorAll('.delete-asignatura-btn');
    
    editButtons.forEach(btn => {
        const newBtn = btn.cloneNode(true);
        btn.replaceWith(newBtn);
        newBtn.addEventListener('click', (e) => {
            e.stopPropagation();
            handleEditAsignatura(parseInt(newBtn.dataset.id));
        });
    });

    deleteButtons.forEach(btn => {
        const newBtn = btn.cloneNode(true);
        btn.replaceWith(newBtn);
        newBtn.addEventListener('click', (e) => {
            e.stopPropagation();
            handleDeleteAsignatura(parseInt(newBtn.dataset.id));
        });
    });

    // === Listeners para filtros de asignaturas ===
    const busquedaAsignaturaInput = document.getElementById('busqueda-asignatura');
    const filtroSemestreSelect = document.getElementById('filtro-semestre');
    const filtroTipoSelect = document.getElementById('filtro-tipo');
    const filtroModalidadSelect = document.getElementById('filtro-modalidad');
    const filtroEstadoSelect = document.getElementById('filtro-estado-asignatura');

    if (busquedaAsignaturaInput) {
        busquedaAsignaturaInput.addEventListener('input', (e) => {
            filtrosAsignaturas.busqueda = e.target.value;
            actualizarGridAsignaturas();
        });
    }

    if (filtroSemestreSelect) {
        filtroSemestreSelect.addEventListener('change', (e) => {
            filtrosAsignaturas.semestre = e.target.value;
            actualizarGridAsignaturas();
        });
    }

    if (filtroTipoSelect) {
        filtroTipoSelect.addEventListener('change', (e) => {
            filtrosAsignaturas.tipo = e.target.value;
            actualizarGridAsignaturas();
        });
    }

    if (filtroModalidadSelect) {
        filtroModalidadSelect.addEventListener('change', (e) => {
            filtrosAsignaturas.modalidad = e.target.value;
            actualizarGridAsignaturas();
        });
    }

    if (filtroEstadoSelect) {
        filtroEstadoSelect.addEventListener('change', (e) => {
            filtrosAsignaturas.estado = e.target.value;
            actualizarGridAsignaturas();
        });
    }

    // === Listeners para botones de limpiar filtros (event delegation) ===
    if (!handleLimpiarClickRef) {
        handleLimpiarClickRef = (e) => {
            const btn = e.target.closest('#limpiar-filtros-asignaturas');
            if (btn) {
                e.preventDefault();
                e.stopPropagation();
                e.stopImmediatePropagation();
                
                // Resetear objeto de filtros directamente
                filtrosAsignaturas.busqueda = '';
                filtrosAsignaturas.semestre = '';
                filtrosAsignaturas.tipo = '';
                filtrosAsignaturas.modalidad = '';
                filtrosAsignaturas.estado = 'todas';
                
                // Re-renderizar la vista completa para actualizar los selects del header
                renderCurrentView();
            }
        };
    }
    
    container.removeEventListener('click', handleLimpiarClickRef);
    container.addEventListener('click', handleLimpiarClickRef);

    // === Listeners para accordions de semestre (usando event delegation) ===
    if (!handleSemestreClickRef) {
        handleSemestreClickRef = (e) => {
            const header = e.target.closest('.semestre-header');
            if (header) {
                e.stopPropagation();
                const semestre = header.dataset.semestre;
                if (semestre) {
                    toggleSemestre(semestre);
                }
            }
        };
    }
    
    // Limpiar listener previo
    container.removeEventListener('click', handleSemestreClickRef);
    container.addEventListener('click', handleSemestreClickRef);

    // Configurar listeners iniciales para botones de asignaturas
    setupAsignaturaActionButtons();

    // Marcar que los listeners están configurados
    reticulaListenersConfigured = true;
}

// ====== FORMULARIOS Y HANDLERS: CARRERAS ======
function getCarreraFormBody(carrera = {}) {
    return `
        <form id="carrera-form">
            <div class="form-group">
                <label for="carrera-codigo">Código</label>
                <input type="text" id="carrera-codigo" value="${carrera.codigo || ''}" placeholder="Ej: ISI, LI" required>
            </div>
            <div class="form-group">
                <label for="carrera-nombre">Nombre de la Carrera</label>
                <input type="text" id="carrera-nombre" value="${carrera.nombre || ''}" placeholder="Ej: Ingeniería en Sistemas" required>
            </div>
            <div class="form-group">
                <label for="carrera-nivel">Nivel Académico</label>
                <select id="carrera-nivel" required>
                    <option value="">Selecciona un nivel</option>
                    <option value="Licenciatura" ${carrera.nivel_academico === 'Licenciatura' ? 'selected' : ''}>Licenciatura</option>
                    <option value="Ingeniería" ${carrera.nivel_academico === 'Ingeniería' ? 'selected' : ''}>Ingeniería</option>
                    <option value="Maestría" ${carrera.nivel_academico === 'Maestría' ? 'selected' : ''}>Maestría</option>
                    <option value="Doctorado" ${carrera.nivel_academico === 'Doctorado' ? 'selected' : ''}>Doctorado</option>
                </select>
            </div>
            <div class="form-group">
                <label for="carrera-departamento">Departamento</label>
                <input type="text" id="carrera-departamento" value="${carrera.departamento || ''}" placeholder="Ej: Ciencias Exactas">
            </div>
            <div class="form-group">
                <label for="carrera-activo">Estado de la Carrera</label>
                <select id="carrera-activo" required>
                    <option value="true" ${carrera.activo !== false ? 'selected' : ''}>Activa - Disponible para asignar asignaturas</option>
                    <option value="false" ${carrera.activo === false ? 'selected' : ''}>Inactiva - No disponible</option>
                </select>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-outline" id="cancel-btn">Cancelar</button>
                <button type="submit" class="btn btn-primary">${carrera.id ? 'Actualizar' : 'Guardar'}</button>
            </div>
        </form>
    `;
}

async function handleAddCarrera() {
    openModal({
        title: 'Nueva Carrera',
        description: 'Completa el formulario para agregar una nueva carrera.',
        body: getCarreraFormBody()
    });

    document.getElementById('cancel-btn').addEventListener('click', closeModal, { once: true });
    document.getElementById('carrera-form').addEventListener('submit', handleCarreraFormSubmit, { once: true });
}

async function handleEditCarrera(id) {
    const carrera = state.carreras.find(c => c.id === id);
    if (!carrera) return;

    setEditingItem(carrera);
    openModal({
        title: 'Editar Carrera',
        description: 'Modifica los datos de la carrera.',
        body: getCarreraFormBody(carrera)
    });

    document.getElementById('cancel-btn').addEventListener('click', closeModal, { once: true });
    document.getElementById('carrera-form').addEventListener('submit', handleCarreraFormSubmit, { once: true });
}

async function handleDeleteCarrera(id) {
    const carrera = state.carreras.find(c => c.id === id);
    if (!carrera) return;

    const numAsignaturas = contarAsignaturasPorCarrera(id);
    const mensaje = numAsignaturas > 0
        ? `⚠️ Esta carrera tiene ${numAsignaturas} asignaturas asociadas. ¿Estás seguro de eliminarla?`
        : '¿Estás seguro de eliminar esta carrera?';

    const confirmed = await showConfirmDialog({
        title: `Eliminar ${carrera.nombre}`,
        message: mensaje,
        confirmText: 'Eliminar',
        type: 'danger'
    });

    if (confirmed) {
        await api.carreras.delete(id);
        showToast.success('Carrera eliminada correctamente');
        loadData('carreras', await api.carreras.getAll());
        renderCurrentView();
    }
}

async function handleCarreraFormSubmit(e) {
    e.preventDefault();

    const formData = {
        codigo: document.getElementById('carrera-codigo').value,
        nombre: document.getElementById('carrera-nombre').value,
        nivel_academico: document.getElementById('carrera-nivel').value,
        departamento: document.getElementById('carrera-departamento').value,
        activo: document.getElementById('carrera-activo').value === 'true'
    };

    if (state.editingItem) {
        await api.carreras.update(state.editingItem.id, formData);
        showToast.success('Carrera actualizada correctamente');
    } else {
        await api.carreras.add(formData);
        showToast.success('Carrera agregada correctamente');
    }

    setEditingItem(null);
    closeModal();
    loadData('carreras', await api.carreras.getAll());
    renderCurrentView();
}

// ====== FORMULARIOS Y HANDLERS: ASIGNATURAS ======
function getAsignaturaFormBody(asignatura = {}) {
    const carrerasActivas = state.carreras.filter(c => c.activo).sort((a, b) => a.codigo.localeCompare(b.codigo));
    const carreraPreseleccionada = state.reticula.carreraSeleccionada?.id || asignatura.carrera_id;

    return `
        <form id="asignatura-form">
            <div class="form-group">
                <label for="asignatura-codigo">Código</label>
                <input type="text" id="asignatura-codigo" value="${asignatura.codigo || ''}" placeholder="Ej: MAT101" required>
            </div>
            <div class="form-group">
                <label for="asignatura-nombre">Nombre de la Materia</label>
                <input type="text" id="asignatura-nombre" value="${asignatura.nombre || ''}" placeholder="Ej: Cálculo Diferencial" required>
            </div>
            <div class="form-group">
                <label for="asignatura-carrera">Carrera</label>
                <select id="asignatura-carrera" required>
                    <option value="">Selecciona una carrera</option>
                    ${carrerasActivas.map(c => `
                        <option value="${c.id}" ${carreraPreseleccionada === c.id ? 'selected' : ''}>
                            ${c.codigo} - ${c.nombre}
                        </option>
                    `).join('')}
                </select>
            </div>
            <div class="form-row">
                <div class="form-group">
                    <label for="asignatura-semestre">Semestre</label>
                    <input type="number" id="asignatura-semestre" value="${asignatura.semestre || 1}" min="1" max="12" required>
                </div>
                <div class="form-group">
                    <label for="asignatura-horas">Horas/Semana</label>
                    <input type="number" id="asignatura-horas" value="${asignatura.horas_semanales || 0}" min="0" max="40" required>
                </div>
            </div>
            <div class="form-row">
                <div class="form-group">
                    <label for="asignatura-tipo">Tipo</label>
                    <select id="asignatura-tipo" required>
                        <option value="Obligatoria" ${asignatura.tipo === 'Obligatoria' ? 'selected' : ''}>Obligatoria</option>
                        <option value="Optativa" ${asignatura.tipo === 'Optativa' ? 'selected' : ''}>Optativa</option>
                        <option value="Complementaria" ${asignatura.tipo === 'Complementaria' ? 'selected' : ''}>Complementaria</option>
                    </select>
                </div>
                <div class="form-group">
                    <label for="asignatura-modalidad">Modalidad</label>
                    <select id="asignatura-modalidad" required>
                        <option value="">Selecciona modalidad</option>
                        ${state.config.modalidades.map(m => `
                            <option value="${m}" ${asignatura.modalidad === m ? 'selected' : ''}>${m}</option>
                        `).join('')}
                    </select>
                </div>
            </div>
            <div class="form-group">
                <label for="asignatura-activa">Estado de la Asignatura</label>
                <select id="asignatura-activa" required>
                    <option value="true" ${asignatura.activa !== false ? 'selected' : ''}>Activa - Disponible para asignar en horarios</option>
                    <option value="false" ${asignatura.activa === false ? 'selected' : ''}>Inactiva - No disponible</option>
                </select>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-outline" id="cancel-btn">Cancelar</button>
                <button type="submit" class="btn btn-primary">${asignatura.id ? 'Actualizar' : 'Guardar'}</button>
            </div>
        </form>
    `;
}

async function handleAddAsignatura() {
    openModal({
        title: 'Nueva Asignatura',
        description: 'Completa el formulario para agregar una nueva asignatura.',
        body: getAsignaturaFormBody()
    });

    document.getElementById('cancel-btn').addEventListener('click', closeModal, { once: true });
    document.getElementById('asignatura-form').addEventListener('submit', handleAsignaturaFormSubmit, { once: true });
}

async function handleEditAsignatura(id) {
    const asignatura = state.asignaturas.find(a => a.id === id);
    if (!asignatura) return;

    setEditingItem(asignatura);
    openModal({
        title: 'Editar Asignatura',
        description: 'Modifica los datos de la asignatura.',
        body: getAsignaturaFormBody(asignatura)
    });

    document.getElementById('cancel-btn').addEventListener('click', closeModal, { once: true });
    document.getElementById('asignatura-form').addEventListener('submit', handleAsignaturaFormSubmit, { once: true });
}

async function handleDeleteAsignatura(id) {
    const asignatura = state.asignaturas.find(a => a.id === id);
    if (!asignatura) return;

    const confirmed = await showConfirmDialog({
        title: `Eliminar ${asignatura.nombre}`,
        message: '¿Estás seguro de eliminar esta asignatura?',
        confirmText: 'Eliminar',
        type: 'danger'
    });

    if (confirmed) {
        try {
            await api.asignaturas.delete(id);
            showToast.success('Asignatura eliminada correctamente');
            loadData('asignaturas', await api.asignaturas.getAll());
            renderCurrentView();
        } catch (error) {
            console.error('Error al eliminar asignatura:', error);
            
            if (error.message.includes('foreign key constraint') || error.message.includes('Integrity constraint violation')) {
                showToast.error('No se puede eliminar esta asignatura porque tiene asignaciones activas. Primero elimina las asignaciones en Carga Académica.');
            } else {
                showToast.error(error.message || 'Error al eliminar la asignatura');
            }
        }
    }
}

async function handleAsignaturaFormSubmit(e) {
    e.preventDefault();

    // Validar campos requeridos (especialmente los custom selects)
    const modalidad = document.getElementById('asignatura-modalidad').value;
    const tipo = document.getElementById('asignatura-tipo').value;
    const carreraId = document.getElementById('asignatura-carrera').value;

    if (!modalidad) {
        showToast.error('Por favor selecciona una modalidad');
        return;
    }

    if (!tipo) {
        showToast.error('Por favor selecciona un tipo');
        return;
    }

    if (!carreraId) {
        showToast.error('Por favor selecciona una carrera');
        return;
    }

    const formData = {
        codigo: document.getElementById('asignatura-codigo').value,
        nombre: document.getElementById('asignatura-nombre').value,
        carrera_id: carreraId,
        semestre: parseInt(document.getElementById('asignatura-semestre').value),
        horas_semanales: parseInt(document.getElementById('asignatura-horas').value),
        tipo: tipo,
        modalidad: modalidad,
        activa: document.getElementById('asignatura-activa').value === 'true'
    };

    if (state.editingItem) {
        await api.asignaturas.update(state.editingItem.id, formData);
        showToast.success('Asignatura actualizada correctamente');
    } else {
        await api.asignaturas.add(formData);
        showToast.success('Asignatura agregada correctamente');
    }

    setEditingItem(null);
    closeModal();
    loadData('asignaturas', await api.asignaturas.getAll());
    renderCurrentView();
}
