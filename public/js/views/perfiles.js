import { state, setEditingItem, loadData, setActiveView } from '../state.js';
import { api } from '../api.js';
import { openModal, closeModal, showConfirmDialog } from '../ui.js';
import { renderCurrentView, loadInitialData } from '../main.js';
import { auth } from '../auth.js';
import { showToast } from '../toast.js';
import { hasPermission, getRoleName, getRoleColor, getRoleDescription } from '../permissions.js';
import { openAssignRoleModal } from './perfiles-roles.js';

// Estado local para filtros
let filtrosState = {
    busqueda: '',
    rol: ''
};

export function renderPerfiles() {
    // Verificar permisos de gestión de perfiles
    const canCreate = hasPermission(state.user.role, 'perfiles', 'create', state.user.permisos_personalizados);
    
    const header = `
        <div class="view-header">
            <div>
                <h2>Gestión de Perfiles</h2>
                <p>Administra los usuarios del sistema y maestros con roles/permisos adicionales.</p>
            </div>
            <div style="display: flex; gap: 0.5rem;">
                ${canCreate ? '<button id="assign-role-btn" class="btn btn-outline"><i data-lucide="user-check"></i>Asignar Rol a Maestro</button>' : ''}
                ${canCreate ? '<button id="add-perfil-btn" class="btn btn-primary"><i data-lucide="user-plus"></i>Crear Usuario</button>' : ''}
            </div>
        </div>
    `;

    // Sistema de filtros
    const filtros = `
        <div class="perfiles-filters-container">
            <div class="filters-row">
                <div class="search-input-wrapper">
                    <input 
                        type="text" 
                        id="perfiles-search" 
                        placeholder="Buscar por nombre o email..."
                        value="${filtrosState.busqueda}"
                        class="search-input"
                    />
                    <i data-lucide="search" class="search-icon"></i>
                </div>
                <select id="perfiles-filter-rol" class="filter-select">
                    <option value="">Todos los roles</option>
                    <option value="administrador" ${filtrosState.rol === 'administrador' ? 'selected' : ''}>Administrador</option>
                    <option value="jefe_academico" ${filtrosState.rol === 'jefe_academico' ? 'selected' : ''}>Jefe Académico</option>
                    <option value="supervisor" ${filtrosState.rol === 'supervisor' ? 'selected' : ''}>Supervisor</option>
                    <option value="maestro" ${filtrosState.rol === 'maestro' ? 'selected' : ''}>Maestro (con permisos extras)</option>
                </select>
                <button id="perfiles-clear-filters" class="btn btn-outline">
                    <i data-lucide="x"></i>Limpiar
                </button>
            </div>
        </div>
    `;

    // Filtrar usuarios (incluye maestros con permisos extras)
    const perfilesFiltrados = filtrarPerfiles();
    
    // Contar total de perfiles (no maestros puros)
    const totalPerfiles = state.usuarios?.filter(u => {
        if (u.role !== 'maestro') return true;
        const tieneRolesAdicionales = u.roles_adicionales && Array.isArray(u.roles_adicionales) && u.roles_adicionales.length > 0;
        const tienePermisosPersonalizados = u.permisos_personalizados && typeof u.permisos_personalizados === 'object' && Object.keys(u.permisos_personalizados).length > 0;
        return tieneRolesAdicionales || tienePermisosPersonalizados;
    }).length || 0;
    const mostrandoPerfiles = perfilesFiltrados.length;
    
    const contador = `
        <div class="perfiles-counter">
            <span>Mostrando <strong>${mostrandoPerfiles}</strong> de <strong>${totalPerfiles}</strong> perfiles</span>
        </div>
    `;

    // Renderizar tarjetas de perfiles
    const perfilesHTML = perfilesFiltrados.length > 0
        ? perfilesFiltrados.map(renderPerfilCard).join('')
        : '<div class="card empty-state" style="grid-column: 1/-1;"><i data-lucide="users-x"></i><p>No se encontraron perfiles con los filtros aplicados</p></div>';

    const mainContent = `
        <div class="perfiles-view">
            ${header}
            ${filtros}
            ${contador}
            <div class="grid-container" style="grid-template-columns: repeat(auto-fill, minmax(280px, 1fr)); gap: 1rem; margin-top: 1.5rem;">
                ${perfilesHTML}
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

function renderPerfilCard(perfil) {
    const canEdit = hasPermission(state.user.role, 'perfiles', 'edit', state.user.permisos_personalizados);
    const canDelete = hasPermission(state.user.role, 'perfiles', 'delete', state.user.permisos_personalizados);
    
    // No permitir editar/eliminar al propio usuario
    const isCurrentUser = perfil.id === state.user.id;
    const showEditBtn = canEdit && !isCurrentUser;
    const showDeleteBtn = canDelete && !isCurrentUser;
    
    const roleName = getRoleName(perfil.role);
    const roleColor = getRoleColor(perfil.role);
    const roleDescription = getRoleDescription(perfil.role);
    
    // Verificar si es maestro con permisos extras
    const esMaestroConExtras = perfil.role === 'maestro';
    const tieneRolesAdicionales = perfil.roles_adicionales && 
        Array.isArray(perfil.roles_adicionales) && 
        perfil.roles_adicionales.length > 0;
    const tienePermisosPersonalizados = perfil.permisos_personalizados && 
        typeof perfil.permisos_personalizados === 'object' && 
        Object.keys(perfil.permisos_personalizados).length > 0;
    
    // Calcular fecha de creación
    const fechaCreacion = perfil.created_at 
        ? new Date(perfil.created_at).toLocaleDateString('es-MX', { 
            year: 'numeric', 
            month: 'short', 
            day: 'numeric' 
          })
        : 'Fecha desconocida';
    
    // HTML para roles adicionales
    let rolesAdicionalesHTML = '';
    if (tieneRolesAdicionales) {
        const rolesHTML = perfil.roles_adicionales.map(rol => {
            const rolColor = getRoleColor(rol);
            const rolNombre = getRoleName(rol);
            return `<span class="tag ${rolColor}" style="font-size: 0.7rem; padding: 0.15rem 0.4rem;">${rolNombre}</span>`;
        }).join('');
        rolesAdicionalesHTML = `
            <div class="info-row" style="gap: 0.5rem; flex-wrap: wrap;">
                <i data-lucide="user-plus" style="width: 0.95rem; height: 0.95rem;"></i>
                <span style="color: var(--muted-foreground); font-size: 0.8rem;">Roles adicionales:</span>
                <div style="display: flex; gap: 0.25rem; flex-wrap: wrap;">${rolesHTML}</div>
            </div>
        `;
    }
    
    // HTML para permisos personalizados
    let permisosPersonalizadosHTML = '';
    if (tienePermisosPersonalizados) {
        const cantidadModulos = Object.keys(perfil.permisos_personalizados).length;
        permisosPersonalizadosHTML = `
            <div class="info-row" style="gap: 0.5rem;">
                <i data-lucide="key" style="width: 0.95rem; height: 0.95rem;"></i>
                <span style="color: var(--muted-foreground); font-size: 0.8rem;">Permisos especiales: <strong style="font-size: 0.8rem;">${cantidadModulos} módulo(s)</strong></span>
            </div>
        `;
    }
    
    // Badge especial para maestros con extras
    const badgeExtra = esMaestroConExtras ? '<span class="tag bg-gold" style="font-size: 0.7rem; padding: 0.15rem 0.4rem;">+ Permisos Extra</span>' : '';
    
    return `
        <div class="card perfil-card" data-perfil-id="${perfil.id}" style="padding: 0.75rem;">
            <div class="card-header ${roleColor}" style="padding: 0.75rem; margin: -0.75rem -0.75rem 0.75rem -0.75rem;">
                <div class="card-header-content" style="gap: 0.5rem;">
                    <div class="card-title-group" style="gap: 0.5rem;">
                        <div class="icon-wrapper bg-white" style="width: 2rem; height: 2rem; display: flex; align-items: center; justify-content: center;">
                            <i data-lucide="${perfil.role === 'administrador' ? 'shield' : perfil.role === 'jefe_academico' ? 'briefcase' : perfil.role === 'supervisor' ? 'eye' : 'user'}" style="width: 1rem; height: 1rem;"></i>
                        </div>
                        <div>
                            <h3 class="card-title" style="font-size: 0.95rem; margin-bottom: 0.15rem;">${perfil.nombre || 'Sin nombre'}</h3>
                            <span class="perfil-email" style="font-size: 0.75rem;">${perfil.email}</span>
                        </div>
                    </div>
                    <div class="card-actions" style="gap: 0.25rem;">
                        ${isCurrentUser ? '<span class="tag tag-small" style="background: var(--primary); color: white; font-size: 0.7rem; padding: 0.15rem 0.4rem;">Tú</span>' : ''}
                        ${showEditBtn ? `<button class="edit-perfil-btn" data-id="${perfil.id}" title="Editar" style="padding: 0.35rem; background: white; border: none; border-radius: 0.375rem; cursor: pointer; display: flex; align-items: center; justify-content: center;"><i data-lucide="edit" style="width: 0.9rem; height: 0.9rem; color: var(--uas-blue);"></i></button>` : ''}
                        ${showDeleteBtn ? `<button class="delete-perfil-btn" data-id="${perfil.id}" title="Eliminar" style="padding: 0.35rem; background: white; border: none; border-radius: 0.375rem; cursor: pointer; display: flex; align-items: center; justify-content: center;"><i data-lucide="trash-2" style="width: 0.9rem; height: 0.9rem; color: var(--destructive);"></i></button>` : ''}
                    </div>
                </div>
            </div>
            <div class="card-content" style="gap: 0.5rem; padding: 0;">
                <div class="info-row" style="gap: 0.5rem; flex-wrap: wrap; align-items: center;">
                    <i data-lucide="shield-check" style="width: 0.95rem; height: 0.95rem;"></i>
                    <span style="color: var(--muted-foreground); font-size: 0.8rem;">Rol:</span>
                    <span class="tag ${roleColor}" style="font-size: 0.75rem; padding: 0.15rem 0.5rem;">${roleName}</span>
                    ${badgeExtra}
                </div>
                ${rolesAdicionalesHTML}
                ${permisosPersonalizadosHTML}
                <div class="info-row" style="gap: 0.5rem;">
                    <i data-lucide="calendar-plus" style="width: 0.95rem; height: 0.95rem;"></i>
                    <span style="color: var(--muted-foreground); font-size: 0.8rem;">Creado: <strong style="font-size: 0.8rem;">${fechaCreacion}</strong></span>
                </div>
                ${perfil.matricula ? `
                <div class="info-row" style="gap: 0.5rem;">
                    <i data-lucide="hash" style="width: 0.95rem; height: 0.95rem;"></i>
                    <span style="color: var(--muted-foreground); font-size: 0.8rem;">Matrícula: <strong style="font-size: 0.8rem;">${perfil.matricula}</strong></span>
                </div>
                ` : ''}
            </div>
        </div>
    `;
}

function filtrarPerfiles() {
    // NUEVO: Incluir usuarios que:
    // 1. NO son maestros puros (admin, jefe_academico, supervisor)
    // 2. SON maestros CON roles adicionales o permisos personalizados
    let perfiles = state.usuarios?.filter(u => {
        // Si no es maestro, incluirlo (admin, jefe_academico, supervisor)
        if (u.role !== 'maestro') {
            return true;
        }
        
        // Si ES maestro, solo incluirlo si tiene roles adicionales o permisos personalizados
        const tieneRolesAdicionales = u.roles_adicionales && 
            Array.isArray(u.roles_adicionales) && 
            u.roles_adicionales.length > 0;
            
        const tienePermisosPersonalizados = u.permisos_personalizados && 
            typeof u.permisos_personalizados === 'object' && 
            Object.keys(u.permisos_personalizados).length > 0;
            
        return tieneRolesAdicionales || tienePermisosPersonalizados;
    }) || [];
    
    // Filtro por búsqueda
    if (filtrosState.busqueda) {
        const busqueda = filtrosState.busqueda.toLowerCase();
        perfiles = perfiles.filter(p => 
            p.nombre?.toLowerCase().includes(busqueda) ||
            p.email?.toLowerCase().includes(busqueda)
        );
    }
    
    // Filtro por rol
    if (filtrosState.rol) {
        perfiles = perfiles.filter(p => p.role === filtrosState.rol);
    }
    
    return perfiles;
}

function setupEventListeners() {
    // Botón asignar rol a maestro
    const assignRoleBtn = document.getElementById('assign-role-btn');
    if (assignRoleBtn) {
        assignRoleBtn.addEventListener('click', () => {
            openAssignRoleModal();
        });
    }

    // Botón agregar perfil
    const addBtn = document.getElementById('add-perfil-btn');
    if (addBtn) {
        addBtn.addEventListener('click', () => {
            setEditingItem(null);
            openPerfilModal();
        });
    }

    // Botones editar
    document.querySelectorAll('.edit-perfil-btn').forEach(btn => {
        btn.addEventListener('click', async () => {
            const perfilId = btn.dataset.id;
            const perfil = state.usuarios.find(p => p.id === perfilId);
            if (perfil) {
                setEditingItem(perfil);
                openPerfilModal(perfil);
            }
        });
    });

    // Botones eliminar
    document.querySelectorAll('.delete-perfil-btn').forEach(btn => {
        btn.addEventListener('click', async () => {
            const perfilId = btn.dataset.id;
            const perfil = state.usuarios.find(p => p.id === perfilId);
            
            if (perfil) {
                const confirmed = await showConfirmDialog(
                    '¿Eliminar Perfil?',
                    `¿Estás seguro de eliminar el perfil de ${perfil.nombre}? Esta acción no se puede deshacer.`
                );
                
                if (confirmed) {
                    try {
                        // Eliminar de tabla usuarios
                        await api.usuarios.delete(perfilId);
                        
                        showToast.success('Perfil eliminado correctamente');
                        
                        // Recargar usuarios desde la API
                        const usuarios = await api.usuarios.getAll();
                        loadData('usuarios', usuarios);
                        
                        // Re-renderizar la vista actual
                        renderCurrentView();
                    } catch (error) {
                        console.error('Error al eliminar perfil:', error);
                        showToast.error('Error al eliminar el perfil: ' + (error.message || 'Error desconocido'));
                    }
                }
            }
        });
    });

    // Filtros
    const searchInput = document.getElementById('perfiles-search');
    if (searchInput) {
        searchInput.addEventListener('input', (e) => {
            filtrosState.busqueda = e.target.value;
            actualizarPerfilesGrid();
        });
    }

    const rolFilter = document.getElementById('perfiles-filter-rol');
    if (rolFilter) {
        rolFilter.addEventListener('change', (e) => {
            filtrosState.rol = e.target.value;
            actualizarPerfilesGrid();
        });
    }

    const clearBtn = document.getElementById('perfiles-clear-filters');
    if (clearBtn) {
        clearBtn.addEventListener('click', () => {
            filtrosState = { busqueda: '', rol: '' };
            actualizarPerfilesGrid();
        });
    }
}

function actualizarPerfilesGrid() {
    const perfilesFiltrados = filtrarPerfiles();
    const totalPerfiles = state.usuarios?.filter(u => u.role !== 'maestro').length || 0;
    const mostrandoPerfiles = perfilesFiltrados.length;
    
    // Actualizar contador
    const contadorEl = document.querySelector('.perfiles-counter span');
    if (contadorEl) {
        contadorEl.innerHTML = `Mostrando <strong>${mostrandoPerfiles}</strong> de <strong>${totalPerfiles}</strong> perfiles`;
    }
    
    // Actualizar grid
    const gridContainer = document.querySelector('.grid-container');
    if (!gridContainer) return;
    
    if (perfilesFiltrados.length === 0) {
        gridContainer.innerHTML = '<div class="card empty-state" style="grid-column: 1/-1;"><i data-lucide="search-x"></i><p>No se encontraron perfiles con los filtros aplicados</p></div>';
        lucide.createIcons();
        return;
    }
    
    const cards = perfilesFiltrados.map(renderPerfilCard).join('');
    gridContainer.innerHTML = cards;
    lucide.createIcons();
    
    // Re-aplicar listeners
    setupEventListeners();
}

function openPerfilModal(perfil = null) {
    const isEditing = perfil !== null;
    const title = isEditing ? 'Editar Perfil' : 'Crear Nuevo Perfil';
    const description = isEditing 
        ? 'Modifica la información del perfil de usuario'
        : 'Crea un nuevo perfil de usuario para el sistema';
    
    // Verificar si existe un admin al crear
    const adminExists = state.usuarios?.some(u => u.role === 'administrador') || false;
    
    const body = `
        <form id="perfiles-form" class="modal-form">
            <div class="form-group">
                <label for="perfil-nombre">Nombre Completo *</label>
                <input type="text" id="perfil-nombre" value="${perfil?.nombre || ''}" required placeholder="Ej: Juan Pérez García">
            </div>
            <div class="form-group">
                <label for="perfil-email">Correo Electrónico *</label>
                <input type="email" id="perfil-email" value="${perfil?.email || ''}" ${isEditing ? 'disabled' : ''} required placeholder="correo@uas.edu.mx">
                ${isEditing ? '<small style="color: var(--muted-foreground); font-size: 0.875rem;">El email no puede ser modificado</small>' : ''}
            </div>
            ${!isEditing ? `
            <div class="form-group">
                <label for="perfil-password">Contraseña *</label>
                <input type="password" id="perfil-password" required placeholder="Mínimo 6 caracteres">
                <small style="color: var(--muted-foreground); font-size: 0.875rem;">
                    <i data-lucide="info" style="width: 14px; height: 14px; display: inline; vertical-align: middle;"></i>
                    La contraseña debe tener al menos 6 caracteres
                </small>
            </div>
            ` : ''}
            <div class="form-group">
                <label for="perfil-rol">Rol *</label>
                <select id="perfil-rol" required ${isEditing && perfil.role === 'administrador' ? 'disabled' : ''}>
                    <option value="">Selecciona un rol...</option>
                    <option value="administrador" ${perfil?.role === 'administrador' ? 'selected' : ''} ${adminExists && !isEditing ? 'disabled' : ''}>
                        Administrador ${adminExists && !isEditing ? '(Ya existe)' : ''}
                    </option>
                    <option value="jefe_academico" ${perfil?.role === 'jefe_academico' ? 'selected' : ''}>Jefe Académico</option>
                    <option value="supervisor" ${perfil?.role === 'supervisor' ? 'selected' : ''}>Supervisor</option>
                </select>
                <small style="color: var(--muted-foreground); font-size: 0.875rem; display: block; margin-top: 0.5rem;">
                    <strong>Administrador:</strong> Control total del sistema<br>
                    <strong>Jefe Académico:</strong> Gestión académica y asignaciones<br>
                    <strong>Supervisor:</strong> Solo lectura de información
                </small>
                ${isEditing && perfil.role === 'administrador' ? '<small style="color: var(--warning); font-size: 0.875rem;">El rol de administrador no puede ser modificado</small>' : ''}
            </div>
            <div class="form-actions">
                <button type="button" class="btn btn-outline" id="cancel-perfil-btn">Cancelar</button>
                <button type="submit" class="btn btn-primary">
                    <i data-lucide="${isEditing ? 'save' : 'user-plus'}"></i>
                    ${isEditing ? 'Guardar Cambios' : 'Crear Perfil'}
                </button>
            </div>
        </form>
    `;

    openModal({ title, description, body });
    
    // Setup form handler
    const form = document.getElementById('perfiles-form');
    if (form) {
        form.addEventListener('submit', handlePerfilesFormSubmit, { once: true });
    }
    
    // Setup cancel button handler
    const cancelBtn = document.getElementById('cancel-perfil-btn');
    if (cancelBtn) {
        cancelBtn.addEventListener('click', closeModal);
    }
}

async function handlePerfilesFormSubmit(e) {
    e.preventDefault();
    
    const nombre = document.getElementById('perfil-nombre').value.trim();
    const email = document.getElementById('perfil-email').value.trim();
    const rol = document.getElementById('perfil-rol').value;
    
    if (!nombre || !email || !rol) {
        showToast.error('Por favor completa todos los campos obligatorios');
        return;
    }

    try {
        if (state.editingItem) {
            // Editar perfil existente
            const updateData = {
                nombre,
                role: rol
            };
            
            await api.usuarios.update(state.editingItem.id, updateData);
            showToast.success('Perfil actualizado correctamente');
        } else {
            // Crear nuevo perfil
            const password = document.getElementById('perfil-password').value;
            
            if (password.length < 6) {
                showToast.error('La contraseña debe tener al menos 6 caracteres');
                return;
            }
            
            // Crear usuario usando el nuevo API PHP
            try {
                const userData = await auth.signUp({
                    email,
                    password,
                    nombre,
                    role: rol,
                    especialidad: 'Administración',
                    dias_disponibles: [],
                    horas_disponibilidad: []
                });
                
                console.log('✅ Usuario creado:', userData);
                showToast.success('Perfil creado correctamente');
                
            } catch (signupError) {
                console.error('Error al crear usuario:', signupError);
                
                // Mensajes de error más descriptivos
                if (signupError.message.includes('User already registered') || signupError.message.includes('ya existe')) {
                    showToast.error('Este email ya está registrado');
                } else if (signupError.message.includes('email')) {
                    showToast.error('Error con el email. Verifica el formato.');
                } else {
                    showToast.error('Error al crear usuario: ' + signupError.message);
                }
                return;
            }
        }
        
        closeModal();
        setEditingItem(null);
        
        // Recargar usuarios desde la API
        const usuarios = await api.usuarios.getAll();
        loadData('usuarios', usuarios);
        
        // Re-renderizar la vista actual
        renderCurrentView();
    } catch (error) {
        console.error('Error al guardar perfil:', error);
        showToast.error('Error al guardar el perfil');
    }
}
