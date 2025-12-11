import { state, setEditingItem, loadData, setActiveView } from '../state.js';
import { api } from '../api.js';
import { openModal, closeModal, showConfirmDialog } from '../ui.js';
import { renderCurrentView } from '../main.js';
import { showToast } from '../toast.js';
import { hasPermission } from '../permissions.js';

// Estado local para filtros
let filtrosState = {
    busqueda: '',
    activo: ''
};

export function renderPeriodosAcademicos() {
    // Verificar permisos
    const canCreate = hasPermission(state.user.role, 'periodos', 'create', state.user.permisos_personalizados);
    
    const header = `
        <div class="view-header">
            <div>
                <h2>Períodos Académicos</h2>
                <p>Gestiona los períodos académicos (semestres) del sistema.</p>
            </div>
            ${canCreate ? '<button id="add-periodo-btn" class="btn btn-primary"><i data-lucide="calendar-plus"></i>Crear Período</button>' : ''}
        </div>
    `;

    // Sistema de filtros
    const filtros = `
        <div class="periodos-filters-container">
            <div class="filters-row">
                <div class="search-input-wrapper">
                    <input 
                        type="text" 
                        id="periodos-search" 
                        placeholder="Buscar por nombre o código..."
                        value="${filtrosState.busqueda}"
                        class="search-input"
                    />
                    <i data-lucide="search" class="search-icon"></i>
                </div>
                <select id="periodos-filter-activo" class="filter-select">
                    <option value="">Todos los períodos</option>
                    <option value="true" ${filtrosState.activo === 'true' ? 'selected' : ''}>Activos</option>
                    <option value="false" ${filtrosState.activo === 'false' ? 'selected' : ''}>Inactivos</option>
                </select>
                <button id="periodos-clear-filters" class="btn btn-outline">
                    <i data-lucide="x"></i>Limpiar
                </button>
            </div>
        </div>
    `;

    // Filtrar períodos
    const periodosFiltrados = filtrarPeriodos();
    
    const totalPeriodos = state.periodos?.length || 0;
    const mostrandoPeriodos = periodosFiltrados.length;
    
    const contador = `
        <div class="periodos-counter">
            <span>Mostrando <strong>${mostrandoPeriodos}</strong> de <strong>${totalPeriodos}</strong> períodos</span>
        </div>
    `;

    // Renderizar tarjetas de períodos
    const periodosHTML = periodosFiltrados.length > 0
        ? periodosFiltrados.map(renderPeriodoCard).join('')
        : '<div class="card empty-state" style="grid-column: 1/-1;"><i data-lucide="calendar-x"></i><p>No se encontraron períodos con los filtros aplicados</p></div>';

    const mainContent = `
        <div class="periodos-view">
            ${header}
            ${filtros}
            ${contador}
            <div class="grid-container" style="grid-template-columns: repeat(auto-fill, minmax(320px, 1fr)); gap: 1rem; margin-top: 1.5rem;">
                ${periodosHTML}
            </div>
        </div>
    `;

    // Configurar event listeners después de renderizar
    setTimeout(() => {
        lucide.createIcons();
        setupEventListeners();
    }, 0);
    
    return mainContent;
}

// Función para actualizar solo las tarjetas sin recargar toda la vista
function updatePeriodosCards() {
    const periodosFiltrados = filtrarPeriodos();
    const totalPeriodos = state.periodos?.length || 0;
    const mostrandoPeriodos = periodosFiltrados.length;
    
    // Actualizar contador
    const counter = document.querySelector('.periodos-counter span');
    if (counter) {
        counter.innerHTML = `Mostrando <strong>${mostrandoPeriodos}</strong> de <strong>${totalPeriodos}</strong> períodos`;
    }
    
    // Actualizar tarjetas
    const gridContainer = document.querySelector('.grid-container');
    if (gridContainer) {
        const periodosHTML = periodosFiltrados.length > 0
            ? periodosFiltrados.map(renderPeriodoCard).join('')
            : '<div class="card empty-state" style="grid-column: 1/-1;"><i data-lucide="calendar-x"></i><p>No se encontraron períodos con los filtros aplicados</p></div>';
        
        gridContainer.innerHTML = periodosHTML;
        lucide.createIcons();
    }
}

function renderPeriodoCard(periodo) {
    const canEdit = hasPermission(state.user.role, 'periodos', 'edit', state.user.permisos_personalizados);
    const canDelete = hasPermission(state.user.role, 'periodos', 'delete', state.user.permisos_personalizados);
    
    const fechaInicio = new Date(periodo.fecha_inicio).toLocaleDateString('es-MX', { 
        year: 'numeric', 
        month: 'short', 
        day: 'numeric' 
    });
    const fechaFin = new Date(periodo.fecha_fin).toLocaleDateString('es-MX', { 
        year: 'numeric', 
        month: 'short', 
        day: 'numeric' 
    });
    
    const activo = periodo.activo;
    const headerColor = activo ? 'bg-blue' : 'bg-gray';
    
    return `
        <div class="card periodo-card" data-periodo-id="${periodo.id}" style="padding: 0.75rem; max-width: 350px;">
            <div class="card-header ${headerColor}" style="padding: 0.75rem; margin: -0.75rem -0.75rem 0.75rem -0.75rem;">
                <div class="card-header-content" style="gap: 0.5rem;">
                    <div class="card-title-group" style="gap: 0.5rem;">
                        <div class="icon-wrapper bg-white" style="width: 2rem; height: 2rem; display: flex; align-items: center; justify-content: center;">
                            <i data-lucide="${activo ? 'calendar-check' : 'calendar'}" style="width: 1rem; height: 1rem;"></i>
                        </div>
                        <div>
                            <h3 class="card-title" style="font-size: 0.95rem; margin-bottom: 0.15rem;">${periodo.nombre}</h3>
                            <span style="font-size: 0.75rem; color: rgba(255,255,255,0.9);">Código: ${periodo.codigo}</span>
                        </div>
                    </div>
                    <div class="card-actions" style="gap: 0.25rem;">
                        ${activo ? '<span class="tag tag-small" style="background: rgba(255,255,255,0.3); color: white; font-size: 0.7rem; padding: 0.15rem 0.4rem;">Activo</span>' : ''}
                        ${canEdit ? `<button class="edit-periodo-btn" data-id="${periodo.id}" title="Editar" style="padding: 0.35rem; background: white; border: none; border-radius: 0.375rem; cursor: pointer; display: flex; align-items: center; justify-content: center;"><i data-lucide="edit" style="width: 0.9rem; height: 0.9rem; color: var(--uas-blue);"></i></button>` : ''}
                        ${canDelete && !activo ? `<button class="delete-periodo-btn" data-id="${periodo.id}" title="Eliminar" style="padding: 0.35rem; background: white; border: none; border-radius: 0.375rem; cursor: pointer; display: flex; align-items: center; justify-content: center;"><i data-lucide="trash-2" style="width: 0.9rem; height: 0.9rem; color: var(--destructive);"></i></button>` : ''}
                    </div>
                </div>
            </div>
            <div class="card-content" style="gap: 0.5rem; padding: 0;">
                <div class="info-row" style="gap: 0.5rem;">
                    <i data-lucide="calendar-days" style="width: 0.95rem; height: 0.95rem;"></i>
                    <span style="color: var(--muted-foreground); font-size: 0.8rem;">Inicio: <strong style="font-size: 0.8rem;">${fechaInicio}</strong></span>
                </div>
                <div class="info-row" style="gap: 0.5rem;">
                    <i data-lucide="calendar-x" style="width: 0.95rem; height: 0.95rem;"></i>
                    <span style="color: var(--muted-foreground); font-size: 0.8rem;">Fin: <strong style="font-size: 0.8rem;">${fechaFin}</strong></span>
                </div>
                <div class="info-row" style="gap: 0.5rem;">
                    <i data-lucide="${activo ? 'check-circle' : 'circle'}" style="width: 0.95rem; height: 0.95rem;"></i>
                    <div style="display: flex; align-items: center; gap: 0.5rem;">
                        <span style="color: var(--muted-foreground); font-size: 0.8rem;">Estado:</span>
                        <span class="tag ${activo ? 'bg-green' : 'bg-gray'}" style="font-size: 0.75rem; padding: 0.15rem 0.5rem;">${activo ? 'Activo' : 'Inactivo'}</span>
                    </div>
                </div>
                ${canEdit && !activo ? `
                <div style="margin-top: 0.5rem; padding-top: 0.75rem; border-top: 1px solid var(--border);">
                    <button 
                        class="btn btn-sm btn-success activate-periodo-btn" 
                        data-id="${periodo.id}"
                        style="width: 100%; display: flex; align-items: center; justify-content: center; gap: 0.35rem; font-size: 0.85rem;"
                    >
                        <i data-lucide="power" style="width: 14px; height: 14px;"></i>
                        Activar Período
                    </button>
                </div>
                ` : ''}
            </div>
        </div>
    `;
}

function filtrarPeriodos() {
    let periodos = state.periodos || [];
    
    // Filtrar por búsqueda (nombre o código)
    if (filtrosState.busqueda) {
        const busquedaLower = filtrosState.busqueda.toLowerCase();
        periodos = periodos.filter(p => 
            p.nombre.toLowerCase().includes(busquedaLower) ||
            p.codigo.toLowerCase().includes(busquedaLower)
        );
    }
    
    // Filtrar por estado activo
    if (filtrosState.activo !== '') {
        const activoBool = filtrosState.activo === 'true';
        periodos = periodos.filter(p => p.activo === activoBool);
    }
    
    // Ordenar: activos primero, luego por fecha de inicio descendente
    return periodos.sort((a, b) => {
        if (a.activo !== b.activo) {
            return a.activo ? -1 : 1;
        }
        return new Date(b.fecha_inicio) - new Date(a.fecha_inicio);
    });
}

function setupEventListeners() {
    // Botón crear período
    const addBtn = document.getElementById('add-periodo-btn');
    if (addBtn) {
        addBtn.addEventListener('click', () => openPeriodoModal());
    }
    
    // Filtros
    const searchInput = document.getElementById('periodos-search');
    if (searchInput) {
        searchInput.addEventListener('input', (e) => {
            filtrosState.busqueda = e.target.value;
            updatePeriodosCards();
        });
    }
    
    const filterActivo = document.getElementById('periodos-filter-activo');
    if (filterActivo) {
        filterActivo.addEventListener('change', (e) => {
            filtrosState.activo = e.target.value;
            updatePeriodosCards();
        });
    }
    
    const clearBtn = document.getElementById('periodos-clear-filters');
    if (clearBtn) {
        clearBtn.addEventListener('click', () => {
            filtrosState.busqueda = '';
            filtrosState.activo = '';
            // Actualizar el input de búsqueda
            const searchInput = document.getElementById('periodos-search');
            if (searchInput) searchInput.value = '';
            // Actualizar el select
            const filterActivo = document.getElementById('periodos-filter-activo');
            if (filterActivo) filterActivo.value = '';
            updatePeriodosCards();
        });
    }
    
    // Event delegation para botones de las tarjetas
    const gridContainer = document.querySelector('.grid-container');
    if (gridContainer) {
        gridContainer.addEventListener('click', async (e) => {
            const activateBtn = e.target.closest('.activate-periodo-btn');
            const editBtn = e.target.closest('.edit-periodo-btn');
            const deleteBtn = e.target.closest('.delete-periodo-btn');
            
            if (activateBtn) {
                const id = activateBtn.dataset.id;
                await handleActivatePeriodo(id);
            } else if (editBtn) {
                const id = editBtn.dataset.id;
                const periodo = state.periodos.find(p => p.id === id);
                if (periodo) {
                    openPeriodoModal(periodo);
                }
            } else if (deleteBtn) {
                const id = deleteBtn.dataset.id;
                await handleDeletePeriodo(id);
            }
        });
    }
}

function openPeriodoModal(periodo = null) {
    const isEdit = !!periodo;
    const title = isEdit ? 'Editar Período Académico' : 'Crear Período Académico';
    
    // Formatear fechas para input type="date" (YYYY-MM-DD)
    const fechaInicio = periodo ? new Date(periodo.fecha_inicio).toISOString().split('T')[0] : '';
    const fechaFin = periodo ? new Date(periodo.fecha_fin).toISOString().split('T')[0] : '';
    
    const content = `
        <form id="periodo-form" class="form">
            <div class="form-group">
                <label for="periodo-nombre">Nombre del Período <span class="required">*</span></label>
                <input 
                    type="text" 
                    id="periodo-nombre" 
                    value="${periodo ? periodo.nombre : ''}" 
                    placeholder="Ej: Enero - Junio 2025"
                    required
                />
            </div>
            
            <div class="form-group">
                <label for="periodo-codigo">Código <span class="required">*</span></label>
                <input 
                    type="text" 
                    id="periodo-codigo" 
                    value="${periodo ? periodo.codigo : ''}" 
                    placeholder="Ej: 2025-1"
                    ${isEdit ? 'disabled' : ''}
                    required
                />
                ${isEdit ? '<small class="form-hint">El código no se puede modificar</small>' : ''}
            </div>
            
            <div class="form-row">
                <div class="form-group">
                    <label for="periodo-fecha-inicio">Fecha Inicio <span class="required">*</span></label>
                    <input 
                        type="date" 
                        id="periodo-fecha-inicio" 
                        value="${fechaInicio}"
                        required
                    />
                </div>
                
                <div class="form-group">
                    <label for="periodo-fecha-fin">Fecha Fin <span class="required">*</span></label>
                    <input 
                        type="date" 
                        id="periodo-fecha-fin" 
                        value="${fechaFin}"
                        required
                    />
                </div>
            </div>
            
            ${isEdit && !periodo.activo ? `
                <div class="form-group">
                    <label class="checkbox-label">
                        <input type="checkbox" id="periodo-activar" />
                        <span>Activar este período (desactivará otros períodos)</span>
                    </label>
                </div>
            ` : ''}
            
            <div class="form-actions">
                <button type="button" class="btn btn-outline" id="cancel-periodo-btn">Cancelar</button>
                <button type="submit" class="btn btn-primary">
                    <i data-lucide="${isEdit ? 'save' : 'plus'}"></i>${isEdit ? 'Guardar' : 'Crear'}
                </button>
            </div>
        </form>
    `;
    
    openModal({
        title: title,
        description: isEdit ? 'Modifica los datos del período académico' : 'Completa los datos para crear un nuevo período académico',
        body: content
    });
    
    setTimeout(() => {
        lucide.createIcons();
        const form = document.getElementById('periodo-form');
        if (form) {
            const handleSubmit = async (e) => {
                e.preventDefault();
                e.stopPropagation();
                // Deshabilitar el botón de submit para prevenir doble click
                const submitBtn = form.querySelector('button[type="submit"]');
                if (submitBtn) {
                    submitBtn.disabled = true;
                    submitBtn.innerHTML = '<i data-lucide="loader" class="animate-spin"></i>Guardando...';
                    lucide.createIcons();
                }
                await handlePeriodoFormSubmit(e, periodo);
                // Re-habilitar el botón si hubo error (si fue exitoso, el modal se cierra)
                if (submitBtn && document.getElementById('periodo-form')) {
                    submitBtn.disabled = false;
                    submitBtn.innerHTML = `<i data-lucide="${periodo ? 'save' : 'plus'}"></i>${periodo ? 'Guardar' : 'Crear'}`;
                    lucide.createIcons();
                }
            };
            form.addEventListener('submit', handleSubmit);
        }
        const cancelBtn = document.getElementById('cancel-periodo-btn');
        if (cancelBtn) {
            cancelBtn.addEventListener('click', closeModal);
        }
    }, 0);
}

async function handlePeriodoFormSubmit(e, periodoExistente = null) {
    e.preventDefault();
    
    const nombre = document.getElementById('periodo-nombre').value.trim();
    const codigo = document.getElementById('periodo-codigo').value.trim();
    const fechaInicio = document.getElementById('periodo-fecha-inicio').value;
    const fechaFin = document.getElementById('periodo-fecha-fin').value;
    const activar = document.getElementById('periodo-activar')?.checked || false;
    
    // Validar que el código no esté vacío
    if (!codigo) {
        showToast.error('El código del período es requerido');
        return;
    }
    
    // Validar que el código no exista ya (solo al crear o si se cambió el código)
    if (!periodoExistente || periodoExistente.codigo !== codigo) {
        const codigoExistente = state.periodos.find(p => p.codigo === codigo);
        if (codigoExistente) {
            showToast.error(`El código "${codigo}" ya está en uso. Por favor usa un código diferente.`);
            return;
        }
    }
    
    // Validar fechas
    if (new Date(fechaFin) <= new Date(fechaInicio)) {
        showToast.error('La fecha de fin debe ser posterior a la fecha de inicio');
        return;
    }
    
    const periodoData = {
        nombre,
        fecha_inicio: fechaInicio,
        fecha_fin: fechaFin
    };
    
    if (!periodoExistente) {
        periodoData.codigo = codigo;
    }
    
    if (activar) {
        periodoData.activo = true;
    }
    
    try {
        if (periodoExistente) {
            // Actualizar
            await api.periodos.update(periodoExistente.id, periodoData);
            showToast.success('Período actualizado correctamente');
        } else {
            // Crear
            await api.periodos.add(periodoData);
            showToast.success('Período creado correctamente');
        }
        
        closeModal();
        
        // Recargar solo los datos de períodos
        const periodos = await api.periodos.getAll();
        loadData('periodos', periodos);
        
        // Renderizar la vista directamente
        renderCurrentView();
        lucide.createIcons();
    } catch (error) {
        console.error('Error al guardar período:', error);
        
        // Detectar error de código duplicado
        if (error.message.includes('Duplicate entry') && error.message.includes('codigo')) {
            // Extraer el código del mensaje de error
            const match = error.message.match(/Duplicate entry '([^']+)'/);
            const codigoDuplicado = match ? match[1] : codigo;
            showToast.error(`Ya existe un período con el código "${codigoDuplicado}". Recarga la página para ver los períodos actuales.`);
        } else if (error.message.includes('Integrity constraint violation') && error.message.includes('1062')) {
            showToast.error(`Ya existe un período con ese código. Recarga la página para ver los períodos actuales.`);
        } else {
            showToast.error(error.message || 'Error al guardar el período');
        }
    }
}

async function handleActivatePeriodo(id) {
    const periodo = state.periodos.find(p => p.id === id);
    if (!periodo) return;
    
    const confirmed = await showConfirmDialog(
        '¿Activar este período?',
        `Se activará el período <strong>${periodo.nombre}</strong> y se desactivará cualquier otro período activo.`,
        'Activar',
        'question'
    );
    
    if (!confirmed) return;
    
    try {
        await api.periodos.activate(id);
        showToast.success('Período activado correctamente');
        
        // Recargar solo los datos de períodos
        const periodos = await api.periodos.getAll();
        loadData('periodos', periodos);
        
        // Renderizar la vista directamente
        renderCurrentView();
        lucide.createIcons();
    } catch (error) {
        console.error('Error al activar período:', error);
        showToast.error(error.message || 'Error al activar el período');
    }
}

async function handleDeletePeriodo(id) {
    const periodo = state.periodos.find(p => p.id === id);
    if (!periodo) return;
    
    const confirmed = await showConfirmDialog(
        'Eliminar Período',
        `¿Está seguro de que desea eliminar el período <strong>${periodo.nombre}</strong>? Esta acción no se puede deshacer.`
    );
    
    if (!confirmed) return;
    
    try {
        await api.periodos.delete(id);
        showToast.success('Período eliminado correctamente');
        
        // Recargar solo los datos de períodos
        const periodos = await api.periodos.getAll();
        loadData('periodos', periodos);
        
        // Renderizar la vista directamente
        renderCurrentView();
        lucide.createIcons();
    } catch (error) {
        console.error('Error al eliminar período:', error);
        showToast.error(error.message || 'Error al eliminar el período');
    }
}
