/**
 * Custom Select Component
 * Un dropdown personalizado con animaciones y control total sobre el diseño
 */

// Variable global para manejar z-index de dropdowns
let highestZIndex = 100;

export class CustomSelect {
    constructor(selectElement) {
        this.originalSelect = selectElement;
        this.options = Array.from(selectElement.options);
        
        // Buscar el índice de la opción seleccionada
        this.selectedIndex = selectElement.selectedIndex;
        if (this.selectedIndex === -1 || this.selectedIndex === 0) {
            // Buscar la opción con el atributo 'selected'
            const selectedOption = this.options.findIndex(opt => opt.hasAttribute('selected'));
            if (selectedOption !== -1) {
                this.selectedIndex = selectedOption;
            }
        }
        
        this.isOpen = false;
        this.baseZIndex = 100;
        
        // Guardar el estado de 'required' antes de ocultarlo
        this.isRequired = selectElement.hasAttribute('required');
        
        this.createCustomSelect();
        this.attachEventListeners();
    }

    createCustomSelect() {
        // Crear el contenedor del custom select
        this.customSelect = document.createElement('div');
        this.customSelect.className = 'custom-select';
        
        // Si es required, agregar clase para estilos
        if (this.isRequired) {
            this.customSelect.classList.add('required');
        }
        
        // Crear el botón que muestra la opción seleccionada
        this.selectButton = document.createElement('button');
        this.selectButton.className = 'custom-select-button';
        this.selectButton.type = 'button';
        this.selectButton.innerHTML = `
            <span class="custom-select-value">${this.options[this.selectedIndex].text}</span>
            <svg class="custom-select-icon" xmlns="http://www.w3.org/2000/svg" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                <polyline points="6 9 12 15 18 9"></polyline>
            </svg>
        `;

        // Crear el dropdown
        this.dropdown = document.createElement('div');
        this.dropdown.className = 'custom-select-dropdown';
        
        // Crear campo de búsqueda
        this.searchInput = document.createElement('input');
        this.searchInput.type = 'text';
        this.searchInput.className = 'custom-select-search';
        this.searchInput.placeholder = 'Buscar...';
        this.searchInput.autocomplete = 'off';
        
        // Contenedor para el input de búsqueda
        const searchContainer = document.createElement('div');
        searchContainer.className = 'custom-select-search-container';
        searchContainer.appendChild(this.searchInput);
        
        // Crear la lista de opciones
        this.optionsList = document.createElement('ul');
        this.optionsList.className = 'custom-select-options';
        
        // Guardar todas las opciones para filtrado
        this.allOptions = [];
        
        this.options.forEach((option, index) => {
            if (option.value === '' && index === 0) {
                // Skip placeholder options
                return;
            }
            
            const li = document.createElement('li');
            li.className = 'custom-select-option';
            li.textContent = option.text;
            li.dataset.value = option.value;
            li.dataset.index = index;
            li.dataset.searchText = option.text.toLowerCase(); // Para búsqueda case-insensitive
            
            if (index === this.selectedIndex) {
                li.classList.add('selected');
            }
            
            this.optionsList.appendChild(li);
            this.allOptions.push(li);
        });

        // Agregar search y lista al dropdown
        this.dropdown.appendChild(searchContainer);
        this.dropdown.appendChild(this.optionsList);
        
        this.customSelect.appendChild(this.selectButton);
        this.customSelect.appendChild(this.dropdown);

        // Guardar referencia a la instancia en el elemento DOM
        this.customSelect._customSelectInstance = this;

        // Remover el atributo 'required' del select original para evitar conflictos
        if (this.isRequired) {
            this.originalSelect.removeAttribute('required');
        }

        // Ocultar el select original y insertar el custom select
        this.originalSelect.style.display = 'none';
        this.originalSelect.parentNode.insertBefore(this.customSelect, this.originalSelect.nextSibling);
    }

    attachEventListeners() {
        // Toggle dropdown
        this.selectButton.addEventListener('click', (e) => {
            e.preventDefault();
            this.toggle();
        });

        // Seleccionar opción
        this.optionsList.addEventListener('click', (e) => {
            const option = e.target.closest('.custom-select-option');
            if (option) {
                this.selectOption(option);
            }
        });

        // Búsqueda en tiempo real
        this.searchInput.addEventListener('input', (e) => {
            this.filterOptions(e.target.value);
        });

        // Prevenir que el click en el input cierre el dropdown
        this.searchInput.addEventListener('click', (e) => {
            e.stopPropagation();
        });

        // Navegación con teclado en el input de búsqueda
        this.searchInput.addEventListener('keydown', (e) => {
            if (e.key === 'ArrowDown') {
                e.preventDefault();
                const firstVisible = this.optionsList.querySelector('.custom-select-option:not([style*="display: none"])');
                if (firstVisible) {
                    firstVisible.focus();
                }
            } else if (e.key === 'Escape') {
                this.close();
                this.selectButton.focus();
            } else if (e.key === 'Enter') {
                e.preventDefault();
                const firstVisible = this.optionsList.querySelector('.custom-select-option:not([style*="display: none"])');
                if (firstVisible) {
                    this.selectOption(firstVisible);
                }
            }
        });

        // Cerrar al hacer click fuera
        document.addEventListener('click', (e) => {
            if (!this.customSelect.contains(e.target)) {
                this.close();
            }
        });

        // Keyboard navigation
        this.selectButton.addEventListener('keydown', (e) => {
            if (e.key === 'Enter' || e.key === ' ') {
                e.preventDefault();
                this.toggle();
            } else if (e.key === 'ArrowDown') {
                e.preventDefault();
                this.open();
                this.focusNextOption();
            } else if (e.key === 'ArrowUp') {
                e.preventDefault();
                this.open();
                this.focusPreviousOption();
            }
        });

        this.optionsList.addEventListener('keydown', (e) => {
            if (e.key === 'Enter' || e.key === ' ') {
                e.preventDefault();
                const focused = this.optionsList.querySelector('.custom-select-option:focus');
                if (focused) {
                    this.selectOption(focused);
                }
            } else if (e.key === 'ArrowDown') {
                e.preventDefault();
                this.focusNextOption();
            } else if (e.key === 'ArrowUp') {
                e.preventDefault();
                this.focusPreviousOption();
            } else if (e.key === 'Escape') {
                this.close();
                this.selectButton.focus();
            }
        });
    }

    toggle() {
        // No permitir toggle si está deshabilitado
        if (this.customSelect.classList.contains('disabled') || this.originalSelect.disabled) {
            return;
        }
        
        if (this.isOpen) {
            this.close();
        } else {
            this.open();
        }
    }

    open() {
        // No permitir abrir si está deshabilitado
        if (this.customSelect.classList.contains('disabled') || this.originalSelect.disabled) {
            return;
        }
        
        // Cerrar otros dropdowns abiertos
        document.querySelectorAll('.custom-select.open').forEach(select => {
            if (select !== this.customSelect) {
                const instance = select._customSelectInstance;
                if (instance) {
                    instance.close();
                }
            }
        });

        this.isOpen = true;
        this.customSelect.classList.add('open');
        
        // Incrementar z-index para que este dropdown esté encima de todos
        highestZIndex++;
        this.customSelect.style.zIndex = highestZIndex;
        
        this.dropdown.style.display = 'block';
        
        // Si está dentro de un modal, usar position fixed y calcular posición
        const isInModal = this.customSelect.closest('.modal-body');
        if (isInModal) {
            const buttonRect = this.selectButton.getBoundingClientRect();
            this.dropdown.style.position = 'fixed';
            this.dropdown.style.top = `${buttonRect.bottom + 6}px`;
            this.dropdown.style.left = `${buttonRect.left}px`;
            this.dropdown.style.width = `${buttonRect.width}px`;
            this.dropdown.style.right = 'auto'; // Resetear right para que no interfiera
        } else {
            // Resetear a position absolute para dropdowns fuera de modales
            this.dropdown.style.position = 'absolute';
            this.dropdown.style.top = 'calc(100% + 6px)';
            this.dropdown.style.left = '0';
            this.dropdown.style.right = '0';
            this.dropdown.style.width = 'auto';
        }
        
        // Animación
        setTimeout(() => {
            this.dropdown.classList.add('show');
            // Enfocar el input de búsqueda automáticamente
            this.searchInput.focus();
        }, 10);
    }

    close() {
        this.isOpen = false;
        this.customSelect.classList.remove('open');
        this.dropdown.classList.remove('show');
        
        // Limpiar búsqueda al cerrar
        this.searchInput.value = '';
        this.filterOptions('');
        
        setTimeout(() => {
            this.dropdown.style.display = 'none';
            // Restaurar z-index base cuando se cierra
            this.customSelect.style.zIndex = this.baseZIndex;
        }, 200); // Duración de la animación
    }

    filterOptions(searchTerm) {
        const term = searchTerm.toLowerCase().trim();
        let hasVisibleOptions = false;

        this.allOptions.forEach(option => {
            const searchText = option.dataset.searchText;
            
            // Si no hay término de búsqueda, mostrar todas las opciones
            if (term === '') {
                option.style.display = '';
                hasVisibleOptions = true;
                return;
            }
            
            // Dividir el término de búsqueda en palabras para búsqueda más flexible
            const searchWords = term.split(/\s+/).filter(word => word.length > 0);
            
            // La opción es visible si contiene TODAS las palabras buscadas
            const matchesAllWords = searchWords.every(word => searchText.includes(word));
            
            if (matchesAllWords) {
                option.style.display = '';
                hasVisibleOptions = true;
            } else {
                option.style.display = 'none';
            }
        });

        // Mostrar mensaje si no hay resultados
        let noResultsMsg = this.optionsList.querySelector('.no-results-message');
        
        if (!hasVisibleOptions && term !== '') {
            if (!noResultsMsg) {
                noResultsMsg = document.createElement('li');
                noResultsMsg.className = 'no-results-message';
                noResultsMsg.style.padding = '1rem';
                noResultsMsg.style.textAlign = 'center';
                noResultsMsg.style.color = 'var(--muted-foreground)';
                noResultsMsg.style.fontStyle = 'italic';
                noResultsMsg.style.listStyle = 'none';
                noResultsMsg.textContent = 'No se encontraron resultados';
                this.optionsList.appendChild(noResultsMsg);
            }
            noResultsMsg.style.display = '';
        } else if (noResultsMsg) {
            noResultsMsg.style.display = 'none';
        }
    }

    selectOption(optionElement) {
        const index = parseInt(optionElement.dataset.index);
        const value = optionElement.dataset.value;

        // Actualizar UI
        this.optionsList.querySelectorAll('.custom-select-option').forEach(opt => {
            opt.classList.remove('selected');
        });
        optionElement.classList.add('selected');

        // Actualizar el botón
        this.selectButton.querySelector('.custom-select-value').textContent = optionElement.textContent;

        // Actualizar el select original
        this.originalSelect.selectedIndex = index;
        this.originalSelect.value = value;
        
        // Disparar evento change
        const event = new Event('change', { bubbles: true });
        this.originalSelect.dispatchEvent(event);

        this.selectedIndex = index;
        this.close();
    }

    focusNextOption() {
        const options = Array.from(this.optionsList.querySelectorAll('.custom-select-option'));
        const currentIndex = options.findIndex(opt => opt === document.activeElement);
        const nextIndex = currentIndex < options.length - 1 ? currentIndex + 1 : 0;
        options[nextIndex].focus();
    }

    focusPreviousOption() {
        const options = Array.from(this.optionsList.querySelectorAll('.custom-select-option'));
        const currentIndex = options.findIndex(opt => opt === document.activeElement);
        const prevIndex = currentIndex > 0 ? currentIndex - 1 : options.length - 1;
        options[prevIndex].focus();
    }

    // Método para actualizar las opciones dinámicamente
    updateOptions() {
        this.options = Array.from(this.originalSelect.options);
        this.optionsList.innerHTML = '';
        this.allOptions = [];
        
        this.options.forEach((option, index) => {
            if (option.value === '' && index === 0) {
                return;
            }
            
            const li = document.createElement('li');
            li.className = 'custom-select-option';
            li.textContent = option.text;
            li.dataset.value = option.value;
            li.dataset.index = index;
            li.dataset.searchText = option.text.toLowerCase();
            li.tabIndex = 0;
            
            if (index === this.selectedIndex) {
                li.classList.add('selected');
            }
            
            this.optionsList.appendChild(li);
            this.allOptions.push(li);
        });
    }

    // Método para destruir el custom select
    destroy() {
        this.customSelect.remove();
        this.originalSelect.style.display = '';
    }
}

// Función helper para inicializar todos los selects
export function initializeCustomSelects(selector = 'select') {
    const selects = document.querySelectorAll(selector);
    const customSelects = [];
    
    selects.forEach(select => {
        // No convertir si ya tiene un custom select o si tiene atributo data-native
        if (!select.dataset.customized && !select.hasAttribute('data-native')) {
            const customSelect = new CustomSelect(select);
            customSelects.push(customSelect);
            select.dataset.customized = 'true';
        }
    });
    
    return customSelects;
}
