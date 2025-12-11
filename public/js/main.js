/**
 * Punto de entrada principal del frontend
 */
import { state, setActiveView, loadData, setHorariosViewMode, setReticulaView } from './state.js';
import { checkSession, setupAuthEventListeners, setupLogoutListener, auth } from './auth.js';
import { renderAppLayout, renderLogin, renderSidebar, closeModal, loadAppVersion, initUserDropdown } from './ui.js';
import { showToast } from './toast.js';
import { api } from './api.js';
import { API_CONFIG } from './config.js';
import { renderDashboard } from './views/dashboard.js';
import { renderPerfiles } from './views/perfiles.js';
import { renderPeriodosAcademicos } from './views/periodos-academicos.js';
import { renderCargaAcademica } from './views/carga-academica.js';
import { renderMaestros, handleAddMaestro, handleEditMaestro, handleDeleteMaestro, handleMaestroFormSubmit, setupMaestrosListeners } from './views/maestros.js';
import { renderEspaciosGrupos, handleAddAula, handleEditAula, handleDeleteAula, handleAulaFormSubmit, handleAddEdificio, handleEditEdificio, handleDeleteEdificio, handleEdificioFormSubmit, handleAddGrupo, handleEditGrupo, handleDeleteGrupo, handleGrupoFormSubmit, handleTabClick } from './views/espacios-grupos.js';
import { renderPlazas, setupPlazasListeners } from './views/plazas.js';
import { renderReticula, setupReticulaEventListeners } from './views/reticula.js';
import { renderHorarios, renderHorariosContent, initAccordionListeners, handleAddHorario, handleEditHorario, handleDeleteHorario, handleHorarioFormSubmit } from './views/horarios.js';
import { renderReportes, handleReportesClick, handleReportesChange } from './views/reportes.js';
import { renderConfiguraciones, handleGuardarConfiguracion, handleResetConfiguracion, applyTheme, setupThemeToggle, setupHeaderThemeToggle, setupSettingsDropdowns, initConfiguracionesListeners } from './views/configuraciones.js';
import { renderMiPerfil, handleEditPerfil, handlePerfilFormSubmit } from './views/mi-perfil.js';
import { renderMiCarga } from './views/mi-carga.js';
import { initializeCustomSelects } from './components/custom-select.js';

const appRoot = document.getElementById('app-root');

const viewRenderers = {
    dashboard: renderDashboard,
    perfiles: renderPerfiles,
    'periodos-academicos': renderPeriodosAcademicos,
    'carga-academica': renderCargaAcademica,
    maestros: renderMaestros,
    'espacios-grupos': renderEspaciosGrupos,
    plazas: renderPlazas,
    reticula: renderReticula,
    horarios: renderHorarios,
    reportes: renderReportes,
    configuraciones: renderConfiguraciones,
    'mi-perfil': renderMiPerfil,
    'mi-carga': renderMiCarga,
};

export function renderCurrentView() {
    const mainContent = document.getElementById('main-content');
    if (!mainContent) return;
    
    const renderer = viewRenderers[state.activeView];
    if (renderer) {
        mainContent.innerHTML = renderer();
        lucide.createIcons();
        
        // Inicializar custom selects en la vista
        initializeCustomSelects('select:not([data-native])');
        
        // Configurar dropdowns si estamos en la vista de configuraciones
        if (state.activeView === 'configuraciones') {
            setupSettingsDropdowns();
            initConfiguracionesListeners(); // Inicializar listeners del logo
        }
        
        // Inicializar event listeners de acordeones si estamos en vista de horarios en modo lista
        if (state.activeView === 'horarios' && state.horariosViewMode === 'lista') {
            initAccordionListeners();
        }
        
        // Inicializar event listeners de plazas
        if (state.activeView === 'plazas') {
            setupPlazasListeners();
        }
        
        // Inicializar event listeners de maestros (filtros y expansión)
        if (state.activeView === 'maestros') {
            setupMaestrosListeners();
        }
        
        // Inicializar event listeners de retícula
        if (state.activeView === 'reticula') {
            setupReticulaEventListeners();
        }
    }
}

export function navigateTo(viewId) {
    // Resetear la vista de retícula cuando se navega fuera y luego regresa
    if (viewId === 'reticula') {
        setReticulaView('carreras', null);
    }
    
    setActiveView(viewId);
    renderCurrentView();
    renderSidebar();
}

// Función para actualizar solo el contenido de horarios sin tocar el header
function updateHorariosContent() {
    const contentContainer = document.getElementById('horarios-content-container');
    if (contentContainer) {
        // Agregar clase de animación
        contentContainer.style.opacity = '0';
        contentContainer.style.transform = 'translateY(10px)';
        
        setTimeout(() => {
            contentContainer.innerHTML = renderHorariosContent();
            lucide.createIcons();
            initializeCustomSelects('select:not([data-native])');
            
            // Inicializar event listeners de acordeones si estamos en vista lista
            if (state.horariosViewMode === 'lista') {
                initAccordionListeners();
            }
            
            // Actualizar los botones del toggle
            document.getElementById('view-calendario-btn').classList.toggle('active', state.horariosViewMode === 'calendario');
            document.getElementById('view-lista-btn').classList.toggle('active', state.horariosViewMode === 'lista');
            
            // Animar la entrada
            contentContainer.style.opacity = '1';
            contentContainer.style.transform = 'translateY(0)';
        }, 150);
    }
}

export async function loadInitialData() {
    // Determinar qué datos cargar según el rol
    const userRole = state.user?.role;
    const canViewAllUsers = ['administrador', 'jefe_academico'].includes(userRole);
    const isMaestro = userRole === 'maestro';
    
    // Preparar promesas según permisos
    const promises = [
        api.maestros.getAll(),
        api.asignaturas.getAll(),
        api.aulas.getAll(),
        api.edificios.getAll(),
        api.grupos.getAll(),
        api.carreras.getAll(),
        api.horarios.getAll(),
        api.plazas.getAll(),
        canViewAllUsers ? api.usuarios.getAll() : Promise.resolve([]), // Solo admin/jefe
        api.periodos.getAll(),
        api.asignaciones.getAll(),
        api.configuracion.getAll(),
    ];
    
    const [maestros, asignaturas, aulas, edificios, grupos, carreras, horarios, plazas, usuarios, periodos, asignaciones, configuraciones] = await Promise.all(promises);
    
    loadData('maestros', maestros);
    loadData('asignaturas', asignaturas);
    loadData('aulas', aulas);
    loadData('edificios', edificios);
    loadData('grupos', grupos);
    loadData('carreras', carreras);
    loadData('horarios', horarios);
    loadData('plazas', plazas);
    loadData('usuarios', usuarios);
    loadData('periodos', periodos);
    loadData('asignaciones', asignaciones);
    
    // Procesar configuraciones en un objeto más accesible
    const configObj = {};
    configuraciones.forEach(config => {
        configObj[config.clave] = config.valor;
    });
    state.configuracion = configObj;
    
    // Aplicar el tema guardado
    const savedTheme = configObj.interfaz?.tema || 'light';
    applyTheme(savedTheme);
    
    // Actualizar el logo en el navbar si existe
    const logoUrl = configObj.institucion?.logo_url;
    if (logoUrl) {
        const brandIconWrapper = document.querySelector('.navbar-brand .brand-icon-wrapper');
        if (brandIconWrapper) {
            brandIconWrapper.innerHTML = `<img src="${logoUrl}" alt="Logo institucional" class="logo-institucional">`;
        }
    }
}

// Configurar listener para el logo (redirige al dashboard)
function setupBrandLogoListener() {
    const brandLogo = document.getElementById('brand-logo-link');
    if (brandLogo) {
        brandLogo.addEventListener('click', (e) => {
            e.preventDefault();
            navigateTo('dashboard');
        });
    }
}

export async function initializeApp() {
    // Agregar clase para animaciones de carga inicial
    document.body.classList.add('initial-load');
    
    appRoot.innerHTML = renderAppLayout();
    setupAppEventListeners();
    setupLogoutListener(); // Configurar listener para el botón de cerrar sesión
    setupHeaderThemeToggle(); // Configurar el toggle de tema en el header
    setupBrandLogoListener(); // Configurar listener para el logo
    initUserDropdown(); // Inicializar dropdown del usuario
    await loadInitialData(); 
    renderSidebar(); 
    navigateTo('dashboard'); 
    loadAppVersion();
    
    // Remover la clase después de que terminen las animaciones (1 segundo)
    setTimeout(() => {
        document.body.classList.remove('initial-load');
    }, 1000);
}

function setupAppEventListeners() {
    appRoot.addEventListener('click', (e) => {
        const target = e.target;
        const view = state.activeView;

        // Manejar botón hamburguesa móvil
        const mobileMenuToggle = target.closest('#mobile-menu-toggle');
        if (mobileMenuToggle) {
            toggleMobileSidebar();
            return;
        }

        // Cerrar sidebar al hacer click en el overlay
        const sidebarOverlay = target.closest('#sidebar-overlay');
        if (sidebarOverlay) {
            closeMobileSidebar();
            return;
        }

        const sidebarButton = target.closest('.sidebar-button');
        if (sidebarButton) {
            navigateTo(sidebarButton.dataset.view);
            // 📱 Cerrar sidebar en móvil después de navegar
            if (window.innerWidth <= 768) {
                closeMobileSidebar();
            }
            return;
        }

        // Manejar botones de accesos rápidos en el dashboard
        const quickActionBtn = target.closest('[data-quick-action]');
        if (quickActionBtn) {
            const action = quickActionBtn.dataset.quickAction;
            if (action === 'horarios') {
                // Ir a la vista de horarios en modo calendario
                setHorariosViewMode('calendario');
                navigateTo('horarios');
            } else if (action === 'maestros') {
                navigateTo('maestros');
            } else if (action === 'asignaturas') {
                navigateTo('asignaturas');
            } else if (action === 'mi-perfil') {
                navigateTo('mi-perfil');
            } else if (action === 'reportes') {
                navigateTo('reportes');
            }
            return;
        }

        // Manejar click en tarjetas de estadísticas del dashboard
        const statCard = target.closest('[data-card-action]');
        if (statCard) {
            const action = statCard.dataset.cardAction;
            if (action === 'horarios') {
                // Ir a la vista de horarios en modo calendario
                setHorariosViewMode('calendario');
                navigateTo('horarios');
            } else {
                navigateTo(action);
            }
            return;
        }

        if (view === 'maestros') {
            if (target.id === 'add-maestro-btn') handleAddMaestro();
            if (target.closest('.edit-maestro-btn')) handleEditMaestro(target.closest('.edit-maestro-btn').dataset.id);
            if (target.closest('.delete-maestro-btn')) handleDeleteMaestro(target.closest('.delete-maestro-btn').dataset.id);
        }
        else if (view === 'mi-perfil') {
            if (target.id === 'edit-perfil-btn') handleEditPerfil();
        }
        else if (view === 'espacios-grupos') {
            // Manejar clicks en tabs
            if (target.closest('.tab-button')) {
                const tabName = target.closest('.tab-button').dataset.tab;
                handleTabClick(tabName);
                return;
            }
            
            // Aulas
            if (target.id === 'add-aula-btn') handleAddAula();
            if (target.closest('.edit-aula-btn')) handleEditAula(target.closest('.edit-aula-btn').dataset.id);
            if (target.closest('.delete-aula-btn')) handleDeleteAula(target.closest('.delete-aula-btn').dataset.id);
            
            // Edificios
            if (target.id === 'add-edificio-btn') handleAddEdificio();
            if (target.closest('.edit-edificio-btn')) handleEditEdificio(target.closest('.edit-edificio-btn').dataset.id);
            if (target.closest('.delete-edificio-btn')) handleDeleteEdificio(target.closest('.delete-edificio-btn').dataset.id);
            
            // Grupos
            if (target.id === 'add-grupo-btn') handleAddGrupo();
            if (target.closest('.edit-grupo-btn')) handleEditGrupo(target.closest('.edit-grupo-btn').dataset.id);
            if (target.closest('.delete-grupo-btn')) handleDeleteGrupo(target.closest('.delete-grupo-btn').dataset.id);
        }
        else if (view === 'horarios') {
            if (target.id === 'view-calendario-btn') { 
                setHorariosViewMode('calendario'); 
                updateHorariosContent();
            }
            if (target.id === 'view-lista-btn') { 
                setHorariosViewMode('lista'); 
                updateHorariosContent();
            }
            if (target.id === 'add-horario-btn') handleAddHorario();
            if (target.closest('.edit-horario-btn')) handleEditHorario(target.closest('.edit-horario-btn').dataset.id);
            if (target.closest('.delete-horario-btn')) handleDeleteHorario(target.closest('.delete-horario-btn').dataset.id);
            
            // Botón "Ver todas las clases"
            if (target.closest('.ver-todas-clases-btn')) {
                const btn = target.closest('.ver-todas-clases-btn');
                const dia = btn.dataset.dia;
                const hora = btn.dataset.hora;
                import('./views/horarios.js').then(({ mostrarModalClasesDelDia }) => {
                    mostrarModalClasesDelDia(dia, hora);
                });
            }
        }
        else if (view === 'reportes') {
            handleReportesClick(e);
        }
        else if (view === 'configuraciones') {
            if (target.id === 'btn-guardar-config') handleGuardarConfiguracion();
            if (target.id === 'btn-cancelar-config') {
                // Recargar la vista de configuraciones para resetear los valores
                renderCurrentView();
            }
            if (target.id === 'btn-reset-config') handleResetConfiguracion();
        }
    });

    appRoot.addEventListener('change', (e) => {
        const view = state.activeView;
        if (view === 'reportes') {
            handleReportesChange(e);
        }
        else if (view === 'horarios') {
            // Filtros de horarios
            if (e.target.id === 'filter-carrera') {
                import('./views/horarios.js').then(({ setFiltroCarrera }) => {
                    setFiltroCarrera(e.target.value);
                    updateHorariosContent();
                });
            }
            if (e.target.id === 'filter-maestro') {
                import('./views/horarios.js').then(({ setFiltroMaestro }) => {
                    setFiltroMaestro(e.target.value);
                    updateHorariosContent();
                });
            }
        }
    });

    const modalContainer = document.getElementById('modal-container');
    modalContainer.addEventListener('submit', (e) => {
        e.preventDefault();
        if (e.target.id === 'maestro-form') handleMaestroFormSubmit(e);
        if (e.target.id === 'aula-form') handleAulaFormSubmit(e);
        if (e.target.id === 'edificio-form') handleEdificioFormSubmit(e);
        if (e.target.id === 'grupo-form') handleGrupoFormSubmit(e);
        if (e.target.id === 'horario-form') handleHorarioFormSubmit(e);
        if (e.target.id === 'perfil-form') handlePerfilFormSubmit(e); // Mi perfil (maestro)
        if (e.target.id === 'perfiles-form') return; // Perfiles (gestionados en perfiles.js)
        if (e.target.id === 'account-settings-form') handleAccountSettingsFormSubmit(e);
    });

    modalContainer.addEventListener('click', (e) => {
        if (e.target.id === 'cancel-btn') closeModal();
    });
}

//Funciones para manejar el sidebar móvil
function toggleMobileSidebar() {
    const sidebar = document.getElementById('sidebar');
    const overlay = document.getElementById('sidebar-overlay');
    
    if (sidebar && overlay) {
        sidebar.classList.toggle('mobile-open');
        overlay.classList.toggle('active');
        document.body.classList.toggle('sidebar-open');
    }
}

function closeMobileSidebar() {
    const sidebar = document.getElementById('sidebar');
    const overlay = document.getElementById('sidebar-overlay');
    
    if (sidebar && overlay) {
        sidebar.classList.remove('mobile-open');
        overlay.classList.remove('active');
        document.body.classList.remove('sidebar-open');
    }
}

/**
 * Maneja el envío del formulario de configuración de cuenta
 */
async function handleAccountSettingsFormSubmit(e) {
    e.preventDefault();
    
    const nombre = document.getElementById('edit-user-nombre').value.trim();
    const email = document.getElementById('edit-user-email').value.trim();
    const password = document.getElementById('edit-user-password').value.trim();
    const passwordConfirm = document.getElementById('edit-user-password-confirm').value.trim();
    const fileInput = document.getElementById('edit-user-photo');
    
    // Validación
    if (!nombre || !email) {
        showToast.error('Por favor completa todos los campos obligatorios');
        return;
    }
    
    // Validar email
    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    if (!emailRegex.test(email)) {
        showToast.error('Por favor ingresa un correo válido');
        return;
    }
    
    // Si se está cambiando la contraseña, validar
    if (password || passwordConfirm) {
        if (password !== passwordConfirm) {
            showToast.error('Las contraseñas no coinciden');
            return;
        }
        
        if (password.length < 6) {
            showToast.error('La contraseña debe tener al menos 6 caracteres');
            return;
        }
    }
    
    try {
        // Preparar datos a actualizar
        const updates = { nombre };
        let newPhotoUrl = state.user.foto_perfil;
        
        // Manejar foto de perfil
        if (fileInput && fileInput.hasAttribute('data-remove-photo')) {
            // Eliminar foto
            newPhotoUrl = null;
            updates.foto_perfil = null;
        } else if (fileInput && fileInput.hasAttribute('data-has-new-photo') && fileInput.files.length > 0) {
            // Subir nueva foto
            const file = fileInput.files[0];
            
            try {
                const formData = new FormData();
                formData.append('avatar', file);
                
                const response = await fetch(`${API_CONFIG.baseUrl}/upload.php`, {
                    method: 'POST',
                    body: formData,
                    credentials: 'include' // Incluir cookies de sesión
                });
                
                const result = await response.json();
                
                if (result.error) {
                    showToast.error('Error al subir la foto: ' + result.message);
                } else {
                    newPhotoUrl = result.avatar_url;
                    updates.avatar_url = newPhotoUrl;
                    showToast.success('Foto de perfil actualizada');
                }
            } catch (error) {
                console.error('Error al subir foto:', error);
                showToast.error('Error al subir la foto. Continuando con otros cambios...');
            }
        }
        
        // Si cambió el email
        if (email !== state.user.email) {
            updates.email = email;
        }
        
        // Si se proporcionó una nueva contraseña
        if (password) {
            updates.password = password;
        }
        
        // Actualizar perfil usando auth.updateProfile
        await auth.updateProfile({
            nombre,
            email: updates.email,
            password: updates.password,
            avatar_url: updates.avatar_url || null
        });
        
        // Actualizar estado local
        state.user.nombre = nombre;
        if (updates.email) state.user.email = updates.email;
        state.user.avatar_url = newPhotoUrl;
        if (updates.email) state.user.email = email;
        
        // Actualizar UI del nombre
        const userNameElement = document.getElementById('user-name');
        if (userNameElement) {
            userNameElement.textContent = nombre;
        }
        
        // Actualizar avatar en el navbar
        const userInfo = document.querySelector('.user-info');
        if (userInfo) {
            // Buscar el elemento del avatar (puede ser un ícono o una imagen)
            const avatarIcon = userInfo.querySelector('#user-avatar-icon');
            const avatarImg = userInfo.querySelector('#user-avatar-img');
            
            if (newPhotoUrl) {
                // Si hay nueva foto, reemplazar lo que exista por imagen
                if (avatarIcon) {
                    avatarIcon.outerHTML = `<img src="${newPhotoUrl}" alt="Foto de perfil" class="user-avatar" id="user-avatar-img">`;
                } else if (avatarImg) {
                    avatarImg.src = newPhotoUrl;
                }
            } else {
                // Si se eliminó la foto, reemplazar por icono
                if (avatarImg) {
                    avatarImg.outerHTML = `<i data-lucide="user" id="user-avatar-icon"></i>`;
                    lucide.createIcons();
                }
            }
        }
        
        showToast.success('Cuenta actualizada exitosamente');
        closeModal();
        
    } catch (error) {
        console.error('Error al actualizar cuenta:', error);
        showToast.error('Error al actualizar la cuenta: ' + error.message);
    }
}

async function main() { // Hace la función 'main' asíncrona
    // Aplicar tema guardado antes de mostrar cualquier cosa
    const savedTheme = localStorage.getItem('user-theme-preference');
    if (savedTheme) {
        document.documentElement.setAttribute('data-theme', savedTheme);
    }
    
    // 2. Esperar a que checkSession termine y devuelva true o false
    if (await checkSession()) { 
        initializeApp();
    } else {
        appRoot.innerHTML = renderLogin();
        lucide.createIcons();
        initializeCustomSelects('#login-view select:not([data-native])');
        setupAuthEventListeners();
    }
}

// Ejecutar la aplicación
main();