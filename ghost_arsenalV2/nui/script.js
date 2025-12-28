// Variáveis globais
let currentWeapon = null;
let isTabletOpen = false;

// Inicializar quando a página carregar
document.addEventListener('DOMContentLoaded', function() {
    // Atualizar hora
    updateTime();
    setInterval(updateTime, 60000);
    
    // Configurar navegação por tabs
    setupTabs();
    
    // Configurar botões de equipar
    setupEquipButtons();
    
    // Configurar botão de fechar
    document.getElementById('close-tablet').addEventListener('click', closeTablet);
    
    // Configurar eventos de hover nas armas
    setupWeaponHover();
});

// Atualizar hora no tablet
function updateTime() {
    const now = new Date();
    const timeString = now.getHours().toString().padStart(2, '0') + ':' + 
                      now.getMinutes().toString().padStart(2, '0');
    document.querySelector('.tablet-time').textContent = timeString;
}

// Configurar navegação por tabs
function setupTabs() {
    const navButtons = document.querySelectorAll('.nav-btn');
    const tabContents = document.querySelectorAll('.tab-content');
    
    navButtons.forEach(button => {
        button.addEventListener('click', function() {
            if (this.classList.contains('close-btn')) return;
            
            // Remover active de todos
            navButtons.forEach(btn => btn.classList.remove('active'));
            tabContents.forEach(content => content.classList.remove('active'));
            
            // Adicionar active ao atual
            this.classList.add('active');
            const tabId = this.getAttribute('data-tab');
            document.getElementById(tabId).classList.add('active');
        });
    });
}

// Configurar botões de equipar
function setupEquipButtons() {
    const equipButtons = document.querySelectorAll('.equip-btn');
    
    equipButtons.forEach(button => {
        button.addEventListener('click', function(e) {
            e.stopPropagation();
            const weaponId = this.getAttribute('data-id');
            
            // Animar o botão
            this.style.transform = 'scale(0.95)';
            setTimeout(() => {
                this.style.transform = 'scale(1)';
            }, 150);
            
            // Enviar para o servidor
            sendData(weaponId);
        });
    });
}

// Configurar eventos de hover nas armas
function setupWeaponHover() {
    const weaponCards = document.querySelectorAll('.weapon-card, .utility-card');
    
    weaponCards.forEach(card => {
        card.addEventListener('mouseenter', function() {
            currentWeapon = this;
            updateWeaponStats();
        });
        
        card.addEventListener('click', function() {
            // Atualizar stats quando clicar também
            currentWeapon = this;
            updateWeaponStats();
        });
    });
}

// Atualizar estatísticas da arma
function updateWeaponStats() {
    if (!currentWeapon) return;
    
    const stats = currentWeapon.getAttribute('data-stats');
    if (!stats) return;
    
    const [c, r, d] = stats.split('|').map(Number);
    
    // Atualizar barras de status
    const statBars = currentWeapon.querySelectorAll('.stat-fill');
    if (statBars.length >= 3) {
        statBars[0].style.width = `${c * 10}%`;
        statBars[1].style.width = `${r * 10}%`;
        statBars[2].style.width = `${d * 10}%`;
    }
}

// Enviar dados para o servidor
async function sendData(weaponId) {
    try {
        console.log(`Enviando requisição para: ${weaponId}`);
        
        const options = {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json'
            },
            body: JSON.stringify({ weapon: weaponId })
        };
        
        // Enviar para o endpoint correto
        const response = await fetch(`https://zr_arsenal/${weaponId}`, options);
        
        if (!response.ok) {
            console.warn('Resposta não OK:', response.status);
        }
        
        // Feedback visual
        showNotification(`Arma ${weaponId} equipada!`);
        
    } catch (error) {
        console.error('Erro ao enviar dados:', error);
        // Fallback para desenvolvimento
        if (typeof SendNUIMessage !== 'undefined') {
            SendNUIMessage({
                type: 'equipWeapon',
                weapon: weaponId
            });
        }
    }
}

// Mostrar notificação
function showNotification(message) {
    // Criar elemento de notificação
    const notification = document.createElement('div');
    notification.className = 'notification';
    notification.innerHTML = `
        <i class="fas fa-check-circle"></i>
        <span>${message}</span>
    `;
    notification.style.cssText = `
        position: fixed;
        top: 20px;
        right: 20px;
        background: rgba(15, 52, 96, 0.9);
        border: 2px solid #00f3ff;
        border-radius: 10px;
        padding: 15px 25px;
        display: flex;
        align-items: center;
        gap: 15px;
        color: #00f3ff;
        font-family: 'MainB', sans-serif;
        z-index: 2000;
        animation: slideIn 0.3s ease;
    `;
    
    document.body.appendChild(notification);
    
    // Remover após 3 segundos
    setTimeout(() => {
        notification.style.animation = 'slideOut 0.3s ease';
        setTimeout(() => {
            document.body.removeChild(notification);
        }, 300);
    }, 3000);
}

// Fechar tablet
function closeTablet() {
    const tablet = document.querySelector('.tablet-container');
    tablet.style.animation = 'slideOut 0.3s ease';
    
    setTimeout(() => {
        tablet.style.display = 'none';
        isTabletOpen = false;
        
        // Enviar evento para fechar
        if (typeof SendNUIMessage !== 'undefined') {
            SendNUIMessage({ type: 'closeTablet' });
        } else {
            // Fallback
            sendData('NUIFocusOff');
        }
    }, 300);
}

// Abrir tablet
function openTablet() {
    const tablet = document.querySelector('.tablet-container');
    tablet.style.display = 'block';
    tablet.style.animation = 'slideIn 0.3s ease';
    isTabletOpen = true;
    
    // Resetar para primeira tab
    document.querySelector('.nav-btn.active').classList.remove('active');
    document.querySelector('.tab-content.active').classList.remove('active');
    
    document.querySelector('[data-tab="firearms"]').classList.add('active');
    document.getElementById('firearms').classList.add('active');
}

// Mostrar/ocultar text UI
function showTextUI(show) {
    const textUI = document.querySelector('.text-ui');
    textUI.style.display = show ? 'block' : 'none';
    
    if (show) {
        textUI.style.animation = 'fadeIn 0.3s ease';
    }
}

// Event listener para tecla ESC
document.addEventListener('keydown', function(event) {
    if (event.key === 'Escape' || event.keyCode === 27) {
        if (isTabletOpen) {
            closeTablet();
        }
    }
    
    // Tecla E para abrir (quando textUI estiver visível)
    if (event.key === 'e' || event.key === 'E' || event.keyCode === 69) {
        const textUI = document.querySelector('.text-ui');
        if (textUI.style.display === 'block' && !isTabletOpen) {
            openTablet();
            event.preventDefault();
        }
    }
});

// Receber mensagens do FiveM
window.addEventListener('message', function(event) {
    const data = event.data;
    
    if (data.type === 'showTablet') {
        openTablet();
        showTextUI(false);
    } else if (data.type === 'hideTablet') {
        closeTablet();
    } else if (data.type === 'showTextUI') {
        showTextUI(true);
    } else if (data.type === 'hideTextUI') {
        showTextUI(false);
    } else if (data.type === 'toggleTablet') {
        if (isTabletOpen) {
            closeTablet();
        } else {
            openTablet();
            showTextUI(false);
        }
    }
});

// Adicionar estilos de animação
const style = document.createElement('style');
style.textContent = `
    @keyframes slideIn {
        from {
            transform: translate(-50%, -50%) translateY(20px);
            opacity: 0;
        }
        to {
            transform: translate(-50%, -50%) translateY(0);
            opacity: 1;
        }
    }
    
    @keyframes slideOut {
        from {
            transform: translate(-50%, -50%) translateY(0);
            opacity: 1;
        }
        to {
            transform: translate(-50%, -50%) translateY(20px);
            opacity: 0;
        }
    }
    
    @keyframes fadeIn {
        from { opacity: 0; }
        to { opacity: 1; }
    }
    
    .notification {
        position: fixed;
        top: 20px;
        right: 20px;
        background: rgba(15, 52, 96, 0.9);
        border: 2px solid #00f3ff;
        border-radius: 10px;
        padding: 15px 25px;
        display: flex;
        align-items: center;
        gap: 15px;
        color: #00f3ff;
        font-family: 'MainB', sans-serif;
        z-index: 2000;
        animation: slideIn 0.3s ease;
    }
`;
document.head.appendChild(style);