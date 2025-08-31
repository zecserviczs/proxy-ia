#!/bin/bash

# Script de configuration de LocalStack pour Commerce Proxi-IA
# Simule tous les services AWS nécessaires en local

set -e

echo "🔧 Configuration de LocalStack pour Commerce Proxi-IA..."

# Variables
LOCALSTACK_ENDPOINT="http://localhost:4566"
AWS="aws --endpoint-url=$LOCALSTACK_ENDPOINT --region eu-west-1 --no-cli-pager"
PROJECT_NAME="commerce-proxi-ia"
ENVIRONMENT="local"

# Couleurs pour les messages
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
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

# Attendre que LocalStack soit prêt
wait_for_localstack() {
    log_info "Attente que LocalStack soit prêt..."
    until curl -s "$LOCALSTACK_ENDPOINT/health" | grep -q "running"; do
        sleep 2
    done
    log_success "LocalStack est prêt !"
}

# Configuration des buckets S3
setup_s3() {
    log_info "Configuration des buckets S3..."
    
    # Bucket pour le frontend
    $AWS s3 mb "s3://$PROJECT_NAME-$ENVIRONMENT-frontend" || true
    $AWS s3api put-bucket-acl --bucket "$PROJECT_NAME-$ENVIRONMENT-frontend" --acl public-read
    
    # Bucket pour les données
    $AWS s3 mb "s3://$PROJECT_NAME-$ENVIRONMENT-data" || true
    
    # Bucket pour les images produits
    $AWS s3 mb "s3://$PROJECT_NAME-$ENVIRONMENT-images" || true
    $AWS s3api put-bucket-acl --bucket "$PROJECT_NAME-$ENVIRONMENT-images" --acl public-read
    
    # Bucket pour les factures
    $AWS s3 mb "s3://$PROJECT_NAME-$ENVIRONMENT-invoices" || true
    
    # Configuration CORS pour le bucket images
    $AWS s3api put-bucket-cors --bucket "$PROJECT_NAME-$ENVIRONMENT-images" --cors-configuration '{
        "CORSRules": [
            {
                "AllowedHeaders": ["*"],
                "AllowedMethods": ["GET", "PUT", "POST", "DELETE"],
                "AllowedOrigins": ["*"],
                "ExposeHeaders": ["ETag"]
            }
        ]
    }'
    
    log_success "Buckets S3 configurés"
}

# Configuration des tables DynamoDB
setup_dynamodb() {
    log_info "Configuration des tables DynamoDB..."
    
    # Table d'inventaire
    $AWS dynamodb create-table \
        --table-name "local-inventory" \
        --attribute-definitions AttributeName=storeId,AttributeType=S AttributeName=sku,AttributeType=S \
        --key-schema AttributeName=storeId,KeyType=HASH AttributeName=sku,KeyType=RANGE \
        --provisioned-throughput ReadCapacityUnits=5,WriteCapacityUnits=5 \
        --global-secondary-indexes '[
            {
                "IndexName": "sku-index",
                "KeySchema": [{"AttributeName": "sku", "KeyType": "HASH"}],
                "Projection": {"ProjectionType": "ALL"},
                "ProvisionedThroughput": {"ReadCapacityUnits": 5, "WriteCapacityUnits": 5}
            }
        ]' || true
    
    # Table des états des workflows
    $AWS dynamodb create-table \
        --table-name "local-workflow-states" \
        --attribute-definitions AttributeName=workflowId,AttributeType=S \
        --key-schema AttributeName=workflowId,KeyType=HASH \
        --provisioned-throughput ReadCapacityUnits=5,WriteCapacityUnits=5 || true
    
    # Table des sessions utilisateur
    $AWS dynamodb create-table \
        --table-name "local-user-sessions" \
        --attribute-definitions AttributeName=sessionId,AttributeType=S \
        --key-schema AttributeName=sessionId,KeyType=HASH \
        --provisioned-throughput ReadCapacityUnits=5,WriteCapacityUnits=5 || true
    
    log_success "Tables DynamoDB configurées"
}

# Configuration des secrets
setup_secretsmanager() {
    log_info "Configuration des secrets..."
    
    # Secret pour la base de données
    $AWS secretsmanager create-secret \
        --name "local/db-credentials" \
        --description "Credentials base de données locale" \
        --secret-string '{
            "username": "postgres",
            "password": "password",
            "host": "postgres",
            "port": 5432,
            "database": "commerce_proxi_ia_local"
        }' || true
    
    # Secret pour l'API
    $AWS secretsmanager create-secret \
        --name "local/api-credentials" \
        --description "Credentials API locale" \
        --secret-string '{
            "jwt-secret": "local-jwt-secret-key-change-in-production",
            "api-key": "local-api-key"
        }' || true
    
    log_success "Secrets configurés"
}

# Configuration des queues SQS
setup_sqs() {
    log_info "Configuration des queues SQS..."
    
    # Queue pour les événements de réassort
    $AWS sqs create-queue --queue-name "local-replenishment-events" || true
    
    # Queue pour les événements de pricing
    $AWS sqs create-queue --queue-name "local-pricing-events" || true
    
    # Queue pour les événements de factures
    $AWS sqs create-queue --queue-name "local-invoice-events" || true
    
    # Queue pour les recommandations
    $AWS sqs create-queue --queue-name "local-recommendation-events" || true
    
    log_success "Queues SQS configurées"
}

# Configuration d'EventBridge
setup_eventbridge() {
    log_info "Configuration d'EventBridge..."
    
    # Bus d'événements par défaut
    $AWS events create-event-bus --name "default" || true
    
    # Règles pour les événements commerciaux
    $AWS events put-rule \
        --name "local-product-created" \
        --event-pattern '{"source": ["commerce.proxi-ia"], "detail-type": ["ProductCreated"]}' \
        --event-bus-name "default" || true
    
    $AWS events put-rule \
        --name "local-inventory-updated" \
        --event-pattern '{"source": ["commerce.proxi-ia"], "detail-type": ["InventoryUpdated"]}' \
        --event-bus-name "default" || true
    
    log_success "EventBridge configuré"
}

# Configuration des fonctions Lambda (simulation)
setup_lambda() {
    log_info "Configuration des fonctions Lambda..."
    
    # Création d'une fonction de test
    $AWS lambda create-function \
        --function-name "local-test-function" \
        --runtime "java17" \
        --role "arn:aws:iam::000000000000:role/lambda-role" \
        --handler "com.commerce.proxiia.ProxiIaApplication::handleRequest" \
        --zip-file "fileb:///tmp/test.zip" \
        --timeout 30 \
        --memory-size 512 || true
    
    log_success "Fonctions Lambda configurées"
}

# Configuration des Step Functions
setup_stepfunctions() {
    log_info "Configuration des Step Functions..."
    
    # Définition d'un workflow de réassort
    cat > /tmp/replenishment-workflow.json << 'EOF'
{
    "Comment": "Workflow de réassort automatique",
    "StartAt": "CheckInventory",
    "States": {
        "CheckInventory": {
            "Type": "Task",
            "Resource": "arn:aws:lambda:eu-west-1:000000000000:function:local-check-inventory",
            "Next": "NeedsReorder"
        },
        "NeedsReorder": {
            "Type": "Choice",
            "Choices": [
                {
                    "Variable": "$.needsReorder",
                    "BooleanEquals": true,
                    "Next": "CreateOrder"
                }
            ],
            "Default": "End"
        },
        "CreateOrder": {
            "Type": "Task",
            "Resource": "arn:aws:lambda:eu-west-1:000000000000:function:local-create-order",
            "End": true
        },
        "End": {
            "Type": "Succeed"
        }
    }
}
EOF
    
    # Création du workflow
    $AWS stepfunctions create-state-machine \
        --name "local-replenishment-workflow" \
        --definition file:///tmp/replenishment-workflow.json \
        --role-arn "arn:aws:iam::000000000000:role/stepfunctions-role" || true
    
    log_success "Step Functions configurés"
}

# Configuration des services IA (simulation)
setup_ai_services() {
    log_info "Configuration des services IA..."
    
    # Simulation de Bedrock
    log_warning "Bedrock simulé - les appels seront mockés localement"
    
    # Simulation de Forecast
    log_warning "Forecast simulé - les prévisions seront générées localement"
    
    # Simulation de Personalize
    log_warning "Personalize simulé - les recommandations seront basiques"
    
    # Simulation de Textract
    log_warning "Textract simulé - l'extraction sera simulée"
    
    # Simulation de Rekognition
    log_warning "Rekognition simulé - la reconnaissance sera simulée"
    
    log_success "Services IA configurés (simulation)"
}

# Configuration des variables d'environnement
setup_environment() {
    log_info "Configuration des variables d'environnement..."
    
    # Création du fichier .env.local
    cat > .env.local << EOF
# Configuration locale Commerce Proxi-IA
ENVIRONMENT=local
AWS_ENDPOINT_URL=$LOCALSTACK_ENDPOINT
AWS_ACCESS_KEY_ID=test
AWS_SECRET_ACCESS_KEY=test
AWS_DEFAULT_REGION=eu-west-1

# Base de données
DB_HOST=localhost
DB_PORT=5432
DB_NAME=commerce_proxi_ia_local
DB_USERNAME=postgres
DB_PASSWORD=password

# Services AWS locaux
S3_BUCKET_FRONTEND=$PROJECT_NAME-$ENVIRONMENT-frontend
S3_BUCKET_DATA=$PROJECT_NAME-$ENVIRONMENT-data
S3_BUCKET_IMAGES=$PROJECT_NAME-$ENVIRONMENT-images
S3_BUCKET_INVOICES=$PROJECT_NAME-$ENVIRONMENT-invoices

# DynamoDB
DDB_TABLE_INVENTORY=local-inventory
DDB_TABLE_WORKFLOW_STATES=local-workflow-states
DDB_TABLE_USER_SESSIONS=local-user-sessions

# SQS
SQS_QUEUE_REPLENISHMENT=local-replenishment-events
SQS_QUEUE_PRICING=local-pricing-events
SQS_QUEUE_INVOICE=local-invoice-events
SQS_QUEUE_RECOMMENDATION=local-recommendation-events

# EventBridge
EVENTBRIDGE_BUS=default

# Step Functions
STEPFUNCTIONS_WORKFLOW_REPLENISHMENT=local-replenishment-workflow

# Services IA (simulation)
BEDROCK_ENDPOINT=$LOCALSTACK_ENDPOINT
FORECAST_ENDPOINT=$LOCALSTACK_ENDPOINT
PERSONALIZE_ENDPOINT=$LOCALSTACK_ENDPOINT
TEXTRACT_ENDPOINT=$LOCALSTACK_ENDPOINT
REKOGNITION_ENDPOINT=$LOCALSTACK_ENDPOINT
EOF
    
    log_success "Variables d'environnement configurées dans .env.local"
}

# Fonction principale
main() {
    echo "=================================="
    echo "  Configuration LocalStack"
    echo "=================================="
    echo "Endpoint: $LOCALSTACK_ENDPOINT"
    echo "Projet: $PROJECT_NAME"
    echo "Environnement: $ENVIRONMENT"
    echo
    
    # Attendre que LocalStack soit prêt
    wait_for_localstack
    
    # Configuration des services
    setup_s3
    setup_dynamodb
    setup_secretsmanager
    setup_sqs
    setup_eventbridge
    setup_lambda
    setup_stepfunctions
    setup_ai_services
    setup_environment
    
    echo
    log_success "Configuration LocalStack terminée !"
    echo
    echo "=== Services disponibles ==="
    echo "S3: http://localhost:4566"
    echo "DynamoDB: http://localhost:4566"
    echo "SQS: http://localhost:4566"
    echo "EventBridge: http://localhost:4566"
    echo "Step Functions: http://localhost:4566"
    echo "Lambda: http://localhost:4566"
    echo
    echo "=== Prochaines étapes ==="
    echo "1. Charger les variables: source .env.local"
    echo "2. Démarrer le backend: cd backend && ./mvnw spring-boot:run -Dspring-boot.run.profiles=local"
    echo "3. Démarrer le frontend: cd frontend && npm start"
}

# Exécution du script
main "$@"








