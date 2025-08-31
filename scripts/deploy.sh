#!/bin/bash

# Script de déploiement Commerce Proxi-IA
# Automatise le déploiement du backend, frontend et infrastructure

set -e  # Arrêt en cas d'erreur

# Configuration
PROJECT_NAME="commerce-proxi-ia"
ENVIRONMENT=${1:-prod}
AWS_REGION=${AWS_REGION:-eu-west-1}
BACKEND_DIR="backend"
FRONTEND_DIR="frontend"
INFRASTRUCTURE_DIR="infrastructure"

# Couleurs pour les messages
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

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

check_prerequisites() {
    log_info "Vérification des prérequis..."
    
    # Vérification Java
    if ! command -v java &> /dev/null; then
        log_error "Java n'est pas installé"
        exit 1
    fi
    
    # Vérification Node.js
    if ! command -v node &> /dev/null; then
        log_error "Node.js n'est pas installé"
        exit 1
    fi
    
    # Vérification AWS CLI
    if ! command -v aws &> /dev/null; then
        log_error "AWS CLI n'est pas installé"
        exit 1
    fi
    
    # Vérification Terraform
    if ! command -v terraform &> /dev/null; then
        log_error "Terraform n'est pas installé"
        exit 1
    fi
    
    # Vérification de la configuration AWS
    if ! aws sts get-caller-identity &> /dev/null; then
        log_error "AWS CLI n'est pas configuré"
        exit 1
    fi
    
    log_success "Tous les prérequis sont satisfaits"
}

build_backend() {
    log_info "Construction du backend Spring Boot..."
    
    cd $BACKEND_DIR
    
    # Nettoyage et compilation
    log_info "Compilation Maven..."
    ./mvnw clean package -DskipTests
    
    # Construction du package Lambda
    log_info "Packaging pour AWS Lambda..."
    ./mvnw package -Paws -DskipTests
    
    cd ..
    
    log_success "Backend construit avec succès"
}

build_frontend() {
    log_info "Construction du frontend Angular..."
    
    cd $FRONTEND_DIR
    
    # Installation des dépendances
    log_info "Installation des dépendances npm..."
    npm ci
    
    # Construction de production
    log_info "Build de production..."
    npm run build:prod
    
    cd ..
    
    log_success "Frontend construit avec succès"
}

deploy_infrastructure() {
    log_info "Déploiement de l'infrastructure AWS..."
    
    cd $INFRASTRUCTURE_DIR
    
    # Initialisation Terraform
    log_info "Initialisation Terraform..."
    terraform init
    
    # Planification du déploiement
    log_info "Planification du déploiement..."
    terraform plan -var="environment=$ENVIRONMENT" -out=tfplan
    
    # Confirmation utilisateur
    read -p "Continuer avec le déploiement ? (y/N): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        log_warning "Déploiement annulé par l'utilisateur"
        exit 0
    fi
    
    # Application du plan
    log_info "Application du plan Terraform..."
    terraform apply tfplan
    
    # Récupération des outputs
    log_info "Récupération des informations de déploiement..."
    API_URL=$(terraform output -raw api_url)
    FRONTEND_URL=$(terraform output -raw frontend_url)
    COGNITO_USER_POOL_ID=$(terraform output -raw cognito_user_pool_id)
    
    cd ..
    
    log_success "Infrastructure déployée avec succès"
}

deploy_backend() {
    log_info "Déploiement du backend sur AWS Lambda..."
    
    cd $BACKEND_DIR
    
    # Déploiement des fonctions Lambda
    log_info "Déploiement des fonctions Lambda..."
    
    # Récupération des ARNs des fonctions depuis Terraform
    cd ../$INFRASTRUCTURE_DIR
    LAMBDA_FUNCTIONS=$(terraform output -json lambda_function_arns | jq -r '.[]')
    cd ../$BACKEND_DIR
    
    for function_arn in $LAMBDA_FUNCTIONS; do
        function_name=$(echo $function_arn | cut -d':' -f7)
        log_info "Mise à jour de la fonction: $function_name"
        
        # Mise à jour du code de la fonction
        aws lambda update-function-code \
            --function-name $function_name \
            --zip-file fileb://target/$PROJECT_NAME-1.0.0-aws.jar \
            --region $AWS_REGION
    done
    
    cd ..
    
    log_success "Backend déployé avec succès"
}

deploy_frontend() {
    log_info "Déploiement du frontend sur S3/CloudFront..."
    
    cd $FRONTEND_DIR
    
    # Synchronisation avec S3
    log_info "Synchronisation avec S3..."
    aws s3 sync dist/ s3://$PROJECT_NAME-$ENVIRONMENT-frontend --delete
    
    # Invalidation CloudFront
    log_info "Invalidation CloudFront..."
    DISTRIBUTION_ID=$(aws cloudfront list-distributions --query "DistributionList.Items[?Comment=='$PROJECT_NAME-$ENVIRONMENT'].Id" --output text)
    
    if [ ! -z "$DISTRIBUTION_ID" ]; then
        aws cloudfront create-invalidation \
            --distribution-id $DISTRIBUTION_ID \
            --paths "/*"
    fi
    
    cd ..
    
    log_success "Frontend déployé avec succès"
}

run_tests() {
    log_info "Exécution des tests..."
    
    # Tests backend
    cd $BACKEND_DIR
    log_info "Tests backend..."
    ./mvnw test
    cd ..
    
    # Tests frontend
    cd $FRONTEND_DIR
    log_info "Tests frontend..."
    npm test -- --watch=false
    cd ..
    
    log_success "Tous les tests sont passés"
}

show_deployment_info() {
    log_success "Déploiement terminé avec succès !"
    echo
    echo "=== Informations de déploiement ==="
    echo "Environnement: $ENVIRONMENT"
    echo "Région AWS: $AWS_REGION"
    echo "API URL: $API_URL"
    echo "Frontend URL: $FRONTEND_URL"
    echo "Cognito User Pool ID: $COGNITO_USER_POOL_ID"
    echo
    echo "=== Prochaines étapes ==="
    echo "1. Configurer les variables d'environnement dans le frontend"
    echo "2. Tester l'authentification Cognito"
    echo "3. Vérifier les fonctions Lambda"
    echo "4. Tester l'assistant IA"
    echo
}

# Fonction principale
main() {
    echo "=================================="
    echo "  Déploiement Commerce Proxi-IA"
    echo "=================================="
    echo "Environnement: $ENVIRONMENT"
    echo "Région AWS: $AWS_REGION"
    echo "Date: $(date)"
    echo
    
    # Vérification des prérequis
    check_prerequisites
    
    # Construction
    build_backend
    build_frontend
    
    # Tests
    run_tests
    
    # Déploiement infrastructure
    deploy_infrastructure
    
    # Déploiement applications
    deploy_backend
    deploy_frontend
    
    # Affichage des informations
    show_deployment_info
}

# Gestion des erreurs
trap 'log_error "Erreur lors du déploiement. Code: $?"' ERR

# Exécution du script
main "$@"








