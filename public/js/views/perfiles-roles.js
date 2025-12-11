/**
 * Extensión de Perfiles - Asignación de Roles
 * Funciones para asignar roles adicionales a maestros existentes
 */

import { state, loadData } from '../state.js';
import { api } from '../api.js';
import { openModal, closeModal } from '../ui.js';
import { showToast } from '../toast.js';
import { getRoleName } from '../permissions.js';
import { renderCurrentView } from '../main.js';

export function openAssignRoleModal() {
    const title = 'Asignar Rol a Maestro';
    const description = 'Selecciona un maestro existente y asígnale un rol adicional';
    
    const maestrosConUsuario = state.maestros?.filter(m => 
        state.usuarios?.some(u => u.email === m.email)
    ) || [];
    
    const maestrosOptions = maestrosConUsuario.map(m => {
        const usuario = state.usuarios.find(u => u.email === m.email);
        return `<option value="${m.email}" data-user-id="${usuario.id}">${m.nombre} - ${m.email} (${getRoleName(usuario.role)})</option>`;
    }).join('');
    
    const body = `
        <form id="assign-role-form" class="modal-form">
            <div class="form-group">
                <label for="maestro-select">Seleccionar Maestro *</label>
                <select id="maestro-select" required>
                    <option value="">Selecciona un maestro...</option>
                    ${maestrosOptions}
                </select>
            </div>
            
            <div class="form-group">
                <label for="nuevo-rol">Rol Adicional a Asignar *</label>
                <select id="nuevo-rol" required>
                    <option value="">Selecciona un rol...</option>
                    <option value="jefe_academico">Jefe Académico</option>
                    <option value="supervisor">Supervisor</option>
                    <option value="administrador">Administrador</option>
                    <option value="personalizado">⚙️ Permisos Personalizados</option>
                </select>
                <small style="color: var(--muted-foreground); font-size: 0.875rem; margin-top: 0.5rem; display: block;">
                    El maestro conservará su rol actual y se le agregará este rol adicional
                </small>
            </div>
            
            <div id="permisos-personalizados-container" style="display: none;">
                <div class="form-group">
                    <label style="display: flex; align-items: center; justify-content: space-between; margin-bottom: 0.75rem;">
                        <span style="font-weight: 600; font-size: 0.9375rem;">Permisos Personalizados</span>
                        <button type="button" id="select-all-permisos-btn" class="btn btn-outline" style="padding: 0.375rem 0.75rem; font-size: 0.8125rem;">
                            <i data-lucide="check-square" style="width: 14px; height: 14px;"></i>
                            Seleccionar Todo
                        </button>
                    </label>
                    <div style="background: var(--card); padding: 0.875rem; border-radius: 0.5rem; max-height: 450px; overflow-y: auto; border: 1px solid var(--border-color);">
                        ${renderPermisosCheckboxes()}
                    </div>
                    <small style="color: var(--muted-foreground); font-size: 0.8125rem; margin-top: 0.5rem; display: block;">
                        💡 Tip: Haz clic en el nombre del módulo para seleccionar todas sus acciones
                    </small>
                </div>
            </div>
            
            <div class="form-actions">
                <button type="button" class="btn btn-outline" id="cancel-assign-role-btn">Cancelar</button>
                <button type="submit" class="btn btn-primary">
                    <i data-lucide="user-check"></i>
                    Asignar Rol
                </button>
            </div>
        </form>
    `;
    
    openModal({ title, description, body });
    
    const form = document.getElementById('assign-role-form');
    const nuevoRolSelect = document.getElementById('nuevo-rol');
    const permisosContainer = document.getElementById('permisos-personalizados-container');
    
    // Mostrar/ocultar permisos personalizados
    nuevoRolSelect.addEventListener('change', () => {
        const isPersonalizado = nuevoRolSelect.value === 'personalizado';
        permisosContainer.style.display = isPersonalizado ? 'block' : 'none';
        if (isPersonalizado) {
            lucide.createIcons();
            setupPermisosListeners();
        }
    });
    
    form.addEventListener('submit', handleAssignRoleSubmit, { once: true });
    document.getElementById('cancel-assign-role-btn').addEventListener('click', closeModal);
    
    lucide.createIcons();
}

// Configurar listeners para checkboxes de permisos
function setupPermisosListeners() {
    // Botón seleccionar todo
    const selectAllBtn = document.getElementById('select-all-permisos-btn');
    if (selectAllBtn) {
        selectAllBtn.addEventListener('click', () => {
            const allCheckboxes = document.querySelectorAll('.permiso-checkbox, .permiso-module-checkbox');
            const anyUnchecked = Array.from(allCheckboxes).some(cb => !cb.checked);
            
            allCheckboxes.forEach(cb => cb.checked = anyUnchecked);
            
            // Actualizar icono y texto del botón
            const icon = selectAllBtn.querySelector('i');
            const text = anyUnchecked ? 'Deseleccionar Todo' : 'Seleccionar Todo';
            const iconName = anyUnchecked ? 'x-square' : 'check-square';
            
            selectAllBtn.innerHTML = `<i data-lucide="${iconName}" style="width: 14px; height: 14px;"></i>${text}`;
            lucide.createIcons();
        });
    }
    
    // Checkbox de módulo (seleccionar todas las acciones del módulo)
    document.querySelectorAll('.permiso-module-checkbox').forEach(moduleCheckbox => {
        moduleCheckbox.addEventListener('change', (e) => {
            const module = e.target.dataset.module;
            const actionCheckboxes = document.querySelectorAll(`.permiso-checkbox[data-module="${module}"]`);
            actionCheckboxes.forEach(cb => cb.checked = e.target.checked);
        });
    });
    
    // Checkboxes de acciones (actualizar checkbox de módulo si todas están marcadas)
    document.querySelectorAll('.permiso-checkbox').forEach(actionCheckbox => {
        actionCheckbox.addEventListener('change', (e) => {
            const module = e.target.dataset.module;
            const moduleCheckbox = document.querySelector(`.permiso-module-checkbox[data-module="${module}"]`);
            const actionCheckboxes = document.querySelectorAll(`.permiso-checkbox[data-module="${module}"]`);
            const allChecked = Array.from(actionCheckboxes).every(cb => cb.checked);
            const someChecked = Array.from(actionCheckboxes).some(cb => cb.checked);
            
            if (moduleCheckbox) {
                moduleCheckbox.checked = allChecked;
                moduleCheckbox.indeterminate = !allChecked && someChecked;
            }
        });
    });
}

function renderPermisosCheckboxes() {
    const modulos = [
        { id: 'dashboard', nombre: 'Dashboard', icon: 'layout-dashboard', acciones: ['view'] },
        { id: 'maestros', nombre: 'Maestros', icon: 'users', acciones: ['view', 'create', 'edit', 'delete'] },
        { id: 'asignaturas', nombre: 'Asignaturas', icon: 'book-open', acciones: ['view', 'create', 'edit', 'delete'] },
        { id: 'carga', nombre: 'Carga Académica', icon: 'calendar', acciones: ['view', 'create', 'edit', 'delete'] },
        { id: 'espacios-grupos', nombre: 'Espacios y Grupos', icon: 'building', acciones: ['view', 'create', 'edit', 'delete'] },
        { id: 'reportes', nombre: 'Reportes', icon: 'file-bar-chart', acciones: ['view', 'generate'] },
        { id: 'periodos', nombre: 'Períodos', icon: 'calendar-range', acciones: ['view', 'create', 'edit', 'activate'] },
        { id: 'perfiles', nombre: 'Perfiles', icon: 'user-cog', acciones: ['view', 'create', 'edit'] },
        { id: 'configuraciones', nombre: 'Configuración', icon: 'settings', acciones: ['view', 'edit'] }
    ];
    
    const accionLabels = {
        view: 'Ver',
        create: 'Crear',
        edit: 'Editar',
        delete: 'Eliminar',
        generate: 'Generar',
        activate: 'Activar'
    };
    
    const accionIcons = {
        view: 'eye',
        create: 'plus-circle',
        edit: 'edit-3',
        delete: 'trash-2',
        generate: 'download',
        activate: 'check-circle'
    };
    
    return `
        <div class="permisos-grid">
            ${modulos.map(modulo => `
                <div class="permiso-module-card">
                    <div class="permiso-module-header">
                        <label class="permiso-module-label" for="permiso-${modulo.id}-all">
                            <input 
                                type="checkbox" 
                                id="permiso-${modulo.id}-all" 
                                class="permiso-module-checkbox" 
                                data-module="${modulo.id}"
                            >
                            <i data-lucide="${modulo.icon}"></i>
                            <span class="permiso-module-name">${modulo.nombre}</span>
                        </label>
                    </div>
                    <div class="permiso-actions-container">
                        ${modulo.acciones.map(accion => `
                            <label class="permiso-action-label">
                                <input 
                                    type="checkbox" 
                                    class="permiso-checkbox" 
                                    data-module="${modulo.id}" 
                                    data-action="${accion}" 
                                    name="permiso-${modulo.id}-${accion}"
                                >
                                <i data-lucide="${accionIcons[accion]}"></i>
                                <span>${accionLabels[accion]}</span>
                            </label>
                        `).join('')}
                    </div>
                </div>
            `).join('')}
        </div>
    `;
}

async function handleAssignRoleSubmit(e) {
    e.preventDefault();
    
    const maestroSelect = document.getElementById('maestro-select');
    const nuevoRol = document.getElementById('nuevo-rol').value;
    const userId = maestroSelect.options[maestroSelect.selectedIndex].dataset.userId;
    const maestroEmail = maestroSelect.value;
    
    if (!maestroEmail || !nuevoRol) {
        showToast.error('Completa todos los campos');
        return;
    }
    
    try {
        const usuario = state.usuarios.find(u => u.id === userId);
        let rolesAdicionales = [];
        let permisosPersonalizados = null;
        
        if (usuario.roles_adicionales) {
            try {
                rolesAdicionales = typeof usuario.roles_adicionales === 'string' 
                    ? JSON.parse(usuario.roles_adicionales)
                    : usuario.roles_adicionales;
            } catch (e) {
                rolesAdicionales = [];
            }
        }
        
        if (nuevoRol === 'personalizado') {
            permisosPersonalizados = {};
            const checkboxes = document.querySelectorAll('.permiso-checkbox:checked');
            checkboxes.forEach(cb => {
                const modulo = cb.dataset.module;
                const accion = cb.dataset.action;
                if (!permisosPersonalizados[modulo]) {
                    permisosPersonalizados[modulo] = [];
                }
                permisosPersonalizados[modulo].push(accion);
            });
            
            if (Object.keys(permisosPersonalizados).length === 0) {
                showToast.error('Selecciona al menos un permiso');
                return;
            }
        } else {
            if (usuario.role === nuevoRol || rolesAdicionales.includes(nuevoRol)) {
                showToast.warning('El usuario ya tiene ese rol');
                return;
            }
            rolesAdicionales.push(nuevoRol);
        }
        
        const updateData = {
            roles_adicionales: JSON.stringify(rolesAdicionales)
        };
        
        if (permisosPersonalizados) {
            updateData.permisos_personalizados = JSON.stringify(permisosPersonalizados);
        }
        
        await api.usuarios.update(userId, updateData);
        
        showToast.success(`Rol asignado correctamente a ${usuario.nombre}`);
        closeModal();
        
        const usuarios = await api.usuarios.getAll();
        loadData('usuarios', usuarios);
        renderCurrentView();
    } catch (error) {
        console.error('Error al asignar rol:', error);
        showToast.error('Error al asignar el rol');
    }
}
