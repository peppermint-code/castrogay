import { state, setEditingItem, loadData as updateStateData } from '../state.js';
import { api } from '../api.js';
import { openModal, closeModal, showConfirmDialog } from '../ui.js';
import { renderCurrentView } from '../main.js';
import { showToast } from '../toast.js';

// Iconos por tipo de plaza
const ICONOS_TIPO_PLAZA = {
    'Tiempo Completo': 'briefcase',
    'Asignatura': 'book-open',
    'Medio Tiempo': 'clock',
    'Por Horas': 'timer',
    'Sin categoría': 'help-circle'
};

// Colores por tipo de plaza (consistentes con el esquema azul/dorado institucional)
const COLORES_TIPO_PLAZA = {
    'Tiempo Completo': { bg: 'var(--uas-blue)', icon: 'var(--uas-gold)' },
    'Asignatura': { bg: 'var(--uas-blue)', icon: 'var(--uas-gold)' },
    'Medio Tiempo': { bg: 'var(--uas-blue)', icon: 'var(--uas-gold)' },
    'Por Horas': { bg: 'var(--uas-blue)', icon: 'var(--uas-gold)' },
    'Sin categoría': { bg: 'var(--uas-blue)', icon: 'var(--uas-gold)' }
};

export function renderPlazas() {
    const header = `
        <div class="view-header">
            <div>
                <h2>Gestión de Plazas</h2>
                <p>Administra los tipos de contratación y límites de horas semanales.</p>
            </div>
            <button id="add-plaza-btn" class="btn btn-primary"><i data-lucide="plus"></i>Agregar Plaza</button>
        </div>
    `;

    if (!state.plazas || state.plazas.length === 0) {
        return header + `<div class="card empty-state"><i data-lucide="briefcase"></i><p>No hay plazas registradas</p></div>`;
    }

    // Agrupar plazas por tipo
    const plazasPorTipo = state.plazas.reduce((acc, plaza) => {
        const tipo = plaza.tipo || 'Sin categoría';
        if (!acc[tipo]) acc[tipo] = [];
        acc[tipo].push(plaza);
        return acc;
    }, {});

    // Ordenar cada grupo por horas_semanales descendente
    Object.keys(plazasPorTipo).forEach(tipo => {
        plazasPorTipo[tipo].sort((a, b) => b.horas_semanales - a.horas_semanales);
    });

    let cardsHTML = '';
    const tiposOrdenados = ['Tiempo Completo', 'Asignatura', 'Medio Tiempo', 'Por Horas', 'Sin categoría'];
    
    tiposOrdenados.forEach((tipo, index) => {
        if (!plazasPorTipo[tipo]) return;
        
        const colores = COLORES_TIPO_PLAZA[tipo];
        const icono = ICONOS_TIPO_PLAZA[tipo];
        const totalMaestros = plazasPorTipo[tipo].reduce((sum, p) => {
            return sum + state.maestros.filter(m => m.plaza_id === p.id).length;
        }, 0);
        
        const isExpanded = index === 0; // Solo la primera sección abierta por defecto
        
        cardsHTML += `
            <div class="plazas-section" data-tipo="${tipo}">
                <div class="plazas-section-header plazas-accordion-header" data-expanded="${isExpanded ? 'true' : 'false'}">
                    <div class="plazas-section-icon" style="background-color: ${colores.bg};">
                        <i data-lucide="${icono}" style="color: ${colores.icon};"></i>
                    </div>
                    <div class="plazas-section-info">
                        <h3 class="plazas-section-title">${tipo}</h3>
                        <span class="plazas-section-stats">
                            ${plazasPorTipo[tipo].length} ${plazasPorTipo[tipo].length === 1 ? 'plaza' : 'plazas'} · 
                            ${totalMaestros} ${totalMaestros === 1 ? 'maestro' : 'maestros'}
                        </span>
                    </div>
                    <div class="plazas-accordion-icon">
                        <i data-lucide="chevron-down"></i>
                    </div>
                </div>
                <div class="plazas-grid-wrapper" style="max-height: ${isExpanded ? '5000px' : '0'};">
                    <div class="plazas-grid">
                        ${plazasPorTipo[tipo].map(plaza => {
                        const maestrosAsignados = state.maestros.filter(m => m.plaza_id === plaza.id).length;
                        const porcentajeUso = maestrosAsignados > 0 ? Math.min((maestrosAsignados * 100) / 10, 100) : 0;
                        
                        return `
                            <div class="plaza-card" data-plaza-id="${plaza.id}">
                                <div class="plaza-card-header" style="background-color: ${colores.bg};">
                                    <div class="plaza-card-title-group">
                                        <div class="icon-wrapper" style="background-color: ${colores.icon};">
                                            <i data-lucide="${icono}" style="color: ${colores.bg};"></i>
                                        </div>
                                        <div class="plaza-card-title-text">
                                            <h4 class="plaza-card-title">${plaza.nombre}</h4>
                                            <span class="plaza-card-subtitle">${plaza.horas_semanales}h semanales</span>
                                        </div>
                                    </div>
                                    <div class="card-actions">
                                        <button class="edit-plaza-btn" data-id="${plaza.id}" title="Editar">
                                            <i data-lucide="edit"></i>
                                        </button>
                                        <button class="delete-plaza-btn delete" data-id="${plaza.id}" title="Eliminar" ${maestrosAsignados > 0 ? 'disabled style="opacity: 0.4; cursor: not-allowed;"' : ''}>
                                            <i data-lucide="trash-2"></i>
                                        </button>
                                    </div>
                                </div>
                                <div class="plaza-card-content">
                                    <div class="plaza-info-row">
                                        <i data-lucide="file-text" style="color: ${colores.bg};"></i>
                                        <span class="plaza-descripcion">${plaza.descripcion || 'Sin descripción'}</span>
                                    </div>
                                    <div class="plaza-stats-row">
                                        <div class="plaza-stat">
                                            <span class="plaza-stat-label">Estado</span>
                                            <span class="plaza-status-badge ${plaza.activo ? 'status-active' : 'status-inactive'}">
                                                <i data-lucide="${plaza.activo ? 'check-circle' : 'x-circle'}"></i>
                                                ${plaza.activo ? 'Activa' : 'Inactiva'}
                                            </span>
                                        </div>
                                        <div class="plaza-stat">
                                            <span class="plaza-stat-label">Maestros</span>
                                            <div class="plaza-maestros-badge">
                                                <i data-lucide="users" style="color: ${colores.bg};"></i>
                                                <strong style="color: ${colores.bg};">${maestrosAsignados}</strong>
                                            </div>
                                        </div>
                                    </div>
                                    ${maestrosAsignados > 0 ? `
                                        <div class="plaza-usage-bar">
                                            <div class="plaza-usage-label">
                                                <span style="font-size: 0.75rem; color: var(--muted-foreground);">Ocupación</span>
                                                <span style="font-size: 0.75rem; font-weight: 600; color: ${colores.bg};">${maestrosAsignados} asignados</span>
                                            </div>
                                            <div class="plaza-progress">
                                                <div class="plaza-progress-fill" style="width: ${porcentajeUso}%; background-color: ${colores.bg};"></div>
                                            </div>
                                        </div>
                                    ` : ''}
                                </div>
                            </div>
                        `;
                    }).join('')}
                    </div>
                </div>
            </div>
        `;
    });

    return header + cardsHTML;
}

export function setupPlazasListeners() {
    // Acordeón de secciones
    document.querySelectorAll('.plazas-accordion-header').forEach(header => {
        header.addEventListener('click', (e) => {
            // No expandir/colapsar si se hace click en un botón de acción
            if (e.target.closest('button')) return;
            
            const section = header.closest('.plazas-section');
            const wrapper = section.querySelector('.plazas-grid-wrapper');
            const isCurrentlyExpanded = header.getAttribute('data-expanded') === 'true';
            
            // Colapsar todas las secciones
            document.querySelectorAll('.plazas-accordion-header').forEach(h => {
                h.setAttribute('data-expanded', 'false');
                const s = h.closest('.plazas-section');
                const w = s.querySelector('.plazas-grid-wrapper');
                if (w) {
                    w.style.maxHeight = '0';
                }
            });
            
            // Si la sección clickeada estaba colapsada, expandirla
            if (!isCurrentlyExpanded) {
                header.setAttribute('data-expanded', 'true');
                wrapper.style.maxHeight = '5000px';
            }
            
            // Re-renderizar iconos de Lucide
            setTimeout(() => {
                if (window.lucide) {
                    window.lucide.createIcons();
                }
            }, 50);
        });
    });
    
    // Botón de agregar plaza
    const addBtn = document.getElementById('add-plaza-btn');
    if (addBtn) {
        addBtn.addEventListener('click', () => {
            setEditingItem(null);
            openModal({
                title: 'Agregar Plaza',
                description: 'Completa el formulario para crear una nueva plaza.',
                body: getPlazaFormBody()
            });
            
            // Inicializar iconos y listeners del formulario
            setTimeout(() => {
                if (window.lucide) {
                    window.lucide.createIcons();
                }
                setupPlazaFormListeners();
            }, 100);
        });
    }

    // Botones de editar
    document.querySelectorAll('.edit-plaza-btn').forEach(btn => {
        btn.addEventListener('click', (e) => {
            e.preventDefault();
            e.stopPropagation();
            const id = parseInt(e.currentTarget.dataset.id);
            const plaza = state.plazas.find(p => p.id === id);
            if (plaza) {
                setEditingItem(plaza);
                openModal({
                    title: 'Editar Plaza',
                    description: 'Modifica la información de la plaza.',
                    body: getPlazaFormBody(plaza)
                });
                
                // Inicializar iconos y listeners del formulario
                setTimeout(() => {
                    if (window.lucide) {
                        window.lucide.createIcons();
                    }
                    setupPlazaFormListeners();
                }, 100);
            }
        });
    });

    // Botones de eliminar
    document.querySelectorAll('.delete-plaza-btn').forEach(btn => {
        btn.addEventListener('click', async (e) => {
            e.preventDefault();
            e.stopPropagation();
            const id = parseInt(e.currentTarget.dataset.id);
            const plaza = state.plazas.find(p => p.id === id);
            
            const maestrosAsignados = state.maestros.filter(m => m.plaza_id === id).length;
            
            if (maestrosAsignados > 0) {
                showToast.error(`No se puede eliminar la plaza "${plaza.nombre}" porque tiene ${maestrosAsignados} maestro(s) asignado(s)`);
                return;
            }
            
            const confirmed = await showConfirmDialog(
                '¿Confirmar eliminación?',
                `¿Está seguro de eliminar la plaza "${plaza.nombre}"?`
            );
            
            if (confirmed) {
                try {
                    await api.plazas.delete(id);
                    
                    // Recargar las plazas desde la API
                    const plazas = await api.plazas.getAll();
                    updateStateData('plazas', plazas);
                    
                    renderCurrentView(); // Re-renderizar la vista
                    showToast.success('Plaza eliminada correctamente');
                } catch (error) {
                    console.error('Error al eliminar plaza:', error);
                    showToast.error('Error al eliminar plaza: ' + error.message);
                }
            }
        });
    });
}

// Configurar listeners del formulario de plaza
function setupPlazaFormListeners() {
    const form = document.getElementById('plaza-form');
    const cancelBtn = document.getElementById('cancel-btn');
    
    if (form) {
        form.addEventListener('submit', handlePlazaFormSubmit, { once: true });
    }
    
    if (cancelBtn) {
        cancelBtn.addEventListener('click', () => {
            closeModal();
        });
    }
}

function getPlazaFormBody(plaza = null) {
    const isEdit = plaza !== null;
    
    return `
        <form id="plaza-form" class="form">
            <div class="form-row">
                <div class="form-group">
                    <label for="nombre">
                        <i data-lucide="tag"></i>
                        Nombre de la Plaza 
                        <span class="required">*</span>
                    </label>
                    <input 
                        type="text" 
                        id="nombre" 
                        name="nombre" 
                        placeholder="Ej: TC-40H, Asignatura-25H" 
                        value="${plaza?.nombre || ''}" 
                        required
                        maxlength="100"
                    >
                    <small class="form-hint">Identificador único y descriptivo de la plaza</small>
                </div>
            </div>

            <div class="form-row">
                <div class="form-group">
                    <label for="tipo">
                        <i data-lucide="briefcase"></i>
                        Tipo de Contratación 
                        <span class="required">*</span>
                    </label>
                    <select id="tipo" name="tipo" required>
                        <option value="">Seleccione un tipo</option>
                        <option value="Tiempo Completo" ${plaza?.tipo === 'Tiempo Completo' ? 'selected' : ''}>Tiempo Completo</option>
                        <option value="Asignatura" ${plaza?.tipo === 'Asignatura' ? 'selected' : ''}>Asignatura</option>
                        <option value="Medio Tiempo" ${plaza?.tipo === 'Medio Tiempo' ? 'selected' : ''}>Medio Tiempo</option>
                        <option value="Por Horas" ${plaza?.tipo === 'Por Horas' ? 'selected' : ''}>Por Horas</option>
                    </select>
                    <small class="form-hint">Define el régimen de contratación del maestro</small>
                </div>

                <div class="form-group">
                    <label for="horas_semanales">
                        <i data-lucide="clock"></i>
                        Horas Semanales 
                        <span class="required">*</span>
                    </label>
                    <div class="input-with-addon">
                        <input 
                            type="number" 
                            id="horas_semanales" 
                            name="horas_semanales" 
                            min="1" 
                            max="48" 
                            placeholder="40" 
                            value="${plaza?.horas_semanales || ''}" 
                            required
                        >
                        <span class="input-addon">horas</span>
                    </div>
                    <small class="form-hint">Límite máximo de horas semanales (1-48)</small>
                </div>
            </div>

            <div class="form-group">
                <label for="descripcion">Descripción</label>
                <textarea 
                    id="descripcion" 
                    name="descripcion" 
                    rows="3" 
                    placeholder="Descripción adicional del tipo de contrato (opcional)"
                >${plaza?.descripcion || ''}</textarea>
            </div>

            <div class="form-group">
                <label for="activo">Estado de la Plaza</label>
                <select id="activo" name="activo" required>
                    <option value="true" ${plaza?.activo !== false ? 'selected' : ''}>Activa - Disponible para asignar a maestros</option>
                    <option value="false" ${plaza?.activo === false ? 'selected' : ''}>Inactiva - No disponible</option>
                </select>
            </div>

            <div class="modal-footer">
                <button type="button" class="btn btn-outline" id="cancel-btn">Cancelar</button>
                <button type="submit" class="btn btn-primary">${isEdit ? 'Actualizar' : 'Guardar'}</button>
            </div>
        </form>
    `;
}

async function handlePlazaFormSubmit(e) {
    e.preventDefault();
    
    const formData = new FormData(e.target);
    const plazaData = {
        nombre: formData.get('nombre').trim(),
        tipo: formData.get('tipo'),
        horas_semanales: parseInt(formData.get('horas_semanales')),
        descripcion: formData.get('descripcion')?.trim() || null,
        activo: formData.get('activo') === 'true'
    };

    // Validaciones
    if (!plazaData.nombre) {
        showToast.error('El nombre de la plaza es requerido');
        return;
    }

    if (!plazaData.tipo) {
        showToast.error('Debe seleccionar un tipo de contratación');
        return;
    }

    if (!plazaData.horas_semanales || plazaData.horas_semanales < 1 || plazaData.horas_semanales > 48) {
        showToast.error('Las horas semanales deben estar entre 1 y 48');
        return;
    }

    try {
        if (state.editingItem) {
            await api.plazas.update(state.editingItem.id, plazaData);
            showToast.success('Plaza actualizada correctamente');
        } else {
            await api.plazas.add(plazaData);
            showToast.success('Plaza creada correctamente');
        }
        
        // Recargar las plazas desde la API
        const plazas = await api.plazas.getAll();
        updateStateData('plazas', plazas);
        
        closeModal();
        renderCurrentView();
    } catch (error) {
        console.error('Error al guardar plaza:', error);
        showToast.error('Error al guardar plaza: ' + error.message);
    }
}
