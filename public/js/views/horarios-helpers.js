/**
 * Funciones auxiliares para la gestión de horarios
 * Incluye validaciones de horas, cálculos y UI helpers
 */

import { state } from '../state.js';
import { showToast } from '../toast.js';

/**
 * Calcula el total de horas semanales de un maestro
 * @param {string} maestroId - ID del maestro
 * @param {string|null} excluirHorarioId - ID del horario a excluir (útil al editar)
 * @returns {number} Total de horas semanales
 */
export function calcularHorasSemanalesMaestro(maestroId, excluirHorarioId = null) {
    const horariosDelMaestro = state.horarios.filter(h => 
        h.maestro_id === maestroId && h.id !== excluirHorarioId
    );
    
    let totalHoras = 0;
    for (const horario of horariosDelMaestro) {
        const duracion = calcularDuracionHorario(horario.hora_inicio, horario.hora_fin);
        totalHoras += duracion;
    }
    
    return totalHoras;
}

/**
 * Calcula la duración de un horario en horas
 * @param {string} horaInicio - Hora de inicio (HH:MM)
 * @param {string} horaFin - Hora de fin (HH:MM)
 * @returns {number} Duración en horas (decimal)
 */
export function calcularDuracionHorario(horaInicio, horaFin) {
    const [horaInicioH, horaInicioM] = horaInicio.split(':').map(Number);
    const [horaFinH, horaFinM] = horaFin.split(':').map(Number);
    return (horaFinH * 60 + horaFinM - horaInicioH * 60 - horaInicioM) / 60;
}

/**
 * Actualiza la información del maestro seleccionado en el formulario
 */
export function actualizarInfoMaestro() {
    const maestroSelect = document.getElementById('horario-maestro');
    const maestroInfoDiv = document.getElementById('maestro-info');
    
    if (!maestroSelect || !maestroInfoDiv) return;
    
    const maestroId = maestroSelect.value;
    
    if (!maestroId) {
        maestroInfoDiv.style.display = 'none';
        return;
    }
    
    const maestro = state.maestros.find(m => m.id === maestroId);
    if (!maestro) return;
    
    const horasActuales = calcularHorasSemanalesMaestro(maestroId, state.editingItem?.id);
    
    // Obtener límite: priorizar plaza sobre max_horas_semanales
    const plaza = state.plazas?.find(p => p.id === maestro.plaza_id);
    const maxHoras = plaza ? plaza.horas_semanales : (maestro.max_horas_semanales || 40);
    const fuenteLimite = plaza ? `Plaza: ${plaza.nombre}` : 'Límite manual';
    
    const horasDisponibles = maxHoras - horasActuales;
    const porcentaje = (horasActuales / maxHoras) * 100;
    
    // Determinar color según el porcentaje
    let color = '#10b981'; // Verde
    let bgColor = '#d1fae5';
    let textColor = '#065f46';
    
    if (porcentaje >= 90) {
        color = '#ef4444'; // Rojo
        bgColor = '#fee2e2';
        textColor = '#991b1b';
    } else if (porcentaje >= 70) {
        color = '#f59e0b'; // Amarillo
        bgColor = '#fef3c7';
        textColor = '#92400e';
    }
    
    maestroInfoDiv.innerHTML = `
        <div style="padding: 1rem; background: ${bgColor}; border-left: 4px solid ${color}; border-radius: 8px;">
            <div style="display: flex; align-items: center; gap: 0.5rem; margin-bottom: 0.5rem;">
                <i data-lucide="info" style="width: 16px; height: 16px; color: ${textColor};"></i>
                <strong style="color: ${textColor}; font-size: 0.9rem;">Carga horaria del maestro</strong>
            </div>
            <div style="color: ${textColor}; font-size: 0.875rem; margin-bottom: 0.25rem;">
                <strong>${horasActuales.toFixed(1)}h</strong> de <strong>${maxHoras}h</strong> asignadas
                • <strong style="color: ${color};">${horasDisponibles.toFixed(1)}h disponibles</strong>
            </div>
            <div style="color: ${textColor}; font-size: 0.75rem; margin-bottom: 0.75rem; opacity: 0.8;">
                ${fuenteLimite}
            </div>
            <div style="width: 100%; height: 10px; background-color: rgba(0,0,0,0.1); border-radius: 5px; overflow: hidden;">
                <div style="width: ${Math.min(porcentaje, 100)}%; height: 100%; background-color: ${color}; transition: width 0.3s ease;"></div>
            </div>
        </div>
    `;
    
    maestroInfoDiv.style.display = 'block';
    
    // Reinicializar iconos de Lucide
    if (window.lucide) {
        window.lucide.createIcons();
    }
}

/**
 * Actualiza la información de la asignatura seleccionada en el formulario
 */
export function actualizarInfoAsignatura() {
    const asignaturaSelect = document.getElementById('horario-asignatura');
    const asignaturaInfoDiv = document.getElementById('asignatura-info');
    
    if (!asignaturaSelect || !asignaturaInfoDiv) return;
    
    const asignaturaId = asignaturaSelect.value;
    
    if (!asignaturaId) {
        asignaturaInfoDiv.style.display = 'none';
        return;
    }
    
    const asignatura = state.asignaturas.find(a => a.id === asignaturaId);
    if (!asignatura) return;
    
    const horasSemanales = asignatura.horas_semanales || 0;
    const carrera = state.carreras.find(c => c.id === asignatura.carrera_id);
    
    asignaturaInfoDiv.innerHTML = `
        <div style="padding: 1rem; background: var(--background); border: 1px solid var(--border); border-radius: 8px;">
            <div style="display: flex; align-items: center; gap: 0.5rem; margin-bottom: 0.5rem;">
                <i data-lucide="book-open" style="width: 16px; height: 16px; color: var(--uas-gold);"></i>
                <strong style="color: var(--foreground); font-size: 0.9rem;">Información de la asignatura</strong>
            </div>
            <div style="display: grid; grid-template-columns: repeat(2, 1fr); gap: 0.75rem; font-size: 0.875rem;">
                <div>
                    <span style="color: var(--muted-foreground); display: block;">Horas/semana</span>
                    <strong style="color: var(--foreground);">${horasSemanales}h</strong>
                </div>
                ${carrera ? `
                <div>
                    <span style="color: var(--muted-foreground); display: block;">Carrera</span>
                    <strong style="color: var(--foreground); font-size: 0.8rem;">${carrera.codigo}</strong>
                </div>
                ` : ''}
            </div>
        </div>
    `;
    
    asignaturaInfoDiv.style.display = 'block';
    
    // Reinicializar iconos de Lucide
    if (window.lucide) {
        window.lucide.createIcons();
    }
}

/**
 * Actualiza la información de duración del horario
 */
export function actualizarInfoDuracion() {
    const horaInicioSelect = document.getElementById('horario-inicio');
    const horaFinSelect = document.getElementById('horario-fin');
    const duracionInfoDiv = document.getElementById('duracion-info');
    
    if (!horaInicioSelect || !horaFinSelect || !duracionInfoDiv) return;
    
    const horaInicio = horaInicioSelect.value;
    const horaFin = horaFinSelect.value;
    
    if (!horaInicio || !horaFin) {
        duracionInfoDiv.style.display = 'none';
        return;
    }
    
    const duracion = calcularDuracionHorario(horaInicio, horaFin);
    
    if (duracion <= 0) {
        duracionInfoDiv.innerHTML = `
            <div style="padding: 0.75rem; background: #fee2e2; border-left: 4px solid #ef4444; border-radius: 8px;">
                <div style="display: flex; align-items: center; gap: 0.5rem; color: #991b1b;">
                    <i data-lucide="alert-circle" style="width: 16px; height: 16px;"></i>
                    <span style="font-size: 0.875rem;">La hora de inicio debe ser menor que la hora de fin</span>
                </div>
            </div>
        `;
        duracionInfoDiv.style.display = 'block';
        return;
    }
    
    // Calcular horas y minutos
    const horas = Math.floor(duracion);
    const minutos = Math.round((duracion - horas) * 60);
    
    let duracionTexto = '';
    if (horas > 0) duracionTexto += `${horas} ${horas === 1 ? 'hora' : 'horas'}`;
    if (minutos > 0) {
        if (duracionTexto) duracionTexto += ' y ';
        duracionTexto += `${minutos} ${minutos === 1 ? 'minuto' : 'minutos'}`;
    }
    
    duracionInfoDiv.innerHTML = `
        <div style="padding: 0.75rem; background: #dbeafe; border-left: 4px solid #3b82f6; border-radius: 8px;">
            <div style="display: flex; align-items: center; gap: 0.5rem; color: #1e3a8a;">
                <i data-lucide="clock" style="width: 16px; height: 16px;"></i>
                <span style="font-size: 0.875rem;">Duración de la clase: <strong>${duracionTexto}</strong></span>
            </div>
        </div>
    `;
    
    duracionInfoDiv.style.display = 'block';
    
    // Reinicializar iconos de Lucide
    if (window.lucide) {
        window.lucide.createIcons();
    }
    
    // Validar horas disponibles del maestro
    validarHorasDisponibles();
}

/**
 * Valida si el maestro tiene horas disponibles para la clase
 */
export function validarHorasDisponibles() {
    const maestroSelect = document.getElementById('horario-maestro');
    const horaInicioSelect = document.getElementById('horario-inicio');
    const horaFinSelect = document.getElementById('horario-fin');
    const validacionDiv = document.getElementById('validacion-horas');
    
    if (!maestroSelect || !horaInicioSelect || !horaFinSelect || !validacionDiv) return;
    
    const maestroId = maestroSelect.value;
    const horaInicio = horaInicioSelect.value;
    const horaFin = horaFinSelect.value;
    
    if (!maestroId || !horaInicio || !horaFin) {
        validacionDiv.style.display = 'none';
        return;
    }
    
    const maestro = state.maestros.find(m => m.id === maestroId);
    if (!maestro) return;
    
    const duracion = calcularDuracionHorario(horaInicio, horaFin);
    if (duracion <= 0) {
        validacionDiv.style.display = 'none';
        return;
    }
    
    const horasActuales = calcularHorasSemanalesMaestro(maestroId, state.editingItem?.id);
    
    // Obtener límite: priorizar plaza sobre max_horas_semanales
    const plaza = state.plazas?.find(p => p.id === maestro.plaza_id);
    const maxHoras = plaza ? plaza.horas_semanales : (maestro.max_horas_semanales || 40);
    
    const horasTotales = horasActuales + duracion;
    const excedente = horasTotales - maxHoras;
    
    if (excedente > 0) {
        // Excede el límite
        validacionDiv.innerHTML = `
            <div style="padding: 1rem; background: #fee2e2; border-left: 4px solid #ef4444; border-radius: 8px;">
                <div style="display: flex; align-items: center; gap: 0.5rem; margin-bottom: 0.5rem;">
                    <i data-lucide="alert-triangle" style="width: 16px; height: 16px; color: #991b1b;"></i>
                    <strong style="color: #991b1b; font-size: 0.9rem;">⚠️ Límite de horas excedido</strong>
                </div>
                <div style="color: #991b1b; font-size: 0.875rem;">
                    El maestro <strong>${maestro.nombre}</strong> excedería su límite de horas semanales.<br>
                    Horas actuales: <strong>${horasActuales.toFixed(1)}h</strong> + Esta clase: <strong>${duracion.toFixed(1)}h</strong> = <strong>${horasTotales.toFixed(1)}h</strong><br>
                    Límite: <strong>${maxHoras}h</strong> • Excedente: <strong style="color: #dc2626;">${excedente.toFixed(1)}h</strong>
                </div>
            </div>
        `;
        validacionDiv.style.display = 'block';
    } else if (horasTotales >= maxHoras * 0.9) {
        // Cerca del límite (90% o más)
        validacionDiv.innerHTML = `
            <div style="padding: 1rem; background: #fef3c7; border-left: 4px solid #f59e0b; border-radius: 8px;">
                <div style="display: flex; align-items: center; gap: 0.5rem; margin-bottom: 0.5rem;">
                    <i data-lucide="alert-circle" style="width: 16px; height: 16px; color: #92400e;"></i>
                    <strong style="color: #92400e; font-size: 0.9rem;">⚠️ Cerca del límite</strong>
                </div>
                <div style="color: #92400e; font-size: 0.875rem;">
                    El maestro quedará con <strong>${(maxHoras - horasTotales).toFixed(1)}h disponibles</strong> de ${maxHoras}h totales.<br>
                    Carga resultante: <strong>${horasTotales.toFixed(1)}h</strong> (${((horasTotales/maxHoras)*100).toFixed(0)}% del límite)
                </div>
            </div>
        `;
        validacionDiv.style.display = 'block';
    } else {
        // Todo bien
        validacionDiv.innerHTML = `
            <div style="padding: 1rem; background: #d1fae5; border-left: 4px solid #10b981; border-radius: 8px;">
                <div style="display: flex; align-items: center; gap: 0.5rem;">
                    <i data-lucide="check-circle" style="width: 16px; height: 16px; color: #065f46;"></i>
                    <span style="color: #065f46; font-size: 0.875rem;">
                        ✓ El maestro tendrá <strong>${(maxHoras - horasTotales).toFixed(1)}h disponibles</strong> después de esta clase
                    </span>
                </div>
            </div>
        `;
        validacionDiv.style.display = 'block';
    }
    
    // Reinicializar iconos de Lucide
    if (window.lucide) {
        window.lucide.createIcons();
    }
}

/**
 * Configura los event listeners del formulario de horarios para actualizaciones en tiempo real
 */
export function configurarListenersFormularioHorarios() {
    const maestroSelect = document.getElementById('horario-maestro');
    const asignaturaSelect = document.getElementById('horario-asignatura');
    const horaInicioSelect = document.getElementById('horario-inicio');
    const horaFinSelect = document.getElementById('horario-fin');
    
    if (maestroSelect) {
        maestroSelect.addEventListener('change', () => {
            actualizarInfoMaestro();
            validarHorasDisponibles();
        });
    }
    
    if (asignaturaSelect) {
        asignaturaSelect.addEventListener('change', actualizarInfoAsignatura);
    }
    
    if (horaInicioSelect) {
        horaInicioSelect.addEventListener('change', actualizarInfoDuracion);
    }
    
    if (horaFinSelect) {
        horaFinSelect.addEventListener('change', actualizarInfoDuracion);
    }
}
