/**
 * Utility functions for Super List Desktop
 */

// Debounce function for search and auto-save
function debounce(func, wait) {
    let timeout;
    return function executedFunction(...args) {
        const later = () => {
            clearTimeout(timeout);
            func(...args);
        };
        clearTimeout(timeout);
        timeout = setTimeout(later, wait);
    };
}

// Throttle function for scroll events
function throttle(func, limit) {
    let inThrottle;
    return function() {
        const args = arguments;
        const context = this;
        if (!inThrottle) {
            func.apply(context, args);
            inThrottle = true;
            setTimeout(() => inThrottle = false, limit);
        }
    };
}

// Enhanced keyboard navigation
class KeyboardNavigationManager {
    constructor(app) {
        this.app = app;
        this.currentFocusIndex = -1;
        this.focusableElements = [];
        this.setupKeyboardNavigation();
    }

    setupKeyboardNavigation() {
        document.addEventListener('keydown', (e) => {
            // Tab navigation through notes
            if (e.key === 'Tab' && !e.ctrlKey && !e.metaKey) {
                if (document.activeElement.classList.contains('note-content')) {
                    e.preventDefault();
                    this.navigateToNextNote(e.shiftKey ? -1 : 1);
                }
            }

            // Arrow key navigation in note list
            if ((e.key === 'ArrowUp' || e.key === 'ArrowDown') && 
                document.activeElement.classList.contains('note-content')) {
                e.preventDefault();
                this.navigateToNextNote(e.key === 'ArrowUp' ? -1 : 1);
            }

            // Quick add note with Ctrl+Enter
            if ((e.ctrlKey || e.metaKey) && e.key === 'Enter') {
                e.preventDefault();
                if (document.activeElement.classList.contains('note-content')) {
                    const noteId = parseInt(document.activeElement.dataset.noteId);
                    this.app.addNote(noteId);
                } else {
                    this.app.addNote();
                }
            }

            // Quick delete note with Ctrl+Delete
            if ((e.ctrlKey || e.metaKey) && e.key === 'Delete') {
                e.preventDefault();
                if (document.activeElement.classList.contains('note-content')) {
                    const noteId = parseInt(document.activeElement.dataset.noteId);
                    this.app.deleteNote(noteId);
                }
            }
        });
    }

    updateFocusableElements() {
        this.focusableElements = Array.from(document.querySelectorAll('.note-content[contenteditable="true"]'));
    }

    navigateToNextNote(direction) {
        this.updateFocusableElements();
        
        if (this.focusableElements.length === 0) return;

        this.currentFocusIndex = this.focusableElements.findIndex(el => el === document.activeElement);
        
        if (this.currentFocusIndex === -1) {
            this.currentFocusIndex = 0;
        } else {
            this.currentFocusIndex += direction;
            
            if (this.currentFocusIndex >= this.focusableElements.length) {
                this.currentFocusIndex = 0;
            } else if (this.currentFocusIndex < 0) {
                this.currentFocusIndex = this.focusableElements.length - 1;
            }
        }

        const targetElement = this.focusableElements[this.currentFocusIndex];
        if (targetElement) {
            targetElement.focus();
            targetElement.scrollIntoView({ behavior: 'smooth', block: 'center' });
        }
    }
}

// Performance monitoring
class PerformanceMonitor {
    constructor() {
        this.metrics = {
            renderTime: [],
            searchTime: [],
            saveTime: []
        };
    }

    startTiming(operation) {
        return {
            operation,
            startTime: performance.now()
        };
    }

    endTiming(timer) {
        const endTime = performance.now();
        const duration = endTime - timer.startTime;
        
        if (this.metrics[timer.operation]) {
            this.metrics[timer.operation].push(duration);
            
            // Keep only last 100 measurements
            if (this.metrics[timer.operation].length > 100) {
                this.metrics[timer.operation].shift();
            }
        }
        
        return duration;
    }

    getAverageTime(operation) {
        const times = this.metrics[operation];
        if (!times || times.length === 0) return 0;
        
        return times.reduce((sum, time) => sum + time, 0) / times.length;
    }

    getPerformanceReport() {
        return {
            averageRenderTime: this.getAverageTime('renderTime'),
            averageSearchTime: this.getAverageTime('searchTime'),
            averageSaveTime: this.getAverageTime('saveTime'),
            totalMeasurements: Object.values(this.metrics).reduce((sum, arr) => sum + arr.length, 0)
        };
    }
}

// Accessibility helpers
class AccessibilityManager {
    constructor() {
        this.setupAccessibility();
    }

    setupAccessibility() {
        // Add ARIA labels and roles
        this.updateAriaLabels();
        
        // Announce important changes to screen readers
        this.setupLiveRegion();
        
        // High contrast detection
        this.detectHighContrast();
        
        // Reduced motion detection
        this.detectReducedMotion();
    }

    updateAriaLabels() {
        // Add aria-labels to buttons that only have emoji
        const buttons = document.querySelectorAll('button');
        buttons.forEach(button => {
            if (!button.getAttribute('aria-label') && button.textContent.match(/^[^\w\s]+$/)) {
                const text = button.textContent.trim();
                const label = this.getButtonLabel(text);
                if (label) {
                    button.setAttribute('aria-label', label);
                }
            }
        });
    }

    getButtonLabel(emoji) {
        const labels = {
            '📄': 'New file',
            '📁': 'Open file',
            '💾': 'Save file',
            '💿': 'Save locally',
            '➕': 'Add chapter',
            '🕸️': 'Export graph',
            '📂': 'Expand all',
            '📁': 'Collapse all',
            '🌙': 'Toggle dark mode',
            '⌨️': 'Show shortcuts',
            '🔍': 'Search',
            '✖': 'Clear search',
            '🎯': 'Toggle focus mode',
            '×': 'Close',
            '−': 'Minimize',
            '□': 'Maximize'
        };
        return labels[emoji] || null;
    }

    setupLiveRegion() {
        const liveRegion = document.createElement('div');
        liveRegion.setAttribute('aria-live', 'polite');
        liveRegion.setAttribute('aria-atomic', 'false');
        liveRegion.className = 'sr-only';
        liveRegion.id = 'live-region';
        liveRegion.style.cssText = `
            position: absolute;
            left: -10000px;
            width: 1px;
            height: 1px;
            overflow: hidden;
        `;
        document.body.appendChild(liveRegion);
    }

    announce(message) {
        const liveRegion = document.getElementById('live-region');
        if (liveRegion) {
            liveRegion.textContent = message;
        }
    }

    detectHighContrast() {
        if (window.matchMedia('(prefers-contrast: high)').matches) {
            document.body.classList.add('high-contrast');
        }
    }

    detectReducedMotion() {
        if (window.matchMedia('(prefers-reduced-motion: reduce)').matches) {
            document.body.classList.add('reduced-motion');
        }
    }
}

// Export for use in main app
if (typeof module !== 'undefined' && module.exports) {
    module.exports = {
        debounce,
        throttle,
        KeyboardNavigationManager,
        PerformanceMonitor,
        AccessibilityManager
    };
}
