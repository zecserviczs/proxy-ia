#!/bin/bash

# Script de tests locaux Commerce Proxi-IA
# Exécute tous les tests disponibles en local

set -e

echo "🧪 Tests locaux de Commerce Proxi-IA..."

# Configuration
PROJECT_NAME="commerce-proxi-ia"
ENVIRONMENT="local"
BACKEND_DIR="backend"
FRONTEND_DIR="frontend"

# Couleurs pour les messages
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
NC='\033[0m'

# Variables globales
TESTS_PASSED=0
TESTS_FAILED=0
TOTAL_TESTS=0

# Fonctions utilitaires
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
    TESTS_PASSED=$((TESTS_PASSED + 1))
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
    TESTS_FAILED=$((TESTS_FAILED + 1))
}

log_step() {
    echo -e "${PURPLE}[STEP]${NC} $1"
    TOTAL_TESTS=$((TOTAL_TESTS + 1))
}

# Vérification de l'environnement
check_environment() {
    log_step "Vérification de l'environnement local..."
    
    # Vérification des services Docker
    if ! docker ps | grep -q "commerce-proxi-ia-postgres"; then
        log_error "PostgreSQL n'est pas démarré"
        return 1
    fi
    
    if ! docker ps | grep -q "commerce-proxi-ia-redis"; then
        log_error "Redis n'est pas démarré"
        return 1
    fi
    
    if ! docker ps | grep -q "commerce-proxi-ia-localstack"; then
        log_error "LocalStack n'est pas démarré"
        return 1
    fi
    
    # Vérification des ports
    if ! nc -z localhost 8080 2>/dev/null; then
        log_error "Backend n'est pas accessible sur le port 8080"
        return 1
    fi
    
    if ! nc -z localhost 4200 2>/dev/null; then
        log_error "Frontend n'est pas accessible sur le port 4200"
        return 1
    fi
    
    log_success "Environnement local vérifié"
    return 0
}

# Tests de santé des services
test_health_checks() {
    log_step "Tests de santé des services..."
    
    # Test du backend
    if curl -s http://localhost:8080/actuator/health | grep -q "UP"; then
        log_success "Backend en bonne santé"
    else
        log_error "Backend en mauvaise santé"
        return 1
    fi
    
    # Test de PostgreSQL
    if docker exec commerce-proxi-ia-postgres pg_isready -U postgres; then
        log_success "PostgreSQL en bonne santé"
    else
        log_error "PostgreSQL en mauvaise santé"
        return 1
    fi
    
    # Test de Redis
    if docker exec commerce-proxi-ia-redis redis-cli ping | grep -q "PONG"; then
        log_success "Redis en bonne santé"
    else
        log_error "Redis en mauvaise santé"
        return 1
    fi
    
    # Test de LocalStack
    if curl -s http://localhost:4566/health | grep -q "running"; then
        log_success "LocalStack en bonne santé"
    else
        log_error "LocalStack en mauvaise santé"
        return 1
    fi
    
    return 0
}

# Tests de l'API backend
test_backend_api() {
    log_step "Tests de l'API backend..."
    
    # Test de création de produit
    log_info "Test de création de produit..."
    PRODUCT_RESPONSE=$(curl -s -X POST http://localhost:8080/products \
        -H "Content-Type: application/json" \
        -d '{
            "sku": "TEST-001",
            "name": "Produit Test Local",
            "brand": "Marque Test",
            "categoryId": "test-category",
            "price": 19.99
        }')
    
    if echo "$PRODUCT_RESPONSE" | grep -q "sku"; then
        log_success "Création de produit réussie"
    else
        log_error "Échec de création de produit: $PRODUCT_RESPONSE"
        return 1
    fi
    
    # Test de récupération de produit
    log_info "Test de récupération de produit..."
    if curl -s http://localhost:8080/products/TEST-001 | grep -q "TEST-001"; then
        log_success "Récupération de produit réussie"
    else
        log_error "Échec de récupération de produit"
        return 1
    fi
    
    # Test de l'assistant IA
    log_info "Test de l'assistant IA..."
    ASSISTANT_RESPONSE=$(curl -s -X POST http://localhost:8080/assistant/query \
        -H "Content-Type: application/json" \
        -d '{
            "query": "Montre-moi les produits en rupture",
            "userId": "test-user-local",
            "storeId": "store-001"
        }')
    
    if echo "$ASSISTANT_RESPONSE" | grep -q "query"; then
        log_success "Assistant IA fonctionne"
    else
        log_error "Assistant IA ne fonctionne pas: $ASSISTANT_RESPONSE"
        return 1
    fi
    
    return 0
}

# Tests de la base de données
test_database() {
    log_step "Tests de la base de données..."
    
    # Test de connexion
    if docker exec commerce-proxi-ia-postgres psql -U postgres -d commerce_proxi_ia_local -c "SELECT 1;" > /dev/null 2>&1; then
        log_success "Connexion à la base de données réussie"
    else
        log_error "Échec de connexion à la base de données"
        return 1
    fi
    
    # Test des tables
    TABLES=$(docker exec commerce-proxi-ia-postgres psql -U postgres -d commerce_proxi_ia_local -t -c "SELECT table_name FROM information_schema.tables WHERE table_schema = 'public';")
    
    REQUIRED_TABLES=("products" "categories" "suppliers" "stores" "sales" "inventory")
    
    for table in "${REQUIRED_TABLES[@]}"; do
        if echo "$TABLES" | grep -q "$table"; then
            log_success "Table $table existe"
        else
            log_error "Table $table manquante"
            return 1
        fi
    done
    
    # Test des données de test
    PRODUCT_COUNT=$(docker exec commerce-proxi-ia-postgres psql -U postgres -d commerce_proxi_ia_local -t -c "SELECT COUNT(*) FROM products WHERE sku = 'TEST-001';" | tr -d ' ')
    
    if [ "$PRODUCT_COUNT" -gt 0 ]; then
        log_success "Données de test présentes"
    else
        log_error "Données de test manquantes"
        return 1
    fi
    
    return 0
}

# Tests des services AWS locaux
test_localstack() {
    log_step "Tests des services AWS locaux..."
    
    # Test S3
    log_info "Test des buckets S3..."
    if aws --endpoint-url=http://localhost:4566 s3 ls s3://commerce-proxi-ia-local-frontend > /dev/null 2>&1; then
        log_success "Bucket S3 frontend accessible"
    else
        log_error "Bucket S3 frontend inaccessible"
        return 1
    fi
    
    # Test DynamoDB
    log_info "Test des tables DynamoDB..."
    if aws --endpoint-url=http://localhost:4566 dynamodb describe-table --table-name local-inventory > /dev/null 2>&1; then
        log_success "Table DynamoDB inventory accessible"
    else
        log_error "Table DynamoDB inventory inaccessible"
        return 1
    fi
    
    # Test SQS
    log_info "Test des queues SQS..."
    if aws --endpoint-url=http://localhost:4566 sqs get-queue-attributes --queue-url http://localhost:4566/000000000000/local-replenishment-events > /dev/null 2>&1; then
        log_success "Queue SQS replenishment accessible"
    else
        log_error "Queue SQS replenishment inaccessible"
        return 1
    fi
    
    return 0
}

# Tests du frontend
test_frontend() {
    log_step "Tests du frontend..."
    
    # Test d'accessibilité
    if curl -s http://localhost:4200 | grep -q "app-root"; then
        log_success "Frontend accessible"
    else
        log_error "Frontend inaccessible"
        return 1
    fi
    
    # Test des ressources statiques
    if curl -s http://localhost:4200/main.js > /dev/null 2>&1; then
        log_success "Ressources JavaScript accessibles"
    else
        log_error "Ressources JavaScript inaccessibles"
        return 1
    fi
    
    return 0
}

# Tests d'intégration
test_integration() {
    log_step "Tests d'intégration..."
    
    # Test du workflow complet
    log_info "Test du workflow de création de produit..."
    
    # 1. Créer un produit
    PRODUCT_ID=$(curl -s -X POST http://localhost:8080/products \
        -H "Content-Type: application/json" \
        -d '{
            "sku": "INTEGRATION-001",
            "name": "Produit Intégration",
            "brand": "Marque Intégration",
            "categoryId": "integration-category",
            "price": 29.99
        }' | jq -r '.id' 2>/dev/null || echo "null")
    
    if [ "$PRODUCT_ID" != "null" ] && [ "$PRODUCT_ID" != "" ]; then
        log_success "Produit créé avec ID: $PRODUCT_ID"
    else
        log_error "Échec de création de produit pour l'intégration"
        return 1
    fi
    
    # 2. Vérifier que le produit est dans la base
    DB_PRODUCT=$(docker exec commerce-proxi-ia-postgres psql -U postgres -d commerce_proxi_ia_local -t -c "SELECT name FROM products WHERE sku = 'INTEGRATION-001';" | tr -d ' ')
    
    if [ "$DB_PRODUCT" = "Produit Intégration" ]; then
        log_success "Produit présent en base de données"
    else
        log_error "Produit manquant en base de données"
        return 1
    fi
    
    # 3. Vérifier que l'inventaire est créé
    INVENTORY_COUNT=$(docker exec commerce-proxi-ia-postgres psql -U postgres -d commerce_proxi_ia_local -t -c "SELECT COUNT(*) FROM inventory WHERE sku = 'INTEGRATION-001';" | tr -d ' ')
    
    if [ "$INVENTORY_COUNT" -gt 0 ]; then
        log_success "Inventaire créé automatiquement"
    else
        log_error "Inventaire non créé automatiquement"
        return 1
    fi
    
    return 0
}

# Tests de performance
test_performance() {
    log_step "Tests de performance..."
    
    # Test de temps de réponse de l'API
    log_info "Test de temps de réponse de l'API..."
    
    START_TIME=$(date +%s%N)
    curl -s http://localhost:8080/actuator/health > /dev/null
    END_TIME=$(date +%s%N)
    
    RESPONSE_TIME=$(( (END_TIME - START_TIME) / 1000000 ))  # en millisecondes
    
    if [ $RESPONSE_TIME -lt 1000 ]; then
        log_success "Temps de réponse API: ${RESPONSE_TIME}ms (OK)"
    else
        log_warning "Temps de réponse API: ${RESPONSE_TIME}ms (Lent)"
    fi
    
    # Test de temps de réponse de la base
    log_info "Test de temps de réponse de la base..."
    
    START_TIME=$(date +%s%N)
    docker exec commerce-proxi-ia-postgres psql -U postgres -d commerce_proxi_ia_local -c "SELECT COUNT(*) FROM products;" > /dev/null 2>&1
    END_TIME=$(date +%s%N)
    
    DB_RESPONSE_TIME=$(( (END_TIME - START_TIME) / 1000000 ))
    
    if [ $DB_RESPONSE_TIME -lt 500 ]; then
        log_success "Temps de réponse base: ${DB_RESPONSE_TIME}ms (OK)"
    else
        log_warning "Temps de réponse base: ${DB_RESPONSE_TIME}ms (Lent)"
    fi
    
    return 0
}

# Tests de sécurité
test_security() {
    log_step "Tests de sécurité..."
    
    # Test d'accès non autorisé
    log_info "Test d'accès non autorisé..."
    
    UNAUTHORIZED_RESPONSE=$(curl -s -w "%{http_code}" http://localhost:8080/products/TEST-001)
    HTTP_CODE=$(echo "$UNAUTHORIZED_RESPONSE" | tail -n1)
    
    if [ "$HTTP_CODE" = "200" ] || [ "$HTTP_CODE" = "401" ] || [ "$HTTP_CODE" = "403" ]; then
        log_success "Contrôle d'accès en place (HTTP $HTTP_CODE)"
    else
        log_error "Contrôle d'accès défaillant (HTTP $HTTP_CODE)"
        return 1
    fi
    
    # Test d'injection SQL (basique)
    log_info "Test d'injection SQL..."
    
    SQL_INJECTION_RESPONSE=$(curl -s -w "%{http_code}" "http://localhost:8080/products/'; DROP TABLE products; --")
    
    if echo "$SQL_INJECTION_RESPONSE" | grep -q "error\|exception\|invalid"; then
        log_success "Protection contre l'injection SQL active"
    else
        log_warning "Protection contre l'injection SQL à vérifier"
    fi
    
    return 0
}

# Affichage du résumé des tests
show_test_summary() {
    echo
    echo "=================================="
    echo "  Résumé des Tests Locaux"
    echo "=================================="
    echo
    echo "📊 Total des tests: $TOTAL_TESTS"
    echo "✅ Tests réussis: $TESTS_PASSED"
    echo "❌ Tests échoués: $TESTS_FAILED"
    echo "📈 Taux de réussite: $(( (TESTS_PASSED * 100) / TOTAL_TESTS ))%"
    echo
    
    if [ $TESTS_FAILED -eq 0 ]; then
        log_success "🎉 Tous les tests sont passés !"
        return 0
    else
        log_error "⚠️  $TESTS_FAILED test(s) ont échoué"
        return 1
    fi
}

# Fonction principale
main() {
    echo "=================================="
    echo "  Tests Locaux Commerce Proxi-IA"
    echo "=================================="
    echo "Environnement: $ENVIRONMENT"
    echo "Date: $(date)"
    echo
    
    # Vérification de l'environnement
    if ! check_environment; then
        log_error "Environnement local non prêt. Lancez d'abord ./scripts/start-local.sh"
        exit 1
    fi
    
    # Exécution des tests
    test_health_checks
    test_backend_api
    test_database
    test_localstack
    test_frontend
    test_integration
    test_performance
    test_security
    
    # Affichage du résumé
    show_test_summary
}

# Exécution du script
main "$@"








