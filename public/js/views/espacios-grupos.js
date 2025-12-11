import { state, setEditingItem, loadData } from '../state.js';
import { api } from '../api.js';
import { openModal, closeModal, showConfirmDialog } from '../ui.js';
import { renderCurrentView } from '../main.js';
import { showToast } from '../toast.js';

// Estado del tab activo
let activeTab = 'aulas';

export function renderEspaciosGrupos() {
    return `
        <div class="view-header">
            <div>
                <h2>Espacios y Grupos</h2>
                <p>Administra aulas, edificios y grupos académicos.</p>
            </div>
        </div>
        
        <div class="tabs-container">
            <div class="tabs-header">
                <button class="tab-button ${activeTab === 'aulas' ? 'active' : ''}" data-tab="aulas">
                    <i data-lucide="door-open"></i>
                    <span>Aulas</span>
                </button>
                <button class="tab-button ${activeTab === 'edificios' ? 'active' : ''}" data-tab="edificios">
                    <i data-lucide="building"></i>
                    <span>Edificios</span>
                </button>
                <button class="tab-button ${activeTab === 'grupos' ? 'active' : ''}" data-tab="grupos">
                    <i data-lucide="users-round"></i>
                    <span>Grupos</span>
                </button>
            </div>
            
            <div class="tabs-content">
                ${renderTabContent()}
            </div>
        </div>
    `;
}

function renderTabContent() {
    switch (activeTab) {
        case 'aulas':
            return renderAulasTab();
        case 'edificios':
            return renderEdificiosTab();
        case 'grupos':
            return renderGruposTab();
        default:
            return renderAulasTab();
    }
}

// ==========================================
// TAB: AULAS
// ==========================================
function renderAulasTab() {
    const header = `
        <div class="tab-header">
            <button id="add-aula-btn" class="btn btn-primary">
                <i data-lucide="plus"></i>Agregar Aula
            </button>
        </div>
    `;

    if (state.aulas.length === 0) {
        return header + `<div class="card empty-state"><i data-lucide="door-open"></i><p>No hay aulas registradas</p></div>`;
    }

    const rows = state.aulas.map(a => {
        const edificio = state.edificios.find(e => e.id === a.edificio_id);
        const edificioNombre = edificio ? edificio.nombre : (a.edificio || 'Sin edificio');
        
        return `
            <tr>
                <td>${a.nombre}</td>
                <td>${edificioNombre}</td>
                <td>${a.capacidad}</td>
                <td>
                    <span class="badge badge-secondary">
                        ${a.tipo}
                    </span>
                </td>
                <td class="table-actions">
                    <button class="btn-icon edit-aula-btn" data-id="${a.id}" title="Editar">
                        <i data-lucide="edit"></i>
                    </button>
                    <button class="btn-icon delete-aula-btn delete" data-id="${a.id}" title="Eliminar">
                        <i data-lucide="trash-2"></i>
                    </button>
                </td>
            </tr>
        `;
    }).join('');

    return header + `
        <div class="table-container">
            <table class="table">
                <thead>
                    <tr>
                        <th>Nombre</th>
                        <th>Edificio</th>
                        <th>Capacidad</th>
                        <th>Tipo</th>
                        <th>Acciones</th>
                    </tr>
                </thead>
                <tbody>${rows}</tbody>
            </table>
        </div>
    `;
}

function getAulaFormBody(aula = {}) {
    const tipos = ['Salón', 'Laboratorio', 'Auditorio', 'Taller', 'Sala de Cómputo'];
    const maxAlumnosPorAula = state.configuracion?.validaciones?.max_alumnos_por_aula || 40;
    
    // Obtener edificios activos
    const edificiosActivos = state.edificios.filter(e => e.activo);
    const edificiosOptions = edificiosActivos.map(e => 
        `<option value="${e.id}" ${aula.edificio_id == e.id ? 'selected' : ''}>${e.nombre}</option>`
    ).join('');
    
    return `
        <form id="aula-form">
            <div class="form-group">
                <label for="aula-nombre">Nombre del Aula</label>
                <input type="text" id="aula-nombre" value="${aula.nombre || ''}" placeholder="Ej: Aula 101, Lab Cómputo A" required>
            </div>
            <div class="form-group">
                <label for="aula-edificio-id">Edificio</label>
                <select id="aula-edificio-id" required>
                    <option value="">Seleccionar edificio...</option>
                    ${edificiosOptions}
                </select>
                ${edificiosActivos.length === 0 ? '<small style="color: var(--destructive); display: block; margin-top: 0.25rem;">⚠️ No hay edificios disponibles. Créalos en la pestaña Edificios.</small>' : ''}
            </div>
            <div class="form-group">
                <label for="aula-capacidad">Capacidad</label>
                <input type="number" id="aula-capacidad" value="${aula.capacidad || 30}" placeholder="Ej: 30, 45, 60" required min="1" max="${maxAlumnosPorAula}">
                <small style="color: var(--muted-foreground); display: block; margin-top: 0.25rem;">
                    Límite máximo configurado: ${maxAlumnosPorAula} alumnos
                </small>
            </div>
            <div class="form-group">
                <label for="aula-tipo">Tipo de Aula</label>
                <select id="aula-tipo" required>
                    ${tipos.map(t => `<option value="${t}" ${aula.tipo === t ? 'selected' : ''}>${t}</option>`).join('')}
                </select>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-outline" id="cancel-btn">Cancelar</button>
                <button type="submit" class="btn btn-primary">${aula.id ? 'Actualizar' : 'Guardar'}</button>
            </div>
        </form>
    `;
}

export async function handleAddAula() {
    openModal({ title: 'Nueva Aula', description: 'Crea un nuevo espacio.', body: getAulaFormBody() });
}

export async function handleEditAula(id) {
    const aula = state.aulas.find(a => a.id == id);
    setEditingItem(aula);
    openModal({ title: 'Editar Aula', description: 'Modifica la información del aula.', body: getAulaFormBody(aula) });
}

export async function handleDeleteAula(id) {
    const aula = state.aulas.find(a => a.id == id);
    const confirmed = await showConfirmDialog(`¿Estás seguro de eliminar el aula "${aula?.nombre || 'esta aula'}"?`);
    
    if (confirmed) {
        try {
            await api.aulas.delete(id);
            showToast.success('Aula eliminada correctamente');
            loadData('aulas', await api.aulas.getAll());
            renderCurrentView();
        } catch (error) {
            console.error('Error al eliminar aula:', error);
            
            if (error.message.includes('foreign key constraint') || error.message.includes('Integrity constraint violation')) {
                showToast.error('No se puede eliminar esta aula porque tiene asignaciones. Primero elimina las asignaciones en Carga Académica.');
            } else {
                showToast.error(error.message || 'Error al eliminar el aula');
            }
        }
    }
}

let isSubmittingAula = false;

export async function handleAulaFormSubmit(e) {
    e.preventDefault();
    
    if (isSubmittingAula) return;
    isSubmittingAula = true;
    
    const formData = {
        nombre: document.getElementById('aula-nombre').value,
        edificio_id: parseInt(document.getElementById('aula-edificio-id').value),
        capacidad: parseInt(document.getElementById('aula-capacidad').value),
        tipo: document.getElementById('aula-tipo').value,
    };

    const maxAlumnosPorAula = state.configuracion?.validaciones?.max_alumnos_por_aula || 40;
    
    if (formData.capacidad > maxAlumnosPorAula) {
        showToast.error(
            `La capacidad del aula (${formData.capacidad}) excede el límite máximo configurado de ${maxAlumnosPorAula} alumnos por aula.\n\n` +
            `Puedes cambiar este límite en la sección de Configuración.`
        );
        isSubmittingAula = false;
        return;
    }

    try {
        if (state.editingItem) {
            await api.aulas.update(state.editingItem.id, formData);
            showToast.success('Aula actualizada correctamente');
        } else {
            await api.aulas.add(formData);
            showToast.success('Aula agregada correctamente');
        }

        setEditingItem(null);
        closeModal();
        loadData('aulas', await api.aulas.getAll());
        renderCurrentView();
    } catch (error) {
        showToast.error('Error al guardar el aula: ' + error.message);
    } finally {
        isSubmittingAula = false;
    }
}

// ==========================================
// TAB: EDIFICIOS
// ==========================================
function renderEdificiosTab() {
    const header = `
        <div class="tab-header">
            <button id="add-edificio-btn" class="btn btn-primary">
                <i data-lucide="plus"></i>Agregar Edificio
            </button>
        </div>
    `;

    if (state.edificios.length === 0) {
        return header + `<div class="card empty-state"><i data-lucide="building"></i><p>No hay edificios registrados</p></div>`;
    }

    const rows = state.edificios.map(e => `
        <tr>
            <td>${e.nombre}</td>
            <td>${e.numero_pisos || 1}</td>
            <td>
                <span class="badge ${e.activo ? 'badge-success' : 'badge-inactive'}">
                    ${e.activo ? 'Activo' : 'Inactivo'}
                </span>
            </td>
            <td class="table-actions">
                <button class="btn-icon edit-edificio-btn" data-id="${e.id}" title="Editar">
                    <i data-lucide="edit"></i>
                </button>
                <button class="btn-icon delete-edificio-btn delete" data-id="${e.id}" title="Eliminar">
                    <i data-lucide="trash-2"></i>
                </button>
            </td>
        </tr>
    `).join('');

    return header + `
        <div class="table-container">
            <table class="table">
                <thead>
                    <tr>
                        <th>Nombre</th>
                        <th>Pisos</th>
                        <th>Estado</th>
                        <th>Acciones</th>
                    </tr>
                </thead>
                <tbody>${rows}</tbody>
            </table>
        </div>
    `;
}

function getEdificioFormBody(edificio = {}) {
    return `
        <form id="edificio-form">
            <div class="form-group">
                <label for="edificio-nombre">Nombre del Edificio</label>
                <input type="text" id="edificio-nombre" value="${edificio.nombre || ''}" placeholder="Ej: ED1, CECYT, Edificio A" required>
            </div>
            <div class="form-group">
                <label for="edificio-pisos">Número de Pisos</label>
                <input type="number" id="edificio-pisos" value="${edificio.numero_pisos || 1}" min="1" max="20" required>
            </div>
            <div class="form-group">
                <label for="edificio-activo" style="display: flex; align-items: center; gap: 0.5rem; cursor: pointer;">
                    <input type="checkbox" id="edificio-activo" ${edificio.activo == 1 || edificio.activo === true ? 'checked' : ''} style="width: auto; cursor: pointer;">
                    <span>Activo</span>
                </label>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-outline" id="cancel-btn">Cancelar</button>
                <button type="submit" class="btn btn-primary">${edificio.id ? 'Actualizar' : 'Guardar'}</button>
            </div>
        </form>
    `;
}

export async function handleAddEdificio() {
    openModal({ title: 'Nuevo Edificio', description: 'Registra un nuevo edificio del campus.', body: getEdificioFormBody() });
}

export async function handleEditEdificio(id) {
    const edificio = state.edificios.find(e => e.id == id);
    setEditingItem(edificio);
    openModal({ title: 'Editar Edificio', description: 'Modifica la información del edificio.', body: getEdificioFormBody(edificio) });
}

export async function handleDeleteEdificio(id) {
    const edificio = state.edificios.find(e => e.id == id);
    const confirmed = await showConfirmDialog(`¿Estás seguro de eliminar el edificio "${edificio?.nombre || 'este edificio'}"?`);
    
    if (confirmed) {
        await api.edificios.delete(id);
        showToast.success('Edificio eliminado correctamente');
        loadData('edificios', await api.edificios.getAll());
        renderCurrentView();
    }
}

let isSubmittingEdificio = false;

export async function handleEdificioFormSubmit(e) {
    e.preventDefault();
    
    if (isSubmittingEdificio) return;
    isSubmittingEdificio = true;
    
    const formData = {
        nombre: document.getElementById('edificio-nombre').value,
        numero_pisos: parseInt(document.getElementById('edificio-pisos').value),
        activo: document.getElementById('edificio-activo').checked
    };

    try {
        if (state.editingItem) {
            await api.edificios.update(state.editingItem.id, formData);
            showToast.success('Edificio actualizado correctamente');
        } else {
            await api.edificios.add(formData);
            showToast.success('Edificio agregado correctamente');
        }

        setEditingItem(null);
        closeModal();
        loadData('edificios', await api.edificios.getAll());
        renderCurrentView();
    } catch (error) {
        showToast.error('Error al guardar el edificio: ' + error.message);
    } finally {
        isSubmittingEdificio = false;
    }
}

// ==========================================
// TAB: GRUPOS
// ==========================================
function renderGruposTab() {
    const header = `
        <div class="tab-header">
            <button id="add-grupo-btn" class="btn btn-primary">
                <i data-lucide="plus"></i>Agregar Grupo
            </button>
        </div>
    `;

    if (state.grupos.length === 0) {
        return header + `<div class="card empty-state"><i data-lucide="users-round"></i><p>No hay grupos registrados</p></div>`;
    }

    const rows = state.grupos.map(g => {
        const turnoBadgeClass = {
            'Matutino': 'badge-info',
            'Vespertino': 'badge-warning',
            'Nocturno': 'badge-purple',
            'Mixto': 'badge-secondary'
        }[g.turno] || 'badge-secondary';
        
        return `
            <tr>
                <td>${g.nombre}</td>
                <td>
                    <span class="badge ${turnoBadgeClass}">
                        ${g.turno}
                    </span>
                </td>
                <td>
                    <span class="badge ${g.activo ? 'badge-success' : 'badge-inactive'}">
                        ${g.activo ? 'Activo' : 'Inactivo'}
                    </span>
                </td>
                <td class="table-actions">
                    <button class="btn-icon edit-grupo-btn" data-id="${g.id}" title="Editar">
                        <i data-lucide="edit"></i>
                    </button>
                    <button class="btn-icon delete-grupo-btn delete" data-id="${g.id}" title="Eliminar">
                        <i data-lucide="trash-2"></i>
                    </button>
                </td>
            </tr>
        `;
    }).join('');

    return header + `
        <div class="table-container">
            <table class="table">
                <thead>
                    <tr>
                        <th>Nombre</th>
                        <th>Turno</th>
                        <th>Estado</th>
                        <th>Acciones</th>
                    </tr>
                </thead>
                <tbody>${rows}</tbody>
            </table>
        </div>
    `;
}

function getGrupoFormBody(grupo = {}) {
    const turnos = ['Matutino', 'Vespertino', 'Nocturno', 'Mixto'];
    
    return `
        <form id="grupo-form">
            <div class="form-group">
                <label for="grupo-nombre">Nombre/Código del Grupo</label>
                <input type="text" id="grupo-nombre" value="${grupo.nombre || ''}" placeholder="Ej: A, B, 101, 102" required>
            </div>
            <div class="form-group">
                <label for="grupo-turno">Turno</label>
                <select id="grupo-turno" required>
                    ${turnos.map(t => `<option value="${t}" ${grupo.turno === t ? 'selected' : ''}>${t}</option>`).join('')}
                </select>
            </div>
            <div class="form-group">
                <label for="grupo-activo" style="display: flex; align-items: center; gap: 0.5rem; cursor: pointer;">
                    <input type="checkbox" id="grupo-activo" ${grupo.activo == 1 || grupo.activo === true ? 'checked' : ''} style="width: auto; cursor: pointer;">
                    <span>Activo</span>
                </label>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-outline" id="cancel-btn">Cancelar</button>
                <button type="submit" class="btn btn-primary">${grupo.id ? 'Actualizar' : 'Guardar'}</button>
            </div>
        </form>
    `;
}

export async function handleAddGrupo() {
    openModal({ title: 'Nuevo Grupo', description: 'Registra un nuevo grupo académico.', body: getGrupoFormBody() });
}

export async function handleEditGrupo(id) {
    const grupo = state.grupos.find(g => g.id == id);
    setEditingItem(grupo);
    openModal({ title: 'Editar Grupo', description: 'Modifica la información del grupo.', body: getGrupoFormBody(grupo) });
}

export async function handleDeleteGrupo(id) {
    const grupo = state.grupos.find(g => g.id == id);
    const confirmed = await showConfirmDialog(`¿Estás seguro de eliminar el grupo "${grupo?.nombre || 'este grupo'}"?`);
    
    if (confirmed) {
        try {
            await api.grupos.delete(id);
            showToast.success('Grupo eliminado correctamente');
            loadData('grupos', await api.grupos.getAll());
            renderCurrentView();
        } catch (error) {
            console.error('Error al eliminar grupo:', error);
            
            // Verificar si es un error de integridad referencial
            if (error.message.includes('foreign key constraint') || error.message.includes('Integrity constraint violation')) {
                showToast.error('No se puede eliminar este grupo porque tiene asignaciones de maestros/materias. Primero elimina las asignaciones en Carga Académica.');
            } else {
                showToast.error(error.message || 'Error al eliminar el grupo');
            }
        }
    }
}

let isSubmittingGrupo = false;

export async function handleGrupoFormSubmit(e) {
    e.preventDefault();
    
    if (isSubmittingGrupo) return;
    isSubmittingGrupo = true;
    
    const formData = {
        nombre: document.getElementById('grupo-nombre').value,
        turno: document.getElementById('grupo-turno').value,
        activo: document.getElementById('grupo-activo').checked
    };

    try {
        if (state.editingItem) {
            await api.grupos.update(state.editingItem.id, formData);
            showToast.success('Grupo actualizado correctamente');
        } else {
            await api.grupos.add(formData);
            showToast.success('Grupo agregado correctamente');
        }

        setEditingItem(null);
        closeModal();
        loadData('grupos', await api.grupos.getAll());
        renderCurrentView();
    } catch (error) {
        showToast.error('Error al guardar el grupo: ' + error.message);
    } finally {
        isSubmittingGrupo = false;
    }
}

// ==========================================
// MANEJADOR DE TABS
// ==========================================
export function handleTabClick(tabName) {
    activeTab = tabName;
    renderCurrentView();
}
