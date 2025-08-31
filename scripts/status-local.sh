#!/bin/bash

# Script de vérification du statut de l'environnement local Commerce Proxi-IA

echo "🔍 Statut de l'environnement local Commerce Proxi-IA..."

# Couleurs
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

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

# Vérification des services Docker
check_docker_services() {
    echo
    echo "🐳 Services Docker:"
    echo "=================="
    
    # PostgreSQL
    if docker ps | grep -q "commerce-proxi-ia-postgres"; then
        echo -e "  ✅ PostgreSQL: ${GREEN}Démarré${NC}"
    else
        echo -e "  ❌ PostgreSQL: ${RED}Arrêté${NC}"
    fi
    
    # Redis
    if docker ps | grep -q "commerce-proxi-ia-redis"; then
        echo -e "  ✅ Redis: ${GREEN}Démarré${NC}"
    else
        echo -e "  ❌ Redis: ${RED}Arrêté${NC}"
    fi
    
    # LocalStack
    if docker ps | grep -q "commerce-proxi-ia-localstack"; then
        echo -e "  ✅ LocalStack: ${GREEN}Démarré${NC}"
    else
        echo -e "  ❌ LocalStack: ${RED}Arrêté${NC}"
    fi
    
    # pgAdmin
    if docker ps | grep -q "commerce-proxi-ia-pgadmin"; then
        echo -e "  ✅ pgAdmin: ${GREEN}Démarré${NC}"
    else
        echo -e "  ❌ pgAdmin: ${RED}Arrêté${NC}"
    fi
    
    # MailHog
    if docker ps | grep -q "commerce-proxi-ia-mailhog"; then
        echo -e "  ✅ MailHog: ${GREEN}Démarré${NC}"
    else
        echo -e "  ❌ MailHog: ${RED}Arrêté${NC}"
    fi
}

# Vérification des ports
check_ports() {
    echo
    echo "🔌 Ports et accessibilité:"
    echo "=========================="
    
    # Backend (8080)
    if nc -z localhost 8080 2>/dev/null; then
        echo -e "  ✅ Port 8080 (Backend): ${GREEN}Ouvert${NC}"
    else
        echo -e "  ❌ Port 8080 (Backend): ${RED}Fermé${NC}"
    fi
    
    # Frontend (4200)
    if nc -z localhost 4200 2>/dev/null; then
        echo -e "  ✅ Port 4200 (Frontend): ${GREEN}Ouvert${NC}"
    else
        echo -e "  ❌ Port 4200 (Frontend): ${RED}Fermé${NC}"
    fi
    
    # PostgreSQL (5432)
    if nc -z localhost 5432 2>/dev/null; then
        echo -e "  ✅ Port 5432 (PostgreSQL): ${GREEN}Ouvert${NC}"
    else
        echo -e "  ❌ Port 5432 (PostgreSQL): ${RED}Fermé${NC}"
    fi
    
    # Redis (6379)
    if nc -z localhost 6379 2>/dev/null; then
        echo -e "  ✅ Port 6379 (Redis): ${GREEN}Ouvert${NC}"
    else
        echo -e "  ❌ Port 6379 (Redis): ${RED}Fermé${NC}"
    fi
    
    # LocalStack (4566)
    if nc -z localhost 4566 2>/dev/null; then
        echo -e "  ✅ Port 4566 (LocalStack): ${GREEN}Ouvert${NC}"
    else
        echo -e "  ❌ Port 4566 (LocalStack): ${RED}Fermé${NC}"
    fi
    
    # pgAdmin (5050)
    if nc -z localhost 5050 2>/dev/null; then
        echo -e "  ✅ Port 5050 (pgAdmin): ${GREEN}Ouvert${NC}"
    else
        echo -e "  ❌ Port 5050 (pgAdmin): ${RED}Fermé${NC}"
    fi
    
    # MailHog (8025)
    if nc -z localhost 8025 2>/dev/null; then
        echo -e "  ✅ Port 8025 (MailHog): ${GREEN}Ouvert${NC}"
    else
        echo -e "  ❌ Port 8025 (MailHog): ${RED}Fermé${NC}"
    fi
}

# Vérification des processus
check_processes() {
    echo
    echo "⚙️  Processus applicatifs:"
    echo "=========================="
    
    # Backend Java
    if pgrep -f "spring-boot:run" > /dev/null; then
        echo -e "  ✅ Backend Spring Boot: ${GREEN}En cours${NC}"
    else
        echo -e "  ❌ Backend Spring Boot: ${RED}Arrêté${NC}"
    fi
    
    # Frontend Angular
    if pgrep -f "ng serve" > /dev/null || pgrep -f "npm start" > /dev/null; then
        echo -e "  ✅ Frontend Angular: ${GREEN}En cours${NC}"
    else
        echo -e "  ❌ Frontend Angular: ${RED}Arrêté${NC}"
    fi
}

# Vérification de la santé des services
check_health() {
    echo
    echo "🏥 Santé des services:"
    echo "======================"
    
    # Backend
    if curl -s http://localhost:8080/actuator/health > /dev/null 2>&1; then
        HEALTH_STATUS=$(curl -s http://localhost:8080/actuator/health | grep -o '"status":"[^"]*"' | cut -d'"' -f4)
        if [ "$HEALTH_STATUS" = "UP" ]; then
            echo -e "  ✅ Backend: ${GREEN}En bonne santé${NC}"
        else
            echo -e "  ⚠️  Backend: ${YELLOW}Statut: $HEALTH_STATUS${NC}"
        fi
    else
        echo -e "  ❌ Backend: ${RED}Inaccessible${NC}"
    fi
    
    # Frontend
    if curl -s http://localhost:4200 > /dev/null 2>&1; then
        if curl -s http://localhost:4200 | grep -q "app-root"; then
            echo -e "  ✅ Frontend: ${GREEN}Fonctionnel${NC}"
        else
            echo -e "  ⚠️  Frontend: ${YELLOW}Réponse inattendue${NC}"
        fi
    else
        echo -e "  ❌ Frontend: ${RED}Inaccessible${NC}"
    fi
    
    # PostgreSQL
    if docker ps | grep -q "commerce-proxi-ia-postgres"; then
        if docker exec commerce-proxi-ia-postgres pg_isready -U postgres > /dev/null 2>&1; then
            echo -e "  ✅ PostgreSQL: ${GREEN}En bonne santé${NC}"
        else
            echo -e "  ⚠️  PostgreSQL: ${YELLOW}Problème de connexion${NC}"
        fi
    else
        echo -e "  ❌ PostgreSQL: ${RED}Non démarré${NC}"
    fi
    
    # LocalStack
    if curl -s http://localhost:4566/health > /dev/null 2>&1; then
        if curl -s http://localhost:4566/health | grep -q "running"; then
            echo -e "  ✅ LocalStack: ${GREEN}En bonne santé${NC}"
        else
            echo -e "  ⚠️  LocalStack: ${YELLOW}Statut anormal${NC}"
        fi
    else
        echo -e "  ❌ LocalStack: ${RED}Inaccessible${NC}"
    fi
}

# Vérification des ressources système
check_system_resources() {
    echo
    echo "💻 Ressources système:"
    echo "======================"
    
    # CPU
    CPU_USAGE=$(top -bn1 | grep "Cpu(s)" | awk '{print $2}' | cut -d'%' -f1)
    echo -e "  📊 CPU: ${BLUE}${CPU_USAGE}%${NC}"
    
    # Mémoire
    MEMORY_USAGE=$(free | grep Mem | awk '{printf "%.1f", $3/$2 * 100.0}')
    echo -e "  🧠 Mémoire: ${BLUE}${MEMORY_USAGE}%${NC}"
    
    # Disque
    DISK_USAGE=$(df -h / | awk 'NR==2 {print $5}' | cut -d'%' -f1)
    echo -e "  💾 Disque: ${BLUE}${DISK_USAGE}%${NC}"
    
    # Docker
    DOCKER_CONTAINERS=$(docker ps -q | wc -l)
    echo -e "  🐳 Containers Docker: ${BLUE}${DOCKER_CONTAINERS}${NC}"
}

# Vérification des logs
check_logs() {
    echo
    echo "📋 Logs récents:"
    echo "================"
    
    if [ -f "logs/backend.log" ]; then
        echo -e "  📝 Backend (dernières 3 lignes):"
        tail -n 3 logs/backend.log | sed 's/^/    /'
    else
        echo -e "  ❌ Fichier de log backend non trouvé"
    fi
    
    if [ -f "logs/frontend.log" ]; then
        echo -e "  📝 Frontend (dernières 3 lignes):"
        tail -n 3 logs/frontend.log | sed 's/^/    /'
    else
        echo -e "  ❌ Fichier de log frontend non trouvé"
    fi
}

# Résumé du statut
show_summary() {
    echo
    echo "📊 Résumé du statut:"
    echo "===================="
    
    # Compter les services démarrés
    DOCKER_RUNNING=$(docker ps --filter "name=commerce-proxi-ia" -q | wc -l)
    PORTS_OPEN=$(netstat -tuln 2>/dev/null | grep -E ':(8080|4200|5432|6379|4566|5050|8025)' | wc -l)
    
    echo -e "  🐳 Services Docker: ${BLUE}${DOCKER_RUNNING}/5${NC}"
    echo -e "  🔌 Ports ouverts: ${BLUE}${PORTS_OPEN}/7${NC}"
    
    # Recommandations
    echo
    echo "💡 Recommandations:"
    echo "==================="
    
    if [ $DOCKER_RUNNING -eq 5 ]; then
        echo -e "  ✅ Tous les services Docker sont démarrés"
    else
        echo -e "  ⚠️  Certains services Docker ne sont pas démarrés"
        echo -e "     Lancez: ./scripts/start-local.sh"
    fi
    
    if [ $PORTS_OPEN -eq 7 ]; then
        echo -e "  ✅ Tous les ports sont accessibles"
    else
        echo -e "  ⚠️  Certains ports ne sont pas accessibles"
        echo -e "     Vérifiez les services correspondants"
    fi
    
    if ! pgrep -f "spring-boot:run" > /dev/null; then
        echo -e "  ⚠️  Backend non démarré"
        echo -e "     Lancez: cd backend && ./mvnw spring-boot:run -Dspring-boot.run.profiles=local"
    fi
    
    if ! pgrep -f "ng serve" > /dev/null && ! pgrep -f "npm start" > /dev/null; then
        echo -e "  ⚠️  Frontend non démarré"
        echo -e "     Lancez: cd frontend && npm start"
    fi
}

# Fonction principale
main() {
    echo "=================================="
    echo "  Statut Environnement Local"
    echo "=================================="
    echo "Date: $(date)"
    echo
    
    check_docker_services
    check_ports
    check_processes
    check_health
    check_system_resources
    check_logs
    show_summary
    
    echo
    echo "🔧 Commandes utiles:"
    echo "===================="
    echo "  🚀 Démarrer:     ./scripts/start-local.sh"
    echo "  ⏹️  Arrêter:      ./scripts/stop-local.sh"
    echo "  🔄 Redémarrer:    ./scripts/restart-local.sh"
    echo "  🧪 Tests:         ./scripts/test-local.sh"
    echo "  📋 Logs temps réel: tail -f logs/backend.log"
    echo "  🐳 Logs Docker:   docker-compose logs -f"
}

# Exécution du script
main "$@"








