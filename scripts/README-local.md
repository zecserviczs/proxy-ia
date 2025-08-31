# 🏠 Guide d'Utilisation de l'Environnement Local

## 🚀 Démarrage Rapide

### 1. Prérequis
```bash
# Vérification des prérequis
java --version          # Java 17+
node --version         # Node.js 18+
docker --version       # Docker
docker-compose --version
```

### 2. Démarrage en une commande
```bash
# Rendre les scripts exécutables
chmod +x scripts/*.sh

# Démarrer l'environnement complet
./scripts/start-local.sh
```

### 3. Accès aux services
- **Frontend**: http://localhost:4200
- **Backend API**: http://localhost:8080
- **pgAdmin**: http://localhost:5050 (admin@commerce-proxi-ia.local / admin123)
- **MailHog**: http://localhost:8025
- **LocalStack**: http://localhost:4566

## 📋 Scripts Disponibles

### 🚀 `start-local.sh` - Démarrage complet
Démarre tous les services nécessaires :
- Services Docker (PostgreSQL, Redis, LocalStack, pgAdmin, MailHog)
- Backend Spring Boot
- Frontend Angular

```bash
./scripts/start-local.sh
```

### ⏹️ `stop-local.sh` - Arrêt complet
Arrête tous les services et processus :
- Arrêt des applications
- Arrêt des containers Docker
- Nettoyage des processus

```bash
./scripts/stop-local.sh
```

### 🔍 `status-local.sh` - Vérification du statut
Affiche l'état de tous les services :
- Statut des containers Docker
- Ports ouverts
- Santé des services
- Ressources système

```bash
./scripts/status-local.sh
```

### 🧪 `test-local.sh` - Tests complets
Exécute tous les tests disponibles :
- Tests de santé des services
- Tests de l'API backend
- Tests de la base de données
- Tests des services AWS locaux
- Tests d'intégration
- Tests de performance
- Tests de sécurité

```bash
./scripts/test-local.sh
```

### 🔧 `setup-localstack.sh` - Configuration AWS locale
Configure LocalStack pour simuler AWS :
- Buckets S3
- Tables DynamoDB
- Queues SQS
- EventBridge
- Step Functions

```bash
./scripts/setup-localstack.sh
```

## 🐳 Services Docker

### PostgreSQL (Port 5432)
- **Base de données**: `commerce_proxi_ia_local`
- **Utilisateur**: `postgres`
- **Mot de passe**: `password`
- **Accès**: `localhost:5432`

### Redis (Port 6379)
- **Cache et sessions**
- **Accès**: `localhost:6379`

### LocalStack (Port 4566)
- **Simulation AWS complète**
- **Services**: S3, DynamoDB, SQS, EventBridge, Lambda, Step Functions
- **Interface**: http://localhost:4566

### pgAdmin (Port 5050)
- **Interface web PostgreSQL**
- **Email**: `admin@commerce-proxi-ia.local`
- **Mot de passe**: `admin123`
- **Accès**: http://localhost:5050

### MailHog (Ports 1025, 8025)
- **Serveur SMTP local**: Port 1025
- **Interface web**: http://localhost:8025
- **Capture tous les emails envoyés**

## 🔧 Configuration

### Variables d'environnement
Le fichier `.env.local` est créé automatiquement avec :
```bash
# Base de données
DB_HOST=localhost
DB_PORT=5432
DB_NAME=commerce_proxi_ia_local
DB_USERNAME=postgres
DB_PASSWORD=password

# Services AWS locaux
AWS_ENDPOINT_URL=http://localhost:4566
AWS_ACCESS_KEY_ID=test
AWS_SECRET_ACCESS_KEY=test
```

### Profil Spring Boot
Le backend démarre automatiquement avec le profil `local` :
```bash
./mvnw spring-boot:run -Dspring-boot.run.profiles=local
```

## 🧪 Tests et Développement

### Tests Backend
```bash
cd backend
./mvnw test -Dspring.profiles.active=local
```

### Tests Frontend
```bash
cd frontend
npm test
```

### Tests d'intégration
```bash
./scripts/test-local.sh
```

### Logs en temps réel
```bash
# Backend
tail -f logs/backend.log

# Frontend
tail -f logs/frontend.log

# Docker
docker-compose logs -f
```

## 🔍 Dépannage

### Problèmes courants

#### 1. Ports déjà utilisés
```bash
# Vérifier les ports utilisés
netstat -tulpn | grep -E ':(4200|8080|5432|4566)'

# Arrêter les processus
./scripts/stop-local.sh
```

#### 2. Services Docker non démarrés
```bash
# Vérifier le statut
./scripts/status-local.sh

# Redémarrer
docker-compose down
docker-compose up -d
```

#### 3. Backend ne démarre pas
```bash
# Vérifier les logs
tail -f logs/backend.log

# Vérifier la base de données
docker exec commerce-proxi-ia-postgres pg_isready -U postgres
```

#### 4. Frontend ne démarre pas
```bash
# Vérifier les dépendances
cd frontend
npm ci

# Vérifier les logs
tail -f logs/frontend.log
```

### Nettoyage complet
```bash
# Arrêt complet
./scripts/stop-local.sh

# Nettoyage Docker
docker-compose down -v
docker system prune -f

# Redémarrage
./scripts/start-local.sh
```

## 📊 Monitoring

### Santé des services
```bash
# Backend
curl http://localhost:8080/actuator/health

# Base de données
docker exec commerce-proxi-ia-postgres pg_isready -U postgres

# LocalStack
curl http://localhost:4566/health
```

### Métriques système
```bash
# CPU et mémoire
top

# Disque
df -h

# Docker
docker stats
```

## 🚀 Workflow de Développement

### 1. Démarrage quotidien
```bash
./scripts/start-local.sh
```

### 2. Développement
- Modifier le code dans `backend/` ou `frontend/`
- Les changements sont automatiquement rechargés
- Vérifier les logs en temps réel

### 3. Tests
```bash
./scripts/test-local.sh
```

### 4. Vérification du statut
```bash
./scripts/status-local.sh
```

### 5. Arrêt
```bash
./scripts/stop-local.sh
```

## 🔗 Liens Utiles

- **Documentation Spring Boot**: https://spring.io/projects/spring-boot
- **Documentation Angular**: https://angular.io/docs
- **Documentation LocalStack**: https://docs.localstack.cloud/
- **Documentation Docker Compose**: https://docs.docker.com/compose/

## 📞 Support

En cas de problème :
1. Vérifier le statut : `./scripts/status-local.sh`
2. Consulter les logs : `tail -f logs/backend.log`
3. Redémarrer : `./scripts/stop-local.sh && ./scripts/start-local.sh`
4. Vérifier les prérequis : Java 17+, Node.js 18+, Docker








