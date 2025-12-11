import { state, loadData } from '../state.js';
import { api } from '../api.js';
import { openModal, closeModal, showConfirmDialog } from '../ui.js';
import { renderCurrentView } from '../main.js';
import { showToast } from '../toast.js';
import { hasPermission } from '../permissions.js';

// ============================================
// FUNCIÓN HELPER: Obtener límite de horas del maestro
// ============================================
function obtenerLimiteHorasMaestro(maestro) {
    if (!maestro) return 0;
    
    // 1. Intentar obtener de la plaza asignada
    if (maestro.plaza_id) {
        const plaza = state.plazas?.find(p => p.id === maestro.plaza_id);
        if (plaza) {
            return plaza.horas_semanales || 0;
        }
    }
    
    // 2. Fallback a max_horas_semanales (legacy)
    return maestro.max_horas_semanales || 0;
}

// Estado local para la vista
let cargaState = {
    periodoSeleccionado: null,
    carreraSeleccionada: null,
    semestreSeleccionado: null,
    busqueda: ''
};

export function renderCargaAcademica() {
    const canCreate = hasPermission(state.user.role, 'carga', 'create', state.user.permisos_personalizados);
    
    // Obtener período activo por defecto
    const periodoActivo = state.periodos?.find(p => p.activo);
    if (!cargaState.periodoSeleccionado && periodoActivo) {
        cargaState.periodoSeleccionado = periodoActivo.id;
    }
    
    const header = `
        <div class="view-header">
            <div>
                <h2>Carga Académica</h2>
                <p>Asigna profesores a materias por período académico</p>
            </div>
        </div>
    `;

    // Selectores de filtros
    const filtros = `
        <div class="carga-filters-container">
            <div class="filters-row">
                <div class="form-group" style="margin: 0; flex: 1;">
                    <label for="carga-periodo-select" style="font-size: 0.85rem; margin-bottom: 0.25rem;">Período:</label>
                    <select id="carga-periodo-select" class="filter-select" style="width: 100%;">
                        <option value="">Seleccionar período...</option>
                        ${state.periodos?.map(p => `
                            <option value="${p.id}" ${cargaState.periodoSeleccionado === p.id ? 'selected' : ''}>
                                ${p.nombre} ${p.activo ? '(Activo)' : ''}
                            </option>
                        `).join('') || ''}
                    </select>
                </div>
                
                <div class="form-group" style="margin: 0; flex: 1;">
                    <label for="carga-carrera-select" style="font-size: 0.85rem; margin-bottom: 0.25rem;">Carrera:</label>
                    <select id="carga-carrera-select" class="filter-select" style="width: 100%;" ${!cargaState.periodoSeleccionado ? 'disabled' : ''}>
                        <option value="">Todas las carreras</option>
                        ${state.carreras?.map(c => `
                            <option value="${c.id}" ${cargaState.carreraSeleccionada === c.id ? 'selected' : ''}>
                                ${c.nombre}
                            </option>
                        `).join('') || ''}
                    </select>
                </div>
                
                <div class="form-group" style="margin: 0; flex: 0.5;">
                    <label for="carga-semestre-select" style="font-size: 0.85rem; margin-bottom: 0.25rem;">Semestre:</label>
                    <select id="carga-semestre-select" class="filter-select" style="width: 100%;">
                        <option value="">Todos</option>
                        ${Array.from({length: 9}, (_, i) => i + 1).map(s => `
                            <option value="${s}" ${cargaState.semestreSeleccionado === s ? 'selected' : ''}>
                                ${s}°
                            </option>
                        `).join('')}
                    </select>
                </div>
                
                <button id="carga-clear-filters" class="btn btn-outline" style="align-self: flex-end;">
                    <i data-lucide="x"></i>Limpiar
                </button>
            </div>
        </div>
    `;

    // Contenido principal
    let mainContent = '';
    
    if (!cargaState.periodoSeleccionado) {
        mainContent = `
            <div class="card empty-state" style="margin-top: 2rem;">
                <i data-lucide="calendar-x" style="width: 48px; height: 48px; color: var(--muted-foreground);"></i>
                <h3>Selecciona un período académico</h3>
                <p>Elige un período para comenzar a asignar la carga académica</p>
            </div>
        `;
    } else {
        mainContent = renderAsignaturasGrid();
    }

    const view = `
        <div class="carga-academica-view">
            ${header}
            ${filtros}
            ${mainContent}
        </div>
    `;

    setTimeout(() => {
        lucide.createIcons();
        setupEventListeners();
    }, 0);

    return view;
}

function renderAsignaturasGrid() {
    // Convertir carreraSeleccionada a número para comparación (si existe)
    const carreraId = cargaState.carreraSeleccionada ? parseInt(cargaState.carreraSeleccionada) : null;
    
    // Filtrar asignaturas por carrera y semestre
    let asignaturas = state.asignaturas?.filter(a => {
        // Si no hay carrera seleccionada, mostrar todas
        const coincideCarrera = !carreraId || parseInt(a.carrera_id) === carreraId;
        const coincideSemestre = !cargaState.semestreSeleccionado || parseInt(a.semestre) === parseInt(cargaState.semestreSeleccionado);
        
        return coincideCarrera && coincideSemestre;
    }) || [];

    // Ordenar por semestre y nombre
    asignaturas = asignaturas.sort((a, b) => {
        if (a.semestre !== b.semestre) return a.semestre - b.semestre;
        return a.nombre.localeCompare(b.nombre);
    });

    if (asignaturas.length === 0) {
        return `
            <div class="card empty-state" style="margin-top: 2rem;">
                <i data-lucide="book-x" style="width: 48px; height: 48px; color: var(--muted-foreground);"></i>
                <h3>No hay materias</h3>
                <p>No se encontraron materias para los filtros seleccionados</p>
            </div>
        `;
    }

    // Obtener asignaciones existentes para este período
    const asignaciones = state.asignaciones?.filter(a => {
        const coincidePeriodo = String(a.periodo_id) === String(cargaState.periodoSeleccionado);
        // Si no hay carrera seleccionada, traer todas las asignaciones del período
        const coincideCarrera = !cargaState.carreraSeleccionada || parseInt(a.carrera_id) === parseInt(cargaState.carreraSeleccionada);
        return coincidePeriodo && coincideCarrera;
    }) || [];

    const grid = asignaturas.map(asignatura => {
        // Buscar asignaciones para esta asignatura
        const asignacionesAsignatura = asignaciones.filter(a => a.asignatura_id === asignatura.id);
        
        return renderAsignaturaCard(asignatura, asignacionesAsignatura);
    }).join('');

    return `
        <div style="margin-top: 1.5rem;">
            <div class="grid-container" style="grid-template-columns: repeat(auto-fill, minmax(350px, 1fr)); gap: 1rem;">
                ${grid}
            </div>
        </div>
    `;
}

function renderAsignaturaCard(asignatura, asignaciones) {
    const canAssign = hasPermission(state.user.role, 'carga', 'create', state.user.permisos_personalizados);
    const totalGrupos = asignaciones.length;
    const tieneAsignaciones = totalGrupos > 0;

    return `
        <div class="card asignatura-card" data-asignatura-id="${asignatura.id}" style="padding: 0.75rem;">
            <div class="card-header ${tieneAsignaciones ? 'bg-green' : 'bg-gray'}" style="padding: 0.75rem; margin: -0.75rem -0.75rem 0.75rem -0.75rem;">
                <div class="card-header-content" style="gap: 0.5rem;">
                    <div class="card-title-group" style="gap: 0.5rem; flex: 1;">
                        <div class="icon-wrapper bg-white" style="width: 2rem; height: 2rem; display: flex; align-items: center; justify-content: center;">
                            <i data-lucide="book-open" style="width: 1rem; height: 1rem;"></i>
                        </div>
                        <div style="flex: 1; min-width: 0;">
                            <h3 class="card-title" style="font-size: 0.9rem; margin-bottom: 0.15rem; white-space: nowrap; overflow: hidden; text-overflow: ellipsis;" title="${asignatura.nombre}">
                                ${asignatura.nombre}
                            </h3>
                            <span style="font-size: 0.75rem; color: rgba(255,255,255,0.9);">
                                ${asignatura.semestre}° Semestre • ${asignatura.horas_semanales || 0} hrs
                            </span>
                        </div>
                    </div>
                    ${canAssign ? `
                        <button class="add-grupo-btn" data-asignatura-id="${asignatura.id}" title="Asignar profesor" 
                            style="padding: 0.35rem; background: white; border: none; border-radius: 0.375rem; cursor: pointer; display: flex; align-items: center; justify-content: center;">
                            <i data-lucide="user-plus" style="width: 0.9rem; height: 0.9rem; color: var(--uas-blue);"></i>
                        </button>
                    ` : ''}
                </div>
            </div>
            
            <div class="card-content" style="gap: 0.5rem; padding: 0;">
                ${totalGrupos === 0 ? `
                    <div class="info-row" style="gap: 0.5rem; padding: 0.5rem; background: var(--muted); border-radius: 0.375rem; justify-content: center;">
                        <i data-lucide="alert-circle" style="width: 0.9rem; height: 0.9rem; color: var(--muted-foreground);"></i>
                        <span style="font-size: 0.8rem; color: var(--muted-foreground);">Sin asignaciones</span>
                    </div>
                ` : renderGruposAsignados(asignaciones, asignatura)}
            </div>
        </div>
    `;
}

function renderGruposAsignados(asignaciones, asignatura) {
    const canEdit = hasPermission(state.user.role, 'carga', 'edit', state.user.permisos_personalizados);
    const canDelete = hasPermission(state.user.role, 'carga', 'delete', state.user.permisos_personalizados);

    return asignaciones.map(asignacion => {
        const maestro = state.maestros?.find(m => m.email === asignacion.maestro_email);
        const grupo = state.grupos?.find(g => g.id === asignacion.grupo_id);
        const grupoNombre = grupo ? grupo.nombre : (asignacion.grupo || 'Sin grupo');
        const aula = state.aulas?.find(a => a.id === asignacion.aula_id);
        const edificio = aula?.edificio_id ? state.edificios?.find(e => e.id === aula.edificio_id) : null;
        const aulaTexto = aula ? (edificio ? `${aula.nombre}/${edificio.nombre}` : aula.nombre) : 'Sin aula';
        
        return `
            <div class="grupo-asignado" data-asignacion-id="${asignacion.id}" style="padding: 0.5rem; background: var(--card); border: 1px solid var(--border); border-radius: 0.375rem; display: flex; justify-content: space-between; align-items: center; gap: 0.5rem;">
                <div style="flex: 1; min-width: 0;">
                    <div style="display: flex; align-items: center; gap: 0.5rem; margin-bottom: 0.25rem;">
                        <span class="tag bg-blue" style="font-size: 0.7rem; padding: 0.15rem 0.4rem;">Grupo ${grupoNombre}</span>
                        <span style="font-size: 0.8rem; font-weight: 500; white-space: nowrap; overflow: hidden; text-overflow: ellipsis;">${maestro?.nombre || 'Maestro no encontrado'}</span>
                    </div>
                    <div style="font-size: 0.75rem; color: var(--muted-foreground); display: flex; align-items: center; gap: 0.5rem;">
                        <span style="display: flex; align-items: center; gap: 0.25rem;">
                            <i data-lucide="clock" style="width: 0.75rem; height: 0.75rem; display: inline-block;"></i>
                            ${asignacion.horas_semanales} horas
                        </span>
                        <span style="display: flex; align-items: center; gap: 0.25rem;">
                            <i data-lucide="door-open" style="width: 0.75rem; height: 0.75rem; display: inline-block;"></i>
                            ${aulaTexto}
                        </span>
                    </div>
                </div>
                <div style="display: flex; gap: 0.25rem;">
                    ${canEdit ? `
                        <button class="edit-asignacion-btn" data-asignacion-id="${asignacion.id}" title="Editar" 
                            style="padding: 0.25rem; background: var(--muted); border: none; border-radius: 0.25rem; cursor: pointer; display: flex; align-items: center; justify-content: center;">
                            <i data-lucide="edit" style="width: 0.75rem; height: 0.75rem; color: var(--uas-blue);"></i>
                        </button>
                    ` : ''}
                    ${canDelete ? `
                        <button class="delete-asignacion-btn" data-asignacion-id="${asignacion.id}" title="Eliminar" 
                            style="padding: 0.25rem; background: var(--muted); border: none; border-radius: 0.25rem; cursor: pointer; display: flex; align-items: center; justify-content: center;">
                            <i data-lucide="trash-2" style="width: 0.75rem; height: 0.75rem; color: var(--destructive);"></i>
                        </button>
                    ` : ''}
                </div>
            </div>
        `;
    }).join('');
}

function setupEventListeners() {
    // Filtro de período
    const periodoSelect = document.getElementById('carga-periodo-select');
    if (periodoSelect) {
        periodoSelect.addEventListener('change', (e) => {
            cargaState.periodoSeleccionado = e.target.value || null;
            cargaState.carreraSeleccionada = null;
            cargaState.semestreSeleccionado = null;
            renderCurrentView();
        });
    }

    // Filtro de carrera
    const carreraSelect = document.getElementById('carga-carrera-select');
    if (carreraSelect) {
        carreraSelect.addEventListener('change', (e) => {
            cargaState.carreraSeleccionada = e.target.value || null;
            cargaState.semestreSeleccionado = null;
            renderCurrentView();
        });
    }

    // Filtro de semestre
    const semestreSelect = document.getElementById('carga-semestre-select');
    if (semestreSelect) {
        semestreSelect.addEventListener('change', (e) => {
            cargaState.semestreSeleccionado = e.target.value ? parseInt(e.target.value) : null;
            renderCurrentView();
        });
    }

    // Botón limpiar
    const clearBtn = document.getElementById('carga-clear-filters');
    if (clearBtn) {
        clearBtn.addEventListener('click', () => {
            cargaState.periodoSeleccionado = null;
            cargaState.carreraSeleccionada = null;
            cargaState.semestreSeleccionado = null;
            renderCurrentView();
        });
    }

    // Event listeners para botones de asignar/editar/eliminar
    const addGrupoBtns = document.querySelectorAll('.add-grupo-btn');
    addGrupoBtns.forEach(btn => {
        btn.addEventListener('click', (e) => {
            e.stopPropagation();
            const asignaturaId = parseInt(btn.dataset.asignaturaId);
            const asignatura = state.asignaturas?.find(a => a.id === asignaturaId);
            if (asignatura) {
                openAsignacionModal(asignatura);
            }
        });
    });

    const editBtns = document.querySelectorAll('.edit-asignacion-btn');
    editBtns.forEach(btn => {
        btn.addEventListener('click', (e) => {
            e.stopPropagation();
            const asignacionId = btn.dataset.asignacionId;
            const asignacion = state.asignaciones?.find(a => a.id === asignacionId);
            const asignatura = state.asignaturas?.find(a => a.id === asignacion?.asignatura_id);
            if (asignacion && asignatura) {
                openAsignacionModal(asignatura, asignacion);
            }
        });
    });

    const deleteBtns = document.querySelectorAll('.delete-asignacion-btn');
    deleteBtns.forEach(btn => {
        btn.addEventListener('click', async (e) => {
            e.stopPropagation();
            const asignacionId = btn.dataset.asignacionId;
            await handleDeleteAsignacion(asignacionId);
        });
    });
}

function openAsignacionModal(asignatura, asignacion = null) {
    const isEdit = !!asignacion;
    const title = isEdit ? 'Editar Asignación' : 'Asignar Profesor';
    
    const content = `
        <form id="asignacion-form" class="form">
            <div class="form-group">
                <label>Materia:</label>
                <input type="text" value="${asignatura.nombre}" disabled style="background: var(--muted);" />
            </div>
            
            <div class="form-row">
                <div class="form-group">
                    <label for="asignacion-maestro">Profesor <span class="required">*</span></label>
                    <select id="asignacion-maestro" required>
                        <option value="">Seleccionar profesor...</option>
                        ${state.maestros?.map(m => `
                            <option value="${m.id}" ${asignacion?.maestro_email === m.email ? 'selected' : ''}>
                                ${m.nombre}
                            </option>
                        `).join('') || ''}
                    </select>
                </div>
                
                <div class="form-group">
                    <label for="asignacion-grupo">Grupo <span class="required">*</span></label>
                    <select id="asignacion-grupo" required>
                        <option value="">Seleccionar grupo...</option>
                        ${state.grupos?.filter(g => g.activo).map(g => `
                            <option value="${g.id}" ${asignacion?.grupo_id == g.id ? 'selected' : ''}>
                                ${g.nombre} - ${g.turno}
                            </option>
                        `).join('') || ''}
                    </select>
                    ${!state.grupos || state.grupos.filter(g => g.activo).length === 0 ? 
                        '<small style="color: var(--destructive); display: block; margin-top: 0.25rem;">⚠️ No hay grupos disponibles. Créalos en Espacios y Grupos.</small>' 
                        : ''}
                </div>
            </div>
            
            <div class="form-row">
                <div class="form-group">
                    <label for="asignacion-horas">Horas Semanales <span class="required">*</span></label>
                    <input 
                        type="number" 
                        id="asignacion-horas" 
                        value="${asignacion?.horas_semanales || asignatura.horas_semanales || 0}" 
                        min="1" 
                        max="20"
                        required
                    />
                </div>
                
                <div class="form-group">
                    <label for="asignacion-aula">Aula/Edificio <span class="required">*</span></label>
                    <select id="asignacion-aula" required>
                        <option value="">Seleccionar aula...</option>
                        ${state.aulas?.map(a => {
                            const edificio = a.edificio_id ? state.edificios?.find(e => e.id === a.edificio_id) : null;
                            const aulaEdificio = edificio ? `${a.nombre}/${edificio.nombre}` : a.nombre;
                            const capacidadText = a.capacidad ? ` (Cap: ${a.capacidad})` : '';
                            return `
                                <option value="${a.id}" ${asignacion?.aula_id == a.id ? 'selected' : ''}>
                                    ${aulaEdificio}${capacidadText}
                                </option>
                            `;
                        }).join('') || ''}
                    </select>
                    ${!state.aulas || state.aulas.length === 0 ? 
                        '<small style="color: var(--destructive); display: block; margin-top: 0.25rem;">⚠️ No hay aulas disponibles. Créalas en Espacios y Grupos.</small>' 
                        : ''}
                </div>
            </div>
            
            <div class="form-group">
                <label for="asignacion-notas">Notas</label>
                <textarea 
                    id="asignacion-notas" 
                    rows="3" 
                    placeholder="Notas adicionales (opcional)"
                >${asignacion?.notas || ''}</textarea>
            </div>
            
            <div class="form-actions">
                <button type="button" class="btn btn-outline" id="cancel-asignacion-btn">Cancelar</button>
                <button type="submit" class="btn btn-primary">
                    <i data-lucide="${isEdit ? 'save' : 'plus'}"></i>${isEdit ? 'Guardar' : 'Asignar'}
                </button>
            </div>
        </form>
    `;

    openModal({
        title: title,
        description: isEdit ? 'Modifica los datos de la asignación' : 'Asigna un profesor a esta materia',
        body: content
    });

    setTimeout(() => {
        lucide.createIcons();
        const form = document.getElementById('asignacion-form');
        if (form) {
            form.addEventListener('submit', (e) => handleAsignacionFormSubmit(e, asignatura, asignacion), { once: true });
        }
        const cancelBtn = document.getElementById('cancel-asignacion-btn');
        if (cancelBtn) {
            cancelBtn.addEventListener('click', closeModal);
        }

        // Validación en tiempo real de horas
        const maestroSelect = document.getElementById('asignacion-maestro');
        const horasInput = document.getElementById('asignacion-horas');
        
        if (maestroSelect && horasInput) {
            const validateHoras = async () => {
                const maestroId = maestroSelect.value;
                const horasNuevas = parseInt(horasInput.value) || 0;
                
                if (!maestroId || horasNuevas <= 0) return;
                
                // Obtener info del maestro
                const maestro = state.maestros.find(m => m.id === maestroId);
                if (!maestro) return;
                
                // Calcular horas actuales del maestro en este período
                const asignacionesMaestro = (state.asignaciones || []).filter(a => 
                    a.maestro_id === maestroId && 
                    a.periodo_id === cargaState.periodoSeleccionado &&
                    (!asignacion || a.id !== asignacion.id)
                );
                const horasActuales = asignacionesMaestro.reduce((sum, a) => sum + (a.horas_semanales || 0), 0);
                const horasTotales = horasActuales + horasNuevas;
                const maxHoras = obtenerLimiteHorasMaestro(maestro);
                
                // Mostrar info del maestro
                const maestroInfo = document.getElementById('maestro-horas-info');
                if (maestroInfo) {
                    if (maxHoras > 0) {
                        const disponibles = maxHoras - horasActuales;
                        const color = horasTotales > maxHoras ? '#ef4444' : horasTotales === maxHoras ? '#f59e0b' : '#10b981';
                        maestroInfo.innerHTML = `
                            <span style="color: ${color};">\u{1F464} ${horasActuales} de ${maxHoras} horas asignadas | Disponibles: ${disponibles}h</span>
                        `;
                    } else {
                        maestroInfo.innerHTML = '<span style="color: var(--muted-foreground);">Sin límite de horas definido</span>';
                    }
                }
                
                // Mostrar advertencias
                const warningDiv = document.getElementById('horas-validation-warning');
                if (warningDiv) {
                    const warnings = [];
                    
                    if (maxHoras > 0 && horasTotales > maxHoras) {
                        warnings.push(`\u{26A0}\uFE0F El maestro excedería su límite de ${maxHoras} horas (${horasTotales}h totales)`);
                    }
                    
                    if (warnings.length > 0) {
                        warningDiv.innerHTML = warnings.map(w => `<div style="color: #ef4444; margin-top: 0.25rem;">${w}</div>`).join('');
                        horasInput.setCustomValidity('Excede el límite de horas');
                    } else {
                        warningDiv.innerHTML = '<span style="color: #10b981;">\u2713 Horas dentro del límite</span>';
                        horasInput.setCustomValidity('');
                    }
                }
            };
            
            maestroSelect.addEventListener('change', validateHoras);
            horasInput.addEventListener('input', validateHoras);
            
            // Validación inicial
            setTimeout(validateHoras, 100);
        }
    }, 0);
}

let isSubmittingAsignacion = false;

async function handleAsignacionFormSubmit(e, asignatura, asignacionExistente = null) {
    e.preventDefault();

    if (isSubmittingAsignacion) {
        console.log('⏳ Ya hay una asignación en proceso, ignorando...');
        return;
    }

    isSubmittingAsignacion = true;

    try {
        const maestroIdStr = document.getElementById('asignacion-maestro').value;
        const maestroId = parseInt(maestroIdStr);
        const grupoIdStr = document.getElementById('asignacion-grupo').value;
        const grupoId = parseInt(grupoIdStr);
        const aulaIdStr = document.getElementById('asignacion-aula').value;
        const aulaId = parseInt(aulaIdStr);
        const horasSemanales = parseInt(document.getElementById('asignacion-horas').value);
        const notas = document.getElementById('asignacion-notas').value.trim();

        // VALIDACIÓN: Verificar que se seleccionó un maestro
        if (!maestroIdStr) {
            showToast.error('Debes seleccionar un profesor');
            return;
        }

        // VALIDACIÓN: Verificar que se seleccionó un grupo
        if (!grupoIdStr) {
            showToast.error('Debes seleccionar un grupo');
            return;
        }
        
        // VALIDACIÓN: Verificar que se seleccionó un aula
        if (!aulaIdStr) {
            showToast.error('Debes seleccionar un aula');
            return;
        }

        // Obtener el grupo seleccionado
        const grupo = state.grupos.find(g => g.id === grupoId);

        // VALIDACIÓN: Verificar límite de horas del maestro
        const maestro = state.maestros.find(m => parseInt(m.id) === maestroId);
        
        if (!maestro) {
            showToast.error('Maestro no encontrado');
            return;
        }
        
        const limiteHoras = obtenerLimiteHorasMaestro(maestro);
        
        if (limiteHoras === 0) {
            // Advertencia: maestro sin límite definido
            console.warn(`⚠️ Maestro ${maestro.nombre} no tiene límite de horas definido (sin plaza asignada)`);
            showToast.info(`Nota: El maestro no tiene plaza asignada. Se recomienda asignar una plaza desde la vista de Maestros.`);
        } else {
            // Validar límite de horas
            const asignacionesMaestro = (state.asignaciones || []).filter(a => 
                a.maestro_email === maestro.email && 
                a.periodo_id === cargaState.periodoSeleccionado &&
                (!asignacionExistente || a.id !== asignacionExistente.id)
            );
            const horasActuales = asignacionesMaestro.reduce((sum, a) => sum + (a.horas_semanales || 0), 0);
            const horasTotales = horasActuales + horasSemanales;
            
            if (horasTotales > limiteHoras) {
                const plaza = state.plazas?.find(p => p.id === maestro.plaza_id);
                const plazaNombre = plaza ? ` (Plaza: ${plaza.nombre})` : '';
                showToast.error(`El maestro ya tiene ${horasActuales} horas asignadas${plazaNombre}. Asignar ${horasSemanales} horas más excedería su límite de ${limiteHoras} horas semanales.`);
                return;
            }
        }

        // VALIDACIÓN: Verificar que esta combinación asignatura-grupo no tenga ya un maestro asignado
        const asignacionDuplicada = (state.asignaciones || []).find(a => 
            a.asignatura_id === asignatura.id && 
            a.grupo_id === grupoId &&
            a.periodo_id === cargaState.periodoSeleccionado &&
            (!asignacionExistente || a.id !== asignacionExistente.id)
        );
        
        if (asignacionDuplicada) {
            const maestroDuplicado = state.maestros?.find(m => m.id === asignacionDuplicada.maestro_id);
            showToast.error(`Este grupo ya tiene asignado a ${maestroDuplicado?.nombre || 'otro maestro'} para esta materia en este período.`);
            return;
        }

        const asignacionData = {
            periodo_id: cargaState.periodoSeleccionado,
            maestro_id: maestroId,
            maestro_email: maestro.email,
            asignatura_id: asignatura.id,
            carrera_id: asignatura.carrera_id, // Usar el carrera_id de la asignatura
            semestre: asignatura.semestre,
            grupo_id: grupoId,
            grupo: grupo.nombre, // Mantener compatibilidad temporal
            aula_id: aulaId,
            horas_semanales: horasSemanales,
            notas: notas || null
        };

        if (asignacionExistente) {
            await api.asignaciones.update(asignacionExistente.id, asignacionData);
            showToast.success('Asignación actualizada correctamente');
        } else {
            await api.asignaciones.add(asignacionData);
            showToast.success('Profesor asignado correctamente');
        }

        closeModal();

        // Recargar asignaciones
        const asignaciones = await api.asignaciones.getAll();
        loadData('asignaciones', asignaciones);

        renderCurrentView();
        lucide.createIcons();
    } catch (error) {
        console.error('Error al guardar asignación:', error);
        if (error.code === '23505') {
            // Error de clave duplicada - puede ser por dos razones:
            if (error.message.includes('unique_asignatura_grupo_periodo')) {
                showToast.error('Esta materia y grupo ya están asignados a otro maestro en este período');
            } else {
                showToast.error('Este maestro ya tiene asignada esta materia y grupo en este período');
            }
        } else {
            showToast.error(error.message || 'Error al guardar la asignación');
        }
    } finally {
        isSubmittingAsignacion = false;
    }
}

async function handleDeleteAsignacion(id) {
    const asignacion = state.asignaciones?.find(a => a.id === id);
    if (!asignacion) return;

    const maestro = state.maestros?.find(m => m.email === asignacion.maestro_email);
    const asignatura = state.asignaturas?.find(a => a.id === asignacion.asignatura_id);

    const confirmed = await showConfirmDialog(
        'Eliminar Asignación',
        `¿Eliminar la asignación de <strong>${maestro?.nombre || 'este profesor'}</strong> en <strong>${asignatura?.nombre || 'esta materia'}</strong> (Grupo ${asignacion.grupo})?`
    );

    if (!confirmed) return;

    try {
        await api.asignaciones.delete(id);
        showToast.success('Asignación eliminada correctamente');

        // Recargar asignaciones
        const asignaciones = await api.asignaciones.getAll();
        loadData('asignaciones', asignaciones);

        renderCurrentView();
        lucide.createIcons();
    } catch (error) {
        console.error('Error al eliminar asignación:', error);
        showToast.error(error.message || 'Error al eliminar la asignación');
    }
}
