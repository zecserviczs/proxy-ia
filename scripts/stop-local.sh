#!/bin/bash

# Script d'arrêt de l'environnement local Commerce Proxi-IA

echo "⏹️  Arrêt de l'environnement local Commerce Proxi-IA..."

# Couleurs
GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m'

log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Arrêt des processus Java (backend)
log_info "Arrêt du backend Spring Boot..."
pkill -f "spring-boot:run" 2>/dev/null || true
pkill -f "commerce-proxiia" 2>/dev/null || true

# Arrêt des processus Node.js (frontend)
log_info "Arrêt du frontend Angular..."
pkill -f "ng serve" 2>/dev/null || true
pkill -f "npm start" 2>/dev/null || true

# Arrêt des services Docker
log_info "Arrêt des services Docker..."
docker-compose down 2>/dev/null || true

# Nettoyage des processus orphelins
log_info "Nettoyage des processus orphelins..."
pkill -f "mvn" 2>/dev/null || true
pkill -f "node" 2>/dev/null || true

log_success "Environnement local arrêté avec succès !"
echo
echo "Pour redémarrer: ./scripts/start-local.sh"








