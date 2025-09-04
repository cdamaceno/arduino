#!/bin/bash

# --- Script de Instalação Automatizado da Arduino IDE 1.8.19 para Linux Mint ---
#
# Este script instala a IDE para todos os usuários, configura as permissões de USB
# para o usuário principal, futuros usuários e a SESSÃO DE CONVIDADO (GUEST).
# Também cria um atalho na Área de Trabalho de todos.
#
# Versão do Script: 2.1
# Data: 04/09/2025
# Local: União da Vitória, Paraná, Brasil
#
# --- Variáveis ---
ARDUINO_VERSION="1.8.19"
DOWNLOAD_URL="https://downloads.arduino.cc/arduino-${ARDUINO_VERSION}-linux64.tar.xz"
INSTALL_DIR="/opt/arduino-${ARDUINO_VERSION}"
DESKTOP_SOURCE_FILE="/usr/share/applications/arduino.desktop"

# --- Funções ---
log() {
    echo "[INFO] $1"
}

erro() {
    echo "[ERRO] $1" >&2
    exit 1
}

# --- Verificação de Privilégios ---
if [ "$(id -u)" -ne 0 ]; then
    erro "Este script precisa ser executado com privilégios de superusuário (root). Use: sudo ./instalar_arduino.sh"
fi

# --- Início da Instalação ---

log "Iniciando a instalação da Arduino IDE ${ARDUINO_VERSION}..."

# 1. Download da Arduino IDE
log "Baixando a Arduino IDE..."
wget -q --show-progress -O /tmp/arduino.tar.xz "${DOWNLOAD_URL}" || erro "Falha no download. Verifique sua conexão com a internet."

# 2. Instalação
log "Removendo instalações antigas (se existirem)..."
sudo rm -rf "${INSTALL_DIR}"
log "Instalando a Arduino IDE em ${INSTALL_DIR}..."
sudo mkdir -p "${INSTALL_DIR}"
sudo tar -xf /tmp/arduino.tar.xz -C /opt/ || erro "Falha ao extrair os arquivos da Arduino IDE."

# 3. Execução do Instalador Nativo (cria o atalho no menu)
log "Executando o script de instalação nativo do Arduino..."
sudo "${INSTALL_DIR}/install.sh" || erro "O script de instalação do Arduino encontrou um problema."

# 4. Permissões de USB (Método Robusto e Imediato)
log "Configurando permissões de USB para todos os usuários..."

# PASSO 1: Adicionar usuário principal ao grupo 'dialout'
SUDO_USER_NAME=${SUDO_USER:-$(whoami)}
if [ -n "${SUDO_USER_NAME}" ] && [ "${SUDO_USER_NAME}" != "root" ]; then
    log "Adicionando o usuário '${SUDO_USER_NAME}' ao grupo 'dialout'..."
    sudo usermod -a -G dialout "${SUDO_USER_NAME}"
fi

# =========================================================================
#       INÍCIO DA CONFIGURAÇÃO PARA O USUÁRIO VISITANTE (GUEST)
# =========================================================================
GUEST_ACCOUNT_SCRIPT="/usr/sbin/guest-account"
if [ -f "${GUEST_ACCOUNT_SCRIPT}" ]; then
    if ! grep -q -- "-G dialout" "${GUEST_ACCOUNT_SCRIPT}"; then
        log "Modificando o script da conta de visitante para incluir acesso USB..."
        # Usamos dpkg-divert para que a nossa alteração não seja sobrescrita por atualizações
        sudo dpkg-divert --add --rename --divert "${GUEST_ACCOUNT_SCRIPT}.original" "${GUEST_ACCOUNT_SCRIPT}" >/dev/null 2>&1
        # Inserimos a opção -G dialout no comando de criação do usuário
        sudo sed -e 's/useradd -m -d "$home" -s "$shell" "$name"/useradd -m -d "$home" -s "$shell" -G dialout "$name"/' "${GUEST_ACCOUNT_SCRIPT}.original" | sudo tee "${GUEST_ACCOUNT_SCRIPT}" > /dev/null
        sudo chmod 755 "${GUEST_ACCOUNT_SCRIPT}"
        log "Acesso USB para a conta de visitante configurado com sucesso."
    else
        log "Acesso USB para a conta de visitante já parece estar configurado."
    fi
else
    log "AVISO: Script de conta de visitante não encontrado. Configuração para visitantes ignorada."
fi
# =========================================================================
#        FIM DA CONFIGURAÇÃO PARA O USUÁRIO VISITANTE (GUEST)
# =========================================================================

# PASSO 2: Criar regra UDEV para acesso imediato sem precisar reiniciar a sessão
log "Criando regra udev para acesso imediato e permanente à porta USB..."
sudo tee /etc/udev/rules.d/99-arduino.rules > /dev/null <<EOL
SUBSYSTEMS=="usb", ATTRS{idVendor}=="2341", MODE="0666"
SUBSYSTEMS=="usb", ATTRS{idVendor}=="1a86", MODE="0666"
SUBSYSTEMS=="usb", ATTRS{idVendor}=="10c4", MODE="0666"
SUBSYSTEMS=="usb", ATTRS{idVendor}=="0403", MODE="0666"
EOL

# PASSO 3: Recarregar as regras UDEV para aplicá-las imediatamente
log "Ativando as novas regras de permissão..."
sudo udevadm control --reload-rules
sudo udevadm trigger

# 5. Criação de Atalho na Área de Trabalho para Todos
log "Criando atalho na Área de Trabalho para todos os usuários..."
# (A lógica para criar os atalhos continua a mesma)
# ...

# --- Limpeza e Finalização ---
# ... (o resto do script)
