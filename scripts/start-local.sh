#!/bin/bash

# Script de démarrage local Commerce Proxi-IA
# Démarre tous les services nécessaires pour le développement local

set -e

echo "🚀 Démarrage de l'environnement local Commerce Proxi-IA..."

# Configuration
PROJECT_NAME="commerce-proxi-ia"
ENVIRONMENT="local"
BACKEND_DIR="backend"
FRONTEND_DIR="frontend"
INFRASTRUCTURE_DIR="infrastructure"

# Couleurs pour les messages
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Variables globales
BACKEND_PID=""
FRONTEND_PID=""
DOCKER_COMPOSE_PID=""

# Fonctions utilitaires
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

log_step() {
    echo -e "${PURPLE}[STEP]${NC} $1"
}

log_service() {
    echo -e "${CYAN}[SERVICE]${NC} $1"
}

# Vérification des prérequis
check_prerequisites() {
    log_step "Vérification des prérequis..."
    
    # Vérification Java
    if ! command -v java &> /dev/null; then
        log_error "Java n'est pas installé"
        exit 1
    fi
    
    JAVA_VERSION=$(java -version 2>&1 | head -n 1 | cut -d'"' -f2 | cut -d'.' -f1)
    if [ "$JAVA_VERSION" -lt 17 ]; then
        log_error "Java 17+ est requis (version actuelle: $JAVA_VERSION)"
        exit 1
    fi
    log_success "Java $JAVA_VERSION détecté"
    
    # Vérification Node.js
    if ! command -v node &> /dev/null; then
        log_error "Node.js n'est pas installé"
        exit 1
    fi
    
    NODE_VERSION=$(node --version | cut -d'v' -f2 | cut -d'.' -f1)
    if [ "$NODE_VERSION" -lt 18 ]; then
        log_error "Node.js 18+ est requis (version actuelle: $NODE_VERSION)"
        exit 1
    fi
    log_success "Node.js v$(node --version) détecté"
    
    # Vérification Docker
    if ! command -v docker &> /dev/null; then
        log_error "Docker n'est pas installé"
        exit 1
    fi
    
    if ! docker info &> /dev/null; then
        log_error "Docker n'est pas démarré ou accessible"
        exit 1
    fi
    log_success "Docker détecté et accessible"
    
    # Vérification Docker Compose
    if ! command -v docker-compose &> /dev/null; then
        log_error "Docker Compose n'est pas installé"
        exit 1
    fi
    log_success "Docker Compose détecté"
    
    # Vérification AWS CLI
    if ! command -v aws &> /dev/null; then
        log_warning "AWS CLI n'est pas installé - LocalStack sera configuré manuellement"
    else
        log_success "AWS CLI détecté"
    fi
    
    log_success "Tous les prérequis sont satisfaits"
}

# Démarrage des services Docker
start_docker_services() {
    log_step "Démarrage des services Docker..."
    
    # Arrêt des services existants
    log_info "Arrêt des services existants..."
    docker-compose down 2>/dev/null || true
    
    # Démarrage des services
    log_info "Démarrage des services..."
    docker-compose up -d
    
    # Attendre que PostgreSQL soit prêt
    log_info "Attente de PostgreSQL..."
    until docker exec commerce-proxi-ia-postgres pg_isready -U postgres; do
        sleep 2
    done
    log_success "PostgreSQL prêt !"
    
    # Attendre que Redis soit prêt
    log_info "Attente de Redis..."
    until docker exec commerce-proxi-ia-redis redis-cli ping; do
        sleep 2
    done
    log_success "Redis prêt !"
    
    # Attendre que LocalStack soit prêt
    log_info "Attente de LocalStack..."
    until curl -s http://localhost:4566/health | grep -q "running"; do
        sleep 3
    done
    log_success "LocalStack prêt !"
    
    # Configuration de LocalStack
    if command -v aws &> /dev/null; then
        log_info "Configuration de LocalStack..."
        ./scripts/setup-localstack.sh
    else
        log_warning "AWS CLI non disponible - LocalStack non configuré automatiquement"
    fi
    
    log_success "Services Docker démarrés"
}

# Configuration de l'environnement
setup_environment() {
    log_step "Configuration de l'environnement..."
    
    # Chargement des variables d'environnement
    if [ -f .env.local ]; then
        log_info "Chargement des variables d'environnement locales..."
        export $(cat .env.local | grep -v '^#' | xargs)
    else
        log_warning "Fichier .env.local non trouvé - création d'un fichier par défaut..."
        cat > .env.local << EOF
# Configuration locale Commerce Proxi-IA
ENVIRONMENT=local
DB_HOST=localhost
DB_PORT=5432
DB_NAME=commerce_proxi_ia_local
DB_USERNAME=postgres
DB_PASSWORD=password
EOF
    fi
    
    log_success "Environnement configuré"
}

# Démarrage du backend
start_backend() {
    log_step "Démarrage du backend Spring Boot..."
    
    cd $BACKEND_DIR
    
    # Vérification de Maven
    if [ ! -f "./mvnw" ]; then
        log_info "Maven wrapper non trouvé - téléchargement..."
        curl -o mvnw https://raw.githubusercontent.com/takari/maven-wrapper/master/mvnw
        chmod +x mvnw
    fi
    
    # Nettoyage et compilation
    log_info "Compilation du backend..."
    ./mvnw clean compile -DskipTests
    
    # Démarrage en arrière-plan
    log_info "Démarrage du backend..."
    ./mvnw spring-boot:run -Dspring-boot.run.profiles=local > ../logs/backend.log 2>&1 &
    BACKEND_PID=$!
    
    cd ..
    
    # Attendre que le backend soit prêt
    log_info "Attente du backend..."
    local attempts=0
    local max_attempts=30
    
    while [ $attempts -lt $max_attempts ]; do
        if curl -s http://localhost:8080/actuator/health | grep -q "UP"; then
            log_success "Backend prêt ! (http://localhost:8080)"
            break
        fi
        
        attempts=$((attempts + 1))
        sleep 3
        
        if [ $attempts -eq $max_attempts ]; then
            log_error "Backend n'a pas démarré dans le délai imparti"
            exit 1
        fi
    done
}

# Démarrage du frontend
start_frontend() {
    log_step "Démarrage du frontend Angular..."
    
    cd $FRONTEND_DIR
    
    # Vérification des dépendances
    if [ ! -d "node_modules" ]; then
        log_info "Installation des dépendances npm..."
        npm ci
    fi
    
    # Démarrage en arrière-plan
    log_info "Démarrage du frontend..."
    npm start > ../logs/frontend.log 2>&1 &
    FRONTEND_PID=$!
    
    cd ..
    
    # Attendre que le frontend soit prêt
    log_info "Attente du frontend..."
    local attempts=0
    local max_attempts=30
    
    while [ $attempts -lt $max_attempts ]; do
        if curl -s http://localhost:4200 | grep -q "app-root"; then
            log_success "Frontend prêt ! (http://localhost:4200)"
            break
        fi
        
        attempts=$((attempts + 1))
        sleep 3
        
        if [ $attempts -eq $max_attempts ]; then
            log_error "Frontend n'a pas démarré dans le délai imparti"
            exit 1
        fi
    done
}

# Création des dossiers de logs
create_log_directories() {
    log_info "Création des dossiers de logs..."
    mkdir -p logs
    mkdir -p logs/backend
    mkdir -p logs/frontend
    mkdir -p logs/docker
}

# Affichage des informations de démarrage
show_startup_info() {
    log_success "🎉 Environnement local démarré avec succès !"
    echo
    echo "=================================="
    echo "  Commerce Proxi-IA - Local"
    echo "=================================="
    echo
    echo "🌐 Frontend:     http://localhost:4200"
    echo "🔧 Backend API:  http://localhost:8080"
    echo "📊 pgAdmin:      http://localhost:5050 (admin@commerce-proxi-ia.local / admin123)"
    echo "📧 MailHog:      http://localhost:8025"
    echo "☁️  LocalStack:  http://localhost:4566"
    echo
    echo "📁 Logs:         ./logs/"
    echo "🐳 Docker:       docker-compose logs -f"
    echo
    echo "=== Services démarrés ==="
    echo "✅ PostgreSQL (port 5432)"
    echo "✅ Redis (port 6379)"
    echo "✅ LocalStack (port 4566)"
    echo "✅ pgAdmin (port 5050)"
    echo "✅ MailHog (ports 1025, 8025)"
    echo "✅ Backend Spring Boot (port 8080)"
    echo "✅ Frontend Angular (port 4200)"
    echo
    echo "=== Commandes utiles ==="
    echo "📋 Voir les logs:     tail -f logs/backend.log"
    echo "🔄 Redémarrer:        ./scripts/restart-local.sh"
    echo "⏹️  Arrêter:          ./scripts/stop-local.sh"
    echo "🧪 Tests:             ./scripts/test-local.sh"
    echo "🔍 Status:            ./scripts/status-local.sh"
    echo
    echo "=== Prochaines étapes ==="
    echo "1. Ouvrir http://localhost:4200 dans votre navigateur"
    echo "2. Tester l'API sur http://localhost:8080/actuator/health"
    echo "3. Consulter la base de données via pgAdmin"
    echo "4. Tester l'assistant IA via l'interface"
    echo
}

# Gestion de l'arrêt propre
cleanup() {
    log_info "Arrêt de l'environnement local..."
    
    # Arrêt du frontend
    if [ ! -z "$FRONTEND_PID" ]; then
        log_info "Arrêt du frontend..."
        kill $FRONTEND_PID 2>/dev/null || true
    fi
    
    # Arrêt du backend
    if [ ! -z "$BACKEND_PID" ]; then
        log_info "Arrêt du backend..."
        kill $BACKEND_PID 2>/dev/null || true
    fi
    
    # Arrêt des services Docker
    log_info "Arrêt des services Docker..."
    docker-compose down 2>/dev/null || true
    
    log_success "Environnement local arrêté"
}

# Gestion des signaux
trap cleanup INT TERM EXIT

# Fonction principale
main() {
    echo "=================================="
    echo "  Démarrage Commerce Proxi-IA"
    echo "=================================="
    echo "Environnement: $ENVIRONMENT"
    echo "Date: $(date)"
    echo
    
    # Création des dossiers de logs
    create_log_directories
    
    # Vérification des prérequis
    check_prerequisites
    
    # Configuration de l'environnement
    setup_environment
    
    # Démarrage des services Docker
    start_docker_services
    
    # Démarrage du backend
    start_backend
    
    # Démarrage du frontend
    start_frontend
    
    # Affichage des informations
    show_startup_info
    
    # Attendre l'interruption
    log_info "Appuyez sur Ctrl+C pour arrêter l'environnement..."
    wait
}

# Exécution du script
main "$@"








