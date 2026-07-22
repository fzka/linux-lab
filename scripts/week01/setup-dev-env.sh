#!/bin/bash
set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

log() { echo -e "${GREEN}[INFO]${NC} $1"; }
warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
error() { echo -e "${RED}[ERROR]${NC} $1"; exit 1; }

[[ $EUID -eq 0 ]] && error "Não rode como root!"

log "Atualizando sistema..."
sudo apt update && sudo apt upgrade -y

log "Instalando ferramentas..."
sudo apt install -y curl wget git vim nano htop neofetch tree net-tools iputils-ping traceroute nmap ufw openssh-server docker.io docker-compose ca-certificates gnupg lsb-release

log "Configurando Docker..."
sudo usermod -aG docker $USER
warn "Faça logout/login depois para Docker sem sudo"

log "Instalando Ollama..."
if ! command -v ollama &> /dev/null; then
    curl -fsSL https://ollama.com/install.sh | sh
    ollama pull llama3.2
    log "Ollama OK"
else
    warn "Ollama já instalado"
fi

log "Configurando aliases..."
BASHRC="$HOME/.bashrc"
if ! grep -q "# === LINUX LAB" "$BASHRC"; then
cat >> "$BASHRC" << 'ALIASEOF'

# === LINUX LAB ALIASES ===
alias reload="source ~/.bashrc"
alias ..="cd .."
alias ...="cd ../.."
alias ll="ls -laFh"
alias la="ls -A"
alias ia="ollama run llama3.2"
alias ias="ollama run llama3.2 'Resuma:'"
alias gs="git status"
alias ga="git add"
alias gc="git commit -m"
alias gp="git push"
alias ports="sudo netstat -tulpn"
alias mem="free -h"
alias disk="df -h"
# === FIM ALIASES ===
ALIASEOF
    log "Aliases adicionados"
else
    warn "Aliases já existem"
fi

mkdir -p ~/workspace ~/backups
log "Diretórios criados"

log "Verificando..."
command -v git &> /dev/null && log "✓ Git" || warn "✗ Git"
command -v docker &> /dev/null && log "✓ Docker" || warn "✗ Docker (logout/login)"
command -v ollama &> /dev/null && log "✓ Ollama" || warn "✗ Ollama"

log "=========================================="
log "Pronto! Próximos passos:"
log "1. Logout e login novamente"
log "2. source ~/.bashrc"
log "3. docker run hello-world"
log "4. ollama run llama3.2"
log "5. ia (atalho que você criou!)"
log "=========================================="
