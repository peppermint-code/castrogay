import { state, setEditingItem, loadData } from '../state.js';
import { api } from '../api.js';
import { openModal, closeModal, showConfirmDialog } from '../ui.js';
import { renderCurrentView } from '../main.js';
import { auth } from '../auth.js';
import { showToast } from '../toast.js';
import { initializeCustomSelects } from '../components/custom-select.js';
import { hasPermission } from '../permissions.js';

// Estado local para filtros y expansión
let filtrosState = {
    busqueda: '',
    plazaId: '',
    carreraId: '',
    estado: 'todos' // todos, activos, inactivos
};

let maestrosExpandidos = new Set(); // IDs de tarjetas expandidas

// Helper function to calculate weekly hours for a maestro
function calcularHorasSemanales(maestroId, maestroEmail) {
    // Calcular horas de horarios tradicionales
    const horariosDelMaestro = state.horarios.filter(h => h.maestro_id === maestroId);
    let totalHorasHorarios = 0;
    
    for (const horario of horariosDelMaestro) {
        const [horaInicioH, horaInicioM] = horario.hora_inicio.split(':').map(Number);
        const [horaFinH, horaFinM] = horario.hora_fin.split(':').map(Number);
        const horas = (horaFinH * 60 + horaFinM - horaInicioH * 60 - horaInicioM) / 60;
        totalHorasHorarios += horas;
    }
    
    // Calcular horas de asignaciones de carga académica
    const asignacionesDelMaestro = state.asignaciones?.filter(a => a.maestro_email === maestroEmail) || [];
    const totalHorasAsignaciones = asignacionesDelMaestro.reduce((sum, a) => sum + (a.horas_semanales || 0), 0);
    
    return totalHorasHorarios + totalHorasAsignaciones;
}

export function renderMaestros() {
    // Verificar permisos de creación
    const canCreate = hasPermission(state.user.role, 'maestros', 'create', state.user.permisos_personalizados);
    
    const header = `
        <div class="view-header">
            <div>
                <h2>Gestión de Maestros</h2>
                <p>Registra a los docentes del sistema.</p>
            </div>
            ${canCreate ? '<button id="add-maestro-btn" class="btn btn-primary"><i data-lucide="plus"></i>Agregar Maestro</button>' : ''}
        </div>
    `;

    // Sistema de filtros
    const plazasOptions = state.plazas?.map(p => {
        const selected = p.id === filtrosState.plazaId ? 'selected' : '';
        return `<option value="${p.id}" ${selected}>${p.nombre}</option>`;
    }).join('') || '';
    
    const carrerasOptions = state.carreras?.map(c => {
        const selected = c.id === filtrosState.carreraId ? 'selected' : '';
        return `<option value="${c.id}" ${selected}>${c.nombre} (${c.codigo})</option>`;
    }).join('') || '';
    
    // Determinar qué opción está seleccionada en plaza
    const plazaDefaultSelected = filtrosState.plazaId === '' ? 'selected' : '';
    const carreraDefaultSelected = filtrosState.carreraId === '' ? 'selected' : '';
    
    const filtros = `
        <div class="maestros-filters-container">
            <div class="filters-row">
                <div class="search-input-wrapper">
                    <input 
                        type="text" 
                        id="maestros-search" 
                        placeholder="Buscar por nombre, matrícula, email..."
                        value="${filtrosState.busqueda}"
                        class="search-input"
                    />
                    <i data-lucide="search" class="search-icon"></i>
                </div>
                <select id="maestros-filter-plaza" class="filter-select">
                    <option value="" ${plazaDefaultSelected}>Todas las plazas</option>
                    ${plazasOptions}
                </select>
                <select id="maestros-filter-carrera" class="filter-select">
                    <option value="" ${carreraDefaultSelected}>Todas las carreras</option>
                    ${carrerasOptions}
                </select>
                <select id="maestros-filter-estado" class="filter-select">
                    <option value="todos" ${filtrosState.estado === 'todos' ? 'selected' : ''}>Todos</option>
                    <option value="activos" ${filtrosState.estado === 'activos' ? 'selected' : ''}>Activos</option>
                    <option value="inactivos" ${filtrosState.estado === 'inactivos' ? 'selected' : ''}>Inactivos</option>
                </select>
                <button id="maestros-clear-filters" class="btn btn-outline">
                    <i data-lucide="x"></i>Limpiar
                </button>
            </div>
        </div>
    `;

    // Aplicar filtros
    const maestrosFiltrados = filtrarMaestros(state.maestros);
    
    const totalMaestros = state.maestros.length;
    const mostrandoMaestros = maestrosFiltrados.length;
    
    const contador = `
        <div class="maestros-counter">
            <i data-lucide="users"></i>
            <span>Mostrando <strong>${mostrandoMaestros}</strong> de <strong>${totalMaestros}</strong> maestros</span>
        </div>
    `;

    if (maestrosFiltrados.length === 0) {
        const mensaje = totalMaestros === 0 
            ? '<div class="card empty-state"><i data-lucide="user"></i><p>No hay maestros registrados</p></div>'
            : '<div class="card empty-state"><i data-lucide="search-x"></i><p>No se encontraron maestros con los filtros aplicados</p></div>';
        return header + filtros + contador + mensaje;
    }

    const cards = maestrosFiltrados.map(m => {
        const isExpanded = maestrosExpandidos.has(m.id);
        
        // dias_disponibles ya viene como array desde Supabase
        const diasDisponibles = Array.isArray(m.dias_disponibles) ? m.dias_disponibles : [];
        const diasHTML = diasDisponibles.length > 0 
            ? diasDisponibles.map(dia => `<span class="tag tag-small">${dia}</span>`).join('')
            : '<span style="color: var(--muted-foreground); font-size: 0.875rem;">No especificado</span>';

        // horas_disponibilidad viene como JSONB (array de objetos) desde Supabase
        const horasDisponibilidad = Array.isArray(m.horas_disponibilidad) ? m.horas_disponibilidad : [];
        const horasHTML = horasDisponibilidad.length > 0
            ? horasDisponibilidad.map(rango => `<span class="tag tag-small">${rango.inicio} - ${rango.fin}</span>`).join('')
            : '<span style="color: var(--muted-foreground); font-size: 0.875rem;">No especificado</span>';



        // Calcular horas para la vista compacta
        const horasAsignadas = calcularHorasSemanales(m.id, m.email);
        const plaza = state.plazas?.find(p => p.id === m.plaza_id);
        
        // Determinar horas totales y tipo de contratación
        let maxHoras, tipoContratacion, detalleHoras;
        
        if (plaza) {
            // Tiene plaza asignada
            maxHoras = plaza.horas_semanales;
            tipoContratacion = `${plaza.nombre}`;
            detalleHoras = `${plaza.horas_semanales}h - ${plaza.tipo}`;
        } else if (m.tipo_contratacion === 'horas_asignatura') {
            // Horas de asignatura sin plaza
            maxHoras = m.max_horas_semanales || 40;
            tipoContratacion = 'Horas de Asignatura';
            detalleHoras = `${maxHoras}h semanales`;
        } else {
            // Caso por defecto
            maxHoras = 40;
            tipoContratacion = 'No especificado';
            detalleHoras = 'Sin definir';
        }
        
        // Agregar horas extra al límite
        const horasExtra = m.horas_extra || 0;
        const maxHorasConExtra = maxHoras + horasExtra;
        
        const porcentaje = (horasAsignadas / maxHorasConExtra) * 100;
        const color = porcentaje >= 90 ? '#ef4444' : porcentaje >= 70 ? '#f59e0b' : '#10b981';
        
        // Verificar permisos
        const canEdit = hasPermission(state.user.role, 'maestros', 'edit', state.user.permisos_personalizados);
        const canDelete = hasPermission(state.user.role, 'maestros', 'delete', state.user.permisos_personalizados);

        return `
            <div class="card maestro-card" data-maestro-id="${m.id}">
                <div class="card-header bg-blue">
                    <div class="card-header-content">
                        <div class="card-title-group">
                            <div class="icon-wrapper bg-gold"><i data-lucide="user"></i></div>
                            <div>
                                <h3 class="card-title">${m.nombre}</h3>
                                <span class="maestro-matricula">Matrícula: ${m.matricula || 'N/A'}</span>
                            </div>
                        </div>
                        <div class="card-actions">
                            ${canEdit ? `<button class="edit-maestro-btn" data-id="${m.id}" title="Editar"><i data-lucide="edit"></i></button>` : ''}
                            ${canDelete ? `<button class="delete-maestro-btn delete" data-id="${m.id}" title="Eliminar"><i data-lucide="trash-2"></i></button>` : ''}
                        </div>
                    </div>
                </div>
                <div class="card-content">
                    <!-- Vista Compacta (siempre visible) -->
                    <div class="maestro-compact-info">
                        <div class="info-row">
                            <i data-lucide="briefcase"></i>
                            <div style="display: flex; flex-direction: column; gap: 0.25rem;">
                                <span class="tag tag-small">${tipoContratacion}</span>
                                <span style="color: var(--muted-foreground); font-size: 0.8rem;">${detalleHoras}</span>
                            </div>
                        </div>
                        <div class="info-row">
                            <i data-lucide="activity"></i>
                            <div style="flex: 1;">
                                <span style="color: var(--muted-foreground); font-size: 0.875rem;">
                                    Horas: <strong style="color: ${color};">${horasAsignadas.toFixed(1)} / ${maxHorasConExtra}h</strong>
                                    ${horasExtra > 0 ? `<span style="color: var(--muted-foreground); font-size: 0.75rem;"> (+${horasExtra}h extra)</span>` : ''}
                                </span>
                                <div style="width: 100%; height: 6px; background-color: var(--muted); border-radius: 3px; overflow: hidden; margin-top: 0.25rem;">
                                    <div style="width: ${Math.min(porcentaje, 100)}%; height: 100%; background-color: ${color}; transition: width 0.3s ease;"></div>
                                </div>
                            </div>
                        </div>
                    </div>
                    
                    <!-- Botón para expandir/colapsar -->
                    <button class="maestro-toggle-btn" data-maestro-id="${m.id}">
                        <span>${isExpanded ? 'Ver menos' : 'Ver más detalles'}</span>
                        <i data-lucide="${isExpanded ? 'chevron-up' : 'chevron-down'}" class="toggle-icon"></i>
                    </button>
                    
                    <!-- Contenido Expandible -->
                    <div class="maestro-expanded-content" style="${isExpanded ? '' : 'max-height: 0; overflow: hidden;'}">
                        <div class="info-row"><i data-lucide="mail"></i><span>${m.email}</span></div>
                        <div class="info-row"><i data-lucide="book-open"></i><span>${m.especialidad}</span></div>
                        <div class="info-row">
                            <i data-lucide="briefcase"></i>
                            <div style="display: flex; flex-direction: column; gap: 0.25rem;">
                                <span style="color: var(--muted-foreground); font-size: 0.875rem;">Tipo de Contratación:</span>
                                <span class="tag tag-small">${tipoContratacion}</span>
                                <span style="color: var(--muted-foreground); font-size: 0.85rem;">${detalleHoras}</span>
                            </div>
                        </div>
                        <div class="info-row">
                            <i data-lucide="calendar"></i>
                            <div style="display: flex; flex-wrap: wrap; gap: 0.25rem; flex: 1;">
                                <span style="color: var(--muted-foreground); font-size: 0.875rem; width: 100%; margin-bottom: 0.25rem;">Días disponibles:</span>
                                ${diasHTML}
                            </div>
                        </div>
                        <div class="info-row">
                            <i data-lucide="clock"></i>
                            <div style="display: flex; flex-wrap: wrap; gap: 0.25rem; flex: 1;">
                                <span style="color: var(--muted-foreground); font-size: 0.875rem; width: 100%; margin-bottom: 0.25rem;">Horarios:</span>
                                ${horasHTML}
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        `;
    }).join('');

    return header + filtros + contador + `<div class="grid-container grid-cols-4 lg-grid-cols-4">${cards}</div>`;
}

// Función para filtrar maestros según los criterios
function filtrarMaestros(maestros) {
    return maestros.filter(m => {
        // NUEVO: Excluir maestros que tienen roles adicionales o permisos personalizados
        // Estos deben aparecer en la sección de Perfiles, no aquí
        const usuarioCorrespondiente = state.usuarios?.find(u => u.email === m.email);
        if (usuarioCorrespondiente) {
            // Si tiene roles adicionales (no vacío)
            if (usuarioCorrespondiente.roles_adicionales && 
                Array.isArray(usuarioCorrespondiente.roles_adicionales) && 
                usuarioCorrespondiente.roles_adicionales.length > 0) {
                return false; // Excluir de maestros, aparecerá en perfiles
            }
            
            // Si tiene permisos personalizados (no vacío)
            if (usuarioCorrespondiente.permisos_personalizados && 
                typeof usuarioCorrespondiente.permisos_personalizados === 'object' && 
                Object.keys(usuarioCorrespondiente.permisos_personalizados).length > 0) {
                return false; // Excluir de maestros, aparecerá en perfiles
            }
            
            // Si el rol NO es 'maestro' (es admin, jefe, etc), excluir
            if (usuarioCorrespondiente.role !== 'maestro') {
                return false; // Excluir de maestros, aparecerá en perfiles
            }
        }
        
        // Filtro de búsqueda por texto
        if (filtrosState.busqueda) {
            const searchTerm = filtrosState.busqueda.toLowerCase();
            const matchNombre = m.nombre.toLowerCase().includes(searchTerm);
            const matchEmail = m.email.toLowerCase().includes(searchTerm);
            const matchMatricula = m.matricula?.toLowerCase().includes(searchTerm);
            if (!matchNombre && !matchEmail && !matchMatricula) return false;
        }
        
        // Filtro por plaza
        if (filtrosState.plazaId && m.plaza_id !== filtrosState.plazaId) {
            return false;
        }
        

        
        // Filtro por estado (activo/inactivo basado en si tiene horas asignadas)
        if (filtrosState.estado !== 'todos') {
            const horasAsignadas = calcularHorasSemanales(m.id, m.email);
            const esActivo = horasAsignadas > 0;
            if (filtrosState.estado === 'activos' && !esActivo) return false;
            if (filtrosState.estado === 'inactivos' && esActivo) return false;
        }
        
        return true;
    });
}

// Función para actualizar solo el grid de maestros y el contador
function actualizarMaestrosGrid() {
    const maestrosFiltrados = filtrarMaestros(state.maestros);
    const totalMaestros = state.maestros.length;
    const mostrandoMaestros = maestrosFiltrados.length;
    
    // Actualizar contador
    const contadorEl = document.querySelector('.maestros-counter span');
    if (contadorEl) {
        contadorEl.innerHTML = `Mostrando <strong>${mostrandoMaestros}</strong> de <strong>${totalMaestros}</strong> maestros`;
    }
    
    // Actualizar grid
    const gridContainer = document.querySelector('.grid-container');
    if (!gridContainer) return;
    
    if (maestrosFiltrados.length === 0) {
        gridContainer.innerHTML = '<div class="card empty-state" style="grid-column: 1/-1;"><i data-lucide="search-x"></i><p>No se encontraron maestros con los filtros aplicados</p></div>';
        lucide.createIcons();
        return;
    }
    
    const cards = maestrosFiltrados.map(m => {
        const isExpanded = maestrosExpandidos.has(m.id);
        
        const diasDisponibles = Array.isArray(m.dias_disponibles) ? m.dias_disponibles : [];
        const diasHTML = diasDisponibles.length > 0 
            ? diasDisponibles.map(dia => `<span class="tag tag-small">${dia}</span>`).join('')
            : '<span style="color: var(--muted-foreground); font-size: 0.875rem;">No especificado</span>';

        const horasDisponibilidad = Array.isArray(m.horas_disponibilidad) ? m.horas_disponibilidad : [];
        const horasHTML = horasDisponibilidad.length > 0
            ? horasDisponibilidad.map(rango => `<span class="tag tag-small">${rango.inicio} - ${rango.fin}</span>`).join('')
            : '<span style="color: var(--muted-foreground); font-size: 0.875rem;">No especificado</span>';

        const horasAsignadas = calcularHorasSemanales(m.id, m.email);
        const plaza = state.plazas?.find(p => p.id === m.plaza_id);
        
        // Determinar horas totales y tipo de contratación
        let maxHoras, tipoContratacion, detalleHoras;
        
        if (plaza) {
            // Tiene plaza asignada
            maxHoras = plaza.horas_semanales;
            tipoContratacion = `${plaza.nombre}`;
            detalleHoras = `${plaza.horas_semanales}h - ${plaza.tipo}`;
        } else if (m.tipo_contratacion === 'horas_asignatura') {
            // Horas de asignatura sin plaza
            maxHoras = m.max_horas_semanales || 40;
            tipoContratacion = 'Horas de Asignatura';
            detalleHoras = `${maxHoras}h semanales`;
        } else {
            // Caso por defecto
            maxHoras = 40;
            tipoContratacion = 'No especificado';
            detalleHoras = 'Sin definir';
        }
        
        // Agregar horas extra al límite
        const horasExtra = m.horas_extra || 0;
        const maxHorasConExtra = maxHoras + horasExtra;
        
        const porcentaje = (horasAsignadas / maxHorasConExtra) * 100;
        const color = porcentaje >= 90 ? '#ef4444' : porcentaje >= 70 ? '#f59e0b' : '#10b981';
        
        // Verificar permisos
        const canEdit = hasPermission(state.user.role, 'maestros', 'edit', state.user.permisos_personalizados);
        const canDelete = hasPermission(state.user.role, 'maestros', 'delete', state.user.permisos_personalizados);

        return `
            <div class="card maestro-card" data-maestro-id="${m.id}">
                <div class="card-header bg-blue">
                    <div class="card-header-content">
                        <div class="card-title-group">
                            <div class="icon-wrapper bg-gold"><i data-lucide="user"></i></div>
                            <div>
                                <h3 class="card-title">${m.nombre}</h3>
                                <span class="maestro-matricula">Matrícula: ${m.matricula || 'N/A'}</span>
                            </div>
                        </div>
                        <div class="card-actions">
                            ${canEdit ? `<button class="edit-maestro-btn" data-id="${m.id}" title="Editar"><i data-lucide="edit"></i></button>` : ''}
                            ${canDelete ? `<button class="delete-maestro-btn delete" data-id="${m.id}" title="Eliminar"><i data-lucide="trash-2"></i></button>` : ''}
                        </div>
                    </div>
                </div>
                <div class="card-content">
                    <div class="maestro-compact-info">
                        <div class="info-row">
                            <i data-lucide="briefcase"></i>
                            <div style="display: flex; flex-direction: column; gap: 0.25rem;">
                                <span class="tag tag-small">${tipoContratacion}</span>
                                <span style="color: var(--muted-foreground); font-size: 0.8rem;">${detalleHoras}</span>
                            </div>
                        </div>
                        <div class="info-row">
                            <i data-lucide="activity"></i>
                            <div style="flex: 1;">
                                <span style="color: var(--muted-foreground); font-size: 0.875rem;">
                                    Horas: <strong style="color: ${color};">${horasAsignadas.toFixed(1)} / ${maxHorasConExtra}h</strong>
                                    ${horasExtra > 0 ? `<span style="color: var(--muted-foreground); font-size: 0.75rem;"> (+${horasExtra}h extra)</span>` : ''}
                                </span>
                                <div style="width: 100%; height: 6px; background-color: var(--muted); border-radius: 3px; overflow: hidden; margin-top: 0.25rem;">
                                    <div style="width: ${Math.min(porcentaje, 100)}%; height: 100%; background-color: ${color}; transition: width 0.3s ease;"></div>
                                </div>
                            </div>
                        </div>
                    </div>
                    
                    <button class="maestro-toggle-btn" data-maestro-id="${m.id}">
                        <span>${isExpanded ? 'Ver menos' : 'Ver más detalles'}</span>
                        <i data-lucide="${isExpanded ? 'chevron-up' : 'chevron-down'}" class="toggle-icon"></i>
                    </button>
                    
                    <div class="maestro-expanded-content" style="${isExpanded ? '' : 'max-height: 0; overflow: hidden;'}">
                        <div class="info-row"><i data-lucide="mail"></i><span>${m.email}</span></div>
                        <div class="info-row"><i data-lucide="book-open"></i><span>${m.especialidad}</span></div>
                        <div class="info-row">
                            <i data-lucide="briefcase"></i>
                            <div style="display: flex; flex-direction: column; gap: 0.25rem;">
                                <span style="color: var(--muted-foreground); font-size: 0.875rem;">Tipo de Contratación:</span>
                                <span class="tag tag-small">${tipoContratacion}</span>
                                <span style="color: var(--muted-foreground); font-size: 0.85rem;">${detalleHoras}</span>
                            </div>
                        </div>
                        ${horasExtra > 0 ? `
                        <div class="info-row">
                            <i data-lucide="plus-circle"></i>
                            <div style="display: flex; flex-direction: column; gap: 0.25rem;">
                                <span style="color: var(--muted-foreground); font-size: 0.875rem;">Horas Extra:</span>
                                <span style="color: #f59e0b; font-weight: 600;">+${horasExtra}h adicionales</span>
                                <span style="color: var(--muted-foreground); font-size: 0.8rem;">Total: ${maxHoras}h + ${horasExtra}h = <strong>${maxHorasConExtra}h</strong></span>
                            </div>
                        </div>
                        ` : ''}
                        <div class="info-row">
                            <i data-lucide="calendar"></i>
                            <div style="display: flex; flex-wrap: wrap; gap: 0.25rem; flex: 1;">
                                <span style="color: var(--muted-foreground); font-size: 0.875rem; width: 100%; margin-bottom: 0.25rem;">Días disponibles:</span>
                                ${diasHTML}
                            </div>
                        </div>
                        <div class="info-row">
                            <i data-lucide="clock"></i>
                            <div style="display: flex; flex-wrap: wrap; gap: 0.25rem; flex: 1;">
                                <span style="color: var(--muted-foreground); font-size: 0.875rem; width: 100%; margin-bottom: 0.25rem;">Horarios:</span>
                                ${horasHTML}
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        `;
    }).join('');
    
    gridContainer.innerHTML = cards;
    lucide.createIcons();
    
    // Re-aplicar listeners de toggle después de actualizar
    const toggleBtns = document.querySelectorAll('.maestro-toggle-btn');
    toggleBtns.forEach(btn => {
        btn.addEventListener('click', (e) => {
            e.stopPropagation();
            const maestroId = parseInt(btn.dataset.maestroId); // Convertir a número
            
            // Toggle del estado
            if (maestrosExpandidos.has(maestroId)) {
                maestrosExpandidos.delete(maestroId);
            } else {
                maestrosExpandidos.add(maestroId);
            }
            
            // Actualizar solo esta tarjeta específica
            toggleTarjetaMaestro(maestroId);
        });
    });
}

// Función para toggle de una tarjeta específica sin recargar todo
function toggleTarjetaMaestro(maestroId) {
    const card = document.querySelector(`.maestro-card[data-maestro-id="${maestroId}"]`);
    if (!card) return;
    
    const isExpanded = maestrosExpandidos.has(maestroId);
    const toggleBtn = card.querySelector('.maestro-toggle-btn');
    const expandedContent = card.querySelector('.maestro-expanded-content');
    
    // Actualizar contenido del botón
    const btnSpan = toggleBtn.querySelector('span');
    const btnIcon = toggleBtn.querySelector('i');
    
    if (btnSpan) {
        btnSpan.textContent = isExpanded ? 'Ver menos' : 'Ver más detalles';
    }
    
    if (btnIcon) {
        btnIcon.setAttribute('data-lucide', isExpanded ? 'chevron-up' : 'chevron-down');
        lucide.createIcons(); // Re-renderizar solo el icono
    }
    
    // Actualizar contenido expandible con transición
    if (expandedContent) {
        if (isExpanded) {
            expandedContent.style.maxHeight = '';
            expandedContent.style.overflow = '';
        } else {
            expandedContent.style.maxHeight = '0';
            expandedContent.style.overflow = 'hidden';
        }
    }
}

// Función para configurar listeners de filtros y expansión
export function setupMaestrosListeners() {
    // Búsqueda en tiempo real
    const searchInput = document.getElementById('maestros-search');
    if (searchInput) {
        searchInput.addEventListener('input', (e) => {
            filtrosState.busqueda = e.target.value;
            actualizarMaestrosGrid();
        });
    }
    
    // Filtro por plaza
    const plazaSelect = document.getElementById('maestros-filter-plaza');
    if (plazaSelect) {
        plazaSelect.addEventListener('change', (e) => {
            filtrosState.plazaId = e.target.value;
            actualizarMaestrosGrid();
        });
    }
    
    // Filtro por carrera
    const carreraSelect = document.getElementById('maestros-filter-carrera');
    if (carreraSelect) {
        carreraSelect.addEventListener('change', (e) => {
            filtrosState.carreraId = e.target.value;
            actualizarMaestrosGrid();
        });
    }
    
    // Filtro por estado
    const estadoSelect = document.getElementById('maestros-filter-estado');
    if (estadoSelect) {
        estadoSelect.addEventListener('change', (e) => {
            filtrosState.estado = e.target.value;
            actualizarMaestrosGrid();
        });
    }
    
    // Botón limpiar filtros
    const clearBtn = document.getElementById('maestros-clear-filters');
    if (clearBtn) {
        clearBtn.addEventListener('click', () => {
            // Resetear estado de filtros
            filtrosState.busqueda = '';
            filtrosState.plazaId = '';
            filtrosState.carreraId = '';
            filtrosState.estado = 'todos';
            
            // Importar renderCurrentView desde main.js
            import('../main.js').then(module => {
                module.renderCurrentView();
            });
        });
    }
    
    // Botones de toggle para expandir/colapsar tarjetas (inicial)
    const toggleBtns = document.querySelectorAll('.maestro-toggle-btn');
    toggleBtns.forEach(btn => {
        btn.addEventListener('click', (e) => {
            e.stopPropagation();
            const maestroId = parseInt(btn.dataset.maestroId);
            
            if (maestrosExpandidos.has(maestroId)) {
                maestrosExpandidos.delete(maestroId);
            } else {
                maestrosExpandidos.add(maestroId);
            }
            
            // Actualizar solo esta tarjeta específica
            toggleTarjetaMaestro(maestroId);
        });
    });
}

function getMaestroFormBody(maestro = {}) {
    // dias_disponibles ya viene como array desde Supabase
    const diasDisponibles = Array.isArray(maestro.dias_disponibles) ? maestro.dias_disponibles : [];
    
    // horas_disponibilidad viene como JSONB desde Supabase
    const horasDisponibilidad = Array.isArray(maestro.horas_disponibilidad) ? maestro.horas_disponibilidad : [];
    
    // Generar HTML para rangos existentes
    const rangosExistentesHTML = horasDisponibilidad.map((rango, index) => `
        <div class="rango-item" data-index="${index}">
            <span class="rango-text">${rango.inicio} - ${rango.fin}</span>
            <button type="button" class="btn-remove-rango" data-index="${index}">
                <i data-lucide="x" style="width: 14px; height: 14px;"></i>
            </button>
        </div>
    `).join('');

    return `
        <form id="maestro-form">
            <div class="form-group">
                <label for="maestro-nombre">Nombre Completo</label>
                <input type="text" id="maestro-nombre" value="${maestro.nombre || ''}" placeholder="Ej: Juan Pérez García" required>
            </div>
            <div class="form-group">
                <label for="maestro-email">Correo Electrónico</label>
                <input type="email" id="maestro-email" value="${maestro.email || ''}" placeholder="Ej: juan.perez@uas.edu.mx" required>
            </div>
            <div class="form-group">
                <label for="maestro-especialidad">Especialidad / Área</label>
                <input type="text" id="maestro-especialidad" value="${maestro.especialidad || ''}" placeholder="Ej: Matemáticas, Programación, Física..." required>
            </div>
            <div class="form-group">
                <label for="maestro-plaza-select">Tipo de Contratación / Plaza</label>
                <select id="maestro-plaza-select" data-search-placeholder="Buscar plaza..." required>
                    <option value="">Selecciona tipo de contratación</option>
                    <optgroup label="Plazas de Tiempo Completo">
                        ${state.plazas.filter(p => p.activo && p.tipo === 'Tiempo completo').map(plaza => {
                            const selected = maestro.plaza_id === plaza.id;
                            return `<option value="${plaza.id}" data-tipo="plaza" data-horas="${plaza.horas_semanales}" ${selected ? 'selected' : ''}>${plaza.nombre} - ${plaza.horas_semanales}h</option>`;
                        }).join('')}
                    </optgroup>
                    <optgroup label="Plazas de Medio Tiempo">
                        ${state.plazas.filter(p => p.activo && p.tipo === 'Medio tiempo').map(plaza => {
                            const selected = maestro.plaza_id === plaza.id;
                            return `<option value="${plaza.id}" data-tipo="plaza" data-horas="${plaza.horas_semanales}" ${selected ? 'selected' : ''}>${plaza.nombre} - ${plaza.horas_semanales}h</option>`;
                        }).join('')}
                    </optgroup>
                    <optgroup label="Otras Plazas">
                        ${state.plazas.filter(p => p.activo && p.tipo !== 'Tiempo completo' && p.tipo !== 'Medio tiempo').map(plaza => {
                            const selected = maestro.plaza_id === plaza.id;
                            return `<option value="${plaza.id}" data-tipo="plaza" data-horas="${plaza.horas_semanales}" ${selected ? 'selected' : ''}>${plaza.nombre} - ${plaza.horas_semanales}h (${plaza.tipo})</option>`;
                        }).join('')}
                    </optgroup>
                    <optgroup label="Sin Plaza Fija">
                        <option value="horas_asignatura" data-tipo="asignatura" data-horas="0" ${maestro.tipo_contratacion === 'horas_asignatura' ? 'selected' : ''}>Horas de Asignatura (sin plaza)</option>
                    </optgroup>
                </select>
                <small style="color: var(--muted-foreground); font-size: 0.875rem; display: block; margin-top: 0.25rem;">
                    <i data-lucide="info" style="width: 14px; height: 14px; display: inline; vertical-align: middle;"></i>
                    Selecciona la plaza o tipo de contratación del maestro
                </small>
            </div>
            <div class="form-group" id="campo-horas-asignatura" style="display: none;">
                <label for="maestro-horas-asignatura">Horas Semanales por Asignatura</label>
                <input type="number" id="maestro-horas-asignatura" value="${maestro.max_horas_semanales || 0}" min="0" max="40" placeholder="Ej: 15">
                <small style="color: var(--muted-foreground); font-size: 0.875rem;">
                    Define las horas semanales que impartirá por asignatura
                </small>
            </div>
            <div class="form-group">
                <label for="maestro-horas-extra">Horas Extra (opcional)</label>
                <input type="number" id="maestro-horas-extra" value="${maestro.horas_extra || 0}" min="0" max="20" placeholder="Ej: 3">
                <small style="color: var(--muted-foreground); font-size: 0.875rem;">
                    <i data-lucide="alert-triangle" style="width: 14px; height: 14px; display: inline; vertical-align: middle;"></i>
                    Horas adicionales para casos especiales (se suman al límite base)
                </small>
            </div>
            <div class="form-group" id="disponibilidad-section">
                <label>Días Disponibles <span id="disponibilidad-required" style="color: #ef4444; display: none;">*</span></label>
                <div class="tags">
                    ${state.config.diasSemana.map(dia => `
                        <button type="button" class="toggle-dia ${diasDisponibles.includes(dia) ? 'selected' : ''}" data-dia="${dia}">${dia}</button>
                    `).join('')}
                </div>
                <small style="color: var(--muted-foreground); font-size: 0.875rem; display: block; margin-top: 0.25rem;">
                    <i data-lucide="alert-circle" style="width: 14px; height: 14px; display: inline; vertical-align: middle;"></i>
                    <span id="disponibilidad-hint">Obligatorio para profesores de asignatura</span>
                </small>
            </div>
            
            <!-- Sección de Horarios de Disponibilidad -->
            <div class="form-group" id="horarios-disponibilidad-section">
                <label>Horarios de Disponibilidad <span id="horarios-required" style="color: #ef4444; display: none;">*</span></label>
                
                <!-- Rangos Predefinidos (Quick Select) -->
                <div style="margin-bottom: 0.75rem;">
                    <p style="font-size: 0.85rem; color: var(--muted-foreground); margin: 0 0 0.5rem;">Selección rápida:</p>
                    <div class="tags">
                        <button type="button" class="btn-quick-time" data-inicio="07:00" data-fin="14:00">Matutino (07:00-14:00)</button>
                        <button type="button" class="btn-quick-time" data-inicio="14:00" data-fin="21:00">Vespertino (14:00-21:00)</button>
                        <button type="button" class="btn-quick-time" data-inicio="07:00" data-fin="21:00">Todo el día (07:00-21:00)</button>
                    </div>
                </div>
                
                <!-- Input Personalizado -->
                <div style="margin-bottom: 0.75rem;">
                    <p style="font-size: 0.85rem; color: var(--muted-foreground); margin: 0 0 0.5rem;">O crea un rango personalizado:</p>
                    <div class="grid-container grid-cols-2" style="gap: 0.5rem; align-items: end;">
                        <div class="form-group" style="margin: 0;">
                            <label for="hora-inicio" style="font-size: 0.85rem;">Hora Inicio</label>
                            <input type="time" id="hora-inicio" value="07:00" step="3600">
                        </div>
                        <div class="form-group" style="margin: 0;">
                            <label for="hora-fin" style="font-size: 0.85rem;">Hora Fin</label>
                            <input type="time" id="hora-fin" value="14:00" step="3600">
                        </div>
                    </div>
                    <button type="button" id="btn-add-rango" class="btn btn-outline" style="margin-top: 0.5rem; width: 100%; font-size: 0.9rem;">
                        <i data-lucide="plus" style="width: 16px; height: 16px;"></i> Agregar Rango
                    </button>
                </div>
                
                <!-- Lista de Rangos Agregados -->
                <div id="rangos-container" class="${horasDisponibilidad.length > 0 ? 'expanded' : 'collapsed'}">
                    <p style="font-size: 0.85rem; color: var(--muted-foreground); margin: 0 0 0.5rem;">Rangos agregados:</p>
                    <div id="rangos-list" class="rangos-list">
                        ${rangosExistentesHTML}
                    </div>
                </div>
            </div>
            
            <div class="modal-footer">
                <button type="button" class="btn btn-outline" id="cancel-btn">Cancelar</button>
                <button type="submit" class="btn btn-primary">${maestro.id ? 'Actualizar' : 'Guardar'}</button>
            </div>
        </form>
    `;
}

export async function handleAddMaestro() {
    openModal({
        title: 'Nuevo Maestro',
        description: 'Completa el formulario para agregar un nuevo maestro.',
        body: getMaestroFormBody()
    });
    
    // Inicializar iconos, custom-select y listeners
    setTimeout(() => {
        if (window.lucide) {
            window.lucide.createIcons();
        }
        initializeCustomSelects();
        setupTipoContratacionListener();
    }, 100);
}

export async function handleEditMaestro(id) {
    // Convertir id a número para la comparación
    const maestroId = parseInt(id);
    const maestro = state.maestros.find(m => m.id === maestroId);
    
    if (!maestro) {
        console.error('Maestro no encontrado con id:', id);
        showToast.error('No se encontró el maestro');
        return;
    }
    
    setEditingItem(maestro);
    openModal({
        title: 'Editar Maestro',
        description: 'Modifica la información del maestro.',
        body: getMaestroFormBody(maestro)
    });
    
    // Inicializar iconos, custom-select y listeners
    setTimeout(() => {
        if (window.lucide) {
            window.lucide.createIcons();
        }
        initializeCustomSelects();
        setupTipoContratacionListener();
    }, 100);
}

export async function handleDeleteMaestro(id) {
    const maestro = state.maestros.find(m => m.id === id);
    const confirmed = await showConfirmDialog(`¿Estás seguro de eliminar al maestro "${maestro?.nombre || 'este maestro'}"? Esto también eliminará su cuenta de usuario.`);
    
    if (confirmed) {
        try {
            // Llamar a la API que maneja la eliminación completa de forma segura
            await api.maestros.delete(id);
            
            showToast.success('Maestro y usuario eliminados correctamente');
            const updatedMaestros = await api.maestros.getAll();
            loadData('maestros', updatedMaestros);
            renderCurrentView();
        } catch (error) {
            console.error('Error al eliminar maestro:', error);
            
            if (error.message.includes('foreign key constraint') || error.message.includes('Integrity constraint violation')) {
                showToast.error('No se puede eliminar este maestro porque tiene asignaciones activas. Primero elimina las asignaciones en Carga Académica.');
            } else {
                showToast.error(error.message || 'Error al eliminar el maestro');
            }
        }
    }
}

// ==================== FUNCIÓN PARA MOSTRAR/OCULTAR DISPONIBILIDAD ====================

function setupTipoContratacionListener() {
    const plazaSelect = document.getElementById('maestro-plaza-select');
    const campoHorasAsignatura = document.getElementById('campo-horas-asignatura');
    const disponibilidadSection = document.getElementById('disponibilidad-section');
    const horariosSection = document.getElementById('horarios-disponibilidad-section');
    const disponibilidadRequired = document.getElementById('disponibilidad-required');
    const horariosRequired = document.getElementById('horarios-required');
    
    if (!plazaSelect) return;
    
    // Función para actualizar visibilidad
    function updateFieldsVisibility() {
        const selectedOption = plazaSelect.options[plazaSelect.selectedIndex];
        const tipo = selectedOption?.dataset?.tipo;
        const esHorasAsignatura = tipo === 'asignatura';
        
        // Mostrar/ocultar campo de horas asignatura
        if (campoHorasAsignatura) {
            campoHorasAsignatura.style.display = esHorasAsignatura ? '' : 'none';
        }
        
        // La disponibilidad siempre se muestra, pero es obligatoria solo para horas asignatura
        if (disponibilidadRequired) {
            disponibilidadRequired.style.display = esHorasAsignatura ? '' : 'none';
        }
        if (horariosRequired) {
            horariosRequired.style.display = esHorasAsignatura ? '' : 'none';
        }
    }
    
    // Listener para cambios
    plazaSelect.addEventListener('change', updateFieldsVisibility);
    
    // Ejecutar al iniciar
    updateFieldsVisibility();
}

// ==================== FIN FUNCIÓN DISPONIBILIDAD ====================

let isSubmittingMaestro = false;

export async function handleMaestroFormSubmit(e) {
    e.preventDefault();
    
    if (isSubmittingMaestro) {
        return;
    }
    
    isSubmittingMaestro = true;
    
    try {
        // Recolectar días seleccionados
        const diasSeleccionados = Array.from(document.querySelectorAll('.toggle-dia.selected'))
            .map(btn => btn.dataset.dia);

    // Recolectar rangos de horas agregados
    const rangosItems = document.querySelectorAll('.rango-item');
    const horasDisponibilidad = Array.from(rangosItems).map(item => {
        const texto = item.querySelector('.rango-text').textContent;
        const [inicio, fin] = texto.split(' - ');
        return { inicio, fin };
    });

    const plazaSelect = document.getElementById('maestro-plaza-select');
    const selectedOption = plazaSelect.options[plazaSelect.selectedIndex];
    const tipo = selectedOption?.dataset?.tipo;
    
    // Determinar plaza_id, tipo_contratacion y max_horas_semanales
    let plazaId = null;
    let tipoContratacion = null;
    let maxHorasSemanales = 0;
    
    if (tipo === 'asignatura') {
        // Horas de asignatura (sin plaza)
        tipoContratacion = 'Asignatura'; // Debe coincidir con el ENUM de la BD
        maxHorasSemanales = parseInt(document.getElementById('maestro-horas-asignatura')?.value) || 0;
    } else if (tipo === 'plaza') {
        // Plaza asignada
        plazaId = parseInt(plazaSelect.value);
        const plaza = state.plazas?.find(p => p.id === plazaId);
        if (plaza) {
            tipoContratacion = plaza.tipo; // 'Tiempo Completo', 'Asignatura', 'Medio Tiempo', 'Por Horas'
            maxHorasSemanales = plaza.horas_semanales;
        }
    }
    
    const horasExtra = parseInt(document.getElementById('maestro-horas-extra')?.value) || 0;

    const formData = {
        nombre: document.getElementById('maestro-nombre').value,
        email: document.getElementById('maestro-email').value,
        especialidad: document.getElementById('maestro-especialidad').value,
        tipo_contratacion: tipoContratacion,
        horas_extra: horasExtra,
        dias_disponibles: diasSeleccionados,
        horas_disponibilidad: horasDisponibilidad, // Array de objetos {inicio, fin}
        plaza_id: plazaId,
        max_horas_semanales: maxHorasSemanales,

    };

    // Logging para depuración
    console.log('📝 Datos del formulario a enviar:', {
        ...formData,
        plaza_info: plazaId ? state.plazas?.find(p => p.id === plazaId) : 'Sin plaza'
    });

    if (state.editingItem) {
        // Editar maestro existente
        try {
            await api.maestros.update(state.editingItem.email, formData);
            showToast.success('Maestro actualizado correctamente');
        } catch (error) {
            console.error('❌ Error al actualizar maestro:', error);
            console.error('📦 Datos enviados:', formData);
            showToast.error('Error al actualizar maestro: ' + (error.message || JSON.stringify(error)));
            isSubmittingMaestro = false;
            return;
        }
    } else {
        // Agregar nuevo maestro
        try {
            // Crear usuario y maestro usando el nuevo API PHP con todos los campos
            const userData = await auth.signUp({
                email: formData.email,
                password: '123456', // Contraseña por defecto
                nombre: formData.nombre,
                role: 'maestro',
                especialidad: formData.especialidad || 'Sin especificar',
                dias_disponibles: formData.dias_disponibles || [],
                horas_disponibilidad: formData.horas_disponibilidad || [],
                plaza_id: formData.plaza_id,
                tipo_contratacion: formData.tipo_contratacion,
                max_horas_semanales: formData.max_horas_semanales,
                horas_extra: formData.horas_extra
            });

            console.log('✅ Usuario y maestro creados:', userData);

            showToast.success('Maestro agregado correctamente. Contraseña: 123456');
        } catch (error) {
            console.error('❌ Error general:', error);
            showToast.error('Error al crear el maestro: ' + error.message);
            isSubmittingMaestro = false;
            return;
        }
    }

    setEditingItem(null);
    closeModal();
    const updatedMaestros = await api.maestros.getAll();
    loadData('maestros', updatedMaestros);
    renderCurrentView();
    } finally {
        isSubmittingMaestro = false;
    }
}